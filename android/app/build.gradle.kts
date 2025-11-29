plugins {
    id("com.android.application")
    // Ganti "kotlin-android" dengan "org.jetbrains.kotlin.android" jika ada error
    id("kotlin-android") 
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.responsi_praktikum_pam_sif_124230077"
    compileSdk = flutter.compileSdkVersion 

    defaultConfig {
        applicationId = "com.example.responsi_praktikum_pam_sif_124230077"
        // minSdk 21 wajib untuk geolocator/geocoding
        minSdk = flutter.minSdkVersion 
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        multiDexEnabled = true
    }

    compileOptions {
        // --- PERBAIKAN 1: TAMBAHKAN BARIS INI ---
        isCoreLibraryDesugaringEnabled = true
        // ------------------------------------

        // Biarkan ini tetap Java 17
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    buildTypes {
        getByName("release") {
            isMinifyEnabled = false
            isShrinkResources = false
            signingConfig = signingConfigs.getByName("debug")
        }
        getByName("debug") {
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }

    java {
        toolchain {
            languageVersion.set(JavaLanguageVersion.of(17))
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    implementation("org.jetbrains.kotlin:kotlin-stdlib:2.1.0")
    
    // --- PERBAIKAN 2: TAMBAHKAN BARIS INI ---
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    // ------------------------------------
}
