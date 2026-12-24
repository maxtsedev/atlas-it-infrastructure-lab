& {
$ErrorActionPreference='Stop'
if ($env:COMPUTERNAME -ne 'SYD-DC01') { throw 'Use SYD-DC01' }
Import-Module ActiveDirectory
Import-Module GroupPolicy
$d=Get-ADDomain
if ($d.DNSRoot -ne 'ad.atlas.test') { throw 'Wrong domain' }
$target="OU=Workstations,OU=ATLAS,$($d.DistinguishedName)"
Get-ADOrganizationalUnit $target | Out-Null
$computer=Get-ADComputer 'SYD-PC007'
$oldPath="CN=SYD-PC007,$($d.ComputersContainer)"
$newPath="CN=SYD-PC007,$target"
if ($computer.DistinguishedName -notin $oldPath,$newPath) { throw 'Review original workstation OU' }
$name='C-Workstation-Lock'
$key='HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'
if (Get-GPO -Name $name -ErrorAction SilentlyContinue) { throw 'Review existing workstation policy before retrying' }
$gpo=New-GPO -Name $name -Comment 'ATLAS AD-06 workstation inactivity lock'
$gpo.GpoStatus='UserSettingsDisabled'
Set-GPRegistryValue -Guid $gpo.Id -Key $key -ValueName InactivityTimeoutSecs -Type DWord -Value 900 | Out-Null
New-GPLink -Guid $gpo.Id -Target $target -LinkEnabled Yes | Out-Null
if ($computer.DistinguishedName -eq $oldPath) {
    Move-ADObject -Identity $computer.ObjectGUID -TargetPath $target
}
$dc=Get-ADComputer 'SYD-DC01'
if ((Get-ADComputer 'SYD-PC007').DistinguishedName -ne $newPath -or
    $dc.DistinguishedName -ne "CN=SYD-DC01,$($d.DomainControllersContainer)") { throw 'Check device OU scope' }
$link=Get-GPInheritance -Target $target
$v=Get-GPRegistryValue -Guid $gpo.Id -Key $key -ValueName InactivityTimeoutSecs
$dcScope=Get-GPInheritance -Target $d.DomainControllersContainer
if ($v.Value -ne 900 -or !($link.GpoLinks | Where-Object {$_.GpoId -eq $gpo.Id -and $_.Enabled}) -or
    @($dcScope.InheritedGpoLinks | Where-Object GpoId -eq $gpo.Id).Count) { throw 'Check lock value or link' }
'SYD-DC01 | AD-06 | C-Workstation-Lock | Workstations link enabled'
'SYD-PC007 in Workstations | SYD-DC01 outside scope'
'InactivityTimeoutSecs = 900 | PASS | client refresh and restart next'
}
