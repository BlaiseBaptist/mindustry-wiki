import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PulvClock.bend as C
import ./PressOrder.bend as O
import ./PulvSums.bend as S
import ./PulvOne.bend as P
import ./PulvTurns.bend as U
import ./Timing.bend as T

# The belt in of PulvOne: it offers its scrap to the pulverizer through the sorter.
# Written by explore/pulver/proof/pre.py from in.src, after PulvIn of claude/bend2-graphite.

# What the belt in doesn't change, after its turn.

def gift(yes: Bool, w: G.Work) -> Maybe<&2, G.Work>:
  match yes:
    case True{}:
      Some{w}
    case False{}:
      None{}


# The pulverizer takes scrap while it has less than ten.
def give_scrap(a: Nat, +t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>) ->
    {G.exits(True{}, P.parts(t, s, s2), tk, B.Lane{3n, Some{1n}, Game.South{}}, 1n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}) == gift(Nat.is_lt(a, 10n), G.Work{P.cells(1n+a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}) : Maybe<&2, G.Work>}:
  match a:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n+b:
      {==}

# The lead item at x either gets in, or the belt keeps it with a count e2 that fits.
def Gone(+t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +g: Nat, +l: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +w: Nat, +d: Nat, +f0: Nat, +n: Nat, +x: U32, +rest: +List<Nat>, +done: +List<Nat>) -> Type:
  ({G.leave(x, P.parts(t, s, s2), tk, B.Lane{3n, Some{1n}, Game.South{}}, 1n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}) == Some{G.Work{P.cells(1n+a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}} : Maybe<&2, G.Work>} & S.Stock(k, g, l, 1n+a, w, d, n, 29n, f0, 0n)) |
    ({G.leave(x, P.parts(t, s, s2), tk, B.Lane{3n, Some{1n}, Game.South{}}, 1n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}) == None{} : Maybe<&2, G.Work>} & (&e2:Nat -> M.Both(S.Stock(k, g, l, a, w, d, 1n+n, e2, f0, 0n), D.Near(o1, x, Nat.mul(e2, v)))))

def hold_any(a: Nat, +k: Nat, +g: Nat, +l: Nat, +w: Nat, +d: Nat, +n: Nat, +e: Nat, +f0: Nat, +f1: Nat, +full: {Nat.is_lt(a, 10n) == False{} : Bool}, s: S.Stock(k, g, l, a, w, d, n, e, f0, f1)) ->
    S.Stock(k, g, l, a, w, d, n, 1n, f0, 0n):
  match a:
    case 0n:
      Empty.absurd(S.Stock(k, g, l, 0n, w, d, n, 1n, f0, 0n), A.true_false(full))
    case 1n:
      Empty.absurd(S.Stock(k, g, l, 1n, w, d, n, 1n, f0, 0n), A.true_false(full))
    case 2n++b:
      S.stock_hold(k, g, l, b, w, d, n, e, f0, f1, s)


def taken_if(b: Bool, +t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +g: Nat, +l: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +w: Nat, +d: Nat, +f0: Nat, +n: Nat, +x: U32, +rest: +List<Nat>, +done: +List<Nat>, +eb: {Nat.is_lt(a, 10n) == b : Bool}, +e: Nat, +f1: Nat, +gear: P.Gear(s, o1, gp, v), +end: {U32.is_le(M.one(), x) == True{} : Bool},
  +its: {G.leave(x, P.parts(t, s, s2), tk, B.Lane{3n, Some{1n}, Game.South{}}, 1n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}) == gift(b, G.Work{P.cells(1n+a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}) : Maybe<&2, G.Work>}, st: S.Stock(k, g, l, a, w, d, 1n+n, e, f0, f1)) -> Gone(t, tk, s, s2, o1, gp, v, k, g, l, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, w, d, f0, n, x, rest, done):
  match b:
    case True{}:
      Inl{(its, S.stock_give(k, g, l, a, w, d, n, e, f0, f1, st))}
    case False{}:
      Inr{(its, (1n, (hold_any(a, k, g, l, w, d, 1n+n, e, f0, f1, eb, st),
        D.longer(o1, x, v, 0n, 1n, D.ended(o1, x, v, D.speed_one(o1, gp, s, v, 12n, P.gear_speed(s, o1, gp, v, gear)), end), {==}))))}


