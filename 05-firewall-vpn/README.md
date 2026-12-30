# Firewall, VPN & Network Segmentation

A simulated DMZ web server needs to fetch content from an external service. It must remain unable to reach the internal application. Can the network team suspend that download, bring it back and prove that the internal boundary still holds after a rebuild?

**Result.** The restored firewall passed all ten zone checks. Three source translations matched the receiving server's logs. A disabled VPN account failed a fresh login while a valid user could still reach the application. [Follow the four-minute demonstration](DEMO.md) or [inspect the recovery results](runbooks/FW05-recovery-results.md).

## Lab and scope

OPNsense 26.7 runs on VMware Workstation with five security zones, a simulated outside network and a separate host-only administration path. Linux clients generated the traffic. The lab reuses the Sydney addressing plan from Project 04. It has no public uplink. Test results cover IPv4 and the named hosts and services only.

[Interface map and policy matrix](architecture/design.md) / [Administration design](architecture/administration.md) / [Verification log](tests/verification.md) / [Requirements](REQUIREMENTS.md)

## Evidence by requirement

| ID | What was demonstrated | Evidence |
|---|---|---|
| FW-01 | Six isolated segments, trust boundaries and a routed VPN pool | [Design and trade-offs](architecture/design.md) |
| FW-02 | Five allow and five deny results, stateful filtering and three source translations | [Setup and tests](evidence/setup.md), [management rule order](runbooks/management.md) |
| FW-03 | Worker connected, reached the application and failed to reach management. After account disablement a fresh connection failed. | [VPN tests B95 and B96](evidence/setup.md) |
| FW-04 | Guided Staff outage, targeted repair and negative control. Independent incident outstanding. | [Incident and dated log correlation](incidents/FW04-guided-s1.md) |
| FW-05 | Approved maintenance, rollback, encrypted export and full retest on a new ZFS disk | [Change](runbooks/FW05-change-recovery.md), [rebuild](runbooks/FW05-recovery-results.md) |

The operator performed console installation and identity checks. AI assisted with design, automation, fault injection and evidence review. The [independent L3 assessment](../ASSESSMENT.md) and recorded demonstration remain pending. Public evidence consists of reviewed summaries. Full logs, recovery media, profiles and credentials stay private.

## What changed during troubleshooting

- A broad management rule initially obscured the intended policy. Checking rule counters before and after a pinned HTTPS request established which pass handled it.
- A stale log link returned earlier traffic. The dated log, source port and interface tied each probe to its own transaction. Host and guest clocks differed.
- A VPN client exited successfully after an authentication rejection. The protocol message, missing route and successful control login established the outcome.

Network Operations should check M1, S1 and G2 weekly and after changes. Escalate an unexpected allow immediately and rehearse restoration quarterly. Monitoring and ticket integration remain future work.
