plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "org.nutrofactor.app"
    compileSdk = maxOf(35, flutter.compileSdkVersion)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "org.nutrofactor.app"
        minSdk = 24
        targetSdk = 35
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        multiDexEnabled = true
    }

    signingConfigs {
        create("ciRelease") {
            val ksPath = System.getenv("NUTRO_KEYSTORE_PATH")
            if (!ksPath.isNullOrBlank()) {
                storeFile = file(ksPath)
                storePassword = System.getenv("NUTRO_KEYSTORE_PASS") ?: ""
                keyAlias = System.getenv("NUTRO_KEY_ALIAS") ?: "nutrofactor"
                keyPassword = System.getenv("NUTRO_KEY_PASS") ?: ""
            }
        }
    }

    buildTypes {
        release {
            val hasCiKeystore = !System.getenv("NUTRO_KEYSTORE_PATH").isNullOrBlank()
            signingConfig = if (hasCiKeystore) {
                signingConfigs.getByName("ciRelease")
            } else {
                // Fallback to local debug signing when forked/built locally without CI secrets.
                signingConfigs.getByName("debug")
            }
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
