package com.parentguard.child.services

import android.app.Notification
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.IBinder
import androidx.core.app.NotificationCompat
import com.parentguard.child.R
import com.parentguard.child.data.repository.PolicyRepository
import com.parentguard.child.data.repository.UsageRepository
import com.parentguard.child.ui.MainActivity
import com.parentguard.shared.models.AppUsage
import com.parentguard.shared.models.Policy
import com.parentguard.shared.utils.Constants
import dagger.hilt.android.AndroidEntryPoint
import kotlinx.coroutines.*
import kotlinx.coroutines.flow.firstOrNull
import timber.log.Timber
import javax.inject.Inject

@AndroidEntryPoint
class MonitoringService : Service() {

    @Inject
    lateinit var policyRepository: PolicyRepository

    @Inject
    lateinit var usageRepository: UsageRepository

    private val serviceScope = CoroutineScope(Dispatchers.Default + SupervisorJob())
    private var monitoringJob: Job? = null
    private var currentPolicy: Policy? = null

    private val usageStatsManager: UsageStatsManager by lazy {
        getSystemService(USAGE_STATS_SERVICE) as UsageStatsManager
    }

    override fun onCreate() {
        super.onCreate()
        Timber.d("MonitoringService created")
        startForeground(Constants.MONITORING_SERVICE_ID, createNotification())
        startMonitoring()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        Timber.d("MonitoringService onStartCommand")
        return START_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        super.onDestroy()
        Timber.d("MonitoringService destroyed")
        monitoringJob?.cancel()
        serviceScope.cancel()
    }

    private fun startMonitoring() {
        monitoringJob = serviceScope.launch {
            // Load current policy
            loadPolicy()

            // Start monitoring loop
            while (isActive) {
                try {
                    // Track app usage
                    trackAppUsage()

                    // Check policy violations
                    checkPolicyViolations()

                    // Delay before next check (5 seconds)
                    delay(Constants.USAGE_STATS_INTERVAL)
                } catch (e: Exception) {
                    Timber.e(e, "Error in monitoring loop")
                }
            }
        }

        // Reload policy periodically
        serviceScope.launch {
            while (isActive) {
                delay(5 * 60 * 1000) // Every 5 minutes
                loadPolicy()
            }
        }
    }

    private suspend fun loadPolicy() {
        try {
            val policy = policyRepository.getDevicePolicy().firstOrNull()
            if (policy != null) {
                currentPolicy = policy
                Timber.d("Policy loaded: ${policy.id}")
            }
        } catch (e: Exception) {
            Timber.e(e, "Failed to load policy")
        }
    }

    private fun trackAppUsage() {
        try {
            val endTime = System.currentTimeMillis()
            val startTime = endTime - Constants.USAGE_STATS_INTERVAL

            val events = usageStatsManager.queryEvents(startTime, endTime)
            val usageMap = mutableMapOf<String, Long>()
            val launchCountMap = mutableMapOf<String, Int>()

            val event = UsageEvents.Event()
            while (events.hasNextEvent()) {
                events.getNextEvent(event)

                when (event.eventType) {
                    UsageEvents.Event.ACTIVITY_RESUMED -> {
                        // App came to foreground
                        launchCountMap[event.packageName] =
                            launchCountMap.getOrDefault(event.packageName, 0) + 1
                    }
                    UsageEvents.Event.ACTIVITY_PAUSED -> {
                        // App went to background (track time)
                    }
                }

                // Accumulate usage time
                if (event.eventType == UsageEvents.Event.ACTIVITY_RESUMED) {
                    val packageName = event.packageName
                    usageMap[packageName] = usageMap.getOrDefault(packageName, 0L) +
                        (endTime - event.timeStamp)
                }
            }

            // Save usage data
            serviceScope.launch {
                usageMap.forEach { (packageName, timeMs) ->
                    usageRepository.recordAppUsage(
                        packageName = packageName,
                        usageTimeMs = timeMs,
                        launchCount = launchCountMap.getOrDefault(packageName, 0)
                    )
                }
            }

        } catch (e: Exception) {
            Timber.e(e, "Failed to track app usage")
        }
    }

