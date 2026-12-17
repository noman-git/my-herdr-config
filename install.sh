#!/bin/sh
# My Herdr setup: links the config files of this repo into ~/.config/herdr-app, copies my mods
# into Herdr, builds Cockpit from the cockpit submodule (my fork), installs Work Graph from
# the work-graph submodule and Agent Flows from the agent-flows submodule.
#
#   ./install.sh                  link, copy the mods, install Cockpit, Work Graph and Agent Flows
#   ./install.sh --no-cockpit     the same without Cockpit (also --no-work-graph, --no-agent-flows)
#   ./install.sh agent-flows      only Agent Flows: the mod, and my workflows and nodes
#   ./install.sh save             copy changed mods, workflows and nodes from Herdr into this repo
#   ./install.sh diff             list the files that differ between this repo and Herdr
#   ./install.sh nvim-default     make Open in nvim.app Finder's app for text and code files
#
# bin/ programs (herdr-nvim) are linked into ~/.local/bin.
# The config files are links, so a change in Herdr (zoom, keys) is a change in this repo.
# The mods are copies: Herdr does not reload a mod whose folder or files are links.
# A real file in the way of a link is moved aside to <name>.before-herdr-config.
# Cockpit: built with cargo (needs Rust, build files in ~/.cache) only when the submodule moved, put in
# ~/.local/share/cockpit as its own installer does, then its layouts, mod and keys go into Herdr.
# Work Graph: the release of the submodule's tag (no Go needed); a commit with no tag is built
# from source (needs Go). To update it: git -C work-graph checkout v<new>, then commit.
# Agent Flows: a private repo, so a machine that cannot clone it skips it. My workflows and nodes
# are in private/agent-flows/, which git ignores (their instructions name work tools); a file
# goes into Herdr when Herdr has none, and one that differs stays until save or a delete. A workflow
# deleted in Herdr moves to deleted/workflows/ there: install skips it and save removes it here.
# HERDR_APP_HOME picks another Herdr folder, COCKPIT_HOME another Cockpit folder.
set -eu

here=$(cd "$(dirname "$0")" && pwd -P)
app=${HERDR_APP_HOME:-$HOME/.config/herdr-app}
CONFIG="settings.json keys.json programs.json AGENTS.local.md layouts/my-layout.json layouts/my-cockpit.json"
MODS="my-spaces my-tabs my-new-menu my-toast agenttrail pulse open-nvim"
BIN="herdr-nvim"
FLOW_DATA="workflows nodes"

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

