# 07 · ATLAS Integrated Infrastructure

**V2.0 · Approved scope · Target L4**  
IT Support / Network Engineering · Estimated learning time 40–60 hours

## Business question

Can another operator use the records to restore a business service, verify access and explain the impact?

Bring the six modules together for a fictional company of 50 employees in Sydney and Melbourne planning for 150. Show which services run together, which tests run in stages, and which handoffs are manual. Reuse evidence IDs across modules. Simulated topology alone cannot verify live connectivity.

## Acceptance criteria

[Shared assessment rules](../ASSESSMENT.md) apply to every row. Record measured results in the [verification log](tests/verification.md).

### ATLAS-01 · Define integration

Link all six module reports, evidence, status and limitations. Map identities, endpoints, services, subnets, monitoring, tickets and service owners. Show live VM links, simulator-only links, manual steps and tenant dependencies separately. Explain the resource budget and failure domains.

**Evidence**　Logical and deployed diagrams, dependency table and evidence index.

### ATLAS-02 · Scenario 1 · Onboard an employee

Start with an HR request. Obtain simulated approval, provision the account and endpoint, assign department services, test permitted and denied access and close with an English user update. Label untested cloud steps.

**Evidence**　Request, identity and endpoint evidence, validation and closure.

### ATLAS-03 · Scenario 2 · Restore Finance service

Investigate a Finance outage with an unknown cause. Correlate an actual lab service check and monitoring event with a ticket, identity checks and a network path. Verify recovery with a Finance user, an unaffected user and a denied Guest path. Preserve the real sequence and mark any manual handoff.

**Evidence**　End-to-end incident, timeline, root cause, controls and handover.

### ATLAS-04 · Scenario 3 · Expand the branch

Model a Melbourne expansion toward 150 employees. Review port and IP capacity, address allocation, routing, access controls and monitoring coverage. Compare before and after in the simulator and note any live changes tested separately.

**Evidence**　Revised plan, capacity figures, topology and regression results.

### ATLAS-05 · Scenario 4 · Reverse a failed change

Plan a reversible change with approval, owner, stop condition and rollback. Observe a controlled failure, recover from a known backup, retest normal service and isolation, and record actual recovery duration and prevention.

**Evidence**　Change record, dated recovery evidence and post-incident review.

### ATLAS-06 · Prove maintainability

Rebuild one critical service in an isolated copy using only the documented dependencies and runbook. Verify a real backup restore, repeat business tests and state which data or dependencies remain outside recovery coverage. Include maintenance and escalation ownership.

**Evidence**　Runbook, timed rebuild, backup scope and maintenance calendar.

### ATLAS-07 · Present the work

Show all four scenario outcomes, limitations and design trade-offs. Prepare a reviewed English GitHub portfolio, demonstration video, two targeted CV versions and English interview stories for IT Support and Network roles. Keep personal CVs private by default.

**Evidence**　Portfolio index, demo, two CV drafts and interview notes.

## Scope limits

Award L4 only after all four scenarios, a live end-to-end incident, an independent diagnosis, tested recovery and the engineering review. Reconcile each module against its own L3 criteria. Keep a blocked cloud module visible and do not claim full six-module validation until its tests pass.

## Demonstration

Use a single incident ID to move from symptom and alert to the ticket, diagnosis, change, recovery and user confirmation. Finish with one design improvement supported by the results.

**Interview prompt**　Which parts of ATLAS actually exchanged traffic, and what evidence would convince another operator?

[Project overview](README.md) · [Portfolio](../README.md)
