#!/bin/bash
# Keep the DSP sink at full scale. Omarchy volume keys resolve through it to
# analog-surround-40 (see omarchy-audio-output-sink). Locking that physical
# node (or ALSA PCM) freezes the Touch Bar fader.
set -euo pipefail
DSP=cs8409_speakers

lock() {
	pactl set-sink-volume "$DSP" 100% >/dev/null 2>&1 || true
}

current() {
	pactl get-sink-volume "$DSP" 2>/dev/null | grep -o '[0-9]*%' | head -1
}

# Every pactl call is a client connect/disconnect that subscribe reports, so
# reacting to all events re-triggers forever. Only sink changes matter, and
# setting a volume the sink already has emits none.
lock
pactl subscribe 2>/dev/null | grep --line-buffered "Event 'change' on sink" | while read -r _; do
	[ "$(current)" = 100% ] || lock
done
