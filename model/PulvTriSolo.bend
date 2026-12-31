import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PulvClock.bend as C
import ./PulvManyCook.bend as Co
import ./PulvManyPair.bend as Pa
import ./Timing.bend as T

# The turn of a pulverizer that never keeps a sand: whenever a craft ends, the block
# beside it takes the sand. Written by explore/pulver/proof/pre.py from triSolo.src, on the
# laws of PulvManyCook (claude/bend2-pulver2).
#
# w: ticks in which its craft surely doesn't end. mk: 1 if a craft ended.

def oven(+a: Nat, +p: U32, +turn: Nat) -> G.Cell:
  Co.oven(Pa.Free{True{}}, a, p, turn)

# The sand leaves only if the craft could end.
def Left(gone: Bool, +w: Nat, +mk: Nat, +w2: Nat) -> Data:
  match gone:
    case True{}:
      M.Both({w == 0n : Nat}, M.Both({mk == 1n : Nat}, {w2 == 39n : Nat}))
    case False{}:
      M.Both({mk == 0n : Nat}, T.Le(w, Nat.add(w2, 1n)))

def Cooked(+t: M.Timing, +tk: B.Tick, +parts: +List<G.Part>, +me: Nat, +near: +List<B.Way>, +w0: G.Work, +v0: G.Work, +a: Nat, +w: Nat, +had: Nat, +made: Nat, +p: U32, +r: G.Moved) -> Type:
  &j:Nat -> &gone:Bool -> &a2:Nat -> &p2:U32 -> &w2:Nat -> &left2:Nat -> &y:Nat -> &mk:Nat ->
    {r == G.Moved{oven(a2, p2, j), Co.after(gone, w0, v0)} : G.Moved} & M.Both(Left(gone, w, mk, w2),
      M.Both(C.Wound(t, left2, w2, p2), M.Both(Co.Tally(t, Nat.add(y, had), left2, Nat.add(mk, made)), M.Both(Co.Pace(t, y, p, p2), Co.Did(y, mk, B.warm_of(tk), a, w, a2, w2)))))

# Nothing is kept, so the timer does nothing.
def none(+t: M.Timing, +tk: B.Tick, +parts: +List<G.Part>, +me: Nat, +near: +List<B.Way>, +w0: G.Work, +v0: G.Work, +a: Nat, +p: U32, +turn: Nat, +w: G.Work) -> {G.dump(B.fire_of(tk), parts, tk, me, near, G.Moved{oven(a, p, turn), w}) == G.Moved{oven(a, p, turn), w} : G.Moved}:
  Co.dump_none(B.fire_of(tk), t, tk, parts, me, near, w0, v0, True{}, True{}, a, p, turn, w)

def rests(+t: M.Timing, +tk: B.Tick, +parts: +List<G.Part>, +me: Nat, +near: +List<B.Way>, +w0: G.Work, +v0: G.Work, +a: Nat, +w: Nat, +had: Nat, +made: Nat, +p: U32, +turn: Nat, +left: Nat, +rest: Co.Rested(B.warm_of(tk), a), +wound: C.Wound(t, left, w, p), +tal: Co.Tally(t, had, left, made)) -> Cooked(t, tk, parts, me, near, w0, v0, a, w, had, made, p, G.dump(B.fire_of(tk), parts, tk, me, near, G.Moved{oven(a, p, turn), w0})):
  (turn, (False{}, (a, (p, (w, (left, (0n, (0n, (none(t, tk, parts, me, near, w0, v0, a, p, turn, w0), (({==}, T.lin(T.Claim{T.V{0n}, T.Plus{T.V{0n}, T.K{1n}}}, [], [w], Unit{}, {==})), (wound, (tal, (Unit{}, ({==}, ({==}, rest)))))))))))))))

def goes_on(left: Nat, +t: M.Timing, +tk: B.Tick, +parts: +List<G.Part>, +me: Nat, +near: +List<B.Way>, +w0: G.Work, +v0: G.Work, +bq: Nat, +w: Nat, +had: Nat, +made: Nat, +p: U32, +turn: Nat, +on: M.Yes(U32.is_lt(C.stepped(t, p), C.full(t))), +wound: C.Wound(t, left, w, p), +warm: M.Yes(B.warm_of(tk)), +tal: Co.Tally(t, had, left, made)) -> Cooked(t, tk, parts, me, near, w0, v0, 1n+bq, w, had, made, p, G.dump(B.fire_of(tk), parts, tk, me, near, G.Moved{oven(1n+bq, C.cut(C.stepped(t, p)), turn), w0})):
  match left:
    case 0n:
      Empty.absurd(Cooked(t, tk, parts, me, near, w0, v0, 1n+bq, w, had, made, p, G.dump(B.fire_of(tk), parts, tk, me, near, G.Moved{oven(1n+bq, C.cut(C.stepped(t, p)), turn), w0})), M.clash(Co.some_left(0n, t, w, p, wound)))
    case 1n++c:
      (turn, (False{}, (1n+bq, (C.cut(C.stepped(t, p)), (A.pred(w), (c, (1n, (0n, (none(t, tk, parts, me, near, w0, v0, 1n+bq, C.cut(C.stepped(t, p)), turn, w0), (({==}, Pa.down(w)), (T.second(T.Le(1n, c), C.Wound(t, c, A.pred(w), C.cut(C.stepped(t, p))), C.wound_on(t, c, w, p, wound, on)),
        (Co.tally_work(t, had, c, made, tal), (Co.paced_at(t, p, True{}, on), Co.did_step(bq, w, B.warm_of(tk), warm))))))))))))))

