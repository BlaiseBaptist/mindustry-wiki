import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorBan.bend as J
import ./FloorDoom.bend as X
import ./FloorCalm.bend as Cm
import ./FloorFine.bend as FF
import ./FloorKeep.bend as E
import ./FloorMate.bend as H
import ./FloorMates.bend as C
import ./FloorMore.bend as F
import ./FloorMove.bend as V
import ./FloorPace.bend as P
import ./FloorPick.bend as K
import ./FloorPlan.bend as N
import ./FloorQueue.bend as Q
import ./FloorRoom.bend as R
import ./FloorSite.bend as Si
import ./FloorSlow.bend as Z
import ./FloorStir.bend as ST
import ./FloorTouch.bend as T
import ./FloorTurns.bend as Tu
import ./FloorWait.bend as Wa
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M

# THE QUIET STATE, visit by visit. The names are those of FloorCalm.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

def Two(A: Data, B: Data) -> Data:
  M.Both(A, B)

def not_no(b: Bool, +e: No(b)) -> Yes(Bool.not(b)):
  %Equal.sym(Bool, b, False{}, e) : Yes(Bool.not(_))
  {==}

def no_not(b: Bool, e: Yes(Bool.not(b))) -> No(b):
  match b:
    case True{}:
      Empty.absurd(No(True{}), M.clash(e))
    case False{}:
      {==}

# ---- The unloader's list ----

def beside(+to: Nat, +i: Nat, +js: +List<Nat>) -> Bool:
  E.in_list(to, i <> js)

def fresh(p: B.Partner, +i: Nat, +js: +List<Nat>) -> Bool:
  match p:
    case B.Partner{+to, dir, used}:
      Bool.and(Nat.is_eq(used, 0n), beside(to, i, js))

def all_fresh(ps: +List<B.Partner>, +i: Nat, +js: +List<Nat>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, r}:
      Bool.and(fresh(p, i, js), all_fresh(r, i, js))

def Slot(b: Bool, +p: B.Partner, +r: +List<B.Partner>, +o: Nat, +rot: Game.Rot, +ud: Nat, +i: Nat, +js: +List<Nat>, more: Data) -> Data:
  match b:
    case True{}:
      Two({p == B.Partner{o, rot, 1n+ud} : B.Partner}, Yes(all_fresh(r, i, js)))
    case False{}:
      Two(Yes(fresh(p, i, js)), more)

# o once, unused for longest; every other is one of the machines.
def Shape(ps: +List<B.Partner>, +o: Nat, +rot: Game.Rot, +ud: Nat, +i: Nat, +js: +List<Nat>) -> Data:
  match ps:
    case Nil{}:
      Empty
    case Con{+p, +r}:
      Sigma<&2, &2, Bool, b => Slot(b, p, r, o, rot, ud, i, js, Shape(r, o, rot, ud, i, js))>

# What the list needs of a machine's cell.
def decent(+gr: G.Grain, +go: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +to: Nat) -> Bool:
  Bool.and(Bool.not(G.gives_at(List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cells, to), go)), V.solid(gr, List.get(&2, G.Cell, cells, to)))

def decents(js: +List<Nat>, +gr: G.Grain, +go: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>) -> Bool:
  match js:
    case Nil{}:
      True{}
    case Con{j, r}:
      Bool.and(decent(gr, go, parts, cells, j), decents(r, gr, go, parts, cells))

def decent_at(js: +List<Nat>, +gr: G.Grain, +go: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +to: Nat, +l: Yes(E.in_list(to, js)), +y: Yes(decents(js, gr, go, parts, cells))) -> Yes(decent(gr, go, parts, cells, to)):
  match js:
    case Nil{}:
      Empty.absurd(Yes(decent(gr, go, parts, cells, to)), M.clash(l))
    case Con{+j, +r}:
      +a = {decent(gr, go, parts, cells, j) : Bool}
      +b = {decents(r, gr, go, parts, cells) : Bool}
      T.either(Nat.is_eq(to, j), E.in_list(to, r), Yes(decent(gr, go, parts, cells, to)), l, e => (%Equal.sym(Nat, to, j, A.eq_of_is_eq(to, j, e)) : Yes(decent(gr, go, parts, cells, _)); R.and_l(a, b, y)),
        z => decent_at(r, gr, go, parts, cells, to, z, R.and_r(a, b, y)))

def fresh_other(p: B.Partner, +gr: G.Grain, +go: Nat, +o: Nat, +i: Nat, +js: +List<Nat>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: Yes(fresh(p, i, js)), +y: Yes(decents(i <> js, gr, go, parts, cells))) -> Yes(K.other(gr, go, p, o, parts, cells)):
  match p:
    case B.Partner{+to, +dir, +used}:
      +g = {Bool.not(G.gives_at(List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cells, to), go)) : Bool}
      +s = {V.solid(gr, List.get(&2, G.Cell, cells, to)) : Bool}
      R.and_i(Nat.is_eq(used, 0n), g, R.and_l(Nat.is_eq(used, 0n), beside(to, i, js), f), R.and_l(g, s, decent_at(i <> js, gr, go, parts, cells, to, R.and_r(Nat.is_eq(used, 0n), beside(to, i, js), f), y)))

def fresh_others(ps: +List<B.Partner>, +gr: G.Grain, +go: Nat, +o: Nat, +i: Nat, +js: +List<Nat>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: Yes(all_fresh(ps, i, js)), +y: Yes(decents(i <> js, gr, go, parts, cells))) -> Yes(K.others(gr, go, ps, o, parts, cells)):
  match ps:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      R.and_i(K.other(gr, go, p, o, parts, cells), K.others(gr, go, r, o, parts, cells), fresh_other(p, gr, go, o, i, js, parts, cells, R.and_l(fresh(p, i, js), all_fresh(r, i, js), f), y),
        fresh_others(r, gr, go, o, i, js, parts, cells, R.and_r(fresh(p, i, js), all_fresh(r, i, js), f), y))

def line_slot(b: Bool, +p: B.Partner, +r: +List<B.Partner>, +o: Nat, +rot: Game.Rot, +ud: Nat, +i: Nat, +js: +List<Nat>, +gr: G.Grain, +go: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +y: Yes(decents(i <> js, gr, go, parts, cells)),
  s: Slot(b, p, r, o, rot, ud, i, js, Shape(r, o, rot, ud, i, js)), next: Shape(r, o, rot, ud, i, js) -> K.Line(gr, go, r, o, rot, ud, parts, cells)) -> K.Slot(gr, go, b, p, r, o, rot, ud, parts, cells, K.Line(gr, go, r, o, rot, ud, parts, cells)):
  match b:
    case True{}:
      (e, f) = s
      (e, fresh_others(r, gr, go, o, i, js, parts, cells, f, y))
    case False{}:
      (f, m) = s
      (fresh_other(p, gr, go, o, i, js, parts, cells, f, y), next(m))

def line_of(ps: +List<B.Partner>, +o: Nat, +rot: Game.Rot, +ud: Nat, +i: Nat, +js: +List<Nat>, +gr: G.Grain, +go: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +y: Yes(decents(i <> js, gr, go, parts, cells)), s: Shape(ps, o, rot, ud, i, js)) -> K.Line(gr, go, ps, o, rot, ud, parts, cells):
  match ps:
    case Nil{}:
      s
    case Con{+p, +r}:
      (+b, z) = s
      (b, line_slot(b, p, r, o, rot, ud, i, js, gr, go, parts, cells, y, z, m => line_of(r, o, rot, ud, i, js, gr, go, parts, cells, y, m)))

def solid_fresh(ps: +List<B.Partner>, +gr: G.Grain, +go: Nat, +i: Nat, +js: +List<Nat>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: Yes(all_fresh(ps, i, js)), +y: Yes(decents(i <> js, gr, go, parts, cells))) -> Yes(V.solids(gr, ps, cells)):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, +used}, +r}:
      +g = {Bool.not(G.gives_at(List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cells, to), go)) : Bool}
      +s = {V.solid(gr, List.get(&2, G.Cell, cells, to)) : Bool}
      +f1 = {Bool.and(Nat.is_eq(used, 0n), beside(to, i, js)) : Bool}
      R.and_i(s, V.solids(gr, r, cells), R.and_r(g, s, decent_at(i <> js, gr, go, parts, cells, to, R.and_r(Nat.is_eq(used, 0n), beside(to, i, js), R.and_l(f1, all_fresh(r, i, js), f)), y)),
        solid_fresh(r, gr, go, i, js, parts, cells, R.and_r(f1, all_fresh(r, i, js), f), y))

def solid_slot(b: Bool, p: B.Partner, +r: +List<B.Partner>, +o: Nat, +rot: Game.Rot, +ud: Nat, +i: Nat, +js: +List<Nat>, +gr: G.Grain, +go: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +nap: Nat, +eo: {List.get(&2, G.Cell, cells, o) == Some{G.Belt{G.Empty{}, M.one(), nap}} : Maybe<&2, G.Cell>},
  +y: Yes(decents(i <> js, gr, go, parts, cells)), s: Slot(b, p, r, o, rot, ud, i, js, Shape(r, o, rot, ud, i, js)), next: Shape(r, o, rot, ud, i, js) -> Yes(V.solids(gr, r, cells))) -> Yes(V.solids(gr, p <> r, cells)):
  match b p:
    case True{} +p:
      (e, f) = s
      %Equal.sym(B.Partner, p, B.Partner{o, rot, 1n+ud}, e) : Yes(V.solids(gr, _ <> r, cells))
      %Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, cells, o), Some{G.Belt{G.Empty{}, M.one(), nap}}, eo) : Yes(Bool.and(V.solid(gr, _), V.solids(gr, r, cells)))
      solid_fresh(r, gr, go, i, js, parts, cells, f, y)
    case False{} B.Partner{+to, +dir, +used}:
      (f, m) = s
      +g = {Bool.not(G.gives_at(List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cells, to), go)) : Bool}
      +t = {V.solid(gr, List.get(&2, G.Cell, cells, to)) : Bool}
      R.and_i(t, V.solids(gr, r, cells), R.and_r(g, t, decent_at(i <> js, gr, go, parts, cells, to, R.and_r(Nat.is_eq(used, 0n), beside(to, i, js), f), y)), next(m))

def solids_of(ps: +List<B.Partner>, +o: Nat, +rot: Game.Rot, +ud: Nat, +i: Nat, +js: +List<Nat>, +gr: G.Grain, +go: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +nap: Nat, +eo: {List.get(&2, G.Cell, cells, o) == Some{G.Belt{G.Empty{}, M.one(), nap}} : Maybe<&2, G.Cell>},
  +y: Yes(decents(i <> js, gr, go, parts, cells)), s: Shape(ps, o, rot, ud, i, js)) -> Yes(V.solids(gr, ps, cells)):
  match ps:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      (+b, z) = s
      solid_slot(b, p, r, o, rot, ud, i, js, gr, go, parts, cells, nap, eo, y, z, m => solids_of(r, o, rot, ud, i, js, gr, go, parts, cells, nap, eo, y, m))

# The machines beside it are decent.
def mate_decent(p: Maybe<&2, G.Part>, c: Maybe<&2, G.Cell>, +gz: G.Grain, +mk: G.Maker, +go: Nat, +n: Nat, +a: Nat, +rk: Nat, +ov: Yes(H.oven_ok(p, G.whole_of(mk))), +fl: Yes(B.has(G.fill_of(mk))), +u: Yes(H.mate(c, mk, go, n, a, rk))) -> Yes(Bool.and(Bool.not(G.gives_at(p, c, go)), V.solid(gz, c))):
  match p c:
    case Some{G.Oven{powered, late, gain, full, near}} Some{G.Craft{+m, +held, +q, +turn}}:
      +ga = {L.same_maker(m, mk) : Bool}
      +gb = {Z.same_len(held, G.needs_of(mk)) : Bool}
      +gc = {Nat.is_eq(G.nth0(held, go), 0n) : Bool}
      +gd = {P.pace(n, a, rk, Z.all(held), q) : Bool}
      R.and_i(Bool.not(Bool.not(gc)), B.has(G.fill_of(m)), (%Equal.sym(Bool, gc, True{}, R.and_l(gc, gd, R.and_r(Bool.and(ga, gb), Bool.and(gc, gd), u))) : Yes(Bool.not(Bool.not(_))); {==}),
        (%Equal.sym(G.Maker, m, mk, Si.maker_sound(m, mk, R.and_l(ga, gb, R.and_l(Bool.and(ga, gb), Bool.and(gc, gd), u)))) : Yes(B.has(G.fill_of(_))); fl))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} None{}:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Oven{powered, late, gain, full, near}}, None{}, go)), V.solid(gz, None{}))), M.clash(u))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Belt{+load, +low, +nap}}:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Oven{powered, late, gain, full, near}}, Some{G.Belt{load, low, nap}}, go)), V.solid(gz, Some{G.Belt{load, low, nap}}))), M.clash(u))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Oven{powered, late, gain, full, near}}, Some{G.Held{it, fr, gt, ag, ts}}, go)), V.solid(gz, Some{G.Held{it, fr, gt, ag, ts}}))), M.clash(u))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Oven{powered, late, gain, full, near}}, Some{G.Lanes{sn, e1, n1, w1, s1}}, go)), V.solid(gz, Some{G.Lanes{sn, e1, n1, w1, s1}}))), M.clash(u))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Oven{powered, late, gain, full, near}}, Some{G.Stock{hd, tk, tn, bf, ct, hh}}, go)), V.solid(gz, Some{G.Stock{hd, tk, tn, bf, ct, hh}}))), M.clash(u))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Flips{+e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Oven{powered, late, gain, full, near}}, Some{G.Flips{e1, n1, w1, s1}}, go)), V.solid(gz, Some{G.Flips{e1, n1, w1, s1}}))), M.clash(u))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Lift{+tm, +ls, +pp}}:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Oven{powered, late, gain, full, near}}, Some{G.Lift{tm, ls, pp}}, go)), V.solid(gz, Some{G.Lift{tm, ls, pp}}))), M.clash(u))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Oven{powered, late, gain, full, near}}, Some{G.Tray{ls, ct, fl, cl, wm, tn}}, go)), V.solid(gz, Some{G.Tray{ls, ct, fl, cl, wm, tn}}))), M.clash(u))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Still{}}:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Oven{powered, late, gain, full, near}}, Some{G.Still{}}, go)), V.solid(gz, Some{G.Still{}}))), M.clash(u))
    case None{} +c:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(None{}, c, go)), V.solid(gz, c))), M.clash(ov))
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}} +c:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Track{sp, ar, ro, fr, al}}, c, go)), V.solid(gz, c))), M.clash(ov))
    case Some{G.Hub{+nr}} +c:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Hub{nr}}, c, go)), V.solid(gz, c))), M.clash(ov))
    case Some{G.Cross{+nr}} +c:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Cross{nr}}, c, go)), V.solid(gz, c))), M.clash(ov))
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}} +c:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Span{ph, pw, tt, op, nr}}, c, go)), V.solid(gz, c))), M.clash(ov))
    case Some{G.Gate{+kd, +it, +nr}} +c:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Gate{kd, it, nr}}, c, go)), V.solid(gz, c))), M.clash(ov))
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}} +c:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Lifter{it, ks, gr, un, fu}}, c, go)), V.solid(gz, c))), M.clash(ov))
    case Some{G.Stack{+dk, +fr, +nr}} +c:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Stack{dk, fr, nr}}, c, go)), V.solid(gz, c))), M.clash(ov))
    case Some{G.Sink{+gl}} +c:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Sink{gl}}, c, go)), V.solid(gz, c))), M.clash(ov))
    case Some{G.Fixed{}} +c:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Fixed{}}, c, go)), V.solid(gz, c))), M.clash(ov))

