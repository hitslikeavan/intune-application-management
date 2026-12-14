Describe 'Application contracts' {
    It 'withholds a false success on a partial install' {
        $r=& "$PSScriptRoot/../scripts/Get-AppPlan.ps1"
        if ($r[4].Action -ne 'Inspect detection' -or $r[2].Action -ne 'Context mismatch') { throw 'Wrong context' }
    }
    It 'keeps a pending reboot distinct from failure' {
        $r=& "$PSScriptRoot/../scripts/Get-AppPlan.ps1"
        if ($r[3].Action -ne 'Recheck after restart' -or $r[1].Action -ne 'Check patch target') { throw 'Bad restart handling' }
    }
    It 'selects only the machine package owned by WinGet' {
        $r=@(& "$PSScriptRoot/../scripts/Get-WinGetReview.ps1")
        if ($r.Count -ne 1 -or $r[0].PackageId -ne '7zip.7zip') { throw 'Ownership conflict' }
    }
    It 'installs twice and removes one matching link in an isolated directory' {
        $dir=(Get-Item TestDrive:\).FullName
        $set="$PSScriptRoot/../scripts/package/Set-SupportLink.ps1"
        & $set -Directory $dir
        & $set -Directory $dir
        $path=Join-Path $dir 'Service request (lab).url'
        if (!(Test-Path -LiteralPath $path)) { throw 'Missing link' }
        $null=& "$PSScriptRoot/../scripts/detection/Detect-SupportLink.ps1" -Directory $dir
        if ($LASTEXITCODE -ne 0) { throw 'Undetected link' }
        & $set -Directory $dir -Mode Remove
        if (Test-Path -LiteralPath $path) { throw 'Remove failed' }
    }
    It 'protects a user-edited file' {
        $dir=(Get-Item TestDrive:\).FullName
        $path=Join-Path $dir 'Service request (lab).url'
        [IO.File]::WriteAllText($path,'local edit')
        $held=$false
        try { & "$PSScriptRoot/../scripts/package/Set-SupportLink.ps1" -Directory $dir -Mode Remove }
        catch { $held=$_.Exception.Message -match 'differs' }
        if (!$held -or [IO.File]::ReadAllText($path) -ne 'local edit') { throw 'Unsafe deletion' }
    }
}
