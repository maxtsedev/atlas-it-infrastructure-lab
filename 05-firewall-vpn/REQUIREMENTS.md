# 05 · Firewall, VPN & Network Segmentation

**V2.0 · Approved scope · Target L3**  
Network Administration / Infrastructure Support · Estimated learning time 25–35 hours

## Business question

Can an approved remote worker reach their service while guests and unrelated departments remain isolated?

Use OPNsense in an isolated virtual network with disposable clients and a simulated external segment. Keep remote access inside the lab. Map the logical networks in Project 04 to actual test interfaces and document any consolidation or staged testing.

## Acceptance criteria

[Shared assessment rules](../ASSESSMENT.md) apply to every row. Record measured results in the [verification log](tests/verification.md).

### FW-01 · Define trust boundaries

Plan Staff, Server, Management, Guest and DMZ zones. For each required flow record source, destination, service, business reason, owner, decision and expected log result. Separate administration from routine employee access.

**Evidence**　Zone diagram, interface map and policy matrix.

### FW-02 · Implement policy

Configure stateful filtering and NAT for the simulated external path. Explain rule order, return traffic and any translations. Test at least one approved and one prohibited path for each zone against the matrix, keeping the lab off the public internet.

**Evidence**　Sanitised rules, NAT summary and actual test outcomes.

### FW-03 · Verify remote access

Build a remote access VPN with a test user on the simulated outside network. Verify a permitted service, denied access to an unrelated service and the outcome after removing access and starting a fresh session.

**Evidence**　VPN topology, three results and redacted timestamps.

### FW-04 · Investigate a service issue

Correlate a reported failure with a client test, routing information and firewall logs. Resolve an unknown policy or connectivity fault, explain the evidence and repeat the original test plus an isolation control.

**Evidence**　Incident report and matching policy log entries.

### FW-05 · Recover a change

Record a proposed rule change, simulated approval, success criteria and rollback trigger. Back up the configuration, test the change and restore the saved configuration on a clean isolated instance. Verify management access, VPN and the original traffic matrix.

**Evidence**　Change ticket, backup procedure, rebuild and rollback report.

## Scope limits

Keep full firewall backups, private keys, VPN profiles and raw logs outside the portfolio. Export only reviewed summaries.

## Demonstration

Show a business request, the corresponding policy and matching traffic records. Prove that rollback restores the original permitted and denied paths.

**Interview prompt**　How did you prove a policy change fixed the service without granting extra access?

[Project overview](README.md) · [Portfolio](../README.md)
