import Base
import ./Blocks.bend as B
import ./Flow.bend as Flow
import ./Law.bend as L
import ./LeakGiven.bend as Given
import ./LeakRun.bend as Run
import ./Machine.bend as M
import ./Rate.bend as R
import ./Tight.bend as Tight
import ./Yield.bend as Y

# Tight.NoTight, with nothing open: no print that works and needs all its smelters
# has an unloader that leaks as Tight says. LeakGiven.set_up finds the order of
# the neighbours and the places in such a print, and LeakRun.leak_run shows that
# a print with those doesn't work.

def legal_of(+q: R.Request, +d: B.Design, ok: M.Yes(B.legal(d, q) && (L.enough(L.inlets(d), M.Coal{}, L.use(q, M.Coal{})) && L.enough(L.inlets(d), M.Sand{}, L.use(q, M.Sand{}))))) -> M.Yes(B.legal(d, q)):
  M.left(B.legal(d, q), L.enough(L.inlets(d), M.Coal{}, L.use(q, M.Coal{})) && L.enough(L.inlets(d), M.Sand{}, L.use(q, M.Sand{})), ok)

def ends(+q: R.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: Flow.Yes(Nat.is_lt(0n, n)), +al: Flow.All_needed(q, d, n), w: L.works(q, d, n), h: Given.Ready(d)) -> Empty:
  (+l, r) = h
  (+s, set) = r
  Run.leak_run(q, d, n, l, s, set, want, pn, al, w)

def ends_in(+q: R.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: Flow.Yes(Nat.is_lt(0n, n)), +al: Flow.All_needed(q, d, n), w: L.works(q, d, n), h: Tight.Tighten(d)) -> Empty:
  (+ok, more) = w
  ends(q, d, n, want, pn, al, (ok, more), Given.set_up(d, M.split(q, Nat.sub(n, 1n)), legal_of(M.split(q, Nat.sub(n, 1n)), d, ok), h))

law no_tight:
  Tight.NoTight()

def no_tight():
  +q => +d => +n => +want => +pn => +al => w => h => ends_in(q, d, n, want, pn, al, w, h)
