package com.parentguard.parent

import android.app.Application
import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import com.google.firebase.FirebaseApp
import com.parentguard.shared.utils.Constants
import dagger.hilt.android.HiltAndroidApp
import timber.log.Timber

@HiltAndroidApp
class ParentApp : Application() {

    override fun onCreate() {
        super.onCreate()

        // Initialize Firebase
        FirebaseApp.initializeApp(this)

        // Initialize Timber for logging
        if (BuildConfig.DEBUG) {
            Timber.plant(Timber.DebugTree())
        }

        // Create notification channels
        createNotificationChannels()
    }

    private fun createNotificationChannels() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val notificationManager = getSystemService(NotificationManager::class.java)

            // Alerts channel
            val alertsChannel = NotificationChannel(
                Constants.NOTIFICATION_CHANNEL_ALERTS,
                "Alerts",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Critical alerts from child devices"
                enableVibration(true)
                enableLights(true)
            }

            // Requests channel
            val requestsChannel = NotificationChannel(
                Constants.NOTIFICATION_CHANNEL_REQUESTS,
                "Requests",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Requests from children"
                enableVibration(true)
            }

            // Geofence channel
            val geofenceChannel = NotificationChannel(
                Constants.NOTIFICATION_CHANNEL_GEOFENCE,
                "Location & Geofence",
                NotificationManager.IMPORTANCE_DEFAULT
            ).apply {
                description = "Geofence and location updates"
            }

            notificationManager.createNotificationChannels(
                listOf(alertsChannel, requestsChannel, geofenceChannel)
            )
        }
    }
}
