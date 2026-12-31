import Base
import ./Arith.bend as A
import ./AutoLine.bend as Li
import ./AutoSums.bend as Su
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenAutoBoard.bend as Bo
import ./GenAutoCert.bend as C
import ./GenAutoDoor.bend as D
import ./GenAutoGoes.bend as Go
import ./GenAutoInv.bend as In
import ./GenAutoOk.bend as Ok
import ./GenAutoPut.bend as Pu
import ./GenAutoSpot.bend as Sp
import ./GenAutoState.bend as S
import ./GenAutoStow.bend as Sw
import ./GenBlocks.bend as G
import ./GenMoves.bend as Mo
import ./GenLuck.bend as Lu
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# What is checked of every block, and what holds in every tick: the first half of AutoScene for any recipe.

def mk_of(+e: S.Hall) -> G.Maker:
  Sp.r_mk(S.h_r(e))

def k_of(+e: S.Hall) -> Nat:
  S.p_k(S.h_p(e))

# ---- How the line of an item begins ----

def is_tail(x: C.Spot, +item: Nat) -> Bool:
  match x:
    case C.Tail{fresh, it, n, r, h, from, side}:
      Nat.is_eq(it, item)
    case o:
      False{}

# The item comes over a phase conveyor.
def by_link(ks: +List<C.Spot>, +item: Nat) -> Bool:
  match ks:
    case Nil{}:
      False{}
    case Con{x, r}:
      is_tail(x, item) || by_link(r, item)

# Of a lip the sums only ask which kind it is.
def lip_of(link: Bool) -> C.Lip:
  match link:
    case True{}:
      C.Thru{0n}
    case False{}:
      C.Onto{False{}}

def brim_of(+e: S.Hall, +item: Nat) -> Nat:
  C.brim(mk_of(e), k_of(e), item, lip_of(by_link(S.p_kinds(S.h_p(e)), item)))

# ---- What is checked ----

# Where a belt gives its items.
def ends(+e: S.Hall, +i: Nat, +p: G.Part, +item: Nat) -> +List<Mo.Door>:
  D.ends(S.h_parts(e), Sp.front_of(p), Sp.rot_of(p), D.on_belt(i), item)

def SiteMake(+e: S.Hall, +i: Nat, +near: +List<B.Way>, +o: Nat, +g: Nat) -> Data:
  Sigma<&2, &2, Bool, +quick => Sigma<&2, &2, Bool, +side =>
    M.Both(M.Both(M.Yes(Sw.sort_of(List.get(&2, C.Spot, S.p_kinds(S.h_p(e)), o), quick, side)), M.Both(M.Yes(B.has_nat(S.p_outs(S.h_p(e)), o)), M.Yes(C.small(mk_of(e), Sp.r_short(S.h_r(e)), g)))),
      M.Both(M.Yes(D.all_ways(near, D.Drops{o, g, quick, side}, S.h_parts(e), i, G.makes_of(mk_of(e)))), M.Yes(D.some_way(near, D.Opens{o, side}, S.h_parts(e), i, G.makes_of(mk_of(e))))))>>

def SiteTail(+e: S.Hall, +i: Nat, +near: +List<B.Way>, +item: Nat, +side: Game.Rot) -> Data:
  M.Both(M.Both(M.Yes(Ok.used(mk_of(e), item)), M.Yes(C.line_ok(mk_of(e), k_of(e), Sp.r_short(S.h_r(e)), item, C.Thru{0n}))),
    M.Both(M.Both(M.Yes(by_link(S.p_kinds(S.h_p(e)), item)), M.Yes(Bool.not(Lu.has_dir(near, side)))),
      M.Both(M.Yes(D.all_ways(near, D.Makes{S.p_kinds(S.h_p(e)), True{}}, S.h_parts(e), i, item)), M.Yes(Ok.reaches_by(S.p_kinds(S.h_p(e)), 0n, near, S.h_parts(e), i, item)))))

