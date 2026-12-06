#!/usr/bin/env bats
# Agent combinations: only Claude Code, only Codex, both, none.

load test_helper

assert_skills_linked() {
  local dir="$1" s
  for s in autopost autopost-write autopost-login; do
    [ -L "$dir/$s" ] || { echo "missing link $dir/$s" >&2; return 1; }
    [ "$(readlink "$dir/$s")" = "$REPO_ROOT/skills/$s" ] || return 1
  done
}

@test "only Codex: install links skills into ~/.codex/skills and registers MCP the Codex way" {
  use_stub codex
  run "$AUTOPOST" install
  [ "$status" -eq 0 ]
  output_has "Codex:"
  assert_skills_linked "$HOME/.codex/skills"
  [ "$(stub_calls codex | grep 'mcp add')" = "codex mcp add autopost-browser -- npx -y @playwright/mcp@latest --browser chrome --user-data-dir $HOME/autopost/.browser-profile --allow-unrestricted-file-access" ]
  [ ! -e "$HOME/.claude/skills" ]
}

@test "only Codex: install twice registers MCP once" {
  use_stub codex
  "$AUTOPOST" install >/dev/null
  run "$AUTOPOST" install
  [ "$status" -eq 0 ]
  [ "$(stub_calls codex | grep -c 'mcp add')" -eq 1 ]
}

@test "only Codex: doctor is ready after install and does not mention Claude Code" {
  use_stub codex
  "$AUTOPOST" install >/dev/null
  run "$AUTOPOST" doctor
  [ "$status" -eq 0 ]
  output_has "ok      Codex skill autopost-write"
  output_has "ok      Codex MCP autopost-browser"
  output_lacks "Claude Code"
}

@test "only Codex: doctor flags a missing Codex MCP registration" {
  use_stub codex
  "$AUTOPOST" install >/dev/null
  rm "$STUB_STATE/codex-mcp/autopost-browser"
  run "$AUTOPOST" doctor
  [ "$status" -eq 1 ]
  output_has "MISSING Codex MCP autopost-browser (Google Chrome) (fix: ./autopost.sh install)"
}

@test "only Codex: uninstall removes links and MCP the Codex way" {
  use_stub codex
  "$AUTOPOST" install >/dev/null
  run "$AUTOPOST" uninstall
  [ "$status" -eq 0 ]
  [ ! -e "$HOME/.codex/skills/autopost" ]
  stub_calls codex | grep -qx 'codex mcp remove autopost-browser'
  [ ! -e "$STUB_STATE/codex-mcp/autopost-browser" ]
}

@test "only Claude Code: install leaves Codex alone" {
  use_stub claude
  run "$AUTOPOST" install
  [ "$status" -eq 0 ]
  assert_skills_linked "$HOME/.claude/skills"
  [ ! -e "$HOME/.codex/skills" ]
  output_lacks "Codex"
}

@test "both: install sets up Claude Code and Codex" {
  use_stub claude
  use_stub codex
  run "$AUTOPOST" install
  [ "$status" -eq 0 ]
  output_has "Claude Code:"
  output_has "Codex:"
  assert_skills_linked "$HOME/.claude/skills"
  assert_skills_linked "$HOME/.codex/skills"
  [ -f "$STUB_STATE/claude-mcp/autopost-browser" ]
  [ -f "$STUB_STATE/codex-mcp/autopost-browser" ]
}

@test "both: doctor checks both, uninstall cleans both" {
  use_stub claude
  use_stub codex
  "$AUTOPOST" install >/dev/null
  run "$AUTOPOST" doctor
  [ "$status" -eq 0 ]
  output_has "ok      Claude Code MCP autopost-browser"
  output_has "ok      Codex MCP autopost-browser"
  run "$AUTOPOST" uninstall
  [ "$status" -eq 0 ]
  [ ! -e "$HOME/.claude/skills/autopost" ]
  [ ! -e "$HOME/.codex/skills/autopost" ]
  [ ! -e "$STUB_STATE/claude-mcp/autopost-browser" ]
  [ ! -e "$STUB_STATE/codex-mcp/autopost-browser" ]
}

@test "none: install says clearly that no agent was found and names the supported ones" {
  run "$AUTOPOST" install
  [ "$status" -eq 0 ]
  output_has "No supported agent found"
  output_has "Claude Code, Codex"
  [ ! -e "$HOME/.claude/skills" ]
  [ ! -e "$HOME/.codex/skills" ]
}

@test "none: uninstall says no agent was found" {
  run "$AUTOPOST" uninstall
  [ "$status" -eq 0 ]
  output_has "No supported agent found"
}
