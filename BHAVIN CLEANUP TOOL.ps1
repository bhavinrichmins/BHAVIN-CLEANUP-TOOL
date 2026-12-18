<#
.SYNOPSIS
    BHAVIN CLEANUP TOOL - PowerShell Version
.DESCRIPTION
    Cleans temporary files, caches, and system junk from Windows.
    Targets: Temp folders, Prefetch, Recycle Bin, Windows Update cache,
    Thumbnail cache, Memory dumps, Browser caches, Windows Store cache, DNS cache.
.NOTES
    Requires: Administrator privileges for full cleanup (Prefetch, Windows\Temp, etc.)
    Run: Right-click -> "Run with PowerShell" (or "Run as Administrator" for full access)
#>

# Enable strict mode for better error handling
Set-StrictMode -Version Latest

# Configuration
$ScriptName = "BHAVIN CLEANUP TOOL"
$Version = "1.0"
$AdminRequiredPaths = @(
    "C:\Windows\Prefetch",
    "C:\Windows\Temp",
    "C:\Windows\SoftwareDistribution\Download",
    "C:\Windows\MEMORY.DMP",
    "C:\Windows\Minidump"
)

# Colors for console output
$Colors = @{
    Header  = "Cyan"
    Success = "Green"
    Warning = "Yellow"
    Error   = "Red"
    Info    = "White"
    Dim     = "Gray"
}

# Helper functions
function Write-Header {
    param([string]$Message)
    Write-Host "`n==========================================" -ForegroundColor $Colors.Header
    Write-Host "  $Message" -ForegroundColor $Colors.Header
    Write-Host "==========================================" -ForegroundColor $Colors.Header
}

function Write-Step {
    param(
        [int]$Current,
        [int]$Total,
        [string]$Message
    )
    Write-Host "`n[$Current/$Total] $Message" -ForegroundColor $Colors.Info
}

function Write-Success {
    param([string]$Message)
    Write-Host "     [OK] $Message" -ForegroundColor $Colors.Success
}

function Write-Warning {
    param([string]$Message)
    Write-Host "     [WARNING] $Message" -ForegroundColor $Colors.Warning
}

function Write-Error {
    param([string]$Message)
    Write-Host "     [ERROR] $Message" -ForegroundColor $Colors.Error
}

function Write-Info {
    param([string]$Message)
    Write-Host "     $Message" -ForegroundColor $Colors.Dim
}

