import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Timing.bend as T
import ./GenWeigh.bend as Y1
import ./GenGive.bend as Y2

# One update of a maker, a router, a junction or a bridge: what it holds and what is
# elsewhere weighs no more afterwards, but for one mark of a maker's craft.
# Written by explore/metaglass/gen/port.py from Yield.bend and port.src.

def zero_bad(+t: Y1.Kit, +mk: G.Maker, +p: U32, +x: Nat, ok: M.Yes(Y1.fine(t, mk, p))) -> T.Le(M.ones(Bool.not(Y1.fine(t, mk, p))), x):
  %Equal.sym(Nat, M.ones(Bool.not(Y1.fine(t, mk, p))), 0n, Y2.no_mark(t, mk, p, ok)) : T.Le(_, x)
  A.zero_le(x)

def under_no(b: Bool, +a: U32, +c: U32, e: {U32.is_lt(a, c) == b : Bool}, h: T.Le(1n+T.val(a), T.val(c))) -> M.Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(False{}), T.apart(T.val(c), T.val(a), h, T.nlt_val(a, c, e)))

def under(+a: U32, +c: U32, h: T.Le(1n+T.val(a), T.val(c))) -> T.Under(a, c):
  under_no(U32.is_lt(a, c), a, c, {==}, h)

# Up to 2^24 a float counts exactly.
def tame(+f: U32) -> Bool:
  U32.is_lt(f, 16777216)

def rounded_same(+x: U32, b: Bool, e: M.Yes(b)) -> {M.rounded.if(x, b) == x : U32}:
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({M.rounded.if(x, False{}) == x : U32}, M.clash(e))

def next_val(+o: U32, +one: T.Le(T.val(o), 1n), +so: M.No(T.tall32(o)), +c: U32, +p: U32, +f: U32, +lt: T.Under(p, f), +tm: T.Under(f, c), +lo: M.No(T.tall32(c))) -> T.Le(T.val((p + o : U32)), Nat.add(T.val(p), 1n)):
  T.lin(T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Claim{T.V{2n}, T.K{1n}}], [T.val((p + o : U32)), T.val(p), T.val(o)], (T.add_most(p, o, T.small(p, c, T.below_trans(p, f, c, T.lt_le(p, f, lt), T.lt_le(f, c, tm)), lo), so), (one, Unit{})), {==})

def next_under(+o: U32, +one: T.Le(T.val(o), 1n), +so: M.No(T.tall32(o)), +c: U32, +p: U32, +f: U32, +lt: T.Under(p, f), +tm: T.Under(f, c), +lo: M.No(T.tall32(c))) -> T.Under((p + o : U32), c):
  under((p + o : U32), c, T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.K{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}, T.Claim{T.Plus{T.K{1n}, T.V{3n}}, T.V{1n}}], [T.val((p + o : U32)), T.val(c), T.val(p), T.val(f)], (next_val(o, one, so, c, p, f, lt, tm, lo), (T.lt_val(p, f, lt), (T.lt_val(f, c, tm), Unit{}))), {==}))

def step_val(+p: U32, +f: U32, +lt: T.Under(p, f), +tm: M.Yes(tame(f))) -> T.Le(T.val(M.rounded((p + 1 : U32))), Nat.add(T.val(p), 1n)):
  %Equal.sym(U32, M.rounded((p + 1 : U32)), (p + 1 : U32), rounded_same((p + 1 : U32), U32.is_lt((p + 1 : U32), 16777216), next_under(1, T.one_least(), {==}, 16777216, p, f, lt, tm, {==}))) :
    T.Le(T.val(_), Nat.add(T.val(p), 1n))
  next_val(1, T.one_least(), {==}, 16777216, p, f, lt, tm, {==})

def lower_val(+x: U32, +y: U32) -> T.Le(T.val(M.lower(x, y)), T.val(x)):
  T.le_val(M.lower(x, y), x, T.lower_le(x, y, U32.is_lt(y, x), {==}))

# A step that doesn't finish the craft.
def warmer(+t: Y1.Kit, kind: Y1.Weight, +mk: G.Maker, +p: U32, +z: U32, +ok: M.Yes(Y1.fine(t, mk, p)), +le: T.Le(T.val(z), Nat.add(T.val(p), 1n)), +lt: T.Under(z, Y1.full_of(t))) ->
    T.Le(Y1.rk(Y1.Side{t, kind}, mk, z), Nat.add(Y1.gain_w(Y1.Side{t, kind}), Y1.rk(Y1.Side{t, kind}, mk, p))):
  match kind:
    case Y1.Count{}:
      T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, [T.Claim{T.V{0n}, T.Plus{T.V{1n}, T.K{1n}}}], [T.val(z), T.val(p)], (le, Unit{}), {==})
    case Y1.Bad{}:
      zero_bad(t, mk, z, M.ones(Bool.not(Y1.fine(t, mk, p))), M.joined(Y1.pays(t, mk), U32.is_lt(z, Y1.full_of(t)), M.left(Y1.pays(t, mk), U32.is_lt(p, Y1.full_of(t)), ok), lt))
    case Y1.Turn{}:
      {==}

def finished_in(+t: Y1.Kit, kind: Y1.Weight, +mk: G.Maker, +p: U32, +z: U32, +le: T.Le(Nat.add(T.val(z), T.val(Y1.full_of(t))), Nat.add(T.val(p), 1n)), +lt: T.Under(p, Y1.full_of(t)), +pay: M.Yes(Y1.pays(t, mk))) ->
    T.Le(Nat.add(Nat.mul(G.count_of(mk), Y1.iw(Y1.Side{t, kind}, G.makes_of(mk))), Y1.rk(Y1.Side{t, kind}, mk, z)), Nat.add(Y1.gain_w(Y1.Side{t, kind}), Y1.rk(Y1.Side{t, kind}, mk, p))):
  match kind:
    case Y1.Count{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{1n}, T.V{2n}}}, [T.Claim{T.Plus{T.V{1n}, T.V{3n}}, T.Plus{T.V{2n}, T.K{1n}}}, T.Claim{T.V{0n}, T.V{3n}}], [Nat.mul(G.count_of(mk), G.nth0(Y1.worth_of(t), G.makes_of(mk))), T.val(z), T.val(p), T.val(Y1.full_of(t))], (le, (pay, Unit{})), {==})
    case Y1.Bad{}:
      %Equal.sym(Nat, Nat.mul(G.count_of(mk), 0n), 0n, A.mul_zero(G.count_of(mk))) : T.Le(Nat.add(_, M.ones(Bool.not(Y1.fine(t, mk, z)))), M.ones(Bool.not(Y1.fine(t, mk, p))))
      zero_bad(t, mk, z, M.ones(Bool.not(Y1.fine(t, mk, p))), M.joined(Y1.pays(t, mk), U32.is_lt(z, Y1.full_of(t)), pay,
        under(z, Y1.full_of(t), T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{1n}}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{1n}}, T.Claim{T.Plus{T.K{1n}, T.V{2n}}, T.V{1n}}], [T.val(z), T.val(Y1.full_of(t)), T.val(p)], (le, (T.lt_val(p, Y1.full_of(t), lt), (T.lt_val(p, Y1.full_of(t), lt), Unit{}))), {==}))))
    case Y1.Turn{}:
      %Equal.sym(Nat, Nat.mul(G.count_of(mk), 0n), 0n, A.mul_zero(G.count_of(mk))) : T.Le(Nat.add(_, 0n), 0n)
      {==}

# One that does: what is made weighs no more than the craft's marks.
def finished(+t: Y1.Kit, kind: Y1.Weight, +mk: G.Maker, +p: U32, +z: U32, +ok: M.Yes(Y1.fine(t, mk, p)), +le: T.Le(Nat.add(T.val(z), T.val(Y1.full_of(t))), Nat.add(T.val(p), 1n))) ->
    T.Le(Nat.add(Nat.mul(G.count_of(mk), Y1.iw(Y1.Side{t, kind}, G.makes_of(mk))), Y1.rk(Y1.Side{t, kind}, mk, z)), Nat.add(Y1.gain_w(Y1.Side{t, kind}), Y1.rk(Y1.Side{t, kind}, mk, p))):
  +lt = {M.right(Y1.pays(t, mk), U32.is_lt(p, Y1.full_of(t)), ok) : T.Under(p, Y1.full_of(t))}
  +pay = {M.left(Y1.pays(t, mk), U32.is_lt(p, Y1.full_of(t)), ok) : M.Yes(Y1.pays(t, mk))}
  finished_in(t, kind, mk, p, z, le, lt, pay)

