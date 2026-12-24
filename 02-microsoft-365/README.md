# Microsoft 365 access and endpoint management

**Core lab complete · 20 passes, 2 designs, 2 partial tests and 1 guided diagnosis · 21–22 December 2026, Sydney**

[Portfolio](../README.md) · [Architecture](../docs/architecture.md) · [Demonstrations](DEMO.md) · [Cases](../docs/troubleshooting-index.md)

When an employee moves from Sales to Finance, can they open their new team's files, and have they lost access to the old ones? I used two fictional employees in a Microsoft 365 Business Premium test tenant to check both outcomes. I also tested a Windows VM, a shared mailbox and recovery of group-based file access.

[Verification log](tests/verification.md) · [Architecture and roles](architecture/capabilities.md) · [Scope and acceptance criteria](REQUIREMENTS.md)

## Three results worth inspecting

| Business question | What happened | Evidence |
| --- | --- | --- |
| Did the transfer remove old access? | The transferred user gained Finance and lost Sales. An unchanged Sales colleague still had the opposite result. | [Identity lifecycle](runbooks/identity.md) |
| Did the device meet the access requirement? | A SharePoint request from the managed VM passed the report-only policy. A separate request with no device ID failed its evaluation. Both requests succeeded. | [Device and access tests](runbooks/endpoint.md) |
| Did the recovered group grant the intended access? | The member opened a test file in Viewing mode. The nonmember session reached an access denial. After revocation the original reader was explicitly denied. | [Recovery and rollback](runbooks/recovery.md) |

## Lab architecture

```mermaid
flowchart LR
  A[Entra ID users] --> B[Group membership]
  B --> C[Teams and SharePoint]
  A --> D[Exchange mailbox delegation]
  E[Windows VM] --> F[Intune compliance]
  F --> G[Conditional Access]
  G -. Report-only evaluation .-> H[SharePoint sign-in]
```

The directory held identities and group membership. Exchange delegation was checked separately. Intune supplied a device compliance signal for the Conditional Access evaluation. The diagram shows the tested relationships only.

## How to review the project

1. Follow the [department transfer](runbooks/identity.md) and compare the two users before and after the change.
2. Read the [support cases](incidents/support-cases.md) for a mailbox denial, a Teams licence change, a missing sync folder and an assisted file-access diagnosis.
3. Compare the [group baseline](evidence/group-baseline.md) with the [restored group](runbooks/recovery.md). The group received a new object ID, so the test included a separate file permission check.
4. Check the [25 test records](tests/verification.md) for outcomes, exceptions and cleanup.

## Scope and limits

This was a guided personal lab with AI assistance for portal operations, verification and documentation. I set up the VM, completed employee sign-ins and triggered device syncs. The published evidence consists of sanitised observations. Employee codes replace names and live identifiers.

**22 of 25 tasks met their stated scope**, including two design tasks. Desktop OneDrive sync and Teams service denial remain partially tested. The file-access incident was guided, so independent troubleshooting remains unassessed. The lab did not enforce Conditional Access, perform a live MFA reset or restore a production backup.

## What changed my approach

A saved setting and a working application answer different questions. Removing mailbox delegation changed the administrator's view immediately in the test window, but the existing user could still open the mailbox. An authenticated nondelegate later received a specific Exchange access error. That proved the access boundary while leaving the original revocation delay unresolved.
