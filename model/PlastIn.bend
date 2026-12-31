import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Drift.bend as D
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PlastClock.bend as C
import ./PressOrder.bend as O
import ./PlastSums.bend as S
import ./PlastOne.bend as P
import ./PlastTurns.bend as U
import ./Timing.bend as T

# The belt in of PlastOne: it offers its titanium to the compressor.
# Written by explore/plast/proof/pre.py from in.src.



# What the belt in doesn't change, after its turn.
def Aside(+t: M.Timing, +wm: Bool, +wb: Nat, +p0: U32, +o1: U32, +v: Nat, +k: Nat, +base: Nat, +was: Nat, +p: U32, +left: Nat, +wait: Nat, +d: Nat, +u: P.Out, +eo: Nat, +f0: Nat, +f2: Nat,
  +n2: Nat, +n3: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat) -> Data:
  M.Both(U.Five(rest, 1n <> done, 0n, P.nap2(u, n2), n3, f0, 0n, f2), M.Both(M.Both(S.Pay(t, wm, k, base, left, d, Nat.add(P.out(u), Nat.add(sold, was)), wb, p0, p, f0), C.Wound(t, left, wait, p)),
    M.Both(P.Leaving(o1, v, u, eo, wait, f0, f2), T.Le(Nat.add(M.len(rest), f0), m))))

def gift(yes: Bool, w: G.Work) -> Maybe<&2, G.Work>:
  match yes:
    case True{}:
      Some{w}
    case False{}:
      None{}


# The compressor takes titanium while it has less than ten.
def give_metal(a: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +rest: +List<Nat>, +done: +List<Nat>) ->
    {G.exits(True{}, P.parts(t, o, s, f3, al), tk, B.Lane{1n, Some{0n}, Game.North{}}, 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}) == gift(Nat.is_lt(a, 10n), G.Work{P.cells(1n+a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}) : Maybe<&2, G.Work>}:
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
def Gone(+t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +x: U32, +rest: +List<Nat>, +done: +List<Nat>) -> Type:
  ({G.leave(x, P.parts(t, o, s, f3, al), tk, B.Lane{1n, Some{0n}, Game.North{}}, 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}) == Some{G.Work{P.cells(1n+a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}} : Maybe<&2, G.Work>} & S.Stock(k, g, l, 1n+a, left, d, n, 29n, f0, 0n)) |
    ({G.leave(x, P.parts(t, o, s, f3, al), tk, B.Lane{1n, Some{0n}, Game.North{}}, 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}) == None{} : Maybe<&2, G.Work>} & (&e2:Nat -> M.Both(S.Stock(k, g, l, a, left, d, 1n+n, e2, f0, 0n), D.Near(o1, x, Nat.mul(e2, v)))))

def hold_any(a: Nat, +k: Nat, +g: Nat, +l: Nat, +left: Nat, +d: Nat, +n: Nat, +e: Nat, +f0: Nat, +f1: Nat, +full: {Nat.is_lt(a, 10n) == False{} : Bool}, s: S.Stock(k, g, l, a, left, d, n, e, f0, f1)) ->
    S.Stock(k, g, l, a, left, d, n, 1n, f0, 0n):
  match a:
    case 0n:
      Empty.absurd(S.Stock(k, g, l, 0n, left, d, n, 1n, f0, 0n), A.true_false(full))
    case 1n:
      Empty.absurd(S.Stock(k, g, l, 1n, left, d, n, 1n, f0, 0n), A.true_false(full))
    case 2n:
      Empty.absurd(S.Stock(k, g, l, 2n, left, d, n, 1n, f0, 0n), A.true_false(full))
    case 3n:
      Empty.absurd(S.Stock(k, g, l, 3n, left, d, n, 1n, f0, 0n), A.true_false(full))
    case 4n++b:
      S.stock_hold(k, g, l, b, left, d, n, e, f0, f1, s)


