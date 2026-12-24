& {
$ErrorActionPreference='Stop'
if($env:COMPUTERNAME -ne 'SYD-DC01'){throw 'Use SYD-DC01'}
Import-Module ActiveDirectory
$d=(Get-ADDomain).DistinguishedName
if($d -ne 'DC=ad,DC=atlas,DC=test'){throw 'Wrong domain'}
$r="OU=ATLAS,$d"
$dept='HR','Sales','Finance','IT'
$ous=@($r)
foreach($n in 'Employees','Groups','Workstations','Servers','Admins','ServiceAccounts','Disabled'){$ous+="OU=$n,$r"}
foreach($n in $dept){$ous+="OU=$n,OU=Employees,$r"}
foreach($n in 'Roles','Resources'){$ous+="OU=$n,OU=Groups,$r"}
$groups=@{GG_Sales_Reset='Global'}
foreach($n in $dept){$groups["GG_$n"]='Global';$groups["DL_${n}_Modify"]='DomainLocal'}
if(Get-ADObject -SearchBase $d -SearchScope OneLevel -Filter "Name -eq 'ATLAS'"){throw 'ATLAS exists. Review before continuing.'}
foreach($g in $groups.Keys){if(Get-ADObject -Filter "SamAccountName -eq '$g'"){throw "Conflict $g"}}
foreach($ou in $ous){
 $name,$parent=$ou -split ',',2
 New-ADOrganizationalUnit -Name $name.Substring(3) -Path $parent -ProtectedFromAccidentalDeletion $true
}
foreach($g in $groups.Keys){
 $p=if($groups[$g] -eq 'Global'){'Roles'}else{'Resources'}
 New-ADGroup -Name $g -SamAccountName $g -GroupCategory Security -GroupScope $groups[$g] -Path "OU=$p,OU=Groups,$r"
}
foreach($n in $dept){Add-ADGroupMember -Identity "DL_${n}_Modify" -Members "GG_$n"}
$tree=Get-ADOrganizationalUnit -SearchBase $r -Filter * -Properties ProtectedFromAccidentalDeletion
foreach($ou in $ous){if($ou -notin $tree.DistinguishedName){throw "Missing $ou"}}
$all=Get-ADGroup -SearchBase $r -Filter * -Properties Members
"Host $env:COMPUTERNAME | OUs $($tree.Count) | Protected $(@($tree | Where-Object ProtectedFromAccidentalDeletion).Count) | Groups $($all.Count)"
$all | Sort-Object Name | Format-Table Name,GroupScope,GroupCategory,@{n='Direct members';e={($_.Members | ForEach-Object {($_ -split ',')[0]}) -join ' '}}
}
