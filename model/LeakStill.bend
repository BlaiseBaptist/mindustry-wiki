# Until the unloader k moves something, everything around it stays as it is: the
# whole invariant, and what one visit makes of it.
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Timing.bend as T
import ./Yield.bend as Y
import ./LeakVisit.bend as V
import ./LeakStep.bend as S
import ./LeakSelf.bend as O
import ./LeakLift.bend as L
import ./LeakMate.bend as J
import ./LeakPair.bend as P
import ./LeakCook.bend as C
import ./LeakMates.bend as Q
import ./LeakLists.bend as W
import ./LeakQuiet.bend as U
import ./LeakGroup.bend as G
import ./LeakHollow.bend as H
import ./LeakPick.bend as K
import ./LeakTurn.bend as N

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# ---- What the design fixes ----

def mated(js: +List<G.Mated>, +a: Nat) -> Bool:
  match js:
    case Nil{}:
      False{}
    case Con{G.Mated{j, us}, r}:
      Nat.is_eq(a, j) || mated(r, a)

def unstacked(p: Maybe<&2, B.Part>) -> Bool:
  match p:
    case Some{B.Stack{dock, front, near}}:
      False{}
    case o:
      True{}

# A neighbour of k: the empty smelter i, a smelter of js, or a block of xs.
def known(+to: Nat, +i: Nat, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>) -> Bool:
  Nat.is_eq(to, i) || (mated(js, to) || (J.member(xs, to) && unstacked(List.get(&2, B.Part, parts, to))))

def role(p: B.Partner, +i: Nat, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>) -> Bool:
  match p:
    case B.Partner{+to, dir, used}:
      Nat.is_eq(used, 0n) && known(to, i, js, xs, parts)

def roles(ps: +List<B.Partner>, +i: Nat, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, r}:
      role(p, i, js, xs, parts) && roles(r, i, js, xs, parts)

def Place(b: Bool, +p: B.Partner, +r: +List<B.Partner>, +i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, more: Data) -> Data:
  match b:
    case True{}:
      M.Both({p == B.Partner{o, rot, 1n+ud} : B.Partner}, Yes(roles(r, i, js, xs, parts)))
    case False{}:
      M.Both(Yes(role(p, i, js, xs, parts)), more)

def Places(ps: +List<B.Partner>, +i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>) -> Data:
  match ps:
    case Nil{}:
      Empty
    case Con{+p, +r}:
      Sigma<&2, &2, Bool, b => Place(b, p, r, i, o, rot, ud, js, xs, parts, Places(r, i, o, rot, ud, js, xs, parts))>

def allin(js: +List<G.Mated>, +ps: +List<B.Partner>) -> Bool:
  match js:
    case Nil{}:
      True{}
    case Con{G.Mated{j, us}, r}:
      K.listed(ps, j) && allin(r, ps)

def Frame(+i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>) -> Data:
  M.Both(M.Both(M.Both(U.Hidden(i, parts), U.Hidden(o, parts)), M.Both(Q.Oven(i, parts), {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>})),
    M.Both(M.Both(M.Both(Y.Geared(M.Nominal{}, parts), {List.get(&2, B.Part, parts, k) == Some{B.Lifter{None{}, 11, 60}} : Maybe<&2, B.Part>}), M.Both(G.Pins(js, k, parts), Places(ps, i, o, rot, ud, js, xs, parts))),
      M.Both(M.Both(Yes(allin(js, ps)), No(Nat.is_lt(List.length(&2, B.Partner, ps), 2n))), M.Both(No(Nat.is_eq(k, i)), No(Nat.is_eq(k, o))))))

# ---- What holds while k is quiet ----

def Clock(+n: Nat, +k: Nat, +ps: +List<B.Partner>, +w: B.Work) -> Data:
  Sigma<&2, &2, Nat, u => M.Both({V.cell(B.cells_of(w), k) == Some{B.Lift{N.tmr(u), M.Silicon{}, ps}} : Maybe<&2, B.Cell>}, {Nat.add(u, J.todo(k, w)) == 1n+n : Nat})>

def Hollows(xs: +List<Nat>, +w: B.Work) -> Data:
  match xs:
    case Nil{}:
      Unit
    case Con{+x, r}:
      M.Both(Yes(H.hollow(V.cell(B.cells_of(w), x))), Hollows(r, w))

def Still(+i: Nat, +o: Nat, +k: Nat, +parts: +List<B.Part>, +w: B.Work) -> Data:
  M.Both(M.Both(U.Idle(i, w), U.Bare(o, w)), M.Both(U.Unlisted(i, k, parts, w), U.Unlisted(o, k, parts, w)))

def Turns(+n: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +w: B.Work) -> Data:
  M.Both(M.Both(Clock(n, k, ps, w), O.Once(k, w)), M.Both(O.Once(o, w), O.Once(i, w)))

def Around(+n: Nat, +k: Nat, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work) -> Data:
  M.Both(G.Alives(js, n, k, parts, w), Hollows(xs, w))

def Bill(+b: Nat, +i: Nat, +parts: +List<B.Part>, +w: B.Work) -> Data:
  M.Both(U.Paid(b, i, parts, w), U.Sound(parts, w))