def taken_if(b: Bool, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +x: U32, +rest: +List<Nat>, +done: +List<Nat>, +eb: {Nat.is_lt(a, 10n) == b : Bool}, +e: Nat, +f1: Nat, +few: T.Le(Nat.mul(f1, k), Nat.mul(1n, k)), +gear: P.Gear(s, o1, gp, v), +end: {U32.is_le(M.one(), x) == True{} : Bool},
  +its: {G.leave(x, P.parts(t, o, s, f3, al), tk, B.Lane{1n, Some{0n}, Game.North{}}, 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}) == gift(b, G.Work{P.cells(1n+a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}) : Maybe<&2, G.Work>}, st: S.Stock(k, g, l, a, left, d, 1n+n, e, f0, f1)) -> Gone(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, d, f0, n, x, rest, done):
  match b:
    case True{}:
      Inl{(its, S.stock_give(k, g, l, a, left, d, n, e, f0, f1, few, st))}
    case False{}:
      Inr{(its, (1n, (hold_any(a, k, g, l, left, d, 1n+n, e, f0, f1, eb, st),
        D.longer(o1, x, v, 0n, 1n, D.ended(o1, x, v, D.speed_one(o1, gp, s, v, 12n, P.gear_speed(s, o1, gp, v, gear)), end), {==}))))}


