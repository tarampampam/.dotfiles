#!/usr/bin/env sh
set -eu

cwd="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
root="$(dirname "${cwd}")"
bckp="${root}/backup"
. "${root}/.functions.sh"

marker='## dotfiles ##'

# ~/.bashrc is for interactive, non-login shells; re-runs on EVERY interactive shell
if [ -f "${HOME}/.bashrc" ]; then
	mkdir --verbose --parent "${HOME}/.bashrc.d"

	# symlink each shell config fragment into a *REAL* ~/.bashrc.d dir, so machine-local fragments (e.g. 99-local.sh)
	# can live alongside the versioned ones
	for src in "${cwd}/bashrc.d/"*.sh; do
		ln --verbose --symbolic --force "${src}" "${HOME}/.bashrc.d/$(basename "${src}")"
	done

	# append one idempotent loader line sourcing every fragment on interactive start
	if ! grep -q "${marker}" "${HOME}/.bashrc"; then
		dotfiles_backup_file "${HOME}/.bashrc" "${bckp}"

		# shellcheck disable=SC2016
		printf '\nfor f in "$HOME/.bashrc.d/"*.sh; do [ -r "$f" ] && . "$f"; done; unset f %s\n\n' "${marker}" >> "${HOME}/.bashrc"
	fi
fi

# ~/.profile is for login shells, POSIX sh. PATH goes HERE (not in ~/.bashrc.d/ - login-level is set-once; no
# per-shell PATH buildup) and shell-agnostic (sh / GUI / systemd see it)
if [ -f "${HOME}/.profile" ]; then
	mkdir --verbose --parent "${HOME}/.profile.d"

	for src in "${cwd}/profile.d/"*.sh; do
		ln --verbose --symbolic --force "${src}" "${HOME}/.profile.d/$(basename "${src}")"
	done

	if ! grep -q "${marker}" "${HOME}/.profile"; then
		dotfiles_backup_file "${HOME}/.profile" "${bckp}"

		# shellcheck disable=SC2016
		printf '\nfor f in "$HOME/.profile.d/"*.sh; do [ -r "$f" ] && . "$f"; done; unset f %s\n\n' "${marker}" >> "${HOME}/.profile"
	fi
fi
