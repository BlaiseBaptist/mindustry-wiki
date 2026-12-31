import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Flow.bend as Fl
import ./Handover.bend as H
import ./Game.bend as Game
import ./Last.bend as La
import ./LastBoarded.bend as BO
import ./LastBright.bend as BR
import ./LastCheck.bend as V
import ./LastFits.bend as Fi
import ./LastGood.bend as GO
import ./LastLeaky.bend as LE
import ./LastShape.bend as N
import ./LastStep.bend as E
import ./LastStripTrail.bend as Q
import ./LastWorks.bend as WO
import ./Law.bend as L
import ./Machine.bend as M
import ./NoTight.bend as NT
import ./OneInlet.bend as OI
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Served.bend as Se
import ./SharedSize.bend as S
import ./Timing.bend as T
import ./TapGiven.bend as TG
import ./Tight.bend as Ti
import ./Yield.bend as Y

# What search gives for four needed smelters on at most 23 tiles (LastSmall.Small). A listed print that serves its four
# smelters, with one inlet for coal and one for sand, no crossed inlet and no tap, has a tight pair of tiles, which never
# works (NoTight), or it stands on the strip of 11 x 2, and there coal or sand has a trail from its inlet to an outlet.
# All of it is about the print alone. So one join takes a refutation of L.works and one of a stronger claim, such as
# "works in every building order".

# t: which of the ten drawings. Shaped: the box is the strip's, and the smelters stand at its corners. Fits, good and Leaky
# are about E.view: what stands on the six tiles left free, whatever the order of the tiles, inlets and outlets.
def OnStrip(d: B.Design) -> Type:
  match d:
    case B.Design{B.Layout{w, h, +tiles}, +ins, +outs, grid}:
      &t:N.Ten -> (N.Shaped(t, tiles) & (C.All(tiles, ins, outs) & (V.Fits(E.view(N.env(t, tiles, ins, outs)), Fi.full(t)) & (M.Yes(V.good(N.foot(t), BR.lamps(t), E.view(N.env(t, tiles, ins, outs)))) & V.Leaky(N.foot(t), E.view(N.env(t, tiles, ins, outs)))))))

# ---- The size ----

def sizes() -> +List<Nat>:
  [19n, 20n, 21n, 23n]

def size_of(a: Nat, +lo: M.Yes(Nat.is_le(19n, a)), +hi: M.Yes(Nat.is_le(a, 23n))) -> M.Yes(B.has_nat(sizes(), a)) | {a == 22n : Nat}:
  match a:
    case 0n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 0n)) | {0n == 22n : Nat}, M.clash(lo))
    case 1n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 1n)) | {1n == 22n : Nat}, M.clash(lo))
    case 2n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 2n)) | {2n == 22n : Nat}, M.clash(lo))
    case 3n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 3n)) | {3n == 22n : Nat}, M.clash(lo))
    case 4n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 4n)) | {4n == 22n : Nat}, M.clash(lo))
    case 5n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 5n)) | {5n == 22n : Nat}, M.clash(lo))
    case 6n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 6n)) | {6n == 22n : Nat}, M.clash(lo))
    case 7n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 7n)) | {7n == 22n : Nat}, M.clash(lo))
    case 8n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 8n)) | {8n == 22n : Nat}, M.clash(lo))
    case 9n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 9n)) | {9n == 22n : Nat}, M.clash(lo))
    case 10n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 10n)) | {10n == 22n : Nat}, M.clash(lo))
    case 11n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 11n)) | {11n == 22n : Nat}, M.clash(lo))
    case 12n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 12n)) | {12n == 22n : Nat}, M.clash(lo))
    case 13n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 13n)) | {13n == 22n : Nat}, M.clash(lo))
    case 14n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 14n)) | {14n == 22n : Nat}, M.clash(lo))
    case 15n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 15n)) | {15n == 22n : Nat}, M.clash(lo))
    case 16n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 16n)) | {16n == 22n : Nat}, M.clash(lo))
    case 17n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 17n)) | {17n == 22n : Nat}, M.clash(lo))
    case 18n:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 18n)) | {18n == 22n : Nat}, M.clash(lo))
    case 19n:
      Inl{{==}}
    case 20n:
      Inl{{==}}
    case 21n:
      Inl{{==}}
    case 22n:
      Inr{{==}}
    case 23n:
      Inl{{==}}
    case 24n++m:
      Empty.absurd(M.Yes(B.has_nat(sizes(), 24n+m)) | {24n+m == 22n : Nat}, M.clash(hi))

def clean() -> S.Clean(13n, 4n, False{}, sizes(), Fl.spare_4()):
  {==}

def none_left() -> M.Yes(Ti.shut_all(Fl.spare_4(), 13n, sizes(), Nil{})):
  {==}

