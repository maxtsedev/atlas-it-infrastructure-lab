# Service desk demonstrations

[Project](README.md) · [Verification log](tests/verification.md) · [All demonstrations](../docs/demonstrations.md)

These guided walkthroughs use recorded observations. Open the linked records before presenting. No administrator session or live changes are required.

## 1. Prioritise two requests · 3 min

Open the [priority decision](architecture/ADR-001.md) and [first two tickets](tests/first-queue.md). Compare a department outage with a single software request. From the repository root, run `./03-service-desk/scripts/Test-Triage.ps1`. Check the P1 ownership target of 15 minutes against the P4 target of eight hours. Compare both with the live queue record. These are targets. The simulation makes no GLPI changes and does not measure actual response time.

## 2. Decide whether to restart printing · 5 min

Use [tickets 9 and 10](incidents/Q06-Q07-printing.md). Begin with two temporary working queues. When neither queue appeared, starting the stopped spooler restored both. In the other case, queue B still produced a PDF while A held job 5. Resuming A released the original job. Check that both queues drained and the service stayed up. The lab removed the temporary queues and ports. Advise the user to check output before resubmitting.

## 3. Recover a missing search result · 4 min

Open [ticket 14](incidents/Q11-search.md). Two desktop files initially appeared in the index. One moved to excluded Local AppData. It still existed by path while only the control remained searchable. Moving it back restored both results.

![Test desktop with both file paths in SystemIndex and Windows Search running](evidence/Q11-06-index-restored.jpg)

Compare both paths and file sizes with the baseline. The files use Q10 names because the search exercise reused the earlier fixtures. The image shows a fictional Windows test account. The ticket is solved. Requester closure remains unverified.
