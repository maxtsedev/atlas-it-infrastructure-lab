# FW-SETUP-02 | Management certificate mismatch

AI-assisted setup incident, 26 December 2026. No independent credit.

B17 returned HTTP 200. After interface configuration B18 showed a different console fingerprint. In B19 the route still used ens32 from 10.84.17.98 directly to 10.84.17.97. The server presented a certificate and the probe rejected it before sending an HTTP request.

The client fingerprint matched all 32 bytes of the new console fingerprint. The old expected value explains the failed check. The reason the certificate changed remains unknown. No firewall change is indicated by this evidence.

Preserve the original check as a negative control. Use the console-confirmed fingerprint in a separate copy and repeat the pinned GET. Require both a matching fingerprint and HTTP 200 before closing. Authentication and policy attribution remain separate tests.

## B21 | Resolved client check

At 2026-12-26 19:41:02 +11:00 (review time), the operator mounted the revised media read-only and ran the new probe. The source remained 10.84.17.98 on ens32. The fingerprint matched B18 and the pinned GET returned HTTP 200. B19 remains the negative control. Updating the expected fingerprint restored the check without changing firewall permissions. The cause of rotation and authenticated login remain unverified. [B40](../runbooks/management.md) later confirmed the M1 rule counter increased during the pinned probe.
