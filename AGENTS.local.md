# Local setup notes

## Layout: my-layout

Clone of `main` (0.1.18). Changes:

- `sidebar`: 76 px (macOS rail).
- `spaces` block: `my-spaces` mod.
- `tabs` block: `my-tabs` mod.
- `panel-body` stack: added a `pulse` block after Files and Changes.
- `work-body` row: added a `trail` block (`agenttrail`, 340 px) at the right edge.

## my-spaces

Clone of the built-in `spaces` mod (0.1.18) with the folder feature of
jankeesvw/herdr-space-folders (commit 26442c6) added. It keeps the 0.1.18
machine reconnect, login help, logout warning, emoji avatars, scroll to the
active space, 6 git checks at a time and cancelled folder watches.

- Folders are saved in `~/.config/herdr-space-folders.json` on each machine
  (the same file and shared keys as Space Folders: `space-folders`,
  `space-folders.new`).
- Overlays (folder menu, edit dialog) open as mod `my-spaces`.
- A space inside a folder with a color takes the folder's color for its tile; other spaces keep `space.colors`.
- The rail (collapsed sidebar) shows each space as its colored letter tile, not its number.
- Key commands: `my-spaces.next`, `my-spaces.prev`.
- On the rail, a folder shows as its colored tile; click folds it.

## my-tabs

Clone of `tabs` (0.1.18). Shows a button for each of `files`, `changes` and
`pulse` that exists in `panel-body`. It ignores the shared `workspace.panels`
value (the welcome screen set it to `[]`). Pulse icon: `mods/my-tabs/pulse.svg`.

## Mods copied from GitHub (not forks)

Clones of the sources are in `~/code/herdr-mods/upstream/`.

| Mod | Source | Commit |
|---|---|---|
| `agenttrail` | sodiumsun/agenttrail, `herdr/agenttrail/mods/agenttrail` | 3785d4e |
| `pulse` | fatwang2/Pulse, `herdr/pulse/mods/pulse` | 37fa8e1 |

## keys.json

Section `layout:my-layout`: `alt-up` and `alt-down`, `ctrl-shift-pageup` and
`ctrl-shift-pagedown` move through spaces in folder order (`my-spaces.prev` and
`.next`). keys.json is now edited, so new default keys from app updates must be
added by hand.

## Layout: my-cockpit

Made from my-layout (not a clone of a shipped layout, so no `cloned_from`). Cockpit
treats any layout it does not know as its `cockpit` layout, so the ids it switches
are kept: `center` (stack), `work`, `view`, `panel`, `panel-body`.

- `sidebar` 268 px, top to bottom: `cockpit-top` (cockpit app `sidebar`, `"part": "top"`: search, usage,
  app buttons; it resizes its block to its content), `spaces` (`my-spaces`, weight 1), `cockpit-sidebar`
  (cockpit app `sidebar`, `"part": "agents"`, weight 1.3: Agents list and the Cockpit settings link).
- Local Cockpit changes (`app/mods/cockpit/sidebar.js` and new `my-folders.js`, `my-context.js`) are
  commits in my Cockpit fork, the `cockpit/` submodule of my-herdr-config:
  - sidebar prop `"spaces": false` hides Cockpit's own spaces list;
  - sidebar prop `"part"` (`"top"` or `"agents"`) splits the sidebar in two blocks. The Agents header then has
    a chevron that folds the block: `layout.resize` to 74 px (110 with the update tag), weight 1 to open.
    The block's size is the state. Folding also sets an open `spaces` block to weight 1, to fill the room;
  - Agents group button cycles folder (default), ticket, stage. The old "space" mode is gone (a stored
    "space" reads as folder). Folder mode groups agents by the my-spaces folder of their space, folders
    in their sidebar order, spaces in no folder under "No folder". Ticket mode puts agents with no
    ticket in their folder group. Right-click a folder group: the my-spaces folder menu (color,
    "Edit folder…" to rename, delete), so a group's name is its folder's name;
  - each agent logo (rows and group headers) is drawn in one color: its folder's color, else its
    space color, else the brand colors (`TintedLogo` in `my-folders.js`). No separate color square;
  - agents keep a fixed place: inside a group they go by space (spaces list order), then tab. The
    "Needs you" band that moved waiting agents to the top is off (`band = []`); the status mark shows it;
  - collapsed sidebar (rail) with `"spaces": false`: `agentRail` draws each agent as its tinted logo with
    its status mark, groups in list order with a line between them, folded groups as "+n";
  - eye button in the Agents header cycles three views, saved in shared `cockpit.agents.compact`:
    full (false), space name only (true), no name ("bare": logo, context and time only).
    Short and bare rows have no hover card;
  - folded agent groups are saved in localStorage `cockpit.agents.folded`.
  - each Claude agent row shows its context size ("430k") before its time, with a tooltip:
    `my-context.js` reads it every 8 s with one `sh` call (`tail -c 2MB | grep`, no helper): the
    usage of the last main-thread assistant reply (input + cache read + cache write + output
    tokens) at the end of each transcript. Replaces the context-bar Claude plugin (disabled).
  Change them in the fork and run my-herdr-config's `install.sh`, which builds and installs the fork.
  `cockpit update` does not replace this build.
