# GLPI unavailable after a lab interruption

On 23 December 2026 the browser could not open the asset register. The database still returned two tickets and two computers. The guest connection to the published port timed out after ten seconds. A direct request to the application container failed immediately. Docker listed the expected gateway and both endpoints, but the guest had no IPv4 address on the Compose bridge and reported the destination unreachable.

The operator restarted Docker on the dedicated lab VM. This interrupted both services. The console showed the bridge address and connected subnet route restored, a healthy database, unchanged record counts and HTTP 200. The browser returned both assets. Two independent field searches retrieved computer ID 1 and the original Sales ticket. A separate shell probe failed and was not used as proof of recovery.

The missing route explains the guest connectivity failure. The reason the bridge lost its address remains unknown. Capture network service logs and compare routes across a controlled suspend and resume before claiming a permanent fix. This infrastructure incident carries no endpoint fault credit.

[Attempt history](../tests/verification.md) · [Asset checks](../tests/asset-handover.md)
