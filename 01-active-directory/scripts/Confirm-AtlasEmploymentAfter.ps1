& {
$ErrorActionPreference='Stop'
if ($env:COMPUTERNAME -ne 'SYD-PC007') { throw 'Use SYD-PC007' }
$server='syd-dc01.ad.atlas.test'
if (!(Test-NetConnection $server -Port 445 -InformationLevel Quiet)) { throw 'SMB unreachable' }
$prefix="\\$server\"
if (Get-SmbMapping | Where-Object { $_.RemotePath -like "$prefix*" }) { throw 'Existing mapping to test server' }
$roles=[ordered]@{E017='Finance';E018='Sales';E041='Finance'}
$rows=foreach ($id in $roles.Keys) {
    $dept=$roles[$id]
    $other=if ($dept -eq 'Finance') {'Sales'} else {'Finance'}
    $own=$prefix+$dept
    $blocked=$prefix+$other
    $name="ad05-$([guid]::NewGuid().ToString('N')).txt"
    $pw=Read-Host "Private password for ATLAS\$id" -AsSecureString
    try {
        $cred=[pscredential]::new("ATLAS\$id",$pw)
        New-SmbMapping -RemotePath $own -Credential $cred -Persistent $false -ErrorAction Stop | Out-Null
        try {
            if ([IO.File]::ReadAllText("$own\department-proof.txt").Trim() -ne "ATLAS AD-04 $dept") { throw 'Wrong reference file' }
            [IO.File]::WriteAllText("$own\$name",'created')
            try {
                [IO.File]::AppendAllText("$own\$name",'+edited')
                if ([IO.File]::ReadAllText("$own\$name") -ne 'created+edited') { throw 'Edit verification failed' }
            } finally { [IO.File]::Delete("$own\$name") }
            foreach ($test in @(
                { [IO.File]::ReadAllText("$blocked\department-proof.txt") | Out-Null },
                { [IO.File]::WriteAllText("$blocked\$name",'unexpected write'); try { [IO.File]::Delete("$blocked\$name") } catch {} },
                { [IO.File]::Open("$blocked\department-proof.txt",'Open','Write','ReadWrite').Dispose() }
            )) {
                try { & $test; throw "Unexpected cross-department access for $id" }
                catch { if (($_.Exception.GetBaseException().HResult -band 65535) -ne 5) { throw } }
            }
            [pscustomobject]@{
                User=$id
                Sales=if ($dept -eq 'Sales') {'READ/WRITE'} else {'DENIED'}
                Finance=if ($dept -eq 'Finance') {'READ/WRITE'} else {'DENIED'}
            }
        } finally { Remove-SmbMapping -RemotePath $own -Force -ErrorAction Stop }
    } finally { $pw.Dispose() }
}
'SYD-PC007 | AD-05 | AFTER'
[DateTimeOffset]::UtcNow.ToString('o')
$rows | Format-Table -AutoSize | Out-Host
$leaver='ATLAS\test.ad05.joiner'
$pw=Read-Host "Private password for $leaver" -AsSecureString
try {
    $cred=[pscredential]::new($leaver,$pw)
    $sales=$prefix+'Sales'
    $refusal=$null
    try { New-SmbMapping -RemotePath $sales -Credential $cred -Persistent $false -ErrorAction Stop | Out-Null }
    catch {
        if ($_.FullyQualifiedErrorId -notmatch '\b1331\b') { throw }
        $refusal=$_.FullyQualifiedErrorId
    }
    if (!$refusal) {
        Remove-SmbMapping -RemotePath $sales -Force -ErrorAction Stop
        throw 'Disabled account unexpectedly connected'
    }
    "Leaver denied: $refusal"
    'PASS | E017 switched access | E018 and E041 controls pass | leaver denied'
} finally { $pw.Dispose() }
}
