# Batch 1 | Ticket reconciliation

On 23 December 2026 the GLPI queue showed two assigned tickets, five solved and zero closed before ticket 8. Its verified solution brought the register to six solved. The [reviewed register](../evidence/tickets-reviewed.csv) is a sanitised transcription of the lab UI. It is not a native database export. The [validation script](../scripts/Test-Queue.ps1) checks the register offline. The counts are Software 2, Network 2, Outage 1, Access 1, Storage 1 and Assets 1.

## Four retrospective entries

The operator used browser automation in the GLPI interface, with a separate form and solution check for each record. All four reference computer 007, fictional Finance contact E041 and technician E044 assigned at creation. Original test identities remain in the source cases. GLPI displayed no time offset. Neither record entry time nor the gap to solution measures the original response time.

| Ticket | Source | Reason for priority | Verification and reply |
| --- | --- | --- | --- |
| 4 / Q18 | [Inventory handover](asset-handover.md) | P4, one record and no interruption | The original Sales ticket remained linked and control asset 041 was unchanged. The inventory is updated. Request access changes separately. |
| 5 / Q21 | [P01-INC-004](../../01-active-directory/incidents/P01-INC-004.md) | P3, one reporting workstation blocked | Explicit DNS worked during the override. Named SMB connectivity returned with DHCP DNS. Retry the Finance share. |
| 6 / Q22 | [P01-INC-005](../../01-active-directory/incidents/P01-INC-005.md) | P3, one reporting workstation blocked | Direct IP connectivity also failed. Automatic addressing restored the lease and access. Report any further disconnects. |
| 7 / Q23 | [P01-INC-007](../../01-active-directory/incidents/P01-INC-007.md) | P4, one user with a working UNC path | Policy refresh restored the mapping. A new sign-in preserved Finance access and Sales denial. Report when the drive disappears if it recurs. |

P3 uses low impact and medium urgency with 4 h ownership and 24 h resolution. P4 uses low impact and low urgency with 8 h and 72 h. The asset request and three historical replays add zero new fault credits. [Q05](../incidents/Q05-shortcut.md) and [Q13](../incidents/Q13-storage.md) qualify as guided faults. No requester approval was submitted.

## Cloud evidence boundaries

[Microsoft 365 source](../../02-microsoft-365/incidents/support-cases.md) records a removed mailbox delegate with continuing visibility during the observation window. Q24 needs a receiving owner and acceptance evidence. The separate INC-23 file test verified effective permissions only. Q25 still needs an interactive open and denial on the same file. Neither has been recorded as a solved ticket.

## Endpoint batch

Q06 compares an outage with a second queue. Q07 holds one job and checks a working queue before resuming it. Q13 passed on a disposable 64 MiB virtual disk. A separate manifest error interrupted the printed summary. Inspect actual output and cleanup before accepting each result. These are guided tests. The independent exercise stays separate.
The first run stopped before either print fault because the PDF driver was unavailable. The replacement media separates print from storage so a retry will not repeat Q13.
The print-only retry confirmed the feature was enabled. Registration by name failed before queue creation. The next test requires a unique local PDF driver package on the guest.
The explicit path retry found no package matching the architecture, filename and device description filters. Check the guest driver inventory before attempting repair. Both print scenarios remain blocked.
After the failed re-enable operation the feature was confirmed disabled. Review the first installer errors in the failed transaction before retrying. Restoration and print output remain unverified.
The earlier installer event narrowed the failure to driver package validation. [Microsoft setup error codes](https://learn.microsoft.com/en-us/windows/win32/com/com-error-codes-4) document 0x800F024B. Preserve signature enforcement and check servicing results before testing queues.

## Post-update print retest

The PDF driver registered after local feature enablement on build 26100.10251. The baseline PDF was 58,293 bytes. After the spooler outage, the restored and control queues produced 58,511-byte and 58,073-byte PDFs. File structure checks do not verify page content. The specific update responsible for recovery was not isolated.

The first pause experiment did not show a retained job. The revised test uses native test pages and separate local file ports. It checks the paused state, tracks the job ID while the control prints, then resumes the queue and checks output and cleanup. This retry remains unverified on Windows.
The subsequent guest run passed both pending checks. See the [service and queue comparison](../incidents/Q06-Q07-printing.md) for the observed output, controls and limitations.

## Print incidents recorded on 24 December

The [two guided print incidents](../incidents/Q06-Q07-printing.md) were entered retrospectively against the same lab computer and assigned to E044 at creation. The dashboard showed 10 tickets, 8 solved, 2 assigned and 0 closed. Four distinct guided Windows faults have been verified. The two Print entries supplement the eight earlier records.

| Ticket | Scope and priority | Ownership / resolution targets | Outcome |
| --- | --- | --- | --- |
| 9 / Q06 | Both local queues unavailable, P3 | 4 h / 24 h | Solved after spooler recovery and application checks |
| 10 / Q07 | One stalled queue with a working alternative, P4 | 8 h / 72 h | Solved after releasing the original job |

Times in the register are GLPI display values without an explicit offset. The lab observations occurred at 12:03 and 12:08 AEDT. Retrospective entries cannot establish real response times or requester acceptance.

## Ticket 11 reconciliation

[Q08](../incidents/Q08-update.md) affected one user who could continue working. GLPI displayed P4 ownership and resolution targets of 8 and 72 hours, due 24 Dec at 09:22 and 27 Dec at 01:22 respectively. The timeline showed opening at 01:22:14 and solution at 02:45:24 on 24 Dec 2026. The dashboard and register agree on 11 tickets, 9 solved, 2 assigned and 0 closed. Requester acceptance remains unverified.

## Ticket 12 reconciliation

A submission error left an existing incident with the correct asset but no actors. The technician checked the queue before retrying, updated the original record and manually applied P4 targets. The displayed deadlines were 24 Dec 2026 at 11:00 for ownership and 27 Dec at 03:00 for resolution. Automatic SLA assignment remains unverified for this case.
Ticket 12 was marked Solved at 03:04:44 on 24 Dec 2026 (GLPI display time). The dashboard showed 12 total, 10 solved, 2 assigned and 0 closed.

## Ticket 13 reconciliation

The retrospective P4 incident had an eight-hour ownership target and a 72-hour resolution target. GLPI displayed 03:31:10 to 03:31:27 on 24 Dec 2026. This interval reflects data entry. The dashboard showed 13 tickets, 11 solved, 2 assigned and 0 closed.

## Ticket 14 reconciliation

The Services incident has one linked workstation. The P4 targets displayed were 24 Dec 2026 at 11:40 for ownership and 27 Dec at 03:40 for resolution. Ticket 14 was solved at 03:44:06 on 24 Dec (GLPI display time). The dashboard showed 14 tickets, 12 solved, 2 assigned and 0 closed.

## Ticket 15 reconciliation

The Desktop incident has one linked workstation and a support technician assigned. GLPI displayed P4 ownership and resolution targets of 24 Dec 2026 at 11:49 and 27 Dec at 03:49 respectively. Recovery pending.

The [endpoint retest](verification.md) confirmed that Edge rendered the HTML file again. The text-file control still needs confirmation. Ticket 15 remains assigned.
