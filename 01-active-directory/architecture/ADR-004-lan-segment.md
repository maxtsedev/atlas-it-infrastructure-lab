# ADR-004 · Isolate the Sydney lab on one VMware LAN Segment

**Accepted design · 2026-12-17 · ATLAS lab owner · AD-02**  
SYD-PC007 received 10.77.10.100/24 from SYD-DC01. The lease matched the client MAC. See [AD-02](../tests/verification.md).

## Decision

Connect one virtual adapter on each VM to the same VMware Workstation LAN Segment. Use `ATLAS-SYD-LAB` as the proposed segment label. SYD-DC01 will be the only DHCP server. Keep the home network, host adapters and external routing outside this segment.

```mermaid
flowchart LR
    DC["SYD-DC01<br/>AD DS · DNS · DHCP<br/>10.77.10.10"] --- LAN["ATLAS-SYD-LAB<br/>10.77.10.0/24"]
    LAN --- PC["SYD-PC007<br/>Windows 11<br/>DHCP client"]
```

## Before the isolated lab goes live

The [Microsoft evaluation instructions](https://www.microsoft.com/en-us/evalcenter/download-windows-server-2025) require online activation within the first 10 days to avoid automatic shutdown. Plan a separate maintenance step before installing AD DS, DNS or DHCP. If needed, temporarily switch the server's single adapter to NAT for activation and updates. Shut down the guest, switch that adapter back to the LAN Segment and verify isolation before applying the static IP or starting any lab services. Never bridge the lab or leave a second adapter attached.

## Why this topology

The client must obtain a lease from the Windows server and discover the domain without a router. The two guests share a local network. Separate segments would prevent direct communication in this design.

| Alternative | Trade-off |
| --- | --- |
| Bridged | Would put lab DHCP on the physical network. Excluded from this exercise. |
| NAT | Provides outbound access that the baseline does not need and normally adds a VMware DHCP service. |
| Host-only | Allows direct host access and requires checking VMware DHCP settings. |
| LAN Segment | Provides guest-to-guest connectivity without built-in DHCP. Administration uses the VM consoles. Plan updates separately. |

## Acceptance and stop conditions

1. Before starting DHCP, check both VM settings. Each must have one connected adapter on the same named LAN Segment. Check that no unrelated VM is attached. If uncertain, keep the lab DHCP service off.
2. On SYD-PC007, inspect the lab adapter with `ipconfig /all`. Confirm a lease in `10.77.10.100–199`, mask `255.255.255.0`, both DHCP and DNS at `10.77.10.10`, and no default gateway. Correlate the client and address with the lease on SYD-DC01.
3. If the DHCP server differs, pause the domain join. Record the adapter, lease times and server address. Check for a previous lease, an incorrect segment or another DHCP source. If isolation is in doubt, disconnect the lab adapters before correcting the configuration.
4. After verifying isolation, renew the lab client lease and repeat the checks. Verify internal DNS discovery against the [address plan](ADR-003-ip-dns-dhcp.md) before joining the domain. Preserve the failed and successful observations separately.

## Example for review

A hypothetical lease of `10.77.10.120` with DNS `10.77.10.10` and DHCP `10.77.10.2` fails the source check. The address is in range. The output alone cannot establish that two DHCP servers are currently active.

Review the design when introducing a router, additional subnets or outbound connectivity. [Verification log](../tests/verification.md)
