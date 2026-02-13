# Script to download gradle-wrapper.jar
Write-Host "Downloading gradle-wrapper.jar..." -ForegroundColor Yellow

$wrapperUrl = "https://raw.githubusercontent.com/gradle/gradle/v8.3.0/gradle/wrapper/gradle-wrapper.jar"
$wrapperPath = "android\gradle\wrapper\gradle-wrapper.jar"

# Create directory if it doesn't exist
$wrapperDir = Split-Path -Parent $wrapperPath
if (-not (Test-Path $wrapperDir)) {
    New-Item -ItemType Directory -Path $wrapperDir -Force | Out-Null
}

try {
    # Download the file
    Invoke-WebRequest -Uri $wrapperUrl -OutFile $wrapperPath -UseBasicParsing
    Write-Host "Successfully downloaded gradle-wrapper.jar" -ForegroundColor Green
    Write-Host "File saved to: $wrapperPath" -ForegroundColor Green
} catch {
    Write-Host "Error downloading file: $_" -ForegroundColor Red
    Write-Host "`nPlease download manually from:" -ForegroundColor Yellow
    Write-Host $wrapperUrl -ForegroundColor Cyan
    Write-Host "And save it to: $wrapperPath" -ForegroundColor Yellow
}
