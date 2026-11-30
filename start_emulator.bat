@echo off
set "ANDROID_SDK_ROOT=D:\Programs\android-sdk"
set "ANDROID_HOME=D:\Programs\android-sdk"
set "ANDROID_USER_HOME=D:\.android"
set "ANDROID_AVD_HOME=D:\.android\avd"
set "PATH=D:\Programs\android-sdk\emulator;D:\Programs\android-sdk\platform-tools;%PATH%"

echo Starting Android Emulator (Pixel_API_34)...
start "" "D:\Programs\android-sdk\emulator\emulator.exe" -avd Pixel_API_34
