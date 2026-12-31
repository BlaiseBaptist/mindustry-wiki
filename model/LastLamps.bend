import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./LastPlan.bend as W
import ./LastPlanned.bend as V
import ./LastSorted.bend as D
import ./Machine.bend as M
import ./PortFacts.bend as PF
import ./Timing.bend as T
import ./Yield.bend as Y

# Which blocks of a print that stands to a plan have power. If as many smelters have power as the plan has, then each of them has. Written by
# explore/last/dark/lamps.py.

def Yes(b: Bool) -> Data:
  M.Yes(b)

def oven(b: B.Block) -> Bool:
  Y.is_smelter(b)

def fst(-a: Data, -b: Data, x: M.Both(a, b)) -> a:
  (p, q) = x
  p

def snd(-a: Data, -b: Data, x: M.Both(a, b)) -> b:
  (p, q) = x
  q

# The smelters with power, seen along the list of the lights.
def lamps(ts: +List<B.Tile>, +os: +List<Bool>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      Nat.add(M.ones(oven(B.block_of(t)) && PF.bhd(os)), lamps(r, PF.btl(os)))

def one_low(a: Bool, b: Bool) -> T.Le(Nat.mul(M.ones(a), M.ones(b)), M.ones(b)):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def lamps_of(+any: Bool, ts: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +os: +List<Bool>, +i: {PF.bfrom(on, k) == os : +List<Bool>}) -> T.Le(Y.lit(any, ts, k, places, on), lamps(ts, os)):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +a = {Bool.not(any && B.is_tray(places, Some{k})) : Bool}
      %PF.bool_here(on, k, os, i) : T.Le(Nat.add(Nat.mul(M.ones(a), M.ones(oven(B.block_of(t)) && B.bool_at(on, k))), Y.lit(any, r, 1n+k, places, on)), Nat.add(M.ones(oven(B.block_of(t)) && _), lamps(r, PF.btl(os))))
      A.add_le_add(Nat.mul(M.ones(a), M.ones(oven(B.block_of(t)) && B.bool_at(on, k))), M.ones(oven(B.block_of(t)) && B.bool_at(on, k)), Y.lit(any, r, 1n+k, places, on), lamps(r, PF.btl(os)), one_low(a, oven(B.block_of(t)) && B.bool_at(on, k)),
        lamps_of(any, r, 1n+k, places, on, PF.btl(os), PF.bnext(on, k, os, i)))

def oven_heavy(b: B.Block, +x: Bool, +h: Yes(Bool.not(Bool.or(PF.smelts(b), B.is_node(b))))) -> {M.ones(oven(b) && x) == 0n : Nat}:
  match b:
    case B.Smelter{}:
      Empty.absurd({M.ones(x) == 0n : Nat}, M.clash(h))
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

# Outside the print stands no smelter.
def none_out(us: +List<B.Tile>, +os: +List<Bool>, +l: Yes(PF.light(us))) -> {lamps(us, os) == 0n : Nat}:
  match us:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %Equal.sym(Nat, M.ones(oven(B.block_of(t)) && PF.bhd(os)), 0n, oven_heavy(B.block_of(t), PF.bhd(os), M.left(Bool.not(PF.heavy(t)), PF.light(r), l))) : {Nat.add(_, lamps(r, PF.btl(os))) == 0n : Nat}
      none_out(r, PF.btl(os), M.right(Bool.not(PF.heavy(t)), PF.light(r), l))

def lamps_in(ts: +List<B.Tile>, +us: +List<B.Tile>, +os: +List<Bool>, +l: Yes(PF.light(us))) -> {lamps(PF.plus(B.shift(ts), us), os) == lamps(ts, os) : Nat}:
  match ts:
    case Nil{}:
      none_out(us, os, l)
    case Con{B.Tile{+b, x, y, ro, set, to, ls}, +r}:
      %lamps_in(r, us, PF.btl(os), l) : {Nat.add(M.ones(oven(b) && PF.bhd(os)), lamps(PF.plus(B.shift(r), us), PF.btl(os))) == Nat.add(M.ones(oven(b) && PF.bhd(os)), _) : Nat}
      {==}

# ---- Along the plan ----

def smelt(s: W.Slot) -> Bool:
  match s:
    case W.Slot{b, x, y, set, to}:
      oven(b)

def linked(s: W.Slot) -> Bool:
  match s:
    case W.Slot{b, x, y, set, None{}}:
      False{}
    case W.Slot{b, x, y, set, Some{k}}:
      True{}

def ovens(plan: +List<W.Slot>) -> Nat:
  match plan:
    case Nil{}:
      0n
    case Con{s, p}:
      Nat.add(M.ones(smelt(s)), ovens(p))

def smelt_fits(s: W.Slot, t: B.Tile, +dx: Nat, +dy: Nat, +h: Yes(V.fits(s, t, dx, dy))) -> {oven(B.block_of(t)) == smelt(s) : Bool}:
  match s t:
    case W.Slot{+b, +x, +y, +set, to} B.Tile{+b2, +x2, +y2, r, +i, to2, ls}:
      Equal.cong(B.Block, Bool, z => oven(z), b2, b, V.block_true(b2, b, M.left(Nat.is_eq(V.code(b2), V.code(b)), D.same_spot(Game.Link{x2, y2}, Game.Link{Nat.add(dx, x), Nat.add(dy, y)}) && V.set_ok(set, i), h)))

def ones_and(a: Bool, b: Bool) -> T.Le(M.ones(a && b), M.ones(a)):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} b:
      {==}

