#!/bin/bash

PIDFILE="/tmp/wf-recorder.pid"
TIMEFILE="/tmp/wf-recorder.start"

if [ ! -f "$PIDFILE" ] || ! kill -0 "$(cat "$PIDFILE")" 2>/dev/null; then
    exit 0
fi

start=$(cat "$TIMEFILE")
now=$(date +%s)

elapsed=$((now-start))

printf "🔴 REC %02d:%02d\n" $((elapsed/60)) $((elapsed%60))

