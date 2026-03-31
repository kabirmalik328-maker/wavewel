allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Force consistent versions for certain transitive dependencies to avoid
// Gradle resolution conflicts (e.g., error_prone_annotations).
subprojects {
    configurations.all {
        resolutionStrategy {
            // Keep this in sync with the compileOnly version in app/build.gradle.kts
            force("com.google.errorprone:error_prone_annotations:2.9.0")
        }
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
    
    afterEvaluate {
        tasks.withType<JavaCompile> {
            sourceCompatibility = JavaVersion.VERSION_11.toString()
            targetCompatibility = JavaVersion.VERSION_11.toString()
            options.compilerArgs.add("-Xlint:-options")
            // Suppress noisy unchecked/deprecation warnings coming from some plugins
            // (e.g., firebase_messaging's Java sources). Remove these to see full warnings.
            options.compilerArgs.add("-Xlint:-unchecked")
        }
    }
}
// subprojects {
//     project.evaluationDependsOn(":app")
// }

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
