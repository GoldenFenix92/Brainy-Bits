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
    // Only redirect if it's the app project or on the same drive to avoid drive root mismatch on Windows
    val isSameDrive = project.projectDir.absolutePath.substringBefore(":")
        .equals(rootProject.projectDir.absolutePath.substringBefore(":"), ignoreCase = true)
    if (project.name == "app" || isSameDrive) {
        project.layout.buildDirectory.value(newSubprojectBuildDir)
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
