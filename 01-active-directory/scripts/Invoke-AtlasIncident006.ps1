& {
 $ErrorActionPreference='Stop'
 if ($env:COMPUTERNAME -ne 'SYD-DC01' -or (Get-ADDomain).DNSRoot -ne 'ad.atlas.test') {throw 'Use SYD-DC01'}
 $sales=Get-ADGroup GG_Sales -Properties MemberOf
 $fin=Get-ADGroup GG_Finance -Properties MemberOf
 $u=Get-ADUser E017 -Properties Department,MemberOf
 if (!$u.Enabled -or $u.Department -ne 'Finance' -or $u.DistinguishedName -ne 'CN=E017,OU=Finance,OU=Employees,OU=ATLAS,DC=ad,DC=atlas,DC=test') {throw 'Wrong identity'}
 function Check-State($stage) {
    $a=Get-ADUser $u.ObjectGUID -Properties MemberOf
    $s=$sales.DistinguishedName -in $a.MemberOf
    $f=$fin.DistinguishedName -in $a.MemberOf
    $r='E017' -in (Get-ADGroupMember DL_Sales_Modify -Recursive).SamAccountName
    "$([DateTimeOffset]::UtcNow.ToString('o')) | $stage | E017 Finance=$f Sales=$s nested Sales=$r"
    if (!$f -or $s -ne ($stage -eq 'FAULT') -or $r -ne $s) {throw 'Review E017 memberships'}
 }
 $mode=Read-Host 'STAGE or RESTORE'
 if ($mode -eq 'RESTORE') {
    if ($sales.DistinguishedName -in $u.MemberOf) {Remove-ADGroupMember -Identity $sales -Members $u -Confirm:$false}
    Check-State 'RESTORED'
    return
 }
 if ($mode -ne 'STAGE' -or $u.MemberOf.Count -ne 1 -or (Get-ADGroup DL_Sales_Modify).DistinguishedName -notin $sales.MemberOf) {throw 'Review initial state'}
 Check-State 'BASELINE'
 if (Get-SmbSession | Where-Object ClientUserName -eq 'ATLAS\E017') {throw 'E017 session active. Sign out E017 before staging.'}
 try {
    Add-ADGroupMember -Identity $sales -Members $u
    Check-State 'FAULT'
    'Run FAULT on SYD-PC007 now. Press R here to restore. Automatic rollback after 180 seconds. Keep open.'
    $timer=[Diagnostics.Stopwatch]::StartNew()
    while ($timer.Elapsed.TotalSeconds -lt 180) {
        if ([Console]::KeyAvailable -and [Console]::ReadKey($true).Key -eq 'R') {break}
        Start-Sleep -Milliseconds 500
    }
 } finally {
    if ($sales.DistinguishedName -in (Get-ADUser $u.ObjectGUID -Properties MemberOf).MemberOf) {
        Remove-ADGroupMember -Identity $sales -Members $u -Confirm:$false
    }
    Check-State 'RESTORED'
 }
}