- Cockpit hub fix in the fork: of the checks on a PR's head commit, only the newest run of each
  workflow and name counts, so an older failed run of a workflow that ran twice does not keep the
  agent in Needs you (`herdr/tui/hub/src/feed/github_ci.rs`, `newest`).
- `main-area` column: `topbar` (my-tabs + cockpit `bell` 52 px), `center` stack, cockpit `status` 34 px.
- `center` stack, active `work`: `work` row = `view` stack (`main` terminals, `agent`
  focused agent) + `panel` (420 px). Work Graph (`work-graph`) is in the panel stack as `work-graph` ("Work Graph" button), not a fixed column. Other children:
  `home`, `inbox`, `runbook`, `todo`, `meetings`, `monitor`, `routines`, `mail` (cockpit apps).
- `panel-body`: files, changes, show, review, runbook-panel (runbook, scope focused), work-graph (mod work-graph), pulse.
- keys.json `layout:my-cockpit`: my-spaces next/prev keys; `cmd-alt-9` work (terminals),
  `cmd-alt-0` home, `cmd-alt-1..7` inbox, runbook, todo, meetings, monitor, routines, mail;
  `cmd-j` next waiting agent, `cmd-shift-j` next blocked, `cmd-shift-u` next done.

## my-tabs (update)

Panel buttons now come from the ids in `panel-body`, in order, for the ids it knows:
files, changes, show, review, runbook-panel, work-graph (Work Graph), pulse.

## my-toast

Clone of `toast` (0.1.18), set as `"toast": "my-toast"` on the roots of my-layout and
my-cockpit. It closes at once: agent toasts (action `agent.focus`) and Cockpit toasts
(action `cockpit.target:*` or an icon under `mods/cockpit/`). Every other toast shows
as before. Agent sounds (settings.json `sounds`) are separate and still play.
Tested with a temporary mod that posted one of each.

## my-spaces collapse

The Spaces header has a chevron (and the "Spaces" label is clickable) that runs
`layout.resize {id:"spaces", px:31}` to collapse the block to its header, and
`layout.resize {id:"spaces", weight:1}` to open it. The block's size is the state
(px <= 40 means collapsed), so it stays after a restart. Both layouts set the
`spaces` block `min` to 31 so the collapse is not clamped.

## my-spaces badges

Each space row has a count badge (`news.js`, no Herdr imports, so node can test it): agents of the space
that ask, failed or are done and not opened, Agent Flows runs with status `needs`
(`shared("agent-flows.runs")`), and pilots with a new answer (`shared("agent-flows.canvas.<tab>")`). A run's
agents and a pilot count only through their run and canvas. Color `blocked` when something needs me, else
`done`. A folded folder shows the sum of its spaces, and the Spaces header the sum of all when the block is
folded. GitHub events are only in Cockpit's bell.

## work-graph (Work Graph)

Its own repo: `~/code/work-graph` (local git repo; `mods/work-graph`, `helper/`, README,
RECIPE.md for herdr.dev). Install or update from the repo with `~/code/work-graph/scripts/install.sh --from-source`
(without the option it downloads the latest GitHub release instead): it
builds the helper to `~/.local/bin/work-graph` and copies the mod to `mods/work-graph`. Do not
symlink the mod folder: Herdr does not reload a symlinked mod, so older copies keep old code.
Edit in the repo, then run the script. Replaces my-agent-graph, my-trail and herdr-trail
(deleted, no backups).
In my-cockpit it is the `work-graph` block of `panel-body`; the tab bar button says "Work Graph" (my-tabs); the mod shows no title of its own.
It shows the plan of the Claude Code session in the focused terminal and every action on it.

- Data: `work-graph graph <terminal>`, every 2 s while a session on the plan is live, else 6 s,
  only while the window is visible. The plan is the last `.plans/*.md` or
  `openspec/changes/<name>/tasks.md` the session read or edited. Sessions in the repo's
  worktrees (and other sessions in the same checkout) that touched the same plan join the
  graph: the one that touched it first is M, the others W, V, U, T, S. Subagents get a letter
  from their task description (first letters of the nouns: "Write limiter tests" is L).
