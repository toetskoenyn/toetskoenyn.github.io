#!/bin/sh
# run.sh: headless entry point for the pipeline. Runs /process-inbox in a
# non-interactive Claude Code session, logs it, and posts a macOS
# notification with the outcome. The launchd agent in
# com.toetskoenyn.tufte-inbox.plist calls this when _inbox/ changes.
#
#   _pipeline/run.sh            process every _inbox/*.md
#   _pipeline/run.sh <file>     process one file in _inbox/
#
# Permissions come from .claude/settings.json; anything not allowed there is
# refused rather than asked about.
set -u
cd "$(dirname "$0")/.." || exit 1
PATH=/opt/homebrew/bin:/opt/homebrew/sbin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin
export PATH

notify() {
  osascript -e "display notification \"$1\" with title \"Handout pipeline\"" >/dev/null 2>&1 || true
}

# Nothing to do: don't start a session. (Moving files into _inbox/.processed
# also wakes the watcher, so this check runs often.)
if [ $# -eq 0 ] && ! ls _inbox/*.md >/dev/null 2>&1; then
  exit 0
fi

# One run at a time. mkdir is atomic; a lock older than 3 hours is stale.
lock=_pipeline/.lock
if ! mkdir "$lock" 2>/dev/null; then
  if [ -n "$(find "$lock" -maxdepth 0 -mmin +180 2>/dev/null)" ]; then
    rm -rf "$lock" && mkdir "$lock" || exit 1
  else
    echo "Another run is in progress ($lock)." >&2
    exit 0
  fi
fi
trap 'rm -rf "$lock"' EXIT INT TERM

# Give a file just dropped in a moment to finish copying.
sleep 5

mkdir -p _pipeline/logs
log=_pipeline/logs/$(date +%Y%m%d-%H%M%S).log
echo "Log: $log"

claude -p "/process-inbox ${1:-}" --permission-mode acceptEdits >"$log" 2>&1
status=$?

if [ $status -eq 0 ]; then
  if grep -qi 'published' "$log"; then
    notify "Published. See $log"
  else
    notify "Drafts ready for review. See $log"
  fi
else
  notify "Run failed (exit $status). See $log"
fi
tail -n 40 "$log"
exit $status
