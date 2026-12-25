#!/usr/bin/env sh
set -eu

cwd="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"

# git refuses to run a hook without the executable bit
chmod +x "${cwd}/.githooks/pre-commit"

# point git at the tracked hooks dir
git -C "${cwd}" config core.hooksPath .githooks
