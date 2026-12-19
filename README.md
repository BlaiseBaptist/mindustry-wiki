# Mindustry Wiki (self-hosted)

A complete, ad-free Mindustry reference generated straight from the game's own
release jars, plus the official guides from MindustryGame/wiki.

Live site: <https://mindustry.tail2b35ba.ts.net>, served through Tailscale Funnel. Its sister
wikis (Factorio, shapez.io, shapez 2, Space Engineers, Space Engineers 2 and Elden Ring
Nightreign) run on the same machine, each on its own Tailscale node. The **Wikis** link in
every page header (and **Other wikis** in the footer) opens `/wikis/`, which lists them all
from `gen/wikis.mjs`. The [Factorio README](https://github.com/BlaiseBaptist/factorio-wiki#hosting-one-tailscale-node-per-wiki)
lists every node and port.

- `dumper/Dump.java` loads the game content headlessly from `server-release.jar`
  and dumps every item, liquid, block, unit, status effect, planet, sector, the
  tech trees and the logic instruction set to `build/data.json`. It also crops
  every content icon out of the packed sprite atlas from `assets.jar`.
- `dumper/SectorScan.java` loads every landable campaign sector and records its
  resources and waves in `build/sectors.json`. `dumper/SectorMap.java` renders
  the same terrain with the game's minimap colors and marks cores and enemy
  drop zones in a static PNG. It also exports each map's tiles (a palette of
  floor/ore/block kinds plus a zlib grid of kind indices), which
  `gen/map.js` turns into an interactive map on every sector page: drag to
  pan, pinch or Ctrl/⌘ + scroll to zoom, hover or tap any tile to see what
  is there, and highlight where each ore or liquid sits. The PNG remains
  the fallback when JavaScript is off.
- `dumper/Globe.java` exports each campaign planet as the game draws it from
  orbit: its hex grid colored by the planet generator, and every sector's
  outline (`build/globe.json`). `gen/globe.js` draws it as a globe on each
  planet page and as a "Globe" tab beside the sector tree on the planets
  page. Drag to turn, hover a sector for its threat, waves and resources,
  and click to open it. "Color by" switches between terrain, threat and
  how much of one resource each sector holds. Sector pages link to their
  spot on the globe.
- Click an ore patch on a sector map to plan drills for it (`gen/drills.js`).
  Patches of the same ore a few tiles apart are planned together. Pick the
  drill, boost, item transport, exit side, how much ore each drill must cover,
  and an optional target rate. Transport comes in tiers, each adding blocks to
  the one before: plain belts, then bridge chains (the default; they hop walls
  in the patch), then titanium exit belts, then phase conveyors, which hop 12
  tiles, carry about 30 items/s and get node lasers for power, and only go
  where a lane or collector carries more than a bridge chain. The target
  (remembered for each item) is the patch's total output across all exits:
  the plan covers only as much of the patch around the clicked tile as it
  needs and leaves out drills beyond it, which suits huge sand fields, and the
  panel says when the patch can't reach it. The planner tries every
  orientation and offset and keeps the layout that delivers the most. It drops
  drills that only back up a full lane or exit. It places
  drills only where the clicked ore wins the game's ore count (so a stray
  copper tile never turns a sand drill), and brings boost or required liquids
  either through a router lane beside each band or (Serpulo) through routers
  threaded between the drills from an inlet on open ground a conduit can
  reach, whichever gets more out. On Serpulo it also tries packing powered drills without
  node columns, powered by large power nodes (and small ones in gaps) placed
  around and inside the patch, and keeps whichever layout delivers more;
  elsewhere power comes from node columns. The plan is drawn over the map with
  its exits, liquid inlet and power connection, and can be copied or
  downloaded as a schematic. When the drills mine more than one belt or bridge
  chain carries, the planner tries one exit per lane. The panel shows what
  actually gets delivered. Plasma bores and other wall drills are not planned
  yet.
  `npm run test:drills` (after `./build.sh`, with a JDK) runs plans for real
  sector patches in the game with `dumper/DrillCheck.java`. It pastes each
  plan on the sector's own terrain and checks that every drill mines the
  clicked ore and is powered. It also checks that the measured output matches
  the planner's estimate.
