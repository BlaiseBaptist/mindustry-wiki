import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PulvClock.bend as C
import ./PulvManyPair.bend as Pa
import ./Timing.bend as T

# The turn of a pulverizer that shares a plain conveyor with another one, in any
# print: idle, at work, or at the end of a craft, with or without a sand it
# kept. Written by explore/pulver/many/proof/pre.py from ManyCook.src.
#
# Nothing is said here about where the pulverizer stands. The print has to show
# (Exits) that a sand it offers goes one way, whatever neighbour is asked first,
# or that nobody takes it (go: whether it goes; v0: the work after it went).


def oven(s: Pa.Kept, +a: Nat, +p: U32, +turn: Nat) -> G.Cell:
  G.Craft{Rs.pulverizer(), [Pa.mine(s), a], p, turn}

def Sends(go: Bool, +v0: G.Work, +x: Maybe<&2, G.Sent>) -> Type:
  match go:
    case True{}:
      &j:Nat -> {x == Some{G.Sent{j, 0n, v0}} : Maybe<&2, G.Sent>}
    case False{}:
      {x == None{} : Maybe<&2, G.Sent>}

def Exits(+t: M.Timing, +tk: B.Tick, +parts: +List<G.Part>, +me: Nat, +near: +List<B.Way>, +w0: G.Work, +v0: G.Work, +go: Bool) -> Type:
  @+turn:Nat -> Sends(go, v0, G.unload(parts, tk, me, near, turn, G.only(0n, None{}), w0))

# If the sand goes, the entry is shut for up to 12 visits more. If not, it is shut now.
def Gate(go: Bool, +q: Nat, +tq: Nat) -> Data:
  match go:
    case True{}:
      T.Le(tq, Nat.add(q, 12n))
    case False{}:
      T.Le(1n, q)

# z is 0 in a tick with an offer from the store.
def Beat(fire: Bool, +z: Nat) -> Data:
  match fire:
    case True{}:
      {z == 0n : Nat}
    case False{}:
      T.Le(1n, z)

def after(gone: Bool, +w0: G.Work, +v0: G.Work) -> G.Work:
  match gone:
    case True{}:
      v0
    case False{}:
      w0

def shut_for(gone: Bool, +q: Nat, +tq: Nat) -> Nat:
  match gone:
    case True{}:
      tq
    case False{}:
      q

def may(gone: Bool, go: Bool) -> Data:
  match gone:
    case True{}:
      M.Yes(go)
    case False{}:
      Unit

# ---- The offer from the store ----

def Dumped(+t: M.Timing, +tk: B.Tick, +parts: +List<G.Part>, +me: Nat, +near: +List<B.Way>, +w0: G.Work, +v0: G.Work, +go: Bool, +x: Nat, +q: Nat, +tq: Nat, +h: Nat, +b: Nat, +z: Nat, +s: Pa.Kept, +a: Nat, +p: U32, +v: Nat, +r: G.Moved) -> Type:
  &s2:Pa.Kept -> &j:Nat -> &gone:Bool -> {r == G.Moved{oven(s2, a, p, j), after(gone, w0, v0)} : G.Moved} &
    M.Both(may(gone, go), M.Both({Nat.add(Pa.mine(s2), M.ones(gone)) == Pa.mine(s) : Nat}, M.Both({Pa.mine(Pa.flip(s2)) == Pa.mine(Pa.flip(s)) : Nat}, Pa.Duo(s2, v, x, shut_for(gone, q, tq), 0n, h, b, z))))

def dump_off(+t: M.Timing, +tk: B.Tick, +parts: +List<G.Part>, +me: Nat, +near: +List<B.Way>, +w0: G.Work, +v0: G.Work, +go: Bool, +s: Pa.Kept, +a: Nat, +p: U32, +turn: Nat) -> {G.dump(False{}, parts, tk, me, near, G.Moved{oven(s, a, p, turn), w0}) == G.Moved{oven(s, a, p, turn), w0} : G.Moved}:
  {==}

