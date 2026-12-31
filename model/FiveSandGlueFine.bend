import Base
import ./Blocks.bend as B
import ./FiveBoard.bend as P
import ./FiveEnd.bend as En5
import ./FiveFacts.bend as Ff
import ./FiveOven.bend as Ov
import ./FiveSand.bend as S
import ./FiveSandGlue.bend as G
import ./FiveState.bend as F
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T

# What the coal half has to show of a visit for the sand half.
# Written by explore/other/bend/gluez.py.

# The main line of FiveSand after a visit in which the smelter w stood still.
def MainAt(w: F.Who, +tm: M.Timing, +b: F.Beat, m: G.Mem, s: G.See) -> Data:
  match w m s:
    case F.L{} G.Mem{+n, +c, +x6, +x8, +u6, +u8, +w} G.See{+sl, +fl, +vl, +sh, +fh, +vh, +sa, +fa, +va, +sr, +fr, +vr, +se, +fe, +ve, +q, +y, +vy, +vp, +t, +u, +vu, +o, +vo}:
      S.Main(Nat.add(Nat.mul(20n, sl), Nat.add(fl, Nat.add(1n, vl))), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), Nat.add(1n, n), c, x6, x8, u6, u8, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t)
    case F.H{} G.Mem{+n, +c, +x6, +x8, +u6, +u8, +w} G.See{+sl, +fl, +vl, +sh, +fh, +vh, +sa, +fa, +va, +sr, +fr, +vr, +se, +fe, +ve, +q, +y, +vy, +vp, +t, +u, +vu, +o, +vo}:
      S.Main(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, Nat.add(1n, vh))), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), Nat.add(1n, n), c, x6, x8, u6, u8, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t)
    case F.A{} G.Mem{+n, +c, +x6, +x8, +u6, +u8, +w} G.See{+sl, +fl, +vl, +sh, +fh, +vh, +sa, +fa, +va, +sr, +fr, +vr, +se, +fe, +ve, +q, +y, +vy, +vp, +t, +u, +vu, +o, +vo}:
      S.Main(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, Nat.add(1n, va))), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), Nat.add(1n, n), c, x6, x8, u6, u8, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t)
    case F.R{} G.Mem{+n, +c, +x6, +x8, +u6, +u8, +w} G.See{+sl, +fl, +vl, +sh, +fh, +vh, +sa, +fa, +va, +sr, +fr, +vr, +se, +fe, +ve, +q, +y, +vy, +vp, +t, +u, +vu, +o, +vo}:
      S.Main(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, Nat.add(1n, vr))), Nat.add(Nat.mul(20n, se), Nat.add(fe, ve)), Nat.add(1n, n), c, x6, x8, u6, u8, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t)
    case F.E{} G.Mem{+n, +c, +x6, +x8, +u6, +u8, +w} G.See{+sl, +fl, +vl, +sh, +fh, +vh, +sa, +fa, +va, +sr, +fr, +vr, +se, +fe, +ve, +q, +y, +vy, +vp, +t, +u, +vu, +o, +vo}:
      S.Main(Nat.add(Nat.mul(20n, sl), Nat.add(fl, vl)), Nat.add(Nat.mul(20n, sh), Nat.add(fh, vh)), Nat.add(Nat.mul(20n, sa), Nat.add(fa, va)), Nat.add(Nat.mul(20n, sr), Nat.add(fr, vr)), Nat.add(Nat.mul(20n, se), Nat.add(fe, Nat.add(1n, ve))), Nat.add(1n, n), c, x6, x8, u6, u8, q, Nat.add(y, w), G.tens(b, vy, y), G.heap(vp), t)

# A smelter that stands still in this visit has less than two sand, or the main line holds after it.
def FineAt(+en: Ff.Env, ev: Ff.Ev, +z: F.Z, +m: G.Mem) -> Data:
  match ev:
    case Ff.Cook{+w, +o}:
      G.Fine(Ov.o_d(o), F.p_sand(F.pot(w, z)), MainAt(w, Ff.e_t(en), Ff.e_b(en), m, G.see(Ff.e_l(en), z)))
    case o:
      Unit

# 1 for a smelter.
def oven(ev: Ff.Ev) -> Nat:
  match ev:
    case Ff.Cook{w, o}:
      1n
    case o:
      0n
