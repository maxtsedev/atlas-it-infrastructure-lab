# AD-08 · Finance share rebuild · 2026-12-19 UTC

Directory support rebuilt the Finance test resource using offline copies AD08-COPY-SYD-DC01 and AD08-COPY-SYD-PC007 on ATLAS-AD08-RECOVERY. The host verified a different LAN Segment ID from ATLAS-SYD-LAB. Both copies use the original guest names within the recovery segment.

| UTC | Check | Result |
| --- | --- | --- |
| 21:32:53 | Server readiness and resource creation | Internal DNS and active DHCP scope verified. Finance-Rebuild created with a new protected folder and proof file. |
| 21:32:53 | Group nesting and ACLs | GG_Finance nested into DL_FinanceRebuild_Modify. E017 included and E018 excluded. Domain-local group has SMB Change and NTFS Modify. |
| 21:35:20 | Client prerequisites | DHCP address 10.77.10.100 from 10.77.10.10 and DC name resolution verified. |
| 21:35 onward | Positive and negative controls | Separate SMB sessions. E017 read the proof and created, edited, reopened and removed its temporary file. E018 could authenticate but the Finance proof read returned Access Denied (5). |

Evidence P01-80 and P01-81 is retained privately. The exercise rebuilt the resource and authorization from the runbook using synthetic data. The timestamps identify verification stages. Exact recovery duration and full AD DS disaster recovery were outside this exercise.

[Rebuild script](../scripts/New-AtlasFinanceRecoveryShare.ps1) · [Client check](../scripts/Test-AtlasFinanceRecoveryShare.ps1) · [Maintenance checklist](ad08-maintenance.md) · [Dated GPO restore report](ad08-gpo-restore-report.md)
