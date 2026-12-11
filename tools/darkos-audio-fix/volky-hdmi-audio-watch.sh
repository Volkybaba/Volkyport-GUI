#!/bin/bash
# Volky HDMI ses izleyici
# HDMI takili degilse .asoundrc'yi hoparlore (asoundrcbak) dondurur.
# audio-switch.sh'in yaptigini surekli izleyerek yapar.
LAST=""
while true; do
  STATUS=$(cat /sys/class/drm/card0-HDMI-A-1/status 2>/dev/null)
  if [ "$STATUS" != "$LAST" ]; then
    if [ "$STATUS" = "connected" ]; then
      cp -f /home/ark/.asoundrchdmi /home/ark/.asoundrc
    else
      cp -f /home/ark/.asoundrcbak /home/ark/.asoundrc
      amixer -q sset 'Playback Path' SPK
      amixer -q sset Master 127
    fi
    LAST="$STATUS"
  fi
  sleep 5
done
