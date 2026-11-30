#!/usr/bin/env bash
# PowerKit resets all attributes with #[none] between segments, which drops
# italics. Re-apply them so the right side matches the rest of the bar.
exec "$HOME/.local/share/tmux/plugins/tmux-powerkit/bin/powerkit-render" right | sed 's/#\[none\]/#[none,italics]/g'