def goal_sent(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, +i: Nat, +item: Nat, +v: G.Work, +base: Nat,
  e: M.Both(M.Yes(Y2.offers(G.only(i, None{}), item)), T.Le(Y1.bud(g, ps, h, v), Nat.add(Y1.iw(g, item), base)))) -> T.Le(Y1.bud(g, ps, h, v), Nat.add(Y1.iw(g, i), base)):
  (a, b) = e
  %Y2.only_ok(i, None{}, item, a) : T.Le(Y1.bud(g, ps, h, v), Nat.add(Y1.iw(g, _), base))
  b

def crafted_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, out: Maybe<&2, G.Sent>, +mk: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +w: G.Work,
  +sent: Y2.SentOk(g, ps, h, G.only(G.makes_of(mk), None{}), out, Y1.bud(g, ps, h, w))) ->
    Y2.Moves(g, ps, h, G.crafted(out, mk, held, p, turn, w), Nat.add(Y1.iw(g, G.makes_of(mk)), Nat.add(Nat.add(Y1.dot(g, held), Y1.rk(g, mk, p)), Y1.bud(g, ps, h, w)))):
  match out:
    case Some{G.Sent{j, +item, +v}}:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{4n}}}}, [T.Claim{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}], [Y1.dot(g, held), Y1.rk(g, mk, p), Y1.bud(g, ps, h, v), Y1.iw(g, G.makes_of(mk)), Y1.bud(g, ps, h, w)], (goal_sent(g, ps, h, G.makes_of(mk), item, v, Y1.bud(g, ps, h, w), sent), Unit{}), {==})
    case None{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{1n}}}}, [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}], [Nat.add(Y1.dot(g, G.more_at(held, G.makes_of(mk))), Y1.rk(g, mk, p)), Y1.bud(g, ps, h, w), Y1.iw(g, G.makes_of(mk)), Y1.dot(g, held), Y1.rk(g, mk, p)], (Y1.more_ok(g, held, G.makes_of(mk), Y1.rk(g, mk, p)), Unit{}), {==})

# The cell is a maker of this kind.
def IsCell(mk: G.Maker, c: G.Cell) -> Data:
  match c:
    case G.Craft{k, held, progress, turn}:
      {k == mk : G.Maker}
    case o:
      M.Yes(False{})

def Is(mk: G.Maker, r: G.Moved) -> Data:
  match r:
    case G.Moved{c, w}:
      IsCell(mk, c)

def crafted_is(out: Maybe<&2, G.Sent>, +k: G.Maker, -held: +List<Nat>, -p: U32, -turn: Nat, -w: G.Work, -mk: G.Maker, e: {k == mk : G.Maker}) -> Is(mk, G.crafted(out, k, held, p, turn, w)):
  match out:
    case Some{G.Sent{j, item, v}}:
      e
    case None{}:
      e

def offload_is(+ps: +List<G.Part>, +tk: B.Tick, +me: Nat, +near: +List<B.Way>, +mk: G.Maker, r: G.Moved, e: Is(mk, r)) -> Is(mk, G.offload_one(ps, tk, me, near, r)):
  match r:
    case G.Moved{G.Craft{+k, +held, +p, +turn}, +w}:
      crafted_is(G.unload(ps, tk, me, near, turn, G.only(G.makes_of(k), None{}), w), k, held, p, turn, w, mk, e)
    case G.Moved{G.Belt{load, low, nap}, w}:
      e
    case G.Moved{G.Held{item, from, gate, age, turns}, w}:
      e
    case G.Moved{G.Lanes{seen, e0, n0, w3, s0}, w}:
      e
    case G.Moved{G.Stock{held, take, turn, buffer, count, had}, w}:
      e
    case G.Moved{G.Flips{e0, n0, w3, s0}, w}:
      e
    case G.Moved{G.Lift{timer, last, partners}, w}:
      e
    case G.Moved{G.Tray{last, count, full, cool, warm, turn}, w}:
      e
    case G.Moved{G.Still{}, w}:
      e

def offload_one_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, +tk: B.Tick, +me: Nat, +near: +List<B.Way>, +mk: G.Maker, r: G.Moved, +b: Nat, e: Is(mk, r), +ok: Y2.Moves(g, ps, h, r, b)) ->
    Y2.Moves(g, ps, h, G.offload_one(ps, tk, me, near, r), Nat.add(Y1.iw(g, G.makes_of(mk)), b)):
  match r:
    case G.Moved{G.Craft{+k, +held, +p, +turn}, +w}:
      +out = {G.unload(ps, tk, me, near, turn, G.only(G.makes_of(k), None{}), w) : Maybe<&2, G.Sent>}
      %e : Y2.Moves(g, ps, h, G.crafted(out, k, held, p, turn, w), Nat.add(Y1.iw(g, G.makes_of(_)), b))
      Y2.moves_le(g, ps, h, G.crafted(out, k, held, p, turn, w), Nat.add(Y1.iw(g, G.makes_of(k)), Nat.add(Nat.add(Y1.dot(g, held), Y1.rk(g, k, p)), Y1.bud(g, ps, h, w))), Nat.add(Y1.iw(g, G.makes_of(k)), b),
        crafted_ok(g, ps, h, out, k, held, p, turn, w, Y2.unload_ok(g, ps, h, tk, me, near, turn, G.only(G.makes_of(k), None{}), w)),
        A.add_le_add_l(Y1.iw(g, G.makes_of(k)), Nat.add(Nat.add(Y1.dot(g, held), Y1.rk(g, k, p)), Y1.bud(g, ps, h, w)), b, ok))
    case G.Moved{G.Belt{load, low, nap}, w}:
      Empty.absurd(Y2.Moves(g, ps, h, G.Moved{G.Belt{load, low, nap}, w}, Nat.add(Y1.iw(g, G.makes_of(mk)), b)), M.clash(e))
    case G.Moved{G.Held{item, from, gate, age, turns}, w}:
      Empty.absurd(Y2.Moves(g, ps, h, G.Moved{G.Held{item, from, gate, age, turns}, w}, Nat.add(Y1.iw(g, G.makes_of(mk)), b)), M.clash(e))
    case G.Moved{G.Lanes{seen, e0, n0, w3, s0}, w}:
      Empty.absurd(Y2.Moves(g, ps, h, G.Moved{G.Lanes{seen, e0, n0, w3, s0}, w}, Nat.add(Y1.iw(g, G.makes_of(mk)), b)), M.clash(e))
    case G.Moved{G.Stock{held, take, turn, buffer, count, had}, w}:
      Empty.absurd(Y2.Moves(g, ps, h, G.Moved{G.Stock{held, take, turn, buffer, count, had}, w}, Nat.add(Y1.iw(g, G.makes_of(mk)), b)), M.clash(e))
    case G.Moved{G.Flips{e0, n0, w3, s0}, w}:
      Empty.absurd(Y2.Moves(g, ps, h, G.Moved{G.Flips{e0, n0, w3, s0}, w}, Nat.add(Y1.iw(g, G.makes_of(mk)), b)), M.clash(e))
    case G.Moved{G.Lift{timer, last, partners}, w}:
      Empty.absurd(Y2.Moves(g, ps, h, G.Moved{G.Lift{timer, last, partners}, w}, Nat.add(Y1.iw(g, G.makes_of(mk)), b)), M.clash(e))
    case G.Moved{G.Tray{last, count, full, cool, warm, turn}, w}:
      Empty.absurd(Y2.Moves(g, ps, h, G.Moved{G.Tray{last, count, full, cool, warm, turn}, w}, Nat.add(Y1.iw(g, G.makes_of(mk)), b)), M.clash(e))
    case G.Moved{G.Still{}, w}:
      Empty.absurd(Y2.Moves(g, ps, h, G.Moved{G.Still{}, w}, Nat.add(Y1.iw(g, G.makes_of(mk)), b)), M.clash(e))

