# V2.0 · Shared assessment rules

These rules apply to all seven projects. Every requirement has a stable ID in REQUIREMENTS.md and a matching entry in tests/verification.md. Use the level as a target until the checks below have evidence.

## Progression

| Stage | Evidence required |
| --- | --- |
| L1 · Installation | Identify environment, dependencies and versions. Build or access the authorised lab, verify startup and record the initial state. |
| L2 · Configuration | Map a business need to a configuration. Perform a positive test and an expected denial or failure control. Compare expected and actual outcomes. |
| L3 · Troubleshooting | Meet L1 and L2, complete the project tests, diagnose at least one unfamiliar fault without a disclosed cause or hints, show a before/after retest and check for regressions. Project 01 requires three independent cases. |
| L4 · Engineering | Meet the troubleshooting standard and integrate components. Demonstrate impact analysis, change control, repeatable deployment, maintenance, verified recovery and handover in the four ATLAS scenarios. |

## Required work in every project

1. **Decide.** Record major choices, alternatives, trade-offs, limitations, validation and future improvements in an [architecture decision](templates/decision.md). Keep diagrams and data inventories consistent.
2. **Test.** Begin each independent exercise with only the symptoms, impact and applicable constraints. Record initial hypotheses before changes. Mark assisted work honestly. Repeat with a different unseen fault for independent credit. Link a detailed [incident](templates/incident.md) to the matching verification row.
3. **Rebuild and recover.** Rebuild a core component from its runbook and restore an actual backup in an isolated test. Compare expected service behaviour and a negative control. State what the backup does not cover. A VM snapshot alone does not demonstrate backup recovery. Use the [change and recovery record](templates/recovery.md).
4. **Maintain.** Name the owner, routine check, frequency, baseline, action threshold and escalation path. Keep rollback instructions and configuration dates current.
5. **Explain.** Update the English README with objectives, architecture, implementation, evidence, limits and lessons. Record a demonstration showing the problem, design decision, baseline, diagnosis and retest. Prepare an English interview answer and private learning notes. Use only verified evidence for CV statements.

## Evidence conventions

- Each attempt includes requirement ID, test ID, time and offset, environment version, actor or role, expected and observed results, evidence link and next step. Append failed attempts and retests separately.
- Modes are Live lab, Simulator, Walkthrough or Design. A simulator can validate a simulated topology. A walkthrough cannot establish tenant or VM behaviour. Record manual ticket creation explicitly.
- Status is Not run, In progress, Pass, Fail or Blocked. A justified block stays visible. For conditional features name the entitlement or simulator limit and record the tested subset. Do not award the affected level without required practical evidence.
- Reuse one incident ID across modules. Count different tasks separately from unique faults. An expected denial counts as a pass when the test verifies the agreed boundary and the service works for a control user.
- Use only fictional data in authorised environments. Keep raw exports and recordings outside this directory. Before publication inspect text, images, metadata and video frames for credentials, identifiers and private details. Make a separate redacted copy. Never publish a tenant secret, live backup, raw packet capture or VM image.

[Portfolio](README.md) · [Templates](templates/README.md)