def mates_decent(js: +List<Nat>, +w: G.Work, +parts: +List<G.Part>, +h: Nat, +mk: G.Maker, +go: Nat, +n0: Nat, +rk: Nat, +gr: G.Grain, +ps: +List<B.Partner>, +fl: Yes(B.has(G.fill_of(mk))), +ov: Yes(C.ovens(js, parts, mk, gr, go, ps)), +u: Yes(C.mates(js, w, h, mk, go, n0, rk))) -> Yes(decents(js, gr, go, parts, G.cells_of(w))):
  match js:
    case Nil{}:
      {==}
    case Con{+j, +q}:
      +pj = {List.get(&2, G.Part, parts, j) : Maybe<&2, G.Part>}
      +dh = {Q.spots(h, X.done_of(w)) : Nat}
      +dj = {Q.spots(j, X.done_of(w)) : Nat}
      +a = {C.one_at(w, h, mk, go, n0, rk, j) : Bool}
      +b = {C.mates(q, w, h, mk, go, n0, rk) : Bool}
      +o1 = {H.oven_ok(pj, G.whole_of(mk)) : Bool}
      +o2 = {K.listed(gr, go, ps, j) : Bool}
      +o3 = {C.ovens(q, parts, mk, gr, go, ps) : Bool}
      R.and_i(decent(gr, go, parts, G.cells_of(w), j), decents(q, gr, go, parts, G.cells_of(w)),
        mate_decent(pj, V.look(w, j), gr, mk, go, Nat.add(dh, n0), Nat.sub(1n+dj, dh), rk, R.and_l(o1, o2, R.and_l(Bool.and(o1, o2), o3, ov)), fl, R.and_r(Nat.is_le(Nat.add(dj, Q.spots(j, X.todo_of(w))), 1n), H.mate(V.look(w, j), mk, go, Nat.add(dh, n0), Nat.sub(1n+dj, dh), rk), R.and_l(a, b, u))),
        mates_decent(q, w, parts, h, mk, go, n0, rk, gr, ps, fl, R.and_r(Bool.and(o1, o2), o3, ov), R.and_r(a, b, u)))

def lacking_decent(p: Maybe<&2, G.Part>, c: G.Cell, +gz: G.Grain, +go: Nat, +y: Yes(Cm.lacking(p, c, go))) -> Yes(Bool.and(Bool.not(G.gives_at(p, Some{c}, go)), V.solid(gz, Some{c}))):
  match p c:
    case Some{G.Oven{powered, late, gain, full, near}} G.Craft{+m, +held, +q, turn}:
      +a1 = {Bool.and(Bool.not(G.affords(held, G.needs_of(m))), Nat.is_eq(G.nth0(held, G.makes_of(m)), 0n)) : Bool}
      +gc = {Nat.is_eq(G.nth0(held, go), 0n) : Bool}
      +fi = {B.has(G.fill_of(m)) : Bool}
      +z = {R.and_r(a1, Bool.and(gc, fi), y) : Yes(Bool.and(gc, fi))}
      R.and_i(Bool.not(Bool.not(gc)), fi, (%Equal.sym(Bool, gc, True{}, R.and_l(gc, fi, z)) : Yes(Bool.not(Bool.not(_))); {==}), R.and_r(gc, fi, z))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Belt{+load, +low, +nap}:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Oven{powered, late, gain, full, near}}, Some{G.Belt{load, low, nap}}, go)), V.solid(gz, Some{G.Belt{load, low, nap}}))), M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Held{+it, +fr, +gt, +ag, +ts}:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Oven{powered, late, gain, full, near}}, Some{G.Held{it, fr, gt, ag, ts}}, go)), V.solid(gz, Some{G.Held{it, fr, gt, ag, ts}}))), M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Oven{powered, late, gain, full, near}}, Some{G.Lanes{sn, e1, n1, w1, s1}}, go)), V.solid(gz, Some{G.Lanes{sn, e1, n1, w1, s1}}))), M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Oven{powered, late, gain, full, near}}, Some{G.Stock{hd, tk, tn, bf, ct, hh}}, go)), V.solid(gz, Some{G.Stock{hd, tk, tn, bf, ct, hh}}))), M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Flips{+e1, +n1, +w1, +s1}:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Oven{powered, late, gain, full, near}}, Some{G.Flips{e1, n1, w1, s1}}, go)), V.solid(gz, Some{G.Flips{e1, n1, w1, s1}}))), M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Lift{+tm, +ls, +pp}:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Oven{powered, late, gain, full, near}}, Some{G.Lift{tm, ls, pp}}, go)), V.solid(gz, Some{G.Lift{tm, ls, pp}}))), M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Oven{powered, late, gain, full, near}}, Some{G.Tray{ls, ct, fl, cl, wm, tn}}, go)), V.solid(gz, Some{G.Tray{ls, ct, fl, cl, wm, tn}}))), M.clash(y))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}} G.Still{}:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Oven{powered, late, gain, full, near}}, Some{G.Still{}}, go)), V.solid(gz, Some{G.Still{}}))), M.clash(y))
    case None{} +c:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(None{}, Some{c}, go)), V.solid(gz, Some{c}))), M.clash(y))
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}} +c:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Track{sp, ar, ro, fr, al}}, Some{c}, go)), V.solid(gz, Some{c}))), M.clash(y))
    case Some{G.Hub{+nr}} +c:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Hub{nr}}, Some{c}, go)), V.solid(gz, Some{c}))), M.clash(y))
    case Some{G.Cross{+nr}} +c:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Cross{nr}}, Some{c}, go)), V.solid(gz, Some{c}))), M.clash(y))
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}} +c:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Span{ph, pw, tt, op, nr}}, Some{c}, go)), V.solid(gz, Some{c}))), M.clash(y))
    case Some{G.Gate{+kd, +it, +nr}} +c:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Gate{kd, it, nr}}, Some{c}, go)), V.solid(gz, Some{c}))), M.clash(y))
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}} +c:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Lifter{it, ks, gr, un, fu}}, Some{c}, go)), V.solid(gz, Some{c}))), M.clash(y))
    case Some{G.Stack{+dk, +fr, +nr}} +c:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Stack{dk, fr, nr}}, Some{c}, go)), V.solid(gz, Some{c}))), M.clash(y))
    case Some{G.Sink{+gl}} +c:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Sink{gl}}, Some{c}, go)), V.solid(gz, Some{c}))), M.clash(y))
    case Some{G.Fixed{}} +c:
      Empty.absurd(Yes(Bool.and(Bool.not(G.gives_at(Some{G.Fixed{}}, Some{c}, go)), V.solid(gz, Some{c}))), M.clash(y))

# ---- What is asked of the print ----

def lone(ps: +List<G.Part>, +y: Nat, +h: Nat, +x: Nat) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{+p, r}:
      Bool.and(Bool.or(Bool.not(F.is_lift(Some{p})), Bool.or(Nat.is_eq(y, h), Nat.is_eq(y, x))), lone(r, 1n+y, h, x))

def lone_at(ps: +List<G.Part>, p: Nat, +o: Nat, +y: Nat, +h: Nat, +x: Nat, +s: {Nat.add(p, o) == y : Nat}, +l: Yes(lone(ps, o, h, x)), +k: Yes(F.is_lift(List.get(&2, G.Part, ps, p)))) -> Yes(Bool.or(Nat.is_eq(y, h), Nat.is_eq(y, x))):
  match ps p:
    case Nil{} p:
      Empty.absurd(Yes(Bool.or(Nat.is_eq(y, h), Nat.is_eq(y, x))), M.clash(k))
    case Con{+q, +r} 0n:
      +a = {Bool.or(Bool.not(F.is_lift(Some{q})), Bool.or(Nat.is_eq(o, h), Nat.is_eq(o, x))) : Bool}
      %s : Yes(Bool.or(Nat.is_eq(_, h), Nat.is_eq(_, x)))
      T.either(Bool.not(F.is_lift(Some{q})), Bool.or(Nat.is_eq(o, h), Nat.is_eq(o, x)), Yes(Bool.or(Nat.is_eq(o, h), Nat.is_eq(o, x))), R.and_l(a, lone(r, 1n+o, h, x), l), z => Empty.absurd(Yes(Bool.or(Nat.is_eq(o, h), Nat.is_eq(o, x))), R.not_both(F.is_lift(Some{q}), k, z)), z => z)
    case Con{+q, +r} 1n++m:
      lone_at(r, m, 1n+o, y, h, x, Equal.trans(Nat, Nat.add(m, 1n+o), 1n+Nat.add(m, o), y, A.add_succ(m, o), s), R.and_r(Bool.or(Bool.not(F.is_lift(Some{q})), Bool.or(Nat.is_eq(o, h), Nat.is_eq(o, x))), lone(r, 1n+o, h, x), l), k)

def usual(p: Maybe<&2, G.Part>) -> Bool:
  match p:
    case Some{G.Lifter{item, kinds, grain, unit, full}}:
      Bool.and(U32.is_eq(unit, 11), U32.is_eq(full, 60))
    case o:
      True{}

def checks(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell) -> +List<Bool>:
  [E.fine_plan(k, parts, hp, bad, mk, [h, i, o], feeds), E.is_keep(N.role_at(hp, h)), N.stays(N.role_at(hp, i)), E.is_keep(N.role_at(hp, o)),
    Cm.lacking(List.get(&2, G.Part, parts, i), ci, go), C.ovens(js, parts, mk, gr, go, ps), H.fair_maker(mk, go), Z.tries(List.length(&2, Nat, G.needs_of(mk)), kinds, last),
    Bool.not(Nat.is_lt(List.length(&2, B.Partner, ps), 2n)), lone(parts, 0n, h, x), B.has(G.fill_of(mk)), usual(List.get(&2, G.Part, parts, x)), Bool.not(Nat.is_eq(h, x))]


# ---- The state ----

def Base(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +w: G.Work, +n: Nat) -> Data:
  Two({V.look(w, h) == Some{G.Lift{V.tmr(n), last, ps}} : Maybe<&2, G.Cell>}, Two({V.look(w, i) == Some{ci} : Maybe<&2, G.Cell>}, Two(Cm.Mouth(w, o), N.Ready(hp, G.cells_of(w), N.world(k, N.looks(hp), bad, mk, None{})))))

def dh(+h: Nat, +w: G.Work) -> Nat:
  Q.spots(h, X.done_of(w))

def th(+h: Nat, +w: G.Work) -> Nat:
  Q.spots(h, X.todo_of(w))

def riskw(+parts: +List<G.Part>, +h: Nat, +x: Nat, +w: G.Work) -> Nat:
  C.risk(List.get(&2, G.Part, parts, x), V.look(w, x), Nat.add(th(x, w), dh(h, w)))

# n0: the turns the unloader had before this tick.
def Calm(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +n0: Nat, +w: G.Work) -> Data:
  Two(Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, w, Nat.add(dh(h, w), n0)), Two({Nat.add(dh(h, w), th(h, w)) == 1n : Nat},
    Two(Yes(Cm.ticking(List.get(&2, G.Part, parts, x), V.look(w, x), Nat.add(dh(x, w), th(x, w)))), Yes(C.mates(js, w, h, mk, go, n0, riskw(parts, h, x, w))))))

# Still quiet, or a raw item lies on o.
def Out(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +n0: Nat, +w: G.Work, b: Bool) -> Data:
  match b:
    case True{}:
      Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, w)
    case False{}:
      Yes(X.lies(w, o, go, 28n, 0n))

def Outcome(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +n0: Nat, +w: G.Work) -> Data:
  Sigma<&2, &2, Bool, b => Out(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, w, b)>

# ---- Each visit leaves the places ----

def chute_part(+o: Nat, +go: Nat, +rot: Game.Rot, +v: Nat, +parts: +List<G.Part>, c: X.Chute(o, go, rot, v, parts)) -> {List.get(&2, G.Part, parts, o) == X.out_part(rot, v) : Maybe<&2, G.Part>}:
  (a, b) = c
  a

# Places of different kinds.
def differ(+a: Nat, +b: Nat, +parts: +List<G.Part>, +p: Nat, +q: Nat, +ea: {C.kind(List.get(&2, G.Part, parts, a)) == p : Nat}, +eb: {C.kind(List.get(&2, G.Part, parts, b)) == q : Nat}, +n: Yes(Bool.not(Nat.is_eq(p, q)))) -> No(Nat.is_eq(a, b)):
  C.apart(Nat.is_eq(a, b), a, b, parts, (%Equal.sym(Nat, C.kind(List.get(&2, G.Part, parts, a)), p, ea) : Yes(Bool.not(Nat.is_eq(_, C.kind(List.get(&2, G.Part, parts, b))))); (%Equal.sym(Nat, C.kind(List.get(&2, G.Part, parts, b)), q, eb) : Yes(Bool.not(Nat.is_eq(p, _))); n)), {==})

def kind_h(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: Shape(ps, o, rot, ud, i, js)) -> {C.kind(List.get(&2, G.Part, parts, h)) == 1n : Nat}:
  Equal.cong(Maybe<&2, G.Part>, Nat, z => C.kind(z), List.get(&2, G.Part, parts, h), Some{G.Lifter{None{}, kinds, gr, 11, 60}}, eh)

def kind_o(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: Shape(ps, o, rot, ud, i, js)) -> {C.kind(List.get(&2, G.Part, parts, o)) == 2n : Nat}:
  Equal.cong(Maybe<&2, G.Part>, Nat, z => C.kind(z), List.get(&2, G.Part, parts, o), X.out_part(rot, v), chute_part(o, go, rot, v, parts, ch))

def kind_i(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: Shape(ps, o, rot, ud, i, js)) -> {C.kind(List.get(&2, G.Part, parts, i)) == 3n : Nat}:
  Cm.lacking_kind(List.get(&2, G.Part, parts, i), ci, go, J.pick(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 4n, ck))

def parted(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +y: Nat, +n: Nat, +b: Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, y <> r, sold, b1, b2}, n), +t: B.Tick, +cs: {V.look(G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}), h) == V.look(G.Work{cells, done, y <> r, sold, b1, b2}, h) : Maybe<&2, G.Cell>}, +ci2: {V.look(G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}), i) == V.look(G.Work{cells, done, y <> r, sold, b1, b2}, i) : Maybe<&2, G.Cell>}, mo: Cm.Mouth(G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}), o), rd: N.Ready(hp, G.cells_of(G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2})), N.world(k, N.looks(hp), bad, mk, None{}))) -> Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}), n):
  (b1x, q) = b
  (b2x, q2) = q
  (Equal.trans(Maybe<&2, G.Cell>, V.look(G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}), h), V.look(G.Work{cells, done, y <> r, sold, b1, b2}, h), Some{G.Lift{V.tmr(n), last, ps}}, cs, b1x), (Equal.trans(Maybe<&2, G.Cell>, V.look(G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}), i), V.look(G.Work{cells, done, y <> r, sold, b1, b2}, i), Some{ci}, ci2, b2x), (mo, rd)))

def i_visit(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: Shape(ps, o, rot, ud, i, js), +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +t: B.Tick, +ec: {List.get(&2, G.Cell, cells, i) == Some{ci} : Maybe<&2, G.Cell>}) -> {G.visit(List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, G.Work{cells, done, r, sold, b1, b2}) == G.Work{cells, i <> done, r, sold, b1, b2} : G.Work}:
  +pi = {List.get(&2, G.Part, parts, i) : Maybe<&2, G.Part>}
  +la = {J.pick(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 4n, ck) : Yes(Cm.lacking(pi, ci, go))}
  +ww = {G.Work{cells, i <> done, r, sold, b1, b2} : G.Work}
  %Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, cells, i), Some{ci}, ec) : {G.visit(_, pi, parts, t, i, G.Work{cells, done, r, sold, b1, b2}) == ww : G.Work}
  %Equal.sym(G.Moved, G.update(pi, ci, parts, t, i, G.Work{cells, done, r, sold, b1, b2}), G.Moved{ci, G.Work{cells, done, r, sold, b1, b2}}, Cm.lacking_turn(pi, ci, go, parts, t, i, G.Work{cells, done, r, sold, b1, b2}, la)) : {G.settle(i, _) == ww : G.Work}
  %Equal.sym(Bool, G.cell_asleep(ci), False{}, Cm.lacking_awake(pi, ci, go, la)) : {G.requeue(_, ci, i, G.Work{cells, done, r, sold, b1, b2}) == ww : G.Work}
  Equal.cong(+List<G.Cell>, G.Work, z => G.Work{z, i <> done, r, sold, b1, b2}, List.set(&2, G.Cell, cells, i, ci), cells, J.set_here(cells, i, ci, ec))

