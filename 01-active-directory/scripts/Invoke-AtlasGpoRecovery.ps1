& {
    $ErrorActionPreference = 'Stop'
    if ($env:COMPUTERNAME -ne 'SYD-DC01' -or (Get-ADDomain).DNSRoot -ne 'ad.atlas.test') { throw 'Use SYD-DC01' }
    $name = 'U-AD08-Explorer-Recovery'
    $target = 'OU=Finance,OU=Employees,OU=ATLAS,DC=ad,DC=atlas,DC=test'
    $key = 'HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer'
    $folder = Join-Path $env:ProgramData 'ATLAS\AD-08\GPO'
    $recordFile = Join-Path $folder 'baseline.json'
    $mode = Read-Host 'BASELINE, CHANGE or RESTORE'
    if ($mode -eq 'BASELINE') {
        if (Test-Path $recordFile) { throw 'Backup record exists. Review it before retrying.' }
        if (Get-GPO -Name $name -ErrorAction SilentlyContinue) { throw 'Test GPO already exists. Review before retrying.' }
        $user = Get-ADUser E017
        if (!$user.Enabled -or $user.DistinguishedName -ne "CN=E017,$target") { throw 'Check E017 scope' }
        New-Item -Path $folder -ItemType Directory -Force | Out-Null
        $gpo = New-GPO -Name $name -Comment 'ATLAS AD-08 disposable Explorer recovery drill'
        Set-GPPermission -Guid $gpo.Id -TargetName 'Authenticated Users' -TargetType Group -PermissionLevel GpoRead -Replace | Out-Null
        Set-GPPermission -Guid $gpo.Id -TargetName 'ATLAS\E017' -TargetType User -PermissionLevel GpoApply | Out-Null
        Set-GPRegistryValue -Guid $gpo.Id -Key $key -ValueName NoDrives -Type DWord -Value 0 | Out-Null
        $backup = Backup-GPO -Guid $gpo.Id -Path $folder -Comment 'AD-08 baseline: all drives visible'
        if (!$backup.Id -or $backup.GpoId -ne $gpo.Id -or !(Test-Path (Join-Path $folder "{$($backup.Id)}"))) { throw 'Backup verification failed' }
        [ordered]@{ BackupId=$backup.Id; GpoId=$gpo.Id; BackedUpUtc=[DateTimeOffset]::UtcNow.ToString('o') } |
            ConvertTo-Json | Set-Content -LiteralPath $recordFile -Encoding UTF8
        New-GPLink -Guid $gpo.Id -Target $target -LinkEnabled Yes | Out-Null
    } elseif ($mode -notin 'CHANGE','RESTORE') { throw 'Unknown operation' }
    $record = Get-Content -LiteralPath $recordFile -Raw | ConvertFrom-Json
    $gpo = Get-GPO -Guid ([guid]$record.GpoId)
    if ($gpo.DisplayName -ne $name -or !(Test-Path (Join-Path $folder "{$($record.BackupId)}"))) { throw 'Check GPO identity and backup path' }
    if ($mode -eq 'CHANGE') {
        if ((Get-GPRegistryValue -Guid $gpo.Id -Key $key -ValueName NoDrives).Value -ne 0) { throw 'Expected baseline NoDrives=0' }
        Set-GPRegistryValue -Guid $gpo.Id -Key $key -ValueName NoDrives -Type DWord -Value 32 | Out-Null
    }
    if ($mode -eq 'RESTORE') {
        Restore-GPO -BackupId ([guid]$record.BackupId) -Path $folder -Confirm:$false | Out-Null
    }
    $value = (Get-GPRegistryValue -Guid $gpo.Id -Key $key -ValueName NoDrives).Value
    $link = (Get-GPInheritance -Target $target).GpoLinks | Where-Object GpoId -eq $gpo.Id
    if (!$link.Enabled -or $value -ne (@{BASELINE=0;CHANGE=32;RESTORE=0}[$mode])) { throw 'Check link and policy value' }
    "SYD-DC01 | AD-08 | $mode | $([DateTimeOffset]::UtcNow.ToString('o'))"
    "$name | $($gpo.Id) | Finance OU link enabled"
    "Backup ID $($record.BackupId) | $($record.BackedUpUtc)"
    "NoDrives=$value | PASS on DC | $folder"
}
