package com.parentguard.child.security

import android.content.Context
import android.os.Build
import android.provider.Settings
import com.scottyab.rootbeer.RootBeer
import timber.log.Timber
import java.io.File

/**
 * Tamper Detector - Detects various tampering attempts
 *
 * Detection methods:
 * 1. Root detection (multiple heuristics)
 * 2. Custom ROM detection
 * 3. Xposed/Magisk detection
 * 4. Time manipulation
 * 5. VPN interference
 * 6. ADB connection
 * 7. Mock location
 */
class TamperDetector(private val context: Context) {

    private val rootBeer = RootBeer(context)

    fun detectAll(): TamperResult {
        val detections = mutableListOf<TamperType>()

        if (isRooted()) {
            detections.add(TamperType.ROOTED)
        }

        if (hasCustomROM()) {
            detections.add(TamperType.CUSTOM_ROM)
        }

        if (hasXposedOrMagisk()) {
            detections.add(TamperType.XPOSED_MAGISK)
        }

        if (isTimeManipulated()) {
            detections.add(TamperType.TIME_MANIPULATION)
        }

        if (hasActiveVPN()) {
            detections.add(TamperType.VPN_DETECTED)
        }

        if (isADBEnabled()) {
            detections.add(TamperType.ADB_ENABLED)
        }

        if (hasMockLocation()) {
            detections.add(TamperType.MOCK_LOCATION)
        }

        return TamperResult(
            isTampered = detections.isNotEmpty(),
            detections = detections
        )
    }

    /**
     * Root detection using multiple methods
     */
    fun isRooted(): Boolean {
        try {
            // Method 1: Using RootBeer library (comprehensive)
            if (rootBeer.isRooted) {
                Timber.w("Root detected by RootBeer")
                return true
            }

            // Method 2: Check for su binary
            val paths = arrayOf(
                "/system/app/Superuser.apk",
                "/sbin/su",
                "/system/bin/su",
                "/system/xbin/su",
                "/data/local/xbin/su",
                "/data/local/bin/su",
                "/system/sd/xbin/su",
                "/system/bin/failsafe/su",
                "/data/local/su",
                "/su/bin/su"
            )

            for (path in paths) {
                if (File(path).exists()) {
                    Timber.w("Root detected: su binary found at $path")
                    return true
                }
            }

            // Method 3: Check for root management apps
            val rootApps = arrayOf(
                "com.noshufou.android.su",
                "com.noshufou.android.su.elite",
                "eu.chainfire.supersu",
                "com.koushikdutta.superuser",
                "com.thirdparty.superuser",
                "com.yellowes.su",
                "com.topjohnwu.magisk"
            )

            val pm = context.packageManager
            for (packageName in rootApps) {
                try {
                    pm.getPackageInfo(packageName, 0)
                    Timber.w("Root detected: root app found: $packageName")
                    return true
                } catch (e: Exception) {
                    // App not found, continue
                }
            }

            // Method 4: Check build tags
            val buildTags = Build.TAGS
            if (buildTags != null && buildTags.contains("test-keys")) {
                Timber.w("Root detected: test-keys in build tags")
                return true
            }

            return false
        } catch (e: Exception) {
            Timber.e(e, "Error during root detection")
            return false
        }
    }

    /**
     * Detect custom ROM
     */
    fun hasCustomROM(): Boolean {
        try {
            val buildDisplay = Build.DISPLAY
            val buildProduct = Build.PRODUCT
            val buildFingerprint = Build.FINGERPRINT

            val customROMIndicators = listOf(
                "lineage",
                "cyanogen",
                "mokee",
                "paranoid",
                "resurrection",
                "carbon",
                "aokp",
                "slim"
            )

            val allBuildInfo = "$buildDisplay $buildProduct $buildFingerprint".lowercase()

            for (indicator in customROMIndicators) {
                if (allBuildInfo.contains(indicator)) {
                    Timber.w("Custom ROM detected: $indicator")
                    return true
                }
            }

            return false
        } catch (e: Exception) {
            Timber.e(e, "Error detecting custom ROM")
            return false
        }
    }

