# my-herdr-config

My [Herdr](https://herdr.dev) setup: settings, keys, layouts, notes for agents, and my mods.
`install.sh` puts it in place on a Mac, builds [Cockpit](https://github.com/quaresc/cockpit) from my fork, and installs [Work Graph](https://github.com/noman-git/work-graph) and Agent Flows. All three are submodules here.
It is a submodule of my dotfiles, like my Neovim config.

```sh
git clone --recurse-submodules https://github.com/noman-git/my-herdr-config
my-herdr-config/install.sh
```

Install Herdr and Rust (`brew install rust`) first. `./install.sh --no-cockpit` leaves Cockpit out, and `--no-work-graph` and `--no-agent-flows` leave those out.

## What is here

| Path | In Herdr | How |
|---|---|---|
| `settings.json`, `keys.json` | `~/.config/herdr-app/` | link |
| `AGENTS.local.md` | `~/.config/herdr-app/` | link: notes on this setup that Herdr's agent instructions tell agents to read |
| `layouts/my-layout.json`, `layouts/my-cockpit.json` | `~/.config/herdr-app/layouts/` | link: my layouts |
| `mods/` | `~/.config/herdr-app/mods/` | copy |
| `cockpit/` | `~/.local/share/cockpit`, `~/.local/bin/cockpit`, Cockpit's layouts, mod and keys in `~/.config/herdr-app` | submodule: [my fork of Cockpit](https://github.com/noman-git/cockpit); install.sh builds it |
| `work-graph/` | `~/.local/bin/work-graph`, `~/.config/herdr-app/mods/work-graph` | submodule at a release tag; install.sh installs that release |
| `agent-flows/` | `~/.config/herdr-app/mods/agent-flows` | submodule: Agent Flows, a mod for workflows of coding agents; copy |
| `private/agent-flows/` | `~/.config/herdr-app/agent-flows/workflows`, `nodes` | copy of my workflows and saved nodes; git ignores this folder |

The config files are links, so a change made in Herdr (zoom, a key) shows up here as a change to commit.
Herdr writes through the links.

The mods are copies, because Herdr does not reload a mod whose folder or files are links:

- `my-spaces`: Herdr's `spaces` mod with the folders of [herdr-space-folders](https://github.com/jankeesvw/herdr-space-folders), colored letter tiles on the rail
- `my-tabs`: Herdr's `tabs` mod with my changes
- `my-new-menu`: Herdr's `new-menu` mod with a Canvas item, which opens Agent Flows' New canvas dialog; `my-tabs` opens it from its +
- `my-toast`: Herdr's `toast` mod; agent and Cockpit toasts close at once
- `agenttrail`: [agenttrail](https://github.com/sodiumsun/agenttrail)
- `pulse`: [Pulse](https://github.com/fatwang2/Pulse)

`AGENTS.local.md` describes each change in detail.

## Daily use

```sh
./install.sh save           # after a change to a mod in Herdr: copy it into this repo, then commit
./install.sh diff           # which mod files differ between this repo and Herdr
./install.sh                # put everything in place again
./install.sh agent-flows    # only Agent Flows, with my workflows and nodes
```

## Agent Flows

`agent-flows/` is a private repo for now, so a clone without access to it skips Agent Flows.
My own workflows and saved nodes are in `private/agent-flows/`, which git ignores, because their instructions name tools from work.
`install.sh` copies a workflow or node into Herdr only when Herdr does not have it, and it lists the ones whose Herdr copy differs.
`./install.sh save` copies the workflows and nodes I changed in the editor back into `private/agent-flows/`.
A workflow I delete in the editor moves to `deleted/workflows/` in Herdr's folder. `install.sh` does not copy it back, and `./install.sh save` removes it from `private/agent-flows/`.
To update Agent Flows: `git -C agent-flows pull`, `./install.sh agent-flows`, then commit the new submodule commit here.

## Cockpit

`cockpit/` is [noman-git/cockpit](https://github.com/noman-git/cockpit), a fork of Cockpit: its last release, my sidebar changes (`app/mods/cockpit`) and a fix to the hub (an older failed run of a check no longer counts).
`install.sh` builds it with cargo when the submodule moved (about 2 minutes, build files in `~/.cache/herdr-config`), puts it where Cockpit's own installer does, and runs `cockpit app install`.
It leaves out Cockpit's `.cockpit-install` file, so `cockpit update` does not put the upstream release over it.

A change to the Cockpit mod or program goes in the fork: commit and push in `cockpit/`, run `./install.sh`, then commit the new submodule commit here.
To take a new Cockpit release:

```sh
cd cockpit && git remote add upstream https://github.com/quaresc/cockpit  # once
git fetch upstream --tags && git merge v1.11.0 && git push
cd .. && ./install.sh && git commit -am "Update Cockpit to 1.11.0"
```

To update Work Graph:

```sh
git -C work-graph fetch --tags && git -C work-graph checkout v0.1.9
./install.sh && git commit -am "Update Work Graph to 0.1.9"
```

A `work-graph` commit with no tag is built from source (needs Go).

## Not here

Spaces, space folders, agents, open tabs and every other file that Herdr writes itself (`view.json`, `shared.json`, `data/`, `layouts/.state/`), and Herdr's built-in mods and layouts.

## Licenses

agenttrail, Pulse and herdr-space-folders are MIT licensed (herdr-space-folders also Apache 2.0); their license texts are in `licenses/`. Cockpit (MIT) has its own in `cockpit/`.
