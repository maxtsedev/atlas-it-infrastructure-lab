& {
$ErrorActionPreference = 'Stop'
if ($env:COMPUTERNAME -ne 'SYD-DC01' -or (Get-ADDomain).DNSRoot -ne 'ad.atlas.test') { throw 'Use SYD-DC01' }
$root = 'OU=ATLAS,DC=ad,DC=atlas,DC=test'
$staff = "OU=Employees,$root"
$salesOU = "OU=Sales,$staff"
$financeOU = "OU=Finance,$staff"
$disabledOU = "OU=Disabled,$root"
$joinerId = 'test.ad05.joiner'
$deptGroupSales = Get-ADGroup GG_Sales
$deptGroupFinance = Get-ADGroup GG_Finance
$fields = 'EmployeeID','Department','Title','MemberOf','Description'
$employee = Get-ADUser E017 -Properties $fields
$joiner = Get-ADUser $joinerId -Properties $fields
$originalPeers = @{}
foreach ($peerId in 'E018','E041') {
    $originalPeers[$peerId] = Get-ADUser $peerId -Properties $fields
}
function Assert-EmployeePlacement($user,$department,$unit,$group) {
    if (!$user.Enabled -or $user.Department -ne $department -or
        $user.DistinguishedName -ne "CN=$($user.SamAccountName),$unit" -or
        $user.MemberOf.Count -ne 1 -or $group.DistinguishedName -notin $user.MemberOf) {
        throw "Review directory state for $($user.SamAccountName)"
    }
}
Assert-EmployeePlacement $employee Sales $salesOU $deptGroupSales
Assert-EmployeePlacement $joiner Sales $salesOU $deptGroupSales
Assert-EmployeePlacement $originalPeers.E018 Sales $salesOU $deptGroupSales
Assert-EmployeePlacement $originalPeers.E041 Finance $financeOU $deptGroupFinance
if ($employee.EmployeeID -ne 'E017' -or $joiner.EmployeeID -or
    $joiner.Description -ne 'ATLAS AD-05 JML-001 disposable Sales joiner') {
    throw 'Unexpected identities'
}
Get-ADOrganizationalUnit $disabledOU | Out-Null
$targets = 'ATLAS\E017',"ATLAS\$joinerId"
function Get-AtlasChangeSessions {
    Get-SmbSession | Where-Object ClientUserName -in $targets
}
function Close-AtlasChangeSessions {
    $sessions = @(Get-AtlasChangeSessions)
    if (@($sessions | Where-Object NumOpens -gt 0).Count) {
        throw 'Save and close open files for the two test identities before ending their sessions'
    }
    foreach ($session in $sessions) {
        Close-SmbSession -SessionId $session.SessionId -Force -Confirm:$false
    }
    if (@(Get-AtlasChangeSessions).Count) { throw 'A target SMB session is still present' }
    $sessions.Count
}
if (@(Get-AtlasChangeSessions | Where-Object NumOpens -gt 0).Count) {
    throw 'The test identities still have open files. Close them and retry before changes.'
}

Remove-ADGroupMember $deptGroupSales -Members $employee -Confirm:$false
Move-ADObject -Identity $employee.ObjectGUID -TargetPath $financeOU
Set-ADUser -Identity $employee.ObjectGUID -Department Finance -Title 'Accounts Officer'
Add-ADGroupMember $deptGroupFinance -Members (Get-ADUser $employee.ObjectGUID)
$transferAt = Get-Date -Format o

Disable-ADAccount -Identity $joiner.ObjectGUID
Remove-ADGroupMember $deptGroupSales -Members $joiner -Confirm:$false
Move-ADObject -Identity $joiner.ObjectGUID -TargetPath $disabledOU
$leaverAt = Get-Date -Format o

$closed = Close-AtlasChangeSessions
$renewalAt = Get-Date -Format o
$moved = Get-ADUser E017 -Properties $fields
$departed = Get-ADUser $joinerId -Properties $fields
Assert-EmployeePlacement $moved Finance $financeOU $deptGroupFinance
if ($moved.ObjectGUID -ne $employee.ObjectGUID -or $moved.EmployeeID -ne 'E017' -or $moved.Title -ne 'Accounts Officer') {
    throw 'Transfer identity or title did not reconcile'
}
if ($departed.Enabled -or $departed.MemberOf.Count -or $departed.ObjectGUID -ne $joiner.ObjectGUID -or
    $departed.DistinguishedName -ne "CN=$joinerId,$disabledOU") { throw 'Leaver did not reconcile' }

$salesMembers = @(Get-ADGroupMember DL_Sales_Modify -Recursive)
$financeMembers = @(Get-ADGroupMember DL_Finance_Modify -Recursive)
if ($moved.ObjectGUID -in $salesMembers.ObjectGUID -or $moved.ObjectGUID -notin $financeMembers.ObjectGUID -or
    $departed.ObjectGUID -in $salesMembers.ObjectGUID -or $departed.ObjectGUID -in $financeMembers.ObjectGUID) {
    throw 'Nested resource group membership mismatch'
}
foreach ($peerId in 'E018','E041') {
    $peer = Get-ADUser $peerId -Properties $fields
    $before = $originalPeers[$peerId]
    if ($peer.ObjectGUID -ne $before.ObjectGUID -or $peer.DistinguishedName -ne $before.DistinguishedName -or
        $peer.Department -ne $before.Department -or $peer.Enabled -ne $before.Enabled -or
        $peer.Title -ne $before.Title -or @(Compare-Object @($before.MemberOf) @($peer.MemberOf)).Count) {
        throw "Control identity changed: $peerId"
    }
}

$roster = @(Get-ADUser -SearchBase $staff -Filter * -Properties EmployeeID,Department)
$expected = [ordered]@{HR=5;Sales=29;Finance=9;IT=7}
if ($roster.Count -ne 50 -or @($roster | Where-Object { !$_.Enabled -or $_.EmployeeID -cnotmatch '^E0(0[1-9]|[1-4][0-9]|50)$' }).Count -or
    @($roster.EmployeeID | Sort-Object -Unique).Count -ne 50) { throw 'Roster identity mismatch' }
foreach ($dept in $expected.Keys) {
    if (@($roster | Where-Object Department -eq $dept).Count -ne $expected[$dept]) { throw "Roster mismatch $dept" }
}
'SYD-DC01 | AD-05 | change records'
"$transferAt | REQ-001 | E017 -> Finance | same GUID | Sales group removed"
"$leaverAt | JML-002 | $joinerId disabled; group removed; moved to Disabled"
"$renewalAt | Target SMB sessions closed: $closed | remaining: 0"
'PASS | E018 and E041 unchanged in AD | HR 5 / Sales 29 / Finance 9 / IT 7'
}
