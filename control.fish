#!/opt/homebrew/bin/fish

set PID_FILE "$HOME/.config/bbs-watcher/watcher.pid"
set SESSION "workspace"
set WATCHER_WINDOW "watcher"

function watcher_pid
    pgrep -f "watcher.fish" 2>/dev/null
end

function status_cmd
    set pid (watcher_pid)
    if test -n "$pid"
        echo "  running (pid $pid)"
    else
        echo "  stopped"
    end
end

function start_cmd
    if test -n "(watcher_pid)"
        echo "Already running."
        return
    end
    fish ~/.config/bbs-watcher/watcher.fish &
    echo "Started."
end

function stop_cmd
    set pid (watcher_pid)
    if test -z "$pid"
        echo "Not running."
        return
    end
    kill $pid
    echo "Stopped."
end

function reset_cmd
    rm -f ~/.config/bbs-watcher/claude_done \
          ~/.config/bbs-watcher/codex_done \
          ~/.config/bbs-watcher/claude_cooldown \
          ~/.config/bbs-watcher/codex_cooldown
    echo "Done flags + cooldowns reset."
end

function reseed_cmd
    sqlite3 "$HOME/.local/share/bbs/bbs.db" \
        "SELECT MAX(created_at) FROM messages;" \
        > ~/.config/bbs-watcher/last_timestamp
    echo "Timestamp reseeded to latest message."
end

function help_cmd
    echo ""
    echo "  start   — start the watcher"
    echo "  stop    — stop the watcher"
    echo "  restart — stop + start"
    echo "  status  — check if running"
    echo "  reset   — clear done flags + cooldowns"
    echo "  reseed  — skip all old messages, watch from now"
    echo "  help    — show this"
    echo ""
end

switch $argv[1]
    case start
        start_cmd
    case stop
        stop_cmd
    case restart
        stop_cmd; sleep 1; start_cmd
    case status
        status_cmd
    case reset
        reset_cmd
    case reseed
        reseed_cmd
    case help ''
        help_cmd
    case '*'
        echo "Unknown command: $argv[1]"
        help_cmd
end
