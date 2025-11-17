# Child Agent ProGuard Rules

# CRITICAL: Keep monitoring and enforcement classes
-keep class com.parentguard.child.services.** { *; }
-keep class com.parentguard.child.accessibility.** { *; }
-keep class com.parentguard.child.admin.** { *; }
-keep class com.parentguard.child.knox.** { *; }
-keep class com.parentguard.child.security.** { *; }

# Keep application class
-keep class com.parentguard.child.ChildApp { *; }

# Keep all models
-keep class com.parentguard.shared.models.** { *; }

# Retrofit
-keepattributes Signature, InnerClasses, EnclosingMethod
-keepattributes RuntimeVisibleAnnotations, RuntimeVisibleParameterAnnotations
-keepclassmembers,allowshrinking,allowobfuscation interface * {
    @retrofit2.http.* <methods>;
}

# OkHttp
-dontwarn okhttp3.**
-dontwarn okio.**
-keepnames class okhttp3.internal.publicsuffix.PublicSuffixDatabase

# Gson
-keepattributes Signature
-keepattributes *Annotation*
-keep class com.google.gson.** { *; }

# Coroutines
-keepnames class kotlinx.coroutines.internal.MainDispatcherFactory {}
-keepnames class kotlinx.coroutines.CoroutineExceptionHandler {}

# Hilt
-dontwarn com.google.errorprone.annotations.**

# WorkManager
-keep class * extends androidx.work.Worker
-keep class * extends androidx.work.InputMerger
-keep class androidx.work.impl.** { *; }

# Room
-keep class * extends androidx.room.RoomDatabase
-keep @androidx.room.Entity class *

# Google Play Services
-keep class com.google.android.gms.** { *; }

# Firebase
-keep class com.google.firebase.** { *; }

# RootBeer (root detection)
-keep class com.scottyab.rootbeer.** { *; }

# Knox SDK (if using)
# -keep class com.samsung.android.knox.** { *; }

# Accessibility Service
-keep class * extends android.accessibilityservice.AccessibilityService { *; }

# Device Admin
-keep class * extends android.app.admin.DeviceAdminReceiver { *; }

# Remove logging in release
-assumenosideeffects class android.util.Log {
    public static *** d(...);
    public static *** v(...);
}

# Keep timber in debug, remove in release
-assumenosideeffects class timber.log.Timber {
    public static *** d(...);
    public static *** v(...);
    public static *** i(...);
}
