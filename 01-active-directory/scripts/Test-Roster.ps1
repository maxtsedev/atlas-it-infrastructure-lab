<#
.SYNOPSIS
    Validate the fictional roster and its department totals.
.EXAMPLE
    ./01-active-directory/scripts/Test-Roster.ps1
.NOTES
    Run from the repository root. No live lab access is required.
#>
[CmdletBinding()]
param([string]$Path = (Join-Path $PSScriptRoot 'employees.csv'))
$ErrorActionPreference = 'Stop'
$roles = @{HR='HR Officer'; Sales='Sales Consultant'; Finance='Accounts Officer'; IT='Support Analyst'}
$totals = @{HR=5; Sales=30; Finance=8; IT=7}
$seen = @{}
$rows = @(Import-Csv -LiteralPath $Path -Encoding UTF8)
foreach ($row in $rows) {
    $id = $row.EmployeeID
    if ($id -cnotmatch '^E0(0[1-9]|[1-4][0-9]|50)$') { throw "Invalid EmployeeID $id" }
    if ($seen.ContainsKey($id)) { throw "Duplicate EmployeeID $id" }
    $dept = $row.Department
    if ($dept -cnotin $roles.Keys) { throw "Invalid department for $id" }
    if ($row.Title -cne $roles[$dept]) { throw "Wrong role for $id" }
    if ($row.Office -cnotin 'SYD','MEL') { throw "Invalid office for $id" }
    foreach ($name in @($row.GivenName,$row.Surname)) {
        if ([string]::IsNullOrWhiteSpace($name)) { throw "Missing name for $id" }
    }
    $seen[$id] = $dept
}
if ($rows.Count -ne 50) { throw 'Expected 50 employees' }
foreach ($d in $totals.Keys) {
    if (@($rows | Where-Object Department -eq $d).Count -ne $totals[$d]) { throw "Wrong count for $d" }
}
if ($seen.E017 -ne 'Sales' -or $seen.E018 -ne 'Sales' -or $seen.E041 -ne 'Finance') {
    throw 'REQ-001 baseline changed'
}
$rows | Group-Object Department,Office | Sort-Object Name | Select-Object Name,Count