# Cockpit from the cockpit submodule: the same folders as its release in $cockpit (a build only
# when the submodule moved), with no .cockpit-install, so `cockpit update` does not put the
# upstream release over it; then its layouts, mod and keys into Herdr.
install_cockpit() {
  src=$here/cockpit
  cockpit=${COCKPIT_HOME:-$HOME/.local/share/cockpit}
  bin=$HOME/.local/bin
  target=${CARGO_TARGET_DIR:-${XDG_CACHE_HOME:-$HOME/.cache}/herdr-config/cockpit-target}
  [ -f "$src/herdr/herdr-plugin.toml" ] || git -C "$here" submodule update --init cockpit
  rev=$(git -C "$src" rev-parse --short HEAD)
  first= built=
  [ -x "$cockpit/herdr/bin/cockpit" ] || first=1
  if [ "$(cat "$cockpit/herdr/bin/.fork" 2>/dev/null)" = "$rev" ] && [ -x "$cockpit/herdr/bin/cockpit" ]; then
    say "Cockpit $rev is already installed"
  else
    command -v cargo >/dev/null 2>&1 || { say "Cockpit needs Rust to build: brew install rust, then run this again"; return 1; }
    say "building Cockpit $rev (some minutes the first time)"
    (cd "$src/herdr/tui" && CARGO_TARGET_DIR=$target cargo build --release --locked --quiet)
    tmp=$(mktemp -d "${TMPDIR:-/tmp}/herdr-config-cockpit.XXXXXX")
    new=$tmp/cockpit
    mkdir -p "$new/plugin"
    cp -R "$src/herdr" "$new/herdr"
    rm -rf "$new/herdr/tui"
    cp -R "$src/plugin/skills" "$new/plugin/skills"
    cp -R "$src/codex" "$new/codex"
    cp "$src/install.sh" "$new/install.sh"
    b=$new/herdr/bin
    mkdir -p "$b/app" "$b/browser" "$b/herdr/tui"
    cp "$target/release/cockpit" "$b/cockpit"
    cp -R "$src/app/layouts" "$src/app/mods" "$src/app/keys.json" "$b/app/"
    cp -R "$src/browser/package.json" "$src/browser/pins.json" "$src/browser/main" "$src/browser/ui" "$b/browser/"
    cp -R "$src/LICENSE" "$src/THIRD_PARTY_NOTICES.md" "$src/LICENSES" "$b/"
    cp "$src/herdr/tui/THIRD_PARTY_CRATES.md" "$b/herdr/tui/"
    sed -n 's/^version = "\(.*\)"$/\1/p' "$src/herdr/herdr-plugin.toml" > "$b/.version"
    printf '%s\n' "$rev" > "$b/.fork"
    mkdir -p "$(dirname "$cockpit")"
    rm -rf "$cockpit.old"
    [ ! -d "$cockpit" ] || mv "$cockpit" "$cockpit.old"
    mv "$new" "$cockpit"
    rm -rf "$cockpit.old" "$tmp"
    built=1
    say "installed Cockpit $(cat "$cockpit/herdr/bin/.version") ($rev) in $cockpit"
  fi
  mkdir -p "$bin" "$HOME/.config/cockpit"
  ln -sfn "$cockpit/herdr/bin/cockpit" "$bin/cockpit"
  [ -e "$HOME/.config/cockpit/herdr" ] && [ ! -L "$HOME/.config/cockpit/herdr" ] || ln -sfn "$cockpit/herdr" "$HOME/.config/cockpit/herdr"
  if [ -n "$first" ]; then
    if [ -r /dev/tty ] && (exec </dev/tty) 2>/dev/null; then "$bin/cockpit" setup </dev/tty; else say "next: cockpit setup"; fi
  fi
  if [ -n "$built" ] || ! diff -rq -x '*.d.ts' -x jsconfig.json "$cockpit/herdr/bin/app/mods/cockpit" "$app/mods/cockpit" >/dev/null 2>&1; then
    HERDR_APP_HOME=$app "$bin/cockpit" app install --from "$cockpit/herdr/bin/app" | sed 's/^/herdr-config: cockpit: /'
    if [ ! -L "$app/keys.json" ]; then
      if [ "$(jq -S . "$app/keys.json")" != "$(jq -S . "$here/keys.json")" ]; then
        jq . "$app/keys.json" > "$here/keys.json"
        say "keys.json: Cockpit added keys; they are in $here/keys.json now (see git diff)"
      fi
      cat "$here/keys.json" > "$app/keys.json"
      link "$here/keys.json" "$app/keys.json"
    fi
  fi
  if [ -n "$built" ] && [ -z "$first" ]; then
    "$bin/cockpit" hub stop >/dev/null 2>&1 || true
    "$bin/cockpit" hub start >/dev/null && say "restarted the Cockpit hub"
  fi
}