def o_visit(+parts: +List<G.Part>, +o: Nat, +go: Nat, +rot: Game.Rot, +v: Nat, +ch: X.Chute(o, go, rot, v, parts), +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +t: B.Tick, +nap: Nat, +ec: {List.get(&2, G.Cell, cells, o) == Some{G.Belt{G.Empty{}, M.one(), nap}} : Maybe<&2, G.Cell>}) ->
    {G.visit(List.get(&2, G.Cell, cells, o), List.get(&2, G.Part, parts, o), parts, t, o, G.Work{cells, done, r, sold, b1, b2}) == G.requeue(Nat.is_eq(M.doze(Nat.is_lt(nap, 60n), nap), 60n), G.Belt{G.Empty{}, M.one(), M.doze(Nat.is_lt(nap, 60n), nap)}, o, G.Work{cells, done, r, sold, b1, b2}) : G.Work}:
  +ww = {G.requeue(Nat.is_eq(M.doze(Nat.is_lt(nap, 60n), nap), 60n), G.Belt{G.Empty{}, M.one(), M.doze(Nat.is_lt(nap, 60n), nap)}, o, G.Work{cells, done, r, sold, b1, b2}) : G.Work}
  %Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, cells, o), Some{G.Belt{G.Empty{}, M.one(), nap}}, ec) : {G.visit(_, List.get(&2, G.Part, parts, o), parts, t, o, G.Work{cells, done, r, sold, b1, b2}) == ww : G.Work}
  %Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, parts, o), X.out_part(rot, v), chute_part(o, go, rot, v, parts, ch)) : {G.visit(Some{G.Belt{G.Empty{}, M.one(), nap}}, _, parts, t, o, G.Work{cells, done, r, sold, b1, b2}) == ww : G.Work}
  {==}

def ready_of(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +w: G.Work, +n: Nat, b: Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, w, n)) -> N.Ready(hp, G.cells_of(w), N.world(k, N.looks(hp), bad, mk, None{})):
  (a, q) = b
  (c, q2) = q
  (d, e) = q2
  e

def mouth_of(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +w: G.Work, +n: Nat, b: Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, w, n)) -> Cm.Mouth(w, o):
  (a, q) = b
  (c, q2) = q
  (d, e) = q2
  d

def cell_i(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +w: G.Work, +n: Nat, b: Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, w, n)) -> {V.look(w, i) == Some{ci} : Maybe<&2, G.Cell>}:
  (a, q) = b
  (c, q2) = q
  c

def cell_h(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +w: G.Work, +n: Nat, b: Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, w, n)) -> {V.look(w, h) == Some{G.Lift{V.tmr(n), last, ps}} : Maybe<&2, G.Cell>}:
  (a, q) = b
  a

def base_i(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: Shape(ps, o, rot, ud, i, js), +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +t: B.Tick, +y: Nat, +n: Nat, +nh: No(Nat.is_eq(y, h)), +b: Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, y <> r, sold, b1, b2}, n), +e: {y == i : Nat}) -> Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}), n):
  +ww = {G.Work{cells, i <> done, r, sold, b1, b2} : G.Work}
  +vv = {G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}) : G.Work}
  +q = {(%Equal.sym(Nat, y, i, e) : {G.visit(List.get(&2, G.Cell, cells, _), List.get(&2, G.Part, parts, _), parts, t, _, G.Work{cells, done, r, sold, b1, b2}) == ww : G.Work}; i_visit(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, cells, done, r, sold, b1, b2, t, cell_i(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, y <> r, sold, b1, b2}, n, b))) : {vv == ww : G.Work}}
  +yo = {(%Equal.sym(Nat, y, i, e) : No(Nat.is_eq(_, o)); differ(i, o, parts, 3n, 2n, kind_i(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh), kind_o(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh), {==})) : No(Nat.is_eq(y, o))}
  parted(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, cells, done, r, sold, b1, b2, y, n, b, t, Equal.cong(G.Work, Maybe<&2, G.Cell>, z => V.look(z, h), vv, ww, q), Equal.cong(G.Work, Maybe<&2, G.Cell>, z => V.look(z, i), vv, ww, q),
    Cm.mouth_else(parts, t, y, cells, done, r, sold, b1, b2, o, yo, Equal.cong(G.Work, Maybe<&2, G.Cell>, z => V.look(z, o), vv, ww, q), mouth_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, y <> r, sold, b1, b2}, n, b)),
    (%Equal.sym(G.Work, vv, ww, q) : N.Ready(hp, G.cells_of(_), N.world(k, N.looks(hp), bad, mk, None{})); ready_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, y <> r, sold, b1, b2}, n, b)))

def base_o_go(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: Shape(ps, o, rot, ud, i, js), +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +t: B.Tick, +y: Nat, +n: Nat, +nh: No(Nat.is_eq(y, h)), +b: Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, y <> r, sold, b1, b2}, n), +e: {y == o : Nat}, m: Cm.Mouth(G.Work{cells, done, y <> r, sold, b1, b2}, o)) -> Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}), n):
  (+nap, u) = m
  (+ec, z) = u
  +nap2 = {M.doze(Nat.is_lt(nap, 60n), nap) : Nat}
  +nc = {G.Belt{G.Empty{}, M.one(), nap2} : G.Cell}
  +ww = {G.requeue(Nat.is_eq(nap2, 60n), nc, o, G.Work{cells, done, r, sold, b1, b2}) : G.Work}
  +vv = {G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}) : G.Work}
  +q = {(%Equal.sym(Nat, y, o, e) : {G.visit(List.get(&2, G.Cell, cells, _), List.get(&2, G.Part, parts, _), parts, t, _, G.Work{cells, done, r, sold, b1, b2}) == ww : G.Work}; o_visit(parts, o, go, rot, v, ch, cells, done, r, sold, b1, b2, t, nap, ec)) : {vv == ww : G.Work}}
  +cs = {Equal.trans(+List<G.Cell>, G.cells_of(vv), G.cells_of(ww), List.set(&2, G.Cell, cells, o, nc), Equal.cong(G.Work, +List<G.Cell>, z => G.cells_of(z), vv, ww, q), J.settle_plain(Nat.is_eq(nap2, 60n), nc, o, G.Work{cells, done, r, sold, b1, b2})) : {G.cells_of(vv) == List.set(&2, G.Cell, cells, o, nc) : +List<G.Cell>}}
  +oh = {not_no(Nat.is_eq(o, h), differ(o, h, parts, 2n, 1n, kind_o(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh), kind_h(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh), {==})) : Yes(Bool.not(Nat.is_eq(o, h)))}
  +oi = {not_no(Nat.is_eq(o, i), differ(o, i, parts, 2n, 3n, kind_o(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh), kind_i(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh), {==})) : Yes(Bool.not(Nat.is_eq(o, i)))}
  +tk = {(%Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, cells, o), Some{G.Belt{G.Empty{}, M.one(), nap}}, ec) : Yes(G.taken(_)); {==}) : Yes(G.taken(List.get(&2, G.Cell, cells, o)))}
  parted(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, cells, done, r, sold, b1, b2, y, n, b, t, (%Equal.sym(+List<G.Cell>, G.cells_of(vv), List.set(&2, G.Cell, cells, o, nc), cs) : {List.get(&2, G.Cell, _, h) == List.get(&2, G.Cell, cells, h) : Maybe<&2, G.Cell>}; V.get_other(cells, o, h, nc, oh)),
    (%Equal.sym(+List<G.Cell>, G.cells_of(vv), List.set(&2, G.Cell, cells, o, nc), cs) : {List.get(&2, G.Cell, _, i) == List.get(&2, G.Cell, cells, i) : Maybe<&2, G.Cell>}; V.get_other(cells, o, i, nc, oi)),
    (%Equal.sym(G.Work, vv, ww, q) : Cm.Mouth(_, o); Cm.mouth_back(Nat.is_eq(nap2, 60n), nap2, o, cells, done, r, sold, b1, b2, {==}, tk)),
    (%Equal.sym(+List<G.Cell>, G.cells_of(vv), List.set(&2, G.Cell, cells, o, nc), cs) : N.Ready(hp, _, N.world(k, N.looks(hp), bad, mk, None{})); E.ready_set(hp, cells, o, nc, N.world(k, N.looks(hp), bad, mk, None{}), E.keep_ready(N.role_at(hp, o), nc, N.world(k, N.looks(hp), bad, mk, None{}), J.pick(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 3n, ck), {==}), ready_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, y <> r, sold, b1, b2}, n, b))))

def base_else(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: Shape(ps, o, rot, ud, i, js), +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +t: B.Tick, +y: Nat, +n: Nat, +nh: No(Nat.is_eq(y, h)), +b: Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, y <> r, sold, b1, b2}, n), +ni: No(Nat.is_eq(y, i)), +no: No(Nat.is_eq(y, o))) -> Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}), n):
  +sk = {(%Equal.sym(Bool, Nat.is_eq(y, h), False{}, nh) : Yes(Bool.not(Bool.or(_, E.in_list(y, [i, o])))); (%Equal.sym(Bool, Nat.is_eq(y, i), False{}, ni) : Yes(Bool.not(Bool.or(_, E.in_list(y, [o])))); (%Equal.sym(Bool, Nat.is_eq(y, o), False{}, no) : Yes(Bool.not(Bool.or(_, False{}))); {==}))) : Yes(Bool.not(E.in_list(y, [h, i, o])))}
  +sa = {E.visit_keep(List.get(&2, G.Cell, cells, y), k, parts, hp, bad, mk, [h, i, o], feeds, t, y, cells, done, r, sold, b1, b2, {==}, J.pick(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 0n, ck), sk, ready_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, y <> r, sold, b1, b2}, n, b)) : E.Same(k, parts, hp, bad, mk, [h, i, o], cells, G.cells_of(G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2})))}
  parted(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, cells, done, r, sold, b1, b2, y, n, b, t, E.kept(k, parts, hp, bad, mk, [h, i, o], cells, G.cells_of(G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2})), h, E.keep_stays(N.role_at(hp, h), J.pick(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 1n, ck)), sa), E.kept(k, parts, hp, bad, mk, [h, i, o], cells, G.cells_of(G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2})), i, J.pick(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 2n, ck), sa),
    Cm.mouth_else(parts, t, y, cells, done, r, sold, b1, b2, o, no, E.kept(k, parts, hp, bad, mk, [h, i, o], cells, G.cells_of(G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2})), o, E.keep_stays(N.role_at(hp, o), J.pick(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 3n, ck)), sa), mouth_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, y <> r, sold, b1, b2}, n, b)),
    E.ready_after(k, parts, hp, bad, mk, [h, i, o], cells, G.cells_of(G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2})), sa))

def base_two(q: Bool, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: Shape(ps, o, rot, ud, i, js), +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +t: B.Tick, +y: Nat, +n: Nat, +nh: No(Nat.is_eq(y, h)), +b: Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, y <> r, sold, b1, b2}, n), +ni: No(Nat.is_eq(y, i)), +e: {Nat.is_eq(y, o) == q : Bool}) -> Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}), n):
  match q:
    case True{}:
      base_o_go(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, cells, done, r, sold, b1, b2, t, y, n, nh, b, A.eq_of_is_eq(y, o, e), mouth_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, y <> r, sold, b1, b2}, n, b))
    case False{}:
      base_else(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, cells, done, r, sold, b1, b2, t, y, n, nh, b, ni, e)

def base_any(q: Bool, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: Shape(ps, o, rot, ud, i, js), +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +t: B.Tick, +y: Nat, +n: Nat, +nh: No(Nat.is_eq(y, h)), +b: Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, y <> r, sold, b1, b2}, n), +e: {Nat.is_eq(y, i) == q : Bool}) -> Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}), n):
  match q:
    case True{}:
      base_i(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, cells, done, r, sold, b1, b2, t, y, n, nh, b, A.eq_of_is_eq(y, i, e))
    case False{}:
      base_two(Nat.is_eq(y, o), k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, cells, done, r, sold, b1, b2, t, y, n, nh, b, e, {==})

# ---- The state's parts ----

def base_of(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +n0: Nat, +w: G.Work, y: Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, w)) -> Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, w, Nat.add(dh(h, w), n0)):
  (a, q) = y
  a

def once_of(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +n0: Nat, +w: G.Work, y: Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, w)) -> {Nat.add(dh(h, w), th(h, w)) == 1n : Nat}:
  (a, q) = y
  (b, q2) = q
  b

def tick_of(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +n0: Nat, +w: G.Work, y: Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, w)) -> Yes(Cm.ticking(List.get(&2, G.Part, parts, x), V.look(w, x), Nat.add(dh(x, w), th(x, w)))):
  (a, q) = y
  (b, q2) = q
  (c, d) = q2
  c

def mates_of(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +n0: Nat, +w: G.Work, y: Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, w)) -> Yes(C.mates(js, w, h, mk, go, n0, riskw(parts, h, x, w))):
  (a, q) = y
  (b, q2) = q
  (c, d) = q2
  d

def sum_low(+a: Nat, +b: Nat, +e: {Nat.add(a, b) == 1n : Nat}) -> Le(a, 1n):
  %e : Le(a, _)
  A.le_add_r(a, b)

def later_spots(+y: Nat, +p: Nat, +r: +List<Nat>, +ne: No(Nat.is_eq(y, p))) -> {Q.spots(p, y <> r) == Q.spots(p, r) : Nat}:
  Equal.cong(Bool, Nat, z => Nat.add(M.ones(z), Q.spots(p, r)), Nat.is_eq(y, p), False{}, ne)

def lift_rail(p: Maybe<&2, G.Part>, +e: {C.kind(p) == 1n : Nat}) -> Yes(Bool.not(Q.is_rail(p))):
  match p:
    case Some{G.Track{speed, armored, rot, front, aligned}}:
      Empty.absurd(Yes(False{}), M.clash(Equal.cong(Nat, Bool, z => Nat.is_eq(z, 1n), 2n, 1n, e)))
    case None{}:
      {==}
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
      {==}
    case Some{G.Hub{+nr}}:
      {==}
    case Some{G.Cross{+nr}}:
      {==}
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
      {==}
    case Some{G.Gate{+kd, +it, +nr}}:
      {==}
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
      {==}
    case Some{G.Stack{+dk, +fr, +nr}}:
      {==}
    case Some{G.Sink{+gl}}:
      {==}
    case Some{G.Fixed{}}:
      {==}

# The counts of the unloader, after another block's visit.
def once_else(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: Shape(ps, o, rot, ud, i, js), +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +t: B.Tick, +y: Nat, +nh: No(Nat.is_eq(y, h)), +e: {Nat.add(dh(h, G.Work{cells, done, y <> r, sold, b1, b2}), th(h, G.Work{cells, done, y <> r, sold, b1, b2})) == 1n : Nat}) -> {Nat.add(dh(h, G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2})), th(h, G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}))) == 1n : Nat}:
  +d = {Q.spots(h, done) : Nat}
  +cl = {List.get(&2, G.Cell, cells, y) : Maybe<&2, G.Cell>}
  +pt = {List.get(&2, G.Part, parts, y) : Maybe<&2, G.Part>}
  %Equal.sym(Nat, dh(h, G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2})), d, Tu.visit_done(cl, pt, parts, t, y, G.Work{cells, done, r, sold, b1, b2}, h, nh)) : {Nat.add(_, th(h, G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}))) == 1n : Nat}
  %Equal.sym(Nat, th(h, G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2})), Q.spots(h, r), Tu.visit_todo(cl, pt, parts, t, y, G.Work{cells, done, r, sold, b1, b2}, h, lift_rail(List.get(&2, G.Part, parts, h), kind_h(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh)))) : {Nat.add(d, _) == 1n : Nat}
  %later_spots(y, h, r, nh) : {Nat.add(d, _) == 1n : Nat}
  e

# ---- A block that is no unloader ----

def lift_apart(q: Bool, +y: Nat, +x: Nat, +parts: +List<G.Part>, +nl: Yes(Bool.not(F.is_lift(List.get(&2, G.Part, parts, y)))), +l: Yes(F.is_lift(List.get(&2, G.Part, parts, x))), +e: {Nat.is_eq(y, x) == q : Bool}) -> No(Nat.is_eq(y, x)):
  match q:
    case False{}:
      e
    case True{}:
      Empty.absurd(No(Nat.is_eq(y, x)), R.not_both(F.is_lift(List.get(&2, G.Part, parts, x)), l, (%A.eq_of_is_eq(y, x, e) : Yes(Bool.not(F.is_lift(List.get(&2, G.Part, parts, _)))); nl)))

