# Mindustry Wiki (self-hosted)

A complete, ad-free Mindustry reference generated from the game's own release
jars, plus the official guides from MindustryGame/wiki.

Live site: <https://mindustry.tail2b35ba.ts.net>. The header's **Wikis** link
(and **Other wikis** in the footer) opens `/wikis/`, which lists the sister
wikis from `gen/wikis.mjs`: Factorio, shapez.io, shapez 2, Space Engineers,
Space Engineers 2 and Elden Ring Nightreign.

## Pipeline

`build.sh` fetches the latest Mindustry release (or `MINDUSTRY_VERSION`) into
`vendor/` only when it changes, pulls the guides into `vendor/wiki`, compiles
`dumper/*.java`, dumps the game data, runs `gen/gen.mjs` into `build/next` and
swaps it in as `build/site`, one build at a time. It also builds the server
(`packages/mindustry-serve`) and, with the `wasm32-unknown-unknown` target,
the Rust factory generator (`packages/blueprint`) and its neural packer (`packages/nn_packer`).

- `dumper/Dump.java` loads the game headlessly from `server-release.jar` and
  writes all content, the tech trees and the logic instructions to
  `build/data.json`, and crops the content icons.
- `dumper/Globe.java` exports each planet's hex terrain and sector outlines
  (`build/globe.json`).
- `dumper/SectorScan.java` records each landable sector's resources and waves
  (`build/sectors.json`); `dumper/SectorMap.java` writes each map as a PNG
  and a tile export. The scan is cached per game version and source.
- `gen/gen.mjs` turns all of that and the guide markdown into the static site:
  content pages (stats, recipes, weapons, relations, research costs), sortable
  tables, tech trees, a logic reference and search. "Where it unlocks" is no
  earlier than the first sector where we can make or mine everything it costs
  to research or build; drills, pumps and core-unit mining count only on maps
  with the right ore or liquid.

## Pages and tools

- **Sector maps** (`gen/map.js`, `gen/mapkinds.js`): pan, zoom, inspect tiles
  and highlight each ore or liquid. The PNG is the no-JavaScript fallback.
- **Globes** (`gen/globe.js`): on planet pages and the planets page; color
  sectors by terrain, threat or one resource.
- **Drill planner** (`gen/drills.js`): click an ore patch to plan drills.
  Choose the drill, boost, transport tier (belts, bridge chains, titanium exit
  belts, phase conveyors), exit side, minimum ore coverage and an optional
  target rate. It searches orientations, offsets, exits, liquid routing and
  (on Serpulo) node-free power layouts, and keeps the one that delivers the
  most, as a copyable schematic. Wall drills (plasma bores) aren't planned yet.
- **Map library** (`/map-library/`, `gen/maplib.js`): upload a `.msav`;
  the server loads it with the game (`dumper/MapImport.java`) and the page
  shows it with the same map and drill planner.
- **Calculator** (`/calc/`, `gen/calc.js`, `packages/blueprint`): works back
  through a production chain to building counts, raw inputs and power, and
  exports working factory blueprints. Options include making overdrive fuel
  inside the blueprint and generator plants (Combustion, Steam, Differential,
  RTG, Chemical Combustion Chamber), alone or wired to a line. Generator
  blueprints don't support overdrive.
  Each blueprint says whether it is proved the best, only proved to keep its
  rate, tested, or none of these. All but the last come from the table in [gen/prints](gen/prints/README.md), whose
  files are handed out byte by byte; everything else comes from the generator.
- **Blueprints** (`/blueprints/`, `gen/blueprints.js`): view, check and copy
  schematics, and share them in the library.
- **Guides**: pulled on every build, so `gen/guide-html.mjs` keeps only links,
  images and line breaks with safe URLs from their raw HTML. Other tags show
  as text.

## Build, test, serve, deploy

```sh
./build.sh            # full rebuild (JDK, Node and Rust needed)
npm test              # node --test tests/*.test.mjs
npm run test:drills   # after ./build.sh: plans pasted into real sectors in the game (dumper/DrillCheck.java)
packages/mindustry-serve/target/release/mindustry-serve   # serves build/site on 127.0.0.1:8747
./deploy.sh           # fast-forward main to origin/main, build, restart the server, check it answers
```

The server takes `[port] [root] [host]`, defaulting to `8747 build/site 127.0.0.1`
(`BIND_HOST` also sets the host). Any other port or host runs in dev mode (a
"DEV" theme and no caching); `--dev`/`--prod` or `WIKI_DEV` override it.
`BLUEPRINT_LIB` and `MAP_LIB` move the libraries, and `JAVA` or
`MAP_IMPORTER` choose the map importer. `--print-config` shows what it would use.

The host is `war` (Linux, checkout in `~/mindustry-wiki`). systemd user units
from `hosting/` run it: `mindustry-wiki.service` (the server) and
`mindustry-wiki-build.timer` (daily at 05:17). `deploy.sh` installs them and
restarts the server. The build needs JDK 25 in `~/.local/opt/jdk-25`. Logs:
`journalctl --user -u mindustry-wiki`.

## Hosting

