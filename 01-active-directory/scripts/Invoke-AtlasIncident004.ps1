& {
 $ErrorActionPreference='Stop'
 'INC-004 v3'
 if ($env:COMPUTERNAME -ne 'SYD-PC007') {throw "Wrong machine $env:COMPUTERNAME"}
 $principal=[Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent())
 if (!$principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {throw 'Admin token required'}
 $dc='10.77.10.10'
 $zone='ad.atlas.test'
 $fs="syd-dc01.$zone"
 $nic=@(Get-NetIPAddress -AddressFamily IPv4 | Where-Object {$_.IPAddress -like '10.77.10.*' -and $_.PrefixOrigin -eq 'Dhcp'})
 if ($nic.Count -ne 1) {throw 'Check DHCP adapter'}
 $i=$nic[0].InterfaceIndex
 $guid=(Get-NetAdapter -InterfaceIndex $i).InterfaceGuid
 $key="HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\{$(([guid]$guid).ToString())}"
 $cfg=Get-ItemProperty $key
 $dns=Get-DnsClientServerAddress -InterfaceIndex $i -AddressFamily IPv4
 function CurrentDNS { (Get-DnsClientServerAddress -InterfaceIndex $i -AddressFamily IPv4).ServerAddresses -join ',' }
 if ($cfg.NameServer -or (CurrentDNS) -ne $dc -or $cfg.DhcpNameServer.Trim() -ne $dc) {throw 'Expected DHCP DNS only, no override'}
 function Lookup($name,$server) {
    $argsDNS=@{Name=$name;Type='A';DnsOnly=$true;NoHostsFile=$true;ErrorAction='Stop'}
    if ($server) {$argsDNS.Server=$server}
    (Resolve-DnsName @argsDNS | Where-Object Type -eq A).IPAddress
 }
 function Healthy($phase) {
    foreach ($n in $zone,$fs) {if ($dc -notin @(Lookup $n)) {throw "Unexpected answer $n"}}
    if (!(Test-NetConnection $fs -Port 445 -InformationLevel Quiet -WarningAction SilentlyContinue)) {throw 'Named SMB unavailable'}
    "$(Get-Date -Format o) $phase DNS=$(CurrentDNS) | $zone + $fs -> $dc | named TCP445 OK"
 }
 'SYD-PC007 | INC-004 | DHCP DNS 10.77.10.10'
 "Emergency restore: Set-DnsClientServerAddress -InterfaceIndex $i -ResetServerAddresses"
 Healthy 'BASELINE'
 try {
    $dns | Set-DnsClientServerAddress -ServerAddresses '127.0.0.1'
    Clear-DnsClientCache
    if ((CurrentDNS) -ne '127.0.0.1') {throw 'Override failed'}
    "$(Get-Date -Format o) FAULT DNS=$(CurrentDNS)"
    foreach ($n in $zone,$fs) {
        $err=$null
        try {$r=@(Lookup $n)} catch {$err=$_.Exception.Message}
        if (!$err) {throw "Expected DNS failure for $n"}
        "$n | $err"
    }
    if (!(Test-NetConnection $dc -Port 445 -InformationLevel Quiet -WarningAction SilentlyContinue)) {throw 'IP control failed'}
    foreach ($n in $zone,$fs) {if ($dc -notin @(Lookup $n $dc)) {throw "Direct query failed $n"}}
    'CONTROL | IP TCP445 OK | direct DNS 10.77.10.10 resolves both names'
 } finally {
    Get-DnsClientServerAddress -InterfaceIndex $i -AddressFamily IPv4 | Set-DnsClientServerAddress -ResetServerAddresses
    Clear-DnsClientCache
    "RESTORE | DNS=$(CurrentDNS)"
 }
 if ((CurrentDNS) -ne $dc -or (Get-ItemProperty $key).NameServer) {throw 'Verify DHCP DNS'}
 Healthy 'RETEST'
 'PASS | DNS and TCP 445 only'
}

