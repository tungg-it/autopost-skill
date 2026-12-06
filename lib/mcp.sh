# Playwright MCP registration, through each agent's descriptor.
# Real Google Chrome or Brave (H.264/AAC codecs), headed (never --headless),
# with the Workspace's persistent Browser Profile (never --isolated).

MCP_NAME="autopost-browser"

# mcp_command: print the MCP server command, one argument per line.
mcp_command() {
  printf '%s\n' npx -y @playwright/mcp@latest
  browser_mcp_args
  printf '%s\n' --user-data-dir "$(browser_profile_dir)" \
    --allow-unrestricted-file-access
}

# mcp_browser_marker: the browser-selecting arguments, as they appear in a
# registration made for the currently chosen browser.
mcp_browser_marker() { browser_mcp_args | tr '\n' ' ' | sed 's/ $//'; }

# mcp_current <agent-id>: exit 0 when the MCP server is registered for the
# currently chosen browser.
mcp_current() {
  local current
  current="$(agent_call "$1" mcp_get "$MCP_NAME")" || return 1
  case "$current" in *"$(mcp_browser_marker)"*) return 0 ;; esac
  return 1
}

# mcp_register <agent-id>: register the MCP server; re-register it when it
# was registered for another browser; leave it alone when already current.
mcp_register() {
  local id="$1" args=() line current verb=added
  if current="$(agent_call "$id" mcp_get "$MCP_NAME" 2>/dev/null)"; then
    case "$current" in
      *"$(mcp_browser_marker)"*)
        say "  ok      MCP $MCP_NAME"
        return 0
        ;;
    esac
    agent_call "$id" mcp_remove "$MCP_NAME" >/dev/null
    verb=updated
  fi
  while IFS= read -r line; do args+=("$line"); done < <(mcp_command)
  agent_call "$id" mcp_add "$MCP_NAME" "${args[@]}"
  say "  $verb   MCP $MCP_NAME ($(browser_label))"
}

# mcp_unregister <agent-id>: remove the MCP server if registered.
mcp_unregister() {
  local id="$1"
  if agent_call "$id" mcp_get "$MCP_NAME" >/dev/null; then
    agent_call "$id" mcp_remove "$MCP_NAME"
    say "  removed MCP $MCP_NAME"
  fi
}
