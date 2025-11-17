package com.parentguard.child

import android.app.Application
import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import androidx.work.*
import com.google.firebase.FirebaseApp
import com.parentguard.child.services.MonitoringService
import com.parentguard.child.workers.PolicySyncWorker
import com.parentguard.child.workers.UsageReportWorker
import com.parentguard.shared.utils.Constants
import dagger.hilt.android.HiltAndroidApp
import timber.log.Timber
import java.util.concurrent.TimeUnit

@HiltAndroidApp
class ChildApp : Application(), Configuration.Provider {

    override fun onCreate() {
        super.onCreate()

        // Initialize Firebase
        FirebaseApp.initializeApp(this)

        // Initialize Timber
        if (BuildConfig.DEBUG) {
            Timber.plant(Timber.DebugTree())
        }

        // Create notification channels
        createNotificationChannels()

        // Schedule periodic work
        schedulePeriodicWork()

        // Start monitoring service if device is paired
        startMonitoringIfPaired()
    }

    override fun getWorkManagerConfiguration(): Configuration {
        return Configuration.Builder()
            .setMinimumLoggingLevel(if (BuildConfig.DEBUG) android.util.Log.DEBUG else android.util.Log.ERROR)
            .build()
    }

    private fun createNotificationChannels() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val notificationManager = getSystemService(NotificationManager::class.java)

            // Monitoring channel (persistent)
            val monitoringChannel = NotificationChannel(
                Constants.NOTIFICATION_CHANNEL_MONITORING,
                "Monitoring Service",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "ParentGuard monitoring service"
                setShowBadge(false)
            }

            // Alerts channel
            val alertsChannel = NotificationChannel(
                Constants.NOTIFICATION_CHANNEL_ALERTS,
                "Alerts",
                NotificationManager.IMPORTANCE_HIGH
            ).apply {
                description = "Important alerts and notifications"
                enableVibration(true)
            }

            // Location channel
            val locationChannel = NotificationChannel(
                Constants.NOTIFICATION_CHANNEL_LOCATION,
                "Location Tracking",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Location tracking service"
                setShowBadge(false)
            }

            notificationManager.createNotificationChannels(
                listOf(monitoringChannel, alertsChannel, locationChannel)
            )
        }
    }

    private fun schedulePeriodicWork() {
        val workManager = WorkManager.getInstance(this)

        // Policy sync worker (every 15 minutes)
        val policySyncRequest = PeriodicWorkRequestBuilder<PolicySyncWorker>(
            Constants.WORK_SYNC_INTERVAL_MINUTES,
            TimeUnit.MINUTES
        )
            .setConstraints(
                Constraints.Builder()
                    .setRequiredNetworkType(NetworkType.CONNECTED)
                    .build()
            )
            .setBackoffCriteria(
                BackoffPolicy.EXPONENTIAL,
                WorkRequest.MIN_BACKOFF_MILLIS,
                TimeUnit.MILLISECONDS
            )
            .build()

        workManager.enqueueUniquePeriodicWork(
            Constants.WORK_SYNC_POLICY,
            ExistingPeriodicWorkPolicy.KEEP,
            policySyncRequest
        )

        // Usage report worker (every 15 minutes)
        val usageReportRequest = PeriodicWorkRequestBuilder<UsageReportWorker>(
            Constants.WORK_SYNC_INTERVAL_MINUTES,
            TimeUnit.MINUTES
        )
            .setConstraints(
                Constraints.Builder()
                    .setRequiredNetworkType(NetworkType.CONNECTED)
                    .build()
            )
            .setBackoffCriteria(
                BackoffPolicy.EXPONENTIAL,
                WorkRequest.MIN_BACKOFF_MILLIS,
                TimeUnit.MILLISECONDS
            )
            .build()

        workManager.enqueueUniquePeriodicWork(
            Constants.WORK_REPORT_USAGE,
            ExistingPeriodicWorkPolicy.KEEP,
            usageReportRequest
        )
    }

    private fun startMonitoringIfPaired() {
        // Check if device is paired (has device ID stored)
        val prefs = getSharedPreferences("child_prefs", MODE_PRIVATE)
        val deviceId = prefs.getString("device_id", null)

        if (deviceId != null) {
            // Start monitoring service
            MonitoringService.start(this)
        }
    }
}