    /**
     * Detect Xposed or Magisk
     */
    fun hasXposedOrMagisk(): Boolean {
        try {
            // Check for Xposed
            val xposedPackages = arrayOf(
                "de.robv.android.xposed.installer",
                "com.rovo89.xposed"
            )

            val pm = context.packageManager
            for (packageName in xposedPackages) {
                try {
                    pm.getPackageInfo(packageName, 0)
                    Timber.w("Xposed detected: $packageName")
                    return true
                } catch (e: Exception) {
                    // Not found, continue
                }
            }

            // Check for Magisk
            if (File("/sbin/.magisk").exists() ||
                File("/system/xbin/magisk").exists()) {
                Timber.w("Magisk detected")
                return true
            }

            // Check Magisk Hide
            try {
                pm.getPackageInfo("com.topjohnwu.magisk", 0)
                Timber.w("Magisk app detected")
                return true
            } catch (e: Exception) {
                // Not found
            }

            return false
        } catch (e: Exception) {
            Timber.e(e, "Error detecting Xposed/Magisk")
            return false
        }
    }

    /**
     * Detect time manipulation
     */
    fun isTimeManipulated(): Boolean {
        try {
            val isAutoTimeEnabled = Settings.Global.getInt(
                context.contentResolver,
                Settings.Global.AUTO_TIME,
                0
            ) == 1

            if (!isAutoTimeEnabled) {
                // User can manually set time
                Timber.w("Auto time is disabled - time manipulation possible")
                return true
            }

            // Check if system time differs significantly from network time
            // This would require a network call to time server
            // For now, just check if auto-time is disabled

            return false
        } catch (e: Exception) {
            Timber.e(e, "Error detecting time manipulation")
            return false
        }
    }

    /**
     * Detect active VPN (could be used to bypass DNS filtering)
     */
    fun hasActiveVPN(): Boolean {
        try {
            val connectivityManager = context.getSystemService(Context.CONNECTIVITY_SERVICE)
                as android.net.ConnectivityManager

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                val activeNetwork = connectivityManager.activeNetwork
                val caps = connectivityManager.getNetworkCapabilities(activeNetwork)

                if (caps?.hasTransport(android.net.NetworkCapabilities.TRANSPORT_VPN) == true) {
                    Timber.w("VPN detected")
                    return true
                }
            }

            return false
        } catch (e: Exception) {
            Timber.e(e, "Error detecting VPN")
            return false
        }
    }

    /**
     * Check if ADB is enabled (debugging)
     */
    fun isADBEnabled(): Boolean {
        try {
            val adbEnabled = Settings.Global.getInt(
                context.contentResolver,
                Settings.Global.ADB_ENABLED,
                0
            ) == 1

            if (adbEnabled) {
                Timber.w("ADB is enabled")
            }

            return adbEnabled
        } catch (e: Exception) {
            Timber.e(e, "Error checking ADB status")
            return false
        }
    }

    /**
     * Detect mock location (for location spoofing)
     */
    fun hasMockLocation(): Boolean {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                val mockLocation = Settings.Secure.getInt(
                    context.contentResolver,
                    "mock_location",
                    0
                ) == 1

                if (mockLocation) {
                    Timber.w("Mock location detected")
                    return true
                }
            }

            return false
        } catch (e: Exception) {
            Timber.e(e, "Error detecting mock location")
            return false
        }
    }
}

data class TamperResult(
    val isTampered: Boolean,
    val detections: List<TamperType>
)

enum class TamperType {
    ROOTED,
    CUSTOM_ROM,
    XPOSED_MAGISK,
    TIME_MANIPULATION,
    VPN_DETECTED,
    ADB_ENABLED,
    MOCK_LOCATION
}