def offload_ok(n: Nat, +g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, +tk: B.Tick, +me: Nat, +near: +List<B.Way>, +mk: G.Maker, +r: G.Moved, +b: Nat, +e: Is(mk, r), +ok: Y2.Moves(g, ps, h, r, b)) ->
    Y2.Moves(g, ps, h, G.offload(n, ps, tk, me, near, r), Nat.add(Nat.mul(n, Y1.iw(g, G.makes_of(mk))), b)):
  match n:
    case 0n:
      ok
    case 1n++m:
      +i = {Y1.iw(g, G.makes_of(mk)) : Nat}
      +s = {G.offload_one(ps, tk, me, near, r) : G.Moved}
      Y2.moves_le(g, ps, h, G.offload(m, ps, tk, me, near, s), Nat.add(Nat.mul(m, i), Nat.add(i, b)), Nat.add(Nat.add(i, Nat.mul(m, i)), b),
        offload_ok(m, g, ps, h, tk, me, near, mk, s, Nat.add(i, b), offload_is(ps, tk, me, near, mk, r, e), offload_one_ok(g, ps, h, tk, me, near, mk, r, b, e, ok)),
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.V{1n}, T.V{0n}}, T.V{2n}}}, [], [Nat.mul(m, i), i, b], Unit{}, {==}))

def dumped_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, out: Maybe<&2, G.Sent>, +mk: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +w: G.Work,
  +some: M.Yes(Nat.is_lt(0n, G.nth0(held, G.makes_of(mk)))), +sent: Y2.SentOk(g, ps, h, G.only(G.makes_of(mk), None{}), out, Y1.bud(g, ps, h, w))) ->
    Y2.Moves(g, ps, h, G.dumped(out, mk, held, p, turn, w), Nat.add(Nat.add(Y1.dot(g, held), Y1.rk(g, mk, p)), Y1.bud(g, ps, h, w))):
  match out:
    case Some{G.Sent{j, +item, +v}}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{4n}}}, [T.Claim{T.V{1n}, T.Plus{T.V{5n}, T.V{4n}}}, T.Claim{T.Plus{T.V{5n}, T.V{0n}}, T.Plus{T.V{2n}, T.V{3n}}}], [Nat.add(Y1.dot(g, G.less_at(held, G.makes_of(mk))), Y1.rk(g, mk, p)), Y1.bud(g, ps, h, v), Y1.dot(g, held), Y1.rk(g, mk, p), Y1.bud(g, ps, h, w), Y1.iw(g, G.makes_of(mk))], (goal_sent(g, ps, h, G.makes_of(mk), item, v, Y1.bud(g, ps, h, w), sent), (Y1.out_ok(g, held, G.makes_of(mk), Y1.rk(g, mk, p), some), Unit{})), {==})
    case None{}:
      A.le_refl(Nat.add(Nat.add(Y1.dot(g, held), Y1.rk(g, mk, p)), Y1.bud(g, ps, h, w)))

def heat_ok(+t: Y1.Kit, +kind: Y1.Weight, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, unfinished: Bool, +mk: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +tk: B.Tick, +me: Nat, +near: +List<B.Way>, +w: G.Work,
  +ok: M.Yes(Y1.fine(t, mk, p)), +tm: M.Yes(tame(Y1.full_of(t))), +e: {U32.is_lt(M.rounded((p + 1 : U32)), Y1.full_of(t)) == unfinished : Bool}) ->
    Y2.Moves(Y1.Side{t, kind}, ps, h, G.heat(unfinished, mk, held, M.rounded((p + 1 : U32)), Y1.full_of(t), turn, ps, tk, me, near, w),
      Nat.add(Y1.gain_w(Y1.Side{t, kind}), Nat.add(Nat.add(Y1.dot(Y1.Side{t, kind}, held), Y1.rk(Y1.Side{t, kind}, mk, p)), Y1.bud(Y1.Side{t, kind}, ps, h, w)))):
  match unfinished:
    case True{}:
      +q = {M.rounded((p + 1 : U32)) : U32}
      +z = {M.lower(q, G.whole_of(mk)) : U32}
      +s = {step_val(p, Y1.full_of(t), M.right(Y1.pays(t, mk), U32.is_lt(p, Y1.full_of(t)), ok), tm) : T.Le(T.val(q), Nat.add(T.val(p), 1n))}
      +lz = {lower_val(q, G.whole_of(mk)) : T.Le(T.val(z), T.val(q))}
      +a = {A.le_trans(T.val(z), T.val(q), Nat.add(T.val(p), 1n), lz, s) : T.Le(T.val(z), Nat.add(T.val(p), 1n))}
      +u = {under(z, Y1.full_of(t), A.le_trans(1n+T.val(z), 1n+T.val(q), T.val(Y1.full_of(t)), lz, T.lt_val(q, Y1.full_of(t), e))) : T.Under(z, Y1.full_of(t))}
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{3n}, T.Plus{T.Plus{T.V{0n}, T.V{4n}}, T.V{2n}}}}, [T.Claim{T.V{1n}, T.Plus{T.V{3n}, T.V{4n}}}], [Y1.dot(Y1.Side{t, kind}, held), Y1.rk(Y1.Side{t, kind}, mk, z), Y1.bud(Y1.Side{t, kind}, ps, h, w), Y1.gain_w(Y1.Side{t, kind}), Y1.rk(Y1.Side{t, kind}, mk, p)], (warmer(t, kind, mk, p, z, ok, a, u), Unit{}), {==})
    case False{}:
      +q = {M.rounded((p + 1 : U32)) : U32}
      +y = {(q - Y1.full_of(t) : U32) : U32}
      +z = {M.lower(y, G.whole_of(mk)) : U32}
      +s = {step_val(p, Y1.full_of(t), M.right(Y1.pays(t, mk), U32.is_lt(p, Y1.full_of(t)), ok), tm) : T.Le(T.val(q), Nat.add(T.val(p), 1n))}
      +a = {T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.K{1n}}}, [T.Claim{T.V{0n}, T.V{3n}}, T.Claim{T.Plus{T.V{3n}, T.V{1n}}, T.V{4n}}, T.Claim{T.V{4n}, T.Plus{T.V{2n}, T.K{1n}}}], [T.val(z), T.val(Y1.full_of(t)), T.val(p), T.val(y), T.val(q)], (lower_val(y, G.whole_of(mk)), (T.sub_val(q, Y1.full_of(t), T.nlt_val(q, Y1.full_of(t), e)), (s, Unit{}))), {==}) :
        T.Le(Nat.add(T.val(z), T.val(Y1.full_of(t))), Nat.add(T.val(p), 1n))}
      +less = {G.paid(held, G.needs_of(mk)) : +List<Nat>}
      +c = {G.Moved{G.Craft{mk, less, z, turn}, w} : G.Moved}
      +b0 = {Nat.add(Nat.add(Y1.dot(Y1.Side{t, kind}, less), Y1.rk(Y1.Side{t, kind}, mk, z)), Y1.bud(Y1.Side{t, kind}, ps, h, w)) : Nat}
      Y2.moves_le(Y1.Side{t, kind}, ps, h, G.offload(G.count_of(mk), ps, tk, me, near, c), Nat.add(Nat.mul(G.count_of(mk), Y1.iw(Y1.Side{t, kind}, G.makes_of(mk))), b0),
        Nat.add(Y1.gain_w(Y1.Side{t, kind}), Nat.add(Nat.add(Y1.dot(Y1.Side{t, kind}, held), Y1.rk(Y1.Side{t, kind}, mk, p)), Y1.bud(Y1.Side{t, kind}, ps, h, w))),
        offload_ok(G.count_of(mk), Y1.Side{t, kind}, ps, h, tk, me, near, mk, c, b0, {==}, A.le_refl(b0)),
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}}, T.Plus{T.V{4n}, T.Plus{T.Plus{T.V{5n}, T.V{6n}}, T.V{3n}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.V{4n}, T.V{6n}}}, T.Claim{T.V{1n}, T.V{5n}}], [Nat.mul(G.count_of(mk), Y1.iw(Y1.Side{t, kind}, G.makes_of(mk))), Y1.dot(Y1.Side{t, kind}, less), Y1.rk(Y1.Side{t, kind}, mk, z), Y1.bud(Y1.Side{t, kind}, ps, h, w), Y1.gain_w(Y1.Side{t, kind}), Y1.dot(Y1.Side{t, kind}, held), Y1.rk(Y1.Side{t, kind}, mk, p)], (finished(t, kind, mk, p, z, ok, a), (Y1.dots_paid(Y1.vec(Y1.Side{t, kind}), held, G.needs_of(mk)), Unit{})), {==}))

