# Network Operations, Monitoring & Incident Response

**Assisted lab implementation verified | Independent L3 and recorded demonstration pending**
[Requirements](REQUIREMENTS.md) · [Verification](tests/verification.md) · [Assessment](../ASSESSMENT.md) · [Portfolio](../README.md)

Can a user still resolve a known record when telemetry disappears? Compare the actual answer, protocol response and timing from a client with collector freshness and an unchanged control. A failed probe establishes impact on that path only.

## Decision 06-01 | 27 December 2026 | Design

Use two Ubuntu guests on a dedicated VMware LAN segment. This allows a target shutdown without losing the event store. A single guest would save memory but couple both failure domains. Both still depend on one physical host. Keep the test segment free of upstream gateways and external DHCP. The monitor has a separate host-only management adapter on a VMware network also used by other lab definitions. Use only a host route for administration and keep IP forwarding disabled. Stage packages separately before fault tests. Verify routes and interface bindings before enabling DHCP.

```mermaid
flowchart TD
  H[Windows workstation] -->|Host-only SSH| M
  M["NOC06 • 172.29.66.10 • Zabbix and syslog"] -->|ICMP, DNS, SNMP| S["SVC06 • 172.29.66.20 • DNS and DHCP"]
  S -->|Syslog| M
  C["Client namespace • 172.29.66.30"] -->|Known DNS answer and lease test| S
```

The client needs a dedicated virtual NIC on the segment in a separate network namespace. It bypasses Zabbix but shares the monitor kernel. Use the VMware console as an additional control. Use the workstation browser through a restricted loopback SSH tunnel. A five-minute lease is reserved at .100 for the isolated test client only; no default route is supplied. Verify no overlap before future integration. Map Project 04 logical roles to Project 05 policy only after separate approval. Project 07 needs a service owner, Finance and control probes, a denied Guest test and a common incident ID.

## Work plan

| ID | Hours | Exit evidence |
|---|---:|---|
| NOC-01 | 4–6 | Boot, account and permissions controls, SSH, service restart, resource and journal checks |
| NOC-02 | 6–9 | Dashboard, fresh readings, baseline and correlated SNMP/syslog |
| NOC-03 | 7–10 | Seven controlled trials with restoration and regression checks |
| NOC-04 | 6–9 | Three [incident records](../templates/incident.md), GLPI IDs, packet interpretation and unseen case |
| NOC-05 | 2–4 | [Offline triage tests](tests/utility.md) |
| NOC-06 | 5–7 | [Recovery record](../templates/recovery.md), configuration comparison, repeated alarm and demonstration |

Allow 30–45 learning hours plus idle sampling time. [Operations plan](operations.md) covers controls and maintenance. Linux administration passed the [assisted reboot test](operations.md#reboot-verification--a25). The [local Zabbix API and login page](operations.md#service-recovery-and-dashboard-access--b12-to-b14) passed. [Dashboard access and CPU history](operations.md#dashboard-path-recovery--b16-to-b18) were verified. [Target monitoring](operations.md#service-and-monitoring-dashboard) now has 16 scheduled items. Two on-demand trapper items supplement the 16 scheduled items. The limited descriptive baseline and seven [alarm cycles](operations.md#c12--remaining-five-alarm-scenarios) are verified (five live lab faults and two threshold simulations). Linux administration, monitoring, alarms and automation are AI-assisted; the [disposable configuration recovery](runbooks/monitoring-recovery.md) also passed. Three incidents are linked to the live Project 03 GLPI queue (tickets 16–18); independent assessment remains open.

## Live dashboard | AI-assisted lab

![Zabbix dashboard showing DNS, ICMP, CPU, root filesystem and memory observations in UTC](evidence/dashboard.jpg)

Read each timestamp before interpreting a value. A 1 indicates a successful probe. Arrows show the direction of change. The DNS answer is checked separately in Latest data. The dashboard uses the target agent's storage counters, including memory used for cache.

## Demonstration walkthrough

Use the [verification log](tests/verification.md), [incident evidence](operations.md#c16--additional-assisted-diagnosis) and [configuration recovery](runbooks/monitoring-recovery.md) to explain the following in a guided interview demonstration:

1. Explain the isolated topology, service versus management plane, and why the collector is separated from the target.
2. Show the dashboard and compare timestamped baseline readings with the seven alarm cycles (five real faults, two threshold simulations).
3. Compare DNS outage and SNMP telemetry loss: verify collector health, ICMP, known-answer DNS over UDP/TCP and SNMP freshness; check target service state, listener and journal before a targeted repair.
4. Show Event 167: problem at 07:26:30 UTC, recovery at 07:27:23, both local notifications Sent. Explain that ICMP alone does not establish service health and the tested DNS path stayed healthy.
5. Show incident reports, GLPI 16-18, packet analysis, automation tests and disposable configuration rebuild. Explain limited baseline, config-only backup, and shared physical host.

This is a guided evidence walkthrough sourced from actual lab results, not a newly recorded demonstration or independent L3 assessment. A separate recording and unseen learner-led assessment remain outstanding.
