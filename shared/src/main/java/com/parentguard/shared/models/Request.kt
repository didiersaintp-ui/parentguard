package com.parentguard.shared.models

import androidx.room.Entity
import androidx.room.PrimaryKey
import com.google.gson.annotations.SerializedName

@Entity(tableName = "requests")
data class ChildRequest(
    @PrimaryKey
    @SerializedName("id")
    val id: String,

    @SerializedName("child_id")
    val childId: String,

    @SerializedName("device_id")
    val deviceId: String,

    @SerializedName("type")
    val type: RequestType,

    @SerializedName("target")
    val target: String, // app package or URL

    @SerializedName("reason")
    val reason: String? = null,

    @SerializedName("requested_minutes")
    val requestedMinutes: Int? = null,

    @SerializedName("status")
    val status: RequestStatus,

    @SerializedName("parent_response")
    val parentResponse: String? = null,

    @SerializedName("created_at")
    val createdAt: Long,

    @SerializedName("responded_at")
    val respondedAt: Long? = null,

    @SerializedName("expires_at")
    val expiresAt: Long? = null
)

enum class RequestType {
    @SerializedName("more_time")
    MORE_TIME,

    @SerializedName("unlock_app")
    UNLOCK_APP,

    @SerializedName("unlock_website")
    UNLOCK_WEBSITE,

    @SerializedName("extend_bedtime")
    EXTEND_BEDTIME,

    @SerializedName("emergency")
    EMERGENCY
}

enum class RequestStatus {
    @SerializedName("pending")
    PENDING,

    @SerializedName("approved")
    APPROVED,

    @SerializedName("rejected")
    REJECTED,

    @SerializedName("expired")
    EXPIRED,

    @SerializedName("cancelled")
    CANCELLED
}

data class RequestResponse(
    @SerializedName("request_id")
    val requestId: String,

    @SerializedName("status")
    val status: RequestStatus,

    @SerializedName("response_message")
    val responseMessage: String? = null,

    @SerializedName("granted_minutes")
    val grantedMinutes: Int? = null,

    @SerializedName("granted_until")
    val grantedUntil: Long? = null
)
