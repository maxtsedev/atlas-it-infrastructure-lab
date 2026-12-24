# Scope and acceptance criteria

[Project overview](README.md) · [Test records](tests/verification.md)

The original ATLAS V2.0 brief targets independent troubleshooting (L3). The table maps its five requirements to the implementation tasks. Completing a design task counts towards the task total only. **L3 remains open.**

| ID | Acceptance criterion | Evidence and remaining work |
| --- | --- | --- |
| M365-01 | Inventory licences, services, roles, test identities and constraints before changing the tenant. | [01–05](architecture/capabilities.md). Inventory complete. Delegated roles were proposed only. |
| M365-02 | Create accounts and groups, assign licences, verify MFA and access, transfer one user and remove leaver access. Include approval and data handover. | [06–12](runbooks/identity.md). Lab lifecycle passed. Formal HR approval and production data handover were outside the exercise. |
| M365-03 | Compare authorised and control behaviour for mailbox, Teams, SharePoint, OneDrive and a missing service plan. | [13–17](incidents/support-cases.md). Desktop sync and a confirmed Teams service denial remain open. |
| M365-04 | Plan support for a replacement MFA phone, enrol an endpoint, compare compliance states and evaluate a narrowly scoped access policy with rollback. | [18](runbooks/identity.md) and [19–22](runbooks/endpoint.md). Phone replacement was designed. Device checks and report-only evaluation passed. |
| M365-05 | Diagnose an unfamiliar incident independently, rebuild an isolated group from a sanitised baseline, restore membership and verify access for a member and a nonmember. | [23](incidents/support-cases.md) was guided. [24–25](runbooks/recovery.md) passed. A new independent incident is required. |

## Evidence rules

- **Pass** means the observed result met the stated lab check. An expected denial qualifies when the control identity is authenticated and the resource works for the intended user.
- **Design** means the requested plan exists. It carries no live execution claim.
- **Partial** identifies a missing observation. **Guided** identifies assisted diagnosis without independent credit.
- The lab used an authorised test tenant and disposable files. No customer data, live links, raw exports, recordings or authentication material are included.
- A complete independent assessment requires an unseen fault, initial hypotheses recorded before hints, a justified change, a successful retest and a regression check. The group exercise demonstrates manual reconstruction from a recorded baseline. It does not establish full backup restoration.
