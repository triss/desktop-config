# Suckless Environment

This repository is the canonical copy of this machine's suckless desktop setup.

## Contents

- `src/st-0.9`: patched `st`
- `src/dwm-6.4`: patched `dwm`
- `src/lemonbar-xft`: Xft-capable `lemonbar` for the bspwm status bar
- `bin/`: helper scripts used by the dwm and bspwm sessions
- `config/`: config files linked into `$HOME`
- `config/bash/theme.sh`: Bash prompt theme snippet
- `config/bspwm/bspwmrc`: alternate bspwm window-manager config
- `config/dircolors`: `ls`/`dircolors` color theme
- `config/nvim`: Neovim config linked to `~/.config/nvim`
- `config/sxhkd/sxhkdrc`: bspwm hotkeys
- `config/tmux/tmux.conf`: tmux config using the shared Catppuccin Mocha palette
- `config/xsessions`: display-manager session entries
- `config/systemd/user`: user services and timers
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
./scripts/deploy.sh udev
./scripts/deploy.sh logind
./scripts/deploy.sh xsessions
./scripts/deploy.sh media-watch-log
```

The deploy script builds `st`, `dwm`, and the Xft-capable `lemonbar` into `~/.local/bin`, installs the configured FiraCode Nerd Font into `~/.local/share/fonts` when missing, installs the latest upstream stable Neovim tarball into `~/.local/opt`, links the live config files and helper scripts back to this repository, installs the backlight udev rule, and installs the logind power-key override.
It links `nvim` into both `~/.local/bin` and `~/bin`, links `config/nvim` to `~/.config/nvim`, links `config/bspwm` to `~/.config/bspwm`, links `config/sxhkd` to `~/.config/sxhkd`, links `config/tmux/tmux.conf` to both `~/.config/tmux/tmux.conf` and `~/.tmux.conf`, and links user systemd units under `~/.config/systemd/user`.
The `links` target also links the alternate bspwm session entry under `~/.local/share/xsessions`.
The `udev` target installs only the backlight permission rule into `/etc/udev/rules.d/` and needs admin privileges.
The `logind` target installs only the power-key override into `/etc/systemd/logind.conf.d/` and reloads `systemd-logind`.
The `xsessions` target installs the bspwm display-manager entry into `/usr/share/xsessions/` and needs admin privileges.

### Codex deployment

Codex should make changes in this repository first and deploy only through `./scripts/deploy.sh`. Do not install binaries, copy files, or update links piecemeal.

## Active dwm Bindings

- `Super+Space`: rofi combi
- `Super+t`: launch st
- `Super+Shift+Enter`: tmux window picker
- `Super+w`: wifi network picker
- `Super+j/k`: focus next/previous window
- `Super+h/l`: resize master area
- `Super+Enter`: zoom focused window to master
- `Super+\``: tiled layout
- `Super+d`: deck layout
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
- MacBook power button: rofi menu for Lock, Log out, Reboot, Suspend

The power-button binding needs `config/logind/90-suckless-power-key.conf` installed so `systemd-logind` ignores the hardware power key instead of shutting the machine down before dwm sees it.

## Active bspwm Bindings

The alternate bspwm session uses `sxhkd` for key bindings:

- `Super+Enter`: launch `$TERMINAL`, defaulting to `st`
- `Super+Shift+Enter`: tmux window picker
- `Super+Space`: `dmenu_run`
- Power key: rofi power menu
- `Super+Escape`: reload `sxhkd`
- `Super+Alt+q`: quit bspwm
- `Super+Alt+r`: restart bspwm
- `Super+w`: close focused window
- `Super+Shift+w`: kill focused window
- `Super+m`: toggle tiled/monocle layout
- `Super+t`: tiled
- `Super+Shift+t`: pseudo-tiled
- `Super+s`: floating
- `Super+f`: fullscreen
- `Super+h/j/k/l`: focus west/south/north/east
- `Super+Shift+h/j/k/l`: swap west/south/north/east
- `Super+1..9,0`: focus desktop 1..10
- `Super+Shift+1..9,0`: move focused window to desktop 1..10
- `Super+Ctrl+h/j/k/l`: preselect split direction
- `Super+Alt+h/j/k/l`: expand a window edge
- `Super+Alt+Shift+h/j/k/l`: contract a window edge
- `Super+Arrow keys`: move a floating window

## Session Startup

`config/xsession` puts `~/.local/bin` and `~/bin` first in `PATH`, runs `bin/dwm-autostart`, then starts `~/.local/bin/dwm`.

`bin/dwm-autostart`:

- Sets the X root backdrop to Catppuccin Mocha `crust` (`#11111b`)
- Sets keyboard repeat rate
- Starts `dunst`, `stalonetray`, `udiskie`, and `bin/dwm-status`

`udiskie` automounts removable media through `udisks2`, normally under `/media/tris/<label-or-uuid>`.

The alternate bspwm path is:

- `config/xsession-bspwm`: starts `~/.local/bin/bspwm-session`
- `bin/bspwm-session`: sets `PATH`, sets `TERMINAL`, runs `bin/bspwm-autostart`, then starts `bspwm`
- `bin/bspwm-autostart`: starts the shared X helpers for the bspwm session: `dunst`, `stalonetray`, `udiskie`, and `bin/bspwm-status`
- `config/bspwm/bspwmrc`: starts `sxhkd`, creates ten desktops, configures gaps/borders, and applies the bspwm app rules

## Xsession Options

There are three practical ways to use the bspwm session:

