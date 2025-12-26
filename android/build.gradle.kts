// android/build.gradle.kts

// 🔹 Plugin Google Services untuk Firebase
buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        classpath("com.google.gms:google-services:4.4.0") // compatible Flutter stable
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:1.8.21")
        classpath("com.android.tools.build:gradle:7.4.2")
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// 🔹 Atur folder build agar tetap rapi
val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()

rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

// 🔹 Pastikan app dievaluasi dulu sebelum subprojects lain
subprojects {
    project.evaluationDependsOn(":app")
}

// 🔹 Task clean
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
