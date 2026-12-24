# AD-08 · GPO recovery drill · 2026-12-19

Directory support ran this guided drill in the isolated ATLAS lab on SYD-DC01 and SYD-PC007. The test GPO was linked to the Finance OU and configured with E017 as the apply principal. The DC-local backup completed at 10:34:59 UTC.

- GPO U-AD08-Explorer-Recovery
- backup reference AD08-GPO-01

| Check | Baseline | Change | Restore |
| --- | --- | --- | --- |
| NoDrives on DC | 0 | 32 selected | 0, original backup restored at 10:38:31 UTC |
| Finance F: in This PC | Visible | Hidden | Visible after policy refresh and fresh sign-in |
| Finance proof read through F: | Passed | Passed | Passed |

The operator confirmed the restored client behaviour. Evidence P01-75 through P01-79 is retained privately. Exact end-to-end recovery time was not measured. The test policy remains at baseline and the backup is stored on the DC. The share rebuild requires a separate isolated copy.

[Recovery script](../scripts/Invoke-AtlasGpoRecovery.ps1) · [Maintenance checklist](ad08-maintenance.md) · [Microsoft GPO backup and restore](https://learn.microsoft.com/windows-server/identity/ad-ds/manage/group-policy/group-policy-backup-restore)
