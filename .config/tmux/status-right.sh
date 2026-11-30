#!/usr/bin/env bash
# Italicize only the text of each PowerKit plugin segment, leaving icons upright.
# A rendered segment is: ...#[none]#[fg=..]<icon> #[fg=..]<sep>#[none]#[fg=..]<text>
# so the second #[none]#[fg=..] tag per segment (the first if there is no icon)
# starts the text.
exec "$HOME/.local/share/tmux/plugins/tmux-powerkit/bin/powerkit-render" right | perl -pe '
  my @segs = split /(?=#\[range=user\|)/, $_;
  for my $s (@segs) {
    my $n = () = $s =~ /#\[none\]#\[fg=/g;
    next unless $n;
    my $i = 0;
    $s =~ s/#\[none\](#\[fg=)/ ++$i == $n ? "#[none,italics]$1" : "#[none]$1" /ge;
  }
  $_ = join "", @segs;
'
