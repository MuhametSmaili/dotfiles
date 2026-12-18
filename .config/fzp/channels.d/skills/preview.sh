#!/usr/bin/env bash
# Previews a skill: its description, then the SKILL.md body without the
# front matter. $1 is the SKILL.md path, $2 the description.
set -euo pipefail

file="$1"
desc="${2:-}"
width="${FZF_PREVIEW_COLUMNS:-80}"
# bash 3.2 (macOS) keeps the backslash of "${file/#$HOME/\~}".
tilde='~'

printf '\033[1;36m%s\033[0m\n' "${file/#$HOME/$tilde}"
if [[ -n "$desc" ]]; then
	printf '\n%s\n' "$desc" | fold -s -w "$width"
fi
rule=""
for ((i = 0; i < width; i++)); do rule+="─"; done
printf '\033[2m%s\033[0m\n' "$rule"

# Drop the front matter (from the first line's --- to the next ---).
body() {
	awk 'NR == 1 && $0 == "---" { fm = 1; next } fm && $0 == "---" { fm = 0; next } !fm' "$file"
}

if command -v bat >/dev/null 2>&1; then
	body | bat --color=always --style=plain --language=markdown --line-range :200
else
	body | sed -n '1,200p'
fi
