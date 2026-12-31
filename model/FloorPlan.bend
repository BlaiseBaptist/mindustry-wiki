import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorFine.bend as FF
import ./FloorHeft.bend as H
import ./FloorKind.bend as KD
import ./FloorMade.bend as D
import ./FloorRoom.bend as R
import ./FloorShape.bend as Sh
import ./FloorStir.bend as ST
import ./FloorSums.bend as U
import ./FloorTouch.bend as T
import ./FloorWork.bend as W
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M

# PLANS: what one visit may change, as rules (FloorStir) made from the cells before
# it. A plan says for each place which rule to make (snap); what the rules ask of the
# print hangs on the plan only (snaps_look).

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

def Two(A: Data, B: Data) -> Data:
  M.Both(A, B)

# Own: this rule. Weigh: counts as much as before or more. Keep: no machine, stays as it is.
# Idle: a machine of kind m that stays as it is.
# Cook: a machine that neither goes on nor gives or gets the product. Face: a block
# that takes and gives nothing on that side.
type Role is Data:
  Own{r: ST.Rule}
  Weigh{}
  Keep{}
  Idle{m: G.Maker}
  Cook{}
  Face{d: Maybe<&2, Game.Rot>}

def snap(+k: FF.Orb, a: Role, c: G.Cell) -> ST.Rule:
  match a c:
    case Own{r} c:
      r
    case Weigh{} +c:
      ST.Heavy{k, H.heft(k, c)}
    case Keep{} c:
      ST.Same{c}
    case Idle{m} c:
      ST.Same{c}
    case Cook{} G.Craft{m, held, p, turn}:
      ST.Fresh{p, G.nth0(held, D.goal(k)), False{}, False{}}
    case Cook{} G.Belt{+load, +low, +nap}:
      ST.Dead{G.Belt{load, low, nap}}
    case Cook{} G.Held{+it, +fr, +gt, +ag, +ts}:
      ST.Dead{G.Held{it, fr, gt, ag, ts}}
    case Cook{} G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      ST.Dead{G.Lanes{sn, e1, n1, w1, s1}}
    case Cook{} G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      ST.Dead{G.Stock{hd, tk, tn, bf, ct, hh}}
    case Cook{} G.Flips{+e1, +n1, +w1, +s1}:
      ST.Dead{G.Flips{e1, n1, w1, s1}}
    case Cook{} G.Lift{+tm, +ls, +pp}:
      ST.Dead{G.Lift{tm, ls, pp}}
    case Cook{} G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      ST.Dead{G.Tray{ls, ct, fl, cl, wm, tn}}
    case Cook{} G.Still{}:
      ST.Dead{G.Still{}}
    case Face{d} c:
      ST.Wall{d, c}

def snaps(+k: FF.Orb, ks: +List<Role>, cs: +List<G.Cell>) -> +List<ST.Rule>:
  match ks cs:
    case Con{a, r} Con{c, s}:
      snap(k, a, c) <> snaps(k, r, s)
    case _ _:
      Nil{}

def look(a: Role) -> ST.Rule:
  match a:
    case Own{r}:
      Sh.shape(r)
    case Weigh{}:
      ST.Heavy{FF.Orb{0n, 0n, 0n, 0}, 0n}
    case Keep{}:
      ST.Same{G.Still{}}
    case Idle{m}:
      ST.Same{G.Craft{m, Nil{}, 0, 0n}}
    case Cook{}:
      ST.Dead{G.Still{}}
    case Face{d}:
      ST.Wall{d, G.Still{}}

def looks(ks: +List<Role>) -> +List<ST.Rule>:
  match ks:
    case Nil{}:
      Nil{}
    case Con{a, r}:
      look(a) <> looks(r)

# What a plan asks of a cell before the visit.
def cooks(c: G.Cell, +e: ST.Env) -> Bool:
  match c:
    case G.Craft{+m, held, p, turn}:
      ST.good_maker(m, e)
    case o:
      True{}

def Ready1(a: Role, +c: G.Cell, +e: ST.Env) -> Data:
  match a:
    case Own{+r}:
      Yes(ST.pure(c, e, r))
    case Cook{}:
      Yes(cooks(c, e))
    case Face{d}:
      Yes(ST.is_dull(c))
    case Weigh{}:
      Unit
    case Keep{}:
      Yes(ST.is_dull(c))
    case Idle{m}:
      {Sh.blank(c) == G.Craft{m, Nil{}, 0, 0n} : G.Cell}

def Ready(ks: +List<Role>, cs: +List<G.Cell>, +e: ST.Env) -> Data:
  match ks cs:
    case Nil{} Nil{}:
      Unit
    case Nil{} Con{c, s}:
      Yes(False{})
    case Con{a, r} Nil{}:
      Yes(False{})
    case Con{a, r} Con{+c, s}:
      Two(Ready1(a, c, e), Ready(r, s, e))

# The rules given by name are such as a visited block may have.
def steady(r: ST.Rule) -> Bool:
  match r:
    case ST.Fresh{p, n, a, b}:
      False{}
    case ST.Wall{d, w}:
      False{}
    case o:
      True{}

def calm(ks: +List<Role>) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{Own{+r}, q}:
      Bool.and(Bool.and(ST.calm(r), steady(r)), calm(q))
    case Con{Weigh{}, q}:
      calm(q)
    case Con{Keep{}, q}:
      calm(q)
    case Con{Idle{m}, q}:
      calm(q)
    case Con{Cook{}, q}:
      calm(q)
    case Con{Face{d}, q}:
      calm(q)

def blank_dull(c: G.Cell, y: Yes(ST.is_dull(c))) -> {Sh.blank(c) == G.Still{} : G.Cell}:
  match c:
    case G.Craft{+m, +held, +p, +turn}:
      Empty.absurd({G.Craft{m, Nil{}, 0, 0n} == G.Still{} : G.Cell}, M.clash(y))
    case G.Belt{+load, +low, +nap}:
      {==}
    case G.Held{+it, +fr, +gt, +ag, +ts}:
      {==}
    case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      {==}
    case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      {==}
    case G.Flips{+e1, +n1, +w1, +s1}:
      {==}
    case G.Lift{+tm, +ls, +pp}:
      {==}
    case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      {==}
    case G.Still{}:
      {==}

def snap_look(+k: FF.Orb, a: Role, c: G.Cell, +e: ST.Env, y: Ready1(a, c, e)) -> {Sh.shape(snap(k, a, c)) == look(a) : ST.Rule}:
  match a c:
    case Own{r} c:
      {==}
    case Weigh{} c:
      {==}
    case Keep{} +c:
      Equal.cong(G.Cell, ST.Rule, z => ST.Same{z}, Sh.blank(c), G.Still{}, blank_dull(c, y))
    case Idle{+m} +c:
      Equal.cong(G.Cell, ST.Rule, z => ST.Same{z}, Sh.blank(c), G.Craft{m, Nil{}, 0, 0n}, y)
    case Cook{} G.Craft{m, held, p, turn}:
      {==}
    case Cook{} G.Belt{+load, +low, +nap}:
      {==}
    case Cook{} G.Held{+it, +fr, +gt, +ag, +ts}:
      {==}
    case Cook{} G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      {==}
    case Cook{} G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      {==}
    case Cook{} G.Flips{+e1, +n1, +w1, +s1}:
      {==}
    case Cook{} G.Lift{+tm, +ls, +pp}:
      {==}
    case Cook{} G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      {==}
    case Cook{} G.Still{}:
      {==}
    case Face{d} c:
      {==}

def snaps_look(+k: FF.Orb, ks: +List<Role>, cs: +List<G.Cell>, +e: ST.Env, y: Ready(ks, cs, e)) -> {Sh.shapes(snaps(k, ks, cs)) == looks(ks) : +List<ST.Rule>}:
  match ks cs:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{c, s}:
      {==}
    case Con{+a, +r} Nil{}:
      Empty.absurd({Nil{} == look(a) <> looks(r) : +List<ST.Rule>}, M.clash(y))
    case Con{+a, +r} Con{+c, +s}:
      (+y1, +y2) = y
      %snap_look(k, a, c, e, y1) : {Sh.shapes(snaps(k, a <> r, c <> s)) == _ <> looks(r) : +List<ST.Rule>}
      Equal.cong(+List<ST.Rule>, +List<ST.Rule>, z => Sh.shape(snap(k, a, c)) <> z, Sh.shapes(snaps(k, r, s)), looks(r), snaps_look(k, r, s, e, y2))

# ---- From the cells before, the rules hold; and after ----

def calm_head(a: Role, +q: +List<Role>, y: Yes(calm(a <> q))) -> Yes(calm([a])):
  match a:
    case Own{+r}:
      R.and_i(Bool.and(ST.calm(r), steady(r)), True{}, R.and_l(Bool.and(ST.calm(r), steady(r)), calm(q), y), {==})
    case Weigh{}:
      {==}
    case Keep{}:
      {==}
    case Idle{m}:
      {==}
    case Cook{}:
      {==}
    case Face{d}:
      {==}

def calm_tail(a: Role, +q: +List<Role>, y: Yes(calm(a <> q))) -> Yes(calm(q)):
  match a:
    case Own{+r}:
      R.and_r(Bool.and(ST.calm(r), steady(r)), calm(q), y)
    case Weigh{}:
      y
    case Keep{}:
      y
    case Idle{m}:
      y
    case Cook{}:
      y
    case Face{d}:
      y