def Site(+e: S.Hall, +i: Nat, +p: G.Part, x: C.Spot) -> Data:
  match x:
    case C.Make{+fresh, +did, +o, +g, +held, +steps, +rest}:
      SiteMake(e, i, Sp.near_of(p), o, g)
    case C.Head{+fresh, +item, +quick, +due, +hh}:
      M.Both(M.Both(M.Yes(Ok.used(mk_of(e), item)), M.Both(M.No(by_link(S.p_kinds(S.h_p(e)), item)), M.Yes(C.line_ok(mk_of(e), k_of(e), Sp.r_short(S.h_r(e)), item, C.Onto{quick})))),
        M.Both(M.Yes(D.every(D.Makes{S.p_kinds(S.h_p(e)), True{}}, ends(e, i, p, item))), M.Yes(D.reaches(S.p_kinds(S.h_p(e)), 0n, ends(e, i, p, item)))))
    case C.Drain{+fresh, +quick, +side, +due, +s}:
      M.Both(M.Yes(Ok.is_con(ends(e, i, p, G.makes_of(mk_of(e))))), M.Yes(D.every(D.Sells{G.makes_of(mk_of(e))}, ends(e, i, p, G.makes_of(mk_of(e))))))
    case C.Idle{+fresh}:
      Unit
    case C.Link{+fresh, +item, +n, +odd, +had, +far}:
      M.Yes(Ok.used(mk_of(e), item))
    case C.Tail{+fresh, +item, +n, +k, +g, +from, +side}:
      SiteTail(e, i, Sp.near_of(p), item, side)
    case C.Rest{}:
      Unit

def Sites(+e: S.Hall, ps: +List<G.Part>, ks: +List<C.Spot>, +i: Nat) -> Data:
  match ps ks:
    case Con{+p, pr} Con{+k, kr}:
      M.Both(Site(e, i, p, k), Sites(e, pr, kr, 1n+i))
    case _ _:
      Unit

def site_at(+e: S.Hall, ps: +List<G.Part>, ks: +List<C.Spot>, j: Nat, +i: Nat, +n: Nat, +p: G.Part, +k: C.Spot, +en: {Nat.add(j, i) == n : Nat}, +gp: {List.get(&2, G.Part, ps, j) == Some{p} : Maybe<&2, G.Part>}, +gk: {List.get(&2, C.Spot, ks, j) == Some{k} : Maybe<&2, C.Spot>}, h: Sites(e, ps, ks, i)) -> Site(e, n, p, k):
  match ps ks j:
    case Nil{} +ks +j:
      Empty.absurd(Site(e, n, p, k), Su.none_no(~G.Part, p, gp))
    case Con{+a, +pr} Nil{} +j:
      Empty.absurd(Site(e, n, p, k), Su.none_no(~C.Spot, k, gk))
    case Con{+a, +pr} Con{+b, +kr} 0n:
      (x, y) = h
      %en : Site(e, _, p, k)
      %Su.some_is(~G.Part, a, p, gp) : Site(e, i, _, k)
      %Su.some_is(~C.Spot, b, k, gk) : Site(e, i, a, _)
      x
    case Con{+a, +pr} Con{+b, +kr} 1n++m:
      (x, y) = h
      site_at(e, pr, kr, m, 1n+i, n, p, k, Equal.trans(Nat, Nat.add(m, 1n+i), 1n+Nat.add(m, i), n, A.add_succ(m, i), en), gp, gk, y)

def site_kind(+e: S.Hall, +i: Nat, +p: G.Part, x: C.Spot, +h: Site(e, i, p, In.kind(x))) -> Site(e, i, p, x):
  match x:
    case C.Make{+fresh, +did, +o, +g, +held, +steps, +rest}:
      h
    case C.Head{+fresh, +item, +quick, +due, +hh}:
      h
    case C.Drain{+fresh, +quick, +side, +due, +s}:
      h
    case C.Idle{+fresh}:
      Unit{}
    case C.Link{+fresh, +item, +n, +odd, +had, +far}:
      h
    case C.Tail{+fresh, +item, +n, +k, +g, +from, +side}:
      h
    case C.Rest{}:
      Unit{}

# With one maker short of the item, the line and the makers have less than brim: for every used item from i on.
def tight_all(n: Nat, +i: Nat, +e: S.Hall) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n+r:
      (Bool.not(Ok.used(mk_of(e), i)) || Ok.tight(mk_of(e), k_of(e), S.p_kinds(S.h_p(e)), i, lip_of(by_link(S.p_kinds(S.h_p(e)), i)))) && tight_all(r, 1n+i, e)