def lift_norail(p: Maybe<&2, G.Part>, l: Yes(F.is_lift(p))) -> Yes(Bool.not(Q.is_rail(p))):
  match p:
    case Some{G.Lifter{item, kinds, grain, unit, full}}:
      {==}
    case None{}:
      Empty.absurd(Yes(Bool.not(Q.is_rail(None{}))), M.clash(l))
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
      Empty.absurd(Yes(Bool.not(Q.is_rail(Some{G.Track{sp, ar, ro, fr, al}}))), M.clash(l))
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
      Empty.absurd(Yes(Bool.not(Q.is_rail(Some{G.Oven{pw, lt, gn, fu, nr}}))), M.clash(l))
    case Some{G.Hub{+nr}}:
      Empty.absurd(Yes(Bool.not(Q.is_rail(Some{G.Hub{nr}}))), M.clash(l))
    case Some{G.Cross{+nr}}:
      Empty.absurd(Yes(Bool.not(Q.is_rail(Some{G.Cross{nr}}))), M.clash(l))
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
      Empty.absurd(Yes(Bool.not(Q.is_rail(Some{G.Span{ph, pw, tt, op, nr}}))), M.clash(l))
    case Some{G.Gate{+kd, +it, +nr}}:
      Empty.absurd(Yes(Bool.not(Q.is_rail(Some{G.Gate{kd, it, nr}}))), M.clash(l))
    case Some{G.Stack{+dk, +fr, +nr}}:
      Empty.absurd(Yes(Bool.not(Q.is_rail(Some{G.Stack{dk, fr, nr}}))), M.clash(l))
    case Some{G.Sink{+gl}}:
      Empty.absurd(Yes(Bool.not(Q.is_rail(Some{G.Sink{gl}}))), M.clash(l))
    case Some{G.Fixed{}}:
      Empty.absurd(Yes(Bool.not(Q.is_rail(Some{G.Fixed{}}))), M.clash(l))

def idle_tick(p: Maybe<&2, G.Part>, +c: Maybe<&2, G.Cell>, +n: Nat, l: No(F.is_lift(p))) -> Yes(Cm.ticking(p, c, n)):
  match p:
    case Some{G.Lifter{+item, +kinds, +grain, +unit, +full}}:
      Empty.absurd(Yes(Cm.ticking(Some{G.Lifter{item, kinds, grain, unit, full}}, c, n)), M.clash(Equal.sym(Bool, True{}, False{}, l)))
    case None{}:
      {==}
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
      {==}
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
      {==}
    case Some{G.Hub{+nr}}:
      {==}
    case Some{G.Cross{+nr}}:
      {==}
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
      {==}
    case Some{G.Gate{+kd, +it, +nr}}:
      {==}
    case Some{G.Stack{+dk, +fr, +nr}}:
      {==}
    case Some{G.Sink{+gl}}:
      {==}
    case Some{G.Fixed{}}:
      {==}

def idle_risk(p: Maybe<&2, G.Part>, +c: Maybe<&2, G.Cell>, +n: Nat, l: No(F.is_lift(p))) -> {C.risk(p, c, n) == 0n : Nat}:
  match p:
    case Some{G.Lifter{+item, +kinds, +grain, +unit, +full}}:
      Empty.absurd({C.risk(Some{G.Lifter{item, kinds, grain, unit, full}}, c, n) == 0n : Nat}, M.clash(Equal.sym(Bool, True{}, False{}, l)))
    case None{}:
      {==}
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
      {==}
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
      {==}
    case Some{G.Hub{+nr}}:
      {==}
    case Some{G.Cross{+nr}}:
      {==}
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
      {==}
    case Some{G.Gate{+kd, +it, +nr}}:
      {==}
    case Some{G.Stack{+dk, +fr, +nr}}:
      {==}
    case Some{G.Sink{+gl}}:
      {==}
    case Some{G.Fixed{}}:
      {==}

# x is an unloader, or its counts don't matter.
def thief_calm(q: Bool, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: Shape(ps, o, rot, ud, i, js), +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +t: B.Tick, +y: Nat, +nl: Yes(Bool.not(F.is_lift(List.get(&2, G.Part, parts, y)))), +nh: No(Nat.is_eq(y, h)), +e: {F.is_lift(List.get(&2, G.Part, parts, x)) == q : Bool}, +u: Yes(Cm.ticking(List.get(&2, G.Part, parts, x), V.look(G.Work{cells, done, y <> r, sold, b1, b2}, x), Nat.add(dh(x, G.Work{cells, done, y <> r, sold, b1, b2}), th(x, G.Work{cells, done, y <> r, sold, b1, b2}))))) ->
    Two(Yes(Cm.ticking(List.get(&2, G.Part, parts, x), V.look(G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}), x), Nat.add(dh(x, G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2})), th(x, G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}))))), {riskw(parts, h, x, G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2})) == riskw(parts, h, x, G.Work{cells, done, y <> r, sold, b1, b2}) : Nat}):
  match q:
    case True{}:
      +cl = {List.get(&2, G.Cell, cells, y) : Maybe<&2, G.Cell>}
      +pt = {List.get(&2, G.Part, parts, y) : Maybe<&2, G.Part>}
      +vv = {G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}) : G.Work}
      +nx = {lift_apart(Nat.is_eq(y, x), y, x, parts, nl, e, {==}) : No(Nat.is_eq(y, x))}
      +e1 = {Tu.visit_done(cl, pt, parts, t, y, G.Work{cells, done, r, sold, b1, b2}, x, nx) : {dh(x, vv) == Q.spots(x, done) : Nat}}
      +e2 = {Equal.trans(Nat, th(x, vv), Q.spots(x, r), Q.spots(x, y <> r), Tu.visit_todo(cl, pt, parts, t, y, G.Work{cells, done, r, sold, b1, b2}, x, lift_norail(List.get(&2, G.Part, parts, x), e)), Equal.sym(Nat, Q.spots(x, y <> r), Q.spots(x, r), later_spots(y, x, r, nx))) : {th(x, vv) == Q.spots(x, y <> r) : Nat}}
      +e3 = {Tu.visit_done(cl, pt, parts, t, y, G.Work{cells, done, r, sold, b1, b2}, h, nh) : {dh(h, vv) == Q.spots(h, done) : Nat}}
      %Equal.sym(Nat, dh(x, vv), Q.spots(x, done), e1) : Two(Yes(Cm.ticking(List.get(&2, G.Part, parts, x), V.look(vv, x), Nat.add(_, th(x, vv)))), {riskw(parts, h, x, vv) == riskw(parts, h, x, G.Work{cells, done, y <> r, sold, b1, b2}) : Nat})
      %Equal.sym(Nat, dh(h, vv), Q.spots(h, done), e3) : Two(Yes(Cm.ticking(List.get(&2, G.Part, parts, x), V.look(vv, x), Nat.add(Q.spots(x, done), th(x, vv)))), {C.risk(List.get(&2, G.Part, parts, x), V.look(vv, x), Nat.add(th(x, vv), _)) == riskw(parts, h, x, G.Work{cells, done, y <> r, sold, b1, b2}) : Nat})
      %Equal.sym(Nat, th(x, vv), Q.spots(x, y <> r), e2) : Two(Yes(Cm.ticking(List.get(&2, G.Part, parts, x), V.look(vv, x), Nat.add(Q.spots(x, done), _))), {C.risk(List.get(&2, G.Part, parts, x), V.look(vv, x), Nat.add(_, Q.spots(h, done))) == riskw(parts, h, x, G.Work{cells, done, y <> r, sold, b1, b2}) : Nat})
      Cm.thief_else(List.get(&2, G.Part, parts, x), V.look(G.Work{cells, done, r, sold, b1, b2}, x), parts, t, y, cl, G.Work{cells, done, r, sold, b1, b2}, x, Nat.add(Q.spots(x, done), Q.spots(x, y <> r)), Nat.add(Q.spots(x, y <> r), Q.spots(h, done)), nl, {==}, {==}, u)
    case False{}:
      +cl = {List.get(&2, G.Cell, cells, y) : Maybe<&2, G.Cell>}
      +pt = {List.get(&2, G.Part, parts, y) : Maybe<&2, G.Part>}
      +vv = {G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}) : G.Work}
      (idle_tick(List.get(&2, G.Part, parts, x), V.look(vv, x), Nat.add(dh(x, vv), th(x, vv)), e), Equal.trans(Nat, riskw(parts, h, x, vv), 0n, riskw(parts, h, x, G.Work{cells, done, y <> r, sold, b1, b2}), idle_risk(List.get(&2, G.Part, parts, x), V.look(vv, x), Nat.add(th(x, vv), dh(h, vv)), e), Equal.sym(Nat, riskw(parts, h, x, G.Work{cells, done, y <> r, sold, b1, b2}), 0n, idle_risk(List.get(&2, G.Part, parts, x), V.look(G.Work{cells, done, y <> r, sold, b1, b2}, x), Nat.add(th(x, G.Work{cells, done, y <> r, sold, b1, b2}), dh(h, G.Work{cells, done, y <> r, sold, b1, b2})), e))))

def calm_else(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: Shape(ps, o, rot, ud, i, js), +n0: Nat, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +t: B.Tick, +y: Nat, +nl: Yes(Bool.not(F.is_lift(List.get(&2, G.Part, parts, y)))), +nh: No(Nat.is_eq(y, h)), +u: Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, y <> r, sold, b1, b2})) -> Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2})):
  +cl = {List.get(&2, G.Cell, cells, y) : Maybe<&2, G.Cell>}
  +pt = {List.get(&2, G.Part, parts, y) : Maybe<&2, G.Part>}
  +vv = {G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2}) : G.Work}
  +d = {Q.spots(h, done) : Nat}
  +e3 = {Tu.visit_done(cl, pt, parts, t, y, G.Work{cells, done, r, sold, b1, b2}, h, nh) : {dh(h, vv) == d : Nat}}
  +b = {base_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, y <> r, sold, b1, b2}, u) : Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, y <> r, sold, b1, b2}, Nat.add(d, n0))}
  +on = {once_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, y <> r, sold, b1, b2}, u) : {Nat.add(d, th(h, G.Work{cells, done, y <> r, sold, b1, b2})) == 1n : Nat}}
  +rk = {riskw(parts, h, x, G.Work{cells, done, y <> r, sold, b1, b2}) : Nat}
  +tc = {thief_calm(F.is_lift(List.get(&2, G.Part, parts, x)), k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, cells, done, r, sold, b1, b2, t, y, nl, nh, {==}, tick_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, y <> r, sold, b1, b2}, u)) : Two(Yes(Cm.ticking(List.get(&2, G.Part, parts, x), V.look(vv, x), Nat.add(dh(x, vv), th(x, vv)))), {riskw(parts, h, x, vv) == rk : Nat})}
  ((%Equal.sym(Nat, dh(h, vv), d, e3) : Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, vv, Nat.add(_, n0)); base_any(Nat.is_eq(y, i), k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, cells, done, r, sold, b1, b2, t, y, Nat.add(d, n0), nh, b, {==})),
    (once_else(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, cells, done, r, sold, b1, b2, t, y, nh, on),
      (ST.fst(Yes(Cm.ticking(List.get(&2, G.Part, parts, x), V.look(vv, x), Nat.add(dh(x, vv), th(x, vv)))), {riskw(parts, h, x, vv) == rk : Nat}, tc),
        (%Equal.sym(Nat, riskw(parts, h, x, vv), rk, ST.snd(Yes(Cm.ticking(List.get(&2, G.Part, parts, x), V.look(vv, x), Nat.add(dh(x, vv), th(x, vv)))), {riskw(parts, h, x, vv) == rk : Nat}, tc)) : Yes(C.mates(js, vv, h, mk, go, n0, _));
          C.mates_visit(js, parts, t, y, cells, done, r, sold, b1, b2, h, mk, go, n0, rk, gr, ps, J.pick(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 6n, ck), nl, nh, sum_low(d, th(h, G.Work{cells, done, y <> r, sold, b1, b2}), on), C.risk_le(List.get(&2, G.Part, parts, x), V.look(G.Work{cells, done, y <> r, sold, b1, b2}, x), Nat.add(th(x, G.Work{cells, done, y <> r, sold, b1, b2}), dh(h, G.Work{cells, done, y <> r, sold, b1, b2}))), J.pick(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 5n, ck), mates_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, y <> r, sold, b1, b2}, u))))))

# ---- The other unloader's visit ----

# After it: an unloader again, with a timer of 60 at most.
def timed(r: G.Moved) -> Bool:
  match r:
    case G.Moved{G.Lift{t, last, ps}, w}:
      FF.among(61n, t)
    case G.Moved{c, w}:
      False{}

def act_timed(r: G.Moved, +now: U32, +tm: Yes(Z.timer_of(r, M.lower(now, 60), (now - 60 : U32))), +a1: Yes(FF.among(61n, M.lower(now, 60))), +a2: Yes(FF.among(12n, (now - 60 : U32)))) -> Yes(timed(r)):
  match r:
    case G.Moved{G.Lift{+t, +g, +ps}, +v}:
      T.either(U32.is_eq(t, M.lower(now, 60)), U32.is_eq(t, (now - 60 : U32)), Yes(FF.among(61n, t)), tm, z => (%Equal.sym(U32, t, M.lower(now, 60), M.u32_sound(t, M.lower(now, 60), z)) : Yes(FF.among(61n, _)); a1),
        z => (%Equal.sym(U32, t, (now - 60 : U32), M.u32_sound(t, (now - 60 : U32), z)) : Yes(FF.among(61n, _)); Z.among_up(49n, 12n, (now - 60 : U32), a2)))
    case G.Moved{G.Belt{+load, +low, +nap} +v}:
      Empty.absurd(Yes(False{}), M.clash(tm))
    case G.Moved{G.Craft{+mk, +hd, +pg, +tn} +v}:
      Empty.absurd(Yes(False{}), M.clash(tm))
    case G.Moved{G.Held{+it, +fr, +gt, +ag, +ts} +v}:
      Empty.absurd(Yes(False{}), M.clash(tm))
    case G.Moved{G.Lanes{+sn, +e1, +n1, +w1, +s1} +v}:
      Empty.absurd(Yes(False{}), M.clash(tm))
    case G.Moved{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} +v}:
      Empty.absurd(Yes(False{}), M.clash(tm))
    case G.Moved{G.Flips{+e1, +n1, +w1, +s1} +v}:
      Empty.absurd(Yes(False{}), M.clash(tm))
    case G.Moved{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} +v}:
      Empty.absurd(Yes(False{}), M.clash(tm))
    case G.Moved{G.Still{} +v}:
      Empty.absurd(Yes(False{}), M.clash(tm))

def lift_timed(few: Bool, under: Bool, +set: Maybe<&2, Nat>, +kinds: Nat, +gr: G.Grain, +t0: U32, +last: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +a: Yes(FF.among(61n, t0)), +c: Yes(Z.clock_one(under, t0, (t0 + 11 : U32)))) ->
    Yes(timed(G.lifting(few, under, set, kinds, gr, t0, (t0 + 11 : U32), 60, last, ps, parts, t, i, w))):
  match few under:
    case True{} under:
      +now = {(t0 + 11 : U32) : U32}
      a
    case False{} True{}:
      +now = {(t0 + 11 : U32) : U32}
      R.and_l(FF.among(61n, now), Z.implies(Z.waits(2n, t0), Z.waits(1n, now)), c)
    case False{} False{}:
      +now = {(t0 + 11 : U32) : U32}
      +b1 = {FF.among(61n, M.lower(now, 60)) : Bool}
      +b2 = {FF.among(12n, (now - 60 : U32)) : Bool}
      +b3 = {Bool.and(Bool.not(Z.waits(1n, t0)), Bool.not(Z.waits(2n, t0))) : Bool}
      +c1 = {R.and_l(Bool.and(b1, b2), b3, c) : Yes(Bool.and(b1, b2))}
      act_timed(G.act(G.choose(set, last, kinds, ps, parts, G.cells_of(w), i, gr), gr, now, 60, last, ps, parts, t, i, w), now, Z.act_timer(G.choose(set, last, kinds, ps, parts, G.cells_of(w), i, gr), gr, now, 60, last, ps, parts, t, i, w), R.and_l(b1, b2, c1), R.and_r(b1, b2, c1))

