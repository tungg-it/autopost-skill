# Linking the skills in skills/ into an agent's skill directory.

SKILLS="autopost autopost-write autopost-login"

# skills_link <dir>: symlink every skill into <dir>, leaving correct links alone.
skills_link() {
  local dir="$1" s src dst
  mkdir -p "$dir"
  for s in $SKILLS; do
    src="$AUTOPOST_ROOT/skills/$s"
    dst="$dir/$s"
    if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then
      say "  ok      skill $s"
    elif [ -e "$dst" ] || [ -L "$dst" ]; then
      warn "$dst exists and is not our link; left untouched"
    else
      ln -s "$src" "$dst"
      say "  linked  skill $s"
    fi
  done
}
