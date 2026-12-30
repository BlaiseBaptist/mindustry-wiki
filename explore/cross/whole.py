blocks="Smelter Node Conveyor Titanium Armored Plastanium Junction Bridge Phase Sorter Inverted Router Distributor Overflow Underflow Unloader Driver Void".split()
def cases(f, ind="    "):
    return "".join(f"{ind}case B.{b}{{}}:\n{ind}  {f(b)}\n" for b in blocks)
out='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Flow.bend as W
import ./Game.bend as Game
import ./Handover.bend as H
import ./LeakLists.bend as LL
import ./LeakMate.bend as J
import ./LeakNear.bend as N
import ./LeakParts.bend as Q
import ./LeakQuiet.bend as U
import ./LeakSetup.bend as G
import ./LeakStep.bend as LS
import ./LeakVisit.bend as V
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF

# What LeakSetup asks of the whole plant and of its first state, from facts about every tile.
# The plant is C.site_parts, the luck B.Luck{Nil{}, used}: no block's neighbours change places.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# ---- Nothing hands anything to x ----

def all_safe(qs: +List<B.Tile>, +ts: +List<B.Tile>, +P: +List<B.Part>, +x: Nat) -> Bool:
  match qs:
    case Nil{}:
      True{}
    case Con{+q, r}:
      Q.safe(ts, P, x, q) && all_safe(r, ts, P, x)

def pair(+a: Bool, +b: Bool, +r: Bool, +s: Bool, h: M.Both(Yes(a), Yes(b)), g: M.Both(Yes(r), Yes(s))) -> M.Both(Yes(a && r), Yes(b && s)):
  (h1, h2) = h
  (g1, g2) = g
  (Pl.and_i(a, r, h1, g1), Pl.and_i(b, s, h2, g2))

def hidden_all(qs: +List<B.Tile>, +any: Bool, +k: Nat, +ts: +List<B.Tile>, +on: +List<Bool>, +P: +List<B.Part>, +x: Nat, +h: Yes(all_safe(qs, ts, P, x))) ->
    M.Both(Yes(U.clears(C.fulls(qs, any, k, ts, on), x, P)), Yes(V.bares(C.fulls(qs, any, k, ts, on), x))):
  match qs:
    case Nil{}:
      ({==}, {==})
    case Con{+q, +r}:
      +p = {C.full_part(any, ts, on, k, q) : B.Part}
      pair(LS.clear(True{}, Some{p}, x, P), V.bare(p, x), U.clears(C.fulls(r, any, 1n+k, ts, on), x, P), V.bares(C.fulls(r, any, 1n+k, ts, on), x),
        Q.part_safe(any, ts, on, k, P, x, q, M.left(Q.safe(ts, P, x, q), all_safe(r, ts, P, x), h)), hidden_all(r, any, 1n+k, ts, on, P, x, M.right(Q.safe(ts, P, x, q), all_safe(r, ts, P, x), h)))

def hidden(+ts: +List<B.Tile>, +on: +List<Bool>, +x: Nat, +h: Yes(all_safe(ts, ts, C.site_parts(ts, on), x))) -> U.Hidden(x, C.site_parts(ts, on)):
  +any = {B.has_tray(ts) : Bool}
  +P = {C.site_parts(ts, on) : +List<B.Part>}
  %Equal.sym(+List<B.Part>, C.site_parts(ts, on), C.fulls(ts, any, 0n, ts, on), C.fulls_are(any, ts, on)) : M.Both(Yes(U.clears(_, x, P)), Yes(V.bares(_, x)))
  hidden_all(ts, any, 0n, ts, on, P, x, h)

# ---- The first cells ----

def cell_of(+ts: +List<B.Tile>, +used: +List<B.Row>, +k: Nat, +t: B.Tile) -> B.Cell:
  B.fresh(B.block_of(t), B.rot_of(t), B.near(ts, 0n, t), B.row_at(used, k))

