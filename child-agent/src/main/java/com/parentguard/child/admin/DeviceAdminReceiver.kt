package com.parentguard.child.admin

import android.app.admin.DeviceAdminReceiver
import android.app.admin.DevicePolicyManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import timber.log.Timber

/**
 * Device Admin Receiver
 *
 * Provides device administration capabilities:
 * - Lock device
 * - Set password policies
 * - Wipe data (emergency only)
 * - Prevent uninstall (when combined with other methods)
 */
class DeviceAdminReceiver : DeviceAdminReceiver() {

    override fun onEnabled(context: Context, intent: Intent) {
        super.onEnabled(context, intent)
        Timber.d("Device Admin enabled")
    }

    override fun onDisabled(context: Context, intent: Intent) {
        super.onDisabled(context, intent)
        Timber.w("Device Admin disabled - protection reduced!")
        // Send alert to parent
    }

    override fun onPasswordChanged(context: Context, intent: Intent) {
        super.onPasswordChanged(context, intent)
        Timber.d("Device password changed")
    }

    override fun onPasswordFailed(context: Context, intent: Intent) {
        super.onPasswordFailed(context, intent)
        Timber.d("Password failed")
    }

    override fun onPasswordSucceeded(context: Context, intent: Intent) {
        super.onPasswordSucceeded(context, intent)
        Timber.d("Password succeeded")
    }

    companion object {
        fun isAdminActive(context: Context): Boolean {
            val dpm = context.getSystemService(Context.DEVICE_POLICY_SERVICE) as DevicePolicyManager
            val componentName = ComponentName(context, DeviceAdminReceiver::class.java)
            return dpm.isAdminActive(componentName)
        }

        fun getDevicePolicyManager(context: Context): DevicePolicyManager {
            return context.getSystemService(Context.DEVICE_POLICY_SERVICE) as DevicePolicyManager
        }

        fun getComponentName(context: Context): ComponentName {
            return ComponentName(context, DeviceAdminReceiver::class.java)
        }

        fun lockDevice(context: Context) {
            if (!isAdminActive(context)) {
                Timber.e("Cannot lock device - admin not active")
                return
            }

            try {
                val dpm = getDevicePolicyManager(context)
                dpm.lockNow()
                Timber.d("Device locked")
            } catch (e: Exception) {
                Timber.e(e, "Failed to lock device")
            }
        }

        fun resetPassword(context: Context, password: String) {
            if (!isAdminActive(context)) {
                Timber.e("Cannot reset password - admin not active")
                return
            }

            try {
                val dpm = getDevicePolicyManager(context)
                val componentName = getComponentName(context)

                // Note: resetPassword is deprecated in API 26+
                // For newer APIs, use setPasswordQuality and similar methods
                if (android.os.Build.VERSION.SDK_INT < android.os.Build.VERSION_CODES.O) {
                    @Suppress("DEPRECATION")
                    dpm.resetPassword(password, 0)
                    Timber.d("Password reset")
                } else {
                    Timber.w("resetPassword not available on API 26+")
                }
            } catch (e: Exception) {
                Timber.e(e, "Failed to reset password")
            }
        }

        fun wipeData(context: Context, reason: String = "Emergency wipe") {
            if (!isAdminActive(context)) {
                Timber.e("Cannot wipe data - admin not active")
                return
            }

            try {
                val dpm = getDevicePolicyManager(context)
                // WARNING: This will erase all data!
                // Only use in extreme circumstances
                Timber.w("Initiating device wipe: $reason")
                dpm.wipeData(0)
            } catch (e: Exception) {
                Timber.e(e, "Failed to wipe device")
            }
        }
    }
}
