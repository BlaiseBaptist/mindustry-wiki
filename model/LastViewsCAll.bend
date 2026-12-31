import Base
import ./Game.bend as Game
import ./LastBoard.bend as B
import ./LastCheck.bend as C
import ./LastSort.bend as S
import ./LastTreesC.bend as D
import ./Machine.bend as M
import ./LastViewsC.bend as T
import ./LastViewsC0.bend as P0
import ./LastViewsC1.bend as P1
import ./LastViewsC2.bend as P2
import ./LastViewsC3.bend as P3
import ./LastViewsC4.bend as P4
import ./LastViewsC5.bend as P5
import ./LastViewsC6.bend as P6
import ./LastViewsC7.bend as P7

# Drawing C: a good view that serves all four smelters lies in one of the boxes (`listed`).
# Printed by explore/rest/sort (emit.py); the kernel checks it.

def end75(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends75(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by75(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at75()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends75(), S.views_sound(P7.t75(), D.foot(), D.lamps(), T.at75(), T.ends75(), vs, fit, P7.ok75(), good, y), n => +h => z => end75(n, vs, good, h, z))

def end74(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends74(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by75(vs, good, h, y)
    case 1n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by74(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at74()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends74(), S.views_sound(P6.t74(), D.foot(), D.lamps(), T.at74(), T.ends74(), vs, fit, P6.ok74(), good, y), n => +h => z => end74(n, vs, good, h, z))

def end73(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends73(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by73(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at73()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends73(), S.views_sound(P6.t73(), D.foot(), D.lamps(), T.at73(), T.ends73(), vs, fit, P6.ok73(), good, y), n => +h => z => end73(n, vs, good, h, z))

def end72(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends72(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by73(vs, good, h, y)
    case 1n:
      by74(vs, good, h, y)
    case 2n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by72(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at72()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends72(), S.views_sound(P6.t72(), D.foot(), D.lamps(), T.at72(), T.ends72(), vs, fit, P6.ok72(), good, y), n => +h => z => end72(n, vs, good, h, z))

def end71(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends71(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by71(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at71()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends71(), S.views_sound(P6.t71(), D.foot(), D.lamps(), T.at71(), T.ends71(), vs, fit, P6.ok71(), good, y), n => +h => z => end71(n, vs, good, h, z))

def end70(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends70(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by70(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at70()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends70(), S.views_sound(P6.t70(), D.foot(), D.lamps(), T.at70(), T.ends70(), vs, fit, P6.ok70(), good, y), n => +h => z => end70(n, vs, good, h, z))

def end69(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends69(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by70(vs, good, h, y)
    case 1n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by69(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at69()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends69(), S.views_sound(P6.t69(), D.foot(), D.lamps(), T.at69(), T.ends69(), vs, fit, P6.ok69(), good, y), n => +h => z => end69(n, vs, good, h, z))

def end68(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends68(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by68(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at68()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends68(), S.views_sound(P6.t68(), D.foot(), D.lamps(), T.at68(), T.ends68(), vs, fit, P6.ok68(), good, y), n => +h => z => end68(n, vs, good, h, z))

def end67(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends67(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by67(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at67()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends67(), S.views_sound(P6.t67(), D.foot(), D.lamps(), T.at67(), T.ends67(), vs, fit, P6.ok67(), good, y), n => +h => z => end67(n, vs, good, h, z))

def end66(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends66(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by67(vs, good, h, y)
    case 1n:
      by68(vs, good, h, y)
    case 2n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by66(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at66()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends66(), S.views_sound(P6.t66(), D.foot(), D.lamps(), T.at66(), T.ends66(), vs, fit, P6.ok66(), good, y), n => +h => z => end66(n, vs, good, h, z))

def end65(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends65(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by65(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at65()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends65(), S.views_sound(P6.t65(), D.foot(), D.lamps(), T.at65(), T.ends65(), vs, fit, P6.ok65(), good, y), n => +h => z => end65(n, vs, good, h, z))

def end64(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends64(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by64(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at64()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends64(), S.views_sound(P6.t64(), D.foot(), D.lamps(), T.at64(), T.ends64(), vs, fit, P6.ok64(), good, y), n => +h => z => end64(n, vs, good, h, z))

def end63(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends63(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by64(vs, good, h, y)
    case 1n:
      by65(vs, good, h, y)
    case 2n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by63(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at63()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends63(), S.views_sound(P5.t63(), D.foot(), D.lamps(), T.at63(), T.ends63(), vs, fit, P5.ok63(), good, y), n => +h => z => end63(n, vs, good, h, z))

def end62(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends62(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by62(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at62()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends62(), S.views_sound(P5.t62(), D.foot(), D.lamps(), T.at62(), T.ends62(), vs, fit, P5.ok62(), good, y), n => +h => z => end62(n, vs, good, h, z))

def end61(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends61(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by61(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at61()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends61(), S.views_sound(P5.t61(), D.foot(), D.lamps(), T.at61(), T.ends61(), vs, fit, P5.ok61(), good, y), n => +h => z => end61(n, vs, good, h, z))

def end60(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends60(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by60(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at60()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends60(), S.views_sound(P5.t60(), D.foot(), D.lamps(), T.at60(), T.ends60(), vs, fit, P5.ok60(), good, y), n => +h => z => end60(n, vs, good, h, z))

def end59(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends59(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by59(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at59()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends59(), S.views_sound(P5.t59(), D.foot(), D.lamps(), T.at59(), T.ends59(), vs, fit, P5.ok59(), good, y), n => +h => z => end59(n, vs, good, h, z))

def end58(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends58(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by59(vs, good, h, y)
    case 1n:
      by60(vs, good, h, y)
    case 2n:
      by61(vs, good, h, y)
    case 3n:
      by62(vs, good, h, y)
    case 4n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by58(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at58()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends58(), S.views_sound(P5.t58(), D.foot(), D.lamps(), T.at58(), T.ends58(), vs, fit, P5.ok58(), good, y), n => +h => z => end58(n, vs, good, h, z))

def end57(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends57(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by57(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at57()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends57(), S.views_sound(P5.t57(), D.foot(), D.lamps(), T.at57(), T.ends57(), vs, fit, P5.ok57(), good, y), n => +h => z => end57(n, vs, good, h, z))

def end56(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends56(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by56(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at56()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends56(), S.views_sound(P5.t56(), D.foot(), D.lamps(), T.at56(), T.ends56(), vs, fit, P5.ok56(), good, y), n => +h => z => end56(n, vs, good, h, z))

def end55(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends55(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by56(vs, good, h, y)
    case 1n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by55(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at55()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends55(), S.views_sound(P5.t55(), D.foot(), D.lamps(), T.at55(), T.ends55(), vs, fit, P5.ok55(), good, y), n => +h => z => end55(n, vs, good, h, z))

def end54(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends54(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by55(vs, good, h, y)
    case 1n:
      by57(vs, good, h, y)
    case 2n:
      by58(vs, good, h, y)
    case 3n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by54(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at54()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends54(), S.views_sound(P4.t54(), D.foot(), D.lamps(), T.at54(), T.ends54(), vs, fit, P4.ok54(), good, y), n => +h => z => end54(n, vs, good, h, z))

def end53(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends53(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      (44n, h)
    case 1n:
      (45n, h)
    case 2n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by53(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at53()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends53(), S.views_sound(P4.t53(), D.foot(), D.lamps(), T.at53(), T.ends53(), vs, fit, P4.ok53(), good, y), n => +h => z => end53(n, vs, good, h, z))

def end52(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends52(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by53(vs, good, h, y)
    case 1n:
      (46n, h)
    case 2n:
      (47n, h)
    case 3n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by52(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at52()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends52(), S.views_sound(P4.t52(), D.foot(), D.lamps(), T.at52(), T.ends52(), vs, fit, P4.ok52(), good, y), n => +h => z => end52(n, vs, good, h, z))

def end51(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends51(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      (41n, h)
    case 1n:
      (42n, h)
    case 2n:
      (43n, h)
    case 3n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by51(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at51()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends51(), S.views_sound(P4.t51(), D.foot(), D.lamps(), T.at51(), T.ends51(), vs, fit, P4.ok51(), good, y), n => +h => z => end51(n, vs, good, h, z))

def end50(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends50(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      (38n, h)
    case 1n:
      (39n, h)
    case 2n:
      (40n, h)
    case 3n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by50(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at50()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends50(), S.views_sound(P4.t50(), D.foot(), D.lamps(), T.at50(), T.ends50(), vs, fit, P4.ok50(), good, y), n => +h => z => end50(n, vs, good, h, z))

def end49(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends49(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by50(vs, good, h, y)
    case 1n:
      by51(vs, good, h, y)
    case 2n:
      by52(vs, good, h, y)
    case 3n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by49(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at49()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends49(), S.views_sound(P4.t49(), D.foot(), D.lamps(), T.at49(), T.ends49(), vs, fit, P4.ok49(), good, y), n => +h => z => end49(n, vs, good, h, z))

def end48(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends48(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by48(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at48()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends48(), S.views_sound(P4.t48(), D.foot(), D.lamps(), T.at48(), T.ends48(), vs, fit, P4.ok48(), good, y), n => +h => z => end48(n, vs, good, h, z))

def end47(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends47(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by48(vs, good, h, y)
    case 1n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by47(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at47()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends47(), S.views_sound(P4.t47(), D.foot(), D.lamps(), T.at47(), T.ends47(), vs, fit, P4.ok47(), good, y), n => +h => z => end47(n, vs, good, h, z))

def end46(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends46(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by46(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at46()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends46(), S.views_sound(P4.t46(), D.foot(), D.lamps(), T.at46(), T.ends46(), vs, fit, P4.ok46(), good, y), n => +h => z => end46(n, vs, good, h, z))

def end45(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends45(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by46(vs, good, h, y)
    case 1n:
      by47(vs, good, h, y)
    case 2n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by45(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at45()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends45(), S.views_sound(P4.t45(), D.foot(), D.lamps(), T.at45(), T.ends45(), vs, fit, P4.ok45(), good, y), n => +h => z => end45(n, vs, good, h, z))

def end44(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends44(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by44(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at44()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends44(), S.views_sound(P4.t44(), D.foot(), D.lamps(), T.at44(), T.ends44(), vs, fit, P4.ok44(), good, y), n => +h => z => end44(n, vs, good, h, z))

def end43(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends43(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by43(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at43()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends43(), S.views_sound(P3.t43(), D.foot(), D.lamps(), T.at43(), T.ends43(), vs, fit, P3.ok43(), good, y), n => +h => z => end43(n, vs, good, h, z))

def end42(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends42(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by43(vs, good, h, y)
    case 1n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by42(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at42()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends42(), S.views_sound(P3.t42(), D.foot(), D.lamps(), T.at42(), T.ends42(), vs, fit, P3.ok42(), good, y), n => +h => z => end42(n, vs, good, h, z))

def end41(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends41(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by42(vs, good, h, y)
    case 1n:
      by44(vs, good, h, y)
    case 2n:
      by45(vs, good, h, y)
    case 3n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by41(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at41()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends41(), S.views_sound(P3.t41(), D.foot(), D.lamps(), T.at41(), T.ends41(), vs, fit, P3.ok41(), good, y), n => +h => z => end41(n, vs, good, h, z))

def end40(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends40(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      (37n, h)
    case 1n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by40(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at40()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends40(), S.views_sound(P3.t40(), D.foot(), D.lamps(), T.at40(), T.ends40(), vs, fit, P3.ok40(), good, y), n => +h => z => end40(n, vs, good, h, z))

def end39(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends39(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by39(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at39()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends39(), S.views_sound(P3.t39(), D.foot(), D.lamps(), T.at39(), T.ends39(), vs, fit, P3.ok39(), good, y), n => +h => z => end39(n, vs, good, h, z))

def end38(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends38(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      (36n, h)
    case 1n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by38(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at38()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends38(), S.views_sound(P3.t38(), D.foot(), D.lamps(), T.at38(), T.ends38(), vs, fit, P3.ok38(), good, y), n => +h => z => end38(n, vs, good, h, z))

def end37(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends37(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by37(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at37()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends37(), S.views_sound(P3.t37(), D.foot(), D.lamps(), T.at37(), T.ends37(), vs, fit, P3.ok37(), good, y), n => +h => z => end37(n, vs, good, h, z))

def end36(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends36(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by37(vs, good, h, y)
    case 1n:
      by38(vs, good, h, y)
    case 2n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by36(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at36()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends36(), S.views_sound(P3.t36(), D.foot(), D.lamps(), T.at36(), T.ends36(), vs, fit, P3.ok36(), good, y), n => +h => z => end36(n, vs, good, h, z))

def end35(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends35(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by36(vs, good, h, y)
    case 1n:
      by39(vs, good, h, y)
    case 2n:
      by40(vs, good, h, y)
    case 3n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by35(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at35()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends35(), S.views_sound(P3.t35(), D.foot(), D.lamps(), T.at35(), T.ends35(), vs, fit, P3.ok35(), good, y), n => +h => z => end35(n, vs, good, h, z))

def end34(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends34(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by34(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at34()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends34(), S.views_sound(P3.t34(), D.foot(), D.lamps(), T.at34(), T.ends34(), vs, fit, P3.ok34(), good, y), n => +h => z => end34(n, vs, good, h, z))

def end33(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends33(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by33(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at33()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends33(), S.views_sound(P3.t33(), D.foot(), D.lamps(), T.at33(), T.ends33(), vs, fit, P3.ok33(), good, y), n => +h => z => end33(n, vs, good, h, z))

def end32(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends32(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by33(vs, good, h, y)
    case 1n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by32(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at32()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends32(), S.views_sound(P2.t32(), D.foot(), D.lamps(), T.at32(), T.ends32(), vs, fit, P2.ok32(), good, y), n => +h => z => end32(n, vs, good, h, z))

def end31(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends31(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by32(vs, good, h, y)
    case 1n:
      by34(vs, good, h, y)
    case 2n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by31(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at31()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends31(), S.views_sound(P2.t31(), D.foot(), D.lamps(), T.at31(), T.ends31(), vs, fit, P2.ok31(), good, y), n => +h => z => end31(n, vs, good, h, z))

def end30(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends30(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by30(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at30()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends30(), S.views_sound(P2.t30(), D.foot(), D.lamps(), T.at30(), T.ends30(), vs, fit, P2.ok30(), good, y), n => +h => z => end30(n, vs, good, h, z))

def end29(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends29(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by29(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at29()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends29(), S.views_sound(P2.t29(), D.foot(), D.lamps(), T.at29(), T.ends29(), vs, fit, P2.ok29(), good, y), n => +h => z => end29(n, vs, good, h, z))

def end28(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends28(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by29(vs, good, h, y)
    case 1n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by28(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at28()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends28(), S.views_sound(P2.t28(), D.foot(), D.lamps(), T.at28(), T.ends28(), vs, fit, P2.ok28(), good, y), n => +h => z => end28(n, vs, good, h, z))

def end27(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends27(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by28(vs, good, h, y)
    case 1n:
      by30(vs, good, h, y)
    case 2n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by27(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at27()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends27(), S.views_sound(P2.t27(), D.foot(), D.lamps(), T.at27(), T.ends27(), vs, fit, P2.ok27(), good, y), n => +h => z => end27(n, vs, good, h, z))

def end26(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends26(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by27(vs, good, h, y)
    case 1n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by26(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at26()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends26(), S.views_sound(P2.t26(), D.foot(), D.lamps(), T.at26(), T.ends26(), vs, fit, P2.ok26(), good, y), n => +h => z => end26(n, vs, good, h, z))

def end25(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends25(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by26(vs, good, h, y)
    case 1n:
      by31(vs, good, h, y)
    case 2n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by25(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at25()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends25(), S.views_sound(P2.t25(), D.foot(), D.lamps(), T.at25(), T.ends25(), vs, fit, P2.ok25(), good, y), n => +h => z => end25(n, vs, good, h, z))

def end24(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends24(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      (35n, h)
    case 1n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by24(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at24()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends24(), S.views_sound(P2.t24(), D.foot(), D.lamps(), T.at24(), T.ends24(), vs, fit, P2.ok24(), good, y), n => +h => z => end24(n, vs, good, h, z))

def end23(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends23(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      (32n, h)
    case 1n:
      (33n, h)
    case 2n:
      (34n, h)
    case 3n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by23(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at23()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends23(), S.views_sound(P2.t23(), D.foot(), D.lamps(), T.at23(), T.ends23(), vs, fit, P2.ok23(), good, y), n => +h => z => end23(n, vs, good, h, z))

def end22(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends22(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by23(vs, good, h, y)
    case 1n:
      by24(vs, good, h, y)
    case 2n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by22(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at22()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends22(), S.views_sound(P2.t22(), D.foot(), D.lamps(), T.at22(), T.ends22(), vs, fit, P2.ok22(), good, y), n => +h => z => end22(n, vs, good, h, z))

def end21(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends21(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      (28n, h)
    case 1n:
      (29n, h)
    case 2n:
      (30n, h)
    case 3n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by21(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at21()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends21(), S.views_sound(P2.t21(), D.foot(), D.lamps(), T.at21(), T.ends21(), vs, fit, P2.ok21(), good, y), n => +h => z => end21(n, vs, good, h, z))

def end20(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends20(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      (26n, h)
    case 1n:
      (27n, h)
    case 2n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by20(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at20()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends20(), S.views_sound(P1.t20(), D.foot(), D.lamps(), T.at20(), T.ends20(), vs, fit, P1.ok20(), good, y), n => +h => z => end20(n, vs, good, h, z))

def end19(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends19(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by19(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at19()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends19(), S.views_sound(P1.t19(), D.foot(), D.lamps(), T.at19(), T.ends19(), vs, fit, P1.ok19(), good, y), n => +h => z => end19(n, vs, good, h, z))

def end18(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends18(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by19(vs, good, h, y)
    case 1n:
      (24n, h)
    case 2n:
      (25n, h)
    case 3n:
      by20(vs, good, h, y)
    case 4n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by18(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at18()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends18(), S.views_sound(P1.t18(), D.foot(), D.lamps(), T.at18(), T.ends18(), vs, fit, P1.ok18(), good, y), n => +h => z => end18(n, vs, good, h, z))

def end17(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends17(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by18(vs, good, h, y)
    case 1n:
      by21(vs, good, h, y)
    case 2n:
      (31n, h)
    case 3n:
      by22(vs, good, h, y)
    case 4n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by17(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at17()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends17(), S.views_sound(P1.t17(), D.foot(), D.lamps(), T.at17(), T.ends17(), vs, fit, P1.ok17(), good, y), n => +h => z => end17(n, vs, good, h, z))

def end16(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends16(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by17(vs, good, h, y)
    case 1n:
      by25(vs, good, h, y)
    case 2n:
      by35(vs, good, h, y)
    case 3n:
      by41(vs, good, h, y)
    case 4n:
      by49(vs, good, h, y)
    case 5n:
      by54(vs, good, h, y)
    case 6n:
      by63(vs, good, h, y)
    case 7n:
      by66(vs, good, h, y)
    case 8n:
      by69(vs, good, h, y)
    case 9n:
      by71(vs, good, h, y)
    case 10n:
      by72(vs, good, h, y)
    case 11n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by16(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at16()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends16(), S.views_sound(P1.t16(), D.foot(), D.lamps(), T.at16(), T.ends16(), vs, fit, P1.ok16(), good, y), n => +h => z => end16(n, vs, good, h, z))

def end15(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends15(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      (22n, h)
    case 1n:
      (23n, h)
    case 2n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by15(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at15()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends15(), S.views_sound(P1.t15(), D.foot(), D.lamps(), T.at15(), T.ends15(), vs, fit, P1.ok15(), good, y), n => +h => z => end15(n, vs, good, h, z))

def end14(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends14(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      (20n, h)
    case 1n:
      (21n, h)
    case 2n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by14(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at14()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends14(), S.views_sound(P1.t14(), D.foot(), D.lamps(), T.at14(), T.ends14(), vs, fit, P1.ok14(), good, y), n => +h => z => end14(n, vs, good, h, z))

def end13(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends13(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by14(vs, good, h, y)
    case 1n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by13(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at13()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends13(), S.views_sound(P1.t13(), D.foot(), D.lamps(), T.at13(), T.ends13(), vs, fit, P1.ok13(), good, y), n => +h => z => end13(n, vs, good, h, z))

def end12(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends12(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by13(vs, good, h, y)
    case 1n:
      by15(vs, good, h, y)
    case 2n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by12(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at12()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends12(), S.views_sound(P1.t12(), D.foot(), D.lamps(), T.at12(), T.ends12(), vs, fit, P1.ok12(), good, y), n => +h => z => end12(n, vs, good, h, z))

def end11(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends11(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      (16n, h)
    case 1n:
      (17n, h)
    case 2n:
      (18n, h)
    case 3n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by11(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at11()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends11(), S.views_sound(P1.t11(), D.foot(), D.lamps(), T.at11(), T.ends11(), vs, fit, P1.ok11(), good, y), n => +h => z => end11(n, vs, good, h, z))

def end10(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends10(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by11(vs, good, h, y)
    case 1n:
      (19n, h)
    case 2n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by10(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at10()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends10(), S.views_sound(P1.t10(), D.foot(), D.lamps(), T.at10(), T.ends10(), vs, fit, P1.ok10(), good, y), n => +h => z => end10(n, vs, good, h, z))

def end9(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends9(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      (12n, h)
    case 1n:
      (13n, h)
    case 2n:
      (14n, h)
    case 3n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by9(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at9()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends9(), S.views_sound(P0.t9(), D.foot(), D.lamps(), T.at9(), T.ends9(), vs, fit, P0.ok9(), good, y), n => +h => z => end9(n, vs, good, h, z))

def end8(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends8(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by9(vs, good, h, y)
    case 1n:
      (15n, h)
    case 2n:
      by10(vs, good, h, y)
    case 3n:
      by12(vs, good, h, y)
    case 4n:
      by16(vs, good, h, y)
    case 5n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by8(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at8()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends8(), S.views_sound(P0.t8(), D.foot(), D.lamps(), T.at8(), T.ends8(), vs, fit, P0.ok8(), good, y), n => +h => z => end8(n, vs, good, h, z))

def end7(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends7(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      (10n, h)
    case 1n:
      (11n, h)
    case 2n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by7(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at7()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends7(), S.views_sound(P0.t7(), D.foot(), D.lamps(), T.at7(), T.ends7(), vs, fit, P0.ok7(), good, y), n => +h => z => end7(n, vs, good, h, z))

def end6(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends6(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      (8n, h)
    case 1n:
      (9n, h)
    case 2n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by6(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at6()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends6(), S.views_sound(P0.t6(), D.foot(), D.lamps(), T.at6(), T.ends6(), vs, fit, P0.ok6(), good, y), n => +h => z => end6(n, vs, good, h, z))

def end5(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends5(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by6(vs, good, h, y)
    case 1n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by5(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at5()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends5(), S.views_sound(P0.t5(), D.foot(), D.lamps(), T.at5(), T.ends5(), vs, fit, P0.ok5(), good, y), n => +h => z => end5(n, vs, good, h, z))

def end4(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends4(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by5(vs, good, h, y)
    case 1n:
      by7(vs, good, h, y)
    case 2n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by4(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at4()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends4(), S.views_sound(P0.t4(), D.foot(), D.lamps(), T.at4(), T.ends4(), vs, fit, P0.ok4(), good, y), n => +h => z => end4(n, vs, good, h, z))

def end3(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends3(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      (4n, h)
    case 1n:
      (5n, h)
    case 2n:
      (6n, h)
    case 3n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by3(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at3()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends3(), S.views_sound(P0.t3(), D.foot(), D.lamps(), T.at3(), T.ends3(), vs, fit, P0.ok3(), good, y), n => +h => z => end3(n, vs, good, h, z))

def end2(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends2(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by3(vs, good, h, y)
    case 1n:
      (7n, h)
    case 2n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by2(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at2()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends2(), S.views_sound(P0.t2(), D.foot(), D.lamps(), T.at2(), T.ends2(), vs, fit, P0.ok2(), good, y), n => +h => z => end2(n, vs, good, h, z))

def end1(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends1(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      (0n, h)
    case 1n:
      (1n, h)
    case 2n:
      (2n, h)
    case 3n+m:
      Empty.absurd(C.Boxed(vs, T.boxes()), S.past(D.foot(), D.lamps(), vs, good, h))

def by1(+vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +fit: C.Fits(vs, T.at1()), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  S.then(C.Boxed(vs, T.boxes()), D.foot(), vs, T.ends1(), S.views_sound(P0.t1(), D.foot(), D.lamps(), T.at1(), T.ends1(), vs, fit, P0.ok1(), good, y), n => +h => z => end1(n, vs, good, h, z))

def end0(n: Nat, +vs: +List<C.View>, +good: M.Yes(C.good(D.foot(), D.lamps(), vs)), +h: C.Fits(vs, B.box(T.ends0(), n)), y: S.Both(D.foot(), vs)) -> C.Boxed(vs, T.boxes()):
  match n:
    case 0n:
      by1(vs, good, h, y)
    case 1n:
      (3n, h)
    case 2n:
      by2(vs, good, h, y)
    case 3n:
      by4(vs, good, h, y)
    case 4n:
      by8(vs, good, h, y)
    case 5n+m:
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
