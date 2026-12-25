#!/usr/bin/env bash

# Prints the current git "location" - branch name, else exact tag, else short SHA, else "(unknown)".
__bash_prompt_git_where_am_i() {
	command -v git >/dev/null 2>&1 || return 1

	# on a branch - print its short name and stop
	git symbolic-ref --quiet --short HEAD 2>/dev/null && return 0

	# continue only if we are actually inside a repo
	git rev-parse --git-dir >/dev/null 2>&1 || return 1

	# detached HEAD - prefer an exact tag, then a short SHA
	git describe --tags --exact-match HEAD 2>/dev/null ||
		git rev-parse --short HEAD 2>/dev/null ||
		echo '(unknown)'

	return 0
}

# Prints one worktree-state flag by priority - '+' staged, '!' unstaged, '?' untracked.
__bash_prompt_git_state() {
	command -v git >/dev/null 2>&1 || return 1

	if [ "$(git rev-parse --is-inside-work-tree 2>/dev/null)" != true ]; then
		return 1
	fi

	# uncommitted changes in the index
	if ! git diff --no-ext-diff --quiet --ignore-submodules --cached 2>/dev/null; then
		echo '+'
	# unstaged changes
	elif ! git diff --no-ext-diff --quiet --ignore-submodules 2>/dev/null; then
		echo '!'
	# untracked files
	elif [ -n "$(git ls-files --others --exclude-standard --directory --no-empty-directory -- ':/*' 2>/dev/null)" ]; then
		echo '?'
	fi

	return 0
}

# PROMPT_COMMAND hook - stash $? of the last command before anything clobbers it.
# NOTE: Must run first in the PROMPT_COMMAND chain.
declare __bash_prompt_exit_code
__bash_prompt_save_exit_code() {
	__bash_prompt_exit_code=$?
}

# Returns the current time in milliseconds since the epoch.
__bash_prompt_current_time_ms() {	date +%s%3N; }

# PROMPT_COMMAND hook - compute elapsed time of the command just finished.
declare __bash_prompt_started_at='' __bash_prompt_elapsed_ms
__bash_prompt_stop_timer() {
	# __bash_prompt_started_at is set by PS0 (below) only when a command actually runs; empty (bare Enter) -> no elapsed;
	# clears the start marker afterwards

	if [[ -n "${__bash_prompt_started_at:-}" ]]; then
		__bash_prompt_elapsed_ms=$(( $(__bash_prompt_current_time_ms) - __bash_prompt_started_at ))
	else
		unset -v __bash_prompt_elapsed_ms
	fi

	__bash_prompt_started_at=''
}

# PROMPT_COMMAND hook - assemble PS1 from conditional segments.
declare __bash_prompt_git_ref # global on purpose - PS1 references it at redraw, see [ git ] below
__bash_prompt_ps1() {
	local cReset='\[\e[0m\]'                     # reset
	local cUser='\[\e[0;38;5;242;48;5;235m\]'    # fg: gray, bg: near-black
	local cPath='\[\e[0;38;5;252;48;5;238m\]'    # fg: light gray, bg: dark gray
	local cPrompt='\[\e[0;38;5;32m\]'            # fg: blue, bg: default
	local cGit='\[\e[0;38;5;255;48;5;65m\]'      # fg: white, bg: green
	local cTime='\[\e[0;38;5;234;48;5;32m\]'     # fg: near-black, bg: blue
	local cExitCode='\[\e[0;38;5;210;48;5;88m\]' # fg: pink, bg: dark red

	local result=''

	# [ exit code ] (only on failure)
	if [[ "${__bash_prompt_exit_code:-0}" -ne 0 ]]; then
		result+="${cExitCode} ${__bash_prompt_exit_code} "
	fi

	# [ elapsed ] (only for commands slower than N ms)
	if (( ${__bash_prompt_elapsed_ms:-0} > 50 )); then
		result+="${cTime} ${__bash_prompt_elapsed_ms}ms "
	fi

	# [ user@host ]
	result+="${cUser} \u@\h "

	# [ path ]
	if [[ -n "${debian_chroot:-}" ]]; then
		result+="${cPath} (\$debian_chroot) \w "
	else
		result+="${cPath} \w "
	fi

	# [ git ]
	# SECURITY: command injection via branch name. promptvars (on by default) makes bash re-expand $(...), `...`, ${...}
	# in PS1text on *every* redraw, so a branch named '$(touch${IFS}PWNED)' would execute on mere prompt render.
	# GUARD: stash the ref in a global and embed the literal '${__bash_prompt_git_ref}' (note the \$) - ${var} is
	# expanded once and its value is NOT re-scanned, so the ref never executes. Same technique as git's git-prompt.sh.
	__bash_prompt_git_ref=$(__bash_prompt_git_where_am_i)
	if [[ -n "${__bash_prompt_git_ref:-}" ]]; then
		result+="${cGit} \${__bash_prompt_git_ref} "

		# state flag is a fixed set from our own code (not external input) -> no injection risk, safe to embed by value
		local gitState
		gitState=$(__bash_prompt_git_state)
		if [[ -n "${gitState:-}" ]]; then
			result+="${gitState} "
		fi
	fi

	# newline
	result+="${cReset}\n"

	# prompt char - '\$' renders as '#' for root, '$' otherwise
	result+="${cPrompt}\\\$${cReset} "

	PS1="$result" # set the PS1 variable
}

# PS0 is expanded **AFTER** a command is read but before it runs. '${x:0:LEN}' expands to empty while its LEN
# arithmetic assigns the start time as a side effect - i.e. start the timer, print nothing. Not evaluated on an empty
# line, so bare Enter leaves __bash_prompt_started_at empty.
# shellcheck disable=SC2016
PS0='${__bash_prompt_started_at:0:$((__bash_prompt_started_at=$(__bash_prompt_current_time_ms),0))}'

# Wire the hooks (guard prevents duplicating the chain on re-source).
if [[ "${PROMPT_COMMAND:-}" != *__bash_prompt_ps1* ]]; then
	PROMPT_COMMAND="__bash_prompt_save_exit_code; __bash_prompt_stop_timer${PROMPT_COMMAND:+; ${PROMPT_COMMAND}}; __bash_prompt_ps1"
fi
