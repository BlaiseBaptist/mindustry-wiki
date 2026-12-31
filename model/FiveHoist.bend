import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveBoard.bend as P
import ./FiveEight.bend as E8
import ./FiveEightGo.bend as G8
import ./FiveLift.bend as Li
import ./FiveMoves.bend as Fm
import ./FivePull.bend as Pu
import ./FiveSix.bend as S
import ./FiveSixGo.bend as G
import ./FiveSixSi.bend as Si
import ./FiveState.bend as F
import ./Game.bend as Game
import ./Machine.bend as M
import ./Order.bend as Or
import ./PhaseEnd.bend as En
import ./Timing.bend as T

# One visit of the unloaders 6 and 8 of the print with five smelters, whole: the
# timer winds, or no item can move, or the item whose turn it is moves. Written by
# explore/three/gen/hoist5.py.

# ---- Six ----

def put_six(+b: F.Beat, +time: U32, +last: M.Item, +ps: +List<B.Partner>, +z: F.Z, +rest: +List<Nat>) -> B.Work:
  F.work_at(b, F.set_done(Con{2n, F.z_done(z)}, F.set_hoist(F.Six{}, F.Arm{time, last, ps}, z)), rest)

def Ore_six(+o: En.Ore, +g: S.Order, +ua: Nat, +ur: Nat, +uh: Nat, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +v: B.Work) -> Data:
  Sigma<&2, &2, G.Way6, +x => Sigma<&2, &2, S.Order, +q => Sigma<&2, &2, Nat, +qa => Sigma<&2, &2, Nat, +qr => Sigma<&2, &2, Nat, +qh =>
    M.Both({v == put_six(b, G.clock(x, (F.m_time(F.z_u(z)) + P.unit(t) : U32), P.full(t)), En.item(o), S.trio(q, qa, qr, qh), G.moved(o, x, z), rest) : B.Work}, M.Both(G.Why(o, x, z, ua, ur, uh), G.Mem(x, ua, ur, uh, qa, qr, qh)))>>>>>

def Silicon_six(+g: S.Order, +ua: Nat, +ur: Nat, +uh: Nat, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +v: B.Work) -> Type:
  &f:Si.From -> &q:S.Order -> &qa:Nat -> &qr:Nat -> &qh:Nat -> &next:M.Load -> &gg:Fm.Trio -> ({Nat.is_eq(Si.made(f, z), 0n) == False{} : Bool} & (Fm.Pushed(Fm.X{}, F.z_j(z), next) &
    {v == put_six(b, ((F.m_time(F.z_u(z)) + P.unit(t) : U32) - P.full(t) : U32), M.Silicon{}, S.trio(q, qa, qr, qh), Si.taken(f, Si.laid(z, next, gg)), M.wake(Fm.wakes(F.z_j(z)), 15n, rest)) : B.Work}))

def Acts_six(c: M.Item, +g: S.Order, +ua: Nat, +ur: Nat, +uh: Nat, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +v: B.Work) -> Type:
  match c:
    case M.Coal{}:
      Ore_six(En.Coal{}, g, ua, ur, uh, t, l, b, k, z, rest, v)
    case M.Sand{}:
      Ore_six(En.Sand{}, g, ua, ur, uh, t, l, b, k, z, rest, v)
    case M.Silicon{}:
      Silicon_six(g, ua, ur, uh, t, l, b, k, z, rest, v)

# What a visit of six gives.
def Goes_six(+g: S.Order, +ua: Nat, +ur: Nat, +uh: Nat, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +v: B.Work) -> Type:
  (M.Yes(U32.is_lt((F.m_time(F.z_u(z)) + P.unit(t) : U32), P.full(t))) & {v == put_six(b, (F.m_time(F.z_u(z)) + P.unit(t) : U32), F.m_last(F.z_u(z)), S.trio(g, ua, ur, uh), z, rest) : B.Work}) |
    (M.No(U32.is_lt((F.m_time(F.z_u(z)) + P.unit(t) : U32), P.full(t))) & ((Li.Nothing(F.m_last(F.z_u(z)), S.trio(g, ua, ur, uh), P.parts(t, l), F.work_at(b, z, rest), 2n) & {v == put_six(b, M.lower((F.m_time(F.z_u(z)) + P.unit(t) : U32), P.full(t)), F.m_last(F.z_u(z)), S.trio(g, ua, ur, uh), z, rest) : B.Work}) |
      (&c:M.Item -> (Li.Turn(F.m_last(F.z_u(z)), c, S.trio(g, ua, ur, uh), P.parts(t, l), F.work_at(b, z, rest), 2n) & Acts_six(c, g, ua, ur, uh, t, l, b, k, z, rest, v)))))