# A machine is as it is.
def begin_cook(+k: FF.Orb, +m: G.Maker, +held: +List<Nat>, +q: U32, +turn: Nat, e: ST.Env, gk: {ST.goal(e) == D.goal(k) : Nat}, y: Yes(ST.good_maker(m, Sh.flat(e)))) -> Yes(ST.fresh(G.Craft{m, held, q, turn}, e, q, G.nth0(held, D.goal(k)), False{}, False{})):
  match e:
    case ST.Env{rs, +gl, g, x, y0, +m2, ho}:
      R.and_i(Bool.and(L.same_maker(m, m2), Bool.and(Nat.is_eq(G.makes_of(m), gl), Bool.not(G.needed(G.nth0(G.needs_of(m), gl))))), Bool.and(Bool.and(U32.is_eq(q, q), Nat.is_eq(G.nth0(held, gl), G.nth0(held, D.goal(k)))), True{}), y,
        R.and_i(Bool.and(U32.is_eq(q, q), Nat.is_eq(G.nth0(held, gl), G.nth0(held, D.goal(k)))), True{},
          R.and_i(U32.is_eq(q, q), Nat.is_eq(G.nth0(held, gl), G.nth0(held, D.goal(k))), M.u32_same(q), (%gk : Yes(Nat.is_eq(G.nth0(held, gl), G.nth0(held, _))); A.is_eq_refl(G.nth0(held, gl)))), {==}))

def begin1(+k: FF.Orb, a: Role, c: G.Cell, +e: ST.Env, +cl: Yes(calm([a])), +p: Yes(Sh.all_plain(ST.rules(e))), +gk: {ST.goal(e) == D.goal(k) : Nat}, y: Ready1(a, c, Sh.flat(e))) -> ST.Fits(snap(k, a, c), c, e):
  match a c:
    case Own{+r} +c:
      ST.to_fits(r, c, e, R.and_l(ST.calm(r), steady(r), R.and_l(Bool.and(ST.calm(r), steady(r)), True{}, cl)), Sh.of_shape(c, e, r, p, y))
    case Weigh{} +c:
      A.le_refl(H.heft(k, c))
    case Keep{} c:
      {==}
    case Idle{m} c:
      {==}
    case Cook{} G.Craft{+m, +held, +q, +turn}:
      begin_cook(k, m, held, q, turn, e, gk, y)
    case Cook{} G.Belt{+load, +low, +nap}:
      ({==}, {==})
    case Cook{} G.Held{+it, +fr, +gt, +ag, +ts}:
      ({==}, {==})
    case Cook{} G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      ({==}, {==})
    case Cook{} G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      ({==}, {==})
    case Cook{} G.Flips{+e1, +n1, +w1, +s1}:
      ({==}, {==})
    case Cook{} G.Lift{+tm, +ls, +pp}:
      ({==}, {==})
    case Cook{} G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      ({==}, {==})
    case Cook{} G.Still{}:
      ({==}, {==})
    case Face{d} c:
      {==}

def begin(+k: FF.Orb, ks: +List<Role>, cs: +List<G.Cell>, +e: ST.Env, +cl: Yes(calm(ks)), +p: Yes(Sh.all_plain(ST.rules(e))), +gk: {ST.goal(e) == D.goal(k) : Nat}, y: Ready(ks, cs, Sh.flat(e))) -> ST.Holds(cs, snaps(k, ks, cs), e):
  match ks cs:
    case Nil{} Nil{}:
      Unit{}
    case Nil{} Con{+c, +s}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case Con{+a, +r} Nil{}:
      Empty.absurd(Unit, M.clash(y))
    case Con{+a, +r} Con{+c, +s}:
      (+y1, +y2) = y
      (begin1(k, a, c, e, calm_head(a, r, cl), p, gk, y1), begin(k, r, s, e, calm_tail(a, r, cl), p, gk, y2))

# ---- What a rule tells of a machine ----

def fresh_good(c: G.Cell, e: ST.Env, +p: U32, +n: Nat, y: Yes(ST.fresh(c, e, p, n, False{}, False{}))) -> Yes(cooks(c, e)):
  match c e:
    case G.Craft{+m, +held, +q, +turn} ST.Env{rs, +gl, g, x, y0, +m2, ho}:
      R.and_l(Bool.and(L.same_maker(m, m2), Bool.and(Nat.is_eq(G.makes_of(m), gl), Bool.not(G.needed(G.nth0(G.needs_of(m), gl))))), Bool.and(Bool.and(U32.is_eq(q, p), Nat.is_eq(G.nth0(held, gl), n)), True{}), y)
    case G.Belt{+load, +low, +nap} e:
      {==}
    case G.Held{+it, +fr, +gt, +ag, +ts} e:
      {==}
    case G.Lanes{+sn, +e1, +n1, +w1, +s1} e:
      {==}
    case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} e:
      {==}
    case G.Flips{+e1, +n1, +w1, +s1} e:
      {==}
    case G.Lift{+tm, +ls, +pp} e:
      {==}
    case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} e:
      {==}
    case G.Still{} e:
      {==}

def fresh_not(c: G.Cell, e: ST.Env, +p: U32, +n: Nat, +b: Yes(ST.is_dull(c)), y: Yes(ST.fresh(c, e, p, n, False{}, False{}))) -> Empty:
  match c e:
    case G.Craft{m, held, q, turn} e:
      M.clash(b)
    case G.Belt{+load, +low, +nap} ST.Env{rs, gl, g, x, y0, m2, ho}:
      M.clash(y)
    case G.Held{+it, +fr, +gt, +ag, +ts} ST.Env{rs, gl, g, x, y0, m2, ho}:
      M.clash(y)
    case G.Lanes{+sn, +e1, +n1, +w1, +s1} ST.Env{rs, gl, g, x, y0, m2, ho}:
      M.clash(y)
    case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} ST.Env{rs, gl, g, x, y0, m2, ho}:
      M.clash(y)
    case G.Flips{+e1, +n1, +w1, +s1} ST.Env{rs, gl, g, x, y0, m2, ho}:
      M.clash(y)
    case G.Lift{+tm, +ls, +pp} ST.Env{rs, gl, g, x, y0, m2, ho}:
      M.clash(y)
    case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} ST.Env{rs, gl, g, x, y0, m2, ho}:
      M.clash(y)
    case G.Still{} ST.Env{rs, gl, g, x, y0, m2, ho}:
      M.clash(y)

def pure_good(c: G.Cell, +e: ST.Env, +r: ST.Rule, y: Yes(ST.pure(c, e, r))) -> Yes(cooks(c, e)):
  match c:
    case G.Craft{+m, +held, +q, +turn}:
      R.and_l(ST.good_maker(m, e), ST.none_of(held, e, r), y)
    case G.Belt{+load, +low, +nap}:
      {==}
    case G.Held{+it, +fr, +gt, +ag, +ts}:
      {==}
    case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      {==}
    case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      {==}
    case G.Flips{+e1, +n1, +w1, +s1}:
      {==}
    case G.Lift{+tm, +ls, +pp}:
      {==}
    case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      {==}
    case G.Still{}:
      {==}

def cooks_shape(c: G.Cell, +e: ST.Env) -> {cooks(c, Sh.flat(e)) == cooks(c, e) : Bool}:
  match c:
    case G.Craft{+m, held, q, turn}:
      Sh.good_flat(m, e)
    case G.Belt{+load, +low, +nap}:
      {==}
    case G.Held{+it, +fr, +gt, +ag, +ts}:
      {==}
    case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      {==}
    case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      {==}
    case G.Flips{+e1, +n1, +w1, +s1}:
      {==}
    case G.Lift{+tm, +ls, +pp}:
      {==}
    case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      {==}
    case G.Still{}:
      {==}

def to_cooks(+c: G.Cell, +e: ST.Env, +y: Yes(cooks(c, e))) -> Yes(cooks(c, Sh.flat(e))):
  %Equal.sym(Bool, cooks(c, Sh.flat(e)), cooks(c, e), cooks_shape(c, e)) : Yes(_)
  y

# ---- After the visit ----

# Plan b was used; plan a is still ready.
def goes(a: Role, b: Role) -> Bool:
  match a b:
    case Weigh{} b:
      True{}
    case Keep{} Keep{}:
      True{}
    case Keep{} Face{d}:
      True{}
    case Idle{m} Idle{m2}:
      True{}
    case Own{r} Keep{}:
      True{}
    case Own{r} Idle{m}:
      True{}
    case Own{r} Face{d}:
      True{}
    case Own{+r} Cook{}:
      Bool.not(ST.strict(r))
    case Cook{} Keep{}:
      True{}
    case Cook{} Idle{m}:
      True{}
    case Cook{} Face{d}:
      True{}
    case Cook{} Cook{}:
      True{}
    case Cook{} Own{+r}:
      Bool.and(ST.calm(r), steady(r))
    case Face{d} Keep{}:
      True{}
    case Face{d} Face{d2}:
      True{}
    case _ _:
      False{}

def all_go(ks: +List<Role>, qs: +List<Role>) -> Bool:
  match ks qs:
    case Con{a, r} Con{b, s}:
      Bool.and(goes(a, b), all_go(r, s))
    case Nil{} Nil{}:
      True{}
    case _ _:
      False{}

# Two rules' worlds with the same maker, goal and item.
def Alike(+e: ST.Env, +f: ST.Env) -> Data:
  Two({ST.goal(e) == ST.goal(f) : Nat}, Two({ST.bad(e) == ST.bad(f) : Nat}, {ST.maker(e) == ST.maker(f) : G.Maker}))

