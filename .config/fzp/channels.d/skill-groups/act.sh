#!/usr/bin/env bash
# Runs a `skills` command on the marked groups from the pane's directory.
#
#   act.sh link|link-all|link-global|unlink|unlink-global   GROUP...  (quiet, for execute-silent)
#   act.sh install|update|restore|remove                    GROUP...  (shows output, waits)
#   act.sh edit
set -uo pipefail

# shellcheck source=lib.sh
source "$(dirname "$0")/lib.sh"

action="$1"
shift
groups=()
for g in "$@"; do
	g="$(trim "$g")"
	[[ -n "$g" ]] && groups+=("$g")
done

pause() {
	printf '\n\033[2mpress any key to go back\033[0m'
	read -rsn1 _ </dev/tty
}

case "$action" in
link) exec "$SKILLS_BIN" link -t kiro "${groups[@]}" ;;
link-all) exec "$SKILLS_BIN" link -t all "${groups[@]}" ;;
link-global) exec "$SKILLS_BIN" link -g -t kiro "${groups[@]}" ;;
unlink) exec "$SKILLS_BIN" unlink -t all "${groups[@]}" ;;
unlink-global) exec "$SKILLS_BIN" unlink -g -t kiro "${groups[@]}" ;;
install | update | restore)
	clear
	"$SKILLS_BIN" "$action" "${groups[@]}"
	pause
	;;
remove)
	clear
	printf 'Remove %s (skills and lock files)? [y/N] ' "${groups[*]}"
	read -rn1 answer </dev/tty
	echo
	if [[ "$answer" == [yY] ]]; then
		"$SKILLS_BIN" remove "${groups[@]}"
		pause
	fi
	;;
edit) "${EDITOR:-nvim}" "$(readlink -f "$SKILLS_BIN")" </dev/tty >/dev/tty ;;
*)
	echo "act.sh: unknown action $action" >&2
	exit 1
	;;
esac
