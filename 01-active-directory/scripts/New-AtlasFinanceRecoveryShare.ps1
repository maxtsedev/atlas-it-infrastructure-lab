& {
    $ErrorActionPreference = 'Stop'
    if ($env:COMPUTERNAME -ne 'SYD-DC01' -or (Get-ADDomain).DNSRoot -ne 'ad.atlas.test') { throw 'Use the isolated DC copy' }
    if ((Read-Host 'Confirm VMware title is AD08-COPY-SYD-DC01 and LAN Segment is ATLAS-AD08-RECOVERY') -ne 'ATLAS-AD08-RECOVERY') { throw 'Copy not confirmed' }
    $nic = Get-NetIPAddress -AddressFamily IPv4 -IPAddress '10.77.10.10'
    if (@($nic).Count -ne 1 -or $nic.PrefixLength -ne 24 -or (Get-NetRoute -AddressFamily IPv4 -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue)) { throw 'Verify isolated network configuration' }
    if (!(Resolve-DnsName syd-dc01.ad.atlas.test -Type A -Server 10.77.10.10 -DnsOnly | Where-Object IPAddress -eq '10.77.10.10')) { throw 'Check DNS' }
    $scope = Get-DhcpServerv4Scope -ScopeId 10.77.10.0
    if ($scope.State -ne 'Active') { throw 'Check DHCP scope' }
    $finance = Get-ADGroup GG_Finance
    $name = 'Finance-Rebuild'
    $groupName = 'DL_FinanceRebuild_Modify'
    $folder = 'C:\ATLAS-AD08-Finance-Rebuild'
    if ((Test-Path $folder) -or (Get-SmbShare -Name $name -ErrorAction SilentlyContinue) -or (Get-ADGroup -Filter "SamAccountName -eq '$groupName'")) { throw 'Resource already exists. Inspect before retrying.' }
    $resources = 'OU=Resources,OU=Groups,OU=ATLAS,DC=ad,DC=atlas,DC=test'
    Get-ADOrganizationalUnit $resources | Out-Null
    $group = New-ADGroup -Name $groupName -SamAccountName $groupName -GroupCategory Security -GroupScope DomainLocal -Path $resources -PassThru
    Add-ADGroupMember -Identity $group -Members $finance
    $admins = [Security.Principal.SecurityIdentifier]::new('S-1-5-32-544')
    $system = [Security.Principal.SecurityIdentifier]::new('S-1-5-18')
    $inherit = [Security.AccessControl.InheritanceFlags]'ContainerInherit,ObjectInherit'
    New-Item -Path $folder -ItemType Directory | Out-Null
    $acl = Get-Acl $folder
    $acl.SetAccessRuleProtection($true,$false)
    foreach ($rule in @($acl.Access)) { $acl.RemoveAccessRuleSpecific($rule) }
    foreach ($sid in $admins,$system,$group.SID) {
        $rights = if ($sid -eq $group.SID) {'Modify'} else {'FullControl'}
        $acl.AddAccessRule([Security.AccessControl.FileSystemAccessRule]::new($sid,$rights,$inherit,'None','Allow'))
    }
    Set-Acl $folder $acl
    Set-Content -LiteralPath (Join-Path $folder 'rebuild-proof.txt') -Value 'ATLAS AD-08 Finance rebuild' -Encoding Ascii
    $principal = $group.Sid.Translate([Security.Principal.NTAccount]).Value
    New-SmbShare -Name $name -Path $folder -FullAccess ($admins.Translate([Security.Principal.NTAccount]).Value) -ChangeAccess $principal -CachingMode None | Out-Null
    $shareAcl = @(Get-SmbShareAccess -Name $name)
    $folderAcl = Get-Acl $folder
    $shareGrant = @($shareAcl | Where-Object { $_.AccountName -eq $principal -and $_.AccessControlType -eq 'Allow' -and $_.AccessRight -eq 'Change' })
    $modify = [Security.AccessControl.FileSystemRights]::Modify
    $folderGrant = @($folderAcl.Access | Where-Object {
        $_.IdentityReference.Value -eq $principal -and $_.AccessControlType -eq 'Allow' -and ($_.FileSystemRights -band $modify) -eq $modify
    })
    if ($shareAcl.Count -ne 2 -or $shareGrant.Count -ne 1 -or !$folderAcl.AreAccessRulesProtected -or $folderGrant.Count -ne 1) { throw 'Unexpected resource ACL' }
    $members = @(Get-ADGroupMember $group -Recursive)
    if ('E017' -notin $members.SamAccountName -or 'E018' -in $members.SamAccountName) { throw 'Unexpected effective memberships' }
    "AD08-COPY-SYD-DC01 | $([DateTimeOffset]::UtcNow.ToString('o')) | DNS and active DHCP scope checked"
    "GG_Finance -> $groupName | E017 included, E018 excluded"
    Get-SmbShareAccess -Name $name | Format-Table AccountName,AccessControlType,AccessRight
    (Get-Acl $folder).Access | Format-Table IdentityReference,FileSystemRights,AccessControlType,IsInherited
}

