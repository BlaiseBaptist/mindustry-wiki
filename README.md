# Mindustry Wiki (self-hosted)

A complete, ad-free Mindustry reference generated straight from the game's own
release jars, plus the official guides from MindustryGame/wiki.

- `dumper/Dump.java` loads the game content headlessly from `server-release.jar`
  and dumps every item, liquid, block, unit, status effect, planet, sector, the
  tech trees and the logic instruction set to `build/data.json`. It also crops
  every content icon out of the packed sprite atlas from `assets.jar`.
- `gen/gen.mjs` turns that JSON (and the official guide markdown) into a static
  site in `build/site`: content pages with stats, recipes, ammo/weapon tables,
  "produced by / consumed by / used to build" relations, research costs,
  sortable comparison tables, tech trees, a logic reference and instant search.
- `build.sh` fetches the latest Mindustry release (or `MINDUSTRY_VERSION`),
  re-dumps and regenerates, then swaps the new site in.

## Hosting on blaises-mini

- Source: `~/mindustry-wiki`
- `serve.py` serves `build/site` read-only on 127.0.0.1:8747 (GET/HEAD only, no
  directory listings, no dotfiles, security headers) via
  `~/Library/LaunchAgents/com.blaise.mindustry-wiki.serve.plist`.
- Public (Tailscale Funnel): `https://blaises-mini.tail2b35ba.ts.net:10000/`
  (`sudo tailscale funnel --bg --https=10000 http://127.0.0.1:8747`; turn off with
  `sudo tailscale funnel --https=10000 off`)
- Tailnet only: `https://blaises-mini.tail2b35ba.ts.net:8447/`
- Daily rebuild: `~/Library/LaunchAgents/com.blaise.mindustry-wiki.build.plist`
  (log in `~/mindustry-wiki/logs/build.log`). It only re-downloads the jars when
  a new release is out.

Manual rebuild: `~/mindustry-wiki/build.sh`
