import Base
import ./Arrive.bend as Arr
import ./Blocks.bend as B
import ./FiveDusk.bend as Du
import ./FiveFacts.bend as Ff
import ./FiveIn.bend as In
import ./FiveKay.bend as Co
import ./FiveOven.bend as Ov
import ./FivePour.bend as Po
import ./FiveSandIn.bend as Sd
import ./FiveNew.bend as Nw
import ./FiveState.bend as F
import ./FiveTick.bend as Tk
import ./Law.bend as L
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# The seam of the print with five smelters: what the halves for coal and for
# sand have to show about it, and what they get. Statements only. SEAM.md
# explains it.

# ---- A moment in a tick ----

# f: timing, luck and the belts' measures. m: the parts of one smelter-tick,
# owed: the parts asked for in a tick, at most 5 m. b, c: the beat of the phase
# conveyor in this tick, and the number of the tick before it (0..19). z: the print.
# lag: the parts of work the smelters are behind. gc, gs: the work, in parts, that the
# coal and the sand stand for that are due but not in the print yet, what waits
# at the inlets included; a coal is worth 40 m, a sand 20 m.
type Spot is Data:
  Spot{f: Du.Fix, m: Nat, owed: Nat, b: F.Beat, c: Nat, z: F.Z, lag: Nat, gc: Nat, gs: Nat}

def s_f(x: Spot) -> Du.Fix:
  match x:
    case Spot{f, m, owed, b, c, z, lag, gc, gs}:
      f

def s_m(x: Spot) -> Nat:
  match x:
    case Spot{f, m, owed, b, c, z, lag, gc, gs}:
      m

def s_owed(x: Spot) -> Nat:
  match x:
    case Spot{f, m, owed, b, c, z, lag, gc, gs}:
      owed

def s_b(x: Spot) -> F.Beat:
  match x:
    case Spot{f, m, owed, b, c, z, lag, gc, gs}:
      b

def s_c(x: Spot) -> Nat:
  match x:
    case Spot{f, m, owed, b, c, z, lag, gc, gs}:
      c

def s_z(x: Spot) -> F.Z:
  match x:
    case Spot{f, m, owed, b, c, z, lag, gc, gs}:
      z

def s_lag(x: Spot) -> Nat:
  match x:
    case Spot{f, m, owed, b, c, z, lag, gc, gs}:
      lag

def env(+x: Spot) -> Ff.Env:
  Du.env(s_f(x), s_b(x), s_c(x))

# What is true of the numbers in every run.
def Par(+x: Spot) -> Data:
  M.Both(Du.Firm(s_f(x)), M.Both(T.Le(1n, s_m(x)), M.Both(T.Le(s_owed(x), Nat.mul(5n, s_m(x))), T.Le(s_c(x), 19n))))

# ---- A visit ----

# 1 if a smelter works in this visit, else 0.
def works(ev: Ff.Ev) -> Nat:
  match ev:
    case Ff.Cook{w, o}:
      Ov.o_d(o)
    case o:
      0n

def visited(+ev: Ff.Ev, x: Spot) -> Spot:
  match x:
    case Spot{+f, +m, +owed, +b, +c, +z, +lag, +gc, +gs}:
      Spot{f, m, owed, b, c, Ff.after(Du.env(f, b, c), ev, z), Nat.sub(lag, Nat.mul(m, works(ev))), gc, gs}

# ev is what the block does that is visited now; it wasn't visited in this tick before.
# rest: who is still listed after it. Facts: the order, the silicon, the belts' lanes.
def Visit(+ev: Ff.Ev, +x: Spot) -> Data:
  M.Both(Ff.Does(env(x), ev, s_z(x)), M.Both({L.count(F.z_done(s_z(x)), Ff.at(ev)) == 0n : Nat},
    Sigma<&2, &2, +List<Nat>, +rest => Ff.Facts(env(x), Ff.core(s_z(x)), F.z_done(s_z(x)), Con{Ff.at(ev), rest})>))

# ---- The next tick ----

# k8: the coal that came in, s: the coal belt then, woke: it slept; k9: the sand
# that came in; hc, hs: what gc and gs become.
type Feed is Data:
  Feed{k8: Nat, s: F.Strip, woke: Bool, k9: Nat, hc: Nat, hs: Nat}

# No coal came in any more: the belt's last item was too near, or there is less room now.
def CoalFull(+f: Du.Fix, +b: F.Beat, +c: Nat, +z: F.Z, +s: F.Strip) -> Data:
  In.CoalShut(Po.dock(f, b, c, z, Nil{}), F.s_load(s))

# Arrive.Arrival, so that it can be used more than once.
def Came(+g: Nat, +owed: Nat, +q: Nat, +k: Nat, +h: Nat, -Shut: Data) -> Data:
  M.Both(T.Le(h, Nat.mul(5n, q)),
    St.OneOf(M.Both(T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, q))), M.Both(St.OneOf({h == 0n : Nat}, T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, owed))), St.OneOf(T.Le(1n+h, q), Shut))),
      M.Both({h == Nat.mul(5n, q) : Nat}, M.Both(T.Le(1n+Nat.add(Nat.mul(5n, q), Nat.mul(k, q)), Nat.add(g, owed)), Shut))))

def either(-X: Data, -Y: Data, h: X | Y) -> St.OneOf(X, Y):
  match h:
    case Inl{a}:
      Inl{a}
    case Inr{a}:
      Inr{a}

