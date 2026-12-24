# 06 · Network Operations, Monitoring & Incident Response

**V2.0 · Approved scope · Target L3**  
NOC / Network Support · Estimated learning time 30–45 hours

## Business question

Does an alarm mean a business service failed or did monitoring lose visibility?

Operate a small Ubuntu Server monitoring lab with Zabbix, SNMP, syslog and Wireshark. Observe only authorised lab systems and traffic. Use a common time zone or preserve offsets across devices. Match events to ticket IDs from Project 03.

## Acceptance criteria

[Shared assessment rules](../ASSESSMENT.md) apply to every row. Record measured results in the [verification log](tests/verification.md).

### NOC-01 · Administer Linux

Document the filesystem, users, groups, file permissions, authorised SSH administration, packages, services and log locations. Verify a service restart and demonstrate a routine disk and memory check.

**Evidence**　Operator runbook and service checks.

### NOC-02 · Establish a baseline

Monitor at least one lab device and one service. Include availability, latency, CPU, memory and disk readings. Explain baseline duration, thresholds and false positives. Show an SNMP reading, a matching syslog event and the dashboard.

**Evidence**　Dashboard, baseline values, thresholds and event correlation.

### NOC-03 · Verify alarms

Exercise all seven scenarios below in controlled stages. Record what was observed, what triggered an alert, what was simulated and how normal service was verified. Demonstrate at least one actual alert and recovery cycle.

**Evidence**　Scenario log, timestamped alert history and service retests.

### NOC-04 · Investigate and hand over

Write at least three full incident reports with impact, detection, acknowledgement, recovery times, escalation, prevention and shift handover. Include one independent investigation and one diagnosis supported by a sanitised Wireshark observation from the lab. Distinguish observation from inference.

**Evidence**　Three reports, packet interpretation and end-user checks.

### NOC-05 · Automate a routine check

Write a small PowerShell or Python utility to summarise lab health or alert durations. Test a healthy case, a fault and missing data. Explain what requires human review.

**Evidence**　Source, synthetic sample inputs and expected/actual outputs.

### NOC-06 · Restore monitoring

Back up a test monitoring configuration, rebuild a disposable monitoring instance or host definition, restore the saved settings and reproduce an alert and recovery. Identify any history that was not restored.

**Evidence**　Backup scope, runbook and repeated alert cycle.

## Scope limits

The seven exercises cover a device going offline, DNS service failure, high CPU, low disk space warning, increased latency, DHCP failure and loss of monitoring visibility. Use reversible lab changes or test thresholds. Never exhaust the host disk.

## Demonstration

Compare a genuine service failure with a loss of monitoring visibility. Show a timestamped timeline, evidence used to escalate and the independent service check after recovery.

**Interview prompt**　If the dashboard shows a device as down, what would you check before declaring a service outage?

[Project overview](README.md) · [Portfolio](../README.md)
