import Base
import ./Blocks.bend as B
import ./Flow.bend as W
import ./Law.bend as L
import ./TapGiven.bend as Gi
import ./TapRun.bend as Run
import ./TapSetup.bend as Se
import ./Machine.bend as M
import ./Rate.bend as Rate
import ./Yield.bend as Y

# No print that needs all its smelters works with an unset unloader on an outlet that touches a smelter, if
# no plastanium conveyor stands beside it and each smelter beside it has at most two more blocks at it that
# can hand something over. TapGiven finds the luck, TapRun shows that the run falls short.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def run_out(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: Yes(Nat.is_lt(0n, n)), +al: W.All_needed(q, d, n), w: L.works(q, d, n), h: Gi.Ready(d)) -> Empty:
  (+l, h1) = h
  (+s, set) = h1
  Run.tap_run(q, d, n, l, s, set, want, pn, al, w)

def two_halves(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: Yes(Nat.is_lt(0n, n)), +al: W.All_needed(q, d, n), w: L.works(q, d, n), t: Gi.Tapped(d)) -> Empty:
  (+ok, h) = w
  run_out(q, d, n, want, pn, al, (ok, h), Gi.set_up(d, M.split(q, Nat.sub(n, 1n)),
    M.left(B.legal(d, M.split(q, Nat.sub(n, 1n))), L.enough(L.inlets(d), M.Coal{}, L.use(M.split(q, Nat.sub(n, 1n)), M.Coal{})) && L.enough(L.inlets(d), M.Sand{}, L.use(M.split(q, Nat.sub(n, 1n)), M.Sand{})), ok), t))

# The tap law.
law no_tap:
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +want: Y.Wants(q)
  for +pn: Yes(Nat.is_lt(0n, n))
  for +al: W.All_needed(q, d, n)
  for w: L.works(q, d, n)
  for t: Gi.Tapped(d)
  Empty

def no_tap(q, d, n, want, pn, al, w, t):
  two_halves(q, d, n, want, pn, al, w, t)

# The same with a test that can be run on the design.
law no_tapped:
  for +q: Rate.Request
  for +d: B.Design
  for +n: Nat
  for +want: Y.Wants(q)
  for +pn: Yes(Nat.is_lt(0n, n))
  for +al: W.All_needed(q, d, n)
  for w: L.works(q, d, n)
  for t: Yes(Gi.tapped(d))
  Empty

def no_tapped(q, d, n, want, pn, al, w, t):
  no_tap(q, d, n, want, pn, al, w, Gi.tapped_is(d, t))
