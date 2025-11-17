package com.parentguard.shared.models

import androidx.room.Entity
import androidx.room.PrimaryKey
import com.google.gson.annotations.SerializedName

@Entity(tableName = "families")
data class Family(
    @PrimaryKey
    @SerializedName("id")
    val id: String,

    @SerializedName("name")
    val name: String,

    @SerializedName("parent_ids")
    val parentIds: List<String>,

    @SerializedName("child_ids")
    val childIds: List<String>,

    @SerializedName("created_at")
    val createdAt: Long,

    @SerializedName("subscription_tier")
    val subscriptionTier: SubscriptionTier = SubscriptionTier.FREE
)

enum class SubscriptionTier {
    @SerializedName("free")
    FREE,

    @SerializedName("basic")
    BASIC,

    @SerializedName("premium")
    PREMIUM,

    @SerializedName("enterprise")
    ENTERPRISE
}

data class CreateFamilyRequest(
    @SerializedName("name")
    val name: String,

    @SerializedName("parent_id")
    val parentId: String
)
