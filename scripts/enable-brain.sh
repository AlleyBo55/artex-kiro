#!/usr/bin/env bash
# Optional "brain" mode: start the ARTEX web app with a local planner model
# (Ollama, abliterated by default). No API key and no Kiro credits; the model
# runs on this machine. The Kiro MCP keeps working unchanged either way.
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"

info(){ printf '[*] %s\n' "$*"; }
ok(){ printf '[+] %s\n' "$*"; }
die(){ printf '[x] %s\n' "$*" >&2; exit 1; }

if [ -n "${ARTEX_DIR:-}" ]; then
  artex="$ARTEX_DIR"
elif [ -f "$root/../ARTEX/mcp/kiro/server.mjs" ]; then
  artex="$(cd "$root/../ARTEX" && pwd)"
else
  artex="$root/.artex"
fi
[ -f "$artex/mcp/kiro/server.mjs" ] || die "no ARTEX checkout at $artex. Run ./install.sh first."
[ -f "$artex/.env" ] || die "$artex/.env is missing. Run ./install.sh first."
command -v docker >/dev/null || die "Docker is required"
docker info >/dev/null 2>&1 || die "Docker is not running. On macOS open Docker Desktop first."

model="${ARTEX_BRAIN_MODEL:-huihui_ai/dolphin3-abliterated:8b-llama3.1-q4_K_M}"

# The desktop overlay is required here: unlike the sandbox runner, the ARTEX
# app container crash-loops on Docker Desktop without it.
files=(-f docker-compose.yml)
case "$(uname -s)" in
  Darwin|MINGW*|MSYS*|CYGWIN*) files+=(-f docker-compose.desktop.yml) ;;
esac
files+=(-f docker-compose.mcp.yml -f "$root/compose.brain.yml")

info "pointing ARTEX at the local model $model"
python3 - "$artex/.env" "$model" <<'PY'
import sys
path, model = sys.argv[1], sys.argv[2]
want = {
    "ARTEX_LLM_PROVIDER": "ollama",
    "ARTEX_LLM_MODEL": model,
    "ARTEX_LLM_BASE_URL": "http://ollama:11434",
    "ARTEX_LLM_PRIVATE_ENDPOINTS": "ollama:11434",
}
text = open(path, encoding="utf-8").read().replace("\r\n", "\n")
out, seen = [], set()
for line in text.split("\n"):
    if "=" in line and not line.lstrip().startswith("#"):
        key = line.split("=", 1)[0]
        if key in want:
            out.append(key + "=" + want[key])
            seen.add(key)
            continue
    out.append(line)
for key, value in want.items():
    if key not in seen:
        out.append(key + "=" + value)
open(path, "w", encoding="utf-8").write("\n".join(out).rstrip() + "\n")
PY

info "building the ARTEX app image"
( cd "$artex" && docker compose "${files[@]}" build artex )
info "starting postgres, the ARTEX app, the runner, and ollama"
( cd "$artex" && docker compose "${files[@]}" up -d )

info "pulling $model into ollama (about 5 GB the first time)"
pulled=0
for _ in $(seq 1 30); do
  if ( cd "$artex" && docker compose "${files[@]}" exec -T ollama ollama pull "$model" ); then
    pulled=1
    break
  fi
  sleep 2
done
[ "$pulled" -eq 1 ] || die "ollama did not come up. Check: (cd $artex && docker compose ${files[*]} ps)"

python3 - <<'PY'
import time, urllib.request, urllib.error
last = "no response"
for _ in range(30):
    try:
        with urllib.request.urlopen("http://127.0.0.1:8787/api/health", timeout=5):
            raise SystemExit(0)
    except urllib.error.HTTPError:
        raise SystemExit(0)  # any HTTP answer means the app is up
    except SystemExit:
        raise
    except Exception as exc:
        last = exc.__class__.__name__
    time.sleep(2)
raise SystemExit("ARTEX app is not answering yet: " + last)
PY

ok "ARTEX app on http://127.0.0.1:8787 with local planner $model"
info "first login needs the one-time setup token:"
info "  (cd $artex && docker compose ${files[*]} logs artex | grep 'Setup token')"
info "the Kiro MCP tools are unchanged and keep working"
