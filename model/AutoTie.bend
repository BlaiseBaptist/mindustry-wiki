import Base
import ./Arith.bend as A
import ./AutoBoard.bend as Bo
import ./AutoDrop.bend as De
import ./AutoFire.bend as Fi
import ./AutoGoes.bend as Go
import ./AutoPaid.bend as Pd
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoSums.bend as Su
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Machine.bend as M
import ./Timing.bend as T

# Between the feeds, the blocks' updates and the evening: the same print with
# another cap on the credits, and what the head of a line is like in the evening.

# ---- Another cap ----

def Held(+a: Sp.Caps, x: Sp.Spot) -> Data:
  match x:
    case Sp.Head{fresh, +item, quick, due, +h}:
      Sp.Under(a, item, h)
    case Sp.Tail{fresh, +item, n, r, +h, from}:
      Sp.Under(a, item, h)
    case o:
      Unit

def Unders(+a: Sp.Caps, xs: +List<Sp.Spot>) -> Data:
  match xs:
    case Nil{}:
      Unit
    case Con{+x, r}:
      M.Both(Held(a, x), Unders(a, r))

def held_free(x: Sp.Spot) -> Held(Sp.Free{}, x):
  match x:
    case Sp.Melt{+fresh, +did, +out, +gg, +coal, +sand, +made, +steps, +rest}:
      Unit{}
    case Sp.Head{+fresh, +item, +quick, +due, +hh}:
      Unit{}
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      Unit{}
    case Sp.Idle{+fresh}:
      Unit{}
    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      Unit{}
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      Unit{}
    case Sp.Rest{}:
      Unit{}

def unders_free(xs: +List<Sp.Spot>) -> Unders(Sp.Free{}, xs):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      (held_free(x), unders_free(r))

def fit_cap(x: Sp.Spot, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +now: Nat, +c1: Sp.Caps, +c2: Sp.Caps, +p: B.Part, +c: B.Cell, +c0: B.Cell, +u: Held(c2, x), h: Sp.Fit(Sp.Rule{ts, o, g, vq, vs, m, owed, now, c1}, p, x, c, c0)) -> Sp.Fit(Sp.Rule{ts, o, g, vq, vs, m, owed, now, c2}, p, x, c, c0):
  match x:
    case Sp.Melt{+fresh, +did, +out, +gg, +coal, +sand, +made, +steps, +rest}:
      h
    case Sp.Head{+fresh, +item, +quick, +due, +hh}:
      (a, h1) = h
      (nm, w) = a
      ((nm, u), h1)
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      h
    case Sp.Idle{+fresh}:
      h
    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      h
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      (a, h1) = h
      (nm, w) = a
      ((nm, u), h1)
    case Sp.Rest{}:
      h

