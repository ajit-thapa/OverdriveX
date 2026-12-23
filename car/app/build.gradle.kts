plugins {
    id("com.android.application")
}

android {
    namespace = "dev.overdrivex.car"
    compileSdk = 36

    defaultConfig {
        applicationId = "dev.overdrivex.car"
        minSdk = 28
        targetSdk = 36
        versionCode = 1
        versionName = "0.1.0"
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    lint {
        warningsAsErrors = false
        abortOnError = true
    }
}

dependencies {
    implementation(project(":contract"))
}