# A smelter that can't work changes nothing.
def idle_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, +c: G.Cell, +w: G.Work, +n: Nat) ->
    Y2.Moves(g, ps, h, G.Moved{c, w}, Nat.add(n, Nat.add(Y1.cw(g, c), Y1.bud(g, ps, h, w)))):
  A.le_add_l(n, Nat.add(Y1.cw(g, c), Y1.bud(g, ps, h, w)))

def cook_ok(+t: Y1.Kit, +kind: Y1.Weight, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, ready: Bool, +mk: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +tk: B.Tick, +me: Nat, +near: +List<B.Way>, +w: G.Work,
  +ok: M.Yes(Y1.fine(t, mk, p)), +tm: M.Yes(tame(Y1.full_of(t)))) ->
    Y2.Moves(Y1.Side{t, kind}, ps, h, G.cook(ready, mk, held, p, turn, 1, Y1.full_of(t), ps, tk, me, near, w),
      Nat.add(Nat.mul(M.ones(ready), Y1.gain_w(Y1.Side{t, kind})), Nat.add(Nat.add(Y1.dot(Y1.Side{t, kind}, held), Y1.rk(Y1.Side{t, kind}, mk, p)), Y1.bud(Y1.Side{t, kind}, ps, h, w)))):
  match ready:
    case True{}:
      %Equal.sym(Nat, Nat.mul(1n, Y1.gain_w(Y1.Side{t, kind})), Y1.gain_w(Y1.Side{t, kind}), A.one_mul(Y1.gain_w(Y1.Side{t, kind}))) :
        Y2.Moves(Y1.Side{t, kind}, ps, h, G.cook(True{}, mk, held, p, turn, 1, Y1.full_of(t), ps, tk, me, near, w),
          Nat.add(_, Nat.add(Nat.add(Y1.dot(Y1.Side{t, kind}, held), Y1.rk(Y1.Side{t, kind}, mk, p)), Y1.bud(Y1.Side{t, kind}, ps, h, w))))
      heat_ok(t, kind, ps, h, U32.is_lt(M.rounded((p + 1 : U32)), Y1.full_of(t)), mk, held, p, turn, tk, me, near, w, ok, tm, {==})
    case False{}:
      idle_ok(Y1.Side{t, kind}, ps, h, G.Craft{mk, held, p, turn}, w, 0n)

def dump_if_ok(yes: Bool, +g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, +tk: B.Tick, +me: Nat, +near: +List<B.Way>, +mk: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +w: G.Work,
  +e: {Nat.is_lt(0n, G.nth0(held, G.makes_of(mk))) == yes : Bool}) ->
    Y2.Moves(g, ps, h, G.dump_if(yes, mk, held, p, turn, ps, tk, me, near, w), Nat.add(Nat.add(Y1.dot(g, held), Y1.rk(g, mk, p)), Y1.bud(g, ps, h, w))):
  match yes:
    case True{}:
      dumped_ok(g, ps, h, G.unload(ps, tk, me, near, turn, G.only(G.makes_of(mk), None{}), w), mk, held, p, turn, w, e,
        Y2.unload_ok(g, ps, h, tk, me, near, turn, G.only(G.makes_of(mk), None{}), w))
    case False{}:
      A.le_refl(Nat.add(Nat.add(Y1.dot(g, held), Y1.rk(g, mk, p)), Y1.bud(g, ps, h, w)))

def dump_one_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, +tk: B.Tick, +me: Nat, +near: +List<B.Way>, r: G.Moved, +b: Nat, ok: Y2.Moves(g, ps, h, r, b)) ->
    Y2.Moves(g, ps, h, G.dump_one(ps, tk, me, near, r), b):
  match r:
    case G.Moved{G.Craft{+k, +held, +p, +turn}, +w}:
      Y2.moves_le(g, ps, h, G.dump_if(G.needed(G.nth0(held, G.makes_of(k))), k, held, p, turn, ps, tk, me, near, w), Nat.add(Nat.add(Y1.dot(g, held), Y1.rk(g, k, p)), Y1.bud(g, ps, h, w)), b,
        dump_if_ok(G.needed(G.nth0(held, G.makes_of(k))), g, ps, h, tk, me, near, k, held, p, turn, w, {==}), ok)
    case G.Moved{G.Belt{load, low, nap}, w}:
      ok
    case G.Moved{G.Held{item, from, gate, age, turns}, w}:
      ok
    case G.Moved{G.Lanes{seen, e0, n0, w3, s0}, w}:
      ok
    case G.Moved{G.Stock{held, take, turn, buffer, count, had}, w}:
      ok
    case G.Moved{G.Flips{e0, n0, w3, s0}, w}:
      ok
    case G.Moved{G.Lift{timer, last, partners}, w}:
      ok
    case G.Moved{G.Tray{last, count, full, cool, warm, turn}, w}:
      ok
    case G.Moved{G.Still{}, w}:
      ok

def dump_all_ok(n: Nat, +g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, +tk: B.Tick, +me: Nat, +near: +List<B.Way>, +r: G.Moved, +b: Nat, ok: Y2.Moves(g, ps, h, r, b)) ->
    Y2.Moves(g, ps, h, G.dump_all(n, ps, tk, me, near, r), b):
  match n:
    case 0n:
      ok
    case 1n++m:
      dump_all_ok(m, g, ps, h, tk, me, near, G.dump_one(ps, tk, me, near, r), b, dump_one_ok(g, ps, h, tk, me, near, r, b, ok))

def dump_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, fire: Bool, +tk: B.Tick, +me: Nat, +near: +List<B.Way>, +r: G.Moved, +b: Nat, ok: Y2.Moves(g, ps, h, r, b)) ->
    Y2.Moves(g, ps, h, G.dump(fire, ps, tk, me, near, r), b):
  match fire:
    case False{}:
      ok
    case True{}:
      dump_all_ok(G.moved_count(r), g, ps, h, tk, me, near, r, b, ok)

def emptied_ok(+g: Y1.Side, -item: Nat, -k: Nat, -turns: +List<Nat>) -> T.Le(Y1.cw(g, G.emptied(item, k, turns)), 0n):
  {==}

def hub_send_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, go: Bool, +t: B.Tick, +me: Nat, +item: Nat, +from: Nat, +gate: Bool, +age: Nat,
  +turns: +List<Nat>, +k: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work) ->
    Y2.Moves(g, ps, h, G.hub_send(go, ps, t, me, item, from, gate, age, turns, k, to, dir, w),
      Nat.add(Y1.iw(g, item), Y1.bud(g, ps, h, w))):
  match go:
    case True{}:
      +v = {G.hand(3n, ps, t, Some{to}, List.get(&2, G.Part, ps, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, B.plain(me), item, w) : G.Work}
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}},
    [T.Claim{T.V{0n}, T.K{0n}},
     T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}],
    [Y1.cw(g, G.emptied(item, 1n+k, turns)),
     Y1.bud(g, ps, h, v),
     Y1.iw(g, item),
     Y1.bud(g, ps, h, w)],
    (emptied_ok(g, item, 1n+k, turns), (Y2.hand_ok(3n, g, ps, h, t, Some{to}, List.get(&2, G.Part, ps, to), List.get(&2, G.Cell, G.cells_of(w), to), dir, B.plain(me), item, w, {==}, {==}), Unit{})), {==})
    case False{}:
      A.le_refl(Nat.add(Y1.iw(g, item), Y1.bud(g, ps, h, w)))

