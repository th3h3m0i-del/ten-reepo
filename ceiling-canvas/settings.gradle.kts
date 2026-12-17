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

rootProject.name = "ceiling-canvas"

include(":app")
include(":model")
include(":commands")
include(":render")
include(":export-anchor")
include(":storage")
include(":ai")
include(":proposal")