def dump_ask(+t: M.Timing, +tk: B.Tick, +parts: +List<G.Part>, +me: Nat, +near: +List<B.Way>, +w0: G.Work, +v0: G.Work, +go: Bool, +x: Nat, +q: Nat, +tq: Nat, +h: Nat, +b: Nat, +z: Nat, +r: Nat, +soon: Bool, +a: Nat, +p: U32, +turn: Nat, +w: Nat, +v: Nat, +le: T.Le(w, Nat.add(v, 1n)), ask: Sends(go, v0, G.unload(parts, tk, me, near, turn, G.only(0n, None{}), w0)), gate: Gate(go, q, tq), d: Pa.Duo(Pa.Mine{r, soon}, w, x, q, 1n, h, b, z)) ->
    Dumped(t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, Pa.Mine{r, soon}, a, p, v, G.dumped(G.unload(parts, tk, me, near, turn, G.only(0n, None{}), w0), Rs.pulverizer(), [1n, a], p, turn, w0)):
  match go:
    case True{}:
      (+j, e) = ask
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(parts, tk, me, near, turn, G.only(0n, None{}), w0), Some{G.Sent{j, 0n, v0}}, e) : Dumped(t, tk, parts, me, near, w0, v0, True{}, x, q, tq, h, b, z, Pa.Mine{r, soon}, a, p, v, G.dumped(_, Rs.pulverizer(), [1n, a], p, turn, w0))
      (Pa.Free{True{}}, (j, (True{}, ({==}, ({==}, ({==}, ({==}, Pa.pair_offer(r, soon, w, v, x, q, h, b, z, le, tq, gate, d))))))))
    case False{}:
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(parts, tk, me, near, turn, G.only(0n, None{}), w0), None{}, ask) : Dumped(t, tk, parts, me, near, w0, v0, False{}, x, q, tq, h, b, z, Pa.Mine{r, soon}, a, p, v, G.dumped(_, Rs.pulverizer(), [1n, a], p, turn, w0))
      (Pa.Mine{r, soon}, (turn, (False{}, ({==}, (Unit{}, ({==}, ({==}, Pa.pair_refused(r, soon, w, v, x, q, h, b, z, le, gate, d))))))))

def dump_turn(fire: Bool, s: Pa.Kept, +t: M.Timing, +tk: B.Tick, +parts: +List<G.Part>, +me: Nat, +near: +List<B.Way>, +w0: G.Work, +v0: G.Work, +go: Bool, +x: Nat, +q: Nat, +tq: Nat, +h: Nat, +b: Nat, +z: Nat, +a: Nat, +p: U32, +turn: Nat, +w: Nat, +v: Nat, +le: T.Le(w, Nat.add(v, 1n)), +beat: Beat(fire, z), exits: Exits(t, tk, parts, me, near, w0, v0, go), gate: Gate(go, q, tq), d: Pa.Duo(s, w, x, q, 1n, h, b, z)) ->
    Dumped(t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, s, a, p, v, G.dump(fire, parts, tk, me, near, G.Moved{oven(s, a, p, turn), w0})):
  match fire s:
    case False{} +s:
      (s, (turn, (False{}, ({==}, (Unit{}, (A.add_zero(Pa.mine(s)), ({==}, Pa.pair_past(s, w, v, x, q, h, b, z, le, beat, d))))))))
    case True{} Pa.Free{+m}:
      (Pa.Free{m}, (turn, (False{}, ({==}, (Unit{}, ({==}, ({==}, Pa.pair_none(Pa.Free{m}, w, v, x, q, h, b, z, le, {==}, d))))))))
    case True{} Pa.Yours{+r, +soon}:
      (Pa.Yours{r, soon}, (turn, (False{}, ({==}, (Unit{}, ({==}, ({==}, Pa.pair_none(Pa.Yours{r, soon}, w, v, x, q, h, b, z, le, {==}, d))))))))
    case True{} Pa.Mine{+r, +soon}:
      dump_ask(t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, r, soon, a, p, turn, w, v, le, exits(turn), gate, d)

# ---- What a turn does ----

# The progress of a full tick of work, as the law counts it.
def turned(+t: M.Timing, +p: U32) -> U32:
  C.cut(M.pick(U32.is_lt(C.stepped(t, p), C.full(t)), C.stepped(t, p), (C.stepped(t, p) - C.full(t) : U32)))

# y: 1 if this was a tick of work.
def Pace(+t: M.Timing, y: Nat, +p0: U32, +p: U32) -> Data:
  match y:
    case 0n:
      Unit
    case 1n:
      {p == turned(t, p0) : U32}
    case 2n+c:
      M.Yes(False{})

# Under Nominal timing: got ticks of work, left to go for this craft at most, made so far.
def Tally(t: M.Timing, +got: Nat, +left: Nat, +made: Nat) -> Data:
  match t:
    case M.Float{}:
      Unit
    case M.Nominal{}:
      T.Le(Nat.add(got, left), Nat.add(40n, Nat.mul(40n, made)))

def Rested(warm: Bool, +a: Nat) -> Data:
  match warm:
    case True{}:
      {a == 0n : Nat}
    case False{}:
      Unit

# mk: 1 if the craft ended in this tick.
def Ending(mk: Nat, +w: Nat, +w2: Nat) -> Data:
  match mk:
    case 0n:
      {w2 == A.pred(w) : Nat}
    case 1n+c:
      {w2 == 39n : Nat}

