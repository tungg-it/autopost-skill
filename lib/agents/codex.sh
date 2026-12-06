# Agent descriptor: Codex. See lib/agents.sh for the contract.
# MCP servers live in ~/.codex/config.toml, managed through `codex mcp`.

agent_codex_label()      { echo "Codex"; }
agent_codex_detect()     { command -v codex >/dev/null 2>&1; }
agent_codex_skills_dir() { echo "$HOME/.codex/skills"; }

agent_codex_mcp_get() {
  codex mcp get "$1" >/dev/null 2>&1
}

agent_codex_mcp_add() {
  local name="$1"
  shift
  codex mcp add "$name" -- "$@" >/dev/null
}

agent_codex_mcp_remove() {
  codex mcp remove "$1" >/dev/null
}
