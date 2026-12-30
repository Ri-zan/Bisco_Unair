package com.bisco.hpc.nlp

/**
 * BilingualHandNLP: Natural Language Processing Engine for ESP32 Mechanical Hand.
 *
 * Parses bilingual text commands (Indonesian & English) into a single 1-byte ASCII character
 * protocol sent to the ESP32 microcontroller.
 *
 * Protocol Reference:
 * - Whole Hands (Index 0):
 *     Right Hand: 'R' (Open), 'r' (Close)
 *     Left Hand:  'L' (Open), 'l' (Close)
 *     Both Hands: 'O' (Open), 'C' (Close)
 * - Individual Right Fingers (Index 1-5, Right):
 *     Thumb (1):  'A' (Open), 'a' (Close)
 *     Index (2):  'B' (Open), 'b' (Close)
 *     Middle (3): 'C' (Open), 'c' (Close)
 *     Ring (4):   'D' (Open), 'd' (Close)
 *     Pinky (5):  'E' (Open), 'e' (Close)
 * - Individual Left Fingers (Index 1-5, Left):
 *     Thumb (1):  'F' (Open), 'f' (Close)
 *     Index (2):  'G' (Open), 'g' (Close)
 *     Middle (3): 'H' (Open), 'h' (Close)
 *     Ring (4):   'I' (Open), 'i' (Close)
 *     Pinky (5):  'J' (Open), 'j' (Close)
 */
object BilingualHandNLP {

    // Regex Dictionaries (Bilingual: Indonesian & English)
    private val REGEX_OPEN = Regex(
        "\\b(buka|lepas|rentang|lurus|open|release|stretch)\\b",
        RegexOption.IGNORE_CASE
    )
    private val REGEX_CLOSE = Regex(
        "\\b(tutup|genggam|kepal|tekuk|nekuk|close|grip|clench|fist|bend)\\b",
        RegexOption.IGNORE_CASE
    )
    private val REGEX_RIGHT = Regex(
        "\\b(kanan|right)\\b",
        RegexOption.IGNORE_CASE
    )
    private val REGEX_LEFT = Regex(
        "\\b(kiri|left)\\b",
        RegexOption.IGNORE_CASE
    )
    private val REGEX_BOTH = Regex(
        "\\b(semua|kedua|keduanya|dua-duanya|all|both)\\b",
        RegexOption.IGNORE_CASE
    )
    private val REGEX_THUMB = Regex(
        "\\b(jempol|ibu jari|thumb)\\b",
        RegexOption.IGNORE_CASE
    )
    private val REGEX_INDEX = Regex(
        "\\b(telunjuk|index|pointer)\\b",
        RegexOption.IGNORE_CASE
    )
    private val REGEX_MIDDLE = Regex(
        "\\b(tengah|middle)\\b",
        RegexOption.IGNORE_CASE
    )
    private val REGEX_RING = Regex(
        "\\b(manis|ring)\\b",
        RegexOption.IGNORE_CASE
    )
    private val REGEX_PINKY = Regex(
        "\\b(kelingking|pinky|little)\\b",
        RegexOption.IGNORE_CASE
    )

    /**
     * Parses a raw text voice/typed command into a single protocol command character.
     *
     * @param rawText The raw input sentence (e.g. "buka jempol kanan", "close all", "genggam")
     * @return 1-byte ASCII Char command if intent is recognized, or null otherwise.
     */
    fun parseToCommandChar(rawText: String): Char? {
        // Step 1: Lowercase and trim the rawText
        val text = rawText.lowercase().trim()
        if (text.isEmpty()) return null

        // Step 2: Extract the Intent (Open or Close). If neither, return null.
        val openMatch = REGEX_OPEN.find(text)
        val closeMatch = REGEX_CLOSE.find(text)

        val isOpen = when {
            openMatch != null && closeMatch != null -> openMatch.range.first < closeMatch.range.first
            openMatch != null -> true
            closeMatch != null -> false
            else -> return null
        }

        // Step 3: Extract the Target Arm (Side Slot)
        val hasRight = REGEX_RIGHT.containsMatchIn(text)
        val hasLeft = REGEX_LEFT.containsMatchIn(text)
        val hasBoth = REGEX_BOTH.containsMatchIn(text)

        // Step 4: Extract the Specific Finger (Slot)
        // Thumb = 1, Index = 2, Middle = 3, Ring = 4, Pinky = 5.
        // If no specific finger is mentioned, set finger index to 0 (whole hand).
        val fingerIndex = when {
            REGEX_THUMB.containsMatchIn(text) -> 1
            REGEX_INDEX.containsMatchIn(text) -> 2
            REGEX_MIDDLE.containsMatchIn(text) -> 3
            REGEX_RING.containsMatchIn(text) -> 4
            REGEX_PINKY.containsMatchIn(text) -> 5
            else -> 0
        }

        // Step 5: Mapping to the Communication Protocol (1-Byte Char)
        return if (fingerIndex == 0) {
            // Whole hand command
            // If neither right nor left is mentioned, assume isBoth = true
            val isBoth = hasBoth || (!hasRight && !hasLeft) || (hasRight && hasLeft)
            when {
                isBoth -> if (isOpen) 'O' else 'C'
                hasLeft -> if (isOpen) 'L' else 'l'
                hasRight -> if (isOpen) 'R' else 'r'
                else -> if (isOpen) 'O' else 'C'
            }
        } else {
            // Specific finger command (Index 1-5)
            // Rule: If user specifies a finger but NO side, default to Right Hand.
            val isLeft = hasLeft && !hasRight
            if (isLeft) {
                // Individual Left Fingers: 'F' to 'J' (Open), 'f' to 'j' (Close)
                val base = if (isOpen) 'F' else 'f'
                base + (fingerIndex - 1)
            } else {
                // Individual Right Fingers: 'A' to 'E' (Open), 'a' to 'e' (Close)
                val base = if (isOpen) 'A' else 'a'
                base + (fingerIndex - 1)
            }
        }
    }
}
