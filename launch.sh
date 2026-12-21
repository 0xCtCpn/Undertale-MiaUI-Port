#!/bin/sh
# MiaUI pak launcher - install to /userdata/Ports/Undertale.pak/launch.sh
# Runs the system GameMaker runner, /usr/bin/butterscotch (Butterscotch, AGPLv3; source in
# Butterscotch-RG35XX), on the GPU. Nothing of the runner is bundled in the pak: no binary, no libs.
progdir=$(cd "$(dirname "$0")" && pwd)
# No log files: the output goes to stdout/stderr, which MinUI keeps in RAM and shows when the exit code isn't 0.
cd "$progdir" || exit 1
HOME=$progdir
export HOME
# The game sees a 640x480 window, its own size. The pad is a GameMaker gamepad; MENU quits.
export RG35XX_FULL_RES=1
# GPU renderer: 1.2 GHz (CPU_SPEED_GAME) is plenty (game logic takes about 1 ms a frame), and the 1.488 GHz
# the old software renderer needed has hard-locked this SoC under load. overclock.elf only raises the
# ceiling; pin all cores there with the performance governor, back to the menu clock on exit.
overclock.elf ${CPU_SPEED_GAME:-1296000} 2>/dev/null
for i in 0 1 2 3; do
  echo performance > /sys/devices/system/cpu/cpu$i/cpufreq/scaling_governor 2>/dev/null
done
restore_cpu() {
  for i in 0 1 2 3; do
    echo userspace > /sys/devices/system/cpu/cpu$i/cpufreq/scaling_governor 2>/dev/null
    echo 504000 > /sys/devices/system/cpu/cpu$i/cpufreq/scaling_setspeed 2>/dev/null
  done
}
trap restore_cpu EXIT

if [ ! -s "./data.win" ]; then
  echo "missing data.win - copy Undertale 1.08 (Windows) files here" >&2
  sleep 3
  exit 1
fi
cd "$progdir" || exit 1
# Lazy loads + a memory-mapped data.win (pages the kernel can drop): the device has 256 MB of RAM.
/usr/bin/butterscotch --renderer modern-gl \
  --lazy-rooms --lazy-textures --lazy-audio --load-type map-file \
  --disable-log-colours ./data.win
RET=$?
exit $RET