def gone_if(c: Bool, +t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +g: Nat, +l: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +w: Nat, +d: Nat, +f0: Nat, +n: Nat, +x: U32, +rest: +List<Nat>, +done: +List<Nat>, +ec: {U32.is_le(M.one(), x) == c : Bool}, +e: Nat, +f1: Nat, +gear: P.Gear(s, o1, gp, v), +es: Nat,
  +its: {G.leave(x, P.parts(t, s, s2), tk, B.Lane{3n, Some{1n}, Game.South{}}, 1n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}) == G.exits(c, P.parts(t, s, s2), tk, B.Lane{3n, Some{1n}, Game.South{}}, 1n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}) : Maybe<&2, G.Work>}, st: S.Stock(k, g, l, a, w, d, 1n+n, e, f0, f1), stay: {U32.is_le(M.one(), x) == False{} : Bool} -> M.Both(S.Stock(k, g, l, a, w, d, 1n+n, es, f0, 0n), D.Near(o1, x, Nat.mul(es, v)))) -> Gone(t, tk, s, s2, o1, gp, v, k, g, l, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, w, d, f0, n, x, rest, done):
  match c:
    case True{}:
      taken_if(Nat.is_lt(a, 10n), t, tk, s, s2, o1, gp, v, k, g, l, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, w, d, f0, n, x, rest, done, {==}, e, f1, gear, ec,
        Equal.trans(Maybe<&2, G.Work>, G.leave(x, P.parts(t, s, s2), tk, B.Lane{3n, Some{1n}, Game.South{}}, 1n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), G.exits(True{}, P.parts(t, s, s2), tk, B.Lane{3n, Some{1n}, Game.South{}}, 1n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), gift(Nat.is_lt(a, 10n), G.Work{P.cells(1n+a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), its,
          give_scrap(a, t, tk, s, s2, o1, gp, v, k, p, turn, r, low1, n1, u, low2, n2, n3, sold, rest, done)), st)
    case False{}:
      Inr{(its, (es, stay(ec)))}

def gone(+t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +g: Nat, +l: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +w: Nat, +d: Nat, +f0: Nat, +n: Nat, +x: U32, +rest: +List<Nat>, +done: +List<Nat>, +e: Nat, +f1: Nat, +gear: P.Gear(s, o1, gp, v), +es: Nat,
  st: S.Stock(k, g, l, a, w, d, 1n+n, e, f0, f1), stay: {U32.is_le(M.one(), x) == False{} : Bool} -> M.Both(S.Stock(k, g, l, a, w, d, 1n+n, es, f0, 0n), D.Near(o1, x, Nat.mul(es, v)))) -> Gone(t, tk, s, s2, o1, gp, v, k, g, l, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, w, d, f0, n, x, rest, done):
  gone_if(U32.is_le(M.one(), x), t, tk, s, s2, o1, gp, v, k, g, l, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, w, d, f0, n, x, rest, done, {==}, e, f1, gear, es, {==}, st, stay)

# ---- One, two or three scrap on the belt ----

# After its turn the belt in is awake, whatever happened.
def in_done(+t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +a: Nat, +p: U32, +turn: Nat, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +w: Nat, +d: Nat, +eo: Nat, +y: Nat, +f0: Nat, +f2: Nat, +r: P.Ride, +low: U32, +e: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, st: S.Stock(k, g, l, a, w, d, P.len(r), e, f0, 0n),
  rid: P.Riding(o1, v, r, e), side: M.Both(U.Five(rest, 3n <> done, 0n, P.nap2(u, n2), n3, f0, 0n, f2), M.Both(M.Both(M.Both(M.Both(S.Done(k, base, Nat.add(y, had), d), S.Tally(t, Nat.add(y, had), left, Nat.add(P.out(u), Nat.add(sold, was)))), C.Wound(t, left, w, p)), M.Both(P.Pace(t, f0, y, p0, p), P.Chill(B.warm_of(tk), f0, k, d))), M.Both(P.Leaving(o1, v, u, eo, w, f0, f2), T.Le(Nat.add(M.len(rest), f0), m)))), +full: M.Both({P.nap1(r, 0n) == 0n : Nat}, P.Dry(r, 0n, l))) ->
    P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.Work{P.cells(a, p, turn, r, low, 0n, u, low2, n2, n3), 3n <> done, rest, sold, False{}, False{}}):
  (five, ((pw, pace), (lv, few))) = side
  (awake, dry) = full
  (P.St{a, p, turn, r, low, 0n, u, low2, n2, n3, sold}, (P.Gh{left, w, d, e, eo, y, f0, 0n, f2}, (rest, (3n <> done, ({==},
    (((%Equal.sym(Nat, P.nap1(r, 0n), 0n, awake) : U.Five(rest, 3n <> done, _, P.nap2(u, n2), n3, f0, 0n, f2)
      five), ((st, pw), (pace, ((rid, dry), lv)))), few))))))


def one_ends(+t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +w: Nat, +d: Nat, +eo: Nat, +y: Nat, +f0: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +x: U32, +n: Nat, +nz: {n == 0n : Nat}, +inx: P.In(x), side: M.Both(U.Five(rest, 3n <> done, 0n, P.nap2(u, n2), n3, f0, 0n, f2), M.Both(M.Both(M.Both(M.Both(S.Done(k, base, Nat.add(y, had), d), S.Tally(t, Nat.add(y, had), left, Nat.add(P.out(u), Nat.add(sold, was)))), C.Wound(t, left, w, p)), M.Both(P.Pace(t, f0, y, p0, p), P.Chill(B.warm_of(tk), f0, k, d))), M.Both(P.Leaving(o1, v, u, eo, w, f0, f2), T.Le(Nat.add(M.len(rest), f0), m)))), got: Gone(t, tk, s, s2, o1, gp, v, k, g, l, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, w, d, f0, n, x, rest, done)) -> P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.settle(3n, G.one.go(G.leave(x, P.parts(t, s, s2), tk, B.Lane{3n, Some{1n}, Game.South{}}, 1n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), 1n, x, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}))):
  match got:
    case Inl{g0}:
      (its, st) = g0
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, P.parts(t, s, s2), tk, B.Lane{3n, Some{1n}, Game.South{}}, 1n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), Some{G.Work{P.cells(1n+a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}}, its) : P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.settle(3n, G.one.go(_, 1n, x, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})))
      in_done(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, 1n+a, p, turn, low1, n1, u, low2, n2, n3, sold, left, w, d, eo, y, f0, f2, P.R0{}, low1, 29n, rest, done, m,
        (%nz : S.Stock(k, g, l, 1n+a, w, d, _, 29n, f0, 0n)
          st), {==}, side, ({==}, Unit{}))
    case Inr{g1}:
      (its, more) = g1
      (+e2, both) = more
      (st, near) = both
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, P.parts(t, s, s2), tk, B.Lane{3n, Some{1n}, Game.South{}}, 1n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), None{}, its) : P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.settle(3n, G.one.go(_, 1n, x, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})))
      in_done(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, a, p, turn, low1, n1, u, low2, n2, n3, sold, left, w, d, eo, y, f0, f2, P.R1{x}, x, e2, rest, done, m,
        (%nz : S.Stock(k, g, l, a, w, d, 1n+_, e2, f0, 0n)
          st), (inx, near), side, ({==}, Unit{}))