def alike_good(+m: G.Maker, +e: ST.Env, +f: ST.Env, z: Alike(e, f)) -> {ST.good_maker(m, e) == ST.good_maker(m, f) : Bool}:
  (gl, rest) = z
  (bd, mk) = rest
  %mk : {ST.good_maker(m, e) == Bool.and(L.same_maker(m, _), Bool.and(Nat.is_eq(G.makes_of(m), ST.goal(f)), Bool.not(G.needed(G.nth0(G.needs_of(m), ST.goal(f)))))) : Bool}
  %gl : {ST.good_maker(m, e) == Bool.and(L.same_maker(m, ST.maker(e)), Bool.and(Nat.is_eq(G.makes_of(m), _), Bool.not(G.needed(G.nth0(G.needs_of(m), _))))) : Bool}
  {==}

def cooks_alike(c: G.Cell, +e: ST.Env, +f: ST.Env, z: Alike(e, f)) -> {cooks(c, e) == cooks(c, f) : Bool}:
  match c:
    case G.Craft{+m, held, q, turn}:
      alike_good(m, e, f, z)
    case G.Belt{+load, +low, +nap}:
      {==}
    case G.Held{+it, +fr, +gt, +ag, +ts}:
      {==}
    case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      {==}
    case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      {==}
    case G.Flips{+e1, +n1, +w1, +s1}:
      {==}
    case G.Lift{+tm, +ls, +pp}:
      {==}
    case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      {==}
    case G.Still{}:
      {==}

def cook_after(+c: G.Cell, +e: ST.Env, +f: ST.Env, +z: Alike(e, f), y: Yes(cooks(c, e))) -> Yes(cooks(c, f)):
  %cooks_alike(c, e, f, z) : Yes(_)
  y

def own_after(d: G.Cell, +p: U32, +n: Nat, +e: ST.Env, +f: ST.Env, +r: ST.Rule, +z: Alike(e, f), +s: Yes(Bool.not(ST.strict(r))), +y: Yes(ST.fresh(d, e, p, n, False{}, False{}))) -> Yes(ST.pure(d, f, r)):
  match d:
    case G.Craft{+m, +held, +q, +turn}:
      R.and_i(ST.good_maker(m, f), ST.none_of(held, f, r), cook_after(G.Craft{m, held, q, turn}, e, f, z, fresh_good(G.Craft{m, held, q, turn}, e, p, n, y)), T.or_l(Bool.not(ST.strict(r)), ST.zero_at(held, ST.bad(f)), s))
    case G.Belt{+load, +low, +nap}:
      Empty.absurd(Yes(ST.pure(G.Belt{load, low, nap}, f, r)), fresh_not(G.Belt{load, low, nap}, e, p, n, {==}, y))
    case G.Held{+it, +fr, +gt, +ag, +ts}:
      Empty.absurd(Yes(ST.pure(G.Held{it, fr, gt, ag, ts}, f, r)), fresh_not(G.Held{it, fr, gt, ag, ts}, e, p, n, {==}, y))
    case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      Empty.absurd(Yes(ST.pure(G.Lanes{sn, e1, n1, w1, s1}, f, r)), fresh_not(G.Lanes{sn, e1, n1, w1, s1}, e, p, n, {==}, y))
    case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      Empty.absurd(Yes(ST.pure(G.Stock{hd, tk, tn, bf, ct, hh}, f, r)), fresh_not(G.Stock{hd, tk, tn, bf, ct, hh}, e, p, n, {==}, y))
    case G.Flips{+e1, +n1, +w1, +s1}:
      Empty.absurd(Yes(ST.pure(G.Flips{e1, n1, w1, s1}, f, r)), fresh_not(G.Flips{e1, n1, w1, s1}, e, p, n, {==}, y))
    case G.Lift{+tm, +ls, +pp}:
      Empty.absurd(Yes(ST.pure(G.Lift{tm, ls, pp}, f, r)), fresh_not(G.Lift{tm, ls, pp}, e, p, n, {==}, y))
    case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      Empty.absurd(Yes(ST.pure(G.Tray{ls, ct, fl, cl, wm, tn}, f, r)), fresh_not(G.Tray{ls, ct, fl, cl, wm, tn}, e, p, n, {==}, y))
    case G.Still{}:
      Empty.absurd(Yes(ST.pure(G.Still{}, f, r)), fresh_not(G.Still{}, e, p, n, {==}, y))

def after1(+k: FF.Orb, a: Role, b: Role, c: G.Cell, +d: G.Cell, +e: ST.Env, +f: ST.Env, +z: Alike(e, f), +g: Yes(goes(a, b)), y: Ready1(a, c, f), h: ST.Fits(snap(k, b, c), d, e)) -> Ready1(a, d, f):
  match a b c:
    case Weigh{} b c:
      Unit{}
    case Keep{} Keep{} +c:
      %Equal.sym(G.Cell, d, c, h) : Yes(ST.is_dull(_))
      y
    case Keep{} Face{+w} +c:
      %Equal.sym(G.Cell, d, c, h) : Yes(ST.is_dull(_))
      y
    case Keep{} Idle{+m} +c:
      Empty.absurd(Yes(ST.is_dull(d)), M.clash(g))
    case Keep{} Cook{} +c:
      Empty.absurd(Yes(ST.is_dull(d)), M.clash(g))
    case Keep{} Own{+s} +c:
      Empty.absurd(Yes(ST.is_dull(d)), M.clash(g))
    case Keep{} Weigh{} +c:
      Empty.absurd(Yes(ST.is_dull(d)), M.clash(g))
    case Idle{+m} Idle{+m2} +c:
      %Equal.sym(G.Cell, d, c, h) : {Sh.blank(_) == G.Craft{m, Nil{}, 0, 0n} : G.Cell}
      y
    case Idle{+m} Keep{} +c:
      Empty.absurd({Sh.blank(d) == G.Craft{m, Nil{}, 0, 0n} : G.Cell}, M.clash(g))
    case Idle{+m} Face{+w} +c:
      Empty.absurd({Sh.blank(d) == G.Craft{m, Nil{}, 0, 0n} : G.Cell}, M.clash(g))
    case Idle{+m} Cook{} +c:
      Empty.absurd({Sh.blank(d) == G.Craft{m, Nil{}, 0, 0n} : G.Cell}, M.clash(g))
    case Idle{+m} Own{+s} +c:
      Empty.absurd({Sh.blank(d) == G.Craft{m, Nil{}, 0, 0n} : G.Cell}, M.clash(g))
    case Idle{+m} Weigh{} +c:
      Empty.absurd({Sh.blank(d) == G.Craft{m, Nil{}, 0, 0n} : G.Cell}, M.clash(g))
    case Own{+r} Keep{} +c:
      %Equal.sym(G.Cell, d, c, h) : Yes(ST.pure(_, f, r))
      y
    case Own{+r} Idle{+m} +c:
      %Equal.sym(G.Cell, d, c, h) : Yes(ST.pure(_, f, r))
      y
    case Own{+r} Face{+w} +c:
      %Equal.sym(G.Cell, d, c, h) : Yes(ST.pure(_, f, r))
      y
    case Own{+r} Cook{} G.Craft{+m, +held, +q, +turn}:
      own_after(d, q, G.nth0(held, D.goal(k)), e, f, r, z, g, h)
    case Own{+r} Cook{} G.Belt{+load, +low, +nap}:
      (u, v) = h
      %Equal.sym(G.Cell, d, G.Belt{load, low, nap}, u) : Yes(ST.pure(_, f, r))
      y
    case Own{+r} Cook{} G.Held{+it, +fr, +gt, +ag, +ts}:
      (u, v) = h
      %Equal.sym(G.Cell, d, G.Held{it, fr, gt, ag, ts}, u) : Yes(ST.pure(_, f, r))
      y
    case Own{+r} Cook{} G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      (u, v) = h
      %Equal.sym(G.Cell, d, G.Lanes{sn, e1, n1, w1, s1}, u) : Yes(ST.pure(_, f, r))
      y
    case Own{+r} Cook{} G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      (u, v) = h
      %Equal.sym(G.Cell, d, G.Stock{hd, tk, tn, bf, ct, hh}, u) : Yes(ST.pure(_, f, r))
      y
    case Own{+r} Cook{} G.Flips{+e1, +n1, +w1, +s1}:
      (u, v) = h
      %Equal.sym(G.Cell, d, G.Flips{e1, n1, w1, s1}, u) : Yes(ST.pure(_, f, r))
      y
    case Own{+r} Cook{} G.Lift{+tm, +ls, +pp}:
      (u, v) = h
      %Equal.sym(G.Cell, d, G.Lift{tm, ls, pp}, u) : Yes(ST.pure(_, f, r))
      y
    case Own{+r} Cook{} G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      (u, v) = h
      %Equal.sym(G.Cell, d, G.Tray{ls, ct, fl, cl, wm, tn}, u) : Yes(ST.pure(_, f, r))
      y
    case Own{+r} Cook{} G.Still{}:
      (u, v) = h
      %Equal.sym(G.Cell, d, G.Still{}, u) : Yes(ST.pure(_, f, r))
      y
    case Own{+r} Own{+s} +c:
      Empty.absurd(Yes(ST.pure(d, f, r)), M.clash(g))
    case Own{+r} Weigh{} +c:
      Empty.absurd(Yes(ST.pure(d, f, r)), M.clash(g))
    case Cook{} Keep{} +c:
      %Equal.sym(G.Cell, d, c, h) : Yes(cooks(_, f))
      y
    case Cook{} Idle{+m} +c:
      %Equal.sym(G.Cell, d, c, h) : Yes(cooks(_, f))
      y
    case Cook{} Face{+w} +c:
      %Equal.sym(G.Cell, d, c, h) : Yes(cooks(_, f))
      y
    case Cook{} Cook{} G.Craft{+m, +held, +q, +turn}:
      cook_after(d, e, f, z, fresh_good(d, e, q, G.nth0(held, D.goal(k)), h))
    case Cook{} Cook{} G.Belt{+load, +low, +nap}:
      (u, v) = h
      %Equal.sym(G.Cell, d, G.Belt{load, low, nap}, u) : Yes(cooks(_, f))
      {==}
    case Cook{} Cook{} G.Held{+it, +fr, +gt, +ag, +ts}:
      (u, v) = h
      %Equal.sym(G.Cell, d, G.Held{it, fr, gt, ag, ts}, u) : Yes(cooks(_, f))
      {==}
    case Cook{} Cook{} G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      (u, v) = h
      %Equal.sym(G.Cell, d, G.Lanes{sn, e1, n1, w1, s1}, u) : Yes(cooks(_, f))
      {==}
    case Cook{} Cook{} G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      (u, v) = h
      %Equal.sym(G.Cell, d, G.Stock{hd, tk, tn, bf, ct, hh}, u) : Yes(cooks(_, f))
      {==}
    case Cook{} Cook{} G.Flips{+e1, +n1, +w1, +s1}:
      (u, v) = h
      %Equal.sym(G.Cell, d, G.Flips{e1, n1, w1, s1}, u) : Yes(cooks(_, f))
      {==}
    case Cook{} Cook{} G.Lift{+tm, +ls, +pp}:
      (u, v) = h
      %Equal.sym(G.Cell, d, G.Lift{tm, ls, pp}, u) : Yes(cooks(_, f))
      {==}
    case Cook{} Cook{} G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      (u, v) = h
      %Equal.sym(G.Cell, d, G.Tray{ls, ct, fl, cl, wm, tn}, u) : Yes(cooks(_, f))
      {==}
    case Cook{} Cook{} G.Still{}:
      (u, v) = h
      %Equal.sym(G.Cell, d, G.Still{}, u) : Yes(cooks(_, f))
      {==}
    case Cook{} Own{+s} +c:
      cook_after(d, e, f, z, pure_good(d, e, s, ST.of_fits(s, d, e, R.and_l(ST.calm(s), steady(s), g), h)))
    case Cook{} Weigh{} +c:
      Empty.absurd(Yes(cooks(d, f)), M.clash(g))
    case Face{+w} Keep{} +c:
      %Equal.sym(G.Cell, d, c, h) : Yes(ST.is_dull(_))
      y
    case Face{+w} Face{+w2} +c:
      %Equal.sym(G.Cell, d, c, h) : Yes(ST.is_dull(_))
      y
    case Face{+w} Idle{+m} +c:
      Empty.absurd(Yes(ST.is_dull(d)), M.clash(g))
    case Face{+w} Cook{} +c:
      Empty.absurd(Yes(ST.is_dull(d)), M.clash(g))
    case Face{+w} Own{+s} +c:
      Empty.absurd(Yes(ST.is_dull(d)), M.clash(g))
    case Face{+w} Weigh{} +c:
      Empty.absurd(Yes(ST.is_dull(d)), M.clash(g))

