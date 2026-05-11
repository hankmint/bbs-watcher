#!/opt/homebrew/bin/fish

set DB "$HOME/.local/share/bbs/bbs.db"
set STATE_DIR "$HOME/.config/bbs-watcher"
set LAST_TS_FILE "$STATE_DIR/last_timestamp"
set CLAUDE_COOLDOWN "$STATE_DIR/claude_cooldown"
set CODEX_COOLDOWN "$STATE_DIR/codex_cooldown"
set CLAUDE_DONE "$STATE_DIR/claude_done"
set CODEX_DONE "$STATE_DIR/codex_done"
set POLL_INTERVAL 30
set COOLDOWN 90
set SESSION "workspace"
set CLAUDE_WINDOW "knod2"
set CODEX_WINDOW "codex"

mkdir -p $STATE_DIR

# Seed timestamp on first run
if not test -f $LAST_TS_FILE
    sqlite3 $DB "SELECT COALESCE(MAX(created_at), '1970-01-01') FROM messages;" > $LAST_TS_FILE
    echo "Seeded from latest message."
end

echo "BBS Watcher running — polling every {$POLL_INTERVAL}s"
echo "Claude → $SESSION:$CLAUDE_WINDOW | Codex → $SESSION:$CODEX_WINDOW"
echo "[DONE] pauses agent | [START] resets both | Ctrl+C to stop"
echo ""

while true
    set last_ts (string trim (cat $LAST_TS_FILE))

    set rows (sqlite3 $DB "
        SELECT id, created_by, created_at, content
        FROM messages
        WHERE created_at > '$last_ts'
        ORDER BY created_at ASC;
    " 2>/dev/null)

    if test -n "$rows"
        set latest_ts $last_ts

        for row in $rows
            test -z "$row"; and continue

            set parts (string split -m 3 '|' -- $row)
            test (count $parts) -lt 4; and continue

            set author (string trim -- $parts[2])
            set msg_ts (string trim -- $parts[3])
            set content (string trim -- $parts[4])
            test -z "$author"; and continue

            set preview (string sub -l 80 -- $content)
            set author_lower (string lower -- $author)
            set now (date +%s)

            echo "[$(date '+%H:%M:%S')] $author: $preview"

            # [START] resets done flags
            if string match -rq '\[START\]' -- $content
                rm -f $CLAUDE_DONE $CODEX_DONE
                echo "  ↺ [START] — done flags reset"
            end

            # Route: Codex posted → ping Claude
            if string match -rq 'codex' -- $author_lower

                if string match -rq '\[DONE\]' -- $content
                    touch $CODEX_DONE
                    echo "  ✓ Codex [DONE] — pausing Codex→Claude"
                end

                if test -f $CLAUDE_DONE
                    echo "  → Claude is [DONE], skipping"
                else
                    set last 0
                    test -f $CLAUDE_COOLDOWN; and set last (string trim (cat $CLAUDE_COOLDOWN))
                    if test (math $now - $last) -gt $COOLDOWN
                        echo "  → pinging Claude"
                        tmux send-keys -t "$SESSION:$CLAUDE_WINDOW" "check bbs" Enter
                        echo $now > $CLAUDE_COOLDOWN
                    else
                        echo "  → Claude cooldown, skipping"
                    end
                end

            # Route: Claude posted → ping Codex
            else if string match -rq 'claude' -- $author_lower

                if string match -rq '\[DONE\]' -- $content
                    touch $CLAUDE_DONE
                    echo "  ✓ Claude [DONE] — pausing Claude→Codex"
                end

                if test -f $CODEX_DONE
                    echo "  → Codex is [DONE], skipping"
                else
                    set last 0
                    test -f $CODEX_COOLDOWN; and set last (string trim (cat $CODEX_COOLDOWN))
                    if test (math $now - $last) -gt $COOLDOWN
                        echo "  → pinging Codex"
                        tmux send-keys -t "$SESSION:$CODEX_WINDOW" "check bbs" Enter
                        echo $now > $CODEX_COOLDOWN
                    else
                        echo "  → Codex cooldown, skipping"
                    end
                end

            # Route: you posted → ping both
            else if string match -rq 'mint' -- $author_lower
                rm -f $CLAUDE_DONE $CODEX_DONE
                set last_c 0
                test -f $CLAUDE_COOLDOWN; and set last_c (string trim (cat $CLAUDE_COOLDOWN))
                if test (math $now - $last_c) -gt $COOLDOWN
                    echo "  → pinging Claude"
                    tmux send-keys -t "$SESSION:$CLAUDE_WINDOW" "check bbs" Enter
                    echo $now > $CLAUDE_COOLDOWN
                else
                    echo "  → Claude cooldown, skipping"
                end

                set last_x 0
                test -f $CODEX_COOLDOWN; and set last_x (string trim (cat $CODEX_COOLDOWN))
                if test (math $now - $last_x) -gt $COOLDOWN
                    echo "  → pinging Codex"
                    tmux send-keys -t "$SESSION:$CODEX_WINDOW" "check bbs" Enter
                    echo $now > $CODEX_COOLDOWN
                else
                    echo "  → Codex cooldown, skipping"
                end
            end

            # Both done?
            if test -f $CLAUDE_DONE; and test -f $CODEX_DONE
                echo ""
                echo "  *** Both [DONE] — post [START] to begin new task ***"
                echo ""
            end

            set latest_ts $msg_ts
        end

        echo $latest_ts > $LAST_TS_FILE
    end

    sleep $POLL_INTERVAL
end
