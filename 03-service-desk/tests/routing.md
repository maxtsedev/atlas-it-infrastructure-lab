# Ticket routing tests

22 December 2026 · GLPI 12.0.3 · ATLAS Group · Super-Admin

## Group visibility and categories

Reopening all six records confirmed that Sales and Finance can be requesters and hold items. Only the four support groups appeared in the category assignment picker. They accept tickets and tasks. Group notifications, recursive membership and project management are off. Group visibility does not confer a user profile.

| Group in charge selected at creation | Categories |
| --- | --- |
| Service Desk | Outage, Software, Identity, Access, Print, Desktop, Assets, Remote |
| Endpoint Support | Update, Drivers, Performance, Services, Storage, Hardware |
| Infrastructure | Wireless, Network |
| Microsoft 365 Support | Cloud |

The category list contained all 17 names. Verify actual ownership on tickets separately.

## Priority and service levels

The Assistance settings use Low, Medium and High inputs. The saved priority grid matched [ADR 001](../architecture/ADR-001.md) in all nine cells. The lab uses a 24/7 calendar. Four active business rules evaluate priority on creation. A later reprioritisation requires a separate SLA check.

| Rule engine input | Matching rule | Time to own | Time to resolve |
| --- | --- | --- | --- |
| Very high | P1 | 15 minutes | 4 hours |
| High | P2 | 30 minutes | 8 hours |
| Medium | P3 | 4 hours | 24 hours |
| Low | P4 | 8 hours | 72 hours |
| Very low | None | Unset | Unset |
| Major | None | Unset | Unset |

Each supported input returned exactly one matching ATLAS rule and the expected pair of targets. The two out-of-range inputs returned neither target. An analyst must review any manual override outside this range. The built-in rule tester does not measure elapsed time or execute scheduled escalations.
