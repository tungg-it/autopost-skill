#!/usr/bin/env bats
# Tests for the destination helper: Platform, Destination kind and Playbook
# from a Destination URL (ticket #7).

DESTINATION="$BATS_TEST_DIRNAME/../skills/autopost/scripts/destination"

setup() {
  PB="$BATS_TEST_TMPDIR/playbooks"
  mkdir -p "$PB"
  export PLAYBOOKS_DIR="$PB"
}

has() { case "$output" in *"$1"*) return 0 ;; esac; echo "expected: $1"; echo "got: $output"; return 1; }

@test "a Facebook group link is facebook / facebook-group" {
  run "$DESTINATION" https://www.facebook.com/groups/123456/
  [ "$status" -eq 1 ]
  has '"platform":"facebook","kind":"facebook-group"'
}

@test "a Facebook name link may be a page or a profile until the live page is looked at" {
  : > "$PB/facebook-page.md"
  run "$DESTINATION" https://www.facebook.com/tungit.io.vn
  [ "$status" -eq 0 ]
  has '"kind":"facebook-page-or-profile"'
  has '"playbook":"'"$PB"'/facebook-page.md"'
}

@test "profile.php?id= and m./web. hosts are Facebook too" {
  : > "$PB/facebook-page.md"
  run "$DESTINATION" "https://facebook.com/profile.php?id=100012345" https://m.facebook.com/somepage
  [ "$status" -eq 0 ]
  [ "$(grep -c facebook-page-or-profile <<<"$output")" -eq 2 ]
}

@test "a kind with a Playbook gets its path; without one, playbook is null and exit is 1" {
  : > "$PB/tiktok.md"
  run "$DESTINATION" https://www.tiktok.com/@someone https://www.youtube.com/@chan
  [ "$status" -eq 1 ]
  has '"platform":"tiktok","kind":"tiktok","playbook":"'"$PB"'/tiktok.md"'
  has '"platform":"youtube","kind":"youtube","playbook":null'
}

@test "YouTube channel and Studio links are youtube" {
  run "$DESTINATION" https://www.youtube.com/channel/UCabc https://studio.youtube.com/channel/UCabc https://youtube.com/c/name
  [ "$(grep -c '"kind":"youtube"' <<<"$output")" -eq 3 ]
}

@test "an unrecognised link is unknown with exit 1" {
  run "$DESTINATION" https://www.instagram.com/someone
  [ "$status" -eq 1 ]
  has '"platform":null,"kind":null,"playbook":null'
}

@test "Facebook pages that are not Destinations are unknown" {
  run "$DESTINATION" https://www.facebook.com/watch/?v=1 https://www.facebook.com/
  [ "$(grep -c '"kind":null' <<<"$output")" -eq 2 ]
}

@test "one JSON line per URL, in order, with the URL echoed" {
  run "$DESTINATION" https://www.tiktok.com/@a https://www.facebook.com/groups/g
  [ "$(wc -l <<<"$output" | tr -d ' ')" -eq 2 ]
  [[ "$(sed -n 1p <<<"$output")" == '{"url":"https://www.tiktok.com/@a",'* ]] || return 1
}

@test "no URL is a usage error (exit 2)" {
  run "$DESTINATION"
  [ "$status" -eq 2 ]
}

@test "the real facebook-page Playbook is found by default" {
  unset PLAYBOOKS_DIR
  run "$DESTINATION" https://www.facebook.com/tungit.io.vn
  [ "$status" -eq 0 ]
  has 'playbooks/facebook-page.md"'
}
