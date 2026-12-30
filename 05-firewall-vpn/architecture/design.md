# Sydney firewall design | ADR 05-01

26 December 2026 | AI-assisted design | IPv4 lab only

An employee needs the internal application. Network administrators need a separate console path. Visitors need only an external demo page. Use six private VMware LAN segments. Each segment ends at a dedicated firewall interface. A trunk would save adapters but would introduce switch tagging as a second variable during diagnosis.

~~~mermaid
flowchart TD
    X["Outside test host and VPN client"] --- W["WAN · simulated external"]
    W --- F["OPNsense · stateful policy"]
    X -. "OpenVPN tunnel via WAN" .-> F
    F --- M["Management · admin"]
    F --- S["Staff · employee"]
    F --- A["Server · application"]
    F --- G["Guest · visitor"]
    F --- D["DMZ · isolated workload"]
~~~

## Interface map

Follow [Sydney IPAM](../../04-network-design/architecture/ipam.md). Use static test hosts with the firewall as gateway internally. Match adapter MACs at the console before assignment. Labels below are logical. No VLAN tags traverse these segments.

NIC | Segment | Project 04 | Firewall address | Single test host
---|---|---|---|---
0 | External | Collapsed ISP | 198.51.100.1/30 | Outside 198.51.100.2
1 | Management (LAN) | 40 | 10.84.17.97/27 | Admin 10.84.17.98
2 | Staff | 10 | 10.84.16.1/24 | Employee 10.84.16.10
3 | Server | 30 | 10.84.17.65/27 | App 10.84.17.66
4 | Guest | 20 | 10.84.17.1/26 | Visitor 10.84.17.10
5 | DMZ | Reserved range | 10.84.18.1/24 | Edge 10.84.18.10
Tunnel | Remote | New local pool | 10.84.19.1/28 | Worker and Control (separate sessions)

No external gateway, bridge, host adapter or VMware NAT on the six test LAN segments. See [ADR 05-02](administration.md) for the approved separate out-of-band administration plane. Outside has no route inside before VPN. OPNsense replaces the simulated Sydney gateway for this exercise only. No Melbourne, OSPF, AD or physical connectivity. Stage clients if memory is constrained. The optional administration NIC is excluded from the test data plane and may not forward traffic. Same-segment traffic is outside this control.

## Policy and test matrix

Match the named host on ingress. GUI means 10.84.17.97. IDs identify test cases. Denied flows can match the shared default block. Correlate the actual interface, action and flow tuple. Log the first packet with action, interface, addresses, ports and timestamp. Each block references a working positive control.

ID | Source | Destination | Service | Business reason | Owner | Decision | Expected log
---|---|---|---|---|---|---|---
S1 | Employee | App | TCP 8080 | Read portal | Apps | Allow | pass S1
S2 | Employee | GUI | TCP 443 | Separate administration | Network | Deny | block S2 (M1)
A1 | App | Outside | TCP 8080 | Fetch mock updates | Systems | Allow | pass A1
A2 | App | GUI | TCP 443 | Contain workload | Network | Deny | block A2 (M1)
M1 | Admin | GUI | TCP 443 | Manage policy | Network | Allow | pass M1
M2 | Admin | App | TCP 8080 | Separate business data | Apps | Deny | block M2 (S1)
G1 | Visitor | Outside | TCP 8080 | Visitor demo | Network | Allow | pass G1
G2 | Visitor | App | TCP 8080 | Protect records | Apps | Deny | block G2 (S1)
D1 | Edge | Outside | TCP 8080 | Fetch mock content | Web | Allow | pass D1
D2 | Edge | App | TCP 8080 | Contain DMZ | Apps | Deny | block D2 (S1)
W1 | Outside | WAN address | UDP 1194 | VPN transport | Network | Allow | pass W1
W2 | Outside | WAN address | TCP 443 | Keep admin private | Network | Deny | block W2 (M1 plus WAN log)
V1 | Worker | App | TCP 8080 | Remote portal | Apps | Allow | pass V1
V2 | Worker | GUI | TCP 443 | No remote admin | Network | Deny | block V2 (M1)
Z0 | Any | Any | Any unmatched | Least privilege | Network | Deny | block on ingress

The logged default block appears early in the PF ruleset. It is not quick. A later matching quick pass can allow a specific flow and stop further evaluation. Inspect automatic and floating rules for earlier matches. Preserve console access while replacing broad LAN defaults and testing M1 before removing any overlapping anti-lockout exception. IPv6 forwarding is outside the tested matrix. A default IPv6 block was observed, but no end-to-end IPv6 claim is made. Apply source NAT only for A1, G1 and D1 to the WAN address. Verify the outside listener sees 198.51.100.1 and correlate the original tuple in states. Replies follow state. No reverse allow or inbound port forwarding.

Reserve a future monitoring host at 10.84.17.99 for Project 06. Review syslog and polling separately before enabling either. Project 07 can correlate test IDs with a service ticket and recovery timeline. No integration rules are active.

## Implemented VPN boundary (29 December 2026)

OpenVPN instance 1 is bound to 198.51.100.1:1194/UDP on the simulated WAN. VPNREMOTE (opt6, ovpns1) is an assigned logical tunnel interface, not another virtual NIC. It uses 10.84.19.1/28 and leases addresses in the tunnel pool. Only two /32 routes are pushed (10.84.17.66 and 10.84.17.97); the latter exists specifically to test denial of management access through the tunnel. The exact W1 and V1 rules are active; V2 and W2 are matched by the logged default deny. The isolated documentation-address WAN bogon setting was changed so the test source can reach W1; private-network blocking stays enabled. No public or real upstream network exists. Authentication uses a dedicated lab CA, per-identity client certificate, Local Database and strict username/CN matching, with TLS-Crypt. The Worker account is disabled after the fresh-session revocation test; the separate Control account remains enabled. No broad remote-access rule or default-route push was configured.
