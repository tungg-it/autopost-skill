#!/usr/bin/env bash
# One-line installer for Autopost:
#   curl -fsSL https://raw.githubusercontent.com/tungg-it/autopost-skill/main/install.sh | bash
# Clones the repo into AUTOPOST_DIR (default ~/.autopost-skill), or updates it
# with `git pull --ff-only` if it is already there, then runs
# `autopost.sh install`. Safe to re-run. WORKSPACE is passed through.
#
# Everything is inside main(), called on the last line, so a partially
# downloaded script never runs half-way.
set -euo pipefail

main() {
  local repo_url="${AUTOPOST_REPO:-https://github.com/tungg-it/autopost-skill.git}"
  local dir="${AUTOPOST_DIR:-$HOME/.autopost-skill}"

  if ! command -v git >/dev/null 2>&1; then
    printf '%s\n' >&2 \
      "error: git is required to install Autopost. Install it, then re-run this command:" \
      "  macOS:          xcode-select --install   (or: brew install git)" \
      "  Debian/Ubuntu:  sudo apt-get install git" \
      "  Fedora:         sudo dnf install git"
    exit 1
  fi

  if [ -e "$dir" ] && [ ! -d "$dir/.git" ]; then
    echo "error: $dir exists but is not a git checkout; move it away or set AUTOPOST_DIR." >&2
    exit 1
  fi

  if [ -d "$dir/.git" ]; then
    echo "Updating $dir"
    git -C "$dir" pull --ff-only
  else
    echo "Cloning $repo_url into $dir"
    git clone "$repo_url" "$dir"
  fi
  "$dir/autopost.sh" install
}

main "$@"
