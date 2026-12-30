# FW-SETUP-01 | Repeated pager read errors on installer shutdown

26 December 2026 | OPNsense 26.7 amd64 | Workstation 26.0.1 | AI-assisted setup incident

The installer reached Final Configuration. During the attempted reboot the guest repeatedly printed "vm_fault: pager read error" for init. The console never reached the installed login prompt during that attempt.

The first hypothesis was loss of the live root medium. The alternative was a problem reading the new virtual disk. The earlier live console identified the optical disc as root. The host recorded a locked DVD warning at 07:24:28 UTC and removal two seconds later. This sequence supports premature media removal as the likely cause. It does not establish disk corruption.

Reconnecting the same ISO at 07:27:12 UTC did not restore shutdown within 30 seconds. The operator powered off the stalled VM, disabled DVD connection at power-on and started FW05. At 07:28:59 UTC the new VMware log confirmed that setting. The guest attempted to mount zfs:zroot/ROOT/default. The static segment check still passed for all twelve adapters.

For future builds keep the live medium attached until shutdown completes. Disable automatic DVD connection while powered off. Verify installed root and pool health before changing interfaces. This incident does not count towards the independent FW-04 assessment.

Retest B11 reached the OPNsense 26.7 login prompt with root file system zroot/ROOT/default. The repeated error was absent at login. The pool check followed in B12.
B12 Follow-up: zpool status -x reported all pools are healthy. Boot and pool checks passed. No full scrub was performed.
