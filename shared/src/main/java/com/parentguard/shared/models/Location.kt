package com.parentguard.shared.models

import androidx.room.Entity
import androidx.room.PrimaryKey
import com.google.gson.annotations.SerializedName

@Entity(tableName = "locations")
data class Location(
    @PrimaryKey(autoGenerate = true)
    val id: Long = 0,

    @SerializedName("device_id")
    val deviceId: String,

    @SerializedName("latitude")
    val latitude: Double,

    @SerializedName("longitude")
    val longitude: Double,

    @SerializedName("accuracy")
    val accuracy: Float,

    @SerializedName("timestamp")
    val timestamp: Long,

    @SerializedName("battery_level")
    val batteryLevel: Int? = null,

    @SerializedName("speed")
    val speed: Float? = null,

    @SerializedName("address")
    val address: String? = null
)

@Entity(tableName = "geofences")
data class Geofence(
    @PrimaryKey
    @SerializedName("id")
    val id: String,

    @SerializedName("child_id")
    val childId: String,

    @SerializedName("name")
    val name: String,

    @SerializedName("latitude")
    val latitude: Double,

    @SerializedName("longitude")
    val longitude: Double,

    @SerializedName("radius_meters")
    val radiusMeters: Float,

    @SerializedName("type")
    val type: GeofenceType,

    @SerializedName("notify_on_enter")
    val notifyOnEnter: Boolean = true,

    @SerializedName("notify_on_exit")
    val notifyOnExit: Boolean = true,

    @SerializedName("active_schedule")
    val activeSchedule: WeeklySchedule? = null,

    @SerializedName("created_at")
    val createdAt: Long
)

enum class GeofenceType {
    @SerializedName("home")
    HOME,

    @SerializedName("school")
    SCHOOL,

    @SerializedName("safe_zone")
    SAFE_ZONE,

    @SerializedName("restricted")
    RESTRICTED,

    @SerializedName("custom")
    CUSTOM
}

data class GeofenceEvent(
    @SerializedName("id")
    val id: String,

    @SerializedName("geofence_id")
    val geofenceId: String,

    @SerializedName("device_id")
    val deviceId: String,

    @SerializedName("event_type")
    val eventType: GeofenceEventType,

    @SerializedName("timestamp")
    val timestamp: Long,

    @SerializedName("location")
    val location: Location
)

enum class GeofenceEventType {
    @SerializedName("enter")
    ENTER,

    @SerializedName("exit")
    EXIT,

    @SerializedName("dwell")
    DWELL
}
