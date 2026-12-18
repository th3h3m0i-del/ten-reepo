plugins {
    alias(libs.plugins.android.application)
    alias(libs.plugins.kotlin.compose)
}

android {
    namespace = "dev.bosz.ceilingcanvas"
    compileSdk { version = release(37) { minorApiLevel = 2 } }
    defaultConfig {
        applicationId = "dev.bosz.ceilingcanvas"
        minSdk = 37
        targetSdk = 37
        versionCode = 1
        versionName = "0.1.0"
        ndk {
            abiFilters += "arm64-v8a"
        }
    }
    buildFeatures {
        compose = true
    }
    buildTypes {
        debug {
            // Perf measurement: pass -PccDebuggable=false to build a non-debuggable APK (default true keeps old behavior).
            isDebuggable = providers.gradleProperty("ccDebuggable").getOrElse("true") != "false"
        }
    }
}

dependencies {
    implementation(platform(libs.androidx.compose.bom))
    implementation(libs.androidx.compose.ui)
    implementation(libs.androidx.compose.ui.graphics)
    implementation(libs.androidx.compose.foundation)
    implementation(libs.androidx.compose.material3)
    implementation(libs.androidx.compose.ui.tooling.preview)
    implementation(libs.androidx.activity.compose)
    implementation(libs.androidx.lifecycle.runtime.compose)
    implementation(libs.androidx.navigation3.runtime)
    implementation(libs.androidx.navigation3.ui)
    implementation(project(":model"))
    implementation(project(":commands"))
    implementation(project(":render"))
    implementation(project(":export-anchor"))
    implementation(project(":storage"))
    implementation(project(":ai"))
    implementation(project(":proposal"))
    debugImplementation(libs.androidx.compose.ui.tooling)
    testImplementation(libs.junit)
}
