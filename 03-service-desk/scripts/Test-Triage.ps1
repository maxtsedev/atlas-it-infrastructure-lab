<#
.SYNOPSIS
    Check priority assignments and deadlines using a fixed simulation.
.EXAMPLE
    ./03-service-desk/scripts/Test-Triage.ps1
.NOTES
    Run from the repository root. No live lab access is required.
#>
$ErrorActionPreference='Stop'
$matrix=@(@(4,3,2),@(3,2,2),@(2,2,1))
function Get-DeskTarget {
 param([ValidateRange(1,3)][int]$Impact,[ValidateRange(1,3)][int]$Urgency,[datetimeoffset]$Opened)
 $n=$matrix[$Impact-1][$Urgency-1]
 [pscustomobject]@{Priority="P$n";Own=$Opened.AddMinutes(@(15,30,240,480)[$n-1]);Resolve=$Opened.AddHours(@(4,8,24,72)[$n-1])}
}
$start=[datetimeoffset]'2026-12-22T09:00:00+11:00'
$actual=foreach($i in 1..3){foreach($u in 1..3){(Get-DeskTarget $i $u $start).Priority}}
if(($actual -join ',') -ne 'P4,P3,P2,P3,P2,P2,P2,P2,P1'){throw 'Matrix mismatch'}
$rejected=$false
try {Get-DeskTarget 4 1 $start} catch [System.Management.Automation.ParameterBindingException] {$rejected=$true}
if(!$rejected){throw 'Invalid impact accepted'}
$pair=@((Get-DeskTarget 1 1 $start),(Get-DeskTarget 3 3 $start)) | Sort-Object Own
if($pair[0].Priority -ne 'P1' -or $pair[0].Own -ne $start.AddMinutes(15) -or $pair[0].Resolve -ne $start.AddHours(4) -or $pair[1].Own -ne $start.AddHours(8) -or $pair[1].Resolve -ne $start.AddDays(3)){throw 'Deadline mismatch'}
"$(Get-Date -Format o) PowerShell $($PSVersionTable.PSVersion) | Simulator | 9 cells OK | invalid impact rejected"
$pair | ForEach-Object {"$($_.Priority) own $($_.Own.ToString('o')) resolve $($_.Resolve.ToString('o'))"}
