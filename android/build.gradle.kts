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

// Preventive: some dependencies require compileSdk >= 37, but
// Flutter plugin subprojects default to flutter.compileSdkVersion
// (36) even though :app is 37.
// Force every Android subproject to compileSdk 37; min/target stay
// as each module/spec defines them.
// Register before each subproject is evaluated: registering
// afterEvaluate from a subprojects block fails in CI with
// "Cannot run Project.afterEvaluate when project already
// evaluated" because :app is evaluated early (it already sets
// compileSdk = 37 itself, so it needs no forcing).
gradle.beforeProject {
    val project = this
    project.afterEvaluate {
        project.extensions
            .findByType<com.android.build.gradle.BaseExtension>()
            ?.compileSdkVersion(37)
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
