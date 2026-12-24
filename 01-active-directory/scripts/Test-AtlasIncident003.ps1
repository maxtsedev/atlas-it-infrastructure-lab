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
 $rows=foreach ($id in 'E017','E041') {
    if (Get-SmbMapping | Where-Object {$_.RemotePath.StartsWith("$root\",[StringComparison]::OrdinalIgnoreCase)}) {throw 'Existing mapping. Stop and review.'}
    $pw=Read-Host "Private password for ATLAS\$id" -AsSecureString
    $remote=$root+'\IPC$'
    try {
        New-SmbMapping -RemotePath $remote -Credential ([pscredential]::new("ATLAS\$id",$pw)) -Persistent $false | Out-Null
        try {
            $ref="$root\Finance\department-proof.txt"
            if ($mode -eq 'FAULT' -and $id -eq 'E041') {
                Confirm-Denied $ref
                $status='DENIED (5)'
            } else {
                if ([IO.File]::ReadAllText($ref).Trim() -ne 'ATLAS AD-04 Finance') {throw 'Wrong proof'}
                $file="$root\Finance\inc003-$([guid]::NewGuid()).txt"
                [IO.File]::WriteAllText($file,'created')
                try {
                    [IO.File]::AppendAllText($file,'+edited')
                    if ([IO.File]::ReadAllText($file) -ne 'created+edited') {throw 'Edit failed'}
                } finally { [IO.File]::Delete($file) }
                $status='READ CREATE EDIT REOPEN'
            }
            Confirm-Denied "$root\Sales\department-proof.txt"
            "$id | Finance $status | Sales DENIED (5)"
        } finally {Remove-SmbMapping -RemotePath $remote -Force}
    } finally {$pw.Dispose()}
 }
 "SYD-PC007 | INC-003 | $mode | $([DateTimeOffset]::UtcNow.ToString('o'))"
 "$root | TCP 445 OK | authenticated IPC per account"
 $rows
 'PASS | Expected results'
}
