#!/usr/bin/env bats

load test_helper

INSTALLER="$REPO_ROOT/install.sh"

# Run the installer the way `curl -fsSL <url> | bash` does: script on stdin.
run_installer() {
  run bash -c 'bash < "$1"' _ "$INSTALLER"
}

@test "one-line install on a machine without the repo clones it into ~/.autopost-skill and runs install" {
  use_stub git
  run_installer
  [ "$status" -eq 0 ]
  [ "$(stub_calls git)" = "git clone https://github.com/tungg-it/autopost-skill.git $HOME/.autopost-skill" ]
  [ "$(stub_calls autopost.sh)" = "autopost.sh install WORKSPACE=" ]
}

@test "re-running updates the existing clone with git pull --ff-only, then installs again" {
  use_stub git
  run_installer
  [ "$status" -eq 0 ]
  : > "$STUB_LOG"
  run_installer
  [ "$status" -eq 0 ]
  [ "$(stub_calls git)" = "git -C $HOME/.autopost-skill pull --ff-only" ]
  [ "$(stub_calls autopost.sh)" = "autopost.sh install WORKSPACE=" ]
}

@test "WORKSPACE given to the one-liner reaches autopost.sh install" {
  use_stub git
  export WORKSPACE="$TEST_ROOT/my-ws"
  run_installer
  [ "$status" -eq 0 ]
  [ "$(stub_calls autopost.sh)" = "autopost.sh install WORKSPACE=$TEST_ROOT/my-ws" ]
}

@test "AUTOPOST_DIR overrides where the repo is cloned" {
  use_stub git
  export AUTOPOST_DIR="$TEST_ROOT/elsewhere"
  run_installer
  [ "$status" -eq 0 ]
  [ "$(stub_calls git)" = "git clone https://github.com/tungg-it/autopost-skill.git $TEST_ROOT/elsewhere" ]
  [ ! -e "$HOME/.autopost-skill" ]
}

@test "without git the installer stops and says how to install git" {
  # PATH with no git at all (not even /usr/bin/git); bash is run by full path.
  run env PATH="$STUB_BIN" /bin/bash -c '/bin/bash < "$1"' _ "$INSTALLER"
  [ "$status" -ne 0 ]
  output_has "git is required"
  output_has "xcode-select --install"
  output_has "apt-get install git"
  [ ! -e "$HOME/.autopost-skill" ]
}

@test "a non-git directory at the clone target is left alone with an error" {
  use_stub git
  mkdir -p "$HOME/.autopost-skill"
  run_installer
  [ "$status" -ne 0 ]
  output_has "$HOME/.autopost-skill exists but is not a git checkout"
  [ -z "$(stub_calls git)" ]
  [ -z "$(stub_calls autopost.sh)" ]
}

@test "if git fails, install does not run" {
  use_stub git
  run_installer
  : > "$STUB_LOG"
  export STUB_GIT_FAIL=1
  run_installer
  [ "$status" -ne 0 ]
  [ -z "$(stub_calls autopost.sh)" ]
}
