package com.parentguard.child.services

import android.app.Service
import android.content.Context
import android.content.Intent
import android.graphics.PixelFormat
import android.os.Build
import android.os.IBinder
import android.view.Gravity
import android.view.LayoutInflater
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.TextView
import com.parentguard.child.R
import timber.log.Timber

/**
 * Enforcement Service - Displays overlay when app is blocked
 *
 * IMPORTANT: This requires SYSTEM_ALERT_WINDOW permission
 * Alternative: Use Android Enterprise/Work Profile for better enforcement
 */
class EnforcementService : Service() {

    private var windowManager: WindowManager? = null
    private var overlayView: View? = null
    private var blockedPackage: String? = null

    override fun onCreate() {
        super.onCreate()
        windowManager = getSystemService(Context.WINDOW_SERVICE) as WindowManager
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        blockedPackage = intent?.getStringExtra("blocked_package")

        if (blockedPackage != null) {
            showBlockOverlay(blockedPackage!!)
        }

        return START_NOT_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun showBlockOverlay(packageName: String) {
        try {
            // Remove existing overlay if present
            removeOverlay()

            val layoutFlag = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
            } else {
                @Suppress("DEPRECATION")
                WindowManager.LayoutParams.TYPE_PHONE
            }

            val params = WindowManager.LayoutParams(
                WindowManager.LayoutParams.MATCH_PARENT,
                WindowManager.LayoutParams.MATCH_PARENT,
                layoutFlag,
                WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                    WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                    WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
                PixelFormat.TRANSLUCENT
            )

            params.gravity = Gravity.CENTER

            overlayView = LayoutInflater.from(this).inflate(R.layout.overlay_app_blocked, null)

            // Set up UI
            val messageText = overlayView?.findViewById<TextView>(R.id.blocked_message)
            messageText?.text = "This app is blocked by parental controls"

            val requestButton = overlayView?.findViewById<Button>(R.id.request_access_button)
            requestButton?.setOnClickListener {
                // TODO: Send request to parent
                removeOverlay()
                stopSelf()
            }

            val goHomeButton = overlayView?.findViewById<Button>(R.id.go_home_button)
            goHomeButton?.setOnClickListener {
                goToHomeScreen()
                removeOverlay()
                stopSelf()
            }

            windowManager?.addView(overlayView, params)

            // Force go to home after 3 seconds
            overlayView?.postDelayed({
                goToHomeScreen()
                removeOverlay()
                stopSelf()
            }, 3000)

        } catch (e: Exception) {
            Timber.e(e, "Failed to show block overlay")
            stopSelf()
        }
    }

    private fun removeOverlay() {
        try {
            if (overlayView != null) {
                windowManager?.removeView(overlayView)
                overlayView = null
            }
        } catch (e: Exception) {
            Timber.e(e, "Failed to remove overlay")
        }
    }

    private fun goToHomeScreen() {
        val homeIntent = Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_HOME)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK
        }
        startActivity(homeIntent)
    }

    override fun onDestroy() {
        super.onDestroy()
        removeOverlay()
    }
}
