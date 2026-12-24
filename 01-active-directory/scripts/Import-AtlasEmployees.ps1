& {
$ErrorActionPreference='Stop'
if($env:COMPUTERNAME -ne 'SYD-DC01'){throw 'Run only on SYD-DC01'}
Import-Module ActiveDirectory
$base='DC=ad,DC=atlas,DC=test'
if((Get-ADDomain).DistinguishedName -ne $base){throw 'Wrong domain'}
$root="OU=ATLAS,$base"
$staff="OU=Employees,$root"
# Frozen intake from employees.csv, LF between lines, no terminal LF.
$csv=@(
'EmployeeID,GivenName,Surname,Department,Title,Office'
'E001,Ari,Chan,HR,HR Officer,SYD'
'E002,Bea,Brown,HR,HR Officer,SYD'
'E003,Cole,Wong,HR,HR Officer,SYD'
'E004,Dina,Taylor,HR,HR Officer,SYD'
'E005,Eli,Nguyen,HR,HR Officer,MEL'
'E006,Faye,Garcia,Sales,Sales Consultant,SYD'
'E007,Glen,Chen,Sales,Sales Consultant,MEL'
'E008,Hana,Patel,Sales,Sales Consultant,SYD'
'E009,Ivan,Kim,Sales,Sales Consultant,SYD'
'E010,Juno,Singh,Sales,Sales Consultant,MEL'
'E011,Kai,Patel,Sales,Sales Consultant,SYD'
'E012,Lara,Kim,Sales,Sales Consultant,SYD'
'E013,Mo,Singh,Sales,Sales Consultant,MEL'
'E014,Nina,Chan,Sales,Sales Consultant,SYD'
'E015,Owen,Brown,Sales,Sales Consultant,SYD'
'E016,Pia,Wong,Sales,Sales Consultant,MEL'
'E017,Quinn,Taylor,Sales,Sales Consultant,SYD'
'E018,Remy,Nguyen,Sales,Sales Consultant,SYD'
'E019,Sam,Garcia,Sales,Sales Consultant,SYD'
'E020,Tess,Chen,Sales,Sales Consultant,MEL'
'E021,Uma,Nguyen,Sales,Sales Consultant,SYD'
'E022,Vic,Garcia,Sales,Sales Consultant,SYD'
'E023,Wen,Chen,Sales,Sales Consultant,MEL'
'E024,Xena,Patel,Sales,Sales Consultant,SYD'
'E025,Yuki,Kim,Sales,Sales Consultant,SYD'
'E026,Zoe,Singh,Sales,Sales Consultant,MEL'
'E027,Alex,Chan,Sales,Sales Consultant,SYD'
'E028,Bryn,Brown,Sales,Sales Consultant,SYD'
'E029,Cleo,Wong,Sales,Sales Consultant,MEL'
'E030,Dara,Taylor,Sales,Sales Consultant,SYD'
'E031,Evan,Brown,Sales,Sales Consultant,SYD'
'E032,Fern,Wong,Sales,Sales Consultant,MEL'
'E033,Gabe,Taylor,Sales,Sales Consultant,SYD'
'E034,Hope,Nguyen,Sales,Sales Consultant,SYD'
'E035,Iris,Garcia,Sales,Sales Consultant,MEL'
'E036,Joel,Chen,Finance,Accounts Officer,SYD'
'E037,Kit,Patel,Finance,Accounts Officer,SYD'
'E038,Leon,Kim,Finance,Accounts Officer,SYD'
'E039,May,Singh,Finance,Accounts Officer,MEL'
'E040,Noah,Chan,Finance,Accounts Officer,SYD'
'E041,Orla,Kim,Finance,Accounts Officer,SYD'
'E042,Paul,Singh,Finance,Accounts Officer,SYD'
'E043,Rae,Chan,Finance,Accounts Officer,MEL'
'E044,Sean,Brown,IT,Support Analyst,SYD'
'E045,Tina,Wong,IT,Support Analyst,SYD'
'E046,Vera,Taylor,IT,Support Analyst,SYD'
'E047,Will,Nguyen,IT,Support Analyst,MEL'
'E048,Yan,Garcia,IT,Support Analyst,SYD'
'E049,Zara,Chen,IT,Support Analyst,SYD'
'E050,Luca,Patel,IT,Support Analyst,MEL'
)
$hash=[Security.Cryptography.SHA256]::Create()
try {
 $bytes=[Text.Encoding]::UTF8.GetBytes(($csv -join "`n"))
 $digest=[BitConverter]::ToString($hash.ComputeHash($bytes)).Replace('-','')
} finally {$hash.Dispose()}
if($digest -ne 'D6A2B512010DCE498C80CE194F0F1D1AB6CF06078BBE50CB4F7B227A076EF012'){throw 'Intake changed'}
$rows=$csv | ConvertFrom-Csv
$counts=[ordered]@{HR=5;Sales=30;Finance=8;IT=7}
$pilot='E017','E018','E041'
$ids=@{}
foreach($r in $rows){
 $id=$r.EmployeeID
 if($id -cnotmatch '^E0(0[1-9]|[1-4][0-9]|50)$' -or $ids.ContainsKey($id)){throw "Invalid or repeated ID $id"}
 if($r.Department -cnotin $counts.Keys){throw "Invalid department $id"}
 $ids[$id]=$r
}
if($ids.Count -ne 50){throw 'Expected 50 IDs'}
function Read-AtlasState {
 $state=@{}
 foreach($d in $counts.Keys){
  Get-ADOrganizationalUnit -Identity "OU=$d,$staff" | Out-Null
  $g=Get-ADGroup -Identity "GG_$d" -Properties MemberOf,Members
  $l=Get-ADGroup -Identity "DL_${d}_Modify" -Properties Members
  if($g.DistinguishedName -ne "CN=GG_$d,OU=Roles,OU=Groups,$root" -or
     $l.DistinguishedName -ne "CN=DL_${d}_Modify,OU=Resources,OU=Groups,$root" -or
     $g.GroupScope -ne 'Global' -or $l.GroupScope -ne 'DomainLocal' -or
     $g.GroupCategory -ne 'Security' -or $l.GroupCategory -ne 'Security' -or
     $g.MemberOf.Count -ne 1 -or $l.DistinguishedName -notin $g.MemberOf -or
     $l.Members.Count -ne 1 -or $g.DistinguishedName -notin $l.Members){throw "Group mismatch $d"}
 }
 $users=@(Get-ADUser -SearchBase $staff -Filter * -Properties MemberOf,EmployeeID,Department,Title,Office,DisplayName,pwdLastSet)
 foreach($u in $users){
  $id=$u.SamAccountName
  if(!$ids.ContainsKey($id) -or $state.ContainsKey($id)){throw "Unexpected user $id"}
  $r=$ids[$id]
  $d=$r.Department
  if(!$u.Enabled -or $u.EmployeeID -ne $id -or $u.UserPrincipalName -ne "$id@ad.atlas.test" -or
     $u.DistinguishedName -ne "CN=$id,OU=$d,$staff" -or $u.Department -ne $d -or
     $u.GivenName -ne $r.GivenName -or $u.Surname -ne $r.Surname -or
     $u.DisplayName -ne "$($r.GivenName) $($r.Surname)" -or
     $u.Title -ne $r.Title -or $u.Office -ne $r.Office -or
     $u.MemberOf.Count -ne 1 -or "CN=GG_$d,OU=Roles,OU=Groups,$root" -notin $u.MemberOf){throw "Review existing $id"}
  $state[$id]=$u
 }
 foreach($id in $ids.Keys){
  $hits=@(Get-ADObject -LDAPFilter "(|(sAMAccountName=$id)(employeeID=$id)(userPrincipalName=$id@ad.atlas.test)(cn=$id))")
  if($state.ContainsKey($id)){
   if($hits.Count -ne 1 -or $hits[0].ObjectGUID -ne $state[$id].ObjectGUID){throw "Conflict $id"}
  } elseif($hits.Count -or $id -in $pilot){throw "Conflict or missing pilot $id"}
 }
 foreach($d in $counts.Keys){
  $set=@($users | Where-Object Department -eq $d)
  $direct=@(Get-ADGroupMember -Identity "GG_$d")
  $nested=@(Get-ADGroupMember -Identity "DL_${d}_Modify" -Recursive)
  if($direct.Count -ne $set.Count -or $nested.Count -ne $set.Count){throw "Group count $d"}
  foreach($u in $set){
   if($u.ObjectGUID -notin $direct.ObjectGUID -or $u.ObjectGUID -notin $nested.ObjectGUID){throw "Group identity $d"}
  }
 }
 return $state
}
function New-AtlasEmployee($r){
 $id=$r.EmployeeID
 $d=$r.Department
 $params=@{
  Name=$id;EmployeeID=$id;SamAccountName=$id;UserPrincipalName="$id@ad.atlas.test"
  GivenName=$r.GivenName;Surname=$r.Surname;DisplayName="$($r.GivenName) $($r.Surname)"
  Department=$d;Title=$r.Title;Office=$r.Office;Path="OU=$d,$staff"
 }
 # Lab-only identities. Discard the random initial password. Reset individually before sign-in.
 $secret=New-Object System.Security.SecureString
 $rng=[Security.Cryptography.RandomNumberGenerator]::Create()
 $buf=New-Object byte[] 32
 try {
  $alphabet='ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!#'
  do {
   $rng.GetBytes($buf)
   $chars=foreach($b in $buf){$alphabet[$b -band 63]}
  } until(($chars -cmatch '[A-Z]') -and ($chars -cmatch '[a-z]') -and ($chars -match '[0-9]'))
  foreach($ch in $chars){$secret.AppendChar($ch)}
  $secret.MakeReadOnly()
  $new=New-ADUser @params -Enabled $false -PassThru
  Set-ADAccountPassword -Identity $new -Reset -NewPassword $secret
  Add-ADGroupMember -Identity "GG_$d" -Members $new
  Enable-ADAccount -Identity $new
 } finally {
  $secret.Dispose()
  $rng.Dispose()
  [Array]::Clear($buf,0,$buf.Length)
  if($chars){[Array]::Clear($chars,0,$chars.Length)}
 }
}
function Invoke-AtlasIntake([int]$pass){
 $before=Read-AtlasState
 if($pass -eq 2 -and $before.Count -ne 50){throw 'Stop before repeat'}
 $created=0
 foreach($r in $rows){
  if($before.ContainsKey($r.EmployeeID)){continue}
  if($pass -ne 1){throw 'Unexpected missing employee'}
  Write-Host "Creating $($r.EmployeeID)"
  New-AtlasEmployee $r
  $created++
 }
 $after=Read-AtlasState
 if($after.Count -ne 50 -or $created+$before.Count -ne 50){throw 'Total mismatch'}
 foreach($id in $before.Keys){
  if($before[$id].ObjectGUID -ne $after[$id].ObjectGUID -or
     $before[$id].pwdLastSet -ne $after[$id].pwdLastSet){throw "Identity changed $id"}
 }
 Write-Host "Run $pass | created $created | skipped $($before.Count) | total $($after.Count)"
 return $after
}
$first=Invoke-AtlasIntake 1
$second=Invoke-AtlasIntake 2
foreach($id in $first.Keys){
 if($first[$id].ObjectGUID -ne $second[$id].ObjectGUID -or
    $first[$id].pwdLastSet -ne $second[$id].pwdLastSet){throw "Repeat changed $id"}
}
$summary=foreach($d in $counts.Keys){
 $n=@($second.Values | Where-Object Department -eq $d).Count
 if($n -ne $counts[$d]){throw "Department total $d"}
 [pscustomobject]@{Dept=$d;Expected=$counts[$d];Actual=$n;OU='PASS';DirectGG='PASS';NestedDL='PASS'}
}
'SYD-DC01 | ad.atlas.test | AD-03'
$summary | Format-Table -AutoSize
'PASS | 50 enabled | 50 unique IDs | 50 unchanged GUIDs and pwdLastSet on repeat'
}
