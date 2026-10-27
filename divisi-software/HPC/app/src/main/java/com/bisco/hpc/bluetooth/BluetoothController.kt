package com.bisco.hpc.bluetooth

import android.annotation.SuppressLint
import android.bluetooth.BluetoothAdapter
import android.bluetooth.BluetoothDevice
import android.bluetooth.BluetoothManager
import android.bluetooth.BluetoothSocket
import android.content.Context
import android.os.Build
import androidx.core.content.ContextCompat
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.io.IOException
import java.io.InputStream
import java.io.OutputStream
import java.util.UUID

/**
 * Connection states for Bluetooth Classic communication.
 */
enum class BluetoothConnectionState {
    DISCONNECTED,
    CONNECTING,
    CONNECTED,
    ERROR
}

/**
 * BluetoothController: Manages Bluetooth Classic (SPP) communication with the ESP32 mechanical hand.
 *
 * Features:
 * - Standard Serial Port Profile (SPP) UUID: 00001101-0000-1000-8000-00805F9B34FB
 * - Connects by MAC address or bonded device name
 * - Disconnects and cleans up sockets safely
 * - Sends 1-byte Char commands or raw ByteArrays over OutputStream
 * - Observable StateFlow for UI reactivity
 * - Robust try-catch error handling for socket and I/O failures
 */
class BluetoothController(private val context: Context) {

    companion object {
        // Standard SPP UUID for Bluetooth Classic Serial Port Profile
        val SPP_UUID: UUID = UUID.fromString("00001101-0000-1000-8000-00805F9B34FB")
    }

    private val coroutineScope = CoroutineScope(Dispatchers.IO + SupervisorJob())
    private var connectJob: Job? = null

    private val bluetoothManager: BluetoothManager? =
        ContextCompat.getSystemService(context, BluetoothManager::class.java)
    private val bluetoothAdapter: BluetoothAdapter? = bluetoothManager?.adapter

    private var socket: BluetoothSocket? = null
    private var inputStream: InputStream? = null
    private var outputStream: OutputStream? = null

    // Connection state flows
    private val _connectionState = MutableStateFlow(BluetoothConnectionState.DISCONNECTED)
    val connectionState: StateFlow<BluetoothConnectionState> = _connectionState.asStateFlow()

    private val _connectedDeviceName = MutableStateFlow<String?>(null)
    val connectedDeviceName: StateFlow<String?> = _connectedDeviceName.asStateFlow()

    private val _errorMessage = MutableStateFlow<String?>(null)
    val errorMessage: StateFlow<String?> = _errorMessage.asStateFlow()

    val isConnected: Boolean
        get() = _connectionState.value == BluetoothConnectionState.CONNECTED && socket?.isConnected == true

    /**
     * Checks if the device has Bluetooth enabled and supported.
     */
    fun isBluetoothAvailable(): Boolean = bluetoothAdapter != null && bluetoothAdapter.isEnabled

    /**
     * Returns the list of bonded (paired) devices.
     */
    @SuppressLint("MissingPermission")
    fun getBondedDevices(): List<BluetoothDevice> {
        return try {
            bluetoothAdapter?.bondedDevices?.toList() ?: emptyList()
        } catch (e: SecurityException) {
            _errorMessage.value = "Bluetooth permission missing: ${e.message}"
            emptyList()
        } catch (e: Exception) {
            _errorMessage.value = "Failed to query bonded devices: ${e.message}"
            emptyList()
        }
    }