def hub_go_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, got: Maybe<&2, G.Found>, +t: B.Tick, +me: Nat, +item: Nat, +from: Nat, +gate: Bool, +age: Nat,
  +turns: +List<Nat>, +w: G.Work) ->
    Y2.Moves(g, ps, h, G.hub_go(got, ps, t, me, item, from, gate, age, turns, w), Nat.add(Y1.iw(g, item), Y1.bud(g, ps, h, w))):
  match got:
    case None{}:
      A.le_refl(Nat.add(Y1.iw(g, item), Y1.bud(g, ps, h, w)))
    case Some{G.Found{+k, +to, +dir, it}}:
      hub_send_ok(g, ps, h, Nat.is_le(8n, age) || Bool.not(G.slow(List.get(&2, G.Part, ps, to))), t, me, item, from, gate, age,
        turns, k, to, dir, w)

def hub_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, held: Maybe<&2, Nat>, +from: Nat, +gate: Bool, +age: Nat, +turns: +List<Nat>,
  +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: G.Work) ->
    Y2.Moves(g, ps, h, G.hub(held, from, gate, age, turns, ps, t, me, near, w), Nat.add(Y1.hw(g, held), Y1.bud(g, ps, h, w))):
  match held:
    case None{}:
      A.le_refl(Y1.bud(g, ps, h, w))
    case Some{+i}:
      hub_go_ok(g, ps, h, G.scan(near, G.nth0(turns, i), ps, G.cells_of(w), B.plain(me), G.only(i, B.skip_if(gate, from))),
        t, me, i, from, gate, Nat.min(8n, 1n+age), turns, w)

def PassOk(+g: Y1.Side, +ps: +List<G.Part>, h: Maybe<&2, Nat>, x: G.Passed, b: Nat) -> Data:
  match x:
    case G.Passed{rest, w}:
      T.Le(Nat.add(Y1.pw(g, rest), Y1.bud(g, ps, h, w)), b)

def ripe_give_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, ripe: Bool, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, +w: G.Work) ->
    Y2.Off(g, ps, h, G.ripe_give(ripe, ps, t, to, dir, f, item, w), Y1.iw(g, item), Y1.bud(g, ps, h, w)):
  match ripe:
    case True{}:
      Y2.give_ok(g, ps, h, t, to, dir, f, item, w)
    case False{}:
      Unit{}

def lane_go_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, got: Maybe<&2, G.Work>, +item: Nat, +age: Nat, +rest: +List<G.Parcel>, +w: G.Work,
  +sent: Y2.Off(g, ps, h, got, Y1.iw(g, item), Y1.bud(g, ps, h, w))) ->
    PassOk(g, ps, h, G.lane_go(got, item, age, rest, w), Nat.add(Nat.add(Y1.iw(g, item), Y1.pw(g, rest)), Y1.bud(g, ps, h, w))):
  match got:
    case Some{+v}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{0n}}, T.V{3n}}},
    [T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}],
    [Y1.pw(g, rest),
     Y1.bud(g, ps, h, v),
     Y1.iw(g, item),
     Y1.bud(g, ps, h, w)],
    (sent, Unit{}), {==})
    case None{}:
      A.le_refl(Nat.add(Nat.add(Y1.iw(g, item), Y1.pw(g, rest)), Y1.bud(g, ps, h, w)))

def lane_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, q: +List<G.Parcel>, +wait: Nat, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +w: G.Work) ->
    PassOk(g, ps, h, G.lane(q, wait, ps, t, to, dir, f, w), Nat.add(Y1.pw(g, q), Y1.bud(g, ps, h, w))):
  match q:
    case Nil{}:
      A.le_refl(Y1.bud(g, ps, h, w))
    case Con{G.Parcel{+item, +age}, +rest}:
      lane_go_ok(g, ps, h, G.ripe_give(Nat.is_le(wait, age), ps, t, to, dir, f, item, w), item, age, rest, w,
        ripe_give_ok(g, ps, h, Nat.is_le(wait, age), t, to, dir, f, item, w))

def older_ok(+g: Y1.Side, q: +List<G.Parcel>, +cap: Nat) -> T.Le(Y1.pw(g, G.older(q, cap)), Y1.pw(g, q)):
  match q:
    case Nil{}:
      {==}
    case Con{G.Parcel{+item, +age}, +rest}:
      A.add_le_add_l(Y1.iw(g, item), Y1.pw(g, G.older(rest, cap)), Y1.pw(g, rest), older_ok(g, rest, cap))

def cross_s_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, x: G.Passed, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +t: B.Tick, +b: Nat,
  +ok: PassOk(g, ps, h, x, b)) -> Y2.Moves(g, ps, h, G.cross_s(x, e, n, w, t), Nat.add(Nat.add(Y1.pw(g, e), Nat.add(Y1.pw(g, n), Y1.pw(g, w))), b)):
  match x:
    case G.Passed{+s, +v}:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}, T.V{4n}}, T.Plus{T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.V{7n}}}, T.V{9n}}},
    [T.Claim{T.V{0n}, T.V{5n}},
     T.Claim{T.V{1n}, T.V{6n}},
     T.Claim{T.V{2n}, T.V{7n}},
     T.Claim{T.V{3n}, T.V{8n}},
     T.Claim{T.Plus{T.V{8n}, T.V{4n}}, T.V{9n}}],
    [Y1.pw(g, G.older(e, 26n)),
     Y1.pw(g, G.older(n, 26n)),
     Y1.pw(g, G.older(w, 26n)),
     Y1.pw(g, G.older(s, 26n)),
     Y1.bud(g, ps, h, v),
     Y1.pw(g, e),
     Y1.pw(g, n),
     Y1.pw(g, w),
     Y1.pw(g, s),
     b],
    (older_ok(g, e, 26n), (older_ok(g, n, 26n), (older_ok(g, w, 26n), (older_ok(g, s, 26n), (ok, Unit{}))))), {==})

def cross_w_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, x: G.Passed, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +s: +List<G.Parcel>, +t: B.Tick, +me: Nat, +near: B.Four, +b: Nat,
  +ok: PassOk(g, ps, h, x, b)) ->
    Y2.Moves(g, ps, h, G.cross_w(x, e, n, s, ps, t, me, near), Nat.add(Nat.add(Y1.pw(g, e), Nat.add(Y1.pw(g, n), Y1.pw(g, s))), b)):
  match x:
    case G.Passed{+w, +v}:
      +y = {G.lane(s, 26n, ps, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), v) : G.Passed}
      Y2.moves_le(g, ps, h, G.cross_s(y, e, n, w, t), Nat.add(Nat.add(Y1.pw(g, e), Nat.add(Y1.pw(g, n), Y1.pw(g, w))), Nat.add(Y1.pw(g, s), Y1.bud(g, ps, h, v))),
        Nat.add(Nat.add(Y1.pw(g, e), Nat.add(Y1.pw(g, n), Y1.pw(g, s))), b),
        cross_s_ok(g, ps, h, y, e, n, w, t, Nat.add(Y1.pw(g, s), Y1.bud(g, ps, h, v)),
          lane_ok(g, ps, h, s, 26n, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), v)),
        T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.V{3n}, T.V{4n}}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.V{5n}}},
    [T.Claim{T.Plus{T.V{2n}, T.V{4n}}, T.V{5n}}],
    [Y1.pw(g, e),
     Y1.pw(g, n),
     Y1.pw(g, w),
     Y1.pw(g, s),
     Y1.bud(g, ps, h, v),
     b],
    (ok, Unit{}), {==}))