# The numbers of the print.
def Numbers(+e: S.Hall) -> Data:
  M.Both(M.Both(T.Le(1n, Sp.r_m(S.h_r(e))), T.Le(Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), k_of(e)))),
    M.Both({Ok.makers_in(S.p_kinds(S.h_p(e))) == k_of(e) : Nat}, M.Yes(tight_all(M.len(G.needs_of(mk_of(e))), 0n, e))))

# No phase conveyor had an update before.
def Bare(cs: +List<G.Cell>) -> Data:
  match cs:
    case Nil{}:
      Unit
    case Con{+c, r}:
      M.Both({Sp.had_of(c) == False{} : Bool}, Bare(r))

# Without power it is the first tick.
def Lit(+warm: Bool, +cs: +List<G.Cell>) -> Data:
  St.OneOf({warm == True{} : Bool}, Bare(cs))

def bare_get(cs: +List<G.Cell>, i: Nat, +c: G.Cell, +get: {List.get(&2, G.Cell, cs, i) == Some{c} : Maybe<&2, G.Cell>}, h: Bare(cs)) -> {Sp.had_of(c) == False{} : Bool}:
  match cs i:
    case Nil{} +i:
      Empty.absurd({Sp.had_of(c) == False{} : Bool}, Su.none_no(~G.Cell, c, get))
    case Con{+x, +r} 0n:
      (a, b) = h
      %Su.some_is(~G.Cell, x, c, get) : {Sp.had_of(_) == False{} : Bool}
      a
    case Con{+x, +r} 1n++i:
      (a, b) = h
      bare_get(r, i, c, get, b)

# z: the sizes of belts.
def Firm(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes) -> Data:
  M.Both(M.Both(Pu.Gears(S.h_r(e), z), M.Both({B.fire_of(t) == Nat.is_eq(B.rem5(Sp.r_now(S.h_r(e))), 0n) : Bool}, Lit(B.warm_of(t), S.h_olds(e)))), M.Both(Numbers(e), Sites(e, S.h_parts(e), S.p_kinds(S.h_p(e)), 0n)))

def firm_site(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, +w: G.Work, +i: Nat, +p: G.Part, +x: C.Spot, +gp: {List.get(&2, G.Part, S.h_parts(e), i) == Some{p} : Maybe<&2, G.Part>}, +gx: {List.get(&2, C.Spot, xs, i) == Some{x} : Maybe<&2, C.Spot>}, +st: Pu.Stand(e, v, xs, w), h: Firm(e, t, z)) -> Site(e, i, p, x):
  (a, b) = h
  (n, si) = b
  site_kind(e, i, p, x, site_at(e, S.h_parts(e), S.p_kinds(S.h_p(e)), i, 0n, i, p, In.kind(x), A.add_zero(i), gp,
    (%Go.stand_kinds(e, v, xs, w, st) : {List.get(&2, C.Spot, _, i) == Some{In.kind(x)} : Maybe<&2, C.Spot>}
      S.kinds_get(xs, i, x, gx)), si))

# ---- What the credit of a line may be ----

def eight(+n: Nat, +m: Nat, +w: Nat) -> {Nat.mul(n, Nat.mul(m, w)) == Nat.mul(m, Nat.mul(n, w)) : Nat}:
  Equal.trans(Nat, Nat.mul(n, Nat.mul(m, w)), Nat.mul(Nat.mul(n, m), w), Nat.mul(m, Nat.mul(n, w)), Equal.sym(Nat, Nat.mul(Nat.mul(n, m), w), Nat.mul(n, Nat.mul(m, w)), A.mul_assoc(n, m, w)),
    Equal.trans(Nat, Nat.mul(Nat.mul(n, m), w), Nat.mul(Nat.mul(m, n), w), Nat.mul(m, Nat.mul(n, w)), Equal.cong(Nat, Nat, x => Nat.mul(x, w), Nat.mul(n, m), Nat.mul(m, n), A.mul_comm(n, m)), A.mul_assoc(m, n, w)))