# a scrap and a craft that doesn't end for w ticks before, a2 and w2 after.
def Did(y: Nat, +mk: Nat, +warm: Bool, +a: Nat, +w: Nat, +a2: Nat, +w2: Nat) -> Data:
  match y:
    case 0n:
      M.Both({a2 == a : Nat}, M.Both({w2 == w : Nat}, Rested(warm, a)))
    case 1n:
      M.Both(M.Yes(warm), M.Both(T.Le(Nat.add(Nat.mul(40n, a), w), Nat.add(Nat.add(Nat.mul(40n, a2), w2), 1n)), M.Both(T.Le(39n, Nat.add(Nat.mul(40n, a2), w2)), M.Both(T.Le(a2, a), Ending(mk, w, w2)))))
    case 2n+c:
      M.Yes(False{})

# mk: 1 if a craft ended.
def Turned(+t: M.Timing, +tk: B.Tick, +parts: +List<G.Part>, +me: Nat, +near: +List<B.Way>, +w0: G.Work, +v0: G.Work, +go: Bool, +x: Nat, +q: Nat, +tq: Nat, +h: Nat, +b: Nat, +z: Nat, +s: Pa.Kept, +a: Nat, +w: Nat, +had: Nat, +made: Nat, +p: U32, +r: G.Moved) -> Type:
  &s2:Pa.Kept -> &j:Nat -> &gone:Bool -> &a2:Nat -> &p2:U32 -> &w2:Nat -> &left2:Nat -> &y:Nat -> &mk:Nat ->
    {r == G.Moved{oven(s2, a2, p2, j), after(gone, w0, v0)} : G.Moved} & M.Both(may(gone, go), M.Both({Nat.add(Pa.mine(s2), M.ones(gone)) == Nat.add(Pa.mine(s), mk) : Nat}, M.Both({Pa.mine(Pa.flip(s2)) == Pa.mine(Pa.flip(s)) : Nat},
      M.Both(Pa.Duo(s2, w2, x, shut_for(gone, q, tq), 0n, h, b, z), M.Both(C.Wound(t, left2, w2, p2), M.Both(Tally(t, Nat.add(y, had), left2, Nat.add(mk, made)), M.Both(Pace(t, y, p, p2), Did(y, mk, B.warm_of(tk), a, w, a2, w2))))))))

# A turn in which no craft ends: what is left is the offer from the store.
def calmly(+t: M.Timing, +tk: B.Tick, +parts: +List<G.Part>, +me: Nat, +near: +List<B.Way>, +w0: G.Work, +v0: G.Work, +go: Bool, +x: Nat, +q: Nat, +tq: Nat, +h: Nat, +b: Nat, +z: Nat, +s: Pa.Kept, +a: Nat, +w: Nat, +had: Nat, +made: Nat, +p: U32, +p2: U32, +w2: Nat, +left2: Nat, +y: Nat, +r: G.Moved, dp: Dumped(t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, s, a, p2, w2, r),
  +wound: C.Wound(t, left2, w2, p2), +tal: Tally(t, Nat.add(y, had), left2, made), +pace: Pace(t, y, p, p2), +did: Did(y, 0n, B.warm_of(tk), a, w, a, w2)) -> Turned(t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, s, a, w, had, made, p, r):
  (+s2, m1) = dp
  (+j, m2) = m1
  (+gone, m3) = m2
  (e, (can, (count, (+same, duo)))) = m3
  (s2, (j, (gone, (a, (p2, (w2, (left2, (y, (0n, (e, (can, (Equal.trans(Nat, Nat.add(Pa.mine(s2), M.ones(gone)), Pa.mine(s), Nat.add(Pa.mine(s), 0n), count, Equal.sym(Nat, Nat.add(Pa.mine(s), 0n), Pa.mine(s), A.add_zero(Pa.mine(s)))),
    (same, (duo, (wound, (tal, (pace, did)))))))))))))))))


# No work: no scrap, or no power yet in the first tick.
def rests(+t: M.Timing, +tk: B.Tick, +parts: +List<G.Part>, +me: Nat, +near: +List<B.Way>, +w0: G.Work, +v0: G.Work, +go: Bool, +x: Nat, +q: Nat, +tq: Nat, +h: Nat, +b: Nat, +z: Nat, +s: Pa.Kept, +a: Nat, +w: Nat, +had: Nat, +made: Nat, +p: U32, +turn: Nat, +left: Nat, +rest: Rested(B.warm_of(tk), a), +h1: T.Le(h, 1n), +b1: T.Le(b, 1n), +beat: Beat(B.fire_of(tk), z), exits: Exits(t, tk, parts, me, near, w0, v0, go), +gate: Gate(go, q, tq), +duo: Pa.Duo(s, w, x, q, 1n, h, b, z), +wound: C.Wound(t, left, w, p), +tal: Tally(t, had, left, made)) -> Turned(t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, s, a, w, had, made, p, G.dump(B.fire_of(tk), parts, tk, me, near, G.Moved{oven(s, a, p, turn), w0})):
  calmly(t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, s, a, w, had, made, p, p, w, left, 0n, G.dump(B.fire_of(tk), parts, tk, me, near, G.Moved{oven(s, a, p, turn), w0}), dump_turn(B.fire_of(tk), s, t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, a, p, turn, w, w, T.lin(T.Claim{T.V{0n}, T.Plus{T.V{0n}, T.K{1n}}}, [], [w], Unit{}, {==}), beat, exits, gate, duo),
    wound, tal, Unit{}, ({==}, ({==}, rest)))

