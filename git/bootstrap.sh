#!/usr/bin/env sh
set -eu

cwd="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
root="$(dirname "${cwd}")"
bckp="${root}/backup"
. "${root}/.functions.sh"

# ~/.gitignore
dotfiles_backup_file "${HOME}/.gitignore" "${bckp}"
ln --verbose --symbolic --force "${cwd}/gitignore" "${HOME}/.gitignore"

# ~/.gitconfig.d
mkdir --verbose --parent "${HOME}/.gitconfig.d"

# symlink the tracked *.conf segments
for src in "${cwd}/gitconfig.d/"*.conf; do
	ln --verbose --symbolic --force "${src}" "${HOME}/.gitconfig.d/$(basename "${src}")"
done

# ~/.gitconfig.d/auth.conf
authConf="${HOME}/.gitconfig.d/auth.conf"
if [ ! -e "${authConf}" ]; then
	cp --verbose "${cwd}/gitconfig.d/auth.conf.example" "${authConf}"
fi

gitconfig="${HOME}/.gitconfig"

if [ ! -f "${gitconfig}" ]; then
	touch "${gitconfig}"
fi

marker='## dotfiles ##'
if ! grep -q "${marker}" "${gitconfig}"; then
	dotfiles_backup_file "${gitconfig}" "${bckp}"

	text='[include]'
	for seg in "${HOME}/.gitconfig.d/"*.conf; do
		if [ -e "${seg}" ]; then
			text="$(printf '%s\n\tpath = %s\n' "${text}" "${seg#"${HOME}/"}")"
		fi
	done

	printf '%s\n%s\n%s\n\n%s\n' \
		"${marker} start ##" \
		"${text}" \
		"${marker}  end  ##" \
		"$(cat "${gitconfig}")" > "${gitconfig}"
fi