def ore_six(+o: En.Ore, +g: S.Order, +ua: Nat, +ur: Nat, +uh: Nat, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +out: B.Moved, d: G.Did(o, g, t, l, b, k, z, rest, ua, ur, uh, (F.m_time(F.z_u(z)) + P.unit(t) : U32), P.full(t), out)) -> Ore_six(o, g, ua, ur, uh, t, l, b, k, z, rest, B.settle(2n, out)):
  (+x, d1) = d
  (+q, d2) = d1
  (+qa, d3) = d2
  (+qr, d4) = d3
  (+qh, d5) = d4
  (e, w) = d5
  (x, (q, (qa, (qr, (qh, (Equal.cong(B.Moved, B.Work, y => B.settle(2n, y), out, B.Moved{B.Lift{G.clock(x, (F.m_time(F.z_u(z)) + P.unit(t) : U32), P.full(t)), En.item(o), S.trio(q, qa, qr, qh)}, F.work_at(b, G.moved(o, x, z), rest)}, e), w))))))

def sold_six(f: Si.From, +g: S.Order, +ua: Nat, +ur: Nat, +uh: Nat, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +out: B.Moved, +q: S.Order, +qa: Nat, +qr: Nat, +qh: Nat, +next: M.Load, +gg: Fm.Trio, +m: {Nat.is_eq(Si.made(f, z), 0n) == False{} : Bool}, p: Fm.Pushed(Fm.X{}, F.z_j(z), next),
  +e: {out == B.Moved{B.Lift{((F.m_time(F.z_u(z)) + P.unit(t) : U32) - P.full(t) : U32), M.Silicon{}, S.trio(q, qa, qr, qh)}, F.work_at(b, Si.taken(f, Si.laid(z, next, gg)), M.wake(Fm.wakes(F.z_j(z)), 15n, rest))} : B.Moved}) -> Silicon_six(g, ua, ur, uh, t, l, b, k, z, rest, B.settle(2n, out)):
  match f:
    case Si.R{}:
      (Si.R{}, (q, (qa, (qr, (qh, (next, (gg, (m, (p, Equal.cong(B.Moved, B.Work, y => B.settle(2n, y), out, B.Moved{B.Lift{((F.m_time(F.z_u(z)) + P.unit(t) : U32) - P.full(t) : U32), M.Silicon{}, S.trio(q, qa, qr, qh)}, F.work_at(b, Si.taken(Si.R{}, Si.laid(z, next, gg)), M.wake(Fm.wakes(F.z_j(z)), 15n, rest))}, e))))))))))
    case Si.H{}:
      (Si.H{}, (q, (qa, (qr, (qh, (next, (gg, (m, (p, Equal.cong(B.Moved, B.Work, y => B.settle(2n, y), out, B.Moved{B.Lift{((F.m_time(F.z_u(z)) + P.unit(t) : U32) - P.full(t) : U32), M.Silicon{}, S.trio(q, qa, qr, qh)}, F.work_at(b, Si.taken(Si.H{}, Si.laid(z, next, gg)), M.wake(Fm.wakes(F.z_j(z)), 15n, rest))}, e))))))))))

def silicon_six(+g: S.Order, +ua: Nat, +ur: Nat, +uh: Nat, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +out: B.Moved, d: Si.Sells(b, z, rest, (F.m_time(F.z_u(z)) + P.unit(t) : U32), P.full(t), out)) -> Silicon_six(g, ua, ur, uh, t, l, b, k, z, rest, B.settle(2n, out)):
  (+f, d1) = d
  (+q, d2) = d1
  (+qa, d3) = d2
  (+qr, d4) = d3
  (+qh, d5) = d4
  (+next, d6) = d5
  (+gg, d7) = d6
  (m, d8) = d7
  (p, e) = d8
  sold_six(f, g, ua, ur, uh, t, l, b, k, z, rest, out, q, qa, qr, qh, next, gg, m, p, e)

