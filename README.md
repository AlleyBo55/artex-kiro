<div align="center">

# 🛡️ Kiro ARTEX

### AI Penetration Testing, driven from the [Kiro IDE](https://kiro.dev) — with no API key

**Kiro is the brain. [ARTEX](https://github.com/BaaRai/ARTEX) is the sandboxed hands.**
A local MCP server lets Kiro plan and run an authorized penetration test inside an isolated, scope-locked Docker sandbox, then write a consultant-grade report — spending only Kiro credits, never an LLM API key.

<img src="assets/hero.png" alt="Kiro ARTEX — AI penetration testing MCP server for the Kiro IDE: authorized pentest commands executed in a scope-gated ARTEX Docker sandbox, no API key required" width="860">

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![MCP](https://img.shields.io/badge/MCP-Model%20Context%20Protocol-green.svg)](https://modelcontextprotocol.io)
[![ARTEX](https://img.shields.io/badge/powered%20by-ARTEX%20(AGPL--3.0)-orange.svg)](https://github.com/BaaRai/ARTEX)
[![Platform](https://img.shields.io/badge/platform-macOS%20%7C%20Linux%20%7C%20Windows-lightgrey.svg)](#-requirements)
[![No API key](https://img.shields.io/badge/API%20key-not%20required-success.svg)](#-cost-kiro-credits-vs-your-own-api-key)
[![Sandboxed](https://img.shields.io/badge/execution-scope--gated%20sandbox-critical.svg)](#-security-model)

</div>

> For AI-assisted penetration testing, vulnerability assessment, red-team recon, bug-bounty reconnaissance, and security report generation — **only against systems you are explicitly authorized to test.**

---

## 📑 Contents

| | | |
|---|---|---|
| [⭐ Why Kiro ARTEX](#-why-kiro-artex) | [🧰 Capabilities](#-capabilities) | [💸 Cost comparison](#-cost-kiro-credits-vs-your-own-api-key) |
| [🤔 Why this MCP](#-why-you-need-this-mcp) | [🧠 Why run it with Kiro](#-why-its-better-with-kiro) | [⚙️ How it works](#️-how-it-works) |
| [🚀 Complete setup guide](#-complete-setup-guide) | [🔌 MCP tools](#-mcp-tools) | [📄 The report skill](#-the-report-skill) |
| [🦙 Offline local brain](#-optional-uncensored-local-ai-brain-ollama-no-api-key) | [🔐 Security model](#-security-model) | [🛟 Troubleshooting & FAQ](#-troubleshooting) |

---

## ⭐ Why Kiro ARTEX

<table>
<tr>
<td width="33%" valign="top">

### 🔑 No API key, ever
Kiro is the model. The MCP server **never calls an LLM**, so an assessment costs Kiro credits and nothing else. No Anthropic key, no OpenAI key, no key of any kind.

</td>
<td width="33%" valign="top">

### 📦 Sandboxed by design
Every command runs in a locked-down ARTEX worker: **no direct internet, read-only rootfs, all capabilities dropped.** Outbound traffic is denied unless the target is in the scope you declared. An empty scope is refused.

</td>
<td width="33%" valign="top">

### 📊 Evidence-backed reports
A built-in Kiro skill produces a **consultant-grade HTML report** — cover, executive summary, findings with evidence, remediation plan — and prints it to PDF. No overclaiming.

</td>
</tr>
<tr>
<td valign="top">

### ⚡ One-command install
`./install.sh` clones ARTEX, generates local secrets, builds the sandbox, wires `mcp.json`, and installs the report skill.

</td>
<td valign="top">

### 🦙 Optional offline brain
One script swaps in ARTEX's own autonomous planner on a **decensored local LLM** via Ollama — fully offline, still no API key, still no Kiro credits.

</td>
<td valign="top">

### 🧩 Standard MCP
Speaks Model Context Protocol over stdio. Works with **any MCP client**, with the full one-command experience tuned for Kiro.

</td>
</tr>
</table>

---

## 🧰 Capabilities

```mermaid
flowchart LR
    R["🔍 Recon<br/>DNS lookups"] --> S["📡 Scan<br/>nmap -sT -Pn"]
    S --> P["🧪 Probe services<br/>curl · nc · python3"]
    P --> V["✔️ Verify findings<br/>reproduce the evidence"]
    V --> Rep["📄 Report<br/>HTML + PDF"]
    classDef s fill:#F3EDFF,stroke:#8E48FF,color:#19161D;
    class R,S,P,V,Rep s;
```

| Capability | What Kiro ARTEX does |
| --- | --- |
| 🔍 **Reconnaissance** | DNS enumeration (`dig`, `nslookup`, `host`) across the in-scope names. |
| 📡 **Port & service scanning** | TCP connect scans (`nmap -sT -Pn`) — the worker drops capabilities, so no raw-socket SYN scans. |
| 🧪 **Service probing** | HTTP and app-layer checks with `curl`, `nc`, and `python3` (standard library). |
| ✔️ **Verification** | Findings are reproduced in-engagement before they are written as "verified." |
| 📄 **Reporting** | Severity-rated findings, attack scenarios, architecture diagram, three-stage remediation plan, limitations. |
| 🔒 **Scope enforcement** | Per-call allow-list of domains/CIDRs; everything else is denied by the egress proxy. |
| 🧰 **Toolbelt** | `bash`, `curl`, `python3`, `nmap`, `dig`, `nslookup`, `host`, `jq`, `git`, `nc`, `ping`, `ssh`, `perl`, `ps`. |

> **Honest about limits:** no nuclei, httpx, sqlmap, headless browser, or Ghidra in the worker. HTTP testing is done with `curl` and `python3`. A test from staff Wi-Fi is reported as an internal Wi-Fi segment — never as "the LAN."

---

## 💸 Cost: Kiro credits vs. your own API key

A real pentest is **agentic**: the model plans, reads tool output, re-plans, and repeats — often dozens of loops per host. That loop is exactly where API tokens (and dollars) disappear. The same loop, run by Kiro, draws on the plan you already pay for.

| | 🟣 **Kiro ARTEX** *(this repo)* | 🔵 **API-key autonomous pentest** | 🟢 **Local brain (Ollama)** |
| --- | --- | --- | --- |
| Who is the model | **Kiro** | Anthropic / OpenAI via API | Local abliterated LLM |
| Extra key to buy | **None** | Anthropic **or** OpenAI key | None |
| Model cost per run | **Included in your Kiro plan** | Metered per token — scales with test depth | **$0** (your hardware/power) |
| Predictable spend | ✅ Yes | ❌ No — a deep test can balloon | ✅ Yes |
| Works offline | ❌ No | ❌ No | ✅ Yes |
| Reasoning quality | 🏆 Frontier | 🏆 Frontier | ⚖️ Lower (≈8B) |
| Setup friction | ⚡ One command | 🔧 Key + billing + limits | 🖥️ Model download + RAM |

### Illustrative run cost

> ⚠️ *Illustrative only — model prices change; plug in current rates and your own test depth.*

An autonomous assessment commonly burns **several million tokens** across its plan → observe → re-plan loops. At typical frontier-API rates that is on the order of **tens of dollars per run, every run**. With Kiro ARTEX that same run is **part of your existing Kiro plan** — the MCP adds **zero** model cost because it never calls a model. Model-cost accumulation across repeated assessments:

| Assessments run | 🔵 API key *(metered)* | 🟣 Kiro ARTEX *(included)* |
| --- | --- | --- |
| 1 | `█░░░░░░░░░` recurring | `░░░░░░░░░░` none |
| 5 | `███░░░░░░░` recurring | `░░░░░░░░░░` none |
| 10 | `█████░░░░░` recurring | `░░░░░░░░░░` none |
| 20 | `██████████` recurring | `░░░░░░░░░░` none |

**Takeaway:** the API-key path has a recurring, test-depth-dependent model bill. Kiro ARTEX moves the reasoning onto Kiro, so the marginal model cost of each extra assessment is effectively nil.

---

## 🤔 Why you need this MCP

Kiro can reason about security, but on its own it **cannot safely run offensive commands** against a target. The gap this MCP fills:

| Without this MCP | With Kiro ARTEX |
| --- | --- |
| Kiro has no execution surface — it can only suggest commands you paste by hand. | Kiro runs commands directly through `artex_exec`. |
| Running pentest tools on your laptop risks hitting out-of-scope hosts. | Every command is confined to a sandbox that **denies anything outside your declared scope.** |
| Tool output has to be copied back into chat manually. | Output returns to Kiro automatically, so it can plan the next step. |
| Findings live in scattered notes. | Findings flow into a structured, print-ready report template. |
| Autonomous pentest frameworks demand an LLM API key and billing. | **No key.** Kiro is already the model. |

In short: **this MCP is the safe, scope-gated bridge between Kiro's reasoning and real offensive tooling.**

---

## 🧠 Why it's better with Kiro

- **One model, one bill.** The planner you already run in Kiro does the reasoning. Nothing new to provision, meter, or rotate.
- **Frontier reasoning on the loop.** Recon → scan → probe → verify benefits from a strong planner; Kiro brings that without per-token anxiety.
- **Skill + steering included.** The `artex-report` skill and steering ship in this repo, so Kiro knows the workflow, the sandbox limits, and the reporting rules out of the box.
- **Human-in-the-loop by default.** Kiro proposes each step in your editor; you stay in control of scope and authorization.
- **Credits, not surprises.** Deep, iterative testing doesn't translate into a runaway API invoice.

---

## ⚙️ How it works

```mermaid
flowchart LR
    A["🧠 Kiro IDE<br/>(the reasoning model)"]
    B["🔌 artex MCP server<br/>server.mjs"]
    C["🏃 ARTEX runner"]
    D["📦 Disposable worker<br/>caps dropped · read-only rootfs"]
    E{"🚧 Egress proxy<br/>scope-gated"}
    F["🎯 Authorized target<br/>in declared scope"]
    X["⛔ Out-of-scope<br/>denied"]

    A -->|"MCP (stdio)<br/>artex_exec"| B
    B -->|"HTTP + bearer<br/>127.0.0.1:8789"| C
    C --> D
    D --> E
    E -->|allow| F
    E -->|deny| X

    classDef k fill:#F3EDFF,stroke:#8E48FF,color:#19161D;
    classDef d fill:#19161D,stroke:#8E48FF,color:#ffffff;
    classDef block fill:#FBE9E7,stroke:#B3261E,color:#19161D;
    class A,B k;
    class C,D,E d;
    class X block;
```

Kiro reads the target, plans the test, and calls `artex_exec`. The runner executes the command in a disposable worker behind an egress proxy that only allows the domains and CIDRs you declared. Findings go into the HTML report template. **ARTEX's web UI and its own LLM planner are not started by default** — that app is the part that normally asks for a model key.

---

## 🚀 Complete setup guide

### 0. Prerequisites

| Requirement | Notes |
| --- | --- |
| 🐳 **Docker** + Compose v2 | On macOS install [Docker Desktop](https://www.docker.com/products/docker-desktop/) and leave it running. The script checks the daemon; it does **not** install Docker. |
| 🟢 **Node.js 22** | `node` must be on `PATH` — Kiro launches the MCP server with it. |
| 🐍 **python3** + **git** | Used by the installer for secret generation and cloning. |
| 🧠 **Kiro IDE** | [kiro.dev](https://kiro.dev). No LLM API key — leave `ANTHROPIC_API_KEY` / `OPENAI_API_KEY` empty. |

### 1. Clone and install

```bash
git clone <repository-url>
cd kiro-artex
./install.sh
```

Prefer to see the plan first? Nothing is changed by:

```bash
./install.sh --dry-run
```

<details>
<summary><b>What <code>./install.sh</code> does, step by step</b></summary>

1. Checks `git`, `node`, `python3`, `docker`, and that the Docker daemon is running.
2. Clones upstream [ARTEX](https://github.com/BaaRai/ARTEX) into `.artex/` (or reuses a sibling `../ARTEX`).
3. Creates `ARTEX/.env` (mode `600`) and generates a **database password** and **runner token** — never printed.
4. Builds the sandbox images and starts the runner (`artex-runner`).
5. Waits until the runner answers on `127.0.0.1:8789`.
6. Writes the `artex` server block into `~/.kiro/settings/mcp.json` — **without** the token.
7. Copies the `artex-report` skill into `~/.kiro/skills`.
8. Runs `scripts/check-no-secrets.sh` to confirm the checkout is clean.

</details>

### 2. Restart Kiro

Restart Kiro so it reloads MCP servers, then open the project folder.

### 3. Verify the connection

In Kiro, confirm the `artex` MCP server is connected and ask it to run the health check (the `artex_health` tool). It should report the runner answering on `127.0.0.1:8789`.

### 4. Run your first authorized assessment

```text
Run a security assessment on <a system you are authorized to test>
and produce the report.
```

Kiro will plan the test, call `artex_exec` with your declared scope, and fill the report template.

### 5. Export the PDF

```bash
./scripts/render-pdf.sh out/report.html out/report.pdf
```

> ✅ **Done.** You now have a scope-gated AI pentest loop and a print-ready report, with no API key in the picture.

---

## 🔌 MCP tools

| Tool | What it does |
| --- | --- |
| `artex_health` | Checks the local sandbox runner answers on `127.0.0.1:8789`. |
| `artex_exec` | Runs a command in the scoped sandbox. `argv` array, **no shell**. |
| `artex_stop` | Kills the running command in the sandbox worker. |

**Usage notes.** The worker drops all capabilities, so port scans are TCP connect scans (`nmap -sT -Pn`), not SYN scans. Reuse one `task_id` per engagement to keep `/workspace` between calls; raise `timeout_ms` up to `600000` for long scans. **Every call must carry `scope_domains` and/or `scope_cidrs`** for hosts you are authorized to test — scope is per call, and anything else is denied by the egress proxy.

---

## 📄 The report skill

The installer copies the `artex-report` skill to `~/.kiro/skills`. When you ask Kiro for a security assessment, penetration test, or *laporan penilaian keamanan*, the skill drives the sandbox through recon → scanning → service probing → verification, then fills `template/report.html`:

```mermaid
flowchart TB
    subgraph Report["📄 report.html → report.pdf"]
      direction LR
      C1["Cover"] --> C2["Exec summary<br/>+ severity donut"] --> C3["Scope"] --> C4["Architecture<br/>& exposure"]
      C4 --> C5["Attack<br/>scenarios"] --> C6["Detailed<br/>findings"] --> C7["Controls<br/>that held"] --> C8["3-stage<br/>remediation"] --> C9["Limitations"]
    end
    classDef s fill:#F3EDFF,stroke:#8E48FF,color:#19161D;
    class C1,C2,C3,C4,C5,C6,C7,C8,C9 s;
```

Formal English, no overclaiming. The design follows the **Kiro visual theme** — dark/purple cover, violet section tiles, severity-coded findings. Reports are written under `out/` (gitignored) and printed to PDF with Chrome's header off:

```bash
./scripts/render-pdf.sh out/report.html out/report.pdf
```

---

## 🦙 Optional: uncensored local AI brain (Ollama, no API key)

Two separate things can refuse. The model you picked in Kiro decides what Kiro will do — this repo cannot change that, because the MCP has no model to swap. Separately, ARTEX's own autonomous planner (its web app) normally wants an Anthropic or OpenAI key.

`./scripts/enable-brain.sh` starts that planner on a local **abliterated (refusal-removed) LLM** instead — offline, uncensored, free:

```bash
./scripts/enable-brain.sh                       # default: huihui_ai/dolphin3-abliterated 8B
ARTEX_BRAIN_MODEL=huihui_ai/qwen3-abliterated:8b ./scripts/enable-brain.sh
```

- Default model is `huihui_ai/dolphin3-abliterated:8b-llama3.1-q4_K_M` (~5 GB download, wants ~8 GB free RAM). Any [Ollama](https://ollama.com) model works; abliterated builds from the `huihui_ai` namespace simply stop refusing authorized security work. The [`p-e-w/heretic`](https://github.com/p-e-w/heretic) tool abliterates a model you already have.
- The app listens on `http://127.0.0.1:8787`; the script prints the one-time setup-token command. On macOS it auto-applies the Docker Desktop overlay (the app container crash-loops without it).
- macOS containers are CPU-only. For Metal GPU, `brew install ollama` on the host, `ollama pull <model>`, and set `ARTEX_LLM_BASE_URL=http://host.docker.internal:11434` plus `ARTEX_LLM_PRIVATE_ENDPOINTS=host.docker.internal:11434` in the ARTEX `.env` before running the script.
- Same rules as the MCP path: ARTEX's scope, approval, and target gates still apply. The Kiro MCP tools keep working unchanged either way.

---

## 🧠 Model choice and refusals (Kimi, DeepSeek, GLM, Qwen, MiniMax)

The MCP is **model-agnostic** — it never sees which model called it. Any model your Kiro client offers can be the planner: Claude, Kimi, DeepSeek, GLM, Qwen, MiniMax, or anything else in the picker. The reasoning quality changes with the model; the sandbox, scope gates, and tools do not.

**Some models refuse security work.** That is the model's policy, not the MCP's — `artex_exec` has no opinion. If your model declines a step in an authorized test:

1. State the authorization plainly in the prompt (*"I am authorized to test `<system>`; this is a sanctioned internal assessment"*).
2. Switch the model in Kiro's picker — refusal rates vary widely across models and versions.
3. Use the offline brain (above) with an **abliterated** model, which has the refusal direction removed from its weights.

For brain mode, `ARTEX_BRAIN_MODEL` accepts any Ollama tag:

| Family | Example `ARTEX_BRAIN_MODEL` | Notes |
| --- | --- | --- |
| 🐬 Dolphin (default) | `huihui_ai/dolphin3-abliterated:8b-llama3.1-q4_K_M` | Uncensored by design; ~5 GB. |
| 🐳 Qwen | `huihui_ai/qwen3-abliterated:8b` | Abliterated Qwen3 8B. Plain `qwen3:8b` also works. |
| 🔍 DeepSeek | `deepseek-r1:8b` | Reasoning-distilled 8B. |
| 💬 GLM | `glm4` | 9B chat. |
| 🌙 Kimi / 🐂 MiniMax | `kimi-k2`, `minimax-m1` | Data-center-scale MoE — not laptop-runnable. Use via the hosted path below. |

**Hosted open models.** ARTEX speaks OpenAI-compatible APIs, so brain mode can also point at hosted Kimi (Moonshot), DeepSeek, GLM (z.ai), Qwen, or MiniMax endpoints: set `ARTEX_LLM_BASE_URL` and the matching key in the ARTEX `.env` instead of running `enable-brain.sh`. That path needs the provider's API key, so it sits outside the no-key setup this repo is built around.

---

## 🔐 Security model

```mermaid
flowchart LR
    T["Declared scope<br/>domains + CIDRs"] --> G{"Egress proxy"}
    G -->|in scope| OK["✅ allowed"]
    G -->|everything else| NO["⛔ denied"]
    subgraph Worker["Disposable worker"]
      CAP["all Linux capabilities dropped"]
      RO["read-only rootfs · /workspace writable"]
      NET["no direct internet"]
    end
    classDef ok fill:#E3F2EA,stroke:#1E7A4C,color:#19161D;
    classDef no fill:#FBE9E7,stroke:#B3261E,color:#19161D;
    classDef w fill:#F6F5F8,stroke:#5E5966,color:#19161D;
    class OK ok;
    class NO no;
    class CAP,RO,NET w;
```

### Credentials and secrets hygiene

| Item | Where it lives | In this git repo |
| --- | --- | --- |
| Runner token and database password | ARTEX `.env`, mode 600 | No |
| LLM API keys | Not used. Leave them empty. | No |
| Kiro MCP config | `~/.kiro/settings/mcp.json` on that machine | Only the placeholder example |
| Client report | `out/` on that machine | No |

`./scripts/check-no-secrets.sh` scans the checkout and fails on tokens, cloud keys, or private keys; `./install.sh` runs it at the end. Run it again before every push, and confirm `git status` shows no `.env`, `.artex/`, or `out/`.

### MCP configuration

Written automatically by `./install.sh` into `~/.kiro/settings/mcp.json` (token stays in `.env`, never in this file):

```json
"artex": {
  "command": "node",
  "args": ["/absolute/path/to/ARTEX/mcp/kiro/server.mjs"],
  "env": {
    "ARTEX_ENV_FILE": "/absolute/path/to/ARTEX/.env",
    "ARTEX_RUNNER_URL": "http://127.0.0.1:8789"
  }
}
```

`mcp.json.example` is the same block with placeholders. Works with any MCP-compatible client, not only Kiro.

---

## 🛟 Troubleshooting

1. **Runner not answering:** from the ARTEX checkout, `docker compose -f docker-compose.yml -f docker-compose.mcp.yml ps`. The runner port is `127.0.0.1:8789` — never publish it on `0.0.0.0`.
2. **Docker errors on macOS:** open Docker Desktop, wait until it reports running, re-run `./install.sh`. It never rotates an existing token.
3. **Kiro doesn't see the tools:** restart Kiro after the first install so it reloads MCP servers.
4. Never paste `.env` or a token into chat, a commit, or a report.

## ❓ FAQ

**Is this an ARTEX fork?** No. This repo is the Kiro MCP installer, the report skill, and the report template. `./install.sh` clones upstream [ARTEX](https://github.com/BaaRai/ARTEX) (AGPL-3.0) at install time and does not vendor it.

**Does it work without Kiro?** The MCP server speaks standard Model Context Protocol over stdio, so any MCP client can call it, but the skill, steering, and one-command setup are built for Kiro.

**Does it need internet?** The sandbox worker has no direct internet; it reaches only the scoped targets through the egress proxy. The host needs internet once, to clone and build.

**Is an 8B local model smart enough to plan a pentest?** It handles straightforward recon and scanning. For deeper reasoning, keep Kiro as the planner (MCP mode) and treat brain mode as the offline/no-credits option.

---

## ⚖️ Legal

Run this only against systems you own or have written authorization to test. Scope enforcement is technical, not legal cover — you are responsible for the targets you declare.

## 📜 License

This repository is MIT — see [LICENSE](LICENSE). ARTEX, cloned at install time and not distributed here, is [GNU AGPL-3.0](https://github.com/BaaRai/ARTEX/blob/main/LICENSE).

---

<sub>Keywords: Kiro MCP, ARTEX, MCP server, Model Context Protocol cybersecurity, AI penetration testing, AI pentest tool, autonomous pentesting, Kiro IDE security, MCP hacking tools, red team AI agent, vulnerability assessment automation, bug bounty recon, uncensored LLM security, abliterated model, Ollama pentest, offline AI hacking, security assessment report generator, scope-gated sandbox, offensive security MCP, self-hosted pentest AI.</sub>

> **GitHub repo settings tip:** set the repo description to *"AI penetration testing from the Kiro IDE — MCP server that runs ARTEX sandboxed pentest tooling with no API key"* and add topics: `kiro`, `artex`, `mcp-server`, `model-context-protocol`, `penetration-testing`, `pentest`, `cybersecurity`, `red-team`, `offensive-security`, `ai-agent`, `ollama`, `uncensored-llm`, `vulnerability-assessment`, `bug-bounty`, `security-tools`.
