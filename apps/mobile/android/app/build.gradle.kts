import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Describes the upload key of the store. It stays outside the repository, see docs/RELEASE.md.
val uploadKey =
    Properties().apply {
        val file = rootProject.file("key.properties")
        if (file.exists()) file.inputStream().use { load(it) }
    }

fun uploadKey(name: String): String =
    uploadKey.getProperty(name)?.takeIf { it.isNotBlank() }
        ?: throw GradleException("android/key.properties needs $name")

android {
    namespace = "com.vkcode.lessonbook"
    // Required by flutter_local_notifications.
    compileSdk = maxOf(37, flutter.compileSdkVersion)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Fixed forever by the first upload to the store.
        applicationId = "com.vkcode.lessonbook"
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

    signingConfigs {
        if (uploadKey.isNotEmpty()) {
            create("release") {
                storeFile = file(uploadKey("storeFile"))
                storePassword = uploadKey("storePassword")
                keyAlias = uploadKey("keyAlias")
                keyPassword = uploadKey("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // Unsigned without the upload key. Never falls back to the debug key.
            signingConfig = signingConfigs.findByName("release")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

flutter {
    source = "../.."
}
