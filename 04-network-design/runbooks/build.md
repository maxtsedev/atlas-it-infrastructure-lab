# Build and acceptance procedure

Use a new Packet Tracer workspace. Capture Help → About, device models and an untouched save. Follow the [port list](../topologies/physical.md) and [IPAM](../architecture/ipam.md). Start with switches, routers, static hosts, then DHCP clients. Decline the initial router dialog. Review each candidate CLI block for rejected commands. Save the working configuration separately after testing.

1. Create VLANs, set access ports and restrict trunks to site VLANs. Form Po1 on D1 and A1 Fa0/23–24 in LACP active mode. Set Rapid PVST priorities per [ADR](../architecture/ADR-001.md). Confirm with `show vlan brief`, `show interfaces trunk`, `show etherchannel summary` and `show spanning-tree vlan 10`. Repeat for each allowed VLAN.
2. Set the router subinterfaces to the first usable addresses. Add area 0 on the WAN with passive LANs, static Sydney default, PAT and inbound ACLs. Check `show ip interface brief`, `show ip ospf neighbor`, `show ip route` and `show access-lists`. Melbourne should learn the default via 10.84.0.1 and Sydney should reach 10.84.32.0/25 via 10.84.0.2.
3. Configure SRV 10.84.17.66/27 via .65 and EXT 203.0.113.10/24 via .1. Enable DNS and HTTP on both, DHCP off. Add outside.atlas.test → 203.0.113.10 to both, portal.atlas.test → 10.84.17.66 only on SRV. ADMIN 10.84.17.101/27 via .97 and OPS 10.84.32.163/28 via .161 use SRV. D1, A1, A2 and B1 management IPs are 10.84.17.98–100 and 10.84.32.162 respectively.
4. Use DHCP for PC-S, PC-T, PC-M and laptops. Map AP-S / AP-M to ATLAS-SYD / ATLAS-MEL on VLAN 10. Map AP-G / AP-V to ATLAS-SYD-Guest / ATLAS-MEL-Guest on VLAN 20. Set separate local WPA2-PSK keys where supported. Avoid recording keys. Use one bridge per SSID. No RF coverage or roaming measurements.
5. Add 2001:db8:84:10::10/64 on PC-S and ::1/64 on SYD-R1 G0/0.10 in that prefix. Ping ::1 using the full address, then an unassigned ::99 in the same prefix. Inspect IPv6 neighbours. This check is local only.

## Test matrix

Record actual source addresses, time with offset, PT version, actor, observations and evidence per attempt. Warm up ARP and repeat failures. Never infer ACL enforcement from DNS failure alone.

ID | Source and probe | Prediction and evidence
---|---|---
V6 | PC-S to IPv6 gateway and unused address | Gateway responds, unused address has no reply
L2a | PC-S to SRV before, during and after D1 Fa0/23 shutdown | Po1 retains Fa0/24. Record ping loss and member flags. Restore with no shutdown
L2b | Shut both D1 members in a copy | A1 reaches D1 via A2. Record root and alternate ports, loss and restoration after both return
L3a | Each DHCP client renews | Compare ipconfig /all with pool, mask, DNS, gateway and show ip dhcp binding
L3b | PC-M to SRV by IP then portal.atlas.test | HTTP succeeds, bogus name fails. Compare tracert and OSPF table
L3c | PC-M to outside.atlas.test | HTTP works and show ip nat translations identifies the flow
L3d | PC-S and PC-M to B1 management IP, then ADMIN to B1 | Staff denied, ADMIN succeeds. Compare ACL 111 counters
W1 | Both staff laptops to portal and outside | Staff lease and both HTTP pages work
W2 | Both guest laptops to outside, then SRV by IP and management | Guest lease, external DNS/HTTP works, internal probes denied. Compare ACL 110 counters and staff control
W3 | Guest reports missing portal | Check SSID, lease, outside service, direct internal IP and staff control. Explain intentional isolation only if reproduced
F1–F3 | [Incidents](../incidents/plan.md) | Distinct causes, repairs and control retests
R1 | [Rebuild](recovery.md) | Routes, VLANs, permits and denials match baseline

Save a clean baseline before disruption. Record unsupported features with model, command and actual error.
