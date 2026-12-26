# Wireless segmentation | Packet Tracer 9.2.0.0470

25 December 2026, approximately 22:08–22:17 UTC+11. AI-assisted simulator configuration and testing. No physical radio measurements were made.

Four AccessPoint-PT devices were configured with WPA2-PSK and AES on Port 1. Staff and guest use distinct synthetic lab keys (not published). Each is wired to its assigned access VLAN. The Laptop-PT Ethernet modules were replaced with Linksys-WPC300N modules. All four wireless profiles associated with their intended access point, and the IPv4 leases matched the capacity plan.

| Laptop | SSID | VLAN | IPv4 / mask | Gateway | DNS |
|---|---|---|---|---|---|
| LAP-S | ATLAS-SYD | 10 | 10.84.16.12/24 | 10.84.16.1 | 10.84.17.66 |
| LAP-G | ATLAS-SYD-Guest | 20 | 10.84.17.10/26 | 10.84.17.1 | 203.0.113.10 |
| LAP-M | ATLAS-MEL | 10 | 10.84.32.11/25 | 10.84.32.1 | 10.84.17.66 |
| LAP-V | ATLAS-MEL-Guest | 20 | 10.84.32.139/27 | 10.84.32.129 | 203.0.113.10 |

The central router reported seven automatic bindings: 10.84.16.10, .11, .12; 10.84.17.10; 10.84.32.10, .11, .139. PC-T received 10.84.16.11/24 with gateway 10.84.16.1 and DNS 10.84.17.66. OPS was configured statically at 10.84.32.163/28 with gateway 10.84.32.161 and DNS 10.84.17.66; its application reachability was not separately exercised.

| Source | Portal FQDN | Outside FQDN | SRV ICMP | Management ICMP |
|---|---|---|---|---|
| LAP-S | Default page loaded | Default page loaded | Not run | Not run |
| LAP-G | Host Name Unresolved | Default page loaded | 0/4 | D1 0/4 |
| LAP-M | Default page loaded | Default page loaded | Not run | Not run |
| LAP-V | Not run | Default page loaded | 0/4 | B1 0/4 |

Guest pings returned Destination host unreachable from the local gateway on every attempt. SYD-R1 ACL 110 showed 4 DHCP permits, 31 RFC1918 10/8 denies and 7 outside-host permits. MEL-R1 ACL 110 showed 3 DHCP permits, 8 10/8 denies and 6 outside-host permits. These cumulative counters corroborate policy enforcement but are not isolated per-flow deltas. MEL ACL 111 also showed four matches on the branch management deny, corroborating the prior staff probe.

## Support case: guest cannot open the intranet

The symptom was reproduced on LAP-G by opening portal.atlas.test. Its correct guest lease and working outside FQDN showed that association, DHCP, external resolution and application connectivity were working. Direct ICMP to SRV and D1 was denied; the staff control opened the portal. The guest DNS service does not host the internal name and ACL 110 prevents access to internal IPv4 networks. This is expected segmentation, not a DNS outage. No access-policy change was made. If an employee reports the symptom, confirm their authorisation and intended staff SSID; never weaken the guest ACL to restore their access.

## Implementation observations

The first simulated laptop module insertion did not seat, and an attempt to open Config while powered off returned a device-power error. A revised drag to the slot edge followed by a click on the slot resulted in the Linksys-WPC300N appearing in the device tree. Subsequent three replacements succeeded using the revised procedure. Automatic IPv6 on the laptops reported failure; only the earlier static IPv6 reachability sample is in scope. Wireless RF performance, roaming, enterprise authentication and real-world WPA2 security assurance are not demonstrated.
