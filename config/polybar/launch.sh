#!/bin/bash
killall -q polybar
pkill -f polybar/workspaces.sh
while pgrep -u $UID -x polybar >/dev/null; do sleep 0.2; done
polybar main &