def Quiet(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work) -> Data:
  M.Both(M.Both(Still(i, o, k, parts, w), Turns(n, i, o, k, ps, w)), M.Both(Around(n, k, js, xs, parts, w), Bill(b, i, parts, w)))

# ---- A visit to another block than k ----

def hollows_step(xs: +List<Nat>, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, h: Hollows(xs, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Hollows(xs, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      (p, q) = h
      (H.hollow_step(Nat.is_eq(a, x), cells, done, rest, sold, wrong, lost, a, parts, t, x, {==}, p), hollows_step(r, cells, done, rest, sold, wrong, lost, a, parts, t, q))

def clock_lifts(+n: Nat, +k: Nat, +ps: +List<B.Partner>, +w: B.Work, h: Clock(n, k, ps, w)) -> Yes(V.lifts(V.cell(B.cells_of(w), k))):
  (u, x) = h
  (c, e) = x
  %Equal.sym(Maybe<&2, B.Cell>, V.cell(B.cells_of(w), k), Some{B.Lift{N.tmr(u), M.Silicon{}, ps}}, c) : Yes(V.lifts(_))
  {==}

def clock_same(+n: Nat, +k: Nat, +ps: +List<B.Partner>, +w: B.Work, +v: B.Work, h: Clock(n, k, ps, w), al: J.Alone(k, w, v)) -> Clock(n, k, ps, v):
  (+u, x) = h
  (c, e) = x
  (p, q) = al
  (u, (Equal.trans(Maybe<&2, B.Cell>, V.cell(B.cells_of(v), k), V.cell(B.cells_of(w), k), Some{B.Lift{N.tmr(u), M.Silicon{}, ps}}, p, c),
    (%Equal.sym(Nat, J.todo(k, v), J.todo(k, w), q) : {Nat.add(u, _) == 1n+n : Nat}
      e)))

def one_part(+d: Nat, +t: Nat, +m: Nat, +e: {Nat.add(d, Nat.add(t, m)) == 1n : Nat}) -> T.Le(t, 1n):
  T.lin(T.Claim{T.V{1n}, T.K{1n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.K{1n}}], [d, t, m], (A.le_of_eq(Nat.add(d, Nat.add(t, m)), 1n, e), Unit{}), {==})

def once_todo(+k: Nat, +w: B.Work, +o: O.Once(k, w)) -> T.Le(J.todo(k, w), 1n):
  one_part(V.cnt(V.done_of(w), k), J.todo(k, w), V.nap(B.cells_of(w), k), o)

def once_done(+k: Nat, +w: B.Work, +o: O.Once(k, w)) -> T.Le(V.cnt(V.done_of(w), k), 1n):
  A.le_trans(V.cnt(V.done_of(w), k), Nat.add(V.cnt(V.done_of(w), k), V.left(k, w)), 1n, A.le_add_r(V.cnt(V.done_of(w), k), V.left(k, w)), A.le_of_eq(Nat.add(V.cnt(V.done_of(w), k), V.left(k, w)), 1n, o))

def alone_todo(+k: Nat, +w: B.Work, +v: B.Work, al: J.Alone(k, w, v)) -> {J.todo(k, v) == J.todo(k, w) : Nat}:
  (p, q) = al
  q

def idle_seated(+i: Nat, +w: B.Work, h: U.Idle(i, w)) -> Yes(O.seated(V.cell(B.cells_of(w), i))):
  (turn, c) = h
  %Equal.sym(Maybe<&2, B.Cell>, V.cell(B.cells_of(w), i), Some{B.Smelt{0n, 0n, 0n, 0, turn}}, c) : Yes(O.seated(_))
  {==}

def bare_seated(+o: Nat, +w: B.Work, h: U.Bare(o, w)) -> Yes(O.seated(V.cell(B.cells_of(w), o))):
  (nap, c) = h
  %Equal.sym(Maybe<&2, B.Cell>, V.cell(B.cells_of(w), o), Some{B.Belt{M.Empty{}, M.one(), nap}}, c) : Yes(O.seated(_))
  {==}

def still_step(+i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +v: Nat, +k: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +ek: No(Nat.is_eq(a, k)), hi: U.Hidden(i, parts), ho: U.Hidden(o, parts), p: Q.Oven(i, parts), eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>},
  id: U.Idle(i, B.Work{cells, done, a <> rest, sold, wrong, lost}), ba: U.Bare(o, B.Work{cells, done, a <> rest, sold, wrong, lost}), +ui: U.Unlisted(i, k, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +uo: U.Unlisted(o, k, parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Still(i, o, k, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  ((U.idle_step(Nat.is_eq(a, i), cells, done, rest, sold, wrong, lost, a, parts, t, i, k, {==}, ek, hi, ui, id, p), U.bare_step(Nat.is_eq(a, o), cells, done, rest, sold, wrong, lost, a, parts, t, o, v, k, {==}, ek, ho, uo, ba, (rot, eo))),
    (W.avoids_step(List.length(&2, B.Part, parts), cells, done, rest, sold, wrong, lost, a, parts, t, [k], i, ui), W.avoids_step(List.length(&2, B.Part, parts), cells, done, rest, sold, wrong, lost, a, parts, t, [k], o, uo)))

def turns_step(+n: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +ek: No(Nat.is_eq(a, k)), +id: U.Idle(i, B.Work{cells, done, a <> rest, sold, wrong, lost}), +ba: U.Bare(o, B.Work{cells, done, a <> rest, sold, wrong, lost}), +c: Clock(n, k, ps, B.Work{cells, done, a <> rest, sold, wrong, lost}), +ok: O.Once(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), +oo: O.Once(o, B.Work{cells, done, a <> rest, sold, wrong, lost}), +oi: O.Once(i, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Turns(n, i, o, k, ps, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  ((clock_same(n, k, ps, B.Work{cells, done, a <> rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), c, J.alone_step(cells, done, rest, sold, wrong, lost, a, parts, t, k, ek, clock_lifts(n, k, ps, B.Work{cells, done, a <> rest, sold, wrong, lost}, c))), J.once_step(cells, done, rest, sold, wrong, lost, a, parts, t, k, ek, ok)),
    (U.once_keep(Nat.is_eq(a, o), cells, done, rest, sold, wrong, lost, a, parts, t, o, {==}, bare_seated(o, B.Work{cells, done, a <> rest, sold, wrong, lost}, ba), oo), U.once_keep(Nat.is_eq(a, i), cells, done, rest, sold, wrong, lost, a, parts, t, i, {==}, idle_seated(i, B.Work{cells, done, a <> rest, sold, wrong, lost}, id), oi)))

def bill_step(+b: Nat, +i: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +g: Y.Geared(M.Nominal{}, parts), +id: U.Idle(i, B.Work{cells, done, a <> rest, sold, wrong, lost}), +p: Q.Oven(i, parts), +pd: U.Paid(b, i, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +sd: U.Sound(parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Bill(b, i, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  (U.paid_step(Nat.is_eq(a, i), cells, done, rest, sold, wrong, lost, a, parts, t, b, i, g, sd, {==}, id, p, pd), U.sound_step(cells, done, rest, sold, wrong, lost, a, parts, t, g, sd))

def quiet_go(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +rot: Game.Rot, +ud: Nat, +v: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +ek: No(Nat.is_eq(a, k)), hi: U.Hidden(i, parts), ho: U.Hidden(o, parts), +p: Q.Oven(i, parts), eo: {List.get(&2, B.Part, parts, o) == K.mouth_part(v, rot) : Maybe<&2, B.Part>},
  +g: Y.Geared(M.Nominal{}, parts), pins: G.Pins(js, k, parts), +id: U.Idle(i, B.Work{cells, done, a <> rest, sold, wrong, lost}), +ba: U.Bare(o, B.Work{cells, done, a <> rest, sold, wrong, lost}), +ui: U.Unlisted(i, k, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +uo: U.Unlisted(o, k, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}),
  +c: Clock(n, k, ps, B.Work{cells, done, a <> rest, sold, wrong, lost}), +ok: O.Once(k, B.Work{cells, done, a <> rest, sold, wrong, lost}), +oo: O.Once(o, B.Work{cells, done, a <> rest, sold, wrong, lost}), +oi: O.Once(i, B.Work{cells, done, a <> rest, sold, wrong, lost}), al: G.Alives(js, n, k, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), hx: Hollows(xs, B.Work{cells, done, a <> rest, sold, wrong, lost}), +pd: U.Paid(b, i, parts, B.Work{cells, done, a <> rest, sold, wrong, lost}), +sd: U.Sound(parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Quiet(n, b, i, o, k, ps, js, xs, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  ((still_step(i, o, rot, ud, v, k, cells, done, rest, sold, wrong, lost, a, parts, t, ek, hi, ho, p, eo, id, ba, ui, uo), turns_step(n, i, o, k, ps, cells, done, rest, sold, wrong, lost, a, parts, t, ek, id, ba, c, ok, oo, oi)),
    ((G.alives_step(js, n, k, cells, done, rest, sold, wrong, lost, a, parts, t, alone_todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost}), J.alone_step(cells, done, rest, sold, wrong, lost, a, parts, t, k, ek, clock_lifts(n, k, ps, B.Work{cells, done, a <> rest, sold, wrong, lost}, c))), once_todo(k, B.Work{cells, done, a <> rest, sold, wrong, lost}, ok), ek, pins, al), hollows_step(xs, cells, done, rest, sold, wrong, lost, a, parts, t, hx)), bill_step(b, i, cells, done, rest, sold, wrong, lost, a, parts, t, g, id, p, pd, sd)))

def quiet_other(+n: Nat, +b: Nat, +i: Nat, +o: Nat, +k: Nat, +ps: +List<B.Partner>, +js: +List<G.Mated>, +xs: +List<Nat>, +rot: Game.Rot, +ud: Nat, +v: Nat, +cells: +List<B.Cell>, +done: +List<Nat>, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +a: Nat, +parts: +List<B.Part>, +t: B.Tick, +ek: No(Nat.is_eq(a, k)), f: Frame(i, o, rot, ud, v, k, ps, js, xs, parts), h: Quiet(n, b, i, o, k, ps, js, xs, parts, B.Work{cells, done, a <> rest, sold, wrong, lost})) -> Quiet(n, b, i, o, k, ps, js, xs, parts, B.visit(V.cell(cells, a), List.get(&2, B.Part, parts, a), parts, t, a, B.Work{cells, done, rest, sold, wrong, lost})):
  (f1, f2) = f
  (f3, f4) = f1
  (hi, ho) = f3
  (p, eo) = f4
  (f5, f6) = f2
  (f7, f8) = f5
  (g, pk) = f7
  (pins, pl) = f8
  (h1, h2) = h
  (st, tu) = h1
  (s1, s2) = st
  (id, ba) = s1
  (ui, uo) = s2
  (t1, t2) = tu
  (c, ok) = t1
  (oo, oi) = t2
  (ar, bi) = h2
  (al, hx) = ar
  (pd, sd) = bi
  quiet_go(n, b, i, o, k, ps, js, xs, rot, ud, v, cells, done, rest, sold, wrong, lost, a, parts, t, ek, hi, ho, p, eo, g, pins, id, ba, ui, uo, c, ok, oo, oi, al, hx, pd, sd)

# ---- k's list, as it stands ----

def idle_mute(+i: Nat, +parts: +List<B.Part>, +w: B.Work, p: Q.Oven(i, parts), h: U.Idle(i, w)) -> Yes(Bool.not(B.gives_at(List.get(&2, B.Part, parts, i), V.cell(B.cells_of(w), i), M.Silicon{}))):
  (on, x) = p
  (near, ep) = x
  (turn, c) = h
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, i), Some{B.Oven{on, 1, 40, near}}, ep) : Yes(Bool.not(B.gives_at(_, V.cell(B.cells_of(w), i), M.Silicon{})))
  %Equal.sym(Maybe<&2, B.Cell>, V.cell(B.cells_of(w), i), Some{B.Smelt{0n, 0n, 0n, 0, turn}}, c) : Yes(Bool.not(B.gives(_, M.Silicon{})))
  {==}

def cook_mute(+e: Bool, +n: Nat, +m: Nat, +q: Nat, +cj: Nat, +sp: Nat, c: Maybe<&2, B.Cell>, k: C.Cooks(e, n, m, q, cj, sp, V.core(c))) -> Yes(Bool.not(B.gives(c, M.Silicon{}))):
  match c:
    case None{}:
      {==}
    case Some{B.Belt{+a0, +a1, +a2}}:
      {==}
    case Some{B.Smelt{+a0, +a1, +a2, +a3, +a4}}:
      ((e0, e1), g) = k
      %Equal.sym(Nat, a2, 0n, e0) : Yes(Bool.not(Bool.not(Nat.is_eq(_, 0n))))
      {==}
    case Some{B.Held{+a0, +a1, +a2, +a3, +a4, +a5, +a6}}:
      {==}
    case Some{B.Lanes{+a0, +a1, +a2, +a3, +a4}}:
      {==}
    case Some{B.Stock{+a0, +a1, +a2, +a3, +a4, +a5, +a6, +a7}}:
      {==}
    case Some{B.Flips{+a0, +a1, +a2, +a3}}:
      {==}
    case Some{B.Lift{+a0, +a1, +a2}}:
      {==}
    case Some{B.Tray{+a0, +a1, +a2, +a3, +a4, +a5}}:
      {==}
    case Some{B.Still{}}:
      {==}

def mate_mute(+n: Nat, +us: +List<Nat>, +j: Nat, +k: Nat, +parts: +List<B.Part>, +w: B.Work, p: Q.Oven(j, parts), h: Q.Mate(n, us, j, k, w)) -> Yes(Bool.not(B.gives_at(List.get(&2, B.Part, parts, j), V.cell(B.cells_of(w), j), M.Silicon{}))):
  (on, x) = p
  (near, ep) = x
  (m, c) = h
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, j), Some{B.Oven{on, 1, 40, near}}, ep) : Yes(Bool.not(B.gives_at(_, V.cell(B.cells_of(w), j), M.Silicon{})))
  cook_mute(Q.early(n), n, m, J.todo(k, w), J.todo(j, w), J.young(us, Q.bound(J.todo(k, w)), w), V.cell(B.cells_of(w), j), c)

def Mutes(+a: Nat, +parts: +List<B.Part>, +w: B.Work) -> Data:
  Yes(Bool.not(B.gives_at(List.get(&2, B.Part, parts, a), V.cell(B.cells_of(w), a), M.Silicon{})))

def alive_mute(+n: Nat, +j: Nat, +us: +List<Nat>, +k: Nat, +parts: +List<B.Part>, +w: B.Work, s: G.Pinned(j, us, k, parts), h: G.Alive(n, j, us, k, parts, w)) -> Mutes(j, parts, w):
  (s1, s2) = s
  (ov, kj) = s2
  (h1, h2) = h
  (av, m) = h2
  mate_mute(n, us, j, k, parts, w, ov, m)

def mated_go(q: Bool, +a: Nat, +j: Nat, +g: Bool, +parts: +List<B.Part>, +w: B.Work, +e: {Nat.is_eq(a, j) == q : Bool}, here: Mutes(j, parts, w), i: Yes(q || g), next: Yes(g) -> Mutes(a, parts, w)) -> Mutes(a, parts, w):
  match q:
    case True{}:
      %Equal.sym(Nat, a, j, M.nat_sound(a, j, e)) : Mutes(_, parts, w)
      here
    case False{}:
      next(i)

def mated_mute(js: +List<G.Mated>, +a: Nat, +n: Nat, +k: Nat, +parts: +List<B.Part>, +w: B.Work, i: Yes(mated(js, a)), s: G.Pins(js, k, parts), h: G.Alives(js, n, k, parts, w)) -> Mutes(a, parts, w):
  match js:
    case Nil{}:
      Empty.absurd(Mutes(a, parts, w), M.clash(i))
    case Con{G.Mated{+j, +us}, +r}:
      (s1, s2) = s
      (h1, h2) = h
      mated_go(Nat.is_eq(a, j), a, j, mated(r, a), parts, w, {==}, alive_mute(n, j, us, k, parts, w, s1, h1), i, x => mated_mute(r, a, n, k, parts, w, x, s2, h2))

def hollow_mute(p: Maybe<&2, B.Part>, c: Maybe<&2, B.Cell>, u: Yes(unstacked(p)), h: Yes(H.hollow(c))) -> Yes(Bool.not(B.gives_at(p, c, M.Silicon{}))):
  match p c:
    case None{} None{}:
      {==}
    case None{} Some{B.Belt{a0, a1, a2}}:
      {==}
    case None{} Some{B.Smelt{a0, a1, a2, a3, a4}}:
      Empty.absurd(Yes(Bool.not(B.gives_at(None{}, Some{B.Smelt{a0, a1, a2, a3, a4}}, M.Silicon{}))), M.clash(h))
    case None{} Some{B.Held{a0, a1, a2, a3, a4, a5, a6}}:
      {==}
    case None{} Some{B.Lanes{a0, a1, a2, a3, a4}}:
      {==}
    case None{} Some{B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}}:
      {==}
    case None{} Some{B.Flips{a0, a1, a2, a3}}:
      {==}
    case None{} Some{B.Lift{a0, a1, a2}}:
      {==}
    case None{} Some{B.Tray{a0, a1, a2, a3, a4, a5}}:
      {==}
    case None{} Some{B.Still{}}:
      {==}
    case Some{B.Track{b0, b1, b2, b3, b4}} None{}:
      {==}
    case Some{B.Track{b0, b1, b2, b3, b4}} Some{B.Belt{a0, a1, a2}}:
      {==}
    case Some{B.Track{b0, b1, b2, b3, b4}} Some{B.Smelt{a0, a1, a2, a3, a4}}:
      Empty.absurd(Yes(Bool.not(B.gives_at(Some{B.Track{b0, b1, b2, b3, b4}}, Some{B.Smelt{a0, a1, a2, a3, a4}}, M.Silicon{}))), M.clash(h))
    case Some{B.Track{b0, b1, b2, b3, b4}} Some{B.Held{a0, a1, a2, a3, a4, a5, a6}}:
      {==}
    case Some{B.Track{b0, b1, b2, b3, b4}} Some{B.Lanes{a0, a1, a2, a3, a4}}:
      {==}
    case Some{B.Track{b0, b1, b2, b3, b4}} Some{B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}}:
      {==}
    case Some{B.Track{b0, b1, b2, b3, b4}} Some{B.Flips{a0, a1, a2, a3}}:
      {==}
    case Some{B.Track{b0, b1, b2, b3, b4}} Some{B.Lift{a0, a1, a2}}:
      {==}
    case Some{B.Track{b0, b1, b2, b3, b4}} Some{B.Tray{a0, a1, a2, a3, a4, a5}}:
      {==}
    case Some{B.Track{b0, b1, b2, b3, b4}} Some{B.Still{}}:
      {==}
    case Some{B.Oven{b0, b1, b2, b3}} None{}:
      {==}
    case Some{B.Oven{b0, b1, b2, b3}} Some{B.Belt{a0, a1, a2}}:
      {==}
    case Some{B.Oven{b0, b1, b2, b3}} Some{B.Smelt{a0, a1, a2, a3, a4}}:
      Empty.absurd(Yes(Bool.not(B.gives_at(Some{B.Oven{b0, b1, b2, b3}}, Some{B.Smelt{a0, a1, a2, a3, a4}}, M.Silicon{}))), M.clash(h))
    case Some{B.Oven{b0, b1, b2, b3}} Some{B.Held{a0, a1, a2, a3, a4, a5, a6}}:
      {==}
    case Some{B.Oven{b0, b1, b2, b3}} Some{B.Lanes{a0, a1, a2, a3, a4}}:
      {==}
    case Some{B.Oven{b0, b1, b2, b3}} Some{B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}}:
      {==}
    case Some{B.Oven{b0, b1, b2, b3}} Some{B.Flips{a0, a1, a2, a3}}:
      {==}
    case Some{B.Oven{b0, b1, b2, b3}} Some{B.Lift{a0, a1, a2}}:
      {==}
    case Some{B.Oven{b0, b1, b2, b3}} Some{B.Tray{a0, a1, a2, a3, a4, a5}}:
      {==}
    case Some{B.Oven{b0, b1, b2, b3}} Some{B.Still{}}:
      {==}
    case Some{B.Hub{b0}} None{}:
      {==}
    case Some{B.Hub{b0}} Some{B.Belt{a0, a1, a2}}:
      {==}
    case Some{B.Hub{b0}} Some{B.Smelt{a0, a1, a2, a3, a4}}:
      Empty.absurd(Yes(Bool.not(B.gives_at(Some{B.Hub{b0}}, Some{B.Smelt{a0, a1, a2, a3, a4}}, M.Silicon{}))), M.clash(h))
    case Some{B.Hub{b0}} Some{B.Held{a0, a1, a2, a3, a4, a5, a6}}:
      {==}
    case Some{B.Hub{b0}} Some{B.Lanes{a0, a1, a2, a3, a4}}:
      {==}
    case Some{B.Hub{b0}} Some{B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}}:
      {==}
    case Some{B.Hub{b0}} Some{B.Flips{a0, a1, a2, a3}}:
      {==}
    case Some{B.Hub{b0}} Some{B.Lift{a0, a1, a2}}:
      {==}
    case Some{B.Hub{b0}} Some{B.Tray{a0, a1, a2, a3, a4, a5}}:
      {==}
    case Some{B.Hub{b0}} Some{B.Still{}}:
      {==}
    case Some{B.Cross{b0}} None{}:
      {==}
    case Some{B.Cross{b0}} Some{B.Belt{a0, a1, a2}}:
      {==}
    case Some{B.Cross{b0}} Some{B.Smelt{a0, a1, a2, a3, a4}}:
      Empty.absurd(Yes(Bool.not(B.gives_at(Some{B.Cross{b0}}, Some{B.Smelt{a0, a1, a2, a3, a4}}, M.Silicon{}))), M.clash(h))
    case Some{B.Cross{b0}} Some{B.Held{a0, a1, a2, a3, a4, a5, a6}}:
      {==}
    case Some{B.Cross{b0}} Some{B.Lanes{a0, a1, a2, a3, a4}}:
      {==}
    case Some{B.Cross{b0}} Some{B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}}:
      {==}
    case Some{B.Cross{b0}} Some{B.Flips{a0, a1, a2, a3}}:
      {==}
    case Some{B.Cross{b0}} Some{B.Lift{a0, a1, a2}}:
      {==}
    case Some{B.Cross{b0}} Some{B.Tray{a0, a1, a2, a3, a4, a5}}:
      {==}
    case Some{B.Cross{b0}} Some{B.Still{}}:
      {==}
    case Some{B.Span{b0, b1, b2, b3, b4}} None{}:
      {==}
    case Some{B.Span{b0, b1, b2, b3, b4}} Some{B.Belt{a0, a1, a2}}:
      {==}
    case Some{B.Span{b0, b1, b2, b3, b4}} Some{B.Smelt{a0, a1, a2, a3, a4}}:
      Empty.absurd(Yes(Bool.not(B.gives_at(Some{B.Span{b0, b1, b2, b3, b4}}, Some{B.Smelt{a0, a1, a2, a3, a4}}, M.Silicon{}))), M.clash(h))
    case Some{B.Span{b0, b1, b2, b3, b4}} Some{B.Held{a0, a1, a2, a3, a4, a5, a6}}:
      {==}
    case Some{B.Span{b0, b1, b2, b3, b4}} Some{B.Lanes{a0, a1, a2, a3, a4}}:
      {==}
    case Some{B.Span{b0, b1, b2, b3, b4}} Some{B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}}:
      {==}
    case Some{B.Span{b0, b1, b2, b3, b4}} Some{B.Flips{a0, a1, a2, a3}}:
      {==}
    case Some{B.Span{b0, b1, b2, b3, b4}} Some{B.Lift{a0, a1, a2}}:
      {==}
    case Some{B.Span{b0, b1, b2, b3, b4}} Some{B.Tray{a0, a1, a2, a3, a4, a5}}:
      {==}
    case Some{B.Span{b0, b1, b2, b3, b4}} Some{B.Still{}}:
      {==}
    case Some{B.Gate{b0, b1, b2}} None{}:
      {==}
    case Some{B.Gate{b0, b1, b2}} Some{B.Belt{a0, a1, a2}}:
      {==}
    case Some{B.Gate{b0, b1, b2}} Some{B.Smelt{a0, a1, a2, a3, a4}}:
      Empty.absurd(Yes(Bool.not(B.gives_at(Some{B.Gate{b0, b1, b2}}, Some{B.Smelt{a0, a1, a2, a3, a4}}, M.Silicon{}))), M.clash(h))
    case Some{B.Gate{b0, b1, b2}} Some{B.Held{a0, a1, a2, a3, a4, a5, a6}}:
      {==}
    case Some{B.Gate{b0, b1, b2}} Some{B.Lanes{a0, a1, a2, a3, a4}}:
      {==}
    case Some{B.Gate{b0, b1, b2}} Some{B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}}:
      {==}
    case Some{B.Gate{b0, b1, b2}} Some{B.Flips{a0, a1, a2, a3}}:
      {==}
    case Some{B.Gate{b0, b1, b2}} Some{B.Lift{a0, a1, a2}}:
      {==}
    case Some{B.Gate{b0, b1, b2}} Some{B.Tray{a0, a1, a2, a3, a4, a5}}:
      {==}
    case Some{B.Gate{b0, b1, b2}} Some{B.Still{}}:
      {==}
    case Some{B.Lifter{b0, b1, b2}} None{}:
      {==}
    case Some{B.Lifter{b0, b1, b2}} Some{B.Belt{a0, a1, a2}}:
      {==}
    case Some{B.Lifter{b0, b1, b2}} Some{B.Smelt{a0, a1, a2, a3, a4}}:
      Empty.absurd(Yes(Bool.not(B.gives_at(Some{B.Lifter{b0, b1, b2}}, Some{B.Smelt{a0, a1, a2, a3, a4}}, M.Silicon{}))), M.clash(h))
    case Some{B.Lifter{b0, b1, b2}} Some{B.Held{a0, a1, a2, a3, a4, a5, a6}}:
      {==}
    case Some{B.Lifter{b0, b1, b2}} Some{B.Lanes{a0, a1, a2, a3, a4}}:
      {==}
    case Some{B.Lifter{b0, b1, b2}} Some{B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}}:
      {==}
    case Some{B.Lifter{b0, b1, b2}} Some{B.Flips{a0, a1, a2, a3}}:
      {==}
    case Some{B.Lifter{b0, b1, b2}} Some{B.Lift{a0, a1, a2}}:
      {==}
    case Some{B.Lifter{b0, b1, b2}} Some{B.Tray{a0, a1, a2, a3, a4, a5}}:
      {==}
    case Some{B.Lifter{b0, b1, b2}} Some{B.Still{}}:
      {==}
    case Some{B.Stack{b0, b1, b2}} c:
      Empty.absurd(Yes(Bool.not(B.gives_at(Some{B.Stack{b0, b1, b2}}, c, M.Silicon{}))), M.clash(u))
    case Some{B.Sink{}} None{}:
      {==}
    case Some{B.Sink{}} Some{B.Belt{a0, a1, a2}}:
      {==}
    case Some{B.Sink{}} Some{B.Smelt{a0, a1, a2, a3, a4}}:
      Empty.absurd(Yes(Bool.not(B.gives_at(Some{B.Sink{}}, Some{B.Smelt{a0, a1, a2, a3, a4}}, M.Silicon{}))), M.clash(h))
    case Some{B.Sink{}} Some{B.Held{a0, a1, a2, a3, a4, a5, a6}}:
      {==}
    case Some{B.Sink{}} Some{B.Lanes{a0, a1, a2, a3, a4}}:
      {==}
    case Some{B.Sink{}} Some{B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}}:
      {==}
    case Some{B.Sink{}} Some{B.Flips{a0, a1, a2, a3}}:
      {==}
    case Some{B.Sink{}} Some{B.Lift{a0, a1, a2}}:
      {==}
    case Some{B.Sink{}} Some{B.Tray{a0, a1, a2, a3, a4, a5}}:
      {==}
    case Some{B.Sink{}} Some{B.Still{}}:
      {==}
    case Some{B.Fixed{}} None{}:
      {==}
    case Some{B.Fixed{}} Some{B.Belt{a0, a1, a2}}:
      {==}
    case Some{B.Fixed{}} Some{B.Smelt{a0, a1, a2, a3, a4}}:
      Empty.absurd(Yes(Bool.not(B.gives_at(Some{B.Fixed{}}, Some{B.Smelt{a0, a1, a2, a3, a4}}, M.Silicon{}))), M.clash(h))
    case Some{B.Fixed{}} Some{B.Held{a0, a1, a2, a3, a4, a5, a6}}:
      {==}
    case Some{B.Fixed{}} Some{B.Lanes{a0, a1, a2, a3, a4}}:
      {==}
    case Some{B.Fixed{}} Some{B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}}:
      {==}
    case Some{B.Fixed{}} Some{B.Flips{a0, a1, a2, a3}}:
      {==}
    case Some{B.Fixed{}} Some{B.Lift{a0, a1, a2}}:
      {==}
    case Some{B.Fixed{}} Some{B.Tray{a0, a1, a2, a3, a4, a5}}:
      {==}
    case Some{B.Fixed{}} Some{B.Still{}}:
      {==}

