& {
    $ErrorActionPreference='Stop'
    if ($env:COMPUTERNAME -ne 'SYD-PC007' -or $env:USERDOMAIN -ne 'SYD-PC007' -or $env:USERNAME -ne 'LabLocal') {throw 'Use the workstation copy as local LabLocal'}
    if ((Read-Host 'Confirm VMware shows AD08-COPY-SYD-PC007 on ATLAS-AD08-RECOVERY') -ne 'ATLAS-AD08-RECOVERY') {throw 'Copy not confirmed'}
    $server='syd-dc01.ad.atlas.test'
    $share="\\$server\Finance-Rebuild"
    $ipc="\\$server\IPC$"
    if (Get-SmbMapping | Where-Object RemotePath -like "\\$server\*") {throw 'Existing mapping to test server'}
    $password=Read-Host 'Private password for ATLAS\E017' -AsSecureString
    try {
        New-SmbMapping -RemotePath $ipc -Credential ([pscredential]::new('ATLAS\E017',$password)) -Persistent $false -ErrorAction Stop | Out-Null
        $path=Join-Path $env:TEMP "ATLAS-Shortcut-$(New-Guid).lnk"
        try {
            $shell=New-Object -ComObject WScript.Shell
            $shortcut=$shell.CreateShortcut($path)
            function SaveTarget($target) {
                $shortcut.TargetPath=$target
                $shortcut.Save()
                $actual=$shell.CreateShortcut($path).TargetPath
                if ($actual -ne $target) {throw 'Unexpected saved target'}
                $actual
            }
            function VerifyProof($target) {
                if ([IO.File]::ReadAllText("$target\rebuild-proof.txt").Trim() -ne 'ATLAS AD-08 Finance rebuild') {throw 'Proof mismatch'}
            }
            VerifyProof (SaveTarget $share)
            'BASELINE | Current shortcut and Finance proof OK'
            $target=SaveTarget "$share-Old"
            $failure=$null
            try { [IO.File]::ReadAllText("$target\rebuild-proof.txt") | Out-Null }
            catch { $failure=$_.Exception.GetBaseException().HResult -band 65535 }
            if ($failure -notin 3,53,67) {throw "Unexpected error $failure"}
            "FAULT | $target | path error $failure"
            VerifyProof $share
            'CONTROL | Same identity, correct UNC proof OK'
            VerifyProof (SaveTarget $share)
            'RETEST | Corrected shortcut target and proof OK'
        } finally {
            if (Test-Path -LiteralPath $path) {Remove-Item -LiteralPath $path}
            Remove-SmbMapping -RemotePath $ipc -Force -ErrorAction Stop
        }
        "PASS | Temporary shortcut and SMB mapping removed | $([DateTimeOffset]::UtcNow.ToString('o'))"
    } finally { $password.Dispose() }
}
