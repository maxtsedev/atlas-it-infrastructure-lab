# INC06-003 | Device unreachable from the isolated LAN

**Requirement:** NOC-03 / NOC-04 | **Mode:** AI-assisted, controlled live link fault | **Date:** 28 December 2026 | **Priority:** Proposed P2 (multiple tested services unavailable) | **Owner:** NOC operator / network support (lab roles)

## Business impact

The isolated SVC06 interface became unreachable, and the independent client lost both ICMP and the expected DNS answer. This represents a complete loss of the tested network path, rather than proof that the virtual device powered off. No production or external clients were involved.

## Investigation timeline (UTC)

| Time | Observation and interpretation |
| --- | --- |
| 05:31:10 | All SVC06 services active before the dedicated LAN interface was administratively brought down; an independent rollback timer was active. |
| 05:31:24 | First independent ICMP and DNS failures; target inaccessible from the client. |
| 05:34:00 | Zabbix problem event 138 after three consecutive failed reachability polls. |
| 05:34:03 | Local journal problem notification. |
| 05:35:10 | Dedicated interface brought back up. |
| 05:35:22 | Independent ICMP and expected DNS answer succeeded; 12 seconds after link restoration. |
| 05:36:00 | Zabbix recovery event 142. |
| 05:36:02 | Local journal recovery notification for problem 138. |
| 05:37:40 | Target-side regression completed; address and all three lab services active. |

## Root cause and remediation

The target's only private LAN interface was deliberately placed administratively down. The SVC06 link-state output confirmed DOWN, while the separate collector remained operational. Sixteen independently observed pairs of ICMP and DNS tests failed. This distinguishes path loss from the earlier DNS-only and SNMP-only cases. A failed agent alone would not explain both client checks. The smallest corrective action was to bring the same interface up; no host routing or unrelated VM settings changed.

## Validation, prevention and handover

- Detection: 170 seconds after injection; alert open duration: 120 seconds. First independent service recovery at 05:35:22 UTC.
- Acknowledgement: no human acknowledgement during injection; AI-assisted retrospective acknowledgement was recorded in Zabbix at 05:53:36 UTC.
- Escalation: proposed network owner for path loss, with service owner informed of affected DNS access. No real external escalation.
- Regression: repeated ICMP and correct DNS answers; original SVC06 address and connected route restored, DNS/SNMP/DHCP active. Final independent DHCP lease check also succeeded.
- Prevention: monitor separate client path, use appropriate reachability thresholds, maintain out-of-band access, and document interface changes with rollback deadlines.
- Handover: all tested service paths restored. The separate latency-test qdisc variance was resolved at the effective queue type, bands and priority mapping level during C13; an explicit handle remains, with client regression passed. Linked retrospective GLPI incident #18 (External ID INC06-003, Network, High/P2, Solved). Event and journal references are recorded in the ticket narrative; raw files remain private. Actual ticket opening at 07:10 UTC, not backdated to detection.
- Independent assessment: not completed; this was an assisted trial.

[Verification record](../tests/verification.md) | [Technical correlation](../operations.md#c12--remaining-five-alarm-scenarios)