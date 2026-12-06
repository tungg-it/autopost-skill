# Linking the skills in skills/ into an agent's skill directory.

SKILLS="autopost autopost-write autopost-login"

# skills_link <dir>: symlink every skill into <dir>, leaving correct links alone.
skills_link() {
  local dir="$1" s src dst
  mkdir -p "$dir"
  for s in $SKILLS; do
    src="$AUTOPOST_ROOT/skills/$s"
    dst="$dir/$s"
    if skills_is_ours "$dst"; then
      say "  ok      skill $s"
    elif [ -e "$dst" ] || [ -L "$dst" ]; then
      warn "$dst exists and is not our link; left untouched"
    else
      ln -s "$src" "$dst"
      say "  linked  skill $s"
    fi
  done
}

# skills_unlink <dir>: remove only links that point at our skills.
skills_unlink() {
  local dir="$1" s dst
  for s in $SKILLS; do
    dst="$dir/$s"
    if skills_is_ours "$dst"; then
      rm "$dst"
      say "  removed skill $s"
    fi
  done
}

# skills_is_ours <path>: exit 0 when <path> is a link to our skill of that name.
skills_is_ours() {
  [ -L "$1" ] && [ "$(readlink "$1")" = "$AUTOPOST_ROOT/skills/$(basename "$1")" ]
}
