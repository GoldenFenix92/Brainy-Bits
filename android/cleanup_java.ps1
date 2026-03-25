# Cleanup script to remove Java 8 and reset Gradle
Write-Host "Shutting down Gradle daemons..."
try {
    & .\gradlew.bat --stop
} catch {}

Write-Host "Killing any lingering Java processes..."
Get-Process -Name java -ErrorAction SilentlyContinue | Stop-Process -Force

Write-Host "Removing Java 8 from C:\Java..."
if (Test-Path "C:\Java") {
    Remove-Item -Path "C:\Java" -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host "Deleted C:\Java"
}

Write-Host "Removing Java 8 Zip from Downloads..."
if (Test-Path "C:\Users\lsc_e\Downloads\java-1.8.0-openjdk-1.8.0.482.b08-1.win.jdk.x86_64.zip") {
    Remove-Item -Path "C:\Users\lsc_e\Downloads\java-1.8.0-openjdk-1.8.0.482.b08-1.win.jdk.x86_64.zip" -Force
    Write-Host "Deleted Java 8 Zip"
}

Write-Host "Cleaning Flutter project..."
& flutter clean

Write-Host "Removing local .gradle cache..."
if (Test-Path ".gradle") { Remove-Item -Path ".gradle" -Recurse -Force }

Write-Host "Cleanup finished. You should now be able to run 'flutter run' using Java 21/17."
