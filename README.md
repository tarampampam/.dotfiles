# 🔧 .dotfiles

My Linux dotfiles. Modular, idempotent, secrets-free.

`bootstrap.sh` at the root is the orchestrator. It walks every subdir and runs that dir's `bootstrap.sh` if it's
executable. No exec bit == disabled, skipped.

Symlinks are used where it possible, so to deliver changes to all my machines I just edit required files, git
commit/push, and pull on the other machines. Sometimes - re-bootstrap.

## Install

```shell
git clone git@github.com:tarampampam/.dotfiles.git ~/.dotfiles
~/.dotfiles/install-githooks.sh # one-shot (do this right after clone)
~/.dotfiles/bootstrap.sh        # apply everything

nano ~/.gitconfig.d/auth.conf      # edit your git identity
nano ~/.ssh/config.d/20-hosts.conf # optional, edit your ssh hosts
```

Everything personal (git identity, ssh hosts and keys, local overrides) stays in untracked local files that bootstrap
creates once from `*.example` templates and then never touches again. They are **plain files, NOT symlinks**.

That means **nothing backs them up but you**. The repo won't save your ass. Back up at least these yourself, somewhere
safe, now:

- `~/.gitconfig.d`
- `~/.ssh`

> The repo also drops its own backups into `./backup/` (gitignored) before clobbering any existing file - but treat
> that as a convenience, not a backup strategy.

## Keep in mind

- `shell/bashrc.d/*` need a `.sh` extension, not an exec bit.
- PATH / env changes in `shell/profile.d/10-path.sh` need a re-login coz they are loaded via `~/.profile`
- Git identity - edit `~/.gitconfig.d/auth.conf` (the real file)
- SSH config load order is load-bearing
