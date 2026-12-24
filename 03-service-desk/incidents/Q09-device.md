# Disabled secondary adapter on Windows 11

**Ticket 12 · P4 · Guided lab · Solved**

Both adapters used the same model. The technician matched the secondary adapter by MAC address and retained its PnP instance ID before disabling it in a controlled test.

| Observation | Baseline | Fault | After re-enabling |
|---|---|---|---|
| Secondary device | Code 0 | CM_PROB_DISABLED | OK, CM_PROB_NONE |
| Secondary link | Disconnected | Disabled | Disconnected |
| Primary path to help desk | TCP 8080 passed | Passed | Passed |

The technician used Enable-PnpDevice on the recorded instance and checked Get-PnpDevice and Get-NetAdapter again. The virtual cable was intentionally disconnected throughout the exercise. Returning to that baseline confirmed device recovery. Traffic on the secondary link was not tested.

The primary adapter remained up at 1 Gbps. No driver replacement was required.
