# PowerShell script to get SHA-1 fingerprint for Firebase
Write-Host "Getting SHA-1 fingerprint for Firebase setup..." -ForegroundColor Green
Write-Host ""

# Method 1: Using Gradle
Write-Host "Method 1: Using Gradle (Recommended)" -ForegroundColor Yellow
Write-Host "Running: cd android && gradlew signingReport" -ForegroundColor Cyan
Write-Host ""
cd android
.\gradlew signingReport 2>&1 | Select-String -Pattern "SHA1" -Context 2,2
cd ..

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

# Method 2: Using keytool
Write-Host "Method 2: Using keytool" -ForegroundColor Yellow
$keystorePath = "$env:USERPROFILE\.android\debug.keystore"
if (Test-Path $keystorePath) {
    Write-Host "Running: keytool -list -v -keystore $keystorePath" -ForegroundColor Cyan
    Write-Host ""
    keytool -list -v -keystore $keystorePath -alias androiddebugkey -storepass android -keypass android 2>&1 | Select-String -Pattern "SHA1" -Context 1,1
} else {
    Write-Host "Debug keystore not found at: $keystorePath" -ForegroundColor Red
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Copy the SHA1 value and add it to Firebase Console:" -ForegroundColor Yellow
Write-Host "1. Go to https://console.firebase.google.com/" -ForegroundColor Cyan
Write-Host "2. Select your project: silent-sos-c6443" -ForegroundColor Cyan
Write-Host "3. Project Settings > Your apps > Android app" -ForegroundColor Cyan
Write-Host "4. Click 'Add fingerprint' and paste the SHA1 value" -ForegroundColor Cyan
Write-Host "5. Download the updated google-services.json" -ForegroundColor Cyan
Write-Host "6. Replace android/app/google-services.json" -ForegroundColor Cyan
Write-Host "7. Run: flutter clean && flutter pub get && flutter run" -ForegroundColor Cyan
