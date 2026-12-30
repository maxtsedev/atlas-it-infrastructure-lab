# INC06-001 | DNS service outage

**Requirement:** NOC-03 / NOC-04 | **Mode:** AI-assisted, controlled live lab | **Date:** 28 December 2026 | **Priority:** Proposed P2 (lab service disruption) | **Owner:** NOC operator / service owner (lab roles)

## Business impact

The isolated client could not resolve the known internal A record. Other internal connectivity remained available. This would affect users relying on name-based access; no production users were involved. Impact is limited to the exercised DNS path.

## Investigation timeline (UTC)

| Time | Observation and interpretation |
| --- | --- |
| 04:33:46 | Healthy independent ICMP, DNS and SNMP checks. |
| 04:34:07 | Controlled service stop; target service state inactive. Automatic recovery timer active. |
| 04:34:16 | First independent DNS failure; ICMP and SNMP still returned success. |
| 04:35:11 | Zabbix problem 116 and journal problem notification. Two-poll DNS trigger detected the condition 64 seconds after injection. |
| 04:38:07 | Dedicated DNS service restarted; service active. |
| 04:38:11 | Zabbix recovery event 117 and matching recovery notification for 116. |
| 04:38:18–04:38:48 | Repeated independent known-answer DNS checks succeeded; ICMP and SNMP remained healthy. |
| 04:40:37 | Service regression checks confirmed active state before the next distinct scenario. |

## Root cause and remediation

The dedicated DNS listener was deliberately stopped. The lab service was confirmed inactive; direct client queries failed while ICMP and SNMP continued. A device-wide outage is inconsistent with both unaffected probes. An NXDOMAIN response is distinct from lack of a valid response (see [packet interpretation](../operations.md#wireshark-packet-interpretation-c09)). The healthy commissioning capture is not a fault-time capture. Restarting the specific unit restored service without changing host routing or the other telemetry service. The pre-armed timer was a fallback; the planned restart was the observed remediation.

## Closure, prevention and shift handover

- Detection: 64 seconds after injection. Alert open: 180 seconds. First independent healthy DNS check: 11 seconds after repair.
- Acknowledgement: AI-assisted retrospective review recorded in Zabbix at 05:16:17 UTC on 28 December. No live human acknowledgement during injection; the automation collected the event.
- Escalation: proposed service owner for confirmed DNS impact; no live external escalation.
- Prevention: review service supervision, approved-change timing, known-answer monitoring, and recovery notifications. Continue to use ICMP/SNMP as controls; do not close based solely on reachability.
- Handover: DNS, ICMP and SNMP returned healthy. Linked retrospective GLPI incident #16 (External ID INC06-001, Services, High/P2, Solved). Event history and local journal references are recorded in the ticket narrative; raw files remain private. Actual ticket opening at 07:05 UTC, not backdated to detection.
- Independent assessment: not completed; this was an assisted trial.

[Verification record](../tests/verification.md) | [Technical correlation](../operations.md#c10--dns-outage-versus-loss-of-visibility)