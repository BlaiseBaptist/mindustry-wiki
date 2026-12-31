# ---- With the blocks beside the hub ----

def keeps(+cs: +List<G.Cell>, +k: Zone, +g: Nat) -> Bool:
  Bool.and(good(cs, k, g), all_clean(beside_of(k), cs))

# What the parts must be like.
def quiet(+parts: +List<G.Part>, +k: Zone) -> Bool:
  Bool.and(lone(parts, k), flat(beside_of(k), parts))

def visit_clean(bs: +List<Nat>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +y: Yes(all_clean(bs, G.cells_of(w)))) ->
    Yes(all_clean(bs, G.cells_of(G.visit(List.get(&2, G.Cell, G.cells_of(w), i), List.get(&2, G.Part, parts, i), parts, t, i, w)))):
  match bs:
    case Nil{}:
      {==}
    case Con{+b, +r}:
      +cs = {G.cells_of(w) : +List<G.Cell>}
      +v = {G.visit(List.get(&2, G.Cell, cs, i), List.get(&2, G.Part, parts, i), parts, t, i, w) : G.Work}
      +a = {R.and_l(KD.clean(cs, b), all_clean(r, cs), y) : Yes(KD.clean(cs, b))}
      R.and_i(KD.clean(G.cells_of(v), b), all_clean(r, G.cells_of(v)), KD.visit_ok(List.get(&2, G.Cell, cs, i), List.get(&2, G.Part, parts, i), parts, t, i, w, b, KD.seen_at(cs, i, b, a), a),
        visit_clean(r, parts, t, i, w, R.and_r(KD.clean(cs, b), all_clean(r, cs), y)))

# A visit of any block.
def visit_keeps(+parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +k: Zone, +g: Nat, +q: Yes(quiet(parts, k)), +y: Yes(keeps(G.cells_of(w), k, g))) ->
    Yes(keeps(G.cells_of(G.visit(List.get(&2, G.Cell, G.cells_of(w), i), List.get(&2, G.Part, parts, i), parts, t, i, w)), k, g)):
  +cs = {G.cells_of(w) : +List<G.Cell>}
  +v = {G.visit(List.get(&2, G.Cell, cs, i), List.get(&2, G.Part, parts, i), parts, t, i, w) : G.Work}
  +lo = {R.and_l(lone(parts, k), flat(beside_of(k), parts), q) : Yes(lone(parts, k))}
  +y1 = {R.and_l(good(cs, k, g), all_clean(beside_of(k), cs), y) : Yes(good(cs, k, g))}
  +y2 = {R.and_r(good(cs, k, g), all_clean(beside_of(k), cs), y) : Yes(all_clean(beside_of(k), cs))}
  R.and_i(good(G.cells_of(v), k, g), all_clean(beside_of(k), G.cells_of(v)),
    visit_good(List.get(&2, G.Cell, cs, i), List.get(&2, G.Part, parts, i), parts, t, i, w, k, g, lo, lone_at(parts, i, k, lo), seen_at(cs, i, k, g, y1), y1, y2, R.and_r(lone(parts, k), flat(beside_of(k), parts), q)),
    visit_clean(beside_of(k), parts, t, i, w, y2))

def run_good(fuel: Nat, +parts: +List<G.Part>, +t: B.Tick, w: G.Work, +k: Zone, +g: Nat, +q: Yes(quiet(parts, k)), +y: Yes(keeps(G.cells_of(w), k, g))) -> Yes(keeps(G.cells_of(G.run(fuel, parts, t, w)), k, g)):
  match fuel w:
    case 0n G.Work{cells, done, Nil{}, sold, wrong, lost}:
      y
    case 0n G.Work{cells, done, Con{i, r}, sold, wrong, lost}:
      y
    case 1n+f G.Work{cells, done, Nil{}, sold, wrong, lost}:
      y
    case 1n+f G.Work{+cells, +done, Con{+i, +r}, +sold, +wrong, +lost}:
      +v = {G.Work{cells, done, r, sold, wrong, lost} : G.Work}
      run_good(f, parts, t, G.visit(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, v), k, g, q, visit_keeps(parts, t, i, v, k, g, q, y))