def two_six(g: S.Order, +ua: Nat, +ur: Nat, +uh: Nat) -> {Nat.is_lt(List.length(&2, B.Partner, S.trio(g, ua, ur, uh)), 2n) == False{} : Bool}:
  match g:
    case S.ARH{}:
      {==}
    case S.AHR{}:
      {==}
    case S.RAH{}:
      {==}
    case S.RHA{}:
      {==}
    case S.HAR{}:
      {==}
    case S.HRA{}:
      {==}

def acts_six(c: M.Item, +g: S.Order, +ua: Nat, +ur: Nat, +uh: Nat, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +out: B.Moved, x: Pu.Pulled(S.trio(g, ua, ur, uh), P.parts(t, l), k, 2n, c, F.work_at(b, z, rest), (F.m_time(F.z_u(z)) + P.unit(t) : U32), P.full(t), out)) -> Acts_six(c, g, ua, ur, uh, t, l, b, k, z, rest, B.settle(2n, out)):
  match c:
    case M.Coal{}:
      ore_six(En.Coal{}, g, ua, ur, uh, t, l, b, k, z, rest, out, G.six_ore(En.Coal{}, g, t, l, b, k, z, rest, ua, ur, uh, (F.m_time(F.z_u(z)) + P.unit(t) : U32), P.full(t), out, x))
    case M.Sand{}:
      ore_six(En.Sand{}, g, ua, ur, uh, t, l, b, k, z, rest, out, G.six_ore(En.Sand{}, g, t, l, b, k, z, rest, ua, ur, uh, (F.m_time(F.z_u(z)) + P.unit(t) : U32), P.full(t), out, x))
    case M.Silicon{}:
      silicon_six(g, ua, ur, uh, t, l, b, k, z, rest, out, Si.six_silicon(g, t, l, b, k, z, rest, ua, ur, uh, (F.m_time(F.z_u(z)) + P.unit(t) : U32), P.full(t), out, x))

def goes_six(+g: S.Order, +ua: Nat, +ur: Nat, +uh: Nat, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +out: B.Moved, x: Li.Lifts(P.unit(t), P.full(t), F.m_time(F.z_u(z)), F.m_last(F.z_u(z)), S.trio(g, ua, ur, uh), P.parts(t, l), k, 2n, F.work_at(b, z, rest), out)) -> Goes_six(g, ua, ur, uh, t, l, b, k, z, rest, B.settle(2n, out)):
  match x:
    case Inl{(a, e)}:
      Inl{(a, Equal.cong(B.Moved, B.Work, y => B.settle(2n, y), out, B.Moved{B.Lift{(F.m_time(F.z_u(z)) + P.unit(t) : U32), F.m_last(F.z_u(z)), S.trio(g, ua, ur, uh)}, F.work_at(b, z, rest)}, e))}
    case Inr{(a, Inl{(m, e)})}:
      Inr{(a, Inl{(m, Equal.cong(B.Moved, B.Work, y => B.settle(2n, y), out, B.Moved{B.Lift{M.lower((F.m_time(F.z_u(z)) + P.unit(t) : U32), P.full(t)), F.m_last(F.z_u(z)), S.trio(g, ua, ur, uh)}, F.work_at(b, z, rest)}, e))})}
    case Inr{(a, Inr{(+c, (m, y))})}:
      Inr{(a, Inr{(c, (m, acts_six(c, g, ua, ur, uh, t, l, b, k, z, rest, out, y)))})}

law six_goes:
  for +g: S.Order
  for +ua: Nat
  for +ur: Nat
  for +uh: Nat
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +k: B.Tick
  for +z: F.Z
  for +rest: +List<Nat>
  for +e: {F.m_ps(F.z_u(z)) == S.trio(g, ua, ur, uh) : +List<B.Partner>}
  Goes_six(g, ua, ur, uh, t, l, b, k, z, rest, Or.next(P.parts(t, l), k, F.work_at(b, z, Con{2n, rest})))