def good_cap(parts: +List<B.Part>, xs: +List<Sp.Spot>, cells: +List<B.Cell>, olds: +List<B.Cell>, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +now: Nat, +c1: Sp.Caps, +c2: Sp.Caps, +todo: +List<Nat>, +done: +List<Nat>, +k: Nat, +u: Unders(c2, xs), h: Sp.Good(parts, xs, cells, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, c1}, todo, done, k)) -> Sp.Good(parts, xs, cells, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, c2}, todo, done, k):
  match parts xs cells olds:
    case Nil{} Nil{} Nil{} Nil{}:
      Unit{}
    case Con{+p, +ps} Con{+x, +xr} Con{+c, +cs} Con{+c0, +os}:
      (u1, u2) = u
      (hd, tl) = h
      (fit, q) = hd
      ((fit_cap(x, ts, o, g, vq, vs, m, owed, now, c1, c2, p, c, c0, u1, fit), q), good_cap(ps, xr, cs, os, ts, o, g, vq, vs, m, owed, now, c1, c2, todo, done, 1n+k, u2, tl))
    case Nil{} Nil{} Nil{} Con{+c0, +os}:
      Empty.absurd(Sp.Good(Nil{}, Nil{}, Nil{}, c0 <> os, Sp.Rule{ts, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)
    case Nil{} Nil{} Con{+c, +cs} Nil{}:
      Empty.absurd(Sp.Good(Nil{}, Nil{}, c <> cs, Nil{}, Sp.Rule{ts, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)
    case Nil{} Nil{} Con{+c, +cs} Con{+c0, +os}:
      Empty.absurd(Sp.Good(Nil{}, Nil{}, c <> cs, c0 <> os, Sp.Rule{ts, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)
    case Nil{} Con{+x, +xr} Nil{} Nil{}:
      Empty.absurd(Sp.Good(Nil{}, x <> xr, Nil{}, Nil{}, Sp.Rule{ts, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)
    case Nil{} Con{+x, +xr} Nil{} Con{+c0, +os}:
      Empty.absurd(Sp.Good(Nil{}, x <> xr, Nil{}, c0 <> os, Sp.Rule{ts, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)
    case Nil{} Con{+x, +xr} Con{+c, +cs} Nil{}:
      Empty.absurd(Sp.Good(Nil{}, x <> xr, c <> cs, Nil{}, Sp.Rule{ts, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)
    case Nil{} Con{+x, +xr} Con{+c, +cs} Con{+c0, +os}:
      Empty.absurd(Sp.Good(Nil{}, x <> xr, c <> cs, c0 <> os, Sp.Rule{ts, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)
    case Con{+p, +ps} Nil{} Nil{} Nil{}:
      Empty.absurd(Sp.Good(p <> ps, Nil{}, Nil{}, Nil{}, Sp.Rule{ts, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)
    case Con{+p, +ps} Nil{} Nil{} Con{+c0, +os}:
      Empty.absurd(Sp.Good(p <> ps, Nil{}, Nil{}, c0 <> os, Sp.Rule{ts, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)
    case Con{+p, +ps} Nil{} Con{+c, +cs} Nil{}:
      Empty.absurd(Sp.Good(p <> ps, Nil{}, c <> cs, Nil{}, Sp.Rule{ts, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)
    case Con{+p, +ps} Nil{} Con{+c, +cs} Con{+c0, +os}:
      Empty.absurd(Sp.Good(p <> ps, Nil{}, c <> cs, c0 <> os, Sp.Rule{ts, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)
    case Con{+p, +ps} Con{+x, +xr} Nil{} Nil{}:
      Empty.absurd(Sp.Good(p <> ps, x <> xr, Nil{}, Nil{}, Sp.Rule{ts, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)
    case Con{+p, +ps} Con{+x, +xr} Nil{} Con{+c0, +os}:
      Empty.absurd(Sp.Good(p <> ps, x <> xr, Nil{}, c0 <> os, Sp.Rule{ts, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)
    case Con{+p, +ps} Con{+x, +xr} Con{+c, +cs} Nil{}:
      Empty.absurd(Sp.Good(p <> ps, x <> xr, c <> cs, Nil{}, Sp.Rule{ts, o, g, vq, vs, m, owed, now, c2}, todo, done, k), h)

law stand_cap:
  for +p: Pl.Plan
  for +parts: +List<B.Part>
  for +olds: +List<B.Cell>
  for +ts: M.Timing
  for +o: U32
  for +g: U32
  for +vq: Nat
  for +vs: Nat
  for +m: Nat
  for +owed: Nat
  for +now: Nat
  for +c1: Sp.Caps
  for +c2: Sp.Caps
  for +xs: +List<Sp.Spot>
  for w: B.Work
  for +u: Unders(c2, xs)
  for h: Pu.Stand(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, c1}}, None{}, xs, w)
  Pu.Stand(S.Hall{p, parts, olds, Sp.Rule{ts, o, g, vq, vs, m, owed, now, c2}}, None{}, xs, w)

def stand_cap(p, parts, olds, ts, o, g, vq, vs, m, owed, now, c1, c2, xs, w, u, h):
  match w:
    case B.Work{+cells, +done, +todo, +sold, +wrong, +lost}:
      (bl, ok) = h
      (go, re) = bl
      ((good_cap(parts, xs, cells, olds, ts, o, g, vq, vs, m, owed, now, c1, c2, todo, done, 0n, u, go), re), ok)

# ---- One head for each item ----

def lone(x: Sp.Spot, +item: M.Item) -> Bool:
  match x:
    case Sp.Head{fresh, it, quick, due, h}:
      Bool.not(M.same_item(it, item))
    case Sp.Tail{fresh, it, n, r, h, from}:
      Bool.not(M.same_item(it, item))
    case o:
      True{}

def no_more(ks: +List<Sp.Spot>, +item: M.Item) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{x, r}:
      lone(x, item) && no_more(r, item)

# The item's only head is the block j.
def solo(ks: +List<Sp.Spot>, j: Nat, +item: M.Item) -> Bool:
  match ks j:
    case Nil{} i:
      True{}
    case Con{x, r} 0n:
      no_more(r, item)
    case Con{x, r} 1n+i:
      lone(x, item) && solo(r, i, item)

def Lim(it: M.Item, item: M.Item, +c: Nat, +h: Nat) -> Data:
  match it item:
    case M.Coal{} M.Coal{}:
      T.Le(h, c)
    case M.Sand{} M.Sand{}:
      T.Le(h, c)
    case _ _:
      Unit

def Limit(+item: M.Item, +c: Nat, x: Sp.Spot) -> Data:
  match x:
    case Sp.Head{fresh, +it, quick, due, +h}:
      Lim(it, item, c, h)
    case Sp.Tail{fresh, +it, n, r, +h, from}:
      Lim(it, item, c, h)
    case o:
      Unit

def Limits(+item: M.Item, +c: Nat, xs: +List<Sp.Spot>) -> Data:
  match xs:
    case Nil{}:
      Unit
    case Con{+x, r}:
      M.Both(Limit(item, c, x), Limits(item, c, r))

def lim_other(it: M.Item, item: M.Item, +c: Nat, +h: Nat, +no: M.Yes(Bool.not(M.same_item(it, item)))) -> Lim(it, item, c, h):
  match it item:
    case M.Coal{} M.Coal{}:
      Empty.absurd(Lim(M.Coal{}, M.Coal{}, c, h), M.clash(no))
    case M.Coal{} M.Sand{}:
      Unit{}
    case M.Coal{} M.Silicon{}:
      Unit{}
    case M.Sand{} M.Coal{}:
      Unit{}
    case M.Sand{} M.Sand{}:
      Empty.absurd(Lim(M.Sand{}, M.Sand{}, c, h), M.clash(no))
    case M.Sand{} M.Silicon{}:
      Unit{}
    case M.Silicon{} M.Coal{}:
      Unit{}
    case M.Silicon{} M.Sand{}:
      Unit{}
    case M.Silicon{} M.Silicon{}:
      Unit{}

def lim_own(item: M.Item, +c: Nat, +h: Nat, +le: T.Le(h, c)) -> Lim(item, item, c, h):
  match item:
    case M.Coal{}:
      le
    case M.Sand{}:
      le
    case M.Silicon{}:
      Unit{}

def limit_lone(x: Sp.Spot, +item: M.Item, +c: Nat, +no: M.Yes(lone(Pl.kind(x), item))) -> Limit(item, c, x):
  match x:
    case Sp.Melt{+fresh, +did, +out, +gg, +coal, +sand, +made, +steps, +rest}:
      Unit{}
    case Sp.Head{+fresh, +item2, +quick, +due, +hh}:
      lim_other(item2, item, c, hh, no)
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      Unit{}
    case Sp.Idle{+fresh}:
      Unit{}
    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      Unit{}
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      lim_other(lit, item, c, lh, no)
    case Sp.Rest{}:
      Unit{}

def limits_none(xs: +List<Sp.Spot>, +item: M.Item, +c: Nat, +no: M.Yes(no_more(Pl.kinds_of(xs), item))) -> Limits(item, c, xs):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      (limit_lone(x, item, c, M.left(lone(Pl.kind(x), item), no_more(Pl.kinds_of(r), item), no)), limits_none(r, item, c, M.right(lone(Pl.kind(x), item), no_more(Pl.kinds_of(r), item), no)))

def limits_solo(xs: +List<Sp.Spot>, j: Nat, +item: M.Item, +c: Nat, +y: Sp.Spot, +no: M.Yes(solo(Pl.kinds_of(xs), j, item)), +get: {List.get(&2, Sp.Spot, xs, j) == Some{y} : Maybe<&2, Sp.Spot>}, +own: Limit(item, c, y)) -> Limits(item, c, xs):
  match xs j:
    case Nil{} i:
      Unit{}
    case Con{+x, +r} 0n:
      ((%Equal.sym(Sp.Spot, x, y, Su.some_is(~Sp.Spot, x, y, get)) : Limit(item, c, _)
        own), limits_none(r, item, c, no))
    case Con{+x, +r} 1n++i:
      (limit_lone(x, item, c, M.left(lone(Pl.kind(x), item), solo(Pl.kinds_of(r), i, item), no)), limits_solo(r, i, item, c, y, M.right(lone(Pl.kind(x), item), solo(Pl.kinds_of(r), i, item), no), get, own))

def under_two(it: M.Item, +c: Nat, +s: Nat, +h: Nat, +a: Lim(it, M.Coal{}, c, h), +b: Lim(it, M.Sand{}, s, h)) -> Sp.Under(Sp.Tied{c, s}, it, h):
  match it:
    case M.Coal{}:
      a
    case M.Sand{}:
      b
    case M.Silicon{}:
      Unit{}

def held_two(x: Sp.Spot, +c: Nat, +s: Nat, +a: Limit(M.Coal{}, c, x), +b: Limit(M.Sand{}, s, x)) -> Held(Sp.Tied{c, s}, x):
  match x:
    case Sp.Melt{+fresh, +did, +out, +gg, +coal, +sand, +made, +steps, +rest}:
      Unit{}
    case Sp.Head{+fresh, +item, +quick, +due, +hh}:
      under_two(item, c, s, hh, a, b)
    case Sp.Drain{+fresh, +quick, +side, +due, +s2}:
      Unit{}
    case Sp.Idle{+fresh}:
      Unit{}
    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      Unit{}
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      under_two(lit, c, s, lh, a, b)
    case Sp.Rest{}:
      Unit{}

def unders_two(xs: +List<Sp.Spot>, +c: Nat, +s: Nat, +a: Limits(M.Coal{}, c, xs), +b: Limits(M.Sand{}, s, xs)) -> Unders(Sp.Tied{c, s}, xs):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      (a1, a2) = a
      (b1, b2) = b
      (held_two(x, c, s, a1, b1), unders_two(r, c, s, a2, b2))

# ---- Without its credit ----

def zero_found(+e: S.Hall, +zs: +List<Sp.Spot>, +w: B.Work, +j: Nat, +fresh: Bool, +item: M.Item, +quick: Bool, +due: Dr.Due, +g: Nat, +long: Bo.Long(S.h_r(e), item, quick), +get: {List.get(&2, Sp.Spot, zs, j) == Some{Sp.Head{fresh, item, quick, due, g}} : Maybe<&2, Sp.Spot>}, +st: Pu.Stand(e, None{}, zs, w),
  fo: Sp.Found(S.h_r(e), Pu.before(None{}, Se.todo_of(w)), Se.done_of(w), j, j, Sp.Head{fresh, item, quick, due, g}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> Pu.Stand(e, None{}, List.set(&2, Sp.Spot, zs, j, Sp.Head{fresh, item, quick, due, 0n}), w):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (g1, g23) = gs
  (g2, g3) = g23
  (+fit, q) = r4
  +ru = {Bo.head_runs(S.h_r(e), p, c, c0, fresh, item, quick, due, g, fit) : Sp.Runs(S.h_r(e), item, quick, p, c, due)}
  Pd.stand_note(e, zs, w, j, p, c, c0, fresh, item, quick, due, g, 0n, get, g1, g2, g3, De.track_plain(quick, p, De.part_is(S.h_r(e), item, quick, p, c, due, ru)),
    ((Bo.head_belt(S.h_r(e), p, c, c0, fresh, item, quick, due, g, fit), Sp.under_none(Sp.r_cap(S.h_r(e)), item, g, Bo.head_under(S.h_r(e), p, c, c0, fresh, item, quick, due, g, fit))), (ru, Bo.free_calm(S.h_r(e), item, quick, due, fresh, long, Bo.runs_tall(S.h_r(e), item, quick, p, c, due, ru)))), q, st)

law zero_head:
  for +e: S.Hall
  for +zs: +List<Sp.Spot>
  for +w: B.Work
  for +j: Nat
  for +fresh: Bool
  for +item: M.Item
  for +quick: Bool
  for +due: Dr.Due
  for +g: Nat
  for +long: Bo.Long(S.h_r(e), item, quick)
  for +get: {List.get(&2, Sp.Spot, zs, j) == Some{Sp.Head{fresh, item, quick, due, g}} : Maybe<&2, Sp.Spot>}
  for +st: Pu.Stand(e, None{}, zs, w)
  Pu.Stand(e, None{}, List.set(&2, Sp.Spot, zs, j, Sp.Head{fresh, item, quick, due, 0n}), w)

def zero_head(e, zs, w, j, fresh, item, quick, due, g, long, get, st):
  zero_found(e, zs, w, j, fresh, item, quick, due, g, long, get, st, Fi.found(e, None{}, zs, w, j, Sp.Head{fresh, item, quick, due, g}, get, st))

# ---- The other head ----

def item_of(x: Sp.Spot) -> M.Item:
  match x:
    case Sp.Head{fresh, item, quick, due, h}:
      item
    case Sp.Link{fresh, item, n, odd, had, far}:
      item
    case Sp.Tail{fresh, item, n, r, h, from}:
      item
    case o:
      M.Silicon{}

def get_other(xs: +List<Sp.Spot>, i: Nat, j: Nat, +x: Sp.Spot, +y: Sp.Spot, +z: Sp.Spot, +gi: {List.get(&2, Sp.Spot, xs, i) == Some{x} : Maybe<&2, Sp.Spot>}, +gj: {List.get(&2, Sp.Spot, xs, j) == Some{y} : Maybe<&2, Sp.Spot>}, +no: M.No(M.same_item(item_of(x), item_of(y))), +si: M.Yes(M.same_item(item_of(x), item_of(x)))) -> {List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, xs, i, z), j) == Some{y} : Maybe<&2, Sp.Spot>}:
  match xs i j:
    case Nil{} a b:
      Empty.absurd({List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, Nil{}, a, z), b) == Some{y} : Maybe<&2, Sp.Spot>}, Su.none_no(~Sp.Spot, x, gi))
    case Con{+u, +r} 0n 0n:
      Empty.absurd({List.get(&2, Sp.Spot, List.set(&2, Sp.Spot, u <> r, 0n, z), 0n) == Some{y} : Maybe<&2, Sp.Spot>}, A.true_false(Equal.trans(Bool, True{}, M.same_item(item_of(x), item_of(x)), False{}, Equal.sym(Bool, M.same_item(item_of(x), item_of(x)), True{}, si),
        (%Equal.trans(Sp.Spot, y, u, x, Equal.sym(Sp.Spot, u, y, Su.some_is(~Sp.Spot, u, y, gj)), Su.some_is(~Sp.Spot, u, x, gi)) : {M.same_item(item_of(x), item_of(_)) == False{} : Bool}
          no))))
    case Con{+u, +r} 0n 1n++b:
      gj
    case Con{+u, +r} 1n++a 0n:
      gj
    case Con{+u, +r} 1n++a 1n++b:
      get_other(r, a, b, x, y, z, gi, gj, no, si)

# ---- The head by its kind ----

def Lead(+xs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +quick: Bool) -> Data:
  Sigma<&2, &2, Bool, +fresh => Sigma<&2, &2, Dr.Due, +due => Sigma<&2, &2, Nat, +h => {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Head{fresh, item, quick, due, h}} : Maybe<&2, Sp.Spot>}>>>

def is_head(x: Sp.Spot) -> Bool:
  match x:
    case Sp.Head{fresh, item, quick, due, h}:
      True{}
    case o:
      False{}

def quick_of(x: Sp.Spot) -> Bool:
  match x:
    case Sp.Head{fresh, item, quick, due, h}:
      quick
    case o:
      False{}

def head_kind(x: Sp.Spot, +xs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +quick: Bool, +gx: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +e: {Pl.kind(x) == Sp.Head{False{}, item, quick, Dr.D0{}, 0n} : Sp.Spot}) -> Lead(xs, j, item, quick):
  match x:
    case Sp.Head{+fresh, +it, +qu, +due, +h}:
      (fresh, (due, (h, (%Equal.cong(Sp.Spot, M.Item, y => item_of(y), Sp.Head{False{}, it, qu, Dr.D0{}, 0n}, Sp.Head{False{}, item, quick, Dr.D0{}, 0n}, e) : {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Head{fresh, _, quick, due, h}} : Maybe<&2, Sp.Spot>}
        %Equal.cong(Sp.Spot, Bool, y => quick_of(y), Sp.Head{False{}, it, qu, Dr.D0{}, 0n}, Sp.Head{False{}, item, quick, Dr.D0{}, 0n}, e) : {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Head{fresh, it, _, due, h}} : Maybe<&2, Sp.Spot>}
        gx))))
    case Sp.Melt{+fresh, +did, +out, +gg, +coal, +sand, +made, +steps, +rest}:
      Empty.absurd(Lead(xs, j, item, quick), M.clash(Equal.cong(Sp.Spot, Bool, y => is_head(y), Pl.kind(Sp.Melt{fresh, did, out, gg, coal, sand, made, steps, rest}), Sp.Head{False{}, item, quick, Dr.D0{}, 0n}, e)))
    case Sp.Drain{+fresh, +qu, +side, +due, +s}:
      Empty.absurd(Lead(xs, j, item, quick), M.clash(Equal.cong(Sp.Spot, Bool, y => is_head(y), Pl.kind(Sp.Drain{fresh, qu, side, due, s}), Sp.Head{False{}, item, quick, Dr.D0{}, 0n}, e)))
    case Sp.Idle{+fresh}:
      Empty.absurd(Lead(xs, j, item, quick), M.clash(Equal.cong(Sp.Spot, Bool, y => is_head(y), Pl.kind(Sp.Idle{fresh}), Sp.Head{False{}, item, quick, Dr.D0{}, 0n}, e)))
    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      Empty.absurd(Lead(xs, j, item, quick), M.clash(Equal.cong(Sp.Spot, Bool, y => is_head(y), Pl.kind(Sp.Link{fresh, lit, lk, odd, had, far}), Sp.Head{False{}, item, quick, Dr.D0{}, 0n}, e)))
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      Empty.absurd(Lead(xs, j, item, quick), M.clash(Equal.cong(Sp.Spot, Bool, y => is_head(y), Pl.kind(Sp.Tail{fresh, lit, lk, lr, lh, from}), Sp.Head{False{}, item, quick, Dr.D0{}, 0n}, e)))
    case Sp.Rest{}:
      Empty.absurd(Lead(xs, j, item, quick), M.clash(Equal.cong(Sp.Spot, Bool, y => is_head(y), Pl.kind(Sp.Rest{}), Sp.Head{False{}, item, quick, Dr.D0{}, 0n}, e)))

def lead_kind(xs: +List<Sp.Spot>, j: Nat, +ys: +List<Sp.Spot>, +n: Nat, +item: M.Item, +quick: Bool, +same: {List.get(&2, Sp.Spot, ys, n) == List.get(&2, Sp.Spot, xs, j) : Maybe<&2, Sp.Spot>}, +h: {List.get(&2, Sp.Spot, Pl.kinds_of(xs), j) == Some{Sp.Head{False{}, item, quick, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}) -> Lead(ys, n, item, quick):
  match xs j:
    case Nil{} i:
      Empty.absurd(Lead(ys, n, item, quick), Su.none_no(~Sp.Spot, Sp.Head{False{}, item, quick, Dr.D0{}, 0n}, h))
    case Con{+x, +r} 0n:
      head_kind(x, ys, n, item, quick, same, Su.some_is(~Sp.Spot, Pl.kind(x), Sp.Head{False{}, item, quick, Dr.D0{}, 0n}, h))
    case Con{+x, +r} 1n++i:
      lead_kind(r, i, ys, n, item, quick, same, h)

law lead_is:
  for +e: S.Hall
  for +v: Maybe<&2, Nat>
  for +xs: +List<Sp.Spot>
  for +w: B.Work
  for +j: Nat
  for +item: M.Item
  for +quick: Bool
  for +kj: {List.get(&2, Sp.Spot, Pl.p_kinds(S.h_p(e)), j) == Some{Sp.Head{False{}, item, quick, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}
  for +st: Pu.Stand(e, v, xs, w)
  Lead(xs, j, item, quick)

def lead_is(e, v, xs, w, j, item, quick, kj, st):
  lead_kind(xs, j, xs, j, item, quick, {==}, (%Equal.sym(+List<Sp.Spot>, Pl.kinds_of(xs), Pl.p_kinds(S.h_p(e)), Go.stand_kinds(e, v, xs, w, st)) : {List.get(&2, Sp.Spot, _, j) == Some{Sp.Head{False{}, item, quick, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}
    kj))

# ---- A phase conveyor by its kind ----

# The first block of a line, as the plan has it.
def Stem(+ks: +List<Sp.Spot>, +j: Nat, +item: M.Item, lip: Pl.Lip) -> Data:
  match lip:
    case Pl.Onto{+quick}:
      {List.get(&2, Sp.Spot, ks, j) == Some{Sp.Head{False{}, item, quick, Dr.D0{}, 0n}} : Maybe<&2, Sp.Spot>}
    case Pl.Thru{+far}:
      M.Both({List.get(&2, Sp.Spot, ks, j) == Some{Sp.Link{False{}, item, 0n, False{}, False{}, far}} : Maybe<&2, Sp.Spot>}, {List.get(&2, Sp.Spot, ks, far) == Some{Sp.Tail{False{}, item, 0n, 0n, 0n, j}} : Maybe<&2, Sp.Spot>})

def Linked(+xs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +far: Nat) -> Data:
  Sigma<&2, &2, Bool, +fresh => Sigma<&2, &2, Nat, +n => Sigma<&2, &2, Bool, +odd => Sigma<&2, &2, Bool, +had => {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Link{fresh, item, n, odd, had, far}} : Maybe<&2, Sp.Spot>}>>>>

def Tailed(+xs: +List<Sp.Spot>, +far: Nat, +item: M.Item, +from: Nat) -> Data:
  Sigma<&2, &2, Bool, +fresh => Sigma<&2, &2, Nat, +n => Sigma<&2, &2, Nat, +r => Sigma<&2, &2, Nat, +h => {List.get(&2, Sp.Spot, xs, far) == Some{Sp.Tail{fresh, item, n, r, h, from}} : Maybe<&2, Sp.Spot>}>>>>

def far_of(x: Sp.Spot) -> Nat:
  match x:
    case Sp.Link{fresh, item, n, odd, had, far}:
      far
    case Sp.Tail{fresh, item, n, r, h, from}:
      from
    case o:
      0n

def link_like(x: Sp.Spot) -> Bool:
  match x:
    case Sp.Link{fresh, item, n, odd, had, far}:
      True{}
    case o:
      False{}

def tail_like(x: Sp.Spot) -> Bool:
  match x:
    case Sp.Tail{fresh, item, n, r, h, from}:
      True{}
    case o:
      False{}

def linked_kind(x: Sp.Spot, +xs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +far: Nat, +gx: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +e: {Pl.kind(x) == Sp.Link{False{}, item, 0n, False{}, False{}, far} : Sp.Spot}) -> Linked(xs, j, item, far):
  match x:
    case Sp.Melt{+fresh, +did, +out, +gg, +coal, +sand, +made, +steps, +rest}:
      Empty.absurd(Linked(xs, j, item, far), M.clash(Equal.cong(Sp.Spot, Bool, y => link_like(y), Pl.kind(Sp.Melt{fresh, did, out, gg, coal, sand, made, steps, rest}), Sp.Link{False{}, item, 0n, False{}, False{}, far}, e)))
    case Sp.Head{+fresh, +it, +quick, +due, +hh}:
      Empty.absurd(Linked(xs, j, item, far), M.clash(Equal.cong(Sp.Spot, Bool, y => link_like(y), Pl.kind(Sp.Head{fresh, it, quick, due, hh}), Sp.Link{False{}, item, 0n, False{}, False{}, far}, e)))
    case Sp.Drain{+fresh, +quick, +side, +due, +s9}:
      Empty.absurd(Linked(xs, j, item, far), M.clash(Equal.cong(Sp.Spot, Bool, y => link_like(y), Pl.kind(Sp.Drain{fresh, quick, side, due, s9}), Sp.Link{False{}, item, 0n, False{}, False{}, far}, e)))
    case Sp.Idle{+fresh}:
      Empty.absurd(Linked(xs, j, item, far), M.clash(Equal.cong(Sp.Spot, Bool, y => link_like(y), Pl.kind(Sp.Idle{fresh}), Sp.Link{False{}, item, 0n, False{}, False{}, far}, e)))
    case Sp.Link{+fresh, +it, +k2, +odd, +had, +fa}:
      (fresh, (k2, (odd, (had, (%Equal.cong(Sp.Spot, M.Item, y => item_of(y), Sp.Link{False{}, it, 0n, False{}, False{}, fa}, Sp.Link{False{}, item, 0n, False{}, False{}, far}, e) : {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Link{fresh, _, k2, odd, had, far}} : Maybe<&2, Sp.Spot>}
        %Equal.cong(Sp.Spot, Nat, y => far_of(y), Sp.Link{False{}, it, 0n, False{}, False{}, fa}, Sp.Link{False{}, item, 0n, False{}, False{}, far}, e) : {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Link{fresh, it, k2, odd, had, _}} : Maybe<&2, Sp.Spot>}
        gx)))))
    case Sp.Tail{+fresh, +it, +k2, +r2, +h2, +fa}:
      Empty.absurd(Linked(xs, j, item, far), M.clash(Equal.cong(Sp.Spot, Bool, y => link_like(y), Pl.kind(Sp.Tail{fresh, it, k2, r2, h2, fa}), Sp.Link{False{}, item, 0n, False{}, False{}, far}, e)))
    case Sp.Rest{}:
      Empty.absurd(Linked(xs, j, item, far), M.clash(Equal.cong(Sp.Spot, Bool, y => link_like(y), Pl.kind(Sp.Rest{}), Sp.Link{False{}, item, 0n, False{}, False{}, far}, e)))

def linked_at(xs: +List<Sp.Spot>, j: Nat, +ys: +List<Sp.Spot>, +n: Nat, +item: M.Item, +far: Nat, +same: {List.get(&2, Sp.Spot, ys, n) == List.get(&2, Sp.Spot, xs, j) : Maybe<&2, Sp.Spot>}, +h: {List.get(&2, Sp.Spot, Pl.kinds_of(xs), j) == Some{Sp.Link{False{}, item, 0n, False{}, False{}, far}} : Maybe<&2, Sp.Spot>}) -> Linked(ys, n, item, far):
  match xs j:
    case Nil{} i:
      Empty.absurd(Linked(ys, n, item, far), Su.none_no(~Sp.Spot, Sp.Link{False{}, item, 0n, False{}, False{}, far}, h))
    case Con{+x, +r} 0n:
      linked_kind(x, ys, n, item, far, same, Su.some_is(~Sp.Spot, Pl.kind(x), Sp.Link{False{}, item, 0n, False{}, False{}, far}, h))
    case Con{+x, +r} 1n++i:
      linked_at(r, i, ys, n, item, far, same, h)

def linked_is(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +j: Nat, +item: M.Item, +far: Nat, +kj: {List.get(&2, Sp.Spot, Pl.p_kinds(S.h_p(e)), j) == Some{Sp.Link{False{}, item, 0n, False{}, False{}, far}} : Maybe<&2, Sp.Spot>}, +st: Pu.Stand(e, v, xs, w)) -> Linked(xs, j, item, far):
  linked_at(xs, j, xs, j, item, far, {==}, (%Equal.sym(+List<Sp.Spot>, Pl.kinds_of(xs), Pl.p_kinds(S.h_p(e)), Go.stand_kinds(e, v, xs, w, st)) : {List.get(&2, Sp.Spot, _, j) == Some{Sp.Link{False{}, item, 0n, False{}, False{}, far}} : Maybe<&2, Sp.Spot>}
    kj))

def tailed_kind(x: Sp.Spot, +xs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +from: Nat, +gx: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +e: {Pl.kind(x) == Sp.Tail{False{}, item, 0n, 0n, 0n, from} : Sp.Spot}) -> Tailed(xs, j, item, from):
  match x:
    case Sp.Melt{+fresh, +did, +out, +gg, +coal, +sand, +made, +steps, +rest}:
      Empty.absurd(Tailed(xs, j, item, from), M.clash(Equal.cong(Sp.Spot, Bool, y => tail_like(y), Pl.kind(Sp.Melt{fresh, did, out, gg, coal, sand, made, steps, rest}), Sp.Tail{False{}, item, 0n, 0n, 0n, from}, e)))
    case Sp.Head{+fresh, +it, +quick, +due, +hh}:
      Empty.absurd(Tailed(xs, j, item, from), M.clash(Equal.cong(Sp.Spot, Bool, y => tail_like(y), Pl.kind(Sp.Head{fresh, it, quick, due, hh}), Sp.Tail{False{}, item, 0n, 0n, 0n, from}, e)))
    case Sp.Drain{+fresh, +quick, +side, +due, +s9}:
      Empty.absurd(Tailed(xs, j, item, from), M.clash(Equal.cong(Sp.Spot, Bool, y => tail_like(y), Pl.kind(Sp.Drain{fresh, quick, side, due, s9}), Sp.Tail{False{}, item, 0n, 0n, 0n, from}, e)))
    case Sp.Idle{+fresh}:
      Empty.absurd(Tailed(xs, j, item, from), M.clash(Equal.cong(Sp.Spot, Bool, y => tail_like(y), Pl.kind(Sp.Idle{fresh}), Sp.Tail{False{}, item, 0n, 0n, 0n, from}, e)))
    case Sp.Link{+fresh, +it, +k2, +odd, +had, +fa}:
      Empty.absurd(Tailed(xs, j, item, from), M.clash(Equal.cong(Sp.Spot, Bool, y => tail_like(y), Pl.kind(Sp.Link{fresh, it, k2, odd, had, fa}), Sp.Tail{False{}, item, 0n, 0n, 0n, from}, e)))
    case Sp.Tail{+fresh, +it, +k2, +r2, +h2, +fa}:
      (fresh, (k2, (r2, (h2, (%Equal.cong(Sp.Spot, M.Item, y => item_of(y), Sp.Tail{False{}, it, 0n, 0n, 0n, fa}, Sp.Tail{False{}, item, 0n, 0n, 0n, from}, e) : {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Tail{fresh, _, k2, r2, h2, from}} : Maybe<&2, Sp.Spot>}
        %Equal.cong(Sp.Spot, Nat, y => far_of(y), Sp.Tail{False{}, it, 0n, 0n, 0n, fa}, Sp.Tail{False{}, item, 0n, 0n, 0n, from}, e) : {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Tail{fresh, it, k2, r2, h2, _}} : Maybe<&2, Sp.Spot>}
        gx)))))
    case Sp.Rest{}:
      Empty.absurd(Tailed(xs, j, item, from), M.clash(Equal.cong(Sp.Spot, Bool, y => tail_like(y), Pl.kind(Sp.Rest{}), Sp.Tail{False{}, item, 0n, 0n, 0n, from}, e)))

def tailed_at(xs: +List<Sp.Spot>, j: Nat, +ys: +List<Sp.Spot>, +n: Nat, +item: M.Item, +from: Nat, +same: {List.get(&2, Sp.Spot, ys, n) == List.get(&2, Sp.Spot, xs, j) : Maybe<&2, Sp.Spot>}, +h: {List.get(&2, Sp.Spot, Pl.kinds_of(xs), j) == Some{Sp.Tail{False{}, item, 0n, 0n, 0n, from}} : Maybe<&2, Sp.Spot>}) -> Tailed(ys, n, item, from):
  match xs j:
    case Nil{} i:
      Empty.absurd(Tailed(ys, n, item, from), Su.none_no(~Sp.Spot, Sp.Tail{False{}, item, 0n, 0n, 0n, from}, h))
    case Con{+x, +r} 0n:
      tailed_kind(x, ys, n, item, from, same, Su.some_is(~Sp.Spot, Pl.kind(x), Sp.Tail{False{}, item, 0n, 0n, 0n, from}, h))
    case Con{+x, +r} 1n++i:
      tailed_at(r, i, ys, n, item, from, same, h)

def tailed_is(+e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<Sp.Spot>, +w: B.Work, +j: Nat, +item: M.Item, +from: Nat, +kj: {List.get(&2, Sp.Spot, Pl.p_kinds(S.h_p(e)), j) == Some{Sp.Tail{False{}, item, 0n, 0n, 0n, from}} : Maybe<&2, Sp.Spot>}, +st: Pu.Stand(e, v, xs, w)) -> Tailed(xs, j, item, from):
  tailed_at(xs, j, xs, j, item, from, {==}, (%Equal.sym(+List<Sp.Spot>, Pl.kinds_of(xs), Pl.p_kinds(S.h_p(e)), Go.stand_kinds(e, v, xs, w, st)) : {List.get(&2, Sp.Spot, _, j) == Some{Sp.Tail{False{}, item, 0n, 0n, 0n, from}} : Maybe<&2, Sp.Spot>}
    kj))

