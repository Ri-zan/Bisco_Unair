package com.bisco.hpc.ui

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.material3.Button
import androidx.compose.material3.ButtonDefaults
import androidx.compose.material3.Card
import androidx.compose.material3.CardDefaults
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.bisco.hpc.bluetooth.BluetoothConnectionState
import com.bisco.hpc.bluetooth.BluetoothController
import com.bisco.hpc.ui.theme.AshStroke
import com.bisco.hpc.ui.theme.Bone
import com.bisco.hpc.ui.theme.ButtonShape
import com.bisco.hpc.ui.theme.CarbonLift
import com.bisco.hpc.ui.theme.CardShape
import com.bisco.hpc.ui.theme.Chalk
import com.bisco.hpc.ui.theme.GeistFontFamily
import com.bisco.hpc.ui.theme.GeistMonoFontFamily
import com.bisco.hpc.ui.theme.GraphiteMid
import com.bisco.hpc.ui.theme.HPCTheme
import com.bisco.hpc.ui.theme.MetricGreen
import com.bisco.hpc.ui.theme.ObsidianCanvas
import com.bisco.hpc.ui.theme.PaleStone
import com.bisco.hpc.ui.theme.SignalOrange
import com.bisco.hpc.ui.theme.WarmGranite
import com.bisco.hpc.voice.VoiceRecognizerController

// Hardcoded target ESP32 MAC address
const val DEFAULT_ESP32_MAC = "24:6F:28:AA:BB:CC"

/**
 * MainScreen: Final UI Wiring for ESP32 Mechanical Hand Controller.
 *
 * Implements:
 * - Reactive state collection from BluetoothController and VoiceRecognizerController
 * - Top App Bar with live Bluetooth connection indicator & connect/disconnect trigger
 * - Status Metric Tile with 1.dp AshStroke bottom border
 * - Bone Surface Card displaying voice recognition text and parsed command byte
 * - SignalOrange error text
 * - Full-width Chalk button with listening pulse indicator
 * - Bilingual STT Language Toggle (ID / EN)
 * - Strict adherence to DesignApp.md (0dp elevation, dark mode terminal aesthetic)
 */
