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
- Served by Tailscale (tailnet only): `https://blaises-mini.tail2b35ba.ts.net:8447/`
  via `tailscale serve --bg --https=8447 ~/mindustry-wiki/build/site`
- Daily rebuild: `~/Library/LaunchAgents/com.blaise.mindustry-wiki.build.plist`
  (log in `~/mindustry-wiki/logs/build.log`). It only re-downloads the jars when
  a new release is out.

Manual rebuild: `~/mindustry-wiki/build.sh`
