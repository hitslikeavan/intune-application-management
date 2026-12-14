[← Project overview](../README.md) · [Troubleshooting](troubleshooting.md) · [Security and rollback](security-considerations.md)

# Packaging applications and proving they installed

**Implementation guide** · Enterprise experience

I worked with Chrome, Edge, Adobe Reader, 7-Zip and custom Win32 packages. I investigated installer codes, tested detection rules and worked on WinGet maintenance. The downloadable package recreates the shortcut with a fictional URL under the current user's desktop.

![Installer result · Independent detection · State matches? · Inspect evidence · Accept install](../diagrams/decision.svg)

**On this page**  
Build the shortcut in an isolated directory · Configure the lab Win32 app · Separate update ownership · Technical references

## Build the shortcut in an isolated directory

The historical project involved an actual support portal. The lab uses a reserved, non-resolving URL. It intentionally models a user-scoped shortcut with no company icon, branding or production destination. Work in an ordinary test account.

```powershell
$dir = New-Item -ItemType Directory -Path (Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString()))
$set = './scripts/package/Set-SupportLink.ps1'
& $set -Directory $dir.FullName -WhatIf
& $set -Directory $dir.FullName
& $set -Directory $dir.FullName
& ./scripts/detection/Detect-SupportLink.ps1 -Directory $dir.FullName
$LASTEXITCODE
& $set -Directory $dir.FullName -Mode Remove
```

Expect one link after two installations, a detection message and exit code 0. Removal refuses a customized file. A real shortcut would need an approved HTTPS destination and a check of the final page after authentication. Update both the installer and detector together.

## Configure the lab Win32 app

1. Use Microsoft's Win32 Content Prep Tool with `scripts/package` as the input folder, `Set-SupportLink.ps1` as the setup file and an output directory outside the input. Keep any generated package outside source control.
2. Select **User** install behavior. The install command is `powershell.exe -NoProfile -NonInteractive -File .\Set-SupportLink.ps1 -Mode Install`. Use the same command with `-Mode Remove` to uninstall. Respect the organization's script signing requirements.
3. Upload [the detection script](../scripts/detection/Detect-SupportLink.ps1) separately as a custom rule. A matching link writes a message and exits 0. A miss exits 1. The detector handles the default desktop in the current user session.
4. Assign one test user. Capture install, repeat, user edit, removal and reinstall outcomes. Removing a required assignment alone is insufficient to demonstrate an uninstall. Check the actual assignment intent, management extension logs and delivered state before repeating.

## Separate update ownership

Use `./scripts/Get-WinGetReview.ps1` to preview the [ownership file](../configurations/ownership.csv). Add `-Inspect` only in an authorized Windows session with WinGet and configured sources. It lists machine packages assigned to WinGet. No upgrade occurs. Keep catalog-managed Chrome and vendor-managed Edge outside that job.

For driver maintenance I would use a separate Dell Command Update pilot with model eligibility, power, reboot and maintenance-window checks. I have kept firmware changes outside the shortcut package.

## Technical references

[Win32 app configuration](https://learn.microsoft.com/en-us/intune/intune-service/apps/apps-win32-add) · [WinGet inventory](https://learn.microsoft.com/en-us/windows/package-manager/winget/list) · [Intune Remediations](https://learn.microsoft.com/en-us/intune/intune-service/fundamentals/remediations)
