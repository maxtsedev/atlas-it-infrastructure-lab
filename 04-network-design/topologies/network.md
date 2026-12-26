# Network topology

The two reviewed images are generated locally from the revised two-page diagrams.net XML, using explicit node/edge geometry; they are not screenshots or official diagrams.net exports. The original and revised editable diagrams.net sources remain in the separate lab workspace. The images represent the fictional Packet Tracer topology, not a production network.

## Logical view

![Logical topology showing Sydney and Melbourne routers, VLANs, addresses, gateways and routing](logical-review.png)

Sydney is the central DHCP authority, PAT takes place at SYD-R1, and Melbourne relays across the routed WAN. Guest traffic is denied to internal networks but permitted to reach the outside test service. Staff management access is denied. The [IPAM](../architecture/ipam.md) lists capacity, reserves and gateway details.

## Physical view

![Physical topology showing 22 devices, two-member EtherChannel, alternate STP link, trunks, and wireless endpoints](physical-review.png)

There are 18 wired relationships (19 cables, two in Po1) and four Wi-Fi associations. See the [cabling schedule](physical.md) for individual port mappings. Link redundancy is limited to the HQ access triangle; the distribution switch, router handoffs and single WAN remain failure domains. The [switching observations](../evidence/switching.md) demonstrate post-failure forwarding in the simulator.

## Review scope

The local preview was visually examined at full size, and corrected for a clipped branch-switch label. The physical device inventory was compared with the opened Packet Tracer workspace; router gateway/subnet, DHCP, NAT and switch redundancy configuration were cross-checked against actual native configuration exports. XML edge references and page bounds were checked. Opening the file in the online diagrams.net editor could not be confirmed because the Device file picker did not return a chooser. Native application import remains an optional compatibility check; the local visual review is complete.

[Design decision](../architecture/ADR-001.md) · [Design evidence](../evidence/design.md)
