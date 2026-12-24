# IT Service Desk & Windows Endpoint Support

**In progress · 15 tickets logged · 8 guided faults verified**

[Portfolio](../README.md) · [Architecture](../docs/architecture.md) · [Demonstrations](DEMO.md) · [Cases](../docs/troubleshooting-index.md) · [Scripts](scripts/README.md)

Who gets help first when Finance loses a shared service while an individual requests software? The [triage decision](architecture/ADR-001.md) sets ownership deadlines and gives both users a next update.

[Requirements](REQUIREMENTS.md) · [Assessment](../ASSESSMENT.md) · [Verification](tests/verification.md) · [Queue and endpoint checklist](tests/queue.md) · [Restore rehearsal](runbooks/recovery.md)

## Implementation

GLPI 12.0.3 runs on the primary VMware guest with MySQL and Docker. The [startup incident](incidents/SD-01-startup.md) records the permission repair, database configuration fix and initial counts. A second guest is reserved for recovery. A [PowerShell simulation](scripts/Test-Triage.ps1) checked the local priority table. A departmental outage received a 15-minute ownership target and the individual request received eight hours. The [live queue](tests/first-queue.md) confirmed both targets. See the [routing tests](tests/routing.md) for the remaining rule checks.

## Ticket outcomes

The [reviewed register](evidence/tickets-reviewed.csv) covers 15 of 25 planned cases. Twelve tickets are solved and three remain assigned. Eight guided lab faults have verified recoveries against a target of twelve. Historical entries receive no additional fault credit. [Reconciliation notes](tests/batch-1.md) explain the GLPI timestamps.

| Tickets | What the technician verified |
| --- | --- |
| [3](incidents/Q05-shortcut.md) and [8](incidents/Q13-storage.md) | A repaired shortcut opened and a file copy succeeded after storage recovery. |
| [9 and 10](incidents/Q06-Q07-printing.md) | A stopped spooler affected both queues. A paused queue held one job. |
| [11](incidents/Q08-update.md) and [12](incidents/Q09-device.md) | The update scan worked over temporary NAT. A separate test distinguished a disabled adapter from a disconnected link. |
| [13](incidents/Q10-startup.md) and [14](incidents/Q11-search.md) | The required reminder survived a second sign-in and both search results returned. |

For ticket 15, the HTML test file opened in Edge again. The text-file control remains unconfirmed. No closures, accepted handoffs or service desk restores have been verified. Independent assessment remains open.

## Knowledge base drafts from earlier labs

- [First sign-in reports a disabled account](knowledge-base/KB-01.md)
- [Finance share denies one employee](knowledge-base/KB-02.md)
- [Internal names fail on one workstation](knowledge-base/KB-03.md)
- [Client cannot reach the local server](knowledge-base/KB-04.md)
- [Mapped drive missing after sign-in](knowledge-base/KB-05.md)
- [One file remains inaccessible](knowledge-base/KB-06.md)

## Demonstration plan

Compare the live queue and deadlines, show a Windows fault and a control before and after repair, explain the result to the user, then identify the remaining handoff and recovery checks as planned work.

[ATLAS portfolio](../README.md)