# The next item, right after the first got in.
def one_next(+t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +w: Nat, +d: Nat, +eo: Nat, +y: Nat, +f0: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +q: U32, +gear: P.Gear(s, o1, gp, v), side: M.Both(U.Five(rest, 3n <> done, 0n, P.nap2(u, n2), n3, f0, 0n, f2), M.Both(M.Both(M.Both(M.Both(S.Done(k, base, Nat.add(y, had), d), S.Tally(t, Nat.add(y, had), left, Nat.add(P.out(u), Nat.add(sold, was)))), C.Wound(t, left, w, p)), M.Both(P.Pace(t, f0, y, p0, p), P.Chill(B.warm_of(tk), f0, k, d))), M.Both(P.Leaving(o1, v, u, eo, w, f0, f2), T.Le(Nat.add(M.len(rest), f0), m)))), +st: S.Stock(k, g, l, a, w, d, 1n, 29n, f0, 0n)) -> P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.settle(3n, G.move1(1n, M.lead(q, s, M.one()), P.parts(t, s, s2), tk, B.Lane{3n, Some{1n}, Game.South{}}, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}))):
  one_ends(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, w, d, eo, y, f0, f2, rest, done, m, M.lead(q, s, M.one()), 0n, {==}, P.in_lead(q, s), side,
    gone(t, tk, s, s2, o1, gp, v, k, g, l, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, w, d, f0, 0n, M.lead(q, s, M.one()), rest, done, 29n, 0n, gear, 29n, st,
      hw => (st, P.anywhere(s, o1, gp, v, M.lead(q, s, M.one()), gear))))

