# JCat Build Script (PowerShell)
# Encoding: UTF-8

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  JCat Build Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Set location to script directory
Set-Location $PSScriptRoot

Write-Host "Current Directory: $PWD" -ForegroundColor Yellow
Write-Host ""

# Check Java
Write-Host "Checking Java..." -ForegroundColor Yellow
try {
    $javaVersion = java -version 2>&1
    Write-Host $javaVersion[0] -ForegroundColor Green
} catch {
    Write-Host "[ERROR] Java not found. Please install JDK 8+" -ForegroundColor Red
    pause
    exit 1
}
Write-Host ""

# Check Gradle Wrapper
if (Test-Path "gradlew.bat") {
    Write-Host "Using Gradle Wrapper..." -ForegroundColor Green
    Write-Host ""
    & .\gradlew.bat :jcat-boot:build
    $buildResult = $LASTEXITCODE
} else {
    # Check system Gradle
    Write-Host "Checking Gradle..." -ForegroundColor Yellow
    try {
        $gradleVersion = gradle -v 2>&1 | Select-Object -First 1
        Write-Host $gradleVersion -ForegroundColor Green
        Write-Host ""
        Write-Host "Using system Gradle..." -ForegroundColor Green
        Write-Host ""
        gradle :jcat-boot:build
        $buildResult = $LASTEXITCODE
    } catch {
        Write-Host "[ERROR] Gradle not found" -ForegroundColor Red
        Write-Host ""
        Write-Host "Please choose one:" -ForegroundColor Yellow
        Write-Host "  1. Install Gradle: https://gradle.org/install/"
        Write-Host "  2. Use IDEA Gradle panel to build"
        Write-Host "  3. Generate wrapper: gradle wrapper --gradle-version 7.6"
        pause
        exit 1
    }
}

# Check result
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan

$outputJar = "jcat-boot\build\libs\jcat-boot-0.1-SNAPSHOT.jar"
if (Test-Path $outputJar) {
    Write-Host "[SUCCESS] Build completed!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Output location:" -ForegroundColor Cyan
    Write-Host "  $PWD\$outputJar" -ForegroundColor White
    Write-Host ""
    
    $fileSize = (Get-Item $outputJar).Length
    $fileSizeKB = [math]::Round($fileSize / 1KB, 2)
    Write-Host "File size: $fileSizeKB KB" -ForegroundColor Cyan
} else {
    Write-Host "[FAILED] Build failed. Check errors above." -ForegroundColor Red
}

Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
pause

