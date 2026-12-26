# Endpoint addressing | Packet Tracer 9.2.0.0470

25 December 2026, AI-assisted simulation. Observations after the routing checkpoint. Device labels PC0 and PC3 correspond to PC-S and PC-M respectively.

| Probe | Observed | Result |
|---|---|---|
| PC-S DHCP | Request successful; 10.84.16.10/24, GW 10.84.16.1, DNS 10.84.17.66 | Pass |
| PC-M DHCP | Request successful; 10.84.32.10/25, GW 10.84.32.1, DNS 10.84.17.66 | Pass |
| PC-S IPv6 static | 2001:db8:84:10::10/64, GW 2001:db8:84:10::1 | Configured |
| PC-S IPv6 gateway | 4 sent, 4 received, 0% loss | Pass |
| PC-S unused IPv6 address 2001:db8:84:10::99 | 4 sent, 0 received, 100% loss | Expected negative |

The branch lease is consistent with DHCP relay to the central router. The DHCP binding table and remaining leases have not yet been inspected. IPv6 reachability is local to the Sydney staff segment, not a routed IPv6 deployment.

SRV and EXT were configured with the planned static addresses, DNS A records and DHCP disabled. HTTP and HTTPS showed enabled on both server interfaces. Application requests and ACL policy have not yet been tested.

No production or live VM service was changed.

## Application and access policy checks

PC-M to SRV ICMP returned 3/4 on the first attempt and 4/4 on repeat. PC-S to SRV returned 4/4. PC-M's simulated browser displayed the default HTTP page for the direct IP 10.84.17.66 and portal.atlas.test. The nonexistent name missing.atlas.test produced Host Name Unresolved. The outside.atlas.test request initially showed the previous page state while loading, then displayed the default HTTP page. SYD-R1 confirmed the external transfer by showing TCP 10.84.32.10:1027 translated to 198.51.100.1:1027 with destination 203.0.113.10:80.

The central DHCP table on SYD-R1 showed automatic bindings for 10.84.16.10 and 10.84.32.10, corroborating the two staff leases.

| Source to B1 management 10.84.32.162 | Observed | Expected |
|---|---|---|
| PC-S (10.84.16.10) | 0/4; gateway returned Destination host unreachable; SYD ACL 111 destination deny counter 4 matches | Denied |
| PC-M (10.84.32.10) | 0/4; gateway returned Destination host unreachable | Denied |
| ADMIN (10.84.17.101/27 via 10.84.17.97) | 2/4 first, 4/4 repeat | Allowed |

The Melbourne ACL counter, traceroute, remaining configured endpoint addresses and wireless leases are outstanding. No causal claim is made for transient first-ping loss. Staff management denies are consistent with the policy, with a positive ADMIN control and a confirmed Sydney ACL counter. No real external Internet traffic was used.
