# INC06-002 | Loss of SNMP monitoring visibility

**Requirement:** NOC-03 / NOC-04 | **Mode:** AI-assisted, controlled live lab | **Date:** 28 December 2026 | **Priority:** Proposed P3 (telemetry loss with service available) | **Owner:** NOC operator / monitoring support (lab roles)

## Business impact

The monitoring system lost target SNMP telemetry. Resource and uptime status became unknown; that does not establish service failure. The isolated client continued resolving the expected DNS record and receiving ICMP replies throughout the observed interval. No production users were involved.

## Investigation timeline (UTC)

| Time | Observation and interpretation |
| --- | --- |
| 04:40:37 | DNS and SNMP services verified active before the separate SNMP agent stop. Rollback timer active. |
| 04:40:51 | First direct SNMP failure; client DNS and ICMP checks succeeded. |
| 04:43:30 | Zabbix problem 119 and journal problem notification; 173 seconds from injection. |
| 04:45:07 | SNMP agent restarted and active. |
| 04:45:08–04:45:38 | Repeated direct SNMP, independent DNS and ICMP probes succeeded. |
| 04:45:27 | Zabbix recovery event 121. |
| 04:45:28 | Journal recovery notification correlated to problem 119. |
| 04:47:37 | Final service regression checks passed. |

## Root cause and remediation

SNMP agent service was deliberately stopped. Independent queries confirmed missing SNMP responses, but the client DNS service continued returning the expected A record. A device-wide outage is rejected; unavailable monitoring data must be classified as unknown, not zero or a failed business service. Restart the agent and verify a newly received uptime observation; recovery is not inferred from ICMP alone.

## Closure, prevention and shift handover

- Detection: 173 seconds from injection. Alert open: 117 seconds. First recovered direct observation: 1 second after repair.
- Acknowledgement: AI-assisted retrospective review recorded in Zabbix at 05:16:17 UTC on 28 December. No live human acknowledgement during injection; the automation collected the event.
- Escalation: proposed monitoring owner, with service owner informed only if impact changes. No live external escalation.
- Prevention: retain independent service probes, enforce data freshness, review SNMP agent health and credential rotation, and distinguish missing data from numeric thresholds.
- Handover: all three probes restored. Linked retrospective GLPI incident #17 (External ID INC06-002, Network, Medium/P3, Solved). Event and journal references are recorded in the ticket narrative; raw files remain private. Actual ticket opening at 07:10 UTC, not backdated to detection.
- Independent assessment: not completed; this was an assisted trial.

[Verification record](../tests/verification.md) | [Technical correlation](../operations.md#c10--dns-outage-versus-loss-of-visibility)