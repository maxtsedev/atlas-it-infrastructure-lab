# 04 · Enterprise Network Design & Implementation

**V2.0 · Approved scope · Target L3**  
Junior Network Engineer / Administrator · Estimated learning time 40–60 hours

## Business question

Can the Sydney and Melbourne offices keep working after a link fails, and where is there still a single point of failure?

Model Sydney HQ and the Melbourne branch in Cisco Packet Tracer. Use diagrams.net for the physical and logical views. Plan for 50 employees and growth to 150. Keep simulations separate from the live VM topology and document any simulator limitations.

## Acceptance criteria

[Shared assessment rules](../ASSESSMENT.md) apply to every row. Record measured results in the [verification log](tests/verification.md).

### NET-01 · Plan capacity

Allocate staff and devices by site. Document assumptions, equipment roles, port and uplink needs, VLSM subnets, gateways, DHCP ranges and reserves. Check for overlaps and demonstrate how the plan accommodates 150 employees. Include an IPv6 addressing example and a basic reachability check.

**Evidence**　Site diagram, equipment table, IP plan and capacity calculation.

### NET-02 · Build resilient switching

Implement VLANs, trunks, redundant links, Rapid STP and EtherChannel where supported. Predict the active path, disable one simulated link, observe forwarding and recovery, then restore the link. Explain any remaining single point of failure.

**Evidence**　Packet Tracer file, state before/during/after and limits.

### NET-03 · Connect sites

Configure inter-VLAN routing, branch OSPF, DHCP relay, NAT and basic ACLs. Verify addresses, next hops, routes and intended access across both sites. Give each subnet one intended DHCP authority.

**Evidence**　Routing evidence, lease checks and reachability matrix.

### NET-04 · Serve wireless clients

Map staff and guest wireless networks to intended segments. Test addressing, allowed services and denied internal access. Document one wireless support case and separate simulator behaviour from physical radio measurements.

**Evidence**　SSID mapping, test results and wireless case.

### NET-05 · Isolate faults

Resolve at least three distinct faults covering VLAN assignment, interface interruption and routing. Include one independent diagnosis. Explain how the evidence distinguishes link, IP path and name resolution issues.

**Evidence**　Three incident records with before/after checks.

### NET-06 · Manage a change

Back up device configurations, document an approved simulated change and a rollback trigger. Rebuild one simulated device from the runbook, restore its saved configuration and compare routes, VLANs and permitted and denied flows.

**Evidence**　Configuration summaries, change record and restore evidence.

## Demonstration

Predict which traffic survives a link failure, show what actually happens and explain a design change for growth to 150 employees.

**Interview prompt**　Which failure can the redundant path tolerate, and what would still take the branch offline?

[Project overview](README.md) · [Portfolio](../README.md)
