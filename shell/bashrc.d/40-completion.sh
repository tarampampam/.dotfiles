#!/usr/bin/env bash

# enable bash completion for npm, if installed
# link: https://docs.npmjs.com/cli/v7/commands/npm-completion
if command -v npm >/dev/null 2>&1; then
	f="${XDG_DATA_HOME:-${HOME}/.local/share}/bash-completion/completions/npm"
	[[ -s "$f" ]] || { mkdir -p "$(dirname "$f")" && npm completion > "$f" 2>/dev/null; }
	unset f
fi
