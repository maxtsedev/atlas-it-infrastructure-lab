# Lab architecture

[Portfolio](../README.md) · [Demonstrations](demonstrations.md)

The labs share a fictional business scenario. Each diagram shows a separate environment. Hybrid identity, automatic ticket creation and cross-site failover remain outside the verified scope.

## Windows domain

```mermaid
flowchart TD
    PC["SYD-PC007 · Windows 11"] -->|"Isolated VMware LAN"| DC["SYD-DC01 · Windows Server 2025"]
    DC --> AD["AD DS and Group Policy"]
    DC --> NET["DNS and DHCP"]
    DC --> SMB["Four departmental SMB shares"]
    AD -->|"Group membership"| ACL["Share and NTFS permissions"]
    ACL --> SMB
```

The controller temporarily hosts the shares. A direct file read tests SMB access even when drive mapping fails. [Directory design](../01-active-directory/architecture/ADR-006-directory.md) · [Network isolation](../01-active-directory/architecture/ADR-004-lan-segment.md)

## Microsoft 365

```mermaid
flowchart TD
    ID["Entra ID"] --> G["Group membership"]
    G --> S["Teams and SharePoint"]
    ID --> E["Exchange mailbox delegation"]
    VM["Windows VM"] --> I["Intune compliance"]
    I --> CA["Conditional Access"]
    CA -.->|"Report-only evaluation"| SP["SharePoint sign-in"]
```

The policy recorded a decision without blocking the sign-in. Mailbox delegation required its own user-session check. [Roles and capabilities](../02-microsoft-365/architecture/capabilities.md)

## Service desk

```mermaid
flowchart TD
    W["Windows 11 test endpoint"] -->|"Host-only network · TCP 8080"| G["GLPI"]
    subgraph U["Ubuntu VM · Docker"]
      G --> D["MySQL"]
    end
    G -->|"Manual review"| R["Ticket register"]
    R --> P["Offline PowerShell validation"]
```

Temporary NAT allowed the [Windows Update check](../03-service-desk/incidents/Q08-update.md). The endpoint then returned to host-only networking. A separate recovery guest is reserved for the [restore rehearsal](../03-service-desk/runbooks/recovery.md).
