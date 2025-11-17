package com.parentguard.child.accessibility

import android.accessibilityservice.AccessibilityService
import android.accessibilityservice.AccessibilityServiceInfo
import android.view.accessibility.AccessibilityEvent
import timber.log.Timber

/**
 * Monitoring Accessibility Service
 *
 * CRITICAL COMPLIANCE NOTE:
 * Google Play Store has STRICT policies on Accessibility Services.
 * Only use this if:
 * 1. You have a strong justification for accessibility use
 * 2. You clearly disclose what data is collected
 * 3. The service is designed to help users with disabilities
 *
 * For parental controls, consider using:
 * - UsageStatsManager (preferred)
 * - Android Enterprise / Work Profile
 * - Samsung Knox
 *
 * Accessibility Service should be LAST RESORT and may require
 * special approval from Google Play Store review team.
 */
class MonitoringAccessibilityService : AccessibilityService() {

    private var currentPackage: String? = null
    private var lastEventTime: Long = 0

    override fun onServiceConnected() {
        super.onServiceConnected()
        Timber.d("Accessibility Service connected")

        val info = AccessibilityServiceInfo().apply {
            // Configure to receive window state changes
            eventTypes = AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED or
                        AccessibilityEvent.TYPE_VIEW_CLICKED

            // Only monitor specific packages if needed (less intrusive)
            // packageNames = arrayOf("com.example.app")

            feedbackType = AccessibilityServiceInfo.FEEDBACK_GENERIC
            flags = AccessibilityServiceInfo.FLAG_INCLUDE_NOT_IMPORTANT_VIEWS or
                    AccessibilityServiceInfo.FLAG_REPORT_VIEW_IDS

            // Don't retrieve window content unless absolutely necessary
            flags = flags and AccessibilityServiceInfo.FLAG_RETRIEVE_INTERACTIVE_WINDOWS.inv()
        }

        serviceInfo = info
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null) return

        try {
            when (event.eventType) {
                AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED -> {
                    handleWindowStateChanged(event)
                }
                AccessibilityEvent.TYPE_VIEW_CLICKED -> {
                    // Optional: Track specific interactions
                    // Be very careful with privacy here
                }
            }
        } catch (e: Exception) {
            Timber.e(e, "Error handling accessibility event")
        }
    }

    private fun handleWindowStateChanged(event: AccessibilityEvent) {
        val packageName = event.packageName?.toString() ?: return
        val now = System.currentTimeMillis()

        // Avoid processing same package too frequently
        if (packageName == currentPackage && now - lastEventTime < 1000) {
            return
        }

        currentPackage = packageName
        lastEventTime = now

        // Log app switch (minimal data collection)
        Timber.d("App switched to: $packageName")

        // Send to monitoring service
        // This should be minimal and privacy-respecting
        // DO NOT collect text content, passwords, or sensitive data
    }

    override fun onInterrupt() {
        Timber.d("Accessibility Service interrupted")
    }

    override fun onDestroy() {
        super.onDestroy()
        Timber.d("Accessibility Service destroyed")
    }

    companion object {
        /**
         * Check if accessibility service is enabled
         */
        fun isEnabled(context: android.content.Context): Boolean {
            val accessibilityEnabled = android.provider.Settings.Secure.getInt(
                context.contentResolver,
                android.provider.Settings.Secure.ACCESSIBILITY_ENABLED,
                0
            )

            if (accessibilityEnabled == 0) {
                return false
            }

            val service = "${context.packageName}/${MonitoringAccessibilityService::class.java.canonicalName}"
            val enabledServices = android.provider.Settings.Secure.getString(
                context.contentResolver,
                android.provider.Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
            )

            return enabledServices?.contains(service) == true
        }
    }
}
