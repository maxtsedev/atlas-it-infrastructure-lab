& {
 $ErrorActionPreference='Stop'
 $identity=[Security.Principal.WindowsIdentity]::GetCurrent().Name
 if ($env:COMPUTERNAME -ne 'SYD-PC007' -or $identity -ne 'ATLAS\E017') {throw 'Use the E017 desktop on SYD-PC007'}
 $finance='\\syd-dc01.ad.atlas.test\Finance'
 $sales='\\syd-dc01.ad.atlas.test\Sales\department-proof.txt'
 function Confirm-AtlasDriveState($phase,[bool]$expected) {
    $lines=@(gpresult.exe /scope:user /r)
    if ($LASTEXITCODE) {throw 'gpresult failed'}
    $section=[regex]::Match(($lines -join [Environment]::NewLine),'(?ms)^\s*Applied Group Policy Objects\s*\r?\n\s*-+\r?\n(.*?)(?=\r?\n\s*\r?\n|\z)')
    if ($section.Groups[1].Value -notmatch '(?m)^\s+U-Department-Drives\s*$') {throw 'Review applied user GPOs'}
    if ([IO.File]::ReadAllText("$finance\department-proof.txt").Trim() -ne 'ATLAS AD-04 Finance') {throw 'Finance UNC check failed'}
    try {[IO.File]::ReadAllText($sales) | Out-Null; throw 'Unexpected Sales access'}
    catch {if (($_.Exception.GetBaseException().HResult -band 65535) -ne 5) {throw}}
    if (Get-PSDrive S -ErrorAction SilentlyContinue) {throw 'Unexpected S drive'}
    $mapping=Get-SmbMapping -LocalPath 'F:' -ErrorAction SilentlyContinue
    if ($expected) {
        if ($mapping.RemotePath -ne $finance -or [IO.File]::ReadAllText('F:\department-proof.txt').Trim() -ne 'ATLAS AD-04 Finance') {throw 'Check F mapping and file'}
        $state='Finance proof read'
    } else {
        if ($mapping -or [IO.Directory]::Exists('F:\')) {throw 'F still present'}
        $state='absent'
    }
    "$([DateTimeOffset]::UtcNow.ToString('o')) | $phase | F: $state | S: absent"
    'U-Department-Drives applied | Finance UNC read | Sales denied (5)'
 }
 $mode=Read-Host 'Enter RUN for simulation or SIGNIN after signing out and back in'
 "SYD-PC007 | $identity | INC-007 | $mode"
 if ($mode -eq 'SIGNIN') {Confirm-AtlasDriveState 'SIGNIN' $true; return}
 if ($mode -ne 'RUN') {throw 'Unknown mode'}
 Confirm-AtlasDriveState 'BASELINE' $true
 try {
    Remove-SmbMapping -LocalPath 'F:' -Force -ErrorAction Stop
    Confirm-AtlasDriveState 'FAULT' $false
 } finally {
    gpupdate.exe /target:user /force /wait:90
    if ($LASTEXITCODE) {throw 'Policy refresh failed. Check user policy and sign in again.'}
    Confirm-AtlasDriveState 'RESTORED' $true
 }
}
