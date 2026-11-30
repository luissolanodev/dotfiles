---
name: dotfiles
description: Use when the user asks to change, add to, check, or commit their dotfiles, or touches shell config (fish, zsh, env vars, PATH, abbreviations, plugins), the Brewfiles, or anything under ~/.config tracked by the bare repo at ~/.dotfiles.
---

# Dotfiles

macOS only. Bare git repo at `~/.dotfiles`, work tree `$HOME`. The user runs fish at home
and zsh at work (work only allows zsh), and wants both shells to behave the same.

The user drives decisions here. Show what exists, wait for their call, and only recommend
when asked.

## Git

```bash
git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME <subcommand>
```

The user's shells wrap this as `dot`. Untracked files are hidden (`status.showUntrackedFiles no`),
so new files never show up in `status` until added.

- Stage files explicitly by path. Never `git add .` or `git add -A`.
- Conventional commits, one line, no body, no parentheses in the scope:
  `feat: add zsh setup`, `chore: update ghostty config`. Not `chore(ghostty): ...`.
- Confirm the commit message with the user before committing. Ask before pushing.
- Stage only the files touched for the task. If `dot status` shows other modified files, leave
  them out and mention them to the user.

## Where things live

| What | File |
|---|---|
| Shared env vars (both shells) | `~/.config/shell/env.sh` |
| Per-machine / private env (untracked, git-ignored) | `~/.config/shell/local.sh` |
| fish | `~/.config/fish/` (`config.fish`, `conf.d/`, `functions/`, `fish_plugins`) |
| zsh entry point | `~/.zshenv` (only sets `ZDOTDIR`, sources `$ZDOTDIR/.zshenv`) |
| zsh | `~/.config/zsh/` (`.zshenv`, `.zprofile`, `.zshrc`, `.zsh_plugins.txt`, `functions/`) |
| Packages | `~/.config/homebrew/Brewfile` (shared), `Brewfile.personal` (personal Mac only) |
| Prompt | starship, `~/.config/starship.toml` (tokyo-night preset) |
| tmux | `~/.config/tmux/tmux.conf`; TPM + plugins auto-install to `~/.local/share/tmux/plugins` (untracked). powerkit needs Homebrew bash 5 ahead of `/bin` in PATH |
| Other tracked config | `ghostty/`, `aerospace/`, `borders/`, `bat/`, `~/.claude/` |

Not in this repo: nvim (its own repo at `~/.config/nvim`), plugin code
(`~/.local/share/fisher`, `~/.local/share/antidote`, `~/.local/share/tmux/plugins`), history and caches.

## Parity rule

Before editing any config, ask: can this behave differently on the fish machine and the zsh
machine? If so, apply it to both in the same change, or say explicitly why it only applies to one.

Already shared (edit once): `starship.toml`, `env.sh`, tmux, ghostty, Brewfile. Needs a
counterpart in each shell: colors and highlighting, keybindings, completions, prompt hooks,
anything under `fish/` or `zsh/`. When a setting is mirrored, leave a "keep in sync with ..."
comment on both sides.

Every shell-facing change lands in both shells in the same change. Where each kind goes:

| Change | fish | zsh |
|---|---|---|
| Env var | `env.sh` (shared) | `env.sh` (shared) |
| PATH entry | `fish_add_path` in `config.fish` | `path=(...)` in `.zprofile` |
| Function | `fish/functions/<name>.fish` | `zsh/functions/<name>` (autoloaded body) |
| Short alias | function or `abbr` in `config.fish` | `alias` in `.zshrc` |
| Abbreviation | `abbr` in `config.fish` | `abbr -S -qq` in `.zshrc` (add `--force` if it shadows a command) |
| Plugin | `fisher install`, which updates `fish_plugins` | line in `.zsh_plugins.txt` |
| Tool init (zoxide, starship) | `conf.d/<tool>.fish` | `eval "$(<tool> init zsh)"` in `.zshrc` |
| CLI tool or app | `Brewfile` / `Brewfile.personal` | same |
| Autosuggestion / syntax colors | `set -g fish_color_*` in `config.fish` | `ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE`, `ZSH_HIGHLIGHT_STYLES[...]` in `.zshrc` (after the antidote load) |
| Keybinding | `bind` in `config.fish` | `bindkey` in `.zshrc` |

Node is nvm in both: nvm.fish in fish (default set by `nvm_default_version` in `conf.d/env.fish`),
nvm-sh in zsh (`NVM_DIR=$XDG_CONFIG_HOME/nvm`). Don't swap in mise or fnm; work doesn't allow them.

## Rules

- `env.sh` and `local.sh` hold only plain `export KEY=value` lines. fish sources them, so no
  conditionals, no `$(...)`, no PATH edits.
- Secrets and work-specific values (certs, proxies, tokens, company URLs) go in `local.sh`, never
  in a tracked file.
- Never commit generated files: plugin output, `fish_variables`, `.DS_Store`, caches, history.
- fish `conf.d/` loads alphabetically: `brew.fish`, then `env.fish`, then `fisher.fish`
  (which loads plugin conf.d). Keep env before fisher so nvm sees its default.
- zsh PATH goes in `.zprofile`, not `.zshenv`: macOS `path_helper` reorders PATH after `.zshenv`.
- Homebrew lives at `/opt/homebrew` here and `~/homebrew` at work; both shells check both.
- When scripting edits to files with Nerd Font icons (`starship.toml`), match by structure, not
  by the icon characters (they look empty and silently fail to match). Grep afterwards to
  confirm the edit landed.

## Verify before reporting done

Test in a clean environment, since the current shell carries old variables:

```bash
env -i HOME=$HOME TERM=xterm-256color USER=$USER PATH=/usr/bin:/bin /opt/homebrew/bin/fish -i -c '<checks>'
env -i HOME=$HOME TERM=xterm-256color USER=$USER PATH=/usr/bin:/bin /bin/zsh -lic '<checks>'
fish -n <file>    # syntax
zsh -n <file>     # syntax
brew bundle check --global
```

A variable being set doesn't mean the style renders. macOS zsh 5.9 (the work machine) has no
`italic` in `region_highlight`, only `bold`, `standout`, `underline`, `fg=`, `bg=`. An invalid
attribute in `ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE` / `ZSH_HIGHLIGHT_STYLES` breaks the highlight
(suggestion stays gray after accepting). Check a style against `man zshzle`, not just by echoing it.
Italics in zsh need a newer zsh; starship italics are plain ANSI and work everywhere.

Only the machine you're on can be tested (fish at home, zsh in a clean env). In the final
report, say what was verified and what wasn't, e.g. "verified: fish and zsh here; not verified
on the work machine (`~/homebrew`)".