# ---- A craft in work ----

def tally_work(t: M.Timing, +got: Nat, +c: Nat, +made: Nat, h: Tally(t, got, 1n+c, made)) -> Tally(t, 1n+got, c, made):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{40n}, T.Times{40n, T.V{2n}}}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{40n}, T.Times{40n, T.V{2n}}}}], [got, c, made], (h, Unit{}), {==})

def tally_over(t: M.Timing, +got: Nat, +left: Nat, +made: Nat, +lf: T.Le(1n, left), h: Tally(t, got, left, made)) -> Tally(t, 1n+got, C.ticks(t), 1n+made):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.K{40n}}, T.Plus{T.K{40n}, T.Times{40n, T.Plus{T.K{1n}, T.V{1n}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.Plus{T.K{40n}, T.Times{40n, T.V{1n}}}}, T.Claim{T.K{1n}, T.V{2n}}], [got, made, left], (h, (lf, Unit{})), {==})

def did_step(+bq: Nat, +w: Nat, +warm: Bool, +on: M.Yes(warm)) -> Did(1n, 0n, warm, 1n+bq, w, 1n+bq, A.pred(w)):
  (on, (T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}, T.Plus{T.Plus{T.Times{40n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{2n}}, T.K{1n}}}, [T.Claim{T.V{1n}, T.Plus{T.V{2n}, T.K{1n}}}], [bq, w, A.pred(w)], (Pa.down(w), Unit{}), {==}), (T.lin(T.Claim{T.K{39n}, T.Plus{T.Times{40n, T.Plus{T.K{1n}, T.V{0n}}}, T.V{1n}}}, [], [bq, A.pred(w)], Unit{}, {==}), (A.le_refl(1n+bq), {==}))))

def did_over(+bq: Nat, +warm: Bool, +on: M.Yes(warm)) -> Did(1n, 1n, warm, 1n+bq, 0n, bq, 39n):
  (on, (T.lin(T.Claim{T.Plus{T.Times{40n, T.Plus{T.K{1n}, T.V{0n}}}, T.K{0n}}, T.Plus{T.Plus{T.Times{40n, T.V{0n}}, T.K{39n}}, T.K{1n}}}, [], [bq], Unit{}, {==}), (T.lin(T.Claim{T.K{39n}, T.Plus{T.Times{40n, T.V{0n}}, T.K{39n}}}, [], [bq], Unit{}, {==}), (T.lin(T.Claim{T.V{0n}, T.Plus{T.K{1n}, T.V{0n}}}, [], [bq], Unit{}, {==}), {==}))))

def paced_at(+t: M.Timing, +p: U32, +c: Bool, +ec: {U32.is_lt(C.stepped(t, p), C.full(t)) == c : Bool}) -> {C.cut(M.pick(c, C.stepped(t, p), (C.stepped(t, p) - C.full(t) : U32))) == turned(t, p) : U32}:
  %ec : {C.cut(M.pick(_, C.stepped(t, p), (C.stepped(t, p) - C.full(t) : U32))) == turned(t, p) : U32}
  {==}

# A craft that isn't done has a tick to go.
def some_left(left: Nat, +t: M.Timing, +w: Nat, +p: U32, +h: C.Wound(t, left, w, p)) -> T.Le(1n, left):
  match left:
    case 0n:
      Empty.absurd(T.Le(1n, 0n), M.clash(Equal.trans(Bool, False{}, U32.is_lt(p, C.full(t)), True{},
        Equal.sym(Bool, U32.is_lt(p, C.full(t)), False{}, C.not_under(p, C.full(t), T.below_trans(C.full(t), C.mark(t, 0n), p, C.marks_end(t), C.mark_of(t, 0n, w, p, h)), U32.is_lt(p, C.full(t)), {==})),
        C.low_of(t, 0n, w, p, h))))
    case 1n+c:
      A.zero_le(c)

