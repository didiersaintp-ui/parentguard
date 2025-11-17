package com.parentguard.shared.utils

object Constants {
    // API
    const val API_VERSION = "v1"
    const val API_TIMEOUT = 30000L

    // Notifications
    const val NOTIFICATION_CHANNEL_ALERTS = "alerts"
    const val NOTIFICATION_CHANNEL_REQUESTS = "requests"
    const val NOTIFICATION_CHANNEL_MONITORING = "monitoring"
    const val NOTIFICATION_CHANNEL_LOCATION = "location"
    const val NOTIFICATION_CHANNEL_GEOFENCE = "geofence"

    // Services
    const val MONITORING_SERVICE_ID = 1001
    const val LOCATION_SERVICE_ID = 1002
    const val ENFORCEMENT_SERVICE_ID = 1003

    // WorkManager
    const val WORK_SYNC_POLICY = "sync_policy"
    const val WORK_REPORT_USAGE = "report_usage"
    const val WORK_UPDATE_LOCATION = "update_location"
    const val WORK_SYNC_INTERVAL_MINUTES = 15L

    // Permissions
    const val REQUEST_CODE_USAGE_STATS = 1000
    const val REQUEST_CODE_ACCESSIBILITY = 1001
    const val REQUEST_CODE_DEVICE_ADMIN = 1002
    const val REQUEST_CODE_LOCATION = 1003
    const val REQUEST_CODE_OVERLAY = 1004
    const val REQUEST_CODE_NOTIFICATIONS = 1005

    // Intent actions
    const val ACTION_POLICY_UPDATED = "com.parentguard.ACTION_POLICY_UPDATED"
    const val ACTION_REQUEST_APPROVED = "com.parentguard.ACTION_REQUEST_APPROVED"
    const val ACTION_REQUEST_REJECTED = "com.parentguard.ACTION_REQUEST_REJECTED"
    const val ACTION_SOS = "com.parentguard.ACTION_SOS"
    const val ACTION_GEOFENCE_ENTER = "com.parentguard.ACTION_GEOFENCE_ENTER"
    const val ACTION_GEOFENCE_EXIT = "com.parentguard.ACTION_GEOFENCE_EXIT"

    // Intent extras
    const val EXTRA_POLICY = "extra_policy"
    const val EXTRA_REQUEST_ID = "extra_request_id"
    const val EXTRA_CHILD_ID = "extra_child_id"
    const val EXTRA_DEVICE_ID = "extra_device_id"
    const val EXTRA_GEOFENCE_ID = "extra_geofence_id"

    // Time
    const val MILLIS_IN_SECOND = 1000L
    const val MILLIS_IN_MINUTE = 60000L
    const val MILLIS_IN_HOUR = 3600000L
    const val MILLIS_IN_DAY = 86400000L

    // Usage stats
    const val USAGE_STATS_INTERVAL = 5 * MILLIS_IN_MINUTE
    const val USAGE_REPORT_INTERVAL = 15 * MILLIS_IN_MINUTE

    // Location
    const val LOCATION_UPDATE_INTERVAL = 10 * MILLIS_IN_MINUTE
    const val LOCATION_FASTEST_INTERVAL = 5 * MILLIS_IN_MINUTE
    const val GEOFENCE_RADIUS_DEFAULT = 100f // meters
    const val GEOFENCE_EXPIRATION = 24 * 60 * 60 * 1000L // 24 hours

    // Limits
    const val WARNING_TIME_15_MIN = 15
    const val WARNING_TIME_5_MIN = 5
    const val WARNING_TIME_1_MIN = 1

    // Knox
    const val KNOX_LICENSE_KEY = "KLM07-xxxxx-xxxxx-xxxxx-xxxxx-xxxxx"

    // Firebase
    const val FCM_TOPIC_FAMILY = "family_"
    const val FCM_TOPIC_CHILD = "child_"
    const val FCM_TOPIC_DEVICE = "device_"

    // Database
    const val DATABASE_NAME = "parentguard.db"
    const val DATABASE_VERSION = 1

    // QR Code
    const val QR_CODE_EXPIRATION = 5 * MILLIS_IN_MINUTE
}
