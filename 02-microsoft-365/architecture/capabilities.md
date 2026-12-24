# Service inventory and access design

[Overview](../README.md) · [Verification](../tests/verification.md)

## Environment and actors

The lab used an Australian Microsoft 365 Business Premium test tenant with 25 seats. After the temporary account was blocked and its licence removed, 22 seats were available. The Windows guest ran on VMware Workstation with 2 virtual processors, 6 GB RAM, an 80 GB virtual disk and NAT networking.

| Code | Function | Final observed state |
| --- | --- | --- |
| Operator | Existing administrator and owner of the disposable file | Separate from employee tests |
| E006 | Sales starter, Finance mover and leaver | Sign-in blocked, Finance memberships removed, licence retained |
| E007 | Unchanged Sales user and primary VM user | Active, original Teams plan and mailbox delegation restored |
| C25 | Ordinary, temporary nonmember | Sign-in blocked again and temporary licence released |

## Capability register

The existing Global Administrator performed authorised configuration work. The role candidates below are a proposed division of duties. Their effective privileges were not tested.

| Service | Entitlement or dependency | Proposed operator | Validation and limit |
| --- | --- | --- | --- |
| Microsoft 365 admin centre | Active subscription and available seats | License Administrator | Compared assigned products, service selections and remaining seats. |
| Entra ID | Directory identities and MFA | User Administrator | Verified employee sign-in, transfer and leaver block. MFA replacement was designed separately. |
| Exchange Online | Exchange Online Plan 1 and mailbox delegation | Exchange Administrator | Delegate opened the shared mailbox. Nondelegate received an access error. |
| Teams | Teams service plan and team membership | Team owner for membership, License Administrator for service assignment | General channels opened. Missing-service denial remains unverified. |
| SharePoint | SharePoint Online Plan 1 and resource permissions | Site owner | Compared private sites, checked effective access and retested a single file. |
| OneDrive | Provisioned work storage and Windows sync client | Employee with support | Web access verified. Desktop work folder was missing. |
| Intune | Intune Plan 1 and enrolment scope | Intune Administrator | Verified a managed device, check-in and reversible OS compliance test. |
| Conditional Access | Entra ID P1 and device compliance signal | Conditional Access Administrator | Compared What If scope and two report-only sign-in results. |

## Design choices

| Choice | Reason and trade-off | How it was checked |
| --- | --- | --- |
| Keep E007 in Sales during the transfer | An unchanged user helps distinguish a site outage from a permissions change. A two-user test cannot represent every access path. | Both users opened the same private sites. |
| Build a separate recovery group | The original group stays intact. The replacement has a new identity, so assignments need separate verification. | Compared the recorded membership and tested one disposable file. |
| Apply the compliance rule to a single pilot device | A reversible version threshold confines disruption to one VM. The result covers one build only. | Recorded the original minimum, the negative state and recovery. |
| Use report-only evaluation | Observe potential impact without blocking employees. Enforcement remains untested. | Compared policy scope and actual sign-in evaluations. |

## Proposed operational checks

| Owner | Frequency | Trigger and response |
| --- | --- | --- |
| Service desk | Each personnel change | Unexpected access or missing entitlement. Confirm identity and escalate unresolved differences to the service owner. |
| Endpoint administrator | Daily during a pilot | Missing check-in after a manual sync or unexpected noncompliance. Compare timestamps, assignment and per-setting status before extending the rollout. |
| Identity administrator | Before any enforcement change | Unexpected report-only failures or administrator inclusion. Keep enforcement off and review scope. |
| Lab operator | At the end of each exercise | Temporary grant, active control or missing seat. Revoke the test grant, block the control and reconcile licences. |
