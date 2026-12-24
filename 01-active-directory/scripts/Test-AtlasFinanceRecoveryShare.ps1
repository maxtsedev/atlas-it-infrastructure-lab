& {
    $ErrorActionPreference='Stop'
    if ($env:COMPUTERNAME -ne 'SYD-PC007' -or $env:USERDOMAIN -ne 'SYD-PC007' -or $env:USERNAME -ne 'LabLocal') {throw 'Use the isolated workstation copy as local LabLocal'}
    if ((Read-Host 'Confirm VMware title is AD08-COPY-SYD-PC007 and LAN Segment is ATLAS-AD08-RECOVERY') -ne 'ATLAS-AD08-RECOVERY') {throw 'Copy not confirmed'}
    $hostName='syd-dc01.ad.atlas.test'
    $lease=@(Get-CimInstance Win32_NetworkAdapterConfiguration | Where-Object {$_.IPEnabled -and $_.DHCPEnabled -and $_.DHCPServer -eq '10.77.10.10'})
    if ($lease.Count -ne 1 -or !($lease[0].IPAddress -match '^10\.77\.10\.1[0-9]{2}$') -or $lease[0].DNSServerSearchOrder -notcontains '10.77.10.10') {throw 'Check the DHCP lease and DNS'}
    if ('10.77.10.10' -notin (Resolve-DnsName $hostName -Type A -DnsOnly -NoHostsFile).IPAddress) {throw 'Check internal DNS'}
    $ipc="\\$hostName\IPC$"
    $share="\\$hostName\Finance-Rebuild"
    "AD08-COPY-SYD-PC007 | $([DateTimeOffset]::UtcNow.ToString('o')) | DHCP $($lease[0].IPAddress -join ',') from 10.77.10.10 | DNS OK"
    foreach($id in 'E017','E018') {
        if (Get-SmbMapping | Where-Object RemotePath -like "\\$hostName\*") {throw 'Existing mapping to test server'}
        $password=Read-Host "Private password for ATLAS\$id" -AsSecureString
        try {
            New-SmbMapping -RemotePath $ipc -Credential ([pscredential]::new("ATLAS\$id",$password)) -Persistent $false -ErrorAction Stop | Out-Null
            try {
                $proof="$share\rebuild-proof.txt"
                if ($id -eq 'E017') {
                    if ([IO.File]::ReadAllText($proof).Trim() -ne 'ATLAS AD-08 Finance rebuild') {throw 'Unexpected proof'}
                    $temp="$share\$(New-Guid).txt"
                    [IO.File]::WriteAllText($temp,'created')
                    try {
                        [IO.File]::AppendAllText($temp,'+edited')
                        if ([IO.File]::ReadAllText($temp) -ne 'created+edited') {throw 'Reopen failed'}
                    } finally { [IO.File]::Delete($temp) }
                    'E017 | Finance-Rebuild | READ CREATE EDIT REOPEN DELETE'
                } else {
                    try { [IO.File]::ReadAllText($proof) | Out-Null; throw 'Unexpected Sales access' }
                    catch { if (($_.Exception.GetBaseException().HResult -band 65535) -ne 5) {throw} }
                    'E018 | Finance-Rebuild | ACCESS DENIED (5)'
                }
            } finally { Remove-SmbMapping -RemotePath $ipc -Force -ErrorAction Stop }
        } finally { $password.Dispose() }
    }
    'PASS | AD-08 clean share rebuild'
}

