# Support queue and endpoint checklist

[First two open tickets](first-queue.md). See individual rows for test progress. Q numbers are planning references. Enter actual GLPI IDs separately. Q03–Q14 are candidate fault tests, not predetermined diagnoses. If a fault cannot be reproduced or duplicates another cause, retain that attempt and add another unique case. Q15 must remain undisclosed. Historical cases retain their original IDs and earn no new fault credit here.

| Plan | Category | Intake | Verification or next action | Track | Status |
| --- | --- | --- | --- | --- | --- |
| Q01 | Outage | Finance cannot open shared files | Compare two users and a working department, route to Infrastructure with scope and next update | Scenario H1 | Processing (ticket 1) |
| Q02 | Software | Sales requests an approved PDF reader | Install in disposable guest, open sample PDF, attach result to 007 only as a fictional inventory exercise | Request | Processing (ticket 2) |
| Q03 | Identity | Local test user cannot sign in | Compare enabled state with peer, restore intended sign-in, confirm standard privileges | Fault | Not run |
| Q04 | Access | Local project folder refuses a write | Compare effective rights, correct test group, check unauthorised user still denied | Fault | Not run |
| Q05 | Software | Test application shortcut fails | Reopened the repaired link, entered text and checked Calculator | Fault | [Solved (ticket 3), guided](../incidents/Q05-shortcut.md) |
| Q06 | Print | No local print queues appear | Compare service state with baseline, restore and produce a PDF, check a second app | Fault | Solved (ticket 9) |
| Q07 | Print | A single test queue stalls | Compare paused and working queues, resume affected queue, verify output and empty queue | Fault | Solved (ticket 10) |
| Q08 | Update | Update check cannot complete | Record error and connectivity, compare after restoring test connectivity, check other services | Fault | Solved (ticket 11), host-only access verified |
| Q09 | Drivers | Secondary virtual adapter unavailable | Check device status, return test device to baseline, keep primary route unchanged | Fault | Solved (ticket 12), device baseline restored |
| Q10 | Performance | Unwanted app opens at sign-in | Compare startup entries, disable test entry, repeat sign-in, verify required entry | Fault | Solved (ticket 13), required reminder retained during retest, test entries cleared afterwards |
| Q11 | Services | Search misses a known indexed document | Compare service and indexed scope, restore baseline, verify a second document | Fault | Solved (ticket 14), both indexed paths restored |
| Q12 | Desktop | Wrong handler opens a training file | Compare file association and direct launch, correct user preference, check other extension | Fault | Processing (ticket 15), HTML restored in Edge, TXT retest pending |
| Q13 | Storage | Test volume refuses a file copy | Retried copy after releasing test reservation and checked the system drive | Fault | [Solved (ticket 8)](../incidents/Q13-storage.md) |
| Q14 | Desktop | Training app saves to the wrong folder | Compare preference with approved location, correct and reopen output, verify peer profile | Fault | Not run |
| Q15 | Desktop | Reserved independent Windows incident | Release symptoms only after a separate unseen fault is staged. Record learner hypotheses before intervention | Independent | Not run |
| Q16 | Software | Remove retired PDF reader | Uninstall test package, check inventory and alternative PDF viewing | Request | Not run |
| Q17 | Hardware | Laptop reports storage warning | Document symptoms and backup status, route to hardware team before replacement | Walkthrough H2 | Not run |
| Q18 | Assets | Transfer asset 007 from Sales to Finance | Verify history, same record and unaffected control per ADR | Request | [Solved (ticket 4)](batch-1.md) |
| Q19 | Wireless | Laptop cannot join office Wi-Fi | Compare SSID and airplane mode with peer, check address and gateway, distinguish VM Ethernet | Walkthrough | Not run |
| Q20 | Remote | User needs help changing display settings | Obtain consent, test refusal first, connect with permission, confirm scaling and disconnect | Request | Not run |
| Q21 | Network | Internal name lookup fails | Compare default and explicit resolver, retest by name and IP | P01-INC-004 | [Solved (ticket 5)](batch-1.md) |
| Q22 | Network | Client cannot reach local server | Compare addressing with scope and test automatic configuration | P01-INC-005 | [Solved (ticket 6)](batch-1.md) |
| Q23 | Access | Finance drive missing | Compare UNC with mapping and repeat after sign-in | P01-INC-007 | [Solved (ticket 7)](batch-1.md) |
| Q24 | Cloud | Former delegate still sees mailbox | Record permission removal and client delay separately, refer to Exchange support | M365-03 test 13 H3 | Not run |
| Q25 | Cloud | One shared file is inaccessible | Compare effective permission with entitlement, request actual open and denial checks | M365-05 INC-23 | Not run |

[Directory incident records](../../01-active-directory/incidents/README.md) · [Cloud evidence limits](../../02-microsoft-365/incidents/support-cases.md)

## Acceptance

Record GLPI ID, creation method, source ID, type, category, symptom, asset, scope, impact, urgency, priority, owner, creation, assignment and outcome times with offsets, technical notes, action, outcome, user reply, verification or accepted handoff and evidence. H1–H3 require reason, receiving owner, acceptance time, next update and user impact. A referral alone remains open. Export only reviewed rows and reconcile counts by category with GLPI. Keep originals private.

For faults preserve baseline, observed failure, initial hypotheses, discriminating test, minimal change, repeat of the original task, unaffected control, rollback and evidence links. Never classify a service status alone as a user outcome.
