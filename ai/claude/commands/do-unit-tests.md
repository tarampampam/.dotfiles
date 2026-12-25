---
description: Write unit tests for the specified file.
allowed-tools: Read, Write, Edit, Bash, Glob, Grep
argument-hint: <path/to/file>
---

Target: `$ARGUMENTS`

## 1. Load conventions

Read every `CLAUDE.md`/`AGENTS.md` from repo root down to the target - they are ground truth. Read 2-3 nearby test
files for structure, naming, assertion style, mocking, helpers; plus any shared test utilities.

## 2. Understand the target

Read the whole target. Follow imports/deps only as far as needed to pin down real behavior - error types, interfaces,
side effects, edge cases. Don't guess; unsure means read more. List what to test: exported symbols with non-trivial
behavior, error paths, boundary conditions.

## 3. Write tests

- Follow Phase 1 conventions strictly.
- Cover happy paths, error paths, edge cases, boundaries.
- Prefer table-driven tests where it fits; a standalone test only when a case doesn't fit the table.
- Each test independent, with a clear reason to exist. No trivially-passing tests, nothing that tests the language.
- Can't unit-test without major refactoring -> note it, skip it.
- Test file sits next to the target, matching the existing naming convention.

## 4. Self-review

Re-read every case. Merge duplicates/overlaps into one focused test per use-case. Drop anything without a specific
assertion and a reason not already covered elsewhere.

## 5. Confirm with user

Show the final test file; list what's covered (one line per case) and what you skipped and why.
Ask: apply / change / skip? Apply only on explicit confirmation.

## 6. Verify

After applying, run the project's test runner (detect via `go.mod`/`package.json`/`Makefile`) scoped to the new tests
only. On failure: show output, fix, re-run - don't report success until green.
