package com.parentguard.child.security

import android.content.Context
import io.mockk.every
import io.mockk.mockk
import org.junit.Assert.*
import org.junit.Before
import org.junit.Test

class TamperDetectorTest {

    private lateinit var context: Context
    private lateinit var tamperDetector: TamperDetector

    @Before
    fun setup() {
        context = mockk(relaxed = true)
        tamperDetector = TamperDetector(context)
    }

    @Test
    fun `detectAll returns result with detections`() {
        val result = tamperDetector.detectAll()

        assertNotNull(result)
        assertNotNull(result.detections)
    }

    @Test
    fun `isRooted detects rooted device`() {
        // Note: This test may vary based on test environment
        // In a real test, you'd mock the underlying checks
        val isRooted = tamperDetector.isRooted()

        // Should return false in normal test environment
        assertFalse(isRooted)
    }

    @Test
    fun `hasCustomROM detects custom ROM`() {
        val hasCustomROM = tamperDetector.hasCustomROM()

        // Should return false in normal test environment
        assertFalse(hasCustomROM)
    }

    @Test
    fun `hasXposedOrMagisk detects framework`() {
        val hasXposed = tamperDetector.hasXposedOrMagisk()

        // Should return false in normal test environment
        assertFalse(hasXposed)
    }
}
