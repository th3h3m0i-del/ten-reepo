plugins {
    alias(libs.plugins.android.library)
}

android {
    namespace = "dev.bosz.ceilingcanvas.proposal"
    compileSdk { version = release(37) { minorApiLevel = 2 } }
    defaultConfig {
        minSdk = 37
    }
}

dependencies {
    implementation(project(":model"))
    implementation(project(":commands"))
    testImplementation(libs.junit)
}
