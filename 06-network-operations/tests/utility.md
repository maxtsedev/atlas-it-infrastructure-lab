# NOC-05 | Synthetic health check

Run [Test-NocHealth.ps1](../scripts/Test-NocHealth.ps1) with PowerShell 7 from the scripts directory. The [utility](../scripts/Get-NocHealth.ps1) takes a fresh known-answer result and the age of the last successful telemetry sample in seconds. Blank means unavailable. The default cutoff is three 60-second intervals.

```powershell
./Test-NocHealth.ps1
./Get-NocHealth.ps1 -Client Correct -AgeSeconds 180
```

27 December 2026, 00:17:54 +11:00 | PowerShell 7.7.0 | AI-assisted, offline. The test also asserts that every non-healthy result requires review.

| Client | Age (s) | Expected | Actual |
|---|---:|---|---|
| Correct | 30 | Fresh / Healthy | Fresh / Healthy |
| Failed | 10 | Fresh / ClientImpact | Fresh / ClientImpact |
| Unknown |  | Missing / Unconfirmed | Missing / Unconfirmed |
| Correct |  | Missing / VisibilityGap | Missing / VisibilityGap |
| Correct | 179 | Fresh / Healthy | Fresh / Healthy |
| Correct | 180 | Stale / VisibilityGap | Stale / VisibilityGap |
| Failed | 240 | Stale / ClientImpact | Stale / ClientImpact |
| Unknown | 0 | Fresh / Unconfirmed | Fresh / Unconfirmed |
| Correct | -1 | ClockError / CheckClock | ClockError / CheckClock |

A fresh collector sample cannot rule out application failure. A correct client response with stale data warrants checking the monitoring path. When both signals fail, retain both observations and prioritise the client symptom. Verify the probe host, time, scope and a second client before declaring an outage. This tool cannot infer root cause or collect live data.

## Live evidence replay (28 December 2026)

The same unchanged utility was run against C10 independent probe observations: a healthy client and SNMP sample (age zero), DNS failure with a successful SNMP sample (age zero), and a successful client DNS answer during SNMP loss with 259 seconds since the last observed successful direct SNMP poll. The outputs were Healthy, ClientImpact and VisibilityGap respectively. A deliberately omitted age returned Missing / VisibilityGap. This is AI-assisted replay of actual recorded probes with an explicit missing-input test, not a continuously running collector. The utility classified impact independently from telemetry freshness and did not infer root cause.

[Source incident correlation](../operations.md#c10--dns-outage-versus-loss-of-visibility)
