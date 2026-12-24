& {
$ErrorActionPreference = 'Stop'
if ($env:COMPUTERNAME -ne 'SYD-DC01' -or (Get-ADDomain).DNSRoot -ne 'ad.atlas.test') { throw 'Use SYD-DC01' }
$staff = 'OU=Employees,OU=ATLAS,DC=ad,DC=atlas,DC=test'
$id = 'test.ad05.joiner'
$label = 'ATLAS AD-05 JML-001 disposable Sales joiner'
$existing = Get-ADUser -Filter "SamAccountName -eq '$id'"
if ($existing) { throw 'Joiner already exists. Review current state before retrying.' }
if (@(Get-ADUser -SearchBase $staff -Filter *).Count -ne 50) { throw 'Expected 50 roster accounts before joiner' }
$pw = Read-Host "Set a new private lab password for ATLAS\$id" -AsSecureString
try {
    $newUser = @{
        Name = $id
        SamAccountName = $id
        UserPrincipalName = "$id@ad.atlas.test"
        DisplayName = 'AD-05 Sales Joiner'
        Department = 'Sales'
        Title = 'Sales Consultant'
        Office = 'SYD'
        Description = $label
        Path = "OU=Sales,$staff"
        Enabled = $false
        PassThru = $true
    }
    $joiner = New-ADUser @newUser
    Set-ADAccountPassword $joiner -Reset -NewPassword $pw
    Add-ADGroupMember GG_Sales -Members $joiner
    Enable-ADAccount $joiner
    $joiner = Get-ADUser $id -Properties MemberOf,Department
    $role = Get-ADGroup GG_Sales
    $nested = @(Get-ADGroupMember DL_Sales_Modify -Recursive)
    if (!$joiner.Enabled -or $joiner.DistinguishedName -ne "CN=$id,OU=Sales,$staff" -or
        $joiner.Department -ne 'Sales' -or $joiner.MemberOf.Count -ne 1 -or
        $role.DistinguishedName -notin $joiner.MemberOf -or $joiner.ObjectGUID -notin $nested.ObjectGUID) {
        throw 'Joiner directory verification failed'
    }
    'JML-001 | SYD-DC01 | temporary Sales joiner'
    "{0} | {1} | Enabled | Sales OU | GG_Sales -> DL_Sales_Modify" -f (Get-Date -Format o),$id
    'PASS | ready for SYD-PC007 access test'
} finally { $pw.Dispose() }
}