def two_ends(+t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +w: Nat, +d: Nat, +eo: Nat, +y: Nat, +f0: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +x: U32, +q: U32, +n: Nat, +nz: {n == 1n : Nat}, +inx: P.In(x), +gear: P.Gear(s, o1, gp, v), side: M.Both(U.Five(rest, 3n <> done, 0n, P.nap2(u, n2), n3, f0, 0n, f2), M.Both(M.Both(M.Both(M.Both(S.Done(k, base, Nat.add(y, had), d), S.Tally(t, Nat.add(y, had), left, Nat.add(P.out(u), Nat.add(sold, was)))), C.Wound(t, left, w, p)), M.Both(P.Pace(t, f0, y, p0, p), P.Chill(B.warm_of(tk), f0, k, d))), M.Both(P.Leaving(o1, v, u, eo, w, f0, f2), T.Le(Nat.add(M.len(rest), f0), m)))), got: Gone(t, tk, s, s2, o1, gp, v, k, g, l, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, w, d, f0, n, x, rest, done)) -> P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.settle(3n, G.two.go(G.leave(x, P.parts(t, s, s2), tk, B.Lane{3n, Some{1n}, Game.South{}}, 1n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), 1n, x, 1n, q, s, M.one(), P.parts(t, s, s2), tk, B.Lane{3n, Some{1n}, Game.South{}}, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}))):
  match got:
    case Inl{g0}:
      (its, st) = g0
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, P.parts(t, s, s2), tk, B.Lane{3n, Some{1n}, Game.South{}}, 1n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), Some{G.Work{P.cells(1n+a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}}, its) : P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.settle(3n, G.two.go(_, 1n, x, 1n, q, s, M.one(), P.parts(t, s, s2), tk, B.Lane{3n, Some{1n}, Game.South{}}, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})))
      one_next(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, 1n+a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, w, d, eo, y, f0, f2, rest, done, m, q, gear, side,
        (%nz : S.Stock(k, g, l, 1n+a, w, d, _, 29n, f0, 0n)
          st))
    case Inr{g1}:
      (its, more) = g1
      (+e2, both) = more
      (st, near) = both
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, P.parts(t, s, s2), tk, B.Lane{3n, Some{1n}, Game.South{}}, 1n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), None{}, its) : P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.settle(3n, G.two.go(_, 1n, x, 1n, q, s, M.one(), P.parts(t, s, s2), tk, B.Lane{3n, Some{1n}, Game.South{}}, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})))
      in_done(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, a, p, turn, low1, n1, u, low2, n2, n3, sold, left, w, d, eo, y, f0, f2, P.R2{x, M.follow(q, x, s, M.one())}, M.lower(x, M.follow(q, x, s, M.one())), e2, rest, done, m,
        (%nz : S.Stock(k, g, l, a, w, d, 1n+_, e2, f0, 0n)
          st), ((inx, near), P.in_follow(q, x, s)), side, ({==}, Unit{}))