def thief_timed(+set: Maybe<&2, Nat>, +kinds: Nat, +gr: G.Grain, +t0: U32, +last: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +a: Yes(FF.among(61n, t0))) -> Yes(timed(G.update(Some{G.Lifter{set, kinds, gr, 11, 60}}, G.Lift{t0, last, ps}, parts, t, i, w))):
  lift_timed(Nat.is_lt(List.length(&2, B.Partner, ps), 2n), U32.is_lt((t0 + 11 : U32), 60), set, kinds, gr, t0, last, ps, parts, t, i, w, a, Z.clock_at(61n, t0, a, Z.clocks_right()))

# A place in the list of cells stays one.
def ready_taken(ks: +List<N.Role>, cs: +List<G.Cell>, ds: +List<G.Cell>, p: Nat, +f: ST.Env, a: N.Ready(ks, cs, f), b: N.Ready(ks, ds, f), +t: Yes(G.taken(List.get(&2, G.Cell, cs, p)))) -> Yes(G.taken(List.get(&2, G.Cell, ds, p))):
  match ks cs ds p:
    case ks Nil{} ds p:
      Empty.absurd(Yes(G.taken(List.get(&2, G.Cell, ds, p))), M.clash(t))
    case Nil{} Con{c, s} ds p:
      Empty.absurd(Yes(G.taken(List.get(&2, G.Cell, ds, p))), M.clash(a))
    case Con{k, r} Con{c, s} Nil{} p:
      Empty.absurd(Yes(False{}), M.clash(b))
    case Con{k, r} Con{c, s} Con{d, q} 0n:
      {==}
    case Con{+k, +r} Con{+c, +s} Con{+d, +q} 1n+m:
      (a1, a2) = a
      (b1, b2) = b
      ready_taken(r, s, q, m, f, a2, b2, t)

def set_taken(cs: +List<G.Cell>, p: Nat, +c: G.Cell, t: Yes(G.taken(List.get(&2, G.Cell, List.set(&2, G.Cell, cs, p, c), p)))) -> {List.get(&2, G.Cell, List.set(&2, G.Cell, cs, p, c), p) == Some{c} : Maybe<&2, G.Cell>}:
  match cs p:
    case Nil{} p:
      Empty.absurd({None{} == Some{c} : Maybe<&2, G.Cell>}, M.clash(t))
    case Con{d, r} 0n:
      {==}
    case Con{d, r} 1n+q:
      set_taken(r, q, c, t)

def no_more(l: Nat, +a: Nat, +y: Le(Nat.add(a, 1n+l), 1n)) -> {l == 0n : Nat}:
  match l:
    case 0n:
      {==}
    case 1n++q:
      Empty.absurd({1n+q == 0n : Nat}, M.clash((%A.add_succ(a, q) : Le(1n+_, 1n); (%A.add_succ(a, 1n+q) : Le(_, 1n); y))))

def add_low(+l: Nat, +d: Nat, +a: Nat, +y: Le(Nat.add(a, 1n+l), 1n)) -> {Nat.add(l, d) == d : Nat}:
  %Equal.sym(Nat, l, 0n, no_more(l, a, y)) : {Nat.add(_, d) == d : Nat}
  {==}

def one_sum(dx: Nat, sx: Nat, +y: Le(Nat.add(dx, 1n+sx), 1n)) -> {Nat.add(1n+dx, sx) == 1n : Nat}:
  match dx sx:
    case 0n 0n:
      {==}
    case 0n 1n+q:
      Empty.absurd({2n+q == 1n : Nat}, M.clash(y))
    case 1n++p +sx:
      Empty.absurd({Nat.add(2n+p, sx) == 1n : Nat}, C.more(p, sx, y))

# What is left after the visit.
def Robbed(r: G.Moved, +parts: +List<G.Part>, +x: Nat, +w: G.Work, +p: Maybe<&2, G.Part>, +left: Nat, +dx: Nat) -> Data:
  Two({Q.spots(x, X.done_of(w)) == 1n+dx : Nat}, Two(Yes(Cm.ticking(p, V.look(w, x), 1n)), {C.risk(p, V.look(w, x), left) == C.risk_of(r, left) : Nat}))

def robbed(r: G.Moved, +parts: +List<G.Part>, +x: Nat, +wb: G.Work, +set: Maybe<&2, Nat>, +kd: Nat, +g2: G.Grain, +left: Nat, +tm: Yes(timed(r)), +ok: Yes(Q.ok(r, x, X.start(wb, parts, False{}))), +tk: Yes(G.taken(V.look(G.settle(x, r), x)))) ->
    Robbed(r, parts, x, G.settle(x, r), Some{G.Lifter{set, kd, g2, 11, 60}}, left, Q.spots(x, X.done_of(wb))):
  match r:
    case G.Moved{G.Lift{+t, +g, +ps}, G.Work{+cells, +done, +todo, +sold, +b1, +b2}}:
      +e = {set_taken(cells, x, G.Lift{t, g, ps}, tk) : {List.get(&2, G.Cell, List.set(&2, G.Cell, cells, x, G.Lift{t, g, ps}), x) == Some{G.Lift{t, g, ps}} : Maybe<&2, G.Cell>}}
      +ld = {Tu.line_done(G.Work{cells, done, todo, sold, b1, b2}, wb, x, parts, R.and_l(Q.line(G.Work{cells, done, todo, sold, b1, b2}, X.start(wb, parts, False{})), True{}, ok)) : {Q.spots(x, done) == Q.spots(x, X.done_of(wb)) : Nat}}
      (Equal.trans(Nat, Q.spots(x, x <> done), 1n+Q.spots(x, done), 1n+Q.spots(x, X.done_of(wb)), Equal.cong(Bool, Nat, z => Nat.add(M.ones(z), Q.spots(x, done)), Nat.is_eq(x, x), True{}, A.is_eq_refl(x)), Equal.cong(Nat, Nat, z => 1n+z, Q.spots(x, done), Q.spots(x, X.done_of(wb)), ld)),
        ((%Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, List.set(&2, G.Cell, cells, x, G.Lift{t, g, ps}), x), Some{G.Lift{t, g, ps}}, e) : Yes(Cm.ticking(Some{G.Lifter{set, kd, g2, 11, 60}}, _, 1n)); R.and_i(FF.among(61n, t), True{}, tm, {==})),
          (%Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, List.set(&2, G.Cell, cells, x, G.Lift{t, g, ps}), x), Some{G.Lift{t, g, ps}}, e) : {C.risk(Some{G.Lifter{set, kd, g2, 11, 60}}, _, left) == C.risk_of(G.Moved{G.Lift{t, g, ps}, G.Work{cells, done, todo, sold, b1, b2}}, left) : Nat}; {==})))
    case G.Moved{G.Belt{+load, +low, +nap} +v}:
      Empty.absurd(Robbed(G.Moved{G.Belt{load, low, nap}, v}, parts, x, G.settle(x, G.Moved{G.Belt{load, low, nap}, v}), Some{G.Lifter{set, kd, g2, 11, 60}}, left, Q.spots(x, X.done_of(wb))), M.clash(tm))
    case G.Moved{G.Craft{+mk, +hd, +pg, +tn} +v}:
      Empty.absurd(Robbed(G.Moved{G.Craft{mk, hd, pg, tn}, v}, parts, x, G.settle(x, G.Moved{G.Craft{mk, hd, pg, tn}, v}), Some{G.Lifter{set, kd, g2, 11, 60}}, left, Q.spots(x, X.done_of(wb))), M.clash(tm))
    case G.Moved{G.Held{+it, +fr, +gt, +ag, +ts} +v}:
      Empty.absurd(Robbed(G.Moved{G.Held{it, fr, gt, ag, ts}, v}, parts, x, G.settle(x, G.Moved{G.Held{it, fr, gt, ag, ts}, v}), Some{G.Lifter{set, kd, g2, 11, 60}}, left, Q.spots(x, X.done_of(wb))), M.clash(tm))
    case G.Moved{G.Lanes{+sn, +e1, +n1, +w1, +s1} +v}:
      Empty.absurd(Robbed(G.Moved{G.Lanes{sn, e1, n1, w1, s1}, v}, parts, x, G.settle(x, G.Moved{G.Lanes{sn, e1, n1, w1, s1}, v}), Some{G.Lifter{set, kd, g2, 11, 60}}, left, Q.spots(x, X.done_of(wb))), M.clash(tm))
    case G.Moved{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh} +v}:
      Empty.absurd(Robbed(G.Moved{G.Stock{hd, tk, tn, bf, ct, hh}, v}, parts, x, G.settle(x, G.Moved{G.Stock{hd, tk, tn, bf, ct, hh}, v}), Some{G.Lifter{set, kd, g2, 11, 60}}, left, Q.spots(x, X.done_of(wb))), M.clash(tm))
    case G.Moved{G.Flips{+e1, +n1, +w1, +s1} +v}:
      Empty.absurd(Robbed(G.Moved{G.Flips{e1, n1, w1, s1}, v}, parts, x, G.settle(x, G.Moved{G.Flips{e1, n1, w1, s1}, v}), Some{G.Lifter{set, kd, g2, 11, 60}}, left, Q.spots(x, X.done_of(wb))), M.clash(tm))
    case G.Moved{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn} +v}:
      Empty.absurd(Robbed(G.Moved{G.Tray{ls, ct, fl, cl, wm, tn}, v}, parts, x, G.settle(x, G.Moved{G.Tray{ls, ct, fl, cl, wm, tn}, v}), Some{G.Lifter{set, kd, g2, 11, 60}}, left, Q.spots(x, X.done_of(wb))), M.clash(tm))
    case G.Moved{G.Still{} +v}:
      Empty.absurd(Robbed(G.Moved{G.Still{}, v}, parts, x, G.settle(x, G.Moved{G.Still{}, v}), Some{G.Lifter{set, kd, g2, 11, 60}}, left, Q.spots(x, X.done_of(wb))), M.clash(tm))

def same_thief(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +t: B.Tick, +item: Maybe<&2, Nat>, +kd: Nat, +g2: G.Grain, +un: U32, +fu: U32, +t0: U32, +l2: Nat, +p2: +List<B.Partner>, +ep: {List.get(&2, G.Part, parts, x) == Some{G.Lifter{item, kd, g2, un, fu}} : Maybe<&2, G.Part>}, +ec: {List.get(&2, G.Cell, cells, x) == Some{G.Lift{t0, l2, p2}} : Maybe<&2, G.Cell>}, +us: Yes(usual(List.get(&2, G.Part, parts, x)))) ->
    Two({List.get(&2, G.Part, parts, x) == Some{G.Lifter{item, kd, g2, 11, 60}} : Maybe<&2, G.Part>}, {G.visit(List.get(&2, G.Cell, cells, x), List.get(&2, G.Part, parts, x), parts, t, x, G.Work{cells, done, r, sold, b1, b2}) == G.settle(x, G.update(Some{G.Lifter{item, kd, g2, 11, 60}}, G.Lift{t0, l2, p2}, parts, t, x, G.Work{cells, done, r, sold, b1, b2})) : G.Work}):
  +uu = {(%ep : Yes(usual(_)); us) : Yes(Bool.and(U32.is_eq(un, 11), U32.is_eq(fu, 60)))}
  +e1 = {M.u32_sound(un, 11, R.and_l(U32.is_eq(un, 11), U32.is_eq(fu, 60), uu)) : {un == 11 : U32}}
  +e2 = {M.u32_sound(fu, 60, R.and_r(U32.is_eq(un, 11), U32.is_eq(fu, 60), uu)) : {fu == 60 : U32}}
  +ep2 = {(%e1 : {List.get(&2, G.Part, parts, x) == Some{G.Lifter{item, kd, g2, _, 60}} : Maybe<&2, G.Part>}; (%e2 : {List.get(&2, G.Part, parts, x) == Some{G.Lifter{item, kd, g2, un, _}} : Maybe<&2, G.Part>}; ep)) : {List.get(&2, G.Part, parts, x) == Some{G.Lifter{item, kd, g2, 11, 60}} : Maybe<&2, G.Part>}}
  (ep2, (%Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, cells, x), Some{G.Lift{t0, l2, p2}}, ec) : {G.visit(_, List.get(&2, G.Part, parts, x), parts, t, x, G.Work{cells, done, r, sold, b1, b2}) == G.settle(x, G.update(Some{G.Lifter{item, kd, g2, 11, 60}}, G.Lift{t0, l2, p2}, parts, t, x, G.Work{cells, done, r, sold, b1, b2})) : G.Work};
    (%Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, parts, x), Some{G.Lifter{item, kd, g2, 11, 60}}, ep2) : {G.visit(Some{G.Lift{t0, l2, p2}}, _, parts, t, x, G.Work{cells, done, r, sold, b1, b2}) == G.settle(x, G.update(Some{G.Lifter{item, kd, g2, 11, 60}}, G.Lift{t0, l2, p2}, parts, t, x, G.Work{cells, done, r, sold, b1, b2})) : G.Work}; {==})))

