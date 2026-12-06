# Agent descriptor: Claude Code. See lib/agents.sh for the contract.

agent_claude_code_label()      { echo "Claude Code"; }
agent_claude_code_detect()     { command -v claude >/dev/null 2>&1; }
agent_claude_code_skills_dir() { echo "$HOME/.claude/skills"; }

agent_claude_code_mcp_get() {
  claude mcp get "$1" >/dev/null 2>&1
}

agent_claude_code_mcp_add() {
  local name="$1"
  shift
  claude mcp add -s user "$name" -- "$@" >/dev/null
}

agent_claude_code_mcp_remove() {
  claude mcp remove -s user "$1" >/dev/null
}
