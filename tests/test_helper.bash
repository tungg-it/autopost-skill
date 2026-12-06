# Shared setup for autopost.sh bats tests.
# Each test gets a throwaway HOME and a PATH whose agent CLIs are stubs that
# log their argv to $STUB_LOG. The real HOME and real CLIs are never touched.

REPO_ROOT="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
AUTOPOST="$REPO_ROOT/autopost.sh"

setup() {
  TEST_ROOT="$(mktemp -d "${BATS_TMPDIR:-/tmp}/autopost-test.XXXXXX")"
  export HOME="$TEST_ROOT/home"
  mkdir -p "$HOME"
  export STUB_LOG="$TEST_ROOT/stub.log"
  export STUB_STATE="$TEST_ROOT/stub-state"
  mkdir -p "$STUB_STATE"
  : > "$STUB_LOG"
  STUB_BIN="$TEST_ROOT/bin"
  mkdir -p "$STUB_BIN"
  # System tools only; agent CLIs are added per test with use_stub.
  export PATH="$STUB_BIN:/usr/bin:/bin"
  unset WORKSPACE
  # OS is faked through AUTOPOST_UNAME; macOS apps live under AUTOPOST_MAC_APPS.
  export AUTOPOST_UNAME=Darwin
  export AUTOPOST_MAC_APPS="$TEST_ROOT/Applications"
  deps_present
}

# deps_present: Node, ffprobe, Google Chrome and Playwright MCP are installed
# (the default for every test, so install never reaches a package manager).
deps_present() {
  use_stub node
  use_stub npm
  use_stub ffprobe
  ln -s "$BATS_TEST_DIRNAME/stubs/ffprobe" "$STUB_BIN/google-chrome"
  mkdir -p "$AUTOPOST_MAC_APPS/Google Chrome.app"
  mkdir -p "$STUB_STATE/npm-global"
  : > "$STUB_STATE/npm-global/@playwright_mcp"
}

# deps_absent: none of the dependencies is installed.
deps_absent() {
  rm -f "$STUB_BIN/node" "$STUB_BIN/npm" "$STUB_BIN/ffprobe" "$STUB_BIN/google-chrome"
  rm -rf "$AUTOPOST_MAC_APPS" "$STUB_STATE/npm-global"
}

# on_macos / on_linux: fake the OS and put its package manager stubs on PATH.
on_macos() {
  export AUTOPOST_UNAME=Darwin
  use_stub brew
}
on_linux() {
  export AUTOPOST_UNAME=Linux
  use_stub apt-get
  use_stub sudo
  use_stub curl
}

teardown() {
  rm -rf "$TEST_ROOT"
}

# use_stub <name>: put the stub executable <name> on PATH.
use_stub() {
  ln -s "$BATS_TEST_DIRNAME/stubs/$1" "$STUB_BIN/$1"
}

# output_has <text> / output_lacks <text>: substring checks on $output.
# (Bare `[[ ]]` does not fail a bats test on bash 3.2 unless it is last.)
output_has() {
  case "$output" in *"$1"*) return 0 ;; esac
  echo "expected output to contain: $1" >&2
  echo "output was: $output" >&2
  return 1
}
output_lacks() {
  case "$output" in *"$1"*) echo "unexpected in output: $1" >&2; return 1 ;; esac
}

# stub_calls <name>: print logged invocations of stub <name>, one per line.
stub_calls() {
  grep "^$1 " "$STUB_LOG" || true
}
