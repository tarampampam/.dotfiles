#!/usr/bin/env sh
set -eu

cwd="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
root="$(dirname "${cwd}")"
. "${root}/.functions.sh"

# create a copy to a backup dir
dotfiles_backup_file "${HOME}/.curlrc" "${root}/backup"

ln --verbose --symbolic --force "${cwd}/.curlrc" "${HOME}/.curlrc"
