import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.bignitive.dropchat"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    // Kotlin 2.3 removed the string-based kotlinOptions.jvmTarget in favour of
    // the typed compilerOptions DSL.
    kotlin {
        compilerOptions {
            jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
        }
    }

    defaultConfig {
        applicationId = "com.bignitive.dropchat"
        // Currently 24, which already satisfies the API 23+ floor that
        // google_mobile_ads and flutter_contacts require.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Selected with `flutter build ... --flavor prod|dev`.
    //
    // NB: the production flavor cannot be called "main" — Android reserves
    // that name for the src/main source set, and AGP fails configuration with
    // "Multiple entries with same key: main=[]".
    //
    // The applicationId is the single source of truth for which ad unit IDs
    // the app uses: AppConfig reads it back at runtime (see
    // lib/config/flavor_config.dart), so a `prod` build physically cannot
    // serve test ads and a `dev` build physically cannot serve live ones.
    // Do not add an applicationIdSuffix to `prod` — that id is the published
    // Play listing.
    flavorDimensions += "env"
    productFlavors {
        create("prod") {
            dimension = "env"
            // No suffix: com.bignitive.dropchat
            resValue("string", "app_name", "DropChat")
        }
        create("dev") {
            dimension = "env"
            applicationIdSuffix = ".dev"
            versionNameSuffix = "-dev"
            // Distinct launcher name so the two installs are tellable apart.
            resValue("string", "app_name", "DropChat Dev")
        }
    }

    // Only declare the release signing config when key.properties is actually
    // present; otherwise the `as String` casts below throw and every release
    // build fails with an unrelated-looking error.
    val hasReleaseKeystore = keystorePropertiesFile.exists()

    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = keystoreProperties["storeFile"]?.let { file(it) }
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }
    buildTypes {
        release {
            signingConfig = if (hasReleaseKeystore) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }
}

flutter {
    source = "../.."
}
