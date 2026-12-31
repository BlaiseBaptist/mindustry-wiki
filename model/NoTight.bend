import Base
import ./Blocks.bend as B
import ./Flow.bend as W
import ./Law.bend as L
import ./LeakGiven.bend as Gi
import ./LeakRun.bend as Run
import ./LeakSetup.bend as Se
import ./Machine.bend as M
import ./Rate.bend as Rate
import ./Tight.bend as Ti
import ./Yield.bend as Y

# No print that needs all its smelters works with an unloader that leaks coal and sand out of the outlet
# beside a smelter it alone serves. LeakGiven finds the luck, LeakRun shows that the run falls short.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def run_out(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: Yes(Nat.is_lt(0n, n)), +al: W.All_needed(q, d, n), w: L.works(q, d, n), h: Gi.Ready(d)) -> Empty:
  (+l, h1) = h
  (+s, set) = h1
  Run.leak_run(q, d, n, l, s, set, want, pn, al, w)

def two_halves(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: Yes(Nat.is_lt(0n, n)), +al: W.All_needed(q, d, n), w: L.works(q, d, n), t: Ti.Tighten(d)) -> Empty:
  (+ok, h) = w
  run_out(q, d, n, want, pn, al, (ok, h), Gi.set_up(d, M.split(q, Nat.sub(n, 1n)),
    M.left(B.legal(d, M.split(q, Nat.sub(n, 1n))), L.enough(L.inlets(d), M.Coal{}, L.use(M.split(q, Nat.sub(n, 1n)), M.Coal{})) && L.enough(L.inlets(d), M.Sand{}, L.use(M.split(q, Nat.sub(n, 1n)), M.Sand{})), ok), t))

law no_tight_holds:
  Ti.NoTight()

def no_tight_holds():
  +q => +d => +n => +want => +pn => +al => w => t => two_halves(q, d, n, want, pn, al, w, t)
