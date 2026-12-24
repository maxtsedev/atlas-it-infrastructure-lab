# Active Directory lab | Employee transfers and access recovery

**Guided exercises complete · 0 of 3 independent cases assessed**

[Portfolio](../README.md) · [Architecture](../docs/architecture.md) · [Demonstrations](DEMO.md) · [Cases](../docs/troubleshooting-index.md) · [Scripts](scripts/README.md)

After E017 moved from Sales to Finance, the employee could edit Finance files and could no longer read or write Sales files. Two colleagues kept their original access. I verified all three accounts from a domain-joined Windows 11 workstation using fresh SMB connections.

[Verification log](tests/verification.md) · [Eight incident reports](incidents/README.md) · [Requirements](REQUIREMENTS.md) · [Assessment rules](../ASSESSMENT.md)

## Transfer results

| Employee | Before transfer | After transfer |
| --- | --- | --- |
| E017 · Transferred employee | Sales read/write, Finance denied | Finance read/write, Sales denied |
| E018 · Sales control | Sales read/write, Finance denied | Unchanged |
| E041 · Finance control | Finance read/write, Sales denied | Unchanged |

E018 could still use the same Sales share that rejected E017. That check ruled out a share-wide outage as the reason for the denial. The [client test](scripts/Confirm-AtlasEmploymentAfter.ps1) also verified that a disabled test account could no longer connect.

## Lab and test coverage

An isolated VMware LAN connected SYD-PC007 to SYD-DC01, a Windows Server 2025 domain controller running AD DS, DNS and DHCP for ad.atlas.test. The DC hosted four temporary lab shares. A dedicated file server remains planned.

- **Provisioning.** The [PowerShell import](scripts/Import-AtlasEmployees.ps1) added 47 accounts after a three-person pilot. A second run created zero accounts and preserved all 50 object IDs and password timestamps.
- **Access control.** Four employees could work in their own shares. All 12 cross-department checks denied reads and creates. The [delegation test](scripts/Test-AtlasSalesDelegation.ps1) confirmed that a support operator could reset a Sales test account but could not reset a Finance account.
- **Troubleshooting.** A missing Finance drive had two different causes. In [INC-002](incidents/P01-INC-002.md), gpresult identified a disabled policy link. In [INC-007](incidents/P01-INC-007.md), the policy still applied and the session mapping had been disconnected. The direct network path worked in both cases.
- **Recovery.** A [GPO restore](runbooks/ad08-gpo-restore-report.md) made the hidden drive visible again. A separate [isolated rebuild](runbooks/ad08-share-rebuild-report.md) restored the Finance access model with synthetic files. Full domain recovery was outside scope.

## Scope and evidence

This personal lab used fictional employees and guided exercises. Eight incident reports and three additional guided drills are complete. Independent assessments remain open (0 of 3), so Level 3 sign-off is pending. Evidence IDs refer to privately retained captures. The [maintenance checklist](runbooks/ad08-maintenance.md) describes follow-up checks.

The scripts target specific lab machines and include deliberate fault simulations. Review their prerequisites and recovery steps before running them in an isolated copy.

## Design decisions

[ADR-001 · One AD domain across offices](architecture/ADR-001-domain-naming.md) explains why the office code appears in the controller hostname. Only the Sydney controller is planned for the initial lab.

[ADR-002 · Server and desktop naming](architecture/ADR-002-device-naming.md) follows asset 007 through a department transfer and defines what the service desk must update in GLPI.

[ADR-003 · Addressing, DNS and DHCP](architecture/ADR-003-ip-dns-dhcp.md) records the Sydney subnet, planned leases and checks for domain controller discovery.

[ADR-004 · VMware LAN Segment](architecture/ADR-004-lan-segment.md) shows the two-VM topology and how to verify which server supplied the client lease.

[ADR-005 · VM capacity and startup order](architecture/ADR-005-vm-capacity.md) defines initial allocations and the checks before running both guests.

[ADR-006 · Directory and access design](architecture/ADR-006-directory.md) maps 50 employees to OUs, role groups, resource permissions and policy targets.

[Back to ATLAS](../README.md)
