# Microsoft 365 demonstrations

[Project](README.md) · [Verification log](tests/verification.md) · [All demonstrations](../docs/demonstrations.md)

These guided walkthroughs use recorded observations. Open the linked records before presenting. No administrator session or live changes are required.

## 1. Conditional Access · 4 min

Use the [endpoint record](runbooks/endpoint.md) with the policy in report-only mode. Start with the enrolled VM and identify the compliance result. Compare its SharePoint event with the event that had no device ID. The first passed the policy evaluation and the second failed. Both sign-ins succeeded because the policy only reported the outcome. Leave enforcement unchanged. No blocked sign-in was demonstrated.

## 2. Employee transfer · 3 min

Open the [identity runbook](runbooks/identity.md). E006 and E007 started in Sales. Compare the same two resources in separate employee sessions after E006 transferred. E006 gained Finance access and lost Sales access. E007 retained Sales access and could not open Finance. Confirm the active identity before interpreting a denial. The lab retained the approved transfer. For a temporary rehearsal, restore the recorded memberships and retest both users.

## 3. Rebuilt group and file access · 5 min

1. Compare the [group baseline](evidence/group-baseline.md) with the [recovery record](runbooks/recovery.md). A matching group name did not establish that the original permission survived.
2. Follow the read-only grant on one test file. Member E007 opened it in Viewing mode. Nonmember C25 received an access prompt. The identity check for C25 occurred immediately before opening the link.
3. Check the same link after sharing stopped. E007 was denied. The temporary account was blocked again and its licence released.

This was a controlled rebuild. The record does not establish backup recovery. Keep tenant URLs, user sessions and account identifiers private.
