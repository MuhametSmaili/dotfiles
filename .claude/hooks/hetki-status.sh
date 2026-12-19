#!/bin/sh
# Reports Claude Code's state to the tmux pane it runs in as an OSC 7501 status
# report, which hetki reads. tmux 3.8 and earlier never answer Claude Code's
# OSC 7501 support query, so Claude Code does not report by itself there.
#
# Usage: hetki-status.sh <idle|working|blocked|done|error|clear> [kind]
# Always exits 0: a hook failure must never interrupt Claude Code.

[ -n "$TMUX" ] && [ -n "$TMUX_PANE" ] || exit 0

tty=$(tmux display-message -p -t "$TMUX_PANE" '#{pane_tty}' 2>/dev/null) || exit 0
[ -w "$tty" ] || exit 0

report="state=$1:app=claude-code"
[ -n "$2" ] && report="$report:kind=$2"

printf '\033]7501;%s\007' "$report" > "$tty" 2>/dev/null
exit 0