def hollow_pick(q: Bool, +a: Nat, +x: Nat, +g: Bool, +w: B.Work, +e: {Nat.is_eq(a, x) == q : Bool}, here: Yes(H.hollow(V.cell(B.cells_of(w), x))), i: Yes(q || g), next: Yes(g) -> Yes(H.hollow(V.cell(B.cells_of(w), a)))) -> Yes(H.hollow(V.cell(B.cells_of(w), a))):
  match q:
    case True{}:
      %Equal.sym(Nat, a, x, M.nat_sound(a, x, e)) : Yes(H.hollow(V.cell(B.cells_of(w), _)))
      here
    case False{}:
      next(i)

def hollow_at(xs: +List<Nat>, +a: Nat, +w: B.Work, i: Yes(J.member(xs, a)), h: Hollows(xs, w)) -> Yes(H.hollow(V.cell(B.cells_of(w), a))):
  match xs:
    case Nil{}:
      Empty.absurd(Yes(H.hollow(V.cell(B.cells_of(w), a))), M.clash(i))
    case Con{+x, +r}:
      (p, q) = h
      hollow_pick(Nat.is_eq(a, x), a, x, J.member(r, a), w, {==}, p, i, y => hollow_at(r, a, w, y, q))

def known_go(q: Bool, m: Bool, +a: Nat, +i: Nat, +n: Nat, +k: Nat, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work, +e: {Nat.is_eq(a, i) == q : Bool}, +f: {mated(js, a) == m : Bool}, p: Q.Oven(i, parts), id: U.Idle(i, w), s: G.Pins(js, k, parts), h: G.Alives(js, n, k, parts, w), hx: Hollows(xs, w),
  +g: Yes(q || (m || (J.member(xs, a) && unstacked(List.get(&2, B.Part, parts, a)))))) -> Mutes(a, parts, w):
  match q m:
    case True{} m:
      %Equal.sym(Nat, a, i, M.nat_sound(a, i, e)) : Mutes(_, parts, w)
      idle_mute(i, parts, w, p, id)
    case False{} True{}:
      mated_mute(js, a, n, k, parts, w, f, s, h)
    case False{} False{}:
      hollow_mute(List.get(&2, B.Part, parts, a), V.cell(B.cells_of(w), a), M.right(J.member(xs, a), unstacked(List.get(&2, B.Part, parts, a)), g), hollow_at(xs, a, w, M.left(J.member(xs, a), unstacked(List.get(&2, B.Part, parts, a)), g), hx))

