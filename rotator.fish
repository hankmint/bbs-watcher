#!/opt/homebrew/bin/fish

set config "$HOME/.config/ghostty/config"
set images (ls ~/Pictures/terminal-backgrounds/*.{jpg,JPG,jpeg,JPEG,png,PNG} 2>/dev/null)
set INTERVAL 1800  # rotate every 30 minutes

# ── Time-based theme pools ─────────────────────────────
# Morning  6am–12pm  → warm, fresh
set morning   "Ayu Mirage" "Everforest Dark Hard" "Gruvbox Material Dark" "Nord" "Atom One Dark"
# Afternoon 12pm–6pm → rich, focused
set afternoon "Monokai Pro" "Gruvbox Dark Hard" "Catppuccin Frappe" "Kanagawa Wave" "Rose Pine"
# Evening   6pm–10pm → deep, moody
set evening   "Catppuccin Macchiato" "Rose Pine Moon" "Kanagawa Dragon" "Dracula+" "TokyoNight Storm"
# Night     10pm–6am → darkest
set night     "TokyoNight Moon" "Catppuccin Mocha" "Dracula" "Kanagawa Dragon" "Rose Pine Moon"

set img_count (count $images)
set img_index 1

echo "Rotator started — time-aware themes + all images"
echo "Morning(6-12): warm | Afternoon(12-6): rich | Evening(6-10): moody | Night(10-6): dark"
echo "Images: $img_count | Interval: 30 min"
echo "Ctrl+C to stop"
echo ""

while true
    set hour (date +%H | string trim)

    # Pick theme pool based on hour
    if test $hour -ge 6; and test $hour -lt 12
        set pool $morning
        set period "Morning"
    else if test $hour -ge 12; and test $hour -lt 18
        set pool $afternoon
        set period "Afternoon"
    else if test $hour -ge 18; and test $hour -lt 22
        set pool $evening
        set period "Evening"
    else
        set pool $night
        set period "Night"
    end

    # Pick random theme from pool
    set pool_count (count $pool)
    set rand_index (math "($img_index % $pool_count) + 1")
    set theme $pool[$rand_index]

    # Cycle image
    set image $images[$img_index]

    sed -i '' "s/^theme = .*/theme = $theme/" $config
    sed -i '' "s|^background-image = .*|background-image = $image|" $config

    osascript \
        -e 'tell application "Ghostty" to activate' \
        -e 'tell application "System Events" to keystroke "," using {command down, shift down}' \
        2>/dev/null

    echo "[$(date '+%H:%M')] $period → $theme + $(basename $image)"

    set img_index (math "($img_index % $img_count) + 1")

    sleep $INTERVAL
end
