import Base
import ./Blocks.bend as B
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Flow.bend as Fl
import ./Handover.bend as H
import ./LastAnyBuild.bend as AB
import ./LastCheck.bend as V
import ./LastColumns.bend as Co
import ./LastColumnsBuilt.bend as CB
import ./LastShape.bend as N
import ./LastStep.bend as E
import ./LastViews.bend as LV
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

# LastColumnsBuilt.small_built with the short list of LastViews in place of a trail on the strip.

# d stands on one of the ten drawings, and what is on its six free tiles is on the list for that drawing.
def Listed(d: B.Design) -> Type:
  match d:
    case B.Design{B.Layout{w, h, +tiles}, +ins, +outs, grid}:
      &t:N.Ten -> (N.Shaped(t, tiles) & (C.All(tiles, ins, outs) & V.Boxed(E.view(N.env(t, tiles, ins, outs)), LV.boxes(t))))

# OPEN: no print on the list works in every building order. (Worked: it is legal and has enough nodes and smelters.)
def ListedBuilt() -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> M.Yes(Nat.is_lt(0n, n)) -> Fl.All_needed(q, d, n) -> M.Yes(OI.single(d)) -> CL.Worked(q, d, n) -> Listed(d) -> AB.Built(q, d, n) -> Empty

# From the strip to the list.
def listed(+q: Rate.Request, d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: M.Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), +one: M.Yes(OI.single(d)), +nc: M.Yes(Bool.not(C.crossed(d))), +nt: {TG.tapped(d) == False{} : Bool}, +wd: CL.Worked(q, d, n), s: Co.OnStrip(d)) -> Listed(d):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +outs, +grid}:
      (+t, s1) = s
      (+sh, s2) = s1
      (+a, s3) = s2
      (t, (sh, (a, LV.listed_view(t, w, h, tiles, ins, outs, grid, q, n, sh, a, (want, (pn, (al, (nc, wd)))), one, nt))))

def fit_go(k: Bool, s: ListedBuilt(), +q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: M.Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), +e: M.Yes(S.listed(S.left_22(), S.drawing_of(d))), +size: M.Yes(Nat.is_le(PF.area(d), 23n)), +one: M.Yes(OI.single(d)), +nc: M.Yes(Bool.not(C.crossed(d))), +nt: {TG.tapped(d) == False{} : Bool}, +h: {B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(Rate.per_tick(T.wanted_of(q)), n, CL.makers(d)) == k : Bool}, b: AB.Built(q, d, n)) -> Empty:
  match k:
    case True{}:
      +wd = {J.of_fit(q, d, n, h) : CL.Worked(q, d, n)}
      Co.refuted(q, d, n, want, pn, al, e, size, one, nc, nt, wd, AB.Built(q, d, n), v => AB.built_works(q, d, n, v), x => v => s(q, d, n, want, pn, al, one, wd, listed(q, d, n, want, pn, al, one, nc, nt, wd, x), v), b)
    case False{}:
      M.clash((%h : M.Yes(_)
        J.fit_of(q, d, n, CL.worked(q, d, n, AB.built_works(q, d, n, b)))))

def tap_go(k: Bool, s: ListedBuilt(), +q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: M.Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), +e: M.Yes(S.listed(S.left_22(), S.drawing_of(d))), +size: M.Yes(Nat.is_le(PF.area(d), 23n)), +one: M.Yes(OI.single(d)), +nc: M.Yes(Bool.not(C.crossed(d))), +h: {TG.tapped(d) == k : Bool}, b: AB.Built(q, d, n)) -> Empty:
  match k:
    case True{}:
      Tap.no_tapped(q, d, n, want, pn, al, AB.built_works(q, d, n, b), h)
    case False{}:
      fit_go(B.legal(d, M.split(q, Nat.sub(n, 1n))) && H.ample(Rate.per_tick(T.wanted_of(q)), n, CL.makers(d)), s, q, d, n, want, pn, al, e, size, one, nc, h, {==}, b)

def cross_go(k: Bool, s: ListedBuilt(), x: CB.CrossedBuilt(), +q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: M.Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), +e: M.Yes(S.listed(S.left_22(), S.drawing_of(d))), +size: M.Yes(Nat.is_le(PF.area(d), 23n)), +one: M.Yes(OI.single(d)), +h: {C.crossed(d) == k : Bool}, b: AB.Built(q, d, n)) -> Empty:
  match k:
    case True{}:
      x(q, d, n, want, pn, al, e, size, one, h, b)
    case False{}:
      tap_go(TG.tapped(d), s, q, d, n, want, pn, al, e, size, one, (%Equal.sym(Bool, C.crossed(d), False{}, h) : M.Yes(Bool.not(_))
        {==}), {==}, b)

def one_go(k: Bool, s: ListedBuilt(), x: CB.CrossedBuilt(), +q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: M.Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), +e: M.Yes(S.listed(S.left_22(), S.drawing_of(d))), +size: M.Yes(Nat.is_le(PF.area(d), 23n)), +h: {OI.single(d) == k : Bool}, b: AB.Built(q, d, n)) -> Empty:
  match k:
    case True{}:
      cross_go(C.crossed(d), s, x, q, d, n, want, pn, al, e, size, h, {==}, b)
    case False{}:
      M.clash((%h : M.Yes(_)
        OI.one_each(q, d, n, pn, size, AB.built_works(q, d, n, b))))

# No listed print of at most 23 tiles works in every building order, from those two open arguments.
def small_listed(s: ListedBuilt(), x: CB.CrossedBuilt()) -> AB.SmallBuilt():
  +q => +d => +n => +want => +pn => +al => b => +e => +size => one_go(OI.single(d), s, x, q, d, n, want, pn, al, e, size, {==}, b)