    private suspend fun checkPolicyViolations() {
        val policy = currentPolicy ?: return

        try {
            // Get current foreground app
            val foregroundApp = getForegroundApp()
            if (foregroundApp != null) {
                // Check if app is blocked
                if (policy.blockedApps.contains(foregroundApp)) {
                    Timber.d("Blocked app detected: $foregroundApp")
                    enforceAppBlock(foregroundApp)
                    return
                }

                // Check time limits
                val appLimit = policy.appLimits[foregroundApp]
                if (appLimit != null) {
                    val todayUsage = usageRepository.getTodayUsage(foregroundApp)
                    val limitMs = appLimit.dailyLimitMinutes * 60 * 1000L

                    if (todayUsage >= limitMs) {
                        Timber.d("Time limit exceeded for: $foregroundApp")
                        enforceAppBlock(foregroundApp)
                        return
                    }

                    // Send warnings at 15, 5, 1 minute remaining
                    val remainingMs = limitMs - todayUsage
                    val remainingMinutes = remainingMs / (60 * 1000)

                    when (remainingMinutes.toInt()) {
                        Constants.WARNING_TIME_15_MIN,
                        Constants.WARNING_TIME_5_MIN,
                        Constants.WARNING_TIME_1_MIN -> {
                            sendTimeWarning(foregroundApp, remainingMinutes.toInt())
                        }
                    }
                }

                // Check bedtime
                val bedtimeSchedule = policy.bedtimeSchedule
                if (bedtimeSchedule != null && bedtimeSchedule.enabled) {
                    if (isInBedtime(bedtimeSchedule) &&
                        !bedtimeSchedule.allowedApps.contains(foregroundApp)) {
                        Timber.d("Bedtime violation: $foregroundApp")
                        enforceAppBlock(foregroundApp)
                    }
                }
            }
        } catch (e: Exception) {
            Timber.e(e, "Failed to check policy violations")
        }
    }

    private fun getForegroundApp(): String? {
        try {
            val endTime = System.currentTimeMillis()
            val startTime = endTime - 1000 // Last 1 second

            val events = usageStatsManager.queryEvents(startTime, endTime)
            val event = UsageEvents.Event()
            var foregroundApp: String? = null

            while (events.hasNextEvent()) {
                events.getNextEvent(event)
                if (event.eventType == UsageEvents.Event.ACTIVITY_RESUMED) {
                    foregroundApp = event.packageName
                }
            }

            return foregroundApp
        } catch (e: Exception) {
            Timber.e(e, "Failed to get foreground app")
            return null
        }
    }

    private fun enforceAppBlock(packageName: String) {
        // Start enforcement service to block the app
        val intent = Intent(this, EnforcementService::class.java).apply {
            putExtra("blocked_package", packageName)
        }
        startService(intent)
    }

    private fun sendTimeWarning(packageName: String, remainingMinutes: Int) {
        val notificationManager = getSystemService(NotificationManager::class.java)
        val notification = NotificationCompat.Builder(this, Constants.NOTIFICATION_CHANNEL_ALERTS)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle("Time Limit Warning")
            .setContentText("$remainingMinutes minute(s) remaining for $packageName")
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setAutoCancel(true)
            .build()

        notificationManager.notify(packageName.hashCode(), notification)
    }

    private fun isInBedtime(schedule: com.parentguard.shared.models.BedtimeSchedule): Boolean {
        // TODO: Implement bedtime check logic
        return false
    }

    private fun createNotification(): Notification {
        val notificationIntent = Intent(this, MainActivity::class.java)
        val pendingIntent = PendingIntent.getActivity(
            this,
            0,
            notificationIntent,
            PendingIntent.FLAG_IMMUTABLE
        )

        return NotificationCompat.Builder(this, Constants.NOTIFICATION_CHANNEL_MONITORING)
            .setContentTitle("ParentGuard")
            .setContentText("Monitoring is active")
            .setSmallIcon(R.drawable.ic_notification)
            .setContentIntent(pendingIntent)
            .setOngoing(true)
            .build()
    }

    companion object {
        fun start(context: Context) {
            val intent = Intent(context, MonitoringService::class.java)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                context.startForegroundService(intent)
            } else {
                context.startService(intent)
            }
        }

        fun stop(context: Context) {
            val intent = Intent(context, MonitoringService::class.java)
            context.stopService(intent)
        }
    }
}
