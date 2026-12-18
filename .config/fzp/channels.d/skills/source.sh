#!/usr/bin/env bash
# Lists agent skills as
# "<scope>\t<group/name>\t<summary>\t<SKILL.md path>\t<description>".
#
# A skill is a directory with a SKILL.md. Directories without one are groups
# (~/.agents/skills/slidev/slidev-export, ~/.kiro/tpsdn/skills/shared/nft/...)
# and are searched up to four levels deep; the group is shown dimmed before
# the name, so typing it filters the list. The summary is the description's
# first sentence, cut to fit.
#
# Project skills (under FZP_PANE_CWD) come first, then the global ones. A
# skill reached twice, such as ~/.kiro/skills from inside the dotfiles, is
# listed once, under its global ~/ label.
set -euo pipefail

# shellcheck source=lib.sh
source "$(dirname "$0")/lib.sh"

cwd="${FZP_PANE_CWD:-$PWD}"
global_roots=(
	"$HOME/.kiro/skills"
	"$HOME/.kiro/tpsdn/skills"
	"$HOME/.agents/skills"
	"$HOME/.claude/skills"
)
project_roots=(
	"$cwd/.kiro/skills"
	"$cwd/.agents/skills"
	"$cwd/.claude/skills"
)
max_depth=4
# Names longer than this push their row's summary to the right.
max_name_width=40

files=() groups=() scopes=() projects=()

# walk DIR GROUP DEPTH SCOPE IS_PROJECT
walk() {
	local dir="$1" group="$2" depth="$3" scope="$4" is_project="$5" sub name
	for sub in "$dir"/*/; do
		sub="${sub%/}"
		[[ -d "$sub" ]] || continue
		name="${sub##*/}"
		if [[ -s "$sub/SKILL.md" ]]; then
			files+=("$sub/SKILL.md") groups+=("$group") scopes+=("$scope") projects+=("$is_project")
		elif ((depth < max_depth)) && [[ "$name" != node_modules ]]; then
			walk "$sub" "${group:+$group/}$name" $((depth + 1)) "$scope" "$is_project"
		fi
	done
}

# Global roots first, so that a skill also reached from the project keeps its
# ~/ label. ~/.kiro/tpsdn/skills -> ~/.kiro/tpsdn, <cwd>/.agents/skills -> ./.agents
for root in "${global_roots[@]}"; do
	[[ -d "$root" ]] || continue
	scope="${root%/skills}"
	walk "$root" "" 1 \~/"${scope#"$HOME"/}" 0
done
for root in "${project_roots[@]}"; do
	[[ -d "$root" ]] || continue
	scope="${root%/skills}"
	walk "$root" "" 1 "./${scope#"$cwd"/}" 1
done
((${#files[@]})) || exit 0

# One realpath and one awk for all files keeps the list quick to open.
# Bash 3.2 compatible (macOS /bin/bash): no mapfile, no associative arrays.
real_files=()
while IFS= read -r path; do real_files+=("$path"); done < <(realpath -- "${files[@]}")
seen=$'\n'
keep=()
for i in "${!files[@]}"; do
	case "$seen" in *$'\n'"${real_files[i]}"$'\n'*) continue ;; esac
	seen+="${real_files[i]}"$'\n'
	keep+=("$i")
done

kept_files=()
for i in "${keep[@]}"; do kept_files+=("${files[i]}"); done
meta=()
while IFS= read -r line; do meta+=("$line"); done < <(skill_front_matter "${kept_files[@]}")

dim=$'\033[2m' reset=$'\033[0m'
width_scope=0 width_name=0
rows=() widths=()
for n in "${!keep[@]}"; do
	i="${keep[n]}"
	file="${files[i]}" group="${groups[i]}" scope="${scopes[i]}"
	# Not read with IFS=$'\t': a tab is whitespace to read, so an empty name
	# would swallow the description.
	name="${meta[n]%%$'\t'*}" desc="${meta[n]#*$'\t'}"
	[[ -n "$name" ]] || name="$(basename "$(dirname "$file")")"

	summary="${desc%%. *}"
	((${#summary} <= 70)) || summary="${summary:0:69}…"

	shown="$name" label="$name"
	if [[ -n "$group" ]]; then
		shown="$group/$name"
		label="$dim$group/$reset$name"
	fi
	((${#shown} <= width_name || ${#shown} > max_name_width)) || width_name=${#shown}
	((${#scope} <= width_scope)) || width_scope=${#scope}

	# Project rows sort before global ones; the sort is stable otherwise.
	rows+=("$((1 - projects[i]))"$'\t'"$scope"$'\t'"$label"$'\t'"$summary"$'\t'"$file"$'\t'"$desc")
	widths+=("${#shown}")
done

# Pad scope and name so the columns line up (fzf runs with --tabstop=1); the
# name's visible width leaves out the dim escape codes.
for n in "${!rows[@]}"; do
	IFS=$'\t' read -r order scope label rest <<<"${rows[n]}"
	pad=$((width_name - widths[n]))
	((pad > 0)) || pad=0
	printf '%s\t%-*s\t%s%*s\t%s\n' "$order" "$width_scope" "$scope" "$label" "$pad" '' "$rest"
done | sort -s -t $'\t' -k1,1 | cut -f2-
