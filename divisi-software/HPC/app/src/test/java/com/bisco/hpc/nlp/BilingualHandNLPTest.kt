package com.bisco.hpc.nlp

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class BilingualHandNLPTest {

    @Test
    fun testWholeHandCommands() {
        // Both Hands Entirely ('O' / 'C')
        assertEquals('O', BilingualHandNLP.parseToCommandChar("buka"))
        assertEquals('C', BilingualHandNLP.parseToCommandChar("tutup"))
        assertEquals('O', BilingualHandNLP.parseToCommandChar("open both"))
        assertEquals('C', BilingualHandNLP.parseToCommandChar("close all"))
        assertEquals('C', BilingualHandNLP.parseToCommandChar("genggam kedua tangan"))
        assertEquals('O', BilingualHandNLP.parseToCommandChar("rentang dua-duanya"))
        assertEquals('C', BilingualHandNLP.parseToCommandChar("tekuk semuanya"))

        // Right Hand Entirely ('R' / 'r')
        assertEquals('R', BilingualHandNLP.parseToCommandChar("buka tangan kanan"))
        assertEquals('r', BilingualHandNLP.parseToCommandChar("tutup tangan kanan"))
        assertEquals('R', BilingualHandNLP.parseToCommandChar("open right"))
        assertEquals('r', BilingualHandNLP.parseToCommandChar("close right hand"))
        assertEquals('r', BilingualHandNLP.parseToCommandChar("genggam kanan"))
        assertEquals('R', BilingualHandNLP.parseToCommandChar("lepas tangan kanan"))

        // Left Hand Entirely ('L' / 'l')
        assertEquals('L', BilingualHandNLP.parseToCommandChar("buka tangan kiri"))
        assertEquals('l', BilingualHandNLP.parseToCommandChar("tutup tangan kiri"))
        assertEquals('L', BilingualHandNLP.parseToCommandChar("open left"))
        assertEquals('l', BilingualHandNLP.parseToCommandChar("close left hand"))
        assertEquals('l', BilingualHandNLP.parseToCommandChar("kepal kiri"))
        assertEquals('L', BilingualHandNLP.parseToCommandChar("luruskan tangan kiri"))
    }

    @Test
    fun testIndividualRightFingers() {
        // Default to Right Hand when side is omitted
        // Thumb (1) -> 'A' / 'a'
        assertEquals('A', BilingualHandNLP.parseToCommandChar("buka jempol"))
        assertEquals('a', BilingualHandNLP.parseToCommandChar("tutup ibu jari"))
        assertEquals('A', BilingualHandNLP.parseToCommandChar("open thumb"))
        assertEquals('a', BilingualHandNLP.parseToCommandChar("close right thumb"))

        // Index (2) -> 'B' / 'b'
        assertEquals('B', BilingualHandNLP.parseToCommandChar("buka telunjuk"))
        assertEquals('b', BilingualHandNLP.parseToCommandChar("tekuk jari telunjuk"))
        assertEquals('B', BilingualHandNLP.parseToCommandChar("open right pointer"))
        assertEquals('b', BilingualHandNLP.parseToCommandChar("grip index"))

        // Middle (3) -> 'C' / 'c'
        assertEquals('C', BilingualHandNLP.parseToCommandChar("buka tengah"))
        assertEquals('c', BilingualHandNLP.parseToCommandChar("tutup tengah"))
        assertEquals('C', BilingualHandNLP.parseToCommandChar("stretch middle"))
        assertEquals('c', BilingualHandNLP.parseToCommandChar("bend right middle"))

        // Ring (4) -> 'D' / 'd'
        assertEquals('D', BilingualHandNLP.parseToCommandChar("buka manis"))
        assertEquals('d', BilingualHandNLP.parseToCommandChar("tutup jari manis"))
        assertEquals('D', BilingualHandNLP.parseToCommandChar("open ring"))
        assertEquals('d', BilingualHandNLP.parseToCommandChar("clench right ring"))

        // Pinky (5) -> 'E' / 'e'
        assertEquals('E', BilingualHandNLP.parseToCommandChar("buka kelingking"))
        assertEquals('e', BilingualHandNLP.parseToCommandChar("tutup kelingking"))
        assertEquals('E', BilingualHandNLP.parseToCommandChar("open right pinky"))
        assertEquals('e', BilingualHandNLP.parseToCommandChar("close little"))
    }

    @Test
    fun testIndividualLeftFingers() {
        // Left Thumb (1) -> 'F' / 'f'
        assertEquals('F', BilingualHandNLP.parseToCommandChar("buka jempol kiri"))
        assertEquals('f', BilingualHandNLP.parseToCommandChar("tutup ibu jari kiri"))
        assertEquals('F', BilingualHandNLP.parseToCommandChar("open left thumb"))
        assertEquals('f', BilingualHandNLP.parseToCommandChar("close left thumb"))

        // Left Index (2) -> 'G' / 'g'
        assertEquals('G', BilingualHandNLP.parseToCommandChar("buka telunjuk kiri"))
        assertEquals('g', BilingualHandNLP.parseToCommandChar("tekuk telunjuk kiri"))
        assertEquals('G', BilingualHandNLP.parseToCommandChar("open left index"))
        assertEquals('g', BilingualHandNLP.parseToCommandChar("close left pointer"))

        // Left Middle (3) -> 'H' / 'h'
        assertEquals('H', BilingualHandNLP.parseToCommandChar("buka tengah kiri"))
        assertEquals('h', BilingualHandNLP.parseToCommandChar("tutup jari tengah kiri"))
        assertEquals('H', BilingualHandNLP.parseToCommandChar("open left middle"))
        assertEquals('h', BilingualHandNLP.parseToCommandChar("bend left middle"))

        // Left Ring (4) -> 'I' / 'i'
        assertEquals('I', BilingualHandNLP.parseToCommandChar("buka manis kiri"))
        assertEquals('i', BilingualHandNLP.parseToCommandChar("tutup jari manis kiri"))
        assertEquals('I', BilingualHandNLP.parseToCommandChar("open left ring"))
        assertEquals('i', BilingualHandNLP.parseToCommandChar("clench left ring"))

        // Left Pinky (5) -> 'J' / 'j'
        assertEquals('J', BilingualHandNLP.parseToCommandChar("buka kelingking kiri"))
        assertEquals('j', BilingualHandNLP.parseToCommandChar("nekuk kelingking kiri"))
        assertEquals('J', BilingualHandNLP.parseToCommandChar("open left pinky"))
        assertEquals('j', BilingualHandNLP.parseToCommandChar("close left little"))
    }

    @Test
    fun testInvalidOrNoIntentCommands() {
        assertNull(BilingualHandNLP.parseToCommandChar(""))
        assertNull(BilingualHandNLP.parseToCommandChar("   "))
        assertNull(BilingualHandNLP.parseToCommandChar("halo selamat pagi"))
        assertNull(BilingualHandNLP.parseToCommandChar("tangan kanan"))
        assertNull(BilingualHandNLP.parseToCommandChar("jempol kiri"))
        assertNull(BilingualHandNLP.parseToCommandChar("test command 123"))
    }
}
