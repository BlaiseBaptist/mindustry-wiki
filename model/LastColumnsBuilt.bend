import Base
import ./Blocks.bend as B
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Flow.bend as Fl
import ./Handover.bend as H
import ./LastAnyBuild.bend as AB
import ./LastColumns.bend as Co
import ./Law.bend as L
import ./Machine.bend as M
import ./OneInlet.bend as OI
import ./PortFacts.bend as PF
import ./Rate.bend as Rate
import ./RestJoin.bend as J
import ./SharedSize.bend as S
import ./Tap.bend as Tap
import ./TapGiven.bend as TG
import ./Timing.bend as T
import ./Yield.bend as Y

# LastColumnsJoin for prints that must work in whatever order they are built (LastAnyBuild.Built). Every step that is
# proved against L.works is used through built_works; only what is left on the strip, and a crossed inlet, may be refuted
# with an order of one's choice.

# OPEN: no print with a trail on the strip works in every building order.
def StripBuilt() -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> M.Yes(Nat.is_lt(0n, n)) -> Fl.All_needed(q, d, n) -> M.Yes(OI.single(d)) -> {TG.tapped(d) == False{} : Bool} -> CL.Worked(q, d, n) -> Co.OnStrip(d) -> AB.Built(q, d, n) -> Empty

# OPEN: nor one with a crossed inlet.
def CrossedBuilt() -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> M.Yes(Nat.is_lt(0n, n)) -> Fl.All_needed(q, d, n) -> M.Yes(S.listed(S.left_22(), S.drawing_of(d))) -> M.Yes(Nat.is_le(PF.area(d), 23n)) -> M.Yes(OI.single(d)) -> M.Yes(C.crossed(d)) -> AB.Built(q, d, n) -> Empty

# Both follow from the ones in the order of the file.
def strip_built(s: Co.Strip()) -> StripBuilt():
  +q => +d => +n => +want => +pn => +al => +one => +nt => +wd => x => b => s(q, d, n, want, pn, al, one, nt, wd, x, AB.built_works(q, d, n, b))

def crossed_built(x: J.Crossed()) -> CrossedBuilt():
  +q => +d => +n => +want => +pn => +al => +e => +size => +one => +c => b => x(q, d, n, want, pn, al, e, size, one, c, AB.built_works(q, d, n, b))

def fit_go(k: Bool, s: StripBuilt(), +q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: M.Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), +e: M.Yes(S.listed(S.left_22(), S.drawing_of(d))), +size: M.Yes(Nat.is_le(PF.area(d), 23n)), +one: M.Yes(OI.single(d)), +nc: M.Yes(Bool.not(C.crossed(d))), +nt: {TG.tapped(d) == False{} : Bool}, +h: {B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(Rate.per_tick(T.wanted_of(q)), n, CL.makers(d)) == k : Bool}, b: AB.Built(q, d, n)) -> Empty:
  match k:
    case True{}:
      +wd = {J.of_fit(q, d, n, h) : CL.Worked(q, d, n)}
      Co.refuted(q, d, n, want, pn, al, e, size, one, nc, nt, wd, AB.Built(q, d, n), v => AB.built_works(q, d, n, v), x => v => s(q, d, n, want, pn, al, one, nt, wd, x, v), b)
    case False{}:
      M.clash((%h : M.Yes(_)
        J.fit_of(q, d, n, CL.worked(q, d, n, AB.built_works(q, d, n, b)))))

def tap_go(k: Bool, s: StripBuilt(), +q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: M.Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), +e: M.Yes(S.listed(S.left_22(), S.drawing_of(d))), +size: M.Yes(Nat.is_le(PF.area(d), 23n)), +one: M.Yes(OI.single(d)), +nc: M.Yes(Bool.not(C.crossed(d))), +h: {TG.tapped(d) == k : Bool}, b: AB.Built(q, d, n)) -> Empty:
  match k:
    case True{}:
      Tap.no_tapped(q, d, n, want, pn, al, AB.built_works(q, d, n, b), h)
    case False{}:
      fit_go(B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(Rate.per_tick(T.wanted_of(q)), n, CL.makers(d)), s, q, d, n, want, pn, al, e, size, one, nc, h, {==}, b)

def cross_go(k: Bool, s: StripBuilt(), x: CrossedBuilt(), +q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: M.Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), +e: M.Yes(S.listed(S.left_22(), S.drawing_of(d))), +size: M.Yes(Nat.is_le(PF.area(d), 23n)), +one: M.Yes(OI.single(d)), +h: {C.crossed(d) == k : Bool}, b: AB.Built(q, d, n)) -> Empty:
  match k:
    case True{}:
      x(q, d, n, want, pn, al, e, size, one, h, b)
    case False{}:
      tap_go(TG.tapped(d), s, q, d, n, want, pn, al, e, size, one, (%Equal.sym(Bool, C.crossed(d), False{}, h) : M.Yes(Bool.not(_))
        {==}), {==}, b)

def one_go(k: Bool, s: StripBuilt(), x: CrossedBuilt(), +q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: M.Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), +e: M.Yes(S.listed(S.left_22(), S.drawing_of(d))), +size: M.Yes(Nat.is_le(PF.area(d), 23n)), +h: {OI.single(d) == k : Bool}, b: AB.Built(q, d, n)) -> Empty:
  match k:
    case True{}:
      cross_go(C.crossed(d), s, x, q, d, n, want, pn, al, e, size, h, {==}, b)
    case False{}:
      M.clash((%h : M.Yes(_)
        OI.one_each(q, d, n, pn, size, AB.built_works(q, d, n, b))))

# No listed print of at most 23 tiles works in every building order, from those two open arguments.
def small_built(s: StripBuilt(), x: CrossedBuilt()) -> AB.SmallBuilt():
  +q => +d => +n => +want => +pn => +al => b => +e => +size => one_go(OI.single(d), s, x, q, d, n, want, pn, al, e, size, {==}, b)