def two_next(+t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +w: Nat, +d: Nat, +eo: Nat, +y: Nat, +f0: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +q: U32, +z: U32, +gear: P.Gear(s, o1, gp, v), side: M.Both(U.Five(rest, 3n <> done, 0n, P.nap2(u, n2), n3, f0, 0n, f2), M.Both(M.Both(M.Both(M.Both(S.Done(k, base, Nat.add(y, had), d), S.Tally(t, Nat.add(y, had), left, Nat.add(P.out(u), Nat.add(sold, was)))), C.Wound(t, left, w, p)), M.Both(P.Pace(t, f0, y, p0, p), P.Chill(B.warm_of(tk), f0, k, d))), M.Both(P.Leaving(o1, v, u, eo, w, f0, f2), T.Le(Nat.add(M.len(rest), f0), m)))), +st: S.Stock(k, g, l, a, w, d, 2n, 29n, f0, 0n)) -> P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.settle(3n, G.move2(1n, M.lead(q, s, M.one()), 1n, z, s, M.one(), P.parts(t, s, s2), tk, B.Lane{3n, Some{1n}, Game.South{}}, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}))):
  two_ends(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, w, d, eo, y, f0, f2, rest, done, m, M.lead(q, s, M.one()), z, 1n, {==}, P.in_lead(q, s), gear, side,
    gone(t, tk, s, s2, o1, gp, v, k, g, l, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, w, d, f0, 1n, M.lead(q, s, M.one()), rest, done, 29n, 0n, gear, 29n, st,
      hw => (st, P.anywhere(s, o1, gp, v, M.lead(q, s, M.one()), gear))))

def three_ends(+t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +w: Nat, +d: Nat, +eo: Nat, +y: Nat, +f0: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +x: U32, +q: U32, +z: U32, +n: Nat, +nz: {n == 2n : Nat}, +inx: P.In(x), +gear: P.Gear(s, o1, gp, v), side: M.Both(U.Five(rest, 3n <> done, 0n, P.nap2(u, n2), n3, f0, 0n, f2), M.Both(M.Both(M.Both(M.Both(S.Done(k, base, Nat.add(y, had), d), S.Tally(t, Nat.add(y, had), left, Nat.add(P.out(u), Nat.add(sold, was)))), C.Wound(t, left, w, p)), M.Both(P.Pace(t, f0, y, p0, p), P.Chill(B.warm_of(tk), f0, k, d))), M.Both(P.Leaving(o1, v, u, eo, w, f0, f2), T.Le(Nat.add(M.len(rest), f0), m)))), got: Gone(t, tk, s, s2, o1, gp, v, k, g, l, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, w, d, f0, n, x, rest, done)) -> P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.settle(3n, G.three.go(G.leave(x, P.parts(t, s, s2), tk, B.Lane{3n, Some{1n}, Game.South{}}, 1n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), 1n, x, 1n, q, 1n, z, s, M.one(), P.parts(t, s, s2), tk, B.Lane{3n, Some{1n}, Game.South{}}, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}))):
  match got:
    case Inl{g0}:
      (its, st) = g0
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, P.parts(t, s, s2), tk, B.Lane{3n, Some{1n}, Game.South{}}, 1n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), Some{G.Work{P.cells(1n+a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}}, its) : P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.settle(3n, G.three.go(_, 1n, x, 1n, q, 1n, z, s, M.one(), P.parts(t, s, s2), tk, B.Lane{3n, Some{1n}, Game.South{}}, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})))
      two_next(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, 1n+a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, w, d, eo, y, f0, f2, rest, done, m, q, z, gear, side,
        (%nz : S.Stock(k, g, l, 1n+a, w, d, _, 29n, f0, 0n)
          st))
    case Inr{g1}:
      (its, more) = g1
      (+e2, both) = more
      (st, near) = both
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, P.parts(t, s, s2), tk, B.Lane{3n, Some{1n}, Game.South{}}, 1n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), None{}, its) : P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.settle(3n, G.three.go(_, 1n, x, 1n, q, 1n, z, s, M.one(), P.parts(t, s, s2), tk, B.Lane{3n, Some{1n}, Game.South{}}, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})))
      +q2 = {M.follow(q, x, s, M.one()) : U32}
      in_done(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, a, p, turn, low1, n1, u, low2, n2, n3, sold, left, w, d, eo, y, f0, f2, P.R3{x, q2, M.follow(z, q2, s, M.one())}, M.lower(M.lower(x, q2), M.follow(z, q2, s, M.one())), e2, rest, done, m,
        (%nz : S.Stock(k, g, l, a, w, d, 1n+_, e2, f0, 0n)
          st), ((inx, near), (P.in_follow(q, x, s), P.in_follow(z, q2, s))), side, ({==}, Unit{}))

