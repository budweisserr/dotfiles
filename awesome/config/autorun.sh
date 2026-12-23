#!/usr/bin/env bash

function run {
  if ! pgrep -f "$1" >/dev/null ;
  then
    shift
    "$@" &
  fi
}

run picom picom -b
run nm-applet nm-applet
run pipewire pipewire
run pipewire-pulse pipewire-pulse
run wireplumber wireplumber
run Telegram Telegram

# Keep the panel from blanking/flickering after idle.
xset s off
xset s noblank
xset -dpms
