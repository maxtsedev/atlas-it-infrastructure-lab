# Incident queue | In progress

Use a fresh baseline copy for each case. Record one [incident](../../templates/incident.md) per case. Preserve initial symptoms, scope, hypotheses before changes, failed checks, correction, retest, regression and elapsed time. Link each report in the verification log.

- [NET-INC-01](NET-INC-01.md) guided (recovery and post-recovery regression observed; no fault-active peer test). Move A1 Fa0/1 from VLAN 10 to 20 and renew PC-S. Compare VLAN, lease and portal access to PC-T. Restore VLAN 10, renew and repeat portal plus management denial.
- [NET-INC-02](NET-INC-02.md) guided (resolved and verified). Shut B1 Fa0/1. Compare PC-M link state with an unaffected branch laptop and WAN adjacency. Restore with no shutdown. Recheck lease, SRV by address and name, and outside access.
- [NET-INC-03](NET-INC-03.md) guided (fault reproduced and AI-assisted repair verified; independent diagnosis still required). A facilitator prepared a different unseen change in a disposable copy and confirmed the symptom before handoff. Disclose symptoms, impact and constraints only. Collect the analyst's initial hypotheses and unassisted transcript before revealing the cause. If helped, label guided and reset with a new fault. Confirm routing coverage across the three cases before claiming NET-05.

A down interface can prevent any IP test. With link up, check lease, gateway and next hops before DNS. A successful HTTP request by IP with a failed name lookup narrows scope to resolution. Use a known working control and the same application protocol.
