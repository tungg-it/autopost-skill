# Agent registry.
#
# Every supported agent is one descriptor file lib/agents/<id>.sh defining
# these functions (prefix "agent_<id>_"):
#
#   label              human-readable name, e.g. "Claude Code"
#   detect             exit 0 when the agent is installed on this machine
#   skills_dir         print the directory the agent loads skills from
#   mcp_get NAME       exit 0 when MCP server NAME is registered, printing
#                      its registration (command and args) on stdout
#   mcp_add NAME CMD.. register MCP server NAME running CMD..
#   mcp_remove NAME    unregister MCP server NAME
#
# Adding an agent means adding one descriptor file; nothing else changes.

AGENTS_DIR="$AUTOPOST_ROOT/lib/agents"

for _f in "$AGENTS_DIR"/*.sh; do
  # shellcheck disable=SC1090
  . "$_f"
done
unset _f

# agents_all: print every known agent id.
agents_all() {
  local f
  for f in "$AGENTS_DIR"/*.sh; do
    basename "$f" .sh
  done
}

# agents_detected: print ids of agents installed on this machine.
agents_detected() {
  local id
  for id in $(agents_all); do
    if agent_call "$id" detect; then echo "$id"; fi
  done
}

agents_all_labels() {
  local id out=""
  for id in $(agents_all); do
    out="${out:+$out, }$(agent_call "$id" label)"
  done
  echo "$out"
}

# agent_call <id> <op> [args..]: invoke one descriptor operation.
agent_call() {
  local id="$1" op="$2"
  shift 2
  "agent_${id}_${op}" "$@"
}
