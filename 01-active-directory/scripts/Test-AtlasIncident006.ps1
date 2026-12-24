& {
 $ErrorActionPreference='Stop'
 if ($env:COMPUTERNAME -ne 'SYD-PC007' -or $env:USERNAME -ne 'LabLocal' -or $env:USERDOMAIN -ne 'SYD-PC007') {throw 'Use SYD-PC007 local LabLocal'}
 $mode=Read-Host 'BASELINE, FAULT or RETEST'
 if ($mode -notin 'BASELINE','FAULT','RETEST') {throw 'Check mode'}
 $server='syd-dc01.ad.atlas.test'
 $root="\\$server"
 if (!(Test-NetConnection $server -Port 445 -InformationLevel Quiet)) {throw 'SMB unavailable'}
 function Confirm-Denied($path) {
    try { [IO.File]::ReadAllText($path) | Out-Null }
    catch { if (($_.Exception.GetBaseException().HResult -band 65535) -eq 5) {return}; throw }
    throw "Unexpected read on $path"
 }
 $rows=foreach ($id in 'E017','E018','E041') {
    if (Get-SmbMapping | Where-Object {$_.RemotePath.StartsWith("$root\",[StringComparison]::OrdinalIgnoreCase)}) {throw 'Existing mapping. Stop and review.'}
    $pw=Read-Host "Private password for ATLAS\$id" -AsSecureString
    $remote=$root+'\IPC$'
    try {
        New-SmbMapping -ErrorAction Stop -RemotePath $remote -Credential ([pscredential]::new("ATLAS\$id",$pw)) -Persistent $false | Out-Null
        try {
            $result=foreach ($dept in 'Finance','Sales') {
                $ref="$root\$dept\department-proof.txt"
                $own=if ($id -eq 'E018') {'Sales'} else {'Finance'}
                if ($dept -eq $own) {
                    if ([IO.File]::ReadAllText($ref).Trim() -ne "ATLAS AD-04 $dept") {throw 'Wrong proof'}
                    $file="$root\$dept\inc006-$([guid]::NewGuid()).txt"
                    [IO.File]::WriteAllText($file,'created')
                    try {
                        [IO.File]::AppendAllText($file,'+edited')
                        if ([IO.File]::ReadAllText($file) -ne 'created+edited') {throw 'Edit failed'}
                    } finally {[IO.File]::Delete($file)}
                    "$dept READ/WRITE"
                } elseif ($mode -eq 'FAULT' -and $id -eq 'E017') {
                    if ([IO.File]::ReadAllText($ref).Trim() -ne 'ATLAS AD-04 Sales') {throw 'Wrong Sales proof'}
                    'Sales UNEXPECTED READ'
                } else {
                    Confirm-Denied $ref
                    try {$h=[IO.File]::Open($ref,'Open','Write','ReadWrite'); $h.Dispose(); throw 'Unexpected write access'}
                    catch {if (($_.Exception.GetBaseException().HResult -band 65535) -ne 5) {throw}}
                    "$dept READ/WRITE DENIED (5)"
                }
            }
            "$id | $($result -join ' | ')"
        } finally {Remove-SmbMapping -ErrorAction Stop -RemotePath $remote -Force}
    } finally {$pw.Dispose()}
 }
 "SYD-PC007 | INC-006 | $mode | $([DateTimeOffset]::UtcNow.ToString('o'))"
 "$root | TCP 445 OK | authenticated IPC per account"
 $rows
 if ($mode -eq 'FAULT') {'FAULT REPRODUCED | restore immediately'} else {'PASS | Expected results'}
}