# st: updates, n: of the item in a craft, y: the items that have to last for them.
def spare_num(+owed: Nat, +m: Nat, +k: Nat, +n: Nat, +t: Nat, +st: Nat, +y: Nat, +hw: T.Le(owed, Nat.mul(m, k)), +h: T.Le(Nat.mul(st, Nat.mul(k, n)), Nat.mul(y, t))) -> T.Le(Nat.mul(st, Nat.mul(n, owed)), Nat.mul(y, Nat.mul(m, t))):
  +a = {A.mul_le_mul_l(st, Nat.mul(n, owed), Nat.mul(n, Nat.mul(m, k)), A.mul_le_mul_l(n, owed, Nat.mul(m, k), hw)) : T.Le(Nat.mul(st, Nat.mul(n, owed)), Nat.mul(st, Nat.mul(n, Nat.mul(m, k))))}
  +b = {A.mul_le_mul_l(m, Nat.mul(st, Nat.mul(k, n)), Nat.mul(y, t), h) : T.Le(Nat.mul(m, Nat.mul(st, Nat.mul(k, n))), Nat.mul(m, Nat.mul(y, t)))}
  +c = {Equal.trans(Nat, Nat.mul(st, Nat.mul(n, Nat.mul(m, k))), Nat.mul(st, Nat.mul(m, Nat.mul(k, n))), Nat.mul(m, Nat.mul(st, Nat.mul(k, n))),
    Equal.cong(Nat, Nat, z => Nat.mul(st, z), Nat.mul(n, Nat.mul(m, k)), Nat.mul(m, Nat.mul(k, n)), Equal.trans(Nat, Nat.mul(n, Nat.mul(m, k)), Nat.mul(m, Nat.mul(n, k)), Nat.mul(m, Nat.mul(k, n)), eight(n, m, k), Equal.cong(Nat, Nat, z => Nat.mul(m, z), Nat.mul(n, k), Nat.mul(k, n), A.mul_comm(n, k)))),
    eight(st, m, Nat.mul(k, n))) : {Nat.mul(st, Nat.mul(n, Nat.mul(m, k))) == Nat.mul(m, Nat.mul(st, Nat.mul(k, n))) : Nat}}
  A.le_trans(Nat.mul(st, Nat.mul(n, owed)), Nat.mul(m, Nat.mul(st, Nat.mul(k, n))), Nat.mul(y, Nat.mul(m, t)), (%c : T.Le(Nat.mul(st, Nat.mul(n, owed)), _)
    a), (%Equal.sym(Nat, Nat.mul(y, Nat.mul(m, t)), Nat.mul(m, Nat.mul(y, t)), eight(y, m, t)) : T.Le(Nat.mul(m, Nat.mul(st, Nat.mul(k, n))), _)
      b))