- The map library (`/map-library/`) does the same for any map people upload,
  such as Steam Workshop or custom maps (`.msav`). `serve.py` loads each
  upload with the game itself (`dumper/MapImport.java`, which exports what
  `SectorMap` does), and the page shows it with the same interactive map,
  resource highlights and drill planner. Everyone sees every map and can
  download it. `gen/mapkinds.js` turns a raw map export into what the viewer
  draws, at build time for sectors and in the browser for uploads (with
  `maps/blocks.json`).
- `gen/gen.mjs` turns that JSON (and the official guide markdown) into a static
  site in `build/site`: content pages with stats, recipes, ammo/weapon tables,
  "produced by / consumed by / used to build" relations, research costs,
  sortable comparison tables, tech trees, a logic reference and instant search.
  "Where it unlocks" counts materials as well as research: something comes no
  earlier than the first sector where you can make or mine everything it
  costs to research or build. Each item and liquid is available from its
  earliest researched producer, drill, pump or mining unit, with that
  source's inputs. Drills, pumps and hand mining by the core unit (floor or
  wall ores up to its tier, which is how Erekir gets its first beryllium)
  also need a map with the right ore or liquid. As in the game, an item or
  liquid unlocks as soon as you get it, whatever its tree parent. Shared
  items get one line per planet.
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

## General blueprint proof backend (offline)

Run `npm run test:proofs` with Bend 2.0.41 and Lean 4.34.0 on PATH, or
set `BEND` to the Bend executable. The checks use `--verdict` to recheck
the proofs with the independent BendTT kernel. No wiki build is needed.

The [generator law](LAWS.bend) requires an optimal deployment given any feasible
seed, a complete exact-score decision procedure and proved cost ceilings.
[Its proof](PROOF.bend) runs the [optimizer](Generate.bend), rather than
checking a caller-supplied optimum. Run `bend PROOF.bend --verdict` to check
the law directly. [Ceiling.bend](Ceiling.bend) derives the law's cost
ceilings from a per-tile price bound. See
[the algorithm and its proof](calculator-backend.md) for the guarantees and
what we still need to implement for Mindustry.

The underlying model and the partial search path are also recipe-independent:

- `Optimize.feasible` describes **any** legal nonempty schematic and positive
  copy count satisfying the request at an exact total area and total cost.
  We multiply both scores by the copy count.
- `Probe.solve` queries areas in ascending order. To skip an area, the
  model must rule it out at **every price**. Within an area, it queries
  costs in ascending order. A search limit or an unknown answer stops
  the search without a result; neither counts as evidence of impossibility.
- `Search.minimize` turns the answers into a witness and a comparison with
  every feasible score, even beyond the search limits. `Optimize.certify`
  applies that comparison to arbitrary rival bytes and copy counts.
  `Delivery.generate` returns the proven deployment or withholds the export.

**What remains:** the real game needs a model for placement, production and
scoring, plus procedures that construct witnesses or prove infeasibility.
A failed heuristic search or a finite simulation cannot establish that no
better layout exists. The end-to-end test uses synthetic rules over arbitrary
encodings and copy counts. This is not a certificate for today's Mindustry
generator, and the site does not call this backend.

## Direct silicon optimality check

