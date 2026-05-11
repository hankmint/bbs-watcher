#!/opt/homebrew/bin/fish

set PROJECTS_DIR "$HOME/Documents/GitHub"

# Pick a project with fzf
set chosen (ls -d $PROJECTS_DIR/*/ 2>/dev/null | while read d
    basename $d
end | fzf --prompt="  Project: " \
          --height=100% \
          --border=rounded \
          --color="bg:#1a1b26,fg:#a9b1d6,hl:#7aa2f7,prompt:#7aa2f7,pointer:#7aa2f7" \
          --preview="ls $PROJECTS_DIR/{} 2>/dev/null | head -20" \
          --preview-window=right:40%)

test -z "$chosen"; and exit 0

set project_path "$PROJECTS_DIR/$chosen"

# If a window with this name already exists, switch to it
set existing (tmux list-windows -F "#W" | grep -x "$chosen")
if test -n "$existing"
    tmux select-window -t "$chosen"
else
    tmux new-window -n "$chosen" -c "$project_path"
end