- The server is Rust with no dependencies of its own: `packages/wiki-serve` is
  the static server every wiki shares (GET/HEAD only, no directory listings or
  dotfiles, security headers, a dev theme from `hosting/dev-theme.css`, the
  default port from `hosting/serve.conf`), and `packages/mindustry-serve` adds
  the two libraries below. It serves `build/site` on 127.0.0.1:8747.
- This wiki is its own Tailscale node, `mindustry`, whose Funnel points
  straight at the server. Every sister wiki works the same way on its own port.
  The nodes are userspace `tailscaled`s on war: `wiki-tailscaled@NAME.service`,
  state in `~/.local/state/ts-NAME`. That state can't be copied between macOS
  and Linux (Tailscale rejects it); register a new node instead.

### Blueprint and map libraries

The only writable parts are `/api/blueprints` (`data/blueprints.json`) and
`/api/maps` (`data/maps/`: `index.json` plus one directory per map), both
outside `build/` so rebuilds keep them.

- Every visitor sees every entry. The server decodes each blueprint upload
  to check it is a real schematic. A map upload must be a zlib stream
  starting `MSAV`, at most 8 MB. The game loads it in its own JVM (1 GB heap, 2
  minutes, two at a time) from `build/classes/MapImport.class` built by
  `build.sh`.
- Only the browser that added an entry (it holds a delete token) or an admin
  can edit or remove it. Maps can only be removed.
- Admins are:
  - tailnet members who reach the site over the tailnet: Tailscale sets
    `Tailscale-User-Login` and strips any copy a client sends. Requests marked
    `Tailscale-Funnel-Request` are never admin.
  - the local site: a loopback request with a `localhost`, `127.0.0.1` or
    `[::1]` Host and none of `X-Forwarded-For`, `X-Forwarded-Host`,
    `X-Forwarded-Proto`, `Forwarded` or the Tailscale headers, which
    Tailscale always adds.
- Public uploads are rate limited per hour: 30 per client and 300 overall for
  blueprints, 10 and 60 for maps. Caps: 64 MB for the blueprint library,
  2000 maps and 1 GB for the map library. Clients that stall for 30 seconds
  are dropped.

## Calculator proofs (offline)

The site's blueprint export is heuristic and unproved, except for the prints
in [gen/prints](gen/prints/README.md): silicon on Serpulo up to 4.5 a second is
proved (`model/WiringFiles.bend`: the exact bytes, one copy, no better score),
up to 6 a second it is proved to keep its rate (`model/WiringFile4.bend`), and
up to 7.5 it is tested. A tiled file of several copies is a
different deployment and never called proved. These offline checks work toward
the rest.

**General backend.** `npm run test:proofs` (Bend 2.0.41 and Lean 4.34.0 on
PATH, or `BEND` set) rechecks the proofs with the independent BendTT kernel
(`--verdict`); no build needed. The
[generator law](LAWS.bend) says: given any feasible seed, an exact
feasibility decision procedure and proved cost ceilings, the generator
returns a deployment (bytes and copy count) with the least total area, and
the least construction cost at that area, among all legal deployments that
serve the request. [PROOF.bend](PROOF.bend) proves this by running the
[optimizer](Generate.bend), and [Ceiling.bend](Ceiling.bend) derives the
ceilings from a per-tile price bound. Search limits or unknown answers stop
without a result and never count as infeasibility. The tests use synthetic
rules; `model/` has the real game's rules for silicon. The site does not call
this backend: it hands out the files that were proved for it. See
[calculator-backend.md](calculator-backend.md).

**Direct silicon check.** After `MINDUSTRY_VERSION=v160.8 ./build.sh`, with a
JDK and Bend:

```sh
npm run test:optimality
node gen/verify-silicon.mjs path/to/print.msch
```

It covers one Serpulo request: 1.5 silicon/s from 1.5 coal/s and 3 sand/s,
using only silicon smelters, power nodes and (titanium) conveyors with fixed
edge ports and one grid connection. Mindustry places the print, warms up for
300 seconds and must then make 450 silicon in 300 seconds with power: a
finite trial, not a proof of perpetual operation. Bend then shows that no
rival inventory, with any routing or number of copies, beats its area or
cost: any valid print needs at least 8 tiles (smelter 4, node 1, three belts)
and 66 items (55 + 8 + 3). No other request is certified.

## Shared files

`gen/base.css` (the design system, colors only through CSS variables),
`gen/wikis.mjs` (the `/wikis/` list) and their tests
(`tests/base-css.test.mjs`, `tests/wikis.test.mjs`), and the static server
`packages/wiki-serve` with `tests/wiki-serve.test.mjs` and
`tests/helpers/wiki-serve.mjs`, are byte-identical in every wiki repo. Each
site's `gen/style.css` sets its palette in `:root`, and its `hosting/serve.conf`
and `hosting/dev-theme.css` set the server's port and dev theme.
The canonical copies live here: edit them, then run `scripts/sync-shared.sh`
to copy them to each sister checkout at `~/<name>-wiki` (`WIKIS_HOME`
overrides `~`). The tests reject hard-coded colors or a missing palette
variable, and check that every `/wikis/` page links to all the others.
