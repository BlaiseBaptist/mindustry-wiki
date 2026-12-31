import Base
import ./Blocks.bend as B
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Flow.bend as Fl
import ./Law.bend as L
import ./Handover.bend as H
import ./LastSmall.bend as Sm
import ./Machine.bend as M
import ./OneInlet.bend as One
import ./PortFacts.bend as PF
import ./Rate.bend as Rate
import ./RuleRooms3.bend as RR
import ./RuleRooms4.bend as R4
import ./SharedSize.bend as S
import ./Tap.bend as Tap
import ./TapGiven.bend as Gi
import ./Timing.bend as T
import ./Final.bend as F
import ./Yield.bend as Y

# The last case (LastSmall.Small) with what is proved so far taken off: no unset unloader beside a smelter drains
# into an outlet (Tap), and every smelter has its three lists and a node in reach (Served, from Worked).

def Yes(b: Bool) -> Data:
  M.Yes(b)

# OPEN: a listed print of at most 23 tiles without a crossed inlet and without a tap. single: one inlet
# for coal and one for sand. Worked is data: legal, and
# enough makers. Served.served_open gives from it, for each smelter, the lists of ChainLoad and the node.
def Left() -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> Yes(Nat.is_lt(0n, n)) -> Fl.All_needed(q, d, n) -> Yes(S.listed(S.left_22(), S.drawing_of(d))) -> Yes(Nat.is_le(PF.area(d), 23n)) ->
    Yes(One.single(d)) -> Yes(Bool.not(C.crossed(d))) -> {Gi.tapped(d) == False{} : Bool} -> CL.Worked(q, d, n) -> L.works(q, d, n) -> Empty

# OPEN: the same print with a crossed inlet: one for more than 11 a second on a phase conveyor that is linked to the
# spot two tiles outside. Nothing comes in there.
def Crossed() -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> Yes(Nat.is_lt(0n, n)) -> Fl.All_needed(q, d, n) -> Yes(S.listed(S.left_22(), S.drawing_of(d))) -> Yes(Nat.is_le(PF.area(d), 23n)) ->
    Yes(One.single(d)) -> Yes(C.crossed(d)) -> L.works(q, d, n) -> Empty

# Worked as a test.
def fit(+q: Rate.Request, +d: B.Design, +n: Nat) -> Bool:
  B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(Rate.per_tick(T.wanted_of(q)), n, CL.makers(d))

def fit_of(+q: Rate.Request, +d: B.Design, +n: Nat, h: CL.Worked(q, d, n)) -> Yes(fit(q, d, n)):
  (a, b) = h
  M.joined(B.legal(d, M.split(q, Nat.sub(n, 1n))), H.ample(Rate.per_tick(T.wanted_of(q)), n, CL.makers(d)), a, b)

def of_fit(+q: Rate.Request, +d: B.Design, +n: Nat, +h: Yes(fit(q, d, n))) -> CL.Worked(q, d, n):
  (M.left(B.legal(d, M.split(q, Nat.sub(n, 1n))), H.ample(Rate.per_tick(T.wanted_of(q)), n, CL.makers(d)), h), M.right(B.legal(d, M.split(q, Nat.sub(n, 1n))), H.ample(Rate.per_tick(T.wanted_of(q)), n, CL.makers(d)), h))

# w can be used once only. So the test comes first: where it fails, w ends it; where it holds, w is still there.
def fit_go(b: Bool, l: Left(), +q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), +e: Yes(S.listed(S.left_22(), S.drawing_of(d))), +size: Yes(Nat.is_le(PF.area(d), 23n)),
    +one: Yes(One.single(d)), +nc: Yes(Bool.not(C.crossed(d))), +nt: {Gi.tapped(d) == False{} : Bool}, +h: {fit(q, d, n) == b : Bool}, w: L.works(q, d, n)) -> Empty:
  match b:
    case True{}:
      l(q, d, n, want, pn, al, e, size, one, nc, nt, of_fit(q, d, n, h), w)
    case False{}:
      M.clash(%h : Yes(_) fit_of(q, d, n, CL.worked(q, d, n, w)))

def tap_go(b: Bool, l: Left(), +q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), +e: Yes(S.listed(S.left_22(), S.drawing_of(d))), +size: Yes(Nat.is_le(PF.area(d), 23n)),
    +one: Yes(One.single(d)), +nc: Yes(Bool.not(C.crossed(d))), +h: {Gi.tapped(d) == b : Bool}, w: L.works(q, d, n)) -> Empty:
  match b:
    case True{}:
      Tap.no_tapped(q, d, n, want, pn, al, w, h)
    case False{}:
      fit_go(fit(q, d, n), l, q, d, n, want, pn, al, e, size, one, nc, h, {==}, w)

def cross_go(b: Bool, l: Left(), x: Crossed(), +q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), +e: Yes(S.listed(S.left_22(), S.drawing_of(d))), +size: Yes(Nat.is_le(PF.area(d), 23n)),
    +one: Yes(One.single(d)), +h: {C.crossed(d) == b : Bool}, w: L.works(q, d, n)) -> Empty:
  match b:
    case True{}:
      x(q, d, n, want, pn, al, e, size, one, h, w)
    case False{}:
      tap_go(Gi.tapped(d), l, q, d, n, want, pn, al, e, size, one, (%Equal.sym(Bool, C.crossed(d), False{}, h) : Yes(Bool.not(_)) {==}), {==}, w)

def one_go(b: Bool, l: Left(), x: Crossed(), +q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), +e: Yes(S.listed(S.left_22(), S.drawing_of(d))), +size: Yes(Nat.is_le(PF.area(d), 23n)),
    +h: {One.single(d) == b : Bool}, w: L.works(q, d, n)) -> Empty:
  match b:
    case True{}:
      cross_go(C.crossed(d), l, x, q, d, n, want, pn, al, e, size, h, {==}, w)
    case False{}:
      M.clash(%h : Yes(_) One.one_each(q, d, n, pn, size, w))

# The last case from the two open arguments.
def small_from(l: Left(), x: Crossed()) -> Sm.Small():
  +q => +d => +n => +want => +pn => +al => w => +e => +size => one_go(One.single(d), l, x, q, d, n, want, pn, al, e, size, {==}, w)

# So the size limit of four smelters needs these two alone, under Rule.works, the official law.
law rooms_four:
  for l: Left()
  for x: Crossed()
  for +a: Nat
  for +p: Nat
  for +c: Rate.Rate
  for +s: Rate.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 4n : Nat}
  RR.Rooms(F.ask(a, p, c, s))

def rooms_four(l, x, a, p, c, s, need):
  R4.rooms_four(small_from(l, x), a, p, c, s, need)