def tight_of(+d: B.Design, x: Fl.Bits(Ti.Tighten(d), S.listed(Nil{}, S.drawing_of(d)))) -> Ti.Tighten(d):
  match x:
    case Inl{t}:
      t
    case Inr{e}:
      Empty.absurd(Ti.Tighten(d), M.clash(e))

# ---- On the strip ----

def Ample(+q: Rate.Request, +d: B.Design, +n: Nat) -> Data:
  M.Yes(H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)))

def strip_at(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +n: Nat, +al: C.All(tiles, ins, outs), +a: WO.Asked(q, B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, n), +one: M.Yes(OI.single(B.Design{B.Layout{w, h, tiles}, ins, outs, grid})), +nt: {TG.tapped(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}) == False{} : Bool}, +t: N.Ten, +sh: N.Shaped(t, tiles)) -> OnStrip(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}):
  +g = {N.ground(t, tiles, ins, outs, al, sh) : Q.Ground(N.env(t, tiles, ins, outs), 1n+N.wide(t), 1n+N.high(t))}
  (t, (sh, (al, (BO.fits(t, tiles, ins, outs, g, C.world(tiles, ins, outs, al)), (GO.good(t, w, h, tiles, ins, outs, grid, q, n, sh, al, a, one, nt), LE.leaky(t, w, h, tiles, ins, outs, grid, q, n, sh, al, a, one, nt))))))

def strip_go(+w: Nat, +h: Nat, +tiles: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +q: Rate.Request, +n: Nat, +al: C.All(tiles, ins, outs), +a: WO.Asked(q, B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, n), +one: M.Yes(OI.single(B.Design{B.Layout{w, h, tiles}, ins, outs, grid})), +nt: {TG.tapped(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}) == False{} : Bool}, s: N.Shape(tiles)) -> OnStrip(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}):
  (+t, sh) = s
  strip_at(w, h, tiles, ins, outs, grid, q, n, al, a, one, nt, t, sh)

def strip(d: B.Design, +q: Rate.Request, +n: Nat, +a: WO.Asked(q, d, n), +lg: M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), +nc: M.Yes(Bool.not(C.crossed(d))), +e: M.Yes(S.listed(S.left_22(), S.drawing_of(d))), +one: M.Yes(OI.single(d)), +nt: {TG.tapped(d) == False{} : Bool}, +ar: {PF.area(d) == 22n : Nat}) -> OnStrip(d):
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +outs, +grid}:
      +r = {M.split(q, Nat.sub(n, 1n)) : Rate.Request}
      strip_go(w, h, tiles, ins, outs, grid, q, n, C.all_of(w, h, tiles, ins, outs, grid, r, lg, C.tidy_uncrossed(B.Design{B.Layout{w, h, tiles}, ins, outs, grid}, r, lg, nc)), a, one, nt, N.shape_of(tiles, ar, e))

def pos(a: Nat, +h: M.Yes(Nat.is_le(4n, a))) -> M.Yes(Nat.is_lt(0n, a)):
  match a:
    case 0n:
      h
    case 1n++m:
      {==}

def by_size(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: M.Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), +e: M.Yes(S.listed(S.left_22(), S.drawing_of(d))), +size: M.Yes(Nat.is_le(PF.area(d), 23n)), +one: M.Yes(OI.single(d)), +nc: M.Yes(Bool.not(C.crossed(d))), +nt: {TG.tapped(d) == False{} : Bool}, +wd: CL.Worked(q, d, n),
    +lg: M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))), +hk: M.Yes(Nat.is_le(S.smelters_of(d), C.makers(d))), +p: M.Yes(Nat.is_le(4n, PF.powered(d))), x: M.Yes(B.has_nat(sizes(), PF.area(d))) | {PF.area(d) == 22n : Nat}) -> Ti.Tighten(d) | OnStrip(d):
  match x:
    case Inl{+m}:
      Inl{tight_of(d, Ti.left_for(d, M.split(q, Nat.sub(n, 1n)), 4n, 13n, {==}, sizes(), Fl.spare_4(), Nil{}, clean(), none_left(), lg, pos(PF.powered(d), p), La.four_stand(d, e), hk, m, A.le_trans(PF.area(d), 23n, 27n, size, {==})))}
    case Inr{+ar}:
      Inr{strip(d, q, n, (want, (pn, (al, (nc, wd)))), lg, nc, e, one, nt, ar)}

def legal_of(+q: Rate.Request, +d: B.Design, +n: Nat, w: CL.Worked(q, d, n)) -> M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n)))):
  (a, b) = w
  a

