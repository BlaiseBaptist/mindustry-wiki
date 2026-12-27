# Vaults and graphite: report

Branch `claude/vaults-and-graphite`, from `lab/single-inlets` at `cadac1c`.

## What was built

**Vault rings.** One 3×3 vault in the middle, with unloaders on its faces. 2×2 machines (silicon
smelters or graphite presses) stand around it, and unset unloaders between machines pass raw
items on to the next ring. Phase conveyors that touch no unloader collect the product and link in
a tree to one outlet phase on the edge. Unloaders never load a vault, a bridge or a conveyor, so
the collectors carry only the product. I checked that in the game jar (`Unloader.canLoad`,
`unloadable` on Conveyor, ItemBridge and Sorter).

The arrangements are fixed templates. I found them offline with simulated annealing and checked
each one with a max-flow model that allows each unloader 9 of its 11 items/s. A link from a
collector may pass over a machine only when strict links would leave some machine without a
collector. There are 11 silicon templates (6 to 20 smelters) and 26 graphite-only templates (5
to 33 presses).

- `packages/blueprint/src/layout/vault_ring.rs` (new): the templates and `vault_ring()`, which
  places a template and sets the request's input vault on the vault.
- `packages/blueprint/src/factory/ring.rs` (new): `prefer_vault_ring()`. For a serpulo,
  unfuelled request with one silicon-smelter or graphite-press line, it tries ring copy counts
  and keeps a ring only when:
  - it passes `single_inlets` and `inlets_packed`;
  - tiles fall and `placement_score` is not worse than the finished export;
  - it can still be tiled when it needs several copies.

  It skips copy counts whose per-copy raw rate is not a multiple of 0.5/s (see "What didn't
  work").
- Hooks: `layout/mod.rs` gets one `Row::VaultRing` variant and its match arm.
  `factory.rs` calls `prefer_vault_ring` in two places: on the vaulted-module path and at the end
  of `factory_once`, after shrinking.

Only requests with an input vault use rings. Non-vault families (graphite, nx-graphite, silicon,
nx-silicon, crucible) are unchanged.

## Tiles (area × copies)

Stress suite. "before" is the starting commit, "now" is this branch, "main" is lab/ref.

| family | before | now | main | now vs before |
|---|---:|---:|---:|---:|
| stress-vault | 7,381 | 2,603 | 8,628 | −64.7% |
| stress-vault-graphite | 5,398 | 4,946 | 6,768 | −8.4% |
| stress-graphite | 4,364 | 4,364 | 5,400 | 0 |
| stress-nx-graphite | 4,356 | 4,356 | 9,141 | 0 |
| stress-silicon | 3,764 | 3,764 | 4,939 | 0 |
| stress-nx-silicon | 3,513 | 3,513 | 5,609 | 0 |
| stress-crucible | 1,822 | 1,822 | 2,098 | 0 |
| **total** | **30,598** | **25,368** | **42,583** | **−17.1%** |

The target was 15% below the group's starting total. The group is now 17.1% below it.

The matching size- requests in the `--original` suite:

| family | before | now | main |
|---|---:|---:|---:|
| size-vault-silicon | 2,273 | 1,123 | 3,664 |
| size-vault-graphite | 994 | 971 | 1,524 |
| size-graphite | 704 | 704 | 912 |
| size-nx-graphite | 704 | 704 | 1,148 |
| size-silicon | 644 | 644 | 672 |
| size-nx-silicon | 670 | 670 | 764 |
| size-silicon-crucible | 306 | 306 | 314 |
| **total** | **6,295** | **5,122 (−18.6%)** | **8,998** |

**Requests that grew:** none. No request in these families is larger than it was at the starting
commit or on main, in either suite.

**Tiled exports:** every request that still needs several copies keeps its tiled export. Three
tiled exports are gone because those requests now fit in one copy:
- stress-vault-graphite-20: 240 → 196 tiles
- size-vault-graphite-16: 200 → 182 tiles
- size-vault-silicon-16: 168 → 100 tiles

**Inlet rule:** no request breaks it now that didn't before. One stress-nx-silicon request breaks
it at the starting commit too (main has none). I did not change that request.

## Changed exports and simulation (lab/sim.sh, unchanged checks)

Stress (tiles before → now, copies now):

| request | tiles | copies |
|---|---|---:|
| stress-vault-12.5 | 150 → 90 | 1 |
| stress-vault-15 | 231 → 90 | 1 |
| stress-vault-20 | 245 → 132 | 1 |
| stress-vault-24 | 320 → 144 | 1 |
| stress-vault-30 | 390 → 169 | 1 |
| stress-vault-36 | 700 → 200 | 2 |
| stress-vault-45 | 1080 → 264 | 2 |
| stress-vault-60 | 858 → 338 | 2 |
| stress-vault-90 | 1287 → 500 | 5 |
| stress-vault-120 | 2120 → 676 | 4 |
| stress-vault-graphite-12.5 | 145 → 144 | 1 |
| stress-vault-graphite-15 | 203 → 182 | 1 |
| stress-vault-graphite-20 | 240 → 196 | 1 |
| stress-vault-graphite-30 | 450 → 364 | 2 |
| stress-vault-graphite-45 | 560 → 546 | 3 |
| stress-vault-graphite-60 | 700 → 588 | 3 |
| stress-vault-graphite-120 | 1350 → 1176 | 6 |

Sim: all 32 `stress-vault-*` and `stress-vault-graphite-*` exports PASS, tiled exports included.
That covers every changed export above and their tiled versions.

Original suite (tiles before → now):

| request | tiles |
|---|---|
| size-vault-graphite-3.5 | 65 → 63 |
| size-vault-graphite-5 | 75 → 72 |
| size-vault-graphite-16 | 200 → 182 |
| size-vault-silicon-8 | 99 → 63 |
| size-vault-silicon-9 | 99 → 63 |
| size-vault-silicon-11 | 112 → 81 |
| size-vault-silicon-12 | 168 → 81 |
| size-vault-silicon-15 | 231 → 90 |
| size-vault-silicon-16 | 168 → 100 |
| size-vault-silicon-20 | 245 → 132 |
| size-vault-silicon-24 | 320 → 144 |
| size-vault-silicon-30 | 390 → 169 |
| size-vault-silicon-32 | 441 → 200 (2 copies) |
| size-vault-silicon-32-tiled | changed |

Sim: all 14 exports in this table PASS.

## Graphite, silicon, crucible (non-vault): arithmetic, left as they are

- **graphite / nx-graphite:** presses already cover about 63% of the area, about 6.4 tiles per
  press. The densest arrangement I found with inlets and collectors is the pinwheel lattice, at
  about 5 tiles per press. Its bound is about 22% smaller, but I didn't find a version that keeps
  each item to one part-full inlet. Not done.
- **silicon / nx-silicon:** I built rings whose own vault is filled by edge phase inlets
  ("hubs"). They measured silicon 3,764 → 3,147 and nx-silicon 3,513 → 3,135. All but the
  15/s rings **failed in the game**. In the 20/s ring the vault filled to 1,000 sand and coal
  while 11 of 15 smelters sat idle. My search had counted the inlet ends as sources of both
  items, but in the game they only fill the vault. Too few unloaders touched the vault. I fixed
  the flow model but had no time to search again, so I removed the hub templates: `HUBS` is
  empty and inert. Silicon and nx-silicon exports are unchanged from the starting commit.
- **crucible:** machines cover about 47%. I made no attempt. It is the smallest family (1,822
  tiles), so the whole family is only about 6% of the group.

## What didn't work

- **Hub rings** (above): they failed sim and were removed.
- **Copy counts with irregular per-copy feeds.** stress-vault-graphite-90-tiled with 7 copies at
  12.857/s each failed by 2–3 items over the exact label. The same layout passed a 28,800 s run,
  so feeds through unloader networks settle too slowly for exact labels at such rates. Ring copy
  counts now need per-copy raw rates in multiples of 0.5/s. stress-vault-graphite-90 keeps its
  old export.

## Tests

- `cargo test --release --manifest-path packages/blueprint/Cargo.toml`: all pass, including the
  two new tests in `layout/vault_ring.rs`:
  - every template has one vault and links every machine to the outlet;
  - a 12-smelter input-vault ring passes `single_inlets` and `inlets_packed`, has no item inlets
    besides the vault, and carries the full raw feed in its one input vault.
- `npm test`: 184 pass, 13 fail. I ran the same failing files at the starting commit `cadac1c`
  (with its own WASM build), and 12 of the 13 fail there too:
  - blueprint-wasm: surge banks, T5 trees, T5 strips
  - blueprint-weavers: 2 weaver tests
  - sector-maps: 3 tests
  - map-library: 1 test
  - tech tree pages
  - affinities
  - unlock-materials

  The 13th is wiki-serve "dev mode off the default port". It passes at `cadac1c` in a clean
  worktree but fails in this checkout because it resolves the site root to `lab/site`, the folder
  lab setup made, instead of `build/site`. That comes from the lab's site folder, not from this
  change, which touches only Rust in packages/blueprint.

## Generation time

Not measured cleanly. The final measurement ran alongside four background search processes, and
the per-request timestamps in metrics.json come from parallel workers, so they can't be compared
per request. Earlier, vault-36 rose from 3.9 s to 10.6 s. I then pruned ring copy counts by
template-area bounds, which removed most of the extra work, but I haven't re-timed it on an idle
machine.

## What is left

- Search the hub rings again with the corrected flow model (inlet ends feed only the vault, and
  vault-touching unloaders must carry the whole demand). Only then try them again for
  silicon/nx-silicon.
- A pinwheel graphite arrangement that keeps the inlet rule, for graphite/nx-graphite.
- Crucible: not started.
- The pre-existing inlet-rule break in one stress-nx-silicon request.
- A clean timing run of the vault requests.

STATUS: DONE