# Plan a is ready again after a visit under plan b.
def after(+k: FF.Orb, ks: +List<Role>, qs: +List<Role>, cs: +List<G.Cell>, ds: +List<G.Cell>, +e: ST.Env, +f: ST.Env, +z: Alike(e, f), +g: Yes(all_go(ks, qs)), y: Ready(ks, cs, f), h: ST.Holds(ds, snaps(k, qs, cs), e)) -> Ready(ks, ds, f):
  match ks qs cs ds:
    case Nil{} Nil{} Nil{} Nil{}:
      Unit{}
    case Nil{} Nil{} Nil{} Con{d, t}:
      h
    case Nil{} Nil{} Con{c, s} ds:
      Empty.absurd(Ready(Nil{}, ds, f), M.clash(y))
    case Nil{} Con{b, q} cs ds:
      Empty.absurd(Ready(Nil{}, ds, f), M.clash(g))
    case Con{+a, +r} Nil{} cs ds:
      Empty.absurd(Ready(a <> r, ds, f), M.clash(g))
    case Con{+a, +r} Con{+b, +q} Nil{} ds:
      Empty.absurd(Ready(a <> r, ds, f), M.clash(y))
    case Con{+a, +r} Con{+b, +q} Con{+c, +s} Nil{}:
      h
    case Con{+a, +r} Con{+b, +q} Con{+c, +s} Con{+d, +t}:
      (+y1, +y2) = y
      (+h1, +h2) = h
      (after1(k, a, b, c, d, e, f, z, R.and_l(goes(a, b), all_go(r, q), g), y1, h1), after(k, r, q, s, t, e, f, z, R.and_r(goes(a, b), all_go(r, q), g), y2, h2))

# ---- What the plan counts ----

# kept: what the places that no visit takes from count.
def kept(+k: FF.Orb, ns: +List<Bool>, cs: +List<G.Cell>) -> Nat:
  match ns cs:
    case Con{b, r} Con{+c, s}:
      Nat.add(D.pay(b, D.mass(k, c)), kept(k, r, s))
    case _ _:
      0n

def fix1(b: Role, n: Bool) -> Bool:
  match b n:
    case b True{}:
      True{}
    case Own{r} False{}:
      False{}
    case Weigh{} False{}:
      False{}
    case b False{}:
      True{}

# Every other place counts the same after the visit.
def fixes(qs: +List<Role>, ns: +List<Bool>) -> Bool:
  match qs ns:
    case Con{b, q} Con{n, r}:
      Bool.and(fix1(b, n), fixes(q, r))
    case Nil{} Nil{}:
      True{}
    case _ _:
      False{}

def store_same(+k: FF.Orb, d: G.Cell, e: ST.Env, +p: U32, +held: +List<Nat>, +gk: {ST.goal(e) == D.goal(k) : Nat}, +y: Yes(ST.fresh(d, e, p, G.nth0(held, D.goal(k)), False{}, False{}))) -> {D.mass(k, d) == Nat.add(D.in_store(k, held), D.made(k, p)) : Nat}:
  match d e:
    case G.Craft{+m, +h2, +q, +turn} ST.Env{rs, +gl, g, x, y0, +m2, ho}:
      +n = {G.nth0(held, D.goal(k)) : Nat}
      +a = {U32.is_eq(q, p) : Bool}
      +b = {Nat.is_eq(G.nth0(h2, gl), n) : Bool}
      +gm = {Bool.and(L.same_maker(m, m2), Bool.and(Nat.is_eq(G.makes_of(m), gl), Bool.not(G.needed(G.nth0(G.needs_of(m), gl))))) : Bool}
      +z = {R.and_l(Bool.and(a, b), True{}, R.and_r(gm, Bool.and(Bool.and(a, b), True{}), y)) : Yes(Bool.and(a, b))}
      %M.u32_sound(q, p, R.and_l(a, b, z)) : {Nat.add(D.in_store(k, h2), D.made(k, q)) == Nat.add(D.in_store(k, held), D.made(k, _)) : Nat}
      %A.eq_of_is_eq(G.nth0(h2, gl), n, R.and_r(a, b, z)) : {Nat.add(D.in_store(k, h2), D.made(k, q)) == Nat.add(Nat.mul(_, D.ticks(k)), D.made(k, q)) : Nat}
      %gk : {Nat.add(Nat.mul(G.nth0(h2, _), D.ticks(k)), D.made(k, q)) == Nat.add(Nat.mul(G.nth0(h2, gl), D.ticks(k)), D.made(k, q)) : Nat}
      {==}
    case G.Belt{+qload, +qlow, +qnap} +e:
      Empty.absurd({D.mass(k, G.Belt{qload, qlow, qnap}) == Nat.add(D.in_store(k, held), D.made(k, p)) : Nat}, fresh_not(G.Belt{qload, qlow, qnap}, e, p, G.nth0(held, D.goal(k)), {==}, y))
    case G.Held{+qit, +qfr, +qgt, +qag, +qts} +e:
      Empty.absurd({D.mass(k, G.Held{qit, qfr, qgt, qag, qts}) == Nat.add(D.in_store(k, held), D.made(k, p)) : Nat}, fresh_not(G.Held{qit, qfr, qgt, qag, qts}, e, p, G.nth0(held, D.goal(k)), {==}, y))
    case G.Lanes{+qsn, +qe1, +qn1, +qw1, +qs1} +e:
      Empty.absurd({D.mass(k, G.Lanes{qsn, qe1, qn1, qw1, qs1}) == Nat.add(D.in_store(k, held), D.made(k, p)) : Nat}, fresh_not(G.Lanes{qsn, qe1, qn1, qw1, qs1}, e, p, G.nth0(held, D.goal(k)), {==}, y))
    case G.Stock{+qhd, +qtk, +qtn, +qbf, +qct, +qhh} +e:
      Empty.absurd({D.mass(k, G.Stock{qhd, qtk, qtn, qbf, qct, qhh}) == Nat.add(D.in_store(k, held), D.made(k, p)) : Nat}, fresh_not(G.Stock{qhd, qtk, qtn, qbf, qct, qhh}, e, p, G.nth0(held, D.goal(k)), {==}, y))
    case G.Flips{+qe1, +qn1, +qw1, +qs1} +e:
      Empty.absurd({D.mass(k, G.Flips{qe1, qn1, qw1, qs1}) == Nat.add(D.in_store(k, held), D.made(k, p)) : Nat}, fresh_not(G.Flips{qe1, qn1, qw1, qs1}, e, p, G.nth0(held, D.goal(k)), {==}, y))
    case G.Lift{+qtm, +qls, +qpp} +e:
      Empty.absurd({D.mass(k, G.Lift{qtm, qls, qpp}) == Nat.add(D.in_store(k, held), D.made(k, p)) : Nat}, fresh_not(G.Lift{qtm, qls, qpp}, e, p, G.nth0(held, D.goal(k)), {==}, y))
    case G.Tray{+qls, +qct, +qfl, +qcl, +qwm, +qtn} +e:
      Empty.absurd({D.mass(k, G.Tray{qls, qct, qfl, qcl, qwm, qtn}) == Nat.add(D.in_store(k, held), D.made(k, p)) : Nat}, fresh_not(G.Tray{qls, qct, qfl, qcl, qwm, qtn}, e, p, G.nth0(held, D.goal(k)), {==}, y))
    case G.Still{} +e:
      Empty.absurd({D.mass(k, G.Still{}) == Nat.add(D.in_store(k, held), D.made(k, p)) : Nat}, fresh_not(G.Still{}, e, p, G.nth0(held, D.goal(k)), {==}, y))

