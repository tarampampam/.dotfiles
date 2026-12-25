---
paths:
  - "**/*.go"
  - "**/go.mod"
---

- Default to **latest stable Go** idioms (Go >=1.27).
- Check `./go.mod` (nearest, walking up) to get the actual Go version when needed - the `go` directive is the
  source of truth.
- Declare consts and vars at the **narrowest scope that works**. An unexported const/var used in a single place
  belongs **inside that function**, as close to its use as possible - not at package level. Widen to package scope
  only when it is actually shared across functions (or is part of the exported API).
