#!/usr/bin/env sh

# print an info message to stderr.
dotfiles_info() { echo "info: $*" >&2; }

# print a warning message to stderr.
dotfiles_warn() { echo "warn: $*" >&2; }

# print message to stderr and exit with code 1.
dotfiles_die() { echo "error: $* (exit with code 1)" >&2; exit 1; }

# dotfiles_backup_file <file> <backup_dir>
#
# copy a real file into <backup_dir> with a timestamped name. no-op for symlinks, directories and missing paths.
dotfiles_backup_file() {
	file="$1"
	backup_dir="$2"

	# skip symlinks, directories, missing paths
	if [ ! -f "$file" ] || [ -L "$file" ]; then
		return 0
	fi
	if [ ! -d "$backup_dir" ]; then
		mkdir -p "$backup_dir"
	fi

	dest="${backup_dir}/$(basename "$file").$(date +%Y_%m_%d__%H_%M_%S).bak"

	# avoid clobbering a backup made within the same second
	if [ -e "$dest" ]; then
		dest="${dest}.$$"
	fi

	cp --verbose -p "$file" "$dest"
}
