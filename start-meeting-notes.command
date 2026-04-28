#!/usr/bin/env bash
# Double-click this file to launch the Meeting Notes app on localhost in Chrome.
# Why: browsers block the microphone on file:// URLs. Localhost is the simplest fix.

set -e

# cd into the folder containing this script (handles spaces in path correctly)
cd "$(cd "$(dirname "$0")" && pwd)"

# Pick the first free port from this list
PORTS=(8765 8766 8767 8768 8769 8770 8888)
PORT=""
for p in "${PORTS[@]}"; do
  if ! lsof -iTCP:"$p" -sTCP:LISTEN -t >/dev/null 2>&1; then
    PORT="$p"
    break
  fi
done
if [ -z "$PORT" ]; then
  echo "Couldn't find a free port. Close other servers and try again."
  read -p "Press Enter to exit..."
  exit 1
fi

URL="http://localhost:$PORT/meeting-notes.html"

echo "============================================================"
echo " Meeting Notes — local server"
echo "------------------------------------------------------------"
echo " URL:  $URL"
echo " Stop: close this Terminal window or press Ctrl-C"
echo "============================================================"
echo

# Try to open in Chrome (or Edge). Fall back to default browser.
sleep 1 &
(
  sleep 1
  if open -Ra "Google Chrome" 2>/dev/null; then
    open -a "Google Chrome" "$URL"
  elif open -Ra "Microsoft Edge" 2>/dev/null; then
    open -a "Microsoft Edge" "$URL"
  elif open -Ra "Brave Browser" 2>/dev/null; then
    open -a "Brave Browser" "$URL"
  elif open -Ra "Arc" 2>/dev/null; then
    open -a "Arc" "$URL"
  else
    echo "(No Chrome/Edge/Brave/Arc found — opening default browser. Speech recognition may be limited.)"
    open "$URL"
  fi
) &

# Run the server in foreground so the Terminal stays alive
exec python3 -m http.server "$PORT"
