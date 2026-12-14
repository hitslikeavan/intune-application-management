#requires -Version 5.1
# Preview allow-listed machine tools. Recheck applicability before any upgrade.
[CmdletBinding()]
param([string]$Config="$PSScriptRoot/../configurations/ownership.csv",[switch]$Inspect)
$ErrorActionPreference='Stop'
$apps=Import-Csv -LiteralPath $Config
foreach ($app in $apps) {
    if ($app.Owner -ne 'WinGet' -or $app.Scope -ne 'Machine') { continue }
    if ($app.PackageId -notmatch '^[a-zA-Z0-9][a-zA-Z0-9._-]+$') { throw 'Invalid package ID' }
    if ($Inspect) {
        if ([Security.Principal.WindowsIdentity]::GetCurrent().IsSystem) { throw 'Inspect from an interactive session.' }
        $tool=Get-Command winget.exe -CommandType Application -ErrorAction Stop
        & $tool.Source list --id $app.PackageId --exact --source winget --scope machine --disable-interactivity
        if ($LASTEXITCODE -ne 0) { throw 'Inspection incomplete. Check installation and source availability.' }
    } else { $app }
}
