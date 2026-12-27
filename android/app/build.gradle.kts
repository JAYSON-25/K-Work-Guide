plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.jayson"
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
        applicationId = "com.example.jayson"

        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion

        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {

            // 릴리즈 APK 서명
            signingConfig = signingConfigs.getByName("debug")

            // MLKit R8 충돌 방지
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}

flutter {
    source = "../.."
}

dependencies {

    // 한국어 OCR
    implementation("com.google.mlkit:text-recognition-korean:16.0.0")

    // 일본어 OCR
    implementation("com.google.mlkit:text-recognition-japanese:16.0.0")

    // 중국어 OCR
    implementation("com.google.mlkit:text-recognition-chinese:16.0.0")

    // 데바나가리 OCR
    implementation("com.google.mlkit:text-recognition-devanagari:16.0.0")
}