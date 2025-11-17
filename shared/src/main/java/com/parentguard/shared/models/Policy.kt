package com.parentguard.shared.models

import androidx.room.Entity
import androidx.room.PrimaryKey
import com.google.gson.annotations.SerializedName

@Entity(tableName = "policies")
data class Policy(
    @PrimaryKey
    @SerializedName("id")
    val id: String,

    @SerializedName("child_id")
    val childId: String,

    @SerializedName("device_id")
    val deviceId: String? = null,

    @SerializedName("app_limits")
    val appLimits: Map<String, AppLimit> = emptyMap(),

    @SerializedName("bedtime_schedule")
    val bedtimeSchedule: BedtimeSchedule? = null,

    @SerializedName("blocked_apps")
    val blockedApps: Set<String> = emptySet(),

    @SerializedName("always_allowed_apps")
    val alwaysAllowedApps: Set<String> = emptySet(),

    @SerializedName("category_limits")
    val categoryLimits: Map<AppCategory, Int> = emptyMap(),

    @SerializedName("content_filter")
    val contentFilter: ContentFilter? = null,

    @SerializedName("geofences")
    val geofences: List<Geofence> = emptyList(),

    @SerializedName("location_tracking_enabled")
    val locationTrackingEnabled: Boolean = false,

    @SerializedName("updated_at")
    val updatedAt: Long
)

data class AppLimit(
    @SerializedName("package_name")
    val packageName: String,

    @SerializedName("daily_limit_minutes")
    val dailyLimitMinutes: Int,

    @SerializedName("schedule")
    val schedule: WeeklySchedule? = null
)

data class BedtimeSchedule(
    @SerializedName("enabled")
    val enabled: Boolean,

    @SerializedName("weekday_start")
    val weekdayStart: String, // HH:mm format

    @SerializedName("weekday_end")
    val weekdayEnd: String,

    @SerializedName("weekend_start")
    val weekendStart: String,

    @SerializedName("weekend_end")
    val weekendEnd: String,

    @SerializedName("allowed_apps")
    val allowedApps: Set<String> = emptySet()
)

data class WeeklySchedule(
    @SerializedName("monday")
    val monday: DaySchedule,

    @SerializedName("tuesday")
    val tuesday: DaySchedule,

    @SerializedName("wednesday")
    val wednesday: DaySchedule,

    @SerializedName("thursday")
    val thursday: DaySchedule,

    @SerializedName("friday")
    val friday: DaySchedule,

    @SerializedName("saturday")
    val saturday: DaySchedule,

    @SerializedName("sunday")
    val sunday: DaySchedule
)

data class DaySchedule(
    @SerializedName("limit_minutes")
    val limitMinutes: Int,

    @SerializedName("allowed_times")
    val allowedTimes: List<TimeRange> = emptyList()
)

data class TimeRange(
    @SerializedName("start")
    val start: String, // HH:mm

    @SerializedName("end")
    val end: String // HH:mm
)

enum class AppCategory {
    @SerializedName("social_media")
    SOCIAL_MEDIA,

    @SerializedName("games")
    GAMES,

    @SerializedName("entertainment")
    ENTERTAINMENT,

    @SerializedName("education")
    EDUCATION,

    @SerializedName("productivity")
    PRODUCTIVITY,

    @SerializedName("communication")
    COMMUNICATION,

    @SerializedName("browser")
    BROWSER,

    @SerializedName("shopping")
    SHOPPING,

    @SerializedName("other")
    OTHER
}

data class ContentFilter(
    @SerializedName("enabled")
    val enabled: Boolean,

    @SerializedName("block_adult_content")
    val blockAdultContent: Boolean = true,

    @SerializedName("block_violence")
    val blockViolence: Boolean = true,

    @SerializedName("safe_search_enforced")
    val safeSearchEnforced: Boolean = true,

    @SerializedName("blocked_categories")
    val blockedCategories: Set<ContentCategory> = emptySet(),

    @SerializedName("blocked_urls")
    val blockedUrls: Set<String> = emptySet(),

    @SerializedName("allowed_urls")
    val allowedUrls: Set<String> = emptySet()
)

enum class ContentCategory {
    @SerializedName("adult")
    ADULT,

    @SerializedName("violence")
    VIOLENCE,

    @SerializedName("gambling")
    GAMBLING,

    @SerializedName("drugs")
    DRUGS,

    @SerializedName("hate")
    HATE,

    @SerializedName("weapons")
    WEAPONS
}
