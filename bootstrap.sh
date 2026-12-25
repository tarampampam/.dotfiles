#!/usr/bin/env sh
set -eu

cwd="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
. "${cwd}/.functions.sh"

# register repo-local git hooks
[ -x "${cwd}/install-githooks.sh" ] && "${cwd}/install-githooks.sh"

# lookup for all bootstrap.sh scripts in subdirectories and execute them in case they are executable (without
# execution bit set they will be skipped, kinda "disabled"). fast-failed if any of the bootstrap scripts fails.
# command-line arguments are passed to the each bootstrap script.
for dir in "$cwd"/*/; do
	if [ ! -d "$dir" ]; then
		continue;
	fi

	toolBootstrap="${dir}bootstrap.sh";
	if [ ! -f "$toolBootstrap" ]; then
		continue;
	fi

	if [ ! -x "$toolBootstrap" ]; then
		dotfiles_warn "$toolBootstrap is not executable, skipping"

		continue;
	fi

	dotfiles_info "running $toolBootstrap"

	"$toolBootstrap" "$@"
done