@Composable
fun MainScreen(
    bluetoothController: BluetoothController? = null,
    voiceController: VoiceRecognizerController? = null
) {
    // Step 2: State Collection from Controllers
    val connectionState by (bluetoothController?.connectionState?.collectAsState()
        ?: remember { mutableStateOf(BluetoothConnectionState.DISCONNECTED) })

    val connectedDeviceName by (bluetoothController?.connectedDeviceName?.collectAsState()
        ?: remember { mutableStateOf<String?>(null) })

    val btErrorMessage by (bluetoothController?.errorMessage?.collectAsState()
        ?: remember { mutableStateOf<String?>(null) })

    val isListening by (voiceController?.isListening?.collectAsState()
        ?: remember { mutableStateOf(false) })

    val spokenText by (voiceController?.spokenText?.collectAsState()
        ?: remember { mutableStateOf("") })

    val lastCommand by (voiceController?.lastCommand?.collectAsState()
        ?: remember { mutableStateOf<Char?>(null) })

    val voiceErrorMessage by (voiceController?.errorMessage?.collectAsState()
        ?: remember { mutableStateOf<String?>(null) })

    val activeError = voiceErrorMessage ?: btErrorMessage

    // Step 1: STT Language selection state (defaults to Indonesian)
    var selectedLanguage by remember { mutableStateOf("id-ID") }

    Scaffold(
        containerColor = ObsidianCanvas,
        topBar = {
            // Step 3: Top App Bar with live Bluetooth indicator dot
            BiscoTopAppBar(
                connectionState = connectionState,
                onConnectClick = {
                    if (connectionState == BluetoothConnectionState.CONNECTED) {
                        bluetoothController?.disconnect()
                    } else if (connectionState != BluetoothConnectionState.CONNECTING) {
                        bluetoothController?.connect(DEFAULT_ESP32_MAC)
                    }
                }
            )
        },
        bottomBar = {
            // Step 2 & 5: Voice Trigger Button & Bilingual Language Selector in Column
            Box(
                modifier = Modifier
                    .fillMaxWidth()
                    .navigationBarsPadding()
                    .padding(horizontal = 24.dp, vertical = 24.dp)
            ) {
                Column(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalAlignment = Alignment.Start
                ) {
                    // Segmented Language Toggle (ID / EN)
                    Row(
                        modifier = Modifier
                            .border(width = 1.dp, color = AshStroke, shape = ButtonShape)
                            .background(color = Color.Transparent, shape = ButtonShape)
                    ) {
                        // ID Button
                        val isIdActive = selectedLanguage == "id-ID"
                        Box(
                            modifier = Modifier
                                .background(
                                    color = if (isIdActive) CarbonLift else Color.Transparent,
                                    shape = ButtonShape
                                )
                                .clickable { selectedLanguage = "id-ID" }
                                .padding(horizontal = 16.dp, vertical = 8.dp),
                            contentAlignment = Alignment.Center
                        ) {
                            Text(
                                text = "ID",
                                fontFamily = GeistMonoFontFamily,
                                fontWeight = FontWeight.Normal,
                                fontSize = 12.sp,
                                lineHeight = 12.sp,
                                letterSpacing = (-0.24).sp,
                                color = if (isIdActive) Bone else WarmGranite
                            )
                        }

                        // EN Button
                        val isEnActive = selectedLanguage == "en-US"
                        Box(
                            modifier = Modifier
                                .background(
                                    color = if (isEnActive) CarbonLift else Color.Transparent,
                                    shape = ButtonShape
                                )
                                .clickable { selectedLanguage = "en-US" }
                                .padding(horizontal = 16.dp, vertical = 8.dp),
                            contentAlignment = Alignment.Center
                        ) {
                            Text(
                                text = "EN",
                                fontFamily = GeistMonoFontFamily,
                                fontWeight = FontWeight.Normal,
                                fontSize = 12.sp,
                                lineHeight = 12.sp,
                                letterSpacing = (-0.24).sp,
                                color = if (isEnActive) Bone else WarmGranite
                            )
                        }
                    }

                    // Spacer between toggle and button
                    Spacer(modifier = Modifier.height(16.dp))

                    // Main Voice Trigger Button
                    Button(
                        onClick = {
                            if (isListening) {
                                voiceController?.stopListening()
                            } else {
                                voiceController?.startListening(selectedLanguage)
                            }
                        },
                        modifier = Modifier
                            .fillMaxWidth()
                            .height(56.dp),
                        shape = ButtonShape, // 3.dp corner radius
                        colors = ButtonDefaults.buttonColors(
                            containerColor = Chalk,
                            contentColor = ObsidianCanvas
                        ),
                        elevation = ButtonDefaults.buttonElevation(
                            defaultElevation = 0.dp,
                            pressedElevation = 0.dp,
                            focusedElevation = 0.dp,
                            hoveredElevation = 0.dp
                        )
                    ) {
                        Row(
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.Center
                        ) {
                            if (isListening) {
                                // SignalOrange pulse circle inside button during listening
                                Canvas(modifier = Modifier.size(8.dp)) {
                                    drawCircle(color = SignalOrange)
                                }
                                Spacer(modifier = Modifier.width(10.dp))
                                Text(
                                    text = "LISTENING...",
                                    fontFamily = GeistMonoFontFamily,
                                    fontSize = 14.sp,
                                    lineHeight = 20.sp,
                                    fontWeight = FontWeight.Normal,
                                    color = ObsidianCanvas
                                )
                            } else {
                                Text(
                                    text = "HOLD TO SPEAK",
                                    fontFamily = GeistMonoFontFamily,
                                    fontSize = 14.sp,
                                    lineHeight = 20.sp,
                                    fontWeight = FontWeight.Normal,
                                    color = ObsidianCanvas
                                )
                            }
                        }
                    }
                }
            }
        }
    ) { innerPadding ->
        // Step 4: Terminal UI Body
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
                .padding(horizontal = 24.dp),
            verticalArrangement = Arrangement.spacedBy(24.dp)
        ) {
            // 1. Status Metric Tile
            StatusMetricTile(
                connectionState = connectionState,
                connectedDeviceName = connectedDeviceName
            )

            // 2. NLP Log Card (Bone surface card with 0dp elevation)
            NlpLogCard(
                spokenText = spokenText,
                lastCommand = lastCommand
            )

            // 3. Error Text
            if (activeError != null) {
                Text(
                    text = "ERR // $activeError",
                    fontFamily = GeistMonoFontFamily,
                    fontSize = 12.sp,
                    lineHeight = 16.sp,
                    letterSpacing = (-0.24).sp,
                    color = SignalOrange,
                    modifier = Modifier.fillMaxWidth()
                )
            }
        }
    }
}

/**
 * Top App Bar Header with title and live Bluetooth status indicator.
 */
@Composable
fun BiscoTopAppBar(
    connectionState: BluetoothConnectionState,
    onConnectClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    Row(
        modifier = modifier
            .fillMaxWidth()
            .statusBarsPadding()
            .background(Color.Transparent)
            .padding(horizontal = 24.dp, vertical = 20.dp),
        horizontalArrangement = Arrangement.SpaceBetween,
        verticalAlignment = Alignment.CenterVertically
    ) {
        // Left-aligned title in Geist Mono, 12.sp, uppercase, Bone
        Text(
            text = "BISCO / MECHANICAL HAND",
            style = MaterialTheme.typography.labelSmall,
            fontFamily = GeistMonoFontFamily,
            fontWeight = FontWeight.Normal,
            fontSize = 12.sp,
            lineHeight = 12.sp,
            letterSpacing = (-0.24).sp,
            color = Bone
        )

        // Right side: Clickable Bluetooth status indicator (MetricGreen if CONNECTED, SignalOrange otherwise)
        Row(
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(8.dp),
            modifier = Modifier
                .clickable(
                    interactionSource = remember { MutableInteractionSource() },
                    indication = null,
                    onClick = onConnectClick
                )
                .padding(4.dp)
        ) {
            val statusColor = if (connectionState == BluetoothConnectionState.CONNECTED) {
                MetricGreen
            } else {
                SignalOrange
            }

            Canvas(modifier = Modifier.size(6.dp)) {
                drawCircle(color = statusColor)
            }
        }
    }
}