def lamps_low(plan: +List<W.Slot>, ts: +List<B.Tile>, +os: +List<Bool>, +dx: Nat, +dy: Nat, +h: Yes(V.built_to(plan, ts, dx, dy))) -> T.Le(lamps(ts, os), ovens(plan)):
  match plan ts:
    case Nil{} Nil{}:
      {==}
    case Con{+s, +p} Con{+t, +r}:
      %Equal.sym(Bool, oven(B.block_of(t)), smelt(s), smelt_fits(s, t, dx, dy, M.left(V.fits(s, t, dx, dy), V.built_to(p, r, dx, dy), h))) : T.Le(Nat.add(M.ones(_ && PF.bhd(os)), lamps(r, PF.btl(os))), Nat.add(M.ones(smelt(s)), ovens(p)))
      A.add_le_add(M.ones(smelt(s) && PF.bhd(os)), M.ones(smelt(s)), lamps(r, PF.btl(os)), ovens(p), ones_and(smelt(s), PF.bhd(os)), lamps_low(p, r, PF.btl(os), dx, dy, M.right(V.fits(s, t, dx, dy), V.built_to(p, r, dx, dy), h)))
    case Nil{} Con{t, r}:
      Empty.absurd(T.Le(lamps(t <> r, os), 0n), M.clash(h))
    case Con{s, p} Nil{}:
      Empty.absurd(T.Le(0n, ovens(s <> p)), M.clash(h))

# The smelters of the plan have power.
def all_on(plan: +List<W.Slot>, +os: +List<Bool>) -> Bool:
  match plan:
    case Nil{}:
      True{}
    case Con{s, p}:
      (Bool.not(smelt(s)) || PF.bhd(os)) && all_on(p, PF.btl(os))

def no_more(n: Nat, +h: T.Le(1n+n, n)) -> Empty:
  match n:
    case 0n:
      M.clash(h)
    case 1n+k:
      no_more(k, h)

def one_on(a: Bool, b: Bool, +m: Nat, +n: Nat, +h: T.Le(Nat.add(M.ones(a), n), Nat.add(M.ones(a && b), m)), +l: T.Le(m, n)) -> M.Both(Yes(Bool.not(a) || b), T.Le(n, m)):
  match a b:
    case True{} True{}:
      ({==}, h)
    case True{} False{}:
      Empty.absurd(M.Both(Yes(False{}), T.Le(n, m)), no_more(n, A.le_trans(1n+n, m, n, h, l)))
    case False{} b:
      ({==}, h)

