import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    id("com.google.gms.google-services")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")

if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.al_thaqalayn"
    compileSdk = flutter.compileSdkVersion
    // v1.5.0: NDK r28 (16 KB-aligned native code by default) for Google
    // Play's 16 KB page-size requirement.
    ndkVersion = "28.2.13676358"

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String
            keyPassword = keystoreProperties["keyPassword"] as String
            storeFile = keystoreProperties["storeFile"]?.let { file(it) }
            storePassword = keystoreProperties["storePassword"] as String
        }
    }

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.al_thaqalayn"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // v1.1.0: taken from pubspec.yaml (version: 1.1.0+5)
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        multiDexEnabled = true
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            // v1.1.0 size optimisation: R8 code shrinking/obfuscation + resource
            // shrinking, with keep rules for Firebase, AdMob, notifications and
            // the alarm plugin (proguard-rules.pro, res/raw/keep.xml).
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    // v1.5.0: enableEdgeToEdge() in MainActivity.
    implementation("androidx.activity:activity-ktx:1.9.3")
}

flutter {
    source = "../.."
}


