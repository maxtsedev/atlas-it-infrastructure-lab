& {
$ErrorActionPreference = 'Stop'
if ($env:COMPUTERNAME -ne 'SYD-DC01') { throw 'Use SYD-DC01' }
Import-Module ActiveDirectory
$domain = Get-ADDomain
if ($domain.DNSRoot -ne 'ad.atlas.test') { throw 'Wrong domain' }
$nic = Get-NetIPAddress -IPAddress 10.77.10.10 -AddressFamily IPv4
if (@($nic).Count -ne 1 -or $nic.PrefixLength -ne 24) { throw 'Check isolated lab NIC' }
if (Get-NetRoute -AddressFamily IPv4 -DestinationPrefix '0.0.0.0/0' -ErrorAction SilentlyContinue) {
    throw 'Remove the default route and verify the isolated LAN Segment'
}
$deptNames = 'HR','Sales','Finance','IT'
$shareRoot = 'C:\ATLAS-DepartmentShares'
$admins = [Security.Principal.SecurityIdentifier]::new('S-1-5-32-544')
$system = [Security.Principal.SecurityIdentifier]::new('S-1-5-18')
$adminName = $admins.Translate([Security.Principal.NTAccount]).Value
$inheritedBy = [Security.AccessControl.InheritanceFlags]'ContainerInherit,ObjectInherit'
$groupNames = @{}
$groupSids = @{}
foreach ($deptName in $deptNames) {
    if (Get-SmbShare -Name $deptName -ErrorAction SilentlyContinue) { throw "Share name in use: $deptName" }
    $groupName = 'DL_{0}_Modify' -f $deptName
    $group = Get-ADGroup $groupName
    if ($group.DistinguishedName -ne "CN=$groupName,OU=Resources,OU=Groups,OU=ATLAS,$($domain.DistinguishedName)" -or
        $group.GroupScope -ne 'DomainLocal' -or $group.GroupCategory -ne 'Security') {
        throw "Unexpected group for $deptName"
    }
    $groupSids[$deptName] = $group.SID
    $groupNames[$deptName] = $group.SID.Translate([Security.Principal.NTAccount]).Value
}
if (Test-Path -LiteralPath $shareRoot) { throw "Review existing $shareRoot before retrying" }

function Set-DepartmentFolderAcl($path, $departmentSid) {
    $folderAcl = Get-Acl -LiteralPath $path
    $folderAcl.SetAccessRuleProtection($true, $false)
    foreach ($accessRule in @($folderAcl.Access)) { $folderAcl.RemoveAccessRuleSpecific($accessRule) }
    foreach ($principal in @($admins, $system)) {
        $aclRule = [Security.AccessControl.FileSystemAccessRule]::new(
            $principal, 'FullControl', $inheritedBy, 'None', 'Allow')
        $folderAcl.AddAccessRule($aclRule)
    }
    if ($departmentSid) {
        $aclRule = [Security.AccessControl.FileSystemAccessRule]::new(
            $departmentSid, 'Modify', $inheritedBy, 'None', 'Allow')
        $folderAcl.AddAccessRule($aclRule)
    }
    Set-Acl -LiteralPath $path -AclObject $folderAcl
}
New-Item -ItemType Directory -Path $shareRoot | Out-Null
Set-DepartmentFolderAcl $shareRoot $null
foreach ($deptName in $deptNames) {
    $path = Join-Path $shareRoot $deptName
    New-Item -ItemType Directory -Path $path | Out-Null
    Set-DepartmentFolderAcl $path $groupSids[$deptName]
    Set-Content -LiteralPath (Join-Path $path 'department-proof.txt') -Value "ATLAS AD-04 $deptName" -Encoding Ascii
    $shareParams = @{
        Name = $deptName
        Path = $path
        Description = 'Temporary ATLAS lab share'
        CachingMode = 'None'
        FullAccess = $adminName
        ChangeAccess = $groupNames[$deptName]
    }
    New-SmbShare @shareParams | Out-Null
}

$ruleName = 'ATLAS-AD04-SMB-Lab'
if (-not (Get-NetFirewallRule -Name $ruleName -ErrorAction SilentlyContinue)) {
    $firewallParams = @{
        Name = $ruleName
        DisplayName = 'ATLAS AD-04 SMB isolated lab'
        Direction = 'Inbound'
        Action = 'Allow'
        Protocol = 'TCP'
        LocalPort = 445
        LocalAddress = '10.77.10.10'
        RemoteAddress = '10.77.10.0/24'
        InterfaceAlias = $nic.InterfaceAlias
    }
    New-NetFirewallRule @firewallParams | Out-Null
}

$report = foreach ($deptName in $deptNames) {
    $path = Join-Path $shareRoot $deptName
    $entries = @(Get-SmbShareAccess -Name $deptName)
    $shareGroup = @($entries | Where-Object {
        $_.AccountName -eq $groupNames[$deptName] -and $_.AccessControlType -eq 'Allow' -and $_.AccessRight -eq 'Change'
    })
    $shareAdmin = @($entries | Where-Object {
        $_.AccountName -eq $adminName -and $_.AccessControlType -eq 'Allow' -and $_.AccessRight -eq 'Full'
    })
    if ($entries.Count -ne 2 -or $shareGroup.Count -ne 1 -or $shareAdmin.Count -ne 1) {
        throw "Unexpected SMB ACL $deptName"
    }
    $folderAcl = Get-Acl -LiteralPath $path
    $rules = $folderAcl.GetAccessRules($true,$true,[Security.Principal.SecurityIdentifier])
    $groupRule = @($rules | Where-Object {
        $_.IdentityReference -eq $groupSids[$deptName] -and $_.AccessControlType -eq 'Allow' -and
        $_.InheritanceFlags -eq $inheritedBy -and $_.PropagationFlags -eq 'None' -and
        ($_.FileSystemRights -band [Security.AccessControl.FileSystemRights]::Modify) -eq [Security.AccessControl.FileSystemRights]::Modify
    })
    $fullRules = @($rules | Where-Object {
        $_.IdentityReference -in @($admins,$system) -and $_.AccessControlType -eq 'Allow' -and
        $_.FileSystemRights -eq [Security.AccessControl.FileSystemRights]::FullControl
    })
    if (!$folderAcl.AreAccessRulesProtected -or $rules.Count -ne 3 -or $groupRule.Count -ne 1 -or $fullRules.Count -ne 2) {
        throw "Unexpected NTFS ACL $deptName"
    }
    [pscustomobject]@{Share=$deptName;ResourceGroup=$groupNames[$deptName];SMB='Change';NTFS='Modify';Check='PASS'}
}
'SYD-DC01 | AD-04 Share and NTFS ACLs'
$report | Format-Table -AutoSize
}
