# FW04-G01 — Staff portal inaccessible

**Mode:** Live lab, AI-assisted controlled fault injection. **Impact:** one simulated Staff user, App TCP 8080. **Priority:** P3 lab exercise. **Owner:** Network Operations. **Window:** 29 December 2026 11:24:04–11:24:30 AEDT.

## Investigation

| Phase | Hypothesis | Observation | Decision |
|---|---|---|---|
| Baseline | App and path operational | Server local HTTP marker and listener; Staff route via 10.84.16.1; S1 marker and exit 0 | Working baseline |
| Fault | Missing specific ingress pass | Exact S1 pass disabled in validated model; filter reload OK; targeted state kill matched zero states; App local marker still works | No broad rule added |
| Failure | Rule missing, not server or route | Staff retained correct route and curl exit 28 | Confirmed by controlled configuration intervention; fresh log correlation subsequently verified |
| Repair | Restore only the original rule | Re-enabled exact S1, filter reload OK, verified model | No broader access |
| Retest | App available and management isolated | S1 marker and exit 0; fresh PF S1 rule counter 10 packets, state; S2 GUI HTTPS exit 28 | Client tests passed |

The initial filter log query returned older records rather than the current fault transaction. Those entries are not counted as current fault evidence. B99 retrieved the current dated log rather than the stale latest.log link: five Staff-to-App default-block SYN records (source port 33062, destination TCP 8080, 00:05:09–13 UTC); restored S1 pass source port 42360 and S2 HTTPS block source port 36378. The root cause is known because this was a guided, deliberately injected fault, not an unseen diagnosis.

## Recovery and handover

A digest-verified root-only pre-change configuration copy preceded the S1 disablement. The script restored the original rule and had a finally-block rollback guard. Test was completed in 26 seconds including VM staging; the precise service outage duration is not separately measured. Repeat service probe and negative control after policy updates. Escalate unexpected allow or inability to restore to the network owner.

Private evidence: B98 raw host/SSH transcripts. Independent assessment pending.

