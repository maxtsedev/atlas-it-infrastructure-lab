# Operations and handover

Scope: isolated Packet Tracer lab. Owner: lab network administrator (lab owner); escalation roles describe intended operations, not a staffed production service.

| Check | Frequency | Baseline / action threshold | Response |
|---|---|---|---|
| OSPF and route table | Each session and weekly | FULL WAN adjacency; expected routes and branch default; any loss abnormal | Check WAN state, adjacency and routes; escalate persistent loss to network lead |
| STP / LACP | Each session and after change | Po1 SU with two P members; alternate link blocking normally; investigate member loss, root or path change | Capture state; check trunk/STP; use rollback |
| DHCP pools / leases | Weekly and after growth | Seven representative clients in tested scenario; investigate >80% pool use | Check leases, relay and scope; expand before exhaustion, especially branch guest |
| DNS / HTTP and egress | Each session | Staff internal IP/name, guest outside reachable; investigate two consecutive failed probes | Compare gateway, remote IP and FQDN, then routing/NAT/ACL |
| Segmentation | After each ACL, VLAN or trunk change | Guest internal and staff management denied; authorized control succeeds | Unexpected allow: stop change, restore, escalate to security lead |
| Backup | Before/after change; weekly inventory | Running/startup compared; VLAN database and topology copied separately | Keep dated private copies, hashes and restore test; investigate missing/mismatched exports |
| Recovery | After topology changes and periodic rehearsal | Restore isolated device and repeat allowed/denied tests | Use [recovery record](recovery.md); escalate failed rollback |

## Integration boundaries

See [ADR](../architecture/ADR-001.md#handover) for P01–07 assignments. Project 01 live AD/DNS/DHCP stays isolated; P02 outside endpoint is not an M365 test; P03 incident IDs can be manually mapped to GLPI, but no ticket was created here. P05 firewall/VPN policy and P06 monitoring are future work. P07 assembles tested components only. Keep reserved DMZ and branch growth networks unrouted until approved. Record owner, impact, backup, rollback trigger, verification and reviewer for each change.

[Demo](demo.md) · [Verification](../tests/verification.md)