def goes_on(left: Nat, +t: M.Timing, +tk: B.Tick, +parts: +List<G.Part>, +me: Nat, +near: +List<B.Way>, +w0: G.Work, +v0: G.Work, +go: Bool, +x: Nat, +q: Nat, +tq: Nat, +h: Nat, +b: Nat, +z: Nat, +s: Pa.Kept, +bq: Nat, +w: Nat, +had: Nat, +made: Nat, +p: U32, +turn: Nat, +on: M.Yes(U32.is_lt(C.stepped(t, p), C.full(t))), +wound: C.Wound(t, left, w, p), +warm: M.Yes(B.warm_of(tk)), +h1: T.Le(h, 1n), +b1: T.Le(b, 1n), +beat: Beat(B.fire_of(tk), z), exits: Exits(t, tk, parts, me, near, w0, v0, go), +gate: Gate(go, q, tq), +duo: Pa.Duo(s, w, x, q, 1n, h, b, z), +tal: Tally(t, had, left, made)) -> Turned(t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, s, 1n+bq, w, had, made, p, G.dump(B.fire_of(tk), parts, tk, me, near, G.Moved{oven(s, 1n+bq, C.cut(C.stepped(t, p)), turn), w0})):
  match left:
    case 0n:
      Empty.absurd(Turned(t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, s, 1n+bq, w, had, made, p, G.dump(B.fire_of(tk), parts, tk, me, near, G.Moved{oven(s, 1n+bq, C.cut(C.stepped(t, p)), turn), w0})), M.clash(some_left(0n, t, w, p, wound)))
    case 1n++c:
      calmly(t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, s, 1n+bq, w, had, made, p, C.cut(C.stepped(t, p)), A.pred(w), c, 1n, G.dump(B.fire_of(tk), parts, tk, me, near, G.Moved{oven(s, 1n+bq, C.cut(C.stepped(t, p)), turn), w0}), dump_turn(B.fire_of(tk), s, t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, 1n+bq, C.cut(C.stepped(t, p)), turn, w, A.pred(w), Pa.down(w), beat, exits, gate, duo),
        T.second(T.Le(1n, c), C.Wound(t, c, A.pred(w), C.cut(C.stepped(t, p))), C.wound_on(t, c, w, p, wound, on)), tally_work(t, had, c, made, tal), paced_at(t, p, True{}, on), did_step(bq, w, B.warm_of(tk), warm))

# ---- Its end ----

# The store is empty, so the timer does nothing.
def dump_none(f: Bool, +t: M.Timing, +tk: B.Tick, +parts: +List<G.Part>, +me: Nat, +near: +List<B.Way>, +w0: G.Work, +v0: G.Work, +go: Bool, +m: Bool, +a: Nat, +p: U32, +turn: Nat, +w: G.Work) ->
    {G.dump(f, parts, tk, me, near, G.Moved{oven(Pa.Free{m}, a, p, turn), w}) == G.Moved{oven(Pa.Free{m}, a, p, turn), w} : G.Moved}:
  match f:
    case True{}:
      {==}
    case False{}:
      {==}

# Nobody takes a sand now, so the timer does nothing either.
def dump_shut(f: Bool, +t: M.Timing, +tk: B.Tick, +parts: +List<G.Part>, +me: Nat, +near: +List<B.Way>, +w0: G.Work, +v0: G.Work, +go: Bool, +r: Nat, +a: Nat, +p: U32, +turn: Nat, +no: {G.unload(parts, tk, me, near, turn, G.only(0n, None{}), w0) == None{} : Maybe<&2, G.Sent>}) -> {G.dump(f, parts, tk, me, near, G.Moved{oven(Pa.Mine{r, False{}}, a, p, turn), w0}) == G.Moved{oven(Pa.Mine{r, False{}}, a, p, turn), w0} : G.Moved}:
  match f:
    case False{}:
      {==}
    case True{}:
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(parts, tk, me, near, turn, G.only(0n, None{}), w0), None{}, no) : {G.dumped(_, Rs.pulverizer(), [1n, a], p, turn, w0) == G.Moved{oven(Pa.Mine{r, False{}}, a, p, turn), w0} : G.Moved}
      {==}

