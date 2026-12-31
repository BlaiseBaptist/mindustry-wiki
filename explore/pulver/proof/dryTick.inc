def pour_clean(bs: +List<Nat>, +fs: +List<G.Feed>, +parts: +List<G.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: G.Pour, +y: Yes(all_clean(bs, G.cells_of(G.work_of(acc))))) -> Yes(all_clean(bs, G.cells_of(G.work_of(G.pour(fs, parts, t, levels, acc))))):
  match bs:
    case Nil{}:
      {==}
    case Con{+b, +r}:
      +cs = {G.cells_of(G.work_of(acc)) : +List<G.Cell>}
      +ds = {G.cells_of(G.work_of(G.pour(fs, parts, t, levels, acc))) : +List<G.Cell>}
      R.and_i(KD.clean(ds, b), all_clean(r, ds), KD.pour_ok(fs, parts, t, levels, acc, b, R.and_l(KD.clean(cs, b), all_clean(r, cs), y)), pour_clean(r, fs, parts, t, levels, acc, R.and_r(KD.clean(cs, b), all_clean(r, cs), y)))

# What the inlets bring in a tick.
def pour_keeps(+fs: +List<G.Feed>, +parts: +List<G.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: G.Pour, +k: Zone, +g: Nat, +q: Yes(quiet(parts, k)), +o: Yes(off_feeds(fs, k)), +y: Yes(keeps(G.cells_of(G.work_of(acc)), k, g))) ->
    Yes(keeps(G.cells_of(G.work_of(G.pour(fs, parts, t, levels, acc))), k, g)):
  +cs = {G.cells_of(G.work_of(acc)) : +List<G.Cell>}
  +ds = {G.cells_of(G.work_of(G.pour(fs, parts, t, levels, acc))) : +List<G.Cell>}
  R.and_i(good(ds, k, g), all_clean(beside_of(k), ds), pour_good(fs, parts, t, levels, acc, k, g, R.and_l(lone(parts, k), flat(beside_of(k), parts), q), o, R.and_l(good(cs, k, g), all_clean(beside_of(k), cs), y)),
    pour_clean(beside_of(k), fs, parts, t, levels, acc, R.and_r(good(cs, k, g), all_clean(beside_of(k), cs), y)))

def ran_keeps(+parts: +List<G.Part>, +t: B.Tick, p: G.Pour, +k: Zone, +g: Nat, +q: Yes(quiet(parts, k)), +y: Yes(keeps(G.cells_of(G.work_of(p)), k, g))) -> Yes(keeps(G.cells_of(G.work_of(G.ran(parts, t, p))), k, g)):
  match p:
    case G.Pour{levels, +w}:
      run_good(Nat.mul(4n, List.length(&2, G.Part, parts)), parts, t, w, k, g, q, y)

def close_keeps(p: G.Pour, +clock: Nat, +fault: Bool, +k: Zone, +g: Nat, y: Yes(keeps(G.cells_of(G.work_of(p)), k, g))) -> Yes(keeps(state_cells(after_state(G.close(p, clock, fault))), k, g)):
  match p:
    case G.Pour{levels, G.Work{cells, done, todo, sold, wrong, lost}}:
      y

# Nothing outside the zone hands to it, no feed goes there.
def alone(m: G.Plant, +k: Zone) -> Bool:
  match m:
    case G.Plant{+parts, +feeds, gauge}:
      Bool.and(quiet(parts, k), off_feeds(feeds, k))

def tick_keeps(m: G.Plant, s: G.State, +k: Zone, +g: Nat, +lo: Yes(alone(m, k)), +y: Yes(keeps(state_cells(s), k, g))) -> Yes(keeps(state_cells(after_state(G.tick(m, s))), k, g)):
  match m s:
    case G.Plant{+parts, +feeds, gauge} G.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +t = {B.tick_of(B.later(clock), warm) : B.Tick}
      +q = {R.and_l(quiet(parts, k), off_feeds(feeds, k), lo) : Yes(quiet(parts, k))}
      +p0 = {G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}} : G.Pour}
      +p = {G.pour(feeds, parts, t, levels, p0) : G.Pour}
      close_keeps(G.ran(parts, t, p), B.later(clock), fault, k, g, ran_keeps(parts, t, p, k, g, q, pour_keeps(feeds, parts, t, levels, p0, k, g, q, R.and_r(quiet(parts, k), off_feeds(feeds, k), lo), y)))

def after_good(+m: G.Plant, r: G.After, +k: Zone, +g: Nat, y: Yes(keeps(state_cells(after_state(r)), k, g))) -> Yes(keeps(state_cells(L.live_state(G.after(m, r))), k, g)):
  match r:
    case G.After{s, sold}:
      y

# THE ZONE THAT NOTHING REACHES. Whatever the inlets bring in a tick (h), the hub
# and its two machines hold nothing afterwards, and no craft has begun there.
law step_dry:
  for m: G.Plant
  for h: S.Haul
  for +s: G.State
  for +k: Zone
  for +g: Nat
  for +lo: Yes(alone(m, k))
  for +y: Yes(keeps(state_cells(s), k, g))
  Yes(keeps(state_cells(L.after(m, h, s)), k, g))

def step_dry(m, h, s, k, g, lo, y):
  match m h:
    case G.Plant{+parts, +feeds, +gauge} S.Haul{+bs}:
      +m2 = {G.Plant{parts, L.loaded(feeds, bs), gauge} : G.Plant}
      after_good(m2, G.tick(m2, s), k, g, tick_keeps(m2, s, k, g,
        R.and_i(quiet(parts, k), off_feeds(L.loaded(feeds, bs), k), R.and_l(quiet(parts, k), off_feeds(feeds, k), lo), loaded_off(feeds, bs, k, R.and_r(quiet(parts, k), off_feeds(feeds, k), lo))), y))
