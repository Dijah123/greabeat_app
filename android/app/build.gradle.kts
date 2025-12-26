// android/app/build.gradle.kts

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")           // Kotlin plugin
    id("dev.flutter.flutter-gradle-plugin")     // Flutter plugin
    id("com.google.gms.google-services")        // Firebase plugin
}

android {
    namespace = "com.example.grabeat_app"
    compileSdk = 36
    ndkVersion = "27.0.12077973" // optional, bisa diubah sesuai kebutuhan

    defaultConfig {
        applicationId =  "com.example.grabeat_app"
        minSdk = flutter.minSdkVersion           // wajib >= 23 untuk Firebase
        targetSdk = 36
        versionCode = 1
        versionName = "1.0"
        multiDexEnabled = true                  // penting untuk Firebase
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug") // sementara untuk testing
            isMinifyEnabled = false        // matikan code shrinking
            isShrinkResources = false      // matikan resource shrinking
        }
        debug {
            signingConfig = signingConfigs.getByName("debug")
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}

flutter {
    source = "../.."
}

// Pastikan Google Services plugin dibaca
apply(plugin = "com.google.gms.google-services")
