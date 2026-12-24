# Q05 | A Windows shortcut pointed to a missing file

**Guided Windows 11 lab · 23 December 2026 · GLPI incident 3 · Solved**

A single user could not launch Finance App from the desktop. The name represents a fictional workflow. Notepad served as the test application. A separate launch path was available, so low impact and low urgency gave P4.

## Diagnosis and repair

Notepad and Calculator worked at baseline. An initial shortcut unexpectedly opened Notepad despite an earlier missing target. Its target and SHA256 changed between inspections. The evidence did not identify what rewrote it. That attempt earned no separate fault credit.

| Guest time (AEDT) | Observation and decision |
| --- | --- |
| 16:27 | A fresh Finance App shortcut reproduced the failure. Windows proposed an unrelated executable. The operator declined the suggestion. |
| 16:28 | PowerShell confirmed the shortcut target was missing while the intended editor existed. The operator changed only TargetPath, saved the link and verified the path again. |
| 16:30 | The operator confirmed reopening the same shortcut. Notepad accepted a test line and Calculator displayed 100 in the control test. |

The missing shortcut target explained the error. Reinstalling the editor would not have corrected that path. If the wrong application opens, stop using the link and restore the approved shortcut from a known-good copy. In this disposable lab, the original missing path is recorded for replay.

## Service record

The technician entered the incident retrospectively through the GLPI web form under Software, linked computer 3 and assigned technician E044 at creation. GLPI displayed 05:32:58 for opening and 05:33:28 for the solution, without a visible time offset. Ownership and resolution targets were 8 and 72 hours. The entry interval does not measure repair time. Requester approval and closure are unverified.

**User update** — Your shortcut now opens the editor. If the issue returns, please send the exact error message.

[Verification log](../tests/verification.md) · [Queue](../tests/queue.md). Private captures PC-30D through PC-30F cover the failure, saved change, retest and service record.
