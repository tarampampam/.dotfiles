---
paths:
  - "**/*.test.{ts,tsx}"
  - "**/vitest.config.*"
---

When editing Vitest tests or config, fetch https://vitest.dev/llms.txt; it overrides training data on conflict.

TypeScript safety: no `!` (non-null assertion). Keep every `as` provably correct - prefer `satisfies` or a narrower
type over a cast that hides a mismatch.
