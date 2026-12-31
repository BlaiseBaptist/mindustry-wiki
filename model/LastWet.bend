import Base
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Handover.bend as H
import ./Last.bend as Last
import ./LastFrame.bend as W
import ./LastSoak.bend as K
import ./Machine.bend as M
import ./Game.bend as Game

# A print that soaks (LastSoak: coal or sand is first on the belt behind an outlet) is at fault within 31 more ticks.

# From one step on, the end of that belt is 30 steps away. Without arguments, so that the kernel shares what it computes.
def arrives() -> M.Yes(W.soon(30n, 18790482, 18790482)):
  {==}

def input_raw(a: M.Item, h: M.Yes(B.is_input(a))) -> M.Yes(H.raw(a)):
  match a:
    case M.Coal{}:
      {==}
    case M.Sand{}:
      {==}
    case M.Silicon{}:
      h

def here_heads(+a: M.Item, +p: U32, +h: M.Yes(K.raw_here(a, p))) -> M.Yes(H.raw(a) && W.soon(30n, 18790482, p)):
  +e = M.u32_sound(p, 18790482, M.right(B.is_input(a), U32.is_eq(p, 18790482), h))
  M.joined(H.raw(a), W.soon(30n, 18790482, p), input_raw(a, M.left(B.is_input(a), U32.is_eq(p, 18790482), h)),
    (%Equal.sym(U32, p, 18790482, e) : M.Yes(W.soon(30n, 18790482, _))
      arrives()))

def heads_is(load: M.Load, h: M.Yes(K.raw_first(load))) -> M.Yes(W.heads(load, 30n, 18790482)):
  match load:
    case M.Empty{}:
      h
    case M.One{+a, +p}:
      here_heads(a, p, h)
    case M.Two{+a, +p, +b, +q}:
      here_heads(a, p, h)
    case M.Three{+a, +p, +b, +q, +c, +r}:
      here_heads(a, p, h)

def eye_is(c: Maybe<&2, B.Cell>, +h: M.Yes(K.raw_cell(c))) -> M.Yes(W.eye(W.Lead{30n, 18790482}, c)):
  match c:
    case None{}:
      h
    case Some{B.Belt{+load, +low, +nap}}:
      M.joined(Nat.is_eq(nap, 0n), W.heads(load, 30n, 18790482), M.left(Nat.is_eq(nap, 0n), K.raw_first(load), h), heads_is(load, M.right(Nat.is_eq(nap, 0n), K.raw_first(load), h)))
    case Some{B.Smelt{a0, a1, a2, a3, a4}}:
      h
    case Some{B.Held{a0, a1, a2, a3, a4, a5, a6}}:
      h
    case Some{B.Lanes{a0, a1, a2, a3, a4}}:
      h
    case Some{B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}}:
      h
    case Some{B.Flips{a0, a1, a2, a3}}:
      h
    case Some{B.Lift{a0, a1, a2}}:
      h
    case Some{B.Tray{a0, a1, a2, a3, a4, a5}}:
      h
    case Some{B.Still{}}:
      h

