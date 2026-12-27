FINISHED

# Area floor by counting (branch claude/bend-floor)

Files: model/Floor.bend (proofs), explore/floor/FLOOR.md (argument on paper,
drawings), explore/floor/floor.py (f(k) table, checks the hand-built prints).

## Verdicts seen (bend 2.0.41, lean 4.34.0, checksums matched)
- `$BEND model/Floor.bend --verdict` -> ALL PROOFS CHECK
- `$BEND model/Runs.bend --verdict` -> ALL PROOFS CHECK (untouched)

## Public statements (model/Floor.bend)
- `floor(+k: Nat) -> Nat` = 4k + k + k + up(k, 3) + up(k, 14), i.e. 6k + ceil(k/3) + ceil(k/14).
- `bound(+w, +h, +ts: +List<Game.Tile>, +rs: +List<Role>, +k, +bodies, +coals, +sands, +sils, +nodes: +List<Nat>,
  inside, apart, roles, nb, nc, ns, no, np, body_on, body_room, coal_on, coal_room, sand_on, sand_room,
  sil_on, sil_room, node_on, node_room) -> Inv.covers(floor(k), Nat.mul(h, w))`
  inside: `{met(cells(ts), box(w, h)) == True}`; apart: `{fits(box(w, h), cells(ts)) == True}`;
  roles: `{typed(ts, rs) == True}` (one role per tile, Body only on smelters);
  n*: `{List.length(at) == k}`; *_on: `{met(asks(at, v), tally(R, rs, m, 0n)) == True}`;
  *_room: `{fits(tally(R, rs, m, 0n), asks(at, v)) == True}` with (R, m, v) = (Body, 4, 4),
  (Coal, 1, 1), (Sand, 1, 1), (Sil, 3, 1), (Power, 14, 1).
- `edge_bound(+w, +h, +ts, +rs, +k, +coals, +sands, roles, nc, ns, coal_on, coal_room, sand_on,
  sand_room, on_edge: {met(ports(ts, rs), edge(w, h)) == True}, edge_apart: {fits(edge(w, h),
  ports(ts, rs)) == True}) -> Inv.covers(Nat.add(k, k), perimeter(w, h))`, box (2+w) by (2+h),
  perimeter = 2(2+w) + 2h: so W + H >= k + 2, and k <= 254 at 128 x 128.
- Tools, also proved: `pigeon` (weighted pigeonhole on lists of marks), `area` (tiles covered
  <= w*h), `up_le` (k <= c*m implies up(k, m) <= c), `needs_fit`, `weigh_box`, `weigh_edge`.
- Instances checked by the kernel: `oven_floor`, `oven_edge` (k=1, 4x2, area 8 = floor(1)),
  `pair_floor`, `pair_edge` (k=2, 7x2, area 14 = floor(2)), `floor_values`.

## Proved / computed / best found
- Proved: the counting, from the named flow facts, for every tile list (any k, any box).
- Computed (floor.py, not in Bend): f(k) = least W*H, 2 <= W,H <= 128, meeting both bounds.
  f(k) - floor(k) <= 5 for k <= 119 (W*H must factor with W+H >= k+2); from k = 120 the edge
  bound takes over (f(128)=861 vs floor 821, f(200)=9472, f(254)=16384).
- Best found, by hand: rows of 7x2 pairs (+ the 4x2 oven for odd k), k <= 36: area 7k (even),
  7k+1 (odd). Gap to f: 0 at k=1,2; 2 at k=3; 1 at k=4; then about 8-9% (21 at k=36).
  floor ~ 6.40k vs 7k. No layout of ours for k >= 37. Nothing proved optimal except k=1,2
  (and those only as "meets the floor", given the flow facts).

## Gaps and assumptions
- The flow facts are ARGUMENTS, not derived from the tick model (Machine.bend still has the
  old ports). FLOOR.md argues each from P1-P7: an inlet reaches one smelter (one exit, coal and
  sand can't leave, smelters pass nothing on); a silicon belt is never an inlet and touches <= 3
  smelters (its front isn't one); a node powers <= 4 by touch + 10 by link. "Running" is read as
  crafting for ever; the argument also uses that an inlet whose path jams carries 0 long-run.
- The flow facts are stated as computable Booleans on concrete role/witness lists, so a print
  can be checked, but `*_room` packs "one tile serves at most m" in counting form.
- `edge_apart` and `inside`/`apart` are geometric hypotheses; `edge_apart` follows from `apart`
  but is assumed, not derived. The box need not be tight.
- Not in the floor: the outlet's edge tile (would give k <= 253), belt throughput, belts between
  inlet and smelter, the grid's link slot, laser range, height-2 silicon belts touching <= 2.
- Hand prints are checked only for the counting geometry (floor.py `check`), not simulated; the
  shared side-fed outlet in the pair carries 3 silicon/s (titanium is safe if a conveyor isn't).
- Node facts from the other agent's measurements (smelters bridge nodes; 10 links include the
  grid) only confirm the 14 cap is an upper bound; they are not used otherwise.
