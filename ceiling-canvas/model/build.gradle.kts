plugins {
    alias(libs.plugins.android.library)
}

android {
    namespace = "dev.bosz.ceilingcanvas.model"
    compileSdk { version = release(37) { minorApiLevel = 2 } }
    defaultConfig {
        minSdk = 37
    }
}

dependencies {
    testImplementation(libs.junit)
}
