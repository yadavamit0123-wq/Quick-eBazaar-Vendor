import org.gradle.api.tasks.Delete
import org.gradle.api.file.Directory

allprojects {
    repositories {
        google()
        maven { url = uri("https://maven-central.storage-download.googleapis.com/maven2/") }
        mavenCentral()
    }
}

// Move build output to parent build folder
val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

// Ensure :app is evaluated first
subprojects {
    project.evaluationDependsOn(":app")
}

// AGP 9 re-enables lintVital after configuration; skip it on the task graph
// so plugin modules (barcode_scan2, firebase_core, …) cannot crash release packaging.
gradle.taskGraph.whenReady {
    gradle.taskGraph.allTasks
        .filter { it.name.startsWith("lint") }
        .forEach { task ->
            task.enabled = false
            task.onlyIf { false }
        }
}

// Clean task
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