def cross_n_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, x: G.Passed, +e: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +t: B.Tick, +me: Nat, +near: B.Four, +b: Nat,
  +ok: PassOk(g, ps, h, x, b)) ->
    Y2.Moves(g, ps, h, G.cross_n(x, e, w, s, ps, t, me, near), Nat.add(Nat.add(Y1.pw(g, e), Nat.add(Y1.pw(g, w), Y1.pw(g, s))), b)):
  match x:
    case G.Passed{+n, +v}:
      +y = {G.lane(w, 26n, ps, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), v) : G.Passed}
      Y2.moves_le(g, ps, h, G.cross_w(y, e, n, s, ps, t, me, near), Nat.add(Nat.add(Y1.pw(g, e), Nat.add(Y1.pw(g, n), Y1.pw(g, s))), Nat.add(Y1.pw(g, w), Y1.bud(g, ps, h, v))),
        Nat.add(Nat.add(Y1.pw(g, e), Nat.add(Y1.pw(g, w), Y1.pw(g, s))), b),
        cross_w_ok(g, ps, h, y, e, n, s, t, me, near, Nat.add(Y1.pw(g, w), Y1.bud(g, ps, h, v)),
          lane_ok(g, ps, h, w, 26n, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), v)),
        T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Plus{T.V{2n}, T.V{4n}}}, T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.V{5n}}},
    [T.Claim{T.Plus{T.V{1n}, T.V{4n}}, T.V{5n}}],
    [Y1.pw(g, e),
     Y1.pw(g, n),
     Y1.pw(g, w),
     Y1.pw(g, s),
     Y1.bud(g, ps, h, v),
     b],
    (ok, Unit{}), {==}))

def cross_e_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, x: G.Passed, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +t: B.Tick, +me: Nat, +near: B.Four, +b: Nat,
  +ok: PassOk(g, ps, h, x, b)) ->
    Y2.Moves(g, ps, h, G.cross_e(x, n, w, s, ps, t, me, near), Nat.add(Nat.add(Y1.pw(g, n), Nat.add(Y1.pw(g, w), Y1.pw(g, s))), b)):
  match x:
    case G.Passed{+e, +v}:
      +y = {G.lane(n, 26n, ps, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), v) : G.Passed}
      Y2.moves_le(g, ps, h, G.cross_n(y, e, w, s, ps, t, me, near), Nat.add(Nat.add(Y1.pw(g, e), Nat.add(Y1.pw(g, w), Y1.pw(g, s))), Nat.add(Y1.pw(g, n), Y1.bud(g, ps, h, v))),
        Nat.add(Nat.add(Y1.pw(g, n), Nat.add(Y1.pw(g, w), Y1.pw(g, s))), b),
        cross_n_ok(g, ps, h, y, e, w, s, t, me, near, Nat.add(Y1.pw(g, n), Y1.bud(g, ps, h, v)),
          lane_ok(g, ps, h, n, 26n, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), v)),
        T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{2n}, T.V{3n}}}, T.Plus{T.V{1n}, T.V{4n}}}, T.Plus{T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}, T.V{5n}}},
    [T.Claim{T.Plus{T.V{0n}, T.V{4n}}, T.V{5n}}],
    [Y1.pw(g, e),
     Y1.pw(g, n),
     Y1.pw(g, w),
     Y1.pw(g, s),
     Y1.bud(g, ps, h, v),
     b],
    (ok, Unit{}), {==}))

def cross_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, +e: +List<G.Parcel>, +n: +List<G.Parcel>, +w: +List<G.Parcel>, +s: +List<G.Parcel>, +t: B.Tick, +me: Nat, +near: B.Four, +v: G.Work) ->
    Y2.Moves(g, ps, h, G.cross(e, n, w, s, ps, t, me, near, v),
      Nat.add(Nat.add(Y1.pw(g, e), Nat.add(Y1.pw(g, n), Nat.add(Y1.pw(g, w), Y1.pw(g, s)))), Y1.bud(g, ps, h, v))):
  +y = {G.lane(e, 26n, ps, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v) : G.Passed}
  Y2.moves_le(g, ps, h, G.cross_e(y, n, w, s, ps, t, me, near), Nat.add(Nat.add(Y1.pw(g, n), Nat.add(Y1.pw(g, w), Y1.pw(g, s))), Nat.add(Y1.pw(g, e), Y1.bud(g, ps, h, v))),
    Nat.add(Nat.add(Y1.pw(g, e), Nat.add(Y1.pw(g, n), Nat.add(Y1.pw(g, w), Y1.pw(g, s)))), Y1.bud(g, ps, h, v)),
    cross_e_ok(g, ps, h, y, n, w, s, t, me, near, Nat.add(Y1.pw(g, e), Y1.bud(g, ps, h, v)),
      lane_ok(g, ps, h, e, 26n, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v)),
    T.lin(T.Claim{T.Plus{T.V{1n}, T.Plus{T.V{0n}, T.V{2n}}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}},
    [],
    [Y1.pw(g, e),
     Nat.add(Y1.pw(g, n), Nat.add(Y1.pw(g, w), Y1.pw(g, s))),
     Y1.bud(g, ps, h, v)],
    Unit{}, {==}))

def TakenOk(+g: Y1.Side, x: G.Taken, b: Nat) -> Data:
  match x:
    case G.Taken{item, held, take}:
      T.Le(Nat.add(Y1.hw(g, item), Y1.dot(g, held)), b)

# i is the k-th item or a later one, and there is some of it.
def There(+held: +List<Nat>, +k: Nat, +i: Nat) -> Data:
  Sigma<&2, &2, Nat, j => M.Both({Nat.add(j, k) == i : Nat}, M.Yes(Nat.is_lt(0n, G.nth0(held, j))))>

def there_on(+x: Nat, +r: +List<Nat>, +k: Nat, +i: Nat, a: There(r, 1n+k, i)) -> There(x <> r, k, i):
  (+j, b) = a
  (+c, d) = b
  (1n+j, (Equal.trans(Nat, 1n+Nat.add(j, k), Nat.add(j, 1n+k), i, Equal.sym(Nat, Nat.add(j, 1n+k), 1n+Nat.add(j, k), A.add_succ(j, k)), c), d))

def there_now(+held: +List<Nat>, +i: Nat, a: There(held, 0n, i)) -> M.Yes(Nat.is_lt(0n, G.nth0(held, i))):
  (+j, b) = a
  (+c, d) = b
  %Equal.trans(Nat, j, Nat.add(j, 0n), i, Equal.sym(Nat, Nat.add(j, 0n), j, A.add_zero(j)), c) : M.Yes(Nat.is_lt(0n, G.nth0(held, _)))
  d

def MayThere(+held: +List<Nat>, +k: Nat, got: Maybe<&2, Nat>) -> Data:
  match got:
    case None{}:
      Unit
    case Some{+i}:
      There(held, k, i)

def may_on(+x: Nat, +r: +List<Nat>, +k: Nat, got: Maybe<&2, Nat>, a: MayThere(r, 1n+k, got)) -> MayThere(x <> r, k, got):
  match got:
    case None{}:
      Unit{}
    case Some{+i}:
      there_on(x, r, k, i, a)

def held_or_ok(yes: Bool, +x: Nat, +r: +List<Nat>, +k: Nat, rest: Unit -> Maybe<&2, Nat>, some: M.Yes(yes) -> M.Yes(Nat.is_lt(0n, x)), next: MayThere(r, 1n+k, rest(Unit{}))) ->
    MayThere(x <> r, k, G.held_or(yes, k, rest)):
  match yes:
    case True{}:
      (0n, ({==}, some({==})))
    case False{}:
      may_on(x, r, k, rest(Unit{}), next)

def next_held_ok(held: +List<Nat>, +k: Nat, +start: Nat, +late: Bool) -> MayThere(held, k, G.next_held(held, k, start, late)):
  match held:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      held_or_ok(G.needed(x) && Bool.not(Bool.xor(Nat.is_le(start, k), late)), x, r, k, u => G.next_held(r, 1n+k, start, late),
        e => M.left(G.needed(x), Bool.not(Bool.xor(Nat.is_le(start, k), late)), e), next_held_ok(r, 1n+k, start, late))

