# Enterprise Network Design & Implementation

**Simulator demonstration baseline available · Independent L3 assessment pending**

[Portfolio](../README.md) · [Requirements](REQUIREMENTS.md) · [Verification](tests/verification.md) · [Assessment rules](../ASSESSMENT.md)

Can the Sydney and Melbourne offices keep working after a link fails, and where is there still a single point of failure?

## Design and implementation

The [architecture decision](architecture/ADR-001.md) connects two campuses over a single routed WAN. The [IPAM and port budget](architecture/ipam.md) scales 50 staff to 150. The [physical and logical views](topologies/network.md) and [cabling schedule](topologies/physical.md) describe representative devices, not a full-scale production deployment. Both updated diagrams have been rendered locally and visually reviewed against the simulator and actual exports; native diagrams.net import remains unconfirmed.

| Area | Observed evidence |
|---|---|
| Switching | [LACP, Rapid PVST and endpoint failover](evidence/switching.md): PC0-to-server 4/4 after one member and both members were disabled; restored both members. Convergence was not timed. |
| Routing and services | [OSPF, routes and PAT](evidence/routing.md); [DHCP, DNS, HTTP, IPv6 and ACLs](evidence/endpoints.md); [seven DHCP bindings and four wireless endpoints](evidence/wireless.md). |
| Troubleshooting | [VLAN assignment](incidents/NET-INC-01.md), [interface interruption](incidents/NET-INC-02.md), [routing](incidents/NET-INC-03.md): three assisted fixes with regression. New unseen independent fault required. |
| Change and recovery | [B1 rollback, replacement and reopen](runbooks/recovery.md): actual exported configurations matched by hash; VLAN database restored separately, permitted and denied flows verified. All seven IOS device running/startup pairs match by SHA-256, and the four VLAN databases were separately inventoried. |

## Demonstrate

Follow the [6–8 minute demonstration](runbooks/demo.md), [build and test matrix](runbooks/build.md) and [maintenance plan](runbooks/maintenance.md). The saved local 13-demo-ready.pkt is a restored checkpoint. Raw backups, simulator files and private notes are intentionally excluded from public source control. The lab owner still needs to rehearse and record the demo.

## Scope and limits

AI-assisted Packet Tracer 9.2.0.0470 implementation and observed simulator tests; no live VMware, Microsoft 365, GLPI or physical RF integration is claimed. The sole distribution switch, router handoff and WAN remain failure domains. Fleet exports and local diagram review are complete. Native diagrams.net import remains unconfirmed. Independent diagnosis, recorded demonstration and reviewer sign-off remain open. The project does not yet meet the shared independent L3 assessment.
