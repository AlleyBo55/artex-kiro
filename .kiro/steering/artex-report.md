# ARTEX report

When the user asks for a security assessment, a penetration test, or a laporan penilaian keamanan, follow the `artex-report` skill. The deliverable is the English HTML document in that skill, not a Markdown summary.

Kiro is the only model. Do not ask for an API key and do not start the ARTEX web app. If `artex_health` fails or the ARTEX tools are missing, run this repository's `./install.sh`. Do not create credentials, do not paste a token into `mcp.json`, and do not copy `.env` into this repository.

Test only a target the user has said they are allowed to test. Pass that scope on every `artex_exec` call. A Wi-Fi segment is not the wired LAN: name the segment that was actually used.