def same1(+k: FF.Orb, b: Role, c: G.Cell, +d: G.Cell, +e: ST.Env, +gk: {ST.goal(e) == D.goal(k) : Nat}, x: Yes(fix1(b, False{})), h: ST.Fits(snap(k, b, c), d, e)) -> {D.mass(k, d) == D.mass(k, c) : Nat}:
  match b c:
    case Own{r} +c:
      Empty.absurd({D.mass(k, d) == D.mass(k, c) : Nat}, M.clash(x))
    case Weigh{} +c:
      Empty.absurd({D.mass(k, d) == D.mass(k, c) : Nat}, M.clash(x))
    case Keep{} +c:
      Equal.cong(G.Cell, Nat, z => D.mass(k, z), d, c, h)
    case Idle{m} +c:
      Equal.cong(G.Cell, Nat, z => D.mass(k, z), d, c, h)
    case Cook{} G.Craft{+m, +held, +q, +turn}:
      store_same(k, d, e, q, held, gk, h)
    case Cook{} G.Belt{+load, +low, +nap}:
      (u, v) = h
      Equal.cong(G.Cell, Nat, z => D.mass(k, z), d, G.Belt{load, low, nap}, u)
    case Cook{} G.Held{+it, +fr, +gt, +ag, +ts}:
      (u, v) = h
      Equal.cong(G.Cell, Nat, z => D.mass(k, z), d, G.Held{it, fr, gt, ag, ts}, u)
    case Cook{} G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      (u, v) = h
      Equal.cong(G.Cell, Nat, z => D.mass(k, z), d, G.Lanes{sn, e1, n1, w1, s1}, u)
    case Cook{} G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      (u, v) = h
      Equal.cong(G.Cell, Nat, z => D.mass(k, z), d, G.Stock{hd, tk, tn, bf, ct, hh}, u)
    case Cook{} G.Flips{+e1, +n1, +w1, +s1}:
      (u, v) = h
      Equal.cong(G.Cell, Nat, z => D.mass(k, z), d, G.Flips{e1, n1, w1, s1}, u)
    case Cook{} G.Lift{+tm, +ls, +pp}:
      (u, v) = h
      Equal.cong(G.Cell, Nat, z => D.mass(k, z), d, G.Lift{tm, ls, pp}, u)
    case Cook{} G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      (u, v) = h
      Equal.cong(G.Cell, Nat, z => D.mass(k, z), d, G.Tray{ls, ct, fl, cl, wm, tn}, u)
    case Cook{} G.Still{}:
      (u, v) = h
      Equal.cong(G.Cell, Nat, z => D.mass(k, z), d, G.Still{}, u)
    case Face{w} +c:
      Equal.cong(G.Cell, Nat, z => D.mass(k, z), d, c, h)

def even1(n: Bool, +k: FF.Orb, +b: Role, +c: G.Cell, +d: G.Cell, +e: ST.Env, +gk: {ST.goal(e) == D.goal(k) : Nat}, x: Yes(fix1(b, n)), h: ST.Fits(snap(k, b, c), d, e)) -> Le(Nat.add(D.mass(k, d), D.pay(n, D.mass(k, c))), Nat.add(D.mass(k, c), D.pay(n, D.mass(k, d)))):
  match n:
    case True{}:
      U.plain([D.mass(k, d), D.mass(k, c)], U.P{U.V{0n}, U.V{1n}}, U.P{U.V{1n}, U.V{0n}}, {==})
    case False{}:
      %same1(k, b, c, d, e, gk, x, h) : Le(Nat.add(D.mass(k, d), 0n), Nat.add(_, 0n))
      A.le_refl(Nat.add(D.mass(k, d), 0n))

def even(+k: FF.Orb, qs: +List<Role>, ns: +List<Bool>, cs: +List<G.Cell>, ds: +List<G.Cell>, +e: ST.Env, +f: ST.Env, +gk: {ST.goal(e) == D.goal(k) : Nat}, +x: Yes(fixes(qs, ns)), y: Ready(qs, cs, f), h: ST.Holds(ds, snaps(k, qs, cs), e)) ->
    Le(Nat.add(D.total(k, ds, None{}), kept(k, ns, cs)), Nat.add(D.total(k, cs, None{}), kept(k, ns, ds))):
  match qs ns cs ds:
    case Nil{} Nil{} Nil{} Nil{}:
      {==}
    case Nil{} Nil{} Nil{} Con{d, t}:
      Empty.absurd(Le(Nat.add(D.total(k, d <> t, None{}), 0n), 0n), M.clash(h))
    case Nil{} Nil{} Con{+c, +s} +ds:
      Empty.absurd(Le(Nat.add(D.total(k, ds, None{}), kept(k, Nil{}, c <> s)), Nat.add(D.total(k, c <> s, None{}), kept(k, Nil{}, ds))), M.clash(y))
    case Nil{} Con{+n, +r} +cs +ds:
      Empty.absurd(Le(Nat.add(D.total(k, ds, None{}), kept(k, n <> r, cs)), Nat.add(D.total(k, cs, None{}), kept(k, n <> r, ds))), M.clash(x))
    case Con{+b, +q} Nil{} +cs +ds:
      Empty.absurd(Le(Nat.add(D.total(k, ds, None{}), kept(k, Nil{}, cs)), Nat.add(D.total(k, cs, None{}), kept(k, Nil{}, ds))), M.clash(x))
    case Con{+b, +q} Con{+n, +r} Nil{} +ds:
      Empty.absurd(Le(Nat.add(D.total(k, ds, None{}), 0n), Nat.add(0n, kept(k, n <> r, ds))), M.clash(y))
    case Con{+b, +q} Con{+n, +r} Con{+c, +s} Nil{}:
      Empty.absurd(Le(Nat.add(0n, kept(k, n <> r, c <> s)), Nat.add(D.total(k, c <> s, None{}), 0n)), M.clash(h))
    case Con{+b, +q} Con{+n, +r} Con{+c, +s} Con{+d, +t}:
      (+y1, +y2) = y
      (+h1, +h2) = h
      +md = {D.mass(k, d) : Nat}
      +mc = {D.mass(k, c) : Nat}
      +pc = {D.pay(n, mc) : Nat}
      +pd = {D.pay(n, md) : Nat}
      +td = {D.total(k, t, None{}) : Nat}
      +tc = {D.total(k, s, None{}) : Nat}
      +kc = {kept(k, r, s) : Nat}
      +kd = {kept(k, r, t) : Nat}
      A.le_trans(Nat.add(Nat.add(md, td), Nat.add(pc, kc)), Nat.add(Nat.add(md, pc), Nat.add(td, kc)), Nat.add(Nat.add(mc, tc), Nat.add(pd, kd)),
        U.plain([md, td, pc, kc], U.P{U.P{U.V{0n}, U.V{1n}}, U.P{U.V{2n}, U.V{3n}}}, U.P{U.P{U.V{0n}, U.V{2n}}, U.P{U.V{1n}, U.V{3n}}}, {==}),
        A.le_trans(Nat.add(Nat.add(md, pc), Nat.add(td, kc)), Nat.add(Nat.add(mc, pd), Nat.add(tc, kd)), Nat.add(Nat.add(mc, tc), Nat.add(pd, kd)),
          A.add_le_add(Nat.add(md, pc), Nat.add(mc, pd), Nat.add(td, kc), Nat.add(tc, kd), even1(n, k, b, c, d, e, gk, R.and_l(fix1(b, n), fixes(q, r), x), h1), even(k, q, r, s, t, e, f, gk, R.and_r(fix1(b, n), fixes(q, r), x), y2, h2)),
          U.plain([mc, tc, pd, kd], U.P{U.P{U.V{0n}, U.V{2n}}, U.P{U.V{1n}, U.V{3n}}}, U.P{U.P{U.V{0n}, U.V{1n}}, U.P{U.V{2n}, U.V{3n}}}, {==})))

# ---- What the kept places count never falls ----

def grow1(b: Role, n: Bool) -> Bool:
  match b n:
    case b False{}:
      True{}
    case Weigh{} True{}:
      True{}
    case Keep{} True{}:
      True{}
    case Cook{} True{}:
      True{}
    case b True{}:
      False{}

def grows(qs: +List<Role>, ns: +List<Bool>) -> Bool:
  match qs ns:
    case Con{b, q} Con{n, r}:
      Bool.and(grow1(b, n), grows(q, r))
    case Nil{} Nil{}:
      True{}
    case _ _:
      False{}

