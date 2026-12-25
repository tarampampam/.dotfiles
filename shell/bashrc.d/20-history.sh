#!/usr/bin/env bash

# append history after every command, not only on shell exit (survives crashes, concurrent sessions)
# link: https://askubuntu.com/a/67306
shopt -s histappend
PROMPT_COMMAND="${PROMPT_COMMAND:+$PROMPT_COMMAND; }history -a"
