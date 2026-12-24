# Windows Search misses a document outside indexed locations

**Ticket 14 · P4 · Guided lab · Solved**

One user could locate a document by path but could no longer find it through indexed search. Indexing Options listed Users and excluded AppData. A second document stayed on the desktop as a control.

| Check | Baseline | After moving the test file | After restoration |
|---|---|---|---|
| Test document | Desktop | Local AppData, 28 bytes | Desktop, 28 bytes |
| Same SystemIndex query | Both paths | Control only | Both original paths |
| Desktop search | Two results | One result | Two results |

Desktop search alone could not distinguish a change of folder from an indexing problem. The directory listing confirmed that the file still existed. The catalogue query showed that the control remained searchable, and Windows Search was running.

The operator moved only the affected document back to the indexed desktop. A repeat query after 30 seconds returned both files. The result matched the configured exclusion. No service restart, index rebuild or expansion of indexed locations was needed.
