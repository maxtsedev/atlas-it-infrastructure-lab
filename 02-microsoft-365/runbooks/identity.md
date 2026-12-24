# Employee lifecycle and MFA support

[Overview](../README.md) · [Test log](../tests/verification.md)

**M365-02 · 21 December 2026 · Live lab**  
E006 moved from Sales to Finance. E007 stayed in Sales as a control. Both were fictional employees with ordinary accounts.

## Before the change

1. Confirm the approved department, effective time and required resources. Record the current department, group memberships, licence and access results.
2. Separate the administrator from the employee sessions. Check the account displayed in each service before testing.
3. Use the same two private site URLs for both employees. Record a sign-in challenge separately from a resource denial.

## Joiner

1. Check for duplicate usernames, set the usage location and create the employee without administrative roles.
2. Add the approved security and Microsoft 365 group memberships. Check available seats, assign Business Premium and inspect the service plans.
3. Have the employee complete first sign-in and MFA. Verify the identity and access to the assigned department. Test a restricted site as a negative control.

## Mover

1. Record the previous memberships and change the mover's department. Add the approved Finance memberships and remove obsolete Sales memberships.
2. Reopen the membership lists, then repeat the site tests as both employees. Check Teams separately.
3. If the expected sites do not match, inspect direct grants, sharing links and inherited access. Revert an incorrect membership change to the approved baseline and retest both users.

| Identity | Before transfer | After transfer |
| --- | --- | --- |
| E006 | Sales allowed, Finance denied | Sales denied, Finance allowed |
| E007 | Sales allowed, Finance denied | Sales allowed, Finance denied |

## Leaver

Block the departing user, remove the scoped Finance memberships and verify that a fresh sign-in fails. Confirm the remaining employee can still work. E006 was blocked and E007 retained Sales access. The exercise retained E006's licence and general membership. It did not measure expiry of every existing session.

For a production handover, record the authorised data recipient, retention decision, mailbox and file ownership, session handling and licence disposition before closing the ticket. No production data was transferred in this exercise.

## Replacement phone exercise

**M365-04 · MFA-18 · Design only**

A standard employee has a replacement phone and cannot approve an MFA prompt. Confirm identity through the organisation's approved process, establish whether the old handset is lost and escalate suspected compromise. Check for an approved alternative method. An authorised operator would assist with registration, test a fresh sign-in and retire obsolete methods under the recovery procedure. Record the outcome without collecting a password, verification code or QR image. No authentication method was reset in this lab.