def six_goes(g, ua, ur, uh, t, l, b, k, z, rest, e):
  %Equal.sym(+List<B.Partner>, F.m_ps(F.z_u(z)), S.trio(g, ua, ur, uh), e) : Goes_six(g, ua, ur, uh, t, l, b, k, z, rest, B.settle(2n, B.lifter(None{}, P.unit(t), P.full(t), F.m_time(F.z_u(z)), F.m_last(F.z_u(z)), _, P.parts(t, l), k, 2n, F.work_at(b, z, rest))))
  goes_six(g, ua, ur, uh, t, l, b, k, z, rest, B.lifter(None{}, P.unit(t), P.full(t), F.m_time(F.z_u(z)), F.m_last(F.z_u(z)), S.trio(g, ua, ur, uh), P.parts(t, l), k, 2n, F.work_at(b, z, rest)), Li.lift_is(P.unit(t), P.full(t), F.m_time(F.z_u(z)), F.m_last(F.z_u(z)), S.trio(g, ua, ur, uh), P.parts(t, l), k, 2n, F.work_at(b, z, rest), F.valves(t, l, b, z), two_six(g, ua, ur, uh)))

# ---- Eight ----

def put_eight(+b: F.Beat, +time: U32, +last: M.Item, +ps: +List<B.Partner>, +z: F.Z, +rest: +List<Nat>) -> B.Work:
  F.work_at(b, F.set_done(Con{8n, F.z_done(z)}, F.set_hoist(F.Eight{}, F.Arm{time, last, ps}, z)), rest)

def Ore_eight(+o: En.Ore, +ps: +List<B.Partner>, +ok: E8.Ok(ps), +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +v: B.Work) -> Data:
  Sigma<&2, &2, G8.Way8, +x => Sigma<&2, &2, +List<B.Partner>, +qs =>
    M.Both(E8.Ok(qs), M.Both({v == put_eight(b, G8.clock(x, (F.m_time(F.z_v(z)) + P.unit(t) : U32), P.full(t)), En.item(o), qs, G8.moved8(o, x, z), rest) : B.Work}, G8.Why(o, x, z)))>>

def Silicon_eight(+ps: +List<B.Partner>, +ok: E8.Ok(ps), +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +v: B.Work) -> Type:
  Empty

def Acts_eight(c: M.Item, +ps: +List<B.Partner>, +ok: E8.Ok(ps), +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +v: B.Work) -> Type:
  match c:
    case M.Coal{}:
      Ore_eight(En.Coal{}, ps, ok, t, l, b, k, z, rest, v)
    case M.Sand{}:
      Ore_eight(En.Sand{}, ps, ok, t, l, b, k, z, rest, v)
    case M.Silicon{}:
      Silicon_eight(ps, ok, t, l, b, k, z, rest, v)

# What a visit of eight gives.
def Goes_eight(+ps: +List<B.Partner>, +ok: E8.Ok(ps), +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +v: B.Work) -> Type:
  (M.Yes(U32.is_lt((F.m_time(F.z_v(z)) + P.unit(t) : U32), P.full(t))) & {v == put_eight(b, (F.m_time(F.z_v(z)) + P.unit(t) : U32), F.m_last(F.z_v(z)), ps, z, rest) : B.Work}) |
    (M.No(U32.is_lt((F.m_time(F.z_v(z)) + P.unit(t) : U32), P.full(t))) & ((Li.Nothing(F.m_last(F.z_v(z)), ps, P.parts(t, l), F.work_at(b, z, rest), 8n) & {v == put_eight(b, M.lower((F.m_time(F.z_v(z)) + P.unit(t) : U32), P.full(t)), F.m_last(F.z_v(z)), ps, z, rest) : B.Work}) |
      (&c:M.Item -> (Li.Turn(F.m_last(F.z_v(z)), c, ps, P.parts(t, l), F.work_at(b, z, rest), 8n) & Acts_eight(c, ps, ok, t, l, b, k, z, rest, v)))))

def ore_eight(+o: En.Ore, +ps: +List<B.Partner>, +ok: E8.Ok(ps), +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +out: B.Moved, d: G8.Did(o, t, l, b, k, z, rest, ps, (F.m_time(F.z_v(z)) + P.unit(t) : U32), P.full(t), out)) -> Ore_eight(o, ps, ok, t, l, b, k, z, rest, B.settle(8n, out)):
  (+x, d1) = d
  (+qs, d2) = d1
  (h, d3) = d2
  (e, w) = d3
  (x, (qs, (h, (Equal.cong(B.Moved, B.Work, y => B.settle(8n, y), out, B.Moved{B.Lift{G8.clock(x, (F.m_time(F.z_v(z)) + P.unit(t) : U32), P.full(t)), En.item(o), qs}, F.work_at(b, G8.moved8(o, x, z), rest)}, e), w))))

