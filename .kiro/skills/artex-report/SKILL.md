---
name: artex-report
description: Run an authorized security assessment through the ARTEX sandbox and deliver the English HTML report. Use when the user asks for a penetration test, a security assessment, or a laporan penilaian keamanan. Kiro is the only model. Do not ask for an API key.
---

# Security assessment report

The deliverable is one English HTML file filled from `template/report.html` beside this skill, then a PDF printed from that file. Do not invent another layout. Do not hand over a Markdown report as the final document. Do not write the report in any language other than English.

Kiro does the reasoning. That spends Kiro credits only. ARTEX does not call a model. Do not ask for an Anthropic key, an OpenAI key, an Ollama endpoint, or any other model key. Do not set `ANTHROPIC_API_KEY` or `OPENAI_API_KEY`. Do not open the ARTEX web app on port 8787 and do not start it. The installer does not run that app, because that app is the part that wants its own model key.

## Before any test

1. Call `artex_health`.
2. If the tool is missing or the runner is down, run the `install.sh` path stored in `install-path.txt` beside this file. That file is written when the skill is copied to `~/.kiro/skills`. From a checkout of this repository, run `./install.sh` instead. Do not create a token, do not write a token into `mcp.json`, and do not print `.env`.
3. If the user has not named a system, ask which system may be tested. Stop until they confirm they are allowed to test it. An empty scope is refused.
4. Pass `scope_domains` or `scope_cidrs` on every `artex_exec` call. Scope is not remembered from the previous call. Pass only hosts the user is allowed to test.

## What the sandbox can actually run

`artex_exec` takes `argv` as an array. There is no shell. Do not pass `bash -c`. The worker has no direct internet. Anything outside the scope on that call is denied.

Use the whole image, not a single scanner. These binaries are installed: `bash`, `curl`, `python3`, `nmap`, `dig`, `nslookup`, `host`, `jq`, `git`, `nc`, `ping`, `ssh`, `perl`, and `ps`. `python3` means the standard library only. Do not run `pip`. The root filesystem is read-only except `/workspace`.

The worker drops every capability, so raw-socket scans fail. Use `nmap -sT -Pn` (TCP connect). Prefer `curl`, `nc`, and `nmap -sT` over `ping`. There is no nuclei, no httpx, no sqlmap, no browser, and no Ghidra. Do not pretend those tools ran. Cover HTTP with `curl` and `python3`.

Reuse one `task_id` for the engagement so `/workspace` persists. The default timeout is 120 seconds. Raise `timeout_ms` toward 600000 for a scan. Do not send environment names ending in `_KEY`, `_TOKEN`, `_PASSWORD`, or `_SECRET`.

Work in this order, and keep going while new evidence changes the next step: DNS for the in-scope names, TCP connect scan of the in-scope hosts, then the services those scans show, then the specific checks the responses justify. Record the command and the reply for every finding. When the test is finished, call `artex_stop`.

## How to write the document

Copy the template. Replace every `{{...}}` placeholder, including `{{as_of}}` inside the print header. Duplicate the finding row, the map chip, the scenario, and the finding article once per real finding. Do not delete structure: cover, eight sections, severity rows, decision box, register, map, scenario flow, finding fields, control table, three-stage plan, limitations.

Write formal English. Keep commands, configuration keys, and hostnames in `<code>`. The page header is `Security Assessment Report` and the corner mark is `CONFIDENTIAL`. Change those strings only when the user wants a different marking, and then change both the cover and the CSS `content` values. Do not leave a previous client's name in the file.

Severity classes are `c-k`, `c-t`, `c-s`, `c-r`, `c-i`, and `c-ok`. Badges use the same class. Verification icons are `#hb-full` (verified), `#hb-half` (partially verified), and `#hb-empty` (observed, not tested). A finding is verified only when this engagement reproduced it. Say so when it was only seen in code.

The donut uses a circle of radius 42, circumference 263.89, rotated -90 degrees. Give each severity a `stroke-dasharray` of `(count / total) * 263.89` and a `stroke-dashoffset` equal to the negative sum of the slices before it. Order: critical, high, medium, low, informational. Colors: `#B3261E`, `#CF5310`, `#B57A14`, `#2A6AAF`, `#5E6A79`. Set `{{as_of}}` to the test date.

## What the words must not overclaim

Name the network position that was actually used. A test from staff Wi-Fi proves that Wi-Fi segment only. Call it an internal Wi-Fi network, not the LAN. The wired network and other VLANs were not tested and belong under "Not proven" or the limitations. Do not write that a port is exposed to the internet unless a connection from outside the site succeeded.

Do not put the ARTEX runner token, an API key, a password, or the contents of `.env` in the report, the chat, or this repository. A proof can show the command and the server's reply. Write the HTML and PDF under `out/` in the checkout. That directory is gitignored.

## PDF

Print with the browser's own header and footer turned off. The document draws its own header and page number.

```bash
./scripts/render-pdf.sh out/report.html out/report.pdf
```

Open the PDF and check that no section heading sits alone at the bottom of a page and that no `{{` remains.