def all_lit(plan: +List<W.Slot>, ts: +List<B.Tile>, +os: +List<Bool>, +dx: Nat, +dy: Nat, +b: Yes(V.built_to(plan, ts, dx, dy)), +h: T.Le(ovens(plan), lamps(ts, os))) -> Yes(all_on(plan, os)):
  match plan ts:
    case Nil{} ts:
      {==}
    case Con{+s, +p} Con{+t, +r}:
      +b2 = {M.right(V.fits(s, t, dx, dy), V.built_to(p, r, dx, dy), b) : Yes(V.built_to(p, r, dx, dy))}
      +xy = {one_on(smelt(s), PF.bhd(os), lamps(r, PF.btl(os)), ovens(p), (%smelt_fits(s, t, dx, dy, M.left(V.fits(s, t, dx, dy), V.built_to(p, r, dx, dy), b)) : T.Le(Nat.add(M.ones(smelt(s)), ovens(p)), Nat.add(M.ones(_ && PF.bhd(os)), lamps(r, PF.btl(os))))
        h), lamps_low(p, r, PF.btl(os), dx, dy, b2)) : M.Both(Yes(Bool.not(smelt(s)) || PF.bhd(os)), T.Le(ovens(p), lamps(r, PF.btl(os))))}
      M.joined(Bool.not(smelt(s)) || PF.bhd(os), all_on(p, PF.btl(os)), fst(Yes(Bool.not(smelt(s)) || PF.bhd(os)), T.Le(ovens(p), lamps(r, PF.btl(os))), xy), all_lit(p, r, PF.btl(os), dx, dy, b2, snd(Yes(Bool.not(smelt(s)) || PF.bhd(os)), T.Le(ovens(p), lamps(r, PF.btl(os))), xy)))
    case Con{s, p} Nil{}:
      Empty.absurd(Yes(all_on(s <> p, os)), M.clash(b))

# ---- There is a light for each block ----

def as_long(ts: +List<B.Tile>, os: +List<Bool>) -> Bool:
  match ts os:
    case Nil{} os:
      True{}
    case Con{t, r} Con{o, s}:
      as_long(r, s)
    case Con{t, r} Nil{}:
      False{}

def long_round(ts: +List<B.Tile>, old: +List<Bool>, +k: Nat, +places: +List<B.Tile>, +on: +List<Bool>, +rs: +List<B.Row>, +h: Yes(as_long(ts, old))) -> Yes(as_long(ts, B.round(ts, old, k, places, on, rs))):
  match ts old:
    case Nil{} old:
      {==}
    case Con{t, +r} Con{o, +s}:
      long_round(r, s, 1n+k, places, on, rs, h)
    case Con{t, r} Nil{}:
      Empty.absurd(Yes(False{}), M.clash(h))

def long_spread(f: Nat, +places: +List<B.Tile>, +rs: +List<B.Row>, +on: +List<Bool>, +h: Yes(as_long(places, on))) -> Yes(as_long(places, B.spread(f, places, rs, on))):
  match f:
    case 0n:
      h
    case 1n+g:
      long_spread(g, places, rs, B.round(places, on, 0n, places, on, rs), long_round(places, on, 0n, places, on, rs, h))

def long_first(ts: +List<B.Tile>, +k: Nat, +nodes: +List<Nat>, +own: +List<Nat>, +rs: +List<B.Row>) -> Yes(as_long(ts, B.lit_first(ts, k, nodes, own, rs))):
  match ts:
    case Nil{}:
      {==}
    case Con{t, +r}:
      long_first(r, 1n+k, nodes, own, rs)

def long_power(+places: +List<B.Tile>, +nodes: +List<Nat>, +own: +List<Nat>) -> Yes(as_long(places, B.power(places, nodes, own))):
  +rs = {B.wire(places, 0n, places, B.no_rows(places)) : +List<B.Row>}
  long_spread(B.members(places), places, rs, B.lit_first(places, 0n, nodes, own, rs), long_first(places, 0n, nodes, own, rs))