def cell_some(m: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +used: +List<B.Row>, +k: Nat) -> Maybe<&2, B.Cell>:
  match m:
    case None{}:
      None{}
    case Some{+t}:
      Some{cell_of(ts, used, k, t)}

def cell_get(qs: +List<B.Tile>, i: Nat, +k: Nat, +ts: +List<B.Tile>, +used: +List<B.Row>) -> {V.cell(B.cells(qs, k, ts, Nil{}, used), i) == cell_some(List.get(&2, B.Tile, qs, i), ts, used, Nat.add(i, k)) : Maybe<&2, B.Cell>}:
  match qs i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+j:
      {==}
    case Con{+q, r} 0n:
      %Equal.sym(+List<Nat>, B.row_at(Nil{}, k), Nil{}, C.row_none(k)) : {Some{B.fresh(B.block_of(q), B.rot_of(q), B.permute(_, B.near(ts, 0n, q)), B.row_at(used, k))} == Some{cell_of(ts, used, k, q)} : Maybe<&2, B.Cell>}
      {==}
    case Con{q, +r} 1n++j:
      %A.add_succ(j, k) : {V.cell(B.cells(r, 1n+k, ts, Nil{}, used), j) == cell_some(List.get(&2, B.Tile, r, j), ts, used, _) : Maybe<&2, B.Cell>}
      cell_get(r, j, {1n+k : Nat}, ts, used)

def cells_at(+ts: +List<B.Tile>, +used: +List<B.Row>, +i: Nat) -> {V.cell(B.cells(ts, 0n, ts, Nil{}, used), i) == cell_some(List.get(&2, B.Tile, ts, i), ts, used, i) : Maybe<&2, B.Cell>}:
  %A.add_zero(i) : {V.cell(B.cells(ts, 0n, ts, Nil{}, used), i) == cell_some(List.get(&2, B.Tile, ts, i), ts, used, _) : Maybe<&2, B.Cell>}
  cell_get(ts, i, 0n, ts, used)

def cell_here(+ts: +List<B.Tile>, +used: +List<B.Row>, +i: Nat, +t: B.Tile, +e: W.TileAt(ts, i, t)) -> {V.cell(B.cells(ts, 0n, ts, Nil{}, used), i) == Some{cell_of(ts, used, i, t)} : Maybe<&2, B.Cell>}:
  Equal.trans(Maybe<&2, B.Cell>, V.cell(B.cells(ts, 0n, ts, Nil{}, used), i), cell_some(List.get(&2, B.Tile, ts, i), ts, used, i), Some{cell_of(ts, used, i, t)}, cells_at(ts, used, i),
    Equal.cong(Maybe<&2, B.Tile>, Maybe<&2, B.Cell>, m => cell_some(m, ts, used, i), List.get(&2, B.Tile, ts, i), Some{t}, e))

# ---- The update order ----

def zero_two(+a: Nat, +b: Nat, +e: {a == 0n : Nat}, +f: {b == 0n : Nat}) -> {Nat.add(a, b) == 0n : Nat}:
  %Equal.sym(Nat, a, 0n, e) : {Nat.add(_, b) == 0n : Nat}
  f

def ones_no(b: Bool, +h: No(b)) -> {M.ones(b) == 0n : Nat}:
  match b:
    case True{}:
      Empty.absurd({M.ones(True{}) == 0n : Nat}, A.true_false(h))
    case False{}:
      {==}

def cons_none(b: Bool, +k: Nat, +ks: +List<Nat>, +x: Nat, +n: No(Nat.is_eq(k, x)), +h: {V.cnt(ks, x) == 0n : Nat}) -> {V.cnt(B.cons_nat(b, k, ks), x) == 0n : Nat}:
  match b:
    case True{}:
      zero_two(M.ones(Nat.is_eq(k, x)), V.cnt(ks, x), ones_no(Nat.is_eq(k, x), n), h)
    case False{}:
      h

