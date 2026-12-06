# Output helpers shared by autopost.sh sub-commands.

say()  { printf '%s\n' "$*"; }
warn() { printf 'warning: %s\n' "$*" >&2; }

workspace_dir()       { echo "${WORKSPACE:-$HOME/autopost}"; }
browser_profile_dir() { echo "$(workspace_dir)/.browser-profile"; }
