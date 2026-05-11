#!/opt/homebrew/bin/fish

set PID_FILE "$HOME/.config/bbs-watcher/watcher.pid"
set LOG_FILE "$HOME/.config/bbs-watcher/watcher.log"
set SESSION "workspace"
set WATCHER_WINDOW "watcher"

function watcher_pid
    if test -f $PID_FILE
        set pid (string trim (cat $PID_FILE))
        if test -n "$pid"
            kill -0 $pid 2>/dev/null
            if test $status -eq 0
                echo $pid
                return
            end
        end
        rm -f $PID_FILE
    end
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
    set pid (watcher_pid)
    if test -n "$pid"
        echo "Already running."
        return
    end
    nohup fish ~/.config/bbs-watcher/watcher.fish >> $LOG_FILE 2>&1 &
    set new_pid $last_pid
    if test -n "$new_pid"
        echo $new_pid > $PID_FILE
    end
    echo "Started."
end

function stop_cmd
    set pid (watcher_pid)
    if test -z "$pid"
        echo "Not running."
        return
    end
    kill $pid
    rm -f $PID_FILE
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
