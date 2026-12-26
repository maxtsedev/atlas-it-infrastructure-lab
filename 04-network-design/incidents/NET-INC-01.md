# NET-INC-01 | Staff endpoint receives guest addressing

**NET-05 / Packet Tracer 9.2.0.0470 / one Sydney wired endpoint / guided, assistant-operated / 25 December 2026, UTC+11**

## Investigation

| Stage | Hypothesis | Prediction | Observed result |
| --- | --- | --- | --- |
| Baseline | Correct staff access port | Staff subnet and internal server reachable | PC-S (PC0) previously reached SRV 4/4; A1 Fa0/1 access VLAN 10 |
| Fault injection | Incorrect switchport assignment | After renewal, client receives guest lease | A1 Fa0/1 changed to access VLAN 20; release and renew yielded 10.84.17.11/26, gateway 10.84.17.1, DNS 203.0.113.10 |
| Scope | Policy denies internal traffic from guest segment | Direct address test fails irrespective of DNS | PC-S to 10.84.17.66: 0/4; four Destination host unreachable replies from 10.84.17.1 |
| Corrective action | Restore intended VLAN | Renew to staff subnet | A1 Fa0/1 returned to VLAN 10; release/renew yielded 10.84.16.10/24, gateway 10.84.16.1, DNS 10.84.17.66 |
| Retest | Staff path restored | Internal server responds | PC-S to 10.84.17.66: 4/4, 0% loss |

## Resolution and acceptance

Root cause: incorrect access VLAN on a single endpoint, not a missing DHCP server or DNS-only failure. The lease and direct-IP probe distinguish the segment assignment and access-policy issue. Restore the configured access VLAN and renew the lease; do not weaken the guest ACL. The original clean checkpoint remained available for rollback.

The link/IP recovery is observed. A post-recovery HTTP attempt at portal.atlas.test displayed a blank browser pane; neither a successful response nor an explicit error was observed before closing the device. On the follow-up attempt, PC-S resolved portal.atlas.test to 10.84.17.66 (4/4 ICMP), and the HTTP default page loaded after advancing the simulator clock. The direct IP HTTP attempt was not confirmed. Management probe to 10.84.32.162 remained denied (0/4, gateway unreachable). PC-T retained 10.84.16.11/24, gateway 10.84.16.1 and DNS 10.84.17.66; its post-recovery FQDN ping succeeded 4/4. The peer was not tested while the fault was active, so that contemporaneous scope control remains a limitation. Exact service downtime and user confirmation were not measured; this is an AI-guided simulator attempt, not an independent assessment. Preventive action: maintain port-to-VLAN inventory and review switchport changes against expected client DHCP ranges.

See [verification log](../tests/verification.md) and [incident queue](plan.md).
