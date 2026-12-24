# Support cases and evidence limits

[Overview](../README.md) · [Verification log](../tests/verification.md)

These case notes cover the 21–22 December 2026 lab. A successful configuration change and a confirmed client outcome are recorded separately.

## Shared mailbox access

**M365-03 · 13 · Delegate comparison passed**

E007 opened the Helpdesk mailbox in Outlook on the web. The starting permissions were one Read and manage delegate, zero Send as grants and zero Send on behalf grants.

- An early admin action returned an access error under an employee identity. The operator switched back to the administrator and checked the original grant before retrying. No employee received an admin role.
- In the removal tests, the refreshed delegate list reached zero. E007 could still see the mailbox during the test window, including Inbox and Drafts on the second attempt. The portal warned that changes could take up to 60 minutes. The actual delay was not measured.
- The operator restored E007 as the sole delegate, verified both sending permissions remained empty and reopened the mailbox.
- On 22 December, C25 opened its own Inbox and selected Open another mailbox. Opening Helpdesk returned `BootResult: accessDenied` and `AccessDeniedException`. The specific Exchange error made the result interpretable despite a generic HTTP 500.

The nondelegate comparison passed. To measure revocation time, use an approved observation window and record fresh requests at documented intervals. No messages were sent.

## Teams membership and licensing

**M365-03 · 14 and 17 · Membership passed, service denial partial**

Each employee opened the assigned General channel. Unassigned teams were absent from the corresponding list. The departing employee lost the Finance listing. Direct denial through a channel link was not tested.

For the licence exercise, E007's product remained assigned while the individual Teams plan was deselected. The service count changed from 61 to 60. The existing client and a later new tab still displayed Sales General. Restoring the plan returned the count to 61 and the original selections were checked.

A separate launch from the control mailbox returned to E007's existing Teams profile. That result was discarded. A future test needs an isolated session with verified identity and a specific missing-service response. Do not remove group membership to simulate a licensing fault.

## OneDrive desktop folder missing

**M365-03 · 16 · Partial**

The employee could open the work OneDrive website. The operator reported no corresponding work folder in Windows File Explorer. The Edge profile's sync indicator does not establish the state of the OneDrive desktop client.

Next, verify that the desktop client is running, check its work account and local folder path, then create a disposable local file. Confirm it appears online, rename it online and verify the local name changes. Protect unsynchronised changes before any reset. No two-way result was recorded.

## Single-file access

**M365-05 · INC-23 · Guided diagnosis**

The employee belonged to the expected group but lacked Read on a separate disposable file. The investigation compared the user's service entitlement, group membership and effective file permissions. The initial result was Limited Access.

The operator granted Can view on that file to the existing group with notifications disabled. Check Permissions then showed Read through the group. After Stop sharing, the effective result was None. The file retained unique permissions. This exercise did not include an interactive file-open test.

The [separate recovery exercise](../runbooks/recovery.md) included a real file-open test. Its results do not count as an independent diagnosis for INC-23.