def cons_later(b: Bool, +k: Nat, +ks: +List<Nat>, +x: Nat, +n: No(Nat.is_eq(k, x)), +h: {V.cnt(ks, x) == 1n : Nat}) -> {V.cnt(B.cons_nat(b, k, ks), x) == 1n : Nat}:
  match b:
    case True{}:
      %Equal.sym(Nat, M.ones(Nat.is_eq(k, x)), 0n, ones_no(Nat.is_eq(k, x), n)) : {Nat.add(_, V.cnt(ks, x)) == 1n : Nat}
      h
    case False{}:
      h

def order_past(qs: +List<B.Tile>, +k: Nat, +x: Nat, +h: Yes(Nat.is_lt(x, k))) -> {V.cnt(B.order(qs, k), x) == 0n : Nat}:
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      cons_none(B.updates(B.block_of(q)), k, B.order(r, 1n+k), x, N.lt_no(x, k, h, Nat.is_eq(k, x), {==}), order_past(r, 1n+k, x, A.lt_trans(x, k, 1n+k, h, A.lt_succ(k))))

def cons_here(b: Bool, +k: Nat, +ks: +List<Nat>, +y: Yes(b), +h: {V.cnt(ks, k) == 0n : Nat}) -> {V.cnt(B.cons_nat(b, k, ks), k) == 1n : Nat}:
  match b:
    case True{}:
      %Equal.sym(Bool, Nat.is_eq(k, k), True{}, M.nat_same(k)) : {Nat.add(M.ones(_), V.cnt(ks, k)) == 1n : Nat}
      %Equal.sym(Nat, V.cnt(ks, k), 0n, h) : {1n+_ == 1n : Nat}
      {==}
    case False{}:
      Empty.absurd({V.cnt(ks, k) == 1n : Nat}, M.clash(y))

def order_at(qs: +List<B.Tile>, +k: Nat, m: Nat, +t: B.Tile, +e: W.TileAt(qs, m, t), +y: Yes(B.updates(B.block_of(t)))) -> {V.cnt(B.order(qs, k), Nat.add(m, k)) == 1n : Nat}:
  match qs m:
    case Nil{} m:
      W.get_nil(m, t, {V.cnt(Nil{}, Nat.add(m, k)) == 1n : Nat}, e)
    case Con{+q, +r} 0n:
      cons_here(B.updates(B.block_of(q)), k, B.order(r, 1n+k), (%Equal.sym(B.Tile, q, t, W.tile_same(q, t, e)) : Yes(B.updates(B.block_of(_)))
        y), order_past(r, 1n+k, k, A.lt_succ(k)))
    case Con{+q, +r} 1n++j:
      cons_later(B.updates(B.block_of(q)), k, B.order(r, 1n+k), 1n+Nat.add(j, k), N.lt_no2(k, 1n+Nat.add(j, k), A.le_lt_trans(k, Nat.add(j, k), 1n+Nat.add(j, k), A.le_add_l(j, k), A.lt_succ(Nat.add(j, k))), Nat.is_eq(k, 1n+Nat.add(j, k)), {==}),
        (%A.add_succ(j, k) : {V.cnt(B.order(r, 1n+k), _) == 1n : Nat}
          order_at(r, {1n+k : Nat}, j, t, e, y)))

def order_here(+ts: +List<B.Tile>, +x: Nat, +t: B.Tile, +e: W.TileAt(ts, x, t), +y: Yes(B.updates(B.block_of(t)))) -> {V.cnt(B.order(ts, 0n), x) == 1n : Nat}:
  %A.add_zero(x) : {V.cnt(B.order(ts, 0n), _) == 1n : Nat}
  order_at(ts, 0n, x, t, e, y)

# Both: block x is updated once a tick, and starts as its block does.
def first(+ts: +List<B.Tile>, +used: +List<B.Row>, +x: Nat, +t: B.Tile, +e: W.TileAt(ts, x, t), +y: Yes(B.updates(B.block_of(t)))) -> G.First(x, cell_of(ts, used, x, t), B.cells(ts, 0n, ts, Nil{}, used), B.order(ts, 0n)):
  (cell_here(ts, used, x, t, e), order_here(ts, x, t, e, y))

