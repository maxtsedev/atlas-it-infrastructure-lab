# NET-INC-03 | Branch service reachability

**Status:** Resolved by AI assistant; guided (not independent). Facilitator-injected, simulator-only incident; 26 December 2026 (UTC+11).

## User report and scope

A Melbourne staff workstation (PC-M, displayed as PC3) cannot reach the shared Sydney service (Server0, 10.84.17.66). Local gateway connectivity remains available.

## Facilitator pre-check

| Probe | Observed |
|---|---|
| PC3 to branch gateway, 10.84.32.1 | 4/4 ICMP replies |
| PC3 to Server0, 10.84.17.66 | 0/4, destination host unreachable |
| PC3 to outside Server1 | First simple PDU failed; repeat successful |
| Sydney PC0 to Server0 | First simple PDU failed; repeat successful |

A single change was made in a disposable topology copied from the recovered baseline. The configuration was saved, and the file reopened. The probes above were observed before reopening; the analyst must reproduce the fault in their own session. The learner explicitly requested assisted resolution; the independent exercise is no longer unseen.

## Original independent exercise criteria (not awarded)

Record hypotheses and read-only checks before changing configuration; identify root cause with evidence, apply the smallest reversible correction, verify the original failure is resolved, and retest the unaffected flows and a denied management flow. Report elapsed time and any assistance received. No independent completion or L3 assessment is claimed.

## Diagnosis and resolution (AI-assisted)

Considered a local link/VLAN fault, DNS failure, WAN adjacency failure and destination-specific routing. Existing gateway success and outside control narrow scope; the IP failure excludes DNS as the sole cause. After reopening the challenge, MEL-R1 showed OSPF neighbor 1.1.1.1 FULL/BDR, and OSPF 10.84.17.64/27 via 10.84.0.1. It also showed S 10.84.17.66/32 directly connected, Null0. Longest-prefix match selects the /32 even though the covering OSPF route is valid.

Minimal correction in global config: no ip route 10.84.17.66 255.255.255.255 Null0. Rollback for reproduction only: re-add the exact route in the disposable copy. After removal, the /32 was absent and OSPF /27 remained. write memory returned OK. Saved 10-routing-recovered.pkt separately.

| Post-correction PC3 probe | Observed |
|---|---|
| Internal IP | 3/4 initially; 4/4 repeat |
| portal.atlas.test | Resolved 10.84.17.66; 4/4 ICMP |
| External IP 203.0.113.10 | 3/4 initially; 4/4 repeat |
| Branch gateway | 4/4 |
| Management IP 10.84.32.162 | 0/4 expected deny, gateway unreachable |

Initial misses are consistent with ARP warm-up but not directly proven. HQ control observed before correction, not repeated after; no HTTP retest. No independent analyst credit. A new unseen scenario is required for NET-05 independent acceptance.