# ---- The belt's own turn ----

def slide_any(e: Nat, +k: Nat, +g: Nat, +l: Nat, +a: Nat, +w: Nat, +d: Nat, +n: Nat, +f0: Nat, +some: T.Le(1n, A.pred(e)), s: S.Stock(k, g, l, a, w, d, n, e, f0, 1n)) -> S.Stock(k, g, l, a, w, d, n, A.pred(e), f0, 0n):
  match e:
    case 0n:
      Empty.absurd(S.Stock(k, g, l, a, w, d, n, A.pred(0n), f0, 0n), M.clash(some))
    case 1n++x:
      S.stock_slide(k, g, l, a, w, d, n, x, f0, s, some)

# The lead item, a step on.
def lead_gone(+t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +w: Nat, +d: Nat, +eo: Nat, +y: Nat, +f0: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +x: U32, +e: Nat, +n: Nat, +gear: P.Gear(s, o1, gp, v), +inx: P.In(x), +near: D.Near(o1, x, Nat.mul(e, v)), +st: S.Stock(k, g, l, a, w, d, 1n+n, e, f0, 1n)) ->
    Gone(t, tk, s, s2, o1, gp, v, k, g, l, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, w, d, f0, n, M.lead(x, s, M.one()), rest, done):
  +near2 = {D.fall_near(o1, gp, x, s, v, 12n, e, P.gear_speed(s, o1, gp, v, gear), inx, near) : D.Near(o1, M.lead(x, s, M.one()), Nat.mul(A.pred(e), v))}
  gone(t, tk, s, s2, o1, gp, v, k, g, l, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, w, d, f0, n, M.lead(x, s, M.one()), rest, done, e, 1n, gear, A.pred(e), st,
    hw => (slide_any(e, k, g, l, a, w, d, 1n+n, f0, D.still_to_go(A.pred(e), o1, M.lead(x, s, M.one()), v, D.speed_one(o1, gp, s, v, 12n, P.gear_speed(s, o1, gp, v, gear)), near2, hw), st), near2))

