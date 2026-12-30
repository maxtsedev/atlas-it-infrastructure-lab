# ATLAS | IT support and infrastructure lab

ATLAS documents six hands-on labs in IT support, network engineering and monitoring. The labs combine Windows and Linux virtual machines, a Microsoft 365 test tenant and a separate Cisco Packet Tracer simulation. Project 07 will connect the results through four business scenarios.

[Compare the screenshots](01-active-directory/DEMO.md) · [Browse support cases](docs/troubleshooting-index.md) · [Explore the architecture](docs/architecture.md) · [Choose a demonstration](docs/demonstrations.md)

## Project status

ATLAS Group is a fictional organisation with 50 employees across Sydney and Melbourne. The roster covers HR (5), Finance (8), Sales (30) and IT (7). Separate test and service accounts sit outside that count. These are guided personal labs with AI assistance. The results describe lab exercises only.

| Project | Progress | Evidence or next milestone |
| --- | --- | --- |
| [01 · Active Directory](01-active-directory/README.md) | Guided exercises complete | [50 accounts, repeat import and eight incidents](01-active-directory/tests/verification.md). Three independent cases remain. |
| [02 · Microsoft 365](02-microsoft-365/README.md) | Core lab complete | [25 records](02-microsoft-365/tests/verification.md) covering 20 passes, two designs, two partial tests and one guided diagnosis. |
| [03 · Service desk](03-service-desk/README.md) | In progress | [15 tickets](03-service-desk/evidence/tickets-reviewed.csv), 12 solved, three assigned, zero closed. Eight guided faults verified. |
| [04 · Network design](04-network-design/README.md) | Packet Tracer tests verified | [Failover, wireless isolation and router recovery](04-network-design/tests/verification.md). Three guided incidents documented. Independent assessment pending. |
| [05 · Firewall and VPN](05-firewall-vpn/README.md) | Live lab verified with AI assistance | [Ten zone checks, three translations and VPN recovery](05-firewall-vpn/runbooks/FW05-recovery-results.md). Independent diagnosis and recording pending. |
| [06 · Network operations](06-network-operations/README.md) | Assisted implementation verified | [Seven alarm cycles and three linked GLPI incidents](06-network-operations/tests/verification.md). Verified packet analysis, automation and scoped configuration recovery. Independent L3 and recorded demonstration pending. |
| [07 · Integrated infrastructure](07-atlas/README.md) | Planned | Onboard an employee, restore Finance access, expand the Melbourne branch and roll back a failed change. |

## Lab technologies

| Area | Tools and services |
| --- | --- |
| Directory and access | VMware Workstation, Windows Server 2025, AD DS, DNS, DHCP, Group Policy, SMB and NTFS |
| Cloud and endpoint management | Microsoft 365 Business Premium, Entra ID, Exchange Online, Teams, SharePoint, OneDrive and Intune |
| Support operations | Windows 11, GLPI, Ubuntu Server, Docker, MySQL and PowerShell |
| Network design | Cisco Packet Tracer, VLANs, STP, EtherChannel, OSPF, DHCP relay, NAT and ACLs |
| Monitoring and incident response | Zabbix, SNMPv3, syslog, Wireshark and GLPI |
| Network security | OPNsense, OpenVPN, PF, isolated VMware LAN segments and host-only SSH |

## Investigations and recovery tests

- **Missing network drive.** The same symptom came from a [disabled Group Policy link](01-active-directory/incidents/P01-INC-002.md) and a [disconnected mapping](01-active-directory/incidents/P01-INC-007.md). Direct file access worked in both cases.
- **Network resilience.** [Review the simulated link failure and router replacement](04-network-design/tests/verification.md) to see which services recovered.
- **Firewall recovery.** [Follow the rebuild](05-firewall-vpn/DEMO.md) and check which connections remained blocked after the restore.
- **Monitoring gaps.** [Compare client DNS results with collector data](06-network-operations/README.md) to distinguish a service failure from lost telemetry.
- **Access after a transfer.** [Compare three employees](01-active-directory/README.md) to see why a denial for one user can be a successful outcome.
- **Conditional Access.** [Compare two successful sign-ins](02-microsoft-365/runbooks/endpoint.md) with opposite report-only evaluations in Entra ID.
- **Windows printing.** [Compare two print queues](03-service-desk/incidents/Q06-Q07-printing.md) before deciding whether a service restart is justified.

## Reproduce the offline checks

Run the following from the repository root in PowerShell 7 with Git installed. The validator checks the publication list, PowerShell syntax, local Markdown links, employee roster, priority matrix and ticket register.

```powershell
./tools/Validate-Portfolio.ps1
```

The [AD scripts](01-active-directory/scripts/README.md) include deliberate faults and account changes. Use the [service desk checks](03-service-desk/scripts/README.md) to inspect the local register without connecting to GLPI.

[Assessment criteria](ASSESSMENT.md) · [Reporting templates](templates/README.md) · [Automated checks](.github/workflows/validate.yml)

Independent troubleshooting and recovery claims require separate evidence. Raw exports and recordings stay private. Selected captures use fictional lab identities.
