package com.parentguard.shared.models

import androidx.room.Entity
import androidx.room.PrimaryKey
import com.google.gson.annotations.SerializedName

@Entity(tableName = "alerts")
data class Alert(
    @PrimaryKey
    @SerializedName("id")
    val id: String,

    @SerializedName("child_id")
    val childId: String,

    @SerializedName("device_id")
    val deviceId: String,

    @SerializedName("type")
    val type: AlertType,

    @SerializedName("severity")
    val severity: AlertSeverity,

    @SerializedName("title")
    val title: String,

    @SerializedName("message")
    val message: String,

    @SerializedName("data")
    val data: Map<String, String> = emptyMap(),

    @SerializedName("is_read")
    val isRead: Boolean = false,

    @SerializedName("created_at")
    val createdAt: Long
)

enum class AlertType {
    @SerializedName("geofence_violation")
    GEOFENCE_VIOLATION,

    @SerializedName("excessive_usage")
    EXCESSIVE_USAGE,

    @SerializedName("blocked_content_attempt")
    BLOCKED_CONTENT_ATTEMPT,

    @SerializedName("tamper_detected")
    TAMPER_DETECTED,

    @SerializedName("device_offline")
    DEVICE_OFFLINE,

    @SerializedName("low_battery")
    LOW_BATTERY,

    @SerializedName("sos")
    SOS,

    @SerializedName("new_app_installed")
    NEW_APP_INSTALLED,

    @SerializedName("policy_violation")
    POLICY_VIOLATION,

    @SerializedName("info")
    INFO
}

enum class AlertSeverity {
    @SerializedName("low")
    LOW,

    @SerializedName("medium")
    MEDIUM,

    @SerializedName("high")
    HIGH,

    @SerializedName("critical")
    CRITICAL
}
