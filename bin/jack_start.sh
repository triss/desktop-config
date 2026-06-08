#!/bin/sh
set -eu

# Cadence/JACK DBus settings on this system:
#   driver:   alsa
#   device:   hw:UMC1820,0
#   rate:     48000
#   priority: 80
#   period:   512
#   periods:  2
jack_control eps realtime true
jack_control eps realtime-priority 80
jack_control ds alsa
jack_control dps device hw:UMC1820,0
jack_control dps rate 48000
jack_control dps period 512
jack_control dps nperiods 2
jack_control start