def no_less(b: Role, +k: FF.Orb, +c: G.Cell, +d: G.Cell, +e: ST.Env, +gk: {ST.goal(e) == D.goal(k) : Nat}, x: Yes(grow1(b, True{})), +fi: Yes(FF.fine(c, k)), h: ST.Fits(snap(k, b, c), d, e)) -> Le(D.mass(k, c), D.mass(k, d)):
  match b:
    case Own{r}:
      Empty.absurd(Le(D.mass(k, c), D.mass(k, d)), M.clash(x))
    case Weigh{}:
      %H.heft_same(k, c, fi) : Le(_, D.mass(k, d))
      A.le_trans(H.heft(k, c), H.heft(k, d), D.mass(k, d), h, H.heft_le(k, d))
    case Keep{}:
      %same1(k, Keep{}, c, d, e, gk, {==}, h) : Le(_, D.mass(k, d))
      A.le_refl(D.mass(k, d))
    case Cook{}:
      %same1(k, Cook{}, c, d, e, gk, {==}, h) : Le(_, D.mass(k, d))
      A.le_refl(D.mass(k, d))
    case Idle{m}:
      Empty.absurd(Le(D.mass(k, c), D.mass(k, d)), M.clash(x))
    case Face{w}:
      Empty.absurd(Le(D.mass(k, c), D.mass(k, d)), M.clash(x))

def grow_at(n: Bool, +b: Role, +k: FF.Orb, +c: G.Cell, +d: G.Cell, +e: ST.Env, +gk: {ST.goal(e) == D.goal(k) : Nat}, x: Yes(grow1(b, n)), +fi: Yes(FF.fine(c, k)), h: ST.Fits(snap(k, b, c), d, e)) -> Le(D.pay(n, D.mass(k, c)), D.pay(n, D.mass(k, d))):
  match n:
    case True{}:
      no_less(b, k, c, d, e, gk, x, fi, h)
    case False{}:
      {==}

def grow(+k: FF.Orb, qs: +List<Role>, ns: +List<Bool>, cs: +List<G.Cell>, ds: +List<G.Cell>, +e: ST.Env, +gk: {ST.goal(e) == D.goal(k) : Nat}, +x: Yes(grows(qs, ns)), +fi: Yes(FF.clean(cs, k)), h: ST.Holds(ds, snaps(k, qs, cs), e)) -> Le(kept(k, ns, cs), kept(k, ns, ds)):
  match qs ns cs ds:
    case qs Nil{} cs ds:
      {==}
    case Nil{} Con{+n, +r} +cs +ds:
      Empty.absurd(Le(kept(k, n <> r, cs), kept(k, n <> r, ds)), M.clash(x))
    case Con{+b, +q} Con{+n, +r} Nil{} +ds:
      A.zero_le(kept(k, n <> r, ds))
    case Con{+b, +q} Con{+n, +r} Con{+c, +s} Nil{}:
      Empty.absurd(Le(kept(k, n <> r, c <> s), 0n), M.clash(h))
    case Con{+b, +q} Con{+n, +r} Con{+c, +s} Con{+d, +t}:
      (+h1, +h2) = h
      A.add_le_add(D.pay(n, D.mass(k, c)), D.pay(n, D.mass(k, d)), kept(k, r, s), kept(k, r, t),
        grow_at(n, b, k, c, d, e, gk, R.and_l(grow1(b, n), grows(q, r), x), R.and_l(FF.fine(c, k), FF.clean(s, k), fi), h1),
        grow(k, q, r, s, t, e, gk, R.and_r(grow1(b, n), grows(q, r), x), R.and_r(FF.fine(c, k), FF.clean(s, k), fi), h2))

# ---- From one plan to another, before a visit ----

def role_at(qs: +List<Role>, j: Nat) -> Role:
  match qs j:
    case Nil{} j:
      Keep{}
    case Con{b, q} 0n:
      b
    case Con{b, q} 1n+p:
      role_at(q, p)

# b is ready where a is, if c isn't a machine at a Face or Keep.
def leads(a: Role, b: Role) -> Bool:
  match a b:
    case Own{+r} Cook{}:
      Bool.and(ST.calm(r), steady(r))
    case Cook{} Cook{}:
      True{}
    case a Cook{}:
      False{}
    case a Own{r}:
      False{}
    case a Idle{m}:
      False{}
    case a b:
      True{}

def dull_at(b: Role, +c: G.Cell) -> Data:
  match b:
    case Face{d}:
      Yes(ST.is_dull(c))
    case Keep{}:
      Yes(ST.is_dull(c))
    case o:
      Unit

def Dulls(qs: +List<Role>, cs: +List<G.Cell>) -> Data:
  match qs cs:
    case Con{b, q} Con{+c, s}:
      Two(dull_at(b, c), Dulls(q, s))
    case _ _:
      Unit

def lead1(a: Role, b: Role, +c: G.Cell, +f: ST.Env, +g: ST.Env, +z: Alike(f, g), +x: Yes(leads(a, b)), u: dull_at(b, c), y: Ready1(a, c, f)) -> Ready1(b, c, g):
  match a b:
    case Own{+r} Cook{}:
      cook_after(c, f, g, z, pure_good(c, f, r, y))
    case Cook{} Cook{}:
      cook_after(c, f, g, z, y)
    case Weigh{} Cook{}:
      Empty.absurd(Yes(cooks(c, g)), M.clash(x))
    case Keep{} Cook{}:
      Empty.absurd(Yes(cooks(c, g)), M.clash(x))
    case Idle{m} Cook{}:
      Empty.absurd(Yes(cooks(c, g)), M.clash(x))
    case Face{d} Cook{}:
      Empty.absurd(Yes(cooks(c, g)), M.clash(x))
    case a Weigh{}:
      Unit{}
    case a Keep{}:
      u
    case a Idle{+m}:
      Empty.absurd({Sh.blank(c) == G.Craft{m, Nil{}, 0, 0n} : G.Cell}, M.clash(x))
    case a Face{d}:
      u
    case Own{r} Own{+s}:
      Empty.absurd(Yes(ST.pure(c, g, s)), M.clash(x))
    case Weigh{} Own{+s}:
      Empty.absurd(Yes(ST.pure(c, g, s)), M.clash(x))
    case Keep{} Own{+s}:
      Empty.absurd(Yes(ST.pure(c, g, s)), M.clash(x))
    case Idle{m} Own{+s}:
      Empty.absurd(Yes(ST.pure(c, g, s)), M.clash(x))
    case Cook{} Own{+s}:
      Empty.absurd(Yes(ST.pure(c, g, s)), M.clash(x))
    case Face{d} Own{+s}:
      Empty.absurd(Yes(ST.pure(c, g, s)), M.clash(x))

# So everywhere but at place j (none: everywhere).
def all_lead(ks: +List<Role>, qs: +List<Role>, j: Maybe<&2, Nat>) -> Bool:
  match ks qs j:
    case Con{a, r} Con{b, s} None{}:
      Bool.and(leads(a, b), all_lead(r, s, None{}))
    case Con{a, r} Con{b, s} Some{0n}:
      all_lead(r, s, None{})
    case Con{a, r} Con{b, s} Some{1n+p}:
      Bool.and(leads(a, b), all_lead(r, s, Some{p}))
    case Nil{} Nil{} j:
      True{}
    case _ _ _:
      False{}

def ReadyAt(+b: Role, c: Maybe<&2, G.Cell>, +g: ST.Env) -> Data:
  match c:
    case None{}:
      Unit
    case Some{+d}:
      Ready1(b, d, g)

def There(+qs: +List<Role>, j: Maybe<&2, Nat>, +c: Maybe<&2, G.Cell>, +g: ST.Env) -> Data:
  match j:
    case None{}:
      Unit
    case Some{i}:
      ReadyAt(role_at(qs, i), c, g)

def cell_of(cs: +List<G.Cell>, j: Maybe<&2, Nat>) -> Maybe<&2, G.Cell>:
  match j:
    case None{}:
      None{}
    case Some{i}:
      List.get(&2, G.Cell, cs, i)

def lead(ks: +List<Role>, qs: +List<Role>, j: Maybe<&2, Nat>, cs: +List<G.Cell>, +f: ST.Env, +g: ST.Env, +z: Alike(f, g), +x: Yes(all_lead(ks, qs, j)), u: Dulls(qs, cs), y: Ready(ks, cs, f), t: There(qs, j, cell_of(cs, j), g)) -> Ready(qs, cs, g):
  match ks qs j cs:
    case Nil{} Nil{} j Nil{}:
      Unit{}
    case Nil{} Nil{} j Con{c, s}:
      y
    case Nil{} Con{+b, +q} j +cs:
      Empty.absurd(Ready(b <> q, cs, g), M.clash(x))
    case Con{+a, +r} Nil{} j +cs:
      Empty.absurd(Ready(Nil{}, cs, g), M.clash(x))
    case Con{+a, +r} Con{+b, +q} j Nil{}:
      y
    case Con{+a, +r} Con{+b, +q} None{} Con{+c, +s}:
      (+u1, +u2) = u
      (+y1, +y2) = y
      (lead1(a, b, c, f, g, z, R.and_l(leads(a, b), all_lead(r, q, None{}), x), u1, y1), lead(r, q, None{}, s, f, g, z, R.and_r(leads(a, b), all_lead(r, q, None{}), x), u2, y2, Unit{}))
    case Con{+a, +r} Con{+b, +q} Some{0n} Con{+c, +s}:
      (+u1, +u2) = u
      (+y1, +y2) = y
      (t, lead(r, q, None{}, s, f, g, z, x, u2, y2, Unit{}))
    case Con{+a, +r} Con{+b, +q} Some{1n++p} Con{+c, +s}:
      (+u1, +u2) = u
      (+y1, +y2) = y
      (lead1(a, b, c, f, g, z, R.and_l(leads(a, b), all_lead(r, q, Some{p}), x), u1, y1), lead(r, q, Some{p}, s, f, g, z, R.and_r(leads(a, b), all_lead(r, q, Some{p}), x), u2, y2, t))

# ---- The same plan, ready again ----

