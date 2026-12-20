import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Upload key for Google Play, kept out of git (see README → Android release).
val keyProperties = Properties().apply {
    val file = rootProject.file("key.properties")
    if (file.exists()) file.inputStream().use { load(it) }
}

android {
    namespace = "com.ardeman.bedug"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // Store ID. Debug/profile add `.debug`; GitHub APKs add `.github`, so
        // those installs sit beside the Play Store app.
        applicationId = "com.ardeman.bedug"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 29
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    sourceSets.getByName("test").java.srcDir("../../test/android")
    // Profile installs sit beside the store app and reuse the debug launcher icon.
    sourceSets.getByName("profile") {
        res.srcDir("src/debug/res")
    }

    val githubDist = providers.gradleProperty("bedug.distribution").orNull == "github"
    val buildingBundle = gradle.startParameter.taskNames.any {
        it.contains("bundle", ignoreCase = true)
    }
    // Sideload APKs use a distinct name. GitHub release APKs
    // (`flutter build apk -P bedug.distribution=github`) also install their
    // own updates: src/github adds the install permission and file provider.
    // Play builds must not declare REQUEST_INSTALL_PACKAGES.
    if (githubDist || !buildingBundle) {
        sourceSets.getByName("release") {
            res.srcDir("src/github/res")
        }
    }
    if (githubDist) {
        sourceSets.getByName("release") {
            manifest.srcFile("src/github/AndroidManifest.xml")
        }
    }

    signingConfigs {
        if (keyProperties.isNotEmpty()) {
            create("upload") {
                storeFile = file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        debug {
            applicationIdSuffix = ".debug"
        }
        // Flutter's profile build type is created from release; keep it beside
        // the store app as well.
        maybeCreate("profile").apply {
            applicationIdSuffix = ".debug"
        }
        release {
            // Without android/key.properties, release builds are debug-signed:
            // fine for local testing, rejected by Google Play.
            signingConfig = signingConfigs.findByName("upload")
                ?: signingConfigs.getByName("debug")
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
            // Play ships an app bundle with the store ID. APKs are sideload
            // installs and must not replace the Play Store app.
            if (!buildingBundle || githubDist) {
                applicationIdSuffix = ".github"
            }
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
    implementation("androidx.core:core-ktx:1.13.1")
    implementation("androidx.car.app:app:1.7.0")
    testImplementation("junit:junit:4.13.2")
    testImplementation("org.json:json:20240303")
}
