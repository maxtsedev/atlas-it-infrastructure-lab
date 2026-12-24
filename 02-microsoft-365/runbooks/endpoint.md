# Enrolment, compliance and report-only access

[Overview](../README.md) · [Test log](../tests/verification.md)

**M365-04 · 21 December 2026 · Live lab · AEDT (UTC+11)**

## 1. Verify management separately from directory join

Windows displayed a connected work account for E007. Intune initially had no matching managed device. The work account lacked the expected management information and sync controls.

1. Check the work identity under Settings → Accounts → Access work or school. Compare it with the Entra device record.
2. Check the user's Intune service plan, enrolment scope and any existing management connection. Avoid enrolling an already managed endpoint again.
3. In this lab the operator completed manual MDM enrolment on the disposable VM. Check the management connection and initiate a sync.
4. Match the device and primary user in Intune. The inventory showed a check-in at 14:15. Inspect the named compliance policy and its minimum OS setting separately.

**Follow-up incident.** A later sync returned HTTP 400 (0x80190190). A clock discrepancy was observed. There was insufficient evidence to attribute the error to it. The local sync later succeeded and the cloud check-in advanced from 14:32 to 19:23. If repeated, collect the event time, MDM diagnostic events and latest cloud check-in before changing enrolment.

## 2. Test a reversible compliance change

The pilot was limited to one VM running build 10.0.26100.1742. Record the original minimum and assignment before changing the policy. Stop if the assignment includes other devices.

| Time | Minimum OS | Observed device state |
| --- | --- | --- |
| 19:23 | 10.0.26100.0 | Compliant |
| 19:27 | 10.0.26200.0 | Not compliant |
| 19:30 | 10.0.26100.0 | Compliant again, one of one policy operations succeeded |

After each change, sync and compare the latest device check-in with the report timestamp. An early recovery check still showed the previous state. The detailed policy view also lagged. The negative observation was at device level. The restored minimum and subsequent compliant state were verified.

## 3. Evaluate a scoped access policy

At 19:34 the operator created a report-only policy targeting E007 and Office 365 SharePoint Online, requiring a compliant device. The administrator was outside scope. Under identical Windows browser inputs, What If matched one policy for E007 and zero for the administrator.

Filter Entra sign-in logs by employee and resource. Inspect both interactive and non-interactive records. Expand the hourly groups and compare Device info with Report-only on the **same event**. The relevant events were non-interactive.

| Event | Client and device evidence | Policy evaluation | Actual request |
| --- | --- | --- | --- |
| 20:42:24 | Chrome, Office Online PowerPoint host. No device ID, managed and compliant both No. | Failure | Succeeded |
| 21:04:08 | Edge, SharePoint Web Client. Device ID matched the enrolled VM, managed and compliant both Yes. | Success | Succeeded |

The earlier OS threshold exercise ended before the access policy existed. These two requests came from different clients. The first could not be attributed to a specific physical device. The result shows two live policy evaluations, with no enforced block.

**Recovery plan.** Keep the policy in report-only mode. If an unexpected target matches, pause the pilot, have the out-of-scope administrator review or disable the test policy and repeat both scope checks. No enforcement change was made.
