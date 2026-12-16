plugins {
    alias(libs.plugins.android.library)
}

android {
    namespace = "dev.bosz.ceilingcanvas.ai"
    compileSdk { version = release(37) { minorApiLevel = 2 } }
    defaultConfig {
        minSdk = 37
    }
}

dependencies {
    implementation(project(":model"))
    implementation(project(":commands"))
    implementation(libs.litertlm.android)
    api(libs.kotlinx.coroutines.android)
    testImplementation(libs.junit)
}
