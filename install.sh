#!/bin/sh
# My Herdr setup: links the config files of this repo into ~/.config/herdr-app, copies my mods
# into Herdr, and installs Work Graph from the work-graph submodule.
#
#   ./install.sh                  link, copy the mods, install Work Graph (with its Claude Code setup)
#   ./install.sh --no-work-graph  the same without Work Graph
#   ./install.sh save             copy changed mods from Herdr into this repo
#   ./install.sh diff             list the files that differ between mods/ and Herdr
#
# The config files are links, so a change in Herdr (zoom, keys) is a change in this repo.
# The mods are copies: Herdr does not reload a mod whose folder or files are links.
# A real file in the way of a link is moved aside to <name>.before-herdr-config.
# Work Graph: the release of the submodule's tag (no Go needed); a commit with no tag is built
# from source (needs Go). To update it: git -C work-graph checkout v<new>, then commit.
# HERDR_APP_HOME picks another Herdr folder.
set -eu

here=$(cd "$(dirname "$0")" && pwd -P)
app=${HERDR_APP_HOME:-$HOME/.config/herdr-app}
CONFIG="settings.json keys.json AGENTS.local.md layouts/my-layout.json layouts/my-cockpit.json
layouts/cockpit.json layouts/cockpit.svg layouts/cockpit-chat.json layouts/cockpit-chat.svg"
MODS="my-spaces my-tabs my-toast cockpit agenttrail pulse"

say() { printf 'herdr-config: %s\n' "$*"; }

# Replace $2 with a link to $1 in one rename, so Herdr never sees the file missing.
link() {
  if [ -L "$2" ] && [ "$(readlink "$2")" = "$1" ]; then return; fi
  mkdir -p "$(dirname "$2")"
  if [ -e "$2" ] && [ ! -L "$2" ] && ! cmp -s "$1" "$2"; then
    cp -p "$2" "$2.before-herdr-config"
    say "moved aside: $2.before-herdr-config"
  fi
  ln -s "$1" "$2.herdr-config-link"
  mv -f "$2.herdr-config-link" "$2"
  say "linked $2"
}

files() { (cd "$1" && find . -type f ! -name '*.d.ts' ! -name jsconfig.json ! -name .DS_Store | sort); }

# Copy the mod in $1 to $2 file by file, writing over each file, so Herdr reloads it in place.
# Files that $1 does not have go away from $2; the .d.ts files Herdr adds stay.
copy() {
  mkdir -p "$2"
  list=$(mktemp)
  files "$1" > "$list"
  files "$2" | while IFS= read -r f; do grep -qxF "$f" "$list" || rm -f "$2/$f"; done
  while IFS= read -r f; do
    mkdir -p "$(dirname "$2/$f")"
    cmp -s "$1/$f" "$2/$f" || cat "$1/$f" > "$2/$f"
  done < "$list"
  rm -f "$list"
  find "$2" -type d -empty -delete
}

case "${1:-}" in
  save)
    for m in $MODS; do
      [ -d "$app/mods/$m" ] || { say "skip $m: not in $app/mods"; continue; }
      copy "$app/mods/$m" "$here/mods/$m"
    done
    say "saved the mods; commit them in $here" ;;
  diff)
    for m in $MODS; do
      diff -rq -x '*.d.ts' -x jsconfig.json -x .DS_Store "$here/mods/$m" "$app/mods/$m" || true
    done ;;
  "" | --no-work-graph)
    for f in $CONFIG; do link "$here/$f" "$app/$f"; done
    for m in $MODS; do copy "$here/mods/$m" "$app/mods/$m"; done
    say "copied the mods: $MODS"
    if [ "${1:-}" != --no-work-graph ]; then
      [ -f "$here/work-graph/scripts/install.sh" ] || git -C "$here" submodule update --init work-graph
      if tag=$(git -C "$here/work-graph" describe --tags --exact-match 2>/dev/null); then
        say "installing Work Graph $tag"
        WORK_GRAPH_VERSION=$tag sh "$here/work-graph/scripts/install.sh" --setup
      else
        say "installing Work Graph from source ($(git -C "$here/work-graph" rev-parse --short HEAD), no tag)"
        sh "$here/work-graph/scripts/install.sh" --from-source --setup
      fi
    fi
    command -v herdr-app >/dev/null 2>&1 || say "Herdr is not installed: get it from https://herdr.dev" ;;
  *)
    sed -n '2,15s/^# \{0,1\}//p' "$0"
    exit 2 ;;
esac
