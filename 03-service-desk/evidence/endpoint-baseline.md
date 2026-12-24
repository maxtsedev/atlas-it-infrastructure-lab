# Windows 11 endpoint baseline

Captured 23 December 2026 at 11:06 AEDT on SYD-W11-03. The guest reported Windows 11 Enterprise LTSC Evaluation build 26100, 4095 MiB RAM, two logical processors and 60.93 GiB free on the system volume. Ethernet0 was up at a reported 1 Gbps.

The first inventory attempt failed with PSSecurityException. All five policy scopes were undefined and the effective policy was Restricted. The mounted script matched the host source by SHA-256. A child PowerShell process using RemoteSigned produced a JSON inventory. The original shell still reported Restricted. A private copy reconstructed from console output matched the guest file hash.

| Observation | Interpretation and follow-up |
| --- | --- |
| Spooler running, automatic. No queues returned | Establish a working print queue and verify output before the print fault exercise. |
| Windows Update running, manual. BITS stopped, manual | No update failure established. Test a real operation before changing services. |
| No device error rows | Limited to the inventory query. Hardware functionality remains untested. |
| No matching AtlasTest accounts | Verify a standard test identity and group membership before user-level exercises. |

Workstation completed Clean Baseline at 11:08:42 AEDT. A DiskLib notification reported no handle during preparation. The subsequent completion event, snapshot metadata, state file and active delta confirmed creation. A revert has not been tested. The snapshot predates the proposed test accounts. This inventory does not count as a completed ticket.

## Post-snapshot provisioning

At 11:13:24 AEDT on 23 December, the guest reported two newly created local identities for the affected user and control user. Both were enabled and directly assigned to Users. Neither was a direct member of Administrators. The learner supplied the report contents. Interactive sign-in and application launch require separate tests. Reverting to Clean Baseline removes these accounts.

**PC-29 | 23 Dec 2026, 16:15 AEDT** — The operator supplied identity checks for both interactive sessions. In the test profile, the new shortcut resolved to the existing Notepad executable. The operator confirmed successful launches of Notepad and Calculator. Only sign-in was checked in the control profile. No fault or recovery counted.
