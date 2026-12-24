& {
 $ErrorActionPreference='Stop'
 if ($env:COMPUTERNAME -ne 'SYD-DC01' -or (Get-ADDomain).DNSRoot -ne 'ad.atlas.test') {throw 'Use SYD-DC01'}
 $id='test.inc001'
 $ou='OU=Sales,OU=Employees,OU=ATLAS,DC=ad,DC=atlas,DC=test'
 $props='Description','PasswordLastSet','LockedOut','MemberOf','AccountExpirationDate','PasswordExpired','LastLogonDate'
 $a=Get-ADUser $id -Properties $props
 if ($a.Description -ne 'ATLAS P01-INC-001 temporary sign-in only' -or $a.DistinguishedName -ne "CN=$id,$ou") {throw 'Wrong lab object'}
 $guid=$a.ObjectGUID
 # Match the original exercise object without publishing its directory identifier.
 $sha = [Security.Cryptography.SHA256]::Create()
 try { $fingerprint = [Convert]::ToBase64String($sha.ComputeHash(([guid]$guid).ToByteArray())) }
 finally { $sha.Dispose() }
 if ($fingerprint -cne 'SD5LvqWei0LykJbn9guPfeTmYSYd169XR8hV+/hc3oQ=') {throw 'Unexpected object GUID for this specific exercise'}
 Get-Date -Format o
 $a | Format-List SamAccountName,ObjectGUID,Enabled,LockedOut,PasswordLastSet,PasswordExpired,AccountExpirationDate,LastLogonDate
 $mode=Read-Host 'CHECK only, ENABLE approved test or RETIRE after signing out'
 if ($mode -eq 'CHECK') {return}
 if ($mode -eq 'ENABLE') {
    if ($a.Enabled -or $a.LockedOut -or $a.PasswordExpired -or !$a.PasswordLastSet -or $a.AccountExpirationDate -or $a.MemberOf.Count) {throw 'Unexpected test state'}
    Enable-ADAccount -Identity $guid
 } elseif ($mode -eq 'RETIRE') {
    Disable-ADAccount -Identity $guid
    $dest='OU=Disabled,OU=ATLAS,DC=ad,DC=atlas,DC=test'
    Get-ADOrganizationalUnit -Identity $dest | Out-Null
    Move-ADObject -Identity $guid -TargetPath $dest
 } else {throw 'No action taken'}
 $b=Get-ADUser $guid -Properties $props
 if ($b.Enabled -ne ($mode -eq 'ENABLE') -or $b.PasswordLastSet -ne $a.PasswordLastSet -or $b.MemberOf.Count) {throw 'Review changes'}
 if ($mode -eq 'RETIRE' -and $b.DistinguishedName -ne "CN=$id,$dest") {throw 'Check location'}
 "$(Get-Date -Format o) | $mode | $id | Enabled=$($b.Enabled) | Password unchanged | Direct groups=0"
 $b.DistinguishedName
}

