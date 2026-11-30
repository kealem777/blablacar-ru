@echo off
set "JAVA_HOME=D:\Programs\jdk\jdk-17.0.13+11"
set "ANDROID_HOME=D:\Programs\android-sdk"
set "ANDROID_SDK_ROOT=D:\Programs\android-sdk"
set "ANDROID_USER_HOME=D:\.android"
set "ANDROID_AVD_HOME=D:\.android\avd"
set "GRADLE_USER_HOME=D:\.gradle"
set "PUB_CACHE=D:\.pub-cache"
set "TEMP=D:\Temp"
set "TMP=D:\Temp"
set "PATH=D:\Programs\jdk\jdk-17.0.13+11\bin;D:\Programs\android-sdk\platform-tools;D:\Programs\flutter\bin;%PATH%"

cd /d "D:\Projects\blablacar_ru\mobile_app"
flutter run -d emulator-5554
