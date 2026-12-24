& {
    $ErrorActionPreference='Stop'
    if ($env:COMPUTERNAME -ne 'SYD-DC01' -or (Get-ADDomain).DNSRoot -ne 'ad.atlas.test') {throw 'Use SYD-DC01'}
    $id='test.inc001'
    $ou='OU=Sales,OU=Employees,OU=ATLAS,DC=ad,DC=atlas,DC=test'
    Get-ADOrganizationalUnit -Identity $ou | Out-Null
    if (Get-ADUser -Filter "SamAccountName -eq '$id' -or UserPrincipalName -eq '$id@ad.atlas.test'") {throw 'Existing identity. Stop and inspect before proceeding.'}
    $pw=Read-Host 'Private lab password for ATLAS\test.inc001' -AsSecureString
    try {
        $u=New-ADUser -Name $id -SamAccountName $id -UserPrincipalName "$id@ad.atlas.test" -Path $ou -Description 'ATLAS P01-INC-001 temporary sign-in only' -Enabled $false -PassThru
        Set-ADAccountPassword -Identity $u.ObjectGUID -Reset -NewPassword $pw
        $a=Get-ADUser $u.ObjectGUID -Properties PasswordLastSet,MemberOf
        if ($a.Enabled -or !$a.PasswordLastSet -or $a.MemberOf.Count) {throw 'Unexpected state. Review new test object.'}
        "$(Get-Date -Format o) | INC-001 | ATLAS\test.inc001 | READY | $($a.ObjectGUID)"
    } finally { $pw.Dispose() }
}
