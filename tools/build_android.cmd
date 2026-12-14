@echo off
rem Builds the Android .so files (arm64-v8a, armeabi-v7a, x86_64) on Windows.
rem Usage: tools\build_android.cmd <NDK folder> [repo folder]
setlocal
set ANDROID_NDK_HOME=%~1
set REPO=%~2
if "%REPO%"=="" set REPO=%~dp0..
set PATH=C:\SDKs\tools\cmake-4.5.1-windows-x86_64\bin;C:\SDKs\tools\ninja;%PATH%
cd /d "%REPO%\source\GMLua_gml\extensions\GMLua\source" || exit /b 1
for %%A in (arm64-v8a armeabi-v7a x86_64) do (
  cmake --preset android-%%A-release > out_android_%%A.log 2>&1 || (echo CONFIGURE FAILED %%A & type out_android_%%A.log & exit /b 1)
  cmake --build --preset android-%%A-release >> out_android_%%A.log 2>&1 || (echo BUILD FAILED %%A & findstr /i "error" out_android_%%A.log & exit /b 1)
  echo built %%A
)
