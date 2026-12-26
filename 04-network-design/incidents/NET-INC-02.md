# NET-INC-02 | Melbourne wired endpoint loses link

**NET-05 / Packet Tracer 9.2.0.0470 / one branch wired endpoint / guided, assistant-operated / 25 December 2026 UTC+11**

## Investigation

| Stage | Hypothesis / prediction | Observed result |
| --- | --- | --- |
| Baseline | Staff VLAN 10 and working access link | B1 Fa0/1 access VLAN 10, port On; PC-M (PC3) previously reached SRV 4/4 |
| Fault injection | Administrative shutdown interrupts this link only | B1 Fa0/1 shutdown; IOS LINK-5-CHANGED administratively down and LINEPROTO-5-UPDOWN down; both link indicators red |
| Local probe | Endpoint cannot reach its default gateway | PC-M ping 10.84.32.1: four timeouts, 0/4 |
| Scope control | Branch wireless peer still crosses WAN | Simple ICMP PDU LAP-M to Server0 successful while PC-M link was red |
| Routing control | WAN OSPF adjacency unchanged | MEL-R1 show ip ospf neighbor: 1.1.1.1 FULL/BDR at 10.84.0.1, Gi0/1 |
| Restore | Re-enable the original port, retain correct VLAN | B1 no shutdown; IOS link and line protocol up; green indicators |
| Lease check | Existing lease remains valid | PC-M ipconfig: 10.84.32.10/25, gateway 10.84.32.1 |
| Recovery | Restore local, routed, named and outside reachability | Gateway 4/4; SRV 10.84.17.66 4/4; portal.atlas.test resolves to SRV and 4/4; outside 203.0.113.10 4/4 |

## Resolution

Root cause: administratively disabled access interface rather than an OSPF, DHCP or DNS outage. The failed first-hop probe, port status and unaffected branch client distinguish a local link interruption from a WAN-wide outage. Re-enable the port; do not change routing or access policy. If recovery fails, preserve the working checkpoint and investigate physical connection and interface state before adjusting IP services.

## Validation and operations

Original gateway probe repeated successfully, cross-site IP and name tests succeeded and outside ICMP returned. The peer PDU was observed during the fault. No fresh HTTP or DHCP renew was necessary to establish network-layer restoration; neither is claimed as a post-fault test. No measured real downtime or end-user confirmation. Preventive action: review access-port changes with a port inventory and verify interface recovery before closing incidents. Preserve the clean simulator checkpoints.

See [verification log](../tests/verification.md) and [incident queue](plan.md).
