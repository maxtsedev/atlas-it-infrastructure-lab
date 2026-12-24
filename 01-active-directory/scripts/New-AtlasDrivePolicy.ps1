& {
$ErrorActionPreference='Stop'
if ($env:COMPUTERNAME -ne 'SYD-DC01') { throw 'Use SYD-DC01' }
Import-Module ActiveDirectory
$d=Get-ADDomain
if ($d.DNSRoot -ne 'ad.atlas.test' -or $d.NetBIOSName -ne 'ATLAS') { throw 'Wrong domain' }
if (!(Get-WindowsFeature GPMC).Installed) {
    $install=Install-WindowsFeature GPMC
    if (!$install.Success -or $install.RestartNeeded -eq 'Yes') { throw 'Review Group Policy Management installation' }
}
Import-Module GroupPolicy
$root="OU=ATLAS,$($d.DistinguishedName)"
$target="OU=Employees,$root"
Get-ADOrganizationalUnit $target | Out-Null
$letters=[ordered]@{HR='H';Sales='S';Finance='F';IT='I'}
$server='syd-dc01.ad.atlas.test'
$changed=[datetime]::UtcNow.ToString('yyyy-MM-dd HH:mm:ss')
$items=foreach ($dept in $letters.Keys) {
    $role=Get-ADGroup "GG_$dept"
    $share=Get-SmbShare -Name $dept
    if ($role.GroupScope -ne 'Global' -or $role.GroupCategory -ne 'Security' -or
        $role.DistinguishedName -ne "CN=GG_$dept,OU=Roles,OU=Groups,$root" -or
        $share.Path -ne "C:\ATLAS-DepartmentShares\$dept") { throw "Review role and share $dept" }
    $l=$letters[$dept]
    $uid=[guid]::NewGuid().ToString('B').ToUpperInvariant()
    @"
<Drive clsid="{935D1B74-9CB8-4E3C-9914-7DD559B7A417}" name="$($l):" status="$($l):" image="1" changed="$changed" uid="$uid" removePolicy="1" userContext="1">
  <Properties action="R" thisDrive="NOCHANGE" allDrives="NOCHANGE" userName="" path="\\$server\$dept" label="$dept" persistent="1" useLetter="1" letter="$l" />
  <Filters><FilterGroup bool="AND" not="0" name="ATLAS\GG_$dept" sid="$($role.SID.Value)" userContext="1" primaryGroup="0" localGroup="0" /></Filters>
</Drive>
"@
}
$name='U-Department-Drives'
if (Get-GPO -Name $name -ErrorAction SilentlyContinue) { throw 'Review existing drive policy before retrying' }
$gpo=New-GPO -Name $name -Comment 'ATLAS AD-06 department drive preferences'
$gpo.GpoStatus='ComputerSettingsDisabled'
$guid=$gpo.Id.ToString('B').ToUpperInvariant()
$dn="CN=$guid,CN=Policies,CN=System,$($d.DistinguishedName)"
$object=Get-ADObject $dn -Properties gPCFileSysPath,versionNumber
if ($object.versionNumber -ne 0) { throw 'Expected a new empty policy' }
$prefFolder=Join-Path $object.gPCFileSysPath 'User\Preferences\Drives'
New-Item -Path $prefFolder -ItemType Directory -Force | Out-Null
$xmlPath=Join-Path $prefFolder 'Drives.xml'
$xmlText='<Drives clsid="{8FDDCC1A-0C3C-43CD-A6B4-71A6DF20DA8C}">' + ($items -join '') + '</Drives>'
$xml=[xml]$xmlText
$xml.Save($xmlPath)
$ext='[{00000000-0000-0000-0000-000000000000}{2EA1A81B-48E5-45E9-8BB7-A6E3AC170006}][{5794DAFD-BE60-433F-88A2-1A31939AC01F}{2EA1A81B-48E5-45E9-8BB7-A6E3AC170006}]'
$ini=Join-Path $object.gPCFileSysPath 'GPT.INI'
Set-Content -LiteralPath $ini -Encoding ASCII -Value @('[General]','Version=65536')
Set-ADObject $dn -Replace @{gPCUserExtensionNames=$ext;versionNumber=65536}
if ((Get-ADObject $dn -Properties versionNumber).versionNumber -ne 65536 -or
    (Get-Content -LiteralPath $ini) -notcontains 'Version=65536') { throw 'Directory and SYSVOL versions differ' }
New-GPLink -Guid $gpo.Id -Target $target -LinkEnabled Yes | Out-Null
$link=Get-GPInheritance -Target $target
if (!($link.GpoLinks | Where-Object { $_.GpoId -eq $gpo.Id -and $_.Enabled })) { throw 'Missing enabled Employees link' }
'SYD-DC01 | AD-06 | U-Department-Drives | Employees link enabled'
$xml.Drives.Drive | ForEach-Object {
    [pscustomobject]@{Drive=$_.name;Path=$_.Properties.path;Target=$_.Filters.FilterGroup.name;RemoveOutOfScope=$_.removePolicy}
} | Format-Table -AutoSize
}
