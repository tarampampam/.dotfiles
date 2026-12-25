#!/usr/bin/env sh

# HEADS UP: this is sourced at LOGIN (~/.profile), not per shell. editing it won't hit already-running shells or
# GUI apps - their env was frozen at graphical login. log out and back in (or reboot) to re-run ~/.profile so the
# whole session picks up the new PATH.
# it's not a bug - that's the price of setting env once at login level so everything (GUI, systemd, sh, any terminal)
# inherits it, instead of re-running on every shell.

for dir in \
	"${HOME}/.scripts" \
	"${HOME}/bin" \
	"${HOME}/.local/bin" \
	"${HOME}/Arduino/cli" \
	"${HOME}/go/bin" \
	"${HOME}/.config/composer/vendor/bin" \
	"/usr/local/go/bin" \
	"$(printf '%s\n' /usr/lib/go-1.*/bin | sort -V | tail -n 1)"; do
	if [ -d "$dir" ]; then
		case ":${PATH}:" in
			*":${dir}:"*) ;;            # already present, skip
			*) PATH="${dir}:${PATH}" ;; # prepend
		esac
	fi
done
unset dir

export PATH