def gone_if(c: Bool, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +x: U32, +rest: +List<Nat>, +done: +List<Nat>, +ec: {U32.is_le(M.one(), x) == c : Bool}, +e: Nat, +f1: Nat, +few: T.Le(Nat.mul(f1, k), Nat.mul(1n, k)), +gear: P.Gear(s, o1, gp, v), +es: Nat,
  +its: {G.leave(x, P.parts(t, o, s, f3, al), tk, B.Lane{1n, Some{0n}, Game.North{}}, 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}) == G.exits(c, P.parts(t, o, s, f3, al), tk, B.Lane{1n, Some{0n}, Game.North{}}, 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}) : Maybe<&2, G.Work>}, st: S.Stock(k, g, l, a, left, d, 1n+n, e, f0, f1), stay: {U32.is_le(M.one(), x) == False{} : Bool} -> M.Both(S.Stock(k, g, l, a, left, d, 1n+n, es, f0, 0n), D.Near(o1, x, Nat.mul(es, v)))) -> Gone(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, d, f0, n, x, rest, done):
  match c:
    case True{}:
      taken_if(Nat.is_lt(a, 10n), t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, d, f0, n, x, rest, done, {==}, e, f1, few, gear, ec,
        Equal.trans(Maybe<&2, G.Work>, G.leave(x, P.parts(t, o, s, f3, al), tk, B.Lane{1n, Some{0n}, Game.North{}}, 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), G.exits(True{}, P.parts(t, o, s, f3, al), tk, B.Lane{1n, Some{0n}, Game.North{}}, 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), gift(Nat.is_lt(a, 10n), G.Work{P.cells(1n+a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), its,
          give_metal(a, t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, p, turn, r, low1, n1, u, low2, n2, n3, sold, rest, done)), st)
    case False{}:
      Inr{(its, (es, stay(ec)))}

def gone(+t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +d: Nat, +f0: Nat, +n: Nat, +x: U32, +rest: +List<Nat>, +done: +List<Nat>, +e: Nat, +f1: Nat, +few: T.Le(Nat.mul(f1, k), Nat.mul(1n, k)), +gear: P.Gear(s, o1, gp, v), +es: Nat,
  st: S.Stock(k, g, l, a, left, d, 1n+n, e, f0, f1), stay: {U32.is_le(M.one(), x) == False{} : Bool} -> M.Both(S.Stock(k, g, l, a, left, d, 1n+n, es, f0, 0n), D.Near(o1, x, Nat.mul(es, v)))) -> Gone(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, d, f0, n, x, rest, done):
  gone_if(U32.is_le(M.one(), x), t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, d, f0, n, x, rest, done, {==}, e, f1, few, gear, es, {==}, st, stay)

# ---- One, two or three titanium on the belt ----

# After its turn the belt in is awake, whatever happened.
def in_done(+t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +turn: Nat, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +eo: Nat, +f0: Nat, +f2: Nat, +r: P.Ride, +low: U32, +e: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, st: S.Stock(k, g, l, a, left, d, P.len(r), e, f0, 0n),
  rid: P.Riding(o1, v, r, e), side: Aside(t, B.warm_of(tk), wb, p0, o1, v, k, base, was, p, left, wait, d, u, eo, f0, f2, n2, n3, sold, rest, done, m), +full: M.Both({P.nap1(r, 0n) == 0n : Nat}, P.Dry(r, 0n, l))) ->
    P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.Work{P.cells(a, p, turn, r, low, 0n, u, low2, n2, n3), 1n <> done, rest, sold, False{}, False{}}):
  (five, ((paid, wound), (lv, few))) = side
  (awake, dry) = full
  (P.St{a, p, turn, r, low, 0n, u, low2, n2, n3, sold}, (P.Gh{left, wait, d, e, eo, f0, 0n, f2}, (rest, (1n <> done, ({==},
    (((%Equal.sym(Nat, P.nap1(r, 0n), 0n, awake) : U.Five(rest, 1n <> done, _, P.nap2(u, n2), n3, f0, 0n, f2)
      five), ((st, (paid, wound)), ((rid, dry), lv))), few))))))


def one_ends(+t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +eo: Nat, +f0: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +x: U32, +n: Nat, +nz: {n == 0n : Nat}, +inx: P.In(x), side: Aside(t, B.warm_of(tk), wb, p0, o1, v, k, base, was, p, left, wait, d, u, eo, f0, f2, n2, n3, sold, rest, done, m), got: Gone(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, d, f0, n, x, rest, done)) -> P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(1n, G.one.go(G.leave(x, P.parts(t, o, s, f3, al), tk, B.Lane{1n, Some{0n}, Game.North{}}, 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), 0n, x, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}))):
  match got:
    case Inl{g0}:
      (its, st) = g0
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, P.parts(t, o, s, f3, al), tk, B.Lane{1n, Some{0n}, Game.North{}}, 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), Some{G.Work{P.cells(1n+a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}}, its) : P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(1n, G.one.go(_, 0n, x, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})))
      in_done(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, 1n+a, p, turn, low1, n1, u, low2, n2, n3, sold, left, wait, d, eo, f0, f2, P.R0{}, low1, 29n, rest, done, m,
        (%nz : S.Stock(k, g, l, 1n+a, left, d, _, 29n, f0, 0n)
          st), {==}, side, ({==}, Unit{}))
    case Inr{g1}:
      (its, more) = g1
      (+e2, both) = more
      (st, near) = both
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, P.parts(t, o, s, f3, al), tk, B.Lane{1n, Some{0n}, Game.North{}}, 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), None{}, its) : P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(1n, G.one.go(_, 0n, x, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})))
      in_done(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, a, p, turn, low1, n1, u, low2, n2, n3, sold, left, wait, d, eo, f0, f2, P.R1{x}, x, e2, rest, done, m,
        (%nz : S.Stock(k, g, l, a, left, d, 1n+_, e2, f0, 0n)
          st), (inx, near), side, ({==}, Unit{}))

# The next item, right after the first got in: it still has all the time.
def fresh(+k: Nat) -> T.Le(Nat.mul(0n, k), Nat.mul(1n, k)):
  A.zero_le(Nat.mul(1n, k))

def one_next(+t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +eo: Nat, +f0: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +q: U32, +gear: P.Gear(s, o1, gp, v), side: Aside(t, B.warm_of(tk), wb, p0, o1, v, k, base, was, p, left, wait, d, u, eo, f0, f2, n2, n3, sold, rest, done, m), +st: S.Stock(k, g, l, a, left, d, 1n, 29n, f0, 0n)) -> P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(1n, G.move1(0n, M.lead(q, s, M.one()), P.parts(t, o, s, f3, al), tk, B.Lane{1n, Some{0n}, Game.North{}}, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}))):
  one_ends(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, wait, d, eo, f0, f2, rest, done, m, M.lead(q, s, M.one()), 0n, {==}, P.in_lead(q, s), side,
    gone(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, d, f0, 0n, M.lead(q, s, M.one()), rest, done, 29n, 0n, fresh(k), gear, 29n, st,
      w => (st, P.anywhere(s, o1, gp, v, M.lead(q, s, M.one()), gear))))