def sink_is(p: Maybe<&2, B.Part>, +h: M.Yes(K.sink_at(p))) -> {p == Some{B.Sink{}} : Maybe<&2, B.Part>}:
  match p:
    case None{}:
      Empty.absurd({None{} == Some{B.Sink{}} : Maybe<&2, B.Part>}, M.clash(h))
    case Some{B.Track{+a0, +a1, +a2, +a3, +a4}}:
      Empty.absurd({Some{B.Track{a0, a1, a2, a3, a4}} == Some{B.Sink{}} : Maybe<&2, B.Part>}, M.clash(h))
    case Some{B.Oven{+a0, +a1, +a2, +a3}}:
      Empty.absurd({Some{B.Oven{a0, a1, a2, a3}} == Some{B.Sink{}} : Maybe<&2, B.Part>}, M.clash(h))
    case Some{B.Hub{+a0}}:
      Empty.absurd({Some{B.Hub{a0}} == Some{B.Sink{}} : Maybe<&2, B.Part>}, M.clash(h))
    case Some{B.Cross{+a0}}:
      Empty.absurd({Some{B.Cross{a0}} == Some{B.Sink{}} : Maybe<&2, B.Part>}, M.clash(h))
    case Some{B.Span{+a0, +a1, +a2, +a3, +a4}}:
      Empty.absurd({Some{B.Span{a0, a1, a2, a3, a4}} == Some{B.Sink{}} : Maybe<&2, B.Part>}, M.clash(h))
    case Some{B.Gate{+a0, +a1, +a2}}:
      Empty.absurd({Some{B.Gate{a0, a1, a2}} == Some{B.Sink{}} : Maybe<&2, B.Part>}, M.clash(h))
    case Some{B.Lifter{+a0, +a1, +a2}}:
      Empty.absurd({Some{B.Lifter{a0, a1, a2}} == Some{B.Sink{}} : Maybe<&2, B.Part>}, M.clash(h))
    case Some{B.Stack{+a0, +a1, +a2}}:
      Empty.absurd({Some{B.Stack{a0, a1, a2}} == Some{B.Sink{}} : Maybe<&2, B.Part>}, M.clash(h))
    case Some{B.Sink{}}:
      {==}
    case Some{B.Fixed{}}:
      Empty.absurd({Some{B.Fixed{}} == Some{B.Sink{}} : Maybe<&2, B.Part>}, M.clash(h))

def belt_faults(part: Maybe<&2, B.Part>, +o: Nat, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +s: B.State, +ep: {List.get(&2, B.Part, parts, o) == part : Maybe<&2, B.Part>},
    +h: M.Yes(K.last_belt(part, parts)), +b: M.Yes(Last.badly(30n, 18790482, o, B.Live{B.Plant{parts, feeds}, s}))) -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, 31n, B.Live{B.Plant{parts, feeds}, s}))):
  match part:
    case Some{B.Track{+speed, +armored, +rot, Some{+v}, False{}}}:
      +e = M.u32_sound(speed, 18790482, M.left(U32.is_eq(speed, 18790482), K.sink_at(B.part_at(parts, Some{v})), h))
      +f = sink_is(B.part_at(parts, Some{v}), M.right(U32.is_eq(speed, 18790482), K.sink_at(B.part_at(parts, Some{v})), h))
      Last.bad_faults(0n, 30n, parts, o, v, 18790482, armored, rot,
        (%e : {List.get(&2, B.Part, parts, o) == Some{B.Track{_, armored, rot, Some{v}, False{}}} : Maybe<&2, B.Part>}
          ep), f, feeds, s, b)
    case Some{B.Track{+speed, +armored, +rot, None{}, False{}}}:
      Empty.absurd(M.Yes(Last.faulted(C.run(~B.Live, ~B.step, 31n, B.Live{B.Plant{parts, feeds}, s}))), M.clash(M.right(U32.is_eq(speed, 18790482), False{}, h)))
    case Some{B.Track{+speed, +armored, +rot, +front, True{}}}:
      Empty.absurd(M.Yes(Last.faulted(C.run(~B.Live, ~B.step, 31n, B.Live{B.Plant{parts, feeds}, s}))), M.clash(M.right(U32.is_eq(speed, 18790482), False{}, h)))
    case None{}:
      Empty.absurd(M.Yes(Last.faulted(C.run(~B.Live, ~B.step, 31n, B.Live{B.Plant{parts, feeds}, s}))), M.clash(h))
    case Some{B.Oven{a0, a1, a2, a3}}:
      Empty.absurd(M.Yes(Last.faulted(C.run(~B.Live, ~B.step, 31n, B.Live{B.Plant{parts, feeds}, s}))), M.clash(h))
    case Some{B.Hub{a0}}:
      Empty.absurd(M.Yes(Last.faulted(C.run(~B.Live, ~B.step, 31n, B.Live{B.Plant{parts, feeds}, s}))), M.clash(h))
    case Some{B.Cross{a0}}:
      Empty.absurd(M.Yes(Last.faulted(C.run(~B.Live, ~B.step, 31n, B.Live{B.Plant{parts, feeds}, s}))), M.clash(h))
    case Some{B.Span{a0, a1, a2, a3, a4}}:
      Empty.absurd(M.Yes(Last.faulted(C.run(~B.Live, ~B.step, 31n, B.Live{B.Plant{parts, feeds}, s}))), M.clash(h))
    case Some{B.Gate{a0, a1, a2}}:
      Empty.absurd(M.Yes(Last.faulted(C.run(~B.Live, ~B.step, 31n, B.Live{B.Plant{parts, feeds}, s}))), M.clash(h))
    case Some{B.Lifter{a0, a1, a2}}:
      Empty.absurd(M.Yes(Last.faulted(C.run(~B.Live, ~B.step, 31n, B.Live{B.Plant{parts, feeds}, s}))), M.clash(h))
    case Some{B.Stack{a0, a1, a2}}:
      Empty.absurd(M.Yes(Last.faulted(C.run(~B.Live, ~B.step, 31n, B.Live{B.Plant{parts, feeds}, s}))), M.clash(h))
    case Some{B.Sink{}}:
      Empty.absurd(M.Yes(Last.faulted(C.run(~B.Live, ~B.step, 31n, B.Live{B.Plant{parts, feeds}, s}))), M.clash(h))
    case Some{B.Fixed{}}:
      Empty.absurd(M.Yes(Last.faulted(C.run(~B.Live, ~B.step, 31n, B.Live{B.Plant{parts, feeds}, s}))), M.clash(h))

