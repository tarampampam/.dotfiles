#!/usr/bin/env sh
set -eu

cwd="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
root="$(dirname "${cwd}")"
. "${root}/.functions.sh"

if [ -d "${HOME}/.claude" ]; then
	# ~/.claude/CLAUDE.md
	dotfiles_backup_file "${HOME}/.claude/CLAUDE.md" "${root}/backup"
	ln --verbose --symbolic --force "${cwd}/claude/CLAUDE.md" "${HOME}/.claude/CLAUDE.md"

	# ~/.claude/commands/*.md
	mkdir --verbose --parent "${HOME}/.claude/commands"
	for src in "${cwd}/claude/commands/"*.md; do
		ln --verbose --symbolic --force "${src}" "${HOME}/.claude/commands/$(basename "${src}")"
	done

	# ~/.claude/rules/*.md
	mkdir --verbose --parent "${HOME}/.claude/rules"
	for src in "${cwd}/claude/rules/"*.md; do
		ln --verbose --symbolic --force "${src}" "${HOME}/.claude/rules/$(basename "${src}")"
	done
fi
