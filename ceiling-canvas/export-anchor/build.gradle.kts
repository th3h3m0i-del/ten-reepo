plugins {
    alias(libs.plugins.android.library)
}

android {
    namespace = "dev.bosz.ceilingcanvas.exportanchor"
    compileSdk { version = release(37) { minorApiLevel = 2 } }
    defaultConfig {
        minSdk = 37
    }
}

dependencies {
    implementation(project(":model"))
    testImplementation(libs.junit)
}