def came_how(+g: Nat, +owed: Nat, +q: Nat, +k: Nat, +h: Nat, -Shut: Data,
  x: (T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, q))) & (({h == 0n : Nat} | T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, owed))) & (T.Le(1n+h, q) | Shut))) | ({h == Nat.mul(5n, q) : Nat} & (T.Le(1n+Nat.add(Nat.mul(5n, q), Nat.mul(k, q)), Nat.add(g, owed)) & Shut))) ->
    St.OneOf(M.Both(T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, q))), M.Both(St.OneOf({h == 0n : Nat}, T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, owed))), St.OneOf(T.Le(1n+h, q), Shut))),
      M.Both({h == Nat.mul(5n, q) : Nat}, M.Both(T.Le(1n+Nat.add(Nat.mul(5n, q), Nat.mul(k, q)), Nat.add(g, owed)), Shut))):
  match x:
    case Inl{y}:
      (a, r) = y
      (b, c) = r
      Inl{(a, (either({h == 0n : Nat}, T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, owed)), b), either(T.Le(1n+h, q), Shut, c)))}
    case Inr{y}:
      (a, r) = y
      (b, c) = r
      Inr{(a, (b, c))}

def came(+g: Nat, +owed: Nat, +q: Nat, +k: Nat, +h: Nat, -Shut: Data, a: Arr.Arrival(g, owed, q, k, h, Shut)) -> Came(g, owed, q, k, h, Shut):
  (low, x) = a
  (low, came_how(g, owed, q, k, h, Shut, x))

def Fed(+f: Du.Fix, +m: Nat, +owed: Nat, +b: F.Beat, +c: Nat, +z: F.Z, +gc: Nat, +gs: Nat, h: Feed) -> Data:
  match h:
    case Feed{+k8, +s, +woke, +k9, +hc, +hs}:
      M.Both(In.InGrew(M.Coal{}, 13n, Co.d_o(Du.f_d(f)), Co.d_v(Du.f_d(f)), k8, F.z_k(z), s, woke),
        M.Both(Sd.Kept(k9, F.k_n(F.z_y(z))),
          M.Both(Came(gc, owed, Nat.mul(m, 40n), k8, hc, CoalFull(f, b, c, z, s)),
            Came(gs, owed, Nat.mul(m, 20n), k9, hs, T.Le(10n, Nat.add(k9, F.k_n(F.z_y(z))))))))

# The first moment of the tick after one that ended with z. b, c: of the new tick.
def begun(+f: Du.Fix, +m: Nat, +owed: Nat, +b: F.Beat, +c: Nat, +z: F.Z, +lag: Nat, h: Feed) -> Spot:
  match h:
    case Feed{+k8, +s, +woke, +k9, +hc, +hs}:
      Spot{f, m, owed, b, c, Tk.z_in(z, s, k9), Nat.add(lag, owed), hc, hs}

def turned(x: Spot, +h: Feed) -> Spot:
  match x:
    case Spot{+f, +m, +owed, +b, +c, +z, +lag, +gc, +gs}:
      begun(f, m, owed, F.after(b), B.later(c), z, lag, h)

# Everyone was visited who isn't asleep, and it is fed.
def Turn(x: Spot, +h: Feed) -> Data:
  match x:
    case Spot{+f, +m, +owed, +b, +c, +z, +lag, +gc, +gs}:
      M.Both(Ff.Facts(Du.env(f, b, c), Ff.core(z), F.z_done(z), Nil{}), Fed(f, m, owed, F.after(b), B.later(c), z, gc, gs, h))

# ---- What each half shows ----

# I: what a half keeps. Fine: what the coal half promises the sand half about a visit.

# The lag starts at 195 m, 39 steps for each smelter: so what is lost when it is cut
# off at 0 never has to be counted.
def Starts(~I: Spot -> Data) -> Type:
  @+f:Du.Fix -> @+m:Nat -> @+owed:Nat -> @+h:Feed -> @+p:Par(begun(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), Nat.mul(195n, m), h)) ->
    @+fed:Fed(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), 0n, 0n, h) -> I(begun(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), Nat.mul(195n, m), h))

def CoalVisits(~Coal: Spot -> Data, ~Sand: Spot -> Data, ~Fine: Ff.Ev -> Spot -> Data) -> Type:
  @+x:Spot -> @+ev:Ff.Ev -> @+p:Par(x) -> @+c:Coal(x) -> @+s:Sand(x) -> @+v:Visit(ev, x) -> M.Both(Coal(visited(ev, x)), Fine(ev, x))

def SandVisits(~Sand: Spot -> Data, ~Fine: Ff.Ev -> Spot -> Data) -> Type:
  @+x:Spot -> @+ev:Ff.Ev -> @+p:Par(x) -> @+s:Sand(x) -> @+v:Visit(ev, x) -> @+g:Fine(ev, x) -> Sand(visited(ev, x))

def Turns(~I: Spot -> Data) -> Type:
  @+x:Spot -> @+h:Feed -> @+p:Par(x) -> @+i:I(x) -> @+t:Turn(x, h) -> I(turned(x, h))

# At most 1225 ticks behind, the 195 of the start included, and one more for each smelter that is not visited yet.
def Bounds(~Sand: Spot -> Data) -> Type:
  @+x:Spot -> @+p:Par(x) -> @+s:Sand(x) -> T.Le(s_lag(x), Nat.mul(1230n, s_m(x)))
