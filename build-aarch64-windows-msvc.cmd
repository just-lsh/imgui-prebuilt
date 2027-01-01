@echo off
cmake -DTARGET=aarch64-windows-msvc -P "%~dp0cmake\build.cmake" || exit /b 1
