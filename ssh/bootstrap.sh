#!/usr/bin/env sh
set -eu

cwd="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
root="$(dirname "${cwd}")"
. "${root}/.functions.sh"

if [ ! -d "${HOME}/.ssh" ]; then
	exit 0
fi

# ~/.ssh/config.d
mkdir --verbose --parent "${HOME}/.ssh/config.d"

# ~/.ssh/config.d/*.conf
for src in "${cwd}/config.d/"*.conf; do
	ln --verbose --symbolic --force "${src}" "${HOME}/.ssh/config.d/$(basename "${src}")"
done

# ~/.ssh/config.d/10-defaults.conf
userDefaults="${HOME}/.ssh/config.d/10-defaults.conf"
if [ ! -e "${userDefaults}" ]; then
	cp --verbose "${cwd}/config.d/10-defaults.conf.example" "${userDefaults}"
	chmod --verbose 600 "${userDefaults}"
fi

# ~/.ssh/config.d/20-hosts.conf
userHosts="${HOME}/.ssh/config.d/20-hosts.conf"
if [ ! -e "${userHosts}" ]; then
	cp --verbose "${cwd}/config.d/20-hosts.conf.example" "${userHosts}"
	chmod --verbose 600 "${userHosts}"
fi

# ~/.ssh/config
if [ ! -f "${HOME}/.ssh/config" ]; then
	touch "${HOME}/.ssh/config"
	chmod --verbose 600 "${HOME}/.ssh/config"
fi

marker='## dotfiles'
if ! grep -q "${marker}" "${HOME}/.ssh/config"; then
	dotfiles_backup_file "${HOME}/.ssh/config" "${root}/backup"

	printf '\n%s\nInclude config.d/*.conf\n' "${marker}" >> "${HOME}/.ssh/config"
fi