def or_before_ok(got: Maybe<&2, Nat>, +held: +List<Nat>, +start: Nat, a: MayThere(held, 0n, got)) -> MayThere(held, 0n, G.or_before(got, held, start)):
  match got:
    case Some{i}:
      a
    case None{}:
      next_held_ok(held, 0n, start, False{})

def taken_at_ok(+g: Y1.Side, got: Maybe<&2, Nat>, +held: +List<Nat>, +take: Nat, a: MayThere(held, 0n, got)) -> TakenOk(g, G.taken_at(got, held, take), Y1.dot(g, held)):
  match got:
    case None{}:
      A.le_refl(Y1.dot(g, held))
    case Some{+i}:
      Y1.dots_less(Y1.vec(g), held, i, there_now(held, i, a))

def take3_ok(+g: Y1.Side, +take: Nat, +held: +List<Nat>) -> TakenOk(g, G.take_next(take, held), Y1.dot(g, held)):
  taken_at_ok(g, G.or_before(G.next_held(held, 0n, take, True{}), held, take), held, take, or_before_ok(G.next_held(held, 0n, take, True{}), held, take, next_held_ok(held, 0n, take, True{})))

def room_take_ok(+g: Y1.Side, room: Bool, +take: Nat, +held: +List<Nat>) ->
    TakenOk(g, G.room_take(room, take, held), Y1.dot(g, held)):
  match room:
    case True{}:
      take3_ok(g, take, held)
    case False{}:
      A.le_refl(Y1.dot(g, held))

def pushed_ok(+g: Y1.Side, item: Maybe<&2, Nat>, +buffer: +List<G.Parcel>) -> T.Le(Y1.pw(g, G.pushed(item, buffer)), Nat.add(Y1.hw(g, item), Y1.pw(g, buffer))):
  match item:
    case Some{+i}:
      Y1.add_ok(g, buffer, i, 0n)
    case None{}:
      A.le_refl(Y1.pw(g, buffer))

def bridge_out_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, beat: Bool, +q: +List<G.Parcel>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work) ->
    PassOk(g, ps, h, G.bridge_out(beat, q, ps, t, me, to, dir, w), Nat.add(Y1.pw(g, q), Y1.bud(g, ps, h, w))):
  match beat:
    case True{}:
      lane_ok(g, ps, h, q, 74n, t, Some{to}, dir, B.linked(me), w)
    case False{}:
      A.le_refl(Nat.add(Y1.pw(g, q), Y1.bud(g, ps, h, w)))

def bridge_done_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, x: G.Passed, +held: +List<Nat>, +take: Nat, +turn: Nat, +b: Nat, +ok: PassOk(g, ps, h, x, b)) ->
    Y2.Moves(g, ps, h, G.bridge_done(x, held, take, turn), Nat.add(Y1.dot(g, held), b)):
  match x:
    case G.Passed{+rest, +v}:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.V{0n}, T.V{3n}}},
    [T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.V{3n}}],
    [Y1.dot(g, held),
     Y1.pw(g, rest),
     Y1.bud(g, ps, h, v),
     b],
    (ok, Unit{}), {==})

def bridge_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, x: G.Taken, +buffer: +List<G.Parcel>, +turn: Nat, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +b: Nat,
  +ok: TakenOk(g, x, b)) -> Y2.Moves(g, ps, h, G.bridge(x, buffer, turn, ps, t, me, to, dir, w), Nat.add(Nat.add(b, Y1.pw(g, buffer)), Y1.bud(g, ps, h, w))):
  match x:
    case G.Taken{+item, +held, +take}:
      +q = {G.pushed(item, buffer) : +List<G.Parcel>}
      +y = {G.bridge_out(B.beat_of(t), q, ps, t, me, to, dir, w) : G.Passed}
      Y2.moves_le(g, ps, h, G.bridge_done(y, held, take, turn),
        Nat.add(Y1.dot(g, held), Nat.add(Y1.pw(g, q), Y1.bud(g, ps, h, w))), Nat.add(Nat.add(b, Y1.pw(g, buffer)), Y1.bud(g, ps, h, w)),
        bridge_done_ok(g, ps, h, y, held, take, turn, Nat.add(Y1.pw(g, q), Y1.bud(g, ps, h, w)),
          bridge_out_ok(g, ps, h, B.beat_of(t), q, t, me, to, dir, w)),
        T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{2n}}}, T.Plus{T.Plus{T.V{3n}, T.V{4n}}, T.V{2n}}},
    [T.Claim{T.V{1n}, T.Plus{T.V{5n}, T.V{4n}}},
     T.Claim{T.Plus{T.V{5n}, T.V{0n}}, T.V{3n}}],
    [Y1.dot(g, held),
     Y1.pw(g, q),
     Y1.bud(g, ps, h, w),
     b,
     Y1.pw(g, buffer),
     Y1.hw(g, item)],
    (pushed_ok(g, item, buffer), (ok, Unit{})), {==}))

def phase_back_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, got: Maybe<&2, G.Work>, +i: Nat, +held: +List<Nat>, +take: Nat, +turn: Nat, +count: Nat, +w: G.Work,
  +sent: Y2.Off(g, ps, h, got, Y1.iw(g, i), Y1.bud(g, ps, h, w))) ->
    Y2.Moves(g, ps, h, G.phase_back(got, i, held, take, turn, count, w),
      Nat.add(Nat.add(Y1.iw(g, i), Y1.dot(g, held)), Y1.bud(g, ps, h, w))):
  match got:
    case Some{+v}:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{0n}}, T.V{3n}}},
    [T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}],
    [Y1.dot(g, held),
     Y1.bud(g, ps, h, v),
     Y1.iw(g, i),
     Y1.bud(g, ps, h, w)],
    (sent, Unit{}), {==})
    case None{}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.V{1n}}},
    [T.Claim{T.V{0n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.K{0n}}}}],
    [Y1.cw(g, G.Stock{G.more_at(held, i), take, turn, Nil{}, count, True{}}),
     Y1.bud(g, ps, h, w),
     Y1.iw(g, i),
     Y1.dot(g, held)],
    (Y1.stock_add_ok(g, i, held, take, turn, Nil{}, count, True{}), Unit{}), {==})

def phase_sent_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, x: G.Taken, +count: Nat, +turn: Nat, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: G.Work, +b: Nat, +ok: TakenOk(g, x, b)) ->
    Y2.Moves(g, ps, h, G.phase_sent(x, count, turn, ps, t, me, to, dir, w), Nat.add(b, Y1.bud(g, ps, h, w))):
  match x:
    case G.Taken{item, +held, +take}:
      match item:
        case None{}:
          T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.Plus{T.V{2n}, T.V{1n}}},
    [T.Claim{T.V{0n}, T.V{2n}}],
    [Y1.dot(g, held),
     Y1.bud(g, ps, h, w),
     b],
    (ok, Unit{}), {==})
        case Some{+i}:
          Y2.moves_le(g, ps, h, G.phase_back(G.give(ps, t, Some{to}, dir, B.linked(me), i, w), i, held, take, turn, count, w),
            Nat.add(Nat.add(Y1.iw(g, i), Y1.dot(g, held)), Y1.bud(g, ps, h, w)), Nat.add(b, Y1.bud(g, ps, h, w)),
            phase_back_ok(g, ps, h, G.give(ps, t, Some{to}, dir, B.linked(me), i, w), i, held, take, turn, count, w,
              Y2.give_ok(g, ps, h, t, Some{to}, dir, B.linked(me), i, w)),
            A.add_le_add_r(Nat.add(Y1.iw(g, i), Y1.dot(g, held)), b, Y1.bud(g, ps, h, w), ok))

