#!/usr/bin/env bash
# autopost.sh: install, uninstall and check the Autopost agent skills.
set -euo pipefail

AUTOPOST_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export AUTOPOST_ROOT

# shellcheck source=lib/common.sh
. "$AUTOPOST_ROOT/lib/common.sh"
# shellcheck source=lib/browser.sh
. "$AUTOPOST_ROOT/lib/browser.sh"
# shellcheck source=lib/deps.sh
. "$AUTOPOST_ROOT/lib/deps.sh"
# shellcheck source=lib/agents.sh
. "$AUTOPOST_ROOT/lib/agents.sh"
# shellcheck source=lib/skills.sh
. "$AUTOPOST_ROOT/lib/skills.sh"
# shellcheck source=lib/mcp.sh
. "$AUTOPOST_ROOT/lib/mcp.sh"
# shellcheck source=lib/workspace.sh
. "$AUTOPOST_ROOT/lib/workspace.sh"
# shellcheck source=lib/login.sh
. "$AUTOPOST_ROOT/lib/login.sh"
# shellcheck source=lib/doctor.sh
. "$AUTOPOST_ROOT/lib/doctor.sh"

usage() {
  cat <<EOF
Usage: ./autopost.sh <command>

Commands:
  install    Install missing tools (Node.js, ffmpeg, the browser,
             Playwright MCP) with Homebrew on macOS or apt-get on Linux,
             link skills into detected agents, register Playwright MCP,
             create the Workspace (default ~/autopost, override with WORKSPACE)
  uninstall  Remove skill links and MCP registrations; keep the Workspace
  login      Open the browser on the Browser Profile to sign in to each
             Platform by hand (close it before the agent posts)
  doctor     Report what is ready and what is missing (non-zero exit if missing)

Browser: Google Chrome by default. To use Brave instead:
  AUTOPOST_BROWSER=brave ./autopost.sh install
The choice is remembered in the Workspace config.yaml.
EOF
}

# warn_no_agent <detail>: say no supported agent CLI is on PATH, and which we support.
warn_no_agent() {
  warn "No supported agent found on PATH (supported: $(agents_all_labels)). $1"
}

cmd_install() {
  local found=0 id
  browser_check || exit 1
  deps_install || exit 1
  workspace_create
  [ -z "${AUTOPOST_BROWSER:-}" ] || browser_save
  for id in $(agents_detected); do
    found=1
    say "$(agent_call "$id" label):"
    skills_link "$(agent_call "$id" skills_dir)"
    mcp_register "$id"
  done
  [ "$found" -eq 1 ] || warn_no_agent "Skills were not linked and no MCP server was registered. Install one, then re-run ./autopost.sh install."
}

cmd_uninstall() {
  local found=0 id
  for id in $(agents_detected); do
    found=1
    say "$(agent_call "$id" label):"
    skills_unlink "$(agent_call "$id" skills_dir)"
    mcp_unregister "$id"
  done
  [ "$found" -eq 1 ] || warn_no_agent "Nothing to unlink or unregister."
  say "Workspace $(workspace_dir) kept."
}

main() {
  local cmd="${1:-}"
  case "$cmd" in
    install) cmd_install ;;
    uninstall) cmd_uninstall ;;
    login) login_open || exit 1 ;;
    doctor) doctor_run || exit 1 ;;
    -h|--help|help|"") usage ;;
    *) usage >&2; exit 2 ;;
  esac
}

main "$@"