# ---- The lists of the unloaders ----

def parts_strange(ws: +List<B.Way>, used: +List<Nat>, +x: Nat, +h: Yes(V.avoid(ws, x))) -> Yes(V.strange(B.partners(ws, used), x)):
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+to, +d}, +r}:
      Pl.and_i(Bool.not(Nat.is_eq(to, x)), V.strange(B.partners(r, B.P.tail0(used)), x), M.left(Bool.not(Nat.is_eq(to, x)), V.avoid(r, x), h), parts_strange(r, B.P.tail0(used), x, M.right(Bool.not(Nat.is_eq(to, x)), V.avoid(r, x), h)))

def ranks_strange(ps: +List<B.Partner>, +all: +List<B.Partner>, +x: Nat, +h: Yes(V.strange(ps, x))) -> Yes(V.strange(B.ranks.go(ps, all), x)):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +d, +u}, +r}:
      Pl.and_i(Bool.not(Nat.is_eq(to, x)), V.strange(B.ranks.go(r, all), x), M.left(Bool.not(Nat.is_eq(to, x)), V.strange(r, x), h), ranks_strange(r, all, x, M.right(Bool.not(Nat.is_eq(to, x)), V.strange(r, x), h)))

def shuns_kind(b: B.Block, +rot: Game.Rot, +it: Maybe<&2, M.Item>, +t: B.Tile, +ts: +List<B.Tile>, +j: Nat, +on: Bool, +ws: +List<B.Way>, +row: +List<Nat>, +x: Nat, +h: Yes(Bool.not(W.is_unl(b)) || V.avoid(ws, x))) ->
    Yes(Bool.not(LS.lifter(Some{B.part_of(b, rot, it, t, M.Nominal{}, ts, j, on, ws)})) || LS.shuns(Some{B.fresh(b, rot, ws, row)}, x)):
  match b:
SHUNS
def shuns_full(any: Bool, c: Bool, +p: B.Part, +d: B.Dock, +fr: Maybe<&2, Nat>, +ws: +List<B.Way>, +g: Bool, +h: Yes(Bool.not(LS.lifter(Some{p})) || g)) -> Yes(Bool.not(LS.lifter(Some{B.stacked(any && c, p, d, fr, ws)})) || g):
  match any c:
    case True{} True{}:
      {==}
    case True{} False{}:
      h
    case False{} c:
      h

# The unloader at j is one of skip, or doesn't touch x.
def shy(+q: B.Tile, +j: Nat, +ts: +List<B.Tile>, +skip: +List<Nat>, +x: Nat) -> Bool:
  J.member(skip, j) || (Bool.not(W.is_unl(B.block_of(q))) || V.avoid(B.near(ts, 0n, q), x))

def all_shy(qs: +List<B.Tile>, +j: Nat, +ts: +List<B.Tile>, +skip: +List<Nat>, +x: Nat) -> Bool:
  match qs:
    case Nil{}:
      True{}
    case Con{+q, r}:
      shy(q, j, ts, skip, x) && all_shy(r, 1n+j, ts, skip, x)

def shy_get(qs: +List<B.Tile>, m: Nat, +j: Nat, +ts: +List<B.Tile>, +skip: +List<Nat>, +x: Nat, +q: B.Tile, +e: W.TileAt(qs, m, q), +h: Yes(all_shy(qs, j, ts, skip, x))) -> Yes(shy(q, Nat.add(m, j), ts, skip, x)):
  match qs m:
    case Nil{} m:
      W.get_nil(m, q, Yes(shy(q, Nat.add(m, j), ts, skip, x)), e)
    case Con{+b, +r} 0n:
      (%W.tile_same(b, q, e) : Yes(shy(_, j, ts, skip, x))
        M.left(shy(b, j, ts, skip, x), all_shy(r, 1n+j, ts, skip, x), h))
    case Con{+b, +r} 1n++i:
      (%A.add_succ(i, j) : Yes(shy(q, _, ts, skip, x))
        shy_get(r, i, {1n+j : Nat}, ts, skip, x, q, e, M.right(shy(b, j, ts, skip, x), all_shy(r, 1n+j, ts, skip, x), h)))

