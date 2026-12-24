& {
$ErrorActionPreference = 'Stop'
if ($env:COMPUTERNAME -ne 'SYD-PC007' -or (Get-CimInstance Win32_ComputerSystem).Domain -ne 'ad.atlas.test') {
    throw 'Use the domain-joined SYD-PC007'
}
$serverName = 'syd-dc01.ad.atlas.test'
if (!(Test-NetConnection -ComputerName $serverName -Port 445 -InformationLevel Quiet)) {
    throw 'Check DNS, the isolated LAN Segment and SMB TCP 445'
}
$employees = [ordered]@{HR='E001';Sales='E018';Finance='E041';IT='E044'}
$mappingCommand = Get-Command New-SmbMapping
function Test-CrossDepartmentDenied($path,$probe) {
    try {
        [IO.File]::ReadAllText((Join-Path $path 'department-proof.txt')) | Out-Null
        throw "Unexpected successful read: $path"
    } catch {
        if (($_.Exception.GetBaseException().HResult -band 65535) -ne 5) { throw }
    }
    try {
        [IO.File]::WriteAllText($probe,'unexpected cross-department write')
    } catch {
        if (($_.Exception.GetBaseException().HResult -band 65535) -ne 5) { throw }
        return
    }
    try { [IO.File]::Delete($probe) } catch {}
    throw "Unexpected successful write: $path"
}

$report = foreach ($department in $employees.Keys) {
    $id = $employees[$department]
    $userName = "ATLAS\$id"
    $prefix = "\\$serverName\"
    $ownPath = $prefix + $department
    $existing = @(Get-SmbMapping | Where-Object { $_.RemotePath.StartsWith($prefix,[StringComparison]::OrdinalIgnoreCase) })
    if ($existing.Count) { throw "Disconnect existing mappings to $serverName first" }
    $pw = Read-Host "Private password for $userName ($department)" -AsSecureString
    $opened = $false
    try {
        $credential = [pscredential]::new($userName,$pw)
        if ($mappingCommand.Parameters.ContainsKey('Credential')) {
            New-SmbMapping -RemotePath $ownPath -Credential $credential -Persistent $false | Out-Null
        } else {
            New-SmbMapping -RemotePath $ownPath -UserName $userName -Password ($credential.GetNetworkCredential().Password) -Persistent $false | Out-Null
        }
        $opened = $true
        $nonce = [guid]::NewGuid().ToString('N')
        $probeName = "ad04-$id-$nonce.txt"
        $ownProbe = Join-Path $ownPath $probeName
        if ([IO.File]::ReadAllText((Join-Path $ownPath 'department-proof.txt')).Trim() -ne "ATLAS AD-04 $department") {
            throw "Unexpected seed file for $department"
        }
        [IO.File]::WriteAllText($ownProbe,'created')
        try {
            if ([IO.File]::ReadAllText($ownProbe) -ne 'created') { throw "Could not reopen $ownProbe" }
            [IO.File]::AppendAllText($ownProbe,'+edited')
            if ([IO.File]::ReadAllText($ownProbe) -ne 'created+edited') { throw "Could not verify edit $ownProbe" }
        } finally { [IO.File]::Delete($ownProbe) }

        $row = [ordered]@{User=$id}
        foreach ($target in $employees.Keys) {
            if ($target -eq $department) {
                $row[$target] = 'READ/WRITE'
            } else {
                $targetPath = $prefix + $target
                Test-CrossDepartmentDenied $targetPath (Join-Path $targetPath $probeName)
                $row[$target] = 'DENIED'
            }
        }
        [pscustomobject]$row
    } finally {
        $pw.Dispose()
        if ($opened) { Remove-SmbMapping -RemotePath $ownPath -Force }
    }
}
'SYD-PC007 | AD-04 | SMB access over UNC'
$report | Format-Table -AutoSize
'PASS | 4 read/create/edit/reopen checks | 12 read/write access-denied pairs'
}
