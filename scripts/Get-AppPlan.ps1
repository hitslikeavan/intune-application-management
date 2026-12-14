#requires -Version 5.1
# Reconcile installer results, context and independent detection.
[CmdletBinding()]
param([string]$Path="$PSScriptRoot/../examples/apps.csv")
$ErrorActionPreference='Stop'
foreach ($r in (Import-Csv -LiteralPath $Path)) {
    $action=if ($r.Fresh -ne 'Yes') {'Await check-in'}
        elseif ($r.Scope -notin 'Machine','User' -or $r.Context -notin 'User','System') {'Review scope'}
        elseif (($r.Scope -eq 'User') -ne ($r.Context -eq 'User')) {'Context mismatch'}
        elseif ($r.ExitCode -eq '1642') {'Check patch target'}
        elseif ($r.ExitCode -in '1603','0x80070643') {'Inspect installer log'}
        elseif ($r.ExitCode -in '3010','1641') {'Recheck after restart'}
        elseif ($r.ExitCode -ne '0') {'Review exit code'}
        elseif ($r.Detection -ne 'Present') {'Inspect detection'}
        else {'Detected'}
    [pscustomobject]@{Application=$r.App;Channel=$r.Channel;Evidence=$r.Detection;Action=$action}
}
