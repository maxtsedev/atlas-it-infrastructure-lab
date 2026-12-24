# Unwanted reminder at Windows sign-in

**Ticket 13 · P4 · Guided Windows 11 lab · Solved**

A standard user saw two Notepad reminders at sign-in. One was required for daily work. Both were test documents in the user Startup folder.

| Check | First sign-in | Repeat sign-in |
|---|---|---|
| Required reminder | Open | Open |
| Extra reminder | Open | File visible on desktop, no extra window observed |

The operator closed both windows and moved only the extra document to the desktop. This preserved the file for rollback. The required reminder served as a control because it confirmed that startup processing still worked for the same user.

The exercise verified sign-in behaviour. No sign-in duration was measured. After the retest, the operator moved the remaining reminder to the desktop. The Startup folder listing showed no remaining test entries.
