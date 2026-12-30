# CHG-FW05-01 — Temporarily suspend DMZ simulated content fetch

**Status:** Change, rollback and [clean recovery](FW05-recovery-results.md) verified. **Owner:** Network Operations. **Approver:** Lab operator (simulated approval, 29 December 2026). **Scope:** Project 05 only. No production or Internet connectivity.

## Change and success criteria

Disable only ATLAS-D1 (DMZ host to simulated outside HTTP TCP 8080) during maintenance. Preserve manual source NAT configuration, other filter rules, OOB management, VPN and default deny. Clear only D1 flow states if present; no global state flush.

| Check | Baseline | During maintenance | After rollback |
|---|---|---|---|
| D1 DMZ to Outside | HTTP marker, exit 0 | Timeout 28 and matching PF block | HTTP marker, exit 0 |
| G1 Guest to Outside | Previously verified | HTTP marker, exit 0 | HTTP marker, exit 0 |
| D2 DMZ to App | Previously verified | App local marker healthy; timeout 28 | Timeout 28 |
| W1/V1/V2 | Previously verified | No VPN config changes | Recheck on clean recovery |

Stop immediately if expected control fails, any unapproved rule changes, or backup validation fails. Restore exact D1 in finally-block. If host is interrupted, use the dedicated rollback launcher (requires authenticated SSH) and verify rule active and service.

## Backup / recovery

Use a root-only config copy as immediate rollback guard, and a separate encrypted host backup of the full OPNsense config: AES-256-CBC with random salt and PBKDF2 (200,000 iterations), SHA-256 digest verified after decryption, encrypted artifact hash verified after export. DPAPI-protected recovery passphrase is recoverable on this same Windows account/computer. This is a local lab backup approach, not a portable enterprise key escrow or authenticated backup format. Move to controlled key escrow and authenticated encryption in production. No raw configuration, secrets or VPN profiles in Portfolio. Keep VM disks, client live states, logs and custom OOB SSH bootstrap separately; config alone does not capture them.

Original recovery plan: separate new 32 GB disk, matching OPNsense ISO, same isolated segments; original powered off before activating recovery interfaces. Verify actual disk install and configuration restore, map interfaces, re-establish OOB management with fresh verified host keys as needed, repeat management access, all 10 zone cases, translations and VPN identity/revocation results. The actual drill used suspension to preserve the original VM. See the linked results for timing and limits.


## Actual change result (B99)

29 December 2026, 11:28–11:30 AEDT. Exported encrypted configuration and verified SHA-256; separate DPAPI-protected passphrase stored locally. D1 baseline exit 0; maintenance exit 28 with five fresh em5 default-block SYNs. G1 exit 0 during maintenance and after rollback. D2 exit 28 during and after rollback with healthy App service. Restored D1 exit 0, fresh translated PF state and active rule. No broad access added. Change and rollback passed. The [next-day recovery drill](FW05-recovery-results.md) repeated these checks on a fresh installation.
