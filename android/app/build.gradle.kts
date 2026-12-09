import java.util.Base64

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.health_keeper"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.health_keeper"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

// Release builds must talk to the API over HTTPS (see lib/core/api/api_config.dart):
// stop the build here rather than ship an app that sends health data unencrypted.
// For a release build against a developer's machine only: --dart-define=ALLOW_HTTP_API=true
val dartDefines: Map<String, String> = (project.findProperty("dart-defines") as String?)
    ?.split(",")
    ?.mapNotNull { runCatching { String(Base64.getDecoder().decode(it)) }.getOrNull() }
    ?.mapNotNull { it.split("=", limit = 2).takeIf { kv -> kv.size == 2 }?.let { kv -> kv[0] to kv[1] } }
    ?.toMap()
    ?: emptyMap()

tasks.matching { it.name == "preReleaseBuild" }.configureEach {
    val apiUrl = dartDefines["API_BASE_URL"].orEmpty()
    val allowHttp = dartDefines["ALLOW_HTTP_API"] == "true"
    doFirst {
        if (!allowHttp && !apiUrl.startsWith("https://")) {
            throw GradleException(
                "Release builds must use https:// for API_BASE_URL (got '$apiUrl'). " +
                    "Build with --dart-define=API_BASE_URL=https://... " +
                    "(for a local test only, add --dart-define=ALLOW_HTTP_API=true)."
            )
        }
    }
}
