# shellcheck shell=bash
# Shared by source.sh and insert.sh; source it.

# For "${path/#$HOME/$tilde}": bash 3.2 (macOS) keeps the backslash of \~.
# shellcheck disable=SC2034 # used by the scripts that source this file
tilde='~'

# Prints "<name>\t<description>" from the front matter of each SKILL.md
# given, one line per file, in order. Handles plain, quoted and block (>-, |)
# values; a missing field is empty.
skill_front_matter() {
	awk '
		function flush(   i, v) {
			for (i = 0; i < 2; i++) {
				v = (i == 0 ? name : desc)
				if (v ~ /^".*"$/ || v ~ /^\x27.*\x27$/) v = substr(v, 2, length(v) - 2)
				gsub(/\t/, " ", v)
				printf "%s%s", v, (i == 0 ? "\t" : "\n")
			}
		}
		FNR == 1 {
			if (NR > 1) flush()
			name = desc = ""; block = 0
			done = ($0 != "---")
			next
		}
		done { next }
		$0 == "---" { done = 1; next }
		block && /^[ \t]/ { sub(/^[ \t]+/, ""); desc = desc (desc == "" ? "" : " ") $0; next }
		{ block = 0 }
		/^name:/ { sub(/^name:[ \t]*/, ""); name = $0; next }
		/^description:/ {
			sub(/^description:[ \t]*/, "")
			if ($0 ~ /^[>|][-+]?$/ || $0 == "") { block = 1; desc = "" } else { desc = $0 }
		}
		END { if (NR > 0) flush() }
	' "$@"
}

# Prints the skill's name: the front matter's, else its directory's.
skill_name() {
	local name
	name="$(skill_front_matter "$1")"
	name="${name%%$'\t'*}"
	[[ -n "$name" ]] || name="$(basename "$(dirname "$1")")"
	printf '%s\n' "$name"
}