/**
 * Status Metric Tile: Transparent column with a 1.dp AshStroke bottom border.
 */
@Composable
fun StatusMetricTile(
    connectionState: BluetoothConnectionState,
    connectedDeviceName: String?,
    modifier: Modifier = Modifier
) {
    Column(
        modifier = modifier
            .fillMaxWidth()
            .drawBehind {
                val strokeWidth = 1.dp.toPx()
                drawLine(
                    color = AshStroke,
                    start = Offset(0f, size.height - strokeWidth / 2),
                    end = Offset(size.width, size.height - strokeWidth / 2),
                    strokeWidth = strokeWidth
                )
            }
            .padding(vertical = 20.dp)
    ) {
        // Eyebrow Label: Geist Mono, 12.sp, PaleStone, uppercase
        Text(
            text = "BLUETOOTH STATUS",
            fontFamily = GeistMonoFontFamily,
            fontWeight = FontWeight.Normal,
            fontSize = 12.sp,
            lineHeight = 12.sp,
            letterSpacing = (-0.24).sp,
            color = PaleStone
        )

        Spacer(modifier = Modifier.height(8.dp))

        // Value: Geist, 36.sp, Bone
        Text(
            text = connectionState.name,
            fontFamily = GeistFontFamily,
            fontWeight = FontWeight.Normal,
            fontSize = 36.sp,
            lineHeight = 40.sp,
            letterSpacing = (-1.12).sp,
            color = Bone
        )

        if (connectedDeviceName != null && connectionState == BluetoothConnectionState.CONNECTED) {
            Spacer(modifier = Modifier.height(4.dp))
            Text(
                text = "LINKED: $connectedDeviceName",
                fontFamily = GeistMonoFontFamily,
                fontWeight = FontWeight.Normal,
                fontSize = 12.sp,
                lineHeight = 12.sp,
                letterSpacing = (-0.24).sp,
                color = WarmGranite
            )
        }
    }
}

/**
 * NLP Log Card: Bone surface card floating on ObsidianCanvas canvas with 0dp elevation.
 */
@Composable
fun NlpLogCard(
    spokenText: String,
    lastCommand: Char?,
    modifier: Modifier = Modifier
) {
    Card(
        modifier = modifier.fillMaxWidth(),
        shape = CardShape, // 10.dp radius
        colors = CardDefaults.cardColors(
            containerColor = Bone,
            contentColor = ObsidianCanvas
        ),
        elevation = CardDefaults.cardElevation(defaultElevation = 0.dp) // Strictly 0.dp elevation
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(20.dp)
        ) {
            // Eyebrow label inside card
            Text(
                text = "VOICE INPUT LOG",
                fontFamily = GeistMonoFontFamily,
                fontWeight = FontWeight.Normal,
                fontSize = 12.sp,
                lineHeight = 12.sp,
                letterSpacing = (-0.24).sp,
                color = GraphiteMid
            )

            Spacer(modifier = Modifier.height(12.dp))

            // User recognized speech text
            Text(
                text = if (spokenText.isNotBlank()) "\"$spokenText\"" else "AWAITING VOICE INPUT...",
                fontFamily = GeistFontFamily,
                fontWeight = FontWeight.Normal,
                fontSize = 16.sp,
                lineHeight = 24.sp,
                letterSpacing = 0.sp,
                color = ObsidianCanvas
            )

            Spacer(modifier = Modifier.height(16.dp))

            // Parsed Command Byte indicator
            Row(
                verticalAlignment = Alignment.CenterVertically,
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                Text(
                    text = "COMMAND CHAR:",
                    fontFamily = GeistMonoFontFamily,
                    fontWeight = FontWeight.Normal,
                    fontSize = 12.sp,
                    lineHeight = 12.sp,
                    letterSpacing = (-0.24).sp,
                    color = GraphiteMid
                )

                Text(
                    text = if (lastCommand != null) "'$lastCommand' (0x${lastCommand.code.toString(16).uppercase()})" else "NONE",
                    fontFamily = GeistMonoFontFamily,
                    fontWeight = FontWeight.Normal,
                    fontSize = 12.sp,
                    lineHeight = 12.sp,
                    letterSpacing = (-0.24).sp,
                    color = ObsidianCanvas
                )
            }
        }
    }
}

@Preview(showBackground = true, backgroundColor = 0xFF101010)
@Composable
fun MainScreenPreview() {
    HPCTheme {
        MainScreen()
    }
}