def two_eight(+ps: +List<B.Partner>, +ok: E8.Ok(ps)) -> {Nat.is_lt(List.length(&2, B.Partner, ps), 2n) == False{} : Bool}:
  (a, (r, (h, e))) = ok
  E8.many(ps, r, h)

def acts_eight(c: M.Item, +ps: +List<B.Partner>, +ok: E8.Ok(ps), +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +out: B.Moved, x: Pu.Pulled(ps, P.parts(t, l), k, 8n, c, F.work_at(b, z, rest), (F.m_time(F.z_v(z)) + P.unit(t) : U32), P.full(t), out)) -> Acts_eight(c, ps, ok, t, l, b, k, z, rest, B.settle(8n, out)):
  match c:
    case M.Coal{}:
      ore_eight(En.Coal{}, ps, ok, t, l, b, k, z, rest, out, G8.eight_ore(En.Coal{}, t, l, b, k, z, rest, ps, (F.m_time(F.z_v(z)) + P.unit(t) : U32), P.full(t), out, ok, x))
    case M.Sand{}:
      ore_eight(En.Sand{}, ps, ok, t, l, b, k, z, rest, out, G8.eight_ore(En.Sand{}, t, l, b, k, z, rest, ps, (F.m_time(F.z_v(z)) + P.unit(t) : U32), P.full(t), out, ok, x))
    case M.Silicon{}:
      G8.eight_silicon(t, l, b, k, z, rest, ps, (F.m_time(F.z_v(z)) + P.unit(t) : U32), P.full(t), out, ok, x)

def goes_eight(+ps: +List<B.Partner>, +ok: E8.Ok(ps), +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +out: B.Moved, x: Li.Lifts(P.unit(t), P.full(t), F.m_time(F.z_v(z)), F.m_last(F.z_v(z)), ps, P.parts(t, l), k, 8n, F.work_at(b, z, rest), out)) -> Goes_eight(ps, ok, t, l, b, k, z, rest, B.settle(8n, out)):
  match x:
    case Inl{(a, e)}:
      Inl{(a, Equal.cong(B.Moved, B.Work, y => B.settle(8n, y), out, B.Moved{B.Lift{(F.m_time(F.z_v(z)) + P.unit(t) : U32), F.m_last(F.z_v(z)), ps}, F.work_at(b, z, rest)}, e))}
    case Inr{(a, Inl{(m, e)})}:
      Inr{(a, Inl{(m, Equal.cong(B.Moved, B.Work, y => B.settle(8n, y), out, B.Moved{B.Lift{M.lower((F.m_time(F.z_v(z)) + P.unit(t) : U32), P.full(t)), F.m_last(F.z_v(z)), ps}, F.work_at(b, z, rest)}, e))})}
    case Inr{(a, Inr{(+c, (m, y))})}:
      Inr{(a, Inr{(c, (m, acts_eight(c, ps, ok, t, l, b, k, z, rest, out, y)))})}

law eight_goes:
  for +ps: +List<B.Partner>
  for +ok: E8.Ok(ps)
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +k: B.Tick
  for +z: F.Z
  for +rest: +List<Nat>
  for +e: {F.m_ps(F.z_v(z)) == ps : +List<B.Partner>}
  Goes_eight(ps, ok, t, l, b, k, z, rest, Or.next(P.parts(t, l), k, F.work_at(b, z, Con{8n, rest})))

def eight_goes(ps, ok, t, l, b, k, z, rest, e):
  %Equal.sym(+List<B.Partner>, F.m_ps(F.z_v(z)), ps, e) : Goes_eight(ps, ok, t, l, b, k, z, rest, B.settle(8n, B.lifter(None{}, P.unit(t), P.full(t), F.m_time(F.z_v(z)), F.m_last(F.z_v(z)), _, P.parts(t, l), k, 8n, F.work_at(b, z, rest))))
  goes_eight(ps, ok, t, l, b, k, z, rest, B.lifter(None{}, P.unit(t), P.full(t), F.m_time(F.z_v(z)), F.m_last(F.z_v(z)), ps, P.parts(t, l), k, 8n, F.work_at(b, z, rest)), Li.lift_is(P.unit(t), P.full(t), F.m_time(F.z_v(z)), F.m_last(F.z_v(z)), ps, P.parts(t, l), k, 8n, F.work_at(b, z, rest), F.valves(t, l, b, z), two_eight(ps, ok)))