def calm_thief(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: Shape(ps, o, rot, ud, i, js), +n0: Nat, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +t: B.Tick, +set: Maybe<&2, Nat>, +kd: Nat, +g2: G.Grain, +t0: U32, +l2: Nat, +p2: +List<B.Partner>, +nh: No(Nat.is_eq(x, h)), +ep: {List.get(&2, G.Part, parts, x) == Some{G.Lifter{set, kd, g2, 11, 60}} : Maybe<&2, G.Part>}, +ec: {List.get(&2, G.Cell, cells, x) == Some{G.Lift{t0, l2, p2}} : Maybe<&2, G.Cell>},
  +q: {G.visit(List.get(&2, G.Cell, cells, x), List.get(&2, G.Part, parts, x), parts, t, x, G.Work{cells, done, r, sold, b1, b2}) == G.settle(x, G.update(Some{G.Lifter{set, kd, g2, 11, 60}}, G.Lift{t0, l2, p2}, parts, t, x, G.Work{cells, done, r, sold, b1, b2})) : G.Work}, +u: Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, x <> r, sold, b1, b2})) -> Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.visit(List.get(&2, G.Cell, cells, x), List.get(&2, G.Part, parts, x), parts, t, x, G.Work{cells, done, r, sold, b1, b2})):
  +vv = {G.visit(List.get(&2, G.Cell, cells, x), List.get(&2, G.Part, parts, x), parts, t, x, G.Work{cells, done, r, sold, b1, b2}) : G.Work}
  +uv = {G.settle(x, G.update(Some{G.Lifter{set, kd, g2, 11, 60}}, G.Lift{t0, l2, p2}, parts, t, x, G.Work{cells, done, r, sold, b1, b2})) : G.Work}
  +lc = {Some{G.Lift{t0, l2, p2}} : Maybe<&2, G.Cell>}
  +d = {Q.spots(h, done) : Nat}
  +dx = {Q.spots(x, done) : Nat}
  +sx = {Q.spots(x, r) : Nat}
  +left = {Nat.add(sx, d) : Nat}
  +b = {base_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, x <> r, sold, b1, b2}, u) : Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, x <> r, sold, b1, b2}, Nat.add(d, n0))}
  +on = {once_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, x <> r, sold, b1, b2}, u) : {Nat.add(d, th(h, G.Work{cells, done, x <> r, sold, b1, b2})) == 1n : Nat}}
  +ld = {sum_low(d, th(h, G.Work{cells, done, x <> r, sold, b1, b2}), on) : Le(d, 1n)}
  +xx = {Equal.cong(Bool, Nat, z => Nat.add(M.ones(z), sx), Nat.is_eq(x, x), True{}, A.is_eq_refl(x)) : {Q.spots(x, x <> r) == 1n+sx : Nat}}
  +ti = {(%xx : Yes(Cm.ticking(Some{G.Lifter{set, kd, g2, 11, 60}}, lc, Nat.add(dx, _))); (%ec : Yes(Cm.ticking(Some{G.Lifter{set, kd, g2, 11, 60}}, _, Nat.add(dx, Q.spots(x, x <> r)))); (%ep : Yes(Cm.ticking(_, List.get(&2, G.Cell, cells, x), Nat.add(dx, Q.spots(x, x <> r)))); tick_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, x <> r, sold, b1, b2}, u)))) : Yes(Bool.and(FF.among(61n, t0), Nat.is_le(Nat.add(dx, 1n+sx), 1n)))}
  +am = {R.and_l(FF.among(61n, t0), Nat.is_le(Nat.add(dx, 1n+sx), 1n), ti) : Yes(FF.among(61n, t0))}
  +cn = {R.and_r(FF.among(61n, t0), Nat.is_le(Nat.add(dx, 1n+sx), 1n), ti) : Le(Nat.add(dx, 1n+sx), 1n)}
  +le = {(%Equal.sym(Nat, left, d, add_low(sx, d, dx, cn)) : Le(_, 1n); ld) : Le(left, 1n)}
  +bv = {base_any(Nat.is_eq(x, i), k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, cells, done, r, sold, b1, b2, t, x, Nat.add(d, n0), nh, b, {==}) : Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, vv, Nat.add(d, n0))}
  +tk = {ready_taken(hp, cells, G.cells_of(vv), x, N.world(k, N.looks(hp), bad, mk, None{}), ready_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, x <> r, sold, b1, b2}, Nat.add(d, n0), b), ready_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, vv, Nat.add(d, n0), bv), (%Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, cells, x), lc, ec) : Yes(G.taken(_)); {==})) : Yes(G.taken(V.look(vv, x)))}
  +rb = {robbed(G.update(Some{G.Lifter{set, kd, g2, 11, 60}}, G.Lift{t0, l2, p2}, parts, t, x, G.Work{cells, done, r, sold, b1, b2}), parts, x, G.Work{cells, done, r, sold, b1, b2}, set, kd, g2, left, thief_timed(set, kd, g2, t0, l2, p2, parts, t, x, G.Work{cells, done, r, sold, b1, b2}, am), X.any_update(Some{G.Lifter{set, kd, g2, 11, 60}}, G.Lift{t0, l2, p2}, parts, t, x, G.Work{cells, done, r, sold, b1, b2}, False{}, {==}), (%q : Yes(G.taken(V.look(_, x))); tk)) : Robbed(G.update(Some{G.Lifter{set, kd, g2, 11, 60}}, G.Lift{t0, l2, p2}, parts, t, x, G.Work{cells, done, r, sold, b1, b2}), parts, x, uv, Some{G.Lifter{set, kd, g2, 11, 60}}, left, dx)}
  +s2 = {ST.snd({Q.spots(x, X.done_of(uv)) == 1n+dx : Nat}, Two(Yes(Cm.ticking(Some{G.Lifter{set, kd, g2, 11, 60}}, V.look(uv, x), 1n)), {C.risk(Some{G.Lifter{set, kd, g2, 11, 60}}, V.look(uv, x), left) == C.risk_of(G.update(Some{G.Lifter{set, kd, g2, 11, 60}}, G.Lift{t0, l2, p2}, parts, t, x, G.Work{cells, done, r, sold, b1, b2}), left) : Nat}), rb) : Two(Yes(Cm.ticking(Some{G.Lifter{set, kd, g2, 11, 60}}, V.look(uv, x), 1n)), {C.risk(Some{G.Lifter{set, kd, g2, 11, 60}}, V.look(uv, x), left) == C.risk_of(G.update(Some{G.Lifter{set, kd, g2, 11, 60}}, G.Lift{t0, l2, p2}, parts, t, x, G.Work{cells, done, r, sold, b1, b2}), left) : Nat})}
  +g1 = {ST.fst({Q.spots(x, X.done_of(uv)) == 1n+dx : Nat}, Two(Yes(Cm.ticking(Some{G.Lifter{set, kd, g2, 11, 60}}, V.look(uv, x), 1n)), {C.risk(Some{G.Lifter{set, kd, g2, 11, 60}}, V.look(uv, x), left) == C.risk_of(G.update(Some{G.Lifter{set, kd, g2, 11, 60}}, G.Lift{t0, l2, p2}, parts, t, x, G.Work{cells, done, r, sold, b1, b2}), left) : Nat}), rb) : {Q.spots(x, X.done_of(uv)) == 1n+dx : Nat}}
  +g2x = {ST.fst(Yes(Cm.ticking(Some{G.Lifter{set, kd, g2, 11, 60}}, V.look(uv, x), 1n)), {C.risk(Some{G.Lifter{set, kd, g2, 11, 60}}, V.look(uv, x), left) == C.risk_of(G.update(Some{G.Lifter{set, kd, g2, 11, 60}}, G.Lift{t0, l2, p2}, parts, t, x, G.Work{cells, done, r, sold, b1, b2}), left) : Nat}, s2) : Yes(Cm.ticking(Some{G.Lifter{set, kd, g2, 11, 60}}, V.look(uv, x), 1n))}
  +g3 = {ST.snd(Yes(Cm.ticking(Some{G.Lifter{set, kd, g2, 11, 60}}, V.look(uv, x), 1n)), {C.risk(Some{G.Lifter{set, kd, g2, 11, 60}}, V.look(uv, x), left) == C.risk_of(G.update(Some{G.Lifter{set, kd, g2, 11, 60}}, G.Lift{t0, l2, p2}, parts, t, x, G.Work{cells, done, r, sold, b1, b2}), left) : Nat}, s2) : {C.risk(Some{G.Lifter{set, kd, g2, 11, 60}}, V.look(uv, x), left) == C.risk_of(G.update(Some{G.Lifter{set, kd, g2, 11, 60}}, G.Lift{t0, l2, p2}, parts, t, x, G.Work{cells, done, r, sold, b1, b2}), left) : Nat}}
  +e3 = {Tu.visit_done(lc, Some{G.Lifter{set, kd, g2, 11, 60}}, parts, t, x, G.Work{cells, done, r, sold, b1, b2}, h, nh) : {dh(h, uv) == d : Nat}}
  +e4 = {Tu.visit_todo(lc, Some{G.Lifter{set, kd, g2, 11, 60}}, parts, t, x, G.Work{cells, done, r, sold, b1, b2}, x, lift_norail(List.get(&2, G.Part, parts, x), (%Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, parts, x), Some{G.Lifter{set, kd, g2, 11, 60}}, ep) : Yes(F.is_lift(_)); {==}))) : {th(x, uv) == sx : Nat}}
  +e5 = {Equal.trans(Nat, Nat.add(dh(x, uv), th(x, uv)), Nat.add(1n+dx, sx), 1n, (%Equal.sym(Nat, dh(x, uv), 1n+dx, g1) : {Nat.add(_, th(x, uv)) == Nat.add(1n+dx, sx) : Nat}; (%Equal.sym(Nat, th(x, uv), sx, e4) : {Nat.add(1n+dx, _) == Nat.add(1n+dx, sx) : Nat}; {==})), one_sum(dx, sx, cn)) : {Nat.add(dh(x, uv), th(x, uv)) == 1n : Nat}}
  +rk0 = {(%Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, parts, x), Some{G.Lifter{set, kd, g2, 11, 60}}, ep) : {C.risk(_, List.get(&2, G.Cell, cells, x), Nat.add(Q.spots(x, x <> r), d)) == M.ones(Bool.not(Z.waits(1n+left, t0))) : Nat}; (%Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, cells, x), lc, ec) : {C.risk(Some{G.Lifter{set, kd, g2, 11, 60}}, _, Nat.add(Q.spots(x, x <> r), d)) == M.ones(Bool.not(Z.waits(1n+left, t0))) : Nat};
    (%Equal.sym(Nat, Q.spots(x, x <> r), 1n+sx, xx) : {C.risk(Some{G.Lifter{set, kd, g2, 11, 60}}, lc, Nat.add(_, d)) == M.ones(Bool.not(Z.waits(1n+left, t0))) : Nat}; {==}))) : {riskw(parts, h, x, G.Work{cells, done, x <> r, sold, b1, b2}) == M.ones(Bool.not(Z.waits(1n+left, t0))) : Nat}}
  +rk1 = {(%Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, parts, x), Some{G.Lifter{set, kd, g2, 11, 60}}, ep) : {C.risk(_, V.look(uv, x), Nat.add(th(x, uv), dh(h, uv))) == C.risk_of(G.update(Some{G.Lifter{set, kd, g2, 11, 60}}, G.Lift{t0, l2, p2}, parts, t, x, G.Work{cells, done, r, sold, b1, b2}), left) : Nat}; (%Equal.sym(Nat, th(x, uv), sx, e4) : {C.risk(Some{G.Lifter{set, kd, g2, 11, 60}}, V.look(uv, x), Nat.add(_, dh(h, uv))) == C.risk_of(G.update(Some{G.Lifter{set, kd, g2, 11, 60}}, G.Lift{t0, l2, p2}, parts, t, x, G.Work{cells, done, r, sold, b1, b2}), left) : Nat}; (%Equal.sym(Nat, dh(h, uv), d, e3) : {C.risk(Some{G.Lifter{set, kd, g2, 11, 60}}, V.look(uv, x), Nat.add(sx, _)) == C.risk_of(G.update(Some{G.Lifter{set, kd, g2, 11, 60}}, G.Lift{t0, l2, p2}, parts, t, x, G.Work{cells, done, r, sold, b1, b2}), left) : Nat}; g3))) : {riskw(parts, h, x, uv) == C.risk_of(G.update(Some{G.Lifter{set, kd, g2, 11, 60}}, G.Lift{t0, l2, p2}, parts, t, x, G.Work{cells, done, r, sold, b1, b2}), left) : Nat}}
  +e6 = {(%Equal.sym(G.Work, vv, uv, q) : {dh(h, _) == d : Nat}; e3) : {dh(h, vv) == d : Nat}}
  ((%Equal.sym(Nat, dh(h, vv), d, e6) : Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, vv, Nat.add(_, n0)); bv),
    (once_else(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, cells, done, r, sold, b1, b2, t, x, nh, on),
      ((%Equal.sym(G.Work, vv, uv, q) : Yes(Cm.ticking(List.get(&2, G.Part, parts, x), V.look(_, x), Nat.add(dh(x, _), th(x, _)))); (%Equal.sym(Nat, Nat.add(dh(x, uv), th(x, uv)), 1n, e5) : Yes(Cm.ticking(List.get(&2, G.Part, parts, x), V.look(uv, x), _)); (%Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, parts, x), Some{G.Lifter{set, kd, g2, 11, 60}}, ep) : Yes(Cm.ticking(_, V.look(uv, x), 1n)); g2x))),
        (%Equal.sym(G.Work, vv, uv, q) : Yes(C.mates(js, _, h, mk, go, n0, riskw(parts, h, x, _))); (%Equal.sym(Nat, riskw(parts, h, x, uv), C.risk_of(G.update(Some{G.Lifter{set, kd, g2, 11, 60}}, G.Lift{t0, l2, p2}, parts, t, x, G.Work{cells, done, r, sold, b1, b2}), left), rk1) : Yes(C.mates(js, uv, h, mk, go, n0, _));
          C.mates_rob(js, parts, t, x, cells, done, r, sold, b1, b2, h, mk, go, n0, gr, ps, left, J.pick(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 6n, ck), set, kd, g2, t0, l2, p2, ep, nh, le, am, J.pick(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 5n, ck), (%rk0 : Yes(C.mates(js, G.Work{cells, done, x <> r, sold, b1, b2}, h, mk, go, n0, _)); mates_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, x <> r, sold, b1, b2}, u))))))))

# ---- The hungry unloader's own visit ----

def before(n: Nat) -> Nat:
  match n:
    case 0n:
      0n
    case 1n+p:
      p

def none_done(d: Nat, +h: Nat, +r: +List<Nat>, +e: {Nat.add(d, Q.spots(h, h <> r)) == 1n : Nat}) -> Two({d == 0n : Nat}, {Q.spots(h, r) == 0n : Nat}):
  match d:
    case 0n:
      +s = {Q.spots(h, r) : Nat}
      +xx = {Equal.cong(Bool, Nat, z => Nat.add(M.ones(z), s), Nat.is_eq(h, h), True{}, A.is_eq_refl(h)) : {Q.spots(h, h <> r) == 1n+s : Nat}}
      ({==}, Equal.cong(Nat, Nat, z => before(z), 1n+s, 1n, Equal.trans(Nat, 1n+s, Q.spots(h, h <> r), 1n, Equal.sym(Nat, Q.spots(h, h <> r), 1n+s, xx), e)))
    case 1n++p:
      +s = {Q.spots(h, r) : Nat}
      +xx = {Equal.cong(Bool, Nat, z => Nat.add(M.ones(z), s), Nat.is_eq(h, h), True{}, A.is_eq_refl(h)) : {Q.spots(h, h <> r) == 1n+s : Nat}}
      Empty.absurd(Two({1n+p == 0n : Nat}, {s == 0n : Nat}), C.more(p, s, (%xx : Le(Nat.add(1n+p, _), 1n); (%Equal.sym(Nat, Nat.add(1n+p, Q.spots(h, h <> r)), 1n, e) : Le(_, 1n); {==}))))

def mouth_kept(+cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +h: Nat, +o: Nat, +nc: G.Cell, +ne: No(Nat.is_eq(h, o)), m: Cm.Mouth(G.Work{cells, done, h <> r, sold, b1, b2}, o)) -> Cm.Mouth(G.Work{List.set(&2, G.Cell, cells, h, nc), h <> done, r, sold, b1, b2}, o):
  (+nap, u) = m
  (e, z) = u
  (nap, (Equal.trans(Maybe<&2, G.Cell>, List.get(&2, G.Cell, List.set(&2, G.Cell, cells, h, nc), o), List.get(&2, G.Cell, cells, o), Some{G.Belt{G.Empty{}, M.one(), nap}}, V.get_other(cells, h, o, nc, not_no(Nat.is_eq(h, o), ne)), e),
    Cm.three(Nat.is_eq(nap, 60n), X.among(o, h <> r), X.among(o, done), X.among(o, r), X.among(o, h <> done), z, q => X.tail_has(h, o, r, ne, q),
      q => X.more_has(Q.spots(o, done), Q.spots(o, h <> done), q, A.le_add_l(M.ones(Nat.is_eq(h, o)), Q.spots(o, done))))))

