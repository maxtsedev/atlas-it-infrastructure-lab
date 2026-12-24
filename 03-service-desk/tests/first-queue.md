# First queue exercise | 22 December 2026

Two open tickets were entered manually in GLPI 12.0.3 as Super-Admin. Both used fictional intake and included an English requester update in the description. Neither represents a completed repair, an accepted handoff or an independent diagnosis.

| Field | Q01 · Ticket 1 | Q02 · Ticket 2 |
| --- | --- | --- |
| Type and category | Incident · Outage | Request · Software |
| Requester and asset | Finance E041 · SYD-PC041 | Sales E007 · SYD-PC007 |
| Scope | Department blocked on month-end work, no workaround | One user can view PDFs in a browser |
| Impact / urgency | High / High | Low / Low |
| Calculated priority | Very high · P1 | Low · P4 |
| Opened | 22 Dec 06:39:46 | 22 Dec 06:40:11 |
| Ownership deadline | 22 Dec 06:54 | 22 Dec 14:40 |
| Resolution deadline | 22 Dec 10:39 | 25 Dec 06:40 |
| Technician | E044 | E044 |
| State at review | Processing (assigned) | Processing (assigned) |

Times are as displayed in GLPI. The interface did not show an offset. The deadlines are displayed to the minute. They are targets, not measured response or completion times. No SLA was selected manually. Both saved records had two automatic SLA assignments. Opening times were 25 seconds apart.

## Decision and handover

Handle Finance first. Confirm the symptoms with a second user before claiming a department-wide diagnosis. The incident is a scenario. No shared folder was taken offline. The Sales user has a browser workaround. Verify approval, installation and a sample document on a disposable endpoint before resolving Q02.

## Asset and identity controls

Three local identities are separate from AD and cloud accounts. E007 and E041 have Self-Service. E044 has Technician. Each has one direct department or support membership, with no manager or delegate flag. Separate login and access-denial tests are pending.

Before transfer, computer ID 1 held inventory number 007, Sales E007, Sales and Endpoint Support. Q02 supplies its pre-transfer history. Computer ID 2, SYD-PC041, is a fictional Finance control record only. Do not count it as a deployed machine. The [Finance handover and control comparison](asset-handover.md) were subsequently verified. Both field searches passed on 23 December.

## Escalation settings

Two active P1 resolution levels were read back after ticket creation. One hour before the four-hour deadline an assigned, processing ticket adds Service Desk as observer. The saved extra condition excluding New is redundant. At the deadline, an assigned, processing Outage adds Infrastructure as a technician group. These rules do not establish that an email was sent or a handoff accepted. Verify on a fresh timed ticket with a resolved control. Other priorities and ownership escalations are still pending.


## H1 follow-up | 23 December 2026, Sydney

The promised 30-minute update was missed. The public follow-up apologised, requested the exact error and last failure time without financial documents, and set the next update after a second access check. No email delivery was verified.

The reported department-wide impact and lack of workaround warrant Infrastructure review. Only E041 on the fictional PC041 was reported. The private note requests a second Finance check, an authorised control in another department, and review of share availability and server events before changing permissions. E044 retains communication ownership.

Before manual intervention, history contained six creation and assignment events with no scheduled group changes. The rules were configured after intake and the VM was suspended. A fresh timed test is required. Manual event 1070 added Infrastructure as technician group at 22 Dec 23:26 (GLPI display). The ticket remains Processing. Group acceptance, scope confirmation and recovery are outstanding.
