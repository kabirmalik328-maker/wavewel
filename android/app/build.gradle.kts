plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.afiawellness.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        // Enable core library desugaring for newer Java APIs used by some AARs
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.afiawellness.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        // sahha_flutter requires minSdk 26 — set explicitly to satisfy library manifest.
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")

            // Keep release builds stable on Windows where R8 can intermittently
            // fail with classes.dex file-lock errors.
            isMinifyEnabled = false
            isShrinkResources = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

dependencies {
    // Add missing annotation libraries required by Tink crypto (used by flutter_secure_storage)
    // Use 2.9.0 to satisfy Gradle plugin constraints and avoid version conflicts
    compileOnly("com.google.errorprone:error_prone_annotations:2.9.0")
    compileOnly("javax.annotation:javax.annotation-api:1.3.2")
    // Required to support Java 8+ library APIs on older Android toolchains
    // flutter_local_notifications requires desugar_jdk_libs >= 1.2.2
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:1.2.2")
    
    // Do not force Health Connect client version here.
    // Sahha SDK brings a compatible transitive version; overriding it can cause
    // runtime NoSuchMethodError on some devices (SleepSessionRecord.Builder).
}

flutter {
    source = "../.."
}
