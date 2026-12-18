#!/usr/bin/env bash
# Previews a group: its skills (and declared-but-missing ones), then where it
# is linked from the pane's project and from ~/.kiro/skills.
set -euo pipefail

# shellcheck source=lib.sh
source "$(dirname "$0")/lib.sh"

group="$(trim "${1:-}")"
[[ -n "$group" ]] || exit 0
store="$HOME/.agents/skills/$group"

printf '\033[1;36m%s\033[0m  \033[2m%s\033[0m\n\n' "$group" "${store/#$HOME/$tilde}"
"$SKILLS_BIN" list "$group" | tail -n +2

# Links pointing into this group.
links() {
	local dir="$1" l
	[[ -d "$dir" ]] || return 0
	for l in "$dir"/*; do
		[[ -L "$l" ]] || continue
		case "$(readlink "$l")" in "$store/"*) printf '  %s\n' "${l##*/}" ;; esac
	done
}

for dir in ./.kiro/skills ./.claude/skills ./.agents/skills "$HOME/.kiro/skills"; do
	found="$(links "$dir")"
	if [[ -n "$found" ]]; then
		printf '\n\033[1mlinked in %s\033[0m\n%s\n' "${dir/#$HOME/$tilde}" "$found"
	fi
done

printf '\n\033[2m──\n%s\n%s\n%s\033[0m\n' \
	"tab mark · enter link → ./.kiro · alt-a link → all agents · ctrl-x unlink here" \
	"alt-g link → ~/.kiro · alt-x unlink ~/.kiro" \
	"ctrl-o install · ctrl-t update · alt-r restore · alt-d remove · ctrl-e edit groups"
