# Script to clean Flutter and Android build cache
Write-Host "Cleaning Flutter build cache..." -ForegroundColor Yellow
flutter clean

Write-Host "Removing Android build directories..." -ForegroundColor Yellow
if (Test-Path "android\app\build") {
    Remove-Item -Recurse -Force "android\app\build"
    Write-Host "Removed android\app\build" -ForegroundColor Green
}

if (Test-Path "android\.gradle") {
    Remove-Item -Recurse -Force "android\.gradle"
    Write-Host "Removed android\.gradle" -ForegroundColor Green
}

if (Test-Path "android\build") {
    Remove-Item -Recurse -Force "android\build"
    Write-Host "Removed android\build" -ForegroundColor Green
}

if (Test-Path "build") {
    Remove-Item -Recurse -Force "build"
    Write-Host "Removed build" -ForegroundColor Green
}

Write-Host "Cleaning Gradle cache..." -ForegroundColor Yellow
cd android
if (Test-Path "gradlew.bat") {
    .\gradlew clean
} else {
    Write-Host "gradlew.bat not found, skipping Gradle clean" -ForegroundColor Yellow
}
cd ..

Write-Host "`nCleaning complete! Now run: flutter pub get" -ForegroundColor Green
