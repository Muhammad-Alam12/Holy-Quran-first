allprojects {
    repositories {
        google()
        mavenCentral()
    }
    // v1.5.0 (Play 16 KB page size): androidx.datastore before 1.1.7 ships
    // libdatastore_shared_counter.so built with an old NDK (4 KB-aligned
    // ELF segments). Every plugin that pulls an older datastore gets 1.1.7.
    configurations.configureEach {
        resolutionStrategy.eachDependency {
            if (requested.group == "androidx.datastore") {
                val v = requested.version
                if (v != null && isOlderThan(v, "1.1.7")) {
                    useVersion("1.1.7")
                    because("16 KB page-size aligned native library")
                }
            }
        }
    }
}

/** True when [v] (e.g. "1.1.3", "1.2.0-alpha01") is older than [min]. */
fun isOlderThan(v: String, min: String): Boolean {
    fun parts(s: String) = s.substringBefore('-').split('.').map { it.toIntOrNull() ?: 0 }
    val a = parts(v)
    val b = parts(min)
    for (i in 0 until maxOf(a.size, b.size)) {
        val x = a.getOrElse(i) { 0 }
        val y = b.getOrElse(i) { 0 }
        if (x != y) return x < y
    }
    return false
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

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
