// Top-level build file
buildscript {
    extra.apply {
        set("kotlin_version", "1.9.22")
        set("compose_version", "1.6.0")
        set("compose_compiler_version", "1.5.8")
        set("hilt_version", "2.50")
        set("room_version", "2.6.1")
        set("retrofit_version", "2.9.0")
        set("okhttp_version", "4.12.0")
        set("coroutines_version", "1.7.3")
        set("lifecycle_version", "2.7.0")
        set("navigation_version", "2.7.6")
        set("work_version", "2.9.0")
        set("play_services_version", "21.0.1")
        set("play_services_maps_version", "18.2.0")
        set("firebase_bom_version", "32.7.1")
        set("accompanist_version", "0.34.0")
        set("coil_version", "2.5.0")
        set("mpandroidchart_version", "v3.1.0")
        set("billing_version", "6.1.0")
        set("datastore_version", "1.0.0")
        set("security_crypto_version", "1.1.0-alpha06")
        set("biometric_version", "1.2.0-alpha05")
        set("junit5_version", "5.10.1")
        set("mockk_version", "1.13.9")
        set("espresso_version", "3.5.1")
    }
}

plugins {
    id("com.android.application") version "8.2.1" apply false
    id("com.android.library") version "8.2.1" apply false
    id("org.jetbrains.kotlin.android") version "1.9.22" apply false
    id("com.google.dagger.hilt.android") version "2.50" apply false
    id("com.google.gms.google-services") version "4.4.0" apply false
    id("com.google.firebase.crashlytics") version "2.9.9" apply false
}

tasks.register("clean", Delete::class) {
    delete(rootProject.buildDir)
}
