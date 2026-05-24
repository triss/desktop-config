#!/bin/sh
set -eu

script_dir="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"

"$script_dir/jack_stop.sh"
"$script_dir/jack_start.sh"
