& {
$ErrorActionPreference = 'Stop'
if ($env:COMPUTERNAME -ne 'SYD-DC01') { throw 'Use SYD-DC01' }
Import-Module ActiveDirectory
$domain = Get-ADDomain
if ($domain.DNSRoot -ne 'ad.atlas.test') { throw 'Wrong domain' }
$directoryServer = 'SYD-DC01.ad.atlas.test'
$root = "OU=ATLAS,$($domain.DistinguishedName)"
$sales = "OU=Sales,OU=Employees,$root"
$finance = "OU=Finance,OU=Employees,$root"
$admins = "OU=Admins,$root"
$disabled = "OU=Disabled,$root"
Get-ADOrganizationalUnit $disabled | Out-Null
$login = 'adm.support01'
$role = Get-ADGroup GG_Sales_Reset
if ($role.DistinguishedName -ne "CN=GG_Sales_Reset,OU=Roles,OU=Groups,$root" -or
    $role.GroupCategory -ne 'Security' -or $role.GroupScope -ne 'Global') { throw 'Review delegation group' }

$label = 'ATLAS AD-04 disposable delegation test'
$fixtures = @{
    'test.sales.reset' = $sales
    'test.finance.reset' = $finance
}
foreach ($id in $fixtures.Keys) {
    $fixture = Get-ADUser -Filter "SamAccountName -eq '$id'" -Properties Description
    if ($fixture) {
        if ($fixture.Enabled -or $fixture.Description -ne $label) { throw "Unexpected fixture $id" }
        if ($fixture.DistinguishedName -eq "CN=$id,$disabled") {
            Move-ADObject -Identity $fixture.ObjectGUID -TargetPath $fixtures[$id] -Server $directoryServer
        } elseif ($fixture.DistinguishedName -ne "CN=$id,$($fixtures[$id])") {
            throw "Unexpected fixture location $id"
        }
    } else {
        New-ADUser -Name $id -SamAccountName $id -Path $fixtures[$id] -Description $label -Enabled $false
    }
}
$secret = Read-Host "Choose or enter the private password for ATLAS\$login" -AsSecureString
try {
    $operator = Get-ADUser -Filter "SamAccountName -eq '$login'" -Properties MemberOf,AdminCount,PrimaryGroupID
    if (!$operator) {
        if (Get-ADGroupMember GG_Sales_Reset) { throw 'Reset group already populated' }
        $operator = New-ADUser -Name $login -SamAccountName $login -Path $admins -Enabled $false -PassThru
        Set-ADAccountPassword -Identity $operator -Reset -NewPassword $secret -Server $directoryServer
        Add-ADGroupMember -Identity $role -Members $operator
        Enable-ADAccount -Identity $operator
    }
    $operator = Get-ADUser $login -Properties MemberOf,AdminCount,PrimaryGroupID
    $members = @(Get-ADGroupMember $role)
    if (!$operator.Enabled -or $operator.DistinguishedName -ne "CN=$login,$admins" -or
        $operator.AdminCount -eq 1 -or $operator.PrimaryGroupID -ne 513 -or
        $operator.MemberOf.Count -ne 1 -or $role.DistinguishedName -notin $operator.MemberOf -or
        $members.Count -ne 1 -or $members[0].SID -ne $operator.SID -or
        (Get-ADGroup GG_Sales_Reset -Properties MemberOf).MemberOf.Count) {
        throw 'Review operator membership'
    }
    $cred = [pscredential]::new("ATLAS\$login",$secret)
    Get-ADUser $login -Credential $cred -Server $directoryServer | Out-Null

    $schema = (Get-ADRootDSE).schemaNamingContext
    $class = Get-ADObject -SearchBase $schema -LDAPFilter '(&(objectClass=classSchema)(lDAPDisplayName=user))' -Properties schemaIDGUID
    $userGuid = [guid]::new([byte[]]$class.schemaIDGUID)
    $resetGuid = [guid]'00299570-246d-11d0-a768-00aa006e0529'
    $aclPath = "AD:\$sales"
    $acl = Get-Acl $aclPath
    $operatorRules = @($acl.GetAccessRules($true,$true,[Security.Principal.SecurityIdentifier]) |
        Where-Object { $_.IdentityReference -eq $role.SID })
    if (!$operatorRules.Count) {
        $entry = [DirectoryServices.ActiveDirectoryAccessRule]::new(
            $role.SID, 'ExtendedRight', 'Allow', $resetGuid, 'Descendents', $userGuid)
        $acl.AddAccessRule($entry)
        Set-Acl -Path $aclPath -AclObject $acl
    }
    $rules = @((Get-Acl $aclPath).GetAccessRules($true,$true,[Security.Principal.SecurityIdentifier]) |
        Where-Object { $_.IdentityReference -eq $role.SID })
    if ($rules.Count -ne 1 -or $rules[0].ActiveDirectoryRights -ne 'ExtendedRight' -or
        $rules[0].ObjectType -ne $resetGuid -or $rules[0].InheritedObjectType -ne $userGuid -or
        $rules[0].AccessControlType -ne 'Allow' -or $rules[0].InheritanceType -ne 'Descendents' -or $rules[0].IsInherited) {
        throw 'Unexpected Sales OU access rule'
    }

    $financeBefore = (Get-ADUser 'test.finance.reset' -Server $directoryServer -Properties pwdLastSet).pwdLastSet
    $salesBefore = (Get-ADUser 'test.sales.reset' -Server $directoryServer -Properties pwdLastSet).pwdLastSet
    $probePassword = Read-Host 'Choose a new policy-compliant password for BOTH reset attempts' -AsSecureString
    try {
        Set-ADAccountPassword 'test.sales.reset' -Reset -Credential $cred -NewPassword $probePassword -Server $directoryServer
        $salesAfter = (Get-ADUser 'test.sales.reset' -Server $directoryServer -Properties pwdLastSet).pwdLastSet
        if (!$salesAfter -or $salesAfter -eq $salesBefore) { throw 'Sales password timestamp did not change' }
        $financeDenied = $false
        try {
            Set-ADAccountPassword 'test.finance.reset' -Reset -Credential $cred -NewPassword $probePassword -Server $directoryServer
        } catch {
            $ex = $_.Exception
            if ($ex -is [UnauthorizedAccessException] -or
                ($ex.PSObject.Properties['ErrorCode'] -and $ex.ErrorCode -in 5,50,8344,-2147024891,-2147016552) -or
                $_.FullyQualifiedErrorId -match '(^|:)(8344|AccessDenied|UnauthorizedAccessException)(,|$)') {
                $financeDenied = $true
            } else { throw }
        }
        $financeAfter = (Get-ADUser 'test.finance.reset' -Server $directoryServer -Properties pwdLastSet).pwdLastSet
        if (!$financeDenied -or $financeAfter -ne $financeBefore) { throw 'Finance negative control failed' }
        foreach ($id in $fixtures.Keys) {
            $fixture = Get-ADUser $id -Properties Description -Server $directoryServer
            if ($fixture.Enabled -or $fixture.Description -ne $label -or
                $fixture.DistinguishedName -ne "CN=$id,$($fixtures[$id])") { throw "Review fixture $id" }
            Move-ADObject -Identity $fixture.ObjectGUID -TargetPath $disabled -Server $directoryServer
        }
        'SYD-DC01 | AD-04 | ATLAS\adm.support01'
        'Sales OU    | Reset Password on descendant user objects'
        'Sales       | test.sales.reset   | SUCCESS       | pwdLastSet changed'
        'Finance     | test.finance.reset | ACCESS DENIED | pwdLastSet unchanged'
        'PASS | delegated action and scope | fixtures moved to Disabled'
    } finally { $probePassword.Dispose() }
} finally { $secret.Dispose() }
}