# The empty belt.
def dry_nod(c: Bool, +new: Nat, +t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +ec: {Nat.is_eq(new, 60n) == c : Bool}, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +a: Nat, +p: U32, +turn: Nat, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +w: Nat, +d: Nat, +eo: Nat, +y: Nat, +f0: Nat, +f2: Nat, +e: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat,
  +five: U.Five(3n <> rest, done, n1, P.nap2(u, n2), n3, f0, 1n, f2), +st: S.Stock(k, g, l, a, w, d, 0n, e, f0, 0n), pw: M.Both(M.Both(M.Both(S.Done(k, base, Nat.add(y, had), d), S.Tally(t, Nat.add(y, had), left, Nat.add(P.out(u), Nat.add(sold, was)))), C.Wound(t, left, w, p)), M.Both(P.Pace(t, f0, y, p0, p), P.Chill(B.warm_of(tk), f0, k, d))),
  +e29: {e == 29n : Nat}, lv: P.Leaving(o1, v, u, eo, w, f0, f2), +few: T.Le(Nat.add(M.len(rest), f0), m)) -> P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.requeue(c, G.Belt{G.Empty{}, M.one(), new}, 3n, G.Work{P.cells(a, p, turn, P.R0{}, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})):
  match c:
    case True{}:
      (made, pace) = pw
      (P.St{a, p, turn, P.R0{}, low1, new, u, low2, n2, n3, sold}, (P.Gh{left, w, d, e, eo, y, f0, 0n, f2}, (M.swap(rest), (done, ({==}, ((T.second({1n == 1n : Nat}, U.Five(M.swap(rest), done, new, P.nap2(u, n2), n3, f0, 0n, f2), U.five_slept1(rest, done, n1, P.nap2(u, n2), n3, f0, 1n, f2, new, P.ones_yes(new, True{}, ec), five)),
        ((st, made), (pace, ((e29, Unit{}), lv)))), P.swap_few(rest, f0, m, few)))))))
    case False{}:
      (made, pace) = pw
      (P.St{a, p, turn, P.R0{}, low1, new, u, low2, n2, n3, sold}, (P.Gh{left, w, d, e, eo, y, f0, 0n, f2}, (rest, (3n <> done, ({==}, ((T.second({1n == 1n : Nat}, U.Five(rest, 3n <> done, new, P.nap2(u, n2), n3, f0, 0n, f2), U.five_had1(rest, done, n1, P.nap2(u, n2), n3, f0, 1n, f2, new, P.ones_yes(new, False{}, ec), five)),
        ((st, made), (pace, ((e29, Unit{}), lv)))), few))))))

def dozed(+n: Nat) -> Nat:
  M.doze(Nat.is_lt(n, 60n), n)


