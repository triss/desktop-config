#!/bin/sh
set -eu

# Cadence/JACK DBus settings on this system:
#   driver:   alsa
#   device:   hw:UMC1820,0
#   rate:     48000
#   period:   512
#   periods:  4
jack_control ds alsa
jack_control dps device hw:UMC1820,0
jack_control dps rate 48000
jack_control dps period 512
jack_control dps nperiods 4
jack_control start