def far_ok(+mk: G.Maker, +k: Nat, +short: Nat, +item: Nat, quick: Bool, +h: M.Yes(C.line_ok(mk, k, short, item, C.Onto{quick}))) -> M.Yes(C.spare(mk, k, item, Li.wait(Bo.top(quick), C.room(quick, False{})), 4n)):
  match quick:
    case True{}:
      M.left(C.spare(mk, k, item, Nat.sub(1n+Nat.add(C.whole(True{}), Nat.add(C.apart(True{}), C.apart(True{}))), C.room(True{}, False{})), 4n), (C.plenty(mk, k, short, item, C.Onto{True{}}, Nat.sub(C.whole(True{}), C.room(True{}, False{})), 7n) && C.plenty(mk, k, short, item, C.Onto{True{}}, Nat.sub(Nat.add(C.whole(True{}), C.apart(True{})), C.room(True{}, False{})), 8n)),
        M.right(C.spare(mk, k, item, Nat.sub(1n+C.whole(True{}), C.room(True{}, False{})), 1n), C.spare(mk, k, item, Nat.sub(1n+Nat.add(C.whole(True{}), Nat.add(C.apart(True{}), C.apart(True{}))), C.room(True{}, False{})), 4n) && (C.plenty(mk, k, short, item, C.Onto{True{}}, Nat.sub(C.whole(True{}), C.room(True{}, False{})), 7n) && C.plenty(mk, k, short, item, C.Onto{True{}}, Nat.sub(Nat.add(C.whole(True{}), C.apart(True{})), C.room(True{}, False{})), 8n)),
          M.right(C.spare(mk, k, item, C.apart(True{}), 1n), C.spare(mk, k, item, Nat.sub(1n+C.whole(True{}), C.room(True{}, False{})), 1n) && (C.spare(mk, k, item, Nat.sub(1n+Nat.add(C.whole(True{}), Nat.add(C.apart(True{}), C.apart(True{}))), C.room(True{}, False{})), 4n) && (C.plenty(mk, k, short, item, C.Onto{True{}}, Nat.sub(C.whole(True{}), C.room(True{}, False{})), 7n) && C.plenty(mk, k, short, item, C.Onto{True{}}, Nat.sub(Nat.add(C.whole(True{}), C.apart(True{})), C.room(True{}, False{})), 8n))), h)))
    case False{}:
      M.left(C.spare(mk, k, item, Nat.sub(1n+Nat.add(C.whole(False{}), Nat.add(C.apart(False{}), C.apart(False{}))), C.room(False{}, False{})), 4n), (C.plenty(mk, k, short, item, C.Onto{False{}}, Nat.sub(C.whole(False{}), C.room(False{}, False{})), 7n) && C.plenty(mk, k, short, item, C.Onto{False{}}, Nat.sub(Nat.add(C.whole(False{}), C.apart(False{})), C.room(False{}, False{})), 8n)),
        M.right(C.spare(mk, k, item, Nat.sub(1n+C.whole(False{}), C.room(False{}, False{})), 1n), C.spare(mk, k, item, Nat.sub(1n+Nat.add(C.whole(False{}), Nat.add(C.apart(False{}), C.apart(False{}))), C.room(False{}, False{})), 4n) && (C.plenty(mk, k, short, item, C.Onto{False{}}, Nat.sub(C.whole(False{}), C.room(False{}, False{})), 7n) && C.plenty(mk, k, short, item, C.Onto{False{}}, Nat.sub(Nat.add(C.whole(False{}), C.apart(False{})), C.room(False{}, False{})), 8n)),
          M.right(C.spare(mk, k, item, C.apart(False{}), 1n), C.spare(mk, k, item, Nat.sub(1n+C.whole(False{}), C.room(False{}, False{})), 1n) && (C.spare(mk, k, item, Nat.sub(1n+Nat.add(C.whole(False{}), Nat.add(C.apart(False{}), C.apart(False{}))), C.room(False{}, False{})), 4n) && (C.plenty(mk, k, short, item, C.Onto{False{}}, Nat.sub(C.whole(False{}), C.room(False{}, False{})), 7n) && C.plenty(mk, k, short, item, C.Onto{False{}}, Nat.sub(Nat.add(C.whole(False{}), C.apart(False{})), C.room(False{}, False{})), 8n))), h)))

def far_is(+r: Sp.Rule, +item: Nat, +quick: Bool, +k: Nat, +hw: T.Le(Sp.r_owed(r), Nat.mul(Sp.r_m(r), k)), +h: M.Yes(C.line_ok(Sp.r_mk(r), k, Sp.r_short(r), item, C.Onto{quick}))) -> T.Le(Nat.mul(Li.wait(Bo.top(quick), C.room(quick, False{})), Sp.item_owed(r, item)), Nat.mul(4n, Sp.item_worth(r))):
  spare_num(Sp.r_owed(r), Sp.r_m(r), k, C.need(Sp.r_mk(r), item), G.ticks_of(Sp.r_mk(r)), Li.wait(Bo.top(quick), C.room(quick, False{})), 4n, hw, far_ok(Sp.r_mk(r), k, Sp.r_short(r), item, quick, h))

def long_is(+r: Sp.Rule, +item: Nat, +quick: Bool, +k: Nat, +hw: T.Le(Sp.r_owed(r), Nat.mul(Sp.r_m(r), k)), +h: M.Yes(C.line_ok(Sp.r_mk(r), k, Sp.r_short(r), item, C.Onto{quick}))) -> Bo.Long(r, item, quick):
  A.le_trans(Nat.mul(Li.wait(Bo.top(quick), C.room(quick, False{})), Sp.item_owed(r, item)), Nat.mul(4n, Sp.item_worth(r)), Nat.mul(5n, Sp.item_worth(r)), far_is(r, item, quick, k, hw, h),
    A.mul_le_mul_r(4n, 5n, Sp.item_worth(r), {==}))

