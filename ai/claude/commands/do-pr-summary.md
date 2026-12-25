---
description: Analyze all changes on the current branch (vs merge-base) and write a copy-paste-ready PR description
argument-hint: "[optional note on what was done, to focus the analysis]"
allowed-tools: Read, Bash(git log:*), Bash(git diff:*), Bash(git status:*), Bash(git merge-base:*), Bash(git rev-parse:*), Bash(git symbolic-ref:*), Bash(git branch:*), Bash(git show:*)
---

Write a pull request description from the actual changes on the current branch.

`$ARGUMENTS`, if present, is the user's note on what was done - a hint to focus on, not ground truth. The diff is
ground truth; check the hint against it.

## Scope

- Compare the current branch against its merge-base with the repo's default branch (resolve the
  default from the remote HEAD; fall back to `main`/`master`). If `$ARGUMENTS` gives an explicit
  base ref, use that instead.
- Include everything that would land in the PR: the committed range **plus** staged and unstaged work.

## Understand before writing

Investigate the changes yourself. Get the shape first (which areas moved and how much), then read the substantive
diffs; skip noise (lockfiles, generated or vendored files, pure formatting) unless it's the point of the PR. For each
real change, work out the before->after and what it affects. Goal: understand what changed well enough to describe its
essence without re-reading.

## Write

English, semi-casual, factual. Describe **what** changed (the essence), not the motivation. Never reference file
paths, line numbers, identifiers, or commit hashes.

- Small change → title + one short paragraph.
- Large change → title + short summary paragraph + a bullet list of the key changes (group related
  work into single bullets; don't enumerate every tweak).

No slop, no filler, none of "robust/elegant/seamless/comprehensive/powerful". Plain title, no emoji, no `feat:`/`fix:`
prefix. Write as concisely, succinctly, and to the point as possible.

No em dashes. No arrows (`→`), no decorative Unicode, no emoji. Bold/italic only for a genuinely critical caveat, and
rarely; default to plain prose. Prefer `-` over `:` in text.

## Deliver

Output one Markdown block the user can copy as-is, starting with the PR title as an H1. Nothing before or after it.