def craft_out(go: Bool, +t: M.Timing, +tk: B.Tick, +parts: +List<G.Part>, +me: Nat, +near: +List<B.Way>, +w0: G.Work, +v0: G.Work, +x: Nat, +q: Nat, +tq: Nat, +h: Nat, +b: Nat, +z: Nat, +m: Bool, +bq: Nat, +had: Nat, +made: Nat, +p: U32, +turn: Nat, +left: Nat, +warm: M.Yes(B.warm_of(tk)),
  +ends: M.No(U32.is_lt(C.stepped(t, p), C.full(t))), +wound: C.Wound(t, left, 0n, p), +h1: T.Le(h, 1n), +b1: T.Le(b, 1n), ask: Sends(go, v0, G.unload(parts, tk, me, near, turn, G.only(0n, None{}), w0)), +gate: Gate(go, q, tq), +duo: Pa.Duo(Pa.Free{m}, 0n, x, q, 1n, h, b, z), +tal: Tally(t, had, left, made)) ->
    Turned(t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, Pa.Free{m}, 1n+bq, 0n, had, made, p, G.dump(B.fire_of(tk), parts, tk, me, near, G.crafted(G.unload(parts, tk, me, near, turn, G.only(0n, None{}), w0), Rs.pulverizer(), [0n, bq], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, w0))):
  match go:
    case True{}:
      (+j, e) = ask
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(parts, tk, me, near, turn, G.only(0n, None{}), w0), Some{G.Sent{j, 0n, v0}}, e) : Turned(t, tk, parts, me, near, w0, v0, True{}, x, q, tq, h, b, z, Pa.Free{m}, 1n+bq, 0n, had, made, p, G.dump(B.fire_of(tk), parts, tk, me, near, G.crafted(_, Rs.pulverizer(), [0n, bq], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, w0)))
      (Pa.Free{True{}}, (j, (True{}, (bq, (C.cut((C.stepped(t, p) - C.full(t) : U32)), (39n, (C.ticks(t), (1n, (1n, (dump_none(B.fire_of(tk), t, tk, parts, me, near, w0, v0, True{}, True{}, bq, C.cut((C.stepped(t, p) - C.full(t) : U32)), j, v0), ({==}, ({==},
        ({==}, (Pa.pair_out(m, x, q, h, b, z, tq, h1, b1, gate, duo), (C.wound_over(t, left, 0n, p, wound, ends), (tally_over(t, had, left, made, some_left(left, t, 0n, p, wound), tal),
          (paced_at(t, p, False{}, ends), did_over(bq, B.warm_of(tk), warm))))))))))))))))))
    case False{}:
      +no = {ask : {G.unload(parts, tk, me, near, turn, G.only(0n, None{}), w0) == None{} : Maybe<&2, G.Sent>}}
      %Equal.sym(Maybe<&2, G.Sent>, G.unload(parts, tk, me, near, turn, G.only(0n, None{}), w0), None{}, no) : Turned(t, tk, parts, me, near, w0, v0, False{}, x, q, tq, h, b, z, Pa.Free{m}, 1n+bq, 0n, had, made, p, G.dump(B.fire_of(tk), parts, tk, me, near, G.crafted(_, Rs.pulverizer(), [0n, bq], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, w0)))
      +r = {Pa.wait_of(b, q) : Nat}
      (Pa.Mine{r, False{}}, (turn, (False{}, (bq, (C.cut((C.stepped(t, p) - C.full(t) : U32)), (39n, (C.ticks(t), (1n, (1n, (dump_shut(B.fire_of(tk), t, tk, parts, me, near, w0, v0, False{}, r, bq, C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, no), (Unit{}, ({==},
        ({==}, (Pa.pair_keep(m, b, x, q, h, z, b1, gate, duo), (C.wound_over(t, left, 0n, p, wound, ends), (tally_over(t, had, left, made, some_left(left, t, 0n, p, wound), tal),
          (paced_at(t, p, False{}, ends), did_over(bq, B.warm_of(tk), warm))))))))))))))))))

def sub_zero(b: Nat) -> {Nat.sub(b, 0n) == b : Nat}:
  match b:
    case 0n:
      {==}
    case 1n+c:
      {==}

def is_mine(s: Pa.Kept) -> Nat:
  match s:
    case Pa.Free{m}:
      0n
    case o:
      1n

def kept_no(+r: Nat, +soon: Bool, o: Pa.Open(Pa.Mine{r, soon})) -> Empty:
  (+m, e) = o
  A.succ_zero(0n, Equal.cong(Pa.Kept, Nat, y => is_mine(y), Pa.Mine{r, soon}, Pa.Free{m}, e))

def yours_no(+r: Nat, +soon: Bool, o: Pa.Open(Pa.Yours{r, soon})) -> Empty:
  (+m, e) = o
  A.succ_zero(0n, Equal.cong(Pa.Kept, Nat, y => is_mine(y), Pa.Yours{r, soon}, Pa.Free{m}, e))

