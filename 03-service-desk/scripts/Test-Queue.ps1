<#
.SYNOPSIS
    Validate the reviewed ticket register without contacting GLPI.
.EXAMPLE
    ./03-service-desk/scripts/Test-Queue.ps1
.NOTES
    Run from the repository root. No live lab access is required.
#>
# Validate reviewed rows without contacting GLPI.
[CmdletBinding()]
param([string]$Path=(Join-Path $PSScriptRoot '../evidence/tickets-reviewed.csv'))
$ErrorActionPreference='Stop'
$rows=@(Import-Csv $Path)
if(!$rows.Count){throw 'Empty register'}
foreach($key in 'Id','Plan','Source'){
    if($rows | Group-Object $key | Where-Object { !$_.Name -or $_.Count -gt 1 }){throw "Missing or duplicate $key"}
}
foreach($r in $rows){
    if($r.Id -notmatch '^[1-9]\d*$' -or $r.Plan -notmatch '^Q\d{2}$' -or $r.Priority -notmatch '^P[1-4]$'){throw "Invalid identifiers or priority $($r.Id)"}
    if($r.Status -notin 'Processing','Pending','New','Solved','Closed' -or $r.VerifiedFault -notin '0','1'){throw 'Invalid status or credit'}
    if(!$r.Asset -or !$r.Category -or !$r.Owner -or !$r.Outcome){throw "Incomplete row $($r.Id)"}
    $open=[datetime]::ParseExact($r.OpenedDisplay,'yyyy-MM-dd HH:mm:ss',$null)
    if($r.Status -in 'Solved','Closed'){
        if([datetime]::ParseExact($r.SolvedDisplay,'yyyy-MM-dd HH:mm:ss',$null) -lt $open){throw 'Time order'}
    }elseif($r.SolvedDisplay){throw 'Open ticket with solution time'}
    if($r.VerifiedFault -eq '1' -and ($r.Mode -notin 'Guided','Independent' -or !$r.SolvedDisplay -or $r.Source -match '^P01-|^M365')){throw 'Invalid fault credit'}
}
$rows | Group-Object Category | Sort-Object Name | Select-Object Name,Count
"Logged=$($rows.Count) Processing=$(@($rows | Where-Object Status -eq Processing).Count) Solved=$(@($rows | Where-Object Status -eq Solved).Count) Closed=$(@($rows | Where-Object Status -eq Closed).Count) UniqueFaults=$(($rows | Measure-Object VerifiedFault -Sum).Sum)"