- Display-manager menu entry: use `./scripts/deploy.sh xsessions` to install `Suckless bspwm` under `/usr/share/xsessions/`. This is the most reliable option for login managers such as LightDM, GDM, and SDDM.
- User-local display-manager entry: `./scripts/deploy.sh links` links the same entry under `~/.local/share/xsessions/`. Some display managers read this, but not all.
- Manual/default switch: link `config/xsession-bspwm` to `~/.xsession` if bspwm should become the default `.xsession` started by `startx` or a display manager's generic Xsession option.

The current default stays on dwm because `deploy_links` still links `config/xsession` to `~/.xsession`.

## Brightness Permissions

`brightnessctl` needs permission to the backlight and keyboard-backlight devices. This repo includes [config/udev/90-backlight.rules](/home/tris/suckless/config/udev/90-backlight.rules) with `uaccess` tags for both. It must be installed under `/etc/udev/rules.d/` with admin privileges, then the affected devices or the machine need a replug/reboot or udev reload.

## dwm Patches

This dwm build includes:

- Catppuccin Mocha colors for the bar, status area, and dmenu
- Tiled as the default layout
- Obvious Catppuccin mauve border on the focused window
- Vanity-style gaps with smart outer gaps for a single tiled window
- Rounded client corners using the X Shape extension
- Native media key handling
- Native `Super+w` wifi picker integration
- Native `Super+r` dwm restart
- Native MacBook power-button rofi menu

The deck layout keeps the master area visible and stacks non-master windows on the right as a single deck.

## Status Bar

`bin/dwm-status-string` builds the status text as a plain string for easier testing. `bin/dwm-status` writes that string to the root window name for the dwm bar. `bin/bspwm-status-string` exposes the same wifi, CPU, memory, temperature, volume, active pomodoro, battery, and clock sections using lemonbar `%{F...}`/`%{B...}` formatting, and `bin/bspwm-status` pipes it into lemonbar for the bspwm session using the same FiraCode Nerd Font Mono 14 font as `st`. The bspwm bar expects an Xft-capable lemonbar build for that TrueType font. The battery percentage is derived from the charge ratio so it matches the usable full charge instead of the design capacity. The status areas use the same Catppuccin Mocha palette.

## Wifi Picker

`bin/rofi-wifi` uses `nmcli` and `rofi` to list nearby wifi networks, connect to saved networks, and prompt for a password when needed.
It opens from NetworkManager's cached scan results for speed and includes a `refresh scan` option for a full rescan.

## Audio Files

`bin/random_wavs.sh` prints a random subset of `.wav` files under a directory.

Example:

```sh
random_wavs.sh 5 ~/Music
```

## Media Watch Log

`bin/media-watch-log` uses `playerctl` to append watched or listened media to `~/notes/what-have-i-watched.md` in Markdown. It logs browser video players immediately because Chrome/Chromium often expose YouTube metadata without a URL, and logs Spotify, ncspot, or VLC media after the same item has played for at least five minutes. Items are only logged once per day. New entries are also sent to dunst with the exact log line as the notification body.

The timer runs every 30 seconds after it is enabled:

```sh
./scripts/deploy.sh media-watch-log
```

## Pomodoro

`bin/pom` starts a pomodoro, replacing any active one. Pomodoros default to 20 minutes, log start and finish entries under daily headings in `~/notes/pomodoros.md`, show the active message and countdown in the dwm status bar, and send a dunst notification when finished.

Examples:

```sh
pom write README
pom -m 25 refactor status bar
pom status
pom stop
```

## MIDI Monitor

`bin/aseqdump-color` colorizes `aseqdump` output by event type using the same Catppuccin-style palette as the rest of the setup:

- `Control change`: cyan
- `Note on`: green
- `Note off`: red
- `Clock`: yellow
- `Program change`: lavender
- `Pitch bend`: peach
- `Poly aftertouch`: teal
- `Channel aftertouch`: pink
- `System exclusive`: lavender
- `Song position pointer` and `Song select`: sky
- `Start`: green
- `Continue`: blue
- `Stop`: red
- `Reset`: crust
- `Active Sensing`: text

Example:

```sh
aseqdump-color -p 20:0
```

`bin/aseqdump-rofi` opens a `rofi` picker for MIDI inputs, then launches `st` running `aseqdump-color` for the selected port.

## Neovim

`scripts/deploy.sh nvim` installs the latest upstream stable Neovim release from the official Linux tarball and links it into the user `PATH`.
`scripts/deploy.sh links` also installs the Bash prompt theme snippet under `~/.config/suckless/bash/theme.sh`, the `ls` color config under `~/.config/suckless/dircolors`, and appends a guarded source block to `~/.bashrc`.
The Bash prompt also updates the `st` window title to `user@host: path`, which makes rofi's window picker show the current directory.

The Neovim config uses `xclip` or `xsel` for X selections:

- `+` maps to X11 CLIPBOARD
- `*` maps to X11 PRIMARY for middle-click paste
- plain yanks populate both through `clipboard=unnamed,unnamedplus`
- Markdown files enable UK spell checking with `spelllang=en_gb`

## tmux

`config/tmux/tmux.conf` uses the shared Catppuccin Mocha colours for the status bar, active window, panes, copy mode, prompts, and clock. It enables true colour support, mouse handling, and focus events.

Plain `st` launches start `tmux new-session` by default, so each interactive terminal opens attached to a fresh tmux session. Command terminals launched with `st -e ...` keep running their explicit command directly.
`bin/rofi-tmux-window` lists tmux windows across sessions in rofi. Choosing a window switches the target tmux session to that window, focuses an already attached `st` client when one can be found, or opens a new `st` attached to the selected session.

## st

- Mouse wheel: scroll terminal history
- `Shift+PageUp` / `Shift+PageDown`: page through terminal history
- `Ctrl+=` / `Ctrl+-`: increase/decrease font size
