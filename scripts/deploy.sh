#!/bin/sh
set -eu

repo_dir="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
home_dir="${HOME:-/home/tris}"

install_deps() {
	if command -v apt-get >/dev/null 2>&1; then
		sudo apt-get update
		sudo apt-get install -y \
			build-essential \
			ca-certificates \
			curl \
			pkg-config \
			libx11-dev \
			libx11-xcb-dev \
			libxext-dev \
			libxft-dev \
			libxcb-randr0-dev \
			libxcb-xinerama0-dev \
			libfontconfig-dev \
			libfreetype-dev \
			libxrender-dev \
			libnotify-bin \
			stterm \
			dwm \
			suckless-tools \
			rofi \
			dunst \
			stalonetray \
			udiskie \
			bspwm \
			sxhkd \
			lemonbar \
			network-manager \
			brightnessctl \
			playerctl \
			tmux \
			x11-xserver-utils \
			xclip \
			xdotool
	fi

	install_firacode_nerd_font
}

install_firacode_nerd_font() {
	if command -v fc-match >/dev/null 2>&1 &&
		[ "$(fc-match -f '%{family}\n' 'FiraCode Nerd Font Mono' | sed 's/,.*//')" = "FiraCode Nerd Font Mono" ]; then
		return 0
	fi

	font_url="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/FiraCode.tar.xz"
	font_tmp="$(mktemp -d)"
	font_dir="$home_dir/.local/share/fonts/FiraCodeNerdFont"
	mkdir -p "$font_dir"
	trap 'rm -rf "$font_tmp"' EXIT HUP INT TERM

	if command -v curl >/dev/null 2>&1; then
		curl -fL "$font_url" -o "$font_tmp/FiraCode.tar.xz"
	elif command -v wget >/dev/null 2>&1; then
		wget -O "$font_tmp/FiraCode.tar.xz" "$font_url"
	else
		printf 'missing command: curl or wget\n' >&2
		exit 1
	fi

	tar -C "$font_tmp" -xf "$font_tmp/FiraCode.tar.xz"
	find "$font_tmp" -type f -name '*.ttf' -exec install -m 644 {} "$font_dir" \;

	if command -v fc-cache >/dev/null 2>&1; then
		fc-cache -f "$font_dir"
	fi
}

install_neovim_latest() {
	nvim_arch="$(uname -m)"
	case "$nvim_arch" in
		x86_64|amd64)
			nvim_asset="nvim-linux-x86_64.tar.gz"
			nvim_dir="nvim-linux-x86_64"
			;;
		aarch64|arm64)
			nvim_asset="nvim-linux-arm64.tar.gz"
			nvim_dir="nvim-linux-arm64"
			;;
		*)
			printf 'unsupported Neovim architecture: %s\n' "$nvim_arch" >&2
			exit 1
			;;
	esac

	nvim_url="https://github.com/neovim/neovim/releases/latest/download/$nvim_asset"
	nvim_tmp="$(mktemp -d)"
	nvim_opt="$home_dir/.local/opt"
	nvim_install="$nvim_opt/$nvim_dir"
	mkdir -p "$nvim_opt" "$home_dir/.local/bin" "$home_dir/bin"
	trap 'rm -rf "$nvim_tmp"' EXIT HUP INT TERM

	if command -v curl >/dev/null 2>&1; then
		curl -fL "$nvim_url" -o "$nvim_tmp/$nvim_asset"
	elif command -v wget >/dev/null 2>&1; then
		wget -O "$nvim_tmp/$nvim_asset" "$nvim_url"
	else
		printf 'missing command: curl or wget\n' >&2
		exit 1
	fi

	tar -C "$nvim_tmp" -xzf "$nvim_tmp/$nvim_asset"
	rm -rf "$nvim_install"
	mv "$nvim_tmp/$nvim_dir" "$nvim_install"
	ln -sfn "$nvim_install/bin/nvim" "$home_dir/.local/bin/nvim"
	ln -sfn "$nvim_install/bin/nvim" "$home_dir/bin/nvim"
	"$home_dir/.local/bin/nvim" --version | sed -n '1p'
}

link_file() {
	src="$1"
	dst="$2"
	mkdir -p "$(dirname -- "$dst")"
	if [ -e "$dst" ] && [ ! -L "$dst" ]; then
		mv "$dst" "$dst.bak.$(date +%Y%m%d%H%M%S)"
	fi
	ln -sfn "$src" "$dst"
}

install_bashrc_hook() {
	bashrc="$1"
	theme_path="$2"
	marker_begin="# >>> suckless bash theme >>>"
	marker_end="# <<< suckless bash theme <<<"

	mkdir -p "$(dirname -- "$bashrc")"

	if [ ! -e "$bashrc" ]; then
		cat > "$bashrc" <<EOF
$marker_begin
if [ -r "$theme_path" ]; then
	. "$theme_path"
fi
$marker_end
EOF
		return 0
	fi

	if ! grep -Fq "$marker_begin" "$bashrc"; then
		printf '\n%s\nif [ -r "%s" ]; then\n\t. "%s"\nfi\n%s\n' \
			"$marker_begin" "$theme_path" "$theme_path" "$marker_end" >> "$bashrc"
	fi
}

