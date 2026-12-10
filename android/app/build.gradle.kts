import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing material, kept out of the repository (see android/.gitignore).
// Absent on a machine that has no keystore, and the release build falls back to
// the debug keys there so `flutter run --release` keeps working.
val keystoreProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}
val hasReleaseKeystore = keystoreProperties.isNotEmpty()

android {
    namespace = "com.dvir.dvir"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // flutter_local_notifications schedules through java.time, which
        // Android only has from API 26; minSdk is 24.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.dvir.dvir"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // One flavour per product: `unit` is a household's own object, and the OSBB
    // half joins it as `community` once communities have screens of their own.
    //
    // A dimension holding a single flavour looks premature, and is deliberate:
    // it makes `--flavor` part of every build command and run configuration from
    // the start, instead of a migration of all of them on the day the second
    // product appears.
    //
    // No `applicationId` here on purpose — `unit` keeps the base id and
    // `community` takes a suffix when it exists. Overriding it now would rename
    // an app that is already installed, for nothing.
    flavorDimensions += "product"

    productFlavors {
        create("unit") { dimension = "product" }
    }

    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                storeFile = keystoreProperties.getProperty("storeFile")?.let(::file)
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(
                if (hasReleaseKeystore) "release" else "debug",
            )

            // Strip unused code and resources. Flutter contributes its own keep
            // rules through the Gradle plugin, so no project rules are needed
            // until something reflective proves otherwise.
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"))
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
    // The version flutter_local_notifications itself builds against.
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
