& {
$ErrorActionPreference='Stop'
$user=[Security.Principal.WindowsIdentity]::GetCurrent()
if ($env:COMPUTERNAME -ne 'SYD-PC007' -or $user.Name -ne 'ATLAS\E017') { throw 'Sign in to SYD-PC007 as ATLAS\E017' }
$mode=Read-Host 'Type BASELINE, FAULT or RETEST'
if ($mode -notin 'BASELINE','FAULT','RETEST') { throw 'Unknown test mode' }
$start=Get-Date
gpupdate.exe /target:user /force /wait:90
if ($LASTEXITCODE) { throw 'User policy refresh failed' }
$result=@(gpresult.exe /scope:user /r)
if ($LASTEXITCODE) { throw 'gpresult failed' }
$name='U-Department-Drives'
$resultText=$result -join [Environment]::NewLine
$appliedSection=[regex]::Match($resultText,'(?ms)^\s*Applied Group Policy Objects\s*\r?\n\s*-+\r?\n(.*?)(?=\r?\n\s*\r?\n|\z)')
if (!$appliedSection.Success) { $result; throw 'Could not locate the English gpresult applied section' }
$applied=$appliedSection.Groups[1].Value -match "(?m)^\s+$name\s*$"
if ($applied -ne ($mode -ne 'FAULT')) { $result; throw 'Unexpected user policy scope' }
if ($mode -eq 'FAULT' -and $resultText -notmatch "(?m)^\s+$name\s*\r?\n\s*Filtering:\s+Disabled \(Link\)") {
    $result
    throw 'Expected gpresult to identify the disabled link'
}

$finance='\\syd-dc01.ad.atlas.test\Finance'
if ([IO.File]::ReadAllText("$finance\department-proof.txt").Trim() -ne 'ATLAS AD-04 Finance') { throw 'Finance UNC did not verify' }
try {
    [IO.File]::ReadAllText('\\syd-dc01.ad.atlas.test\Sales\department-proof.txt') | Out-Null
    throw 'Sales UNC unexpectedly read'
} catch {
    if (($_.Exception.GetBaseException().HResult -band 65535) -ne 5) { throw }
}
$f=Get-SmbMapping -LocalPath 'F:' -ErrorAction SilentlyContinue
$s=Get-SmbMapping -LocalPath 'S:' -ErrorAction SilentlyContinue
if ($s -or (Get-PSDrive -Name S -ErrorAction SilentlyContinue)) { throw 'Unexpected S: drive; review source' }
if ($mode -eq 'FAULT') {
    if ($f -or (Get-PSDrive -Name F -ErrorAction SilentlyContinue)) { throw 'Old F: still visible; review preference cleanup' }
    $drive='F: absent | S: absent'
} else {
    if ($f.RemotePath -ne $finance -or [IO.File]::ReadAllText('F:\department-proof.txt').Trim() -ne 'ATLAS AD-04 Finance') {
        throw 'F: did not resolve to Finance'
    }
    $drive='F: Finance, read verified | S: absent'
}
$log='Microsoft-Windows-GroupPolicy/Operational'
$events=@(Get-WinEvent -FilterHashtable @{LogName=$log;Id=5312,8005;StartTime=$start} -ErrorAction SilentlyContinue)
$done=$events | Where-Object Id -eq 8005 | Select-Object -First 1
$list=$events | Where-Object { $_.Id -eq 5312 -and (!$done -or $_.ActivityId -eq $done.ActivityId) } | Select-Object -First 1
"SYD-PC007 | $($user.Name) | $mode"
"gpresult | $name applied: $applied"
if ($mode -eq 'FAULT') { 'gpresult | Filtering: Disabled (Link)' }
"$drive | UNC Finance: READ | UNC Sales: DENIED"
if ($list) {
    $listed=$list.Message -match [regex]::Escape($name)
    "Event Viewer | 5312 | $($list.TimeCreated.ToString('o')) | record $($list.RecordId) | policy listed: $listed"
    "ActivityID $($list.ActivityId)"
    if ($listed -ne $applied) { throw 'Compare event and gpresult scope' }
} else {
    'Open Event Viewer for GroupPolicy/Operational and review event 5312 from this refresh.'
}
$lock=(Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System' -Name InactivityTimeoutSecs -ErrorAction SilentlyContinue).InactivityTimeoutSecs
"Workstation inactivity policy registry value: $lock seconds"
'PASS | Drive and UNC checks'
}
