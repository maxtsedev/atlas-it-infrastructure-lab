& {
$ErrorActionPreference = 'Stop'
if ($env:COMPUTERNAME -ne 'SYD-PC007' -or (Get-CimInstance Win32_ComputerSystem).Domain -ne 'ad.atlas.test') {
    throw 'Use the domain-joined SYD-PC007'
}
$serverName = 'syd-dc01.ad.atlas.test'
$prefix = "\\$serverName\"
$joiner = 'test.ad05.joiner'
$beforeOwners = [ordered]@{E017='Sales';E018='Sales';E041='Finance'}
$beforeOwners[$joiner] = 'Sales'
$afterOwners = [ordered]@{E017='Finance';E018='Sales';E041='Finance'}
$mappingCommand = Get-Command New-SmbMapping
$secrets = @{}

function Confirm-SmbReachable {
    if (!(Test-NetConnection -ComputerName $serverName -Port 445 -InformationLevel Quiet)) {
        throw 'Check DNS and SMB TCP 445'
    }
}
function New-AtlasTestMapping($staffId,$ownPath) {
    $existing = @(Get-SmbMapping | Where-Object { $_.RemotePath.StartsWith($prefix,[StringComparison]::OrdinalIgnoreCase) })
    if ($existing.Count) { throw "Disconnect existing mappings to $serverName first" }
    $login = "ATLAS\$staffId"
    $cred = [pscredential]::new($login,$secrets[$staffId])
    if ($mappingCommand.Parameters.ContainsKey('Credential')) {
        New-SmbMapping -RemotePath $ownPath -Credential $cred -Persistent $false -ErrorAction Stop | Out-Null
    } else {
        New-SmbMapping -RemotePath $ownPath -UserName $login -Password ($cred.GetNetworkCredential().Password) -Persistent $false -ErrorAction Stop | Out-Null
    }
}
function Test-AtlasDenied([scriptblock]$operation, [string]$description) {
    try {
        & $operation
    } catch {
        if (($_.Exception.GetBaseException().HResult -band 65535) -eq 5) { return }
        throw
    }
    throw "Unexpected allowed operation: $description"
}
function Test-AtlasAccessMatrix($owners) {
    foreach ($staffId in $owners.Keys) {
        $own = $owners[$staffId]
        $other = if ($own -eq 'Sales') {'Finance'} else {'Sales'}
        $ownPath = $prefix + $own
        $otherPath = $prefix + $other
        New-AtlasTestMapping $staffId $ownPath
        try {
            $probeName = 'ad05-' + [guid]::NewGuid().ToString('N') + '.txt'
            $ownProbe = Join-Path $ownPath $probeName
            $otherProbe = Join-Path $otherPath $probeName
            $otherSeed = Join-Path $otherPath 'department-proof.txt'
            if ([IO.File]::ReadAllText((Join-Path $ownPath 'department-proof.txt')).Trim() -ne "ATLAS AD-04 $own") {
                throw "Could not verify reference content for $staffId"
            }
            [IO.File]::WriteAllText($ownProbe,'created')
            try {
                [IO.File]::AppendAllText($ownProbe,'+edited')
                if ([IO.File]::ReadAllText($ownProbe) -ne 'created+edited') { throw "Could not verify edit for $staffId" }
            } finally { [IO.File]::Delete($ownProbe) }

            Test-AtlasDenied { [IO.File]::ReadAllText($otherSeed) | Out-Null } "$staffId read $other"
            Test-AtlasDenied {
                [IO.File]::WriteAllText($otherProbe,'unexpected cross-department write')
                try { [IO.File]::Delete($otherProbe) } catch {}
            } "$staffId create $other"
            Test-AtlasDenied {
                $writeHandle = [IO.File]::Open($otherSeed,'Open','Write','ReadWrite')
                $writeHandle.Dispose()
            } "$staffId open $other reference file for modification"
            $row = [ordered]@{User=$staffId}
            foreach ($target in 'Sales','Finance') {
                $row[$target] = if ($target -eq $own) {'READ/WRITE'} else {'DENIED'}
            }
            [pscustomobject]$row
        } finally { Remove-SmbMapping -RemotePath $ownPath -Force -ErrorAction Stop }
    }
}

try {
    'AD-05 | Windows SMB error 1331 is the expected leaver result'
    $mode = Read-Host 'Type FULL for a new exercise, or AFTER for an already completed DC change'
    if ($mode -notin 'FULL','AFTER') { throw 'Choose FULL or AFTER' }
    foreach ($staffId in $beforeOwners.Keys) {
        $secrets[$staffId] = Read-Host "Private password for ATLAS\$staffId" -AsSecureString
    }
    Confirm-SmbReachable
    if ($mode -eq 'FULL') {
        $before = @(Test-AtlasAccessMatrix $beforeOwners)
        'SYD-PC007 | AD-05 | BEFORE transfer and departure'
        $beforeAt = [DateTimeOffset]::UtcNow.ToString('o')
        "$beforeAt UTC | PASS | fresh SMB mappings removed"
        $before | Format-Table -AutoSize | Out-Host
        if ((Read-Host 'Wait for DC changes. Type AFTER when DC shows PASS, or STOP to quit') -ne 'AFTER') {
            return
        }
        Confirm-SmbReachable
    }
    $after = @(Test-AtlasAccessMatrix $afterOwners)
    'SYD-PC007 | AD-05 | AFTER transfer'
    "Access verified at $([DateTimeOffset]::UtcNow.ToString('o')) UTC"
    $after | Format-Table -AutoSize | Out-Host
    $salesPath = $prefix + 'Sales'
    $leaverErrorId = $null
    try {
        New-AtlasTestMapping $joiner $salesPath
    } catch {
        $leaverErrorId = $_.FullyQualifiedErrorId
        $baseError = $_.Exception.GetBaseException()
        if ($leaverErrorId -notmatch '\b1331\b' -and
            ($baseError.HResult -band 65535) -ne 1331) { throw }
    }
    if (!$leaverErrorId) {
        Remove-SmbMapping -RemotePath $salesPath -Force -ErrorAction Stop
        throw 'Leaver unexpectedly connected to Sales'
    }
    if ($mode -eq 'FULL') {
        "Before verified at $beforeAt UTC"
        $comparison = foreach ($early in $before) {
            $late = $after | Where-Object User -eq $early.User
            if ($early.User -in 'E018','E041' -and
                ($early.Sales -ne $late.Sales -or $early.Finance -ne $late.Finance)) {
                throw "Peer result changed: $($early.User)"
            }
            $salesAfter = if ($late) {$late.Sales} else {'CONNECT DENIED'}
            $financeAfter = if ($late) {$late.Finance} else {'--'}
            [pscustomobject]@{
                User=$early.User;SalesBefore=$early.Sales;SalesAfter=$salesAfter
                FinanceBefore=$early.Finance;FinanceAfter=$financeAfter
            }
        }
        $comparison | Format-Table -AutoSize
    } else {
        'Compare AFTER controls with saved BEFORE evidence.'
    }
    "Leaver SMB refusal: $leaverErrorId"
    'PASS | E017 Finance access | Sales denied | peer controls pass | leaver denied'
} finally {
    foreach ($secret in $secrets.Values) { $secret.Dispose() }
}
}