def swap_or(a: Bool, b: Bool, c: Bool, d: Bool, +h: Yes(b || (a || c)), f: Yes(a || c) -> Yes(d || c)) -> Yes(d || (b || c)):
  match b d:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} d:
      f(h)
'''
nx='''
def fine_some(+any: Bool, +ts: +List<B.Tile>, +on: +List<Bool>, +used: +List<B.Row>, +p: Nat, +skip: +List<Nat>, +x: Nat, +q: B.Tile, +h: Yes(shy(q, p, ts, skip, x))) ->
    Yes(Bool.not(LS.lifter(Some{C.full_part(any, ts, on, p, q)})) || (J.member(skip, p) || LS.shuns(Some{cell_of(ts, used, p, q)}, x))):
  or_mid(J.member(skip, p), Bool.not(W.is_unl(B.block_of(q))) || V.avoid(B.near(ts, 0n, q), x), Bool.not(LS.lifter(Some{C.full_part(any, ts, on, p, q)})), LS.shuns(Some{cell_of(ts, used, p, q)}, x), h,
    +g => part_shuns(any, ts, on, used, p, x, q, shuns_kind(B.block_of(q), B.rot_of(q), B.set_of(q), q, ts, p, B.bool_at(on, p), B.near(ts, 0n, q), B.row_at(used, p), x, g)))

def fine_at(m: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +on: +List<Bool>, +used: +List<B.Row>, +p: Nat, +skip: +List<Nat>, +x: Nat, +e: {List.get(&2, B.Tile, ts, p) == m : Maybe<&2, B.Tile>}, +h: Yes(all_shy(ts, 0n, ts, skip, x))) ->
    Yes(LL.fine(p, C.site_parts(ts, on), B.cells(ts, 0n, ts, Nil{}, used), skip, x)):
  match m:
    case None{}:
      %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, C.site_parts(ts, on), p), None{}, no_part_at(ts, on, p, e)) : Yes(Bool.not(LS.lifter(_)) || (J.member(skip, p) || LS.shuns(V.cell(B.cells(ts, 0n, ts, Nil{}, used), p), x)))
      {==}
    case Some{+q}:
      %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, C.site_parts(ts, on), p), Some{C.full_part(B.has_tray(ts), ts, on, p, q)}, C.part_here(ts, on, p, q, e)) : Yes(Bool.not(LS.lifter(_)) || (J.member(skip, p) || LS.shuns(V.cell(B.cells(ts, 0n, ts, Nil{}, used), p), x)))
      %Equal.sym(Maybe<&2, B.Cell>, V.cell(B.cells(ts, 0n, ts, Nil{}, used), p), Some{cell_of(ts, used, p, q)}, cell_here(ts, used, p, q, e)) : Yes(Bool.not(LS.lifter(Some{C.full_part(B.has_tray(ts), ts, on, p, q)})) || (J.member(skip, p) || LS.shuns(_, x)))
      fine_some(B.has_tray(ts), ts, on, used, p, skip, x, q, (%A.add_zero(p) : Yes(shy(q, _, ts, skip, x))
        shy_get(ts, p, 0n, ts, skip, x, q, e, h)))

def avoids(n: Nat, +ts: +List<B.Tile>, +on: +List<Bool>, +used: +List<B.Row>, +skip: +List<Nat>, +x: Nat, +h: Yes(all_shy(ts, 0n, ts, skip, x))) -> Yes(LL.avoids(n, C.site_parts(ts, on), B.cells(ts, 0n, ts, Nil{}, used), skip, x)):
  match n:
    case 0n:
      {==}
    case 1n++p:
      Pl.and_i(LL.fine(p, C.site_parts(ts, on), B.cells(ts, 0n, ts, Nil{}, used), skip, x), LL.avoids(p, C.site_parts(ts, on), B.cells(ts, 0n, ts, Nil{}, used), skip, x), fine_at(List.get(&2, B.Tile, ts, p), ts, on, used, p, skip, x, {==}, h), avoids(p, ts, on, used, skip, x, h))
