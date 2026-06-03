@echo off
echo ========================================
echo  Gradle Environment Setup
echo ========================================
echo.

REM Set GRADLE_HOME
setx GRADLE_HOME "F:\soft\gradle-7.6"

REM Add to PATH
setx PATH "%PATH%;F:\soft\gradle-7.6\bin"

echo.
echo ========================================
echo [SUCCESS] Environment variables set!
echo.
echo Please RESTART your command prompt
echo Then run: gradle -v
echo ========================================
echo.
pause

