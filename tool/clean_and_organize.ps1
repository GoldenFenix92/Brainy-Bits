# Project Cleanup & Build Organization Script
# This script cleans up the root directory and ensures that artifacts go to organized folders.

param (
    [switch]$BuildAndroid,
    [switch]$BuildWindows,
    [switch]$CleanOnly = $false
)

$ProjectRoot = Get-Location
$OutputsDir = Join-Path $ProjectRoot "build\app\outputs"
$LogsDir = Join-Path $ProjectRoot "logs"

# Ensure directories exist
if (!(Test-Path $OutputsDir)) { New-Item -ItemType Directory -Path $OutputsDir -Force }
if (!(Test-Path $LogsDir)) { New-Item -ItemType Directory -Path $LogsDir -Force }

# 1. Cleanup Root Clutter (As requested)
$FilesToDelete = @(
    "BrainyBits Beta.apk",
    "analyze.txt",
    "analyze_utf8.txt",
    "build_output.txt",
    "build_output_revert.txt",
    "tmp.txt"
)

Write-Host "Cleaning up project root..." -ForegroundColor Cyan
foreach ($File in $FilesToDelete) {
    if (Test-Path $File) {
        Remove-Item -Path $File -Force
        Write-Host "Deleted: $File" -ForegroundColor Yellow
    }
}

if ($CleanOnly) {
    Write-Host "`nCleanup finished." -ForegroundColor Green
    exit
}

# 2. Build Commands (Optional wrapper)
if ($BuildAndroid) {
    Write-Host "Building Android APK..." -ForegroundColor Cyan
    flutter build apk --release | Tee-Object -FilePath (Join-Path $LogsDir "android_build.log")
}

if ($BuildWindows) {
    Write-Host "Building Windows Application..." -ForegroundColor Cyan
    flutter build windows --release | Tee-Object -FilePath (Join-Path $LogsDir "windows_build.log")
}

Write-Host "`nAll tasks finished. Check '$OutputsDir' for your organized artifacts." -ForegroundColor Green
Write-Host "Logs are stored in the 'logs/' folder to keep the root clean." -ForegroundColor Gray
