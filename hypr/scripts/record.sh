#!/bin/bash

DIR="$HOME/Videos/Recordings"
PIDFILE="/tmp/wf-recorder.pid"
TIMEFILE="/tmp/wf-recorder.start"

mkdir -p "$DIR"

if [ -f "$PIDFILE" ] && kill -0 "$(cat "$PIDFILE")" 2>/dev/null; then
    kill -INT "$(cat "$PIDFILE")"
    rm -f "$PIDFILE" "$TIMEFILE"
    notify-send "Recording stopped"
else
    FILE="$DIR/$(date +'%Y-%m-%d_%H-%M-%S').mp4"
    date +%s > "$TIMEFILE"

    wf-recorder -f "$FILE" &
    echo $! > "$PIDFILE"

    notify-send "Recording started"
fi

pkill -RTMIN+8 waybar
