# Windows Update scan fails on an isolated workstation

**Ticket 11 · P4 · Guided lab · Solved**

A Finance user could keep working but could not check for updates. The workstation reached the local help desk by IP. It had no default gateway, public name resolution failed and the online Windows Update Agent search returned 0x80240438.

## Recovery test

1. Keep the search criteria fixed at `IsInstalled=0 and IsHidden=0` with online search enabled.
2. Temporarily connect the test workstation to NAT. Confirm a gateway and repeat the public connectivity test. Name resolution and TCP 443 succeeded.
3. Repeat the search. Result code 2 confirmed success without resetting services.

The network change restored outbound access. It changed both routing and name resolution, so the test cannot isolate DNS as the sole cause. A stopped BITS service alone did not justify a reset. The scan did not verify patch installation.

Use an approved maintenance network for online scans. The first reconnect test failed while the adapter was disconnected and the test still showed the previous NAT source. After the link came up, the guest had its host-only address and no default gateway. A fresh TCP 8080 test reached the help desk from that address.
