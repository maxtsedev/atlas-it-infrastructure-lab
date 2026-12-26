# NET verification log

[Acceptance criteria](../REQUIREMENTS.md) · [How to record evidence](../../ASSESSMENT.md)

Keep one row per attempt. Append a retest after failure. Only mark a row passed when its evidence covers the whole criterion within the stated scope.

| Requirement | Expected outcome | Mode | Observed result | Date and evidence | Status |
| --- | --- | --- | --- | --- | --- |
| NET-01 | Plan capacity | Design / Simulator | Capacity, IPAM, IPv6 probes and source-derived diagram visual review passed; native editor import not confirmed | [Design](../evidence/design.md), [Topology](../topologies/network.md) | Pass (stated scope) |
| NET-02 | Build resilient switching | Simulator | Management and endpoint tests pass with single member and complete bundle failure; recovery verified | [Switching](../evidence/switching.md) | Pass |
| NET-03 | Connect sites | Simulator | OSPF, DHCP, DNS, HTTP, TCP PAT, access controls and trace verified | [Routing](../evidence/routing.md), [Endpoints](../evidence/endpoints.md), [Wireless](../evidence/wireless.md) | Pass |
| NET-04 | Serve wireless clients | Simulator | Four leases, staff and guest service controls, ACLs and support case verified | [Wireless](../evidence/wireless.md) | Pass |
| NET-05 | Isolate faults | Simulator | Three distinct faults repaired with regression by AI assistant; independent diagnosis outstanding | [Incidents](../incidents/plan.md), [NET-INC-03](../incidents/NET-INC-03.md) | In progress |
| NET-06 | Manage a change | Simulator / local file | Seven actual running/startup pairs matched; VLAN database inventory, B1 rollback, replacement and reopen validated | [Recovery](../runbooks/recovery.md) | Pass |

## Attempt history

All times on 2026-12-25, Sydney UTC+11. Actor: AI assistant. Design environment: Node.js 24.24.0 and Windows PowerShell. [Expected and observed results](../evidence/design.md) · [Next tests](../runbooks/build.md). A passed design check does not change the status of an unrun simulator requirement.

