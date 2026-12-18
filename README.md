# 🧹 BHAVIN CLEANUP TOOL

![Version](https://img.shields.io/badge/version-1.0-blue.svg)
![Platform](https://img.shields.io/badge/platform-Windows%2010%20%7C%20Windows%2011-0078D6.svg)
![Built With](https://img.shields.io/badge/built%20with-PowerShell-5391FE.svg)

A lightweight, PowerShell-based maintenance utility for **Windows 10** and **Windows 11** that clears selected temporary files and cache directories, then displays a clear cleanup summary.

---

## 📋 Table of Contents

- [About](#about)
- [Features](#features)
- [Important Safety Information](#important-safety-information)
- [Files Included](#files-included)
- [How to Run the Executable](#how-to-run-the-executable)
- [How to Rebuild the Executable](#how-to-rebuild-the-executable)
- [Troubleshooting](#troubleshooting)
- [Disclaimer](#disclaimer)

---

## 📖 About

**Bhavin Cleanup Tool** is a PowerShell-based Windows maintenance utility designed to remove selected temporary files and cache data from supported Windows locations and present a cleanup summary once finished.

---

## ✨ Features

- **User Temporary Files:** Cleans `%TEMP%`
- **Windows System Temporary Files:** Cleans system temp directories *(Administrator required)*
- **Windows Prefetch Folder:** Cleans Prefetch data *(Administrator required)*
- **Recycle Bin:** Empties deleted items
- **Windows Update Download Cache:** Clears downloaded update cache *(Administrator required)*
- **Windows Thumbnail & Icon Cache:** Refreshes cached thumbnails and icons
- **Windows Memory Dump Files:** Removes crash dump files *(Administrator required)*
- **Browser Cache Folders:** Cleans cache directories for supported **Chrome**, **Firefox**, **Brave**, and **Opera** installations

---

## ⚠️ Important Safety Information

> **Permanent Deletion Warning:** This tool permanently deletes files from the cleanup locations listed above. Review all cleanup targets before running it, and do not run cleanup while you need files stored in temporary folders or browser caches.

- **Close active browsers first:** Close supported browsers before running cleanup; files currently in use may not be removed.
- **Elevation behavior:** Some Windows locations require administrator privileges. Without elevated permissions, those locations are skipped.
- **Windows Update cache:** Removing the Windows Update download cache does **not** uninstall Windows updates, though Windows may need to download update files again later.
- **Recycle Bin:** Clearing the Recycle Bin permanently removes its contents.
- **Memory dumps:** Memory dump files can help diagnose system crashes. Keep them if you or a technician may need them for troubleshooting.
- **Locked files:** The utility does not guarantee that every locked or protected file will be deleted.

---

## 📁 Files Included

| File | Description |
| :--- | :--- |
| `Bhavin Cleanup Tool.exe` | Windows executable (when included in the release package) |
| `CleanupScript.ps1` | PowerShell source script used by the utility |
| `Build_EXE.ps1` | PowerShell script for building the executable with PS2EXE |
| `README.md` | Project documentation |

---

## 🚀 How to Run the Executable

1. Extract the complete **ZIP archive** into a folder.
2. Right-click **`Bhavin Cleanup Tool.exe`**.
3. Select **Run as administrator** if you want the tool to attempt cleanup of protected system locations.
4. Review the console output and cleanup summary.
5. Wait for the tool to finish.

---

## 🛠️ How to Rebuild the Executable

1. Use a **Windows 10** or **Windows 11** PC.
2. Ensure **PowerShell** and **internet access** are available for the initial **PS2EXE** module installation.
3. Keep `Build_EXE.ps1` and `CleanupScript.ps1` in the same folder.
4. Open PowerShell in that folder and run:

   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Build_EXE.ps1
   ```

5. The build script generates **`Bhavin Cleanup Tool.exe`** in the same folder.

> **Note:** `Build_EXE.ps1` installs the **PS2EXE** module from the PowerShell Gallery if it is not already installed. Internet access is required for the first build unless the module is already present.

---

## 🔧 Troubleshooting

- **A protected location is skipped:** Close the tool and run it again with **administrator privileges**

## ⭐ Support the Project

If you find **BHAVIN CLEANUP TOOL** useful:

-   Give this repository a ⭐ Star.
-   Share the project with others.
-   Report bugs and suggest improvements.
-   Contribute ideas for future versions.

Every bit of support helps improve the project!

------------------------------------------------------------------------

### ❤️ Developed by Bhavin Patel

**BHAVIN CLEANUP TOOL V1.0.3 -- Simplify Windows. Manage Smarter.**

Thank you for using BHAVIN TOOL PRO! 🚀
