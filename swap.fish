#!/opt/homebrew/bin/fish

set config "$HOME/.config/ghostty/config"
set state "$HOME/.config/ghostty/swap-state"
set images (ls ~/Pictures/terminal-backgrounds/*.{jpg,JPG,jpeg,JPEG,png,PNG} 2>/dev/null)

set morning   "Ayu Mirage" "Everforest Dark Hard" "Gruvbox Material Dark" "Nord" "Atom One Dark"
set afternoon "Monokai Pro" "Gruvbox Dark Hard" "Catppuccin Frappe" "Kanagawa Wave" "Rose Pine"
set evening   "Catppuccin Macchiato" "Rose Pine Moon" "Kanagawa Dragon" "Dracula+" "TokyoNight Storm"
set night     "TokyoNight Moon" "Catppuccin Mocha" "Dracula" "Kanagawa Dragon" "Rose Pine Moon"

set hour (date +%H | string trim)
if test $hour -ge 6; and test $hour -lt 12
    set pool $morning
else if test $hour -ge 12; and test $hour -lt 18
    set pool $afternoon
else if test $hour -ge 18; and test $hour -lt 22
    set pool $evening
else
    set pool $night
end

# Read or init state
set img_i 1
set theme_i 1
if test -f $state
    set img_i (cat $state | head -1)
    set theme_i (cat $state | tail -1)
end

# What to swap — arg: "theme", "bg", or blank = both
set mode $argv[1]

set img_count (count $images)
set pool_count (count $pool)

if test "$mode" != "theme"
    set img_i (math "($img_i % $img_count) + 1")
    set image $images[$img_i]
    sed -i '' "s|^background-image = .*|background-image = $image|" $config
    echo "Background → $(basename $image)"
end

if test "$mode" != "bg"
    set theme_i (math "($theme_i % $pool_count) + 1")
    set theme $pool[$theme_i]
    sed -i '' "s/^theme = .*/theme = $theme/" $config
    echo "Theme → $theme"
end

# Save state
printf "%s\n%s" $img_i $theme_i > $state

# Reload Ghostty
osascript \
    -e 'tell application "Ghostty" to activate' \
    -e 'tell application "System Events" to keystroke "," using {command down, shift down}' \
    2>/dev/null
