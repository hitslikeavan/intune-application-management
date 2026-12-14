#requires -Version 5.1
# Upload separately as a Win32 custom detection script. Run as the same user.
param([string]$Directory=[Environment]::GetFolderPath('DesktopDirectory'))
$ErrorActionPreference='Stop'
try {
    $path=Join-Path $Directory 'Service request (lab).url'
    $file=Get-Item -LiteralPath $path -Force
    if ($file.Attributes -band [IO.FileAttributes]::ReparsePoint) { exit 1 }
    $body="[InternetShortcut]`r`nURL=https://support.example.invalid/requests/new`r`n"
    if ([IO.File]::ReadAllText($path) -cne $body) { exit 1 }
    Write-Output 'Managed lab shortcut found'
    exit 0
} catch { exit 1 }