build_local() {
	make -C "$repo_dir/src/st-0.9" clean install PREFIX="$home_dir/.local"
	make -C "$repo_dir/src/dwm-6.4" clean
	make -C "$repo_dir/src/dwm-6.4"
	install -m 755 "$repo_dir/src/dwm-6.4/dwm" "$home_dir/.local/bin/dwm"
	make -C "$repo_dir/src/lemonbar-xft" clean
	make -C "$repo_dir/src/lemonbar-xft"
	install -m 755 "$repo_dir/src/lemonbar-xft/lemonbar" "$home_dir/.local/bin/lemonbar"
}

deploy_links() {
	link_file "$repo_dir/config/xsession" "$home_dir/.xsession"
	link_file "$repo_dir/config/xsession-bspwm" "$home_dir/.xsession-bspwm"
	link_file "$repo_dir/config/bash/theme.sh" "$home_dir/.config/suckless/bash/theme.sh"
	link_file "$repo_dir/config/dircolors" "$home_dir/.config/suckless/dircolors"
	install_bashrc_hook "$home_dir/.bashrc" "$home_dir/.config/suckless/bash/theme.sh"
	link_file "$repo_dir/config/bspwm" "$home_dir/.config/bspwm"
	link_file "$repo_dir/config/sxhkd" "$home_dir/.config/sxhkd"
	link_file "$repo_dir/config/rofi/config.rasi" "$home_dir/.config/rofi/config.rasi"
	link_file "$repo_dir/config/dunst/dunstrc" "$home_dir/.config/dunst/dunstrc"
	link_file "$repo_dir/config/conky/conky.conf" "$home_dir/.config/conky/conky.conf"
	link_file "$repo_dir/config/nvim" "$home_dir/.config/nvim"
	link_file "$repo_dir/config/tmux/tmux.conf" "$home_dir/.config/tmux/tmux.conf"
	link_file "$repo_dir/config/tmux/tmux.conf" "$home_dir/.tmux.conf"
	link_file "$repo_dir/config/systemd/user/media-watch-log.service" "$home_dir/.config/systemd/user/media-watch-log.service"
	link_file "$repo_dir/config/systemd/user/media-watch-log.timer" "$home_dir/.config/systemd/user/media-watch-log.timer"
	link_file "$repo_dir/config/stalonetray/stalonetrayrc" "$home_dir/.config/stalonetray/stalonetrayrc"
	link_file "$repo_dir/config/xsessions/suckless-bspwm.desktop" "$home_dir/.local/share/xsessions/suckless-bspwm.desktop"
	link_file "$repo_dir/bin/bspwm-autostart" "$home_dir/.local/bin/bspwm-autostart"
	link_file "$repo_dir/bin/bspwm-session" "$home_dir/.local/bin/bspwm-session"
	link_file "$repo_dir/bin/bspwm-status-string" "$home_dir/.local/bin/bspwm-status-string"
	link_file "$repo_dir/bin/bspwm-status" "$home_dir/.local/bin/bspwm-status"
	link_file "$repo_dir/bin/dwm-autostart" "$home_dir/.local/bin/dwm-autostart"
	link_file "$repo_dir/bin/restart-session" "$home_dir/.local/bin/restart-session"
	link_file "$repo_dir/bin/dwm-status-string" "$home_dir/.local/bin/dwm-status-string"
	link_file "$repo_dir/bin/dwm-status" "$home_dir/.local/bin/dwm-status"
	link_file "$repo_dir/bin/rofi-wifi" "$home_dir/.local/bin/rofi-wifi"
	link_file "$repo_dir/bin/rofi-power" "$home_dir/.local/bin/rofi-power"
	link_file "$repo_dir/bin/rofi-tmux-window" "$home_dir/.local/bin/rofi-tmux-window"
	link_file "$repo_dir/bin/media-watch-log" "$home_dir/.local/bin/media-watch-log"
	link_file "$repo_dir/bin/pom" "$home_dir/.local/bin/pom"
	link_file "$repo_dir/bin/random_wavs.sh" "$home_dir/.local/bin/random_wavs.sh"
	link_file "$repo_dir/bin/aseqdump-color" "$home_dir/.local/bin/aseqdump-color"
	link_file "$repo_dir/bin/aseqdump-rofi" "$home_dir/.local/bin/aseqdump-rofi"
	link_file "$repo_dir/bin/dmenu" "$home_dir/.local/bin/dmenu"
	link_file "$repo_dir/bin/dmenu_run" "$home_dir/.local/bin/dmenu_run"
	link_file "$repo_dir/bin/jack_start.sh" "$home_dir/.local/bin/jack_start.sh"
	link_file "$repo_dir/bin/jack_stop.sh" "$home_dir/.local/bin/jack_stop.sh"
	link_file "$repo_dir/bin/jack_restart.sh" "$home_dir/.local/bin/jack_restart.sh"
	link_file "$repo_dir/bin/studio-up.sh" "$home_dir/.local/bin/studio-up.sh"
	link_file "$repo_dir/bin/studio-patch.sh" "$home_dir/.local/bin/studio-patch.sh"
	link_file "$repo_dir/config/wireplumber/wireplumber.conf.d/51-studio-names.conf" "$home_dir/.config/wireplumber/wireplumber.conf.d/51-studio-names.conf"
	chmod +x "$repo_dir/config/bspwm/bspwmrc" "$repo_dir/config/xsession" "$repo_dir/config/xsession-bspwm" "$repo_dir/bin/bspwm-autostart" "$repo_dir/bin/bspwm-session" "$repo_dir/bin/bspwm-status-string" "$repo_dir/bin/bspwm-status" "$repo_dir/bin/dwm-autostart" "$repo_dir/bin/restart-session" "$repo_dir/bin/dwm-status-string" "$repo_dir/bin/dwm-status" "$repo_dir/bin/rofi-wifi" "$repo_dir/bin/rofi-power" "$repo_dir/bin/rofi-tmux-window" "$repo_dir/bin/media-watch-log" "$repo_dir/bin/pom" "$repo_dir/bin/random_wavs.sh" "$repo_dir/bin/aseqdump-color" "$repo_dir/bin/aseqdump-rofi" "$repo_dir/bin/dmenu" "$repo_dir/bin/dmenu_run" "$repo_dir/bin/jack_start.sh" "$repo_dir/bin/jack_stop.sh" "$repo_dir/bin/jack_restart.sh" "$repo_dir/bin/studio-up.sh" "$repo_dir/bin/studio-patch.sh"
}