def two_ends(+t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +eo: Nat, +f0: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +x: U32, +q: U32, +n: Nat, +nz: {n == 1n : Nat}, +inx: P.In(x), +gear: P.Gear(s, o1, gp, v), side: Aside(t, B.warm_of(tk), wb, p0, o1, v, k, base, was, p, left, wait, d, u, eo, f0, f2, n2, n3, sold, rest, done, m), got: Gone(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, d, f0, n, x, rest, done)) -> P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(1n, G.two.go(G.leave(x, P.parts(t, o, s, f3, al), tk, B.Lane{1n, Some{0n}, Game.North{}}, 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), 0n, x, 0n, q, s, M.one(), P.parts(t, o, s, f3, al), tk, B.Lane{1n, Some{0n}, Game.North{}}, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}))):
  match got:
    case Inl{g0}:
      (its, st) = g0
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, P.parts(t, o, s, f3, al), tk, B.Lane{1n, Some{0n}, Game.North{}}, 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), Some{G.Work{P.cells(1n+a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}}, its) : P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(1n, G.two.go(_, 0n, x, 0n, q, s, M.one(), P.parts(t, o, s, f3, al), tk, B.Lane{1n, Some{0n}, Game.North{}}, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})))
      one_next(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, 1n+a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, wait, d, eo, f0, f2, rest, done, m, q, gear, side,
        (%nz : S.Stock(k, g, l, 1n+a, left, d, _, 29n, f0, 0n)
          st))
    case Inr{g1}:
      (its, more) = g1
      (+e2, both) = more
      (st, near) = both
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, P.parts(t, o, s, f3, al), tk, B.Lane{1n, Some{0n}, Game.North{}}, 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), None{}, its) : P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(1n, G.two.go(_, 0n, x, 0n, q, s, M.one(), P.parts(t, o, s, f3, al), tk, B.Lane{1n, Some{0n}, Game.North{}}, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})))
      in_done(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, a, p, turn, low1, n1, u, low2, n2, n3, sold, left, wait, d, eo, f0, f2, P.R2{x, M.follow(q, x, s, M.one())}, M.lower(x, M.follow(q, x, s, M.one())), e2, rest, done, m,
        (%nz : S.Stock(k, g, l, a, left, d, 1n+_, e2, f0, 0n)
          st), ((inx, near), P.in_follow(q, x, s)), side, ({==}, Unit{}))

def two_next(+t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +eo: Nat, +f0: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +q: U32, +z: U32, +gear: P.Gear(s, o1, gp, v), side: Aside(t, B.warm_of(tk), wb, p0, o1, v, k, base, was, p, left, wait, d, u, eo, f0, f2, n2, n3, sold, rest, done, m), +st: S.Stock(k, g, l, a, left, d, 2n, 29n, f0, 0n)) -> P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(1n, G.move2(0n, M.lead(q, s, M.one()), 0n, z, s, M.one(), P.parts(t, o, s, f3, al), tk, B.Lane{1n, Some{0n}, Game.North{}}, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}))):
  two_ends(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, wait, d, eo, f0, f2, rest, done, m, M.lead(q, s, M.one()), z, 1n, {==}, P.in_lead(q, s), gear, side,
    gone(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, d, f0, 1n, M.lead(q, s, M.one()), rest, done, 29n, 0n, fresh(k), gear, 29n, st,
      w => (st, P.anywhere(s, o1, gp, v, M.lead(q, s, M.one()), gear))))

