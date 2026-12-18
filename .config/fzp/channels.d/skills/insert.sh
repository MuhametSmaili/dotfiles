#!/usr/bin/env bash
# Builds a reference to the picked skills and pastes it into the pane in
# FZP_PANE_ID (the agent's prompt), or copies it.
#
#   insert.sh paste|copy mention|name SKILL.md...
#
# "mention" names each skill and adds its path, so agents that do not load
# that skills directory can still read it; "name" is the bare names.
set -euo pipefail

# shellcheck source=lib.sh
source "$(dirname "$0")/lib.sh"

action="$1" style="$2"
shift 2
(($#)) || exit 0

refs=()
for file in "$@"; do
	name="$(skill_name "$file")"
	case "$style" in
	name) refs+=("$name") ;;
	*) refs+=("$name (${file/#$HOME/$tilde})") ;;
	esac
done

joined="${refs[0]}"
for ref in "${refs[@]:1}"; do
	joined+=", $ref"
done

if [[ "$style" == name ]]; then
	text="$joined"
elif (($# == 1)); then
	text="Use the $(skill_name "$1") skill (${1/#$HOME/$tilde})."
else
	text="Use these skills: $joined."
fi
text+=" "

if [[ "$action" == paste && -n "${FZP_PANE_ID:-}" ]]; then
	# paste-buffer -p sends a bracketed paste when the agent's TUI asks for
	# one, so the text lands in the prompt as typed input, not keystrokes.
	if tmux set-buffer -b fzp-skill -- "$text" 2>/dev/null &&
		tmux paste-buffer -p -d -b fzp-skill -t "$FZP_PANE_ID" 2>/dev/null; then
		exit 0
	fi
fi

printf '%s' "$text" | "$FZP_CONFIG_DIR/lib/copy.sh"
