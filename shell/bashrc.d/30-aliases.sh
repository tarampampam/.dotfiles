#!/usr/bin/env bash

# enable aliases to be sudo'ed
alias sudo='sudo '

# System
alias ll='ls -alFh'
alias la='ls -Alh'
alias l='ls -CFlh'
alias untar='tar -xvf'
alias watch='watch -n 0.3 -c'
alias swap-reset='sudo swapoff -a; sudo swapon -a'
alias my-ip='dig +short myip.opendns.com @resolver1.opendns.com'
alias '..'='cd ..'
alias '...'='cd ../..'

# Git
alias gp='git pull --rebase --prune'

# Golang
alias gl='golangci-lint'