def three_ends(+t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +eo: Nat, +f0: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +x: U32, +q: U32, +z: U32, +n: Nat, +nz: {n == 2n : Nat}, +inx: P.In(x), +gear: P.Gear(s, o1, gp, v), side: Aside(t, B.warm_of(tk), wb, p0, o1, v, k, base, was, p, left, wait, d, u, eo, f0, f2, n2, n3, sold, rest, done, m), got: Gone(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, d, f0, n, x, rest, done)) -> P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(1n, G.three.go(G.leave(x, P.parts(t, o, s, f3, al), tk, B.Lane{1n, Some{0n}, Game.North{}}, 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), 0n, x, 0n, q, 0n, z, s, M.one(), P.parts(t, o, s, f3, al), tk, B.Lane{1n, Some{0n}, Game.North{}}, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}))):
  match got:
    case Inl{g0}:
      (its, st) = g0
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, P.parts(t, o, s, f3, al), tk, B.Lane{1n, Some{0n}, Game.North{}}, 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), Some{G.Work{P.cells(1n+a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}}, its) : P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(1n, G.three.go(_, 0n, x, 0n, q, 0n, z, s, M.one(), P.parts(t, o, s, f3, al), tk, B.Lane{1n, Some{0n}, Game.North{}}, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})))
      two_next(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, 1n+a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, wait, d, eo, f0, f2, rest, done, m, q, z, gear, side,
        (%nz : S.Stock(k, g, l, 1n+a, left, d, _, 29n, f0, 0n)
          st))
    case Inr{g1}:
      (its, more) = g1
      (+e2, both) = more
      (st, near) = both
      %Equal.sym(Maybe<&2, G.Work>, G.leave(x, P.parts(t, o, s, f3, al), tk, B.Lane{1n, Some{0n}, Game.North{}}, 0n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}}), None{}, its) : P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.settle(1n, G.three.go(_, 0n, x, 0n, q, 0n, z, s, M.one(), P.parts(t, o, s, f3, al), tk, B.Lane{1n, Some{0n}, Game.North{}}, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})))
      +q2 = {M.follow(q, x, s, M.one()) : U32}
      in_done(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, a, p, turn, low1, n1, u, low2, n2, n3, sold, left, wait, d, eo, f0, f2, P.R3{x, q2, M.follow(z, q2, s, M.one())}, M.lower(M.lower(x, q2), M.follow(z, q2, s, M.one())), e2, rest, done, m,
        (%nz : S.Stock(k, g, l, a, left, d, 1n+_, e2, f0, 0n)
          st), ((inx, near), (P.in_follow(q, x, s), P.in_follow(z, q2, s))), side, ({==}, Unit{}))

# ---- The belt's own turn ----

def slide_any(e: Nat, +k: Nat, +g: Nat, +l: Nat, +a: Nat, +left: Nat, +d: Nat, +n: Nat, +f0: Nat, +some: T.Le(1n, A.pred(e)), s: S.Stock(k, g, l, a, left, d, n, e, f0, 1n)) -> S.Stock(k, g, l, a, left, d, n, A.pred(e), f0, 0n):
  match e:
    case 0n:
      Empty.absurd(S.Stock(k, g, l, a, left, d, n, A.pred(0n), f0, 0n), M.clash(some))
    case 1n++x:
      S.stock_slide(k, g, l, a, left, d, n, x, f0, s, some)

# The lead item, a step on.
def lead_gone(+t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +turn: Nat, +r: P.Ride, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +eo: Nat, +f0: Nat, +f2: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +x: U32, +e: Nat, +n: Nat, +gear: P.Gear(s, o1, gp, v), +inx: P.In(x), +near: D.Near(o1, x, Nat.mul(e, v)), +st: S.Stock(k, g, l, a, left, d, 1n+n, e, f0, 1n)) ->
    Gone(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, d, f0, n, M.lead(x, s, M.one()), rest, done):
  +near2 = {D.fall_near(o1, gp, x, s, v, 12n, e, P.gear_speed(s, o1, gp, v, gear), inx, near) : D.Near(o1, M.lead(x, s, M.one()), Nat.mul(A.pred(e), v))}
  gone(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, a, p, turn, r, low1, n1, u, low2, n2, n3, sold, left, d, f0, n, M.lead(x, s, M.one()), rest, done, e, 1n, A.le_refl(Nat.mul(1n, k)), gear, A.pred(e), st,
    w => (slide_any(e, k, g, l, a, left, d, 1n+n, f0, D.still_to_go(A.pred(e), o1, M.lead(x, s, M.one()), v, D.speed_one(o1, gp, s, v, 12n, P.gear_speed(s, o1, gp, v, gear)), near2, w), st), near2))

