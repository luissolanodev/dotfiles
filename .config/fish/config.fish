if status is-interactive
    abbr --erase dst dss dcd dps # Clean if exists
    abbr dst 'dot status'
    abbr dss 'dot status --short'
    abbr dcd 'dot commit -m'
    abbr dps 'dot push'
    abbr da 'dot add'
    abbr dd 'dot diff'
    abbr dlog 'dot log --oneline --decorate --color --graph'
end

fish_add_path ~/.local/bin
fish_add_path $PNPM_HOME
fish_add_path $CARGO_HOME/bin

# Italic accents (Dank Mono). Keep in sync with ZSH_HIGHLIGHT_STYLES in zsh/.zshrc.
set -g fish_color_autosuggestion brblack --italics
set -g fish_color_comment brblack --italics
set -g fish_color_keyword blue --italics
set -g fish_color_option cyan --italics
