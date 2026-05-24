#!/bin/sh
set -eu

repo_dir="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
home_dir="${HOME:-/home/tris}"

install_deps() {
	if command -v apt-get >/dev/null 2>&1; then
		sudo apt-get update
		sudo apt-get install -y \
			build-essential \
			pkg-config \
			libx11-dev \
			libxext-dev \
			libxft-dev \
			libfontconfig-dev \
			libfreetype-dev \
			libxrender-dev \
			stterm \
			dwm \
			suckless-tools \
			neovim \
			rofi \
			dunst \
			stalonetray \
			network-manager \
			brightnessctl \
			x11-xserver-utils \
			xdotool
	fi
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

build_local() {
	make -C "$repo_dir/src/st-0.9" clean install PREFIX="$home_dir/.local"
	make -C "$repo_dir/src/dwm-6.4" clean
	make -C "$repo_dir/src/dwm-6.4"
	install -m 755 "$repo_dir/src/dwm-6.4/dwm" "$home_dir/.local/bin/dwm"
}

deploy_links() {
	link_file "$repo_dir/config/xsession" "$home_dir/.xsession"
	link_file "$repo_dir/config/rofi/config.rasi" "$home_dir/.config/rofi/config.rasi"
	link_file "$repo_dir/config/dunst/dunstrc" "$home_dir/.config/dunst/dunstrc"
	link_file "$repo_dir/config/conky/conky.conf" "$home_dir/.config/conky/conky.conf"
	link_file "$repo_dir/config/nvim" "$home_dir/.config/nvim"
	link_file "$repo_dir/config/stalonetray/stalonetrayrc" "$home_dir/.config/stalonetray/stalonetrayrc"
	link_file "$repo_dir/bin/dwm-autostart" "$home_dir/.local/bin/dwm-autostart"
	link_file "$repo_dir/bin/dwm-status" "$home_dir/.local/bin/dwm-status"
	link_file "$repo_dir/bin/rofi-wifi" "$home_dir/.local/bin/rofi-wifi"
	link_file "$repo_dir/bin/dmenu" "$home_dir/.local/bin/dmenu"
	link_file "$repo_dir/bin/dmenu_run" "$home_dir/.local/bin/dmenu_run"
	chmod +x "$repo_dir/bin/dwm-autostart" "$repo_dir/bin/dwm-status" "$repo_dir/bin/rofi-wifi" "$repo_dir/bin/dmenu" "$repo_dir/bin/dmenu_run"
}

case "${1:-deploy}" in
	deps)
		install_deps
		;;
	build)
		build_local
		;;
	links)
		deploy_links
		;;
	deploy)
		install_deps
		build_local
		deploy_links
		;;
	*)
		printf 'usage: %s [deps|build|links|deploy]\n' "$0" >&2
		exit 2
		;;
esac
