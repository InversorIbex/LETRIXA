plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
}

// Importar clases necesarias
import java.util.Properties
import java.io.FileInputStream

// Cargar key.properties
val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.letrixa.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatibility = JavaVersion.VERSION_1_8
        // Habilitar desugaring para Java 8+ features
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_1_8.toString()
    }

    defaultConfig {
        applicationId = "com.letrixa.app"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // Multidex si es necesario
        multiDexEnabled = true
    }

    // Configuración de firma
    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            storeFile = keystoreProperties.getProperty("storeFile")?.let { rootProject.file(it) }
            storePassword = keystoreProperties.getProperty("storePassword")
        }
    }

    // AdMob App ID injection — debug/release swap.
    // Production IDs must be passed via -PADMOB_APP_ID_RELEASE on the build CLI
    // or set in ~/.gradle/gradle.properties (never commit them).
    val admobAppIdDebug = (project.findProperty("ADMOB_APP_ID_DEBUG") as String?)
        ?: "ca-app-pub-3940256099942544~3347511713"
    val admobAppIdRelease = (project.findProperty("ADMOB_APP_ID_RELEASE") as String?)
        ?: admobAppIdDebug

    buildTypes {
        getByName("release") {
            signingConfig = signingConfigs.getByName("release")

            // Optimizaciones de release
            isMinifyEnabled = true
            isShrinkResources = true

            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )

            manifestPlaceholders["admobAppId"] = admobAppIdRelease
        }
        getByName("debug") {
            signingConfig = signingConfigs.getByName("debug")
            manifestPlaceholders["admobAppId"] = admobAppIdDebug
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Core library desugaring para Java 8+ API en Android API < 26
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
}
