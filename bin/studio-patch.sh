#!/bin/sh
# studio-patch.sh — wire the hardware-music rig's PipeWire graph.
#
# Idempotent + re-runnable: every connection goes through link(), which is
# `pw-link ... 2>/dev/null || true`, so running this twice is a no-op and a
# missing endpoint never aborts the run.
#
# Signal flow:
#   SuperCollider  -> ES-3 (CV/gate out, DC-clean)
#   ES-6           -> Renoise (audio return)
#   BeatStep Pro   -> SuperCollider (MIDI)   [stub: not connected yet]
#
# Port-name discovery + the channel map are documented in
#   config/wireplumber/README.md
set -u

# --- UMC1820 node names --------------------------------------------------
# Stable (embed the device serial). Re-discover with:
#   pw-link -o | grep -i UMC   /   pw-link -i | grep -i UMC
ES3_SINK="alsa_output.usb-BEHRINGER_UMC1820_C01F600C-00.multichannel-output"
ES6_SOURCE="alsa_input.usb-BEHRINGER_UMC1820_C01F600C-00.multichannel-input"

# ES-3 = the LAST 8 UMC outputs (ADAT block). Tone-verified: ES-3 ch1 = playback_AUX12.
# ES-6 = the LAST 6 UMC inputs  (ADAT block):              ES-6 ch1 = capture_AUX12.
# Remap the whole patch by changing these two offsets.
ES3_CH1_AUX=12   # playback_AUX12..AUX19 -> ES-3 out 1..8
ES6_CH1_AUX=12   # capture_AUX12..AUX17  -> ES-6 in  1..6

# --- SuperCollider (CV converter + generative engine) --------------------
# scsynth registers JACK ports via pipewire-jack. Confirm the names on first
# run with:  pw-link -o | grep -i SuperCollider
# Boot SC with autoconnect OFF so THIS script owns routing:
#   s.options.numOutputBusChannels = 8;   SC_JACK_DEFAULT_OUTPUTS=""
SC="SuperCollider"

# --- Renoise (timeline / spine) ------------------------------------------
# Confirm Renoise's JACK input port names on first run with:
#   pw-link -i | grep -i renoise
# Renoise must expose >= 6 capture inputs for the ES-6 return.
RENOISE="Renoise"
RENOISE_IN_PREFIX="input_"   # placeholder: set to Renoise's real input port stem

link() {
	# link SRC DST — tolerant + idempotent
	pw-link "$1" "$2" 2>/dev/null || true
}

warn_missing() {
	# warn_missing NODE — notice (don't abort) if no ports match NODE yet
	if ! { pw-link -o 2>/dev/null; pw-link -i 2>/dev/null; } | grep -q "^$1:"; then
		printf 'studio-patch: no ports for "%s" yet — is it running? (see README)\n' "$1" >&2
	fi
}

warn_missing "$ES3_SINK"
warn_missing "$ES6_SOURCE"
warn_missing "$SC"
warn_missing "$RENOISE"

# ---- SC -> ES-3 : CV / gate (DC-clean path, no EQ/limiting/DC-block) -----
# Sane default role map (remap by editing the SC source port on the left):
#   ES-3 ch1 = pitch CV (1V/oct)  <- SC out_1
#   ES-3 ch2 = gate               <- SC out_2
#   ES-3 ch3 = velocity / mod     <- SC out_3
#   ES-3 ch4..8 = spare           <- SC out_4..8  (uncomment as needed)
link "${SC}:out_1" "${ES3_SINK}:playback_AUX$((ES3_CH1_AUX + 0))"   # pitch CV
link "${SC}:out_2" "${ES3_SINK}:playback_AUX$((ES3_CH1_AUX + 1))"   # gate
link "${SC}:out_3" "${ES3_SINK}:playback_AUX$((ES3_CH1_AUX + 2))"   # velocity / mod
# link "${SC}:out_4" "${ES3_SINK}:playback_AUX$((ES3_CH1_AUX + 3))" # spare ES-3 ch4
# link "${SC}:out_5" "${ES3_SINK}:playback_AUX$((ES3_CH1_AUX + 4))" # spare ES-3 ch5
# link "${SC}:out_6" "${ES3_SINK}:playback_AUX$((ES3_CH1_AUX + 5))" # spare ES-3 ch6
# link "${SC}:out_7" "${ES3_SINK}:playback_AUX$((ES3_CH1_AUX + 6))" # spare ES-3 ch7
# link "${SC}:out_8" "${ES3_SINK}:playback_AUX$((ES3_CH1_AUX + 7))" # spare ES-3 ch8

# ---- ES-6 -> Renoise : audio return -------------------------------------
# capture_AUX12..AUX17 -> Renoise inputs 1..6
i=0
while [ "$i" -lt 6 ]; do
	link "${ES6_SOURCE}:capture_AUX$((ES6_CH1_AUX + i))" "${RENOISE}:${RENOISE_IN_PREFIX}$((i + 1))"
	i=$((i + 1))
done

# ---- BeatStep Pro -> SC : MIDI clock / notes ----------------------------
# STUB: the BeatStep Pro was not connected when this was written (only an AKAI
# MIDI Mix + the UMC1820's own DIN MIDI were present). When it's plugged in,
# find its node:
#   pw-link -o | grep -iE 'beatstep|arturia'    # PipeWire MIDI bridge port
#   aconnect -l | grep -iE 'beatstep|arturia'   # ALSA-seq (SC's native MIDI path)
# then enable ONE of these:
# link "Midi-Bridge:Arturia BeatStep Pro MIDI 1 (capture)" "${SC}:midi_in_1"
#   ...or, if SC takes MIDI via ALSA-seq (default MIDIClient, not JACK MIDI):
# aconnect 'Arturia BeatStep Pro' 'SuperCollider'
#
# Tempo sync to Renoise is via Ableton Link (LinkClock) in SC, NOT MIDI clock.
