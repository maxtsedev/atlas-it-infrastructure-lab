& {
 $ErrorActionPreference='Stop'
 if ($env:COMPUTERNAME -ne 'SYD-DC01' -or (Get-ADDomain).DNSRoot -ne 'ad.atlas.test') {throw 'Use SYD-DC01'}
 $g=Get-ADGroup GG_Finance -Properties MemberOf
 $dl=Get-ADGroup DL_Finance_Modify
 $dn=$g.DistinguishedName
 $mode=Read-Host 'CHECK, STAGE or RESTORE'
 if ($mode -notin 'CHECK','STAGE','RESTORE') {throw 'Invalid mode'}
 function Read-Employee($id) {
    $a=Get-ADUser $id -Properties Department,MemberOf
    if (!$a.Enabled -or $a.Department -ne 'Finance' -or $a.DistinguishedName -ne "CN=$id,OU=Finance,OU=Employees,OU=ATLAS,DC=ad,DC=atlas,DC=test") {throw "Unexpected $id identity"}
    $a
 }
 $u=Read-Employee E041
 if ($mode -eq 'RESTORE' -and $dn -notin $u.MemberOf) {
    Add-ADGroupMember -Identity $g -Members $u
    $u=Read-Employee E041
    if ($dn -notin $u.MemberOf) {throw 'Restore failed'}
    'Restored E041 membership'
 }
 $peer=Read-Employee E017
 $share=Get-SmbShare Finance
 $acct='ATLAS\DL_Finance_Modify'
 $s=@(Get-SmbShareAccess Finance | Where-Object {$_.AccountName -eq $acct -and $_.AccessControlType -eq 'Allow' -and $_.AccessRight -eq 'Change'})
 $m=[Security.AccessControl.FileSystemRights]::Modify
 $n=@((Get-Acl -LiteralPath $share.Path).Access | Where-Object {$_.IdentityReference.Value -eq $acct -and $_.AccessControlType -eq 'Allow' -and ($_.FileSystemRights -band $m) -eq $m})
 if (!$s.Count -or !$n.Count -or $dl.DistinguishedName -notin $g.MemberOf -or $dn -notin $peer.MemberOf) {throw 'Check share, NTFS, nesting or E017'}
 if ($mode -eq 'STAGE') {
    if ($dn -notin $u.MemberOf -or $u.MemberOf.Count -ne 1) {throw 'Unexpected E041 memberships'}
    if (Get-SmbSession | Where-Object ClientUserName -eq 'ATLAS\E041') {throw 'E041 session active. Sign out and retry later.'}
    Remove-ADGroupMember -Identity $g -Members $u -Confirm:$false
    $u=Read-Employee E041
    if ($dn -in $u.MemberOf) {throw 'Check E041 state'}
 }
 "SYD-DC01 | INC-003 | $mode | $([DateTimeOffset]::UtcNow.ToString('o'))"
 'GG_Finance -> DL_Finance_Modify | Finance Share Allow Change | NTFS Allow Modify'
 "E017 Finance | GG_Finance=True | E041 Finance | GG_Finance=$($dn -in $u.MemberOf)"
 "Finance recursive membership E041=$('E041' -in (Get-ADGroupMember $dl -Recursive).SamAccountName)"
}
