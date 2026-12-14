#requires -Version 5.1
<#
.SYNOPSIS
Install or remove one lab shortcut in the current user's desktop.
.DESCRIPTION
Only the exact managed file is removable. Existing custom files are protected.
The default URL uses a non-resolving domain. Keep detection in sync.
#>
[CmdletBinding(SupportsShouldProcess)]
param([ValidateSet('Install','Remove')][string]$Mode='Install',
      [string]$Directory=[Environment]::GetFolderPath('DesktopDirectory'))
$ErrorActionPreference='Stop'
$folder=Get-Item -LiteralPath $Directory -Force
if (!$folder.PSIsContainer -or $folder.PSProvider.Name -ne 'FileSystem' -or
    ($folder.Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw 'Choose a normal desktop directory.' }
$target=Join-Path $folder.FullName 'Service request (lab).url'
$body="[InternetShortcut]`r`nURL=https://support.example.invalid/requests/new`r`n"
$exists=Test-Path -LiteralPath $target
if ($exists) {
    $entry=Get-Item -LiteralPath $target -Force
    if ($entry.PSIsContainer -or ($entry.Attributes -band [IO.FileAttributes]::ReparsePoint) -or
        [IO.File]::ReadAllText($target) -cne $body) { throw 'Existing file differs. No changes made.' }
}
if ($Mode -eq 'Install' -and !$exists) {
    if ($PSCmdlet.ShouldProcess($target,'Create lab shortcut')) {
        $stream=[IO.File]::Open($target,[IO.FileMode]::CreateNew,[IO.FileAccess]::Write,[IO.FileShare]::None)
        try { $data=[Text.Encoding]::ASCII.GetBytes($body); $stream.Write($data,0,$data.Length) }
        finally { $stream.Dispose() }
    }
} elseif ($Mode -eq 'Remove' -and $exists) {
    if ($PSCmdlet.ShouldProcess($target,'Remove matching lab shortcut')) { Remove-Item -LiteralPath $target -ErrorAction Stop }
}
