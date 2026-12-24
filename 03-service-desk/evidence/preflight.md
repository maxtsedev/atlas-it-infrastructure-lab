# Readiness evidence | 22 December 2026

Sanitised host observations, Sydney UTC+11. Original terminal output retained privately.

- HOST-01. VMware Workstation 26.0.1 build 25688693 reported zero running guests. Two directory lab configurations use private segments. The cloud client uses NAT. Existing desktop snapshot inspection required a password. No original guest was changed.
- MEDIA-01. Windows installation media present. No Ubuntu ISO in the lab folder. The shell could not resolve the release host. Browser control was unavailable.
- VM-01 and VM-02. The VMware disk utility reported success twice despite a preferences lock warning followed by a successful shared lock. Each new VMX was accepted by vmrun listSnapshots with zero snapshots. Disk creation and configuration parsing do not establish bootability.
- SIM-01. All nine priority cells matched, invalid impact 4 was rejected. Synthetic opening time 09:00 on 22 December. P1 ownership 09:15 and resolution 13:00. P4 ownership 17:00 and resolution 09:00 on 25 December. No live scheduler was involved.

## Installation media and startup

The downloaded Ubuntu Server 26.04.1 AMD64 image was 2,927,861,760 bytes. Its SHA-256 matched the [release manifest](https://releases.ubuntu.com/26.04/SHA256SUMS). The primary guest configuration shows the ISO connected at power-on. The recovery disk was left untouched.

The first automated start returned an unspecified error. On the second attempt Workstation opened the configuration but reported an empty VMX executable path. The executable exists on the host. Inventory lock errors were also recorded. Causality is unresolved. Neither attempt proved guest startup.

A separate read-only deployment image contains the staged installation script. The ISO signature and payload content were checked on the host. Guest execution, image compatibility, isolation and service health remain unverified.