# The empty belt.
def dry_nod(c: Bool, +new: Nat, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +ec: {Nat.is_eq(new, 60n) == c : Bool}, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +turn: Nat, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +eo: Nat, +f0: Nat, +f2: Nat, +e: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat,
  +five: U.Five(1n <> rest, done, n1, P.nap2(u, n2), n3, f0, 1n, f2), +st: S.Stock(k, g, l, a, left, d, 0n, e, f0, 0n), pw: M.Both(S.Pay(t, B.warm_of(tk), k, base, left, d, Nat.add(P.out(u), Nat.add(sold, was)), wb, p0, p, f0), C.Wound(t, left, wait, p)),
  +e29: {e == 29n : Nat}, lv: P.Leaving(o1, v, u, eo, wait, f0, f2), +few: T.Le(Nat.add(M.len(rest), f0), m)) -> P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.requeue(c, G.Belt{G.Empty{}, M.one(), new}, 1n, G.Work{P.cells(a, p, turn, P.R0{}, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})):
  match c:
    case True{}:
      (P.St{a, p, turn, P.R0{}, low1, new, u, low2, n2, n3, sold}, (P.Gh{left, wait, d, e, eo, f0, 0n, f2}, (M.swap(rest), (done, ({==}, ((T.second({1n == 1n : Nat}, U.Five(M.swap(rest), done, new, P.nap2(u, n2), n3, f0, 0n, f2), U.five_slept1(rest, done, n1, P.nap2(u, n2), n3, f0, 1n, f2, new, P.ones_yes(new, True{}, ec), five)),
        ((st, pw), ((e29, Unit{}), lv))), P.swap_few(rest, f0, m, few)))))))
    case False{}:
      (P.St{a, p, turn, P.R0{}, low1, new, u, low2, n2, n3, sold}, (P.Gh{left, wait, d, e, eo, f0, 0n, f2}, (rest, (1n <> done, ({==}, ((T.second({1n == 1n : Nat}, U.Five(rest, 1n <> done, new, P.nap2(u, n2), n3, f0, 0n, f2), U.five_had1(rest, done, n1, P.nap2(u, n2), n3, f0, 1n, f2, new, P.ones_yes(new, False{}, ec), five)),
        ((st, pw), ((e29, Unit{}), lv))), few))))))

def dozed(+n: Nat) -> Nat:
  M.doze(Nat.is_lt(n, 60n), n)


