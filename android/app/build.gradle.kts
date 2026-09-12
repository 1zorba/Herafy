// android/app/build.gradle.kts

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("dev.flutter.flutter-gradle-plugin")
    // قم بتطبيق الإضافة هنا
    id("com.google.gms.google-services")
}

android {
    namespace = "com.example.homeworks"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "27.0.12077973" // تأكد من أن هذا مناسب

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_1_8
        targetCompatfibility = JavaVersion.VERSION_1_8
         isCoreLibraryDesugaringEnabled = true  

    }

    kotlinOptions {
        jvmTarget = "1.8"
    }

    defaultConfig {
        applicationId = "com.example.homeworks"
        minSdk = 23

        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // استيراد Firebase BoM (Bill of Materials)
    implementation(platform("com.google.firebase:firebase-bom:34.4.0")) // استخدم أحدث إصدار من Firebase

    // إضافة تبعيات Firebase التي تحتاجها
    implementation("com.google.firebase:firebase-analytics") // للتحليلات (اختياري)
    
    // <<< هذه هي المكتبة الأساسية للإشعارات
    implementation("com.google.firebase:firebase-messaging")
   coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
 

}
