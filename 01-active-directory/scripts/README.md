# Active Directory PowerShell catalogue

[Project](../README.md) · [Walkthroughs](../DEMO.md) · [Maintenance](../runbooks/ad08-maintenance.md)

## Offline entry point

From the repository root run `./01-active-directory/tests/Test-RosterCases.ps1` in PowerShell 7. It validates [employees.csv](employees.csv), tests duplicate IDs and invalid departments in a temporary copy, then removes that copy.

## Lab operations

The table is a reference, not an execution sequence. Use isolated lab VMs with console access. Read the host, identity, module and state checks in each file before use. Confirm recovery steps and preserve the baseline before staging a fault. Even validation scripts can write files or reset test passwords.

DC01 means SYD-DC01. PC007 means SYD-PC007. Recovery copies reuse the guest names. Confirm the VMware segment separately. The INC-001 manager compares the directory object's fingerprint with the original exercise. A recreated identity fails the check. Stop on a mismatch.

| Script | Host | Purpose | Effect |
| --- | --- | --- | --- |
| [Confirm-AtlasEmploymentAfter](Confirm-AtlasEmploymentAfter.ps1) | PC007 | Verify access after the transfer and test the disabled identity. | SMB session tests |
| [Import-AtlasEmployees](Import-AtlasEmployees.ps1) | DC01 | Import the validated roster and check existing accounts. | Account creation |
| [Invoke-AtlasConnectivityDrills](Invoke-AtlasConnectivityDrills.ps1) | PC007 | Reproduce adapter and SMB faults on the recovery copy. | Network changes |
| [Invoke-AtlasGpoRecovery](Invoke-AtlasGpoRecovery.ps1) | DC01 | Back up, change and restore the Explorer test policy. | Policy changes |
| [Invoke-AtlasIncident004](Invoke-AtlasIncident004.ps1) | PC007 | Reproduce internal DNS resolution failure. | DNS changes |
| [Invoke-AtlasIncident005](Invoke-AtlasIncident005.ps1) | PC007 | Exercise loss of automatic address configuration. | IP changes |
| [Invoke-AtlasIncident006](Invoke-AtlasIncident006.ps1) | DC01 | Stage and restore former department access. | Group changes |
| [Invoke-AtlasIncident007](Invoke-AtlasIncident007.ps1) | PC007 | Disconnect and retest the Finance mapping. | Session changes |
| [Invoke-AtlasTransferLeaver](Invoke-AtlasTransferLeaver.ps1) | DC01 | Transfer an employee and retire the leaver. | Account changes |
| [Manage-AtlasIncident001](Manage-AtlasIncident001.ps1) | DC01 | Inspect, enable or retire the pinned test account. | Account changes |
| [Manage-AtlasIncident003](Manage-AtlasIncident003.ps1) | DC01 | Check, stage or restore Finance membership. | Group changes |
| [New-AtlasDrivePolicy](New-AtlasDrivePolicy.ps1) | DC01 | Create department drive mappings. | Policy changes |
| [New-AtlasFinanceRecoveryShare](New-AtlasFinanceRecoveryShare.ps1) | DC01 | Rebuild the test share on the isolated recovery copy. | Files and ACLs |
| [New-AtlasJoiner](New-AtlasJoiner.ps1) | DC01 | Provision the joiner identity. | Account creation |
| [New-AtlasPilot](New-AtlasPilot.ps1) | DC01 | Create pilot identities before bulk import. | Account creation |
| [New-AtlasStructure](New-AtlasStructure.ps1) | DC01 | Build the OU and group structure. | Directory changes |
| [New-AtlasWorkstationLockPolicy](New-AtlasWorkstationLockPolicy.ps1) | DC01 | Configure the workstation inactivity limit. | Policy changes |
| [Read-AtlasPolicyEvents](Read-AtlasPolicyEvents.ps1) | PC007 | Inspect Group Policy operational events. | Read only |
| [Set-AtlasDepartmentShares](Set-AtlasDepartmentShares.ps1) | DC01 | Configure departmental shares and permissions. | Files and ACLs |
| [Set-AtlasDrivePolicyLink](Set-AtlasDrivePolicyLink.ps1) | DC01 | Disable or restore the drive policy link. | Policy changes |
| [Start-AtlasIncident001](Start-AtlasIncident001.ps1) | DC01 | Create the disabled sign-in fixture. | Account creation |
| [Test-AtlasDepartmentShares](Test-AtlasDepartmentShares.ps1) | PC007 | Exercise permitted and denied file operations. | SMB writes |
| [Test-AtlasDrivePolicy](Test-AtlasDrivePolicy.ps1) | PC007 | Refresh policy and check mappings and direct paths. | Policy refresh |
| [Test-AtlasEmploymentAccess](Test-AtlasEmploymentAccess.ps1) | PC007 | Exercise access before and after employment changes. | SMB tests |
| [Test-AtlasFinanceRecoveryShare](Test-AtlasFinanceRecoveryShare.ps1) | PC007 | Check recovery permissions on the isolated copy. | SMB tests |
| [Test-AtlasFinanceShortcutIncident](Test-AtlasFinanceShortcutIncident.ps1) | PC007 | Reproduce a broken shortcut on the isolated copy. | Shortcut changes |
| [Test-AtlasIncident003](Test-AtlasIncident003.ps1) | PC007 | Compare Finance access across the membership fault. | SMB tests |
| [Test-AtlasIncident006](Test-AtlasIncident006.ps1) | PC007 | Check both departmental paths during the transfer drill. | SMB tests |
| [Test-AtlasSalesDelegation](Test-AtlasSalesDelegation.ps1) | DC01 | Test delegated resets against Sales and Finance identities. | Password changes |
| [Test-Roster](Test-Roster.ps1) | Offline | Check 50 fictional employees and department totals. | Offline read only |
