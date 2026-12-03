#!/usr/bin/env bash
# One command: clone ARTEX if needed, generate its local secrets, start the
# sandbox runner, and point Kiro at it. The token stays in ARTEX/.env.
set -euo pipefail
root="$(cd "$(dirname "$0")" && pwd)"
dry=0
[ "${1:-}" = "--dry-run" ] && dry=1
repo="${ARTEX_REPO:-https://github.com/BaaRai/ARTEX.git}"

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

if [ "$dry" -eq 1 ]; then
  info "ARTEX checkout: $artex"
  info "ARTEX repo: $repo"
  info "would write Kiro MCP config without a token, then copy the report skill"
  exit 0
fi

command -v git >/dev/null || die "git is required"
command -v node >/dev/null || die "Node.js is required. Install Node 22, then run ./install.sh again"
command -v python3 >/dev/null || die "python3 is required"
command -v docker >/dev/null || die "Docker is required. On macOS install Docker Desktop, then run ./install.sh again"
docker compose version >/dev/null 2>&1 || die "docker compose v2 is required"
if ! docker info >/dev/null 2>&1; then
  die "Docker is installed but not running. On macOS, open Docker Desktop and wait until it says it is running, then run ./install.sh again."
fi

if [ ! -f "$artex/mcp/kiro/server.mjs" ]; then
  info "cloning ARTEX into $artex"
  git clone --depth 1 "$repo" "$artex"
fi
[ -f "$artex/mcp/kiro/server.mjs" ] || die "ARTEX checkout is missing mcp/kiro/server.mjs"

if [ ! -f "$artex/.env" ]; then
  cp "$artex/.env.example" "$artex/.env"
  chmod 600 "$artex/.env"
  ok "created ARTEX .env from the example"
fi
chmod 600 "$artex/.env" 2>/dev/null || true

python3 - "$artex/.env" <<'PY'
import secrets, string, sys
path = sys.argv[1]
alphabet = string.ascii_letters + string.digits
def fresh():
    return "".join(secrets.choice(alphabet) for _ in range(24))
text = open(path, encoding="utf-8").read().replace("\r\n", "\n")
lines = text.split("\n")
def weak(key, value):
    v = value.strip().strip('"').strip("'")
    if key == "POSTGRES_PASSWORD":
        return v in ("", "change-me-please")
    if key == "ARTEX_RUNNER_TOKEN":
        return v == ""
    return False
found = set()
out = []
for line in lines:
    if "=" not in line or line.lstrip().startswith("#"):
        out.append(line)
        continue
    key, value = line.split("=", 1)
    if key in ("POSTGRES_PASSWORD", "ARTEX_RUNNER_TOKEN") and weak(key, value):
        out.append(key + "=" + fresh())
        found.add(key)
    else:
        out.append(line)
        if key in ("POSTGRES_PASSWORD", "ARTEX_RUNNER_TOKEN"):
            found.add(key)
for key in ("POSTGRES_PASSWORD", "ARTEX_RUNNER_TOKEN"):
    if key not in found:
        out.append(key + "=" + fresh())
open(path, "w", encoding="utf-8").write("\n".join(out).rstrip() + "\n")
PY
ok "ARTEX database password and runner token are set in .env (not printed)"

# The desktop overlay is only for the ARTEX web app. This installer does not
# start that app: Kiro is the model, and the app is what would ask for an API key.
files=(-f docker-compose.yml -f docker-compose.mcp.yml)
info "building the sandbox images"
(
  cd "$artex"
  docker compose "${files[@]}" build artex-runner
  docker compose "${files[@]}" --profile build-only build artex-worker artex-egress-proxy
  docker compose "${files[@]}" up -d artex-runner
)

python3 - "$artex/.env" <<'PY'
import sys, time, urllib.request
env = {}
for line in open(sys.argv[1], encoding="utf-8"):
    line = line.strip()
    if not line or line.startswith("#") or "=" not in line:
        continue
    k, v = line.split("=", 1)
    env[k] = v.strip().strip('"').strip("'")
token = env.get("ARTEX_RUNNER_TOKEN", "")
req = urllib.request.Request(
    "http://127.0.0.1:8789/v1/health",
    headers={"Authorization": "Bearer " + token},
)
last = "no response"
for _ in range(30):
    try:
        with urllib.request.urlopen(req, timeout=5) as res:
            if res.status == 200:
                raise SystemExit(0)
            last = "HTTP " + str(res.status)
    except SystemExit:
        raise
    except Exception as exc:
        last = exc.__class__.__name__
    time.sleep(2)
raise SystemExit("runner is not healthy yet: " + last)
PY
ok "runner answers on 127.0.0.1:8789"

node_bin="$(command -v node)"
mcp_dir="${HOME}/.kiro/settings"
mkdir -p "$mcp_dir"
python3 - "$mcp_dir/mcp.json" "$node_bin" "$artex/mcp/kiro/server.mjs" "$artex/.env" <<'PY'
import json, os, sys
path, node, server, envfile = sys.argv[1:]
cfg = {}
if os.path.exists(path):
    with open(path, encoding="utf-8") as f:
        raw = f.read().strip()
    if raw:
        cfg = json.loads(raw)
if not isinstance(cfg, dict):
    cfg = {}
servers = cfg.get("mcpServers")
if not isinstance(servers, dict):
    servers = {}
servers["artex"] = {
    "command": node,
    "args": [server],
    "env": {
        "ARTEX_ENV_FILE": envfile,
        "ARTEX_RUNNER_URL": "http://127.0.0.1:8789",
    },
}
cfg["mcpServers"] = servers
blob = json.dumps(cfg)
if "ARTEX_RUNNER_TOKEN" in blob or "BEGIN PRIVATE" in blob:
    raise SystemExit("refusing to write a token into mcp.json")
tmp = path + ".tmp"
with open(tmp, "w", encoding="utf-8") as f:
    json.dump(cfg, f, indent=2)
    f.write("\n")
os.chmod(tmp, 0o600)
os.replace(tmp, path)
PY
ok "Kiro MCP config points at the local .env and does not contain the token"

rm -rf "${HOME}/.kiro/skills/artex-laporan"
skill_dst="${HOME}/.kiro/skills/artex-report"
rm -rf "$skill_dst"
mkdir -p "${HOME}/.kiro/skills"
cp -R "$root/.kiro/skills/artex-report" "$skill_dst"
printf '%s\n' "$root/install.sh" > "$skill_dst/install-path.txt"
ok "report skill installed for Kiro"

"$root/scripts/check-no-secrets.sh"
ok "open this folder in Kiro and ask for a security assessment report"
