#!/bin/bash
url=http://127.0.0.1:8000
( until curl -s -o /dev/null $url; do sleep 0.5; done
  explorer.exe "$url" 2>/dev/null || xdg-open "$url" ) &
exec uv run "$(dirname "$0")/app.py"