# Agent Flows from the agent-flows submodule, then my workflows and nodes from private/agent-flows/.
install_agent_flows() {
  src=$here/agent-flows/mods/agent-flows
  if [ ! -f "$src/mod.json" ] && ! git -C "$here" submodule update --init agent-flows >/dev/null 2>&1; then
    say "skipped Agent Flows: this machine cannot clone noman-git/agent-flows (a private repo)"
    return 0
  fi
  copy "$src" "$app/mods/agent-flows"
  say "installed Agent Flows $(git -C "$here/agent-flows" rev-parse --short HEAD)"
  for d in $FLOW_DATA; do
    [ -d "$here/private/agent-flows/$d" ] || continue
    mkdir -p "$app/agent-flows/$d"
    for f in "$here/private/agent-flows/$d"/*.json; do
      [ -f "$f" ] || continue
      to=$app/agent-flows/$d/$(basename "$f")
      if [ ! -f "$to" ] && [ -f "$app/agent-flows/deleted/$d/$(basename "$f")" ]; then say "skipped $d/$(basename "$f"): deleted in Herdr (save removes it here)"
      elif [ ! -f "$to" ]; then cp "$f" "$to" && say "added $d/$(basename "$f")"
      elif ! cmp -s "$f" "$to"; then say "kept $d/$(basename "$f"): Herdr's copy differs (save keeps it, a delete takes this repo's)"
      fi
    done
  done
}

# Open in nvim.app from finder/ into ~/Applications (macOS): a Finder double-click on a text file
# runs herdr-nvim. Built again only when the script changed. `install.sh nvim-default` makes it the
# default app for the types and extensions in finder/types.txt (macOS can ask to confirm).
finder_app="$HOME/Applications/Open in nvim.app"
install_finder_app() {
  [ "$(uname -s)" = Darwin ] || return 0
  stampfile=${XDG_CACHE_HOME:-$HOME/.cache}/herdr-config/open-in-nvim.stamp
  stamp=$(cksum < "$here/finder/open-in-nvim.applescript")
  if [ -d "$finder_app" ] && [ "$(cat "$stampfile" 2>/dev/null)" = "$stamp" ]; then return; fi
  rm -rf "$finder_app"
  mkdir -p "$(dirname "$finder_app")" "$(dirname "$stampfile")"
  osacompile -o "$finder_app" "$here/finder/open-in-nvim.applescript"
  plist="$finder_app/Contents/Info.plist"
  plutil -replace CFBundleIdentifier -string local.herdr-config.open-in-nvim "$plist"
  plutil -replace CFBundleName -string "Open in nvim" "$plist"
  plutil -replace CFBundleDocumentTypes -json '[{"CFBundleTypeName":"Text and code","CFBundleTypeRole":"Editor","LSHandlerRank":"Alternate","LSItemContentTypes":["public.text","public.source-code","public.script","public.data"]}]' "$plist"
  codesign -f -s - "$finder_app" 2>/dev/null
  /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$finder_app"
  printf '%s\n' "$stamp" > "$stampfile"
  say "built $finder_app"
}

case "${1:-}" in
  save)
    for m in $MODS; do
      [ -d "$app/mods/$m" ] || { say "skip $m: not in $app/mods"; continue; }
      copy "$app/mods/$m" "$here/mods/$m"
    done
    for d in $FLOW_DATA; do
      for f in "$app/agent-flows/$d"/*.json; do
        [ -f "$f" ] || continue
        mkdir -p "$here/private/agent-flows/$d"
        cmp -s "$f" "$here/private/agent-flows/$d/$(basename "$f")" || { cp "$f" "$here/private/agent-flows/$d/" && say "saved $d/$(basename "$f") (private, not in git)"; }
      done
      for f in "$here/private/agent-flows/$d"/*.json; do
        [ -f "$f" ] && [ ! -f "$app/agent-flows/$d/$(basename "$f")" ] && [ -f "$app/agent-flows/deleted/$d/$(basename "$f")" ] || continue
        rm "$f" && say "removed $d/$(basename "$f") (deleted in Herdr)"
      done
    done
    say "saved the mods; commit them in $here" ;;
  agent-flows)
    install_agent_flows ;;
  nvim-default)
    install_finder_app
    # shellcheck disable=SC2046
    swift "$here/finder/set-default.swift" "$finder_app" $(grep -v '^#' "$here/finder/types.txt") ;;
  diff)
    for m in $MODS; do
      diff -rq -x '*.d.ts' -x jsconfig.json -x .DS_Store "$here/mods/$m" "$app/mods/$m" || true
    done
    for d in $FLOW_DATA; do
      [ -d "$here/private/agent-flows/$d" ] && [ -d "$app/agent-flows/$d" ] && { diff -rq "$here/private/agent-flows/$d" "$app/agent-flows/$d" || true; }
    done ;;
  "" | --no-work-graph | --no-cockpit | --no-agent-flows)
    with_cockpit=1 with_work_graph=1 with_agent_flows=1
    for a in "$@"; do
      case $a in
        --no-cockpit) with_cockpit= ;;
        --no-work-graph) with_work_graph= ;;
        --no-agent-flows) with_agent_flows= ;;
        *) sed -n '2,11s/^# \{0,1\}//p' "$0"; exit 2 ;;
      esac
    done
    for f in $CONFIG; do link "$here/$f" "$app/$f"; done
    for b in $BIN; do link "$here/bin/$b" "$HOME/.local/bin/$b"; done
    for m in $MODS; do copy "$here/mods/$m" "$app/mods/$m"; done
    say "copied the mods: $MODS"
    install_finder_app
    if [ -n "$with_cockpit" ]; then install_cockpit; fi
    if [ -n "$with_work_graph" ]; then
      [ -f "$here/work-graph/scripts/install.sh" ] || git -C "$here" submodule update --init work-graph
      if tag=$(git -C "$here/work-graph" describe --tags --exact-match 2>/dev/null); then
        say "installing Work Graph $tag"
        WORK_GRAPH_VERSION=$tag sh "$here/work-graph/scripts/install.sh" --setup
      else
        say "installing Work Graph from source ($(git -C "$here/work-graph" rev-parse --short HEAD), no tag)"
        sh "$here/work-graph/scripts/install.sh" --from-source --setup
      fi
    fi
    if [ -n "$with_agent_flows" ]; then install_agent_flows; fi
    command -v herdr-app >/dev/null 2>&1 || say "Herdr is not installed: get it from https://herdr.dev" ;;
  *)
    sed -n '2,11s/^# \{0,1\}//p' "$0"
    exit 2 ;;
esac
