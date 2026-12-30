# Four-minute evidence walkthrough

Use the dated, AI-assisted live-lab results below. No lab credentials or configuration changes are required. This guide is for a presentation using saved evidence. No recording is included.

## 0:00–0:45 | Explain the request

Open the [matrix](architecture/design.md). The DMZ host needs TCP 8080 to the simulated outside service (D1). The internal application uses the same port (D2). Destination and ingress zone distinguish the two flows. The firewall tracks replies to an approved connection.

## 0:45–1:45 | Show the maintenance window

Open [CHG-FW05-01](runbooks/FW05-change-recovery.md). The lab operator approved suspending only D1. The team checked the service, disabled the pass and targeted existing states for the affected pair. The external listener stayed healthy. Five blocked SYNs belonged to one timed-out attempt. Guest traffic to the same service still worked.

| Client test | During maintenance | After rollback | After rebuild |
|---|---|---|---|
| D1 DMZ to Outside | Blocked | HTTP marker | HTTP marker |
| G1 Guest to Outside | HTTP marker | HTTP marker | HTTP marker |
| D2 DMZ to App | Blocked | Blocked | Blocked |

## 1:45–2:45 | Show how the team diagnosed a failure

Open the separate [guided Staff incident](incidents/FW04-guided-s1.md). Staff kept the correct route and the application answered locally. The dated filter log showed blocked Staff traffic after removal of the specific pass. Restoring that pass returned the application marker. Management HTTPS remained blocked from Staff. This was a known injected fault.

## 2:45–3:30 | Prove the rebuild worked

Open the [recovery table](runbooks/FW05-recovery-results.md). Trace D1 from source port 53430 to translated port 28729 and the HTTP 200 recorded outside. Compare the D2 block on em5 with the successful Staff request to the same application. This separates policy enforcement from an unavailable listener.

## 3:30–4:00 | Explain the limits

The disabled Worker received AUTH_FAILED on a fresh connection. Control still reached the application, while GUI access timed out with a matching tunnel block. Account withdrawal was tested. Certificate revocation and forced termination of an existing tunnel were outside the test.

The restored configuration differed in 17 XML fields. The original firewall helped decrypt the export, and the exercise reused the client VMs. A future drill should test loss of the original firewall and key store.

[Project overview](README.md) / [All attempts](tests/verification.md)