# One for each slot of the plan.
def fit(plan: +List<W.Slot>, on: +List<Bool>) -> Bool:
  match plan on:
    case Nil{} on:
      True{}
    case Con{s, p} Con{b, r}:
      fit(p, r)
    case Con{s, p} Nil{}:
      False{}

def fit_from(plan: +List<W.Slot>, ts: +List<B.Tile>, on: +List<Bool>, +us: +List<B.Tile>, +dx: Nat, +dy: Nat, +b: Yes(V.built_to(plan, ts, dx, dy)), +l: Yes(as_long(PF.plus(B.shift(ts), us), on))) -> Yes(fit(plan, on)):
  match plan ts on:
    case Nil{} ts on:
      {==}
    case Con{+s, +p} Con{B.Tile{+bl, +x, +y, +ro, +set, +to, +ls}, +r} Con{o, +os}:
      fit_from(p, r, os, us, dx, dy, M.right(V.fits(s, B.Tile{bl, x, y, ro, set, to, ls}, dx, dy), V.built_to(p, r, dx, dy), b), l)
    case Con{s, p} Con{B.Tile{bl, x, y, ro, set, to, ls}, r} Nil{}:
      Empty.absurd(Yes(False{}), M.clash(l))
    case Con{s, p} Nil{} on:
      Empty.absurd(Yes(fit(s <> p, on)), M.clash(b))

# ---- The links with power ----

def value(sm: Bool, ln: Bool, o: Bool, k: Bool) -> Bool:
  match sm ln:
    case True{} ln:
      True{}
    case False{} True{}:
      k
    case False{} False{}:
      o

def left_of(sm: Bool, ln: Bool, ks: +List<Bool>) -> +List<Bool>:
  match sm ln:
    case True{} ln:
      ks
    case False{} True{}:
      PF.btl(ks)
    case False{} False{}:
      ks

# The lights on, with each smelter lit and the links lit as ks has it.
def dusk(plan: +List<W.Slot>, +on: +List<Bool>, +ks: +List<Bool>) -> +List<Bool>:
  match plan:
    case Nil{}:
      on
    case Con{+s, p}:
      value(smelt(s), linked(s), W.on_of(on), PF.bhd(ks)) <> dusk(p, W.on_more(on), left_of(smelt(s), linked(s), ks))

# The same lights, written out one by one.
def opened(plan: +List<W.Slot>, +on: +List<Bool>) -> +List<Bool>:
  match plan:
    case Nil{}:
      on
    case Con{s, p}:
      W.on_of(on) <> opened(p, W.on_more(on))

def opened_same(plan: +List<W.Slot>, on: +List<Bool>, +f: Yes(fit(plan, on))) -> {opened(plan, on) == on : +List<Bool>}:
  match plan on:
    case Nil{} on:
      {==}
    case Con{+s, +p} Con{+b, +r}:
      Equal.cong(+List<Bool>, +List<Bool>, z => b <> z, opened(p, r), r, opened_same(p, r, f))
    case Con{s, p} Nil{}:
      Empty.absurd({opened(s <> p, Nil{}) == Nil{} : +List<Bool>}, M.clash(f))

def with(sm: Bool, ln: Bool, b: Bool, ks: +List<Bool>) -> +List<Bool>:
  match sm ln:
    case True{} ln:
      ks
    case False{} True{}:
      b <> ks
    case False{} False{}:
      ks

def bits(plan: +List<W.Slot>, on: +List<Bool>) -> +List<Bool>:
  match plan on:
    case Con{+s, p} Con{b, r}:
      with(smelt(s), linked(s), b, bits(p, r))
    case _ _:
      Nil{}

def links(plan: +List<W.Slot>) -> Nat:
  match plan:
    case Nil{}:
      0n
    case Con{+s, p}:
      Nat.add(M.ones(Bool.not(smelt(s)) && linked(s)), links(p))

