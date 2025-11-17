package com.parentguard.shared.models

import androidx.room.Entity
import androidx.room.PrimaryKey
import com.google.gson.annotations.SerializedName

@Entity(tableName = "users")
data class User(
    @PrimaryKey
    @SerializedName("id")
    val id: String,

    @SerializedName("email")
    val email: String,

    @SerializedName("name")
    val name: String,

    @SerializedName("role")
    val role: UserRole,

    @SerializedName("family_id")
    val familyId: String? = null,

    @SerializedName("profile_image_url")
    val profileImageUrl: String? = null,

    @SerializedName("created_at")
    val createdAt: Long,

    @SerializedName("updated_at")
    val updatedAt: Long
)

enum class UserRole {
    @SerializedName("parent")
    PARENT,

    @SerializedName("child")
    CHILD,

    @SerializedName("admin")
    ADMIN
}

data class AuthRequest(
    @SerializedName("email")
    val email: String,

    @SerializedName("password")
    val password: String
)

data class AuthResponse(
    @SerializedName("access_token")
    val accessToken: String,

    @SerializedName("refresh_token")
    val refreshToken: String,

    @SerializedName("user")
    val user: User,

    @SerializedName("expires_in")
    val expiresIn: Long
)

data class GoogleAuthRequest(
    @SerializedName("id_token")
    val idToken: String
)
