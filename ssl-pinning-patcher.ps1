# ==========================================
# SSL Pinning Patcher
# Automate APK extraction, patching, and installation
# ==========================================
# Prerequisites:
#   - apk-mitm: https://github.com/noncer/apk-mitm/releases
#   - WinRAR: https://www.winrar.com/
#   - ADB: Android Debug Bridge
# ==========================================

Write-Host "`n[=== SSL PINNING PATCHER v1.0 ===]" -ForegroundColor Cyan
Write-Host "    APK Extraction & Patching Automation" -ForegroundColor Cyan
Write-Host "" -ForegroundColor Cyan

$search = Read-Host "`n[?] Enter App Name "

# 1. FIND THE PACKAGE
Write-Host "`n[STEP 1/7] Searching for package..." -ForegroundColor Magenta
Write-Host "---------------------------------------------" -ForegroundColor Gray
$packages = .\adb shell pm list packages | Select-String $search
if ($packages.Count -eq 0) { Write-Error "X No packages found."; exit }
if ($packages.Count -gt 1) {
    Write-Host "! Found multiple packages. Please specify:" -ForegroundColor Yellow
    $packages | ForEach-Object { Write-Host "  * $_" }
    exit
}

# Clean string "package:com.example" -> "com.example"
$pkgName = $packages.ToString().Replace("package:", "").Trim()
$confirm = Read-Host "`nV Target package found: [$pkgName]`n  Proceed? (y/n)"
if ($confirm -ne 'y') { exit }

# 2. PULL APKS
Write-Host "`n[STEP 2/7] Locating APK paths..." -ForegroundColor Magenta
Write-Host "---------------------------------------------" -ForegroundColor Gray
$rawPaths = .\adb shell pm path $pkgName
$cleanPaths = $rawPaths -replace "package:", ""

# Create clean temp workspace
if (Test-Path "temp_pull") { Remove-Item "temp_pull" -Recurse -Force }
New-Item -ItemType Directory -Force -Path "temp_pull" | Out-Null
if (Test-Path "target.zip") { Remove-Item "target.zip" -Force }
if (Test-Path "target.zip") { Remove-Item "target.zip" -Force }

Write-Host "[*] Pulling APKs from device..." -ForegroundColor Cyan
foreach ($path in $cleanPaths) {
    $p = $path.Trim()
    if ($p.Length -gt 0) {
        Write-Host "    > Pulling: $p"
        .\adb pull $p "temp_pull\" | Out-Null
    }
}

# 3. ZIP THEM
Write-Host "`n[STEP 3/7] Zipping into target.zip..." -ForegroundColor Magenta
Write-Host "---------------------------------------------" -ForegroundColor Gray
Compress-Archive -Path "temp_pull\*" -DestinationPath "target.zip" -Force
Rename-Item -Path "target.zip" -NewName "target.zip" -Force

# 4. RUN APK-MITM
Write-Host "`n[STEP 4/7] Running apk-mitm (SSL Pinning Bypass)..." -ForegroundColor Magenta
Write-Host "---------------------------------------------" -ForegroundColor Gray
Write-Host "    [i] apk-mitm: https://github.com/noncer/apk-mitm/releases`n" -ForegroundColor DarkGray
if (-not (Test-Path "target.zip")) { Write-Error "X Zip failed."; exit }

# Run the tool
cmd /c "apk-mitm target.zip"

# 5. PREPARE FOR INSTALL
Write-Host "`n[STEP 5/7] Extracting patched files..." -ForegroundColor Magenta
Write-Host "---------------------------------------------" -ForegroundColor Gray
if (Test-Path "final_install") { Remove-Item "final_install" -Recurse -Force }

# Smart check for output filename
$patchedFile = ""
if (Test-Path "target-patched.xapk") { $patchedFile = "target-patched.xapk" }
elseif (Test-Path "target-patched.zip") { $patchedFile = "target-patched.zip" }
elseif (Test-Path "target.zip-patched.xapk") { $patchedFile = "target.zip-patched.xapk" }

if ($patchedFile -eq "") {
    Write-Error "X apk-mitm finished but output file not found. Check folder manually."
    exit
}

Expand-Archive -Path $patchedFile -DestinationPath "final_install"

# 6. UNINSTALL OLD APP
Write-Host "`n[STEP 6/7] Uninstalling original app..." -ForegroundColor Magenta
Write-Host "---------------------------------------------" -ForegroundColor Gray
Write-Host "    Removing: $pkgName" -ForegroundColor Yellow
.\adb uninstall $pkgName

# 7. INSTALL PATCHED APP
Write-Host "`n[STEP 7/7] Installing PATCHED version..." -ForegroundColor Magenta
Write-Host "---------------------------------------------" -ForegroundColor Gray

# Use .\adb explicitly
$files = Get-ChildItem "final_install\*.apk" | ForEach-Object { 'final_install\' + $_.Name }
$installCmd = ".\adb install-multiple " + ($files -join " ")

# Execute install
Invoke-Expression $installCmd

Write-Host "`n[=== SUCCESS! Patched app installed! ===]" -ForegroundColor Green
Write-Host "        SSL Pinning is now disabled." -ForegroundColor Green
Write-Host ""