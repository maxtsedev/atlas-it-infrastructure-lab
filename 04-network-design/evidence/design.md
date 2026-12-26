# Design checks | 25 December 2026

Assistant-run offline checks using Node.js 24.24.0 and PowerShell XML parsing. Inputs were the synthetic roster, [address plan](../architecture/ipam.md), [port map](../topologies/physical.md) and candidate configuration text. No IOS runtime was involved.

| Attempt | Expected | Observed |
|---|---|---|
| D01 | Aligned, non-overlapping ranges with sufficient capacity | Seven LANs, three routed segments and the isolated AD network passed. Overlapping /25 and misaligned /26 controls raised assertions. |
| D02 | Two XML pages with valid edge references | Physical 18 nodes / 18 edges including a bundled link. Logical 11 nodes / 10 edges. Wireless laptops are implicit. Visual rendering pending. |
| C01 | Only bundle links use channel group 1 | Failed. The proposed D1 to A2 link reused D1 Fa0/23, already a Po1 member. |
| C02 | Separate ports after correction | Moved both ends to Fa0/21. Trunk and membership assertions passed. Reparsed both XML pages. |
| C03 | Physical path exists until all A1 uplinks fail | Graph search returned A1–D1 normally and after one member removal, A1–A2–D1 after both, and no path after removing the cross-link too. |
| C04 | Configuration references agree | Four pools, two helper references, tagged router interfaces, OSPF passive defaults and PAT markers matched. Six ordinary IP ACL cases per site matched the matrix. UDP exceptions and live forwarding were outside this check. |

To reproduce the path calculation, treat each physical link as an undirected edge. Start at A1, visit each reachable neighbour once and stop at D1. Remove the listed edges and repeat. This measures connectivity in a graph. It does not measure STP election, timers, lost packets or recovery. The design correction earns no incident credit.

## Installer check

PT1, 2026-12-25 18:13:02 +11:00. The Windows x64 installer from the Cisco Networking Academy Resource Hub reported product version 9.2.0.470 and size 309,784,040 bytes. Windows PowerShell Get-AuthenticodeSignature returned Valid for Cisco Systems, Inc. This verifies the installer signature only. Simulator startup remains unverified.

## Desktop startup

PT4–PT5, 2026-12-25 18:19:46–18:20:18 +11:00. After manual installation, the desktop executable reported version 9.2.0.0470. The main and login windows appeared. The login dialog was waiting for browser authentication. No topology or packet forwarding was verified at this stage.

## Revised diagram visual review (26 December 2026)

Mode: Design, cross-checked against the opened Packet Tracer 9.2.0.0470 topology and actual device exports. AI assistant.

| Check | Observation |
|---|---|
| Physical inventory | 22 labelled devices, including all four wireless laptops; 18 wired relationships (19 cables counting both Po1 members), four wireless associations. |
| Cabling | Site links, switch triangle, Po1 members, router handoffs and endpoints matched the port schedule and visible simulator layout. |
| Logical inventory | Seven LAN subnets and gateways matched IPAM and the seven tagged router subinterfaces; three routed segments matched exported addresses. Four central DHCP pools, two branch relay interfaces, PAT located at Sydney, separate WAN and site-local L2 domains. |
| Resilience and segmentation | Redundancy limited to HQ access links, with single distribution, router handoffs and WAN stated. Staff, guest and management roles separated. |
| Rendering | Both XML pages rendered locally to 1800 x 1010 PNG previews using a separate source-derived renderer. Initial B1 label did not fit; shortened it, rerendered and inspected both images in full. No visible clipped labels or unintended overlap in the final previews. |
| Privacy | Synthetic addresses and labels only; no passwords, tenant identifiers, local user paths or raw screenshots. |
| Native editor | diagrams.net loaded, but local Device file chooser timed out. Native import/render was not confirmed; local XML structure and visual previews were reviewed instead. |

The original diagrams.net source remains intact. Revised source, rendering script and reviewed images are retained locally; the [public topology views](../topologies/network.md) use the reviewed static images. This is design evidence, not additional live forwarding proof.
