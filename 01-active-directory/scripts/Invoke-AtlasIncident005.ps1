& {
 $ErrorActionPreference='Stop'
 if ($env:COMPUTERNAME -ne 'SYD-PC007') {throw 'Use SYD-PC007'}
 $principal=[Security.Principal.WindowsPrincipal]::new([Security.Principal.WindowsIdentity]::GetCurrent())
 if (!$principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {throw 'Run Windows PowerShell as administrator'}
 $dc='10.77.10.10'
 $fs='syd-dc01.ad.atlas.test'
 $up=@(Get-NetAdapter | Where-Object Status -eq Up)
 if ($up.Count -ne 1) {throw 'Review active adapters'}
 $i=$up[0].ifIndex
 function Snapshot {
    $a=@(Get-NetIPAddress -InterfaceIndex $i -AddressFamily IPv4 -ErrorAction SilentlyContinue)
    $c=Get-CimInstance Win32_NetworkAdapterConfiguration -Filter "InterfaceIndex=$i"
    $dns=(Get-DnsClientServerAddress -InterfaceIndex $i -AddressFamily IPv4).ServerAddresses -join ','
    $ok=($a.Count -eq 1 -and $a[0].IPAddress -match '^10\.77\.10\.1[0-9]{2}$' -and $a[0].PrefixLength -eq 24 -and $a[0].PrefixOrigin -eq 'Dhcp' -and $a[0].AddressState -eq 'Preferred' -and $c.DHCPEnabled -and $c.DHCPServer -eq $dc -and $dns -eq $dc -and !$c.DefaultIPGateway -and $c.DHCPLeaseExpires -gt (Get-Date))
    [pscustomobject]@{Ready=$ok;IP=$a.IPAddress;Origin=$a.PrefixOrigin;DHCP=$c.DHCPEnabled;Server=$c.DHCPServer;DNS=$dns;Expiry=$c.DHCPLeaseExpires}
 }
 function Verify($phase) {
    $s=Snapshot
    "$phase | $([DateTimeOffset]::UtcNow.ToString('o')) | IP=$($s.IP) | DHCP=$($s.DHCP) | Source=$($s.Origin)"
    "Server=$($s.Server) DNS=$($s.DNS) Lease expiry (local)=$($s.Expiry)"
    if (!$s.Ready) {throw 'Review address, lease, DNS and gateway'}
    if ($dc -notin (Resolve-DnsName $fs -Type A -DnsOnly -NoHostsFile).IPAddress) {throw 'Check DNS'}
    if (!(Test-NetConnection $fs -Port 445 -InformationLevel Quiet -WarningAction SilentlyContinue)) {throw 'Check SMB'}
    'PASS | DHCP scope /24 | no gateway | DNS A record | named TCP 445'
 }
 "SYD-PC007 | INC-005 | NIC $i | Emergency: netsh interface ipv4 set address name=$i source=dhcp"
 Verify 'BASELINE'
 try {
    netsh.exe interface ipv4 set address "name=$i" source=static address=192.0.2.77 mask=255.255.255.0 gateway=none store=active
    if ($LASTEXITCODE) {throw 'Static setup failed'}
    Start-Sleep 4
    $s=Snapshot
    "FAULT | $([DateTimeOffset]::UtcNow.ToString('o')) | IP=$($s.IP) | DHCP=$($s.DHCP) | Source=$($s.Origin)"
    if ($s.IP -ne '192.0.2.77' -or $s.Origin -ne 'Manual' -or (Get-NetIPInterface -InterfaceIndex $i -AddressFamily IPv4).Dhcp -ne 'Disabled') {throw 'Check active NIC state'}
    if (Test-NetConnection $dc -Port 445 -InformationLevel Quiet -WarningAction SilentlyContinue) {throw 'Unexpected connectivity'}
    'FAULT confirmed | DHCP disabled | 10.77.10.10 TCP 445 unreachable'
 } finally {
    netsh.exe interface ipv4 set address "name=$i" source=dhcp
    if ($LASTEXITCODE) {throw 'Check emergency restore command'}
    'RESTORE | DHCP requested'
    for ($k=0;$k -lt 20;$k++) {Start-Sleep 2; if ((Snapshot).Ready) {break}}
    Clear-DnsClientCache
    Verify 'RETEST'
 }
 'PASS | INC-005 network checks'
}
