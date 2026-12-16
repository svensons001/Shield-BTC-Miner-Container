#!/bin/bash
set -euo pipefail

python3 - <<'PY'
import json
import os
from pathlib import Path

settings = Path("/var/lib/btcminer-sv2/settings.json")
settings.parent.mkdir(mode=0o750, parents=True, exist_ok=True)
if not settings.exists():
    payload = {
        "endpoint": os.environ.get("BTCMINER_ENDPOINT", ""),
        "worker": os.environ.get("BTCMINER_WORKER", ""),
        "autostart": os.environ.get("BTCMINER_AUTOSTART", "false").lower()
        in {"1", "true", "yes", "on"},
        "dashboard_autostart": False,
    }
    settings.write_text(json.dumps(payload) + "\n", encoding="utf-8")
    settings.chmod(0o600)
PY

/usr/bin/btcminer-sv2-ui &
ui_pid=$!

for _ in $(seq 1 30); do
    if python3 -c 'from urllib.request import urlopen; urlopen("http://127.0.0.1:8765/", timeout=1)' 2>/dev/null; then
        break
    fi
    sleep 1
done

# Reuse the package's guarded autostart handler. It starts mining only when
# the persisted dashboard checkbox is enabled and the endpoint/worker validate.
/usr/lib/btcminer-sv2/btcminer-sv2-autostart || \
    echo "Miner autostart was skipped/failed; dashboard remains available." >&2

/usr/bin/python3 /usr/lib/btcminer-sv2/btcminer-sv2-lan-bridge &
bridge_pid=$!

shutdown() {
    kill "$bridge_pid" "$ui_pid" 2>/dev/null || true
    wait "$bridge_pid" "$ui_pid" 2>/dev/null || true
}
trap shutdown TERM INT

set +e
wait -n "$bridge_pid" "$ui_pid"
status=$?
set -e
shutdown
exit "$status"