def again1(+k: FF.Orb, a: Role, c: G.Cell, +d: G.Cell, +e: ST.Env, +cl: Yes(calm([a])), y: Ready1(a, c, Sh.flat(e)), h: ST.Fits(snap(k, a, c), d, e)) -> Ready1(a, d, Sh.flat(e)):
  match a c:
    case Own{+r} +c:
      Sh.in_shape(d, e, r, ST.of_fits(r, d, e, R.and_l(ST.calm(r), steady(r), R.and_l(Bool.and(ST.calm(r), steady(r)), True{}, cl)), h))
    case Weigh{} c:
      Unit{}
    case Keep{} +c:
      %Equal.sym(G.Cell, d, c, h) : Yes(ST.is_dull(_))
      y
    case Idle{+m} +c:
      %Equal.sym(G.Cell, d, c, h) : {Sh.blank(_) == G.Craft{m, Nil{}, 0, 0n} : G.Cell}
      y
    case Cook{} G.Craft{+m, +held, +q, +turn}:
      to_cooks(d, e, fresh_good(d, e, q, G.nth0(held, D.goal(k)), h))
    case Cook{} G.Belt{+load, +low, +nap}:
      (u, v) = h
      %Equal.sym(G.Cell, d, G.Belt{load, low, nap}, u) : Yes(cooks(_, Sh.flat(e)))
      {==}
    case Cook{} G.Held{+it, +fr, +gt, +ag, +ts}:
      (u, v) = h
      %Equal.sym(G.Cell, d, G.Held{it, fr, gt, ag, ts}, u) : Yes(cooks(_, Sh.flat(e)))
      {==}
    case Cook{} G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      (u, v) = h
      %Equal.sym(G.Cell, d, G.Lanes{sn, e1, n1, w1, s1}, u) : Yes(cooks(_, Sh.flat(e)))
      {==}
    case Cook{} G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      (u, v) = h
      %Equal.sym(G.Cell, d, G.Stock{hd, tk, tn, bf, ct, hh}, u) : Yes(cooks(_, Sh.flat(e)))
      {==}
    case Cook{} G.Flips{+e1, +n1, +w1, +s1}:
      (u, v) = h
      %Equal.sym(G.Cell, d, G.Flips{e1, n1, w1, s1}, u) : Yes(cooks(_, Sh.flat(e)))
      {==}
    case Cook{} G.Lift{+tm, +ls, +pp}:
      (u, v) = h
      %Equal.sym(G.Cell, d, G.Lift{tm, ls, pp}, u) : Yes(cooks(_, Sh.flat(e)))
      {==}
    case Cook{} G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      (u, v) = h
      %Equal.sym(G.Cell, d, G.Tray{ls, ct, fl, cl, wm, tn}, u) : Yes(cooks(_, Sh.flat(e)))
      {==}
    case Cook{} G.Still{}:
      (u, v) = h
      %Equal.sym(G.Cell, d, G.Still{}, u) : Yes(cooks(_, Sh.flat(e)))
      {==}
    case Face{w} +c:
      %Equal.sym(G.Cell, d, c, h) : Yes(ST.is_dull(_))
      y

def again(+k: FF.Orb, ks: +List<Role>, cs: +List<G.Cell>, ds: +List<G.Cell>, +e: ST.Env, +cl: Yes(calm(ks)), y: Ready(ks, cs, Sh.flat(e)), h: ST.Holds(ds, snaps(k, ks, cs), e)) -> Ready(ks, ds, Sh.flat(e)):
  match ks cs ds:
    case Nil{} Nil{} Nil{}:
      Unit{}
    case Nil{} Nil{} Con{d, t}:
      h
    case Nil{} Con{c, s} ds:
      Empty.absurd(Ready(Nil{}, ds, Sh.flat(e)), M.clash(y))
    case Con{+a, +r} Nil{} ds:
      Empty.absurd(Ready(a <> r, ds, Sh.flat(e)), M.clash(y))
    case Con{+a, +r} Con{+c, +s} Nil{}:
      h
    case Con{+a, +r} Con{+c, +s} Con{+d, +t}:
      (+y1, +y2) = y
      (+h1, +h2) = h
      (again1(k, a, c, d, e, calm_head(a, r, cl), y1, h1), again(k, r, s, t, e, calm_tail(a, r, cl), y2, h2))

# ---- The rules made of a plan ----

def world(+k: FF.Orb, rs: +List<ST.Rule>, bad: Nat, m: G.Maker, h: Maybe<&2, ST.Tally>) -> ST.Env:
  ST.Env{rs, D.goal(k), bad, 0n, 0n, m, h}

def world_flat(+k: FF.Orb, +ks: +List<Role>, +cs: +List<G.Cell>, +bad: Nat, +m: G.Maker, +h: Maybe<&2, ST.Tally>, +f: ST.Env, y: Ready(ks, cs, f)) -> {Sh.flat(world(k, snaps(k, ks, cs), bad, m, h)) == world(k, looks(ks), bad, m, Sh.flat_tally(h)) : ST.Env}:
  Equal.cong(+List<ST.Rule>, ST.Env, z => world(k, z, bad, m, Sh.flat_tally(h)), Sh.shapes(snaps(k, ks, cs)), looks(ks), snaps_look(k, ks, cs, f, y))

def steady_plain(r: ST.Rule, y: Yes(steady(r))) -> Yes(Sh.plain(r)):
  match r:
    case ST.Any{}:
      {==}
    case ST.Lacks{}:
      {==}
    case ST.Picks{}:
      {==}
    case ST.Den{}:
      {==}
    case ST.Free{}:
      {==}
    case ST.Near{}:
      {==}
    case ST.Heavy{+k, +v}:
      {==}
    case ST.Bin{}:
      {==}
    case ST.Mixer{}:
      {==}
    case ST.Same{+c}:
      {==}
    case ST.Dead{+c}:
      {==}
    case ST.Wall{+d, +w}:
      Empty.absurd(Yes(ST.is_dull(w)), M.clash(y))
    case ST.Fresh{+p1, +n1, +a1, +b1}:
      Empty.absurd(Yes(Bool.and(Bool.not(a1), Bool.not(b1))), M.clash(y))

def snap_plain(+k: FF.Orb, a: Role, c: G.Cell, +e: ST.Env, +cl: Yes(calm([a])), y: Ready1(a, c, e)) -> Yes(Sh.plain(snap(k, a, c))):
  match a c:
    case Own{+r} c:
      steady_plain(r, R.and_r(ST.calm(r), steady(r), R.and_l(Bool.and(ST.calm(r), steady(r)), True{}, cl)))
    case Weigh{} c:
      {==}
    case Keep{} c:
      {==}
    case Idle{m} c:
      {==}
    case Cook{} G.Craft{m, held, p, turn}:
      {==}
    case Cook{} G.Belt{+load, +low, +nap}:
      {==}
    case Cook{} G.Held{+it, +fr, +gt, +ag, +ts}:
      {==}
    case Cook{} G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      {==}
    case Cook{} G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      {==}
    case Cook{} G.Flips{+e1, +n1, +w1, +s1}:
      {==}
    case Cook{} G.Lift{+tm, +ls, +pp}:
      {==}
    case Cook{} G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      {==}
    case Cook{} G.Still{}:
      {==}
    case Face{d} c:
      y

def snaps_plain(+k: FF.Orb, ks: +List<Role>, cs: +List<G.Cell>, +e: ST.Env, +cl: Yes(calm(ks)), y: Ready(ks, cs, e)) -> Yes(Sh.all_plain(snaps(k, ks, cs))):
  match ks cs:
    case Nil{} cs:
      {==}
    case Con{+a, +r} Nil{}:
      {==}
    case Con{+a, +r} Con{+c, +s}:
      (+y1, +y2) = y
      R.and_i(Sh.plain(snap(k, a, c)), Sh.all_plain(snaps(k, r, s)), snap_plain(k, a, c, e, calm_head(a, r, cl), y1), snaps_plain(k, r, s, e, calm_tail(a, r, cl), y2))

# The rule of a place with a cell.
def snap_some(+k: FF.Orb, a: Role, c: Maybe<&2, G.Cell>) -> ST.Rule:
  match c:
    case None{}:
      ST.Any{}
    case Some{d}:
      snap(k, a, d)

def rule_here(+k: FF.Orb, ks: +List<Role>, cs: +List<G.Cell>, j: Nat, +c: G.Cell, +e: ST.Env, y: Ready(ks, cs, e), h: {List.get(&2, G.Cell, cs, j) == Some{c} : Maybe<&2, G.Cell>}) -> {ST.nth(snaps(k, ks, cs), j) == snap(k, role_at(ks, j), c) : ST.Rule}:
  match ks cs j:
    case Nil{} Nil{} +j:
      Empty.absurd({ST.Any{} == ST.Same{c} : ST.Rule}, M.clash(Equal.cong(Maybe<&2, G.Cell>, Bool, z => G.taken(z), None{}, Some{c}, h)))
    case Nil{} Con{+d, +s} +j:
      Empty.absurd({ST.Any{} == ST.Same{c} : ST.Rule}, M.clash(y))
    case Con{+a, +r} Nil{} +j:
      Empty.absurd({ST.Any{} == snap(k, role_at(a <> r, j), c) : ST.Rule}, M.clash(y))
    case Con{+a, +r} Con{+d, +s} 0n:
      Equal.cong(Maybe<&2, G.Cell>, ST.Rule, z => snap_some(k, a, z), Some{d}, Some{c}, h)
    case Con{+a, +r} Con{+d, +s} 1n+p:
      (+y1, +y2) = y
      rule_here(k, r, s, p, c, e, y2, h)

# ---- Places that never hold a machine ----

