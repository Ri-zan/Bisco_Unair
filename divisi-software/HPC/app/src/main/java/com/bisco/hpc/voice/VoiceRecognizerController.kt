package com.bisco.hpc.voice

import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import com.bisco.hpc.bluetooth.BluetoothController
import com.bisco.hpc.nlp.BilingualHandNLP
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow

/**
 * VoiceRecognizerController: Wraps Android's native SpeechRecognizer.
 *
 * Responsibilities:
 * - Initializes SpeechRecognizer and implements RecognitionListener.
 * - Starts listening with EXTRA_PREFER_OFFLINE enabled to minimize latency.
 * - Automatically passes recognized text to BilingualHandNLP.parseToCommandChar().
 * - If a valid command Char is extracted, dispatches it immediately to BluetoothController.
 * - Exposes reactive StateFlows for UI status, transcribed text, command, and RMS level.
 * - Comprehensive error handling for STT failures.
 */
class VoiceRecognizerController(
    private val context: Context,
    private val bluetoothController: BluetoothController? = null
) : RecognitionListener {

    private val mainHandler = Handler(Looper.getMainLooper())
    private var speechRecognizer: SpeechRecognizer? = null

    // Reactive StateFlows for UI observation
    private val _isListening = MutableStateFlow(false)
    val isListening: StateFlow<Boolean> = _isListening.asStateFlow()

    private val _spokenText = MutableStateFlow("")
    val spokenText: StateFlow<String> = _spokenText.asStateFlow()

    private val _lastCommand = MutableStateFlow<Char?>(null)
    val lastCommand: StateFlow<Char?> = _lastCommand.asStateFlow()

    private val _rmsDb = MutableStateFlow(0f)
    val rmsDb: StateFlow<Float> = _rmsDb.asStateFlow()

    private val _errorMessage = MutableStateFlow<String?>(null)
    val errorMessage: StateFlow<String?> = _errorMessage.asStateFlow()

    init {
        mainHandler.post {
            initializeRecognizer()
        }
    }

    /**
     * Initializes the SpeechRecognizer on the main thread.
     */
    private fun initializeRecognizer() {
        if (!SpeechRecognizer.isRecognitionAvailable(context)) {
            _errorMessage.value = "Speech recognition is not available on this device"
            return
        }

        try {
            destroyRecognizer()
            speechRecognizer = SpeechRecognizer.createSpeechRecognizer(context).apply {
                setRecognitionListener(this@VoiceRecognizerController)
            }
        } catch (e: Exception) {
            _errorMessage.value = "Failed to initialize SpeechRecognizer: ${e.message}"
        }
    }

    /**
     * Starts voice recognition.
     * Includes EXTRA_PREFER_OFFLINE = true to enforce on-device low-latency inference.
     *
     * @param language Optional locale tag (e.g., "id-ID" or "en-US").
     */
    fun startListening(language: String? = null) {
        mainHandler.post {
            try {
                if (speechRecognizer == null) {
                    initializeRecognizer()
                }

                _errorMessage.value = null
                _lastCommand.value = null

                val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
                    putExtra(
                        RecognizerIntent.EXTRA_LANGUAGE_MODEL,
                        RecognizerIntent.LANGUAGE_MODEL_FREE_FORM
                    )
                    // Explicit requirement: Set EXTRA_PREFER_OFFLINE to true to minimize latency
                    putExtra(RecognizerIntent.EXTRA_PREFER_OFFLINE, true)
                    putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, true)
                    putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 3)

                    if (language != null) {
                        putExtra(RecognizerIntent.EXTRA_LANGUAGE, language)
                    }
                }

                speechRecognizer?.startListening(intent)
                _isListening.value = true

            } catch (e: SecurityException) {
                _isListening.value = false
                _errorMessage.value = "Missing RECORD_AUDIO permission: ${e.message}"
            } catch (e: Exception) {
                _isListening.value = false
                _errorMessage.value = "Could not start voice recognition: ${e.message}"
            }
        }
    }

    /**
     * Stops listening and waits for final recognition results.
     */
    fun stopListening() {
        mainHandler.post {
            try {
                speechRecognizer?.stopListening()
            } catch (e: Exception) {
                _errorMessage.value = "Error stopping voice recognition: ${e.message}"
            }
        }
    }

    /**
     * Cancels the active recognition session without returning results.
     */
    fun cancel() {
        mainHandler.post {
            try {
                speechRecognizer?.cancel()
                _isListening.value = false
                _rmsDb.value = 0f
            } catch (e: Exception) {
                // Ignored
            }
        }
    }

    /**
     * Releases SpeechRecognizer resources.
     */
    fun destroy() {
        mainHandler.post {
            destroyRecognizer()
        }
    }

    private fun destroyRecognizer() {
        try {
            speechRecognizer?.destroy()
        } catch (e: Exception) {
            // Ignored
        } finally {
            speechRecognizer = null
            _isListening.value = false
        }
    }

    // =========================================================================
    // RecognitionListener Callbacks
    // =========================================================================

    override fun onReadyForSpeech(params: Bundle?) {
        _isListening.value = true
        _errorMessage.value = null
    }

    override fun onBeginningOfSpeech() {
        _isListening.value = true
    }

    override fun onRmsChanged(rmsdB: Float) {
        _rmsDb.value = rmsdB
    }

    override fun onBufferReceived(buffer: ByteArray?) {
        // Raw audio buffer callback (optional)
    }

    override fun onEndOfSpeech() {
        _isListening.value = false
    }

    override fun onError(error: Int) {
        _isListening.value = false
        _rmsDb.value = 0f

        val message = when (error) {
            SpeechRecognizer.ERROR_AUDIO -> "Audio recording error"
            SpeechRecognizer.ERROR_CLIENT -> "Client-side error"
            SpeechRecognizer.ERROR_INSUFFICIENT_PERMISSIONS -> "RECORD_AUDIO permission missing"
            SpeechRecognizer.ERROR_NETWORK -> "Network error"
            SpeechRecognizer.ERROR_NETWORK_TIMEOUT -> "Network timeout"
            SpeechRecognizer.ERROR_NO_MATCH -> "No command match recognized"
            SpeechRecognizer.ERROR_RECOGNIZER_BUSY -> "Recognition service busy"
            SpeechRecognizer.ERROR_SERVER -> "Recognition server error"
            SpeechRecognizer.ERROR_SPEECH_TIMEOUT -> "No speech input detected"
            else -> "Speech recognition error code: $error"
        }

        _errorMessage.value = message
    }

    override fun onResults(results: Bundle?) {
        _isListening.value = false
        _rmsDb.value = 0f

        try {
            val matches = results?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
            val spoken = matches?.firstOrNull()?.trim() ?: ""
            _spokenText.value = spoken

            if (spoken.isNotEmpty()) {
                // Pass recognized text directly to the BilingualHandNLP engine
                val commandChar = BilingualHandNLP.parseToCommandChar(spoken)
                _lastCommand.value = commandChar

                // If a valid Char is returned from NLP, pass it directly to BluetoothManager
                if (commandChar != null) {
                    bluetoothController?.sendChar(commandChar)
                }
            }
        } catch (e: Exception) {
            _errorMessage.value = "Error parsing NLP speech result: ${e.message}"
        }
    }

    override fun onPartialResults(partialResults: Bundle?) {
        val matches = partialResults?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
        val partial = matches?.firstOrNull()
        if (!partial.isNullOrBlank()) {
            _spokenText.value = partial
        }
    }

    override fun onEvent(eventType: Int, params: Bundle?) {
        // SpeechRecognizer event callback (optional)
    }
}
