import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Apply the Firebase google-services plugin ONLY when the config file is
// present, so the project still builds before Firebase is registered. Once
// android/app/google-services.json is dropped in, push notifications and
// Google Sign-In light up automatically with no further code changes.
if (rootProject.file("app/google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
    // Crashlytics needs google-services; only meaningful with the config.
    apply(plugin = "com.google.firebase.crashlytics")
}

// Load the release signing config from android/key.properties (gitignored).
// This is the SAME upload key as the legacy Play Store listing, so the SHA-1
// stays identical and Google Sign-In / Firebase / Maps keep working unchanged.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    // Kotlin/code namespace stays as the Flutter package; the Play Store
    // identity is the applicationId below.
    namespace = "com.hometownwf.hometown_workforce"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // Matches the legacy app on the Play Store so this Flutter build is an
        // update to the same listing, not a new app.
        applicationId = "com.hometown.wfskills"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // Google Maps SDK key, injected into AndroidManifest as
        // ${MAPS_API_KEY} from android/key.properties (gitignored). Empty
        // fallback keeps CI builds working without the secret; the map simply
        // shows a blank tile there. Restricted to this package + the app SHA-1s.
        manifestPlaceholders["MAPS_API_KEY"] =
            (keystoreProperties["mapsApiKey"] as String?) ?: ""
    }

    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties["keyAlias"] as String?
                keyPassword = keystoreProperties["keyPassword"] as String?
                storeFile = keystoreProperties["storeFile"]?.let { rootProject.file(it) }
                storePassword = keystoreProperties["storePassword"] as String?
            }
        }
    }

    buildTypes {
        release {
            // Use the real release key when key.properties is present; fall
            // back to debug signing otherwise (e.g. CI without secrets).
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

flutter {
    source = "../.."
}
