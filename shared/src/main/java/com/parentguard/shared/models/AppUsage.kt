package com.parentguard.shared.models

import androidx.room.Entity
import androidx.room.PrimaryKey
import com.google.gson.annotations.SerializedName

@Entity(tableName = "app_usage")
data class AppUsage(
    @PrimaryKey(autoGenerate = true)
    val id: Long = 0,

    @SerializedName("device_id")
    val deviceId: String,

    @SerializedName("package_name")
    val packageName: String,

    @SerializedName("app_name")
    val appName: String,

    @SerializedName("category")
    val category: AppCategory,

    @SerializedName("usage_time_ms")
    val usageTimeMs: Long,

    @SerializedName("launch_count")
    val launchCount: Int,

    @SerializedName("date")
    val date: String, // YYYY-MM-DD format

    @SerializedName("timestamp")
    val timestamp: Long
)

data class DailyUsageSummary(
    @SerializedName("device_id")
    val deviceId: String,

    @SerializedName("date")
    val date: String,

    @SerializedName("total_screen_time_ms")
    val totalScreenTimeMs: Long,

    @SerializedName("app_usage")
    val appUsage: List<AppUsage>,

    @SerializedName("pickups")
    val pickups: Int,

    @SerializedName("notifications")
    val notifications: Int,

    @SerializedName("most_used_apps")
    val mostUsedApps: List<AppUsage>
)

data class WeeklyUsageReport(
    @SerializedName("device_id")
    val deviceId: String,

    @SerializedName("week_start")
    val weekStart: String,

    @SerializedName("week_end")
    val weekEnd: String,

    @SerializedName("daily_summaries")
    val dailySummaries: List<DailyUsageSummary>,

    @SerializedName("average_daily_screen_time_ms")
    val averageDailyScreenTimeMs: Long,

    @SerializedName("category_breakdown")
    val categoryBreakdown: Map<AppCategory, Long>,

    @SerializedName("comparison_to_previous_week")
    val comparisonToPreviousWeek: PercentageChange
)

data class PercentageChange(
    @SerializedName("percentage")
    val percentage: Float,

    @SerializedName("trend")
    val trend: Trend
)

enum class Trend {
    @SerializedName("up")
    UP,

    @SerializedName("down")
    DOWN,

    @SerializedName("stable")
    STABLE
}
