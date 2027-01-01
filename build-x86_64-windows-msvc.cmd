@echo off
cmake -DTARGET=x86_64-windows-msvc -P "%~dp0cmake\build.cmake" || exit /b 1