def in_at(r: P.Ride, +t: M.Timing, +o: Fo.Three, +tk: B.Tick, +s: U32, +f3: Maybe<&2, Nat>, +al: Bool, +o1: U32, +gp: U32, +v: Nat, +k: Nat, +wb: Nat, +p0: U32, +g: Nat, +l: Nat, +base: Nat, +was: Nat, +a: Nat, +p: U32, +turn: Nat, +low1: U32, +n1: Nat, +u: P.Out, +low2: U32, +n2: Nat, +n3: Nat, +sold: Nat, +left: Nat, +wait: Nat, +d: Nat, +eo: Nat, +f0: Nat, +f2: Nat, +e: Nat, +rest: +List<Nat>, +done: +List<Nat>, +m: Nat, +gear: P.Gear(s, o1, gp, v), +five: U.Five(1n <> rest, done, P.nap1(r, n1), P.nap2(u, n2), n3, f0, 1n, f2),
  +st: S.Stock(k, g, l, a, left, d, P.len(r), e, f0, 1n), +pw: M.Both(S.Pay(t, B.warm_of(tk), k, base, left, d, Nat.add(P.out(u), Nat.add(sold, was)), wb, p0, p, f0), C.Wound(t, left, wait, p)), +rid: P.Riding(o1, v, r, e), +dry: P.Dry(r, 1n, l), +lv: P.Leaving(o1, v, u, eo, wait, f0, f2),
  +few: T.Le(Nat.add(M.len(rest), f0), m)) -> P.Fine(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, m, G.visit(Some{P.belt1(r, low1, n1)}, Some{G.Track{s, False{}, Game.North{}, Some{0n}, False{}}}, P.parts(t, o, s, f3, al), tk, 1n, G.Work{P.cells(a, p, turn, r, low1, n1, u, low2, n2, n3), done, rest, sold, False{}, False{}})):
  match r:
    case P.R0{}:
      dry_nod(Nat.is_eq(dozed(n1), 60n), dozed(n1), t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, {==}, g, l, base, was, a, p, turn, low1, n1, u, low2, n2, n3, sold, left, wait, d, eo, f0, f2, e, rest, done, m, five, S.stock_dry(k, g, l, a, left, d, e, f0, 1n, dry, st), pw, rid, lv, few)
    case P.R1{+x}:
      (inx, near) = rid
      +side = {(T.second({1n == 1n : Nat}, U.Five(rest, 1n <> done, 0n, P.nap2(u, n2), n3, f0, 0n, f2), U.five_had1(rest, done, 0n, P.nap2(u, n2), n3, f0, 1n, f2, 0n, {==}, five)), (pw, (lv, few))) : Aside(t, B.warm_of(tk), wb, p0, o1, v, k, base, was, p, left, wait, d, u, eo, f0, f2, n2, n3, sold, rest, done, m)}
      one_ends(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, a, p, turn, P.R1{x}, low1, n1, u, low2, n2, n3, sold, left, wait, d, eo, f0, f2, rest, done, m, M.lead(x, s, M.one()), 0n, {==}, P.in_lead(x, s), side,
        lead_gone(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, a, p, turn, P.R1{x}, low1, n1, u, low2, n2, n3, sold, left, wait, d, eo, f0, f2, rest, done, m, x, e, 0n, gear, inx, near, st))
    case P.R2{+x, +q}:
      ((inx, near), inq) = rid
      +side = {(T.second({1n == 1n : Nat}, U.Five(rest, 1n <> done, 0n, P.nap2(u, n2), n3, f0, 0n, f2), U.five_had1(rest, done, 0n, P.nap2(u, n2), n3, f0, 1n, f2, 0n, {==}, five)), (pw, (lv, few))) : Aside(t, B.warm_of(tk), wb, p0, o1, v, k, base, was, p, left, wait, d, u, eo, f0, f2, n2, n3, sold, rest, done, m)}
      two_ends(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, a, p, turn, P.R2{x, q}, low1, n1, u, low2, n2, n3, sold, left, wait, d, eo, f0, f2, rest, done, m, M.lead(x, s, M.one()), q, 1n, {==}, P.in_lead(x, s), gear, side,
        lead_gone(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, a, p, turn, P.R2{x, q}, low1, n1, u, low2, n2, n3, sold, left, wait, d, eo, f0, f2, rest, done, m, x, e, 1n, gear, inx, near, st))
    case P.R3{+x, +q, +z}:
      ((inx, near), inq) = rid
      +side = {(T.second({1n == 1n : Nat}, U.Five(rest, 1n <> done, 0n, P.nap2(u, n2), n3, f0, 0n, f2), U.five_had1(rest, done, 0n, P.nap2(u, n2), n3, f0, 1n, f2, 0n, {==}, five)), (pw, (lv, few))) : Aside(t, B.warm_of(tk), wb, p0, o1, v, k, base, was, p, left, wait, d, u, eo, f0, f2, n2, n3, sold, rest, done, m)}
      three_ends(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, a, p, turn, P.R3{x, q, z}, low1, n1, u, low2, n2, n3, sold, left, wait, d, eo, f0, f2, rest, done, m, M.lead(x, s, M.one()), q, z, 2n, {==}, P.in_lead(x, s), gear, side,
        lead_gone(t, o, tk, s, f3, al, o1, gp, v, k, wb, p0, g, l, base, was, a, p, turn, P.R3{x, q, z}, low1, n1, u, low2, n2, n3, sold, left, wait, d, eo, f0, f2, rest, done, m, x, e, 2n, gear, inx, near, st))
