#!/bin/sh
# studio-up.sh — bring the whole rig up, wired + labelled, with one command.
#
#   1. restart WirePlumber so 51-studio-names.conf is (re)applied (es3/es6 nicks)
#   2. boot SuperCollider (the CV engine), if not already up
#   3. wait for PipeWire / JACK port registration
#   4. run studio-patch.sh to wire the graph (idempotent)
#
# See config/wireplumber/README.md for the full bring-up notes.
set -eu

script_dir="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"

# 1. Restart WirePlumber so the studio naming drop-in takes effect.
systemctl --user restart wireplumber

# 2. Boot SuperCollider if it isn't already exposing ports.
#    Point STUDIO_SC_CMD at however you boot your CV engine: a stored .scd that
#    builds the persistent per-channel CV synths (held with .set, NOT respawned
#    per note; 1V/oct via a calibration constant on output amplitude) and the
#    LinkClock for Ableton Link tempo sync to Renoise. It must NOT auto-connect
#    its outputs, so studio-patch.sh owns the routing.
#      e.g. STUDIO_SC_CMD='sclang ~/studio/cv-engine.scd'
SC_BOOT="${STUDIO_SC_CMD:-}"
if ! pw-link -o 2>/dev/null | grep -q '^SuperCollider:'; then
	if [ -n "$SC_BOOT" ]; then
		sh -c "$SC_BOOT" &
	else
		printf 'studio-up: SuperCollider not running and STUDIO_SC_CMD unset.\n' >&2
		printf 'studio-up: start your CV engine now; patching continues after the wait.\n' >&2
	fi
fi

# 3. Give WirePlumber + SC time to register their ports before patching.
sleep "${STUDIO_SETTLE:-5}"

# 4. Wire the graph. Idempotent, so safe to re-run by hand afterwards.
"$script_dir/studio-patch.sh"
