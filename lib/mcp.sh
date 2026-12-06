# Playwright MCP registration, through each agent's descriptor.
# Real Google Chrome (H.264/AAC codecs), headed (never --headless), with the
# Workspace's persistent Browser Profile (never --isolated).

MCP_NAME="autopost-browser"

# mcp_command: print the MCP server command, one argument per line.
mcp_command() {
  printf '%s\n' npx -y @playwright/mcp@latest \
    --browser chrome \
    --user-data-dir "$(browser_profile_dir)" \
    --allow-unrestricted-file-access
}

# mcp_register <agent-id>: register the MCP server unless already registered.
mcp_register() {
  local id="$1" args=() line
  if agent_call "$id" mcp_get "$MCP_NAME"; then
    say "  ok      MCP $MCP_NAME"
    return 0
  fi
  while IFS= read -r line; do args+=("$line"); done < <(mcp_command)
  agent_call "$id" mcp_add "$MCP_NAME" "${args[@]}"
  say "  added   MCP $MCP_NAME"
}

# mcp_unregister <agent-id>: remove the MCP server if registered.
mcp_unregister() {
  local id="$1"
  if agent_call "$id" mcp_get "$MCP_NAME"; then
    agent_call "$id" mcp_remove "$MCP_NAME"
    say "  removed MCP $MCP_NAME"
  fi
}
