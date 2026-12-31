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
# coal and the sand stand for that are due but not in the print; a coal is
# worth 40 m, a sand 20 m. wc, ws: the coal and the sand that wait at the inlets.
type Spot is Data:
  Spot{f: Du.Fix, m: Nat, owed: Nat, b: F.Beat, c: Nat, z: F.Z, lag: Nat, gc: Nat, gs: Nat, wc: Nat, ws: Nat}

def s_f(x: Spot) -> Du.Fix:
  match x:
    case Spot{f, m, owed, b, c, z, lag, gc, gs, wc, ws}:
      f

def s_m(x: Spot) -> Nat:
  match x:
    case Spot{f, m, owed, b, c, z, lag, gc, gs, wc, ws}:
      m

def s_owed(x: Spot) -> Nat:
  match x:
    case Spot{f, m, owed, b, c, z, lag, gc, gs, wc, ws}:
      owed

def s_b(x: Spot) -> F.Beat:
  match x:
    case Spot{f, m, owed, b, c, z, lag, gc, gs, wc, ws}:
      b

def s_c(x: Spot) -> Nat:
  match x:
    case Spot{f, m, owed, b, c, z, lag, gc, gs, wc, ws}:
      c

def s_z(x: Spot) -> F.Z:
  match x:
    case Spot{f, m, owed, b, c, z, lag, gc, gs, wc, ws}:
      z

def s_lag(x: Spot) -> Nat:
  match x:
    case Spot{f, m, owed, b, c, z, lag, gc, gs, wc, ws}:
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
    case Spot{+f, +m, +owed, +b, +c, +z, +lag, +gc, +gs, +wc, +ws}:
      Spot{f, m, owed, b, c, Ff.after(Du.env(f, b, c), ev, z), Nat.sub(lag, Nat.mul(m, works(ev))), gc, gs, wc, ws}

# ev is what the block does that is visited now; it wasn't visited in this tick before.
# rest: who is still listed after it. Facts: the order, the silicon, the belts' lanes.
def Visit(+ev: Ff.Ev, +x: Spot) -> Data:
  M.Both(Ff.Does(env(x), ev, s_z(x)), M.Both({L.count(F.z_done(s_z(x)), Ff.at(ev)) == 0n : Nat},
    Sigma<&2, &2, +List<Nat>, +rest => Ff.Facts(env(x), Ff.core(s_z(x)), F.z_done(s_z(x)), Con{Ff.at(ev), rest})>))

# ---- The next tick ----

# r8, k8: the coal that waits and that came in, s: the coal belt then, woke: it slept;
# r9, k9: the same for sand; hc, hs: what gc and gs become.
type Feed is Data:
  Feed{r8: Nat, k8: Nat, s: F.Strip, woke: Bool, r9: Nat, k9: Nat, hc: Nat, hs: Nat}

def Fed(+f: Du.Fix, +m: Nat, +owed: Nat, +b: F.Beat, +c: Nat, +z: F.Z, +gc: Nat, +gs: Nat, h: Feed) -> Type:
  match h:
    case Feed{+r8, +k8, +s, +woke, +r9, +k9, +hc, +hs}:
      In.InGrew(M.Coal{}, 13n, Co.d_o(Du.f_d(f)), Co.d_v(Du.f_d(f)), k8, F.z_k(z), s, woke) &
        (Sd.Kept(k9, F.k_n(F.z_y(z))) &
          (Arr.Arrival(gc, owed, Nat.mul(m, 40n), k8, hc, CoalFull(f, b, c, z, s)) &
            Arr.Arrival(gs, owed, Nat.mul(m, 20n), k9, hs, T.Le(10n, Nat.add(k9, F.k_n(F.z_y(z)))))))

# No coal came in any more: the belt's last item was too near, or there is less room now.
def CoalFull(+f: Du.Fix, +b: F.Beat, +c: Nat, +z: F.Z, +s: F.Strip) -> Data:
  In.CoalShut(Po.dock(f, b, c, z, Nil{}), F.s_load(s))

# The first moment of the tick after one that ended with z. b, c: of the new tick.
def begun(+f: Du.Fix, +m: Nat, +owed: Nat, +b: F.Beat, +c: Nat, +z: F.Z, +lag: Nat, h: Feed) -> Spot:
  match h:
    case Feed{+r8, +k8, +s, +woke, +r9, +k9, +hc, +hs}:
      Spot{f, m, owed, b, c, Tk.z_in(z, s, k9), Nat.add(lag, owed), hc, hs, Nat.min(r8, 5n), Nat.min(r9, 5n)}

def turned(x: Spot, +h: Feed) -> Spot:
  match x:
    case Spot{+f, +m, +owed, +b, +c, +z, +lag, +gc, +gs, +wc, +ws}:
      begun(f, m, owed, F.after(b), B.later(c), z, lag, h)

# Everyone was visited who isn't asleep, and it is fed.
def Turn(x: Spot, +h: Feed) -> Type:
  match x:
    case Spot{+f, +m, +owed, +b, +c, +z, +lag, +gc, +gs, +wc, +ws}:
      Ff.Facts(Du.env(f, b, c), Ff.core(z), F.z_done(z), Nil{}) & Fed(f, m, owed, F.after(b), B.later(c), z, gc, gs, h)

# ---- What each half shows ----

# I: what a half keeps. Fine: what the coal half promises the sand half about a visit.

def Starts(~I: Spot -> Data) -> Type:
  @+f:Du.Fix -> @+m:Nat -> @+owed:Nat -> @+h:Feed -> @+p:Par(begun(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), 0n, h)) ->
    @fed:Fed(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), 0n, 0n, h) -> I(begun(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), 0n, h))

def CoalVisits(~Coal: Spot -> Data, ~Sand: Spot -> Data, ~Fine: Ff.Ev -> Spot -> Data) -> Type:
  @+x:Spot -> @+ev:Ff.Ev -> @+p:Par(x) -> @+c:Coal(x) -> @+s:Sand(x) -> @+v:Visit(ev, x) -> M.Both(Coal(visited(ev, x)), Fine(ev, x))

def SandVisits(~Sand: Spot -> Data, ~Fine: Ff.Ev -> Spot -> Data) -> Type:
  @+x:Spot -> @+ev:Ff.Ev -> @+p:Par(x) -> @+s:Sand(x) -> @+v:Visit(ev, x) -> @+g:Fine(ev, x) -> Sand(visited(ev, x))

def Turns(~I: Spot -> Data) -> Type:
  @+x:Spot -> @+h:Feed -> @+p:Par(x) -> @+i:I(x) -> @t:Turn(x, h) -> I(turned(x, h))

# The smelters are at most 1025 ticks behind, and one more for each that is not visited yet.
def Bounds(~Sand: Spot -> Data) -> Type:
  @+x:Spot -> @+p:Par(x) -> @+s:Sand(x) -> T.Le(s_lag(x), Nat.mul(1030n, s_m(x)))
