# Sydney uplink failure | Packet Tracer 9.2.0.0470

25 December 2026, Sydney UTC+11. AI-assisted simulator work. The lab owner installed the application. The assistant performed the following configuration and tests. Times below are wall-clock observation windows. IOS log times use a separate simulated clock.

## Assembly

PT6–7. Saved a clean workspace and placed 22 devices. CAB1. Keyboard selection initially chose the next higher port on three links. Workspace List showed the mismatch. CAB2. Removed those links and verified all 18 initial cables against the [port plan](../topologies/physical.md). The last link was intentionally deferred.

SW1. A repeated setup block in global configuration mode produced incomplete and invalid command messages on D1. Confirmed the prompt and continued from global configuration mode. SW2. All four switches returned [OK] for write memory. Configured each STP priority per VLAN. Joined the two LACP members, then connected A1 and A2 on Fa0/22. Both sides of Po1 showed SU and two P flags. A2 reported 802.1Q on Fa0/21 and Fa0/22 with VLANs 10,20,30,40 allowed and active. Only Fa0/21 forwarded those VLANs. VLAN 10 and 40 showed Fa0/22 as alternate blocking.

## Management path results

Source A1 VLAN 40 10.84.17.99 to D1 10.84.17.98. Each sample used five 100-byte ICMP echoes. Predicted path: Po1 with one or two working members, then A1–A2–D1 if the entire bundle fails.

Stage | D1 EtherChannel | Observed path | Replies
---|---|---|---
First probe | SU, both bundled | Direct | 3/5
Repeat | SU, both bundled | Direct | 5/5
Fa0/23 shut | SU, 23 down, 24 bundled | A1 Po1 root forwarding, cost 19 | 5/5
Fa0/23 restored | SU, both bundled | A1 Po1 root forwarding, cost 12 | 5/5
Both shut | SD, both down | A1 Fa0/22 root forwarding, A2 Fa0/22 designated forwarding and Fa0/21 root forwarding | 5/5
Both restored | SU, both bundled | A1 Po1 root forwarding, cost 12. A2 Fa0/22 alternate blocking | 5/5

The first two missed replies remain unexplained. No continuous probe ran during the transitions. These samples establish post-change management reachability only. They cannot show hitless recovery or a convergence time. The user-to-server test, branch path and wireless controls are separate. Failure of D1 or the sole router handoff still removes the routed path.

Reproduce in a copy with [L2a and L2b](../runbooks/build.md), substituting the management probe for this narrower test. Compare show etherchannel summary, show interfaces trunk and show spanning-tree vlan 40. Restore both members before saving.

## Endpoint path validation after device recovery

26 December 2026, approximately 12:49–12:52 UTC+11. AI assistant, Packet Tracer 9.2.0.0470. Separate copy: 13-demo-ready.pkt, derived from 12-device-recovery.pkt.

| Stage | Observed switch state | Endpoint result |
|---|---|---|
| Baseline | D1 Po1(SU), LACP Fa0/23(P) Fa0/24(P) | PC0-to-SRV PDU successful |
| One member disabled | Po1(SU), Fa0/23(D), Fa0/24(P) | PC0 to SRV 4/4 |
| Both members disabled | Po1 down; A1 VLAN 10 RSTP root port Fa0/22 Root FWD, cost 38, root priority 4106 | PC0 to SRV 4/4 after advancing simulated time |
| Both restored | Po1(SU), both members (P), write memory [OK] | PC0 to SRV IP and portal.atlas.test 4/4 each; FQDN resolved to 10.84.17.66 |
| Regression | Restored topology | PC3 to SRV 4/4; LAP-V to internal SRV 0/4 (expected deny); LAP-V to outside 203.0.113.10 4/4 |

The samples demonstrate restored endpoint reachability in both failure states; no continuous or timed convergence measurement was performed. No hardware throughput, lossless transition or production availability claim. Raw observations retained privately as text; no screenshot was exported.