def dusk_step(sm: Bool, ln: Bool, b: Bool, +on: +List<Bool>, +p: +List<W.Slot>, +ks: +List<Bool>, +h: Yes(Bool.not(sm) || b), +i: {dusk(p, on, ks) == on : +List<Bool>}) ->
    {value(sm, ln, b, PF.bhd(with(sm, ln, b, ks))) <> dusk(p, on, left_of(sm, ln, with(sm, ln, b, ks))) == b <> on : +List<Bool>}:
  match sm ln b:
    case True{} ln True{}:
      %i : {True{} <> dusk(p, on, ks) == True{} <> _ : +List<Bool>}
      {==}
    case True{} ln False{}:
      Empty.absurd({True{} <> dusk(p, on, ks) == False{} <> on : +List<Bool>}, M.clash(h))
    case False{} True{} b:
      Equal.cong(+List<Bool>, +List<Bool>, z => b <> z, dusk(p, on, ks), on, i)
    case False{} False{} b:
      Equal.cong(+List<Bool>, +List<Bool>, z => b <> z, dusk(p, on, ks), on, i)

def dusk_same(plan: +List<W.Slot>, on: +List<Bool>, +f: Yes(fit(plan, on)), +a: Yes(all_on(plan, on))) -> {dusk(plan, on, bits(plan, on)) == on : +List<Bool>}:
  match plan on:
    case Nil{} on:
      {==}
    case Con{+s, +p} Con{+b, +r}:
      dusk_step(smelt(s), linked(s), b, r, p, bits(p, r), M.left(Bool.not(smelt(s)) || b, all_on(p, r), a), dusk_same(p, r, f, M.right(Bool.not(smelt(s)) || b, all_on(p, r), a)))
    case Con{s, p} Nil{}:
      Empty.absurd({dusk(s <> p, Nil{}, bits(s <> p, Nil{})) == Nil{} : +List<Bool>}, M.clash(f))

def size(ks: +List<Bool>) -> Nat:
  match ks:
    case Nil{}:
      0n
    case Con{k, r}:
      1n+size(r)

def size_step(sm: Bool, ln: Bool, b: Bool, +ks: +List<Bool>, +n: Nat, +e: {size(ks) == n : Nat}) -> {size(with(sm, ln, b, ks)) == Nat.add(M.ones(Bool.not(sm) && ln), n) : Nat}:
  match sm ln:
    case True{} ln:
      e
    case False{} True{}:
      Equal.cong(Nat, Nat, z => 1n+z, size(ks), n, e)
    case False{} False{}:
      e

def size_bits(plan: +List<W.Slot>, on: +List<Bool>, +f: Yes(fit(plan, on))) -> {size(bits(plan, on)) == links(plan) : Nat}:
  match plan on:
    case Nil{} on:
      {==}
    case Con{+s, +p} Con{+b, +r}:
      size_step(smelt(s), linked(s), b, bits(p, r), links(p), size_bits(p, r, f))
    case Con{s, p} Nil{}:
      Empty.absurd({0n == links(s <> p) : Nat}, M.clash(f))

def full(ks: +List<Bool>) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{k, r}:
      k && full(r)

