# Suckless Environment

This repository is the canonical copy of this machine's suckless desktop setup.

## Contents

- `src/st-0.9`: patched `st`
- `src/dwm-6.4`: patched `dwm`
- `bin/`: helper scripts used by the dwm session
- `config/`: config files linked into `$HOME`
- `config/nvim`: Neovim config linked to `~/.config/nvim`
- `scripts/deploy.sh`: install dependencies, build, and link the setup

## Deploy

```sh
./scripts/deploy.sh
```

Optional script targets:

```sh
./scripts/deploy.sh deps
./scripts/deploy.sh nvim
./scripts/deploy.sh build
./scripts/deploy.sh links
```

The deploy script builds `st` and `dwm` into `~/.local/bin`, then links the live config files and helper scripts back to this repository.
It installs the latest upstream stable Neovim tarball into `~/.local/opt`, links `nvim` into `~/.local/bin`, and links `config/nvim` to `~/.config/nvim`.

### Codex deployment

Codex should make changes in this repository first and deploy only through `./scripts/deploy.sh`. Do not install binaries, copy files, or update links piecemeal.

## Active dwm Bindings

- `Super+Space`: rofi combi
- `Super+w`: wifi network picker
- `Super+j/k`: focus next/previous window
- `Super+h/l`: resize master area
- `Super+-/=`: decrease/increase all gaps
- `Super+Shift+-/=`: decrease/increase inner gaps
- `Super+Ctrl+-/=`: decrease/increase outer gaps
- `Super+0`: toggle gaps
- `Super+Shift+0`: reset gaps
- `Super+Enter`: zoom focused window to master
- `Super+\``: deck layout
- `Super+t`: tiled layout
- `Super+f`: monocle layout
- `Super+Shift+f`: floating layout
- `Super+r`: restart dwm
- `Super+Shift+q`: close focused window
- `Super+1..9`: view tag
- `Super+Ctrl+1..9`: toggle tag view
- `Super+Shift+1..9`: move window to tag
- `Super+Ctrl+Shift+1..9`: toggle window on tag

Media keys are also handled directly by `dwm`:

- Audio mute, volume down, volume up
- Screen brightness down, screen brightness up
- Keyboard backlight down, keyboard backlight up

## dwm Patches

This dwm build includes:

- Catppuccin Mocha colors for the bar, status area, and dmenu
- Deck as the default layout
- Vanity-style gaps with smart outer gaps for a single tiled window
- Rounded client corners using the X Shape extension
- Native media key handling
- Native `Super+w` wifi picker integration
- Native `Super+r` dwm restart

The X root backdrop is set to Catppuccin Mocha `crust` (`#11111b`) during `bin/dwm-autostart`.

## Status Bar

`bin/dwm-status` writes the root window name for the dwm bar. It shows wifi, volume, battery, and clock text. The status area uses the Catppuccin Mocha colors configured in `src/dwm-6.4/config.h`.

## Wifi Picker

`bin/rofi-wifi` uses `nmcli` and `rofi` to list nearby wifi networks, connect to saved networks, and prompt for a password when needed.

## st

- Mouse wheel: scroll terminal history
- `Shift+PageUp` / `Shift+PageDown`: page through terminal history
- `Ctrl+=` / `Ctrl+-`: increase/decrease font size
