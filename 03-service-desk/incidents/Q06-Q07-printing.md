# Printing unavailable or one queue paused?

**24 December 2026 · Windows 11 · Two guided faults · GLPI 9 and 10 · Solved**

Start by checking whether another queue can print. The two lab faults looked similar to the user but required different actions.

| Evidence | Q06 · Local spooler outage | Q07 · One paused queue |
| --- | --- | --- |
| Scope | Both temporary queues disappeared from enumeration. The RPC call failed and the test printer was unavailable. | Queue A retained job 5 without output. Queue B produced a 238,297-byte PDF while the spooler stayed up. |
| Action | Start the stopped Print Spooler and check that both queues return. | Resume only A. Leave the spooler running and keep the original job. |
| Verification | Both queues printed. Edge displayed the expected one-page recovery label. Calculator displayed 100 as a separate application check. | A produced a 238,286-byte PDF. Both queues drained and the spooler remained running. The test removed both temporary queues and both local ports. |

The PDF feature first had to be restored after Windows servicing. This prerequisite received no separate fault credit. The initial pause test failed to demonstrate a held job. The retry used native Windows test pages and dedicated local file ports. The script verified the same job ID before and after the control print, then checked the released PDF structure. Only the Q06 recovery page was visually inspected.

**User advice** · Check for a completed document before resubmitting a stalled job to avoid duplicate output. Report the affected queue and whether another printer works.

[Verification log](../tests/verification.md)
