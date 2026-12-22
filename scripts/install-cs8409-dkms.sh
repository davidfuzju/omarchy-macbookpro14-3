#!/bin/bash
# CS8409 speakers + mic. Mainline quirk table is Dell-only; this DKMS is required.
# Downloads ~150 MB of kernel source. Mic ships muted.
set -euo pipefail
pacman -S --noconfirm --needed base-devel git wget dkms linux-headers
# Explicit: a dependency-only dkms is an orphan, and `omarchy update` removes orphans.
pacman -D --asexplicit dkms
src=/usr/local/src/snd_hda_macbookpro
if [ ! -d "$src/.git" ]; then
  git clone https://github.com/davidjo/snd_hda_macbookpro.git "$src"
fi
# Kernel 7.3 made codec->jacktbl a linked list; upstream has not caught up yet.
if ! grep -q cs8409_for_each_jack "$src/patch_cirrus/cirrus_apple.h"; then
  git -C "$src" apply "$(cd "$(dirname "$0")" && pwd)/cs8409-kernel-7.3.patch"
fi
# davidjo's installer resolves dkms.sh relative to the working directory, so it
# has to run from inside its own tree. Subshell keeps the caller's cwd intact.
( cd "$src" && ./install.cirrus.driver.sh -i )
echo "Reboot, then: sudo ./install.sh pipewire"
echo "Keep ALSA PCM at 100% (0 dB). Volume only via PipeWire/Touch Bar."
echo "Mic is quiet by design (same as macOS); EasyEffects if you need more."
