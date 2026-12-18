BHAVIN CLEANUP TOOL
===================

Version: 1.0
Platform: Windows 10 and Windows 11
Project: BHAVIN CLEANUP TOOL

ABOUT
-----
Bhavin Cleanup Tool is a PowerShell-based Windows maintenance utility. It removes selected temporary files and cache data from supported Windows locations and displays a cleanup summary.

FEATURES
--------
- User temporary files (%TEMP%)
- Windows system temporary files (administrator required)
- Windows Prefetch folder (administrator required)
- Recycle Bin
- Windows Update download cache (administrator required)
- Windows thumbnail and icon cache
- Windows memory dump files (administrator required)
- Browser cache folders for supported Chrome, Firefox, Brave and Opera
  locations

IMPORTANT SAFETY INFORMATION
----------------------------
This tool permanently deletes files from the cleanup locations listed above. Review the cleanup targets before running it. Do not run cleanup while you need files stored in temporary folders or browser cache.

- Close supported browsers before cleanup. Files currently in use may not be removed.
- Some Windows locations require administrator privileges. Without elevated permissions, those locations are skipped.
- Removing the Windows Update download cache does not uninstall Windows updates, but Windows may need to download update files again.
- Clearing the Recycle Bin permanently removes its contents.
- Memory dump files can be useful for diagnosing system crashes. Keep them if you or a technician may need them for troubleshooting.
- The tool does not guarantee that every locked or protected file will be deleted.

FILES INCLUDED
--------------
Bhavin Cleanup Tool.exe
    Executable included in this ZIP archive.

CleanupScript.ps1
    PowerShell source script used by the utility.

Build_EXE.ps1
    PowerShell script for building the executable with the PS2EXE module.

HOW TO RUN THE INCLUDED EXECUTABLE
----------------------------------
Download .exe
1. Right-click "Bhavin Cleanup Tool.exe".
2. Choose "Run as administrator" if you want the tool to attempt cleanup of protected system locations.
3. Review the console output and cleanup summary.
4. Wait for the tool to finish.

TROUBLESHOOTING
---------------
- If a protected location is skipped, close the tool and run it with administrator privileges.
- If some files remain, they may be locked by Windows or another program. Close the related application and try again.
- If PowerShell blocks a local script, verify that the files came from your trusted project source before changing execution-policy settings.
- If the executable is blocked by Windows security software, do not bypass the warning automatically. Verify the file and its source first.

DISCLAIMER
----------
This utility is provided as-is, without warranty. Use it at your own risk. The author is not responsible for data loss, system problems, or other damage resulting from its use. Back up important data before running system-cleanup utilities.

BHAVIN CLEANUP TOOL
Thank you for using this utility.
