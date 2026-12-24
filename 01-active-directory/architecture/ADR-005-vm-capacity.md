# ADR-005 · Stage the two-VM build on a 16 GB host

**Build order accepted · 2026-12-17 · ATLAS lab owner · AD-02**  
The figures below are starting allocations. The host has not yet been tested under guest load.

## Decision

Build SYD-DC01 first. Prepare the Windows 11 client separately, then run both VMs together to verify DHCP, internal DNS, domain join and a fresh sign-in. Defer the dedicated file server until the host has demonstrated adequate capacity.

| Guest | vCPU | Memory | Growable virtual disk | Network during domain tests |
| --- | --- | --- | --- | --- |
| SYD-DC01 · Windows Server 2025 Standard Evaluation with Desktop Experience | 2 | 4096 MB | 80 GB | One adapter on ATLAS-SYD-LAB |
| SYD-PC007 · Windows 11 | 2 | 4096 MB | 80 GB | One adapter on ATLAS-SYD-LAB |

## Rationale

The client needs network connectivity, DNS that can locate the domain controller, and reachable AD DS for the join. DHCP is the chosen way to supply the client configuration. A correctly configured static client could also join.

Starting both installers at once would combine CPU, memory and storage demands and make it harder to identify which guest caused a slowdown. A staged build gives the operator a baseline after each change. The trade-off is a longer setup period.

## Bring-up and review

1. Save host work and close unneeded applications. Record available memory, CPU, disk activity and responsiveness before starting the first guest.
2. Check the powered-off VM configuration. Complete any temporary guest activation and maintenance before deploying infrastructure roles. Return the single adapter to the [isolated segment](ADR-004-lan-segment.md) and recheck the [static address plan](ADR-003-ip-dns-dhcp.md).
3. Record the same metrics once the server settles, then again with both guests running. Distinguish short startup bursts from persistent disk activity, memory pressure and delayed input.
4. If the host remains unresponsive, shut down the client normally, record the change and reassess capacity. Keep the two-guest test pending until both guests can run together. A single successful boot does not validate domain services.

[Verification log](../tests/verification.md)