def Seen(+n: Nat, +i: Nat, +k: Nat, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work) -> Data:
  M.Both(M.Both(Q.Oven(i, parts), U.Idle(i, w)), M.Both(M.Both(G.Pins(js, k, parts), G.Alives(js, n, k, parts, w)), Hollows(xs, w)))

def known_mute(+a: Nat, +i: Nat, +n: Nat, +k: Nat, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work, z: Seen(n, i, k, js, xs, parts, w), +g: Yes(known(a, i, js, xs, parts))) -> Mutes(a, parts, w):
  (z1, z2) = z
  (p, id) = z1
  (z3, hx) = z2
  (s, h) = z3
  known_go(Nat.is_eq(a, i), mated(js, a), a, i, n, k, js, xs, parts, w, {==}, {==}, p, id, s, h, hx, g)

def role_other(p: B.Partner, +i: Nat, +o: Nat, +n: Nat, +k: Nat, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work, z: Seen(n, i, k, js, xs, parts, w), +g: Yes(role(p, i, js, xs, parts))) -> Yes(K.other(p, o, parts, B.cells_of(w))):
  match p:
    case B.Partner{+to, +dir, +used}:
      M.joined(Nat.is_eq(used, 0n), Bool.not(B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), M.Silicon{})), M.left(Nat.is_eq(used, 0n), known(to, i, js, xs, parts), g),
        known_mute(to, i, n, k, js, xs, parts, w, z, M.right(Nat.is_eq(used, 0n), known(to, i, js, xs, parts), g)))

