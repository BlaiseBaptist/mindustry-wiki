# Mindustry Wiki (self-hosted)

A complete, ad-free Mindustry reference generated straight from the game's own
release jars, plus the official guides from MindustryGame/wiki.

Live site: <https://blaises-mini.tail2b35ba.ts.net:10000> (served through
Tailscale Funnel).

- `dumper/Dump.java` loads the game content headlessly from `server-release.jar`
  and dumps every item, liquid, block, unit, status effect, planet, sector, the
  tech trees and the logic instruction set to `build/data.json`. It also crops
  every content icon out of the packed sprite atlas from `assets.jar`.
- `gen/gen.mjs` turns that JSON (and the official guide markdown) into a static
  site in `build/site`: content pages with stats, recipes, ammo/weapon tables,
  "produced by / consumed by / used to build" relations, research costs,
  sortable comparison tables, tech trees, a logic reference and instant search.
  The calculator also exports working factory blueprints. With an overdrive
  selected, the "Make overdrive fuel" switch builds the projectors' fuel
  (phase fabric, silicon) inside the blueprint and feeds it to them there.
  Add Power as a target to export a generator plant, on its own or wired
  to a production line. Mixed exports and the "Net power" option size the
  generators after accounting for the placed factory's full power draw.
  The schematic marks the grid connection, fuel and coolant feeds, and
  any startup power needed. Supported generators are Combustion, Steam,
  Differential, RTG and the Chemical Combustion Chamber; overdrive is
  not yet supported in generator blueprints.
- `build.sh` fetches the latest Mindustry release (or `MINDUSTRY_VERSION`),
  re-dumps and regenerates, then swaps the new site in.

## Hosting

- `serve.py` serves `build/site` on 127.0.0.1:8747 (static files GET/HEAD only, no
  directory listings, no dotfiles, security headers).
- The only writable part is the shared blueprint library at `/api/blueprints`,
  stored in `data/blueprints.json` (outside `build/`, so rebuilds keep it). Every
  visitor sees every blueprint that has been added. The server checks that each
  upload is a real schematic, and only the browser that added a blueprint can
  remove it, except that anyone signed in on the tailnet-only URL (Tailscale
  Serve, which sets `Tailscale-User-Login`) can remove any blueprint. Funnel
  visitors never get that header. Put it behind a reverse
  proxy or tunnel (for example Tailscale Funnel) to expose it.
- Run `build.sh` on a schedule (cron, launchd, systemd timer) to keep the site
  current. It only re-downloads the jars when a new release is out.

Manual rebuild: `./build.sh`
