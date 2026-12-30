#requires -Version 7.0
$ErrorActionPreference = 'Stop'
$cases = @(
    'Correct,30,Fresh,Healthy'
    'Failed,10,Fresh,ClientImpact'
    'Unknown,,Missing,Unconfirmed'
    'Correct,,Missing,VisibilityGap'
    'Correct,179,Fresh,Healthy'
    'Correct,180,Stale,VisibilityGap'
    'Failed,240,Stale,ClientImpact'
    'Unknown,0,Fresh,Unconfirmed'
    'Correct,-1,ClockError,CheckClock'
)
foreach ($case in $cases) {
    $client,$age,$signal,$decision = $case.Split(',')
    $parameters = @{ Client = $client }
    if ($age.Length) { $parameters.AgeSeconds = [int]$age }
    $result = & "$PSScriptRoot/Get-NocHealth.ps1" @parameters
    if ($result.Telemetry -cne $signal -or $result.Decision -cne $decision -or
        $result.Review -ne ($decision -ne 'Healthy')) { throw "Unexpected result for $case" }
    "| $client | $age | $signal / $decision | $($result.Telemetry) / $($result.Decision) |"
}