def craft_over(w: Nat, s: Pa.Kept, +t: M.Timing, +tk: B.Tick, +parts: +List<G.Part>, +me: Nat, +near: +List<B.Way>, +w0: G.Work, +v0: G.Work, +go: Bool, +x: Nat, +q: Nat, +tq: Nat, +h: Nat, +b: Nat, +z: Nat, +bq: Nat, +had: Nat, +made: Nat, +p: U32, +turn: Nat, +left: Nat, +ends: M.No(U32.is_lt(C.stepped(t, p), C.full(t))), +wound: C.Wound(t, left, w, p), +warm: M.Yes(B.warm_of(tk)), +h1: T.Le(h, 1n), +b1: T.Le(b, 1n), +beat: Beat(B.fire_of(tk), z), exits: Exits(t, tk, parts, me, near, w0, v0, go), +gate: Gate(go, q, tq), +duo: Pa.Duo(s, w, x, q, 1n, h, b, z), +tal: Tally(t, had, left, made)) ->
    Turned(t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, s, 1n+bq, w, had, made, p, G.dump(B.fire_of(tk), parts, tk, me, near, G.heat(False{}, Rs.pulverizer(), [Pa.mine(s), 1n+bq], C.stepped(t, p), C.full(t), turn, parts, tk, me, near, w0))):
  match w s:
    case 1n++j +s:
      Empty.absurd(Turned(t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, s, 1n+bq, 1n+j, had, made, p, G.dump(B.fire_of(tk), parts, tk, me, near, G.heat(False{}, Rs.pulverizer(), [Pa.mine(s), 1n+bq], C.stepped(t, p), C.full(t), turn, parts, tk, me, near, w0))), M.clash(Equal.trans(Bool, False{}, U32.is_lt(C.stepped(t, p), C.full(t)), True{},
        Equal.sym(Bool, U32.is_lt(C.stepped(t, p), C.full(t)), False{}, ends), C.calm_on(t, left, j, p, wound))))
    case 0n Pa.Free{+m}:
      %Equal.sym(Nat, Nat.sub(bq, 0n), bq, sub_zero(bq)) : Turned(t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, Pa.Free{m}, 1n+bq, 0n, had, made, p, G.dump(B.fire_of(tk), parts, tk, me, near, G.crafted(G.unload(parts, tk, me, near, turn, G.only(0n, None{}), w0), Rs.pulverizer(), [0n, _], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, w0)))
      craft_out(go, t, tk, parts, me, near, w0, v0, x, q, tq, h, b, z, m, bq, had, made, p, turn, left, warm, ends, wound, h1, b1, exits(turn), gate, duo, tal)
    case 0n Pa.Mine{+r, +soon}:
      Empty.absurd(Turned(t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, Pa.Mine{r, soon}, 1n+bq, 0n, had, made, p, G.dump(B.fire_of(tk), parts, tk, me, near, G.heat(False{}, Rs.pulverizer(), [1n, 1n+bq], C.stepped(t, p), C.full(t), turn, parts, tk, me, near, w0))), kept_no(r, soon, Pa.no_end(Pa.Mine{r, soon}, x, q, h, b, z, duo)))
    case 0n Pa.Yours{+r, +soon}:
      Empty.absurd(Turned(t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, Pa.Yours{r, soon}, 1n+bq, 0n, had, made, p, G.dump(B.fire_of(tk), parts, tk, me, near, G.heat(False{}, Rs.pulverizer(), [0n, 1n+bq], C.stepped(t, p), C.full(t), turn, parts, tk, me, near, w0))), yours_no(r, soon, Pa.no_end(Pa.Yours{r, soon}, x, q, h, b, z, duo)))

# ---- The whole turn ----

def heats(c: Bool, +t: M.Timing, +tk: B.Tick, +parts: +List<G.Part>, +me: Nat, +near: +List<B.Way>, +w0: G.Work, +v0: G.Work, +go: Bool, +x: Nat, +q: Nat, +tq: Nat, +h: Nat, +b: Nat, +z: Nat, +s: Pa.Kept, +bq: Nat, +w: Nat, +had: Nat, +made: Nat, +p: U32, +turn: Nat, +left: Nat, +ec: {U32.is_lt(C.stepped(t, p), C.full(t)) == c : Bool}, +wound: C.Wound(t, left, w, p), +warm: M.Yes(B.warm_of(tk)), +h1: T.Le(h, 1n), +b1: T.Le(b, 1n), +beat: Beat(B.fire_of(tk), z), exits: Exits(t, tk, parts, me, near, w0, v0, go), +gate: Gate(go, q, tq), +duo: Pa.Duo(s, w, x, q, 1n, h, b, z), +tal: Tally(t, had, left, made)) ->
    Turned(t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, s, 1n+bq, w, had, made, p, G.dump(B.fire_of(tk), parts, tk, me, near, G.heat(c, Rs.pulverizer(), [Pa.mine(s), 1n+bq], C.stepped(t, p), C.full(t), turn, parts, tk, me, near, w0))):
  match c:
    case True{}:
      goes_on(left, t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, s, bq, w, had, made, p, turn, ec, wound, warm, h1, b1, beat, exits, gate, duo, tal)
    case False{}:
      craft_over(w, s, t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, bq, had, made, p, turn, left, ec, wound, warm, h1, b1, beat, exits, gate, duo, tal)

def some(a: Nat) -> Bool:
  match a:
    case 0n:
      False{}
    case 1n+c:
      True{}

