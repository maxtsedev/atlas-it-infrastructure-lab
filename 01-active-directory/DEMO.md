# Active Directory demonstrations

[Project](README.md) · [Verification log](tests/verification.md) · [All demonstrations](../docs/demonstrations.md)

These guided walkthroughs use recorded observations. Open the linked records before presenting. No administrator session or live changes are required.

## 1. A missing drive with two possible causes · 5 min

Open the [policy incident](incidents/P01-INC-002.md) and the [session incident](incidents/P01-INC-007.md). Both concern E017 on SYD-PC007. Start by checking the current identity, mappings and direct Finance path before refreshing policy.

**Baseline.** The drive policy applies. Finance opens through F: and Sales access is denied.

![E017 baseline showing Finance access and Sales denial](evidence/P01-51-gpo-e017-baseline.jpg)

**Fault.** The direct Finance path still works. The policy result shows a disabled link. PASS here means that the test reproduced the expected fault.

![Disabled policy link with no F drive and a readable Finance path](evidence/P01-53-gpo-fault.jpg)

**Recovery.** The operator restored the link and refreshed user policy. F: returned and the Sales denial remained in place.

![Policy applied again and Finance read verified](evidence/P01-54-gpo-retest.jpg)

In the second case the policy already applied. Refreshing the user policy recreated a disconnected mapping. A fresh sign-in confirmed the fix. Avoid changing a domain-wide policy on the strength of one missing drive.

## 2. Employee transfer · 3 min

1. Open the [before and after matrix](README.md). Start with E017 and E018 in Sales, E041 in Finance.
2. Follow E017's change of group membership and compare reads and writes over fresh SMB sessions.
3. Check that E018 still has Sales access and E041 still has Finance access. Both controls help rule out a department-wide outage.

The approved final state keeps E017 in Finance. For a rehearsal in a disposable copy, restore the captured original memberships and repeat all three checks.

## 3. Recover a hidden drive · 4 min

Use the [restore report](runbooks/ad08-gpo-restore-report.md). Compare the Explorer icon with the proof-file read. The icon disappeared when NoDrives changed from 0 to 32 while the file stayed readable. The operator restored the test GPO from its backup, refreshed policy and signed in again. Verify the value returned to 0, the icon reappeared and the file still opened. This demonstrates one policy restore. Full domain recovery remains outside scope.
