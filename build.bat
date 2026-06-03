@echo off
chcp 65001 >nul
echo ========================================
echo   JCat Build Script
echo ========================================
echo.

cd /d "%~dp0"

echo Current Directory: %CD%
echo.

REM Check Java
echo Checking Java...
java -version 2>nul
if errorlevel 1 (
    echo [ERROR] Java not found. Please install JDK 8+
    pause
    exit /b 1
)
echo.

REM Check Gradle Wrapper
if exist "gradlew.bat" (
    echo Using Gradle Wrapper...
    echo.
    call gradlew.bat :jcat-boot:build
    goto :check_result
)

REM Check Gradle
echo Checking Gradle...
gradle -v 2>nul
if errorlevel 1 (
    echo [ERROR] Gradle not found
    echo.
    echo Please choose one:
    echo   1. Install Gradle: https://gradle.org/install/
    echo   2. Use IDEA Gradle panel to build
    echo   3. Generate wrapper: gradle wrapper --gradle-version 7.6
    pause
    exit /b 1
)

echo Using system Gradle...
echo.
gradle :jcat-boot:build

:check_result
echo.
echo ========================================
if exist "jcat-boot\build\libs\jcat-boot-0.1-SNAPSHOT.jar" (
    echo [SUCCESS] Build completed!
    echo.
    echo Output location:
    echo   %CD%\jcat-boot\build\libs\jcat-boot-0.1-SNAPSHOT.jar
    echo.
    
    for %%A in ("jcat-boot\build\libs\jcat-boot-0.1-SNAPSHOT.jar") do (
        set size=%%~zA
    )
    echo File size: %size% bytes
) else (
    echo [FAILED] Build failed. Check errors above.
)
echo ========================================
echo.
pause