def craft_out(+t: M.Timing, +tk: B.Tick, +parts: +List<G.Part>, +me: Nat, +near: +List<B.Way>, +w0: G.Work, +v0: G.Work, +bq: Nat, +had: Nat, +made: Nat, +p: U32, +turn: Nat, +left: Nat, +ends: M.No(U32.is_lt(C.stepped(t, p), C.full(t))), +wound: C.Wound(t, left, 0n, p), +warm: M.Yes(B.warm_of(tk)), +tal: Co.Tally(t, had, left, made), ask: Co.Sends(True{}, v0, G.unload(parts, tk, me, near, turn, G.only(0n, None{}), w0))) ->
    Cooked(t, tk, parts, me, near, w0, v0, 1n+bq, 0n, had, made, p, G.dump(B.fire_of(tk), parts, tk, me, near, G.crafted(G.unload(parts, tk, me, near, turn, G.only(0n, None{}), w0), Rs.pulverizer(), [0n, bq], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, w0))):
  (+j, e) = ask
  %Equal.sym(Maybe<&2, G.Sent>, G.unload(parts, tk, me, near, turn, G.only(0n, None{}), w0), Some{G.Sent{j, 0n, v0}}, e) : Cooked(t, tk, parts, me, near, w0, v0, 1n+bq, 0n, had, made, p, G.dump(B.fire_of(tk), parts, tk, me, near, G.crafted(_, Rs.pulverizer(), [0n, bq], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, w0)))
  (j, (True{}, (bq, (C.cut((C.stepped(t, p) - C.full(t) : U32)), (39n, (C.ticks(t), (1n, (1n, (none(t, tk, parts, me, near, w0, v0, bq, C.cut((C.stepped(t, p) - C.full(t) : U32)), j, v0), (({==}, ({==}, {==})), (C.wound_over(t, left, 0n, p, wound, ends),
    (Co.tally_over(t, had, left, made, Co.some_left(left, t, 0n, p, wound), tal), (Co.paced_at(t, p, False{}, ends), Co.did_over(bq, B.warm_of(tk), warm))))))))))))))

def craft_over(w: Nat, +t: M.Timing, +tk: B.Tick, +parts: +List<G.Part>, +me: Nat, +near: +List<B.Way>, +w0: G.Work, +v0: G.Work, +bq: Nat, +had: Nat, +made: Nat, +p: U32, +turn: Nat, +left: Nat, +ends: M.No(U32.is_lt(C.stepped(t, p), C.full(t))), +wound: C.Wound(t, left, w, p), +warm: M.Yes(B.warm_of(tk)), +tal: Co.Tally(t, had, left, made), exits: @h:{w == 0n : Nat} -> @+turn:Nat -> Co.Sends(True{}, v0, G.unload(parts, tk, me, near, turn, G.only(0n, None{}), w0))) ->
    Cooked(t, tk, parts, me, near, w0, v0, 1n+bq, w, had, made, p, G.dump(B.fire_of(tk), parts, tk, me, near, G.heat(False{}, Rs.pulverizer(), [0n, 1n+bq], C.stepped(t, p), C.full(t), turn, parts, tk, me, near, w0))):
  match w:
    case 1n++j:
      Empty.absurd(Cooked(t, tk, parts, me, near, w0, v0, 1n+bq, 1n+j, had, made, p, G.dump(B.fire_of(tk), parts, tk, me, near, G.heat(False{}, Rs.pulverizer(), [0n, 1n+bq], C.stepped(t, p), C.full(t), turn, parts, tk, me, near, w0))), M.clash(Equal.trans(Bool, False{}, U32.is_lt(C.stepped(t, p), C.full(t)), True{},
        Equal.sym(Bool, U32.is_lt(C.stepped(t, p), C.full(t)), False{}, ends), C.calm_on(t, left, j, p, wound))))
    case 0n:
      %Equal.sym(Nat, Nat.sub(bq, 0n), bq, Co.sub_zero(bq)) : Cooked(t, tk, parts, me, near, w0, v0, 1n+bq, 0n, had, made, p, G.dump(B.fire_of(tk), parts, tk, me, near, G.crafted(G.unload(parts, tk, me, near, turn, G.only(0n, None{}), w0), Rs.pulverizer(), [0n, _], C.cut((C.stepped(t, p) - C.full(t) : U32)), turn, w0)))
      craft_out(t, tk, parts, me, near, w0, v0, bq, had, made, p, turn, left, ends, wound, warm, tal, exits({==}, turn))

