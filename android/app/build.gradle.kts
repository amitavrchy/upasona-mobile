plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

/** A build setting from -P<name>=… or the environment, else [fallback]. */
fun appSetting(name: String, fallback: String): String =
    (project.findProperty(name) as String?)?.takeIf { it.isNotBlank() }
        ?: System.getenv(name)?.takeIf { it.isNotBlank() }
        ?: fallback

android {
    namespace = "com.softvence.org_management_app"
    // flutter_local_notifications, permission_handler and androidx.core 1.19 need API 37 to compile
    // against (targetSdk, the runtime behaviour, is unchanged).
    compileSdk = maxOf(flutter.compileSdkVersion, 37)
    ndkVersion = flutter.ndkVersion

    // Lint crashes analysing firebase_core sources (NoSuchMethodError in JavaDocParser) during
    // release builds; flutter analyze and the CI security gates cover the Dart code.
    lint {
        checkReleaseBuilds = false
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // The main app keeps its ID and name. The organisation app (lib/main_tenant.dart) is built
        // with its own, so both install side by side: UPASONA_APP_ID / UPASONA_APP_NAME from the
        // environment or -P (tool/tenant_build.sh sets them for each organisation). Not APP_NAME:
        // gradlew sets that variable itself.
        applicationId = appSetting("UPASONA_APP_ID", "com.softvence.org_management_app")
        manifestPlaceholders["appLabel"] = appSetting("UPASONA_APP_NAME", "Daily Vedic Life")
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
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

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}
