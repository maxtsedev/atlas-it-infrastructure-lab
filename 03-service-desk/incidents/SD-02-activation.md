# Windows 11 Enterprise LTSC Evaluation activation

**Scope:** One disposable Windows endpoint. This is a lab observation with no completed GLPI ticket credit.

The guest reported Notification mode and 0xC004F009 after clock correction. With temporary NAT authorised, a TCP connection to www.microsoft.com on port 443 succeeded. This was a connectivity control only. The manual activation request returned 0xC004E028. [Microsoft Support](https://support.microsoft.com/en-au/windows/activation/get-help-with-windows-activation-errors) lists an activation request already in progress as a possible explanation.

The subsequent expiry query reported time-based activation through 23 March 2027 at 11:00:26 AM, as displayed by the guest. No further activation request was needed. The original trigger and the specific request that completed activation remain unknown.

After rollback, VMware showed host-only networking and the guest displayed no default gateway on Ethernet0. The repeated expiry query showed 23 March 2027 at 11:01:22 AM. The displayed times differed by 56 seconds, but both checks confirmed time-based activation through the same date. No full routing table was captured.
