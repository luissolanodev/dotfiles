#!/usr/bin/env bash
# Italicize only the session and window names, so Nerd Font icons stay upright.
# Run after PowerKit has set its formats.
fmt() { tmux set -g "$1" "$(tmux show -gv "$1" | sed "s/$2/#[italics]$2#[noitalics]/")"; }
fmt status-left '#S'
fmt window-status-format '#W'
fmt window-status-current-format '#W'
