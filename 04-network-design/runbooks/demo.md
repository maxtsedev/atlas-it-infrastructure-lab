# Live simulator demonstration

**Duration:** 6–8 minutes. **Scope:** Cisco Packet Tracer 9.2.0.0470, fictional Sydney HQ and Melbourne branch. The assistant executed the tests; the lab owner must rehearse and independently record the demonstration. This is not a production network or evidence of unassisted diagnosis.

## Preparation

1. Open local Lab/04-network-design/topologies/13-demo-ready.pkt. Save As a disposable demonstration copy, not over the checkpoint. Allow initialization; repeat early missed probes and record them.
2. Open the [logical and physical views](../topologies/network.md) and the local diagrams.net source, [IPAM](../architecture/ipam.md), [verification](../tests/verification.md), [recovery record](recovery.md) and [incident](../incidents/NET-INC-03.md).
3. Confirm D1 has Po1 SU with both P flags. Check PC0 (Sydney Staff) and PC3 (Melbourne Staff) reach 10.84.17.66; LAP-V (Melbourne Guest) reaches 203.0.113.10 but not 10.84.17.66. If baseline fails, diagnose before proceeding.

| Time | Demonstrate | Explain / expected result |
|---|---|---|
| 0:00–1:00 | Architecture and VLSM | 50 to 150 staff, 105/45 split, /24 HQ versus /25 branch. 245 and 117 staff DHCP leases; branch guest pool is tight (20/21). Representative endpoints, not 150 devices. |
| 1:00–2:00 | D1 show etherchannel summary; A1 show spanning-tree vlan 10; MEL-R1 show ip ospf neighbor and show ip route | LACP bundles links; RSTP prevents loops; OSPF routes separate campus subnets. |
| 2:00–3:30 | D1: conf t, int fa0/23, shutdown, end; show etherchannel summary; PC0 ping 10.84.17.66 | Predict Po1 stays up with one member. Previously observed 4/4 after change. |
| 3:30–4:30 | D1 shut Fa0/24 too; allow simulator time; A1 STP state and PC0 repeat ping | Predict alternate route via A2; A1 Fa0/22 Root FWD. Previously observed 4/4. No hitless or timed convergence claim. |
| 4:30–5:15 | Restore both ports; verify D1 summary; PC0 ping portal.atlas.test | Both P flags; DNS and ICMP test; retain restored state. |
| 5:15–6:00 | PC3 ping 10.84.17.66; LAP-V ping 203.0.113.10 then 10.84.17.66 | Branch staff allowed, guest outside allowed, internal denied. A deny is meaningful with an allowed control. |
| 6:00–7:00 | Recovery and incident evidence | Explain B1 VLAN database recreated separately, actual running/startup and restored running hash match. Explain more-specific static route incident; disclose AI assistance. |
| 7:00–8:00 | Limits and growth | D1, router handoff and sole WAN are failure domains. Budget seven HQ and three branch access switches; add distribution/WAN redundancy, capacity monitoring and DHCP/DNS resilience before production. |

## Restore the disposable demo copy

On D1:

~~~text
enable
configure terminal
interface fa0/23
no shutdown
interface fa0/24
no shutdown
end
show etherchannel summary
write memory
~~~

Confirm both members (P), repeat PC0 IP and FQDN, branch staff, guest outside and guest internal deny. If restoration fails, retain fault evidence and open the checkpoint. Do not change the live VMware lab. Keep recording/raw evidence outside Portfolio. No publication without approval.

## Assessment boundary

Endpoint tests and B1 recovery have observed simulator evidence. The lab owner still needs a fresh unseen incident and independently recorded demo; source-derived visual inspection and fleet exports are complete; native diagrams.net import remains unconfirmed and reviewer sign-off remains pending. No L3 award, live integration, real latency or production SLA is claimed.
