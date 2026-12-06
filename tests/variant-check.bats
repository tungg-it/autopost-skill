#!/usr/bin/env bats
# variant-check: a Variant against the Brand Voice and its Platform's text
# limits (ticket #10).

CHECK="$BATS_TEST_DIRNAME/../skills/autopost-write/scripts/variant-check"

setup() {
  export WORKSPACE="$BATS_TEST_TMPDIR/ws"
  mkdir -p "$WORKSPACE"
  cat > "$WORKSPACE/brand-voice.md" <<'EOF'
# Brand Voice

## Tone

- Thân thiện.

## Banned words

- rẻ nhất
- Sale sốc

## Fixed hashtags

- #MoonShop
- #thoitrang

## Call to action

- Inbox để được tư vấn.
EOF
  V="$BATS_TEST_TMPDIR/v.md"
}

has() { case "$output" in *"$1"*) return 0 ;; esac; echo "expected: $1"; echo "got: $output"; return 1; }
lacks() { case "$output" in *"$1"*) echo "unexpected: $1"; echo "got: $output"; return 1 ;; esac; return 0; }

@test "a Variant that follows the Brand Voice passes" {
  printf 'Áo mới về nè bạn ơi. Inbox để được tư vấn.\n\n#MoonShop #thoitrang\n' > "$V"
  run "$CHECK" facebook "$V"
  [ "$status" -eq 0 ]
  has '"ok":true'
}

@test "a banned word is reported whatever its case" {
  printf 'Giá RẺ NHẤT thị trường #MoonShop #thoitrang\n' > "$V"
  run "$CHECK" facebook "$V"
  [ "$status" -eq 1 ]
  has '"check":"banned_word"'
  has 'rẻ nhất'
}

@test "a missing fixed hashtag is reported, case-insensitively matched" {
  printf 'Áo mới #moonshop\n' > "$V"
  run "$CHECK" tiktok "$V"
  [ "$status" -eq 1 ]
  has '"check":"fixed_hashtag"'
  has '#thoitrang'
  lacks '"message":"missing fixed hashtag #MoonShop"'
}

@test "placeholder bullets like (none yet) are not banned words" {
  printf '# Brand Voice\n\n## Banned words\n\n- (none yet)\n' > "$WORKSPACE/brand-voice.md"
  printf 'anything\n' > "$V"
  run "$CHECK" facebook "$V"
  [ "$status" -eq 0 ]
}

@test "a TikTok caption over 2200 characters is reported (Vietnamese counted as characters)" {
  { printf 'ạ%.0s' $(seq 1 2190); printf ' #MoonShop #thoitrang\n'; } > "$V"
  run "$CHECK" tiktok "$V"
  [ "$status" -eq 1 ]
  has '"check":"length"'
  { printf 'ạ%.0s' $(seq 1 2170); printf ' #MoonShop #thoitrang\n'; } > "$V"
  run "$CHECK" tiktok "$V"
  [ "$status" -eq 0 ]
}

@test "a YouTube Variant needs a title of at most 100 characters" {
  printf 'no front matter #MoonShop #thoitrang\n' > "$V"
  run "$CHECK" youtube "$V"
  [ "$status" -eq 1 ]
  has '"check":"title"'
  { printf -- '---\ntitle: '; printf 'a%.0s' $(seq 1 101); printf '\n---\nMô tả #MoonShop #thoitrang\n'; } > "$V"
  run "$CHECK" youtube "$V"
  [ "$status" -eq 1 ]
  has 'title is 101 characters'
}

@test "YouTube rejects < and > in the title or description" {
  printf -- '---\ntitle: Áo <đẹp>\n---\nMô tả #MoonShop #thoitrang\n' > "$V"
  run "$CHECK" youtube "$V"
  [ "$status" -eq 1 ]
  has '"check":"angle_brackets"'
}

@test "a valid YouTube Variant passes; fixed hashtags may sit in the description" {
  printf -- '---\ntitle: Áo khoác mùa đông\n---\nMô tả ngắn.\nInbox để được tư vấn.\n#MoonShop #thoitrang\n' > "$V"
  run "$CHECK" youtube "$V"
  [ "$status" -eq 0 ]
}

@test "no Brand Voice file means only Platform limits are checked" {
  rm "$WORKSPACE/brand-voice.md"
  printf 'rẻ nhất\n' > "$V"
  run "$CHECK" facebook "$V"
  [ "$status" -eq 0 ]
}

@test "an unknown Platform or missing file is a usage error" {
  printf 'x\n' > "$V"
  run "$CHECK" myspace "$V"
  [ "$status" -eq 2 ]
  run "$CHECK" facebook "$BATS_TEST_TMPDIR/nope.md"
  [ "$status" -eq 2 ]
}
