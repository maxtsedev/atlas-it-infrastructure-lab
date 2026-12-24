& {
    $ErrorActionPreference='Stop'
    $principal=[Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent())
    if ($env:COMPUTERNAME -ne 'SYD-PC007' -or $env:USERDOMAIN -ne 'SYD-PC007' -or $env:USERNAME -ne 'LabLocal' -or !$principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {throw 'Use elevated PowerShell on the copy as local LabLocal'}
    if ((Read-Host 'Confirm VMware shows AD08-COPY-SYD-PC007 on ATLAS-AD08-RECOVERY') -ne 'ATLAS-AD08-RECOVERY') {throw 'Copy not confirmed'}
    $dc='10.77.10.10'
    $server='syd-dc01.ad.atlas.test'
    $lease=@(Get-NetIPAddress -AddressFamily IPv4 | Where-Object {$_.PrefixOrigin -eq 'Dhcp' -and $_.IPAddress -match '^10\.77\.10\.1[0-9]{2}$'})
    if ($lease.Count -ne 1) {throw 'Check expected DHCP lease'}
    $adapter=Get-NetAdapter -InterfaceIndex $lease[0].InterfaceIndex
    if ($adapter.Status -ne 'Up') {throw 'Check adapter baseline'}
    $ruleName="ATLAS-AD07-$([guid]::NewGuid())"
    function TestTcp([int]$port) {
        $socket=New-Object Net.Sockets.TcpClient
        try {
            $task=$socket.ConnectAsync($dc,$port)
            try {return ($task.Wait(2000) -and $socket.Connected)}
            catch {return $false}
        } finally {$socket.Dispose()}
    }
    function ConfirmHealthy($stage) {
        for($attempt=0;$attempt -lt 12;$attempt++) {
            if ((Get-NetAdapter -Name $adapter.Name).Status -eq 'Up' -and (TestTcp 445) -and (TestTcp 53)) {
                Clear-DnsClientCache
                if ($dc -in @( (Resolve-DnsName $server -Type A -DnsOnly -NoHostsFile -ErrorAction Stop).IPAddress )) {
                    "$stage | NIC Up | DNS lookup OK | TCP 53 and 445 OK"
                    return
                }
            }
            Start-Sleep -Seconds 2
        }
        throw "$stage baseline/recovery not reached"
    }
    "AD-07 GUIDED | $([DateTimeOffset]::UtcNow.ToString('o')) | NIC $($adapter.Name)"
    ConfirmHealthy 'BASELINE'
    try {
        $adapter | Disable-NetAdapter -Confirm:$false
        $status=(Get-NetAdapter -Name $adapter.Name).Status
        if ($status -ne 'Disabled' -or (TestTcp 53) -or (TestTcp 445)) {throw 'Adapter fault did not match'}
        'FAULT 2 | NIC Disabled | TCP 53 and 445 fail'
    } finally {
        Get-NetAdapter -Name $adapter.Name | Enable-NetAdapter -Confirm:$false
    }
    ConfirmHealthy 'RETEST 2'
    try {
        New-NetFirewallRule -Name $ruleName -DisplayName 'ATLAS AD-07 temporary SMB drill' -Direction Outbound -Action Block -Protocol TCP -RemoteAddress $dc -RemotePort 445 -Profile Any | Out-Null
        Clear-DnsClientCache
        if ($dc -notin (Resolve-DnsName $server -Type A -DnsOnly -NoHostsFile).IPAddress -or !(TestTcp 53) -or (TestTcp 445)) {throw 'SMB-only fault did not match'}
        'FAULT 3 | DNS lookup and TCP 53 OK | TCP 445 fails'
    } finally {
        Get-NetFirewallRule -Name $ruleName -ErrorAction SilentlyContinue | Remove-NetFirewallRule
    }
    ConfirmHealthy 'RETEST 3'
    "PASS | Both injected settings reverted | $([DateTimeOffset]::UtcNow.ToString('o'))"
}