'''
mid='''def or_mid(a: Bool, -b: Bool, c: Bool, -d: Bool, +h: Yes(a || b), f: Yes(b) -> Yes(c || d)) -> Yes(c || (a || d)):
  match a c:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} c:
      f(h)

def part_shuns(any: Bool, +ts: +List<B.Tile>, +on: +List<Bool>, +used: +List<B.Row>, +p: Nat, +x: Nat, +q: B.Tile, +h: Yes(Bool.not(LS.lifter(Some{C.raw_part(ts, on, p, q)})) || LS.shuns(Some{cell_of(ts, used, p, q)}, x))) ->
    Yes(Bool.not(LS.lifter(Some{C.full_part(any, ts, on, p, q)})) || LS.shuns(Some{cell_of(ts, used, p, q)}, x)):
  match any:
    case True{}:
      shuns_full(B.stack_block(B.block_of(q)), C.raw_part(ts, on, p, q), B.dock_at(B.docks_of(B.docks(ts, Nil{})), Some{p}), C.ahead_of(ts, q), B.near(ts, 0n, q), LS.shuns(Some{cell_of(ts, used, p, q)}, x), h)
    case False{}:
      h

def fulls_none(qs: +List<B.Tile>, p: Nat, +any: Bool, +k: Nat, +ts: +List<B.Tile>, +on: +List<Bool>, +e: {List.get(&2, B.Tile, qs, p) == None{} : Maybe<&2, B.Tile>}) -> {List.get(&2, B.Part, C.fulls(qs, any, k, ts, on), p) == None{} : Maybe<&2, B.Part>}:
  match qs p:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+j:
      {==}
    case Con{+q, r} 0n:
      Empty.absurd({Some{C.full_part(any, ts, on, k, q)} == None{} : Maybe<&2, B.Part>}, C.no_some(q, Equal.sym(Maybe<&2, B.Tile>, Some{q}, None{}, e)))
    case Con{q, r} 1n+j:
      fulls_none(r, j, any, 1n+k, ts, on, e)

def no_part_at(+ts: +List<B.Tile>, +on: +List<Bool>, +p: Nat, +e: {List.get(&2, B.Tile, ts, p) == None{} : Maybe<&2, B.Tile>}) -> {List.get(&2, B.Part, C.site_parts(ts, on), p) == None{} : Maybe<&2, B.Part>}:
  %Equal.sym(+List<B.Part>, C.site_parts(ts, on), C.fulls(ts, B.has_tray(ts), 0n, ts, on), C.fulls_are(B.has_tray(ts), ts, on)) : {List.get(&2, B.Part, _, p) == None{} : Maybe<&2, B.Part>}
  fulls_none(ts, p, B.has_tray(ts), 0n, ts, on, e)
'''
out=out[:out.index("def swap_or(")]+mid+nx
out=out.replace("def shuns_full(any: Bool, c: Bool,","def shuns_full(c: Bool,").replace("B.stacked(any && c,","B.stacked(c,").replace('''  match any c:
    case True{} True{}:
      {==}
    case True{} False{}:
      h
    case False{} c:
      h
''','''  match c:
    case True{}:
      {==}
    case False{}:
      h
''')
out=out.replace("SHUNS",cases(lambda b:"ranks_strange(B.partners(ws, row), B.partners(ws, row), x, parts_strange(ws, row, x, h))" if b=="Unloader" else "{==}"))
out=out.replace("B.P.tail0","P.tail0").replace("import ./PortFacts.bend as PF\n","import ./PortFacts.bend as PF\nimport ./Ports.bend as P\n",1)
open("model/LeakWhole.bend","w").write(out)
