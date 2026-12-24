# ADR-006 · Directory design and access boundaries

18 December 2026 · AD-01 · Assisted design. Only the DC and joined workstation are live in this diagram.

```mermaid
flowchart LR
  PC[SYD-PC007] -->|DNS, DHCP and domain sign-in| DC[SYD-DC01 · 10.77.10.10]
  DC -->|hosts| D[ad.atlas.test]
  PC -. SMB planned .-> FS[SYD-FS01]
  FS -. domain member planned .-> D
```

## Directory layout

```text
ad.atlas.test
├── Domain Controllers             existing, keep SYD-DC01 here
└── ATLAS                          planned custom OU
    ├── Employees
    │   ├── HR
    │   ├── Sales
    │   ├── Finance
    │   └── IT
    ├── Groups
    │   ├── Roles
    │   └── Resources
    ├── Workstations              move SYD-PC007 here during policy rollout
    ├── Servers                   future SYD-FS01
    ├── Admins                    separate delegated identities
    ├── ServiceAccounts
    └── Disabled                  remove access and disable before moving
```

Use department OUs for scoped administration. Store office in the office attribute so a relocation leaves the delegation boundary intact. The [fictional baseline](../scripts/employees.csv) assumes 35 SYD and 15 MEL employees. Office is planning data. The live lab runs in Sydney. Exclude lab.signin, temporary test identities, service and admin accounts from headcount.

## Role and resource mapping

Each row names a child OU of Employees, a global security group under Roles and a domain local security group under Resources. Nest each global group in the matching domain local group. Only the latter receives the departmental file grants.

| OU | Staff role | IDs | Global | Domain local | Share | Drive |
| --- | --- | --- | --- | --- | --- | --- |
| HR | HR Officer | E001–005 (5) | GG_HR | DL_HR_Modify | HR | H: |
| Sales | Sales Consultant | E006–035 (30) | GG_Sales | DL_Sales_Modify | Sales | S: |
| Finance | Accounts Officer | E036–043 (8) | GG_Finance | DL_Finance_Modify | Finance | F: |
| IT | Support Analyst | E044–050 (7) | GG_IT | DL_IT_Modify | IT | I: |

### Expected access over SMB

| User | HR | Sales | Finance | IT |
| --- | --- | --- | --- | --- |
| E001 | RW | Blocked | Blocked | Blocked |
| E017 before and E018 throughout | Blocked | RW | Blocked | Blocked |
| E017 after and E041 throughout | Blocked | Blocked | RW | Blocked |
| E044 | Blocked | Blocked | Blocked | RW |

RW tests read, create, edit and reopen. Plan share **Change** and NTFS **Modify** on the department folder, subfolders and files. Modify also permits deletion of working files. Confirm this with the data owner before rollout. Preserve administrative recovery access and SYSTEM on NTFS. Review inherited grants and remove broad employee access. Blocked means no applicable grant. Avoid explicit Deny. Test a known working path with an authorised peer before interpreting a failure.

For REQ-001 remove E017 from GG_Sales and add to GG_Finance at the effective time. Update department, title and OU. An OU move changes policy scope and delegation while group membership persists. Close existing file sessions in a controlled test and sign out and back in. Record when access actually changes. Compare E018 and E041 on the same files. Keep the initial CSV immutable. Reconcile Sales 29 and Finance 9 in a new approved roster after transfer.

### Exceptions and support

HR confirms employment changes. The receiving data owner and employee's manager must approve any extra access with reason, ticket and expiry. IT implements the narrow grant via a separate resource group, records who verified it and retests removal at expiry. No exception for E017.

IT staff have ordinary employee access. The directory owner approves separate support identities in GG_Sales_Reset under Roles. Delegate password reset only on descendant user objects of Employees/Sales. Use disposable Sales and Finance users to verify success and refusal respectively. No admin identities belong under Employees.

## Policy plan

The temporary lab deployment uses four SMB shares on SYD-DC01. The department access matrix and Sales reset delegation passed [live verification](../tests/verification.md). After SYD-FS01 joins the domain, migrate the data with its NTFS ACLs, recreate the SMB ACLs, rerun the same client access matrix, then retire the DC shares and their lab firewall rule after cutover.

| Policy | Link and target | Positive check | Excluded control |
| --- | --- | --- | --- |
| U-Department-Drives | Employees, user preferences, one Drive Maps item per row targeted to its GG group | E018 gets S: pointing to `\\SYD-FS01\Sales` | E041 gets F: and no S: |
| C-Workstation-Lock | Workstations, computer security option Interactive logon machine inactivity limit 900 seconds | SYD-PC007 locks after idle interval | SYD-DC01 outside link, compare resultant policy |

Keep default authenticated read/apply scope within each link. Select removal when a drive item stops applying and reserve the four letters for managed mappings. Verify stale drive removal after transfer. Compare gpresult, policy events and UNC access separately. Do not deploy mappings until the share exists. If using a temporary lab share, document its actual host and update test paths.

[Verification log](../tests/verification.md) · [Input checks](../tests/AD-03-roster.md)
