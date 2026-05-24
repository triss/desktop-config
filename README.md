# Suckless Environment

This repository is the canonical copy of this machine's suckless desktop setup.

## Contents

- `src/st-0.9`: patched `st`
- `src/dwm-6.4`: patched `dwm`
- `bin/`: helper scripts used by the dwm session
- `config/`: config files linked into `$HOME`
- `scripts/deploy.sh`: install dependencies, build, and link the setup

## Deploy

```sh
./scripts/deploy.sh
```

Useful narrower targets:

```sh
./scripts/deploy.sh deps
./scripts/deploy.sh build
./scripts/deploy.sh links
```

The deploy script builds `st` and `dwm` into `~/.local/bin`, then links the live config files and helper scripts back to this repository.

## Active dwm Bindings

- `Super+t`: jump or launch terminal
- `Super+w`: jump or launch browser
- `Super+Space`: rofi combi
- `Super+j/k`: focus next/previous window
- `Super+h/l`: resize master area
- `Super+Enter`: zoom focused window to master
- `Super+\``: tiled layout
- `Super+f`: monocle layout
- `Super+Shift+f`: floating layout
- `Super+Shift+q`: close focused window
- `Super+1..9`: view tag
- `Super+Shift+1..9`: move window to tag

`sxhkd` is no longer required for dwm shortcuts. `config/sxhkd/sxhkdrc` is kept only as a legacy reference.

## st

- Mouse wheel: scroll terminal history
- `Shift+PageUp` / `Shift+PageDown`: page through terminal history
- `Ctrl+=` / `Ctrl+-`: increase/decrease font size
