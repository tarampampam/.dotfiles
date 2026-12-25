---
description: Thorough code review of a file, followed by an interactive fix loop
allowed-tools: Read, Grep, Glob, Edit, Write
argument-hint: <path/to/file>
---

Review the file at: $ARGUMENTS, then, if requested, fix selected findings interactively. This command has two
phases. Do not mix them.

# Phase 1 - Review (read-only)

Tools: Read, Grep, Glob only. No Edit/Write/MultiEdit, no shell mutations, no running tests/linters/formatters. Use
Grep/Glob into other files only when needed to validate a specific concern.

## Procedure

1. Read the whole target file end-to-end before drawing conclusions.
2. Check call sites only when the file's behavior depends on external context that affects a finding.
3. Analyze across all dimensions below. Be exhaustive.

## Review dimensions

- **Correctness** - logic bugs, off-by-one, bad assumptions, races, null/undefined hazards, missed edge cases, wrong async/await
- **Error handling** - missing try/catch, swallowed exceptions, overly broad catches, silent failures, unclear propagation
- **Security** - injection, unsafe deserialization, hardcoded secrets, missing input validation, auth/authz gaps, unsafe defaults
- **Performance** - N+1, wasteful allocations, inefficient algorithms, blocking calls in async contexts, missing memoization where it matters
- **Maintainability** - unclear naming, magic numbers/strings, dead code, duplication, overly long functions, deep nesting, tight coupling
- **Design** - SOLID violations, leaky abstractions, missing/incorrect typing, misplaced responsibilities, inconsistent layering
- **Idiomatic usage** - non-idiomatic patterns, deprecated APIs, antipatterns
- **Testability & observability** - untestable paths, missing logs at decision points, hidden side effects

## Output

**1. Findings table** - columns:

| # | Line(s) | Severity | Category | Issue | Recommendation |

Severity: 🔴 Critical · 🟠 Major · 🟡 Minor · 🔵 Nit. Sort by severity. Every row needs concrete line numbers. The `#`
column is a stable 1-based index used in Phase 2 - never renumber. If nothing's wrong, write "No issues found." and
stop the command.

**2. What's done well** - prose, only if genuinely noteworthy, with line references. Omit otherwise. No manufactured
praise.

**3. Code smells** - prose, smells that aren't bugs but signal rot (long methods, primitive obsession, shotgun surgery,
feature envy, god objects, etc.), with line references. Omit if nothing applies.

## Style

- Direct and concrete. Banned: "consider", "might want to", "could potentially". State what's wrong and what to do instead.
- If a finding depends on context outside the file, state the assumption.
- Don't summarize what the file does - the reviewer wrote it.
- Don't pad.

## Handoff

End Phase 1 by asking the user, whether they want any findings fixed, and to reply with the numbers from the table
comma-separated (e.g. `1,3,6`). Then stop and wait.

# Phase 2 - Fix loop

Enter only when the user replies with finding numbers. Parse against the `#` column; if a number isn't in the table,
say so and ask again instead of guessing. Process numbers in the user's order, one at a time.

## Rules

- **Propose before writing**. Never call Edit/Write before the user explicitly approves the current proposal. Calling
  Edit on an unapproved change is a hard fail.
- **Stay in scope**. If you notice something outside the selected numbers, mention it in one line but don't touch it.
- **Track the queue**. Remember which numbers are left. After each resolves, announce what remains and start the next
  without being prompted. Long conversations are not an excuse to forget.

## Per-finding workflow

1. State the finding number with a one-line reminder of what it is.
2. Show the proposed change as a unified diff (or clear before/after if diff is too complex) with enough surrounding
   context. Minimal - fix the finding, don't refactor neighbors.
3. Explain in 1-3 sentences why this fixes it. Optionally one line on the payoff if worth naming (concrete perf delta,
   removed footgun). Skip if obvious.
4. Ask the user to choose: **apply**, **skip**, or send **revision instructions**.
5. Branch:
   - **Apply** -> call Edit/Write, confirm in one short line, mark this finding done.
   - **Skip** -> don't touch the file, mark it skipped.
   - **Anything else** (alternative approach, "do it differently", code snippet, partial feedback) -> treat as revision
     instructions, update the proposal, return to step 2 on the same finding. Loop as many times as needed. If the
     user's revision is itself wrong, push back and explain why, then ask again.
6. Announce remaining queue and immediately start step 1 for the next finding.

When the queue is empty, give a one-paragraph summary (applied / skipped / anything worth flagging) and stop. Don't propose
extra work the user didn't ask for.
