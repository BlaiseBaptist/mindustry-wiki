import Base
import ./AnySupply.bend as S
import ./Blocks.bend as B
import ./Calm.bend as Calm
import ./Law.bend as L
import ./LinkEven.bend as Even
import ./Machine.bend as M
import ./Rate.bend as Rate
import ./Rule.bend as Rule
import ./Timing.bend as T

# What a silicon print that meets the official law gives to whoever takes its
# silicon: never late by more than a fixed amount in any stretch of any run.

# For all rates the outside may connect and guarantee, and every luck.
law works_even:
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for w: Rule.works(q, d, n)
  for +rs: +List<Rate.Rate>
  for +gs: +List<Rate.Rate>
  for a: M.Yes(L.offers(d, rs, M.split(q, Nat.sub(n, 1n))))
  for b: M.Yes(L.offers(d, gs, M.split(q, Nat.sub(n, 1n))))
  for c: M.Yes(S.suits(L.inlets(L.supplied(d, rs)), L.inlets(L.supplied(d, gs))))
  for +l: B.Luck
  Even.Even(~B.silicon, Rate.per_tick(T.wanted_of(q)), n, S.asked(L.supplied(d, gs)), B.init(B.Job{L.supplied(d, rs), M.Nominal{}, l}))

def first(-X: Type, -Y: Type, h: X & Y) -> X:
  (x, y) = h
  x

def works_even(q, d, n, w, rs, gs, a, b, c, l):
  (ok, keeps) = w
  +j = {B.Job{L.supplied(d, rs), M.Nominal{}, l} : B.Job}
  +r = Rate.per_tick(T.wanted_of(q))
  +g = S.asked(L.supplied(d, gs))
  Even.even_live(~B.silicon, r, n, g, Calm.wide(j), B.init(j), S.init_ready(j),
    first(S.sure_from(~B.silicon, r, n, g, B.init(j)),
      S.sure_from(~(x => T.work_on(~B.Live, ~B.step, ~L.dial, x)), Rate.per_tick(T.labour(T.wanted_of(q))), n, g, B.init(B.Job{L.supplied(d, rs), M.Float{}, l})),
      keeps(rs, gs, a, b, c, l)))
