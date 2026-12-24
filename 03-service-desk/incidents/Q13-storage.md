# Q13 | Destination volume too small for a file copy

**SD-02 and SD-04 · 23 December 2026 · Guided Windows 11 lab · Ticket 8 · Solved**

One simulated user could not copy an 8 MiB file. The technician used a disposable 64 MiB VHD, keeping the system drive out of the capacity test. A permissions issue and insufficient free space could both prevent a write.

| Check | Evidence | Decision |
| --- | --- | --- |
| Baseline | The script required a successful copy and matching SHA256 before injecting the fault. The console reached the fault stage. | The same destination accepted the file before the reservation. |
| Failure | The test volume had 3,145,728 bytes free for 8,388,608 bytes. The copy returned Win32 error 112. | The destination was 5 MiB short. No permission change was required. |
| Repair | The script released its own temporary reservation and repeated the same copy. | The destination had 45,240,320 bytes free after the copy. |
| Retest and control | The script reported recovery after comparing source and destination hashes and checking a separate system-drive write and read. | The VHD was detached. The console showed Attached=False. |

The private console capture shows the failure, recovery and cleanup. The baseline is inferred from the script guard. A later CSV export failed because the manifest included itself. The full file inventory needs separate validation. This error did not reverse the copy or reattach the disk.

**User update** — Your test copy passed verification. Please check free space on the destination before another large transfer. If space cannot be released safely, ask support to review storage options.

The GLPI record was entered after the lab. It used low impact, medium urgency and P3 because one user was blocked. The test owner was Support E044. The ticket remains Solved pending closure. No independent or live SLA timing credit.

[Batch evidence](../tests/batch-1.md) · [Verification](../tests/verification.md)