# With scrap there it works, but for the very first tick, when there is no power yet.
def ready_is(warm: Bool, s: Pa.Kept, a: Nat) -> {((True{} && ((Bool.not(True{}) || warm) && G.has_room(Rs.pulverizer(), Pa.mine(s)))) && G.affords([Pa.mine(s), a], [0n, 1n])) == (warm && some(a)) : Bool}:
  match warm s a:
    case False{} s a:
      {==}
    case True{} Pa.Free{m} 0n:
      {==}
    case True{} Pa.Free{m} 1n:
      {==}
    case True{} Pa.Free{m} 2n+c:
      {==}
    case True{} Pa.Mine{r, soon} 0n:
      {==}
    case True{} Pa.Mine{r, soon} 1n:
      {==}
    case True{} Pa.Mine{r, soon} 2n+c:
      {==}
    case True{} Pa.Yours{r, soon} 0n:
      {==}
    case True{} Pa.Yours{r, soon} 1n:
      {==}
    case True{} Pa.Yours{r, soon} 2n+c:
      {==}

def cooks(warm: Bool, a: Nat, +t: M.Timing, +tk: B.Tick, +parts: +List<G.Part>, +me: Nat, +near: +List<B.Way>, +w0: G.Work, +v0: G.Work, +go: Bool, +x: Nat, +q: Nat, +tq: Nat, +h: Nat, +b: Nat, +z: Nat, +s: Pa.Kept, +w: Nat, +had: Nat, +made: Nat, +p: U32, +turn: Nat, +left: Nat, +its: {B.warm_of(tk) == warm : Bool}, +h1: T.Le(h, 1n), +b1: T.Le(b, 1n), +beat: Beat(B.fire_of(tk), z), exits: Exits(t, tk, parts, me, near, w0, v0, go), +gate: Gate(go, q, tq), +duo: Pa.Duo(s, w, x, q, 1n, h, b, z), +wound: C.Wound(t, left, w, p), +tal: Tally(t, had, left, made)) ->
    Turned(t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, s, a, w, had, made, p, G.dump(B.fire_of(tk), parts, tk, me, near, G.cook((warm && some(a)), Rs.pulverizer(), [Pa.mine(s), a], p, turn, C.gain(t), C.full(t), parts, tk, me, near, w0))):
  match warm a:
    case False{} +a:
      rests(t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, s, a, w, had, made, p, turn, left, (%Equal.sym(Bool, B.warm_of(tk), False{}, its) : Rested(_, a); Unit{}), h1, b1, beat, exits, gate, duo, wound, tal)
    case True{} 0n:
      rests(t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, s, 0n, w, had, made, p, turn, left, (%Equal.sym(Bool, B.warm_of(tk), True{}, its) : Rested(_, 0n); {==}), h1, b1, beat, exits, gate, duo, wound, tal)
    case True{} 1n++bq:
      heats(U32.is_lt(C.stepped(t, p), C.full(t)), t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, s, bq, w, had, made, p, turn, left, {==}, wound, its, h1, b1, beat, exits, gate, duo, tal)

# What happens to the pulverizer's block when it has its turn. After that it goes to its place in the print (GenBlocks.settle).
law pulverizer_turn:
  for +t: M.Timing
  for +tk: B.Tick
  for +parts: +List<G.Part>
  for +me: Nat
  for +near: +List<B.Way>
  for +w0: G.Work
  for +v0: G.Work
  for +go: Bool
  for +x: Nat
  for +q: Nat
  for +tq: Nat
  for +h: Nat
  for +b: Nat
  for +z: Nat
  for +s: Pa.Kept
  for +a: Nat
  for +w: Nat
  for +had: Nat
  for +made: Nat
  for +p: U32
  for +turn: Nat
  for +left: Nat
  for +h1: T.Le(h, 1n)
  for +b1: T.Le(b, 1n)
  for +beat: Beat(B.fire_of(tk), z)
  for exits: Exits(t, tk, parts, me, near, w0, v0, go)
  for +gate: Gate(go, q, tq)
  for +duo: Pa.Duo(s, w, x, q, 1n, h, b, z)
  for +wound: C.Wound(t, left, w, p)
  for +tal: Tally(t, had, left, made)
  Turned(t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, s, a, w, had, made, p, G.update(Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), near}}, oven(s, a, p, turn), parts, tk, me, w0))

def pulverizer_turn(t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, s, a, w, had, made, p, turn, left, h1, b1, beat, exits, gate, duo, wound, tal):
  +warm = {B.warm_of(tk) : Bool}
  %Equal.sym(Bool, ((True{} && ((Bool.not(True{}) || warm) && G.has_room(Rs.pulverizer(), Pa.mine(s)))) && G.affords([Pa.mine(s), a], [0n, 1n])), (warm && some(a)), ready_is(warm, s, a)) : Turned(t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, s, a, w, had, made, p, G.dump(B.fire_of(tk), parts, tk, me, near, G.cook(_, Rs.pulverizer(), [Pa.mine(s), a], p, turn, C.gain(t), C.full(t), parts, tk, me, near, w0)))
  cooks(B.warm_of(tk), a, t, tk, parts, me, near, w0, v0, go, x, q, tq, h, b, z, s, w, had, made, p, turn, left, {==}, h1, b1, beat, exits, gate, duo, wound, tal)
