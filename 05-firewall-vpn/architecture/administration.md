# Out-of-band administration | ADR 05-02

28 December 2026 | AI-assisted design and implementation | Approved by operator

The original six isolated LAN segments remain the test data plane. Long console command entry slowed repeatable tests. A separate host-only VMware network permits PowerShell SSH automation. It is not a sixth business security zone, and must not be used as a path for firewall, NAT, VPN or service validation.

| Component | Administration address |
|---|---|
| Windows host | 172.31.250.1/24 |
| FW05 opt5 (em6) | 172.31.250.10/24 |
| Management | 172.31.250.11/24 |
| Staff | 172.31.250.12/24 |
| Server | 172.31.250.13/24 |
| Guest | 172.31.250.14/24 |
| DMZ | 172.31.250.15/24 |
| External | 172.31.250.16/24 |

VMnet2 has no bridge, NAT, DHCP or default gateway. Only authorised lab guests are attached. The firewall administration rule permits the Windows address to the firewall OOB address on TCP 22. The remaining firewall rules apply to the original six interfaces. Linux guests must have IP forwarding disabled, a key-only SSH listener on their administration address and a source restriction to the Windows host. Do not bind application services to the OOB interface.

Test probes must use the source-zone address and verify the route through the zone gateway. A positive or negative result via OOB is invalid for the policy matrix. The OOB controls have their own acceptance checks. Verify the console SSH host key before use, do not accept changed keys automatically, and capture timestamped results. The independent assessment is still pending.

## Current status

All six Linux clients used pinned host SSH across staged sessions. The recovery firewall was enrolled separately after console verification. Host SSH supported test orchestration. Only the original zone interfaces carried the measured application flows. Negative OOB access from a second host remains unverified. See the [recovery record](../runbooks/FW05-recovery-results.md).

## Historical implementation notes

VMnet2 verified. FW05 retained all six original test interface addresses after a clean reboot; an additional opt5/em6 was configured and its host-only TCP 22 pass and isolated listener verified. Host SSH key authentication passed following independent console fingerprint verification. SSH key exchange compatibility was resolved with curve25519-sha256. Negative checks and client live boot are pending. Client seed images and three offline guest VMX changes were prepared. Local console recovery is retained. The custom FW05 listener is session-specific and must be restarted or removed during maintenance. The OOB configuration is a separate administrative change requiring regression checks.
Management client OOB key authentication passed after a one-time operator console bootstrap; zone default route and no OOB default route verified. FW05 resumed from suspension and reauthenticated. The delayed v3 bootstrap trial on Server and Staff did not establish pinned SSH access; mismatched installer host keys were rejected. Management M1 returned HTTP 200 over the original zone interface. Client readiness and OOB negative testing remain pending.
29 December: Server manual bootstrap followed by strict host SSH authentication passed. The application listener is bound only to the Server zone address, and the SSH listener only to its OOB address. Host memory was below 1 GB free with four running VMs, so additional test clients will be staged rather than all running concurrently.