# The law: every listed print of at most 23 tiles that serves its four needed smelters.
def columns(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: M.Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), +e: M.Yes(S.listed(S.left_22(), S.drawing_of(d))), +size: M.Yes(Nat.is_le(PF.area(d), 23n)), +one: M.Yes(OI.single(d)), +nc: M.Yes(Bool.not(C.crossed(d))), +nt: {TG.tapped(d) == False{} : Bool}, +wd: CL.Worked(q, d, n), +am: Ample(q, d, n)) -> Ti.Tighten(d) | OnStrip(d):
  +lg = {legal_of(q, d, n, wd) : M.Yes(B.legal(d, M.split(q, Nat.sub(n, 1n))))}
  +hk = {Se.enough(q, d, n, C.makers(d), want, pn, al, am) : M.Yes(Nat.is_le(S.smelters_of(d), C.makers(d)))}
  +p = {A.le_trans(4n, C.makers(d), PF.powered(d), A.le_trans(4n, S.smelters_of(d), C.makers(d), La.four_stand(d, e), hk), Fl.makers_pf(d)) : M.Yes(Nat.is_le(4n, PF.powered(d)))}
  by_size(q, d, n, want, pn, al, e, size, one, nc, nt, wd, lg, hk, p, size_of(PF.area(d), S.at_least(M.split(q, Nat.sub(n, 1n)), d, 4n, {==}, p, lg), size))

# ---- The join ----

def ample_of(+q: Rate.Request, +d: B.Design, +n: Nat, w: C.Worked(q, d, n)) -> Ample(q, d, n):
  (a, b) = w
  b

def end_go(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: M.Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), -claim: Type, to: claim -> L.works(q, d, n), no: OnStrip(d) -> claim -> Empty, c: claim, x: Ti.Tighten(d) | OnStrip(d)) -> Empty:
  match x:
    case Inl{t}:
      NT.no_tight_holds()(q, d, n, want, pn, al, to(c), t)
    case Inr{s}:
      no(s, c)

def join_go(b: Bool, +q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: M.Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), +e: M.Yes(S.listed(S.left_22(), S.drawing_of(d))), +size: M.Yes(Nat.is_le(PF.area(d), 23n)), +one: M.Yes(OI.single(d)), +nc: M.Yes(Bool.not(C.crossed(d))), +nt: {TG.tapped(d) == False{} : Bool}, +wd: CL.Worked(q, d, n),
    -claim: Type, to: claim -> L.works(q, d, n), no: OnStrip(d) -> claim -> Empty, c: claim, +h: {H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)) == b : Bool}) -> Empty:
  match b:
    case True{}:
      end_go(q, d, n, want, pn, al, claim, to, no, c, columns(q, d, n, want, pn, al, e, size, one, nc, nt, wd, h))
    case False{}:
      M.clash((%h : M.Yes(_)
        ample_of(q, d, n, C.worked(q, d, n, to(c)))))

# claim: L.works(q, d, n) itself, or more than that, such as LastAnyBuild.Built(q, d, n) with built_works for `to`.
# To refute it for a print as above it is enough to refute it on the strip.
def refuted(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pn: M.Yes(Nat.is_lt(0n, n)), +al: Fl.All_needed(q, d, n), +e: M.Yes(S.listed(S.left_22(), S.drawing_of(d))), +size: M.Yes(Nat.is_le(PF.area(d), 23n)), +one: M.Yes(OI.single(d)), +nc: M.Yes(Bool.not(C.crossed(d))), +nt: {TG.tapped(d) == False{} : Bool}, +wd: CL.Worked(q, d, n),
    -claim: Type, to: claim -> L.works(q, d, n), no: OnStrip(d) -> claim -> Empty, c: claim) -> Empty:
  join_go(H.ample(Rate.per_tick(T.wanted_of(q)), n, C.makers(d)), q, d, n, want, pn, al, e, size, one, nc, nt, wd, claim, to, no, c, {==})

# OPEN: no print with a trail on the strip works.
def Strip() -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> M.Yes(Nat.is_lt(0n, n)) -> Fl.All_needed(q, d, n) -> M.Yes(OI.single(d)) -> {TG.tapped(d) == False{} : Bool} -> CL.Worked(q, d, n) -> OnStrip(d) -> L.works(q, d, n) -> Empty

# RestJoin.Left of claude/bend2-rest, written out, from that one open argument.
def Left() -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> M.Yes(Nat.is_lt(0n, n)) -> Fl.All_needed(q, d, n) -> M.Yes(S.listed(S.left_22(), S.drawing_of(d))) -> M.Yes(Nat.is_le(PF.area(d), 23n)) ->
    M.Yes(OI.single(d)) -> M.Yes(Bool.not(C.crossed(d))) -> {TG.tapped(d) == False{} : Bool} -> CL.Worked(q, d, n) -> L.works(q, d, n) -> Empty

def left_from(s: Strip()) -> Left():
  +q => +d => +n => +want => +pn => +al => +e => +size => +one => +nc => +nt => +wd => w => refuted(q, d, n, want, pn, al, e, size, one, nc, nt, wd, L.works(q, d, n), v => v, x => v => s(q, d, n, want, pn, al, one, nt, wd, x, v), w)
