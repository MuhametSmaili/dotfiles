# shellcheck shell=bash
# Shared by the skill-groups scripts; source it.

export SKILLS_BIN="${XDG_CONFIG_HOME:-$HOME/.config}/scripts/skills"

# For "${path/#$HOME/$tilde}": bash 3.2 (macOS) keeps the backslash of \~.
# shellcheck disable=SC2034 # used by the scripts that source this file
tilde='~'

# Run from the pane's directory, so links land in its project.
cd "${FZP_PANE_CWD:-$PWD}" 2>/dev/null || true

# Strips the column padding that source.sh adds.
trim() {
	local s="$1"
	s="${s#"${s%%[![:space:]]*}"}"
	printf '%s' "${s%"${s##*[![:space:]]}"}"
}
