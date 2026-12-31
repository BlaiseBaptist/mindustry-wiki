o='''import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./NetLand.bend as L
import ./Stock.bend as St
import ./Timing.bend as T

# The silicon of any print on numbers only: smelters in groups of one or two,
# each with one belt that takes it, straight from the smelters or by an unloader. What
# every visit and the next tick keep, and that no smelter holds more silicon than
# its group has smelters. The idea: an item keeps the belt shut for less than 15 ticks,
# and a smelter makes one in 40. So 600 for an item that waits, 40 for a tick until
# the way is free and 15 for a step of a craft never come to much more than
# 600 for each smelter.

# ---- What is seen of a block ----

# A smelter with m silicon and l steps left. A belt that is shut for s more visits.
# An unloader for silicon that can move at its k-th visit from now. v: visited in this tick.
type Small is Data:
  Pot{m: Nat, l: Nat, v: Bool}
  Rail{s: Nat, v: Bool}
  Arm{k: Nat, v: Bool}
  Blank{}

def or_blank(m: Maybe<&2, Small>) -> Small:
  match m:
    case Some{x}:
      x
    case None{}:
      Blank{}

def at(vs: +List<Small>, i: Nat) -> Small:
  match vs i:
    case Nil{} 0n:
      Blank{}
    case Nil{} 1n+j:
      Blank{}
    case Con{x, r} 0n:
      x
    case Con{x, r} 1n+j:
      at(r, j)

def put(i: Nat, x: Small, vs: +List<Small>) -> +List<Small>:
  List.set(&2, Small, vs, i, x)

def bit(seen: Bool) -> Nat:
  match seen:
    case True{}:
      0n
    case False{}:
      1n

def m_of(x: Small) -> Nat:
  match x:
    case Pot{m, l, v}:
      m
    case o:
      0n

def l_of(x: Small) -> Nat:
  match x:
    case Pot{m, l, v}:
      l
    case o:
      0n

def s_of(x: Small) -> Nat:
  match x:
    case Rail{s, v}:
      s
    case o:
      0n

def k_of(x: Small) -> Nat:
  match x:
    case Arm{k, v}:
      k
    case o:
      0n

def v_of(x: Small) -> Bool:
  match x:
    case Pot{m, l, v}:
      v
    case Rail{s, v}:
      v
    case Arm{k, v}:
      v
    case Blank{}:
      True{}

# 600 for each item, 15 while its visit is still to come.
def owes(x: Small) -> Nat:
  match x:
    case Pot{m, l, v}:
      Nat.add(Nat.mul(600n, m), Nat.mul(15n, bit(v)))
    case o:
      0n

def owed(+vs: +List<Small>, ms: +List<Nat>) -> Nat:
  match ms:
    case Nil{}:
      0n
    case Con{k, r}:
      Nat.add(owes(at(vs, k)), owed(vs, r))

def lefts(+vs: +List<Small>, ms: +List<Nat>) -> Nat:
  match ms:
    case Nil{}:
      0n
    case Con{k, r}:
      Nat.add(l_of(at(vs, k)), lefts(vs, r))

# Who was visited holds none.
def rid(x: Small) -> Bool:
  match x:
    case Pot{m, l, v}:
      Bool.not(v) || Nat.is_eq(m, 0n)
    case o:
      True{}

def idle(+vs: +List<Small>, ms: +List<Nat>) -> Bool:
  match ms:
    case Nil{}:
      True{}
    case Con{k, r}:
      rid(at(vs, k)) && idle(vs, r)

# ---- A group ----

type Group is Data:
  Group{ms: +List<Nat>, belt: Nat, arm: Maybe<&2, Nat>}

def g_ms(g: Group) -> +List<Nat>:
  match g:
    case Group{ms, belt, arm}:
      ms

def g_belt(g: Group) -> Nat:
  match g:
    case Group{ms, belt, arm}:
      belt

def g_arm(g: Group) -> Maybe<&2, Nat>:
  match g:
    case Group{ms, belt, arm}:
      arm

# Smelters offer every fifth tick, ph: the ticks until the next time, 0 if it is this one.
def later(ph: Nat) -> Nat:
  match ph:
    case 0n:
      4n
    case 1n+p:
      p

def Beat(+vs: +List<Small>, +ph: Nat, arm: Maybe<&2, Nat>, +r: Nat) -> Data:
  match arm:
    case None{}:
      Sigma<&2, &2, Nat, +u => {r == Nat.add(later(ph), Nat.mul(5n, u)) : Nat}>
    case Some{+a}:
      T.Le(k_of(at(vs, a)), 1n+Nat.add(r, bit(v_of(at(vs, a)))))

def cap(+vs: +List<Small>, +ms: +List<Nat>) -> Nat:
  Nat.add(Nat.mul(15n, M.len(ms)), Nat.mul(15n, lefts(vs, ms)))

# After this tick the way is free in r ticks at the latest.
def Hold(+vs: +List<Small>, +ph: Nat, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>) -> Data:
  Sigma<&2, &2, Nat, +r => M.Both(T.Le(s_of(at(vs, belt)), Nat.add(r, bit(v_of(at(vs, belt))))), M.Both(Beat(vs, ph, arm, r), T.Le(Nat.add(Nat.mul(40n, r), owed(vs, ms)), Nat.add(160n, cap(vs, ms)))))>

def Ready(+vs: +List<Small>, +ph: Nat, +ms: +List<Nat>, arm: Maybe<&2, Nat>) -> Data:
  match arm:
    case None{}:
      M.Both({ph == 0n : Nat}, M.Yes(idle(vs, ms)))
    case Some{+a}:
      M.Both(T.Le(k_of(at(vs, a)), 1n), M.No(v_of(at(vs, a))))

# It is free, and in this tick no item has gone.
def Fresh(+vs: +List<Small>, +ph: Nat, +ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>) -> Data:
  M.Both({s_of(at(vs, belt)) == 0n : Nat}, M.Both(Ready(vs, ph, ms, arm), T.Le(owed(vs, ms), Nat.add(200n, cap(vs, ms)))))

def Flows(+vs: +List<Small>, +ph: Nat, g: Group) -> Data:
  match g:
    case Group{+ms, +belt, +arm}:
      St.OneOf(Hold(vs, ph, ms, belt, arm), Fresh(vs, ph, ms, belt, arm))

# ---- One entry changes ----

def at_put(vs: +List<Small>, i: Nat, +x: Small, +old: Small, +e: {List.get(&2, Small, vs, i) == Some{old} : Maybe<&2, Small>}) -> {at(put(i, x, vs), i) == x : Small}:
  match vs i:
    case Nil{} 0n:
      Empty.absurd({at(put(0n, x, Nil{}), 0n) == x : Small}, none_some(old, e))
    case Nil{} 1n+j:
      Empty.absurd({at(put(1n+j, x, Nil{}), 1n+j) == x : Small}, none_some(old, e))
    case Con{y, r} 0n:
      {==}
    case Con{y, r} 1n+j:
      at_put(r, j, x, old, e)

def is_there(m: Maybe<&2, Small>) -> Bool:
  match m:
    case Some{x}:
      True{}
    case None{}:
      False{}

def none_some(+x: Small, +e: {None{} == Some{x} : Maybe<&2, Small>}) -> Empty:
  A.false_true(Equal.cong(Maybe<&2, Small>, Bool, m => is_there(m), None{}, Some{x}, e))

def at_get(vs: +List<Small>, i: Nat, +x: Small, +e: {List.get(&2, Small, vs, i) == Some{x} : Maybe<&2, Small>}) -> {at(vs, i) == x : Small}:
  match vs i:
    case Nil{} 0n:
      Empty.absurd({at(Nil{}, 0n) == x : Small}, none_some(x, e))
    case Nil{} 1n+j:
      Empty.absurd({at(Nil{}, 1n+j) == x : Small}, none_some(x, e))
    case Con{y, r} 0n:
      Equal.cong(Maybe<&2, Small>, Small, m => or_blank(m), Some{y}, Some{x}, e)
    case Con{y, r} 1n+j:
      at_get(r, j, x, e)

def at_past(vs: +List<Small>, i: Nat, j: Nat, +x: Small, +ne: M.No(Nat.is_eq(j, i))) -> {at(put(i, x, vs), j) == at(vs, j) : Small}:
  match vs i j:
    case Nil{} 0n j:
      {==}
    case Nil{} 1n+i j:
      {==}
    case Con{y, r} 0n 0n:
      Empty.absurd({at(put(0n, x, Con{y, r}), 0n) == at(Con{y, r}, 0n) : Small}, A.true_false(ne))
    case Con{y, r} 0n 1n+k:
      {==}
    case Con{y, r} 1n+i 0n:
      {==}
    case Con{y, r} 1n+i 1n+k:
      at_past(r, i, k, x, ne)

def or_l(a: Bool, b: Bool, +h: M.No(a || b)) -> M.No(a):
  match a:
    case True{}:
      h
    case False{}:
      {==}

def or_r(a: Bool, +b: Bool, +h: M.No(a || b)) -> M.No(b):
  match a:
    case True{}:
      Empty.absurd(M.No(b), A.true_false(h))
    case False{}:
      h

# is_eq the other way round.
def turn(b: Bool, +i: Nat, +j: Nat, +h: M.No(Nat.is_eq(i, j)), +q: {Nat.is_eq(j, i) == b : Bool}) -> M.No(Nat.is_eq(j, i)):
  match b:
    case False{}:
      q
    case True{}:
      Empty.absurd(M.No(Nat.is_eq(j, i)), A.true_false(Equal.trans(Bool, True{}, Nat.is_eq(i, j), False{}, Equal.sym(Bool, Nat.is_eq(i, j), True{}, (%A.eq_of_is_eq(j, i, q) : M.Yes(Nat.is_eq(_, j))
        A.is_eq_refl(j))), h)))

def neq(+i: Nat, +j: Nat, +h: M.No(Nat.is_eq(i, j))) -> M.No(Nat.is_eq(j, i)):
  turn(Nat.is_eq(j, i), i, j, h, {==})

# Not one of these: nothing changes for them.
def owed_past(+vs: +List<Small>, ms: +List<Nat>, +i: Nat, +x: Small, +h: M.No(L.among(i, ms))) -> {owed(put(i, x, vs), ms) == owed(vs, ms) : Nat}:
  match ms:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      %at_past(vs, i, k, x, neq(i, k, or_l(Nat.is_eq(i, k), L.among(i, r), h))) : {Nat.add(owes(at(put(i, x, vs), k)), owed(put(i, x, vs), r)) == Nat.add(owes(_), owed(vs, r)) : Nat}
      Equal.cong(Nat, Nat, z => Nat.add(owes(at(put(i, x, vs), k)), z), owed(put(i, x, vs), r), owed(vs, r), owed_past(vs, r, i, x, or_r(Nat.is_eq(i, k), L.among(i, r), h)))

def lefts_past(+vs: +List<Small>, ms: +List<Nat>, +i: Nat, +x: Small, +h: M.No(L.among(i, ms))) -> {lefts(put(i, x, vs), ms) == lefts(vs, ms) : Nat}:
  match ms:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      %at_past(vs, i, k, x, neq(i, k, or_l(Nat.is_eq(i, k), L.among(i, r), h))) : {Nat.add(l_of(at(put(i, x, vs), k)), lefts(put(i, x, vs), r)) == Nat.add(l_of(_), lefts(vs, r)) : Nat}
      Equal.cong(Nat, Nat, z => Nat.add(l_of(at(put(i, x, vs), k)), z), lefts(put(i, x, vs), r), lefts(vs, r), lefts_past(vs, r, i, x, or_r(Nat.is_eq(i, k), L.among(i, r), h)))

def idle_past(+vs: +List<Small>, ms: +List<Nat>, +i: Nat, +x: Small, +h: M.No(L.among(i, ms))) -> {idle(put(i, x, vs), ms) == idle(vs, ms) : Bool}:
  match ms:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      %at_past(vs, i, k, x, neq(i, k, or_l(Nat.is_eq(i, k), L.among(i, r), h))) : {(rid(at(put(i, x, vs), k)) && idle(put(i, x, vs), r)) == (rid(_) && idle(vs, r)) : Bool}
      Equal.cong(Bool, Bool, z => rid(at(put(i, x, vs), k)) && z, idle(put(i, x, vs), r), idle(vs, r), idle_past(vs, r, i, x, or_r(Nat.is_eq(i, k), L.among(i, r), h)))

# Each listed once.
def single(ms: +List<Nat>) -> Bool:
  match ms:
    case Nil{}:
      True{}
    case Con{+k, +r}:
      Bool.not(L.among(k, r)) && single(r)

def not_no(b: Bool, +h: M.Yes(Bool.not(b))) -> M.No(b):
  match b:
    case True{}:
      Empty.absurd(M.No(True{}), A.false_true(h))
    case False{}:
      {==}

# n items leave smelter i: 600 for each are gone.
def Falls(+n: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat) -> Data:
  T.Le(Nat.add(Nat.mul(600n, n), Nat.add(a, Nat.mul(15n, d))), Nat.add(b, Nat.mul(15n, c)))

def falls_more(+n: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +x: Nat, +y: Nat, +h: Falls(n, a, b, c, d)) -> Falls(n, Nat.add(a, x), Nat.add(b, x), Nat.add(c, y), Nat.add(d, y)):
  T.lin(T.Claim{T.Plus{T.Times{600n, T.V{0n}}, T.Plus{T.Plus{T.V{1n}, T.V{5n}}, T.Times{15n, T.Plus{T.V{4n}, T.V{6n}}}}}, T.Plus{T.Plus{T.V{2n}, T.V{5n}}, T.Times{15n, T.Plus{T.V{3n}, T.V{6n}}}}}, [T.Claim{T.Plus{T.Times{600n, T.V{0n}}, T.Plus{T.V{1n}, T.Times{15n, T.V{4n}}}}, T.Plus{T.V{2n}, T.Times{15n, T.V{3n}}}}], [n, a, b, c, d, x, y], (h, Unit{}), {==})

def falls_on(+n: Nat, +a: Nat, +b: Nat, +c: Nat, +d: Nat, +x: Nat, +y: Nat, +h: Falls(n, a, b, c, d)) -> Falls(n, Nat.add(x, a), Nat.add(x, b), Nat.add(y, c), Nat.add(y, d)):
  T.lin(T.Claim{T.Plus{T.Times{600n, T.V{0n}}, T.Plus{T.Plus{T.V{5n}, T.V{1n}}, T.Times{15n, T.Plus{T.V{6n}, T.V{4n}}}}}, T.Plus{T.Plus{T.V{5n}, T.V{2n}}, T.Times{15n, T.Plus{T.V{6n}, T.V{3n}}}}}, [T.Claim{T.Plus{T.Times{600n, T.V{0n}}, T.Plus{T.V{1n}, T.Times{15n, T.V{4n}}}}, T.Plus{T.V{2n}, T.Times{15n, T.V{3n}}}}], [n, a, b, c, d, x, y], (h, Unit{}), {==})

def sum_go(b: Bool, +n: Nat, +vs: +List<Small>, +i: Nat, +k: Nat, +r: +List<Nat>, +old: Small, +x: Small, +g: {List.get(&2, Small, vs, i) == Some{old} : Maybe<&2, Small>}, +h: Falls(n, owes(x), owes(old), l_of(x), l_of(old)), +q: {Nat.is_eq(i, k) == b : Bool}, +e: M.Yes(b || L.among(i, r)), +s: M.No(L.among(k, r)),
  more: @h:M.Yes(L.among(i, r)) -> Falls(n, owed(put(i, x, vs), r), owed(vs, r), lefts(put(i, x, vs), r), lefts(vs, r))) -> Falls(n, owed(put(i, x, vs), Con{k, r}), owed(vs, Con{k, r}), lefts(put(i, x, vs), Con{k, r}), lefts(vs, Con{k, r})):
  match b:
    case True{}:
      +ik = {A.eq_of_is_eq(i, k, q) : {i == k : Nat}}
      +si = {(%Equal.sym(Nat, i, k, ik) : M.No(L.among(_, r))
        s) : M.No(L.among(i, r))}
      %ik : Falls(n, Nat.add(owes(at(put(i, x, vs), _)), owed(put(i, x, vs), r)), Nat.add(owes(at(vs, _)), owed(vs, r)), Nat.add(l_of(at(put(i, x, vs), _)), lefts(put(i, x, vs), r)), Nat.add(l_of(at(vs, _)), lefts(vs, r)))
      %Equal.sym(Small, at(put(i, x, vs), i), x, at_put(vs, i, x, old, g)) : Falls(n, Nat.add(owes(_), owed(put(i, x, vs), r)), Nat.add(owes(at(vs, i)), owed(vs, r)), Nat.add(l_of(_), lefts(put(i, x, vs), r)), Nat.add(l_of(at(vs, i)), lefts(vs, r)))
      %Equal.sym(Small, at(vs, i), old, at_get(vs, i, old, g)) : Falls(n, Nat.add(owes(x), owed(put(i, x, vs), r)), Nat.add(owes(_), owed(vs, r)), Nat.add(l_of(x), lefts(put(i, x, vs), r)), Nat.add(l_of(_), lefts(vs, r)))
      %Equal.sym(Nat, owed(put(i, x, vs), r), owed(vs, r), owed_past(vs, r, i, x, si)) : Falls(n, Nat.add(owes(x), _), Nat.add(owes(old), owed(vs, r)), Nat.add(l_of(x), lefts(put(i, x, vs), r)), Nat.add(l_of(old), lefts(vs, r)))
      %Equal.sym(Nat, lefts(put(i, x, vs), r), lefts(vs, r), lefts_past(vs, r, i, x, si)) : Falls(n, Nat.add(owes(x), owed(vs, r)), Nat.add(owes(old), owed(vs, r)), Nat.add(l_of(x), _), Nat.add(l_of(old), lefts(vs, r)))
      falls_more(n, owes(x), owes(old), l_of(x), l_of(old), owed(vs, r), lefts(vs, r), h)
    case False{}:
      %Equal.sym(Small, at(put(i, x, vs), k), at(vs, k), at_past(vs, i, k, x, neq(i, k, q))) : Falls(n, Nat.add(owes(_), owed(put(i, x, vs), r)), Nat.add(owes(at(vs, k)), owed(vs, r)), Nat.add(l_of(_), lefts(put(i, x, vs), r)), Nat.add(l_of(at(vs, k)), lefts(vs, r)))
      falls_on(n, owed(put(i, x, vs), r), owed(vs, r), lefts(put(i, x, vs), r), lefts(vs, r), owes(at(vs, k)), l_of(at(vs, k)), more(e))

def sums(+n: Nat, +vs: +List<Small>, +i: Nat, ms: +List<Nat>, +old: Small, +x: Small, +g: {List.get(&2, Small, vs, i) == Some{old} : Maybe<&2, Small>}, +h: Falls(n, owes(x), owes(old), l_of(x), l_of(old)), +e: M.Yes(L.among(i, ms)), +s: M.Yes(single(ms))) ->
    Falls(n, owed(put(i, x, vs), ms), owed(vs, ms), lefts(put(i, x, vs), ms), lefts(vs, ms)):
  match ms:
    case Nil{}:
      Empty.absurd(Falls(n, 0n, 0n, 0n, 0n), A.false_true(e))
    case Con{+k, +r}:
      sum_go(Nat.is_eq(i, k), n, vs, i, k, r, old, x, g, h, {==}, e, not_no(L.among(k, r), L.and_l(Bool.not(L.among(k, r)), single(r), s)), a => sums(n, vs, i, r, old, x, g, h, a, L.and_r(Bool.not(L.among(k, r)), single(r), s)))

def idle_go(b: Bool, +vs: +List<Small>, +i: Nat, +k: Nat, +old: Small, +x: Small, +g: {List.get(&2, Small, vs, i) == Some{old} : Maybe<&2, Small>}, +q: {Nat.is_eq(i, k) == b : Bool}, +z: M.Yes(rid(x)), +h: M.Yes(rid(at(vs, k)))) -> M.Yes(rid(at(put(i, x, vs), k))):
  match b:
    case True{}:
      %A.eq_of_is_eq(i, k, q) : M.Yes(rid(at(put(i, x, vs), _)))
      %Equal.sym(Small, at(put(i, x, vs), i), x, at_put(vs, i, x, old, g)) : M.Yes(rid(_))
      z
    case False{}:
      %Equal.sym(Small, at(put(i, x, vs), k), at(vs, k), at_past(vs, i, k, x, neq(i, k, q))) : M.Yes(rid(_))
      h

def idle_put(+vs: +List<Small>, ms: +List<Nat>, +i: Nat, +old: Small, +x: Small, +g: {List.get(&2, Small, vs, i) == Some{old} : Maybe<&2, Small>}, +z: M.Yes(rid(x)), +h: M.Yes(idle(vs, ms))) -> M.Yes(idle(put(i, x, vs), ms)):
  match ms:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      both(rid(at(put(i, x, vs), k)), idle(put(i, x, vs), r), idle_go(Nat.is_eq(i, k), vs, i, k, old, x, g, {==}, z, L.and_l(rid(at(vs, k)), idle(vs, r), h)), idle_put(vs, r, i, old, x, g, z, L.and_r(rid(at(vs, k)), idle(vs, r), h)))

def both(a: Bool, +b: Bool, +ha: M.Yes(a), +hb: M.Yes(b)) -> M.Yes(a && b):
  match a:
    case True{}:
      hb
    case False{}:
      ha
'''
def mv(s,a,b):
    i=s.index("def "+b+"("); e=s.find("\n\n",i); blk=(s[i:e] if e>0 else s[i:].rstrip())+"\n\n"; s=s[:i]+(s[e+2:] if e>0 else ""); j=s.index("def "+a+"("); return s[:j]+blk+s[j:]
o=mv(o,"at_put","none_some"); o=mv(o,"none_some","is_there"); o=mv(o,"idle_put","both")
open("/home/user/mindustry-wiki/model/NetSums.bend","w").write(o.rstrip()+"\n")