def roles_others(ps: +List<B.Partner>, +i: Nat, +o: Nat, +n: Nat, +k: Nat, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work, +z: Seen(n, i, k, js, xs, parts, w), +g: Yes(roles(ps, i, js, xs, parts))) -> Yes(K.others(ps, o, parts, B.cells_of(w))):
  match ps:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      M.joined(K.other(p, o, parts, B.cells_of(w)), K.others(r, o, parts, B.cells_of(w)), role_other(p, i, o, n, k, js, xs, parts, w, z, M.left(role(p, i, js, xs, parts), roles(r, i, js, xs, parts), g)),
        roles_others(r, i, o, n, k, js, xs, parts, w, z, M.right(role(p, i, js, xs, parts), roles(r, i, js, xs, parts), g)))

def line_go(b: Bool, +p: B.Partner, +r: +List<B.Partner>, +i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +n: Nat, +k: Nat, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work, +z: Seen(n, i, k, js, xs, parts, w),
  g: Place(b, p, r, i, o, rot, ud, js, xs, parts, Places(r, i, o, rot, ud, js, xs, parts)), next: Places(r, i, o, rot, ud, js, xs, parts) -> K.Line(r, o, rot, ud, parts, B.cells_of(w))) -> K.Slot(b, p, r, o, rot, ud, parts, B.cells_of(w), K.Line(r, o, rot, ud, parts, B.cells_of(w))):
  match b:
    case True{}:
      (e, l) = g
      (e, roles_others(r, i, o, n, k, js, xs, parts, w, z, l))
    case False{}:
      (e, l) = g
      (role_other(p, i, o, n, k, js, xs, parts, w, z, e), next(l))

def lined(ps: +List<B.Partner>, +i: Nat, +o: Nat, +rot: Game.Rot, +ud: Nat, +n: Nat, +k: Nat, +js: +List<G.Mated>, +xs: +List<Nat>, +parts: +List<B.Part>, +w: B.Work, +z: Seen(n, i, k, js, xs, parts, w), g: Places(ps, i, o, rot, ud, js, xs, parts)) -> K.Line(ps, o, rot, ud, parts, B.cells_of(w)):
  match ps:
    case Nil{}:
      g
    case Con{+p, +r}:
      (+b, x) = g
      (b, line_go(b, p, r, i, o, rot, ud, n, k, js, xs, parts, w, z, x, y => lined(r, i, o, rot, ud, n, k, js, xs, parts, w, z, y)))
