# Troubleshooting cases

[Portfolio](../README.md) · [Demonstrations](demonstrations.md)

All cases below were guided. Each link opens the investigation or its evidence. Historical cases entered into GLPI receive no additional fault credit.

## Windows domain

| Symptom | Decisive check |
| --- | --- |
| [New starter cannot sign in](../01-active-directory/incidents/P01-INC-001.md) | Check account enablement before resetting a password. |
| [Missing drive](../01-active-directory/incidents/P01-INC-002.md) | The direct path worked and policy filtering showed a disabled link. |
| [Finance access denied](../01-active-directory/incidents/P01-INC-003.md) | Compare department membership with the required access group. |
| [Internal name fails](../01-active-directory/incidents/P01-INC-004.md) | Test name resolution separately from address reachability. |
| [Unexpected client address](../01-active-directory/incidents/P01-INC-005.md) | Compare automatic addressing with the client configuration. |
| [Sales access retained](../01-active-directory/incidents/P01-INC-006.md) | Retest the old share with a fresh connection after the transfer. |
| [Drive disconnected](../01-active-directory/incidents/P01-INC-007.md) | The policy applied and a refresh restored the mapping. |
| [Drive hidden in Explorer](../01-active-directory/incidents/P01-INC-008.md) | A proof file remained readable during the policy change. |

## Microsoft 365

| Symptom | Evidence and limits |
| --- | --- |
| [Mailbox still opens](../02-microsoft-365/incidents/support-cases.md) | A nondelegate received a denial. Revocation timing for the original session remains unresolved. |
| [Unexpected access decision](../02-microsoft-365/runbooks/endpoint.md) | Compare sign-in success with the report-only policy result. |
| [Group rebuilt](../02-microsoft-365/runbooks/recovery.md) | Verify member access, nonmember denial and revocation on the same link. |
| [Teams and OneDrive](../02-microsoft-365/tests/verification.md) | Licence denial and two-way desktop sync remain partial. |

## Windows support

| GLPI ticket | Diagnostic check |
| --- | --- |
| [3](../03-service-desk/incidents/Q05-shortcut.md) | Compare the shortcut with the application itself. |
| [8](../03-service-desk/incidents/Q13-storage.md) | Verify the retry by hash and check the system volume. |
| [9 and 10](../03-service-desk/incidents/Q06-Q07-printing.md) | Compare a stopped spooler with one paused queue. |
| [11](../03-service-desk/incidents/Q08-update.md) | Check the gateway, public DNS and local help desk separately. |
| [12](../03-service-desk/incidents/Q09-device.md) | Match the secondary adapter before re-enabling it. |
| [13](../03-service-desk/incidents/Q10-startup.md) | Check the required reminder after a second sign-in. |
| [14](../03-service-desk/incidents/Q11-search.md) | Compare file presence with index coverage. |

[View the full register](../03-service-desk/evidence/tickets-reviewed.csv) for open requests, historical entries and current solution states.
