#!/opt/homebrew/bin/fish

set PROJECTS_DIR "$HOME/Documents/GitHub"

# Build list: existing sessions first, then GitHub projects not already sessions
set existing (tmux list-sessions -F "#S" 2>/dev/null)

set options
for s in $existing
    set options $options "  [active] $s"
end
set options $options "  ────────────────────"
for dir in (ls -d $PROJECTS_DIR/*/ 2>/dev/null)
    set name (basename $dir)
    if not contains -- $name $existing
        set options $options "  $name"
    end
end

set chosen (printf '%s\n' $options | fzf \
    --prompt="  Session: " \
    --height=100% \
    --border=rounded \
    --color="bg:#1a1b26,fg:#a9b1d6,hl:#7aa2f7,prompt:#7aa2f7,pointer:#7aa2f7,info:#565f89" \
    --no-sort)

test -z "$chosen"; and exit 0

# Strip prefix markers
set name (string trim -- $chosen | string replace -r '^\[active\] ' '' | string replace -r '^────.*' '')
set name (string trim -- $name)
test -z "$name"; and exit 0

# If it's an existing session, switch to it
if tmux has-session -t "$name" 2>/dev/null
    tmux switch-client -t "$name"
else
    # Create new session in the project dir if it exists
    set project_path "$PROJECTS_DIR/$name"
    if test -d "$project_path"
        tmux new-session -d -s "$name" -c "$project_path"
    else
        tmux new-session -d -s "$name" -c "~"
    end
    tmux switch-client -t "$name"
end