# ---- One number at a time ----

def firm_gears(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, h: Firm(e, t, z)) -> Pu.Gears(S.h_r(e), z):
  (a, b) = h
  (c, d) = a
  c

def firm_fire(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, h: Firm(e, t, z)) -> {B.fire_of(t) == Nat.is_eq(B.rem5(Sp.r_now(S.h_r(e))), 0n) : Bool}:
  (a, b) = h
  (c, d) = a
  (f, l) = d
  f

def firm_lit(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, h: Firm(e, t, z)) -> Lit(B.warm_of(t), S.h_olds(e)):
  (a, b) = h
  (c, d) = a
  (f, l) = d
  l

def firm_some(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, h: Firm(e, t, z)) -> T.Le(1n, Sp.r_m(S.h_r(e))):
  (a, b) = h
  (n, s) = b
  (n1, n2) = n
  (c, d) = n1
  c

def firm_owed(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, h: Firm(e, t, z)) -> T.Le(Sp.r_owed(S.h_r(e)), Nat.mul(Sp.r_m(S.h_r(e)), S.p_k(S.h_p(e)))):
  (a, b) = h
  (n, s) = b
  (n1, n2) = n
  (c, d) = n1
  d

def firm_makes(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, h: Firm(e, t, z)) -> {Ok.makers_in(S.p_kinds(S.h_p(e))) == k_of(e) : Nat}:
  (a, b) = h
  (n, s) = b
  (n1, n2) = n
  (c, d) = n2
  c

def firm_tight(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, h: Firm(e, t, z)) -> M.Yes(tight_all(M.len(G.needs_of(mk_of(e))), 0n, e)):
  (a, b) = h
  (n, s) = b
  (n1, n2) = n
  (c, d) = n2
  d

def or_yes(a: Bool, +b: Bool, +ya: M.Yes(a), +h: M.Yes(Bool.not(a) || b)) -> M.Yes(b):
  match a:
    case True{}:
      h
    case False{}:
      Empty.absurd(M.Yes(b), M.clash(ya))

def tight_of(+e: S.Hall, +i: Nat) -> Bool:
  Ok.tight(mk_of(e), k_of(e), S.p_kinds(S.h_p(e)), i, lip_of(by_link(S.p_kinds(S.h_p(e)), i)))

def tight_get(n: Nat, +i: Nat, j: Nat, +e: S.Hall, +item: Nat, +en: {Nat.add(j, i) == item : Nat}, +lt: M.Yes(Nat.is_lt(j, n)), +us: M.Yes(Ok.used(mk_of(e), item)), +h: M.Yes(tight_all(n, i, e))) -> M.Yes(tight_of(e, item)):
  match n j:
    case 0n 0n:
      Empty.absurd(M.Yes(tight_of(e, item)), M.clash(lt))
    case 0n 1n+m:
      Empty.absurd(M.Yes(tight_of(e, item)), M.clash(lt))
    case 1n++r 0n:
      or_yes(Ok.used(mk_of(e), item), tight_of(e, item), us, (%en : M.Yes(Bool.not(Ok.used(mk_of(e), _)) || tight_of(e, _))
        M.left(Bool.not(Ok.used(mk_of(e), i)) || tight_of(e, i), tight_all(r, 1n+i, e), h)))
    case 1n++r 1n++m:
      tight_get(r, 1n+i, m, e, item, Equal.trans(Nat, Nat.add(m, 1n+i), 1n+Nat.add(m, i), item, A.add_succ(m, i), en), lt, us, M.right(Bool.not(Ok.used(mk_of(e), i)) || tight_of(e, i), tight_all(r, 1n+i, e), h))

# For an item that is used the print is tight.
def firm_room(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +item: Nat, +us: M.Yes(Ok.used(mk_of(e), item)), h: Firm(e, t, z)) -> M.Yes(tight_of(e, item)):
  tight_get(M.len(G.needs_of(mk_of(e))), 0n, item, e, item, A.add_zero(item), M.left(Nat.is_lt(item, M.len(G.needs_of(mk_of(e)))), Nat.is_le(1n, C.need(mk_of(e), item)), us), us, firm_tight(e, t, z, h))
