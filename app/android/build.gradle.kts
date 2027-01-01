allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

// Every plugin is built with the same Android tools as the app. Some plugins
// (mp_audio_stream) ask for tools that are too old for their neighbours.
subprojects {
    plugins.withId("com.android.library") {
        extensions.configure<com.android.build.api.variant.LibraryAndroidComponentsExtension> {
            finalizeDsl { plugin ->
                val app = project(":app").extensions
                    .getByType<com.android.build.api.dsl.ApplicationExtension>()
                plugin.ndkVersion = app.ndkVersion
                plugin.compileSdk = maxOf(plugin.compileSdk ?: 0, app.compileSdk!!)
                plugin.defaultConfig.minSdk = app.defaultConfig.minSdk
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