ID | Test and time | Mode | Expected → observed | Status | Next
---|---|---|---|---|---
NET-01 | ENV 17:50:20 | Design | Identify tools → VMware 26.0.1, Node available | Pass | Check simulator
NET-01 | PT0 17:50:20 | Simulator | Verify startup → installation not located, version unknown | Blocked | Launch and record version
NET-01 | D01 17:53:25 | Design | Capacity and boundaries → valid, two invalid controls rejected | Pass | V6
NET-01 | D02 17:53:25 | Design | Two connected diagram pages → both parse with valid references | Pass | Inspect rendering
NET-02 | C01 17:53:25 | Design | Distinct uplinks → Fa0/23 reused | Fail | Reassign
NET-02 | C02 17:53:37 | Design | Corrected port assignment → Fa0/21 matched | Pass | Check trunks on devices
NET-02 | C03 17:53:37 | Design | Alternate graph path → via A2, isolated without cross-link | Pass | L2a and L2b
NET-03 | C04 17:53:37 | Design | Policy and routing references → matched static checks | Pass | L3a–d
NET-04 | C04-W 17:53:37 | Design | Guest IP policy → outside test host allowed, SRV denied in model | Pass | W1–3
NET-01 | PT1 18:13:02 | Design | Obtain signed Windows x64 installer → [Cisco signature verified](../evidence/design.md#installer-check) | Pass | Install and repeat PT0
NET-01 | PT2 18:14:14 | Simulator | Launch 9.2.0.470 installer → Windows reported Illegal System DLL Relocation | Fail | Retry via Explorer
NET-01 | PT3 18:17:29 | Simulator | Open same verified installer via Explorer → setup window unconfirmed | Blocked | Verify local desktop and complete installation
NET-01 | PT4 18:19:46 | Simulator | After manual installation by the lab owner, verify startup → [9.2.0.0470 and login window observed](../evidence/design.md#desktop-startup) | Pass | Check workspace access
NET-01 | PT5 18:20:18 | Simulator | Open blank workspace → [browser authentication pending](../evidence/design.md#desktop-startup) | Blocked | Complete desktop sign-in

### Simulator continuation

25 December 2026, UTC+11. AI assistant, Packet Tracer 9.2.0.0470. [Assembly and CLI evidence](../evidence/switching.md). Times are observation windows.

ID | Test and time | Expected → observed | Status | Next
---|---|---|---|---
NET-01 | PT6 18:21:24 | Blank workspace → saved | Pass | Place devices
NET-01 | PT7 18:22:07 | 22 devices → placed | Pass | Wire
NET-02 | CAB1 18:22–23 | Match schedule → three incorrect links | Fail | Reconnect
NET-02 | CAB2 18:24:59 | Match initial 18 links → confirmed | Pass | Configure switches
NET-02 | SW1 18:25–28 | D1 block accepted → duplicate mode commands rejected | Fail | Resume at correct prompt
NET-02 | SW2 18:28–30 | Four saves, bundle and alternate link → all observed | Pass | Probe VLAN 40
NET-02 | M0 18:30 | Five replies → three | Fail | Repeat
NET-02 | M1 18:30 | Five replies → five | Pass | Shut one member
NET-02 | M2 18:30–31 | Retain Po1 → cost 19, five replies | Pass | Restore
NET-02 | M3 18:31 | Restore bundle → cost 12, five replies | Pass | Shut both
NET-02 | M4 18:31 | Alternate route → Fa0/22 forwarding, five replies | Pass | Restore
NET-02 | M5 18:32 | Normal path → both bundled, five replies | Pass | Repeat with application endpoints

### Routing and endpoint continuation

25 December 2026, UTC+11. Routing observations approximately 18:33–18:36; endpoint observations approximately 21:43–21:50. AI assistant, Packet Tracer 9.2.0.0470.

| Requirement | Test | Mode | Expected / observed | Status | Evidence |
|---|---|---|---|---|---|
| NET-03 | R0 | Simulator | OSPF converged / initial 2WAY, no route, 0/5 | Fail | [Routing](../evidence/routing.md) |
| NET-03 | R1 | Simulator | Full routing / adjacency FULL, partial pings before route completion | Partial | [Routing](../evidence/routing.md) |
| NET-03 | R2 | Simulator | Seven remote routes, learned branch default, 5/5 bidirectional | Pass | [Routing](../evidence/routing.md) |
| NET-03 | NAT0 | Simulator | Outside interface reply / 4/5 | Partial | [Routing](../evidence/routing.md) |
| NET-03 | NAT1 | Simulator | 5/5 ICMP outside, PAT entry observed | Pass | [Routing](../evidence/routing.md) |
| NET-01 | V6 | Simulator | IPv6 gateway 4/4, unused address 0/4 | Pass | [Endpoints](../evidence/endpoints.md) |
| NET-03 | L3a-S | Simulator | Sydney staff lease matches pool | Pass | [Endpoints](../evidence/endpoints.md) |
| NET-03 | L3a-M | Simulator | Melbourne staff lease matches central pool | Pass | [Endpoints](../evidence/endpoints.md) |
| NET-03 | L3b-IP0 | Simulator | PC-M to SRV / 3 of 4 ICMP | Partial | [Endpoints](../evidence/endpoints.md) |
| NET-03 | L3b-IP1 | Simulator | PC-M and PC-S to SRV / 4 of 4 each | Pass | [Endpoints](../evidence/endpoints.md) |
| NET-03 | L3b-HTTP | Simulator | PC-M HTTP to SRV IP and FQDN / both returned default page | Pass | [Endpoints](../evidence/endpoints.md) |
| NET-03 | L3b-DNS0 | Simulator | Bogus name fails / Host Name Unresolved | Pass | [Endpoints](../evidence/endpoints.md) |
| NET-03 | L3c | Simulator | Outside HTTP and NAT table / page loaded, TCP translation observed | Pass | [Endpoints](../evidence/endpoints.md) |
| NET-03 | L3a-bind | Simulator | Central DHCP binds both tested clients / two matching entries | Pass | [Endpoints](../evidence/endpoints.md) |
| NET-03 | L3d-S | Simulator | Sydney staff blocked / 0 of 4, ACL deny 4 matches | Pass | [Endpoints](../evidence/endpoints.md) |
| NET-03 | L3d-A0 | Simulator | ADMIN permitted / 2 of 4 first | Partial | [Endpoints](../evidence/endpoints.md) |
| NET-03 | L3d-A1 | Simulator | ADMIN permitted / 4 of 4 repeat | Pass | [Endpoints](../evidence/endpoints.md) |
| NET-03 | L3d-M | Simulator | Melbourne staff blocked / 0 of 4, gateway unreachable; counter pending | Partial | [Endpoints](../evidence/endpoints.md) |


### Wireless and routed continuation

25 December 2026, 22:08–22:17 UTC+11. AI assistant, Packet Tracer 9.2.0.0470.

| Requirement | Test | Mode | Expected / observed | Status | Evidence |
|---|---|---|---|---|---|
| NET-03 | L3a-T | Simulator | PC-T DHCP / 10.84.16.11/24 | Pass | [Wireless](../evidence/wireless.md) |
| NET-03 | L3a-all | Simulator | Central bindings for seven DHCP clients / all matched | Pass | [Wireless](../evidence/wireless.md) |
| NET-03 | L3d-M1 | Simulator | MEL ACL deny counter / 4 matches | Pass | [Wireless](../evidence/wireless.md) |
| NET-03 | L3b-trace | Simulator | Trace SRV from branch / three expected hops, complete | Pass | [Wireless](../evidence/wireless.md) |
| NET-04 | NIC0 | Simulator | Wireless module installed / initial insertion not seated, power error | Fail | [Wireless](../evidence/wireless.md) |
| NET-04 | NIC1 | Simulator | Four WPC300N modules verified after revised procedure | Pass | [Wireless](../evidence/wireless.md) |
| NET-04 | W1-S | Simulator | Staff lease, portal and outside HTTP / observed | Pass | [Wireless](../evidence/wireless.md) |
| NET-04 | W1-M | Simulator | Staff lease, portal and outside HTTP / observed | Pass | [Wireless](../evidence/wireless.md) |
| NET-04 | W2-S | Simulator | Guest lease, external HTTP, SRV and management denied / all observed | Pass | [Wireless](../evidence/wireless.md) |
| NET-04 | W2-M | Simulator | Guest lease, external HTTP, SRV and management denied / all observed | Pass | [Wireless](../evidence/wireless.md) |
| NET-04 | W3 | Simulator | Reproduce intentional portal isolation and compare staff control / observed | Pass | [Wireless](../evidence/wireless.md) |

| NET-05 | F1 | Simulator | Wrong VLAN: guest lease, SRV 0/4; restored staff lease, SRV 4/4; full regression pending | Partial | [NET-INC-01](../incidents/NET-INC-01.md) |

| NET-05 | F1-HTTP | Simulator | Portal FQDN after recovery / browser remained blank; no response or explicit error confirmed | Inconclusive | [NET-INC-01](../incidents/NET-INC-01.md) |

### Guided incident continuation (25 December 2026, UTC+11)

| Requirement | Test | Mode | Expected / observed | Status | Evidence |
|---|---|---|---|---|---|
| NET-05 | F1-reg | Simulator | FQDN ICMP 4/4, HTTP page loaded, management denied 0/4; PC-T post-recovery 4/4 | Pass | [NET-INC-01](../incidents/NET-INC-01.md) |
| NET-05 | F2-off | Simulator | Local link down; gateway 0/4; peer PDU successful, OSPF FULL | Pass | [NET-INC-02](../incidents/NET-INC-02.md) |
| NET-05 | F2-on | Simulator | Original lease retained; gateway, SRV IP, FQDN and outside IP each 4/4 | Pass | [NET-INC-02](../incidents/NET-INC-02.md) |


### Independent incident preparation (26 December 2026, UTC+11)

| Requirement | Test | Mode | Expected / observed | Status | Evidence |
|---|---|---|---|---|---|
| NET-05 | F3-pre | Simulator | PC3 gateway 4/4; Server0 0/4; outside and Sydney controls repeat successful after initial PDU failures | Pass (injection only) | [NET-INC-03](../incidents/NET-INC-03.md) |
| NET-05 | F3-analysis | Simulator | Independent diagnosis, repair and regression | Pending | [NET-INC-03](../incidents/NET-INC-03.md) |

| NET-05 | F3-route | Simulator | /32 Null0 removed; OSPF /27 remains; neighbor FULL before change | Pass | [NET-INC-03](../incidents/NET-INC-03.md) |
| NET-05 | F3-reg | Simulator | SRV IP and outside 3/4 first, 4/4 repeat; FQDN and gateway 4/4; management 0/4 | Pass (AI-assisted) | [NET-INC-03](../incidents/NET-INC-03.md) |
| NET-05 | F3-independent | Simulator | User requested AI-assisted resolution; new unseen fault needed | Pending | [NET-INC-03](../incidents/NET-INC-03.md) |

### Change and device recovery (26 December 2026, UTC+11)

| Requirement | Test | Mode | Expected / observed | Status | Evidence |
|---|---|---|---|---|---|
| NET-06 | CHG-01-backup | Simulator / local file | Baseline topology copied with matching hash; B1 running and startup exports identical; VLAN inventory captured | Pass (B1 only) | [Recovery record](../runbooks/recovery.md) |
| NET-06 | CHG-01-impact | Simulator | Guest VLAN removed: outside 0/4, DHCP renew failed, Staff SRV 4/4 | Pass | [Recovery record](../runbooks/recovery.md) |
| NET-06 | CHG-01-rollback | Simulator | Allowed list 10,20,40; guest lease recovered, outside 4/4, internal 0/4, staff 4/4 | Pass | [Recovery record](../runbooks/recovery.md) |
| NET-06 | DR-01-rebuild | Simulator | Blank 2960 recabled, VLANs created, actual running export merged; restored config identical hash; trunk and SVI recovered | Pass | [Recovery record](../runbooks/recovery.md) |
| NET-06 | DR-01-routes | Simulator | Connected, OSPF and default routes restored; fault /32 absent | Pass | [Recovery record](../runbooks/recovery.md) |
| NET-06 | DR-01-flows | Simulator | Staff APIPA resolved by DHCP renew; Staff SRV, Guest outside and management 4/4; Guest internal 0/4 | Pass | [Recovery record](../runbooks/recovery.md) |
| NET-06 | DR-01-reopen | Simulator | Reopened topology: two early Staff PDUs failed; retained lease, CLI SRV 4/4; Guest outside 3/4 then 4/4, internal 0/4; management PDU failed then passed | Pass after initialization | [Recovery record](../runbooks/recovery.md) |
| NET-06 | DR-01-close | Simulator | Other six devices' independent text exports, wider regression, reviewer sign-off | Pending | [Recovery record](../runbooks/recovery.md) |


### Demonstration qualification (26 December 2026, approximately 12:49–12:52 UTC+11)

AI assistant, Packet Tracer 9.2.0.0470; separate 13-demo-ready.pkt copy.

| Requirement | Test | Mode | Expected / observed | Status | Evidence |
|---|---|---|---|---|---|
| NET-02 | E0 | Simulator | Baseline PC0-to-SRV PDU succeeds / successful | Pass | [Switching](../evidence/switching.md) |
| NET-02 | E1 | Simulator | One member down, bundle remains up / SU, D/P, endpoint 4/4 | Pass | [Switching](../evidence/switching.md) |
| NET-02 | E2 | Simulator | Both members down, alternate STP forwarding / A1 Fa0/22 Root FWD, cost 38, endpoint 4/4 after simulated time advance | Pass | [Switching](../evidence/switching.md) |
| NET-02 | E3 | Simulator | Restore both members / SU, P/P, saved; IP and FQDN 4/4 | Pass | [Switching](../evidence/switching.md) |
| NET-03/04 | E4 | Simulator | Branch staff and guest regression / branch staff 4/4 to SRV; guest internal 0/4, outside 4/4 | Pass | [Switching](../evidence/switching.md) |
| NET-06 | BK-D1 | Simulator / local file | Export D1 running/startup / 3,210 bytes each, matching SHA-256 | Pass | [Recovery](../runbooks/recovery.md) |
| NET-06 | DEMO-SAVE | Simulator / local file | Save separate restored working copy / 13-demo-ready.pkt observed in title and file system | Pass | [Demo](../runbooks/demo.md) |
| NET-05 | IND-NEW | Simulator | Unseen exercise performed by lab owner | Not run | [Assessment rules](../../ASSESSMENT.md) |

## Demonstration release checks (26 December 2026)

Local Portfolio publication validator completed successfully: 149 files, 34 PowerShell scripts, 584 relative links. Existing AD roster and service-desk offline test suites passed. This is an offline documentation/publication check, not a production or simulator functional test. Raw Packet Tracer files and backups remain excluded. The diagrams.net source is kept in the private lab; the [public topology views](../topologies/network.md) are English Markdown/Mermaid and do not contain raw configuration exports. No commit or publication was performed.

### Fleet backup and diagram review (26 December 2026, approximately 17:43–17:55 UTC+11)

AI assistant. Packet Tracer 9.2.0.0470; local PowerShell/Node.js design validation and rendering.

| Requirement | Test | Mode | Expected / observed | Status | Evidence |
|---|---|---|---|---|---|
| NET-06 | BK-FLEET | Simulator / local file | Actual running/startup exports from all seven IOS devices / 14 non-empty files, 7 correct hostnames and 7 identical paired hashes | Pass | [Recovery](../runbooks/recovery.md#fleet-backup-completion) |
| NET-06 | BK-VLAN | Simulator | Four switch VLAN databases individually read / correct site VLANs, names and default entries | Pass | [Recovery](../runbooks/recovery.md#fleet-backup-completion) |
| NET-06 | BK-CHECKPOINT | Local file | Re-hash saved checkpoint / file changed between sessions, fresh D1/B1 exports matched historical configs; no file write in this session | Pass within stated scope | [Recovery](../runbooks/recovery.md#fleet-backup-completion) |
| NET-01 | D03 | Design | Correct device inventory, edge references and layout / revised two-page XML valid; 22 devices, 18 wired relationships (19 cables), four wireless associations, seven LANs | Pass | [Design](../evidence/design.md#revised-diagram-visual-review-26-december-2026) |
| NET-01 | D04-initial | Design | Fit labels at original sizes / B1 text-height check failed | Fail | [Design](../evidence/design.md#revised-diagram-visual-review-26-december-2026) |
| NET-01 | D04-retest | Design | Render both revised pages and inspect / local 1800 x 1010 visuals reviewed, no observed clipping/overlap; actual export values matched | Pass | [Topology](../topologies/network.md) |
| NET-01 | D05-native | Design | Open revised source in diagrams.net / editor loaded, Device file picker did not return a chooser | Blocked (native import only) | [Design](../evidence/design.md#revised-diagram-visual-review-26-december-2026) |

NET-01 and NET-06 technical evidence complete within stated scope. Native diagram-editor compatibility remains unconfirmed, and overall L3 assessment still requires the lab owner's unseen fault and recorded demonstration.

### Final offline release check

The reviewed diagram PNGs were copied to the public candidate set with two exact path exceptions and pinned SHA-256 checks in the existing validator; source diagrams and raw configurations remain local. The validator passed: 151 files, 34 scripts, 597 relative links, plus the existing AD roster and Service Desk offline suites. A separate full simulator checkpoint copy matched the currently saved topology by SHA-256. No Git commit or push was executed.