def phase_go_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, now: Bool, +count: Nat, +take: Nat, +held: +List<Nat>, +turn: Nat, +t: B.Tick, +me: Nat, +to: Nat,
  +dir: Game.Rot, +w: G.Work) ->
    Y2.Moves(g, ps, h, G.phase_go(now, count, take, held, turn, ps, t, me, to, dir, w), Nat.add(Y1.dot(g, held), Y1.bud(g, ps, h, w))):
  match now:
    case False{}:
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.V{1n}}, T.Plus{T.V{0n}, T.V{1n}}},
    [],
    [Y1.dot(g, held),
     Y1.bud(g, ps, h, w)],
    Unit{}, {==})
    case True{}:
      phase_sent_ok(g, ps, h, G.take_next(take, held), Nat.sub(count, 2n), turn, t, me, to, dir, w, Y1.dot(g, held),
        take3_ok(g, take, held))

def add_right(+i: Nat, +a: Nat, +b: Nat, +x: Nat, +ok: T.Le(Nat.add(i, a), b)) -> T.Le(Nat.add(i, Nat.add(a, x)), Nat.add(b, x)):
  T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.V{3n}}}, T.Plus{T.V{2n}, T.V{3n}}},
    [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}],
    [i,
     a,
     b,
     x],
    (ok, Unit{}), {==})

# What an end without a link offers it holds.
def same_or(b: Bool, +x: Nat, +r: +List<Nat>, +k: Nat, +i: Nat, some: M.Yes(Nat.is_lt(0n, x)), e: {Nat.is_eq(k, i) == b : Bool}, h: M.Yes(b || Y2.isin(G.held_items(r, 1n+k), i)),
  next: M.Yes(Y2.isin(G.held_items(r, 1n+k), i)) -> There(r, 1n+k, i)) -> There(x <> r, k, i):
  match b:
    case True{}:
      (0n, (M.nat_sound(k, i, e), some))
    case False{}:
      there_on(x, r, k, i, next(h))

def item_if_ok(yes: Bool, +x: Nat, +r: +List<Nat>, +k: Nat, +i: Nat, some: {Nat.is_lt(0n, x) == yes : Bool}, h: M.Yes(Y2.isin(G.item_if(yes, k, G.held_items(r, 1n+k)), i)),
  next: M.Yes(Y2.isin(G.held_items(r, 1n+k), i)) -> There(r, 1n+k, i)) -> There(x <> r, k, i):
  match yes:
    case True{}:
      same_or(Nat.is_eq(k, i), x, r, k, i, some, {==}, h, next)
    case False{}:
      there_on(x, r, k, i, next(h))

def items_there(held: +List<Nat>, +k: Nat, +i: Nat, e: M.Yes(Y2.isin(G.held_items(held, k), i))) -> There(held, k, i):
  match held:
    case Nil{}:
      Empty.absurd(There(Nil{}, k, i), M.clash(e))
    case Con{+x, +r}:
      item_if_ok(B.has(x), x, r, k, i, {==}, e, a => items_there(r, 1n+k, i, a))

def stock_less_ok(+g: Y1.Side, +item: Nat, +held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, -open: B.Sides,
  e: M.Yes(Y2.offers(G.Offer{G.held_items(held, 0n), open, None{} }, item))) ->
    T.Le(Nat.add(Y1.iw(g, item), Y1.cw(g, G.stock_less(item, held, take, turn, buffer, count))), Nat.add(Y1.dot(g, held), Y1.pw(g, buffer))):
  Y1.out_ok(g, held, item, Y1.pw(g, buffer), there_now(held, item, items_there(held, 0n, item, e)))

def out_go_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, got: Maybe<&2, G.Sent>, +held: +List<Nat>, +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat,
  -open: B.Sides, +w: G.Work, ok: Y2.SentOk(g, ps, h, G.Offer{G.held_items(held, 0n), open, None{}}, got, Y1.bud(g, ps, h, w))) ->
    Y2.Moves(g, ps, h, G.out_go(got, held, take, turn, buffer, count, w),
      Nat.add(Nat.add(Y1.dot(g, held), Y1.pw(g, buffer)), Y1.bud(g, ps, h, w))):
  match got:
    case None{}:
      A.le_refl(Nat.add(Nat.add(Y1.dot(g, held), Y1.pw(g, buffer)), Y1.bud(g, ps, h, w)))
    case Some{G.Sent{+k, +item, +v}}:
      (+a, +b) = ok
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}},
    [T.Claim{T.Plus{T.V{4n}, T.V{0n}}, T.V{2n}},
     T.Claim{T.V{1n}, T.Plus{T.V{4n}, T.V{3n}}}],
    [Y1.cw(g, G.stock_less(item, held, take, k, buffer, count)),
     Y1.bud(g, ps, h, v),
     Nat.add(Y1.dot(g, held), Y1.pw(g, buffer)),
     Y1.bud(g, ps, h, w),
     Y1.iw(g, item)],
    (stock_less_ok(g, item, held, take, k, buffer, count, open, a), (b, Unit{})), {==})

def span_ok(+g: Y1.Side, +ps: +List<G.Part>, +h: Maybe<&2, Nat>, to: Maybe<&2, B.Way>, phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +held: +List<Nat>,
  +take: Nat, +turn: Nat, +buffer: +List<G.Parcel>, +count: Nat, +had: Bool, +t: B.Tick, +me: Nat, +w: G.Work) ->
    Y2.Moves(g, ps, h, G.span(to, phase, powered, open, near, held, take, turn, buffer, count, had, ps, t, me, w),
      Nat.add(Nat.add(Y1.dot(g, held), Y1.pw(g, buffer)), Y1.bud(g, ps, h, w))):
  match to:
    case None{}:
      +o = {G.Offer{G.held_items(held, 0n), open, None{}} : G.Offer}
      +x = {G.scan(near, turn, ps, G.cells_of(w), B.plain(me), o) : Maybe<&2, G.Found>}
      out_go_ok(g, ps, h, G.emit(x, ps, t, B.plain(me), w), held, take, turn, buffer, count, open, w,
        Y2.emit_ok(g, ps, h, o, x, t, B.plain(me), w, Y2.scan_ok(near, turn, ps, G.cells_of(w), B.plain(me), o)))
    case Some{B.Way{+k, +d}}:
      match phase:
        case False{}:
          Y2.moves_le(g, ps, h, G.bridge(G.room_take(Nat.is_lt(G.qlen(buffer), 14n), take, held), G.older(buffer, 74n), turn, ps, t, me, k, d, w),
            Nat.add(Nat.add(Y1.dot(g, held), Y1.pw(g, G.older(buffer, 74n))), Y1.bud(g, ps, h, w)),
            Nat.add(Nat.add(Y1.dot(g, held), Y1.pw(g, buffer)), Y1.bud(g, ps, h, w)),
            bridge_ok(g, ps, h, G.room_take(Nat.is_lt(G.qlen(buffer), 14n), take, held), G.older(buffer, 74n), turn, t, me, k, d, w,
              Y1.dot(g, held), room_take_ok(g, Nat.is_lt(G.qlen(buffer), 14n), take, held)),
            T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.Plus{T.Plus{T.V{0n}, T.V{3n}}, T.V{2n}}},
    [T.Claim{T.V{1n}, T.V{3n}}],
    [Y1.dot(g, held),
     Y1.pw(g, G.older(buffer, 74n)),
     Y1.bud(g, ps, h, w),
     Y1.pw(g, buffer)],
    (older_ok(g, buffer, 74n), Unit{}), {==}))
        case True{}:
          +n = {Nat.add(count, M.ones(B.warm_of(t) && (powered && had))) : Nat}
          Y2.moves_le(g, ps, h, G.phase_go(Nat.is_le(2n, n), n, take, held, turn, ps, t, me, k, d, w),
            Nat.add(Y1.dot(g, held), Y1.bud(g, ps, h, w)), Nat.add(Nat.add(Y1.dot(g, held), Y1.pw(g, buffer)), Y1.bud(g, ps, h, w)),
            phase_go_ok(g, ps, h, Nat.is_le(2n, n), n, take, held, turn, t, me, k, d, w),
            T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.V{1n}}},
    [],
    [Y1.dot(g, held),
     Y1.bud(g, ps, h, w),
     Y1.pw(g, buffer)],
    Unit{}, {==}))
