# Studio bring-up (PipeWire / WirePlumber)

Studio-as-codebase: three versioned plain-text files bring the hardware music
rig up — wired and labelled — with one command.

| File | Runtime location (via `deploy.sh links`) | Purpose |
|------|------------------------------------------|---------|
| `config/wireplumber/wireplumber.conf.d/51-studio-names.conf` | `~/.config/wireplumber/wireplumber.conf.d/51-studio-names.conf` | Persistent `node.nick`/`node.description` for the UMC1820 (`es3`, `es6`) |
| `bin/studio-patch.sh` | `~/.local/bin/studio-patch.sh` | Idempotent `pw-link` wiring of the graph |
| `bin/studio-up.sh` | `~/.local/bin/studio-up.sh` | Restart WirePlumber, boot SC, settle, run the patch |

Deploy them: `scripts/deploy.sh links`.

## The rig

```
SuperCollider ──CV/gate──▶ UMC1820 ADAT out ──▶ ES-3 ──▶ modular (CV/gate)
   (CV engine)                                            │
Renoise ◀──audio──── UMC1820 ADAT in ◀── ES-6 ◀───────────┘ (audio back in)
BeatStep Pro ──MIDI──▶ SuperCollider                 (clock/MIDI distribution)
```

- **Interface:** Behringer UMC1820 (USB), 8 ADAT-capable outs → ES-3 (CV/gate),
  ES-6 → audio in. Runs in Multichannel Duplex mode (20 out / 18 in).
- **Renoise** is the timeline/spine. **SuperCollider** is the CV converter +
  generative engine. **BeatStep Pro** does clock/MIDI distribution.

### Invariants (don't break these)

- **ES-3 path is DC-clean** — no EQ, limiting, or DC-blocking on those outputs.
  The CV *is* the signal.
- **SC holds CV per channel** with a persistent synth and `.set` — do **not**
  spawn a synth per note. 1V/oct comes from a calibration constant on the output
  amplitude.
- **Tempo sync is Ableton Link** (`LinkClock` in SC), **not** MIDI clock.
- WirePlumber names **nodes**, not individual ports — expected. Per-port cosmetic
  labels would be qpwgraph's job, out of scope here.

## Port-name discovery (do this first, and after any hardware change)

The UMC1820 enumerates differently depending on USB mode (class-compliant vs.
multichannel) and ADAT sample rate, and the kernel can renumber the ALSA card.
So the real strings must come from the machine — never guess them.

```sh
# Is the interface even present?
lsusb | grep -i behringer            # expect: 1397:0503 ... UMC1820
aplay -l | grep -i UMC               # ALSA card number
wpctl status                         # find the UMC1820 sink + source ids

# Read the stable node.name off each id:
wpctl inspect <sink-id>              # -> alsa_output.usb-BEHRINGER_UMC1820_..._multichannel-output
wpctl inspect <source-id>            # -> alsa_input.usb-BEHRINGER_UMC1820_..._multichannel-input

# Enumerate ports:
pw-link -o | grep -i UMC             # outputs: playback_AUX0..AUX19
pw-link -i | grep -i UMC             # inputs:  capture_AUX0..AUX17
```

The node names embed the device serial (`C01F600C`), so they're stable across
replug/reboot. If they change after a firmware/mode/rate change, update the
`matches` in `51-studio-names.conf` and the `*_SINK`/`*_SOURCE` vars in
`studio-patch.sh`.

### The channel map (and why it needs the machine)

ACP exposes every port as a generic `AUXn` with **no** ADAT/analog/S/PDIF label,
so which `AUX` index is ADAT-1 cannot be read from software. The counts match
the documented UMC1820 layout — outputs `analog(10) + S/PDIF(2) + ADAT(8)`,
inputs `analog(8) + S/PDIF(2) + ADAT(8)` — i.e. **the ADAT block is last**.

| Block | Ports | Channels |
|-------|-------|----------|
| **ES-3** (CV/gate out) | `playback_AUX12 … playback_AUX19` | ES-3 ch 1–8 |
| **ES-6** (audio in)    | `capture_AUX12 … capture_AUX17`   | ES-6 ch 1–6 |

Both blocks start at offset **12** (20−8 and 18−6). The ES-3 offset was
**confirmed by tone test**; the ES-6 offset follows from the same "ADAT is the
last block" rule and should be confirmed once on the return path (below).

#### Re-verify the ADAT offset (tone test)

Play a low tone into one candidate output channel and watch which ES-3 output
moves. ES-3 outputs CV, so a ~3 Hz sine shows as a slow few-volt wobble:

```sh
SINK="alsa_output.usb-BEHRINGER_UMC1820_C01F600C-00.multichannel-output"
sox -n -r 48000 -c 1 -b 16 /tmp/tone.wav synth 45 sine 3 vol 0.3
pw-cat -p --target "$SINK" --channels 1 --channel-map AUX12 /tmp/tone.wav
# -> ES-3 channel 1 should wobble. Try AUX13, AUX14, ... to walk the block.
```

For the **ES-6 return**, inject a signal into ES-6 input 1 (e.g. patch an LFO or
audio) and watch which capture port lights up:

```sh
pw-link -mo   # monitor; signal should appear on capture_AUX12 for ES-6 in 1
```

## SuperCollider and Renoise port names

SC and Renoise weren't running when these files were written, so their JACK
(pipewire-jack) port names are **placeholders** in `studio-patch.sh`. Confirm on
first real run and update the `SC` / `RENOISE` / `RENOISE_IN_PREFIX` vars:

```sh
pw-link -o | grep -i supercollider   # SC outputs, e.g. SuperCollider:out_1..8
pw-link -i | grep -i renoise         # Renoise inputs (set RENOISE_IN_PREFIX)
```

Boot SC with autoconnect off (`s.options.numOutputBusChannels = 8`,
`SC_JACK_DEFAULT_OUTPUTS=""`) so `studio-patch.sh` owns the routing. Point
`STUDIO_SC_CMD` at your CV-engine `.scd` so `studio-up.sh` boots it for you.

## Default ES-3 role map

`studio-patch.sh` ships a sane, easy-to-remap default (edit the SC source port
on the left of each `link`):

| ES-3 ch | Role | SC source |
|---------|------|-----------|
| 1 | pitch CV (1V/oct) | `SuperCollider:out_1` |
| 2 | gate | `SuperCollider:out_2` |
| 3 | velocity / mod | `SuperCollider:out_3` |
| 4–8 | spare (commented) | `SuperCollider:out_4..8` |

## Day-to-day

```sh
studio-up.sh        # restart WirePlumber, boot SC, settle, wire everything
studio-patch.sh     # just (re)wire — idempotent, safe to run any time
```

> **Note on JACK:** `bin/jack_start.sh` (jackdbus on `hw:UMC1820,0`) is a
> separate, alternative path. These studio scripts assume **PipeWire** owns the
> UMC1820 (the default state). Don't run a standalone jackd at the same time —
> it will fight PipeWire for the device.