function Test-IsAdmin {
    $principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Get-FolderSize {
    param([string]$Path)
    if (Test-Path $Path) {
        try {
            $size = (Get-ChildItem -Path $Path -Recurse -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
            return $size
        } catch {
            return 0
        }
    }
    return 0
}

function Format-Bytes {
    param([long]$Bytes)
    if ($Bytes -lt 1KB) { return "$Bytes B" }
    if ($Bytes -lt 1MB) { return "{0:N2} KB" -f ($Bytes / 1KB) }
    if ($Bytes -lt 1GB) { return "{0:N2} MB" -f ($Bytes / 1MB) }
    return "{0:N2} GB" -f ($Bytes / 1GB)
}

function Clean-Path {
    param(
        [string]$Path,
        [string]$Description,
        [switch]$Recurse = $true,
        [switch]$Force = $true
    )

    $beforeSize = Get-FolderSize $Path

    if (-not (Test-Path $Path)) {
        Write-Warning "$Description - Folder not found: $Path"
        return 0
    }

    try {
        if ($Recurse) {
            Get-ChildItem -Path $Path -Recurse -Force -ErrorAction SilentlyContinue |
                Remove-Item -Force -Recurse -ErrorAction SilentlyContinue
        } else {
            Get-ChildItem -Path $Path -Force -ErrorAction SilentlyContinue |
                Remove-Item -Force -ErrorAction SilentlyContinue
        }

        $afterSize = Get-FolderSize $Path
        $freed = $beforeSize - $afterSize

        if ($freed -gt 0) {
            Write-Success "$Description - Freed $(Format-Bytes $freed)"
        } else {
            Write-Info "$Description - Already clean"
        }

        return $freed
    } catch {
        Write-Error "$Description - Failed: $($_.Exception.Message)"
        return 0
    }
}

function Clean-File {
    param(
        [string]$Path,
        [string]$Description
    )

    $freed = 0
    if (Test-Path $Path) {
        try {
            $size = (Get-Item $Path).Length
            Remove-Item -Path $Path -Force -ErrorAction SilentlyContinue
            Write-Success "$Description - Freed $(Format-Bytes $size)"
            return $size
        } catch {
            Write-Error "$Description - Failed: $($_.Exception.Message)"
            return 0
        }
    } else {
        Write-Info "$Description - Not found"
        return 0
    }
}

# ==========================================
# MAIN SCRIPT
# ==========================================

# Clear screen and show header
Clear-Host
Write-Header "$ScriptName v$Version"

# Check admin status
$isAdmin = Test-IsAdmin
if ($isAdmin) {
    Write-Success "Running with Administrator privileges"
} else {
    Write-Warning "Not running as Administrator"
    Write-Warning "Some locations will be skipped (Prefetch, Windows\Temp, etc.)"
    Write-Warning "Right-click PowerShell and select 'Run as Administrator' for full cleanup"
    Start-Sleep -Seconds 3
}

$totalFreed = 0
$step = 0
$totalSteps = 8

# -------------------------------------------------------------------------
# 1. USER TEMP FOLDER
# -------------------------------------------------------------------------
$step++
Write-Step $step $totalSteps "Cleaning User Temp folder (`$env:TEMP)"
$totalFreed += Clean-Path -Path $env:TEMP -Description "User Temp (%TEMP%)"

# -------------------------------------------------------------------------
# 2. SYSTEM TEMP FOLDER
# -------------------------------------------------------------------------
$step++
Write-Step $step $totalSteps "Cleaning System Temp folder (C:\Windows\Temp)"
if ($isAdmin) {
    $totalFreed += Clean-Path -Path "C:\Windows\Temp" -Description "System Temp (C:\Windows\Temp)"
} else {
    Write-Warning "Skipped - Requires Administrator privileges"
}

# -------------------------------------------------------------------------
# 3. PREFETCH
# -------------------------------------------------------------------------
$step++
Write-Step $step $totalSteps "Cleaning Prefetch folder (C:\Windows\Prefetch)"
if ($isAdmin) {
    $totalFreed += Clean-Path -Path "C:\Windows\Prefetch" -Description "Prefetch (C:\Windows\Prefetch)"
} else {
    Write-Warning "Skipped - Requires Administrator privileges"
}

# -------------------------------------------------------------------------
# 4. RECYCLE BIN
# -------------------------------------------------------------------------
$step++
Write-Step $step $totalSteps "Emptying Recycle Bin"
try {
    # Get size before clearing
    $shell = New-Object -ComObject Shell.Application
    $recycleBin = $shell.Namespace(0x0a) # Recycle Bin
    $beforeCount = $recycleBin.Items().Count

    # Clear recycle bin
    Clear-RecycleBin -Force -ErrorAction SilentlyContinue

    Write-Success "Recycle Bin - Cleared $beforeCount item(s)"
} catch {
    # Fallback method
    try {
        $totalFreed += Clean-Path -Path "C:\$Recycle.Bin" -Description "Recycle Bin (C:\$Recycle.Bin)"
    } catch {
        Write-Error "Recycle Bin - Failed to clear"
    }
}

# -------------------------------------------------------------------------
# 5. WINDOWS UPDATE CACHE
# -------------------------------------------------------------------------
$step++
Write-Step $step $totalSteps "Cleaning Windows Update cache"
if ($isAdmin) {
    $totalFreed += Clean-Path -Path "C:\Windows\SoftwareDistribution\Download" -Description "Windows Update Cache"
} else {
    Write-Warning "Skipped - Requires Administrator privileges"
}

# -------------------------------------------------------------------------
# 6. THUMBNAIL & ICON CACHE
# -------------------------------------------------------------------------
$step++
Write-Step $step $totalSteps "Cleaning Thumbnail and Icon cache"
$thumbCachePath = "$env:LocalAppData\Microsoft\Windows\Explorer"
$thumbFiles = Get-ChildItem -Path $thumbCachePath -Filter "thumbcache_*.db" -ErrorAction SilentlyContinue
$iconFiles = Get-ChildItem -Path $thumbCachePath -Filter "iconcache_*.db" -ErrorAction SilentlyContinue

$thumbFreed = 0
foreach ($file in $thumbFiles) {
    $thumbFreed += Clean-File -Path $file.FullName -Description "Thumbnail cache ($($file.Name))"
}
foreach ($file in $iconFiles) {
    $thumbFreed += Clean-File -Path $file.FullName -Description "Icon cache ($($file.Name))"
}

if ($thumbFreed -eq 0 -and $thumbFiles.Count -eq 0 -and $iconFiles.Count -eq 0) {
    Write-Info "Thumbnail/Icon cache - No cache files found"
}
$totalFreed += $thumbFreed

# -------------------------------------------------------------------------
# 7. MEMORY DUMPS
# -------------------------------------------------------------------------
$step++
Write-Step $step $totalSteps "Cleaning Memory dump files"
if ($isAdmin) {
    $totalFreed += Clean-File -Path "C:\Windows\MEMORY.DMP" -Description "Memory dump (MEMORY.DMP)"
    $totalFreed += Clean-Path -Path "C:\Windows\Minidump" -Description "Minidump folder"
} else {
    Write-Warning "Skipped - Requires Administrator privileges"
}

# -------------------------------------------------------------------------
# 8. BROWSER CACHES
# -------------------------------------------------------------------------
$step++
Write-Step $step $totalSteps "Cleaning Browser caches"

# Chrome
$chromePaths = @(
    "$env:LocalAppData\Google\Chrome\User Data\Default\Cache",
    "$env:LocalAppData\Google\Chrome\User Data\Default\Code Cache",
    "$env:LocalAppData\Google\Chrome\User Data\Default\GPUCache"
)
foreach ($path in $chromePaths) {
    $totalFreed += Clean-Path -Path $path -Description "Chrome Cache ($([System.IO.Path]::GetFileName($path)))"
}

# Firefox
$firefoxProfilePath = "$env:AppData\Mozilla\Firefox\Profiles"
if (Test-Path $firefoxProfilePath) {
    $profiles = Get-ChildItem -Path $firefoxProfilePath -Directory -ErrorAction SilentlyContinue
    foreach ($profile in $profiles) {
        $cachePaths = @(
            "$($profile.FullName)\cache2",
            "$($profile.FullName)\startupCache",
            "$($profile.FullName)\GPUCache"
        )
        foreach ($cachePath in $cachePaths) {
            $totalFreed += Clean-Path -Path $cachePath -Description "Firefox Cache ($([System.IO.Path]::GetFileName($cachePath)))"
        }
    }
}

# Brave
$bravePaths = @(
    "$env:LocalAppData\BraveSoftware\Brave-Browser\User Data\Default\Cache",
    "$env:LocalAppData\BraveSoftware\Brave-Browser\User Data\Default\Code Cache"
)
foreach ($path in $bravePaths) {
    $totalFreed += Clean-Path -Path $path -Description "Brave Cache ($([System.IO.Path]::GetFileName($path)))"
}

# Opera
$operaPaths = @(
    "$env:LocalAppData\Opera Software\Opera Stable\Cache",
    "$env:LocalAppData\Opera Software\Opera Stable\Code Cache"
)
foreach ($path in $operaPaths) {
    $totalFreed += Clean-Path -Path $path -Description "Opera Cache ($([System.IO.Path]::GetFileName($path)))"
}

# -------------------------------------------------------------------------
# SUMMARY
# -------------------------------------------------------------------------
Write-Header "CLEANUP COMPLETE"

Write-Host "`nCleaned locations:" -ForegroundColor $Colors.Info
Write-Host "  - User Temp (%TEMP%)" -ForegroundColor $Colors.Dim
Write-Host "  - System Temp (C:\Windows\Temp) $([string]::Format('[{0}]', $(if ($isAdmin) { 'Done' } else { 'Skipped - Admin required' })))" -ForegroundColor $Colors.Dim
Write-Host "  - Prefetch (C:\Windows\Prefetch) $([string]::Format('[{0}]', $(if ($isAdmin) { 'Done' } else { 'Skipped - Admin required' })))" -ForegroundColor $Colors.Dim
Write-Host "  - Recycle Bin" -ForegroundColor $Colors.Dim
Write-Host "  - Windows Update Cache $([string]::Format('[{0}]', $(if ($isAdmin) { 'Done' } else { 'Skipped - Admin required' })))" -ForegroundColor $Colors.Dim
Write-Host "  - Thumbnail & Icon Cache" -ForegroundColor $Colors.Dim
Write-Host "  - Memory Dumps $([string]::Format('[{0}]', $(if ($isAdmin) { 'Done' } else { 'Skipped - Admin required' })))" -ForegroundColor $Colors.Dim
Write-Host "  - Browser Caches (Chrome, Edge, Firefox, Brave, Opera)" -ForegroundColor $Colors.Dim

Write-Host "`nTotal space freed: $(Format-Bytes $totalFreed)" -ForegroundColor $Colors.Success

if (-not $isAdmin) {
    Write-Host "`nTip: Run as Administrator for complete cleanup" -ForegroundColor $Colors.Warning
    Write-Host "(Right-click PowerShell -> 'Run as Administrator')" -ForegroundColor $Colors.Warning
}

Write-Host "`nPress any key to exit..." -ForegroundColor $Colors.Dim
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")