# SD-06 | Restore rehearsal

Design only. Record each command against the chosen application and database versions at installation.

1. Record source versions, install options, data paths, plugins, timezone and schema. Define counts for active tickets, computers and ticket attachment links. Capture a ticket ID, linked asset, history, file digest and an unrelated requester denied access.
2. Stop scheduled tasks and writes. Take a consistent database export and copy configuration, encryption keys, persistent files including uploads, plugin data and deployment settings from the same window. Keep credentials and keys in restricted storage. Record hashes, size, UTC start and end. Verify archive readability before resuming the source.
3. Shut down the source after confirming service recovery. Build SYD-SDR01 from clean media with matching versions. Disable mail, external connectors and jobs. Check empty target counts, local database destination and independent storage. Abort on any reference to the original server.
4. Verify hashes before import. Restore database, configuration, keys, files and ownership. Set recovery-only database connection and URL. Start the application with integrations disabled. Record time to first successful login.
5. Repeat identical filters. Require zero deltas for all three counts. Open the selected ticket, compare its asset history and download the attachment to compare SHA-256. Repeat denied access with the unrelated requester and successful access with the owner.
6. On mismatch isolate the copy and preserve logs. Check version, filters, file paths, permissions and key set. Retry on a clean target, never overwrite the source. Stop the copy and recheck the original. A snapshot does not replace the export. This set excludes AD, tenant data, host OS and external mail.

| Check | Source | Clean target | Restored | Result |
| --- | --- | --- | --- | --- |
| Active tickets | — | — | — | Not run |
| Computers | — | — | — | Not run |
| Attachment links | — | — | — | Not run |
| Sample, history and digest | — | — | — | Not run |
| Owner allowed, other requester denied | — | — | — | Not run |
