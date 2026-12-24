# Service desk offline checks

[Project](../README.md) · [Routing evidence](../tests/routing.md) · [Reviewed register](../evidence/tickets-reviewed.csv)

From the repository root, run these commands in PowerShell 7. Neither requires a GLPI session.

```powershell
./03-service-desk/scripts/Test-Triage.ps1
./03-service-desk/scripts/Test-Queue.ps1
```

- [Test-Triage](Test-Triage.ps1) checks nine priority combinations, rejects invalid impact and compares P1 and P4 deadlines with a fixed start time. The simulated deadlines do not measure service performance.
- [Test-Queue](Test-Queue.ps1) checks uniqueness, required fields, solution order and fault credit. Use `-Path` with a local CSV of the same schema to validate another reviewed register. GLPI display times have no explicit offset. A solved entry still needs closure evidence.

Investigate the cited row or priority rule on failure. Compare it with the [reconciliation notes](../tests/batch-1.md) before changing the register.
