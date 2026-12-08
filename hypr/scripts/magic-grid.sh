#!/usr/bin/env bash
# ~/.config/hypr/scripts/magic-grid.sh
#
# Usage:
#   magic-grid.sh            -> arrange every window already in special:magic into a grid
#   magic-grid.sh launch     -> open COUNT terminals in special:magic, then arrange them
#
# Toggle the grid on/off with the normal bind: mainMod + Z

COLS=2          # number of columns
COUNT=10        # windows to launch in "launch" mode
GAP=10          # gap between grid cells (px)
OUTER=20        # margin from screen edge (matches gaps_out)
TERM_CMD="kitty"
WS="special:magic"

# --- launch mode: spawn the windows silently into the special workspace ---
if [ "$1" = "launch" ]; then
    for _ in $(seq "$COUNT"); do
        hyprctl dispatch exec "[workspace $WS silent; float] $TERM_CMD" >/dev/null
        sleep 0.15
    done
    # wait (max ~6s) until all windows have appeared
    for _ in $(seq 30); do
        n=$(hyprctl clients -j | jq "[.[] | select(.workspace.name==\"$WS\")] | length")
        [ "$n" -ge "$COUNT" ] && break
        sleep 0.2
    done
fi

# --- geometry of the focused monitor (logical pixels, minus waybar etc.) ---
read -r MX MY MW MH RL RT RR RB < <(
    hyprctl monitors -j | jq -r '.[] | select(.focused) |
        "\(.x) \(.y) \((.width/.scale)|floor) \((.height/.scale)|floor) \(.reserved[0]) \(.reserved[1]) \(.reserved[2]) \(.reserved[3])"'
)

OX=$((MX + RL + OUTER))
OY=$((MY + RT + OUTER))
AW=$((MW - RL - RR - 2 * OUTER))
AH=$((MH - RT - RB - 2 * OUTER))

mapfile -t ADDRS < <(hyprctl clients -j | jq -r ".[] | select(.workspace.name==\"$WS\") | .address")
N=${#ADDRS[@]}
[ "$N" -eq 0 ] && exit 0

ROWS=$(( (N + COLS - 1) / COLS ))
CW=$(( (AW - (COLS - 1) * GAP) / COLS ))
CH=$(( (AH - (ROWS - 1) * GAP) / ROWS ))

i=0
for addr in "${ADDRS[@]}"; do
    col=$((i % COLS))
    row=$((i / COLS))
    x=$((OX + col * (CW + GAP)))
    y=$((OY + row * (CH + GAP)))
    hyprctl --batch "\
dispatch setfloating address:$addr ; \
dispatch resizewindowpixel exact $CW $CH,address:$addr ; \
dispatch movewindowpixel exact $x $y,address:$addr" >/dev/null
    i=$((i + 1))
done
