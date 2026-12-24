# 03 · IT Service Desk & Windows Endpoint Support

**V2.0 · Approved scope · Target L3**  
Service Desk / Desktop Support · Estimated learning time 25–35 hours

## Business question

A queue contains one department outage and several individual requests. Who gets help first and what do they hear?

Run GLPI locally on an isolated VM and use a disposable Windows 11 endpoint. Use fictional asset tags, users and support conversations. Link real lab faults by source ID, including AD and network cases. Label unperformed hardware work as a scenario.

## Acceptance criteria

[Shared assessment rules](../ASSESSMENT.md) apply to every row. Record measured results in the [verification log](tests/verification.md).

### SD-01 · Build the service desk

Configure incident and request types, priority from impact and urgency, ticket states, ownership, SLA targets, escalation rules and an inventory linking devices to users. Prioritise a department outage against an individual request.

Exercise the inventory with the [asset 007 handover](../01-active-directory/architecture/ADR-002-device-naming.md). Move SYD-PC007 from Sales to Finance in GLPI. Confirm that the new assignment and historical tickets are visible on the same asset record.

**Evidence**　GLPI configuration summary, SLA table and asset register with the before and after assignment.

### SD-02 · Deliver desktop support

Prepare Windows 11, local users and permissions, install and remove software, diagnose Windows Update, printing, device drivers, startup/performance and services. Include hardware diagnostics, basic Wi-Fi and a consent-based remote assistance exercise. Distinguish real tests from walkthroughs.

**Evidence**　Endpoint checklist and mapped case IDs for every topic.

### SD-03 · Work the queue

Complete at least 25 distinct tickets. Each records symptom/request, asset, impact, urgency, priority, owner, timestamps, technical notes, actions, outcome, closure verification or accepted handoff, and an English user-facing response.

**Evidence**　Sanitised ticket export and count by category.

### SD-04 · Demonstrate diagnosis

At least 12 of the 25 tickets must reproduce lab faults and include before/after evidence. Include a Windows endpoint issue investigated independently. Identify linked source incidents without inflating the unique fault count.

**Evidence**　12 evidence links, independent case and control tests.

### SD-05 · Communicate and escalate

Document at least three escalations with reason, evidence, next owner and user update. Publish six English knowledge base articles based on cases with symptoms, scope, steps, verification and escalation threshold.

**Evidence**　Three handoffs, six articles and anonymised user replies.

### SD-06 · Recover the desk

Back up database, configuration and attachments. Rebuild the service in a separate lab copy, restore the backup, then compare ticket, asset and attachment counts and open a sample ticket.

**Evidence**　Restore runbook, comparison and limitations.

## Demonstration

Triage two competing requests, demonstrate one endpoint fix, explain it in plain English, and show how an escalated ticket and its asset history can be handed over.

**Interview prompt**　How would you explain a delayed fix to a frustrated user while handing the case to another team?

[Project overview](README.md) · [Portfolio](../README.md)
