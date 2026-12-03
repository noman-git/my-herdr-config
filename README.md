# my-herdr-config

My [Herdr](https://herdr.dev) setup: settings, keys, layouts, notes for agents, and my mods.
`install.sh` puts it in place on a Mac and installs [Work Graph](https://github.com/noman-git/work-graph), which is a submodule here.
It is a submodule of my dotfiles, like my Neovim config.

```sh
git clone --recurse-submodules https://github.com/noman-git/my-herdr-config
my-herdr-config/install.sh
```

Install Herdr first, and [Cockpit](https://github.com/quaresc/cockpit) if you want the Cockpit layouts.

## What is here

| Path | In Herdr | How |
|---|---|---|
| `settings.json`, `keys.json` | `~/.config/herdr-app/` | link |
| `AGENTS.local.md` | `~/.config/herdr-app/` | link: notes on this setup that Herdr's agent instructions tell agents to read |
| `layouts/my-layout.json`, `layouts/my-cockpit.json` | `~/.config/herdr-app/layouts/` | link: my layouts |
| `layouts/cockpit*.json`, `layouts/cockpit*.svg` | `~/.config/herdr-app/layouts/` | link: Cockpit's layouts |
| `mods/` | `~/.config/herdr-app/mods/` | copy |
| `work-graph/` | `~/.local/bin/work-graph`, `~/.config/herdr-app/mods/work-graph` | submodule at a release tag; install.sh installs that release |

The config files are links, so a change made in Herdr (zoom, a key) shows up here as a change to commit.
Herdr writes through the links.

The mods are copies, because Herdr does not reload a mod whose folder or files are links:

- `my-spaces`: Herdr's `spaces` mod with the folders of [herdr-space-folders](https://github.com/jankeesvw/herdr-space-folders), colored letter tiles on the rail
- `my-tabs`: Herdr's `tabs` mod with my changes
- `my-toast`: Herdr's `toast` mod; agent and Cockpit toasts close at once
- `cockpit`: [Cockpit](https://github.com/quaresc/cockpit) with my local changes
- `agenttrail`: [agenttrail](https://github.com/sodiumsun/agenttrail)
- `pulse`: [Pulse](https://github.com/fatwang2/Pulse)

`AGENTS.local.md` describes each change in detail.

## Daily use

```sh
./install.sh save    # after a change to a mod in Herdr: copy it into this repo, then commit
./install.sh diff    # which mod files differ between this repo and Herdr
./install.sh         # put everything in place again, for example after a Cockpit update
```

Cockpit's own installer puts back its mod without my changes: run `./install.sh` after it.

To update Work Graph:

```sh
git -C work-graph fetch --tags && git -C work-graph checkout v0.1.9
./install.sh && git commit -am "Update Work Graph to 0.1.9"
```

A `work-graph` commit with no tag is built from source (needs Go).

## Not here

Spaces, space folders, agents, open tabs and every other file that Herdr writes itself (`view.json`, `shared.json`, `data/`, `layouts/.state/`), and Herdr's built-in mods and layouts.

## Licenses

Cockpit, agenttrail, Pulse and herdr-space-folders are MIT licensed (herdr-space-folders also Apache 2.0); their license texts are in `licenses/`.