- IDs: main session actions are #1, #2; other sessions W1, W2; subagents L1, L2.
- Steps come from step lines Claude writes ("Step 3: …", "Back to step 1: …", "Off plan: …").
  Actions with no step line are in step 0, "No step". Nothing is guessed.
- Panel (< 760 px, built from prototype B of the "Agent Graph Prototypes" artifact):
  title bar ("Plan (name.md) ›" button, Changes icon with its count, live dot, ⤢), step segment bar (click filters by
  step; thin bars with no numbers when a number does not fit, about 20 steps or more; they
  wrap past about 60), filter tokens with ×, "Filter ▾" button, Fold toggles
  (Reads, Subagents, Tests, on by default, kept in localStorage), route log, and a sheet
  under the log (64% of the height) for the clicked row.
- Controls (`button()`, `seg()`, `toggle()`, `ghost()` in main.js; "Work Graph Controls" artifact
  https://claude.ai/artifact/HoddggR8PomkNtVXg5DXfc): buttons have a border and raised fill,
  switches are one sunken track with the picked option raised, toggles are pills with a checkbox;
  ⤢ and ✕ are plain glyphs. Log rows and step headers have style-only hover hints ("›", the
  filter icon: no color of their own, they take the row's hover text color), because Herdr
  refuses `on_hover` from a virtual list's item renderer and the row then draws nothing. Lane
  names and Code steps use `on_hover` and `this.hot` ("only this step").
- A new wide tab gets `terminal` and `from` (tab) props; the feed falls back to a terminal of
  that tab, or of the focused tab, until a terminal gets focus.
- "Filter ▾" has no steps (the step bar does that): Agent (all, main, sessions, subagents)
  and Action (kinds, several at a time; none checked means all): Git file edits (path in the git
  changes), Non-git file edits, Reads, Commands, Tests (`isTest` in model.js: go test, npm
  test, pytest, vitest, cargo test, make test, ...), Subagents. Tokens: one for the agent, one
  for the kinds. With an agent or kind filter, the step bar, the lane names and the Code step
  list grey out the steps with no matching action, and those cannot be clicked; lane chips the
  filter leaves out are dimmed.
- Log rows: step headers (badge, title in the step color, 11% step tint; "Back to step n" in
  red), rows with a 6% step tint, a fixed 96 px right column (`RT`) so every name ends in "…"
  at the same place (full text in a tooltip). Fold rows: "read n files", the subagent call row
  (click opens its run in place), "n checks" (click opens them). Other sessions (W) are a solid
  line with square markers; subagents are small squares in their own track.
- Sheets: an action (command output, a subagent's actions, "Only step n"); a file with
  Git, This edit (when opened from an edit) and All agent edits, Git first; a branch chip
  "⎇ <ref> ▾" with Local or Origin and the branch list (`work-graph branches`); a yellow note
  for an untracked file; for a git-ignored file Git struck through in the view switch and the
  yellow line "This file is not tracked by git" after it; the Changes list (Git changes or All files). Menus open inline, not floating: this
  GPUI has no occlusion, so a floating menu would also pass clicks to the rows under it.
- Base branch: kept for each repo root in `shared("work-graph.bases")` (the default ref is
  not stored). The feed passes `--base <root>=<ref>` to `work-graph graph`, and file diffs
  pass `--base <ref>` to `filediff`.
- Wide (expanded tab): Lanes or Code in the title bar. Lanes: one lane per step (names 290 px,
  click filters), every action always shown (a filter dims the other chips), "now" line, a
  chip click opens the action in the inspector; the log (with All or Files, filters and Fold
  chips) on the left and the inspector (the sheet views) on the right. Code: file cards at
  full width; a card opens its diff in the inspector under the cards (55% of the height), and
  with nothing open there is no inspector.
- Colors: green, red and amber only mean +/−, pass/fail and running. Step, session and
  subagent colors stay in hues 185 to 315 (`STEP_COLORS`, `SESSION_COLORS`, `SUB_COLORS` in
  model.js).
- `on_size_change` reports window px: main.js divides by `settings().zoom`.
- Collapse closes only a "Work Graph" tab whose panes are all this mod, never the focused
  tab as such (focus can be on another tab when the command runs).
- Test hook: `~/.cache/work-graph/test.json` `{"transcript", "cwd"}` makes every copy show
  that transcript (`work-graph graph-file`) in place of the focused terminal. Delete it after a test.
- Commands: `work-graph.expand`, `.collapse`, `.close` (closes the sheet), `.menu`,
  `.fold-reads`, `.fold-subs`, `.fold-tests`, `.step-<id>` (`.step-` clears), `.who-<letter>`,
  `.all`, `.changes`, `.firstfile`, `.lastfile`, `.lastdiff`, `.lastcmd`, `.lastsub`,
  `.src-git`, `.src-edit`, `.src-edits`, `.basemenu`, `.base-<ref>` (first repo), `.git`,
  `.allfiles`, `.only-files`, `.only-all`, `.lanes`, `.code`, `.kind-<id>` (`.kind-` clears),
  `.plan` (Plan sheet), `.plan-tasks`, `.plan-proposal`, `.plan-design`.
- Plan sheet: a click on the plan name in the title bar. The plan file as Markdown
  (`TextView.markdown`, `highlight_range` on step lines: current step 25%, done 9% of the step
  color); OpenSpec changes get Tasks, Proposal and Design tabs. Read again on each feed tick.
- OpenSpec: `Working on task 3/7: <text>` (from `/opsx:apply`) is a step line (task ID in the
  text, else title match, else the nth task). An archived change is found in
  `openspec/changes/archive/<date>-<name>/`.
- localStorage is per props: the panel copy and the wide tab copy keep their own Lanes or
  Code choice and folds. A command reaches every shown copy.
- Theme colors such as `hover` already have an alpha part (`#ffffff0e`). Use `tint(c, a)`
  in main.js, never `c + "66"`: GPUI rejects the color, and inside a virtual list the row
  then draws nothing, with no error.
- The diff view uses "JetBrains Mono NL" (cask `font-jetbrains-mono`, in ~/Library/Fonts).
  GPUI has no switch for ligatures in mods, so the font must have none.
- Files: `main.js` (view, feed, panel), `model.js` (no Herdr imports; node can test it), `full.js`.

## Plan-driven work with Claude (Work Graph rules)

- `~/.claude/CLAUDE.md` section "Plan-driven work (Work Graph)": plan first for more than 2
  steps, step lines, check boxes, back-links, "Off plan".
- `~/.claude/commands/plan.md`: `/plan <what>` writes `.plans/<name>.md` and waits for OK.
- `.plans/` is in `~/.gitignore_global`.
- Gate hook in `~/.claude/settings.json` (dotfiles, PR #8): PreToolUse on
  Edit|MultiEdit|Write|NotebookEdit|Bash|Agent runs `work-graph gate`. With an open plan it
  stops the call (exit 2) until a step line follows the last checked box. It lets through
  subagent calls, edits of the plan file, plain read-only Bash, sessions with no plan and
  finished plans. Claude Code writes a message (its text and its calls) to the transcript
  only after the PreToolUse hook ends. So when the call's own `tool_use_id` is not in the
  transcript yet, the gate cannot see a step line in that message and lets the call through.
  Calls in later messages are stopped if no step line was written. When the call is in the
  transcript, the gate ignores what comes after it, for parallel calls. (`gate_test.go`)
- Step numbers: `.plans` 1 to n, no sub-steps; OpenSpec N.1, N.2 under `## N.` groups. The gate
  stops a plan edit that changes the step list with numbers out of order (`numbering.go`);
  tick-only edits pass. The helper follows renumbering through the plan versions in the
  transcript (Edit `originalFile`, Write `content`, full Reads) and the file on disk, matching
  steps by title, then by shared words (`versions.go`, `renumber_test.go`).
- Cockpit sidebar: each Claude agent row shows a step chip ("4/6", "no step", "✓ 6/6") from
  `work-graph steps <session ids>`, run with the context poll (`my-context.js`).

## work-graph helper (Go)

Source `~/code/work-graph/helper` (Go, standard library only, no comments by the user's
rule). Binary `~/.local/bin/work-graph`. Commands: `graph <terminal>`, `graph-file <transcript>
<cwd>` (tests), `diff <transcript> <tool use id>`, `filediff <cwd> <path>`, `branches <cwd>`,
`steps <session ids>` (Cockpit patch), `gate` (Claude PreToolUse hook); `--base` on graph and
filediff. Plan ticks count from Edit and from Bash commands that name the plan file (`sed -i`),
and a Bash command that names an existing plan file counts as a touch of it (latest plan).
Cache: `~/.cache/work-graph/scan.json` (which transcripts touched which plan).
Rebuild after a change:
`cd ~/code/work-graph/helper && go vet ./... && go test ./...`, then `scripts/install.sh --from-source`.
Releases: `scripts/build-release.sh <version>` builds `dist/`; a `v*` tag runs `.github/workflows/release.yml`.
