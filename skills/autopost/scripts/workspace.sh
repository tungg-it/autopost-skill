# Shared by the autopost helper scripts: Workspace paths and config.yaml reads.
# Sourced, not executed.

ws_dir() { echo "${WORKSPACE:-$HOME/autopost}"; }

# ws_pacing <kind> <key>: the value of pacing.<kind>.<key> in config.yaml
# (empty when absent), e.g. "[2, 5]" for pause_minutes or "20" for daily_limit.
ws_pacing() {
  local cfg
  cfg="$(ws_dir)/config.yaml"
  [ -f "$cfg" ] || return 0
  awk -v kind="$1" -v key="$2" '
    /^[^[:space:]#]/ { in_pacing = ($0 ~ /^pacing:/); in_kind = 0; next }
    in_pacing && /^  [^[:space:]#]/ { k = $1; sub(/:$/, "", k); in_kind = (k == kind); next }
    in_pacing && in_kind && $1 == key ":" { sub(/^[^:]*:[[:space:]]*/, ""); sub(/[[:space:]]*#.*$/, ""); print; exit }
  ' "$cfg"
}

# json_field <name> <json-line>: a string field's value, "null" for null.
json_field() {
  printf '%s' "$2" | sed -n -E "s/.*\"$1\":(\"([^\"]*)\"|null).*/\\2/p"
}

json_str() { # json_str <s>|"": a JSON string literal, or null when empty
  if [ -z "$1" ]; then printf 'null'; return; fi
  printf '"%s"' "$(printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g')"
}
