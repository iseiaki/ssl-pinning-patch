# SSL Pinning Patcher

Automate SSL/TLS pinning bypass on Android apps using `apk-mitm`. This PowerShell script streamlines the process of extracting, patching, and reinstalling APKs on your Android device.

## 🎯 Features

- **Automated APK Extraction** - Pulls APKs directly from connected Android device
- **SSL Pinning Bypass** - Uses `apk-mitm` to disable certificate pinning
- **Seamless Installation** - Uninstalls original app and installs patched version automatically
- **Color-Coded Output** - Clear visual feedback for each step

## 📋 Prerequisites

Before running this script, you need to install:

### 1. **ADB (Android Debug Bridge)**
   - Include in your system PATH or place in the same directory as the script

### 2. **apk-mitm**
   - Download from: [apk-mitm GitHub Releases](https://github.com/noncer/apk-mitm/releases)
   - Extract and add to your PATH or place in the same directory as the script
   - **Installation Guide**: Download the latest release and extract it

### 3. **WinRAR**
   - Download from: [WinRAR Official Website](https://www.winrar.com/)
   - Required for archive handling during patching process
   - Install to default location or ensure it's in your PATH

## 🚀 Usage

1. **Enable USB Debugging** on your Android device:
   - Settings → Developer Options → USB Debugging (enable)

2. **Connect your device** via USB to your computer

3. **Run the script**:
   ```powershell
   .\ssl-pinning-patcher.ps1
   ```

4. **Enter the app name** when prompted (e.g., `instagram`, `twitter`)

5. **Confirm the target package** when asked

6. **Wait for the process to complete** - The patched app will be automatically installed

## 🔍 What the Script Does

1. **Searches** for your target app on the connected device
2. **Pulls** all APK files from the device
3. **Zips** the APKs into a single archive
4. **Runs apk-mitm** to patch the app and bypass SSL pinning
5. **Extracts** the patched APK files
6. **Uninstalls** the original app from the device
7. **Installs** the patched version with SSL pinning disabled

## ⚙️ Requirements

- Windows 10/11 with PowerShell 5.0+
- Android device with USB Debugging enabled
- USB cable connection
- ~200MB free disk space (temporary files)

## 📝 Notes

- The original app will be uninstalled during the process
- Temporary files are cleaned up automatically
- Keep your device connected until the installation is complete
- Some apps may detect the patching - use responsibly

## ⚠️ Disclaimer

This tool is for educational and authorized security testing only. Unauthorized access to systems or modification of apps may violate laws and terms of service.

## 🐛 Troubleshooting

| Issue | Solution |
|-------|----------|
| "apk-mitm not found" | Download from [GitHub](https://github.com/noncer/apk-mitm/releases) and add to PATH |
| "No packages found" | Verify app name spelling and that the device is connected |
| "adb not found" | Download ADB from Android SDK and add to PATH |
| Installation fails | Try manually installing: `adb install-multiple final_install\*.apk` |

---

**Made for efficient SSL pinning bypass automation** 🔐