def in_at(r: P.Ride, +t: M.Timing, +tk: B.Tick, +s: U32, +s2: U32, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +p0: U32, +had: Nat, +a: Nat, +p: U32, +turn: Nat, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +w: Nat, +d: Nat, +eo: Nat, +y: Nat, +f0: Nat, +f2: Nat, +e: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P.Gear(s, o1, gp, v), +five: U.Five(3n <> rest, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, 1n, f2),
  +st: S.Stock(k, g, l, a, w, d, P.len(r), e, f0, 1n), +pw: M.Both(M.Both(M.Both(S.Done(k, base, Nat.add(y, had), d), S.Tally(t, Nat.add(y, had), left, Nat.add(P.out(u), Nat.add(sold, was)))), C.Wound(t, left, w, p)), M.Both(P.Pace(t, f0, y, p0, p), P.Chill(B.warm_of(tk), f0, k, d))), +rid: P.Riding(o1, v, r, e), +dry: P.Dry(r, 1n, l), +lv: P.Leaving(o1, v, u, eo, w, f0, f2),
  +few: T.Le(Nat.add(M.len(rest), f0), m)) -> P.Fine(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, m, G.visit(Some{P.belt1(r, low1, n1)}, Some{G.Track{s, False{}, Game.South{}, Some{1n}, False{}}}, P.parts(t, s, s2), tk, 3n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})):
  match r:
    case P.R0{}:
      dry_nod(Nat.is_eq(dozed(n1), 60n), dozed(n1), t, tk, s, s2, o1, gp, v, k, {==}, g, l, base, was, p0, had, a, p, turn, low1, n1, u, low2, n2, n3, sold, left, w, d, eo, y, f0, f2, e, rest, done, m, five, S.stock_dry(k, g, l, a, w, d, e, f0, 1n, 0n, dry, st), pw, rid, lv, few)
    case P.R1{+x}:
      (inx, near) = rid
      +side = {(T.second({1n == 1n : Nat}, U.Five(rest, 3n <> done, 0n, P.nap2(u, n2), n3, f0, 0n, f2), U.five_had1(rest, done, 0n, P.nap2(u, n2), n3, f0, 1n, f2, 0n, {==}, five)), (pw, (lv, few))) : M.Both(U.Five(rest, 3n <> done, 0n, P.nap2(u, n2), n3, f0, 0n, f2), M.Both(M.Both(M.Both(M.Both(S.Done(k, base, Nat.add(y, had), d), S.Tally(t, Nat.add(y, had), left, Nat.add(P.out(u), Nat.add(sold, was)))), C.Wound(t, left, w, p)), M.Both(P.Pace(t, f0, y, p0, p), P.Chill(B.warm_of(tk), f0, k, d))), M.Both(P.Leaving(o1, v, u, eo, w, f0, f2), T.Le(Nat.add(M.len(rest), f0), m))))}
      one_ends(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, a, p, turn, P.R1{x}, low1, n1, u, low2, n2, n3, sold, left, w, d, eo, y, f0, f2, rest, done, m, M.lead(x, s, M.one()), 0n, {==}, P.in_lead(x, s), side,
        lead_gone(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, a, p, turn, P.R1{x}, low1, n1, u, low2, n2, n3, sold, left, w, d, eo, y, f0, f2, rest, done, m, x, e, 0n, gear, inx, near, st))
    case P.R2{+x, +q}:
      ((inx, near), inq) = rid
      +side = {(T.second({1n == 1n : Nat}, U.Five(rest, 3n <> done, 0n, P.nap2(u, n2), n3, f0, 0n, f2), U.five_had1(rest, done, 0n, P.nap2(u, n2), n3, f0, 1n, f2, 0n, {==}, five)), (pw, (lv, few))) : M.Both(U.Five(rest, 3n <> done, 0n, P.nap2(u, n2), n3, f0, 0n, f2), M.Both(M.Both(M.Both(M.Both(S.Done(k, base, Nat.add(y, had), d), S.Tally(t, Nat.add(y, had), left, Nat.add(P.out(u), Nat.add(sold, was)))), C.Wound(t, left, w, p)), M.Both(P.Pace(t, f0, y, p0, p), P.Chill(B.warm_of(tk), f0, k, d))), M.Both(P.Leaving(o1, v, u, eo, w, f0, f2), T.Le(Nat.add(M.len(rest), f0), m))))}
      two_ends(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, a, p, turn, P.R2{x, q}, low1, n1, u, low2, n2, n3, sold, left, w, d, eo, y, f0, f2, rest, done, m, M.lead(x, s, M.one()), q, 1n, {==}, P.in_lead(x, s), gear, side,
        lead_gone(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, a, p, turn, P.R2{x, q}, low1, n1, u, low2, n2, n3, sold, left, w, d, eo, y, f0, f2, rest, done, m, x, e, 1n, gear, inx, near, st))
    case P.R3{+x, +q, +z}:
      ((inx, near), inq) = rid
      +side = {(T.second({1n == 1n : Nat}, U.Five(rest, 3n <> done, 0n, P.nap2(u, n2), n3, f0, 0n, f2), U.five_had1(rest, done, 0n, P.nap2(u, n2), n3, f0, 1n, f2, 0n, {==}, five)), (pw, (lv, few))) : M.Both(U.Five(rest, 3n <> done, 0n, P.nap2(u, n2), n3, f0, 0n, f2), M.Both(M.Both(M.Both(M.Both(S.Done(k, base, Nat.add(y, had), d), S.Tally(t, Nat.add(y, had), left, Nat.add(P.out(u), Nat.add(sold, was)))), C.Wound(t, left, w, p)), M.Both(P.Pace(t, f0, y, p0, p), P.Chill(B.warm_of(tk), f0, k, d))), M.Both(P.Leaving(o1, v, u, eo, w, f0, f2), T.Le(Nat.add(M.len(rest), f0), m))))}
      three_ends(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, a, p, turn, P.R3{x, q, z}, low1, n1, u, low2, n2, n3, sold, left, w, d, eo, y, f0, f2, rest, done, m, M.lead(x, s, M.one()), q, z, 2n, {==}, P.in_lead(x, s), gear, side,
        lead_gone(t, tk, s, s2, o1, gp, v, k, g, l, base, was, p0, had, a, p, turn, P.R3{x, q, z}, low1, n1, u, low2, n2, n3, sold, left, w, d, eo, y, f0, f2, rest, done, m, x, e, 2n, gear, inx, near, st))