def calm_hungry(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: Shape(ps, o, rot, ud, i, js), +n0: Nat, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +no: No(Nat.is_eq(h, o)), +ni: No(Nat.is_eq(h, i)), +e0: {Q.spots(h, done) == 0n : Nat}, +e1: {Q.spots(h, r) == 0n : Nat}, +dr: Yes(Bool.or(Bool.not(V.ready(n0)), V.dries(kinds, last, gr, go, ps, parts, cells, h))), +u: Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, h <> r, sold, b1, b2})) -> Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{List.set(&2, G.Cell, cells, h, G.Lift{V.tmr(1n+n0), last, ps}), h <> done, r, sold, b1, b2}):
  +ww = {G.Work{List.set(&2, G.Cell, cells, h, G.Lift{V.tmr(1n+n0), last, ps}), h <> done, r, sold, b1, b2} : G.Work}
  +d = {Q.spots(h, done) : Nat}
  +b = {base_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, h <> r, sold, b1, b2}, u) : Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, h <> r, sold, b1, b2}, Nat.add(d, n0))}
  +nx = {no_not(Nat.is_eq(h, x), J.pick(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 12n, ck)) : No(Nat.is_eq(h, x))}
  +cx = {V.get_other(cells, h, x, G.Lift{V.tmr(1n+n0), last, ps}, not_no(Nat.is_eq(h, x), nx)) : {V.look(ww, x) == List.get(&2, G.Cell, cells, x) : Maybe<&2, G.Cell>}}
  +e2 = {Equal.trans(Nat, Q.spots(h, h <> done), 1n+d, 1n, Equal.cong(Bool, Nat, z => Nat.add(M.ones(z), d), Nat.is_eq(h, h), True{}, A.is_eq_refl(h)), Equal.cong(Nat, Nat, z => 1n+z, d, 0n, e0)) : {dh(h, ww) == 1n : Nat}}
  +tk = {(%Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, cells, h), Some{G.Lift{V.tmr(Nat.add(d, n0)), last, ps}}, cell_h(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, h <> r, sold, b1, b2}, Nat.add(d, n0), b)) : Yes(G.taken(_)); {==}) : Yes(G.taken(List.get(&2, G.Cell, cells, h)))}
  ((%Equal.sym(Nat, dh(h, ww), 1n, e2) : Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ww, Nat.add(_, n0));
      (V.get_same(cells, h, G.Lift{V.tmr(1n+n0), last, ps}, tk), (Equal.trans(Maybe<&2, G.Cell>, V.look(ww, i), List.get(&2, G.Cell, cells, i), Some{ci}, V.get_other(cells, h, i, G.Lift{V.tmr(1n+n0), last, ps}, not_no(Nat.is_eq(h, i), ni)), cell_i(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, h <> r, sold, b1, b2}, Nat.add(d, n0), b)),
        (mouth_kept(cells, done, r, sold, b1, b2, h, o, G.Lift{V.tmr(1n+n0), last, ps}, no, mouth_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, h <> r, sold, b1, b2}, Nat.add(d, n0), b)), E.ready_set(hp, cells, h, G.Lift{V.tmr(1n+n0), last, ps}, N.world(k, N.looks(hp), bad, mk, None{}), E.keep_ready(N.role_at(hp, h), G.Lift{V.tmr(1n+n0), last, ps}, N.world(k, N.looks(hp), bad, mk, None{}), J.pick(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 1n, ck), {==}), ready_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, h <> r, sold, b1, b2}, Nat.add(d, n0), b)))))),
    ((%Equal.sym(Nat, dh(h, ww), 1n, e2) : {Nat.add(_, Q.spots(h, r)) == 1n : Nat}; Equal.cong(Nat, Nat, z => 1n+z, Q.spots(h, r), 0n, e1)),
      ((%Equal.sym(Maybe<&2, G.Cell>, V.look(ww, x), List.get(&2, G.Cell, cells, x), cx) : Yes(Cm.ticking(List.get(&2, G.Part, parts, x), _, Nat.add(Q.spots(x, h <> done), Q.spots(x, r)))); (%Equal.sym(Nat, Q.spots(x, h <> done), Q.spots(x, done), later_spots(h, x, done, nx)) : Yes(Cm.ticking(List.get(&2, G.Part, parts, x), List.get(&2, G.Cell, cells, x), Nat.add(_, Q.spots(x, r))));
          (%later_spots(h, x, r, nx) : Yes(Cm.ticking(List.get(&2, G.Part, parts, x), List.get(&2, G.Cell, cells, x), Nat.add(Q.spots(x, done), _))); tick_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, h <> r, sold, b1, b2}, u)))),
        C.mates_hungry(js, h, parts, cells, done, r, sold, b1, b2, G.Lift{V.tmr(1n+n0), last, ps}, mk, go, n0, riskw(parts, h, x, G.Work{cells, done, h <> r, sold, b1, b2}), riskw(parts, h, x, ww), kinds, last, gr, ps, None{}, kinds, gr, eh, e0, J.pick(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 5n, ck), J.pick(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 7n, ck), dr, mates_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, h <> r, sold, b1, b2}, u)))))

# The item lies on o.
def settle_ahead(r: G.Moved, +h: Nat, +o: Nat, +go: Nat, +ne: Yes(Bool.not(Nat.is_eq(h, o))), +y: Yes(V.fronted(V.look(V.work_of(r), o), go, 0n))) -> Yes(X.ahead(V.look(G.settle(h, r), o), go, 28n, 0n)):
  match r:
    case G.Moved{+c, +w}:
      %Equal.sym(+List<G.Cell>, G.cells_of(G.requeue(G.cell_asleep(c), c, h, w)), List.set(&2, G.Cell, G.cells_of(w), h, c), J.settle_plain(G.cell_asleep(c), c, h, w)) : Yes(X.ahead(List.get(&2, G.Cell, _, o), go, 28n, 0n))
      %Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, List.set(&2, G.Cell, G.cells_of(w), h, c), o), V.look(w, o), V.get_other(G.cells_of(w), h, o, c, ne)) : Yes(X.ahead(_, go, 28n, 0n))
      X.ahead_head(V.look(w, o), go, 28n, 0n, y)

def roused_todo(w: G.Work, +o: Nat, +nap: Nat, +e: Yes(Nat.is_eq(nap, 60n)), +y: Yes(V.roused(o, nap, w))) -> Yes(X.among(o, X.todo_of(w))):
  match w:
    case G.Work{cells, done, +todo, sold, wrong, lost}:
      T.either(Bool.not(Nat.is_eq(nap, 60n)), B.has(Q.spots(o, todo)), Yes(B.has(Q.spots(o, todo))), y, z => Empty.absurd(Yes(B.has(Q.spots(o, todo))), R.not_both(Nat.is_eq(nap, 60n), e, z)), z => z)

def settle_among(r: G.Moved, +h: Nat, +o: Nat, +y: Yes(X.among(o, X.todo_of(V.work_of(r))))) -> Yes(X.among(o, X.todo_of(G.settle(h, r)))):
  match r:
    case G.Moved{+c, +w}:
      X.requeue_todo(G.cell_asleep(c), c, h, w, o, y)

def lain(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: Shape(ps, o, rot, ud, i, js), +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +n0: Nat, +t: B.Tick, +nap: Nat, +no: No(Nat.is_eq(h, o)), +q: {G.visit(List.get(&2, G.Cell, cells, h), List.get(&2, G.Part, parts, h), parts, t, h, G.Work{cells, done, r, sold, b1, b2}) == G.settle(h, G.update(Some{G.Lifter{None{}, kinds, gr, 11, 60}}, G.Lift{V.tmr(n0), last, ps}, parts, t, h, G.Work{cells, done, r, sold, b1, b2})) : G.Work}, +z: Yes(Cm.rest_or(nap, X.among(o, h <> r), X.among(o, done))), f: V.Fronted(go, o, nap, V.work_of(G.update(Some{G.Lifter{None{}, kinds, gr, 11, 60}}, G.Lift{V.tmr(n0), last, ps}, parts, t, h, G.Work{cells, done, r, sold, b1, b2})))) -> Yes(X.lies(G.visit(List.get(&2, G.Cell, cells, h), List.get(&2, G.Part, parts, h), parts, t, h, G.Work{cells, done, r, sold, b1, b2}), o, go, 28n, 0n)):
  (f1, +f2) = f
  +vv = {G.visit(List.get(&2, G.Cell, cells, h), List.get(&2, G.Part, parts, h), parts, t, h, G.Work{cells, done, r, sold, b1, b2}) : G.Work}
  +sv = {G.settle(h, G.update(Some{G.Lifter{None{}, kinds, gr, 11, 60}}, G.Lift{V.tmr(n0), last, ps}, parts, t, h, G.Work{cells, done, r, sold, b1, b2})) : G.Work}
  +t1 = {X.among(o, X.todo_of(vv)) : Bool}
  +t2 = {X.among(o, X.done_of(vv)) : Bool}
  +cl = {List.get(&2, G.Cell, cells, h) : Maybe<&2, G.Cell>}
  X.lie2(vv, o, go, 28n, 0n, (%Equal.sym(G.Work, vv, sv, q) : Yes(X.ahead(V.look(_, o), go, 28n, 0n)); settle_ahead(G.update(Some{G.Lifter{None{}, kinds, gr, 11, 60}}, G.Lift{V.tmr(n0), last, ps}, parts, t, h, G.Work{cells, done, r, sold, b1, b2}), h, o, go, not_no(Nat.is_eq(h, o), no), f1)),
    T.either(Nat.is_eq(nap, 60n), Bool.or(X.among(o, h <> r), X.among(o, done)), Yes(Bool.or(t1, t2)), z,
      e => T.or_l(t1, t2, (%Equal.sym(G.Work, vv, sv, q) : Yes(X.among(o, X.todo_of(_))); settle_among(G.update(Some{G.Lifter{None{}, kinds, gr, 11, 60}}, G.Lift{V.tmr(n0), last, ps}, parts, t, h, G.Work{cells, done, r, sold, b1, b2}), h, o, roused_todo(V.work_of(G.update(Some{G.Lifter{None{}, kinds, gr, 11, 60}}, G.Lift{V.tmr(n0), last, ps}, parts, t, h, G.Work{cells, done, r, sold, b1, b2})), o, nap, e, f2)))),
      e => T.either(X.among(o, h <> r), X.among(o, done), Yes(Bool.or(t1, t2)), e, a => T.or_l(t1, t2, X.visit_todo(cl, List.get(&2, G.Part, parts, h), parts, t, h, G.Work{cells, done, r, sold, b1, b2}, o, X.tail_has(h, o, r, no, a))), a => T.or_r(t1, t2, X.visit_done(cl, List.get(&2, G.Part, parts, h), parts, t, h, G.Work{cells, done, r, sold, b1, b2}, o, a)))))

def turned_out(b: Bool, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: Shape(ps, o, rot, ud, i, js), +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +n0: Nat, +t: B.Tick, +nap: Nat, +no: No(Nat.is_eq(h, o)), +ni: No(Nat.is_eq(h, i)), +e0: {Q.spots(h, done) == 0n : Nat}, +e1: {Q.spots(h, r) == 0n : Nat}, +q: {G.visit(List.get(&2, G.Cell, cells, h), List.get(&2, G.Part, parts, h), parts, t, h, G.Work{cells, done, r, sold, b1, b2}) == G.settle(h, G.update(Some{G.Lifter{None{}, kinds, gr, 11, 60}}, G.Lift{V.tmr(n0), last, ps}, parts, t, h, G.Work{cells, done, r, sold, b1, b2})) : G.Work}, +z: Yes(Cm.rest_or(nap, X.among(o, h <> r), X.among(o, done))),
  +u: Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, h <> r, sold, b1, b2}), tn: V.Turn(b, Bool.or(Bool.not(V.ready(n0)), V.dries(kinds, last, gr, go, ps, parts, cells, h)), V.tmr(1n+n0), last, go, o, nap, ps, G.Work{cells, done, r, sold, b1, b2}, G.update(Some{G.Lifter{None{}, kinds, gr, 11, 60}}, G.Lift{V.tmr(n0), last, ps}, parts, t, h, G.Work{cells, done, r, sold, b1, b2}))) -> Outcome(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.visit(List.get(&2, G.Cell, cells, h), List.get(&2, G.Part, parts, h), parts, t, h, G.Work{cells, done, r, sold, b1, b2})):
  match b:
    case True{}:
      (e, dr) = tn
      (True{}, (%Equal.sym(G.Work, G.visit(List.get(&2, G.Cell, cells, h), List.get(&2, G.Part, parts, h), parts, t, h, G.Work{cells, done, r, sold, b1, b2}), G.settle(h, G.update(Some{G.Lifter{None{}, kinds, gr, 11, 60}}, G.Lift{V.tmr(n0), last, ps}, parts, t, h, G.Work{cells, done, r, sold, b1, b2})), q) : Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, _); (%Equal.sym(G.Moved, G.update(Some{G.Lifter{None{}, kinds, gr, 11, 60}}, G.Lift{V.tmr(n0), last, ps}, parts, t, h, G.Work{cells, done, r, sold, b1, b2}), G.Moved{G.Lift{V.tmr(1n+n0), last, ps}, G.Work{cells, done, r, sold, b1, b2}}, e) : Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.settle(h, _)); calm_hungry(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, cells, done, r, sold, b1, b2, no, ni, e0, e1, dr, u))))
    case False{}:
      (False{}, lain(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, cells, done, r, sold, b1, b2, n0, t, nap, no, q, z, tn))

def out_of(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: Shape(ps, o, rot, ud, i, js), +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +n0: Nat, +t: B.Tick, +nap: Nat, +no: No(Nat.is_eq(h, o)), +ni: No(Nat.is_eq(h, i)), +e0: {Q.spots(h, done) == 0n : Nat}, +e1: {Q.spots(h, r) == 0n : Nat}, +q: {G.visit(List.get(&2, G.Cell, cells, h), List.get(&2, G.Part, parts, h), parts, t, h, G.Work{cells, done, r, sold, b1, b2}) == G.settle(h, G.update(Some{G.Lifter{None{}, kinds, gr, 11, 60}}, G.Lift{V.tmr(n0), last, ps}, parts, t, h, G.Work{cells, done, r, sold, b1, b2})) : G.Work}, +z: Yes(Cm.rest_or(nap, X.among(o, h <> r), X.among(o, done))),
  +u: Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, h <> r, sold, b1, b2}), tn: V.Turned(Bool.or(Bool.not(V.ready(n0)), V.dries(kinds, last, gr, go, ps, parts, cells, h)), V.tmr(1n+n0), last, go, o, nap, ps, G.Work{cells, done, r, sold, b1, b2}, G.update(Some{G.Lifter{None{}, kinds, gr, 11, 60}}, G.Lift{V.tmr(n0), last, ps}, parts, t, h, G.Work{cells, done, r, sold, b1, b2}))) -> Outcome(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.visit(List.get(&2, G.Cell, cells, h), List.get(&2, G.Part, parts, h), parts, t, h, G.Work{cells, done, r, sold, b1, b2})):
  (+b, tt) = tn
  turned_out(b, k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, cells, done, r, sold, b1, b2, n0, t, nap, no, ni, e0, e1, q, z, u, tt)

def hungry_go(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: Shape(ps, o, rot, ud, i, js), +n0: Nat, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +t: B.Tick, +u: Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, h <> r, sold, b1, b2}), +zz: Two({Q.spots(h, done) == 0n : Nat}, {Q.spots(h, r) == 0n : Nat}), m: Cm.Mouth(G.Work{cells, done, h <> r, sold, b1, b2}, o)) -> Outcome(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.visit(List.get(&2, G.Cell, cells, h), List.get(&2, G.Part, parts, h), parts, t, h, G.Work{cells, done, r, sold, b1, b2})):
  (+nap, w) = m
  (+ec, +z) = w
  +d = {Q.spots(h, done) : Nat}
  +e0 = {ST.fst({d == 0n : Nat}, {Q.spots(h, r) == 0n : Nat}, zz) : {d == 0n : Nat}}
  +e1 = {ST.snd({d == 0n : Nat}, {Q.spots(h, r) == 0n : Nat}, zz) : {Q.spots(h, r) == 0n : Nat}}
  +b = {base_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, h <> r, sold, b1, b2}, u) : Base(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, h <> r, sold, b1, b2}, Nat.add(d, n0))}
  +eh2 = {(%e0 : {List.get(&2, G.Cell, cells, h) == Some{G.Lift{V.tmr(Nat.add(_, n0)), last, ps}} : Maybe<&2, G.Cell>}; cell_h(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, h <> r, sold, b1, b2}, Nat.add(d, n0), b)) : {List.get(&2, G.Cell, cells, h) == Some{G.Lift{V.tmr(n0), last, ps}} : Maybe<&2, G.Cell>}}
  +q = {(%Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, cells, h), Some{G.Lift{V.tmr(n0), last, ps}}, eh2) : {G.visit(_, List.get(&2, G.Part, parts, h), parts, t, h, G.Work{cells, done, r, sold, b1, b2}) == G.settle(h, G.update(Some{G.Lifter{None{}, kinds, gr, 11, 60}}, G.Lift{V.tmr(n0), last, ps}, parts, t, h, G.Work{cells, done, r, sold, b1, b2})) : G.Work}; (%Equal.sym(Maybe<&2, G.Part>, List.get(&2, G.Part, parts, h), Some{G.Lifter{None{}, kinds, gr, 11, 60}}, eh) : {G.visit(Some{G.Lift{V.tmr(n0), last, ps}}, _, parts, t, h, G.Work{cells, done, r, sold, b1, b2}) == G.settle(h, G.update(Some{G.Lifter{None{}, kinds, gr, 11, 60}}, G.Lift{V.tmr(n0), last, ps}, parts, t, h, G.Work{cells, done, r, sold, b1, b2})) : G.Work}; {==})) : {G.visit(List.get(&2, G.Cell, cells, h), List.get(&2, G.Part, parts, h), parts, t, h, G.Work{cells, done, r, sold, b1, b2}) == G.settle(h, G.update(Some{G.Lifter{None{}, kinds, gr, 11, 60}}, G.Lift{V.tmr(n0), last, ps}, parts, t, h, G.Work{cells, done, r, sold, b1, b2})) : G.Work}}
  +dc = {decent(gr, go, parts, cells, i) : Bool}
  +di = {(%Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, cells, i), Some{ci}, cell_i(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, h <> r, sold, b1, b2}, Nat.add(d, n0), b)) : Yes(Bool.and(Bool.not(G.gives_at(List.get(&2, G.Part, parts, i), _, go)), V.solid(gr, _))); lacking_decent(List.get(&2, G.Part, parts, i), ci, gr, go, J.pick(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 4n, ck))) : Yes(dc)}
  +ds = {R.and_i(dc, decents(js, gr, go, parts, cells), di, mates_decent(js, G.Work{cells, done, h <> r, sold, b1, b2}, parts, h, mk, go, n0, riskw(parts, h, x, G.Work{cells, done, h <> r, sold, b1, b2}), gr, ps, J.pick(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 10n, ck), J.pick(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 5n, ck), mates_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, h <> r, sold, b1, b2}, u))) : Yes(decents(i <> js, gr, go, parts, cells))}
  out_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, cells, done, r, sold, b1, b2, n0, t, nap, differ(h, o, parts, 1n, 2n, kind_h(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh), kind_o(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh), {==}), differ(h, i, parts, 1n, 3n, kind_h(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh), kind_i(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh), {==}), e0, e1, q, z, u,
    V.k_turn(n0, kinds, gr, go, parts, t, o, rot, ud, v, nap, h, last, ps, G.Work{cells, done, r, sold, b1, b2}, (chute_part(o, go, rot, v, parts, ch), ec), line_of(ps, o, rot, ud, i, js, gr, go, parts, cells, ds, sh), solids_of(ps, o, rot, ud, i, js, gr, go, parts, cells, nap, ec, ds, sh), no_not(Nat.is_lt(List.length(&2, B.Partner, ps), 2n), J.pick(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 8n, ck))))