install_udev_rules() {
	if [ "${1:-}" = "--dry-run" ]; then
		printf 'install: %s -> %s\n' "$repo_dir/config/udev/90-backlight.rules" "/etc/udev/rules.d/90-backlight.rules"
		return 0
	fi

	if command -v install >/dev/null 2>&1; then
		sudo install -m 644 "$repo_dir/config/udev/90-backlight.rules" /etc/udev/rules.d/90-backlight.rules
	else
		printf 'missing command: install\n' >&2
		return 1
	fi
}

install_logind_config() {
	if [ "${1:-}" = "--dry-run" ]; then
		printf 'install: %s -> %s\n' "$repo_dir/config/logind/90-suckless-power-key.conf" "/etc/systemd/logind.conf.d/90-suckless-power-key.conf"
		return 0
	fi

	if command -v install >/dev/null 2>&1; then
		sudo install -d -m 755 /etc/systemd/logind.conf.d
		sudo install -m 644 "$repo_dir/config/logind/90-suckless-power-key.conf" /etc/systemd/logind.conf.d/90-suckless-power-key.conf
		sudo systemctl reload systemd-logind.service || printf 'logind config installed; reboot or reload systemd-logind for it to take effect\n' >&2
	else
		printf 'missing command: install\n' >&2
		return 1
	fi
}

install_xsession_entries() {
	if [ "${1:-}" = "--dry-run" ]; then
		printf 'install: %s -> %s\n' "$repo_dir/config/xsessions/suckless-bspwm.desktop" "/usr/share/xsessions/suckless-bspwm.desktop"
		return 0
	fi

	if command -v install >/dev/null 2>&1; then
		sudo install -d -m 755 /usr/share/xsessions
		sudo install -m 644 "$repo_dir/config/xsessions/suckless-bspwm.desktop" /usr/share/xsessions/suckless-bspwm.desktop
	else
		printf 'missing command: install\n' >&2
		return 1
	fi
}

enable_media_watch_log() {
	deploy_links

	if command -v systemctl >/dev/null 2>&1; then
		systemctl --user daemon-reload
		systemctl --user enable --now media-watch-log.timer
	else
		printf 'missing command: systemctl\n' >&2
		return 1
	fi
}

case "${1:-deploy}" in
	deps)
		install_deps
		;;
	nvim)
		install_neovim_latest
		;;
	build)
		build_local
		;;
	links)
		deploy_links
		;;
	udev)
		install_udev_rules
		;;
	logind)
		install_logind_config
		;;
	xsessions)
		install_xsession_entries
		;;
	media-watch-log)
		enable_media_watch_log
		;;
	deploy)
		install_deps
		install_neovim_latest
		build_local
		deploy_links
		install_udev_rules
		install_logind_config
		install_xsession_entries
		;;
	*)
		printf 'usage: %s [deps|nvim|build|links|udev|logind|xsessions|media-watch-log|deploy]\n' "$0" >&2
		exit 2
		;;
esac
