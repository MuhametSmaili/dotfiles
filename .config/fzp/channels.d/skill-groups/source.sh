#!/usr/bin/env bash
# Lists skill groups as "<group>\t<count>\t<state>\t<linked>\t<skills>",
# padded for --tabstop=1 and coloured by state.
set -euo pipefail

# shellcheck source=lib.sh
source "$(dirname "$0")/lib.sh"

green=$'\033[32m' yellow=$'\033[33m' dim=$'\033[2m' cyan=$'\033[36m' reset=$'\033[0m'

SKILLS_TSV=1 "$SKILLS_BIN" status | while IFS=$'\t' read -r group count state linked names; do
	# status prints "-" for empty fields: read would merge adjacent tabs.
	[[ "$linked" != - ]] || linked=""
	[[ "$names" != - ]] || names=""
	case "$state" in
	installed) color="$green" ;;
	missing*) color="$yellow" ;;
	*) color="$dim" ;;
	esac
	# Pad the visible text, then wrap it in colour, so columns line up.
	printf '%-10s\t%3s\t%s%-14s%s\t%s%-18s%s\t%s%s%s\n' \
		"$group" "$count" \
		"$color" "$state" "$reset" \
		"$cyan" "$linked" "$reset" \
		"$dim" "$names" "$reset"
done
