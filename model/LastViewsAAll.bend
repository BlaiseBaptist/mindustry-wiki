import Base
import ./Game.bend as Game
import ./LastBoard.bend as B
import ./LastCheck.bend as C
import ./LastSort.bend as S
import ./LastTreesA.bend as D
import ./Machine.bend as M
import ./LastViewsA.bend as T
import ./LastViewsA0.bend as P0
import ./LastViewsA1.bend as P1

# Drawing A: a good view that serves all four smelters lies in one of the boxes (`listed`).
# Printed by explore/rest/sort (emit.py); the kernel checks it.

def end9(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends9(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by9(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at9()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends9(), S.views_sound(P1.t9(), D.foot(), D.lamps(), T.at9(), T.ends9(), vs, fit, P1.ok9(), good, y), n => +h => z => end9(n, vs, good, h, z))

def end8(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends8(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by9(vs, good, h, y)
    case 1n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by8(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at8()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends8(), S.views_sound(P1.t8(), D.foot(), D.lamps(), T.at8(), T.ends8(), vs, fit, P1.ok8(), good, y), n => +h => z => end8(n, vs, good, h, z))

def end7(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends7(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by8(vs, good, h, y)
    case 1n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by7(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at7()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends7(), S.views_sound(P1.t7(), D.foot(), D.lamps(), T.at7(), T.ends7(), vs, fit, P1.ok7(), good, y), n => +h => z => end7(n, vs, good, h, z))

def end6(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends6(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by6(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at6()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends6(), S.views_sound(P1.t6(), D.foot(), D.lamps(), T.at6(), T.ends6(), vs, fit, P1.ok6(), good, y), n => +h => z => end6(n, vs, good, h, z))

def end5(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends5(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by5(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at5()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends5(), S.views_sound(P1.t5(), D.foot(), D.lamps(), T.at5(), T.ends5(), vs, fit, P1.ok5(), good, y), n => +h => z => end5(n, vs, good, h, z))

def end4(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends4(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by4(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at4()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends4(), S.views_sound(P0.t4(), D.foot(), D.lamps(), T.at4(), T.ends4(), vs, fit, P0.ok4(), good, y), n => +h => z => end4(n, vs, good, h, z))

def end3(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends3(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by3(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at3()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends3(), S.views_sound(P0.t3(), D.foot(), D.lamps(), T.at3(), T.ends3(), vs, fit, P0.ok3(), good, y), n => +h => z => end3(n, vs, good, h, z))

def end2(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends2(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by2(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at2()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends2(), S.views_sound(P0.t2(), D.foot(), D.lamps(), T.at2(), T.ends2(), vs, fit, P0.ok2(), good, y), n => +h => z => end2(n, vs, good, h, z))

def end1(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends1(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by1(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at1()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends1(), S.views_sound(P0.t1(), D.foot(), D.lamps(), T.at1(), T.ends1(), vs, fit, P0.ok1(), good, y), n => +h => z => end1(n, vs, good, h, z))

def end0(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends0(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by1(vs, good, h, y)
    case 1n:
      by2(vs, good, h, y)
    case 2n:
      by3(vs, good, h, y)
    case 3n:
      by4(vs, good, h, y)
    case 4n:
      by5(vs, good, h, y)
    case 5n:
      by6(vs, good, h, y)
    case 6n:
      by7(vs, good, h, y)
    case 7n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by0(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at0()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends0(), S.views_sound(P0.t0(), D.foot(), D.lamps(), T.at0(), T.ends0(), vs, fit, P0.ok0(), good, y), n => +h => z => end0(n, vs, good, h, z))

law listed:
  for +vs: +List<C.View>
  for +fit: C.Fits(vs, D.full())
  for +good: M.Yes(C.good(D.foot(), D.lamps(), vs))
  for y: S.Both(D.foot(), vs)
  C.Boxed(vs, T.boxes())

def listed(vs, fit, good, y):
  by0(vs, good, fit, y)