# ---- Any visit ----

type Robber is Data:
  Robber{it: Maybe<&2, Nat>, kd: Nat, g2: G.Grain, un: U32, fu: U32, t0: U32, l2: Nat, p2: +List<B.Partner>}

def Fits(s: Robber, +p: Maybe<&2, G.Part>, +c: Maybe<&2, G.Cell>) -> Data:
  match s:
    case Robber{it, kd, g2, un, fu, t0, l2, p2}:
      Two({p == Some{G.Lifter{it, kd, g2, un, fu}} : Maybe<&2, G.Part>}, {c == Some{G.Lift{t0, l2, p2}} : Maybe<&2, G.Cell>})

def robber(p: Maybe<&2, G.Part>, c: Maybe<&2, G.Cell>, +n: Nat, l: Yes(F.is_lift(p)), kt: Yes(Cm.ticking(p, c, n))) -> Sigma<&2, &2, Robber, s => Fits(s, p, c)>:
  match p c:
    case Some{G.Lifter{+it, +kd, +g2, +un, +fu}} Some{G.Lift{+t0, +l2, +p2}}:
      (Robber{it, kd, g2, un, fu, t0, l2, p2}, ({==}, {==}))
    case Some{G.Lifter{+ip, +kd, +g2, +un, +fu}} None{}:
      Empty.absurd(Sigma<&2, &2, Robber, s => Fits(s, Some{G.Lifter{ip, kd, g2, un, fu}}, None{})>, M.clash(kt))
    case Some{G.Lifter{+ip, +kd, +g2, +un, +fu}} Some{G.Belt{+load, +low, +nap}}:
      Empty.absurd(Sigma<&2, &2, Robber, s => Fits(s, Some{G.Lifter{ip, kd, g2, un, fu}}, Some{G.Belt{load, low, nap}})>, M.clash(kt))
    case Some{G.Lifter{+ip, +kd, +g2, +un, +fu}} Some{G.Craft{+mk, +hd, +pg, +tn}}:
      Empty.absurd(Sigma<&2, &2, Robber, s => Fits(s, Some{G.Lifter{ip, kd, g2, un, fu}}, Some{G.Craft{mk, hd, pg, tn}})>, M.clash(kt))
    case Some{G.Lifter{+ip, +kd, +g2, +un, +fu}} Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      Empty.absurd(Sigma<&2, &2, Robber, s => Fits(s, Some{G.Lifter{ip, kd, g2, un, fu}}, Some{G.Held{it, fr, gt, ag, ts}})>, M.clash(kt))
    case Some{G.Lifter{+ip, +kd, +g2, +un, +fu}} Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      Empty.absurd(Sigma<&2, &2, Robber, s => Fits(s, Some{G.Lifter{ip, kd, g2, un, fu}}, Some{G.Lanes{sn, e1, n1, w1, s1}})>, M.clash(kt))
    case Some{G.Lifter{+ip, +kd, +g2, +un, +fu}} Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      Empty.absurd(Sigma<&2, &2, Robber, s => Fits(s, Some{G.Lifter{ip, kd, g2, un, fu}}, Some{G.Stock{hd, tk, tn, bf, ct, hh}})>, M.clash(kt))
    case Some{G.Lifter{+ip, +kd, +g2, +un, +fu}} Some{G.Flips{+e1, +n1, +w1, +s1}}:
      Empty.absurd(Sigma<&2, &2, Robber, s => Fits(s, Some{G.Lifter{ip, kd, g2, un, fu}}, Some{G.Flips{e1, n1, w1, s1}})>, M.clash(kt))
    case Some{G.Lifter{+ip, +kd, +g2, +un, +fu}} Some{G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}}:
      Empty.absurd(Sigma<&2, &2, Robber, s => Fits(s, Some{G.Lifter{ip, kd, g2, un, fu}}, Some{G.Tray{ls, ct, fl, cl, wm, tn}})>, M.clash(kt))
    case Some{G.Lifter{+ip, +kd, +g2, +un, +fu}} Some{G.Still{}}:
      Empty.absurd(Sigma<&2, &2, Robber, s => Fits(s, Some{G.Lifter{ip, kd, g2, un, fu}}, Some{G.Still{}})>, M.clash(kt))
    case None{} +c:
      Empty.absurd(Sigma<&2, &2, Robber, s => Fits(s, None{}, c)>, M.clash(l))
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}} +c:
      Empty.absurd(Sigma<&2, &2, Robber, s => Fits(s, Some{G.Track{sp, ar, ro, fr, al}}, c)>, M.clash(l))
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}} +c:
      Empty.absurd(Sigma<&2, &2, Robber, s => Fits(s, Some{G.Oven{pw, lt, gn, fu, nr}}, c)>, M.clash(l))
    case Some{G.Hub{+nr}} +c:
      Empty.absurd(Sigma<&2, &2, Robber, s => Fits(s, Some{G.Hub{nr}}, c)>, M.clash(l))
    case Some{G.Cross{+nr}} +c:
      Empty.absurd(Sigma<&2, &2, Robber, s => Fits(s, Some{G.Cross{nr}}, c)>, M.clash(l))
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}} +c:
      Empty.absurd(Sigma<&2, &2, Robber, s => Fits(s, Some{G.Span{ph, pw, tt, op, nr}}, c)>, M.clash(l))
    case Some{G.Gate{+kd, +it, +nr}} +c:
      Empty.absurd(Sigma<&2, &2, Robber, s => Fits(s, Some{G.Gate{kd, it, nr}}, c)>, M.clash(l))
    case Some{G.Stack{+dk, +fr, +nr}} +c:
      Empty.absurd(Sigma<&2, &2, Robber, s => Fits(s, Some{G.Stack{dk, fr, nr}}, c)>, M.clash(l))
    case Some{G.Sink{+gl}} +c:
      Empty.absurd(Sigma<&2, &2, Robber, s => Fits(s, Some{G.Sink{gl}}, c)>, M.clash(l))
    case Some{G.Fixed{}} +c:
      Empty.absurd(Sigma<&2, &2, Robber, s => Fits(s, Some{G.Fixed{}}, c)>, M.clash(l))

def thief_fits(s: Robber, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: Shape(ps, o, rot, ud, i, js), +n0: Nat, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +t: B.Tick, +nh: No(Nat.is_eq(x, h)), f: Fits(s, List.get(&2, G.Part, parts, x), List.get(&2, G.Cell, cells, x)), +u: Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, x <> r, sold, b1, b2})) -> Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.visit(List.get(&2, G.Cell, cells, x), List.get(&2, G.Part, parts, x), parts, t, x, G.Work{cells, done, r, sold, b1, b2})):
  match s:
    case Robber{+it, +kd, +g2, +un, +fu, +t0, +l2, +p2}:
      (+ep, +ec) = f
      +e = {same_thief(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, cells, done, r, sold, b1, b2, t, it, kd, g2, un, fu, t0, l2, p2, ep, ec, J.pick(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 11n, ck)) : Two({List.get(&2, G.Part, parts, x) == Some{G.Lifter{it, kd, g2, 11, 60}} : Maybe<&2, G.Part>}, {G.visit(List.get(&2, G.Cell, cells, x), List.get(&2, G.Part, parts, x), parts, t, x, G.Work{cells, done, r, sold, b1, b2}) == G.settle(x, G.update(Some{G.Lifter{it, kd, g2, 11, 60}}, G.Lift{t0, l2, p2}, parts, t, x, G.Work{cells, done, r, sold, b1, b2})) : G.Work})}
      calm_thief(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, cells, done, r, sold, b1, b2, t, it, kd, g2, t0, l2, p2, nh, ST.fst({List.get(&2, G.Part, parts, x) == Some{G.Lifter{it, kd, g2, 11, 60}} : Maybe<&2, G.Part>}, {G.visit(List.get(&2, G.Cell, cells, x), List.get(&2, G.Part, parts, x), parts, t, x, G.Work{cells, done, r, sold, b1, b2}) == G.settle(x, G.update(Some{G.Lifter{it, kd, g2, 11, 60}}, G.Lift{t0, l2, p2}, parts, t, x, G.Work{cells, done, r, sold, b1, b2})) : G.Work}, e), ec,
        ST.snd({List.get(&2, G.Part, parts, x) == Some{G.Lifter{it, kd, g2, 11, 60}} : Maybe<&2, G.Part>}, {G.visit(List.get(&2, G.Cell, cells, x), List.get(&2, G.Part, parts, x), parts, t, x, G.Work{cells, done, r, sold, b1, b2}) == G.settle(x, G.update(Some{G.Lifter{it, kd, g2, 11, 60}}, G.Lift{t0, l2, p2}, parts, t, x, G.Work{cells, done, r, sold, b1, b2})) : G.Work}, e), u)

def thief_case(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: Shape(ps, o, rot, ud, i, js), +n0: Nat, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +t: B.Tick, +nh: No(Nat.is_eq(x, h)), z: Sigma<&2, &2, Robber, s => Fits(s, List.get(&2, G.Part, parts, x), List.get(&2, G.Cell, cells, x))>, +u: Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, x <> r, sold, b1, b2})) -> Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.visit(List.get(&2, G.Cell, cells, x), List.get(&2, G.Part, parts, x), parts, t, x, G.Work{cells, done, r, sold, b1, b2})):
  (s, f) = z
  thief_fits(s, k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, cells, done, r, sold, b1, b2, t, nh, f, u)

def step_thief(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: Shape(ps, o, rot, ud, i, js), +n0: Nat, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +t: B.Tick, +y: Nat, +e: {y == x : Nat}, +nh: No(Nat.is_eq(y, h)), +l: Yes(F.is_lift(List.get(&2, G.Part, parts, y))), +u: Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, y <> r, sold, b1, b2})) -> Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2})):
  +ux = {(%e : Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, _ <> r, sold, b1, b2}); u) : Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, x <> r, sold, b1, b2})}
  %Equal.sym(Nat, y, x, e) : Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.visit(List.get(&2, G.Cell, cells, _), List.get(&2, G.Part, parts, _), parts, t, _, G.Work{cells, done, r, sold, b1, b2}))
  thief_case(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, cells, done, r, sold, b1, b2, t, (%e : No(Nat.is_eq(_, h)); nh), robber(List.get(&2, G.Part, parts, x), List.get(&2, G.Cell, cells, x), Nat.add(dh(x, G.Work{cells, done, x <> r, sold, b1, b2}), th(x, G.Work{cells, done, x <> r, sold, b1, b2})), (%e : Yes(F.is_lift(List.get(&2, G.Part, parts, _))); l), tick_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, x <> r, sold, b1, b2}, ux)), ux)

def step_two(ql: Bool, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: Shape(ps, o, rot, ud, i, js), +n0: Nat, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +t: B.Tick, +y: Nat, +nh: No(Nat.is_eq(y, h)), +e: {F.is_lift(List.get(&2, G.Part, parts, y)) == ql : Bool}, +u: Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, y <> r, sold, b1, b2})) -> Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2})):
  match ql:
    case True{}:
      step_thief(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, cells, done, r, sold, b1, b2, t, y, T.either(Nat.is_eq(y, h), Nat.is_eq(y, x), {y == x : Nat}, lone_at(parts, y, 0n, y, h, x, A.add_zero(y), J.pick(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci), 9n, ck), e),
        z => Empty.absurd({y == x : Nat}, R.not_both(Nat.is_eq(y, h), z, not_no(Nat.is_eq(y, h), nh))), z => A.eq_of_is_eq(y, x, z)), nh, e, u)
    case False{}:
      calm_else(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, cells, done, r, sold, b1, b2, t, y, not_no(F.is_lift(List.get(&2, G.Part, parts, y)), e), nh, u)

def step(qh: Bool, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +mk: G.Maker, +feeds: +List<G.Feed>, +h: Nat, +o: Nat, +i: Nat, +x: Nat, +js: +List<Nat>, +go: Nat, +gr: G.Grain, +kinds: Nat, +last: Nat, +ps: +List<B.Partner>, +rot: Game.Rot, +ud: Nat, +v: Nat, +ci: G.Cell, +ck: Yes(J.all_true(checks(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci))), +eh: {List.get(&2, G.Part, parts, h) == Some{G.Lifter{None{}, kinds, gr, 11, 60}} : Maybe<&2, G.Part>}, +ch: X.Chute(o, go, rot, v, parts), +sh: Shape(ps, o, rot, ud, i, js), +n0: Nat, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +b1: Bool, +b2: Bool, +t: B.Tick, +y: Nat, +e: {Nat.is_eq(y, h) == qh : Bool}, +u: Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, y <> r, sold, b1, b2})) -> Outcome(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.visit(List.get(&2, G.Cell, cells, y), List.get(&2, G.Part, parts, y), parts, t, y, G.Work{cells, done, r, sold, b1, b2})):
  match qh:
    case True{}:
      +eq = {A.eq_of_is_eq(y, h, e) : {y == h : Nat}}
      +uh = {(%eq : Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, _ <> r, sold, b1, b2}); u) : Calm(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, h <> r, sold, b1, b2})}
      %Equal.sym(Nat, y, h, eq) : Outcome(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.visit(List.get(&2, G.Cell, cells, _), List.get(&2, G.Part, parts, _), parts, t, _, G.Work{cells, done, r, sold, b1, b2}))
      hungry_go(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, cells, done, r, sold, b1, b2, t, uh, none_done(Q.spots(h, done), h, r, once_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, h <> r, sold, b1, b2}, uh)), mouth_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, G.Work{cells, done, h <> r, sold, b1, b2}, Nat.add(dh(h, G.Work{cells, done, h <> r, sold, b1, b2}), n0), base_of(k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, n0, G.Work{cells, done, h <> r, sold, b1, b2}, uh)))
    case False{}:
      (True{}, step_two(F.is_lift(List.get(&2, G.Part, parts, y)), k, parts, hp, bad, mk, feeds, h, o, i, x, js, go, gr, kinds, last, ps, rot, ud, v, ci, ck, eh, ch, sh, n0, cells, done, r, sold, b1, b2, t, y, e, {==}, u))