def soaked_faults(+o: Nat, x: B.Live, +h: M.Yes(K.soaked(o, x))) -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, 31n, x))):
  match x:
    case B.Live{B.Plant{+parts, +feeds}, B.State{+cells, +order, +levels, +clock, +warm, +fault}}:
      +p = List.get(&2, B.Part, parts, o)
      +c = List.get(&2, B.Cell, cells, o)
      +h1 = {M.left(K.last_belt(p, parts), K.raw_cell(c) && B.has_nat(order, o), h) : M.Yes(K.last_belt(p, parts))}
      +h2 = {M.right(K.last_belt(p, parts), K.raw_cell(c) && B.has_nat(order, o), h) : M.Yes(K.raw_cell(c) && B.has_nat(order, o))}
      +w = {B.Work{cells, Nil{}, order, 0n, False{}, False{}} : B.Work}
      +l = {M.joined(W.eye(W.Lead{30n, 18790482}, c), W.lined(False{}, o, c, Nil{}, order), eye_is(c, M.left(K.raw_cell(c), B.has_nat(order, o), h2)),
        W.or_left(B.has_nat(order, o), Bool.not(False{}) && (B.asleep(c) || B.has_nat(Nil{}, o)), M.right(K.raw_cell(c), B.has_nat(order, o), h2))) : M.Yes(W.placed(False{}, W.Lead{30n, 18790482}, o, w))}
      belt_faults(p, o, parts, feeds, B.State{cells, order, levels, clock, warm, fault}, {==}, h1, W.or_right(fault, W.placed(False{}, W.Lead{30n, 18790482}, o, w), l))

# A tick at which it is at fault.
def Faults(+x: B.Live) -> Type:
  &n:Nat -> M.Yes(Last.faulted(C.run(~B.Live, ~B.step, n, x)))

law soaks_faults:
  for +x: B.Live
  for s: K.Soaks(x)
  Faults(x)

def soaks_faults(x, s):
  (+n, t) = s
  (+o, h) = t
  (Nat.add(n, 31n), Last.onward(n, 31n, x, C.run(~B.Live, ~B.step, n, x), {==}, soaked_faults(o, C.run(~B.Live, ~B.step, n, x), h)))
