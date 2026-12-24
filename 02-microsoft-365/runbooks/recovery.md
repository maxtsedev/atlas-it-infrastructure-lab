# Rebuilding a group and testing access

[Overview](../README.md) · [Group baseline](../evidence/group-baseline.md) · [Verification log](../tests/verification.md)

**M365-05 · REC-24 and REC-25 · Live lab · 21–22 December 2026**

## Change plan

Recover Sales membership without editing the original group. Use one blank text file owned by the operator. The only reader grant should be the recovery group. Preserve the leaver block and avoid sending invitations or access requests.

## Rebuild

1. Compare the source properties and direct membership against the manual baseline.
2. Create a separately named cloud security group with assigned membership and directory role assignment disabled. Verify zero members before restoration.
3. Restore E007 only. Reopen the record and compare the member list, owner count and role setting. The result matched the baseline. The source group remained unchanged.
4. Because the new group has a different object ID, explicitly grant Can view on the disposable file. Turn off notification and use a link restricted to people with existing access.

## Verification history

| Stage | What the test established |
| --- | --- |
| 21 Dec, permission checker | E007 had Read through the recovery group. C25 had None. An attempted session switch returned to the owner, so the preview was discarded. The temporary grant was removed and the control account was blocked and unlicensed. |
| 22 Dec, controlled retest | Reused one available seat for the temporary nonmember. Restored the single file grant. No new licence was purchased. |
| Nonmember | SharePoint identified C25 immediately before the link was opened in that tab. The item returned “You need access”. The denial page itself did not display a usable identity. No access request was sent. |
| Member | OneDrive identified E007. The identical link opened the file in Viewing mode and offered Request more access. No content was edited. |
| Revocation | The owner selected Stop sharing. The group list became empty. Opening the same link again produced a denial explicitly naming E007. |

## Closeout

The operator reblocked C25 and released its temporary licence. Availability returned to 22 of 25 seats. The file remained private, the group remained available for the lab and the leaver remained blocked.

**Lesson.** The permission checker identified the access path. Testing the link in employee sessions established the user experience. Repeating the test after withdrawal established that the grant could be removed.