With the v160.8 server jar and assets from `MINDUSTRY_VERSION=v160.8 ./build.sh`,
a JDK and [Bend 2.0.41](https://github.com/bendlang/bend/releases/tag/v2.0.41)
on PATH (or `BEND` pointing to the executable), run from the repository root:

```sh
npm run test:optimality
node gen/verify-silicon.mjs path/to/print.msch
```

This offline check covers one Serpulo request: 1.5 silicon/s from 1.5 coal/s
and 3 sand/s. Each print needs a power node and separate coal, sand and output
belts. Only silicon smelters, power nodes, conveyors and titanium conveyors
are allowed. The trial accepts eastbound belts at the lower two west-edge
tiles and the bottom east-edge tile, with one external grid connection.

Mindustry imports and places the actual print. After 300 seconds of warmup,
we require 450 silicon in the next 300 seconds and check power. This is a
finite trial, not a proof of perpetual operation. Bend trusts those game
observations and checks the area and construction cost against the inventory.

The proof compares one deployed copy with **all** rival inventories meeting
the request, including multiple copies. It allows arbitrary routing, unused
space and extra blocks, so it need not enumerate layouts. A smelter occupies
four tiles, the grid node one and three separate belts at least three more.
Together they cost at least 55 + 8 + 3 construction items. Matching both
bounds proves minimality under these rules. A failed check alone does not
prove a print is inferior; the tests include a working smaller or cheaper
alternative for each dominated print. No other calculator requests are certified.

## Hosting

- Public traffic arrives through this wiki's own Tailscale node (`mindustry`), whose
  Funnel points at the nginx proxy on 127.0.0.1:8740 that the first three wikis share.
  nginx forwards every hostname except the Factorio and shapez ones here.
- `serve.py` serves `build/site` on 127.0.0.1:8747 (static files GET/HEAD only, no
  directory listings, no dotfiles, security headers).
- The only writable part is the shared blueprint library at `/api/blueprints`,
  stored in `data/blueprints.json` (outside `build/`, so rebuilds keep it). Every
  visitor sees every blueprint that has been added. The server checks that each
  upload is a real schematic, and only the browser that added a blueprint can
  edit or remove it. Admins can edit or remove any blueprint: tailnet members who open the
  site over the tailnet rather than Funnel (Tailscale sets `Tailscale-User-Login`
  for them and strips any copy a client sends), and the local site
  (`http://localhost:8747` on the host itself). Funnel visitors never get that
  header, and a request counts as local only when it reaches the server
  directly over loopback with a `localhost` Host and without the
  `X-Forwarded-*` headers that Tailscale and nginx add. Public uploads are rate limited (30 per client and
  300 overall per hour) and the library is capped at 64 MB. Clients that stall
  for 30 seconds are dropped. Put it behind a reverse proxy or tunnel (for
  example Tailscale Funnel) to expose it.
- The map library at `/api/maps` works the same way, stored in `data/maps/`
  (an index plus one directory per map). Each upload (up to 8 MB, a zlib
  stream starting `MSAV`) is loaded by the game in its own JVM
  (`build/classes/MapImport.class` from `build.sh`, the `vendor/` jars, 1 GB
  heap, 2 minutes, two at a time). Set `JAVA` to pick the Java binary; it
  defaults to Homebrew's openjdk@25, then `java` on PATH. Public map uploads
  are limited to 10 per client and 60 overall per hour, and the library to
  2000 maps and 1 GB. Removal follows the blueprint rules.
- The official guides are pulled from MindustryGame/wiki on every build, so
  their raw HTML passes through `gen/guide-html.mjs`: only links and images
  survive, with http(s) or relative URLs. Other tags show as text.
- Run `build.sh` on a schedule (cron, launchd, systemd timer) to keep the site
  current. It only re-downloads the jars when a new release is out.

Deploy: `./deploy.sh` fast-forwards to `origin/main`, runs `build.sh`, restarts the
server and checks that it answers. `./build.sh` alone only rebuilds the current checkout;
the nightly launchd job runs it. Only one build runs at a time.


## Shared files

These files are byte-identical in every wiki repo: `gen/base.css`, the design system (header, nav, the Wikis link, search, tables, chips, cards, buttons, forms, footer, 404); `gen/wikis.mjs`, the list of wikis behind `/wikis/`; and the tests guarding them (`tests/base-css.test.mjs`, `tests/wikis.test.mjs`). base.css uses only CSS variables for color; each site's `gen/style.css` defines its own palette in `:root` plus site-specific rules. The canonical copies live here: edit them in this repo and run `scripts/sync-shared.sh`, which copies them into every sister checkout at `~/<name>-wiki` (`WIKIS_HOME` overrides). `tests/base-css.test.mjs` guards against hard-coded colors in base.css and a palette missing any contract variable; `tests/wikis.test.mjs` checks that every wiki's `/wikis/` page links to all the others.
