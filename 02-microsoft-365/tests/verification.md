# Verification log

[Overview](../README.md) · [Acceptance criteria](../REQUIREMENTS.md)

**21–22 December 2026 · Sydney · AEDT (UTC+11)**  
Microsoft 365 Business Premium lab, web administration and a Windows VM running build 10.0.26100.1742. Results are sanitised summaries of the attempts. Times are included where recorded. No screenshots or raw tenant exports are required to read this log.

| Outcome | Count | Interpretation |
| --- | ---: | --- |
| Pass | 20 | Observed within the stated lab scope |
| Design | 2 | Requested design completed, live operation untested |
| Partial | 2 | An expected client result is missing |
| Guided | 1 | Assisted exercise, independent assessment pending |

## M365-01 · Inventory

[Environment, service dependencies and proposed roles](../architecture/capabilities.md)

| ID | Check | Expected and observed | Result |
| --- | --- | --- | --- |
| 01 | Subscription | Active product with capacity. Initially 1 of 25 seats assigned. | Pass |
| 02 | Tenant | Correct organisation and healthy default domain confirmed. | Pass |
| 03 | Entitlements | Reviewed individual service plans and recorded provisioning limits. | Pass |
| 04 | Roles | Mapped responsibilities to proposed roles. No delegated role trial. | Design |
| 05 | Capability register | Recorded each service, actor, check and limitation. | Pass |

## M365-02 · Identity

[Identity procedure and access matrix](../runbooks/identity.md)

| ID | Check | Expected and observed | Result |
| --- | --- | --- | --- |
| 06 | Provision users | Two ordinary employee accounts created. | Pass |
| 07 | Group setup | Sales and Finance security groups and private Teams-backed groups verified. | Pass |
| 08 | Assign licences | Both employee records showed Business Premium. | Pass |
| 09 | First sign-in | Both employees completed MFA sign-in to the Azure portal. | Pass |
| 10 | Joiner | Both employees opened Sales and were denied Finance. | Pass |
| 11 | Mover | E006 gained Finance and lost Sales. E007 retained Sales only. | Pass |
| 12 | Leaver | E006 lost Finance membership and fresh sign-in failed. E007 retained access. | Pass |

## M365-03 · Collaboration

[Attempts, errors and retests](../incidents/support-cases.md)

| ID | Check | Expected and observed | Result |
| --- | --- | --- | --- |
| 13 | Shared mailbox | E007 opened Helpdesk. C25 could open its own Inbox but was denied Helpdesk. E007 revocation timing unresolved. | Pass |
| 14 | Teams membership | Assigned General channels opened. Unassigned teams absent from lists. | Pass |
| 15 | Private sites | Same two sites tested before and after the move. Results matched the access matrix. | Pass |
| 16 | Desktop sync | Web access confirmed. Missing work folder prevented two-way verification. | Partial |
| 17 | Missing Teams service | Plan changed and restored. No confirmed missing-licence error in the intended user session. | Partial |

## M365-04 · Device and access controls

[Phone replacement plan](../runbooks/identity.md) · [Device timeline and policy results](../runbooks/endpoint.md)

| ID | Check | Expected and observed | Result |
| --- | --- | --- | --- |
| 18 | MFA replacement | Documented identity checks, escalation and re-registration. No live reset. | Design |
| 19 | Enrolment | E007 and the VM appeared in Intune with a fresh check-in after initial absence. | Pass |
| 20 | Compliance policy | Pilot policy and minimum OS setting reported compliant. | Pass |
| 21 | Change and rollback | Device went from compliant to noncompliant and back after the threshold was restored. | Pass |
| 22 | Conditional Access | Scope matched E007 only in the two-user simulation. Live report-only outcomes included success and failure. No enforcement. | Pass |

## M365-05 · Troubleshooting and recovery

[Guided case](../incidents/support-cases.md) · [Baseline](../evidence/group-baseline.md) · [Retests and cleanup](../runbooks/recovery.md)

| ID | Check | Expected and observed | Result |
| --- | --- | --- | --- |
| 23 | Independent diagnosis | Assisted file permission check moved from Limited Access to Read to None. Independent exercise outstanding. | Guided |
| 24 | Group recovery | Separate group restored with one intended member and source unchanged. | Pass |
| 25 | Member and nonmember | C25 session denied, E007 viewed the file, then E007 denied after revocation. Temporary seat released. | Pass |

## Remaining work

1. Verify the OneDrive desktop account and demonstrate a local upload and a web rename in both views.
2. Repeat the missing-service test in a separate authenticated Teams session and record the exact response.
3. Diagnose an unseen fault independently, document hypotheses before changes and verify recovery against an unchanged control.
