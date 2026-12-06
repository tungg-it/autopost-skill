#!/usr/bin/env bats

load test_helper

@test "doctor reports everything ready after install and exits 0" {
  use_stub claude
  "$AUTOPOST" install >/dev/null
  run "$AUTOPOST" doctor
  [ "$status" -eq 0 ]
  output_lacks "MISSING"
  output_has "ok      Claude Code skill autopost-login"
  output_has "ok      Claude Code MCP autopost-browser"
  output_has "ok      Workspace $HOME/autopost"
}

@test "doctor lists each missing item with a fix and exits non-zero" {
  use_stub claude
  run "$AUTOPOST" doctor
  [ "$status" -eq 1 ]
  output_has "MISSING Claude Code skill autopost-write (fix: ./autopost.sh install)"
  output_has "MISSING Claude Code MCP autopost-browser (Google Chrome) (fix: ./autopost.sh install)"
  output_has "MISSING Workspace $HOME/autopost (fix: ./autopost.sh install)"
}

@test "doctor flags only the MCP registration when that alone is gone" {
  use_stub claude
  "$AUTOPOST" install >/dev/null
  claude mcp remove -s user autopost-browser
  run "$AUTOPOST" doctor
  [ "$status" -eq 1 ]
  [ "$(printf '%s\n' "$output" | grep -c MISSING)" -eq 1 ]
  output_has "MISSING Claude Code MCP autopost-browser"
}

@test "doctor reports a missing Workspace file" {
  use_stub claude
  "$AUTOPOST" install >/dev/null
  rm "$HOME/autopost/config.yaml"
  run "$AUTOPOST" doctor
  [ "$status" -eq 1 ]
  output_has "MISSING Workspace file config.yaml (fix: ./autopost.sh install)"
}

@test "doctor reports when no supported agent is installed" {
  run "$AUTOPOST" doctor
  [ "$status" -eq 1 ]
  output_has "MISSING supported agent (fix: install one of: Claude Code, Codex)"
}

@test "doctor checks the custom WORKSPACE" {
  use_stub claude
  WORKSPACE="$TEST_ROOT/ws2" "$AUTOPOST" install >/dev/null
  WORKSPACE="$TEST_ROOT/ws2" run "$AUTOPOST" doctor
  [ "$status" -eq 0 ]
  output_has "ok      Workspace $TEST_ROOT/ws2"
}
