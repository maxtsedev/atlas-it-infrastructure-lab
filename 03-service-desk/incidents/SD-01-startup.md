# GLPI startup and database readiness

22 December 2026 · SD-01 · Assisted deployment incident · GLPI 12.0.3

The application restarted because its service account (UID 33) could not create configuration files in a root-owned directory with mode 0755. The operator assigned just the application data directory to the service identity and set mode 0750. Directory creation succeeded and the database stayed healthy.

The web server then returned HTTP 200 for a setup page. The ticket query failed even after three minutes. Startup logs showed that automatic installation had been skipped because the database environment was incomplete. The Compose template omitted GLPI_DB_PORT.

The operator added port 3306 and recreated only the application container. At three seconds of application uptime, SQL still returned error 1146. At 18 seconds the same check returned zero active tickets, zero active computers and zero ticket-document links. MySQL remained healthy. Refreshing the browser replaced the setup page with the login form.

Use a successful application query and the expected page as readiness checks. A successful HTTP response alone also occurred before installation. The empty counts are a starting baseline, not a recovery test. The [authenticated dashboard](../tests/evidence-web.md) matched both inventory and ticket counts. Scheduled jobs and reboot persistence remain unverified. This deployment incident is excluded from the independent endpoint assessment.

