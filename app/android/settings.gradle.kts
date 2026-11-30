pluginManagement {
    val flutterSdkPath =
        run {
            val properties = java.util.Properties()
            file("local.properties").inputStream().use { properties.load(it) }
            val flutterSdkPath = properties.getProperty("flutter.sdk")
            require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
            flutterSdkPath
        }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "8.11.1" apply false
    id("org.jetbrains.kotlin.android") version "2.2.20" apply false
    // Firebase: processes google-services.json. Applied (not version-bound)
    // in app/build.gradle.kts. The app boots fine without the JSON — the
    // notification service initializes Firebase defensively in a try/catch.
    id("com.google.gms.google-services") version "4.4.4" apply false
    // Crashlytics symbol upload — applied conditionally alongside
    // google-services in app/build.gradle.kts (only when config is present).
    id("com.google.firebase.crashlytics") version "3.0.6" apply false
}

include(":app")
