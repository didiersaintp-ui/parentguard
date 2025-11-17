package com.parentguard.shared.models

import androidx.room.Entity
import androidx.room.PrimaryKey
import com.google.gson.annotations.SerializedName

@Entity(tableName = "children")
data class Child(
    @PrimaryKey
    @SerializedName("id")
    val id: String,

    @SerializedName("name")
    val name: String,

    @SerializedName("age")
    val age: Int,

    @SerializedName("avatar_url")
    val avatarUrl: String? = null,

    @SerializedName("family_id")
    val familyId: String,

    @SerializedName("devices")
    val devices: List<Device> = emptyList(),

    @SerializedName("created_at")
    val createdAt: Long
)

@Entity(tableName = "devices")
data class Device(
    @PrimaryKey
    @SerializedName("id")
    val id: String,

    @SerializedName("child_id")
    val childId: String,

    @SerializedName("name")
    val name: String,

    @SerializedName("model")
    val model: String,

    @SerializedName("manufacturer")
    val manufacturer: String,

    @SerializedName("os_version")
    val osVersion: String,

    @SerializedName("device_type")
    val deviceType: DeviceType,

    @SerializedName("is_active")
    val isActive: Boolean = true,

    @SerializedName("last_seen")
    val lastSeen: Long,

    @SerializedName("battery_level")
    val batteryLevel: Int? = null,

    @SerializedName("location")
    val location: Location? = null,

    @SerializedName("has_knox")
    val hasKnox: Boolean = false,

    @SerializedName("is_rooted")
    val isRooted: Boolean = false,

    @SerializedName("is_enterprise")
    val isEnterprise: Boolean = false
)

enum class DeviceType {
    @SerializedName("android")
    ANDROID,

    @SerializedName("ios")
    IOS,

    @SerializedName("tablet")
    TABLET,

    @SerializedName("chromebook")
    CHROMEBOOK
}

data class DevicePairingRequest(
    @SerializedName("child_id")
    val childId: String,

    @SerializedName("device_info")
    val deviceInfo: DeviceInfo
)

data class DeviceInfo(
    @SerializedName("model")
    val model: String,

    @SerializedName("manufacturer")
    val manufacturer: String,

    @SerializedName("os_version")
    val osVersion: String,

    @SerializedName("device_id")
    val deviceId: String,

    @SerializedName("has_knox")
    val hasKnox: Boolean,

    @SerializedName("is_enterprise")
    val isEnterprise: Boolean
)
