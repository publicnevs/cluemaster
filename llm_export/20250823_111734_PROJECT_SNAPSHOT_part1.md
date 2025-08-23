# Project Snapshot – 2025-08-23 11:17:34
- Git rev: `721fa95`
- Export format: one fenced section per file (`path` + content).

---
## analysis_options.yaml

```
# This file configures the analyzer, which statically analyzes Dart code to
# check for errors, warnings, and lints.
#
# The issues identified by the analyzer are surfaced in the UI of Dart-enabled
# IDEs (https://dart.dev/tools#ides-and-editors). The analyzer can also be
# invoked from the command line by running `flutter analyze`.

# The following line activates a set of recommended lints for Flutter apps,
# packages, and plugins designed to encourage good coding practices.
include: package:flutter_lints/flutter.yaml

linter:
  # The lint rules applied to this project can be customized in the
  # section below to disable rules from the `package:flutter_lints/flutter.yaml`
  # included above or to enable additional rules. A list of all available lints
  # and their documentation is published at https://dart.dev/lints.
  #
  # Instead of disabling a lint rule for the entire project in the
  # section below, it can also be suppressed for a single line of code
  # or a specific dart file by using the `// ignore: name_of_lint` and
  # `// ignore_for_file: name_of_lint` syntax on the line or in the file
  # producing the lint.
  rules:
    # avoid_print: false  # Uncomment to disable the `avoid_print` rule
    # prefer_single_quotes: true  # Uncomment to enable the `prefer_single_quotes` rule

# Additional information about this file can be found at
# https://dart.dev/guides/language/analysis-options
```

---
## android/app/build.gradle.kts

```
plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.clue_master"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.example.clue_master"
        // HIER IST DIE FINALE ÄNDERUNG
        minSdkVersion(flutter.minSdkVersion)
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
```

---
## android/app/src/debug/AndroidManifest.xml

```
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- The INTERNET permission is required for development. Specifically,
         the Flutter tool needs it to communicate with the running application
         to allow setting breakpoints, to provide hot reload, etc.
    -->
    <uses-permission android:name="android.permission.INTERNET"/>
</manifest>
```

---
## android/app/src/main/AndroidManifest.xml

```
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- Bestehende Berechtigung -->
    <uses-permission android:name="android.permission.CAMERA" />

    <!-- NEUE BERECHTIGUNGEN FÜR GPS -->
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
    <uses-permission android:name="android.permission.RECORD_AUDIO" />
    <uses-feature android:name="android.hardware.nfc" android:required="false" />
    <uses-permission android:name="android.permission.NFC" />
    <uses-permission android:name="android.permission.USE_BIOMETRIC"/>

    <application
        android:label="Mission Control"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher">
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop"
            android:taskAffinity=""
            android:theme="@style/LaunchTheme"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
            android:hardwareAccelerated="true"
            android:windowSoftInputMode="adjustResize">
            <!-- Specifies an Android theme to apply to this Activity as soon as
                 the Android process has started. This theme is visible to the user
                 while the Flutter UI initializes. After that, this theme continues
                 to determine the Window background behind the Flutter UI. -->
            <meta-data
              android:name="io.flutter.embedding.android.NormalTheme"
              android:resource="@style/NormalTheme"
              />
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity>
        <!-- Don't delete the meta-data below.
             This is used by the Flutter tool to generate GeneratedPluginRegistrant.java -->
        <meta-data
            android:name="flutterEmbedding"
            android:value="2" />
    </application>
    <!-- Required to query activities that can process text, see:
         https://developer.android.com/training/package-visibility and
         https://developer.android.com/reference/android/content/Intent#ACTION_PROCESS_TEXT.

         In particular, this is used by the Flutter engine in io.flutter.plugin.text.ProcessTextPlugin. -->
    <queries>
        <intent>
            <action android:name="android.intent.action.PROCESS_TEXT"/>
            <data android:mimeType="text/plain"/>
        </intent>
    </queries>
</manifest>
```

---
## android/app/src/main/java/io/flutter/plugins/GeneratedPluginRegistrant.java

```
package io.flutter.plugins;

import androidx.annotation.Keep;
import androidx.annotation.NonNull;
import io.flutter.Log;

import io.flutter.embedding.engine.FlutterEngine;

/**
 * Generated file. Do not edit.
 * This file is generated by the Flutter tool based on the
 * plugins that support the Android platform.
 */
@Keep
public final class GeneratedPluginRegistrant {
  private static final String TAG = "GeneratedPluginRegistrant";
  public static void registerWith(@NonNull FlutterEngine flutterEngine) {
    try {
      flutterEngine.getPlugins().add(new com.ryanheise.audio_session.AudioSessionPlugin());
    } catch (Exception e) {
      Log.e(TAG, "Error registering plugin audio_session, com.ryanheise.audio_session.AudioSessionPlugin", e);
    }
    try {
      flutterEngine.getPlugins().add(new dev.fluttercommunity.plus.device_info.DeviceInfoPlusPlugin());
    } catch (Exception e) {
      Log.e(TAG, "Error registering plugin device_info_plus, dev.fluttercommunity.plus.device_info.DeviceInfoPlusPlugin", e);
    }
    try {
      flutterEngine.getPlugins().add(new com.mr.flutter.plugin.filepicker.FilePickerPlugin());
    } catch (Exception e) {
      Log.e(TAG, "Error registering plugin file_picker, com.mr.flutter.plugin.filepicker.FilePickerPlugin", e);
    }
    try {
      flutterEngine.getPlugins().add(new com.hemanthraj.fluttercompass.FlutterCompassPlugin());
    } catch (Exception e) {
      Log.e(TAG, "Error registering plugin flutter_compass, com.hemanthraj.fluttercompass.FlutterCompassPlugin", e);
    }
    try {
      flutterEngine.getPlugins().add(new io.flutter.plugins.flutter_plugin_android_lifecycle.FlutterAndroidLifecyclePlugin());
    } catch (Exception e) {
      Log.e(TAG, "Error registering plugin flutter_plugin_android_lifecycle, io.flutter.plugins.flutter_plugin_android_lifecycle.FlutterAndroidLifecyclePlugin", e);
    }
    try {
      flutterEngine.getPlugins().add(new xyz.canardoux.fluttersound.FlutterSound());
    } catch (Exception e) {
      Log.e(TAG, "Error registering plugin flutter_sound, xyz.canardoux.fluttersound.FlutterSound", e);
    }
    try {
      flutterEngine.getPlugins().add(new com.baseflow.geolocator.GeolocatorPlugin());
    } catch (Exception e) {
      Log.e(TAG, "Error registering plugin geolocator_android, com.baseflow.geolocator.GeolocatorPlugin", e);
    }
    try {
      flutterEngine.getPlugins().add(new io.flutter.plugins.imagepicker.ImagePickerPlugin());
    } catch (Exception e) {
      Log.e(TAG, "Error registering plugin image_picker_android, io.flutter.plugins.imagepicker.ImagePickerPlugin", e);
    }
    try {
      flutterEngine.getPlugins().add(new com.ryanheise.just_audio.JustAudioPlugin());
    } catch (Exception e) {
      Log.e(TAG, "Error registering plugin just_audio, com.ryanheise.just_audio.JustAudioPlugin", e);
    }
    try {
      flutterEngine.getPlugins().add(new io.flutter.plugins.localauth.LocalAuthPlugin());
    } catch (Exception e) {
      Log.e(TAG, "Error registering plugin local_auth_android, io.flutter.plugins.localauth.LocalAuthPlugin", e);
    }
    try {
      flutterEngine.getPlugins().add(new dev.steenbakker.mobile_scanner.MobileScannerPlugin());
    } catch (Exception e) {
      Log.e(TAG, "Error registering plugin mobile_scanner, dev.steenbakker.mobile_scanner.MobileScannerPlugin", e);
    }
    try {
      flutterEngine.getPlugins().add(new io.flutter.plugins.pathprovider.PathProviderPlugin());
    } catch (Exception e) {
      Log.e(TAG, "Error registering plugin path_provider_android, io.flutter.plugins.pathprovider.PathProviderPlugin", e);
    }
    try {
      flutterEngine.getPlugins().add(new com.baseflow.permissionhandler.PermissionHandlerPlugin());
    } catch (Exception e) {
      Log.e(TAG, "Error registering plugin permission_handler_android, com.baseflow.permissionhandler.PermissionHandlerPlugin", e);
    }
    try {
      flutterEngine.getPlugins().add(new dev.fluttercommunity.plus.share.SharePlusPlugin());
    } catch (Exception e) {
      Log.e(TAG, "Error registering plugin share_plus, dev.fluttercommunity.plus.share.SharePlusPlugin", e);
    }
    try {
      flutterEngine.getPlugins().add(new fman.ge.smart_auth.SmartAuthPlugin());
    } catch (Exception e) {
      Log.e(TAG, "Error registering plugin smart_auth, fman.ge.smart_auth.SmartAuthPlugin", e);
    }
    try {
      flutterEngine.getPlugins().add(new com.svprdga.torchlight.TorchLightPlugin());
    } catch (Exception e) {
      Log.e(TAG, "Error registering plugin torch_light, com.svprdga.torchlight.TorchLightPlugin", e);
    }
    try {
      flutterEngine.getPlugins().add(new io.flutter.plugins.urllauncher.UrlLauncherPlugin());
    } catch (Exception e) {
      Log.e(TAG, "Error registering plugin url_launcher_android, io.flutter.plugins.urllauncher.UrlLauncherPlugin", e);
    }
    try {
      flutterEngine.getPlugins().add(new com.benjaminabel.vibration.VibrationPlugin());
    } catch (Exception e) {
      Log.e(TAG, "Error registering plugin vibration, com.benjaminabel.vibration.VibrationPlugin", e);
    }
    try {
      flutterEngine.getPlugins().add(new io.flutter.plugins.videoplayer.VideoPlayerPlugin());
    } catch (Exception e) {
      Log.e(TAG, "Error registering plugin video_player_android, io.flutter.plugins.videoplayer.VideoPlayerPlugin", e);
    }
  }
}
```

---
## android/app/src/main/kotlin/com/example/clue_master/MainActivity.kt

```
package com.example.clue_master

// WICHTIG: FlutterActivity wird durch FlutterFragmentActivity ersetzt
import io.flutter.embedding.android.FlutterFragmentActivity

class MainActivity: FlutterFragmentActivity() {
}
```

---
## android/app/src/main/res/drawable/launch_background.xml

```
<?xml version="1.0" encoding="utf-8"?>
<!-- Modify this file to customize your launch splash screen -->
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:drawable="@android:color/white" />

    <!-- You can insert your own image assets here -->
    <!-- <item>
        <bitmap
            android:gravity="center"
            android:src="@mipmap/launch_image" />
    </item> -->
</layer-list>
```

---
## android/app/src/main/res/drawable-v21/launch_background.xml

```
<?xml version="1.0" encoding="utf-8"?>
<!-- Modify this file to customize your launch splash screen -->
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:drawable="?android:colorBackground" />

    <!-- You can insert your own image assets here -->
    <!-- <item>
        <bitmap
            android:gravity="center"
            android:src="@mipmap/launch_image" />
    </item> -->
</layer-list>
```

---
## android/app/src/main/res/values/styles.xml

```
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <!-- Theme applied to the Android Window while the process is starting when the OS's Dark Mode setting is off -->
    <style name="LaunchTheme" parent="@android:style/Theme.Light.NoTitleBar">
        <!-- Show a splash screen on the activity. Automatically removed when
             the Flutter engine draws its first frame -->
        <item name="android:windowBackground">@drawable/launch_background</item>
    </style>
    <!-- Theme applied to the Android Window as soon as the process has started.
         This theme determines the color of the Android Window while your
         Flutter UI initializes, as well as behind your Flutter UI while its
         running.

         This Theme is only used starting with V2 of Flutter's Android embedding. -->
    <style name="NormalTheme" parent="@android:style/Theme.Light.NoTitleBar">
        <item name="android:windowBackground">?android:colorBackground</item>
    </style>
</resources>
```

---
## android/app/src/main/res/values-night/styles.xml

```
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <!-- Theme applied to the Android Window while the process is starting when the OS's Dark Mode setting is on -->
    <style name="LaunchTheme" parent="@android:style/Theme.Black.NoTitleBar">
        <!-- Show a splash screen on the activity. Automatically removed when
             the Flutter engine draws its first frame -->
        <item name="android:windowBackground">@drawable/launch_background</item>
    </style>
    <!-- Theme applied to the Android Window as soon as the process has started.
         This theme determines the color of the Android Window while your
         Flutter UI initializes, as well as behind your Flutter UI while its
         running.

         This Theme is only used starting with V2 of Flutter's Android embedding. -->
    <style name="NormalTheme" parent="@android:style/Theme.Black.NoTitleBar">
        <item name="android:windowBackground">?android:colorBackground</item>
    </style>
</resources>
```

---
## android/app/src/main/res/xml/nfc_tech_filter.xml

```
<?xml version="1.0" encoding="utf-8"?>
<resources xmlns:xliff="urn:oasis:names:tc:xliff:document:1.2">
    <tech-list>
        <tech>android.nfc.tech.Ndef</tech>
        <tech>android.nfc.tech.NdefFormatable</tech>
    </tech-list>
    <tech-list>
        <tech>android.nfc.tech.NfcA</tech>
    </tech-list>
    <tech-list>
        <tech>android.nfc.tech.NfcB</tech>
    </tech-list>
    <tech-list>
        <tech>android.nfc.tech.NfcF</tech>
    </tech-list>
    <tech-list>
        <tech>android.nfc.tech.NfcV</tech>
    </tech-list>
    <tech-list>
        <tech>android.nfc.tech.IsoDep</tech>
    </tech-list>
</resources>
```

---
## android/app/src/profile/AndroidManifest.xml

```
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- The INTERNET permission is required for development. Specifically,
         the Flutter tool needs it to communicate with the running application
         to allow setting breakpoints, to provide hot reload, etc.
    -->
    <uses-permission android:name="android.permission.INTERNET"/>
</manifest>
```

---
## android/build.gradle.kts

```
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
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
```

---
## android/gradle/wrapper/gradle-wrapper.properties

```
distributionBase=GRADLE_USER_HOME
distributionPath=wrapper/dists
zipStoreBase=GRADLE_USER_HOME
zipStorePath=wrapper/dists
distributionUrl=https\://services.gradle.org/distributions/gradle-8.12-all.zip
```

---
## android/gradle.properties

```
org.gradle.jvmargs=-Xmx8G -XX:MaxMetaspaceSize=4G -XX:ReservedCodeCacheSize=512m -XX:+HeapDumpOnOutOfMemoryError
android.useAndroidX=true
android.enableJetifier=true
```

---
## android/gradlew.bat

```
@if "%DEBUG%" == "" @echo off
@rem ##########################################################################
@rem
@rem  Gradle startup script for Windows
@rem
@rem ##########################################################################

@rem Set local scope for the variables with windows NT shell
if "%OS%"=="Windows_NT" setlocal

@rem Add default JVM options here. You can also use JAVA_OPTS and GRADLE_OPTS to pass JVM options to this script.
set DEFAULT_JVM_OPTS=

set DIRNAME=%~dp0
if "%DIRNAME%" == "" set DIRNAME=.
set APP_BASE_NAME=%~n0
set APP_HOME=%DIRNAME%

@rem Find java.exe
if defined JAVA_HOME goto findJavaFromJavaHome

set JAVA_EXE=java.exe
%JAVA_EXE% -version >NUL 2>&1
if "%ERRORLEVEL%" == "0" goto init

echo.
echo ERROR: JAVA_HOME is not set and no 'java' command could be found in your PATH.
echo.
echo Please set the JAVA_HOME variable in your environment to match the
echo location of your Java installation.

goto fail

:findJavaFromJavaHome
set JAVA_HOME=%JAVA_HOME:"=%
set JAVA_EXE=%JAVA_HOME%/bin/java.exe

if exist "%JAVA_EXE%" goto init

echo.
echo ERROR: JAVA_HOME is set to an invalid directory: %JAVA_HOME%
echo.
echo Please set the JAVA_HOME variable in your environment to match the
echo location of your Java installation.

goto fail

:init
@rem Get command-line arguments, handling Windowz variants

if not "%OS%" == "Windows_NT" goto win9xME_args
if "%@eval[2+2]" == "4" goto 4NT_args

:win9xME_args
@rem Slurp the command line arguments.
set CMD_LINE_ARGS=
set _SKIP=2

:win9xME_args_slurp
if "x%~1" == "x" goto execute

set CMD_LINE_ARGS=%*
goto execute

:4NT_args
@rem Get arguments from the 4NT Shell from JP Software
set CMD_LINE_ARGS=%$

:execute
@rem Setup the command line

set CLASSPATH=%APP_HOME%\gradle\wrapper\gradle-wrapper.jar

@rem Execute Gradle
"%JAVA_EXE%" %DEFAULT_JVM_OPTS% %JAVA_OPTS% %GRADLE_OPTS% "-Dorg.gradle.appname=%APP_BASE_NAME%" -classpath "%CLASSPATH%" org.gradle.wrapper.GradleWrapperMain %CMD_LINE_ARGS%

:end
@rem End local scope for the variables with windows NT shell
if "%ERRORLEVEL%"=="0" goto mainEnd

:fail
rem Set variable GRADLE_EXIT_CONSOLE if you need the _script_ return code instead of
rem the _cmd.exe /c_ return code!
if  not "" == "%GRADLE_EXIT_CONSOLE%" exit 1
exit /b 1

:mainEnd
if "%OS%"=="Windows_NT" endlocal

:omega
```

---
## android/local.properties

```
sdk.dir=C:\\Users\\mail2\\AppData\\Local\\Android\\sdk
flutter.sdk=C:\\flutter
flutter.buildMode=release
flutter.versionName=1.0.0
flutter.versionCode=1
```

---
## android/settings.gradle.kts

```
pluginManagement {
    val flutterSdkPath = run {
        val properties = java.util.Properties()
        file("local.properties").inputStream().use { properties.load(it) }
        val flutterSdkPath = properties.getProperty("flutter.sdk")
        require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
        flutterSdkPath
    }

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "8.7.3" apply false
    id("org.jetbrains.kotlin.android") version "2.1.0" apply false
}

include(":app")
```

---
## assets/codes.json

```
{
  "codeA": {
    "type": "text",
    "content": "Gehe zum Brunnen hinter der Kapelle."
  },
  "codeB": {
    "type": "image",
    "content": "assets/images/image1.jpg",
    "description": "Dies ist ein Hinweistext unter dem Bild."
  },
  "codeC": {
    "type": "text",
    "content": "Suche die alte Holzbrücke am Fluss."
  },
  "code65D": {
    "type": "image",
    "content": "assets/images/image2.jpg"
  }
}
```

---
## assets/hunts.json

```
[
  {
    "name": "Meine erste Schnitzeljagd",
    "clues": {
      "START": {
        "solved": false,
        "type": "text",
        "content": "Willkommen zur Schnitzeljagd! Der erste Code ist 'RAETSEL1'.",
        "description": "Lies den Text genau.",
        "question": null,
        "answer": null,
        "options": null,
        "hint1": null,
        "hint2": null,
        "rewardText": null
      },
      "RAETSEL1": {
        "solved": false,
        "type": "image",
        "content": "assets/images/image1.jpg",
        "description": "Schau dir diesen Mann genau an.",
        "question": "Welche Farbe hat die Kappe dieser Person?",
        "answer": "Schwarz",
        "options": [
          "Blau",
          "Schwarz",
          "Grün"
        ],
        "hint1": "Es ist eine dunkle Farbe.",
        "hint2": "Die Farbe beginnt mit S.",
        "rewardText": "Sehr gut! Der nächste Code lautet 'BRUNNEN'."
      }
    }
  }
]
```

---
## ios/Flutter/flutter_export_environment.sh

```
#!/bin/sh
# This is a generated file; do not edit or check into version control.
export "FLUTTER_ROOT=c:\flutter"
export "FLUTTER_APPLICATION_PATH=C:\Users\mail2\clue_master"
export "COCOAPODS_PARALLEL_CODE_SIGN=true"
export "FLUTTER_TARGET=lib\main.dart"
export "FLUTTER_BUILD_DIR=build"
export "FLUTTER_BUILD_NAME=1.0.0"
export "FLUTTER_BUILD_NUMBER=1"
export "FLUTTER_CLI_BUILD_MODE=debug"
export "DART_OBFUSCATION=false"
export "TRACK_WIDGET_CREATION=true"
export "TREE_SHAKE_ICONS=false"
export "PACKAGE_CONFIG=.dart_tool/package_config.json"
```

---
## ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json

```
{
  "images" : [
    {
      "size" : "20x20",
      "idiom" : "iphone",
      "filename" : "Icon-App-20x20@2x.png",
      "scale" : "2x"
    },
    {
      "size" : "20x20",
      "idiom" : "iphone",
      "filename" : "Icon-App-20x20@3x.png",
      "scale" : "3x"
    },
    {
      "size" : "29x29",
      "idiom" : "iphone",
      "filename" : "Icon-App-29x29@1x.png",
      "scale" : "1x"
    },
    {
      "size" : "29x29",
      "idiom" : "iphone",
      "filename" : "Icon-App-29x29@2x.png",
      "scale" : "2x"
    },
    {
      "size" : "29x29",
      "idiom" : "iphone",
      "filename" : "Icon-App-29x29@3x.png",
      "scale" : "3x"
    },
    {
      "size" : "40x40",
      "idiom" : "iphone",
      "filename" : "Icon-App-40x40@2x.png",
      "scale" : "2x"
    },
    {
      "size" : "40x40",
      "idiom" : "iphone",
      "filename" : "Icon-App-40x40@3x.png",
      "scale" : "3x"
    },
    {
      "size" : "60x60",
      "idiom" : "iphone",
      "filename" : "Icon-App-60x60@2x.png",
      "scale" : "2x"
    },
    {
      "size" : "60x60",
      "idiom" : "iphone",
      "filename" : "Icon-App-60x60@3x.png",
      "scale" : "3x"
    },
    {
      "size" : "20x20",
      "idiom" : "ipad",
      "filename" : "Icon-App-20x20@1x.png",
      "scale" : "1x"
    },
    {
      "size" : "20x20",
      "idiom" : "ipad",
      "filename" : "Icon-App-20x20@2x.png",
      "scale" : "2x"
    },
    {
      "size" : "29x29",
      "idiom" : "ipad",
      "filename" : "Icon-App-29x29@1x.png",
      "scale" : "1x"
    },
    {
      "size" : "29x29",
      "idiom" : "ipad",
      "filename" : "Icon-App-29x29@2x.png",
      "scale" : "2x"
    },
    {
      "size" : "40x40",
      "idiom" : "ipad",
      "filename" : "Icon-App-40x40@1x.png",
      "scale" : "1x"
    },
    {
      "size" : "40x40",
      "idiom" : "ipad",
      "filename" : "Icon-App-40x40@2x.png",
      "scale" : "2x"
    },
    {
      "size" : "76x76",
      "idiom" : "ipad",
      "filename" : "Icon-App-76x76@1x.png",
      "scale" : "1x"
    },
    {
      "size" : "76x76",
      "idiom" : "ipad",
      "filename" : "Icon-App-76x76@2x.png",
      "scale" : "2x"
    },
    {
      "size" : "83.5x83.5",
      "idiom" : "ipad",
      "filename" : "Icon-App-83.5x83.5@2x.png",
      "scale" : "2x"
    },
    {
      "size" : "1024x1024",
      "idiom" : "ios-marketing",
      "filename" : "Icon-App-1024x1024@1x.png",
      "scale" : "1x"
    }
  ],
  "info" : {
    "version" : 1,
    "author" : "xcode"
  }
}
```

---
## ios/Runner/Assets.xcassets/LaunchImage.imageset/Contents.json

```
{
  "images" : [
    {
      "idiom" : "universal",
      "filename" : "LaunchImage.png",
      "scale" : "1x"
    },
    {
      "idiom" : "universal",
      "filename" : "LaunchImage@2x.png",
      "scale" : "2x"
    },
    {
      "idiom" : "universal",
      "filename" : "LaunchImage@3x.png",
      "scale" : "3x"
    }
  ],
  "info" : {
    "version" : 1,
    "author" : "xcode"
  }
}
```

---
## ios/Runner/Assets.xcassets/LaunchImage.imageset/README.md

```
# Launch Screen Assets

You can customize the launch screen with your own desired assets by replacing the image files in this directory.

You can also do it by opening your Flutter project's Xcode project with `open ios/Runner.xcworkspace`, selecting `Runner/Assets.xcassets` in the Project Navigator and dropping in the desired images.
```

---
## lib/core/services/api_keys.dart

```
// lib/core/services/api_keys.dart

// WICHTIG: Diese Datei MUSS in deiner .gitignore-Datei aufgeführt sein!
// Trage hier deinen persönlichen Gemini API-Schlüssel ein.
const String geminiApiKey = "AIzaSyBHFsLIx_Mt1dFikpVxhX1Cf5Yo7_Gb6g8";
```

---
## lib/core/services/auth_service.dart

```
// lib/core/services/auth_service.dart

import 'package:flutter/foundation.dart';

/// Ein einfacher Service, der den Admin-Login-Status verwaltet.
/// Verwendet das Singleton-Muster, um eine einzige Instanz in der App zu gewährleisten.
class AuthService {
  // Singleton-Implementierung
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  DateTime? _lastLoginTime;

  /// Setzt den Zeitstempel des Logins auf die aktuelle Zeit.
  void login() {
    _lastLoginTime = DateTime.now();
    debugPrint("AuthService: Admin session started at $_lastLoginTime");
  }

  /// Prüft, ob die Admin-Sitzung noch gültig ist (weniger als 5 Minuten alt).
  bool isSessionValid() {
    if (_lastLoginTime == null) {
      return false;
    }
    final bool isValid = DateTime.now().difference(_lastLoginTime!).inMinutes < 5;
    debugPrint("AuthService: Checking session. Valid: $isValid");
    return isValid;
  }
}
```

---
## lib/core/services/clue_service.dart

```
// lib/core/services/clue_service.dart

import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:archive/archive_io.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:uuid/uuid.dart';

import '../../data/models/hunt_progress.dart';
import 'api_keys.dart';
import '../../data/models/hunt.dart';
import '../../data/models/clue.dart';
import '../../data/models/item.dart';

class ClueService {
  static const String _huntsFileName = 'hunts.json';
  static const String _settingsFileName = 'admin_settings.json';
  static const String _progressHistoryFileName = 'progress_history.json';
  static const String _ongoingProgressFileName = 'ongoing_progress.json';
  static const String _globalItemsFileName = 'global_items.json';
  static const _uuid = Uuid();

  static final List<Item> _defaultGlobalItems = [
    Item(
      id: 'tool_flashlight',
      name: 'Taschenlampe',
      thumbnailPath: 'assets/items/placeholder.png',
      contentType: ItemContentType.interactive_widget,
      content: 'flashlight',
      description: 'Ein helles LED-Licht, um dunkle Ecken zu erleuchten.',
      itemCategory: ItemCategory.INTERACTIVE,
    ),
    Item(
      id: 'tool_caesar_cipher',
      name: 'Caesar-Chiffre',
      thumbnailPath: 'assets/items/placeholder.png',
      contentType: ItemContentType.interactive_widget,
      content: 'caesar_cipher',
      description: 'Ein Werkzeug zum Ver- und Entschlüsseln von Caesar-Chiffren.',
      itemCategory: ItemCategory.INTERACTIVE,
    ),
    Item(
      id: 'info_morse_alphabet',
      name: 'Morse-Alphabet',
      thumbnailPath: 'assets/items/placeholder.png',
      contentType: ItemContentType.text,
      content: 'A=.- B=-... C=-.-. ...',
      description: 'Eine Referenztabelle für das internationale Morse-Alphabet.',
      itemCategory: ItemCategory.INFO,
    ),
  ];

  Future<List<Hunt>> loadHunts() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_huntsFileName');
    try {
      if (!await file.exists()) {
        final assetJson = await rootBundle.loadString('assets/$_huntsFileName');
        await file.writeAsString(assetJson);
      }
      final jsonStr = await file.readAsString();
      final List<dynamic> decodedList = jsonDecode(jsonStr);
      return decodedList.map((json) => Hunt.fromJson(json)).toList();
    } catch (e) {
      debugPrint("❌ Fehler beim Laden der Mission: $e");
      return [];
    }
  }

  Future<void> saveHunts(List<Hunt> hunts) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_huntsFileName');
    final List<Map<String, dynamic>> jsonList =
        hunts.map((hunt) => hunt.toJson()).toList();
    await file.writeAsString(jsonEncode(jsonList));
    debugPrint("💾 Alle Missionen gespeichert.");
  }

  Future<void> resetHuntProgress(Hunt hunt) async {
    final allHunts = await loadHunts();
    final huntIndex = allHunts.indexWhere((h) => h.name == hunt.name);

    if (huntIndex != -1) {
      allHunts[huntIndex].clues.forEach((code, clue) {
        clue.solved = false;
        clue.hasBeenViewed = false;
        clue.viewedTimestamp = null;
      });
      for (var trigger in allHunts[huntIndex].geofenceTriggers) {
        trigger.hasBeenTriggered = false;
      }
      await saveHunts(allHunts);
      debugPrint("🔄 Fortschritt für '${hunt.name}' zurückgesetzt.");
    }
  }
  
  Future<Map<String, HuntProgress>> loadOngoingProgress() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_ongoingProgressFileName');
    try {
      if (!await file.exists() || await file.readAsString() == '') {
        return {};
      }
      final jsonStr = await file.readAsString();
      final Map<String, dynamic> decodedMap = jsonDecode(jsonStr);
      return decodedMap.map(
        (key, value) => MapEntry(key, HuntProgress.fromJson(value)),
      );
    } catch (e) {
      debugPrint("❌ Fehler beim Laden der laufenden Spielstände: $e");
      return {};
    }
  }

  Future<void> saveOngoingProgress(Map<String, HuntProgress> allProgress) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_ongoingProgressFileName');
    final Map<String, dynamic> jsonMap = allProgress.map(
      (key, value) => MapEntry(key, value.toJson()),
    );
    await file.writeAsString(jsonEncode(jsonMap));
    debugPrint("💾 Laufende Spielstände gespeichert.");
  }

  Future<void> saveHuntProgressToHistory(HuntProgress progress) async {
    final allProgress = await loadHuntProgressHistory();
    allProgress.add(progress);
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_progressHistoryFileName');
    final List<Map<String, dynamic>> jsonList =
        allProgress.map((p) => p.toJson()).toList();
    await file.writeAsString(jsonEncode(jsonList));
    debugPrint("🏆 Neuer Erfolg für '${progress.huntName}' in der Ruhmeshalle gespeichert.");
  }

  Future<List<HuntProgress>> loadHuntProgressHistory() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_progressHistoryFileName');
    try {
      if (!await file.exists()) return [];
      final jsonStr = await file.readAsString();
      if (jsonStr.isEmpty) return [];
      final List<dynamic> decodedList = jsonDecode(jsonStr);
      return decodedList.map((json) => HuntProgress.fromJson(json)).toList();
    } catch (e) {
      debugPrint("❌ Fehler beim Laden der Statistik-Historie: $e");
      return [];
    }
  }

  Future<List<Item>> loadGlobalItems() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_globalItemsFileName');
    List<Item> items = [];
    try {
      if (await file.exists()) {
        final jsonStr = await file.readAsString();
        if (jsonStr.isNotEmpty) {
          final List<dynamic> decodedList = jsonDecode(jsonStr);
          items = decodedList.map((json) => Item.fromJson(json)).toList();
        }
      }
      
      bool wasModified = await _ensureDefaultGlobalItems(items);
      if (wasModified) {
        await saveGlobalItems(items);
      }

      return items;
    } catch (e) {
      debugPrint("❌ Fehler beim Laden der globalen Items: $e");
      return [];
    }
  }

  Future<void> saveGlobalItems(List<Item> items) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_globalItemsFileName');
    final List<Map<String, dynamic>> jsonList =
        items.map((item) => item.toJson()).toList();
    await file.writeAsString(jsonEncode(jsonList));
    debugPrint("💾 Globale Werkzeugkiste gespeichert.");
  }

  Future<bool> _ensureDefaultGlobalItems(List<Item> existingItems) async {
    bool modified = false;
    final existingIds = existingItems.map((item) => item.id).toSet();

    for (final defaultItem in _defaultGlobalItems) {
      if (!existingIds.contains(defaultItem.id)) {
        existingItems.add(defaultItem);
        modified = true;
        debugPrint("🔧 Standard-Werkzeug '${defaultItem.name}' wurde zur globalen Liste hinzugefügt.");
      }
    }
    return modified;
  }
  // --- Methoden für Import & Export ---
  
  Future<void> exportHunt(Hunt hunt, BuildContext context) async {
    try {
      final tempDir = await getTemporaryDirectory();
      final archive = Archive();
      final mediaFilesToPack = <File>{};

      final exportHunt = Hunt.fromJson(hunt.toJson());
      final Map<String, Clue> updatedClues = {};

      for (var entry in exportHunt.clues.entries) {
        final clue = entry.value;
        String newContent = clue.content;

        if (clue.content.startsWith('file://')) {
          final file = File(clue.content.replaceFirst('file://', ''));
          if (await file.exists()) {
            mediaFilesToPack.add(file);
            newContent = 'media/${file.path.split('/').last}';
          } else {
            debugPrint("⚠️ Datei nicht gefunden, wird ignoriert: ${file.path}");
          }
        }
        
        final clueJson = clue.toJson();
        clueJson['content'] = newContent;
        clueJson['solved'] = false;
        clueJson['hasBeenViewed'] = false;
        updatedClues[entry.key] = Clue.fromJson(entry.key, clueJson);
      }
      exportHunt.clues = updatedClues;

      for (var file in mediaFilesToPack) {
        final bytes = await file.readAsBytes();
        archive.addFile(
            ArchiveFile('media/${file.path.split('/').last}', bytes.length, bytes));
      }

      final huntJsonString = jsonEncode(exportHunt.toJson());
      archive.addFile(
          ArchiveFile('hunt.json', huntJsonString.length, utf8.encode(huntJsonString)));

      final zipEncoder = ZipEncoder();
      final zipData = zipEncoder.encode(archive);
      if (zipData == null) {
        throw Exception("Fehler beim Erstellen der ZIP-Datei.");
      }

      final sanitizedHuntName = hunt.name.replaceAll(RegExp(r'[\\/*?:"<>|]'), '_');
      final exportFile = File('${tempDir.path}/$sanitizedHuntName.cluemaster');
      await exportFile.writeAsBytes(zipData);

      final box = context.findRenderObject() as RenderBox?;
      if (box != null) {
        await Share.shareXFiles(
          [XFile(exportFile.path)],
          text: 'Hier ist die Mission "${hunt.name}"!',
          sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
        );
      } else {
        await Share.shareXFiles(
          [XFile(exportFile.path)],
          text: 'Hier ist die Mission "${hunt.name}"!',
        );
      }
    } catch (e) {
      debugPrint("❌ Fehler beim Exportieren der Jagd: $e");
      rethrow;
    }
  }

  Future<String?> importHunt() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
    );

    if (result == null || result.files.single.path == null) {
      return null;
    }

    try {
      final importFile = File(result.files.single.path!);
      
      if (!importFile.path.toLowerCase().endsWith('.cluemaster')) {
          throw Exception("Die ausgewählte Datei ist keine .cluemaster-Datei.");
      }

      final bytes = await importFile.readAsBytes();
      final archive = ZipDecoder().decodeBytes(bytes);

      final huntJsonFile = archive.findFile('hunt.json');
      if (huntJsonFile == null) throw Exception("Datei 'hunt.json' nicht im Archiv gefunden.");
      
      final huntJsonString = utf8.decode(huntJsonFile.content as List<int>);
      final importedHuntData = jsonDecode(huntJsonString);
      Hunt huntToSave = Hunt.fromJson(importedHuntData);

      final appDir = await getApplicationDocumentsDirectory();
      for (var file in archive.files) {
        if (file.name.startsWith('media/')) {
          final mediaFile = File('${appDir.path}/${file.name}');
          await mediaFile.create(recursive: true);
          await mediaFile.writeAsBytes(file.content as List<int>);
        }
      }

      final Map<String, Clue> updatedClues = {};
      for (var entry in huntToSave.clues.entries) {
        final clue = entry.value;
        String newContent = clue.content;
        if (clue.content.startsWith('media/')) {
          newContent = 'file://${appDir.path}/${clue.content}';
        }
        final clueJson = clue.toJson();
        clueJson['content'] = newContent;
        updatedClues[entry.key] = Clue.fromJson(entry.key, clueJson);
      }
      huntToSave.clues = updatedClues;

      final allHunts = await loadHunts();
      
      if (allHunts.any((h) => h.name.toLowerCase() == huntToSave.name.toLowerCase())) {
        String originalName = huntToSave.name;
        int counter = 1;
        String newName;
        do {
          newName = '$originalName ($counter)';
          counter++;
        } while (allHunts.any((h) => h.name.toLowerCase() == newName.toLowerCase()));
        
        huntToSave = Hunt(
          name: newName,
          clues: huntToSave.clues,
          briefingText: huntToSave.briefingText,
          briefingImageUrl: huntToSave.briefingImageUrl,
          targetTimeInMinutes: huntToSave.targetTimeInMinutes,
          items: huntToSave.items,
          startingItemIds: huntToSave.startingItemIds,
          geofenceTriggers: huntToSave.geofenceTriggers,
          primaryColorHex: huntToSave.primaryColorHex,
          fontFamily: huntToSave.fontFamily,
          clueOrder: huntToSave.clueOrder,
        );
      }

      allHunts.add(huntToSave);
      await saveHunts(allHunts);
      
      return huntToSave.name;
    } catch (e) {
      debugPrint("❌ Fehler beim Importieren der Jagd: $e");
      return "ERROR";
    }
  }

  // --- Methoden für Admin-Passwort ---

  Future<String> loadAdminPassword() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/$_settingsFileName');
      if (await file.exists()) {
        final jsonStr = await file.readAsString();
        final Map<String, dynamic> settings = jsonDecode(jsonStr);
        return settings['admin_password'] ?? 'admin123';
      } else {
        return 'admin123';
      }
    } catch (e) {
      debugPrint("❌ Fehler beim Laden des Admin-Passworts: $e");
      return 'admin123';
    }
  }

  Future<void> saveAdminPassword(String password) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$_settingsFileName');
    final settings = {'admin_password': password};
    await file.writeAsString(jsonEncode(settings));
    debugPrint("🔑 Admin-Passwort aktualisiert.");
  }
/// **TEXT-ASSISTENT:** Generiert eine komplette Mission basierend auf einem Prompt.
  Future<String?> generateMissionWithAi(String prompt) async {
    if (geminiApiKey.isEmpty || geminiApiKey == "DEIN_GEMINI_API_KEY") {
      throw Exception('Gemini API Key ist nicht konfiguriert.');
    }
    
    final model = GenerativeModel(model: 'gemini-1.5-flash-latest', apiKey: geminiApiKey);
    final content = [Content.text(prompt)];
    
    try {
      final response = await model.generateContent(content);
      return response.text;
    } catch (e) {
      debugPrint("❌ Fehler beim Generieren der Mission: $e");
      rethrow;
    }
  }

  /// **BILD-KÜNSTLER (DALL-E 2):** Generiert ein Bild, speichert es und gibt die Datei zurück.
  Future<File?> generateAndSaveImage(String prompt) async {
    debugPrint("🤖 Starte DALL-E 2 Bildgenerierung für Prompt: '$prompt'");

    // Liest den Schlüssel sicher aus der .env-Datei
    final openAiApiKey = dotenv.env['OPENAI_API_KEY'];

    if (openAiApiKey == null || openAiApiKey.isEmpty) {
      throw Exception('OpenAI API Key nicht in .env-Datei gefunden.');
    }

    final url = Uri.parse('https://api.openai.com/v1/images/generations');

    final requestBody = jsonEncode({
      "model": "dall-e-2", // Günstigstes Modell
      "prompt": prompt,
      "n": 1,
      "size": "1024x1024", // Standard-Qualität
      "response_format": "b64_json"
    });

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $openAiApiKey',
        },
        body: requestBody,
      );

      if (response.statusCode == 200) {
        final responseBody = jsonDecode(response.body);
        
        final imageBase64 = responseBody['data'][0]['b64_json'];
        final imageBytes = base64Decode(imageBase64);
        
        final dir = await getApplicationDocumentsDirectory();
        final fileName = 'ki-bild-${_uuid.v4()}.png';
        final imageFile = File('${dir.path}/$fileName');
        await imageFile.writeAsBytes(imageBytes);
        
        debugPrint("🖼️ DALL-E 2-Bild erfolgreich gespeichert unter: ${imageFile.path}");
        return imageFile;

      } else {
        throw Exception('OpenAI API-Fehler (${response.statusCode}): ${response.body}');
      }
    } catch (e) {
      debugPrint("❌ Fehler bei der KI-Bildgenerierung: $e");
      rethrow;
    }
  }
}
```

---
## lib/core/services/sound_service.dart

```
// lib/core/services/sound_service.dart

import 'package:just_audio/just_audio.dart';

// Enum MUSS außerhalb der Klasse deklariert werden.
enum SoundEffect {
  success,
  failure,
  clueUnlocked,
  buttonClick,
  appStart
}

class SoundService {
  final AudioPlayer _player = AudioPlayer();

  // Die Map, die unsere Enum-Werte auf die Dateinamen abbildet.
  final Map<SoundEffect, String> _soundFiles = {
    SoundEffect.success: 'assets/audio/success.mp3',
    SoundEffect.failure: 'assets/audio/failure.mp3',
    SoundEffect.clueUnlocked: 'assets/audio/clue_unlocked.mp3',
    SoundEffect.buttonClick: 'assets/audio/button_click.mp3',
    SoundEffect.appStart: 'assets/audio/app_start.mp3',
  };

  Future<void> playSound(SoundEffect sound) async {
    try {
      final assetPath = _soundFiles[sound];
      if (assetPath != null) {
        if (_player.playing) {
          await _player.stop();
        }
        await _player.setAsset(assetPath);
        await _player.play();
      }
    } catch (e) {
      // Dieser Print-Befehl ist nützlich für die Fehlersuche.
      // ignore: avoid_print
      print("Fehler beim Abspielen von Sound '$sound': $e");
    }
  }

  void dispose() {
    _player.dispose();
  }
}
```

---
## lib/data/models/clue.dart

```
// lib/data/models/clue.dart

// HINZUGEFÜGT: Eine Klasse für einen einzelnen Schritt der Wegbeschreibung
class PathStep {
  final String direction; // z.B. "Nord", "Südost"
  final int distance; // in Metern

  PathStep({required this.direction, required this.distance});

  factory PathStep.fromJson(Map<String, dynamic> json) {
    return PathStep(
      direction: json['direction'],
      distance: json['distance'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'direction': direction,
      'distance': distance,
    };
  }
}


// Eine Klasse, die eine einzelne "Wenn-Dann-Regel" für ein Item definiert.
class ItemInteraction {
  final String itemId; // WENN dieses Item benutzt wird...
  final String successContent; // DANN ist das der neue Inhalt...
  final String successContentType; // ...vom Typ 'image' oder 'text'.
  final String? successDescription; // Optional: Ein neuer Beschreibungstext.
  final String? failureMessage; // Optional: Eine Nachricht für falsche Items.
  bool hasBeenUsed; // Speichert, ob diese Interaktion schon ausgelöst wurde.

  ItemInteraction({
    required this.itemId,
    required this.successContent,
    required this.successContentType,
    this.successDescription,
    this.failureMessage,
    this.hasBeenUsed = false,
  });

  factory ItemInteraction.fromJson(Map<String, dynamic> json) {
    return ItemInteraction(
      itemId: json['itemId'],
      successContent: json['successContent'],
      successContentType: json['successContentType'],
      successDescription: json['successDescription'],
      failureMessage: json['failureMessage'],
      hasBeenUsed: json['hasBeenUsed'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'itemId': itemId,
      'successContent': successContent,
      'successContentType': successContentType,
      'successDescription': successDescription,
      'failureMessage': failureMessage,
      'hasBeenUsed': hasBeenUsed,
    };
  }
}

enum RiddleType {
  TEXT,
  MULTIPLE_CHOICE,
  GPS,
  DECISION,
  PATTERN_TRACE,
  PATH_DIRECTION, // HINZUGEFÜGT: Der neue Rätseltyp
}

enum ImageEffect {
  NONE,
  PUZZLE,
  INVERT_COLORS,
  BLACK_AND_WHITE,
}

enum TextEffect {
  NONE,
  MORSE_CODE,
  REVERSE,
  NO_VOWELS,
  MIRROR_WORDS,
}

class Clue {
  final String code;
  final String? name;
  bool solved;
  bool hasBeenViewed;
  DateTime? viewedTimestamp;

  final String type;
  final String content;
  final String? description;
  final String? backgroundImagePath;
  final ImageEffect imageEffect;
  final TextEffect textEffect;
  final String? question;
  final RiddleType riddleType;
  final String? answer;
  final String? patternAnswer;
  final List<String>? options;
  final String? hint1;
  final String? hint2;
  final double? latitude;
  final double? longitude;
  final double? radius;
  final String? rewardText;
  final String? nextClueCode;
  final bool isFinalClue;
  final bool autoTriggerNextClue;
  final List<String>? decisionNextClueCodes;
  final String? rewardItemId;
  final String? requiredItemId;
  final int? timedTriggerAfterSeconds;
  final String? timedTriggerMessage;
  final String? timedTriggerRewardItemId;
  final String? timedTriggerNextClueCode;
  final List<ItemInteraction> itemInteractions;

  // HINZUGEFÜGT: Das neue Feld für die Wegbeschreibung
  final List<PathStep> pathSteps;

  Clue({
    required this.code,
    this.name,
    this.solved = false,
    this.hasBeenViewed = false,
    this.viewedTimestamp,
    required this.type,
    required this.content,
    this.description,
    this.backgroundImagePath,
    this.imageEffect = ImageEffect.NONE,
    this.textEffect = TextEffect.NONE,
    this.question,
    this.riddleType = RiddleType.TEXT,
    this.answer,
    this.patternAnswer,
    this.options,
    this.hint1,
    this.hint2,
    this.latitude,
    this.longitude,
    this.radius,
    this.rewardText,
    this.nextClueCode,
    this.isFinalClue = false,
    this.autoTriggerNextClue = true,
    this.rewardItemId,
    this.requiredItemId,
    this.timedTriggerAfterSeconds,
    this.timedTriggerMessage,
    this.timedTriggerRewardItemId,
    this.timedTriggerNextClueCode,
    this.decisionNextClueCodes,
    this.itemInteractions = const [],
    this.pathSteps = const [], // HINZUGEFÜGT
  });

  bool get isRiddle => question != null && question!.isNotEmpty;
  bool get isGpsRiddle => isRiddle && riddleType == RiddleType.GPS;
  bool get isMultipleChoice => isRiddle && riddleType == RiddleType.MULTIPLE_CHOICE;
  bool get isDecisionRiddle => isRiddle && riddleType == RiddleType.DECISION;
  bool get isPatternTraceRiddle => isRiddle && riddleType == RiddleType.PATTERN_TRACE;
  // HINZUGEFÜGT: Getter für den neuen Typ
  bool get isPathDirectionRiddle => isRiddle && riddleType == RiddleType.PATH_DIRECTION;

  factory Clue.fromJson(String code, Map<String, dynamic> json) {
    return Clue(
      code: code,
      name: json['name'],
      solved: json['solved'] ?? false,
      hasBeenViewed: json['hasBeenViewed'] ?? false,
      viewedTimestamp: json['viewedTimestamp'] != null
          ? DateTime.tryParse(json['viewedTimestamp'])
          : null,
      type: json['type'],
      content: json['content'],
      description: json['description'],
      backgroundImagePath: json['backgroundImagePath'],
      imageEffect: ImageEffect.values.firstWhere(
          (e) => e.toString() == json['imageEffect'],
          orElse: () => ImageEffect.NONE),
      textEffect: TextEffect.values.firstWhere(
          (e) => e.toString() == json['textEffect'],
          orElse: () => TextEffect.NONE),
      question: json['question'],
      riddleType: RiddleType.values.firstWhere(
          (e) => e.toString() == json['riddleType'], orElse: () {
        if (json['options'] != null && (json['options'] as List).isNotEmpty) {
          return RiddleType.MULTIPLE_CHOICE;
        }
        return RiddleType.TEXT;
      }),
      answer: json['answer'],
      patternAnswer: json['patternAnswer'],
      options: json['options'] != null ? List<String>.from(json['options']) : null,
      decisionNextClueCodes: json['decisionNextClueCodes'] != null ? List<String>.from(json['decisionNextClueCodes']) : null,
      hint1: json['hint1'],
      hint2: json['hint2'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      radius: json['radius'],
      rewardText: json['rewardText'],
      nextClueCode: json['nextClueCode'],
      isFinalClue: json['isFinalClue'] ?? false,
      autoTriggerNextClue: json['autoTriggerNextClue'] ?? true,
      rewardItemId: json['rewardItemId'],
      requiredItemId: json['requiredItemId'],
      timedTriggerAfterSeconds: json['timedTriggerAfterSeconds'],
      timedTriggerMessage: json['timedTriggerMessage'],
      timedTriggerRewardItemId: json['timedTriggerRewardItemId'],
      timedTriggerNextClueCode: json['timedTriggerNextClueCode'],
      itemInteractions: json['itemInteractions'] != null
          ? (json['itemInteractions'] as List)
              .map((interactionJson) => ItemInteraction.fromJson(interactionJson))
              .toList()
          : [],
      // HINZUGEFÜGT: Logik zum Einlesen aus der JSON-Datei
      pathSteps: json['pathSteps'] != null
          ? (json['pathSteps'] as List)
              .map((stepJson) => PathStep.fromJson(stepJson))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'solved': solved,
      'hasBeenViewed': hasBeenViewed,
      if (viewedTimestamp != null) 'viewedTimestamp': viewedTimestamp!.toIso8601String(),
      'type': type,
      'content': content,
      if (description != null) 'description': description,
      if (backgroundImagePath != null) 'backgroundImagePath': backgroundImagePath,
      'imageEffect': imageEffect.toString(),
      'textEffect': textEffect.toString(),
      if (question != null) 'question': question,
      'riddleType': riddleType.toString(),
      if (answer != null) 'answer': answer,
      if (patternAnswer != null) 'patternAnswer': patternAnswer,
      if (options != null) 'options': options,
      if (decisionNextClueCodes != null) 'decisionNextClueCodes': decisionNextClueCodes,
      if (hint1 != null) 'hint1': hint1,
      if (hint2 != null) 'hint2': hint2,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (radius != null) 'radius': radius,
      if (rewardText != null) 'rewardText': rewardText,
      if (nextClueCode != null) 'nextClueCode': nextClueCode,
      'isFinalClue': isFinalClue,
      'autoTriggerNextClue': autoTriggerNextClue,
      if (rewardItemId != null) 'rewardItemId': rewardItemId,
      if (requiredItemId != null) 'requiredItemId': requiredItemId,
      if (timedTriggerAfterSeconds != null) 'timedTriggerAfterSeconds': timedTriggerAfterSeconds,
      if (timedTriggerMessage != null) 'timedTriggerMessage': timedTriggerMessage,
      if (timedTriggerRewardItemId != null) 'timedTriggerRewardItemId': timedTriggerRewardItemId,
      if (timedTriggerNextClueCode != null) 'timedTriggerNextClueCode': timedTriggerNextClueCode,
      'itemInteractions': itemInteractions.map((i) => i.toJson()).toList(),
      // HINZUGEFÜGT: Logik zum Speichern in der JSON-Datei
      'pathSteps': pathSteps.map((s) => s.toJson()).toList(),
    };
  }
}
```

---
## lib/data/models/hunt.dart

```
// lib/data/models/hunt.dart

import 'clue.dart';
import 'item.dart';

class GeofenceTrigger {
  final String id;
  final double latitude;
  final double longitude;
  final double radius;
  final String message;
  final String? rewardItemId;
  final String? rewardClueCode; 
  bool hasBeenTriggered;

  GeofenceTrigger({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.radius,
    required this.message,
    this.rewardItemId,
    this.rewardClueCode,
    this.hasBeenTriggered = false,
  });

  factory GeofenceTrigger.fromJson(Map<String, dynamic> json) {
    return GeofenceTrigger(
      id: json['id'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      radius: json['radius'],
      message: json['message'],
      rewardItemId: json['rewardItemId'],
      rewardClueCode: json['rewardClueCode'],
      hasBeenTriggered: json['hasBeenTriggered'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'latitude': latitude,
      'longitude': longitude,
      'radius': radius,
      'message': message,
      if (rewardItemId != null) 'rewardItemId': rewardItemId,
      if (rewardClueCode != null) 'rewardClueCode': rewardClueCode,
      'hasBeenTriggered': hasBeenTriggered,
    };
  }
}


class Hunt {
  final String name;
  Map<String, Clue> clues;
  final String? briefingText;
  final String? briefingImageUrl;
  final int? targetTimeInMinutes;
  Map<String, Item> items;
  final List<String> startingItemIds;
  final List<GeofenceTrigger> geofenceTriggers;
  final List<String> clueOrder;
  final String? primaryColorHex;
  final String? fontFamily;

  // HINZUGEFÜGT: Die neue Einstellung für das Überspringen von Rätseln
  final bool allowRiddleSkips;

  Hunt({
    required this.name,
    this.clues = const {},
    this.briefingText,
    this.briefingImageUrl,
    this.targetTimeInMinutes,
    this.items = const {},
    this.startingItemIds = const [],
    this.geofenceTriggers = const [],
    this.clueOrder = const [],
    this.primaryColorHex,
    this.fontFamily,
    this.allowRiddleSkips = false, // HINZUGEFÜGT: Standardmäßig deaktiviert
  });

  factory Hunt.fromJson(Map<String, dynamic> json) {
    final cluesData = json['clues'] as Map<String, dynamic>;
    final cluesMap = cluesData.map(
      (code, clueJson) => MapEntry(code, Clue.fromJson(code, clueJson)),
    );

    final itemsData = json['items'] as Map<String, dynamic>? ?? {};
    final itemsMap = itemsData.map(
      (id, itemJson) => MapEntry(id, Item.fromJson(itemJson..['id'] = id)),
    );


    return Hunt(
      name: json['name'],
      clues: cluesMap,
      briefingText: json['briefingText'] as String?,
      briefingImageUrl: json['briefingImageUrl'] as String?,
      targetTimeInMinutes: json['targetTimeInMinutes'] as int?,
      items: itemsMap,
      startingItemIds: json['startingItemIds'] != null
          ? List<String>.from(json['startingItemIds'])
          : [],
      geofenceTriggers: json['geofenceTriggers'] != null
          ? (json['geofenceTriggers'] as List)
              .map((triggerJson) => GeofenceTrigger.fromJson(triggerJson))
              .toList()
          : [],
      clueOrder: json['clueOrder'] != null
          ? List<String>.from(json['clueOrder'])
          : [],
      primaryColorHex: json['primaryColorHex'],
      fontFamily: json['fontFamily'],
      // HINZUGEFÜGT: Liest die Einstellung aus der JSON-Datei
      allowRiddleSkips: json['allowRiddleSkips'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    final cluesJson = clues.map(
      (code, clue) => MapEntry(code, clue.toJson()),
    );
    
    final itemsJson = items.map(
      (id, item) => MapEntry(id, item.toJson()),
    );

    final geofenceTriggersJson =
        geofenceTriggers.map((trigger) => trigger.toJson()).toList();


    return {
      'name': name,
      'briefingText': briefingText,
      'briefingImageUrl': briefingImageUrl,
      if (targetTimeInMinutes != null) 'targetTimeInMinutes': targetTimeInMinutes,
      'items': itemsJson,
      'startingItemIds': startingItemIds,
      'geofenceTriggers': geofenceTriggersJson,
      'clues': cluesJson,
      'clueOrder': clueOrder,
      'primaryColorHex': primaryColorHex,
      'fontFamily': fontFamily,
      // HINZUGEFÜGT: Schreibt die Einstellung in die JSON-Datei
      'allowRiddleSkips': allowRiddleSkips,
    };
  }
}
```

---
## lib/data/models/hunt_progress.dart

```
// lib/data/models/hunt_progress.dart

class HuntProgress {
  final String huntName;
  DateTime? startTime;
  DateTime? endTime;
  int failedAttempts;
  int hintsUsed;
  double distanceWalkedInMeters;

  Set<String> collectedItemIds;
  String notebookContent;

  // HINZUGEFÜGT: Zählt, wie viele Rätsel übersprungen wurden.
  int skippedRiddlesCount;

  final String progressId;

  HuntProgress({
    required this.huntName,
    this.startTime,
    this.endTime,
    this.failedAttempts = 0,
    this.hintsUsed = 0,
    this.distanceWalkedInMeters = 0.0,
    this.collectedItemIds = const {},
    this.notebookContent = '',
    this.skippedRiddlesCount = 0, // HINZUGEFÜGT
    String? progressId,
  }) : progressId = progressId ?? DateTime.now().toIso8601String();

  Duration get duration {
    if (startTime != null && endTime != null) {
      return endTime!.difference(startTime!);
    }
    if (startTime != null) {
      return DateTime.now().difference(startTime!);
    }
    return Duration.zero;
  }

  factory HuntProgress.fromJson(Map<String, dynamic> json) {
    return HuntProgress(
      huntName: json['huntName'],
      startTime: json['startTime'] != null ? DateTime.parse(json['startTime']) : null,
      endTime: json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      failedAttempts: json['failedAttempts'] ?? 0,
      hintsUsed: json['hintsUsed'] ?? 0,
      distanceWalkedInMeters: (json['distanceWalkedInMeters'] as num?)?.toDouble() ?? 0.0,
      collectedItemIds: json['collectedItemIds'] != null
          ? Set<String>.from(json['collectedItemIds'])
          : {},
      notebookContent: json['notebookContent'] ?? '',
      // HINZUGEFÜGT: Liest den Wert aus der JSON-Datei
      skippedRiddlesCount: json['skippedRiddlesCount'] ?? 0,
      progressId: json['progressId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'huntName': huntName,
      'startTime': startTime?.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'failedAttempts': failedAttempts,
      'hintsUsed': hintsUsed,
      'distanceWalkedInMeters': distanceWalkedInMeters,
      'collectedItemIds': collectedItemIds.toList(),
      'notebookContent': notebookContent,
      // HINZUGEFÜGT: Schreibt den Wert in die JSON-Datei
      'skippedRiddlesCount': skippedRiddlesCount,
      'progressId': progressId,
    };
  }
}
```

---
## lib/data/models/item.dart

```
// lib/data/models/item.dart

// NEU: Definiert die übergeordnete Kategorie eines Items.
enum ItemCategory {
  /// Ein normales, jagd-spezifisches Item (Text, Bild etc.).
  REGULAR,
  /// Ein globales Nachschlagewerk (z.B. Morse-Alphabet).
  INFO,
  /// Ein globales, interaktives Werkzeug (z.B. Taschenlampe).
  INTERACTIVE,
}

enum ItemContentType { text, image, audio, video, interactive_widget }

class Item {
  final String id;
  final String name;
  final String thumbnailPath;
  final ItemContentType contentType;
  final String content;
  final String? description;
  final String? examineText;

  // ============================================================
  // NEU: Die Kategorie des Items
  // ============================================================
  final ItemCategory itemCategory;


  const Item({
    required this.id,
    required this.name,
    required this.thumbnailPath,
    required this.contentType,
    required this.content,
    this.description,
    this.examineText,
    this.itemCategory = ItemCategory.REGULAR, // NEU im Konstruktor
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    return Item(
      id: json['id'],
      name: json['name'],
      thumbnailPath: json['thumbnailPath'],
      contentType: ItemContentType.values.firstWhere(
        (e) => e.toString() == json['contentType'],
        orElse: () => ItemContentType.text,
      ),
      content: json['content'],
      description: json['description'],
      examineText: json['examineText'],
      // NEU: Liest die Kategorie aus der JSON, mit REGULAR als Fallback
      itemCategory: ItemCategory.values.firstWhere(
        (e) => e.toString() == json['itemCategory'],
        orElse: () => ItemCategory.REGULAR,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'thumbnailPath': thumbnailPath,
      'contentType': contentType.toString(),
      'content': content,
      'description': description,
      'examineText': examineText,
      // NEU: Schreibt die Kategorie in die JSON
      'itemCategory': itemCategory.toString(),
    };
  }
}
```

---
## lib/features/admin/admin_ai_generator_screen.dart

```
// lib/features/admin/admin_ai_generator_screen.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../../core/services/clue_service.dart';
import '../../data/models/hunt.dart';
import '../../core/services/api_keys.dart';

class AdminAiGeneratorScreen extends StatefulWidget {
  const AdminAiGeneratorScreen({super.key});

  @override
  State<AdminAiGeneratorScreen> createState() => _AdminAiGeneratorScreenState();
}

class _AdminAiGeneratorScreenState extends State<AdminAiGeneratorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _clueService = ClueService();

  // Controller für die Felder
  final _themaController = TextEditingController();
  final _zielController = TextEditingController();
  final _elementeController = TextEditingController();
  String _selectedStimmung = 'Spannend';
  double _stationenAnzahl = 5;
  String _selectedAgeGroup = 'Jugendliche (10-14)'; // NEU

  bool _isLoading = false;
  String? _errorMessage;

  final List<String> _stimmungen = ['Spannend', 'Humorvoll', 'Mysteriös', 'Action-geladen', 'Märchenhaft', 'Gruselig'];
  final List<String> _ageGroups = ['Kinder (6-9)', 'Jugendliche (10-14)', 'Erwachsene (15+)']; // NEU

  Future<void> _generateMission() async {
    if (!_formKey.currentState!.validate()) return;
    
    if (geminiApiKey == "DEIN_GEMINI_API_KEY" || geminiApiKey.isEmpty) {
      setState(() => _errorMessage = 'Bitte füge deinen Gemini API Key in die Datei "lib/core/services/api_keys.dart" ein.');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final model = GenerativeModel(model: 'gemini-1.5-flash-latest', apiKey: geminiApiKey);
      final fullPrompt = _buildFullPrompt();
      final response = await model.generateContent([Content.text(fullPrompt)]);

      if (response.text == null) {
        throw Exception('Die KI hat keine gültige Antwort geliefert.');
      }

      String jsonString = response.text!.replaceAll('```json', '').replaceAll('```', '').trim();
      final jsonResponse = jsonDecode(jsonString);
      final generatedHunt = Hunt.fromJson(jsonResponse);

      final allHunts = await _clueService.loadHunts();
      
      String finalName = generatedHunt.name;
      int counter = 1;
      while (allHunts.any((h) => h.name.toLowerCase() == finalName.toLowerCase())) {
        finalName = '${generatedHunt.name} ($counter)';
        counter++;
      }
      
      final huntToSave = Hunt(
        name: finalName,
        briefingText: generatedHunt.briefingText,
        clues: generatedHunt.clues,
        items: {},
        startingItemIds: [],
        geofenceTriggers: [],
        clueOrder: [],
      );

      allHunts.add(huntToSave);
      await _clueService.saveHunts(allHunts);

      if (mounted) {
        Navigator.pop(context, true);
      }

    } catch (e) {
      setState(() {
        _errorMessage = 'Fehler bei der Generierung: ${e.toString()}';
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _buildFullPrompt() {
    final thema = _themaController.text.trim();
    final ziel = _zielController.text.trim();
    final elemente = _elementeController.text.trim();
    final anzahl = _stationenAnzahl.toInt();
    final alter = _selectedAgeGroup;

    return """
    **ROLLE & ZIEL:**
    Du bist ein preisgekrönter Gamedesigner und Storyteller, spezialisiert auf fesselnde Text-Adventures.
    Deine Aufgabe ist es, eine komplette, logisch konsistente und spielbare Mission im JSON-Format zu erstellen, basierend auf den Vorgaben des Nutzers.

    **NUTZERVORGABEN:**
    - Thema: "$thema"
    - Stimmung/Flavor: "$_selectedStimmung"
    - Ziel der Mission: "$ziel"
    - Besondere Elemente: "$elemente"
    - Ungefähre Anzahl der Stationen: "$anzahl"
    - Zielgruppe/Alter: "$alter"

    **KREATIVE LEITPLANKEN:**
    1.  **Roter Faden:** Die Geschichte muss einen klaren Anfang, eine Mitte und ein Ende haben. Jede Station soll die Handlung logisch vorantreiben.
    2.  **Atmosphäre:** Die Texte in `description` sollen die Atmosphäre des Ortes beschreiben. Die Texte in `content` sollen die Handlung erzählen oder den nächsten Hinweis geben.
    3.  **Lösbare Rätsel:** Die Rätsel (`question` und `answer`) müssen thematisch zur Mission passen und für die Zielgruppe "$alter" lösbar sein. Mische Beobachtungsaufgaben mit einfachen Logikrätseln.
    4.  **Hinweise:** JEDES Rätsel (jede Station mit einem `question`) MUSS einen hilfreichen `hint1` UND zur Lösung den 'hint2' bekommen.
    5.  **Entscheidungen:** Baue mindestens eine Station mit `riddleType: "DECISION"` ein, die eine Verzweigung in der Geschichte ermöglicht.

    **TECHNISCHE ANFORDERUNGEN (SEHR WICHTIG):**
    1.  **NUR JSON:** Deine Antwort darf AUSSCHLIESSLICH das valide JSON-Objekt enthalten. Kein einleitender Text, keine Kommentare, keine Markdown-Formatierung.
    2.  **Stations-Schlüssel:** Die Schlüssel in der `clues`-Map müssen einzigartige, einzelne Wörter sein, in GROSSBUCHSTABEN, und idealerweise um die 6 Buchstaben lang (z.B. "KRYPTA", "FUNKTURM", "ARCHIV").
    3.  **Erste Station:** Die erste Station MUSS den Schlüssel "STARTX" haben.
    4.  **Verknüpfungen:** Der Wert von `nextClueCode` und `decisionNextClueCodes` muss IMMER auf einen anderen, existierenden Schlüssel in der `clues`-Map verweisen.
    5.  **Letzte Station:** Die letzte Station muss `isFinalClue: true` haben und darf KEINEN `nextClueCode` enthalten.

    **EXAKTE JSON-STRUKTUR (Beispiel mit allen Feldern):**
    {
      "name": "String",
      "briefingText": "String",
      "clues": {
        "START": {
          "type": "text",
          "content": "String",
          "description": "String",//
          "nextClueCode": "NAECHSTE_STATION",
          "isFinalClue": false
        },
        "RAETSEL_STATION": {
          "type": "text",
          "content": "String",
          "description": "String",
          "question": "String",
          "answer": "String",
          "hint1": "String",
          "riddleType": "TEXT",
          "nextClueCode": "...",
          "isFinalClue": false
        },
        "ENTSCHEIDUNG": {
            "type": "text",
            "content": "Du stehst vor einer Weggabelung.",
            "description": "Ein alter Pfad",
            "question": "Welchen Weg wählst du?",
            "riddleType": "DECISION",
            "options": ["Den linken Pfad", "Den rechten Pfad"],
            "decisionNextClueCodes": ["PFAD_LINKS", "PFAD_RECHTS"],
            "isFinalClue": false
        }
      }
    }

    **FINALE ANWEISUNG:**
    Erstelle jetzt das JSON für die spezifizierte Mission. Überprüfe deine Ausgabe sorgfältig auf JSON-Validität und die Einhaltung aller Regeln, bevor du sie generierst.
    """;
  }

  @override
  void dispose() {
    _themaController.dispose();
    _zielController.dispose();
    _elementeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KI-Spieldesigner'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            _buildSectionHeader('1. Was ist das Thema?'),
            TextFormField(
              controller: _themaController,
              decoration: const InputDecoration(
                hintText: 'z.B. Ein Piratenabenteuer auf einer tropischen Insel',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.isEmpty) ? 'Bitte ein Thema angeben.' : null,
            ),
            
            const SizedBox(height: 24),
            _buildSectionHeader('2. Welche Stimmung soll die Mission haben?'),
            Wrap(
              spacing: 8.0,
              children: _stimmungen.map((stimmung) {
                return ChoiceChip(
                  label: Text(stimmung),
                  selected: _selectedStimmung == stimmung,
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedStimmung = stimmung);
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 24),
            _buildSectionHeader('3. Was ist das Ziel der Mission?'),
            TextFormField(
              controller: _zielController,
              decoration: const InputDecoration(
                hintText: 'z.B. Den versteckten Schatz des Kapitäns finden',
                border: OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.isEmpty) ? 'Bitte ein Ziel angeben.' : null,
            ),

            const SizedBox(height: 24),
            _buildSectionHeader('4. Besondere Elemente (optional)'),
            TextFormField(
              controller: _elementeController,
              decoration: const InputDecoration(
                hintText: 'z.B. Ein sprechender Papagei, eine mysteriöse Karte',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 24),
            _buildSectionHeader('5. Ungefähre Anzahl der Stationen'),
            Slider(
              value: _stationenAnzahl,
              min: 3,
              max: 10,
              divisions: 7,
              label: _stationenAnzahl.round().toString(),
              onChanged: (double value) {
                setState(() => _stationenAnzahl = value);
              },
            ),

            const SizedBox(height: 24),
            _buildSectionHeader('6. Für welches Alter ist die Mission?'),
            Wrap(
              spacing: 8.0,
              children: _ageGroups.map((age) {
                return ChoiceChip(
                  label: Text(age),
                  selected: _selectedAgeGroup == age,
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedAgeGroup = age);
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 32),
            if (_isLoading)
              const Center(child: CircularProgressIndicator())
            else
              ElevatedButton.icon(
                onPressed: _generateMission,
                icon: const Icon(Icons.auto_awesome),
                label: const Text('Mission generieren'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.redAccent),
                textAlign: TextAlign.center,
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }
}
//.
```

---
## lib/features/admin/admin_change_password_screen.dart

```
// ============================================================
// SECTION: Imports
// ============================================================
import 'package:flutter/material.dart';
import '../../core/services/clue_service.dart';

// ============================================================
// SECTION: AdminChangePasswordScreen Widget
// ============================================================
class AdminChangePasswordScreen extends StatefulWidget {
  const AdminChangePasswordScreen({super.key});

  @override
  State<AdminChangePasswordScreen> createState() =>
      _AdminChangePasswordScreenState();
}

// ============================================================
// SECTION: State-Klasse
// ============================================================
class _AdminChangePasswordScreenState
    extends State<AdminChangePasswordScreen> {
  // ============================================================
  // SECTION: State & Controller
  // ============================================================

  // GlobalKey zur Validierung des Formulars.
  final _formKey = GlobalKey<FormState>();

  // Controller für die Eingabefelder.
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Instanz des Services, um das Passwort zu speichern und zu laden.
  final _clueService = ClueService();

  // ============================================================
  // SECTION: Logik
  // ============================================================

  /// Speichert das neue Passwort, wenn alle Validierungen erfolgreich sind.
  Future<void> _changePassword() async {
    // 1. Führe die synchrone Formularvalidierung durch (neues Passwort, Bestätigung etc.).
    if (!_formKey.currentState!.validate()) {
      return; // Beenden, wenn das Formular ungültig ist.
    }

    // 2. Lade das gespeicherte Passwort.
    final storedPassword = await _clueService.loadAdminPassword();
    final currentPassword = _currentPasswordController.text.trim();

    // 3. Prüfe, ob das eingegebene aktuelle Passwort korrekt ist.
    if (currentPassword != storedPassword) {
      // Zeige eine Fehlermeldung an, wenn das Passwort falsch ist.
      // Der 'mounted'-Check ist eine Sicherheitsmaßnahme in async-Methoden.
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Das aktuelle Passwort ist nicht korrekt.'),
          backgroundColor: Colors.red,
        ),
      );
      return; // Beenden, wenn das Passwort nicht stimmt.
    }

    // 4. Wenn alles korrekt ist, speichere das neue Passwort.
    await _clueService.saveAdminPassword(_newPasswordController.text.trim());

    // Zeige eine Erfolgsmeldung an und schließe den Bildschirm.
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Passwort erfolgreich geändert!'),
        backgroundColor: Colors.green,
      ),
    );
    Navigator.pop(context);
  }

  // ============================================================
  // SECTION: UI-Aufbau (build-Methode)
  // ============================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin-Passwort ändern')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // Eingabefeld für das aktuelle Passwort
            TextFormField(
              controller: _currentPasswordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Aktuelles Passwort'),
              // Der Validator prüft jetzt nur noch, ob das Feld leer ist.
              // Die eigentliche Passwort-Prüfung erfolgt in _changePassword.
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Bitte gib das aktuelle Passwort ein.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Eingabefeld für das neue Passwort
            TextFormField(
              controller: _newPasswordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Neues Passwort'),
              validator: (value) {
                if (value == null || value.length < 6) {
                  return 'Das Passwort muss mindestens 6 Zeichen lang sein.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Eingabefeld zur Bestätigung des neuen Passworts
            TextFormField(
              controller: _confirmPasswordController,
              obscureText: true,
              decoration:
                  const InputDecoration(labelText: 'Neues Passwort bestätigen'),
              validator: (value) {
                if (value != _newPasswordController.text) {
                  return 'Die Passwörter stimmen nicht überein.';
                }
                return null;
              },
            ),
            const SizedBox(height: 32),

            // Speicher-Button
            ElevatedButton(
              onPressed: _changePassword,
              child: const Text('Passwort speichern'),
            ),
          ],
        ),
      ),
    );
  }
}
```

---
## lib/features/admin/admin_dashboard_screen.dart

```
// lib/features/admin/admin_dashboard_screen.dart

import 'package:flutter/material.dart';
import '../../core/services/clue_service.dart';
import '../../data/models/clue.dart';
import '../../data/models/hunt.dart';
import 'admin_editor_screen.dart';
import 'admin_item_list_screen.dart';
import 'admin_geofence_list_screen.dart';
import 'admin_mission_control_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  final Hunt hunt;

  const AdminDashboardScreen({super.key, required this.hunt});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final ClueService _clueService = ClueService();
  late Hunt _currentHunt;

  @override
  void initState() {
    super.initState();
    _currentHunt = widget.hunt;
  }

  Future<void> _refreshHunt() async {
    final allHunts = await _clueService.loadHunts();
    if (mounted) {
      setState(() {
        _currentHunt = allHunts.firstWhere((h) => h.name == widget.hunt.name, orElse: () => _currentHunt);
      });
    }
  }

  Future<void> _saveClueChanges(Map<String, Clue> updatedClues) async {
    final allHunts = await _clueService.loadHunts();
    final index = allHunts.indexWhere((h) => h.name == _currentHunt.name);
    if (index != -1) {
      allHunts[index].clues = updatedClues;
      await _clueService.saveHunts(allHunts);
      await _refreshHunt();
    }
  }

  Future<void> _deleteClue(String code) async {
    if (!mounted) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Löschen bestätigen'),
        content: Text('Station "$code" wirklich löschen?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Abbrechen')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Löschen')),
        ],
      ),
    );
    if (confirm == true) {
      final updatedClues = Map<String, Clue>.from(_currentHunt.clues)..remove(code);
      await _saveClueChanges(updatedClues);
    }
  }
  
  Future<void> _duplicateClue(String codeToDuplicate) async {
    final originalClue = _currentHunt.clues[codeToDuplicate];
    if (originalClue == null) return;

    String newCodeBase = '${codeToDuplicate}_COPY';
    String newCode = newCodeBase;
    int counter = 1;
    while (_currentHunt.clues.containsKey(newCode)) {
      newCode = '${newCodeBase}_$counter';
      counter++;
    }

    final clueJson = originalClue.toJson();
    final newClue = Clue.fromJson(newCode, clueJson);
    
    newClue.solved = false;
    newClue.hasBeenViewed = false;
    newClue.viewedTimestamp = null;

    final updatedClues = Map<String, Clue>.from(_currentHunt.clues);
    updatedClues[newCode] = newClue;
    await _saveClueChanges(updatedClues);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Station als "$newCode" kopiert.')),
      );
    }
  }

  Future<void> _openEditor({String? codeToEdit}) async {
    if (!mounted) return;

    final result = await Navigator.push<Map<String, Clue>>(
      context,
      MaterialPageRoute(
        builder: (BuildContext context) {
          return AdminEditorScreen(
            hunt: _currentHunt,
            codeToEdit: codeToEdit,
            existingClue: codeToEdit != null ? _currentHunt.clues[codeToEdit] : null,
            existingCodes: _currentHunt.clues.keys.toList(),
          );
        },
      ),
    );

    if (result != null) {
      final updatedMap = result;
      final updatedClues = Map<String, Clue>.from(_currentHunt.clues);
      
      if (codeToEdit != null && updatedMap.keys.first != codeToEdit) {
        updatedClues.remove(codeToEdit);
      }
      
      updatedClues.addAll(updatedMap);
      await _saveClueChanges(updatedClues);
    }
  }

  Future<void> _resetProgress() async {
    final updatedClues = Map<String, Clue>.from(_currentHunt.clues);
    for (var clue in updatedClues.values) {
      clue.solved = false;
      clue.hasBeenViewed = false;
      clue.viewedTimestamp = null;
    }
    
    for (var trigger in _currentHunt.geofenceTriggers) {
      trigger.hasBeenTriggered = false;
    }

    await _saveClueChanges(updatedClues);
     if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Spielfortschritt wurde zurückgesetzt.'), backgroundColor: Colors.green),
      );
    }
  }

  void _navigateTo(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen))
      .then((_) => _refreshHunt());
  }

  @override
  Widget build(BuildContext context) {
    final clues = _currentHunt.clues;
    final codes = clues.keys.toList()..sort();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mission Planner'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Fortschritt zurücksetzen',
            onPressed: _resetProgress,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Neue Station'),
        onPressed: () => _openEditor(),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildNavIcon(
                      icon: Icons.hub_outlined,
                      label: 'Flow',
                      count: null,
                      onTap: () => _navigateTo(AdminMissionControlScreen(hunt: _currentHunt)),
                    ),
                    _buildNavIcon(
                      icon: Icons.inventory_2_outlined,
                      label: 'Items',
                      count: _currentHunt.items.length,
                      onTap: () => _navigateTo(AdminItemListScreen(hunt: _currentHunt)),
                    ),
                    _buildNavIcon(
                      icon: Icons.location_searching_rounded,
                      label: 'Geofence',
                      count: _currentHunt.geofenceTriggers.length,
                      onTap: () => _navigateTo(AdminGeofenceListScreen(hunt: _currentHunt)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const Divider(height: 1, indent: 16, endIndent: 16),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                const Icon(Icons.flag_outlined),
                const SizedBox(width: 8),
                Text(
                  'Stationen',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: codes.length,
              itemBuilder: (_, i) {
                final code = codes[i];
                final clue = clues[code]!;
                String subtitleText = 'Typ: ${clue.type}';
                if (clue.isRiddle) {
                  subtitleText += ' (Rätsel)';
                }
                return ListTile(
                  title: Text(clue.name != null && clue.name!.isNotEmpty ? '${clue.name} ($code)' : code),
                  subtitle: Text(subtitleText),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.copy_outlined, color: Colors.blueGrey),
                        tooltip: 'Station kopieren',
                        onPressed: () => _duplicateClue(code),
                      ),
                      IconButton(icon: const Icon(Icons.edit_note), onPressed: () => _openEditor(codeToEdit: code)),
                      IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent), onPressed: () => _deleteClue(code)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavIcon({required IconData icon, required String label, required int? count, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary, size: 28),
            const SizedBox(height: 4),
            Text(
              count != null ? '$label ($count)' : label,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
//
```

---
## lib/features/admin/admin_editor_screen.dart

```
// lib/features/admin/admin_editor_screen.dart

import 'dart:io';
import 'package:clue_master/data/models/hunt.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';

import 'package:clue_master/core/services/clue_service.dart';
import 'package:clue_master/data/models/clue.dart';
import 'package:clue_master/data/models/item.dart';
import 'widgets/clue_content_section.dart';
import 'widgets/clue_riddle_section.dart';

class AdminEditorScreen extends StatefulWidget {
  final Hunt hunt;
  final String? codeToEdit;
  final Clue? existingClue;
  final List<String> existingCodes;

  const AdminEditorScreen({
    super.key,
    required this.hunt,
    this.codeToEdit,
    this.existingClue,
    required this.existingCodes,
  });

  @override
  State<AdminEditorScreen> createState() => _AdminEditorScreenState();
}

class _AdminEditorScreenState extends State<AdminEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();
  final _uuid = const Uuid();
  final _clueService = ClueService();

  final FlutterSoundRecorder _audioRecorder = FlutterSoundRecorder();
  bool _isRecorderInitialized = false;
  bool _isRecording = false;

  List<Item> _allItems = [];
  bool _isLoadingItems = true;

  // Controller
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  final _nextClueCodeController = TextEditingController();
  bool _autoTriggerNextClue = true;
  String _type = 'text';
  final _contentController = TextEditingController();
  final _descriptionController = TextEditingController();
  ImageEffect _imageEffect = ImageEffect.NONE;
  TextEffect _textEffect = TextEffect.NONE;
  bool _isRiddle = false;
  RiddleType _riddleType = RiddleType.TEXT;
  final _questionController = TextEditingController();
  final _answerController = TextEditingController();
  final _patternAnswerController = TextEditingController();
  final _option1Controller = TextEditingController();
  final _option2Controller = TextEditingController();
  final _option3Controller = TextEditingController();
  final _option4Controller = TextEditingController();
  final _hint1Controller = TextEditingController();
  final _hint2Controller = TextEditingController();
  final _rewardTextController = TextEditingController();
  String? _selectedRewardItemId;
  String? _selectedRequiredItemId;
  final _decisionCode1Controller = TextEditingController();
  final _decisionCode2Controller = TextEditingController();
  final _decisionCode3Controller = TextEditingController();
  final _decisionCode4Controller = TextEditingController();
  final _latitudeController = TextEditingController();
  final _longitudeController = TextEditingController();
  final _radiusController = TextEditingController();
  bool _isFetchingLocation = false;
  String? _backgroundImagePath;
  bool _isFinalClue = false;

  List<ItemInteraction> _itemInteractions = [];
  List<PathStep> _pathSteps = [];

  @override
  void initState() {
    super.initState();
    _initializeRecorder();
    _loadAllItems();
    if (widget.existingClue != null) {
      _populateFieldsFromClue(widget.existingClue!);
    }
  }

  void _populateFieldsFromClue(Clue clue) {
    _nameController.text = clue.name ?? '';
    _codeController.text = clue.code;
    _nextClueCodeController.text = clue.nextClueCode ?? '';
    _autoTriggerNextClue = clue.autoTriggerNextClue;
    _type = clue.type;
    _contentController.text = clue.content;
    _descriptionController.text = clue.description ?? '';
    _imageEffect = clue.imageEffect;
    _textEffect = clue.textEffect;
    _isRiddle = clue.isRiddle;
    _backgroundImagePath = clue.backgroundImagePath;
    _selectedRequiredItemId = clue.requiredItemId;
    _isFinalClue = clue.isFinalClue;
    _itemInteractions = clue.itemInteractions.map((i) => ItemInteraction.fromJson(i.toJson())).toList();
    _pathSteps = clue.pathSteps.map((s) => PathStep(direction: s.direction, distance: s.distance)).toList();

    if (clue.isRiddle) {
      _questionController.text = clue.question!;
      _rewardTextController.text = clue.rewardText ?? '';
      _riddleType = clue.riddleType;
      _selectedRewardItemId = clue.rewardItemId;

      if (clue.riddleType == RiddleType.GPS) {
        _latitudeController.text = clue.latitude?.toString() ?? '';
        _longitudeController.text = clue.longitude?.toString() ?? '';
        _radiusController.text = clue.radius?.toString() ?? '';
      } else if (clue.isDecisionRiddle) {
        _option1Controller.text = clue.options![0];
        _decisionCode1Controller.text = clue.decisionNextClueCodes![0];
        _option2Controller.text = clue.options!.length > 1 ? clue.options![1] : '';
        _decisionCode2Controller.text = clue.decisionNextClueCodes!.length > 1 ? clue.decisionNextClueCodes![1] : '';
        _option3Controller.text = clue.options!.length > 2 ? clue.options![2] : '';
        _decisionCode3Controller.text = clue.decisionNextClueCodes!.length > 2 ? clue.decisionNextClueCodes![2] : '';
        _option4Controller.text = clue.options!.length > 3 ? clue.options![3] : '';
        _decisionCode4Controller.text = clue.decisionNextClueCodes!.length > 3 ? clue.decisionNextClueCodes![3] : '';
      } else if (clue.isPatternTraceRiddle) {
        _patternAnswerController.text = clue.patternAnswer ?? '';
        _hint1Controller.text = clue.hint1 ?? '';
        _hint2Controller.text = clue.hint2 ?? '';
      }
      else {
        _answerController.text = clue.answer ?? '';
        _hint1Controller.text = clue.hint1 ?? '';
        _hint2Controller.text = clue.hint2 ?? '';
        if (clue.isMultipleChoice) {
          _riddleType = RiddleType.MULTIPLE_CHOICE;
          _option1Controller.text = clue.options![0];
          _option2Controller.text = clue.options!.length > 1 ? clue.options![1] : '';
          _option3Controller.text = clue.options!.length > 2 ? clue.options![2] : '';
          _option4Controller.text = clue.options!.length > 3 ? clue.options![3] : '';
        }
      }
    }
  }

  Future<void> _initializeRecorder() async {
    final status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) {
      throw RecordingPermissionException('Microphone permission not granted');
    }
    await _audioRecorder.openRecorder();
    setState(() => _isRecorderInitialized = true);
  }

  @override
  void dispose() {
    _audioRecorder.closeRecorder();
    _codeController.dispose();
    _nameController.dispose();
    _contentController.dispose();
    _descriptionController.dispose();
    _questionController.dispose();
    _answerController.dispose();
    _patternAnswerController.dispose();
    _option1Controller.dispose();
    _option2Controller.dispose();
    _option3Controller.dispose();
    _option4Controller.dispose();
    _hint1Controller.dispose();
    _hint2Controller.dispose();
    _rewardTextController.dispose();
    _nextClueCodeController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _radiusController.dispose();
    _decisionCode1Controller.dispose();
    _decisionCode2Controller.dispose();
    _decisionCode3Controller.dispose();
    _decisionCode4Controller.dispose();
    super.dispose();
  }

  Future<void> _loadAllItems() async {
    setState(() => _isLoadingItems = true);
    final globalItems = await _clueService.loadGlobalItems();
    final huntItems = widget.hunt.items.values.toList();
    
    final allItemsMap = { for (var item in huntItems) item.id : item };
    for (var gItem in globalItems) {
      allItemsMap.putIfAbsent(gItem.id, () => gItem);
    }

    if (mounted) {
      setState(() {
        _allItems = allItemsMap.values.toList();
        _isLoadingItems = false;
      });
    }
  }
  
  void _save() {
    if (_formKey.currentState!.validate()) {
      final options = [_option1Controller.text.trim(), _option2Controller.text.trim(), _option3Controller.text.trim(), _option4Controller.text.trim()].where((o) => o.isNotEmpty).toList();
      final decisionCodes = [_decisionCode1Controller.text.trim(), _decisionCode2Controller.text.trim(), _decisionCode3Controller.text.trim(), _decisionCode4Controller.text.trim()].sublist(0, options.length);

      final clue = Clue(
        code: _codeController.text.trim(),
        name: _nameController.text.trim().isEmpty ? null : _nameController.text.trim(),
        type: _type,
        content: _contentController.text.trim(),
        description: _descriptionController.text.trim().isEmpty ? null : _descriptionController.text.trim(),
        isFinalClue: _isFinalClue,
        imageEffect: _type == 'image' ? _imageEffect : ImageEffect.NONE,
        textEffect: _type == 'text' ? _textEffect : TextEffect.NONE,
        nextClueCode: !_isFinalClue && _riddleType != RiddleType.DECISION && _nextClueCodeController.text.trim().isNotEmpty ? _nextClueCodeController.text.trim() : null,
        autoTriggerNextClue: _autoTriggerNextClue,
        requiredItemId: _selectedRequiredItemId,
        question: _isRiddle ? _questionController.text.trim() : null,
        rewardText: _isRiddle && _rewardTextController.text.trim().isNotEmpty ? _rewardTextController.text.trim() : null,
        rewardItemId: _isRiddle ? _selectedRewardItemId : null,
        riddleType: _isRiddle ? _riddleType : RiddleType.TEXT,
        answer: _isRiddle && _riddleType != RiddleType.GPS && _riddleType != RiddleType.DECISION && _riddleType != RiddleType.PATTERN_TRACE ? _answerController.text.trim() : null,
        patternAnswer: _isRiddle && _riddleType == RiddleType.PATTERN_TRACE ? _patternAnswerController.text.trim() : null,
        options: _isRiddle && (_riddleType == RiddleType.MULTIPLE_CHOICE || _riddleType == RiddleType.DECISION) ? options : null,
        decisionNextClueCodes: _isRiddle && _riddleType == RiddleType.DECISION ? decisionCodes : null,
        hint1: _isRiddle && _riddleType != RiddleType.GPS && _riddleType != RiddleType.DECISION && _hint1Controller.text.trim().isNotEmpty ? _hint1Controller.text.trim() : null,
        hint2: _isRiddle && _riddleType != RiddleType.GPS && _riddleType != RiddleType.DECISION && _hint2Controller.text.trim().isNotEmpty ? _hint2Controller.text.trim() : null,
        latitude: _isRiddle && _riddleType == RiddleType.GPS ? double.tryParse(_latitudeController.text) : null,
        longitude: _isRiddle && _riddleType == RiddleType.GPS ? double.tryParse(_longitudeController.text) : null,
        radius: _isRiddle && _riddleType == RiddleType.GPS ? double.tryParse(_radiusController.text) : null,
        backgroundImagePath: _isRiddle && _riddleType == RiddleType.GPS ? _backgroundImagePath : null,
        itemInteractions: _itemInteractions,
        pathSteps: _isRiddle && _riddleType == RiddleType.PATH_DIRECTION ? _pathSteps : [],
      );

      final updatedMap = {clue.code: clue};
      Navigator.pop(context, updatedMap);
    }
  }

  void _addPathStep() {
    setState(() {
      _pathSteps.add(PathStep(direction: 'Nord', distance: 10));
    });
  }

  void _removePathStep(int index) {
    setState(() {
      _pathSteps.removeAt(index);
    });
  }

  void _updatePathDirection(int index, String? newDirection) {
    if (newDirection != null) {
      setState(() {
        _pathSteps[index] = PathStep(direction: newDirection, distance: _pathSteps[index].distance);
      });
    }
  }

  void _updatePathDistance(int index, String newDistance) {
    final distance = int.tryParse(newDistance) ?? 0;
    _pathSteps[index] = PathStep(direction: _pathSteps[index].direction, distance: distance);
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isFetchingLocation = true);
    try {
      var permission = await Permission.location.request();
      if (permission.isGranted) {
        Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
        setState(() {
          _latitudeController.text = position.latitude.toString();
          _longitudeController.text = position.longitude.toString();
        });
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Standort-Berechtigung wurde verweigert.'), backgroundColor: Colors.red));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Standort konnte nicht abgerufen werden: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _isFetchingLocation = false);
    }
  }

  Future<void> _pickMedia(ImageSource source) async {
    XFile? mediaFile;
    if (_type == 'image') {
      mediaFile = await _imagePicker.pickImage(source: source);
    } else if (_type == 'video') {
      mediaFile = await _imagePicker.pickVideo(source: source);
    }
    if (mediaFile != null) {
      await _saveMediaFile(mediaFile.path, mediaFile.name, _contentController);
    }
  }

  Future<void> _toggleRecording() async {
    if (!_isRecorderInitialized) return;

    if (_audioRecorder.isRecording) {
      final pathValue = await _audioRecorder.stopRecorder();
      if (pathValue != null) {
        await _saveMediaFile(pathValue, 'audio_aufnahme.m4a', _contentController);
      }
      if (mounted) setState(() => _isRecording = false);
    } else {
      final dir = await getApplicationDocumentsDirectory();
      final filePath = path.join(dir.path, '${_uuid.v4()}.m4a');
      await _audioRecorder.startRecorder(toFile: filePath, codec: Codec.aacMP4);
      if (mounted) setState(() => _isRecording = true);
    }
  }

  Future<void> _saveMediaFile(String originalPath, String originalName, TextEditingController controller) async {
    final dir = await getApplicationDocumentsDirectory();
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_$originalName';
    final newPath = path.join(dir.path, fileName);
    await File(originalPath).copy(newPath);
    if (mounted) {
      setState(() => controller.text = 'file://$newPath');
    }
  }

  Future<void> _pickGpsBackgroundImage() async {
    final XFile? image = await _imagePicker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (image == null) return;
    try {
      final Directory appDir = await getApplicationDocumentsDirectory();
      final String fileExtension = path.extension(image.path);
      final String newFileName = '${_uuid.v4()}$fileExtension';
      final String savedImagePath = path.join(appDir.path, newFileName);
      await File(image.path).copy(savedImagePath);
      if (mounted) setState(() => _backgroundImagePath = savedImagePath);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Fehler beim Speichern des Bildes: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.codeToEdit != null ? 'Station bearbeiten' : 'Neue Station'),
        actions: [IconButton(onPressed: _save, icon: const Icon(Icons.save))],
      ),
      body: _isLoadingItems
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildSectionHeader('Basisinformation'),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Stations-Name (optional)',
                      hintText: 'z.B. Am alten Brunnen',
                    ),
                    maxLength: 30,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _codeController,
                    decoration: const InputDecoration(labelText: 'Code der Station'),
                    validator: (value) {
                      final code = value?.trim() ?? '';
                      if (code.isEmpty) return 'Der Code ist ein Pflichtfeld.';
                      if (widget.codeToEdit == null && widget.existingCodes.contains(code)) return 'Dieser Code existiert bereits.';
                      if (widget.codeToEdit != null && code != widget.codeToEdit && widget.existingCodes.contains(code)) return 'Dieser Code existiert bereits.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  if (_riddleType != RiddleType.DECISION) ...[
                    TextFormField(
                      controller: _nextClueCodeController,
                      decoration: const InputDecoration(
                        labelText: 'Code für nächste Station (optional)',
                        hintText: 'z.B. ADLER3',
                      ),
                    ),
                    CheckboxListTile(
                      title: const Text('Nächste Station automatisch starten'),
                      value: _autoTriggerNextClue,
                      onChanged: (value) => setState(() => _autoTriggerNextClue = value ?? true),
                      controlAffinity: ListTileControlAffinity.leading,
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ],
                  
                  const Divider(height: 40, thickness: 1),
                  ClueContentSection(
                    type: _type,
                    onTypeChanged: (value) => setState(() {
                      _type = value!;
                      _contentController.clear();
                    }),
                    contentController: _contentController,
                    descriptionController: _descriptionController,
                    imageEffect: _imageEffect,
                    onImageEffectChanged: (value) => setState(() => _imageEffect = value!),
                    textEffect: _textEffect,
                    onTextEffectChanged: (value) => setState(() => _textEffect = value!),
                    isRecording: _isRecording,
                    onPickMedia: _pickMedia,
                    onToggleRecording: _toggleRecording,
                  ),
                  
                  if (_type == 'image') ...[
                    const Divider(height: 40, thickness: 1),
                    _buildItemInteractionsSection(),
                  ],

                  const Divider(height: 40, thickness: 1),
                  CheckboxListTile(
                    title: const Text('Optionalen Rätseltyp hinzufügen'),
                    subtitle: const Text('Spieler muss eine Aufgabe lösen.'),
                    value: _isRiddle,
                    onChanged: (value) => setState(() => _isRiddle = value ?? false),
                    controlAffinity: ListTileControlAffinity.leading,
                  ),
                  if (_isRiddle)
                    ClueRiddleSection(
                      questionController: _questionController,
                      answerController: _answerController,
                      patternAnswerController: _patternAnswerController,
                      hint1Controller: _hint1Controller,
                      hint2Controller: _hint2Controller,
                      option1Controller: _option1Controller,
                      option2Controller: _option2Controller,
                      option3Controller: _option3Controller,
                      option4Controller: _option4Controller,
                      decisionCode1Controller: _decisionCode1Controller,
                      decisionCode2Controller: _decisionCode2Controller,
                      decisionCode3Controller: _decisionCode3Controller,
                      decisionCode4Controller: _decisionCode4Controller,
                      latitudeController: _latitudeController,
                      longitudeController: _longitudeController,
                      radiusController: _radiusController,
                      rewardTextController: _rewardTextController,
                      riddleType: _riddleType,
                      isFetchingLocation: _isFetchingLocation,
                      backgroundImagePath: _backgroundImagePath,
                      selectedRewardItemId: _selectedRewardItemId,
                      availableItems: _allItems,
                      onRiddleTypeChanged: (value) => setState(() => _riddleType = value!),
                      onGetCurrentLocation: _getCurrentLocation,
                      onPickGpsBackgroundImage: _pickGpsBackgroundImage,
                      onRemoveGpsBackgroundImage: () => setState(() => _backgroundImagePath = null),
                      onRewardItemChanged: (itemId) => setState(() => _selectedRewardItemId = itemId),
                      pathSteps: _pathSteps,
                      onAddPathStep: _addPathStep,
                      onRemovePathStep: _removePathStep,
                      onPathDirectionChanged: _updatePathDirection,
                      onPathDistanceChanged: _updatePathDistance,
                    ),

                  const Divider(height: 40, thickness: 1),
                  CheckboxListTile(
                    title: const Text('Dies ist die finale Station der Mission'),
                    value: _isFinalClue,
                    onChanged: (value) => setState(() => _isFinalClue = value ?? false),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildItemInteractionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Interaktive Gegenstände (Optional)'),
        Text(
          'Definiere hier, was passiert, wenn ein Spieler einen Gegenstand auf dieses Bild anwendet.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        if (_itemInteractions.isEmpty)
          const Center(child: Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: Text('Noch keine Interaktionen definiert.'),
          )),
        ..._itemInteractions.map((interaction) {
          final item = _allItems.firstWhere((i) => i.id == interaction.itemId, orElse: () => Item(id: '?', name: 'Unbekannt', thumbnailPath: '', contentType: ItemContentType.text, content: ''));
          return Card(
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: ListTile(
              leading: const Icon(Icons.touch_app_outlined),
              title: Text('Wenn benutzt: "${item.name}"'),
              subtitle: Text('Neuer Inhalt: ${interaction.successContent.split('/').last}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_note_outlined),
                    onPressed: () => _showInteractionEditorDialog(existingInteraction: interaction),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    onPressed: () => setState(() => _itemInteractions.remove(interaction)),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
        const SizedBox(height: 16),
        Center(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Interaktion hinzufügen'),
            onPressed: () => _showInteractionEditorDialog(),
          ),
        ),
      ],
    );
  }

  Future<void> _showInteractionEditorDialog({ItemInteraction? existingInteraction}) async {
    final isEditing = existingInteraction != null;
    
    String? selectedItemId = isEditing ? existingInteraction.itemId : null;
    final successContentController = TextEditingController(text: isEditing ? existingInteraction.successContent : '');
    final successDescriptionController = TextEditingController(text: isEditing ? existingInteraction.successDescription : '');
    final failureMessageController = TextEditingController(text: isEditing ? existingInteraction.failureMessage : '');
    String successContentType = isEditing ? existingInteraction.successContentType : 'image';

    Future<void> pickSuccessImage(ImageSource source) async {
      final XFile? mediaFile = await _imagePicker.pickImage(source: source);
      if (mediaFile != null) {
        await _saveMediaFile(mediaFile.path, mediaFile.name, successContentController);
      }
    }

    final result = await showDialog<ItemInteraction?>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isEditing ? 'Interaktion bearbeiten' : 'Neue Interaktion'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      value: selectedItemId,
                      items: _allItems.map((item) => DropdownMenuItem(value: item.id, child: Text(item.name))).toList(),
                      onChanged: (value) => setDialogState(() => selectedItemId = value),
                      decoration: const InputDecoration(labelText: 'Auslöser-Item'),
                    ),
                    const SizedBox(height: 24),
                    const Text('Ergebnis bei Erfolg', style: TextStyle(fontWeight: FontWeight.bold)),
                    DropdownButtonFormField<String>(
                      value: successContentType,
                      items: const [
                        DropdownMenuItem(value: 'image', child: Text('Neues Bild')),
                        DropdownMenuItem(value: 'text', child: Text('Neuer Text')),
                      ],
                      onChanged: (value) => setDialogState(() => successContentType = value!),
                      decoration: const InputDecoration(labelText: 'Neuer Inhaltstyp'),
                    ),
                    
                    if (successContentType == 'image')
                      Column(
                        children: [
                          TextFormField(
                            controller: successContentController,
                            readOnly: true,
                            decoration: const InputDecoration(labelText: 'Neuer Bildpfad'),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              IconButton(icon: const Icon(Icons.photo_library), tooltip: 'Galerie', onPressed: () => pickSuccessImage(ImageSource.gallery)),
                              IconButton(icon: const Icon(Icons.camera_alt), tooltip: 'Kamera', onPressed: () => pickSuccessImage(ImageSource.camera)),
                            ],
                          )
                        ],
                      )
                    else 
                      TextFormField(
                        controller: successContentController,
                        decoration: const InputDecoration(labelText: 'Neuer Text'),
                      ),

                    TextFormField(
                      controller: successDescriptionController,
                      decoration: const InputDecoration(labelText: 'Neue Beschreibung (optional)'),
                    ),
                    const SizedBox(height: 24),
                    const Text('Ergebnis bei Misserfolg (Optional)', style: TextStyle(fontWeight: FontWeight.bold)),
                    TextFormField(
                      controller: failureMessageController,
                      decoration: const InputDecoration(labelText: 'Fehlermeldung'),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Abbrechen')),
                ElevatedButton(
                  onPressed: () {
                    if (selectedItemId == null || successContentController.text.isEmpty) {
                       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Bitte Item und Erfolgs-Inhalt festlegen.'),
                        backgroundColor: Colors.red,
                      ));
                      return;
                    }
                    final newInteraction = ItemInteraction(
                      itemId: selectedItemId!,
                      successContent: successContentController.text,
                      successContentType: successContentType,
                      failureMessage: failureMessageController.text.trim().isEmpty ? null : failureMessageController.text.trim(),
                      successDescription: successDescriptionController.text.trim().isEmpty ? null : successDescriptionController.text.trim(),
                    );
                    Navigator.pop(context, newInteraction);
                  },
                  child: const Text('Speichern'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != null) {
      setState(() {
        if (isEditing) {
          final index = _itemInteractions.indexOf(existingInteraction);
          if (index != -1) _itemInteractions[index] = result;
        } else {
          _itemInteractions.add(result);
        }
      });
    }
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20),
      ),
    );
  }
}
```

---
## lib/features/admin/admin_geofence_editor_screen.dart

```
// lib/features/admin/admin_geofence_editor_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:uuid/uuid.dart';
import '../../data/models/hunt.dart';

class AdminGeofenceEditorScreen extends StatefulWidget {
  final GeofenceTrigger? existingTrigger;
  final Hunt hunt;
  final Function(GeofenceTrigger) onSave;
  final List<String> existingTriggerIds;

  const AdminGeofenceEditorScreen({
    super.key,
    this.existingTrigger,
    required this.hunt,
    required this.onSave,
    required this.existingTriggerIds,
  });

  @override
  State<AdminGeofenceEditorScreen> createState() =>
      _AdminGeofenceEditorScreenState();
}

class _AdminGeofenceEditorScreenState extends State<AdminGeofenceEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _uuid = const Uuid();

  late TextEditingController _idController;
  late TextEditingController _messageController;
  late TextEditingController _latitudeController;
  late TextEditingController _longitudeController;
  late TextEditingController _radiusController;
  String? _selectedRewardItemId;
  bool _isFetchingLocation = false;

  bool get _isEditing => widget.existingTrigger != null;

  @override
  void initState() {
    super.initState();
    final trigger = widget.existingTrigger;
    // Generiert nur eine neue ID, wenn ein neuer Trigger erstellt wird
    _idController = TextEditingController(text: trigger?.id ?? _uuid.v4().substring(0, 8));
    _messageController = TextEditingController(text: trigger?.message ?? '');
    _latitudeController =
        TextEditingController(text: trigger?.latitude.toString() ?? '');
    _longitudeController =
        TextEditingController(text: trigger?.longitude.toString() ?? '');
    _radiusController =
        TextEditingController(text: trigger?.radius.toString() ?? '20');
    _selectedRewardItemId = trigger?.rewardItemId;
  }

  @override
  void dispose() {
    _idController.dispose();
    _messageController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _radiusController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isFetchingLocation = true);
    try {
      var permission = await Permission.location.request();
      if (permission.isGranted) {
        Position position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high);
        setState(() {
          _latitudeController.text = position.latitude.toString();
          _longitudeController.text = position.longitude.toString();
        });
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Standort-Berechtigung wurde verweigert.'),
            backgroundColor: Colors.red,
          ));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Standort konnte nicht abgerufen werden: $e'),
          backgroundColor: Colors.red,
        ));
      }
    } finally {
      if (mounted) {
        setState(() => _isFetchingLocation = false);
      }
    }
  }

  void _save() {
    if (_formKey.currentState!.validate()) {
      final trigger = GeofenceTrigger(
        id: _idController.text.trim(),
        message: _messageController.text.trim(),
        latitude: double.parse(_latitudeController.text.trim()),
        longitude: double.parse(_longitudeController.text.trim()),
        radius: double.parse(_radiusController.text.trim()),
        rewardItemId: _selectedRewardItemId,
        hasBeenTriggered: widget.existingTrigger?.hasBeenTriggered ?? false,
      );
      widget.onSave(trigger);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Trigger bearbeiten' : 'Neuer Trigger'),
        actions: [IconButton(onPressed: _save, icon: const Icon(Icons.save))],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ============================================================
            // GEÄNDERT: ID-Feld ist jetzt bearbeitbar und wird validiert
            // ============================================================
            TextFormField(
              controller: _idController,
              decoration: const InputDecoration(
                labelText: 'Eindeutige ID',
                hintText: 'z.B. PARK_EINGANG (keine Leerzeichen)',
              ),
              validator: (value) {
                final id = value?.trim() ?? '';
                if (id.isEmpty) {
                  return 'Die ID darf nicht leer sein.';
                }
                if (id.contains(' ')) {
                  return 'Die ID darf keine Leerzeichen enthalten.';
                }
                // Prüft auf Einzigartigkeit, erlaubt aber die eigene ID bei der Bearbeitung
                final otherIds = List<String>.from(widget.existingTriggerIds);
                if (_isEditing) {
                  otherIds.remove(widget.existingTrigger!.id);
                }
                if (otherIds.contains(id)) {
                  return 'Diese ID wird bereits verwendet.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _messageController,
              decoration: const InputDecoration(
                labelText: 'Nachricht für den Spieler',
                hintText: 'z.B. Du hast eine versteckte Notiz gefunden!',
                alignLabelWithHint: true,
              ),
              maxLines: 4,
              validator: (v) =>
                  (v == null || v.isEmpty) ? 'Nachricht ist ein Pflichtfeld.' : null,
            ),
            const SizedBox(height: 24),
            Text('Standort & Radius',
                style: Theme.of(context).textTheme.titleLarge),
            const Divider(),
            const SizedBox(height: 16),
            TextFormField(
              controller: _latitudeController,
              decoration: const InputDecoration(labelText: 'Breitengrad (Latitude)'),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: (v) =>
                  (v == null || v.isEmpty || double.tryParse(v) == null)
                      ? 'Breitengrad erforderlich'
                      : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _longitudeController,
              decoration: const InputDecoration(labelText: 'Längengrad (Longitude)'),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              validator: (v) =>
                  (v == null || v.isEmpty || double.tryParse(v) == null)
                      ? 'Längengrad erforderlich'
                      : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _radiusController,
              decoration: const InputDecoration(
                  labelText: 'Radius in Metern', hintText: 'z.B. 20'),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (v) =>
                  (v == null || v.isEmpty || int.tryParse(v) == null)
                      ? 'Radius erforderlich'
                      : null,
            ),
            const SizedBox(height: 16),
            Center(
              child: _isFetchingLocation
                  ? const CircularProgressIndicator()
                  : ElevatedButton.icon(
                      icon: const Icon(Icons.my_location),
                      label: const Text('Aktuellen Standort eintragen'),
                      onPressed: _getCurrentLocation,
                    ),
            ),
            const SizedBox(height: 24),
            Text('Optionale Belohnung',
                style: Theme.of(context).textTheme.titleLarge),
            const Divider(),
            const SizedBox(height: 16),
            _buildItemDropdown(),
          ],
        ),
      ),
    );
  }

  Widget _buildItemDropdown() {
    final items = widget.hunt.items.values.toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    final dropdownItems = [
      const DropdownMenuItem<String>(
        value: null,
        child: Text('Kein Item', style: TextStyle(fontStyle: FontStyle.italic)),
      ),
      ...items.map((item) {
        return DropdownMenuItem<String>(
          value: item.id,
          child: Text(item.name),
        );
      }),
    ];

    return DropdownButtonFormField<String>(
      value: _selectedRewardItemId,
      items: dropdownItems,
      onChanged: (itemId) {
        setState(() {
          _selectedRewardItemId = itemId;
        });
      },
      decoration: const InputDecoration(
        labelText: 'Belohnungs-Item',
        hintText: 'Spieler erhält dieses Item, wenn der Trigger auslöst',
      ),
    );
  }
}
//Werkzeugkiste
```

---
## lib/features/admin/admin_geofence_list_screen.dart

```
// lib/features/admin/admin_geofence_list_screen.dart

import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../core/services/clue_service.dart';
import '../../data/models/hunt.dart';
import 'admin_geofence_editor_screen.dart';

class AdminGeofenceListScreen extends StatefulWidget {
  final Hunt hunt;

  const AdminGeofenceListScreen({super.key, required this.hunt});

  @override
  State<AdminGeofenceListScreen> createState() =>
      _AdminGeofenceListScreenState();
}

class _AdminGeofenceListScreenState extends State<AdminGeofenceListScreen> {
  final ClueService _clueService = ClueService();
  late List<GeofenceTrigger> _triggers;

  @override
  void initState() {
    super.initState();
    _triggers = List.from(widget.hunt.geofenceTriggers);
  }

  Future<void> _saveChanges() async {
    final allHunts = await _clueService.loadHunts();
    final index = allHunts.indexWhere((h) => h.name == widget.hunt.name);
    if (index != -1) {
      // Erstelle eine neue Hunt-Instanz mit der aktualisierten Trigger-Liste
      final updatedHunt = Hunt(
        name: allHunts[index].name,
        clues: allHunts[index].clues,
        items: allHunts[index].items,
        briefingText: allHunts[index].briefingText,
        briefingImageUrl: allHunts[index].briefingImageUrl,
        startingItemIds: allHunts[index].startingItemIds,
        targetTimeInMinutes: allHunts[index].targetTimeInMinutes,
        geofenceTriggers: _triggers,
      );
      allHunts[index] = updatedHunt;
      await _clueService.saveHunts(allHunts);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Änderungen gespeichert.'),
            duration: Duration(seconds: 1)),
      );
    }
  }

  Future<void> _openEditor({GeofenceTrigger? existingTrigger}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminGeofenceEditorScreen(
          existingTrigger: existingTrigger,
          hunt: widget.hunt,
          existingTriggerIds: _triggers.map((t) => t.id).toList(),
          onSave: (newTrigger) {
            setState(() {
              final index =
                  _triggers.indexWhere((t) => t.id == newTrigger.id);
              if (index != -1) {
                _triggers[index] = newTrigger;
              } else {
                _triggers.add(newTrigger);
              }
            });
            _saveChanges();
          },
        ),
      ),
    );
  }

  Future<void> _deleteTrigger(GeofenceTrigger trigger) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Löschen bestätigen'),
        content: Text(
            'Trigger "${trigger.id}" wirklich löschen?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Abbrechen')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('LÖSCHEN')),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        _triggers.removeWhere((t) => t.id == trigger.id);
      });
      await _saveChanges();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Geofence-Trigger'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Neuer Trigger'),
        onPressed: () => _openEditor(),
      ),
      body: _triggers.isEmpty
          ? const Center(
              child: Text(
                'Noch keine Trigger erstellt.\nEin Trigger löst automatisch eine Nachricht aus, wenn der Spieler einen bestimmten Ort betritt.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: _triggers.length,
              itemBuilder: (context, index) {
                final trigger = _triggers[index];
                return ListTile(
                  leading: const Icon(Icons.location_searching, size: 40),
                  title: Text('ID: ${trigger.id}'),
                  subtitle: Text(trigger.message, maxLines: 2, overflow: TextOverflow.ellipsis),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_note),
                        tooltip: 'Bearbeiten',
                        onPressed: () => _openEditor(existingTrigger: trigger),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.redAccent),
                        tooltip: 'Löschen',
                        onPressed: () => _deleteTrigger(trigger),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
```

---
## lib/features/admin/admin_global_item_editor_screen.dart

```
// lib/features/admin/admin_global_item_editor_screen.dart

import 'package:flutter/material.dart';
import '../../data/models/item.dart';

class AdminGlobalItemEditorScreen extends StatefulWidget {
  final Item? existingItem;
  final List<String> existingItemIds;
  final Function(Item) onSave;

  const AdminGlobalItemEditorScreen({
    super.key,
    this.existingItem,
    required this.existingItemIds,
    required this.onSave,
  });

  @override
  State<AdminGlobalItemEditorScreen> createState() =>
      _AdminGlobalItemEditorScreenState();
}

class _AdminGlobalItemEditorScreenState
    extends State<AdminGlobalItemEditorScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _idController;
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _contentController;
  late ItemCategory _selectedCategory;

  bool get _isEditing => widget.existingItem != null;

  @override
  void initState() {
    super.initState();
    final item = widget.existingItem;
    _idController = TextEditingController(text: item?.id ?? '');
    _nameController = TextEditingController(text: item?.name ?? '');
    _descriptionController =
        TextEditingController(text: item?.description ?? '');
    _contentController = TextEditingController(text: item?.content ?? '');
    _selectedCategory = item?.itemCategory ?? ItemCategory.INFO;
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final newItem = Item(
        id: _idController.text.trim(),
        name: _nameController.text.trim(),
        thumbnailPath: 'assets/items/placeholder.png', // Platzhalter
        contentType: _selectedCategory == ItemCategory.INTERACTIVE
            ? ItemContentType.interactive_widget
            : ItemContentType.text,
        content: _contentController.text.trim(),
        description: _descriptionController.text.trim(),
        itemCategory: _selectedCategory,
      );

      widget.onSave(newItem);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Werkzeug bearbeiten' : 'Neues Werkzeug'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _submitForm,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _idController,
                decoration: const InputDecoration(
                  labelText: 'Eindeutige ID',
                  hintText: 'z.B. morse_alphabet (keine Leerzeichen)',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Die ID darf nicht leer sein.';
                  }
                  if (value.contains(' ')) {
                    return 'Die ID darf keine Leerzeichen enthalten.';
                  }
                  if (!_isEditing &&
                      widget.existingItemIds.contains(value.trim())) {
                    return 'Diese ID wird bereits verwendet.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Anzeigename',
                  hintText: 'z.B. Morse-Alphabet',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Der Name darf nicht leer sein.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<ItemCategory>(
                value: _selectedCategory,
                items: const [
                  DropdownMenuItem(
                      value: ItemCategory.INFO,
                      child: Text('Info-Item (Nachschlagewerk)')),
                  DropdownMenuItem(
                      value: ItemCategory.INTERACTIVE,
                      child: Text('Interaktives Werkzeug')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedCategory = value;
                    });
                  }
                },
                decoration: const InputDecoration(labelText: 'Typ des Werkzeugs'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contentController,
                decoration: InputDecoration(
                  labelText: _selectedCategory == ItemCategory.INTERACTIVE
                      ? 'Widget-Kennung'
                      : 'Inhalt (Text)',
                  hintText: _selectedCategory == ItemCategory.INTERACTIVE
                      ? 'z.B. taschenlampe'
                      : 'Hier den Text für das Nachschlagewerk eingeben.',
                ),
                maxLines: _selectedCategory == ItemCategory.INTERACTIVE ? 1 : 5,
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Dieses Feld ist Pflicht.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Beschreibung',
                  hintText: 'z.B. Ein Standard-Alphabet zur Morsetelegrafie.',
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

---
## lib/features/admin/admin_global_item_list_screen.dart

```
// lib/features/admin/admin_global_item_list_screen.dart

import 'package:flutter/material.dart';
import '../../core/services/clue_service.dart';
import '../../data/models/item.dart';
import 'admin_global_item_editor_screen.dart';

class AdminGlobalItemListScreen extends StatefulWidget {
  const AdminGlobalItemListScreen({super.key});

  @override
  State<AdminGlobalItemListScreen> createState() =>
      _AdminGlobalItemListScreenState();
}

class _AdminGlobalItemListScreenState extends State<AdminGlobalItemListScreen> {
  final ClueService _clueService = ClueService();
  List<Item> _globalItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    setState(() => _isLoading = true);
    final items = await _clueService.loadGlobalItems();
    if (mounted) {
      setState(() {
        _globalItems = items;
        _isLoading = false;
      });
    }
  }

  Future<void> _openEditor({Item? existingItem}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminGlobalItemEditorScreen(
          existingItem: existingItem,
          existingItemIds: _globalItems.map((i) => i.id).toList(),
          onSave: (newItem) async {
            setState(() {
              final index =
                  _globalItems.indexWhere((item) => item.id == newItem.id);
              if (index != -1) {
                _globalItems[index] = newItem;
              } else {
                _globalItems.add(newItem);
              }
            });
            await _clueService.saveGlobalItems(_globalItems);
          },
        ),
      ),
    );
  }

  Future<void> _deleteItem(Item item) async {
    final confirm = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
              title: const Text('Löschen bestätigen'),
              content: Text(
                  'Werkzeug "${item.name}" wirklich löschen? Es wird aus allen Missionen entfernt, die es als Belohnung nutzen.'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Abbrechen')),
                TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('LÖSCHEN')),
              ],
            ));

    if (confirm == true) {
      setState(() {
        _globalItems.removeWhere((i) => i.id == item.id);
      });
      await _clueService.saveGlobalItems(_globalItems);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Globale Werkzeugkiste'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Neues Werkzeug'),
        onPressed: () => _openEditor(),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _globalItems.isEmpty
              ? const Center(
                  child: Text(
                    'Noch keine globalen Werkzeuge oder Info-Items erstellt.',
                    textAlign: TextAlign.center,
                  ),
                )
              : ListView.builder(
                  itemCount: _globalItems.length,
                  itemBuilder: (context, index) {
                    final item = _globalItems[index];
                    return ListTile(
                      leading: Icon(
                          item.itemCategory == ItemCategory.INTERACTIVE
                              ? Icons.construction
                              : Icons.info_outline,
                          size: 40),
                      title: Text(item.name),
                      subtitle: Text('ID: ${item.id}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_note),
                            onPressed: () => _openEditor(existingItem: item),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.redAccent),
                            onPressed: () => _deleteItem(item),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
```

---
## lib/features/admin/admin_hunt_list_screen.dart

```
// lib/features/admin/admin_hunt_list_screen.dart

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import '../../core/services/clue_service.dart';
import '../../data/models/hunt.dart';
import 'admin_dashboard_screen.dart';
import 'admin_change_password_screen.dart';
import 'admin_hunt_settings_screen.dart';
import 'admin_global_item_list_screen.dart';
import 'admin_ai_generator_screen.dart';

class AdminHuntListScreen extends StatefulWidget {
  const AdminHuntListScreen({super.key});

  @override
  State<AdminHuntListScreen> createState() => _AdminHuntListScreenState();
}

class _AdminHuntListScreenState extends State<AdminHuntListScreen> {
  final ClueService _clueService = ClueService();
  List<Hunt> _hunts = [];

  @override
  void initState() {
    super.initState();
    _loadHunts();
  }

  Future<void> _loadHunts() async {
    final loadedHunts = await _clueService.loadHunts();
    if (mounted) {
      setState(() => _hunts = loadedHunts);
    }
  }

  Future<void> _navigateToHuntSettings(Hunt? hunt) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AdminHuntSettingsScreen(
          hunt: hunt,
          existingHuntNames: _hunts
              .where((h) => h.name != hunt?.name)
              .map((h) => h.name)
              .toList(),
        ),
      ),
    );

    if (result == true) {
      _loadHunts();
    }
  }

  void _navigateToDashboard(Hunt hunt) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminDashboardScreen(hunt: hunt),
      ),
    ).then((_) => _loadHunts());
  }

  Future<void> _deleteHunt(Hunt huntToDelete) async {
    final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
              title: const Text('Mission löschen?'),
              content: Text(
                  'Möchtest du die Mission "${huntToDelete.name}" wirklich endgültig löschen?'),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Abbrechen')),
                TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Löschen')),
              ],
            ));

    if (confirm == true) {
      _hunts.removeWhere((hunt) => hunt.name == huntToDelete.name);
      await _clueService.saveHunts(_hunts);
      _loadHunts();
    }
  }

  Future<void> _importHunt() async {
    final result = await _clueService.importHunt();
    if (!mounted) return;

    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Import abgebrochen.')),
      );
    } else if (result == "EXISTS") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Fehler: Eine Mission mit diesem Namen existiert bereits.'),
            backgroundColor: Colors.orange),
      );
    } else if (result == "ERROR") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Fehler: Die Datei konnte nicht importiert werden. Bitte stelle sicher, dass es eine gültige .cluemaster-Datei ist.'),
            backgroundColor: Colors.red),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Die Mission "$result" wurde erfolgreich importiert.'),
            backgroundColor: Colors.green),
      );
      _loadHunts();
    }
  }

  Future<void> _navigateToAiGenerator() async {
    final bool? missionCreated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AdminAiGeneratorScreen()),
    );
    if (missionCreated == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Neue KI-Mission wurde zur Liste hinzugefügt!'),
          backgroundColor: Colors.green,
        ),
      );
      _loadHunts();
    }
  }

  Future<void> _exportHuntWithFeedback(Hunt hunt) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${hunt.name}" wird zum Teilen vorbereitet...'),
        duration: const Duration(seconds: 4),
      ),
    );

    try {
      await _clueService.exportHunt(hunt, context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fehler beim Exportieren: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pop(true);
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const AutoSizeText(
            'Mission Room',
            maxLines: 1,
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.construction_outlined),
              tooltip: 'Globale Werkzeugkiste',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AdminGlobalItemListScreen()),
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.lock_outline),
              tooltip: 'Passwort ändern',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const AdminChangePasswordScreen()),
                );
              },
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: _hunts.isEmpty
                  ? const Center(
                      child: Text('Keine Missionen gefunden. Erstelle eine neue!'),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 80, top: 8),
                      itemCount: _hunts.length,
                      itemBuilder: (context, index) {
                        final hunt = _hunts[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          child: InkWell(
                            onTap: () => _navigateToDashboard(hunt),
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    hunt.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Text(
                                        '${hunt.clues.length} Stationen',
                                        style: TextStyle(
                                            color: Colors.grey[400],
                                            fontSize: 14),
                                      ),
                                      const Spacer(),
                                      IconButton(
                                        icon: const Icon(Icons.share, color: Colors.blue),
                                        tooltip: 'Mission teilen/exportieren',
                                        onPressed: () => _exportHuntWithFeedback(hunt),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.settings),
                                        tooltip: 'Missions-Einstellungen',
                                        onPressed: () => _navigateToHuntSettings(hunt),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.edit),
                                        tooltip: 'Stationen bearbeiten',
                                        onPressed: () => _navigateToDashboard(hunt),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete, color: Colors.red),
                                        tooltip: 'Mission löschen',
                                        onPressed: () => _deleteHunt(hunt),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
        floatingActionButton: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'new') {
              _navigateToHuntSettings(null);
            } else if (value == 'import') {
              _importHunt();
            } else if (value == 'ai') {
              _navigateToAiGenerator();
            }
          },
          itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
            const PopupMenuItem<String>(
              value: 'new',
              child: ListTile(
                leading: Icon(Icons.add),
                title: Text('Neue Mission erstellen'),
              ),
            ),
            const PopupMenuItem<String>(
              value: 'import',
              child: ListTile(
                leading: Icon(Icons.file_download),
                title: Text('Mission importieren'),
              ),
            ),
            const PopupMenuItem<String>(
              value: 'ai',
              child: ListTile(
                leading: Icon(Icons.auto_awesome),
                title: Text('KI-Mission erstellen'),
              ),
            ),
          ],
          child: FloatingActionButton.extended(
            onPressed: null, // Wird durch PopupMenuButton gesteuert
            label: const Text('Hinzufügen'),
            icon: const Icon(Icons.add),
          ),
        ),
      ),
    );
  }
}
```

---
## lib/features/admin/admin_hunt_settings_screen.dart

```
// lib/features/admin/admin_hunt_settings_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import '../../core/services/clue_service.dart';
import '../../data/models/hunt.dart';
import '../../data/models/item.dart';

class AdminHuntSettingsScreen extends StatefulWidget {
  final Hunt? hunt;
  final List<String> existingHuntNames;

  const AdminHuntSettingsScreen({
    super.key,
    this.hunt,
    this.existingHuntNames = const [],
  });

  @override
  State<AdminHuntSettingsScreen> createState() =>
      _AdminHuntSettingsScreenState();
}

class _AdminHuntSettingsScreenState extends State<AdminHuntSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _clueService = ClueService();
  final _imagePicker = ImagePicker();

  late TextEditingController _nameController;
  late TextEditingController _briefingTextController;
  late TextEditingController _targetTimeController;
  late TextEditingController _primaryColorController;
  String? _briefingImagePath;
  String? _selectedFontFamily;
  
  // HINZUGEFÜGT: State für die neue Checkbox
  late bool _allowRiddleSkips;

  List<Item> _allAvailableItems = [];
  bool _isLoadingItems = true;

  late Set<String> _selectedStartItemIds;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.hunt?.name ?? '');
    _briefingTextController =
        TextEditingController(text: widget.hunt?.briefingText ?? '');
    _targetTimeController = TextEditingController(
      text: widget.hunt?.targetTimeInMinutes?.toString() ?? '',
    );
    _primaryColorController = TextEditingController(text: widget.hunt?.primaryColorHex ?? 'FFC107');
    _briefingImagePath = widget.hunt?.briefingImageUrl;
    _selectedStartItemIds = Set<String>.from(widget.hunt?.startingItemIds ?? []);
    _selectedFontFamily = widget.hunt?.fontFamily;
    
    // HINZUGEFÜGT: Initialisiert den Wert der Checkbox
    _allowRiddleSkips = widget.hunt?.allowRiddleSkips ?? false;

    _loadAllItems();
  }

  Future<void> _loadAllItems() async {
    setState(() => _isLoadingItems = true);
    
    final globalItems = await _clueService.loadGlobalItems();
    final huntItems = widget.hunt?.items.values.toList() ?? [];

    final allItemsMap = { for (var item in huntItems) item.id : item };
    for (var gItem in globalItems) {
      allItemsMap.putIfAbsent(gItem.id, () => gItem);
    }
    
    final combinedList = allItemsMap.values.toList();
    combinedList.sort((a, b) => a.name.compareTo(b.name));

    if (mounted) {
      setState(() {
        _allAvailableItems = combinedList;
        _isLoadingItems = false;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _briefingTextController.dispose();
    _targetTimeController.dispose();
    _primaryColorController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final pickedFile = await _imagePicker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = pickedFile.path.split('/').last;
      final savedImage =
          await File(pickedFile.path).copy('${appDir.path}/$fileName');
      setState(() {
        _briefingImagePath = 'file://${savedImage.path}';
      });
    }
  }

  Future<void> _saveHunt() async {
    if (_formKey.currentState!.validate()) {
      final allHunts = await _clueService.loadHunts();

      final targetTimeText = _targetTimeController.text.trim();
      final int? targetTime =
          targetTimeText.isNotEmpty ? int.tryParse(targetTimeText) : null;

      final updatedHunt = Hunt(
        name: _nameController.text.trim(),
        briefingText: _briefingTextController.text.trim().isEmpty
            ? null
            : _briefingTextController.text.trim(),
        briefingImageUrl: _briefingImagePath,
        targetTimeInMinutes: targetTime,
        clues: widget.hunt?.clues ?? {},
        items: widget.hunt?.items ?? {},
        startingItemIds: _selectedStartItemIds.toList(),
        geofenceTriggers: widget.hunt?.geofenceTriggers ?? [],
        primaryColorHex: _primaryColorController.text.trim(),
        fontFamily: _selectedFontFamily,
        clueOrder: widget.hunt?.clueOrder ?? [],
        // HINZUGEFÜGT: Speichert den Wert der Checkbox
        allowRiddleSkips: _allowRiddleSkips,
      );

      if (widget.hunt == null) {
        allHunts.add(updatedHunt);
      } else {
        final index = allHunts.indexWhere((h) => h.name == widget.hunt!.name);
        if (index != -1) {
          allHunts[index] = updatedHunt;
        }
      }

      await _clueService.saveHunts(allHunts);
      if (mounted) {
        Navigator.pop(context, true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.hunt == null ? 'Neue Mission' : 'Missions-Einstellungen'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveHunt,
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Basis-Einstellungen', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name der Mission',
                hintText: 'z.B. Schatzsuche im Park',
              ),
              validator: (value) {
                final name = value?.trim() ?? '';
                if (name.isEmpty) {
                  return 'Der Name darf nicht leer sein.';
                }
                if (widget.existingHuntNames.any((element) =>
                    element.toLowerCase() == name.toLowerCase() &&
                    name.toLowerCase() != widget.hunt?.name.toLowerCase())) {
                  return 'Eine Mission mit diesem Namen existiert bereits.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _targetTimeController,
              decoration: const InputDecoration(
                labelText: 'Optionale Zielzeit (in Minuten)',
                hintText: 'z.B. 60 für eine Stunde',
                prefixIcon: Icon(Icons.timer_outlined),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            ),
            
            // HINZUGEFÜGT: Die neue Checkbox für die Gameplay-Einstellung
            const SizedBox(height: 8),
            CheckboxListTile(
              title: const Text('Spielern das Überspringen von Rätseln erlauben'),
              subtitle: const Text('Fügt eine Option im Spielermenü hinzu (gegen Punktabzug).'),
              value: _allowRiddleSkips,
              onChanged: (value) {
                setState(() {
                  _allowRiddleSkips = value ?? false;
                });
              },
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
            ),
            
            const Divider(height: 40),
            Text('Optionales Missions-Briefing', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              controller: _briefingTextController,
              decoration: const InputDecoration(
                labelText: 'Story-Einleitung',
                hintText: 'Agent 00Sven, Ihre Mission...',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
              maxLines: 6,
            ),
            const SizedBox(height: 16),
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade700),
                borderRadius: BorderRadius.circular(8),
              ),
              child: _briefingImagePath != null
                  ? Image.file(File(_briefingImagePath!.replaceFirst('file://', '')), fit: BoxFit.cover)
                  : const Center(child: Text('Kein Briefing-Bild')),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _pickImage,
                  icon: const Icon(Icons.image),
                  label: const Text('Bild auswählen'),
                ),
                const SizedBox(width: 8),
                if (_briefingImagePath != null)
                  TextButton.icon(
                    onPressed: () => setState(() => _briefingImagePath = null),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Bild entfernen'),
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                  )
              ],
            ),

            const Divider(height: 40),
            Text('Start-Ausrüstung', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            _isLoadingItems
              ? const Center(child: Padding(padding: EdgeInsets.all(16.0), child: CircularProgressIndicator()))
              : _allAvailableItems.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.0),
                    child: Text('Du musst zuerst Items in der Item-Bibliothek oder der globalen Werkzeugkiste anlegen, um sie hier auswählen zu können.', textAlign: TextAlign.center),
                  )
                : Card(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: _allAvailableItems.map((item) {
                          final isGlobal = item.itemCategory == ItemCategory.INFO || item.itemCategory == ItemCategory.INTERACTIVE;
                          
                          return CheckboxListTile(
                            title: Row(
                              children: [
                                Text(item.name),
                                if (isGlobal) ...[
                                  const SizedBox(width: 8),
                                  const Icon(Icons.public, size: 16, color: Colors.cyan),
                                ]
                              ],
                            ),
                            subtitle: Text(
                              isGlobal ? 'ID: ${item.id} (Global)' : 'ID: ${item.id}', 
                              style: const TextStyle(color: Colors.grey)
                            ),
                            value: _selectedStartItemIds.contains(item.id),
                            onChanged: (bool? value) {
                              setState(() {
                                if (value == true) {
                                  _selectedStartItemIds.add(item.id);
                                } else {
                                  _selectedStartItemIds.remove(item.id);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                    ),
                  ),
            
            const Divider(height: 40),
            Text('Design & Aussehen', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              controller: _primaryColorController,
              decoration: const InputDecoration(
                labelText: 'Primärfarbe (Hex-Code)',
                hintText: 'z.B. FF4081 für Pink',
                prefixIcon: Icon(Icons.color_lens_outlined),
              ),
              maxLength: 6,
              validator: (value) {
                if (value == null || !RegExp(r'^[0-9a-fA-F]{6}$').hasMatch(value)) {
                  return 'Bitte gültigen 6-stelligen Hex-Code eingeben.';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String?>(
              value: _selectedFontFamily,
              items: const [
                DropdownMenuItem(value: null, child: Text('Standard-Schriftart')),
                DropdownMenuItem(value: 'SpecialElite', child: Text('SpecialElite (Schreibmaschine)')),
              ],
              onChanged: (value) {
                setState(() {
                  _selectedFontFamily = value;
                });
              },
              decoration: const InputDecoration(
                labelText: 'Schriftart für Überschriften',
                prefixIcon: Icon(Icons.font_download_outlined),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

---
## lib/features/admin/admin_item_editor_screen.dart

```
// lib/features/admin/admin_item_editor_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_sound/flutter_sound.dart'; // NEUER IMPORT
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:uuid/uuid.dart';

import '../../data/models/item.dart';

class AdminItemEditorScreen extends StatefulWidget {
  final Item? existingItem;
  final List<String> existingItemIds;
  final Function(Item) onSave;

  const AdminItemEditorScreen({
    super.key,
    this.existingItem,
    required this.existingItemIds,
    required this.onSave,
  });

  @override
  State<AdminItemEditorScreen> createState() => _AdminItemEditorScreenState();
}

class _AdminItemEditorScreenState extends State<AdminItemEditorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _imagePicker = ImagePicker();
  final _uuid = const Uuid();

  // --- NEU: flutter_sound Instanz ---
  final FlutterSoundRecorder _audioRecorder = FlutterSoundRecorder();
  bool _isRecorderInitialized = false;
  bool _isRecording = false;

  late TextEditingController _idController;
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _examineTextController;
  late TextEditingController _contentController;
  late ItemContentType _selectedContentType;

  bool get _isEditing => widget.existingItem != null;

  @override
  void initState() {
    super.initState();
    _initializeRecorder(); // Recorder initialisieren
    final item = widget.existingItem;
    _idController = TextEditingController(text: item?.id ?? '');
    _nameController = TextEditingController(text: item?.name ?? '');
    _descriptionController = TextEditingController(text: item?.description ?? '');
    _examineTextController = TextEditingController(text: item?.examineText ?? '');
    _contentController = TextEditingController(text: item?.content ?? '');
    _selectedContentType = item?.contentType ?? ItemContentType.text;
  }

  Future<void> _initializeRecorder() async {
    // Die Berechtigungsabfrage findet bereits im anderen Editor statt,
    // aber zur Sicherheit kann sie hier wiederholt werden.
    await _audioRecorder.openRecorder();
    setState(() {
      _isRecorderInitialized = true;
    });
  }

  @override
  void dispose() {
    _idController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _examineTextController.dispose();
    _contentController.dispose();
    _audioRecorder.closeRecorder(); // Recorder sauber schließen
    super.dispose();
  }

  Future<void> _pickMedia(ImageSource source) async {
    XFile? mediaFile;
    if (_selectedContentType == ItemContentType.image) {
      mediaFile = await _imagePicker.pickImage(source: source, imageQuality: 80);
    } else if (_selectedContentType == ItemContentType.video) {
      mediaFile = await _imagePicker.pickVideo(source: source);
    }
    if (mediaFile != null) {
      await _saveMediaFile(mediaFile.path, mediaFile.name);
    }
  }

  Future<void> _toggleRecording() async {
    if (!_isRecorderInitialized) return;

    if (_audioRecorder.isRecording) {
      final pathValue = await _audioRecorder.stopRecorder();
      if (pathValue != null) {
        await _saveMediaFile(pathValue, 'audio_aufnahme_item.m4a');
      }
      if (mounted) setState(() => _isRecording = false);
    } else {
      final dir = await getApplicationDocumentsDirectory();
      final filePath = path.join(dir.path, '${_uuid.v4()}.m4a');
      await _audioRecorder.startRecorder(toFile: filePath, codec: Codec.aacMP4);
      if (mounted) setState(() => _isRecording = true);
    }
  }

  Future<void> _saveMediaFile(String originalPath, String originalName) async {
    final dir = await getApplicationDocumentsDirectory();
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_$originalName';
    final newPath = path.join(dir.path, fileName);
    await File(originalPath).copy(newPath);
    if (mounted) {
      setState(() {
        _contentController.text = 'file://$newPath';
      });
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final newItem = Item(
        id: _idController.text.trim(),
        name: _nameController.text.trim(),
        thumbnailPath: 'assets/items/placeholder.png',
        contentType: _selectedContentType,
        content: _contentController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        examineText: _examineTextController.text.trim().isEmpty
            ? null
            : _examineTextController.text.trim(),
      );

      widget.onSave(newItem);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Item bearbeiten' : 'Neues Item erstellen'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            tooltip: 'Speichern',
            onPressed: _submitForm,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _idController,
                decoration: const InputDecoration(
                  labelText: 'Eindeutige ID',
                  hintText: 'z.B. schluessel_rot (keine Leerzeichen)',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Die ID darf nicht leer sein.';
                  }
                  if (value.contains(' ')) {
                    return 'Die ID darf keine Leerzeichen enthalten.';
                  }
                  if (!_isEditing && widget.existingItemIds.contains(value.trim())) {
                    return 'Diese ID wird bereits verwendet.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Anzeigename',
                  hintText: 'z.B. Roter Schlüssel',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Der Name darf nicht leer sein.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              Text('Inhalt & Aussehen',
                  style: Theme.of(context).textTheme.titleLarge),
              const Divider(),
              const SizedBox(height: 16),
              DropdownButtonFormField<ItemContentType>(
                value: _selectedContentType,
                items: const [
                  DropdownMenuItem(value: ItemContentType.text, child: Text('Text')),
                  DropdownMenuItem(value: ItemContentType.image, child: Text('Bild')),
                  DropdownMenuItem(value: ItemContentType.audio, child: Text('Audio')),
                  DropdownMenuItem(value: ItemContentType.video, child: Text('Video')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedContentType = value;
                      _contentController.clear();
                    });
                  }
                },
                decoration: const InputDecoration(labelText: 'Typ des Inhalts'),
              ),
              const SizedBox(height: 16),
              _buildMediaContentField(),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Beschreibung (Flavor Text)',
                  hintText: 'z.B. Ein alter, rostiger Schlüssel.',
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _examineTextController,
                decoration: const InputDecoration(
                  labelText: '"Untersuchen"-Text (optionaler Hinweis)',
                  hintText:
                      'z.B. Bei genauerer Betrachtung siehst du die Gravur "Keller".',
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMediaContentField() {
    switch (_selectedContentType) {
      case ItemContentType.text:
        return TextFormField(
          controller: _contentController,
          decoration: const InputDecoration(labelText: 'Inhalt (Text)'),
          maxLines: 4,
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Inhalt erforderlich' : null,
        );
      case ItemContentType.image:
      case ItemContentType.video:
        return Column(
          children: [
            TextFormField(
              controller: _contentController,
              readOnly: true,
              decoration: InputDecoration(labelText: 'Dateipfad (${_selectedContentType.name})'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Datei erforderlich' : null,
            ),
            const SizedBox(height: 8),
            Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              ElevatedButton.icon(
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Galerie'),
                  onPressed: () => _pickMedia(ImageSource.gallery)),
              ElevatedButton.icon(
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Kamera'),
                  onPressed: () => _pickMedia(ImageSource.camera)),
            ]),
          ],
        );
      case ItemContentType.audio:
        return Column(
          children: [
            TextFormField(
              controller: _contentController,
              readOnly: true,
              decoration: const InputDecoration(labelText: 'Dateipfad (audio)'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Datei erforderlich' : null,
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              icon: Icon(_isRecording ? Icons.stop : Icons.mic),
              label: Text(_isRecording ? 'Stopp' : 'Aufnehmen'),
              onPressed: _toggleRecording,
              style: ElevatedButton.styleFrom(
                  backgroundColor: _isRecording ? Colors.red : null),
            ),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
```

---
## lib/features/admin/admin_item_list_screen.dart

```
// lib/features/admin/admin_item_list_screen.dart

import 'package:flutter/material.dart';
import '../../core/services/clue_service.dart';
import '../../data/models/hunt.dart';
import '../../data/models/item.dart';
import 'admin_item_editor_screen.dart'; // NEU: Import für den Editor

class AdminItemListScreen extends StatefulWidget {
  final Hunt hunt;

  const AdminItemListScreen({super.key, required this.hunt});

  @override
  State<AdminItemListScreen> createState() => _AdminItemListScreenState();
}

class _AdminItemListScreenState extends State<AdminItemListScreen> {
  final ClueService _clueService = ClueService();
  late Map<String, Item> _items;

  @override
  void initState() {
    super.initState();
    _items = Map.from(widget.hunt.items);
  }

  // ============================================================
  // NEU: Logik zum Speichern der Änderungen
  // ============================================================
  Future<void> _saveChanges() async {
    final allHunts = await _clueService.loadHunts();
    final index = allHunts.indexWhere((h) => h.name == widget.hunt.name);
    if (index != -1) {
      allHunts[index].items = _items;
      await _clueService.saveHunts(allHunts);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Änderungen gespeichert.'), duration: Duration(seconds: 1)),
      );
    }
  }

  // ============================================================
  // NEU: Logik zum Öffnen des Editors (für Neu & Bearbeiten)
  // ============================================================
  Future<void> _openItemEditor({Item? existingItem}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminItemEditorScreen(
          existingItem: existingItem,
          existingItemIds: _items.keys.toList(),
          onSave: (newItem) {
            setState(() {
              // Wenn ein Item bearbeitet wird und seine ID sich geändert hat,
              // müssen wir das alte Item zuerst entfernen.
              if (existingItem != null && existingItem.id != newItem.id) {
                _items.remove(existingItem.id);
              }
              _items[newItem.id] = newItem;
            });
            _saveChanges();
          },
        ),
      ),
    );
  }
  
  // ============================================================
  // NEU: Logik zum Löschen eines Items
  // ============================================================
  Future<void> _deleteItem(Item item) async {
     final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Löschen bestätigen'),
        content: Text('Item "${item.name}" wirklich löschen? Es wird auch aus allen Hinweisen entfernt, die es als Belohnung oder Bedingung nutzen.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Abbrechen')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('LÖSCHEN')),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        _items.remove(item.id);
      });
      // TODO: Später hier die Logik ergänzen, um die Item-ID aus allen Clues zu entfernen.
      await _saveChanges();
    }
  }

  @override
  Widget build(BuildContext context) {
    final sortedItems = _items.values.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    return Scaffold(
      appBar: AppBar(
        title: Text('Items für: ${widget.hunt.name}'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Neues Item'),
        onPressed: () => _openItemEditor(), // Ruft jetzt den Editor auf
      ),
      body: _items.isEmpty
          ? const Center(
              child: Text(
                'Noch keine Items erstellt.\nTippe auf das "+", um dein erstes Item anzulegen.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: sortedItems.length,
              itemBuilder: (context, index) {
                final item = sortedItems[index];
                return ListTile(
                  leading: const Icon(Icons.inventory_2_outlined, size: 40),
                  title: Text(item.name),
                  subtitle: Text('ID: ${item.id}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_note),
                        tooltip: 'Bearbeiten',
                        onPressed: () => _openItemEditor(existingItem: item), // Ruft Editor auf
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                        tooltip: 'Löschen',
                        onPressed: () => _deleteItem(item), // Ruft Löschen auf
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
```

---
## lib/features/admin/admin_login_screen.dart

```
// lib/features/admin/admin_login_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:local_auth/local_auth.dart';

import '../../core/services/auth_service.dart';
import '../../core/services/clue_service.dart';
import 'admin_hunt_list_screen.dart';

class AdminLoginScreen extends StatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  State<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends State<AdminLoginScreen> {
  final TextEditingController _passwordController = TextEditingController();
  final ClueService _clueService = ClueService();
  final AuthService _authService = AuthService();
  final LocalAuthentication _localAuth = LocalAuthentication();

  String? _passwordErrorText;
  bool _isBiometricsAvailable = false;

  @override
  void initState() {
    super.initState();
    _checkSessionAndBiometrics();
  }

  Future<void> _checkSessionAndBiometrics() async {
    if (_authService.isSessionValid()) {
      _navigateToAdminArea();
      return;
    }

    try {
      final bool canCheckBiometrics = await _localAuth.canCheckBiometrics;
      if (mounted) {
        setState(() {
          _isBiometricsAvailable = canCheckBiometrics;
        });
      }
    } catch (e) {
      debugPrint("Fehler bei Biometrie-Prüfung: $e");
    }
  }

  void _navigateToAdminArea() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const AdminHuntListScreen()),
    );
  }

  /// KORRIGIERT: Authentifiziert den Benutzer und gibt besseres Feedback.
  Future<void> _authenticateWithBiometrics() async {
    bool didAuthenticate = false;
    try {
      didAuthenticate = await _localAuth.authenticate(
        localizedReason:
            'Bitte authentifiziere dich, um den Admin-Bereich zu betreten',
        options: const AuthenticationOptions(
          stickyAuth: true, // Wichtig für Android
          biometricOnly: true,
        ),
      );

      if (didAuthenticate && mounted) {
        _authService.login();
        _navigateToAdminArea();
      } else if (mounted && !didAuthenticate) {
        // Zeigt eine Meldung an, wenn der Benutzer den Vorgang abbricht.
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Authentifizierung abgebrochen.'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    } on PlatformException catch (e) {
      debugPrint("Biometrie-Fehler: $e");
      if (mounted) {
        // Zeigt eine spezifische Fehlermeldung an.
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fehler bei der Authentifizierung: ${e.message}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _checkPassword() async {
    final enteredPassword = _passwordController.text.trim();
    final storedPassword = await _clueService.loadAdminPassword();

    final today = DateTime.now();
    final formattedDate = DateFormat('ddMMyyyy').format(today);
    final backupPassword = 'admin$formattedDate';

    if (enteredPassword == storedPassword || enteredPassword == backupPassword) {
      _authService.login();
      _navigateToAdminArea();
    } else {
      setState(() {
        _passwordErrorText = 'Falsches Passwort';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Login')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Spacer(),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: 'Passwort eingeben',
                errorText: _passwordErrorText,
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) {
                if (_passwordErrorText != null) {
                  setState(() {
                    _passwordErrorText = null;
                  });
                }
              },
              onSubmitted: (_) => _checkPassword(),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _checkPassword,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('Einloggen'),
            ),
            const SizedBox(height: 24),
            if (_isBiometricsAvailable) ...[
              const Row(
                children: [
                  Expanded(child: Divider()),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.0),
                    child: Text('ODER'),
                  ),
                  Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: _authenticateWithBiometrics,
                icon: const Icon(Icons.fingerprint),
                label: const Text('Mit Fingerabdruck einloggen'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  foregroundColor: Colors.white70,
                  side: const BorderSide(color: Colors.white38),
                ),
              ),
            ],
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
```

---
## lib/features/admin/admin_mission_control_screen.dart

```
// lib/features/admin/admin_mission_control_screen.dart

import 'package:flutter/material.dart';
import 'dart:math';

import '../../core/services/clue_service.dart';
import '../../data/models/clue.dart';
import '../../data/models/hunt.dart';
import '../../data/models/item.dart';
import 'admin_editor_screen.dart';
import 'admin_geofence_list_screen.dart';
import 'admin_item_list_screen.dart';

// Layout-Konstanten
const double _kNodeWidth = 148.0;
const double _kNodeHeight = 66.0;
const double _kHorizontalSpacing = 36.0;
const double _kVerticalSpacing = 68.0;
const double _kSectionSpacing = 120.0; // Abstand zwischen Haupt- und Nebensektionen
const EdgeInsets _kBoundary = EdgeInsets.all(2000.0); // Sicherer, endlicher Rand

class AdminMissionControlScreen extends StatefulWidget {
  final Hunt hunt;
  const AdminMissionControlScreen({super.key, required this.hunt});

  @override
  State<AdminMissionControlScreen> createState() => _AdminMissionControlScreenState();
}

class _AdminMissionControlScreenState extends State<AdminMissionControlScreen> {
  late Hunt _currentHunt;
  final ClueService _clueService = ClueService();
  final TransformationController _transformationController = TransformationController();

  Map<String, Offset> _nodePositions = {};
  _GraphAnalysis _analysis = const _GraphAnalysis();

  @override
  void initState() {
    super.initState();
    _currentHunt = widget.hunt;
    _calculateLayout();
  }

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _calculateLayout() {
    final calculator = _HierarchicalLayoutCalculator(hunt: _currentHunt);
    final result = calculator.calculate();
    
    setState(() {
      _nodePositions = result.positions;
      _analysis = result.analysis;
    });
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final view = context.size;
        if (view != null) {
          _fitToContent(view);
        }
      }
    });
  }

  Future<void> _refreshHunt() async {
    try {
      final allHunts = await _clueService.loadHunts();
      if (!mounted) return;
      
      final updatedHunt = allHunts.firstWhere(
        (h) => h.name == widget.hunt.name,
        orElse: () => _currentHunt,
      );
      
      setState(() {
        _currentHunt = updatedHunt;
        _calculateLayout();
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Fehler beim Laden: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _openEditor(String code) async {
    final result = await Navigator.push<Map<String, Clue>>(
      context,
      MaterialPageRoute(
        builder: (_) => AdminEditorScreen(
          hunt: _currentHunt,
          codeToEdit: code,
          existingClue: _currentHunt.clues[code],
          existingCodes: _currentHunt.clues.keys.toList(),
        ),
      ),
    );

    if (result != null && mounted) {
      final allHunts = await _clueService.loadHunts();
      final index = allHunts.indexWhere((h) => h.name == _currentHunt.name);
      if (index != -1) {
        final updatedClues = Map<String, Clue>.from(allHunts[index].clues);
        if (result.keys.first != code) {
          updatedClues.remove(code);
        }
        updatedClues.addAll(result);
        allHunts[index].clues = updatedClues;
        await _clueService.saveHunts(allHunts);
        await _refreshHunt();
      }
    }
  }

  Rect _getContentBounds(Map<String, Offset> positions) {
    if (positions.isEmpty) return Rect.fromLTWH(0, 0, 900, 600);
    
    double minX = double.infinity, minY = double.infinity;
    double maxX = -double.infinity, maxY = -double.infinity;
    
    positions.forEach((_, offset) {
      minX = min(minX, offset.dx);
      minY = min(minY, offset.dy);
      maxX = max(maxX, offset.dx + _kNodeWidth);
      maxY = max(maxY, offset.dy + _kNodeHeight);
    });
    
    return Rect.fromLTRB(minX, minY, maxX, maxY);
  }

  void _fitToContent(Size viewport) {
    if (_nodePositions.isEmpty || viewport.isEmpty) return;
    
    final contentBounds = _getContentBounds(_nodePositions).inflate(100.0);
    
    final scaleX = viewport.width / contentBounds.width;
    final scaleY = viewport.height / contentBounds.height;
    final scale = min(scaleX, scaleY) * 0.9;
    
    final scaledContentWidth = contentBounds.width * scale;
    final scaledContentHeight = contentBounds.height * scale;

    final translateX = (viewport.width - scaledContentWidth) / 2 - contentBounds.left * scale;
    final translateY = (viewport.height - scaledContentHeight) / 2 - contentBounds.top * scale;
    
    _transformationController.value = Matrix4.identity()
      ..translate(translateX, translateY)
      ..scale(scale);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Missionflow'),
        actions: [
          IconButton(
            icon: const Icon(Icons.fit_screen),
            tooltip: 'Auf Inhalt einpassen',
            onPressed: () {
              final view = context.size;
              if (view != null) {
                _fitToContent(view);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Aktualisieren',
            onPressed: _refreshHunt,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // VERSCHOBEN: Statistiken jetzt oben
            _buildStatsSection(),
            const SizedBox(height: 24),

            _buildSectionHeader(context, Icons.alt_route, 'Mission Flow'),
            _buildFlowChart(),
            
            const SizedBox(height: 24),
            
            if (_analysis.unreachable.isNotEmpty ||
                _analysis.sinks.isNotEmpty ||
                _analysis.sources.isNotEmpty ||
                _analysis.cycles.isNotEmpty) ...[
              _buildAnalysisSection(),
              const SizedBox(height: 24),
            ],
            
            if (_currentHunt.geofenceTriggers.isNotEmpty) ...[
              _buildGeofenceSection(context),
              const SizedBox(height: 24),
            ],
            
            if (_currentHunt.items.isNotEmpty) ...[
              _buildItemsSection(context),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).primaryColor, size: 28),
          const SizedBox(width: 12),
          Text(
            title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlowChart() {
    final contentBounds = _getContentBounds(_nodePositions);
    final canvasSize = Size(contentBounds.width, contentBounds.height);

    return Container(
      height: 600,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade700),
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: InteractiveViewer(
        transformationController: _transformationController,
        minScale: 0.1,
        maxScale: 3.0,
        boundaryMargin: _kBoundary,
        child: Stack(
          children: [
            Positioned(
              left: contentBounds.left,
              top: contentBounds.top,
              child: SizedBox(
                width: canvasSize.width,
                height: canvasSize.height,
                child: Stack(
                  children: [
                    CustomPaint(
                      size: canvasSize,
                      painter: _ConnectionPainter(
                        hunt: _currentHunt,
                        nodePositions: _nodePositions,
                        offset: Offset(-contentBounds.left, -contentBounds.top),
                      ),
                    ),
                    ..._nodePositions.entries.map((entry) {
                      final clue = _currentHunt.clues[entry.key];
                      if (clue == null) return const SizedBox.shrink();
                      return Positioned(
                        left: entry.value.dx - contentBounds.left,
                        top: entry.value.dy - contentBounds.top,
                        child: _FlowNode(
                          clue: clue,
                          onTap: () => _openEditor(clue.code),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildStatItem('Gesamt', _analysis.allNodes.length, Colors.blue.shade300),
            _buildStatItem('Start', _analysis.startNodes.length, Colors.green.shade300),
            _buildStatItem('Finale', _analysis.finalNodes.length, Colors.amber.shade300),
            _buildStatItem('Zyklen', _analysis.cycles.length, Colors.purple.shade300),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, int value, Color color) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildAnalysisSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, Icons.analytics_outlined, 'Flow-Analyse'),
        if (_analysis.unreachable.isNotEmpty) ...[
          _buildAnalysisCard('Unerreichbare Stationen', _analysis.unreachable, Icons.block, Colors.red.shade400),
          const SizedBox(height: 8),
        ],
        if (_analysis.sinks.isNotEmpty) ...[
          _buildAnalysisCard('Sackgassen (ohne Ausgang)', _analysis.sinks, Icons.stop_circle_outlined, Colors.orange.shade400),
          const SizedBox(height: 8),
        ],
        if (_analysis.sources.isNotEmpty) ...[
          _buildAnalysisCard('Zusätzliche Startpunkte', _analysis.sources, Icons.play_circle_outline, Colors.lightGreen.shade400),
          const SizedBox(height: 8),
        ],
        if (_analysis.cycles.isNotEmpty) _buildCyclesCard(),
      ],
    );
  }

  Widget _buildAnalysisCard(String title, List<String> codes, IconData icon, Color color) {
    return Card(
      child: ExpansionTile(
        leading: Icon(icon, color: color),
        title: Text('$title (${codes.length})'),
        children: codes.map((code) {
          final clue = _currentHunt.clues[code];
          return ListTile(
            title: Text(clue?.name ?? code),
            subtitle: Text(code),
            trailing: const Icon(Icons.edit_note_outlined),
            onTap: () => _openEditor(code),
            dense: true,
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCyclesCard() {
    return Card(
      child: ExpansionTile(
        leading: Icon(Icons.loop, color: Colors.purple.shade400),
        title: Text('Zyklen erkannt (${_analysis.cycles.length})'),
        children: _analysis.cycles.map((cycle) {
          return ListTile(
            title: Text(cycle.join(' → '), style: const TextStyle(fontFamily: 'monospace')),
            dense: true,
          );
        }).toList(),
      ),
    );
  }

  Widget _buildGeofenceSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, Icons.location_on_outlined, 'Geofence Trigger'),
        Card(
          child: ExpansionTile(
            leading: const Icon(Icons.location_searching_rounded),
            title: Text('Trigger (${_currentHunt.geofenceTriggers.length})'),
            children: [
              ..._currentHunt.geofenceTriggers.map((trigger) => ListTile(title: Text('ID: ${trigger.id}'), subtitle: Text(trigger.message), dense: true)),
              TextButton.icon(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AdminGeofenceListScreen(hunt: _currentHunt))).then((_) => _refreshHunt()),
                icon: const Icon(Icons.edit),
                label: const Text('Bearbeiten'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildItemsSection(BuildContext context) {
    final allItems = _currentHunt.items.values.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(context, Icons.inventory_2_outlined, 'Items'),
        Card(
          child: ExpansionTile(
            leading: const Icon(Icons.inventory_2),
            title: Text('Alle Items (${allItems.length})'),
            children: [
              ...allItems.map((item) => ListTile(title: Text(item.name), subtitle: Text('ID: ${item.id}'), trailing: _getItemIcon(item), dense: true)),
              TextButton.icon(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AdminItemListScreen(hunt: _currentHunt))).then((_) => _refreshHunt()),
                icon: const Icon(Icons.edit),
                label: const Text('Bearbeiten'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _getItemIcon(Item item) {
    switch (item.itemCategory) {
      case ItemCategory.REGULAR: return Icon(Icons.inventory, color: Colors.blue.shade300);
      case ItemCategory.INFO: return Icon(Icons.info_outline, color: Colors.green.shade300);
      case ItemCategory.INTERACTIVE: return Icon(Icons.construction, color: Colors.orange.shade300);
      default: return const Icon(Icons.help_outline, color: Colors.grey);
    }
  }
}

// =======================================================================
// GRAPH ANALYSIS & LAYOUT
// =======================================================================

class _GraphAnalysis {
  final Set<String> allNodes;
  final List<String> startNodes;
  final List<String> finalNodes;
  final List<String> connected;
  final List<String> isolated;
  final List<String> sources;
  final List<String> sinks;
  final List<String> unreachable;
  final List<List<String>> cycles;

  const _GraphAnalysis({
    this.allNodes = const {},
    this.startNodes = const [],
    this.finalNodes = const [],
    this.connected = const [],
    this.isolated = const [],
    this.sources = const [],
    this.sinks = const [],
    this.unreachable = const [],
    this.cycles = const [],
  });
}

class _LayoutResult {
  final Map<String, Offset> positions;
  final _GraphAnalysis analysis;
  const _LayoutResult({required this.positions, required this.analysis});
}

class _HierarchicalLayoutCalculator {
  final Hunt hunt;
  late final Map<String, Clue> _clues;
  late final Map<String, String> _normalizedNames;

  _HierarchicalLayoutCalculator({required this.hunt}) {
    _clues = hunt.clues;
    _normalizedNames = { for (var key in _clues.keys) key.toLowerCase(): key };
  }

  _LayoutResult calculate() {
    if (_clues.isEmpty) return const _LayoutResult(positions: {}, analysis: _GraphAnalysis());
    
    final graph = _buildGraph();
    final analysis = _analyzeGraph(graph);
    final positions = _calculatePositions(graph, analysis);

    return _LayoutResult(positions: positions, analysis: analysis);
  }

  Map<String, List<String>> _buildGraph() {
    final outgoing = <String, List<String>>{};
    for (final entry in _clues.entries) {
      final fromKey = entry.key;
      final clue = entry.value;
      final rawTargets = clue.isDecisionRiddle ? clue.decisionNextClueCodes ?? [] : (clue.nextClueCode != null ? [clue.nextClueCode!] : []);
      outgoing[fromKey] = rawTargets.map((t) => _normalizedNames[t.toLowerCase()]).whereType<String>().toList();
    }
    return outgoing;
  }

  _GraphAnalysis _analyzeGraph(Map<String, List<String>> graph) {
    final allNodes = _clues.keys.toSet();
    final inDegree = <String, int>{for (final node in allNodes) node: 0};
    final outDegree = <String, int>{};

    for (final entry in graph.entries) {
      outDegree[entry.key] = entry.value.length;
      for (final target in entry.value) {
        inDegree[target] = (inDegree[target] ?? 0) + 1;
      }
    }

    final startNodes = allNodes.where((n) => n.toLowerCase().contains('start')).toList();
    final finalNodes = allNodes.where((n) => _clues[n]?.isFinalClue ?? false).toList();
    
    final isolated = allNodes.where((n) => (inDegree[n] ?? 0) == 0 && (outDegree[n] ?? 0) == 0).toList();
    final sources = allNodes.where((n) => (inDegree[n] ?? 0) == 0 && (outDegree[n] ?? 0) > 0 && !startNodes.contains(n)).toList();
    final sinks = allNodes.where((n) => (outDegree[n] ?? 0) == 0 && (inDegree[n] ?? 0) > 0 && !finalNodes.contains(n)).toList();
    
    final reachable = <String>{};
    final primaryStartNode = startNodes.isNotEmpty ? startNodes.first : (sources.isNotEmpty ? sources.first : null);
    if (primaryStartNode != null) {
      _dfsReachable(primaryStartNode, graph, reachable);
    }

    final connected = reachable.toList();
    final unreachable = allNodes.difference(reachable).difference(isolated.toSet()).toList();
    final cycles = _findCycles(graph);

    return _GraphAnalysis(
      allNodes: allNodes,
      startNodes: startNodes,
      finalNodes: finalNodes,
      connected: connected,
      isolated: isolated,
      sources: sources,
      sinks: sinks,
      unreachable: unreachable,
      cycles: cycles,
    );
  }

  void _dfsReachable(String node, Map<String, List<String>> graph, Set<String> visited) {
    if (!visited.add(node)) return;
    for (final neighbor in graph[node] ?? []) {
      _dfsReachable(neighbor, graph, visited);
    }
  }

  List<List<String>> _findCycles(Map<String, List<String>> graph) {
    final cycles = <List<String>>[];
    final visiting = <String>{};
    final visited = <String>{};

    void dfs(String node, List<String> path) {
      visiting.add(node);
      path.add(node);
      for (final neighbor in graph[node] ?? []) {
        if (visiting.contains(neighbor)) {
          final cycleStart = path.indexOf(neighbor);
          cycles.add([...path.sublist(cycleStart), neighbor]);
        } else if (!visited.contains(neighbor)) {
          dfs(neighbor, path);
        }
      }
      path.removeLast();
      visiting.remove(node);
      visited.add(node);
    }

    for (final node in graph.keys) {
      if (!visited.contains(node)) dfs(node, []);
    }
    return cycles;
  }

  Map<String, Offset> _calculatePositions(Map<String, List<String>> graph, _GraphAnalysis analysis) {
    final positions = <String, Offset>{};
    final visited = <String>{};
    double currentY = 0;
    double currentX = 0;

    final roots = [...analysis.startNodes, ...analysis.sources];
    for (var root in roots) {
      if (!visited.contains(root)) {
        final componentVisited = <String>{};
        final width = _recursiveLayout(root, 0, 0, positions, componentVisited, graph);
        _addPositions(positions, componentVisited, currentX, currentY);
        visited.addAll(componentVisited);
        currentY += _getMaxYForComponent(componentVisited, positions) + _kSectionSpacing;
      }
    }

    final remaining = analysis.allNodes.difference(visited);
    if (remaining.isNotEmpty) {
       final isolatedLayout = _layoutGrid(remaining.toList(), currentX, currentY);
       positions.addAll(isolatedLayout);
    }

    return positions;
  }

  double _recursiveLayout(String node, double x, double y, Map<String, Offset> positions, Set<String> visited, Map<String, List<String>> graph) {
    if (visited.contains(node)) return 0;
    visited.add(node);

    final children = (graph[node] ?? []).where((child) => !visited.contains(child)).toList();
    double childrenWidth = 0;

    if (children.isEmpty) {
      positions[node] = Offset(x, y);
      return _kNodeWidth;
    }

    for (final child in children) {
      final childWidth = _recursiveLayout(child, x + childrenWidth, y + _kNodeHeight + _kVerticalSpacing, positions, visited, graph);
      childrenWidth += childWidth + _kHorizontalSpacing;
    }
    childrenWidth = max(0, childrenWidth - _kHorizontalSpacing);

    final selfX = x + childrenWidth / 2 - _kNodeWidth / 2;
    positions[node] = Offset(selfX, y);

    return max(_kNodeWidth, childrenWidth);
  }

  Map<String, Offset> _layoutGrid(List<String> nodes, double startX, double startY) {
    final positions = <String, Offset>{};
    const nodesPerRow = 5;
    final sortedNodes = List<String>.from(nodes)..sort();
    for (int i = 0; i < sortedNodes.length; i++) {
      final row = i ~/ nodesPerRow;
      final col = i % nodesPerRow;
      positions[sortedNodes[i]] = Offset(startX + col * (_kNodeWidth + _kHorizontalSpacing), startY + row * (_kNodeHeight + _kVerticalSpacing));
    }
    return positions;
  }

  void _addPositions(Map<String, Offset> target, Set<String> component, double offsetX, double offsetY) {
    for (var key in component) {
      if (target.containsKey(key)) {
        target[key] = target[key]!.translate(offsetX, offsetY);
      }
    }
  }

  double _getMaxYForComponent(Set<String> component, Map<String, Offset> positions) {
    if (component.isEmpty) return 0;
    return component.map((c) => positions[c]?.dy ?? 0).reduce(max);
  }
}

// Node Widget
class _FlowNode extends StatelessWidget {
  final Clue clue;
  final VoidCallback onTap;
  const _FlowNode({required this.clue, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: _kNodeWidth,
      height: _kNodeHeight,
      child: InkWell(
        onTap: onTap,
        child: Card(
          color: _color(),
          elevation: 3,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(
                (clue.name != null && clue.name!.isNotEmpty) ? clue.name! : clue.code,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _color() {
    if (clue.code.toLowerCase().contains('start')) return Colors.green.shade800;
    if (clue.isFinalClue) return Colors.amber.shade800;
    if (clue.isDecisionRiddle) return Colors.teal.shade800;
    return Colors.grey.shade800;
  }
}

// Connection Painter
class _ConnectionPainter extends CustomPainter {
  final Hunt hunt;
  final Map<String, Offset> nodePositions;
  final Map<String, String> _normalizedNames;
  final Offset offset;

  _ConnectionPainter({required this.hunt, required this.nodePositions, this.offset = Offset.zero})
      : _normalizedNames = { for (var key in hunt.clues.keys) key.toLowerCase(): key };

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.grey.shade600..strokeWidth = 1.5..style = PaintingStyle.stroke;
    final arrowPaint = Paint()..color = Colors.grey.shade600..style = PaintingStyle.fill;

    for (final entry in hunt.clues.entries) {
      final clue = entry.value;
      final startPosAbs = nodePositions[clue.code];
      if (startPosAbs == null) continue;
      final startPos = startPosAbs + offset;

      final rawTargets = clue.isDecisionRiddle ? clue.decisionNextClueCodes ?? [] : (clue.nextClueCode != null ? [clue.nextClueCode!] : []);
      final targets = rawTargets.map((t) => _normalizedNames[t.toLowerCase()]).whereType<String>().toList();

      for (final target in targets) {
        final endPosAbs = nodePositions[target];
        if (endPosAbs == null) continue;
        final endPos = endPosAbs + offset;

        final p1 = Offset(startPos.dx + _kNodeWidth / 2, startPos.dy + _kNodeHeight);
        final p2 = Offset(endPos.dx + _kNodeWidth / 2, endPos.dy);
        
        canvas.drawLine(p1, p2, paint);

        final dX = p2.dx - p1.dx, dY = p2.dy - p1.dy;
        final angle = atan2(dY, dX);
        const arrowSize = 8.0;
        
        final path = Path()
          ..moveTo(p2.dx - arrowSize * cos(angle - pi / 6), p2.dy - arrowSize * sin(angle - pi / 6))
          ..lineTo(p2.dx, p2.dy)
          ..lineTo(p2.dx - arrowSize * cos(angle + pi / 6), p2.dy - arrowSize * sin(angle + pi / 6))
          ..close();
        canvas.drawPath(path, arrowPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
```

---
## lib/features/admin/widgets/ai_image_generator_dialog.dart

```
// lib/features/admin/widgets/ai_image_generator_dialog.dart

import 'dart:io';
import 'package:flutter/material.dart';
import '../../../core/services/clue_service.dart';

/// Ein Dialogfenster zur Erzeugung von Bildern mittels einer KI.
///
/// Dieses StatefulWidget kapselt die gesamte Logik:
/// - Eingabe eines Prompts (Textbeschreibung).
/// - Auswahl eines vordefinierten Stils.
/// - Anzeige eines Ladezustands während der API-Anfrage.
/// - Darstellung des generierten Bildes oder einer Fehlermeldung.
/// - Rückgabe des Dateipfads des erfolgreich gespeicherten Bildes.
class AiImageGeneratorDialog extends StatefulWidget {
  final ClueService clueService;
  const AiImageGeneratorDialog({super.key, required this.clueService});

  @override
  State<AiImageGeneratorDialog> createState() => _AiImageGeneratorDialogState();
}

class _AiImageGeneratorDialogState extends State<AiImageGeneratorDialog> {
  final _promptController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  File? _generatedImageFile;
  String _selectedStyle = 'Foto'; // Standard-Stil

  /// Startet den Prozess der Bildgenerierung.
  Future<void> _generateImage() async {
    if (_promptController.text.trim().isEmpty) {
      setState(() => _errorMessage = 'Bitte beschreibe das gewünschte Bild.');
      return;
    }
    // UI in den Ladezustand versetzen
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _generatedImageFile = null;
    });

    // Kombiniert den User-Prompt mit dem ausgewählten Stil
    final fullPrompt = '${_promptController.text.trim()}, im Stil: $_selectedStyle';

    try {
      final file = await widget.clueService.generateAndSaveImage(fullPrompt);
      if (mounted) {
        setState(() {
          _generatedImageFile = file;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = "Fehler: ${e.toString()}";
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('KI-Bild erstellen'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Zeigt eine Fehlermeldung an, falls vorhanden
            if (_errorMessage != null) ...[
              Text(_errorMessage!, style: const TextStyle(color: Colors.redAccent)),
              const SizedBox(height: 16),
            ],
            // Der Container für das Bild oder die Ladeanzeige
            SizedBox(
              height: 250,
              width: 250,
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _generatedImageFile != null
                      ? Image.file(_generatedImageFile!, fit: BoxFit.contain)
                      : Container(
                          color: Colors.black.withOpacity(0.2),
                          child: const Center(child: Icon(Icons.image_outlined, size: 80, color: Colors.white24)),
                        ),
            ),
            const SizedBox(height: 16),
            // Eingabefeld für die Bildbeschreibung
            TextField(
              controller: _promptController,
              decoration: const InputDecoration(
                labelText: 'Bildbeschreibung (Prompt)',
                hintText: 'z.B. Eine alte Schatzkarte auf einem Holztisch',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            // Auswahl der Stilvorlagen
            Wrap(
              spacing: 8.0,
              children: ['Foto', 'Zeichnung', 'Fantasy'].map((style) {
                return ChoiceChip(
                  label: Text(style),
                  selected: _selectedStyle == style,
                  onSelected: (selected) {
                    if (selected) setState(() => _selectedStyle = style);
                  },
                );
              }).toList(),
            )
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Abbrechen')),
        ElevatedButton(
          // Der Button ändert seine Funktion: erst generieren, dann verwenden
          onPressed: _isLoading 
              ? null 
              : (_generatedImageFile != null 
                  ? () => Navigator.pop(context, _generatedImageFile!.path) 
                  : _generateImage),
          child: Text(_generatedImageFile != null ? 'Bild verwenden' : 'Generieren'),
        ),
      ],
    );
  }
}
```

---
## lib/features/admin/widgets/clue_basic_info_section.dart

```
// lib/features/admin/widgets/clue_basic_info_section.dart

import 'package:flutter/material.dart';
import '../../../data/models/item.dart';

class ClueBasicInfoSection extends StatelessWidget {
  final TextEditingController codeController;
  final String? codeToEdit;
  final List<String> existingCodes;
  final String? selectedRequiredItemId;
  final List<Item> availableItems; // GEÄNDERT: Nimmt jetzt direkt die Item-Liste
  final Function(String?) onRequiredItemChanged;

  const ClueBasicInfoSection({
    super.key,
    required this.codeController,
    this.codeToEdit,
    required this.existingCodes,
    this.selectedRequiredItemId,
    required this.availableItems, // GEÄNDERT
    required this.onRequiredItemChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Basisinformation',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: codeController,
          decoration: const InputDecoration(labelText: 'Eindeutiger Code der Station'),
          validator: (value) {
            final code = value?.trim() ?? '';
            if (code.isEmpty) return 'Der Code ist ein Pflichtfeld.';
            if (codeToEdit == null && existingCodes.contains(code)) {
              return 'Dieser Code existiert bereits.';
            }
            if (codeToEdit != null && code != codeToEdit && existingCodes.contains(code)) {
              return 'Dieser Code existiert bereits.';
            }
            return null;
          },
        ),
        const SizedBox(height: 8),
        _buildItemDropdown(
          label: 'Benötigtes Item (optional)',
          hint: 'Spieler muss dieses Item besitzen, um den Inhalt zu sehen',
          currentValue: selectedRequiredItemId,
          onChanged: onRequiredItemChanged,
        ),
      ],
    );
  }

  Widget _buildItemDropdown({
    required String label,
    required String hint,
    required String? currentValue,
    required ValueChanged<String?> onChanged,
  }) {
    // GEÄNDERT: Verwendet die übergebene Liste
    final items = List<Item>.from(availableItems)
      ..sort((a, b) => a.name.compareTo(b.name));

    final dropdownItems = [
      const DropdownMenuItem<String>(
        value: null,
        child: Text('Kein Item', style: TextStyle(fontStyle: FontStyle.italic)),
      ),
      ...items.map((item) {
        return DropdownMenuItem<String>(
          value: item.id,
          child: Text(item.name),
        );
      }),
    ];

    // Stellt sicher, dass der aktuell ausgewählte Wert auch in der Liste existiert.
    final finalValue = items.any((item) => item.id == currentValue) ? currentValue : null;

    return DropdownButtonFormField<String>(
      value: finalValue,
      items: dropdownItems,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
      ),
    );
  }
}
```

---
## lib/features/admin/widgets/clue_content_section.dart

```
// lib/features/admin/widgets/clue_content_section.dart

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../data/models/clue.dart';

class ClueContentSection extends StatelessWidget {
  final String type;
  final Function(String?) onTypeChanged;
  final TextEditingController contentController;
  final TextEditingController descriptionController;
  final ImageEffect imageEffect;
  final Function(ImageEffect?) onImageEffectChanged;
  final TextEffect textEffect;
  final Function(TextEffect?) onTextEffectChanged;
  final bool isRecording;
  final Function(ImageSource) onPickMedia;
  final VoidCallback onToggleRecording;

  const ClueContentSection({
    super.key,
    required this.type,
    required this.onTypeChanged,
    required this.contentController,
    required this.descriptionController,
    required this.imageEffect,
    required this.onImageEffectChanged,
    required this.textEffect,
    required this.onTextEffectChanged,
    required this.isRecording,
    required this.onPickMedia,
    required this.onToggleRecording,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Stationsinhalt',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: type,
          items: const [
            DropdownMenuItem(value: 'text', child: Text('Text')),
            DropdownMenuItem(value: 'image', child: Text('Bild')),
            DropdownMenuItem(value: 'audio', child: Text('Audio')),
            DropdownMenuItem(value: 'video', child: Text('Video')),
          ],
          onChanged: onTypeChanged,
          decoration: const InputDecoration(labelText: 'Typ des Inhalts'),
        ),
        const SizedBox(height: 8),
        _buildMediaContentField(),
      ],
    );
  }

  Widget _buildMediaContentField() {
    return Column(
      children: [
        if (type == 'text')
          ...[
            TextFormField(
              controller: contentController,
              decoration: const InputDecoration(labelText: 'Inhalt (Text)'),
              maxLines: 3,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Inhalt erforderlich' : null,
            ),
            const SizedBox(height: 8),
            _buildTextEffectField(),
            TextFormField(controller: descriptionController, decoration: const InputDecoration(labelText: 'Beschreibung (optional)')),
          ]
        else
          ...[
            TextFormField(
              controller: contentController,
              readOnly: true,
              decoration: InputDecoration(labelText: 'Dateipfad ($type)'),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Datei erforderlich' : null,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8.0,
              runSpacing: 4.0,
              alignment: WrapAlignment.center,
              children: [
                if (type == 'image' || type == 'video') ...[
                  ElevatedButton.icon(icon: const Icon(Icons.photo_library), label: const Text('Galerie'), onPressed: () => onPickMedia(ImageSource.gallery)),
                  ElevatedButton.icon(icon: const Icon(Icons.camera_alt), label: const Text('Kamera'), onPressed: () => onPickMedia(ImageSource.camera)),
                ],
                if (type == 'audio')
                  ElevatedButton.icon(
                    icon: Icon(isRecording ? Icons.stop : Icons.mic),
                    label: Text(isRecording ? 'Stopp' : 'Aufnehmen'),
                    onPressed: onToggleRecording,
                    style: ElevatedButton.styleFrom(backgroundColor: isRecording ? Colors.red : null),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (type == 'image')
              _buildImageEffectField(),
            TextFormField(controller: descriptionController, decoration: const InputDecoration(labelText: 'Beschreibung (optional)')),
          ]
      ],
    );
  }

  Widget _buildImageEffectField() {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
      child: DropdownButtonFormField<ImageEffect>(
        value: imageEffect,
        items: const [
          DropdownMenuItem(value: ImageEffect.NONE, child: Text('Kein Effekt')),
          DropdownMenuItem(value: ImageEffect.PUZZLE, child: Text('Puzzle (9 Teile)')),
          DropdownMenuItem(value: ImageEffect.INVERT_COLORS, child: Text('Farben invertieren')),
          DropdownMenuItem(value: ImageEffect.BLACK_AND_WHITE, child: Text('Schwarz-Weiß')),
        ],
        onChanged: onImageEffectChanged,
        decoration: const InputDecoration(labelText: 'Optionaler Bild-Effekt'),
      ),
    );
  }

  Widget _buildTextEffectField() {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
      child: DropdownButtonFormField<TextEffect>(
        value: textEffect,
        items: const [
          DropdownMenuItem(value: TextEffect.NONE, child: Text('Kein Effekt')),
          DropdownMenuItem(value: TextEffect.MORSE_CODE, child: Text('Morsecode')),
          DropdownMenuItem(value: TextEffect.REVERSE, child: Text('Text rückwärts')),
          DropdownMenuItem(value: TextEffect.NO_VOWELS, child: Text('Ohne Vokale')),
          DropdownMenuItem(value: TextEffect.MIRROR_WORDS, child: Text('Wörter spiegeln')),
        ],
        onChanged: onTextEffectChanged,
        decoration: const InputDecoration(labelText: 'Optionaler Text-Effekt'),
      ),
    );
  }
}
```

---
## lib/features/admin/widgets/clue_linking_section.dart

```
// lib/features/admin/widgets/clue_linking_section.dart

import 'package:flutter/material.dart';
import '../../../data/models/clue.dart';

class ClueLinkingSection extends StatelessWidget {
  final bool isFinalClue;
  final Function(bool?) onFinalClueChanged;
  final TextEditingController nextClueCodeController;
  final bool autoTriggerNextClue;
  final Function(bool?) onAutoTriggerChanged;
  final RiddleType riddleType; // Benötigt, um bei Entscheidungen auszublenden

  const ClueLinkingSection({
    super.key,
    required this.isFinalClue,
    required this.onFinalClueChanged,
    required this.nextClueCodeController,
    required this.autoTriggerNextClue,
    required this.onAutoTriggerChanged,
    required this.riddleType,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Nächster Schritt',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20),
        ),
        const SizedBox(height: 8),
        CheckboxListTile(
          title: const Text('Dies ist die finale Station der Mission'),
          subtitle: const Text('Beendet die Mission, wenn der Spieler hier ankommt.'),
          value: isFinalClue,
          onChanged: onFinalClueChanged,
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
        // Blendet die folgenden Optionen aus, wenn es die finale Station ist ODER ein Entscheidungsrätsel
        if (!isFinalClue && riddleType != RiddleType.DECISION) ...[
          const SizedBox(height: 16),
          TextFormField(
            controller: nextClueCodeController,
            decoration: const InputDecoration(
              labelText: 'Code für nächste Station (optional)',
              hintText: 'z.B. ADLER3',
            ),
          ),
          CheckboxListTile(
            title: const Text('Nächste Station automatisch starten'),
            subtitle: const Text('Animiert die Eingabe des nächsten Codes.'),
            value: autoTriggerNextClue,
            onChanged: onAutoTriggerChanged,
            controlAffinity: ListTileControlAffinity.leading,
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
        ]
      ],
    );
  }
}
```

---
## lib/features/admin/widgets/clue_riddle_section.dart

```
// lib/features/admin/widgets/clue_riddle_section.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../data/models/clue.dart';
import '../../../data/models/item.dart';

class ClueRiddleSection extends StatelessWidget {
  // Controllers
  final TextEditingController questionController;
  final TextEditingController answerController;
  final TextEditingController patternAnswerController;
  final TextEditingController hint1Controller;
  final TextEditingController hint2Controller;
  final TextEditingController option1Controller;
  final TextEditingController option2Controller;
  final TextEditingController option3Controller;
  final TextEditingController option4Controller;
  final TextEditingController decisionCode1Controller;
  final TextEditingController decisionCode2Controller;
  final TextEditingController decisionCode3Controller;
  final TextEditingController decisionCode4Controller;
  final TextEditingController latitudeController;
  final TextEditingController longitudeController;
  final TextEditingController radiusController;
  final TextEditingController rewardTextController;

  // State Variables
  final RiddleType riddleType;
  final bool isFetchingLocation;
  final String? backgroundImagePath;
  final String? selectedRewardItemId;
  final List<Item> availableItems;

  // Parameter für die Wegbeschreibung
  final List<PathStep> pathSteps;
  final Function(int, String?) onPathDirectionChanged;
  final Function(int, String) onPathDistanceChanged;
  final VoidCallback onAddPathStep;
  final Function(int) onRemovePathStep;


  // Callbacks
  final Function(RiddleType?) onRiddleTypeChanged;
  final VoidCallback onGetCurrentLocation;
  final VoidCallback onPickGpsBackgroundImage;
  final VoidCallback onRemoveGpsBackgroundImage;
  final Function(String?) onRewardItemChanged;

  const ClueRiddleSection({
    super.key,
    required this.questionController,
    required this.answerController,
    required this.patternAnswerController,
    required this.hint1Controller,
    required this.hint2Controller,
    required this.option1Controller,
    required this.option2Controller,
    required this.option3Controller,
    required this.option4Controller,
    required this.decisionCode1Controller,
    required this.decisionCode2Controller,
    required this.decisionCode3Controller,
    required this.decisionCode4Controller,
    required this.latitudeController,
    required this.longitudeController,
    required this.radiusController,
    required this.rewardTextController,
    required this.riddleType,
    required this.isFetchingLocation,
    this.backgroundImagePath,
    this.selectedRewardItemId,
    required this.availableItems,
    required this.onRiddleTypeChanged,
    required this.onGetCurrentLocation,
    required this.onPickGpsBackgroundImage,
    required this.onRemoveGpsBackgroundImage,
    required this.onRewardItemChanged,
    required this.pathSteps,
    required this.onPathDirectionChanged,
    required this.onPathDistanceChanged,
    required this.onAddPathStep,
    required this.onRemovePathStep,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, top: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(context, 'Rätsel-Details'),
          TextFormField(
            controller: questionController,
            decoration: const InputDecoration(labelText: 'Aufgabenstellung / Frage', hintText: 'z.B. Folge der alten Piratenkarte!'),
            validator: (v) => (v == null || v.isEmpty) ? 'Aufgabenstellung erforderlich' : null,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<RiddleType>(
            value: riddleType,
            items: const [
              DropdownMenuItem(value: RiddleType.TEXT, child: Text('Text-Antwort')),
              DropdownMenuItem(value: RiddleType.MULTIPLE_CHOICE, child: Text('Multiple-Choice')),
              DropdownMenuItem(value: RiddleType.DECISION, child: Text('Entscheidung (Verzweigung)')),
              DropdownMenuItem(value: RiddleType.GPS, child: Text('GPS-Ort finden')),
              DropdownMenuItem(value: RiddleType.PATTERN_TRACE, child: Text('Muster verbinden')),
              DropdownMenuItem(value: RiddleType.PATH_DIRECTION, child: Text('Wegbeschreibung (Schatzkarte)')),
            ],
            onChanged: onRiddleTypeChanged,
            decoration: const InputDecoration(labelText: 'Art des Rätsels'),
          ),
          const SizedBox(height: 16),
          if (riddleType == RiddleType.PATH_DIRECTION)
            _buildPathDirectionRiddleFields(context)
          else if (riddleType == RiddleType.GPS)
            _buildGpsRiddleFields(context)
          else if (riddleType == RiddleType.DECISION)
            _buildDecisionRiddleFields(context)
          else if (riddleType == RiddleType.PATTERN_TRACE)
            _buildPatternTraceRiddleFields(context)
          else
            _buildTextRiddleFields(context),
          const Divider(height: 40, thickness: 1),
          _buildSectionHeader(context, 'Belohnung bei Rätsel-Lösung'),
          _buildItemDropdown(
            label: 'Belohnungs-Item (optional)',
            hint: 'Spieler erhält dieses Item nach dem Lösen des Rätsels',
            currentValue: selectedRewardItemId,
            onChanged: onRewardItemChanged,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: rewardTextController,
            decoration: const InputDecoration(
              labelText: 'Belohnungs-Text (optional)',
              hintText: 'z.B. Gut gemacht, Agent!',
            ),
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  Widget _buildPathDirectionRiddleFields(BuildContext context) {
    const directions = ['Nord', 'Nordost', 'Ost', 'Südost', 'Süd', 'Südwest', 'West', 'Nordwest'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Schritte der Wegbeschreibung', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (pathSteps.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Center(child: Text('Füge den ersten Schritt hinzu.')),
          ),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: pathSteps.length,
          itemBuilder: (context, index) {
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 4),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: DropdownButtonFormField<String>(
                        value: pathSteps[index].direction,
                        items: directions.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                        onChanged: (value) => onPathDirectionChanged(index, value),
                        decoration: const InputDecoration(labelText: 'Richtung'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        initialValue: pathSteps[index].distance.toString(),
                        onChanged: (value) => onPathDistanceChanged(index, value),
                        decoration: const InputDecoration(labelText: 'Distanz (m)'),
                        keyboardType: TextInputType.number,
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                      onPressed: () => onRemovePathStep(index),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Center(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Schritt hinzufügen'),
            onPressed: onAddPathStep,
          ),
        ),
      ],
    );
  }

  Widget _buildPatternTraceRiddleFields(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.white12),
          ),
          child: const Text(
            "Punkte-Layout:\n1 - 2 - 3\n4 - 5 - 6\n7 - 8 - 9",
            style: TextStyle(fontFamily: 'monospace', fontSize: 16, height: 1.5),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: patternAnswerController,
          decoration: const InputDecoration(
            labelText: 'Korrekte Muster-Sequenz',
            hintText: 'z.B. 1-3-5-4 (Zahlen 1-9, mit Bindestrich)',
          ),
          validator: (v) {
            if (v == null || v.isEmpty) return 'Muster erforderlich.';
            final pattern = RegExp(r'^[1-9](-[1-9])*$');
            if (!pattern.hasMatch(v)) {
              return 'Ungültiges Format. Nur Zahlen 1-9 mit Bindestrich.';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        _buildSectionHeader(context, 'Gestaffelte Hilfe (Optional)'),
        TextFormField(controller: hint1Controller, decoration: const InputDecoration(labelText: 'Hilfe nach 2 Fehlversuchen')),
        const SizedBox(height: 8),
        TextFormField(controller: hint2Controller, decoration: const InputDecoration(labelText: 'Hilfe nach 4 Fehlversuchen')),
      ],
    );
  }

  Widget _buildGpsRiddleFields(BuildContext context) {
    return Column(
      children: [
        TextFormField(
          controller: latitudeController,
          decoration: const InputDecoration(labelText: 'Breitengrad (Latitude)'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (v) => (v == null || v.isEmpty) ? 'Breitengrad erforderlich' : null,
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: longitudeController,
          decoration: const InputDecoration(labelText: 'Längengrad (Longitude)'),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (v) => (v == null || v.isEmpty) ? 'Längengrad erforderlich' : null,
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: radiusController,
          decoration: const InputDecoration(labelText: 'Radius in Metern', hintText: 'z.B. 20'),
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          validator: (v) => (v == null || v.isEmpty) ? 'Radius erforderlich' : null,
        ),
        const SizedBox(height: 16),
        Center(
          child: isFetchingLocation
              ? const CircularProgressIndicator()
              : ElevatedButton.icon(
                  icon: const Icon(Icons.my_location),
                  label: const Text('Aktuellen Standort eintragen'),
                  onPressed: onGetCurrentLocation,
                ),
        ),
        _buildGpsBackgroundSection(context),
      ],
    );
  }

  Widget _buildGpsBackgroundSection(BuildContext context) {
    final hasImage = backgroundImagePath != null && backgroundImagePath!.isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(top: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          Padding(
            padding: const EdgeInsets.only(top: 8.0, bottom: 12.0),
            child: Text(
              "GPS-Hintergrund (optional)",
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (hasImage)
            Center(
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8.0),
                    child: Image.file(
                      File(backgroundImagePath!),
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                    label: const Text('Bild entfernen', style: TextStyle(color: Colors.redAccent)),
                    onPressed: onRemoveGpsBackgroundImage,
                  ),
                ],
              ),
            )
          else
            Center(
              child: OutlinedButton.icon(
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: const Text('Hintergrundbild wählen'),
                onPressed: onPickGpsBackgroundImage,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDecisionRiddleFields(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        Text('Entscheidungs-Optionen & Ziel-Codes', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Text('Gib bis zu 4 Optionen an. Für jede Option muss ein gültiger Ziel-Code einer anderen Station eingegeben werden.', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 16),
        _buildDecisionOptionRow(1, option1Controller, decisionCode1Controller),
        _buildDecisionOptionRow(2, option2Controller, decisionCode2Controller),
        _buildDecisionOptionRow(3, option3Controller, decisionCode3Controller),
        _buildDecisionOptionRow(4, option4Controller, decisionCode4Controller),
      ],
    );
  }

  Widget _buildDecisionOptionRow(int number, TextEditingController optionController, TextEditingController codeController) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: TextFormField(
              controller: optionController,
              decoration: InputDecoration(labelText: 'Text für Option $number'),
              validator: (v) {
                if (codeController.text.isNotEmpty && (v == null || v.isEmpty)) {
                  return 'Text erforderlich';
                }
                return null;
              },
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 3,
            child: TextFormField(
              controller: codeController,
              decoration: InputDecoration(labelText: 'Ziel-Code für Option $number'),
              validator: (v) {
                if (optionController.text.isNotEmpty && (v == null || v.isEmpty)) {
                  return 'Ziel-Code erforderlich';
                }
                return null;
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextRiddleFields(BuildContext context) {
    return Column(
      children: [
        TextFormField(
          controller: answerController,
          decoration: const InputDecoration(labelText: 'Korrekte Antwort'),
          validator: (v) => (v == null || v.isEmpty) ? 'Antwort erforderlich' : null,
        ),
        const SizedBox(height: 16),
        if (riddleType == RiddleType.MULTIPLE_CHOICE)
          _buildMultipleChoiceFields(context),
        const SizedBox(height: 16),
        _buildSectionHeader(context, 'Gestaffelte Hilfe (Optional)'),
        TextFormField(controller: hint1Controller, decoration: const InputDecoration(labelText: 'Hilfe nach 2 Fehlversuchen')),
        const SizedBox(height: 8),
        TextFormField(controller: hint2Controller, decoration: const InputDecoration(labelText: 'Hilfe nach 4 Fehlversuchen')),
      ],
    );
  }

  Widget _buildMultipleChoiceFields(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const SizedBox(height: 8),
      Text('Multiple-Choice Optionen', style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 8),
      TextFormField(controller: option1Controller, decoration: const InputDecoration(labelText: 'Option 1')),
      const SizedBox(height: 8),
      TextFormField(controller: option2Controller, decoration: const InputDecoration(labelText: 'Option 2')),
      const SizedBox(height: 8),
      TextFormField(controller: option3Controller, decoration: const InputDecoration(labelText: 'Option 3')),
      const SizedBox(height: 8),
      TextFormField(controller: option4Controller, decoration: const InputDecoration(labelText: 'Option 4')),
    ]);
  }

  Widget _buildItemDropdown({
    required String label,
    required String hint,
    required String? currentValue,
    required ValueChanged<String?> onChanged,
  }) {
    final items = List<Item>.from(availableItems)
      ..sort((a, b) => a.name.compareTo(b.name));

    final dropdownItems = [
      const DropdownMenuItem<String>(
        value: null,
        child: Text('Kein Item', style: TextStyle(fontStyle: FontStyle.italic)),
      ),
      ...items.map((item) {
        return DropdownMenuItem<String>(
          value: item.id,
          child: Text(item.name),
        );
      }),
    ];

    final finalValue = items.any((item) => item.id == currentValue) ? currentValue : null;

    return DropdownButtonFormField<String>(
      value: finalValue,
      items: dropdownItems,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
      child: Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20)),
    );
  }
}
```

---
## lib/features/clue/clue_detail_screen.dart

```
// lib/features/clue/clue_detail_screen.dart

import 'dart:async';
import 'package:clue_master/features/clue/gps_navigation_screen.dart';
import 'package:clue_master/features/clue/path_direction_screen.dart';
import 'package:clue_master/features/shared/game_header.dart';
import 'package:clue_master/features/shared/widgets/pattern_trace_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:vibration/vibration.dart';
import 'package:clue_master/features/clue/mission_evaluation_screen.dart';

import '../../core/services/clue_service.dart';
import '../../core/services/sound_service.dart';
import '../../data/models/clue.dart';
import '../../data/models/hunt.dart';
import '../../data/models/hunt_progress.dart';
import '../../data/models/item.dart';
import '../shared/media_widgets.dart';

class ClueDetailScreen extends StatefulWidget {
  final Hunt hunt;
  final Clue clue;
  final HuntProgress huntProgress;

  const ClueDetailScreen({
    super.key,
    required this.hunt,
    required this.clue,
    required this.huntProgress,
  });

  @override
  State<ClueDetailScreen> createState() => _ClueDetailScreenState();
}

class _ClueDetailScreenState extends State<ClueDetailScreen> {
  final _answerController = TextEditingController();
  final _clueService = ClueService();
  final _scrollController = ScrollController();
  final _soundService = SoundService();

  Map<String, Item> _allAvailableItems = {};
  bool _isSolved = false;
  String? _errorMessage;
  bool _contentVisible = false;
  int _localFailedAttempts = 0;
  
  bool _hint1Triggered = false;
  bool _hint2Triggered = false;
  Timer? _hint2Timer;
  bool _isHint2ButtonVisible = false;

  Timer? _stopwatchTimer;
  Duration _elapsedDuration = Duration.zero;
  bool _hasAccess = false;

  late String _currentContent;
  late String _currentContentType;
  String? _currentDescription;
  late List<ItemInteraction> _itemInteractions;

  bool get _isInteractionPending => widget.clue.type == 'image' && _itemInteractions.any((i) => !i.hasBeenUsed);

  @override
  void initState() {
    super.initState();
    _loadAllItems();
    _checkAccess();
    
    _currentContent = widget.clue.content;
    _currentContentType = widget.clue.type;
    _currentDescription = widget.clue.description;
    _itemInteractions = widget.clue.itemInteractions.map((i) => ItemInteraction.fromJson(i.toJson())).toList();
    _isSolved = widget.clue.solved && !widget.clue.isDecisionRiddle;

    if (_hasAccess && !widget.clue.hasBeenViewed) {
      widget.clue.hasBeenViewed = true;
      widget.clue.viewedTimestamp = DateTime.now();
      _saveHuntProgressInHuntFile(widget.clue);
    }

    _startStopwatch();

    Timer(const Duration(milliseconds: 100), () {
      if (mounted) setState(() => _contentVisible = true);
    });
  }

  @override
  void dispose() {
    _answerController.dispose();
    _scrollController.dispose();
    _soundService.dispose();
    _stopwatchTimer?.cancel();
    _hint2Timer?.cancel();
    super.dispose();
  }

  Future<void> _loadAllItems() async {
    final globalItems = await _clueService.loadGlobalItems();
    final huntItems = widget.hunt.items;
    final allItemsMap = Map<String, Item>.from(huntItems);
    for (var gItem in globalItems) {
      allItemsMap.putIfAbsent(gItem.id, () => gItem);
    }
    if (mounted) {
      setState(() {
        _allAvailableItems = allItemsMap;
      });
    }
  }

  void _checkAccess() {
    final requiredItemId = widget.clue.requiredItemId;
    if (requiredItemId == null || requiredItemId.isEmpty) {
      _hasAccess = true;
      return;
    }
    _hasAccess = widget.huntProgress.collectedItemIds.contains(requiredItemId);
  }

  void _startStopwatch() {
    if (widget.huntProgress.startTime == null || _stopwatchTimer?.isActive == true) return;
    _elapsedDuration = widget.huntProgress.duration;
    _stopwatchTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final duration = widget.huntProgress.duration;
      if (mounted) {
        setState(() {
          _elapsedDuration = duration;
        });
      }
    });
  }

  Future<void> _saveHuntProgressInHuntFile(Clue clueToSave) async {
    final allHunts = await _clueService.loadHunts();
    final huntIndex = allHunts.indexWhere((h) => h.name == widget.hunt.name);
    if (huntIndex != -1) {
      final clueKey = clueToSave.code;
      if (allHunts[huntIndex].clues.containsKey(clueKey)) {
        clueToSave.itemInteractions.clear();
        clueToSave.itemInteractions.addAll(_itemInteractions);
        allHunts[huntIndex].clues[clueKey] = clueToSave;
        await _clueService.saveHunts(allHunts);
      }
    }
  }

  Future<void> _useItem(String itemId) async {
    final interactionIndex = _itemInteractions.indexWhere((i) => i.itemId == itemId);

    if (interactionIndex == -1) {
      _soundService.playSound(SoundEffect.failure);
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Das hat keine Wirkung.')),
        );
      }
      return;
    }

    final interaction = _itemInteractions[interactionIndex];

    if (interaction.hasBeenUsed) {
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Das hast du bereits erfolgreich benutzt.')),
        );
      }
      return;
    }

    if (interaction.successContent.isNotEmpty) {
      _soundService.playSound(SoundEffect.success);
      Vibration.vibrate(duration: 100);

      setState(() {
        _currentContent = interaction.successContent;
        _currentContentType = interaction.successContentType;
        _currentDescription = interaction.successDescription ?? _currentDescription;
        interaction.hasBeenUsed = true; 
        _isSolved = true;
      });
      
      await _saveHuntProgressInHuntFile(widget.clue);
    } 
    else {
      _soundService.playSound(SoundEffect.failure);
      Vibration.vibrate(pattern: [0, 150, 80, 150]);
      
      final message = interaction.failureMessage ?? 'Das hat keine Wirkung.';
      
      if(mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.orange[800]),
        );
      }
    }
  }

  void _showItemSelectionDialog() {
    final collectedItems = widget.huntProgress.collectedItemIds
        .map((id) => _allAvailableItems[id])
        .whereType<Item>()
        .toList();

    showModalBottomSheet(
      context: context,
      builder: (context) {
        if (collectedItems.isEmpty) {
          return const SizedBox(
            height: 150,
            child: Center(child: Text('Dein Rucksack ist leer.')),
          );
        }
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: collectedItems.length,
          itemBuilder: (context, index) {
            final item = collectedItems[index];
            return InkWell(
              onTap: () {
                Navigator.pop(context); 
                _useItem(item.id);     
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(item.itemCategory == ItemCategory.REGULAR ? Icons.inventory_2_outlined : Icons.construction, size: 40, color: Colors.white70),
                  const SizedBox(height: 8),
                  Text(item.name, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GameHeader(
        hunt: widget.hunt,
        huntProgress: widget.huntProgress,
        elapsedTime: _elapsedDuration,
      ),
      body: _hasAccess 
          ? _buildClueContent() 
          : _buildAccessDeniedScreen(),
    );
  }
  
  Widget _buildClueContent() {
    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.all(16.0),
              child: AnimatedOpacity(
                opacity: _contentVisible ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 500),
                child: Column(
                  children: [
                    buildMediaWidgetForClue(
                      clue: Clue(
                        code: widget.clue.code,
                        type: _currentContentType,
                        content: _currentContent,
                        description: _currentDescription,
                        imageEffect: widget.clue.imageEffect,
                        textEffect: widget.clue.textEffect,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (widget.clue.isRiddle || _isInteractionPending) ...[
                      const Divider(height: 24, thickness: 1, color: Colors.white24),
                      if (_isSolved && !widget.clue.isDecisionRiddle)
                        _buildRewardWidget()
                      else
                        widget.clue.isRiddle ? _buildRiddleWidget() : _buildHintSection(),
                    ]
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: _buildBottomButton(),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButton() {
    if (_isInteractionPending && !_isSolved) {
      return ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 50),
        ),
        onPressed: _showItemSelectionDialog,
        icon: const Icon(Icons.backpack_outlined),
        label: const Text('Gegenstand benutzen'),
      );
    }

    if ((!widget.clue.isRiddle && !_isInteractionPending) || _isSolved) {
      if (widget.clue.isDecisionRiddle) {
        return const SizedBox.shrink();
      }
      final bool hasNextCode = _isSolved && (widget.clue.nextClueCode?.isNotEmpty ?? false);
      final String buttonText = hasNextCode ? 'Zur nächsten Station' : 'Nächsten Code eingeben';
      return ElevatedButton(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 50),
        ),
        onPressed: () {
          Vibration.vibrate(duration: 50);
          _soundService.playSound(SoundEffect.buttonClick);
          Navigator.of(context).pop(widget.clue.nextClueCode);
        },
        child: Text(buttonText),
      );
    }
    
    return const SizedBox.shrink();
  }
  
  void _checkAnswer({String? userAnswer, bool? isPatternCorrect}) async {
    bool isCorrect = false;
    if (isPatternCorrect != null) {
      isCorrect = isPatternCorrect;
    } else {
      final correctAnswer = widget.clue.answer?.trim().toLowerCase();
      final providedAnswer = (userAnswer ?? _answerController.text).trim().toLowerCase();
      isCorrect = (correctAnswer == providedAnswer);
    }

    if (isCorrect) {
      await _solveRiddle();
    } else {
      Vibration.vibrate(pattern: [0, 200, 100, 200]);
      _soundService.playSound(SoundEffect.failure);
      setState(() {
        _localFailedAttempts++;
        widget.huntProgress.failedAttempts++;
        _errorMessage = 'Leider falsch. Versuch es nochmal!';
      });

      Timer(const Duration(seconds: 3), () {
        if (mounted) {
          _answerController.clear();
          setState(() => _errorMessage = null);
        }
      });
    }
  }

  void _startPathDirectionNavigation() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => PathDirectionScreen(clue: widget.clue),
      ),
    );

    if (result == true) {
      await _solveRiddle();
    }
  }

  void _startGpsNavigation() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => GpsNavigationScreen(clue: widget.clue),
      ),
    );

    if (result == true) {
      await _solveRiddle();
    }
  }

  Future<void> _solveRiddle() async {
    if (!mounted || _isSolved) return;

    Vibration.vibrate(duration: 100);
    _soundService.playSound(SoundEffect.success);

    _awardItemReward();

    widget.clue.solved = true;
    await _saveHuntProgressInHuntFile(widget.clue);

    if (mounted) {
      setState(() {
        _isSolved = true;
      });

      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted && _scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOut,
          );
        }
      });
    }

    if (widget.clue.isFinalClue) {
      widget.huntProgress.endTime = DateTime.now();
      _stopwatchTimer?.cancel();

      if (mounted) {
        Future.delayed(const Duration(milliseconds: 800), () {
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => MissionEvaluationScreen(
                  hunt: widget.hunt,
                  progress: widget.huntProgress,
                ),
              ),
            );
          }
        });
      }
    }
  }
  
  Future<void> _makeDecision(int choiceIndex) async {
    if (!mounted) return;

    Vibration.vibrate(duration: 50);
    _soundService.playSound(SoundEffect.buttonClick);
    
    _awardItemReward();

    String? nextCode;
    if (widget.clue.decisionNextClueCodes != null && widget.clue.decisionNextClueCodes!.length > choiceIndex) {
      nextCode = widget.clue.decisionNextClueCodes![choiceIndex];
    }
    
    if (mounted) {
      Navigator.of(context).pop(nextCode);
    }
  }

  void _awardItemReward() {
    final rewardItemId = widget.clue.rewardItemId;
    if (rewardItemId != null && rewardItemId.isNotEmpty) {
      if (widget.huntProgress.collectedItemIds.add(rewardItemId)) {
        final item = _allAvailableItems[rewardItemId];
        final itemName = item?.name ?? 'unbekannter Gegenstand';
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.inventory_2_outlined, color: Colors.amber),
                const SizedBox(width: 8),
                Text('Gegenstand erhalten: $itemName'),
              ],
            ),
            backgroundColor: Colors.green[800],
          ),
        );
      }
    }
  }

  Future<void> _showHintConfirmationDialog(int hintLevel) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hinweis anfordern?'),
        content: const Text(
            'Bist du sicher? Das Anfordern von Hinweisen führt zu Punktabzug in der Endauswertung.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Abbrechen'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ja, Hinweis anzeigen'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        widget.huntProgress.hintsUsed++;
        if (hintLevel == 1) {
          _hint1Triggered = true;
          if (widget.clue.hint2 != null) {
            _hint2Timer = Timer(const Duration(seconds: 30), () {
              if (mounted) {
                setState(() {
                  _isHint2ButtonVisible = true;
                });
              }
            });
          }
        } else if (hintLevel == 2) {
          _hint2Triggered = true;
        }
      });
    }
  }

  Widget _buildAccessDeniedScreen() {
    final requiredItemId = widget.clue.requiredItemId;
    final requiredItem = _allAvailableItems[requiredItemId];
    final itemName = requiredItem?.name ?? 'einem unbekannten Gegenstand';

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 80, color: Colors.red.shade300),
            const SizedBox(height: 16),
            const Text(
              'Zugriff gesperrt',
              style: TextStyle(fontSize: 24, color: Colors.white, fontFamily: 'SpecialElite'),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: const TextStyle(color: Colors.white70, fontSize: 16, height: 1.4),
                children: [
                  const TextSpan(text: 'Du benötigst '),
                  TextSpan(
                    text: itemName,
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.amber),
                  ),
                  const TextSpan(text: ', um diese Information entschlüsseln zu können. Suche an anderen Orten weiter.'),
                ],
              ),
            ),
            const SizedBox(height: 24),
             ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Zurück zur Code-Eingabe'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRewardWidget() {
   return Card(
      color: Colors.green.withOpacity(0.2),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_circle_outline,
                color: Colors.greenAccent.withOpacity(0.8), size: 40),
            const SizedBox(height: 12),
            MarkdownBody(
              data: widget.clue.rewardText ?? 'Gut gemacht!',
              styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context))
                  .copyWith(
                      p: const TextStyle(fontSize: 18),
                      textAlign: WrapAlignment.center),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRiddleWidget() {
    switch (widget.clue.riddleType) {
      case RiddleType.PATH_DIRECTION:
        return _buildPathDirectionPrompt();
      case RiddleType.GPS:
        return _buildGpsRiddlePrompt();
      case RiddleType.MULTIPLE_CHOICE:
        return _buildTextualRiddleWidget(isMultipleChoice: true);
      case RiddleType.DECISION:
        return _buildDecisionRiddleWidget();
      case RiddleType.PATTERN_TRACE:
        return _buildPatternTraceRiddleWidget();
      case RiddleType.TEXT:
      default:
        return _buildTextualRiddleWidget(isMultipleChoice: false);
    }
  }

  Widget _buildPathDirectionPrompt() {
    return Column(
      children: [
        MarkdownBody(
          data: widget.clue.question!,
          styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
            p: const TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            textAlign: WrapAlignment.center,
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          icon: const Icon(Icons.explore_outlined),
          label: const Text('Schatzkarte ansehen'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            textStyle: const TextStyle(fontSize: 16),
          ),
          onPressed: _startPathDirectionNavigation,
        ),
      ],
    );
  }

  Widget _buildPatternTraceRiddleWidget() {
    return Column(
      children: [
        MarkdownBody(
          data: widget.clue.question!,
          styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
            p: const TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            textAlign: WrapAlignment.center,
          ),
        ),
        const SizedBox(height: 24),
        PatternTraceWidget(
          correctPattern: widget.clue.patternAnswer!,
          onPatternSubmitted: (isCorrect) {
            _checkAnswer(isPatternCorrect: isCorrect);
          },
        ),
        if (_errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: Text(_errorMessage!,
                style: const TextStyle(color: Colors.redAccent, fontSize: 16)),
          ),
        _buildHintSection(),
      ],
    );
  }

  Widget _buildDecisionRiddleWidget() {
    return Column(
      children: [
        MarkdownBody(
          data: widget.clue.question!,
          styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
            p: const TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            textAlign: WrapAlignment.center,
          ),
        ),
        const SizedBox(height: 24),
        ...List.generate(widget.clue.options?.length ?? 0, (index) {
          return Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(vertical: 4.0),
            child: ElevatedButton(
              onPressed: () => _makeDecision(index),
              child: Text(widget.clue.options![index], style: const TextStyle(fontSize: 16)),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildGpsRiddlePrompt() {
    return Column(
      children: [
        MarkdownBody(
          data: widget.clue.question!,
          styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
            p: const TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            textAlign: WrapAlignment.center,
          ),
        ),
        const SizedBox(height: 24),
        ElevatedButton.icon(
          icon: const Icon(Icons.explore_outlined),
          label: const Text('Navigation zum Zielort starten'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            textStyle: const TextStyle(fontSize: 16),
          ),
          onPressed: _startGpsNavigation,
        ),
      ],
    );
  }

  Widget _buildTextualRiddleWidget({required bool isMultipleChoice}) {
    return Column(
      children: [
        MarkdownBody(
          data: widget.clue.question!,
          styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
            p: const TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            textAlign: WrapAlignment.center,
          ),
        ),
        const SizedBox(height: 16),
        isMultipleChoice
            ? _buildMultipleChoiceOptions()
            : _buildTextAnswerField(),
        if (_errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: Text(_errorMessage!,
                style: const TextStyle(color: Colors.redAccent, fontSize: 16)),
          ),
        _buildHintSection(),
      ],
    );
  }

  Widget _buildMultipleChoiceOptions() {
   return Column(
      children: (widget.clue.options ?? []).map((option) {
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 4.0),
          child: ElevatedButton(
            onPressed: () => _checkAnswer(userAnswer: option),
            child: Text(option, style: const TextStyle(fontSize: 16)),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTextAnswerField() {
   return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _answerController,
            keyboardType: TextInputType.text,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(hintText: 'Antwort...'),
            onSubmitted: (_) => _checkAnswer(),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
            ],
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filled(
          style: IconButton.styleFrom(backgroundColor: Colors.amber),
          icon: const Icon(Icons.send, color: Colors.black),
          onPressed: () => _checkAnswer(),
        ),
      ],
    );
  }

  Widget _buildHintCard(int level, String hintText) {
   return Card(
      margin: const EdgeInsets.only(top: 24),
      color: Colors.amber.withOpacity(0.2),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            const Icon(Icons.lightbulb_outline, color: Colors.amber),
            const SizedBox(width: 12),
            Expanded(child: MarkdownBody(data: "Hilfe $level: $hintText")),
          ],
        ),
      ),
    ); 
  }

  Widget _buildHintSection() {
    return Column(
      children: [
        if (_hint1Triggered && widget.clue.hint1 != null)
          _buildHintCard(1, widget.clue.hint1!),
        
        if (_hint2Triggered && widget.clue.hint2 != null)
          _buildHintCard(2, widget.clue.hint2!),

        if (widget.clue.hint1 != null && !_hint1Triggered)
          _buildHintRequestButton(1),

        if (_isHint2ButtonVisible && !_hint2Triggered)
          _buildHintRequestButton(2),
      ],
    );
  }

  Widget _buildHintRequestButton(int hintLevel) {
    return Padding(
      padding: const EdgeInsets.only(top: 24.0),
      child: OutlinedButton.icon(
        icon: const Icon(Icons.lightbulb_outline),
        label: Text('Hinweis $hintLevel anfordern'),
        onPressed: () => _showHintConfirmationDialog(hintLevel),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.amber,
          side: BorderSide(color: Colors.amber.withOpacity(0.5)),
        ),
      ),
    );
  }
}
```

---
## lib/features/clue/clue_list_screen.dart

```
// lib/features/clue/clue_list_screen.dart

import 'package:clue_master/features/home/home_screen.dart';
import 'package:flutter/material.dart';
import '../../data/models/clue.dart';
import '../../data/models/hunt.dart';
import '../../data/models/hunt_progress.dart';
import 'clue_detail_screen.dart';

class ClueListScreen extends StatefulWidget {
  final Hunt hunt;
  final HuntProgress huntProgress;

  const ClueListScreen({
    super.key,
    required this.hunt,
    required this.huntProgress,
  });

  @override
  State<ClueListScreen> createState() => _ClueListScreenState();
}

class _ClueListScreenState extends State<ClueListScreen> {
  @override
  Widget build(BuildContext context) {
    final viewedEntries = widget.hunt.clues.entries
        .where((entry) => entry.value.hasBeenViewed)
        .toList()
      ..sort((a, b) {
        final timeA = a.value.viewedTimestamp ?? DateTime(1970);
        final timeB = b.value.viewedTimestamp ?? DateTime(1970);
        return timeB.compareTo(timeA); // Neueste Einträge zuerst
      });

    return Scaffold(
      appBar: AppBar(title: const Text('Missions-Logbuch')),
      body: viewedEntries.isEmpty
          ? const Center(child: Text('Noch keine Hinweise gefunden.'))
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    itemCount: viewedEntries.length,
                    separatorBuilder: (_, __) => const Divider(color: Colors.white12),
                    itemBuilder: (context, index) {
                      final code = viewedEntries[index].key;
                      final clue = viewedEntries[index].value;

                      // --- Logik für das linke Icon ---
                      IconData leadingIcon;
                      switch (clue.type) {
                        case 'text':
                          leadingIcon = Icons.description_outlined;
                          break;
                        case 'image':
                          leadingIcon = Icons.image_outlined;
                          break;
                        case 'audio':
                          leadingIcon = Icons.audiotrack_outlined;
                          break;
                        case 'video':
                          leadingIcon = Icons.movie_outlined;
                          break;
                        default:
                          leadingIcon = Icons.visibility_outlined;
                      }

                      if (clue.isGpsRiddle) {
                        leadingIcon = Icons.location_on_outlined;
                      } else if (clue.isRiddle) {
                        leadingIcon = Icons.extension_outlined;
                      }

                      // --- Logik für den Titel (Punkt 11 & 12) ---
                      final displayName = (clue.name != null && clue.name!.isNotEmpty)
                          ? '${clue.name} ($code)'
                          : 'Station: $code';

                      // --- Logik für den Untertitel (Punkt 12) ---
                      Widget subtitleWidget;
                      final baseStyle = TextStyle(color: Colors.grey[400]);
                      final highlightStyle = TextStyle(color: Colors.amber[300], fontStyle: FontStyle.italic);

                      if (clue.isDecisionRiddle) {
                        subtitleWidget = Text('Nächster Schritt: Mehrere Optionen', style: highlightStyle);
                      } else if (clue.solved && clue.nextClueCode != null && clue.nextClueCode!.isNotEmpty) {
                        subtitleWidget = Text('Nächster Code: ${clue.nextClueCode}', style: highlightStyle);
                      } else if (clue.solved && !clue.isFinalClue) {
                        subtitleWidget = Text('Nächster Code: Unbekannt', style: baseStyle.copyWith(color: Colors.orangeAccent));
                      } else {
                        subtitleWidget = Text(
                          clue.question ?? clue.description ?? clue.content,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: baseStyle,
                        );
                      }

                      return ListTile(
                        leading: Icon(leadingIcon),
                        title: Text(displayName),
                        subtitle: subtitleWidget,
                        trailing: null,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ClueDetailScreen(
                                hunt: widget.hunt,
                                clue: clue,
                                huntProgress: widget.huntProgress,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    onPressed: () {
                      // Stellt sicher, dass man zum Code-Eingabe-Screen zurückkehrt
                      Navigator.of(context).popUntil(
                          ModalRoute.withName(HomeScreen.routeName));
                    },
                    icon: const Icon(Icons.keyboard_outlined),
                    label: const Text('Neuen Code eingeben'),
                  ),
                ),
              ],
            ),
    );
  }
}
//
```

---
## lib/features/clue/credits_screen.dart

```
// lib/features/clue/credits_screen.dart

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key});

  // Funktion zum Öffnen deines PayPal-Links
  Future<void> _launchURL() async {
    // ==== HIER DEINEN PAYPAL-NAMEN EINTRAGEN! ====
    final Uri url = Uri.parse('https://paypal.me/SKompe'); // Z.B. 'https://paypal.me/Sven123'
    
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      // Fallback oder Fehlermeldung, falls der Link nicht geöffnet werden kann
      debugPrint('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              const Text(
                'MissionControl',
                style: TextStyle(
                  fontSize: 36,
                  fontFamily: 'SpecialElite',
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Eine App von Sven Kompe',
                style: TextStyle(fontSize: 18),
              ),
              const Text(
                '(C) 2025',
                style: TextStyle(color: Colors.white54),
              ),
              const SizedBox(height: 32),

              // ==== HIER IST DER NEUE TEXT ====
              const Text(
                'Ich hoffe, die Mission hat dir genauso viel Spaß gemacht wie mir die Entwicklung dieser App! Jede Tasse Kaffee hilft dabei, neue Abenteuer und Funktionen zu erschaffen.\n\nVielen Dank für deine Unterstützung!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                  height: 1.5,
                ),
              ),
              
              const Spacer(),
              ElevatedButton.icon(
                onPressed: _launchURL,
                icon: const Icon(Icons.coffee_outlined),
                label: const Text('Spendier mir einen Kaffee'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                child: const Text('Zurück zum Hauptmenü'),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
```

---
## lib/features/clue/gps_navigation_screen.dart

```
// lib/features/clue/gps_navigation_screen.dart

import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'package:clue_master/data/models/clue.dart';

class GpsNavigationScreen extends StatefulWidget {
  final Clue clue;
  const GpsNavigationScreen({super.key, required this.clue});

  @override
  State<GpsNavigationScreen> createState() => _GpsNavigationScreenState();
}

class _GpsNavigationScreenState extends State<GpsNavigationScreen> {
  StreamSubscription<Position>? _positionStream;
  StreamSubscription<CompassEvent>? _compassStream;

  double _distanceInMeters = double.infinity;
  double? _heading = 0;
  bool _isNearby = false;

  bool _isLoading = true;
  String? _errorMessage;

  // HINZUGEFÜGT: Für die Debug-Anzeige
  final bool _showDebugInfo = true;
  Position? _currentPosition;

  @override
  void initState() {
    super.initState();
    _initializeAndStartListeners();
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    _compassStream?.cancel();
    super.dispose();
  }

  Future<void> _initializeAndStartListeners() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Bitte aktiviere die Standortdienste (GPS) auf deinem Gerät.';
      });
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Die App benötigt eine Standort-Berechtigung, um dieses Rätsel zu lösen.';
        });
        return;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Standort-Berechtigung wurde dauerhaft verweigert. Bitte in den App-Einstellungen ändern.';
      });
      return;
    } 

    _startCompassListener();
    _startLocationListener();
    setState(() => _isLoading = false);
  }

  void _startCompassListener() {
    if (FlutterCompass.events != null) {
      _compassStream = FlutterCompass.events!.listen((CompassEvent event) {
        if (mounted) {
          setState(() {
            _heading = event.heading;
          });
        }
      });
    }
  }

  void _startLocationListener() {
    const LocationSettings locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 0,
    );

    _positionStream =
        Geolocator.getPositionStream(locationSettings: locationSettings)
            .listen((Position? position) {
      if (position != null && widget.clue.latitude != null && widget.clue.longitude != null && mounted) {
        setState(() {
          // HINZUGEFÜGT: Speichert die aktuelle Position für die Debug-Anzeige
          _currentPosition = position;
          _distanceInMeters = Geolocator.distanceBetween(
            position.latitude,
            position.longitude,
            widget.clue.latitude!,
            widget.clue.longitude!,
          );
          _isNearby = _distanceInMeters <= (widget.clue.radius ?? 15);
        });
      }
    }, onError: (error) {
      if (mounted) {
        setState(() {
          _errorMessage = 'GPS-Signal verloren. Versuche, dich im Freien neu zu positionieren.';
        });
      }
    });
  }

  Color _getDistanceColor() {
    if (_isNearby) return Colors.greenAccent;
    if (_distanceInMeters < (widget.clue.radius ?? 15) * 3) return Colors.yellow;
    return Colors.white;
  }

  @override
  Widget build(BuildContext context) {
    final backgroundImage = widget.clue.backgroundImagePath != null && widget.clue.backgroundImagePath!.isNotEmpty
        ? FileImage(File(widget.clue.backgroundImagePath!))
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.clue.name ?? 'GPS-Navigation'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: BoxDecoration(
          image: backgroundImage != null 
            ? DecorationImage(
                image: backgroundImage,
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.5), BlendMode.darken),
              )
            : null,
          gradient: backgroundImage == null 
            ? LinearGradient(
                colors: [Colors.blue.shade900, Colors.black],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              )
            : null,
        ),
        // HINZUGEFÜGT: Stack, um die Debug-Anzeige über alles zu legen
        child: Stack(
          children: [
            _buildBody(),
            if (_showDebugInfo) _buildDebugInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.redAccent, size: 60),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 18),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _initializeAndStartListeners,
                child: const Text('Erneut versuchen'),
              )
            ],
          ),
        ),
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        const Spacer(),
        Text(
          'Distanz zum Ziel',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: Colors.white,
            shadows: [const Shadow(blurRadius: 8, color: Colors.black87)],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _distanceInMeters == double.infinity 
              ? 'suche Signal...' 
              : '${_distanceInMeters.toStringAsFixed(0)} Meter',
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
                color: _getDistanceColor(),
                fontWeight: FontWeight.w900,
                shadows: [const Shadow(blurRadius: 10, color: Colors.black)],
              ),
        ),
        const Spacer(),
        Stack(
          alignment: Alignment.center,
          children: [
            Transform.rotate(
              angle: ((_heading ?? 0) * (pi / 180) * -1),
              child: Image.asset(
                'assets/images/compass_rose.png',
                width: 300,
                height: 300,
                color: Colors.white.withOpacity(0.5),
              ),
            ),
            Transform.rotate(
              angle: ((_heading ?? 0) * (pi / 180) * -1),
              child: Image.asset(
                'assets/images/compass_needle.png',
                width: 250,
                height: 250,
              ),
            ),
          ],
        ),
        const Spacer(),
        if (_isNearby)
          ElevatedButton.icon(
            icon: const Icon(Icons.lock_open),
            label: const Text('Hinweis freischalten'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            onPressed: () {
              Navigator.pop(context, true); 
            },
          ),
        const SizedBox(height: 60),
      ],
    );
  }

  // HINZUGEFÜGT: Das neue Widget für die Debug-Anzeige
  Widget _buildDebugInfo() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        color: Colors.black.withOpacity(0.7),
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            const Text("--- DEBUG INFO ---", style: TextStyle(color: Colors.yellow, fontWeight: FontWeight.bold)),
            Text("Aktuell: Lat=${_currentPosition?.latitude.toStringAsFixed(6) ?? 'N/A'}, Lon=${_currentPosition?.longitude.toStringAsFixed(6) ?? 'N/A'}", style: const TextStyle(fontSize: 10)),
            Text("Ziel:    Lat=${widget.clue.latitude?.toStringAsFixed(6) ?? 'N/A'}, Lon=${widget.clue.longitude?.toStringAsFixed(6) ?? 'N/A'}", style: const TextStyle(fontSize: 10)),
            Text("Heading: ${_heading?.toStringAsFixed(2) ?? 'N/A'}", style: const TextStyle(fontSize: 10)),
          ],
        ),
      ),
    );
  }
}
```

---
## lib/features/clue/mission_evaluation_screen.dart

```
// lib/features/clue/mission_evaluation_screen.dart
import 'credits_screen.dart';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'dart:math';

import '../../data/models/hunt.dart';
import '../../data/models/hunt_progress.dart';
import '../../core/services/clue_service.dart';
import '../../data/models/clue.dart'; // KORREKTUR: Fehlender Import hinzugefügt

class MissionEvaluationScreen extends StatefulWidget {
  final Hunt hunt;
  final HuntProgress progress;

  const MissionEvaluationScreen({
    super.key,
    required this.hunt,
    required this.progress,
  });

  @override
  State<MissionEvaluationScreen> createState() => _MissionEvaluationScreenState();
}

class _MissionEvaluationScreenState extends State<MissionEvaluationScreen> {
  late ConfettiController _confettiController;
  final ClueService _clueService = ClueService();
  late double _score;
  late String _scoreExplanation;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 10));
    _calculateAndSaveScore();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _calculateAndSaveScore() async {
    double score = 100.0;
    List<String> deductions = [];

    // Abzug für genutzte Hinweise
    final hintDeduction = widget.progress.hintsUsed * 5.0;
    if (hintDeduction > 0) {
      score -= hintDeduction;
      deductions.add('Hinweise: -${hintDeduction.toInt()}%');
    }

    // HINZUGEFÜGT: Abzug für übersprungene Rätsel
    final skipDeduction = widget.progress.skippedRiddlesCount * 15.0;
    if (skipDeduction > 0) {
      score -= skipDeduction;
      deductions.add('Übersprungen: -${skipDeduction.toInt()}%');
    }

    // Abzug für Zeitüberschreitung
    final targetTime = widget.hunt.targetTimeInMinutes;
    if (targetTime != null && targetTime > 0) {
      final actualDurationInMinutes = widget.progress.duration.inMinutes;

      if (actualDurationInMinutes > targetTime) {
        final overtimePercentage = (actualDurationInMinutes / targetTime) - 1.0;

        if (overtimePercentage >= 0.20) {
          score -= 20;
          deductions.add('Zeit: -20%');
        } else if (overtimePercentage >= 0.10) {
          score -= 10;
          deductions.add('Zeit: -10%');
        }
      }
    }

    _score = max(0, score);

    if (deductions.isEmpty) {
      _scoreExplanation = 'Perfekte Runde!';
    } else {
      _scoreExplanation = 'Basis: 100% | ${deductions.join(' | ')}';
    }

    if (_score >= 80) {
      _confettiController.play();
    }

    await _clueService.saveHuntProgressToHistory(widget.progress);
    
    final ongoingProgress = await _clueService.loadOngoingProgress();
    ongoingProgress.remove(widget.hunt.name);
    await _clueService.saveOngoingProgress(ongoingProgress);
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$hours:$minutes:$seconds";
  }
  
  String _formatDistance(double meters) {
    if (meters < 10) {
      return "0 m";
    }
    if (meters < 1000) {
      return '${meters.toInt()} m';
    } else {
      final kilometers = meters / 1000;
      return '${kilometers.toStringAsFixed(1)} km';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'MISSION ERFOLGREICH!',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            color: Colors.amber,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.hunt.clues.values.firstWhere((c) => c.isFinalClue, orElse: () => Clue(code: '', type: 'text', content: 'Du hast es geschafft!')).rewardText ??
                          'Du hast es geschafft!',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Divider(height: 48, thickness: 1),
                    Text(
                      'DEINE AUSWERTUNG',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 24),
                    _buildStatRow(
                      icon: Icons.timer,
                      label: 'Deine Zeit',
                      value: _formatDuration(widget.progress.duration),
                    ),
                    if (widget.hunt.targetTimeInMinutes != null) ...[
                      const SizedBox(height: 12),
                      _buildStatRow(
                        icon: Icons.flag_outlined,
                        label: 'Zielzeit',
                        value: _formatDuration(Duration(minutes: widget.hunt.targetTimeInMinutes!)),
                      ),
                    ],
                    const SizedBox(height: 12),
                    _buildStatRow(
                      icon: Icons.directions_walk,
                      label: 'Distanz',
                      value: _formatDistance(widget.progress.distanceWalkedInMeters),
                    ),
                    const SizedBox(height: 12),
                    _buildStatRow(
                      icon: Icons.error_outline,
                      label: 'Fehlversuche',
                      value: widget.progress.failedAttempts.toString(),
                    ),
                    const SizedBox(height: 12),
                    _buildStatRow(
                      icon: Icons.lightbulb_outline,
                      label: 'Genutzte Hinweise',
                      value: widget.progress.hintsUsed.toString(),
                    ),
                    // HINZUGEFÜGT: Zeigt die Anzahl der übersprungenen Rätsel an
                    const SizedBox(height: 12),
                    _buildStatRow(
                      icon: Icons.next_plan_outlined,
                      label: 'Übersprungene Rätsel',
                      value: widget.progress.skippedRiddlesCount.toString(),
                      iconColor: Colors.orangeAccent,
                    ),
                    const Divider(height: 48, thickness: 1),
                    Text(
                      'GESAMT-SCORE:',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${_score.toInt()}%',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                            color: Colors.greenAccent,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _scoreExplanation,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 48),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                      ),
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (_) => const CreditsScreen()),
                        );
                      },
                      child: const Text('Mission beenden', style: TextStyle(fontSize: 16)),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              colors: const [
                Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.purple
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow({required IconData icon, required String label, required String value, Color? iconColor}) {
    return Row(
      children: [
        Icon(icon, color: iconColor ?? Colors.white70, size: 24),
        const SizedBox(width: 16),
        Text(label, style: const TextStyle(fontSize: 18)),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ],
    );
  }
}
/
```

---
## lib/features/clue/mission_success_screen.dart

```
import 'dart:io';
import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:video_player/video_player.dart';
import '../../core/services/sound_service.dart';
import '../../data/models/clue.dart';

class MissionSuccessScreen extends StatefulWidget {
  final Clue finalClue;

  const MissionSuccessScreen({super.key, required this.finalClue});

  @override
  State<MissionSuccessScreen> createState() => _MissionSuccessScreenState();
}

class _MissionSuccessScreenState extends State<MissionSuccessScreen> {
  late ConfettiController _confettiController;
  final SoundService _soundService = SoundService();

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 10));
    _playSoundSequence();
    _confettiController.play();
  }

  void _playSoundSequence() {
    // Spielt die Fanfare (success.mp3) ab.
    _soundService.playSound(SoundEffect.success);
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _soundService.dispose();
    super.dispose();
  }

  void _exitToMainMenu() {
    // Spielt den App-Start-Sound ab, bevor zum Hauptmenü zurückgekehrt wird.
    _soundService.playSound(SoundEffect.appStart);
    // Navigiert ganz an den Anfang der App (zum HuntSelectionScreen).
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: pi / 2, // schießt nach unten
              particleDrag: 0.05,
              emissionFrequency: 0.05,
              numberOfParticles: 20,
              gravity: 0.05,
              shouldLoop: false,
              colors: const [
                Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.purple
              ],
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(flex: 2),
                  Text(
                    'MISSION ERFÜLLT!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: 'SpecialElite',
                      fontSize: 36,
                      color: Colors.amber.shade200,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Zeigt die finale Botschaft an
                  _buildMediaWidget(
                    type: widget.finalClue.type,
                    content: widget.finalClue.content,
                    description: widget.finalClue.rewardText, // Der Erfolgs-Text als Beschreibung
                  ),
                  const Spacer(flex: 3),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    onPressed: _exitToMainMenu,
                    child: const Text('Zurück zur Auswahl'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Diese Widgets sind Kopien aus dem clue_detail_screen, um die finale Botschaft anzuzeigen.
Widget _buildMediaWidget({required String type, required String content, String? description}) {
  Widget mediaWidget;
  switch (type) {
    case 'text':
      mediaWidget = Text(content, style: const TextStyle(fontSize: 18), textAlign: TextAlign.center);
      break;
    case 'image':
      mediaWidget = content.startsWith('file://') ? Image.file(File(content.replaceFirst('file://', ''))) : Image.asset(content);
      break;
    case 'audio':
      return _AudioPlayerWidget(path: content, description: description);
    case 'video':
      return _VideoPlayerWidget(path: content, description: description);
    default:
      mediaWidget = const Center(child: Text('Unbekannter Inhaltstyp'));
  }
  return Column(children: [ mediaWidget, if (description != null && description.isNotEmpty) ...[ const SizedBox(height: 12), Text(description, style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic), textAlign: TextAlign.center), ], ],);
}

class _AudioPlayerWidget extends StatefulWidget {
  final String path;
  final String? description;
  const _AudioPlayerWidget({required this.path, this.description});
  @override
  State<_AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<_AudioPlayerWidget> {
  final _player = AudioPlayer();
  @override
  void initState() { super.initState(); _initPlayer(); }
  Future<void> _initPlayer() async { try { if (widget.path.startsWith('file://')) { await _player.setFilePath(widget.path.replaceFirst('file://', '')); } else { await _player.setAsset(widget.path); } } catch (e) { debugPrint("Fehler beim Laden der Audio-Datei: $e"); } }
  @override
  void dispose() { _player.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) { return Column(mainAxisAlignment: MainAxisAlignment.center, children: [ const Icon(Icons.audiotrack, size: 120, color: Colors.amber), const SizedBox(height: 24), StreamBuilder<PlayerState>(stream: _player.playerStateStream, builder: (context, snapshot) { final playerState = snapshot.data; final processingState = playerState?.processingState; final playing = playerState?.playing; if (processingState == ProcessingState.loading || processingState == ProcessingState.buffering) { return const CircularProgressIndicator(); } else if (playing != true) { return IconButton(icon: const Icon(Icons.play_circle_fill, size: 80), color: Colors.amber, onPressed: _player.play); } else if (processingState != ProcessingState.completed) { return IconButton(icon: const Icon(Icons.pause_circle_filled, size: 80), color: Colors.amber, onPressed: _player.pause); } else { return IconButton(icon: const Icon(Icons.replay_circle_filled, size: 80), color: Colors.amber, onPressed: () => _player.seek(Duration.zero)); } }), const SizedBox(height: 8), const Text("Finale Audio-Botschaft"), ], ); }
}

class _VideoPlayerWidget extends StatefulWidget {
  final String path;
  final String? description;
  const _VideoPlayerWidget({required this.path, this.description});
  @override
  State<_VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<_VideoPlayerWidget> {
  late VideoPlayerController _controller;
  late Future<void> _initializeVideoPlayerFuture;
  @override
  void initState() { super.initState(); final videoFile = File(widget.path.replaceFirst('file://', '')); _controller = VideoPlayerController.file(videoFile); _initializeVideoPlayerFuture = _controller.initialize(); _controller.setLooping(false); _controller.addListener(() { if (mounted) { setState(() {}); } }); }
  @override
  void dispose() { _controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) { return Column(mainAxisAlignment: MainAxisAlignment.center, children: [ Center(child: FutureBuilder(future: _initializeVideoPlayerFuture, builder: (context, snapshot) { if (snapshot.connectionState == ConnectionState.done) { return Container(constraints: const BoxConstraints(maxHeight: 400), child: AspectRatio(aspectRatio: _controller.value.aspectRatio, child: VideoPlayer(_controller))); } else { return const Center(child: CircularProgressIndicator()); } })), const SizedBox(height: 24), FloatingActionButton(backgroundColor: Colors.amber, foregroundColor: Colors.black, onPressed: () { setState(() { if (_controller.value.position >= _controller.value.duration) { _controller.seekTo(Duration.zero); _controller.play(); } else if (_controller.value.isPlaying) { _controller.pause(); } else { _controller.play(); } }); }, child: Icon(_controller.value.position >= _controller.value.duration ? Icons.replay : _controller.value.isPlaying ? Icons.pause : Icons.play_arrow)), ], ); }
}
```

---
## lib/features/clue/path_direction_screen.dart

```
// lib/features/clue/path_direction_screen.dart

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:geolocator/geolocator.dart';
import 'package:vibration/vibration.dart';

import '../../core/services/sound_service.dart';
import '../../data/models/clue.dart';

class PathDirectionScreen extends StatefulWidget {
  final Clue clue;
  const PathDirectionScreen({super.key, required this.clue});

  @override
  State<PathDirectionScreen> createState() => _PathDirectionScreenState();
}

class _PathDirectionScreenState extends State<PathDirectionScreen> {
  final SoundService _soundService = SoundService();
  StreamSubscription<Position>? _positionStream;
  StreamSubscription<CompassEvent>? _compassStream;

  int _currentStepIndex = 0;
  Position? _stepStartPosition;
  double _distanceTraveled = 0;
  double? _heading = 0;
  bool _isLoading = true;
  String? _errorMessage; // NEU: Für Fehlermeldungen

  static const Map<String, double> _directionToAngle = {
    'Nord': 0, 'Nordost': 45, 'Ost': 90, 'Südost': 135,
    'Süd': 180, 'Südwest': 225, 'West': 270, 'Nordwest': 315,
  };

  @override
  void initState() {
    super.initState();
    _initializeAndStartListeners();
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    _compassStream?.cancel();
    _soundService.dispose();
    super.dispose();
  }

  // KORRIGIERT: Die Methode prüft jetzt Berechtigungen, bevor sie startet.
  Future<void> _initializeAndStartListeners() async {
    // 1. Berechtigungen prüfen
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Standort-Berechtigung wurde verweigert.';
        });
        return;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Standort-Berechtigung wurde dauerhaft verweigert. Bitte in den App-Einstellungen ändern.';
      });
      return;
    } 

    // 2. Kompass starten
    if (FlutterCompass.events != null) {
      _compassStream = FlutterCompass.events!.listen((CompassEvent event) {
        if (mounted) setState(() => _heading = event.heading);
      });
    }

    // 3. GPS-Stream starten
    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 1,
      ),
    ).listen((Position position) {
      if (!mounted) return;

      if (_isLoading) {
        setState(() {
          _stepStartPosition = position;
          _isLoading = false;
          _errorMessage = null;
        });
      }

      if (_stepStartPosition != null) {
        final distance = Geolocator.distanceBetween(
          _stepStartPosition!.latitude, _stepStartPosition!.longitude,
          position.latitude, position.longitude,
        );
        setState(() => _distanceTraveled = distance);
        _checkStepCompletion();
      }
    }, onError: (error) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'GPS-Fehler: ${error.toString()}';
      });
    });
  }

  void _checkStepCompletion() {
    final currentStep = widget.clue.pathSteps[_currentStepIndex];
    if (_distanceTraveled >= currentStep.distance - 2) {
      _soundService.playSound(SoundEffect.success);
      Vibration.vibrate(duration: 200);

      if (_currentStepIndex < widget.clue.pathSteps.length - 1) {
        setState(() {
          _currentStepIndex++;
          _distanceTraveled = 0;
          _isLoading = true; 
        });
      } else {
        Navigator.pop(context, true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.clue.pathSteps.isEmpty) {
      return const Scaffold(body: Center(child: Text("Fehler: Keine Wegbeschreibung gefunden.")));
    }

    final currentStep = widget.clue.pathSteps[_currentStepIndex];
    final targetAngle = _directionToAngle[currentStep.direction] ?? 0;
    final progress = (_distanceTraveled / currentStep.distance).clamp(0.0, 1.0);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.clue.name ?? 'Schatzkarte'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue.shade900, Colors.black],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: _buildBody(currentStep, targetAngle, progress),
      ),
    );
  }

  // KORRIGIERT: Eigene Methode für den Body, um Fehlerzustände anzuzeigen.
  Widget _buildBody(PathStep currentStep, double targetAngle, double progress) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Text(
            _errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.redAccent, fontSize: 18),
          ),
        ),
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Spacer(flex: 2),
        _buildInstructionCard(currentStep),
        const Spacer(flex: 1),
        _buildCompass(targetAngle),
        const Spacer(flex: 2),
        _buildDistanceTracker(progress, currentStep.distance),
        const SizedBox(height: 60),
      ],
    );
  }

  Widget _buildInstructionCard(PathStep step) {
    return Card(
      color: Colors.black.withOpacity(0.3),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Text(
          "Schritt ${_currentStepIndex + 1}/${widget.clue.pathSteps.length}:\nGehe ${step.distance} Meter nach ${step.direction}",
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, color: Colors.white, height: 1.5),
        ),
      ),
    );
  }

  Widget _buildCompass(double targetAngle) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Transform.rotate(
          angle: ((_heading ?? 0) * (pi / 180) * -1),
          child: Image.asset(
            'assets/images/compass_rose.png',
            width: 300,
            height: 300,
            color: Colors.white.withOpacity(0.5),
          ),
        ),
        const Icon(Icons.keyboard_arrow_up_rounded, size: 60, color: Colors.redAccent),
        Transform.rotate(
          angle: (targetAngle * (pi / 180)),
          child: const Icon(Icons.keyboard_arrow_up_rounded, size: 80, color: Colors.amber),
        ),
      ],
    );
  }

  Widget _buildDistanceTracker(double progress, int totalDistance) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32.0),
      child: Column(
        children: [
          Text(
            '${_distanceTraveled.toStringAsFixed(0)} / $totalDistance Meter',
            style: const TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress,
            minHeight: 10,
            backgroundColor: Colors.white24,
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.greenAccent),
          ),
        ],
      ),
    );
  }
}
```

---
## lib/features/clue/statistics_screen.dart

```
// lib/features/clue/statistics_screen.dart

import 'package:flutter/material.dart';
import '../../core/services/clue_service.dart';
import '../../data/models/hunt.dart';
import '../../data/models/hunt_progress.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  final ClueService _clueService = ClueService();
  late Future<List<dynamic>> _dataFuture;

  @override
  void initState() {
    super.initState();
    _dataFuture = Future.wait([
      // =======================================================
      // KORREKTUR: Methode umbenannt
      // =======================================================
      _clueService.loadHuntProgressHistory(),
      _clueService.loadHunts(),
    ]);
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$hours:$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hall of Fame'),
      ),
      body: FutureBuilder<List<dynamic>>(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Fehler beim Laden der Akte: ${snapshot.error}'));
          }
          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text('Keine Daten gefunden.'));
          }

          final List<HuntProgress> progressHistory = snapshot.data![0];
          final List<Hunt> allHunts = snapshot.data![1];

          if (progressHistory.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Text(
                  'Du hast noch keine Missionen abgeschlossen. Deine Erfolge werden hier angezeigt.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontStyle: FontStyle.italic),
                ),
              ),
            );
          }

          final Map<String, List<HuntProgress>> groupedProgress = {};
          for (var progress in progressHistory) {
            groupedProgress.putIfAbsent(progress.huntName, () => []).add(progress);
          }
          
          return ListView(
            padding: const EdgeInsets.all(8.0),
            children: groupedProgress.entries.map((entry) {
              final huntName = entry.key;
              final progresses = entry.value;

              progresses.sort((a, b) => a.duration.compareTo(b.duration));
              final bestProgress = progresses.first;
              
              final Hunt? huntData = allHunts.firstWhere(
                (h) => h.name == huntName,
                orElse: () => Hunt(name: huntName),
              );

              return Card(
                elevation: 4,
                margin: const EdgeInsets.symmetric(vertical: 8.0),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        huntName,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const Divider(height: 24),
                      _buildStatRow(
                        icon: Icons.emoji_events,
                        label: 'Bestzeit',
                        value: _formatDuration(bestProgress.duration),
                        iconColor: Colors.amber,
                      ),
                      const SizedBox(height: 12),
                      _buildStatRow(
                        icon: Icons.error_outline,
                        label: 'Fehlversuche (beste Runde)',
                        value: bestProgress.failedAttempts.toString(),
                      ),
                       if (huntData?.targetTimeInMinutes != null) ...[
                        const SizedBox(height: 12),
                        _buildStatRow(
                          icon: Icons.timer_outlined,
                          label: 'Zielzeit',
                          value: '${huntData!.targetTimeInMinutes} Minuten',
                        ),
                       ],
                      const SizedBox(height: 12),
                       _buildStatRow(
                        icon: Icons.replay_outlined,
                        label: 'Absolvierte Missionen',
                        value: progresses.length.toString(),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }

  Widget _buildStatRow({required IconData icon, required String label, required String value, Color? iconColor}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, color: iconColor ?? Theme.of(context).colorScheme.primary, size: 22),
        const SizedBox(width: 16),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 16))),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ],
    );
  }
}
```

---
## lib/features/home/briefing_screen.dart

```
import 'dart:io';
import 'package:clue_master/data/models/hunt_progress.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart'; // NEUER IMPORT
import 'package:vibration/vibration.dart';
import '../../core/services/sound_service.dart';
import '../../data/models/hunt.dart';
import 'home_screen.dart';

class BriefingScreen extends StatefulWidget {
  final Hunt hunt;

  const BriefingScreen({super.key, required this.hunt});

  @override
  State<BriefingScreen> createState() => _BriefingScreenState();
}

class _BriefingScreenState extends State<BriefingScreen> {
  final SoundService _soundService = SoundService();

  void _acceptMission() {
    Vibration.vibrate(duration: 50);
    _soundService.playSound(SoundEffect.buttonClick);

    final huntProgress = HuntProgress(
      huntName: widget.hunt.name,
      collectedItemIds: Set<String>.from(widget.hunt.startingItemIds),
    );

    String? firstClueCode;
    if (widget.hunt.clues.isNotEmpty) {
      final upperCaseCodes = widget.hunt.clues.keys.map((k) => k.toUpperCase()).toList();
      final originalCodes = widget.hunt.clues.keys.toList();
      int index = upperCaseCodes.indexOf('STARTX');
      if (index == -1) {
        index = upperCaseCodes.indexOf('START');
      }
      if (index != -1) {
        firstClueCode = originalCodes[index];
      } else {
        firstClueCode = originalCodes.first;
      }
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
          // HIER WIRD DIE ROUTE BENANNT
          settings: const RouteSettings(name: HomeScreen.routeName),
          builder: (_) => HomeScreen(
                hunt: widget.hunt,
                huntProgress: huntProgress,
                codeToAnimate: firstClueCode,
              )),
    );
  }

  @override
  void dispose() {
    _soundService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (widget.hunt.briefingImageUrl != null)
            Image.file(
              File(widget.hunt.briefingImageUrl!.replaceFirst('file://', '')),
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.black,
                  child: const Center(
                      child: Icon(Icons.error_outline,
                          color: Colors.red, size: 50)),
                );
              },
            ),
          Container(
            color: Colors.black.withOpacity(0.7),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Spacer(flex: 2),
                  Text(
                    'Missions-Briefing',
                    style: TextStyle(
                      fontFamily: 'SpecialElite',
                      fontSize: 28,
                      color: Colors.amber.shade200,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const Divider(color: Colors.white30, height: 32),
                  Expanded(
                    flex: 5,
                    child: SingleChildScrollView(
                      // GEÄNDERT: Markdown anstelle von Text
                      child: MarkdownBody(
                        data: widget.hunt.briefingText ?? 'Kein Briefing verfügbar.',
                        styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
                          p: const TextStyle(
                            fontSize: 20,
                            color: Colors.white,
                            height: 1.5,
                          ),
                          textAlign: WrapAlignment.center,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(flex: 1),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      textStyle: const TextStyle(
                          fontSize: 18, fontFamily: 'SpecialElite'),
                    ),
                    onPressed: _acceptMission,
                    child: const Text('MISSION ANNEHMEN'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

---
## lib/features/home/home_screen.dart

```
// lib/features/home/home_screen.dart

import 'dart:async';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:clue_master/core/services/sound_service.dart';
import 'package:clue_master/features/shared/game_header.dart';
import 'package:clue_master/features/shared/qr_scanner_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart'; // NEUER IMPORT
import 'package:geolocator/geolocator.dart';
import 'package:pinput/pinput.dart';
import 'package:vibration/vibration.dart';

import '../../core/services/clue_service.dart';
import '../../data/models/clue.dart';
import '../../data/models/hunt.dart';
import '../../data/models/hunt_progress.dart';
import '../clue/clue_detail_screen.dart';
import '../../main.dart';

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}

class HomeScreen extends StatefulWidget {
  static const String routeName = '/home_screen';

  final Hunt hunt;
  final HuntProgress huntProgress;
  final String? codeToAnimate;

  const HomeScreen({
    super.key,
    required this.hunt,
    required this.huntProgress,
    this.codeToAnimate,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with RouteAware {
  final TextEditingController _codeController = TextEditingController();
  final FocusNode _codeFocusNode = FocusNode();
  final ClueService _clueService = ClueService();
  final SoundService _soundService = SoundService();

  late Hunt _currentHunt;
  late Map<String, String> _normalizedMap;
  bool _showError = false;
  bool _isBusy = false;

  late HuntProgress _huntProgress;
  Timer? _stopwatchTimer;
  Duration _elapsedDuration = Duration.zero;

  StreamSubscription<Position>? _positionStreamSubscription;
  Position? _lastPosition;

  @override
  void initState() {
    super.initState();
    _currentHunt = widget.hunt;
    _huntProgress = widget.huntProgress;

    _initializeClues();

    if (_huntProgress.startTime != null) {
      _startStopwatch();
      _startDistanceAndGeofenceTracking();
    }

    if (widget.codeToAnimate != null && widget.codeToAnimate!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _startCodeAnimation(widget.codeToAnimate!);
      });
    } else {
      _codeFocusNode.requestFocus();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final route = ModalRoute.of(context);
    if (route is PageRoute) {
      routeObserver.subscribe(this, route);
    }
  }

  @override
  void didPopNext() {
    if (!_isBusy) {
      _refreshHuntData();
    }
    _startStopwatch();
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    _codeController.dispose();
    _codeFocusNode.dispose();
    _soundService.dispose();
    _stopwatchTimer?.cancel();
    _positionStreamSubscription?.cancel();
    super.dispose();
  }

  void _initializeClues() {
    _normalizedMap = {
      for (var code in _currentHunt.clues.keys) code.toLowerCase(): code,
    };
  }

  Future<void> _refreshHuntData() async {
    final allHunts = await _clueService.loadHunts();
    if (!mounted) return;
    final updatedHunt = allHunts.firstWhere((h) => h.name == widget.hunt.name,
        orElse: () => _currentHunt);
    setState(() {
      _currentHunt = updatedHunt;
      _initializeClues();
    });
  }

  void _startStopwatch() {
    if (_huntProgress.startTime == null || _stopwatchTimer?.isActive == true) return;

    _stopwatchTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _elapsedDuration = _huntProgress.duration;
        });
      }
    });
  }

  void _stopStopwatch() {
    _stopwatchTimer?.cancel();
  }

  Future<void> _saveCurrentState() async {
    final allHunts = await _clueService.loadHunts();
    final index = allHunts.indexWhere((h) => h.name == _currentHunt.name);
    if (index != -1) {
      allHunts[index] = _currentHunt;
      await _clueService.saveHunts(allHunts);
    }

    final allProgress = await _clueService.loadOngoingProgress();
    allProgress[_huntProgress.huntName] = _huntProgress;
    await _clueService.saveOngoingProgress(allProgress);
  }

  Future<void> _startDistanceAndGeofenceTracking() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    if (permission == LocationPermission.deniedForever) return;

    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    );

    _positionStreamSubscription = Geolocator.getPositionStream(locationSettings: locationSettings).listen(
        (Position position) {
      if (!mounted) return;

      if (_lastPosition != null) {
        final distance = Geolocator.distanceBetween(
          _lastPosition!.latitude, _lastPosition!.longitude,
          position.latitude, position.longitude,
        );
        _huntProgress.distanceWalkedInMeters += distance;
      }
      _lastPosition = position;
      
      _checkGeofenceTriggers(position);
      _saveCurrentState();
    });
  }

  Future<void> _checkGeofenceTriggers(Position currentPosition) async {
    bool triggerFired = false;
    for (var trigger in _currentHunt.geofenceTriggers) {
      if (!trigger.hasBeenTriggered) {
        final distance = Geolocator.distanceBetween(
          currentPosition.latitude, currentPosition.longitude,
          trigger.latitude, trigger.longitude,
        );

        if (distance <= trigger.radius) {
          trigger.hasBeenTriggered = true;
          triggerFired = true;

          _soundService.playSound(SoundEffect.clueUnlocked);
          Vibration.vibrate(duration: 300);

          final triggerClue = Clue(
            code: trigger.id,
            type: 'text',
            content: trigger.message,
            description: 'Automatischer Hinweis (Geofence)',
            hasBeenViewed: true,
            solved: true,
            viewedTimestamp: DateTime.now(),
          );
          _currentHunt.clues[trigger.id] = triggerClue;

          String? rewardMessage;
          if (trigger.rewardItemId != null) {
            if (_huntProgress.collectedItemIds.add(trigger.rewardItemId!)) {
               final item = _currentHunt.items[trigger.rewardItemId!];
               final itemName = item?.name ?? 'unbekanntes Item';
               rewardMessage = 'Gegenstand erhalten: **$itemName**';
            }
          }

          if (mounted) {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Nachricht entdeckt!'),
                content: SingleChildScrollView(
                  // GEÄNDERT: Markdown anstelle von Column
                  child: MarkdownBody(
                    data: trigger.message + (rewardMessage != null ? '\n\n$rewardMessage' : ''),
                  ),
                ),
                actions: [ TextButton( onPressed: () => Navigator.of(context).pop(), child: const Text('OK'),), ],
              ),
            );
          }
        }
      }
    }
    if (triggerFired) {
      await _saveCurrentState();
    }
  }

  void _startCodeAnimation(String code) {
    setState(() {
      _isBusy = true;
      _showError = false;
      _codeController.clear();
    });

    int charIndex = 0;
    Timer.periodic(const Duration(milliseconds: 250), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (charIndex < code.length) {
        _soundService.playSound(SoundEffect.buttonClick);
        setState(() => _codeController.text += code[charIndex]);
        charIndex++;
      } else {
        timer.cancel();
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted) _processCode(code);
        });
      }
    });
  }

  void _submitManualCode() {
    if (_isBusy) return;
    Vibration.vibrate(duration: 50);
    _soundService.playSound(SoundEffect.buttonClick);
    _processCode(_codeController.text);
  }

  Future<void> _processCode(String code) async {
    if (!_isBusy) {
      setState(() => _isBusy = true);
    }

    final input = code.trim();
    if (input.isEmpty) {
      setState(() => _isBusy = false);
      return;
    }

    final norm = input.toLowerCase();

    if (_normalizedMap.containsKey(norm)) {
      if (_huntProgress.startTime == null) {
        setState(() {
          _huntProgress.startTime = DateTime.now();
          _startStopwatch();
          _startDistanceAndGeofenceTracking();
        });
      }

      if (!code.toUpperCase().contains('START')) {
        _soundService.playSound(SoundEffect.clueUnlocked);
      }
      final originalCode = _normalizedMap[norm]!;
      final clue = _currentHunt.clues[originalCode]!;

      if (!mounted) return;

      _stopStopwatch();
      await _saveCurrentState();

      final nextCodeFromClue = await Navigator.push<String>(
        context,
        MaterialPageRoute(
            builder: (_) => ClueDetailScreen(
                  hunt: _currentHunt,
                  clue: clue,
                  huntProgress: _huntProgress,
                )),
      );

      await _refreshHuntData();

      setState(() {
        _showError = false;
        _codeController.clear();
      });

      final nextCodeToProcess = nextCodeFromClue ?? clue.nextClueCode;
      if (nextCodeToProcess != null && nextCodeToProcess.isNotEmpty) {
        final previousClue = _currentHunt.clues[originalCode]!;
        if (previousClue.autoTriggerNextClue) {
          _startCodeAnimation(nextCodeToProcess);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('Nächster Code freigeschaltet: $nextCodeToProcess')),
          );
          _codeFocusNode.requestFocus();
          setState(() => _isBusy = false);
        }
      } else {
        _codeFocusNode.requestFocus();
        setState(() => _isBusy = false);
      }
    } else {
      _huntProgress.failedAttempts++;
      await _saveCurrentState();
      _soundService.playSound(SoundEffect.failure);
      Vibration.vibrate(pattern: [0, 200, 100, 200]);
      setState(() {
        _showError = true;
        _codeController.clear();
        _isBusy = false;
      });
      _codeFocusNode.requestFocus();
    }
  }

  Future<void> _scanAndSubmit() async {
    if (_isBusy) return;
    final code = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const QrScannerScreen()),
    );
    if (code != null && code.isNotEmpty) {
      _processCode(code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 56,
      height: 56,
      textStyle: const TextStyle(
          fontSize: 20,
          color: Colors.white,
          fontWeight: FontWeight.w600,
          fontFamily: 'SpecialElite'),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[800]!),
        borderRadius: BorderRadius.circular(8),
        color: _isBusy ? Colors.amber.withOpacity(0.1) : Colors.grey[900],
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: Colors.amber),
    );

    final errorPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: Colors.redAccent),
    );

    return Scaffold(
      appBar: GameHeader(
        hunt: _currentHunt,
        huntProgress: _huntProgress,
        elapsedTime: _elapsedDuration,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              const AutoSizeText(
                'Missions-Code eingeben:',
                style: TextStyle(fontSize: 24),
                maxLines: 1,
              ),
              const SizedBox(height: 24),
              Pinput(
                controller: _codeController,
                focusNode: _codeFocusNode,
                length: 6,
                keyboardType: TextInputType.text,
                inputFormatters: [
                  UpperCaseTextFormatter(),
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9]')),
                ],
                enabled: !_isBusy,
                onCompleted: (pin) => _submitManualCode(),
                onChanged: (_) {
                  if (_showError) setState(() => _showError = false);
                },
                defaultPinTheme: defaultPinTheme,
                focusedPinTheme: focusedPinTheme,
                errorPinTheme: errorPinTheme,
                forceErrorState: _showError,
              ),
              SizedBox(
                height: 40,
                child: _showError
                    ? const Center(
                        child: Text(
                          'CODE UNGÜLTIG',
                          style: TextStyle(
                              color: Colors.redAccent, fontSize: 16),
                        ),
                      )
                    : null,
              ),
              const Text('oder'),
              const SizedBox(height: 8),
              TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: Colors.amber[200]),
                onPressed: _isBusy ? null : _scanAndSubmit,
                icon: const Icon(Icons.qr_code_scanner),
                label: const Text('QR-Code scannen'),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
```

---
## lib/features/home/hunt_selection_screen.dart

```
// lib/features/home/hunt_selection_screen.dart

// ignore_for_file: use_build_context_synchronously

import 'package:auto_size_text/auto_size_text.dart';
import 'package:clue_master/data/models/hunt_progress.dart';
import 'package:flutter/material.dart';

import '../../core/services/clue_service.dart';
import '../../data/models/hunt.dart';
import 'home_screen.dart';
import '../admin/admin_login_screen.dart';
import 'briefing_screen.dart';
import '../clue/statistics_screen.dart';
import '../shared/about_screen.dart';

class HuntSelectionScreen extends StatefulWidget {
  const HuntSelectionScreen({super.key});

  @override
  State<HuntSelectionScreen> createState() => _HuntSelectionScreenState();
}

class _HuntSelectionScreenState extends State<HuntSelectionScreen> {
  final ClueService _clueService = ClueService();
  List<Hunt> _hunts = [];
  Map<String, HuntProgress> _ongoingProgress = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    final loadedHunts = await _clueService.loadHunts();
    final loadedProgress = await _clueService.loadOngoingProgress();
    if (mounted) {
      setState(() {
        _hunts = loadedHunts;
        _ongoingProgress = loadedProgress;
        _isLoading = false;
      });
    }
  }

  void _navigateToGame(Hunt hunt, HuntProgress progress) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: HomeScreen.routeName),
        builder: (_) {
          if (hunt.briefingText != null &&
              hunt.briefingText!.trim().isNotEmpty &&
              progress.startTime == null) {
            return BriefingScreen(hunt: hunt);
          } else {
            return HomeScreen(
              hunt: hunt,
              huntProgress: progress,
            );
          }
        },
      ),
    );
    _loadData();
  }

  void _selectHunt(Hunt hunt) async {
    final savedProgress = _ongoingProgress[hunt.name];

    if (savedProgress != null) {
      final choice = await showDialog<String>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Mission fortsetzen?'),
          content: const Text(
              'Du hast bei dieser Mission bereits Fortschritt erzielt. Möchtest du weiterspielen oder von vorne beginnen?'),
          actions: [
            // KORREKTUR 4: Icons hinzugefügt
            TextButton.icon(
              icon: const Icon(Icons.restart_alt),
              onPressed: () => Navigator.pop(context, 'reset'),
              label: const Text('Neu starten'),
              style: TextButton.styleFrom(foregroundColor: Colors.white70),
            ),
            TextButton.icon(
              icon: const Icon(Icons.flight_takeoff),
              onPressed: () => Navigator.pop(context, 'continue'),
              label: const Text('Fortsetzen'),
            ),
          ],
        ),
      );

      if (choice == 'reset') {
        _ongoingProgress.remove(hunt.name);
        await _clueService.saveOngoingProgress(_ongoingProgress);
        await _clueService.resetHuntProgress(hunt);
        final allHunts = await _clueService.loadHunts();
        final freshHunt = allHunts.firstWhere((h) => h.name == hunt.name);
        final newProgress = HuntProgress(
          huntName: freshHunt.name,
          collectedItemIds: Set<String>.from(freshHunt.startingItemIds),
        );
        _navigateToGame(freshHunt, newProgress);

      } else if (choice == 'continue') {
        _navigateToGame(hunt, savedProgress);
      }
    } else {
      final newProgress = HuntProgress(
        huntName: hunt.name,
        collectedItemIds: Set<String>.from(hunt.startingItemIds),
      );
      _navigateToGame(hunt, newProgress);
    }
  }

  Future<void> _importHunt() async {
    final result = await _clueService.importHunt();
    if (!mounted) return;

    if (result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Import abgebrochen.')),
      );
    } else if (result == "ERROR") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Fehler: Die Datei konnte nicht importiert werden.'),
            backgroundColor: Colors.red),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Die Mission "$result" wurde erfolgreich importiert.'),
            backgroundColor: Colors.green),
      );
      _loadData();
    }
  }

  void _navigateToAdmin() async {
    final refreshIsNeeded = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AdminLoginScreen()),
    );

    if (refreshIsNeeded == true && mounted) {
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const AutoSizeText(
          'MISSIONS',
          maxLines: 1,
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Liste neu laden',
            onPressed: () {
              _loadData();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Liste wurde aktualisiert.'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.emoji_events_outlined),
            tooltip: 'Meine Erfolge',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const StatisticsScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'Über diese App',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AboutScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.admin_panel_settings),
            tooltip: 'Admin-Bereich',
            onPressed: _navigateToAdmin,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _hunts.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      'Keine Missionen verfügbar. Bitte importiere eine .cluemaster Datei.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(8.0),
                  itemCount: _hunts.length,
                  itemBuilder: (context, index) {
                    final hunt = _hunts[index];
                    final hasProgress = _ongoingProgress.containsKey(hunt.name);

                    return Card(
                      clipBehavior: Clip.antiAlias,
                      margin: const EdgeInsets.symmetric(vertical: 6.0),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                        title: Text(hunt.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${hunt.clues.length} Stationen'),
                        trailing: Icon(
                          hasProgress ? Icons.replay_circle_filled_outlined : Icons.rocket_launch_outlined,
                          color: hasProgress ? Colors.greenAccent : Colors.amber,
                          size: 32,
                        ),
                        onTap: () => _selectHunt(hunt),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _importHunt,
        label: const Text('Mission importieren'),
        icon: const Icon(Icons.file_download),
      ),
    );
  }
}
```

---
## lib/features/home/splash_screen.dart

```
import 'package:flutter/material.dart';
import 'hunt_selection_screen.dart';
import '../../core/services/sound_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final SoundService _soundService = SoundService();

  // KORREKTUR: initState hinzugefügt, um den Sound direkt beim Start abzuspielen
  @override
  void initState() {
    super.initState();
    // Spielt den Sound ab, sobald der Bildschirm geladen wird
    _soundService.playSound(SoundEffect.appStart);
  }

  @override
  void dispose() {
    _soundService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: const AssetImage(
                'assets/images/20211205_FamilienfotomitdemBärtigen.jpg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withAlpha(102), // ca. 40% Abdunkelung
              BlendMode.darken,
            ),
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Spacer(flex: 5),
              const Text(
                'Papa Svens\nMissionControl',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  shadows: [
                    Shadow(
                      blurRadius: 10.0,
                      color: Colors.black,
                      offset: Offset(2.0, 2.0),
                    ),
                  ],
                ),
              ),
              const Spacer(flex: 5),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                  textStyle: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.bold),
                ),
                child: const Text('Mission starten!'),
                onPressed: () {
                  // Der Klick-Sound bleibt hier erhalten
                  _soundService.playSound(SoundEffect.buttonClick);
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const HuntSelectionScreen()),
                  );
                },
              ),
              const Spacer(flex: 1),
              const Text(
                '(C) Sven Kompe, 2025',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
```

---
## lib/features/inventory/inventory_screen.dart

```
// lib/features/inventory/inventory_screen.dart

import 'package:flutter/material.dart';
import '../../core/services/clue_service.dart';
import '../../data/models/hunt_progress.dart';
import '../../data/models/item.dart';
import '../../data/models/hunt.dart';
import 'item_detail_screen.dart';

// WICHTIG: In ein StatefulWidget umgewandelt, um Daten laden zu können.
class InventoryScreen extends StatefulWidget {
  final Hunt hunt;
  final HuntProgress huntProgress;

  const InventoryScreen({
    super.key,
    required this.hunt,
    required this.huntProgress,
  });

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final ClueService _clueService = ClueService();
  
  // Speichert ALLE Items (lokal + global)
  Map<String, Item> _allCollectableItems = {}; 
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAllItems();
  }

  // KORREKTUR: Diese Methode lädt jetzt BEIDE Item-Listen und kombiniert sie.
  Future<void> _loadAllItems() async {
    setState(() => _isLoading = true);

    // 1. Lade die globalen Items
    final globalItems = await _clueService.loadGlobalItems();
    
    // 2. Nimm die Items aus der aktuellen Mission
    final huntItems = widget.hunt.items;

    // 3. Kombiniere beide Listen in einer Map.
    // Die Map verhindert Duplikate, falls eine ID in beiden Listen vorkommen sollte.
    final allItemsMap = Map<String, Item>.from(huntItems);
    for (var gItem in globalItems) {
      allItemsMap.putIfAbsent(gItem.id, () => gItem);
    }

    if (mounted) {
      setState(() {
        _allCollectableItems = allItemsMap;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // KORREKTUR: Baut die Liste der gesammelten Items aus der kombinierten Map.
    final List<Item> collectedItems = widget.huntProgress.collectedItemIds
        .map((itemId) => _allCollectableItems[itemId]) // Sucht in der kombinierten Map
        .where((item) => item != null) // Filtert ungültige IDs heraus
        .cast<Item>()
        .toList();

    collectedItems.sort((a, b) => a.name.compareTo(b.name));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rucksack / Inventar'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : collectedItems.isEmpty
              ? _buildEmptyState()
              : _buildItemGrid(context, collectedItems),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.backpack_outlined, size: 80, color: Colors.white38),
            SizedBox(height: 16),
            Text(
              'Dein Rucksack ist noch leer.',
              style: TextStyle(fontSize: 20, color: Colors.white70),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8),
            Text(
              'Finde Gegenstände an Stationen oder auf deinem Weg. Sie könnten bei zukünftigen Rätseln entscheidend sein!',
              style: TextStyle(color: Colors.white54),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemGrid(BuildContext context, List<Item> items) {
    return GridView.builder(
      padding: const EdgeInsets.all(16.0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.8,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _buildItemTile(context, item);
      },
    );
  }

  Widget _buildItemTile(BuildContext context, Item item) {
    final isGlobal = item.itemCategory != ItemCategory.REGULAR;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ItemDetailScreen(item: item),
          ),
        );
      },
      child: Card(
        color: Colors.white.withOpacity(0.1),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Container(
                color: Colors.black.withOpacity(0.3),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  // KORREKTUR: Zeigt ein passendes Icon für Werkzeuge
                  child: Icon(
                    isGlobal ? Icons.construction : Icons.inventory_2_outlined,
                    size: 40,
                    color: Colors.amber[200],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                item.name,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
//weiter 
```

---
## lib/features/inventory/item_detail_screen.dart

```
// lib/features/inventory/item_detail_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import '../../data/models/item.dart';
import '../shared/media_widgets.dart';
import '../shared/widgets/flashlight_widget.dart';
import '../shared/widgets/info_item_widgets.dart';
import '../shared/widgets/caesar_cipher_widget.dart';

class ItemDetailScreen extends StatelessWidget {
  final Item item;

  const ItemDetailScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(item.name),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: _buildMediaWidgetForItem(item),
            ),
            const SizedBox(height: 24),
            if (item.description != null && item.description!.isNotEmpty) ...[
              _buildSectionHeader(context, 'Beschreibung'),
              const SizedBox(height: 8),
              Text(
                item.description!,
                style: const TextStyle(fontSize: 16, height: 1.4),
              ),
              const SizedBox(height: 24),
            ],
            if (item.examineText != null && item.examineText!.isNotEmpty) ...[
              _buildSectionHeader(context, 'Bei genauerer Betrachtung...'),
              const SizedBox(height: 8),
              Card(
                color: Colors.amber.withOpacity(0.15),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      const Icon(Icons.search, color: Colors.amber),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item.examineText!,
                          style: const TextStyle(fontStyle: FontStyle.italic),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Colors.amber,
            fontFamily: 'SpecialElite',
          ),
    );
  }

  /// Baut das Haupt-Widget für den Item-Inhalt, inklusive der globalen Werkzeuge.
  Widget _buildMediaWidgetForItem(Item item) {
    switch (item.itemCategory) {
      case ItemCategory.INTERACTIVE:
        // Prüft den 'content'-String für interaktive Widgets
        switch (item.content) {
          // KORRIGIERT: 'taschenlampe' zu 'flashlight' geändert, um mit der Definition übereinzustimmen
          case 'flashlight':
            return const FlashlightWidget();
          case 'caesar_cipher':
            return const CaesarCipherWidget();
          default:
            return Text('Unbekanntes interaktives Widget: ${item.content}');
        }
      case ItemCategory.INFO:
        // Prüft die 'id' für Info-Items
        switch (item.id) {
          // KORRIGIERT: 'morse_alphabet' zu 'info_morse_alphabet' geändert
          case 'info_morse_alphabet':
            return const MorseAlphabetWidget();
          default:
            return Text('Unbekanntes Info-Item: ${item.id}');
        }
      case ItemCategory.REGULAR:
      default:
        // Baut das Widget für normale Items (Bild, Text, etc.)
        switch (item.contentType) {
          case ItemContentType.text:
            return Text(item.content, style: const TextStyle(fontSize: 18), textAlign: TextAlign.center);
          
          case ItemContentType.image:
            return item.content.startsWith('file://')
                ? Image.file(File(item.content.replaceFirst('file://', '')))
                : Image.asset(item.content);
          
          case ItemContentType.audio:
            return AudioPlayerWidget(path: item.content);
          case ItemContentType.video:
            return VideoPlayerWidget(path: item.content);
          default:
            return Text('Unbekannter Item-Inhaltstyp: ${item.contentType}');
        }
    }
  }
}
```

---
## lib/features/shared/about_screen.dart

```
// lib/features/shared/about_screen.dart

import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Über diese App'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Center(
            child: Column(
              children: [
                Text(
                  'MissionControl',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'SpecialElite',
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Version 1.0.0',
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                ),
                SizedBox(height: 24),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: Text(
                    'Eine interaktive Schnitzeljagd-Plattform, entwickelt für Abenteuer und Rätselspaß.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 48),

          // --- Feature Liste ---
          _FeatureSection(
            title: 'App-Struktur & Allgemein',
            features: const [
              'Cross-Plattform: Entwickelt mit Flutter für Android & iOS.',
              'Offline-Fähigkeit: Vollständig ohne Internetverbindung spielbar.',
              'Lokale Speicherung: Alle Missionen und Spielstände werden als JSON-Dateien auf dem Gerät gespeichert.',
              'Sound-Engine: Dedizierter Service für kontextbezogene Soundeffekte (Erfolg, Fehler, Klick etc.).',
              'Haptisches Feedback: Nutzung des Vibrationsmotors für wichtige Interaktionen.',
              'Theming-Engine: Missionen können mit einer eigenen Primärfarbe und Schriftart gestaltet werden.',
              'Splash Screen: Atmosphärischer Startbildschirm je Mission, anpassbar.',
            ],
          ),
          _FeatureSection(
            title: 'Features für Spieler',
            children: [
              _FeatureSubSection(
                title: 'Missions-Handling',
                features: const [
                  'Missionsauswahl: Übersichtlicher Startbildschirm mit allen verfügbaren Missionen.',
                  'Spielstand-Management: Option, eine begonnene Mission fortzusetzen oder komplett neu zu starten.',
                  'Missions-Briefing: Immersiver Einführungsbildschirm mit Story und Bild vor Missionsstart.',
                  'Fortschritts-Logbuch: Alle besuchten Stationen werden in einer Liste gespeichert und können erneut aufgerufen werden.',
                  'Game-Header (HUD): Ständige Anzeige von Missions-Namen, Timer, Stations-Fortschritt und Schnellzugriff auf Inventar & Menü.',
                ],
              ),
              _FeatureSubSection(
                title: 'Gameplay & Interaktion',
                features: const [
                  'Code-Eingabe: Zentrales Eingabefeld für 6-stellige alphanumerische Codes.',
                  'QR-Code-Scanner: Integrierte Funktion zum Scannen von QR-Codes als Alternative zur manuellen Eingabe.',
                  'Automatische Code-Eingabe: Nach dem Lösen bestimmter Rätsel kann der nächste Code animiert und automatisch eingegeben werden.',
                ],
              ),
              _FeatureSubSection(
                title: 'Stations-Inhalte & Effekte',
                features: const [
                  'Multimedia-Hinweise: Text (Markdown), Bild, Audio, Video.',
                  'Kryptische Texteffekte: Morsecode (mit Ton), Rückwärts, Ohne Vokale, Spiegel-Wörter.',
                  'Interaktive Bildeffekte: Puzzle, Farben invertieren, Schwarz-Weiß.',
                ],
              ),
              _FeatureSubSection(
                title: 'Rätseltypen & Herausforderungen',
                features: const [
                  'Text-Rätsel: Klassische Frage mit einer Texteingabe als Antwort.',
                  'Multiple-Choice-Rätsel: Frage mit bis zu vier vorgegebenen Antwortmöglichkeiten.',
                  'GPS-Rätsel: Spieler muss einen realen Ort finden, mit Kompass und Live-Distanzanzeige.',
                  'Muster-Rätsel: Spieler muss auf einem 3x3-Gitter ein Muster korrekt nachzeichnen.',
                  'Entscheidungs-Rätsel: Ermöglicht Story-Verzweigungen durch Auswahl aus mehreren Wegen.',
                  'Gestaffeltes Hilfesystem: Nach 2 und 4 Fehlversuchen können optional Hilfetexte angefordert werden.',
                ],
              ),
              _FeatureSubSection(
                title: 'Inventar & Werkzeuge ("Rucksack")',
                features: const [
                  'Gegenstände sammeln: Spieler erhalten Items als Belohnung für Rätsel oder durch Geofences.',
                  'Inventar-Ansicht: Alle gesammelten Gegenstände werden im "Rucksack" angezeigt.',
                  'Bedingungs-Items: Bestimmte Stationen können den Besitz eines Items voraussetzen.',
                  'Globale Werkzeuge: Taschenlampe, Caesar-Verschlüsselung, Morse-Alphabet.',
                ],
              ),
              _FeatureSubSection(
                title: 'Spielabschluss',
                features: const [
                  'Erfolgsbildschirm: Spezieller Bildschirm nach Abschluss der finalen Station mit Konfetti-Effekt.',
                  'Detaillierte Auswertung: Anzeige von benötigter Zeit, Fehlversuchen, genutzten Hinweisen und Gesamt-Score.',
                  '"Hall of Fame": Eine persistente Statistik-Seite, die die Bestleistungen für alle abgeschlossenen Missionen anzeigt.',
                ],
              ),
            ],
          ),
          _FeatureSection(
            title: 'Features für Administratoren',
            children: [
              _FeatureSubSection(
                title: 'Sicherheit & Zugang',
                features: const [
                  'Passwortgeschützter Bereich: Sicherer Zugang zum gesamten Editor.',
                  'Biometrischer Login: Login per Fingerabdruck oder Gesichtserkennung.',
                  'Passwort-Management: Das Admin-Passwort kann geändert werden.',
                  'Backup-Passwort: Tägliches, dynamisches Notfall-Passwort.',
                ],
              ),
              _FeatureSubSection(
                title: 'Missions-Management',
                features: const [
                  'CRUD-Operationen: Missionen können direkt in der App erstellt, bearbeitet und gelöscht werden.',
                  'Import / Export: Missionen können als .cluemaster-Datei (inkl. aller Medien) exportiert und geteilt werden.',
                  'KI-Missions-Generator: Nutzt die Gemini API zur Erstellung von Spielinhalten auf Basis von Stichworten.',
                ],
              ),
              _FeatureSubSection(
                title: 'Stations-Editor ("Mission Planner")',
                features: const [
                  'Visueller Flow-Chart: Grafische Oberfläche zur Visualisierung der Stations-Verknüpfungen.',
                  'Flow-Analyse: Erkennt automatisch logische Fehler wie Sackgassen, unerreichbare Stationen oder Zyklen.',
                  'Umfassender Stations-Editor: Freie Wahl des Medientyps, direkter Medien-Upload, Konfiguration aller Rätseltypen etc.',
                  'Stationen können einfach dupliziert werden.',
                ],
              ),
              _FeatureSubSection(
                title: 'Item- & Geofence-Management',
                features: const [
                  'Item-Editor: Erstellen und Verwalten von missions-spezifischen Gegenständen.',
                  'Globale Werkzeugkiste: Editor zum Hinzufügen von globalen, wiederverwendbaren Werkzeugen.',
                  'Start-Ausrüstung: Festlegen, welche Items ein Spieler zu Beginn einer Mission besitzt.',
                  'Geofence-Editor: Erstellen und Verwalten von ortsbasierten Auslösern (GPS-Zonen).',
                ],
              ),
            ],
          ),
          
          const SizedBox(height: 40),
          const Center(
            child: Text(
              '(C) 2025 by Sven Kompe',
              style: TextStyle(fontSize: 14, color: Colors.white54),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _FeatureSection extends StatelessWidget {
  final String title;
  final List<String>? features;
  final List<Widget>? children;

  const _FeatureSection({
    required this.title,
    this.features,
    this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ExpansionTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        childrenPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: children ?? (features?.map((text) => _FeatureText(text)).toList() ?? []),
      ),
    );
  }
}

class _FeatureSubSection extends StatelessWidget {
  final String title;
  final List<String> features;

  const _FeatureSubSection({required this.title, required this.features});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
          const SizedBox(height: 4),
          ...features.map((text) => _FeatureText(text)),
        ],
      ),
    );
  }
}


class _FeatureText extends StatelessWidget {
  final String text;
  const _FeatureText(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• ', style: TextStyle(fontSize: 12, color: Colors.white54)),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 12, color: Colors.white70, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}
```

---
## lib/features/shared/game_header.dart

```
// lib/features/shared/game_header.dart

import 'package:clue_master/core/services/sound_service.dart';
import 'package:flutter/material.dart';

import 'package:clue_master/features/home/home_screen.dart';
import 'package:clue_master/features/clue/clue_list_screen.dart';


import '../../data/models/hunt.dart';
import '../../data/models/hunt_progress.dart';
import '../inventory/inventory_screen.dart';
import 'notebook_screen.dart';

class GameHeader extends StatelessWidget implements PreferredSizeWidget {
  final Hunt hunt;
  final HuntProgress huntProgress;
  final Duration elapsedTime;
  
  // HINZUGEFÜGT: Callback, um die Skip-Funktion auszulösen
  final VoidCallback? onSkipRiddle;

  const GameHeader({
    super.key,
    required this.hunt,
    required this.huntProgress,
    required this.elapsedTime,
    this.onSkipRiddle, // HINZUGEFÜGT
  });

  @override
  Widget build(BuildContext context) {
    final soundService = SoundService();
    final totalClues = hunt.clues.length;
    final viewedClues = hunt.clues.values.where((c) => c.hasBeenViewed).length;
    final int itemCount = huntProgress.collectedItemIds.length;
    final String formattedTime =
        '${elapsedTime.inHours.toString().padLeft(2, '0')}:${(elapsedTime.inMinutes % 60).toString().padLeft(2, '0')}:${(elapsedTime.inSeconds % 60).toString().padLeft(2, '0')}';
    
    final double progressValue = totalClues > 0 ? viewedClues / totalClues : 0.0;

    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.black.withOpacity(0.8),
      elevation: 0,
      flexibleSpace: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: double.infinity,
                alignment: Alignment.center,
                child: Text(
                  hunt.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16, 
                    fontWeight: FontWeight.bold,
                    fontFamily: 'SpecialElite',
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 8),

              LinearProgressIndicator(
                value: progressValue,
                backgroundColor: Colors.grey[800],
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.amber),
                minHeight: 2,
              ),
              const SizedBox(height: 8),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildStatusElement(
                    icon: Icons.timer_outlined,
                    text: formattedTime,
                  ),
                  _buildStatusElement(
                    icon: Icons.flag_outlined,
                    text: '$viewedClues / $totalClues',
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildNotebookButton(context, soundService),
                      _buildInventoryButton(context, itemCount, soundService),
                      _buildMenuButton(context, soundService),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusElement({required IconData icon, required String text}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white70, size: 16),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.white,
            fontFamily: 'SpecialElite',
          ),
        ),
      ],
    );
  }
  
  Widget _buildNotebookButton(BuildContext context, SoundService soundService) {
    return IconButton(
      icon: const Icon(Icons.edit_note_outlined),
      tooltip: 'Notizbuch',
      onPressed: () {
        soundService.playSound(SoundEffect.buttonClick);
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => NotebookScreen(
              huntProgress: huntProgress,
            ),
          ),
        );
      },
    );
  }

  Widget _buildInventoryButton(BuildContext context, int itemCount, SoundService soundService) {
     return Badge(
      label: Text(itemCount.toString()),
      isLabelVisible: itemCount > 0,
      backgroundColor: Colors.blueAccent,
      textColor: Colors.white,
      smallSize: 10,
      offset: const Offset(2, -4),
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: IconButton(
        icon: const Icon(Icons.backpack_outlined),
        tooltip: 'Rucksack / Inventar',
        onPressed: () {
          soundService.playSound(SoundEffect.buttonClick);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => InventoryScreen(
                hunt: hunt,
                huntProgress: huntProgress,
              ),
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildMenuButton(BuildContext context, SoundService soundService) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.menu),
      onSelected: (value) {
        soundService.playSound(SoundEffect.buttonClick);
        if (value == 'code_entry') {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              settings: const RouteSettings(name: HomeScreen.routeName),
              builder: (context) => HomeScreen(
                hunt: hunt,
                huntProgress: huntProgress,
              ),
            ),
            (Route<dynamic> route) => route.isFirst,
          );
        } else if (value == 'list') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ClueListScreen(
                hunt: hunt,
                huntProgress: huntProgress,
              ),
            ),
          );
        // HINZUGEFÜGT: Löst den Callback aus, wenn der Spieler "Überspringen" wählt
        } else if (value == 'skip_riddle') {
          onSkipRiddle?.call();
        }
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
        const PopupMenuItem<String>(
          value: 'code_entry',
          child: ListTile(
            leading: Icon(Icons.pin_outlined),
            title: Text('Code eingeben'),
          ),
        ),
        const PopupMenuItem<String>(
          value: 'list',
          child: ListTile(
            leading: Icon(Icons.list_alt_outlined),
            title: Text('Logbuch'),
          ),
        ),
        // HINZUGEFÜGT: Zeigt den Menüpunkt nur an, wenn er in den Settings aktiviert ist
        if (hunt.allowRiddleSkips && onSkipRiddle != null) ...[
          const PopupMenuDivider(),
          const PopupMenuItem<String>(
            value: 'skip_riddle',
            child: ListTile(
              leading: Icon(Icons.next_plan_outlined, color: Colors.orangeAccent),
              title: Text('Rätsel überspringen'),
            ),
          ),
        ],
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(100.0);
}
```

---
## lib/features/shared/media_widgets.dart

```
// lib/features/shared/media_widgets.dart

import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:clue_master/data/models/clue.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:just_audio/just_audio.dart';
import 'package:video_player/video_player.dart';

Widget buildMediaWidgetForClue({required Clue clue}) {
  Widget mediaWidget;
  switch (clue.type) {
    // ============================================================
    // ÄNDERUNG: Die Logik für Text-Hinweise wurde komplett überarbeitet.
    // ============================================================
    case 'text':
      // Das Widget für Text-Hinweise ist jetzt eine eigene Spalte.
      mediaWidget = Column(
        children: [
          // 1. Der "Inhalt" wird immer als normaler, unverschlüsselter Text angezeigt.
          Text(
            clue.content,
            style: const TextStyle(fontSize: 18),
            textAlign: TextAlign.center,
          ),
          // 2. Nur wenn eine "Beschreibung" existiert, wird diese als zweiter Teil angezeigt.
          if (clue.description != null && clue.description!.isNotEmpty) ...[
            const SizedBox(height: 24),
            const Divider(thickness: 1, color: Colors.white24),
            const SizedBox(height: 24),
            // 3. Der Texteffekt wird jetzt auf die "Beschreibung" angewendet.
            //    Die Schriftart ist nicht mehr kursiv.
            MorseCodeWidget(text: clue.description!, effect: clue.textEffect),
          ]
        ],
      );
      // Für Text-Hinweise geben wir das Widget direkt zurück, da es seine eigene Struktur hat.
      return mediaWidget;

    case 'image':
      final image = clue.content.startsWith('file://')
          ? Image.file(File(clue.content.replaceFirst('file://', '')))
          : Image.asset(clue.content);

      switch (clue.imageEffect) {
        case ImageEffect.BLACK_AND_WHITE:
          mediaWidget = ColorFiltered(
            colorFilter: const ColorFilter.matrix([
              0.2126, 0.7152, 0.0722, 0, 0,
              0.2126, 0.7152, 0.0722, 0, 0,
              0.2126, 0.7152, 0.0722, 0, 0,
              0,      0,      0,      1, 0,
            ]),
            child: image,
          );
          break;
        case ImageEffect.INVERT_COLORS:
          mediaWidget = ColorFiltered(
            colorFilter: const ColorFilter.matrix([
              -1, 0,  0,  0, 255,
               0,-1,  0,  0, 255,
               0, 0, -1,  0, 255,
               0, 0,  0,  1, 0,
            ]),
            child: image,
          );
          break;
        case ImageEffect.PUZZLE:
          mediaWidget = ImagePuzzleWidget(imagePath: clue.content);
          break;
        case ImageEffect.NONE:
        default:
          mediaWidget = image;
      }
      break;
    case 'audio':
      mediaWidget = AudioPlayerWidget(path: clue.content);
      break;
    case 'video':
      mediaWidget = VideoPlayerWidget(path: clue.content);
      break;
    default:
      mediaWidget = const Center(child: Text('Unbekannter Inhaltstyp'));
  }

  // Diese äußere Spalte wird jetzt nur noch für Bild, Audio und Video verwendet,
  // um deren optionale (kursiv formatierte) Beschreibung anzuzeigen.
  return Column(
    children: [
      mediaWidget,
      if (clue.description != null && clue.description!.isNotEmpty) ...[
        const SizedBox(height: 12),
        Text(clue.description!,
            style:
                const TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
            textAlign: TextAlign.center),
      ],
    ],
  );
}

// ============================================================
// STARK ÜBERARBEITET: MorseCodeWidget ist jetzt interaktiv
// ============================================================
class MorseCodeWidget extends StatefulWidget {
  final String text;
  final TextEffect effect;

  const MorseCodeWidget({
    super.key,
    required this.text,
    this.effect = TextEffect.NONE,
  });

  @override
  State<MorseCodeWidget> createState() => _MorseCodeWidgetState();
}

class _MorseCodeWidgetState extends State<MorseCodeWidget> {
  final AudioPlayer _dotPlayer = AudioPlayer();
  final AudioPlayer _dashPlayer = AudioPlayer();
  bool _isPlaying = false;

  static const Map<String, String> _morseCodeMap = {
    'A': '.-', 'B': '-...', 'C': '-.-.', 'D': '-..', 'E': '.', 'F': '..-.',
    'G': '--.', 'H': '....', 'I': '..', 'J': '.---', 'K': '-.-', 'L': '.-..',
    'M': '--', 'N': '-.', 'O': '---', 'P': '.--.', 'Q': '--.-', 'R': '.-.',
    'S': '...', 'T': '-', 'U': '..-', 'V': '...-', 'W': '.--', 'X': '-..-',
    'Y': '-.--', 'Z': '--..', '1': '.----', '2': '..---', '3': '...--',
    '4': '....-', '5': '.....', '6': '-....', '7': '--...', '8': '---..',
    '9': '----.', '0': '-----', ' ': '/'
  };

  @override
  void initState() {
    super.initState();
    _dotPlayer.setAsset('assets/audio/dot.mp3');
    _dashPlayer.setAsset('assets/audio/dash.mp3');
  }

  @override
  void dispose() {
    _dotPlayer.dispose();
    _dashPlayer.dispose();
    super.dispose();
  }

  String _applyEffect(String content, TextEffect effect) {
    switch (effect) {
      case TextEffect.MORSE_CODE:
        return _toMorseCode(content);
      case TextEffect.REVERSE:
        return content.split('').reversed.join('');
      case TextEffect.NO_VOWELS:
        return content.replaceAll(RegExp(r'[aeiouAEIOU]'), '');
      case TextEffect.MIRROR_WORDS:
        return content.split(' ').map((word) => word.split('').reversed.join('')).join(' ');
      case TextEffect.NONE:
      default:
        return content;
    }
  }

  String _toMorseCode(String input) {
    return input
        .toUpperCase()
        .split('')
        .map((char) => _morseCodeMap[char] ?? '')
        .join(' ');
  }

  Future<void> _playMorseSequence() async {
    if (_isPlaying) return;
    setState(() => _isPlaying = true);

    final morseString = _toMorseCode(widget.text);

    for (final char in morseString.split('')) {
      if (!mounted) break;
      switch (char) {
        case '.':
          await _dotPlayer.seek(Duration.zero);
          await _dotPlayer.play();
          await Future.delayed(const Duration(milliseconds: 200));
          break;
        case '-':
          await _dashPlayer.seek(Duration.zero);
          await _dashPlayer.play();
          await Future.delayed(const Duration(milliseconds: 400));
          break;
        case ' ':
          await Future.delayed(const Duration(milliseconds: 200));
          break;
        case '/':
          await Future.delayed(const Duration(milliseconds: 400));
          break;
      }
    }
    if (mounted) {
      setState(() => _isPlaying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayText = _applyEffect(widget.text, widget.effect);
    final isMorse = widget.effect == TextEffect.MORSE_CODE;

    return Column(
      children: [
        Text(
          displayText,
          style: TextStyle(
            fontSize: isMorse ? 24 : 18,
            fontFamily: isMorse ? 'SpecialElite' : null,
          ),
          textAlign: TextAlign.center,
        ),
        if (isMorse) ...[
          const SizedBox(height: 16),
          IconButton(
            icon: Icon(_isPlaying ? Icons.stop_circle_outlined : Icons.play_circle_outline, size: 40),
            color: Colors.amber,
            onPressed: _isPlaying ? null : _playMorseSequence,
          ),
        ]
      ],
    );
  }
}

// ... (Rest der Datei: ImagePuzzleWidget, AudioPlayerWidget, VideoPlayerWidget bleiben unverändert)
class ImagePuzzleWidget extends StatefulWidget {
  final String imagePath;
  const ImagePuzzleWidget({super.key, required this.imagePath});

  @override
  State<ImagePuzzleWidget> createState() => _ImagePuzzleWidgetState();
}

class _ImagePuzzleWidgetState extends State<ImagePuzzleWidget> {
  List<Uint8List>? _puzzlePieces;
  int? _selectedPieceIndex;

  @override
  void initState() {
    super.initState();
    _createPuzzle();
  }

  Future<void> _createPuzzle() async {
    Uint8List imageBytes;
    if (widget.imagePath.startsWith('file://')) {
      imageBytes =
          await File(widget.imagePath.replaceFirst('file://', '')).readAsBytes();
    } else {
      final byteData = await rootBundle.load(widget.imagePath);
      imageBytes = byteData.buffer.asUint8List();
    }

    final originalImage = img.decodeImage(imageBytes);
    if (originalImage == null) return;

    final pieceWidth = originalImage.width ~/ 3;
    final pieceHeight = originalImage.height ~/ 3;
    final pieces = <Uint8List>[];
    for (int y = 0; y < 3; y++) {
      for (int x = 0; x < 3; x++) {
        final piece = img.copyCrop(originalImage,
            x: x * pieceWidth, y: y * pieceHeight, width: pieceWidth, height: pieceHeight);
        pieces.add(Uint8List.fromList(img.encodePng(piece)));
      }
    }

    pieces.shuffle(Random());

    setState(() {
      _puzzlePieces = pieces;
    });
  }

  void _onPieceTap(int index) {
    setState(() {
      if (_selectedPieceIndex == null) {
        _selectedPieceIndex = index;
      } else {
        final temp = _puzzlePieces![_selectedPieceIndex!];
        _puzzlePieces![_selectedPieceIndex!] = _puzzlePieces![index];
        _puzzlePieces![index] = temp;
        _selectedPieceIndex = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_puzzlePieces == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        AspectRatio(
          aspectRatio: 1.0,
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
            ),
            itemCount: 9,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () => _onPieceTap(index),
                child: Container(
                  decoration: BoxDecoration(
                    border: _selectedPieceIndex == index
                        ? Border.all(color: Colors.amber, width: 4)
                        : null,
                  ),
                  child: Image.memory(_puzzlePieces![index], fit: BoxFit.cover),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          'Tippe zwei Teile an, um sie zu tauschen.',
          style: TextStyle(fontStyle: FontStyle.italic),
        ),
      ],
    );
  }
}

class AudioPlayerWidget extends StatefulWidget {
  final String path;
  const AudioPlayerWidget({super.key, required this.path});

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  final _player = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    try {
      if (widget.path.startsWith('file://')) {
        final filePath = widget.path.replaceFirst('file://', '');
        await _player.setFilePath(filePath);
      } else {
        await _player.setAsset(widget.path);
      }
    } catch (e) {
      debugPrint("Fehler beim Laden der Audio-Datei: $e");
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.audiotrack, size: 120, color: Colors.amber),
        const SizedBox(height: 24),
        StreamBuilder<PlayerState>(
          stream: _player.playerStateStream,
          builder: (context, snapshot) {
            final playerState = snapshot.data;
            final processingState = playerState?.processingState;
            final playing = playerState?.playing;

            if (processingState == ProcessingState.loading ||
                processingState == ProcessingState.buffering) {
              return const CircularProgressIndicator();
            } else if (playing != true) {
              return IconButton(
                icon: const Icon(Icons.play_circle_fill, size: 80),
                color: Colors.amber,
                onPressed: _player.play,
              );
            } else if (processingState != ProcessingState.completed) {
              return IconButton(
                icon: const Icon(Icons.pause_circle_filled, size: 80),
                color: Colors.amber,
                onPressed: _player.pause,
              );
            } else {
              return IconButton(
                icon: const Icon(Icons.replay_circle_filled, size: 80),
                color: Colors.amber,
                onPressed: () => _player.seek(Duration.zero),
              );
            }
          },
        ),
        const SizedBox(height: 8),
        const Text("Audio-Hinweis abspielen"),
      ],
    );
  }
}

class VideoPlayerWidget extends StatefulWidget {
  final String path;
  const VideoPlayerWidget({super.key, required this.path});

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late VideoPlayerController _controller;
  late Future<void> _initializeVideoPlayerFuture;

  @override
  void initState() {
    super.initState();
    final videoFile = File(widget.path.replaceFirst('file://', ''));
    _controller = VideoPlayerController.file(videoFile);
    _initializeVideoPlayerFuture = _controller.initialize();
    _controller.setLooping(false);
    _controller.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Center(
          child: FutureBuilder(
            future: _initializeVideoPlayerFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.done) {
                return Container(
                  constraints: const BoxConstraints(maxHeight: 400),
                  child: AspectRatio(
                    aspectRatio: _controller.value.aspectRatio,
                    child: VideoPlayer(_controller),
                  ),
                );
              } else {
                return const Center(child: CircularProgressIndicator());
              }
            },
          ),
        ),
        const SizedBox(height: 24),
        FloatingActionButton(
          backgroundColor: Colors.amber,
          foregroundColor: Colors.black,
          onPressed: () {
            setState(() {
              if (_controller.value.position >= _controller.value.duration) {
                _controller.seekTo(Duration.zero);
                _controller.play();
              } else if (_controller.value.isPlaying) {
                _controller.pause();
              } else {
                _controller.play();
              }
            });
          },
          child: Icon(
            _controller.value.position >= _controller.value.duration
                ? Icons.replay
                : _controller.value.isPlaying
                    ? Icons.pause
                    : Icons.play_arrow,
          ),
        ),
      ],
    );
  }
}
```

---
## lib/features/shared/notebook_screen.dart

```
// lib/features/shared/notebook_screen.dart

import 'dart:async';
import 'package:flutter/material.dart';
import '../../core/services/clue_service.dart';
import '../../data/models/hunt_progress.dart';

class NotebookScreen extends StatefulWidget {
  final HuntProgress huntProgress;

  const NotebookScreen({super.key, required this.huntProgress});

  @override
  State<NotebookScreen> createState() => _NotebookScreenState();
}

class _NotebookScreenState extends State<NotebookScreen> {
  final _textController = TextEditingController();
  final _clueService = ClueService();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    // Füllt das Textfeld mit dem gespeicherten Inhalt.
    _textController.text = widget.huntProgress.notebookContent;

    // Startet den Listener für das automatische Speichern.
    _textController.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _debounce?.cancel(); // Wichtig: Timer beim Verlassen aufräumen
    _textController.removeListener(_onTextChanged);
    _textController.dispose();
    super.dispose();
  }

  /// Wird bei jeder Textänderung aufgerufen.
  void _onTextChanged() {
    // Wenn ein Timer bereits läuft, wird er abgebrochen.
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    // Startet einen neuen Timer. Die Speicherung erfolgt erst, wenn der
    // Benutzer 1.5 Sekunden lang nicht mehr getippt hat.
    _debounce = Timer(const Duration(milliseconds: 1500), () {
      _saveNote();
    });
  }

  /// Speichert den aktuellen Notizbuch-Inhalt.
  Future<void> _saveNote() async {
    if (!mounted) return;

    widget.huntProgress.notebookContent = _textController.text;

    // Lade alle laufenden Spielstände
    final allProgress = await _clueService.loadOngoingProgress();
    // Aktualisiere den für diese Mission
    allProgress[widget.huntProgress.huntName] = widget.huntProgress;
    // Speichere alle zurück
    await _clueService.saveOngoingProgress(allProgress);
    
    // Kurzes Feedback für den Spieler
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Notiz gespeichert.'),
          duration: Duration(seconds: 1),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mein Notizbuch'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: TextField(
          controller: _textController,
          maxLines: null, // Erlaubt unbegrenzte Zeilen
          expands: true, // Füllt den gesamten verfügbaren Platz
          decoration: const InputDecoration(
            hintText: 'Hier kannst du deine Gedanken und Hinweise notieren...',
            border: InputBorder.none, // Kein sichtbarer Rand
          ),
          style: const TextStyle(fontSize: 16, height: 1.5),
        ),
      ),
    );
  }
}
```

---
## lib/features/shared/qr_scanner_screen.dart

```
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

// Wir wandeln das Widget in ein "StatefulWidget" um, damit es sich einen Zustand merken kann.
class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  // Diese Variable ist unser "Gedächtnis". Am Anfang ist sie `false`.
  bool _isScanCompleted = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('QR-Code scannen')),
      body: MobileScanner(
        onDetect: (capture) {
          // Wir prüfen, ob wir nicht schon einen Code gescannt haben.
          if (!_isScanCompleted) {
            final List<Barcode> barcodes = capture.barcodes;
            if (barcodes.isNotEmpty) {
              final String? code = barcodes.first.rawValue;
              if (code != null && code.isNotEmpty) {
                // WICHTIG: Wir setzen die Variable sofort auf `true`.
                // Damit wird jeder weitere Scan in dieser Sitzung ignoriert.
                setState(() {
                  _isScanCompleted = true;
                });
                
                // Jetzt geben wir den Code sicher nur ein einziges Mal zurück.
                Navigator.pop(context, code);
              }
            }
          }
        },
      ),
    );
  }
}
```

---
## lib/features/shared/widgets/caesar_cipher_widget.dart

```
// lib/features/shared/widgets/caesar_cipher_widget.dart

import 'package:flutter/material.dart';

class CaesarCipherWidget extends StatefulWidget {
  const CaesarCipherWidget({super.key});

  @override
  State<CaesarCipherWidget> createState() => _CaesarCipherWidgetState();
}

class _CaesarCipherWidgetState extends State<CaesarCipherWidget> {
  final _textController = TextEditingController();
  int _shift = 3; // Standard-Verschiebung
  String _outputText = '';
  bool _isEncrypting = true; // Modus: Verschlüsseln oder Entschlüsseln

  final String _alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';

  void _updateOutput() {
    final inputText = _textController.text.toUpperCase();
    String result = '';
    final currentShift = _isEncrypting ? _shift : -_shift;

    for (int i = 0; i < inputText.length; i++) {
      final char = inputText[i];
      final index = _alphabet.indexOf(char);
      if (index != -1) {
        // Modulo-Operation, die auch negative Ergebnisse korrekt behandelt
        final newIndex = (index + currentShift) % 26;
        result += _alphabet[newIndex < 0 ? newIndex + 26 : newIndex];
      } else {
        result += char; // Zeichen, die nicht im Alphabet sind, bleiben unverändert
      }
    }
    setState(() {
      _outputText = result;
    });
  }

  void _changeShift(int delta) {
    setState(() {
      _shift = (_shift + delta);
      if (_shift > 25) _shift = 0;
      if (_shift < 0) _shift = 25;
      _updateOutput();
    });
  }

  @override
  void initState() {
    super.initState();
    _textController.addListener(_updateOutput);
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.sync_lock_outlined, color: Colors.amber),
              SizedBox(width: 8),
              Text(
                'Caesar-Verschlüsselung',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const Divider(height: 24),
          _buildShiftSelector(),
          const SizedBox(height: 16),
          _buildAlphabetVisualizer(), // NEU: Visuelle Hilfe
          const SizedBox(height: 16),
          TextField(
            controller: _textController,
            decoration: InputDecoration(
              labelText: _isEncrypting ? 'Klartext eingeben' : 'Geheimtext eingeben',
              hintText: '...',
            ),
          ),
          const SizedBox(height: 16),
          const Icon(Icons.arrow_downward_rounded),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _outputText.isEmpty ? '...' : _outputText,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, letterSpacing: 2),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  // NEUE Methode für die visuelle Hilfe
  Widget _buildAlphabetVisualizer() {
    final shiftedAlphabet = _alphabet.substring(_shift) + _alphabet.substring(0, _shift);
    const displayLength = 15;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Original:    ${_alphabet.substring(0, displayLength)}...",
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            "Verschoben:  ${shiftedAlphabet.substring(0, displayLength)}...",
            style: const TextStyle(fontFamily: 'monospace', fontSize: 12, color: Colors.amber, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildShiftSelector() {
    return Column(
      children: [
        Text('Verschiebung: $_shift', style: const TextStyle(fontSize: 16)),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: const Icon(Icons.remove_circle_outline),
              onPressed: () => _changeShift(-1),
            ),
            Expanded(
              child: Slider(
                value: _shift.toDouble(),
                min: 0,
                max: 25,
                divisions: 25,
                label: _shift.toString(),
                onChanged: (value) {
                  setState(() {
                    _shift = value.toInt();
                    _updateOutput();
                  });
                },
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add_circle_outline),
              onPressed: () => _changeShift(1),
            ),
          ],
        ),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: true, label: Text('Verschlüsseln')),
            ButtonSegment(value: false, label: Text('Entschlüsseln')),
          ],
          selected: {_isEncrypting},
          onSelectionChanged: (newSelection) {
            setState(() {
              _isEncrypting = newSelection.first;
              _updateOutput();
            });
          },
        ),
      ],
    );
  }
}
```

---
## lib/features/shared/widgets/flashlight_widget.dart

```
// lib/features/shared/widgets/flashlight_widget.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:torch_light/torch_light.dart';

class FlashlightWidget extends StatefulWidget {
  const FlashlightWidget({super.key});

  @override
  State<FlashlightWidget> createState() => _FlashlightWidgetState();
}

class _FlashlightWidgetState extends State<FlashlightWidget> {
  bool _isFlashOn = false;
  double _batteryLevel = 1.0; // 1.0 = 100%
  Timer? _batteryDrainTimer;
  bool _isTorchAvailable = false;

  @override
  void initState() {
    super.initState();
    _checkTorchAvailability();
    _batteryLevel = 1.0; 
  }

  Future<void> _checkTorchAvailability() async {
    try {
      final isAvailable = await TorchLight.isTorchAvailable();
      if (mounted) {
        setState(() {
          _isTorchAvailable = isAvailable;
        });
      }
    } on Exception catch (_) {
      _showErrorDialog('Taschenlampe konnte nicht initialisiert werden.');
    }
  }

  void _toggleFlashlight() {
    if (!_isTorchAvailable) {
      _showErrorDialog('Auf diesem Gerät ist keine Taschenlampe verfügbar.');
      return;
    }

    if (_batteryLevel <= 0 && !_isFlashOn) {
      _showErrorDialog('Die Batterie der Taschenlampe ist leer!');
      return;
    }

    setState(() {
      _isFlashOn = !_isFlashOn;
      if (_isFlashOn) {
        _turnFlashOn();
        _startBatteryDrain();
      } else {
        _turnFlashOff();
        _stopBatteryDrain();
      }
    });
  }

  void _turnFlashOn() {
    try {
      TorchLight.enableTorch();
    } on Exception catch (_) {
      _showErrorDialog('Taschenlampe konnte nicht aktiviert werden.');
      setState(() => _isFlashOn = false);
    }
  }

  void _turnFlashOff() {
    try {
      TorchLight.disableTorch();
    } on Exception catch (_) {
      // Fehler beim Ausschalten ist weniger kritisch
    }
  }

  void _startBatteryDrain() {
    _batteryDrainTimer?.cancel();
    // Batterie hält ca. 5 Minuten (300 Sekunden)
    _batteryDrainTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        setState(() {
          _batteryLevel -= 0.01; // 1% pro 3 Sekunden
          if (_batteryLevel <= 0) {
            _batteryLevel = 0;
            _isFlashOn = false;
            _turnFlashOff();
            timer.cancel();
          }
        });
      }
    });
  }

  void _stopBatteryDrain() {
    _batteryDrainTimer?.cancel();
  }

  void _showErrorDialog(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }

  @override
 void dispose() {
    // KORRIGIERT: Stellt sicher, dass die Lampe beim Verlassen WIRKLICH aus ist.
    TorchLight.disableTorch();
    _batteryDrainTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            _isFlashOn ? Icons.flashlight_on_rounded : Icons.flashlight_off_rounded,
            size: 100,
            color: _isFlashOn ? Colors.yellow[400] : Colors.grey[600],
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _toggleFlashlight,
            style: ElevatedButton.styleFrom(
              backgroundColor: _isFlashOn ? Colors.grey[800] : Colors.amber,
              foregroundColor: _isFlashOn ? Colors.white : Colors.black,
              minimumSize: const Size(200, 60),
              shape: const StadiumBorder(),
            ),
            child: Text(
              _isFlashOn ? 'AUSSCHALTEN' : 'EINSCHALTEN',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 32),
          _buildBatteryIndicator(),
        ],
      ),
    );
  }

  Widget _buildBatteryIndicator() {
    return Column(
      children: [
        Text(
          'Batterie: ${(_batteryLevel * 100).toStringAsFixed(0)}%',
          style: const TextStyle(color: Colors.white70),
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: _batteryLevel,
          backgroundColor: Colors.grey[800],
          valueColor: AlwaysStoppedAnimation<Color>(
            _batteryLevel > 0.5
                ? Colors.greenAccent
                : _batteryLevel > 0.2
                    ? Colors.orangeAccent
                    : Colors.redAccent,
          ),
          minHeight: 10,
        ),
      ],
    );
  }
}
```

---
## lib/features/shared/widgets/info_item_widgets.dart

```
// lib/features/shared/widgets/info_item_widgets.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

// Die Map ist jetzt eine globale Konstante, damit beide Widgets darauf zugreifen können
const Map<String, String> morseCodeMap = {
  'A': '.-', 'B': '-...', 'C': '-.-.', 'D': '-..', 'E': '.', 'F': '..-.',
  'G': '--.', 'H': '....', 'I': '..', 'J': '.---', 'K': '-.-', 'L': '.-..',
  'M': '--', 'N': '-.', 'O': '---', 'P': '.--.', 'Q': '--.-', 'R': '.-.',
  'S': '...', 'T': '-', 'U': '..-', 'V': '...-', 'W': '.--', 'X': '-..-',
  'Y': '-.--', 'Z': '--..', '0': '-----', '1': '.----', '2': '..---',
  '3': '...--', '4': '....-', '5': '.....', '6': '-....', '7': '--...',
  '8': '---..', '9': '----.'
};

/// NEU: Zeigt das Morse-Alphabet als statische Referenztabelle an.
class MorseAlphabetWidget extends StatelessWidget {
  const MorseAlphabetWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // Sortiert die Einträge für eine bessere Übersicht
    final sortedEntries = morseCodeMap.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.translate, color: Colors.amber),
              SizedBox(width: 8),
              Text(
                'Morse-Alphabet',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const Divider(height: 24),
          // Wrap sorgt dafür, dass die Elemente automatisch umbrechen
          Wrap(
            spacing: 12.0,
            runSpacing: 8.0,
            alignment: WrapAlignment.center,
            children: sortedEntries.map((entry) {
              return Chip(
                backgroundColor: Colors.black.withOpacity(0.3),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                label: Text(
                  '${entry.key}  =  ${entry.value}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontFamily: 'SpecialElite',
                    letterSpacing: 1.5,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}


/// Umbenannt: Enthält die alte Logik zum Übersetzen und Abspielen.
/// Wird derzeit nicht verwendet, kann aber später für einen "Sender" reaktiviert werden.
class MorseTranslatorWidget extends StatefulWidget {
  const MorseTranslatorWidget({super.key});

  @override
  State<MorseTranslatorWidget> createState() => _MorseTranslatorWidgetState();
}

class _MorseTranslatorWidgetState extends State<MorseTranslatorWidget> {
  final _textController = TextEditingController();
  final _dotPlayer = AudioPlayer();
  final _dashPlayer = AudioPlayer();
  bool _isPlaying = false;
  String _translatedMorse = '';

  @override
  void initState() {
    super.initState();
    _dotPlayer.setAsset('assets/audio/dot.mp3');
    _dashPlayer.setAsset('assets/audio/dash.mp3');
  }

  @override
  void dispose() {
    _textController.dispose();
    _dotPlayer.dispose();
    _dashPlayer.dispose();
    super.dispose();
  }

  String _toMorseCode(String input) {
    return input
        .toUpperCase()
        .replaceAll(RegExp(r'[^A-Z0-9 ]'), '') // Nur Buchstaben, Zahlen, Leerzeichen
        .split('')
        .map((char) => morseCodeMap[char] ?? '')
        .join(' ');
  }

  Future<void> _translateAndPlay() async {
    if (_isPlaying || _textController.text.isEmpty) return;
    
    final morseString = _toMorseCode(_textController.text);
    setState(() {
      _isPlaying = true;
      _translatedMorse = morseString;
    });

    for (final char in morseString.split('')) {
      if (!mounted) break;
      switch (char) {
        case '.':
          await _dotPlayer.seek(Duration.zero);
          await _dotPlayer.play();
          await Future.delayed(const Duration(milliseconds: 200));
          break;
        case '-':
          await _dashPlayer.seek(Duration.zero);
          await _dashPlayer.play();
          await Future.delayed(const Duration(milliseconds: 400));
          break;
        case ' ':
          await Future.delayed(const Duration(milliseconds: 200));
          break;
      }
    }
    if (mounted) {
      setState(() => _isPlaying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24),
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.translate, color: Colors.amber),
              SizedBox(width: 8),
              Text(
                'Morse-Code Übersetzer',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const Divider(height: 24),
          TextField(
            controller: _textController,
            decoration: const InputDecoration(
              labelText: 'Text eingeben',
              hintText: 'z.B. SOS',
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _isPlaying ? null : _translateAndPlay,
            icon: Icon(_isPlaying ? Icons.stop : Icons.play_arrow),
            label: const Text('Übersetzen & Abspielen'),
          ),
          if (_translatedMorse.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(
              'Morse-Code:',
              style: TextStyle(color: Colors.amber[200]),
            ),
            const SizedBox(height: 8),
            Text(
              _translatedMorse,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontFamily: 'SpecialElite',
                letterSpacing: 2,
              ),
            ),
          ]
        ],
      ),
    );
  }
}
```

---
## lib/features/shared/widgets/pattern_trace_widget.dart

```
// lib/features/shared/widgets/pattern_trace_widget.dart
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class PatternTraceWidget extends StatefulWidget {
  final String correctPattern;
  final Function(bool isCorrect) onPatternSubmitted;

  const PatternTraceWidget({
    super.key,
    required this.correctPattern,
    required this.onPatternSubmitted,
  });

  @override
  State<PatternTraceWidget> createState() => _PatternTraceWidgetState();
}

class _PatternTraceWidgetState extends State<PatternTraceWidget> {
  List<int> _drawnPath = [];
  final GlobalKey _paintKey = GlobalKey();

  void _handlePanStart(DragStartDetails details) {
    // Setzt den Pfad zurück, wenn eine neue Geste beginnt
    if (_drawnPath.isNotEmpty) {
      setState(() {
        _drawnPath = [];
      });
    }
    _updatePath(details.localPosition);
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    _updatePath(details.localPosition);
  }

  void _updatePath(Offset position) {
    final RenderBox? box = _paintKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;

    final size = box.size;
    final dotRadius = size.width / 12;
    final spacing = size.width / 3;

    for (int i = 0; i < 9; i++) {
      final col = i % 3;
      final row = i ~/ 3;
      final dotCenter = Offset(spacing * (col + 0.5), spacing * (row + 0.5));

      // ===== ÄNDERUNG 1: Größere "Hitbox" für bessere Reaktion =====
      // Der Faktor wurde von 1.5 auf 2.2 erhöht, damit die Punkte leichter getroffen werden.
      if ((position - dotCenter).distance < dotRadius * 2.2) {
        if (!_drawnPath.contains(i + 1)) {
          setState(() {
            _drawnPath.add(i + 1);
          });
        }
        // Kein 'break' hier, damit flüssige Linien über mehrere Punkte möglich sind
      }
    }
  }

  void _checkPattern() {
    final drawnPatternString = _drawnPath.join('-');
    widget.onPatternSubmitted(drawnPatternString == widget.correctPattern);
  }

  void _resetPattern() {
    setState(() {
      _drawnPath = [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 1.0,
          child: Container(
            key: _paintKey,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: GestureDetector(
              onPanStart: _handlePanStart,
              onPanUpdate: _handlePanUpdate,
              // ===== ÄNDERUNG 2: Scroll-Verhalten beheben =====
              // Diese Zeile sorgt dafür, dass das Widget die "Zieh"-Geste sofort
              // für sich beansprucht und sie nicht an den Scroll-Container weitergibt.
              dragStartBehavior: DragStartBehavior.down,
              child: CustomPaint(
                painter: _PatternPainter(drawnPath: _drawnPath),
                size: Size.infinite,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          "Gezogenes Muster: ${_drawnPath.join(' → ')}",
          style: const TextStyle(fontSize: 16, fontFamily: 'SpecialElite'),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton.icon(
              icon: const Icon(Icons.refresh),
              label: const Text('Zurücksetzen'),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.grey[700]),
              onPressed: _resetPattern,
            ),
            ElevatedButton.icon(
              icon: const Icon(Icons.check),
              label: const Text('Prüfen'),
              onPressed: _drawnPath.isEmpty ? null : _checkPattern,
            ),
          ],
        )
      ],
    );
  }
}

class _PatternPainter extends CustomPainter {
  final List<int> drawnPath;

  _PatternPainter({required this.drawnPath});

  @override
  void paint(Canvas canvas, Size size) {
    final dotRadius = size.width / 12;
    final spacing = size.width / 3;
    final dotPaint = Paint()..color = Colors.white54;
    final activeDotPaint = Paint()..color = Colors.amber;
    final linePaint = Paint()
      ..color = Colors.amber.withOpacity(0.8) // Leichte Transparenz für die Linie
      ..strokeWidth = 6.0 // Etwas dickere Linie
      ..strokeCap = StrokeCap.round // Abgerundete Enden
      ..style = PaintingStyle.stroke;

    final List<Offset> dotCenters = [];
    for (int i = 0; i < 9; i++) {
      final col = i % 3;
      final row = i ~/ 3;
      final center = Offset(spacing * (col + 0.5), spacing * (row + 0.5));
      dotCenters.add(center);

      final isDotActive = drawnPath.contains(i + 1);
      canvas.drawCircle(center, dotRadius, isDotActive ? activeDotPaint : dotPaint);
    }

    if (drawnPath.length > 1) {
      final path = Path();
      path.moveTo(dotCenters[drawnPath.first - 1].dx, dotCenters[drawnPath.first - 1].dy);
      for (int i = 1; i < drawnPath.length; i++) {
        path.lineTo(dotCenters[drawnPath[i] - 1].dx, dotCenters[drawnPath[i] - 1].dy);
      }
      canvas.drawPath(path, linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
```

---
## lib/main.dart

```
// lib/main.dart

import 'package:clue_master/features/home/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart'; // NEUER IMPORT

final RouteObserver<PageRoute> routeObserver = RouteObserver<PageRoute>();

Future<void> main() async {
  // NEU: Lädt die .env-Datei, bevor die App startet
  await dotenv.load(fileName: ".env");
  runApp(const ClueMasterApp());
}

class ClueMasterApp extends StatelessWidget {
  const ClueMasterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MissionControl by Sven Kompe',
      theme: ThemeData(
        fontFamily: 'SpecialElite',
        brightness: Brightness.dark,
        primaryColor: Colors.amber,
        scaffoldBackgroundColor: const Color(0xFF212121),
        cardColor: const Color(0xFF303030),
        
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.amber,
            foregroundColor: Colors.black,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF303030),
          elevation: 4,
          centerTitle: true,
        ),

        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: Colors.white70, fontSize: 16),
          bodyMedium: TextStyle(color: Colors.white70, fontSize: 14),
          titleLarge: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          headlineSmall: TextStyle(color: Colors.white),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF424242),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
          hintStyle: TextStyle(color: Colors.grey[600]),
        ),
      ),
      home: const SplashScreen(),
      navigatorObservers: [routeObserver],
    );
  }
}
```

---
## lib/utils/nfc_quick_read.dart

```
////
```

---
## linux/CMakeLists.txt

```
# Project-level configuration.
cmake_minimum_required(VERSION 3.13)
project(runner LANGUAGES CXX)

# The name of the executable created for the application. Change this to change
# the on-disk name of your application.
set(BINARY_NAME "clue_master")
# The unique GTK application identifier for this application. See:
# https://wiki.gnome.org/HowDoI/ChooseApplicationID
set(APPLICATION_ID "com.example.clue_master")

# Explicitly opt in to modern CMake behaviors to avoid warnings with recent
# versions of CMake.
cmake_policy(SET CMP0063 NEW)

# Load bundled libraries from the lib/ directory relative to the binary.
set(CMAKE_INSTALL_RPATH "$ORIGIN/lib")

# Root filesystem for cross-building.
if(FLUTTER_TARGET_PLATFORM_SYSROOT)
  set(CMAKE_SYSROOT ${FLUTTER_TARGET_PLATFORM_SYSROOT})
  set(CMAKE_FIND_ROOT_PATH ${CMAKE_SYSROOT})
  set(CMAKE_FIND_ROOT_PATH_MODE_PROGRAM NEVER)
  set(CMAKE_FIND_ROOT_PATH_MODE_PACKAGE ONLY)
  set(CMAKE_FIND_ROOT_PATH_MODE_LIBRARY ONLY)
  set(CMAKE_FIND_ROOT_PATH_MODE_INCLUDE ONLY)
endif()

# Define build configuration options.
if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
  set(CMAKE_BUILD_TYPE "Debug" CACHE
    STRING "Flutter build mode" FORCE)
  set_property(CACHE CMAKE_BUILD_TYPE PROPERTY STRINGS
    "Debug" "Profile" "Release")
endif()

# Compilation settings that should be applied to most targets.
#
# Be cautious about adding new options here, as plugins use this function by
# default. In most cases, you should add new options to specific targets instead
# of modifying this function.
function(APPLY_STANDARD_SETTINGS TARGET)
  target_compile_features(${TARGET} PUBLIC cxx_std_14)
  target_compile_options(${TARGET} PRIVATE -Wall -Werror)
  target_compile_options(${TARGET} PRIVATE "$<$<NOT:$<CONFIG:Debug>>:-O3>")
  target_compile_definitions(${TARGET} PRIVATE "$<$<NOT:$<CONFIG:Debug>>:NDEBUG>")
endfunction()

# Flutter library and tool build rules.
set(FLUTTER_MANAGED_DIR "${CMAKE_CURRENT_SOURCE_DIR}/flutter")
add_subdirectory(${FLUTTER_MANAGED_DIR})

# System-level dependencies.
find_package(PkgConfig REQUIRED)
pkg_check_modules(GTK REQUIRED IMPORTED_TARGET gtk+-3.0)

# Application build; see runner/CMakeLists.txt.
add_subdirectory("runner")

# Run the Flutter tool portions of the build. This must not be removed.
add_dependencies(${BINARY_NAME} flutter_assemble)

# Only the install-generated bundle's copy of the executable will launch
# correctly, since the resources must in the right relative locations. To avoid
# people trying to run the unbundled copy, put it in a subdirectory instead of
# the default top-level location.
set_target_properties(${BINARY_NAME}
  PROPERTIES
  RUNTIME_OUTPUT_DIRECTORY "${CMAKE_BINARY_DIR}/intermediates_do_not_run"
)


# Generated plugin build rules, which manage building the plugins and adding
# them to the application.
include(flutter/generated_plugins.cmake)


# === Installation ===
# By default, "installing" just makes a relocatable bundle in the build
# directory.
set(BUILD_BUNDLE_DIR "${PROJECT_BINARY_DIR}/bundle")
if(CMAKE_INSTALL_PREFIX_INITIALIZED_TO_DEFAULT)
  set(CMAKE_INSTALL_PREFIX "${BUILD_BUNDLE_DIR}" CACHE PATH "..." FORCE)
endif()

# Start with a clean build bundle directory every time.
install(CODE "
  file(REMOVE_RECURSE \"${BUILD_BUNDLE_DIR}/\")
  " COMPONENT Runtime)

set(INSTALL_BUNDLE_DATA_DIR "${CMAKE_INSTALL_PREFIX}/data")
set(INSTALL_BUNDLE_LIB_DIR "${CMAKE_INSTALL_PREFIX}/lib")

install(TARGETS ${BINARY_NAME} RUNTIME DESTINATION "${CMAKE_INSTALL_PREFIX}"
  COMPONENT Runtime)

install(FILES "${FLUTTER_ICU_DATA_FILE}" DESTINATION "${INSTALL_BUNDLE_DATA_DIR}"
  COMPONENT Runtime)

install(FILES "${FLUTTER_LIBRARY}" DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
  COMPONENT Runtime)

foreach(bundled_library ${PLUGIN_BUNDLED_LIBRARIES})
  install(FILES "${bundled_library}"
    DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
    COMPONENT Runtime)
endforeach(bundled_library)

# Copy the native assets provided by the build.dart from all packages.
set(NATIVE_ASSETS_DIR "${PROJECT_BUILD_DIR}native_assets/linux/")
install(DIRECTORY "${NATIVE_ASSETS_DIR}"
   DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
   COMPONENT Runtime)

# Fully re-copy the assets directory on each build to avoid having stale files
# from a previous install.
set(FLUTTER_ASSET_DIR_NAME "flutter_assets")
install(CODE "
  file(REMOVE_RECURSE \"${INSTALL_BUNDLE_DATA_DIR}/${FLUTTER_ASSET_DIR_NAME}\")
  " COMPONENT Runtime)
install(DIRECTORY "${PROJECT_BUILD_DIR}/${FLUTTER_ASSET_DIR_NAME}"
  DESTINATION "${INSTALL_BUNDLE_DATA_DIR}" COMPONENT Runtime)

# Install the AOT library on non-Debug builds only.
if(NOT CMAKE_BUILD_TYPE MATCHES "Debug")
  install(FILES "${AOT_LIBRARY}" DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
    COMPONENT Runtime)
endif()
```

---
## linux/flutter/CMakeLists.txt

```
# This file controls Flutter-level build steps. It should not be edited.
cmake_minimum_required(VERSION 3.10)

set(EPHEMERAL_DIR "${CMAKE_CURRENT_SOURCE_DIR}/ephemeral")

# Configuration provided via flutter tool.
include(${EPHEMERAL_DIR}/generated_config.cmake)

# TODO: Move the rest of this into files in ephemeral. See
# https://github.com/flutter/flutter/issues/57146.

# Serves the same purpose as list(TRANSFORM ... PREPEND ...),
# which isn't available in 3.10.
function(list_prepend LIST_NAME PREFIX)
    set(NEW_LIST "")
    foreach(element ${${LIST_NAME}})
        list(APPEND NEW_LIST "${PREFIX}${element}")
    endforeach(element)
    set(${LIST_NAME} "${NEW_LIST}" PARENT_SCOPE)
endfunction()

# === Flutter Library ===
# System-level dependencies.
find_package(PkgConfig REQUIRED)
pkg_check_modules(GTK REQUIRED IMPORTED_TARGET gtk+-3.0)
pkg_check_modules(GLIB REQUIRED IMPORTED_TARGET glib-2.0)
pkg_check_modules(GIO REQUIRED IMPORTED_TARGET gio-2.0)

set(FLUTTER_LIBRARY "${EPHEMERAL_DIR}/libflutter_linux_gtk.so")

# Published to parent scope for install step.
set(FLUTTER_LIBRARY ${FLUTTER_LIBRARY} PARENT_SCOPE)
set(FLUTTER_ICU_DATA_FILE "${EPHEMERAL_DIR}/icudtl.dat" PARENT_SCOPE)
set(PROJECT_BUILD_DIR "${PROJECT_DIR}/build/" PARENT_SCOPE)
set(AOT_LIBRARY "${PROJECT_DIR}/build/lib/libapp.so" PARENT_SCOPE)

list(APPEND FLUTTER_LIBRARY_HEADERS
  "fl_basic_message_channel.h"
  "fl_binary_codec.h"
  "fl_binary_messenger.h"
  "fl_dart_project.h"
  "fl_engine.h"
  "fl_json_message_codec.h"
  "fl_json_method_codec.h"
  "fl_message_codec.h"
  "fl_method_call.h"
  "fl_method_channel.h"
  "fl_method_codec.h"
  "fl_method_response.h"
  "fl_plugin_registrar.h"
  "fl_plugin_registry.h"
  "fl_standard_message_codec.h"
  "fl_standard_method_codec.h"
  "fl_string_codec.h"
  "fl_value.h"
  "fl_view.h"
  "flutter_linux.h"
)
list_prepend(FLUTTER_LIBRARY_HEADERS "${EPHEMERAL_DIR}/flutter_linux/")
add_library(flutter INTERFACE)
target_include_directories(flutter INTERFACE
  "${EPHEMERAL_DIR}"
)
target_link_libraries(flutter INTERFACE "${FLUTTER_LIBRARY}")
target_link_libraries(flutter INTERFACE
  PkgConfig::GTK
  PkgConfig::GLIB
  PkgConfig::GIO
)
add_dependencies(flutter flutter_assemble)

# === Flutter tool backend ===
# _phony_ is a non-existent file to force this command to run every time,
# since currently there's no way to get a full input/output list from the
# flutter tool.
add_custom_command(
  OUTPUT ${FLUTTER_LIBRARY} ${FLUTTER_LIBRARY_HEADERS}
    ${CMAKE_CURRENT_BINARY_DIR}/_phony_
  COMMAND ${CMAKE_COMMAND} -E env
    ${FLUTTER_TOOL_ENVIRONMENT}
    "${FLUTTER_ROOT}/packages/flutter_tools/bin/tool_backend.sh"
      ${FLUTTER_TARGET_PLATFORM} ${CMAKE_BUILD_TYPE}
  VERBATIM
)
add_custom_target(flutter_assemble DEPENDS
  "${FLUTTER_LIBRARY}"
  ${FLUTTER_LIBRARY_HEADERS}
)
```

---
## linux/runner/CMakeLists.txt

```
cmake_minimum_required(VERSION 3.13)
project(runner LANGUAGES CXX)

# Define the application target. To change its name, change BINARY_NAME in the
# top-level CMakeLists.txt, not the value here, or `flutter run` will no longer
# work.
#
# Any new source files that you add to the application should be added here.
add_executable(${BINARY_NAME}
  "main.cc"
  "my_application.cc"
  "${FLUTTER_MANAGED_DIR}/generated_plugin_registrant.cc"
)

# Apply the standard set of build settings. This can be removed for applications
# that need different build settings.
apply_standard_settings(${BINARY_NAME})

# Add preprocessor definitions for the application ID.
add_definitions(-DAPPLICATION_ID="${APPLICATION_ID}")

# Add dependency libraries. Add any application-specific dependencies here.
target_link_libraries(${BINARY_NAME} PRIVATE flutter)
target_link_libraries(${BINARY_NAME} PRIVATE PkgConfig::GTK)

target_include_directories(${BINARY_NAME} PRIVATE "${CMAKE_SOURCE_DIR}")
```

---
## macos/Flutter/ephemeral/flutter_export_environment.sh

```
#!/bin/sh
# This is a generated file; do not edit or check into version control.
export "FLUTTER_ROOT=c:\flutter"
export "FLUTTER_APPLICATION_PATH=C:\Users\mail2\clue_master"
export "COCOAPODS_PARALLEL_CODE_SIGN=true"
export "FLUTTER_BUILD_DIR=build"
export "FLUTTER_BUILD_NAME=1.0.0"
export "FLUTTER_BUILD_NUMBER=1"
export "FLUTTER_CLI_BUILD_MODE=debug"
export "DART_OBFUSCATION=false"
export "TRACK_WIDGET_CREATION=true"
export "TREE_SHAKE_ICONS=false"
export "PACKAGE_CONFIG=.dart_tool/package_config.json"
```

---
## macos/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json

```
{
  "images" : [
    {
      "size" : "16x16",
      "idiom" : "mac",
      "filename" : "app_icon_16.png",
      "scale" : "1x"
    },
    {
      "size" : "16x16",
      "idiom" : "mac",
      "filename" : "app_icon_32.png",
      "scale" : "2x"
    },
    {
      "size" : "32x32",
      "idiom" : "mac",
      "filename" : "app_icon_32.png",
      "scale" : "1x"
    },
    {
      "size" : "32x32",
      "idiom" : "mac",
      "filename" : "app_icon_64.png",
      "scale" : "2x"
    },
    {
      "size" : "128x128",
      "idiom" : "mac",
      "filename" : "app_icon_128.png",
      "scale" : "1x"
    },
    {
      "size" : "128x128",
      "idiom" : "mac",
      "filename" : "app_icon_256.png",
      "scale" : "2x"
    },
    {
      "size" : "256x256",
      "idiom" : "mac",
      "filename" : "app_icon_256.png",
      "scale" : "1x"
    },
    {
      "size" : "256x256",
      "idiom" : "mac",
      "filename" : "app_icon_512.png",
      "scale" : "2x"
    },
    {
      "size" : "512x512",
      "idiom" : "mac",
      "filename" : "app_icon_512.png",
      "scale" : "1x"
    },
    {
      "size" : "512x512",
      "idiom" : "mac",
      "filename" : "app_icon_1024.png",
      "scale" : "2x"
    }
  ],
  "info" : {
    "version" : 1,
    "author" : "xcode"
  }
}
```

---
## mission_evaluation_screen.dart

```

```

---
## pubspec.yaml

```
name: clue_master
description: "A new Flutter project."
publish_to: 'none'

version: 1.0.0+1

environment:
  sdk: '>=3.2.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  flutter_dotenv: ^5.1.0 # Für sichere API-Schlüssel
  google_generative_ai: ^0.4.7
  
  # GPS-Funktionalität
  geolocator: ^12.0.0
  flutter_compass: ^0.8.0
  permission_handler: ^11.4.0
  local_auth: ^2.2.0
  
  # Bildbearbeitung und UI
  image: ^4.3.0
  flutter_markdown: ^0.7.3
  path_provider: ^2.1.0
  cupertino_icons: ^1.0.0
  image_picker: ^1.0.0
  uuid: ^4.0.0
  
  # Audio
  flutter_sound: ^9.2.13
  just_audio: ^0.9.40
  audio_session: ^0.1.20
  
  # Scanner und andere Features
  mobile_scanner: ^5.2.3
  video_player: ^2.8.6
  intl: ^0.19.0
  qr_flutter: ^4.1.0
  pinput: ^4.0.0
  vibration: ^3.1.3
  auto_size_text: ^3.0.0
  torch_light: ^1.0.0
  url_launcher: ^6.3.0
  
  # Sharing und Export
  archive: ^3.6.1
  share_plus: ^7.2.2
  flutter_svg: ^2.0.10+1
  file_picker: ^10.2.0
  confetti: ^0.7.0
  http: ^1.2.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.2

flutter:
  uses-material-design: true
  assets:
    - assets/hunts.json
    - assets/codes.json
    - assets/images/
    - assets/audio/
    - assets/fonts/
    - .env # Macht die .env-Datei für die App sichtbar

  fonts:
    - family: SpecialElite
      fonts:
        - asset: assets/fonts/SpecialElite-Regular.ttf
```

---
## README.md

```
ClueMaster - Die interaktive Rallye & Schnitzeljagd-App
Willkommen bei ClueMaster! Dieses Flutter-Projekt ist eine vielseitige und moderne Anwendung zur Erstellung und Durchführung von interaktiven Rallye & Schnitzeljagden. Ob für Kindergeburtstage, Teambuilding-Events oder einfach nur zum Spaß mit Freunden – ClueMaster verwandelt jede Umgebung in ein spannendes Abenteuer.

🚀 Projektbeschreibung
ClueMaster ist in zwei Hauptbereiche unterteilt: eine intuitive Benutzeroberfläche für die Spieler und einen leistungsstarken, passwortgeschützten Admin-Bereich für den Organisator der Rallye & Schnitzeljagd.

Das Ziel der App ist es, eine vollständig digitale und medienreiche Rallye &Schnitzeljagd zu ermöglichen, bei der Hinweise nicht nur aus Text, sondern auch aus Bildern, Audio- und Videobotschaften bestehen können. Zusätzlich können Hinweise mit interaktiven Rätseln verknüpft werden, um das Erlebnis noch herausfordernder zu gestalten.

✨ Features
Für Spieler:
Einfache Code-Eingabe: Spieler geben einen Code ein, um den nächsten Hinweis freizuschalten.

QR-Code-Scanner: Alternativ kann ein an der Station versteckter QR-Code gescannt werden, um Tippfehler zu vermeiden.

Multimedia-Hinweise: Hinweise können als Text, Bild, Audioaufnahme oder sogar als kurzes Video angezeigt werden.

Interaktive Rätsel: An Hinweise können Fragen geknüpft sein, die erst richtig beantwortet werden müssen, um den Hinweis als "gelöst" zu markieren.

Fortschrittsanzeige: Eine Liste zeigt alle bereits gefundenen und gelösten Hinweise an.

Für den Organisator (Admin-Bereich):
Passwortgeschützt: Sicherer Zugang zur Verwaltung der Schnitzeljagd.

Vollständige Hinweis-Verwaltung: Hinweise können direkt in der App erstellt, bearbeitet und gelöscht werden.

Flexible Hinweis-Typen: Volle Unterstützung für Text, Bild, Audio, Video und optionale Rätsel.

Dynamische Medien: Bilder können aus der Galerie oder direkt von der Kamera aufgenommen werden. Audio kann direkt in der App aufgezeichnet und Videos aus der Galerie ausgewählt werden.

Spiel zurücksetzen: Mit einem Klick können alle Hinweise auf "ungelöst" zurückgesetzt werden, um die Schnitzeljagd erneut zu starten.

🛠️ Wie der Code funktioniert (Architektur)
Das Projekt ist in einer sauberen und erweiterbaren Ordnerstruktur organisiert, um die Wartung zu erleichtern.

lib/main.dart: Der Einstiegspunkt der Anwendung. Hier werden das App-Theme und die grundlegende Navigation initialisiert.

lib/data/models/clue.dart: Das Herzstück der App. Diese Datei definiert das Clue-Objekt, also den "Bauplan" für jeden Hinweis. Ein Clue enthält:

code: Der einzigartige Code des Hinweises (z.B. "GARTENTOR").

type: Definiert die Art des Hinweises (text, image, audio, video).

content: Der eigentliche Inhalt (der Text selbst oder der Dateipfad zum Medium).

description: Ein optionaler Untertitel.

solved: Ein Status, der anzeigt, ob der Hinweis gelöst wurde.

question & answer: Optionale Felder, die einen Hinweis zu einem Rätsel machen.

lib/core/services/clue_service.dart: Das "Gehirn" der Datenverwaltung. Dieser Service ist dafür verantwortlich, die codes.json-Datei aus dem Gerätespeicher zu lesen und wieder dorthin zu schreiben. Er sorgt dafür, dass alle Änderungen (neue Hinweise, gelöste Rätsel) persistent gespeichert werden.

lib/features/: Dieser Ordner enthält die Benutzeroberfläche, aufgeteilt nach Funktionen:

home/: Der Startbildschirm für die Spieler mit Code-Eingabe und QR-Scan-Option.

clue/: Die Bildschirme zur Anzeige der Hinweis-Details und der Liste der gefundenen Hinweise.

admin/: Alle Bildschirme für den passwortgeschützten Verwaltungsbereich.

shared/: Wiederverwendbare Widgets, wie z.B. der qr_scanner_screen.

assets/codes.json: Die "Datenbank" der App. Diese JSON-Datei enthält die Start-Hinweise und dient als Vorlage, die beim ersten App-Start in den beschreibbaren Speicher des Geräts kopiert wird.

💡 Zukünftige Ideen
Das Projekt hat eine solide Grundlage und kann leicht um weitere spannende Features erweitert werden:

GPS-basierte Hinweise: Schalte Hinweise erst frei, wenn der Spieler einen bestimmten geografischen Ort erreicht.

QR-Codes in der App erstellen: Generiere QR-Codes für deine Hinweise direkt im Admin-Menü, anstatt externe Tools zu verwenden.

Story & Theming: Gib deiner Schnitzeljagd ein Thema (z.B. Piraten, Agenten) und passe das Design der App entsprechend an.

Admin-Passwort ändern: Eine Funktion im Admin-Bereich, um das Passwort zu ändern.

Mehrere Schnitzeljagden: Eine Möglichkeit, verschiedene Schnitzeljagden zu speichern und zwischen ihnen zu wechseln.
```

---
## test/widget_test.dart

```
// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

//import 'package:clue_master/main.dart';

void main() {
  group('MyApp', () {
    testWidgets('Counter increments smoke test', (WidgetTester tester) async {
      // Build our app and trigger a frame.
    //  await tester.pumpWidget(const MyApp());

      // Verify that our counter starts at 0.
      expect(find.text('0'), findsOneWidget);
      expect(find.text('1'), findsNothing);

      // Tap the '+' icon and trigger a frame.
      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();

      // Verify that our counter has incremented.
      expect(find.text('0'), findsNothing);
      expect(find.text('1'), findsOneWidget);
    });
  });
}
```

---
## web/manifest.json

```
{
    "name": "clue_master",
    "short_name": "clue_master",
    "start_url": ".",
    "display": "standalone",
    "background_color": "#0175C2",
    "theme_color": "#0175C2",
    "description": "A new Flutter project.",
    "orientation": "portrait-primary",
    "prefer_related_applications": false,
    "icons": [
        {
            "src": "icons/Icon-192.png",
            "sizes": "192x192",
            "type": "image/png"
        },
        {
            "src": "icons/Icon-512.png",
            "sizes": "512x512",
            "type": "image/png"
        },
        {
            "src": "icons/Icon-maskable-192.png",
            "sizes": "192x192",
            "type": "image/png",
            "purpose": "maskable"
        },
        {
            "src": "icons/Icon-maskable-512.png",
            "sizes": "512x512",
            "type": "image/png",
            "purpose": "maskable"
        }
    ]
}
```

---
## windows/CMakeLists.txt

```
# Project-level configuration.
cmake_minimum_required(VERSION 3.14)
project(clue_master LANGUAGES CXX)

# The name of the executable created for the application. Change this to change
# the on-disk name of your application.
set(BINARY_NAME "clue_master")

# Explicitly opt in to modern CMake behaviors to avoid warnings with recent
# versions of CMake.
cmake_policy(VERSION 3.14...3.25)

# Define build configuration option.
get_property(IS_MULTICONFIG GLOBAL PROPERTY GENERATOR_IS_MULTI_CONFIG)
if(IS_MULTICONFIG)
  set(CMAKE_CONFIGURATION_TYPES "Debug;Profile;Release"
    CACHE STRING "" FORCE)
else()
  if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
    set(CMAKE_BUILD_TYPE "Debug" CACHE
      STRING "Flutter build mode" FORCE)
    set_property(CACHE CMAKE_BUILD_TYPE PROPERTY STRINGS
      "Debug" "Profile" "Release")
  endif()
endif()
# Define settings for the Profile build mode.
set(CMAKE_EXE_LINKER_FLAGS_PROFILE "${CMAKE_EXE_LINKER_FLAGS_RELEASE}")
set(CMAKE_SHARED_LINKER_FLAGS_PROFILE "${CMAKE_SHARED_LINKER_FLAGS_RELEASE}")
set(CMAKE_C_FLAGS_PROFILE "${CMAKE_C_FLAGS_RELEASE}")
set(CMAKE_CXX_FLAGS_PROFILE "${CMAKE_CXX_FLAGS_RELEASE}")

# Use Unicode for all projects.
add_definitions(-DUNICODE -D_UNICODE)

# Compilation settings that should be applied to most targets.
#
# Be cautious about adding new options here, as plugins use this function by
# default. In most cases, you should add new options to specific targets instead
# of modifying this function.
function(APPLY_STANDARD_SETTINGS TARGET)
  target_compile_features(${TARGET} PUBLIC cxx_std_17)
  target_compile_options(${TARGET} PRIVATE /W4 /WX /wd"4100")
  target_compile_options(${TARGET} PRIVATE /EHsc)
  target_compile_definitions(${TARGET} PRIVATE "_HAS_EXCEPTIONS=0")
  target_compile_definitions(${TARGET} PRIVATE "$<$<CONFIG:Debug>:_DEBUG>")
endfunction()

# Flutter library and tool build rules.
set(FLUTTER_MANAGED_DIR "${CMAKE_CURRENT_SOURCE_DIR}/flutter")
add_subdirectory(${FLUTTER_MANAGED_DIR})

# Application build; see runner/CMakeLists.txt.
add_subdirectory("runner")


# Generated plugin build rules, which manage building the plugins and adding
# them to the application.
include(flutter/generated_plugins.cmake)


# === Installation ===
# Support files are copied into place next to the executable, so that it can
# run in place. This is done instead of making a separate bundle (as on Linux)
# so that building and running from within Visual Studio will work.
set(BUILD_BUNDLE_DIR "$<TARGET_FILE_DIR:${BINARY_NAME}>")
# Make the "install" step default, as it's required to run.
set(CMAKE_VS_INCLUDE_INSTALL_TO_DEFAULT_BUILD 1)
if(CMAKE_INSTALL_PREFIX_INITIALIZED_TO_DEFAULT)
  set(CMAKE_INSTALL_PREFIX "${BUILD_BUNDLE_DIR}" CACHE PATH "..." FORCE)
endif()

set(INSTALL_BUNDLE_DATA_DIR "${CMAKE_INSTALL_PREFIX}/data")
set(INSTALL_BUNDLE_LIB_DIR "${CMAKE_INSTALL_PREFIX}")

install(TARGETS ${BINARY_NAME} RUNTIME DESTINATION "${CMAKE_INSTALL_PREFIX}"
  COMPONENT Runtime)

install(FILES "${FLUTTER_ICU_DATA_FILE}" DESTINATION "${INSTALL_BUNDLE_DATA_DIR}"
  COMPONENT Runtime)

install(FILES "${FLUTTER_LIBRARY}" DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
  COMPONENT Runtime)

if(PLUGIN_BUNDLED_LIBRARIES)
  install(FILES "${PLUGIN_BUNDLED_LIBRARIES}"
    DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
    COMPONENT Runtime)
endif()

# Copy the native assets provided by the build.dart from all packages.
set(NATIVE_ASSETS_DIR "${PROJECT_BUILD_DIR}native_assets/windows/")
install(DIRECTORY "${NATIVE_ASSETS_DIR}"
   DESTINATION "${INSTALL_BUNDLE_LIB_DIR}"
   COMPONENT Runtime)

# Fully re-copy the assets directory on each build to avoid having stale files
# from a previous install.
set(FLUTTER_ASSET_DIR_NAME "flutter_assets")
install(CODE "
  file(REMOVE_RECURSE \"${INSTALL_BUNDLE_DATA_DIR}/${FLUTTER_ASSET_DIR_NAME}\")
  " COMPONENT Runtime)
install(DIRECTORY "${PROJECT_BUILD_DIR}/${FLUTTER_ASSET_DIR_NAME}"
  DESTINATION "${INSTALL_BUNDLE_DATA_DIR}" COMPONENT Runtime)

# Install the AOT library on non-Debug builds only.
install(FILES "${AOT_LIBRARY}" DESTINATION "${INSTALL_BUNDLE_DATA_DIR}"
  CONFIGURATIONS Profile;Release
  COMPONENT Runtime)
```

---
## windows/flutter/CMakeLists.txt

```
# This file controls Flutter-level build steps. It should not be edited.
cmake_minimum_required(VERSION 3.14)

set(EPHEMERAL_DIR "${CMAKE_CURRENT_SOURCE_DIR}/ephemeral")

# Configuration provided via flutter tool.
include(${EPHEMERAL_DIR}/generated_config.cmake)

# TODO: Move the rest of this into files in ephemeral. See
# https://github.com/flutter/flutter/issues/57146.
set(WRAPPER_ROOT "${EPHEMERAL_DIR}/cpp_client_wrapper")

# Set fallback configurations for older versions of the flutter tool.
if (NOT DEFINED FLUTTER_TARGET_PLATFORM)
  set(FLUTTER_TARGET_PLATFORM "windows-x64")
endif()

# === Flutter Library ===
set(FLUTTER_LIBRARY "${EPHEMERAL_DIR}/flutter_windows.dll")

# Published to parent scope for install step.
set(FLUTTER_LIBRARY ${FLUTTER_LIBRARY} PARENT_SCOPE)
set(FLUTTER_ICU_DATA_FILE "${EPHEMERAL_DIR}/icudtl.dat" PARENT_SCOPE)
set(PROJECT_BUILD_DIR "${PROJECT_DIR}/build/" PARENT_SCOPE)
set(AOT_LIBRARY "${PROJECT_DIR}/build/windows/app.so" PARENT_SCOPE)

list(APPEND FLUTTER_LIBRARY_HEADERS
  "flutter_export.h"
  "flutter_windows.h"
  "flutter_messenger.h"
  "flutter_plugin_registrar.h"
  "flutter_texture_registrar.h"
)
list(TRANSFORM FLUTTER_LIBRARY_HEADERS PREPEND "${EPHEMERAL_DIR}/")
add_library(flutter INTERFACE)
target_include_directories(flutter INTERFACE
  "${EPHEMERAL_DIR}"
)
target_link_libraries(flutter INTERFACE "${FLUTTER_LIBRARY}.lib")
add_dependencies(flutter flutter_assemble)

# === Wrapper ===
list(APPEND CPP_WRAPPER_SOURCES_CORE
  "core_implementations.cc"
  "standard_codec.cc"
)
list(TRANSFORM CPP_WRAPPER_SOURCES_CORE PREPEND "${WRAPPER_ROOT}/")
list(APPEND CPP_WRAPPER_SOURCES_PLUGIN
  "plugin_registrar.cc"
)
list(TRANSFORM CPP_WRAPPER_SOURCES_PLUGIN PREPEND "${WRAPPER_ROOT}/")
list(APPEND CPP_WRAPPER_SOURCES_APP
  "flutter_engine.cc"
  "flutter_view_controller.cc"
)
list(TRANSFORM CPP_WRAPPER_SOURCES_APP PREPEND "${WRAPPER_ROOT}/")

# Wrapper sources needed for a plugin.
add_library(flutter_wrapper_plugin STATIC
  ${CPP_WRAPPER_SOURCES_CORE}
  ${CPP_WRAPPER_SOURCES_PLUGIN}
)
apply_standard_settings(flutter_wrapper_plugin)
set_target_properties(flutter_wrapper_plugin PROPERTIES
  POSITION_INDEPENDENT_CODE ON)
set_target_properties(flutter_wrapper_plugin PROPERTIES
  CXX_VISIBILITY_PRESET hidden)
target_link_libraries(flutter_wrapper_plugin PUBLIC flutter)
target_include_directories(flutter_wrapper_plugin PUBLIC
  "${WRAPPER_ROOT}/include"
)
add_dependencies(flutter_wrapper_plugin flutter_assemble)

# Wrapper sources needed for the runner.
add_library(flutter_wrapper_app STATIC
  ${CPP_WRAPPER_SOURCES_CORE}
  ${CPP_WRAPPER_SOURCES_APP}
)
apply_standard_settings(flutter_wrapper_app)
target_link_libraries(flutter_wrapper_app PUBLIC flutter)
target_include_directories(flutter_wrapper_app PUBLIC
  "${WRAPPER_ROOT}/include"
)
add_dependencies(flutter_wrapper_app flutter_assemble)

# === Flutter tool backend ===
# _phony_ is a non-existent file to force this command to run every time,
# since currently there's no way to get a full input/output list from the
# flutter tool.
set(PHONY_OUTPUT "${CMAKE_CURRENT_BINARY_DIR}/_phony_")
set_source_files_properties("${PHONY_OUTPUT}" PROPERTIES SYMBOLIC TRUE)
add_custom_command(
  OUTPUT ${FLUTTER_LIBRARY} ${FLUTTER_LIBRARY_HEADERS}
    ${CPP_WRAPPER_SOURCES_CORE} ${CPP_WRAPPER_SOURCES_PLUGIN}
    ${CPP_WRAPPER_SOURCES_APP}
    ${PHONY_OUTPUT}
  COMMAND ${CMAKE_COMMAND} -E env
    ${FLUTTER_TOOL_ENVIRONMENT}
    "${FLUTTER_ROOT}/packages/flutter_tools/bin/tool_backend.bat"
      ${FLUTTER_TARGET_PLATFORM} $<CONFIG>
  VERBATIM
)
add_custom_target(flutter_assemble DEPENDS
  "${FLUTTER_LIBRARY}"
  ${FLUTTER_LIBRARY_HEADERS}
  ${CPP_WRAPPER_SOURCES_CORE}
  ${CPP_WRAPPER_SOURCES_PLUGIN}
  ${CPP_WRAPPER_SOURCES_APP}
)
```

---
## windows/runner/CMakeLists.txt

```
cmake_minimum_required(VERSION 3.14)
project(runner LANGUAGES CXX)

# Define the application target. To change its name, change BINARY_NAME in the
# top-level CMakeLists.txt, not the value here, or `flutter run` will no longer
# work.
#
# Any new source files that you add to the application should be added here.
add_executable(${BINARY_NAME} WIN32
  "flutter_window.cpp"
  "main.cpp"
  "utils.cpp"
  "win32_window.cpp"
  "${FLUTTER_MANAGED_DIR}/generated_plugin_registrant.cc"
  "Runner.rc"
  "runner.exe.manifest"
)

# Apply the standard set of build settings. This can be removed for applications
# that need different build settings.
apply_standard_settings(${BINARY_NAME})

# Add preprocessor definitions for the build version.
target_compile_definitions(${BINARY_NAME} PRIVATE "FLUTTER_VERSION=\"${FLUTTER_VERSION}\"")
target_compile_definitions(${BINARY_NAME} PRIVATE "FLUTTER_VERSION_MAJOR=${FLUTTER_VERSION_MAJOR}")
target_compile_definitions(${BINARY_NAME} PRIVATE "FLUTTER_VERSION_MINOR=${FLUTTER_VERSION_MINOR}")
target_compile_definitions(${BINARY_NAME} PRIVATE "FLUTTER_VERSION_PATCH=${FLUTTER_VERSION_PATCH}")
target_compile_definitions(${BINARY_NAME} PRIVATE "FLUTTER_VERSION_BUILD=${FLUTTER_VERSION_BUILD}")

# Disable Windows macros that collide with C++ standard library functions.
target_compile_definitions(${BINARY_NAME} PRIVATE "NOMINMAX")

# Add dependency libraries and include directories. Add any application-specific
# dependencies here.
target_link_libraries(${BINARY_NAME} PRIVATE flutter flutter_wrapper_app)
target_link_libraries(${BINARY_NAME} PRIVATE "dwmapi.lib")
target_include_directories(${BINARY_NAME} PRIVATE "${CMAKE_SOURCE_DIR}")

# Run the Flutter tool portions of the build. This must not be removed.
add_dependencies(${BINARY_NAME} flutter_assemble)
```

---
# Export Statistics

- Files: 89
- Total lines: 13083
- Total characters: 468191

## By file extension
- .dart: 54
- .bat: 1
- .java: 1
- .json: 6
- .kt: 1
- .kts: 3
- .md: 2
- .properties: 3
- .sh: 2
- .txt: 6
- .xml: 8
- .yaml: 2

## pubspec.yaml
- name: clue_master
- version: 1.0.0+1
- sdk: '>=3.2.0 <4.0.0'
- dependencies: 3
- dev_dependencies: 2
- deps (sample):
  - sdk: flutter
  - flutter_dotenv: ^5.1.0
  - google_generative_ai: ^0.4.7

## android/app/build.gradle(.kts)
- dependencies: 0

## android/build.gradle(.kts)
- dependencies: 0

## android/settings.gradle(.kts)
- include(): 1
- includeBuild(): 1

## Special files (present)
- android\app\build.gradle.kts
- android\build.gradle.kts
- android\settings.gradle.kts
- pubspec.yaml