def heats(c: Bool, +t: M.Timing, +tk: B.Tick, +parts: +List<G.Part>, +me: Nat, +near: +List<B.Way>, +w0: G.Work, +v0: G.Work, +bq: Nat, +w: Nat, +had: Nat, +made: Nat, +p: U32, +turn: Nat, +left: Nat, +ec: {U32.is_lt(C.stepped(t, p), C.full(t)) == c : Bool}, +wound: C.Wound(t, left, w, p), +warm: M.Yes(B.warm_of(tk)), +tal: Co.Tally(t, had, left, made), exits: @h:{w == 0n : Nat} -> @+turn:Nat -> Co.Sends(True{}, v0, G.unload(parts, tk, me, near, turn, G.only(0n, None{}), w0))) ->
    Cooked(t, tk, parts, me, near, w0, v0, 1n+bq, w, had, made, p, G.dump(B.fire_of(tk), parts, tk, me, near, G.heat(c, Rs.pulverizer(), [0n, 1n+bq], C.stepped(t, p), C.full(t), turn, parts, tk, me, near, w0))):
  match c:
    case True{}:
      goes_on(left, t, tk, parts, me, near, w0, v0, bq, w, had, made, p, turn, ec, wound, warm, tal)
    case False{}:
      craft_over(w, t, tk, parts, me, near, w0, v0, bq, had, made, p, turn, left, ec, wound, warm, tal, exits)

def cooks(warm: Bool, a: Nat, +t: M.Timing, +tk: B.Tick, +parts: +List<G.Part>, +me: Nat, +near: +List<B.Way>, +w0: G.Work, +v0: G.Work, +w: Nat, +had: Nat, +made: Nat, +p: U32, +turn: Nat, +left: Nat, +its: {B.warm_of(tk) == warm : Bool}, +wound: C.Wound(t, left, w, p), +tal: Co.Tally(t, had, left, made), exits: @h:{w == 0n : Nat} -> @+turn:Nat -> Co.Sends(True{}, v0, G.unload(parts, tk, me, near, turn, G.only(0n, None{}), w0))) ->
    Cooked(t, tk, parts, me, near, w0, v0, a, w, had, made, p, G.dump(B.fire_of(tk), parts, tk, me, near, G.cook((warm && Co.some(a)), Rs.pulverizer(), [0n, a], p, turn, C.gain(t), C.full(t), parts, tk, me, near, w0))):
  match warm a:
    case False{} +a:
      rests(t, tk, parts, me, near, w0, v0, a, w, had, made, p, turn, left, (%Equal.sym(Bool, B.warm_of(tk), False{}, its) : Co.Rested(_, a); Unit{}), wound, tal)
    case True{} 0n:
      rests(t, tk, parts, me, near, w0, v0, 0n, w, had, made, p, turn, left, (%Equal.sym(Bool, B.warm_of(tk), True{}, its) : Co.Rested(_, 0n); {==}), wound, tal)
    case True{} 1n++bq:
      heats(U32.is_lt(C.stepped(t, p), C.full(t)), t, tk, parts, me, near, w0, v0, bq, w, had, made, p, turn, left, {==}, wound, its, tal, exits)

law solo_turn:
  for +t: M.Timing
  for +tk: B.Tick
  for +parts: +List<G.Part>
  for +me: Nat
  for +near: +List<B.Way>
  for +w0: G.Work
  for +v0: G.Work
  for +a: Nat
  for +w: Nat
  for +had: Nat
  for +made: Nat
  for +p: U32
  for +turn: Nat
  for +left: Nat
  for +wound: C.Wound(t, left, w, p)
  for +tal: Co.Tally(t, had, left, made)
  for exits: @h:{w == 0n : Nat} -> @+turn:Nat -> Co.Sends(True{}, v0, G.unload(parts, tk, me, near, turn, G.only(0n, None{}), w0))
  Cooked(t, tk, parts, me, near, w0, v0, a, w, had, made, p, G.update(Some{G.Oven{True{}, True{}, C.gain(t), C.full(t), near}}, oven(a, p, turn), parts, tk, me, w0))

def solo_turn(t, tk, parts, me, near, w0, v0, a, w, had, made, p, turn, left, wound, tal, exits):
  +warm = {B.warm_of(tk) : Bool}
  %Equal.sym(Bool, ((True{} && ((Bool.not(True{}) || warm) && G.has_room(Rs.pulverizer(), 0n))) && G.affords([0n, a], [0n, 1n])), (warm && Co.some(a)), Co.ready_is(warm, Pa.Free{True{}}, a)) : Cooked(t, tk, parts, me, near, w0, v0, a, w, had, made, p, G.dump(B.fire_of(tk), parts, tk, me, near, G.cook(_, Rs.pulverizer(), [0n, a], p, turn, C.gain(t), C.full(t), parts, tk, me, near, w0)))
  cooks(B.warm_of(tk), a, t, tk, parts, me, near, w0, v0, w, had, made, p, turn, left, {==}, wound, tal, exits)
