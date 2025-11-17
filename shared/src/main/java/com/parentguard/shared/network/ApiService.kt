package com.parentguard.shared.network

import com.parentguard.shared.models.*
import retrofit2.Response
import retrofit2.http.*

interface ApiService {
    // Authentication
    @POST("auth/register")
    suspend fun register(@Body request: AuthRequest): Response<AuthResponse>

    @POST("auth/login")
    suspend fun login(@Body request: AuthRequest): Response<AuthResponse>

    @POST("auth/google")
    suspend fun googleAuth(@Body request: GoogleAuthRequest): Response<AuthResponse>

    @POST("auth/refresh")
    suspend fun refreshToken(@Body refreshToken: String): Response<AuthResponse>

    @POST("auth/logout")
    suspend fun logout(): Response<Unit>

    // Family
    @GET("families/{id}")
    suspend fun getFamily(@Path("id") familyId: String): Response<Family>

    @POST("families")
    suspend fun createFamily(@Body request: CreateFamilyRequest): Response<Family>

    @PUT("families/{id}")
    suspend fun updateFamily(@Path("id") familyId: String, @Body family: Family): Response<Family>

    // Children
    @GET("children/{id}")
    suspend fun getChild(@Path("id") childId: String): Response<Child>

    @GET("families/{familyId}/children")
    suspend fun getFamilyChildren(@Path("familyId") familyId: String): Response<List<Child>>

    @POST("children")
    suspend fun createChild(@Body child: Child): Response<Child>

    @PUT("children/{id}")
    suspend fun updateChild(@Path("id") childId: String, @Body child: Child): Response<Child>

    @DELETE("children/{id}")
    suspend fun deleteChild(@Path("id") childId: String): Response<Unit>

    // Devices
    @GET("devices/{id}")
    suspend fun getDevice(@Path("id") deviceId: String): Response<Device>

    @GET("children/{childId}/devices")
    suspend fun getChildDevices(@Path("childId") childId: String): Response<List<Device>>

    @POST("devices/pair")
    suspend fun pairDevice(@Body request: DevicePairingRequest): Response<Device>

    @PUT("devices/{id}")
    suspend fun updateDevice(@Path("id") deviceId: String, @Body device: Device): Response<Device>

    @DELETE("devices/{id}")
    suspend fun removeDevice(@Path("id") deviceId: String): Response<Unit>

    // Policies
    @GET("policies/child/{childId}")
    suspend fun getChildPolicy(@Path("childId") childId: String): Response<Policy>

    @GET("policies/device/{deviceId}")
    suspend fun getDevicePolicy(@Path("deviceId") deviceId: String): Response<Policy>

    @POST("policies")
    suspend fun createPolicy(@Body policy: Policy): Response<Policy>

    @PUT("policies/{id}")
    suspend fun updatePolicy(@Path("id") policyId: String, @Body policy: Policy): Response<Policy>

    // Usage tracking
    @POST("usage/report")
    suspend fun reportUsage(@Body usage: List<AppUsage>): Response<Unit>

    @GET("usage/daily/{deviceId}/{date}")
    suspend fun getDailyUsage(
        @Path("deviceId") deviceId: String,
        @Path("date") date: String
    ): Response<DailyUsageSummary>

    @GET("usage/weekly/{deviceId}")
    suspend fun getWeeklyUsage(
        @Path("deviceId") deviceId: String,
        @Query("start_date") startDate: String
    ): Response<WeeklyUsageReport>

    // Location
    @POST("location/update")
    suspend fun updateLocation(@Body location: Location): Response<Unit>

    @GET("location/history/{deviceId}")
    suspend fun getLocationHistory(
        @Path("deviceId") deviceId: String,
        @Query("start") start: Long,
        @Query("end") end: Long
    ): Response<List<Location>>

    @GET("location/latest/{deviceId}")
    suspend fun getLatestLocation(@Path("deviceId") deviceId: String): Response<Location>

    // Geofences
    @GET("geofences/child/{childId}")
    suspend fun getGeofences(@Path("childId") childId: String): Response<List<Geofence>>

    @POST("geofences")
    suspend fun createGeofence(@Body geofence: Geofence): Response<Geofence>

    @PUT("geofences/{id}")
    suspend fun updateGeofence(@Path("id") geofenceId: String, @Body geofence: Geofence): Response<Geofence>

    @DELETE("geofences/{id}")
    suspend fun deleteGeofence(@Path("id") geofenceId: String): Response<Unit>

    @POST("geofences/events")
    suspend fun reportGeofenceEvent(@Body event: GeofenceEvent): Response<Unit>

    // Requests
    @GET("requests/pending/{childId}")
    suspend fun getPendingRequests(@Path("childId") childId: String): Response<List<ChildRequest>>

    @GET("requests/family/{familyId}")
    suspend fun getFamilyRequests(@Path("familyId") familyId: String): Response<List<ChildRequest>>

    @POST("requests")
    suspend fun createRequest(@Body request: ChildRequest): Response<ChildRequest>

    @POST("requests/{id}/respond")
    suspend fun respondToRequest(
        @Path("id") requestId: String,
        @Body response: RequestResponse
    ): Response<ChildRequest>

    // Alerts
    @GET("alerts/family/{familyId}")
    suspend fun getFamilyAlerts(@Path("familyId") familyId: String): Response<List<Alert>>

    @GET("alerts/unread/{familyId}")
    suspend fun getUnreadAlerts(@Path("familyId") familyId: String): Response<List<Alert>>

    @POST("alerts")
    suspend fun createAlert(@Body alert: Alert): Response<Alert>

    @PUT("alerts/{id}/read")
    suspend fun markAlertAsRead(@Path("id") alertId: String): Response<Unit>

    @DELETE("alerts/{id}")
    suspend fun deleteAlert(@Path("id") alertId: String): Response<Unit>
}