def bare_mark(a: Role, m: W.Mark) -> Bool:
  match a m:
    case Face{d} W.Bare{}:
      True{}
    case Face{d} m:
      False{}
    case Keep{} W.Bare{}:
      True{}
    case Keep{} m:
      False{}
    case a m:
      True{}

def faces_bare(ks: +List<Role>, ms: +List<W.Mark>) -> Bool:
  match ks ms:
    case Con{a, r} Con{m, s}:
      Bool.and(bare_mark(a, m), faces_bare(r, s))
    case Nil{} ms:
      True{}
    case Con{a, r} Nil{}:
      False{}

def past(j: Nat, cs: +List<G.Cell>) -> +List<G.Cell>:
  match j cs:
    case 0n cs:
      cs
    case 1n+p Nil{}:
      Nil{}
    case 1n+p Con{c, r}:
      past(p, r)

def some_cell(cs: +List<G.Cell>) -> Bool:
  match cs:
    case Nil{}:
      False{}
    case Con{c, r}:
      True{}

def past_get(j: Nat, full: +List<G.Cell>, +c: G.Cell, +s: +List<G.Cell>, e: {past(j, full) == c <> s : +List<G.Cell>}) -> {List.get(&2, G.Cell, full, j) == Some{c} : Maybe<&2, G.Cell>}:
  match j full:
    case 0n +full:
      %Equal.sym(+List<G.Cell>, full, c <> s, e) : {List.get(&2, G.Cell, _, 0n) == Some{c} : Maybe<&2, G.Cell>}
      {==}
    case 1n+p Nil{}:
      Empty.absurd({None{} == Some{c} : Maybe<&2, G.Cell>}, M.clash(Equal.cong(+List<G.Cell>, Bool, z => some_cell(z), Nil{}, c <> s, e)))
    case 1n+p Con{d, r}:
      past_get(p, r, c, s, e)

def past_next(j: Nat, full: +List<G.Cell>, +c: G.Cell, +s: +List<G.Cell>, e: {past(j, full) == c <> s : +List<G.Cell>}) -> {past(1n+j, full) == s : +List<G.Cell>}:
  match j full:
    case 0n Nil{}:
      Equal.cong(+List<G.Cell>, +List<G.Cell>, z => past(1n, z), Nil{}, c <> s, e)
    case 0n Con{d, r}:
      Equal.cong(+List<G.Cell>, +List<G.Cell>, z => past(1n, z), d <> r, c <> s, e)
    case 1n+p Nil{}:
      Empty.absurd({Nil{} == s : +List<G.Cell>}, M.clash(Equal.cong(+List<G.Cell>, Bool, z => some_cell(z), Nil{}, c <> s, e)))
    case 1n+p Con{d, r}:
      past_next(p, r, c, s, e)

def bare_dull(c: G.Cell, y: Yes(KD.bare(c))) -> Yes(ST.is_dull(c)):
  match c:
    case G.Craft{m, held, p, turn}:
      y
    case G.Belt{+load, +low, +nap}:
      {==}
    case G.Held{+it, +fr, +gt, +ag, +ts}:
      {==}
    case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      {==}
    case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      {==}
    case G.Flips{+e1, +n1, +w1, +s1}:
      {==}
    case G.Lift{+tm, +ls, +pp}:
      {==}
    case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      {==}
    case G.Still{}:
      {==}

def dull1(a: Role, w: W.Mark, +c: G.Cell, +m: G.Plant, +full: +List<G.Cell>, +j: Nat, +g: Nat, e: {List.get(&2, G.Cell, full, j) == Some{c} : Maybe<&2, G.Cell>}, x: Yes(bare_mark(a, w)), y: Yes(W.says(w, m, full, j, g))) -> dull_at(a, c):
  match a w:
    case Face{d} W.Bare{}:
      bare_dull(c, (%e : Yes(KD.bare_at(_)); y))
    case Face{d} W.Lone{}:
      Empty.absurd(Yes(ST.is_dull(c)), M.clash(x))
    case Face{d} W.May{}:
      Empty.absurd(Yes(ST.is_dull(c)), M.clash(x))
    case Own{r} w:
      Unit{}
    case Weigh{} w:
      Unit{}
    case Keep{} W.Bare{}:
      bare_dull(c, (%e : Yes(KD.bare_at(_)); y))
    case Keep{} W.Lone{}:
      Empty.absurd(Yes(ST.is_dull(c)), M.clash(x))
    case Keep{} W.May{}:
      Empty.absurd(Yes(ST.is_dull(c)), M.clash(x))
    case Idle{m} w:
      Unit{}
    case Cook{} w:
      Unit{}

def dulls(ks: +List<Role>, ms: +List<W.Mark>, cs: +List<G.Cell>, +m: G.Plant, +full: +List<G.Cell>, +j: Nat, +g: Nat, +e: {past(j, full) == cs : +List<G.Cell>}, +x: Yes(faces_bare(ks, ms)), +y: Yes(W.all_say(ms, m, full, j, g))) -> Dulls(ks, cs):
  match ks ms cs:
    case Nil{} ms cs:
      Unit{}
    case Con{a, r} ms Nil{}:
      Unit{}
    case Con{+a, +r} Nil{} Con{+c, +s}:
      Empty.absurd(Two(dull_at(a, c), Dulls(r, s)), M.clash(x))
    case Con{+a, +r} Con{+w, +v} Con{+c, +s}:
      (dull1(a, w, c, m, full, j, g, past_get(j, full, c, s, e), R.and_l(bare_mark(a, w), faces_bare(r, v), x), R.and_l(W.says(w, m, full, j, g), W.all_say(v, m, full, 1n+j, g), y)),
        dulls(r, v, s, m, full, 1n+j, g, past_next(j, full, c, s, e), R.and_r(bare_mark(a, w), faces_bare(r, v), x), R.and_r(W.says(w, m, full, j, g), W.all_say(v, m, full, 1n+j, g), y)))

def ready_at(ks: +List<Role>, cs: +List<G.Cell>, j: Nat, +e: ST.Env, y: Ready(ks, cs, e)) -> ReadyAt(role_at(ks, j), List.get(&2, G.Cell, cs, j), e):
  match ks cs j:
    case Nil{} Nil{} j:
      Unit{}
    case Nil{} Con{+c, +s} +j:
      Empty.absurd(ReadyAt(Keep{}, List.get(&2, G.Cell, c <> s, j), e), M.clash(y))
    case Con{+a, +r} Nil{} +j:
      Unit{}
    case Con{+a, +r} Con{+c, +s} 0n:
      (y1, y2) = y
      y1
    case Con{+a, +r} Con{+c, +s} 1n+p:
      (y1, y2) = y
      ready_at(r, s, p, e, y2)

def stays(a: Role) -> Bool:
  match a:
    case Keep{}:
      True{}
    case Idle{m}:
      True{}
    case o:
      False{}

def same_cell(+k: FF.Orb, a: Role, +c: G.Cell, +d: G.Cell, +e: ST.Env, q: Yes(stays(a)), h: ST.Fits(snap(k, a, c), d, e)) -> {Some{d} == Some{c} : Maybe<&2, G.Cell>}:
  match a:
    case Keep{}:
      Equal.cong(G.Cell, Maybe<&2, G.Cell>, z => Some{z}, d, c, h)
    case Idle{m}:
      Equal.cong(G.Cell, Maybe<&2, G.Cell>, z => Some{z}, d, c, h)
    case Own{r}:
      Empty.absurd({Some{d} == Some{c} : Maybe<&2, G.Cell>}, M.clash(q))
    case Weigh{}:
      Empty.absurd({Some{d} == Some{c} : Maybe<&2, G.Cell>}, M.clash(q))
    case Cook{}:
      Empty.absurd({Some{d} == Some{c} : Maybe<&2, G.Cell>}, M.clash(q))
    case Face{w}:
      Empty.absurd({Some{d} == Some{c} : Maybe<&2, G.Cell>}, M.clash(q))

# A place with Keep or Idle has the cell it had.
def keep_at(+k: FF.Orb, ks: +List<Role>, cs: +List<G.Cell>, ds: +List<G.Cell>, j: Nat, +e: ST.Env, +f: ST.Env, y: Ready(ks, cs, f), h: ST.Holds(ds, snaps(k, ks, cs), e), q: Yes(stays(role_at(ks, j)))) -> {List.get(&2, G.Cell, ds, j) == List.get(&2, G.Cell, cs, j) : Maybe<&2, G.Cell>}:
  match ks cs ds j:
    case Nil{} Nil{} Nil{} j:
      {==}
    case Nil{} Nil{} Con{+d, +t} +j:
      Empty.absurd({List.get(&2, G.Cell, d <> t, j) == None{} : Maybe<&2, G.Cell>}, M.clash(h))
    case Nil{} Con{+c, +s} +ds +j:
      Empty.absurd({List.get(&2, G.Cell, ds, j) == List.get(&2, G.Cell, c <> s, j) : Maybe<&2, G.Cell>}, M.clash(y))
    case Con{+a, +r} Nil{} +ds +j:
      Empty.absurd({List.get(&2, G.Cell, ds, j) == None{} : Maybe<&2, G.Cell>}, M.clash(y))
    case Con{+a, +r} Con{+c, +s} Nil{} +j:
      Empty.absurd({None{} == List.get(&2, G.Cell, c <> s, j) : Maybe<&2, G.Cell>}, M.clash(h))
    case Con{+a, +r} Con{+c, +s} Con{+d, +t} 0n:
      (h1, h2) = h
      same_cell(k, a, c, d, e, q, h1)
    case Con{+a, +r} Con{+c, +s} Con{+d, +t} 1n+p:
      (y1, y2) = y
      (h1, h2) = h
      keep_at(k, r, s, t, p, e, f, y2, h2, q)
