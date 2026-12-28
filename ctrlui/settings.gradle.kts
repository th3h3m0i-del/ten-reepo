pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}

rootProject.name = "CtrlUi"

include(
    ":core:common",
    ":core:model",
    ":core:domain",
    ":core:contracts",
    ":core:application",
    ":features:build",
    ":designsystem",
    ":platform:android",
    ":app"
)
