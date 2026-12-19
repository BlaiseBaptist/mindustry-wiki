---
name: full-stop
description: Repo-specific addendum to the full-stop PR workflow for mindustry-wiki: start and verify a tailnet-only HTTP dev server serving build/site before handoff.
---

# Full Stop (mindustry-wiki repo override)

Follow the global `full-stop` workflow, plus this repository requirement before PR handoff and after the final build of the branch:

## Tailnet HTTP dev server for PR preview

1. Build the static site from the final branch state:
   ```sh
   OUT=build/site node gen/gen.mjs
   ```
2. Find the host's Tailscale IPv4 address (`tailscale ip -4`, e.g. `100.67.231.41`) and pick a free high port (e.g. `8757`) that does not collide with any existing listener (`lsof -iTCP:<port>` or the live site on `127.0.0.1:8747`).
3. Build the server (`cargo build -q --release --manifest-path packages/mindustry-serve/Cargo.toml`) and start it in the background bound directly to the Tailscale IP so the dev server is served over plain HTTP on the tailnet only (never `0.0.0.0`, never modifying `tailscale serve` / Funnel, and leaving `data/blueprints.json` / production `8747` untouched — pass `BLUEPRINT_LIB=/tmp/dev-blueprints.json` if needed):
   ```sh
   BLUEPRINT_LIB=/tmp/dev-blueprints.json MAP_LIB=/tmp/dev-maps nohup packages/mindustry-serve/target/release/mindustry-serve <port> build/site "$(tailscale ip -4)" >/tmp/mindustry-wiki-dev.log 2>&1 &
   ```
4. Verify it serves over the tailnet hostname over HTTP (`curl -fsS -o /dev/null -w '%{http_code}\n' http://<tailnet-host>:<port>/calc/`).
5. Include the `http://<tailnet-host>:<port>/` dev server URL in the final handoff/PR notes and leave the dev server running for the user while they review/merge the PR.
