# AD-03 · Baseline input checks

18 December 2026 · Assisted local PowerShell tests · No directory writes

PowerShell 7.7.0 passed all three checks. Host Windows PowerShell parsed both files without syntax errors, but Restricted execution policy blocked its runtime test. No policy change was made.

[employees.csv](../scripts/employees.csv) contains invented names. EmployeeID is the stable sign-in stem E001–E050. Derive the UPN by appending @ad.atlas.test. GivenName and Surname are required. Department selects the [OU and role group](../architecture/ADR-006-directory.md). Title must match the role. Office must be SYD or MEL. This validator is for the original intake only.

From the project directory run `.\tests\Test-RosterCases.ps1`. The [test](Test-RosterCases.ps1) checks the baseline and edits row two in separate temporary copies. The [validator](../scripts/Test-Roster.ps1) has no AD dependency.

| Input | Expected | Observed |
| --- | --- | --- |
| Baseline | 50 unique IDs and correct totals | HR 4+1, Sales 20+10, Finance 6+2, IT 5+2 (SYD+MEL). E017/E018 Sales, E041 Finance |
| Replace E002 with E001 | Reject duplicate | Duplicate EmployeeID E001 |
| Set E002 department to Unknown | Reject department | Invalid department for E002 |

The live intake and repeat passed on SYD-DC01. See the [verification log](verification.md) for directory totals and the identity checks. Use approved change records for transfers after the initial intake.