def need_is(s: W.Slot) -> {W.needs(s) == (smelt(s) || linked(s)) : Bool}:
  match s:
    case W.Slot{B.Smelter{}, x, y, set, None{}}:
      {==}
    case W.Slot{B.Smelter{}, x, y, set, Some{k}}:
      {==}
    case W.Slot{B.Node{}, x, y, set, None{}}:
      {==}
    case W.Slot{B.Node{}, x, y, set, Some{k}}:
      {==}
    case W.Slot{B.Conveyor{}, x, y, set, None{}}:
      {==}
    case W.Slot{B.Conveyor{}, x, y, set, Some{k}}:
      {==}
    case W.Slot{B.Titanium{}, x, y, set, None{}}:
      {==}
    case W.Slot{B.Titanium{}, x, y, set, Some{k}}:
      {==}
    case W.Slot{B.Armored{}, x, y, set, None{}}:
      {==}
    case W.Slot{B.Armored{}, x, y, set, Some{k}}:
      {==}
    case W.Slot{B.Plastanium{}, x, y, set, None{}}:
      {==}
    case W.Slot{B.Plastanium{}, x, y, set, Some{k}}:
      {==}
    case W.Slot{B.Junction{}, x, y, set, None{}}:
      {==}
    case W.Slot{B.Junction{}, x, y, set, Some{k}}:
      {==}
    case W.Slot{B.Bridge{}, x, y, set, None{}}:
      {==}
    case W.Slot{B.Bridge{}, x, y, set, Some{k}}:
      {==}
    case W.Slot{B.Phase{}, x, y, set, None{}}:
      {==}
    case W.Slot{B.Phase{}, x, y, set, Some{k}}:
      {==}
    case W.Slot{B.Sorter{}, x, y, set, None{}}:
      {==}
    case W.Slot{B.Sorter{}, x, y, set, Some{k}}:
      {==}
    case W.Slot{B.Inverted{}, x, y, set, None{}}:
      {==}
    case W.Slot{B.Inverted{}, x, y, set, Some{k}}:
      {==}
    case W.Slot{B.Router{}, x, y, set, None{}}:
      {==}
    case W.Slot{B.Router{}, x, y, set, Some{k}}:
      {==}
    case W.Slot{B.Distributor{}, x, y, set, None{}}:
      {==}
    case W.Slot{B.Distributor{}, x, y, set, Some{k}}:
      {==}
    case W.Slot{B.Overflow{}, x, y, set, None{}}:
      {==}
    case W.Slot{B.Overflow{}, x, y, set, Some{k}}:
      {==}
    case W.Slot{B.Underflow{}, x, y, set, None{}}:
      {==}
    case W.Slot{B.Underflow{}, x, y, set, Some{k}}:
      {==}
    case W.Slot{B.Unloader{}, x, y, set, None{}}:
      {==}
    case W.Slot{B.Unloader{}, x, y, set, Some{k}}:
      {==}
    case W.Slot{B.Driver{}, x, y, set, None{}}:
      {==}
    case W.Slot{B.Driver{}, x, y, set, Some{k}}:
      {==}
    case W.Slot{B.Void{}, x, y, set, None{}}:
      {==}
    case W.Slot{B.Void{}, x, y, set, Some{k}}:
      {==}

def bright_step(sm: Bool, ln: Bool, +b: Bool, +ks: +List<Bool>, +h: Yes(Bool.not(sm) || b), +f: Yes(full(with(sm, ln, b, ks)))) -> M.Both(Yes(Bool.not(sm || ln) || b), Yes(full(ks))):
  match sm ln:
    case True{} ln:
      (h, f)
    case False{} True{}:
      (M.left(b, full(ks), f), M.right(b, full(ks), f))
    case False{} False{}:
      ({==}, f)

# With each smelter and each link lit the plan has the power it needs.
def bright_all(plan: +List<W.Slot>, on: +List<Bool>, +f: Yes(fit(plan, on)), +a: Yes(all_on(plan, on)), +l: Yes(full(bits(plan, on)))) -> Yes(V.bright(plan, on)):
  match plan on:
    case Nil{} on:
      {==}
    case Con{+s, +p} Con{+b, +r}:
      +xy = {bright_step(smelt(s), linked(s), b, bits(p, r), M.left(Bool.not(smelt(s)) || b, all_on(p, r), a), l) : M.Both(Yes(Bool.not(smelt(s) || linked(s)) || b), Yes(full(bits(p, r))))}
      %Equal.sym(Bool, W.needs(s), smelt(s) || linked(s), need_is(s)) : Yes((Bool.not(_) || b) && V.bright(p, r))
      M.joined(Bool.not(smelt(s) || linked(s)) || b, V.bright(p, r), fst(Yes(Bool.not(smelt(s) || linked(s)) || b), Yes(full(bits(p, r))), xy), bright_all(p, r, f, M.right(Bool.not(smelt(s)) || b, all_on(p, r), a), snd(Yes(Bool.not(smelt(s) || linked(s)) || b), Yes(full(bits(p, r))), xy)))
    case Con{s, p} Nil{}:
      Empty.absurd(Yes(False{}), M.clash(f))
