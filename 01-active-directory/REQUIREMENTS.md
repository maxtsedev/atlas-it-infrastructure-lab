# 01 · Enterprise Windows Infrastructure & Active Directory

**V2.0 · Approved scope · Target L3**  
IT Support / Systems Administration · Estimated learning time 35–50 hours

## Business question

A Sales employee moves to Finance. Can they work on day one without retaining access to Sales files?

Build the isolated [ad.atlas.test domain](architecture/ADR-001-domain-naming.md) for all 50 fictional employees. Start with SYD-DC01 and one reusable Windows 11 client, [SYD-PC007](architecture/ADR-002-device-naming.md). Keep the lab DHCP service off the home network. If SYD-DC01 hosts a temporary test share, document the compromise and the planned move to SYD-FS01. Do not join the personal host to the domain.

## Acceptance criteria

[Shared assessment rules](../ASSESSMENT.md) apply to every row. Record measured results in the [verification log](tests/verification.md).

### AD-01 · Design the directory

Map HR 5, Finance 8, Sales 30 and IT 7 to business roles, OUs, groups and GPO scope. Identify who approves exceptions. Explain why moving a user between OUs alone does not implement the access model.

**Evidence** Domain diagram, OU tree, access matrix and decision record.

### AD-02 · Establish the baseline

Build AD DS and DNS, authorise and configure lab DHCP, then join SYD-PC007. Demonstrate a valid lease, internal name resolution and domain sign-in after a restart. Verify that DHCP stays inside the isolated segment.

**Evidence** Address plan, client checks and service records.

### AD-03 · Provision and maintain users

Use PowerShell and a fictional roster to create 50 unique employee accounts. Reconcile department totals. Test one duplicate and one invalid department, then repeat the import without creating duplicates. Keep privileged and service accounts outside the count.

**Evidence** Reviewed script, input schema, validation and run summary.

### AD-04 · Control access

Trace Accounts → Global groups → Domain Local groups → Permissions (AGDLP). Document share and NTFS rights separately. For each department test allowed read/write and a denied cross-department operation. Demonstrate delegated support within its assigned OU and denial outside it.

**Evidence** Group membership chain, effective access results and delegation tests.

### AD-05 · Manage changes in employment

Complete a joiner, a Sales to Finance transfer and a leaver. Verify new access, loss of old access and an unaffected peer. Document session renewal and the point at which revocation took effect. Use a temporary joiner or reconcile headcount afterward.

**Evidence** Three change records and before/after checks.

### AD-06 · Apply policy and support Windows 11

Implement a scoped drive mapping and another user or device policy. Compare an in-scope and excluded client or user. Distinguish direct share access from automatic drive mapping. Use Group Policy results and relevant Event Viewer entries to explain a failed application.

**Evidence** GPO inventory, policy results, event timestamps and client retest.

### AD-07 · Resolve incidents

Complete the eight lab cases below with a diagnosis and before/after evidence. At least three independent attempts must start with symptoms alone. Record assistance and repeat with a fresh fault if the cause is revealed.

**Evidence** Eight reports, including three independent sign-offs.

### AD-08 · Maintain and recover

Back up a test GPO, change it, restore it and verify both settings and client behaviour. Rebuild the test share and group mapping from the runbook in a clean lab copy and retest allowed and denied access. Separately document domain recovery limitations and schedule checks for DNS, leases, events and backup freshness.

**Evidence** Maintenance checklist, rebuild and dated restore report.

## Required support cases

- P01-INC-001 · A new employee cannot sign in to the domain.
- P01-INC-002 · A policy does not apply to the intended user.
- P01-INC-003 · An authorised Finance employee cannot open the department share.
- P01-INC-004 · A workstation cannot resolve the internal domain name.
- P01-INC-005 · A client does not receive its expected network configuration.
- P01-INC-006 · An employee retains access to their former department after transfer.
- P01-INC-007 · A network drive is missing after sign-in.
- P01-INC-008 · Service behaviour changes after a configuration update. Restore the agreed baseline.

## Demonstration

Film the transfer using the same employee before and after the change, then repeat the test with an unaffected peer. Explain why a successful sign-in is insufficient evidence of correct access.

**Interview prompt** Why can someone sign in successfully but still fail to access a mapped drive?

[Project overview](README.md) · [Portfolio](../README.md)
