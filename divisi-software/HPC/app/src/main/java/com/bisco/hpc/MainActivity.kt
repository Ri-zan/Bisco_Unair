package com.bisco.hpc

import android.Manifest
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.activity.result.contract.ActivityResultContracts
import androidx.core.content.ContextCompat
import com.bisco.hpc.bluetooth.BluetoothController
import com.bisco.hpc.ui.MainScreen
import com.bisco.hpc.ui.theme.HPCTheme
import com.bisco.hpc.voice.VoiceRecognizerController

class MainActivity : ComponentActivity() {

    private lateinit var bluetoothController: BluetoothController
    private lateinit var voiceController: VoiceRecognizerController

    // Standard runtime permissions launcher
    private val permissionLauncher = registerForActivityResult(
        ActivityResultContracts.RequestMultiplePermissions()
    ) { _ ->
        // Permissions granted/denied callback
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()

        // Instantiate controllers for Bluetooth Classic and Voice Recognition
        bluetoothController = BluetoothController(applicationContext)
        voiceController = VoiceRecognizerController(applicationContext, bluetoothController)

        // Request runtime permissions for voice recording and bluetooth connection
        requestAppPermissions()

        setContent {
            HPCTheme {
                MainScreen(
                    bluetoothController = bluetoothController,
                    voiceController = voiceController
                )
            }
        }
    }

    private fun requestAppPermissions() {
        val permissions = mutableListOf(
            Manifest.permission.RECORD_AUDIO
        )

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            permissions.add(Manifest.permission.BLUETOOTH_CONNECT)
            permissions.add(Manifest.permission.BLUETOOTH_SCAN)
        } else {
            permissions.add(Manifest.permission.BLUETOOTH)
            permissions.add(Manifest.permission.BLUETOOTH_ADMIN)
        }

        val needed = permissions.filter {
            ContextCompat.checkSelfPermission(this, it) != PackageManager.PERMISSION_GRANTED
        }

        if (needed.isNotEmpty()) {
            permissionLauncher.launch(needed.toTypedArray())
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        bluetoothController.disconnect()
        voiceController.destroy()
    }
}
