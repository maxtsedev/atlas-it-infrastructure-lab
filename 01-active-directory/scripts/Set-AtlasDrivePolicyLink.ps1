& {
$ErrorActionPreference='Stop'
if ($env:COMPUTERNAME -ne 'SYD-DC01' -or (Get-ADDomain).DNSRoot -ne 'ad.atlas.test') { throw 'Use SYD-DC01' }
$target='OU=Employees,OU=ATLAS,DC=ad,DC=atlas,DC=test'
$name='U-Department-Drives'
$id=(Get-GPO -Name $name).Id
$link=(Get-GPInheritance -Target $target).GpoLinks | Where-Object GpoId -eq $id
if (!$link) { throw 'Employees link missing' }
$mode=Read-Host 'Type DISABLE to stage the fault or RESTORE to enable the link'
if ($mode -notin 'DISABLE','RESTORE') { throw 'Choose DISABLE or RESTORE' }
$state=if ($mode -eq 'DISABLE') {'No'} else {'Yes'}
Set-GPLink -Guid $id -Target $target -LinkEnabled $state -ErrorAction Stop | Out-Null
$after=(Get-GPInheritance -Target $target).GpoLinks | Where-Object GpoId -eq $id
if (!$after -or $after.Enabled -ne ($state -eq 'Yes')) { throw 'Link state did not update' }
"$([DateTimeOffset]::UtcNow.ToString('o')) | $name | Employees link enabled: $($after.Enabled)"
}