    /**
     * Connects to a target device using either its MAC address (e.g., "00:11:22:33:44:55")
     * or its paired device name (e.g., "ESP32_HAND").
     *
     * @param targetAddressOrName MAC address or paired device name.
     * @param onComplete Optional callback reporting success or failure.
     */
    @SuppressLint("MissingPermission")
    fun connect(targetAddressOrName: String, onComplete: ((Boolean) -> Unit)? = null) {
        connectJob?.cancel()

        if (bluetoothAdapter == null) {
            _errorMessage.value = "Bluetooth is not supported on this device"
            _connectionState.value = BluetoothConnectionState.ERROR
            onComplete?.invoke(false)
            return
        }

        if (!bluetoothAdapter.isEnabled) {
            _errorMessage.value = "Bluetooth is disabled. Please enable Bluetooth."
            _connectionState.value = BluetoothConnectionState.ERROR
            onComplete?.invoke(false)
            return
        }

        _connectionState.value = BluetoothConnectionState.CONNECTING
        _errorMessage.value = null

        connectJob = coroutineScope.launch {
            try {
                // Find device by MAC address or bonded device name
                val device: BluetoothDevice = findDevice(targetAddressOrName)
                    ?: throw IOException("Device not found: '$targetAddressOrName'")

                // Cancel discovery before connecting to prevent slowdown and connection drops
                try {
                    bluetoothAdapter.cancelDiscovery()
                } catch (e: SecurityException) {
                    // Ignored: non-fatal if cancelDiscovery permission is missing
                }

                // Close any existing connection first
                closeConnection()

                // Create RFCOMM socket to SPP UUID
                val rfcommSocket = device.createRfcommSocketToServiceRecord(SPP_UUID)
                socket = rfcommSocket

                // Blocking connect call running on Dispatchers.IO
                rfcommSocket.connect()

                outputStream = rfcommSocket.outputStream
                inputStream = rfcommSocket.inputStream

                _connectedDeviceName.value = try {
                    device.name ?: device.address
                } catch (e: SecurityException) {
                    device.address
                }
                _connectionState.value = BluetoothConnectionState.CONNECTED
                _errorMessage.value = null

                withContext(Dispatchers.Main) {
                    onComplete?.invoke(true)
                }

            } catch (e: SecurityException) {
                val error = "Missing Bluetooth connect permission: ${e.message}"
                _errorMessage.value = error
                _connectionState.value = BluetoothConnectionState.ERROR
                closeConnection()
                withContext(Dispatchers.Main) {
                    onComplete?.invoke(false)
                }
            } catch (e: IOException) {
                val error = "Socket connection failed: ${e.message}"
                _errorMessage.value = error
                _connectionState.value = BluetoothConnectionState.ERROR
                closeConnection()
                withContext(Dispatchers.Main) {
                    onComplete?.invoke(false)
                }
            } catch (e: Exception) {
                val error = "Unexpected error connecting to device: ${e.message}"
                _errorMessage.value = error
                _connectionState.value = BluetoothConnectionState.ERROR
                closeConnection()
                withContext(Dispatchers.Main) {
                    onComplete?.invoke(false)
                }
            }
        }
    }

    /**
     * Resolves a target string to a BluetoothDevice.
     */
    @SuppressLint("MissingPermission")
    private fun findDevice(targetAddressOrName: String): BluetoothDevice? {
        val trimmed = targetAddressOrName.trim()
        // Check if input matches MAC address format (XX:XX:XX:XX:XX:XX)
        if (BluetoothAdapter.checkBluetoothAddress(trimmed)) {
            return bluetoothAdapter?.getRemoteDevice(trimmed)
        }

        // Otherwise search bonded devices by name or address
        val bonded = getBondedDevices()
        return bonded.firstOrNull { device ->
            try {
                device.name.equals(trimmed, ignoreCase = true) || device.address.equals(trimmed, ignoreCase = true)
            } catch (e: SecurityException) {
                device.address.equals(trimmed, ignoreCase = true)
            }
        }
    }

    /**
     * Disconnects from the current Bluetooth device and closes all streams.
     */
    fun disconnect() {
        connectJob?.cancel()
        coroutineScope.launch {
            closeConnection()
            _connectionState.value = BluetoothConnectionState.DISCONNECTED
            _connectedDeviceName.value = null
            _errorMessage.value = null
        }
    }

    /**
     * Sends a single 1-byte Char command (e.g. 'R', 'O', 'A', 'a') to the ESP32.
     *
     * @param command Single ASCII character command.
     * @return True if sent successfully, false otherwise.
     */
    fun sendChar(command: Char): Boolean {
        return sendBytes(byteArrayOf(command.code.toByte()))
    }

    /**
     * Sends a raw ByteArray over the Bluetooth OutputStream.
     *
     * @param bytes Array of bytes to transmit.
     * @return True if sent successfully, false otherwise.
     */
    @Synchronized
    fun sendBytes(bytes: ByteArray): Boolean {
        val stream = outputStream
        if (stream == null || socket?.isConnected != true) {
            _errorMessage.value = "Cannot send data: Not connected to ESP32"
            return false
        }

        return try {
            stream.write(bytes)
            stream.flush()
            true
        } catch (e: IOException) {
            _errorMessage.value = "Write failure: ${e.message}"
            _connectionState.value = BluetoothConnectionState.ERROR
            closeConnection()
            false
        } catch (e: Exception) {
            _errorMessage.value = "Unexpected error sending data: ${e.message}"
            false
        }
    }

    /**
     * Closes the active socket and streams safely.
     */
    private fun closeConnection() {
        try {
            outputStream?.close()
        } catch (e: IOException) {
            // Ignored
        } finally {
            outputStream = null
        }

        try {
            inputStream?.close()
        } catch (e: IOException) {
            // Ignored
        } finally {
            inputStream = null
        }

        try {
            socket?.close()
        } catch (e: IOException) {
            // Ignored
        } finally {
            socket = null
        }
    }
}
