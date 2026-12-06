# Browser choice: Google Chrome (default) or Brave. Both are Chromium with
# real H.264/AAC codecs. Chosen with AUTOPOST_BROWSER at install and
# remembered as `browser:` in the Workspace config.yaml.

BROWSERS="chrome brave"

# browser_name: AUTOPOST_BROWSER, else config.yaml's browser:, else chrome.
browser_name() {
  local b="${AUTOPOST_BROWSER:-}" cfg
  if [ -z "$b" ]; then
    cfg="$(workspace_dir)/config.yaml"
    [ -f "$cfg" ] && b="$(sed -n 's/^browser:[[:space:]]*\([a-z]*\).*/\1/p' "$cfg" | head -n 1)"
  fi
  echo "${b:-chrome}"
}

# browser_check: fail with a clear message on an unsupported browser.
browser_check() {
  case " $BROWSERS " in *" $(browser_name) "*) return 0 ;; esac
  err "unsupported browser '$(browser_name)'; AUTOPOST_BROWSER must be one of: chrome, brave"
  return 1
}

browser_label() {
  case "$(browser_name)" in
    brave) echo "Brave Browser" ;;
    *) echo "Google Chrome" ;;
  esac
}

# browser_mac_app: the .app bundle on macOS.
browser_mac_app() { echo "${AUTOPOST_MAC_APPS:-/Applications}/$(browser_label).app"; }

# browser_linux_cmd: the browser command found on PATH (fails when absent).
browser_linux_cmd() {
  local c
  case "$(browser_name)" in
    brave) set -- brave-browser brave-browser-stable ;;
    *) set -- google-chrome google-chrome-stable ;;
  esac
  for c in "$@"; do
    command -v "$c" >/dev/null 2>&1 && { echo "$c"; return 0; }
  done
  return 1
}

# browser_present: the chosen browser is installed.
browser_present() {
  if [ "$(deps_os)" = macos ]; then
    [ -d "$(browser_mac_app)" ]
  else
    browser_linux_cmd >/dev/null
  fi
}

# browser_mcp_args: Playwright MCP arguments selecting the browser, one per
# line. Chrome uses Playwright's chrome channel; Brave is launched by path.
browser_mcp_args() {
  local path
  case "$(browser_name)" in
    brave)
      if [ "$(deps_os)" = macos ]; then
        path="$(browser_mac_app)/Contents/MacOS/Brave Browser"
      else
        path="$(command -v "$(browser_linux_cmd || echo brave-browser)" 2>/dev/null || echo /usr/bin/brave-browser)"
      fi
      printf '%s\n' --executable-path "$path"
      ;;
    *) printf '%s\n' --browser chrome ;;
  esac
}

# browser_save: record the chosen browser in config.yaml (replace or append).
browser_save() {
  local cfg tmp
  cfg="$(workspace_dir)/config.yaml"
  [ -f "$cfg" ] || return 0
  if grep -q '^browser:' "$cfg"; then
    tmp="$cfg.tmp.$$"
    sed "s/^browser:.*/browser: $(browser_name)/" "$cfg" > "$tmp" && mv "$tmp" "$cfg"
  else
    printf '\n# Browser driven by the agent: chrome or brave.\nbrowser: %s\n' "$(browser_name)" >> "$cfg"
  fi
}
