& {
$ErrorActionPreference='Stop'
if($env:COMPUTERNAME -ne 'SYD-DC01'){throw 'Use SYD-DC01'}
Import-Module ActiveDirectory
$base='DC=ad,DC=atlas,DC=test'
if((Get-ADDomain).DistinguishedName -ne $base){throw 'Wrong domain'}
$root="OU=ATLAS,$base"
$rows=@(
'EmployeeID,GivenName,Surname,Department,Title,Office'
'E017,Quinn,Taylor,Sales,Sales Consultant,SYD'
'E018,Remy,Nguyen,Sales,Sales Consultant,SYD'
'E041,Orla,Kim,Finance,Accounts Officer,SYD'
) | ConvertFrom-Csv
foreach($dept in 'Sales','Finance'){
 Get-ADOrganizationalUnit "OU=$dept,OU=Employees,$root" | Out-Null
 $gg=Get-ADGroup "GG_$dept" -Properties MemberOf
 $dl=Get-ADGroup "DL_${dept}_Modify"
 if($gg.DistinguishedName -ne "CN=GG_$dept,OU=Roles,OU=Groups,$root" -or
    $dl.DistinguishedName -ne "CN=DL_${dept}_Modify,OU=Resources,OU=Groups,$root" -or
    $gg.MemberOf.Count -ne 1 -or $dl.DistinguishedName -notin $gg.MemberOf){throw "Review $dept group chain"}
}
foreach($row in $rows){
 $id=$row.EmployeeID
 if(Get-ADObject -LDAPFilter "(|(sAMAccountName=$id)(employeeID=$id)(userPrincipalName=$id@ad.atlas.test)(cn=$id))"){throw "Existing identity $id. Stop and review."}
}
foreach($row in $rows){
 $id=$row.EmployeeID
 $dept=$row.Department
 $params=@{
  Name=$id
  EmployeeID=$id
  SamAccountName=$id
  UserPrincipalName="$id@ad.atlas.test"
  GivenName=$row.GivenName
  Surname=$row.Surname
  DisplayName="$($row.GivenName) $($row.Surname)"
  Department=$dept
  Title=$row.Title
  Office=$row.Office
  Path="OU=$dept,OU=Employees,$root"
 }
 $pw=Read-Host "New private lab password for $id" -AsSecureString
 try {
  if(!$pw.Length){throw "Empty password for $id"}
  $new=New-ADUser @params -Enabled $false -PassThru
  Set-ADAccountPassword -Identity $new -Reset -NewPassword $pw
  Add-ADGroupMember -Identity "GG_$dept" -Members $new
  Enable-ADAccount -Identity $new
 } finally {if($pw){$pw.Dispose()}}
}
$result=foreach($row in $rows){
 $id=$row.EmployeeID
 $dept=$row.Department
 $u=Get-ADUser $id -Properties MemberOf,EmployeeID,Department,Title,Office
 $dl="DL_${dept}_Modify"
 $role="CN=GG_$dept,OU=Roles,OU=Groups,$root"
 if(!$u.Enabled -or $u.DistinguishedName -ne "CN=$id,OU=$dept,OU=Employees,$root" -or
    $u.EmployeeID -ne $id -or $u.UserPrincipalName -ne "$id@ad.atlas.test" -or
    $u.Department -ne $dept -or $u.Office -ne $row.Office -or $u.Title -ne $row.Title -or
    $u.MemberOf.Count -ne 1 -or $role -notin $u.MemberOf -or
    $u.DistinguishedName -notin (Get-ADGroupMember $dl -Recursive).DistinguishedName){throw "Review $id"}
 [pscustomobject]@{ID=$id;Enabled=$u.Enabled;OU=$dept;Direct="GG_$dept";Nested=$dl;Check='PASS'}
}
"SYD-DC01 | ad.atlas.test | pilot directory checks"
$result | Format-Table -AutoSize
}
