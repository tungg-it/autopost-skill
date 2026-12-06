# autopost.sh login: open the chosen browser (Google Chrome or Brave) on the Browser Profile at each
# Platform's login page so the user signs in by hand. The agent never
# handles credentials; it reuses these Sessions through Playwright MCP.

# Playwright launches the browser with these flags, which change the key used
# to encrypt cookies. The login window must use the same ones, or the agent
# cannot read the Sessions signed in here (and the user must sign in again).
LOGIN_CRYPTO_FLAGS="--use-mock-keychain --password-store=basic"

LOGIN_URLS="https://www.facebook.com/login https://www.tiktok.com/login https://accounts.google.com/ServiceLogin?continue=https://studio.youtube.com"

login_open() {
  local profile
  browser_check || return 1
  if ! browser_present; then
    err "$(browser_label) is not installed. Run ./autopost.sh install first."
    return 1
  fi
  profile="$(browser_profile_dir)"
  mkdir -p "$profile"
  say "Opening $(browser_label) with the Browser Profile $profile"
  # shellcheck disable=SC2086 # LOGIN_URLS is a space-separated list
  if [ "$(deps_os)" = macos ]; then
    open -na "$(browser_mac_app)" --args \
      "--user-data-dir=$profile" $LOGIN_CRYPTO_FLAGS $LOGIN_URLS
  else
    # Detach: the browser keeps running after this command returns.
    nohup "$(browser_linux_cmd)" "--user-data-dir=$profile" $LOGIN_CRYPTO_FLAGS $LOGIN_URLS >/dev/null 2>&1 &
  fi
  say "Sign in to Facebook, TikTok and YouTube in that window."
  say "When done, Quit $(browser_label) (Cmd+Q on macOS; closing the window is"
  say "not enough): the agent cannot open the Browser Profile while it runs."
}
