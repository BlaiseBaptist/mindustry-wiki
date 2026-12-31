GR="+ms: +List<Nat>, +belt: Nat, +arm: Maybe<&2, Nat>"
gr="ms, belt, arm"
VW="+vs: +List<Su.Small>, +ws: +List<Su.Small>"
G=lambda k,s,z="zs":f"{{S.get({z}, {k}) == Some{{{s}}} : Maybe<&2, S.Spot>}}"
SG=lambda k,x,v="vs":f"{{List.get(&2, Su.Small, {v}, {k}) == Some{{{x}}} : Maybe<&2, Su.Small>}}"
FL=lambda v:f"Su.Flows({v}, ph, Su.Group{{ms, belt, arm}})"
AT=lambda v,k:f"Su.at({v}, {k})"
P="Su.put(k, x, vs)"
src=f'''import Base
import ./Arith.bend as A
import ./Drift.bend as Dr
import ./FiveLanes.bend as Fl
import ./FiveSilica.bend as Fsi
import ./Machine.bend as M
import ./NetFlows.bend as Fw
import ./NetLand.bend as L
import ./NetPan.bend as Pa
import ./NetPut.bend as Pu
import ./NetShut.bend as Sh
import ./NetSlab.bend as Sl
import ./NetState.bend as S
import ./NetSums.bend as Su
import ./Stock.bend as St
import ./Timing.bend as T

# The state of a print in the numbers of NetSums.bend, and what a change of one
# block does to them for each group of smelters with their belt.

# ---- The numbers of a block ----

def claw_small(i: M.Item, k: Nat, v: Bool) -> Su.Small:
  match i:
    case M.Silicon{{}}:
      Su.Arm{{k, v}}
    case o:
      Su.Blank{{}}

def small(s: S.Spot) -> Su.Small:
  match s:
    case S.OnStove{{+x}}:
      Su.Pot{{S.v_made(x), S.v_left(x), S.v_seen(x)}}
    case S.OnSlab{{+x}}:
      Su.Rail{{Sl.wait(x), S.s_seen(x)}}
    case S.OnClaw{{+x}}:
      claw_small(S.c_item(x), S.c_k(x), S.c_seen(x))
    case o:
      Su.Blank{{}}

def smalls(zs: +List<S.Spot>) -> +List<Su.Small>:
  match zs:
    case Nil{{}}:
      Nil{{}}
    case Con{{s, r}}:
      small(s) <> smalls(r)

def small_in(m: Maybe<&2, S.Spot>) -> Maybe<&2, Su.Small>:
  match m:
    case Some{{s}}:
      Some{{small(s)}}
    case None{{}}:
      None{{}}

def get_small(zs: +List<S.Spot>, i: Nat, +s: S.Spot, e: {G("i","s")}) -> {SG("i","small(s)","smalls(zs)")}:
  match zs i:
    case Nil{{}} 0n:
      Empty.absurd({SG("0n","small(s)","Nil{}")}, S.none_some(~S.Spot, s, e))
    case Nil{{}} 1n+j:
      Empty.absurd({SG("1n+j","small(s)","Nil{}")}, S.none_some(~S.Spot, s, e))
    case Con{{+x, r}} 0n:
      Equal.cong(Maybe<&2, S.Spot>, Maybe<&2, Su.Small>, m => small_in(m), Some{{x}}, Some{{s}}, e)
    case Con{{x, r}} 1n+j:
      get_small(r, j, s, e)

def set_small(zs: +List<S.Spot>, i: Nat, +s: S.Spot) -> {{smalls(S.set(i, s, zs)) == Su.put(i, small(s), smalls(zs)) : +List<Su.Small>}}:
  match zs i:
    case Nil{{}} 0n:
      {{==}}
    case Nil{{}} 1n+j:
      {{==}}
    case Con{{x, r}} 0n:
      {{==}}
    case Con{{+x, +r}} 1n++j:
      Equal.cong(+List<Su.Small>, +List<Su.Small>, y => small(x) <> y, smalls(S.set(j, s, r)), Su.put(j, small(s), smalls(r)), set_small(r, j, s))

# The numbers stay when a block changes only in what they don't show.
def put_same(vs: +List<Su.Small>, i: Nat, +x: Su.Small, e: {SG("i","x")}) -> {{Su.put(i, x, vs) == vs : +List<Su.Small>}}:
  match vs i:
    case Nil{{}} 0n:
      {{==}}
    case Nil{{}} 1n+j:
      {{==}}
    case Con{{+y, +r}} 0n:
      Equal.cong(Su.Small, +List<Su.Small>, z => z <> r, x, y, Equal.sym(Su.Small, y, x, Equal.cong(Maybe<&2, Su.Small>, Su.Small, m => Su.or_blank(m), Some{{y}}, Some{{x}}, e)))
    case Con{{+y, +r}} 1n++j:
      Equal.cong(+List<Su.Small>, +List<Su.Small>, z => y <> z, Su.put(j, x, r), r, put_same(r, j, x, e))

def set_same(+zs: +List<S.Spot>, +i: Nat, +s: S.Spot, +s1: S.Spot, +g: {G("i","s")}, +e: {{small(s1) == small(s) : Su.Small}}) -> {{smalls(S.set(i, s1, zs)) == smalls(zs) : +List<Su.Small>}}:
  %Equal.sym(+List<Su.Small>, smalls(S.set(i, s1, zs)), Su.put(i, small(s1), smalls(zs)), set_small(zs, i, s1)) : {{_ == smalls(zs) : +List<Su.Small>}}
  %Equal.sym(Su.Small, small(s1), small(s), e) : {{Su.put(i, _, smalls(zs)) == smalls(zs) : +List<Su.Small>}}
  put_same(smalls(zs), i, small(s), get_small(zs, i, s, g))

def flat_one(x: S.Spot, y: S.Spot, +h: S.Same(x, y)) -> {{small(x) == small(y) : Su.Small}}:
  match x:
    case S.OnGate{{+f}}:
      match y:
        case S.OnGate{{+h1}}:
          {{==}}
        case S.OnStove{{+z}}:
          Empty.absurd({{Su.Blank{{}} == small(S.OnStove{{z}}) : Su.Small}}, not_gate(S.AStove{{}}, h, {{==}}))
        case S.OnEnd{{+z}}:
          {{==}}
        case S.OnLink{{+z}}:
          {{==}}
        case S.OnSlab{{+z}}:
          Empty.absurd({{Su.Blank{{}} == small(S.OnSlab{{z}}) : Su.Small}}, not_gate(S.ASlab{{}}, h, {{==}}))
        case S.OnClaw{{+z}}:
          Empty.absurd({{Su.Blank{{}} == small(S.OnClaw{{z}}) : Su.Small}}, not_gate(S.AClaw{{S.c_item(z)}}, h, {{==}}))
        case S.OnBare{{+n}}:
          {{==}}
        case S.OnStill{{}}:
          {{==}}
    case S.OnStove{{+z}}:
      Equal.cong(S.Spot, Su.Small, u => small(u), S.OnStove{{z}}, y, h)
    case S.OnEnd{{+z}}:
      Equal.cong(S.Spot, Su.Small, u => small(u), S.OnEnd{{z}}, y, h)
    case S.OnLink{{+z}}:
      Equal.cong(S.Spot, Su.Small, u => small(u), S.OnLink{{z}}, y, h)
    case S.OnSlab{{+z}}:
      Equal.cong(S.Spot, Su.Small, u => small(u), S.OnSlab{{z}}, y, h)
    case S.OnClaw{{+z}}:
      Equal.cong(S.Spot, Su.Small, u => small(u), S.OnClaw{{z}}, y, h)
    case S.OnBare{{+n}}:
      Equal.cong(S.Spot, Su.Small, u => small(u), S.OnBare{{n}}, y, h)
    case S.OnStill{{}}:
      Equal.cong(S.Spot, Su.Small, u => small(u), S.OnStill{{}}, y, h)

def flat_small(xs: +List<S.Spot>, ys: +List<S.Spot>, +h: S.Flat(xs, ys)) -> {{smalls(xs) == smalls(ys) : +List<Su.Small>}}:
  match xs ys:
    case Nil{{}} Nil{{}}:
      {{==}}
    case Con{{+x, +r}} Con{{+y, +s}}:
      %flat_one(x, y, M.fst(S.Same(x, y), S.Flat(r, s), h)) : {{small(x) <> smalls(r) == _ <> smalls(s) : +List<Su.Small>}}
      Equal.cong(+List<Su.Small>, +List<Su.Small>, z => small(x) <> z, smalls(r), smalls(s), flat_small(r, s, M.snd(S.Same(x, y), S.Flat(r, s), h)))
    case Nil{{}} Con{{+y, +s}}:
      Empty.absurd({{smalls(Nil{{}}) == smalls(Con{{y, s}}) : +List<Su.Small>}}, h)
    case Con{{+x, +r}} Nil{{}}:
      Empty.absurd({{smalls(Con{{x, r}}) == smalls(Nil{{}}) : +List<Su.Small>}}, h)

# ---- Nothing changes for a group ----

def Same({VW}, {GR}) -> Data:
  M.Both({{Su.owed(ws, ms) == Su.owed(vs, ms) : Nat}}, M.Both({{Su.lefts(ws, ms) == Su.lefts(vs, ms) : Nat}}, M.Both({{Su.idle(ws, ms) == Su.idle(vs, ms) : Bool}}, M.Both({{Fw.arm_at(ws, arm) == Fw.arm_at(vs, arm) : Su.Small}}, {{{AT("ws","belt")} == {AT("vs","belt")} : Su.Small}}))))

def beat_same({VW}, +ph: Nat, arm: Maybe<&2, Nat>, +r: Nat, +ea: {{Fw.arm_at(ws, arm) == Fw.arm_at(vs, arm) : Su.Small}}, h: Su.Beat(vs, ph, arm, r)) -> Su.Beat(ws, ph, arm, r):
  match arm:
    case None{{}}:
      h
    case Some{{+a}}:
      %Equal.sym(Su.Small, {AT("ws","a")}, {AT("vs","a")}, ea) : T.Le(Su.k_of(_), 1n+Nat.add(r, Su.bit(Su.v_of(_))))
      h

law same_flows:
  for +vs: +List<Su.Small>
  for +ws: +List<Su.Small>
  for +ph: Nat
  for +ms: +List<Nat>
  for +belt: Nat
  for +arm: Maybe<&2, Nat>
  for s: Same(vs, ws, {gr})
  for h: {FL("vs")}
  {FL("ws")}

def same_hold({VW}, +ph: Nat, {GR}, +eo: {{Su.owed(ws, ms) == Su.owed(vs, ms) : Nat}}, +el: {{Su.lefts(ws, ms) == Su.lefts(vs, ms) : Nat}}, +ea: {{Fw.arm_at(ws, arm) == Fw.arm_at(vs, arm) : Su.Small}}, +eb: {{{AT("ws","belt")} == {AT("vs","belt")} : Su.Small}}, h: Su.Hold(vs, ph, ms, belt, arm)) -> Su.Hold(ws, ph, ms, belt, arm):
  (+r, (+hr, (be, ho))) = h
  (r, ((%Equal.sym(Su.Small, {AT("ws","belt")}, {AT("vs","belt")}, eb) : T.Le(Su.s_of(_), Nat.add(r, Su.bit(Su.v_of(_))))
    hr), (beat_same(vs, ws, ph, arm, r, ea, be), (%Equal.sym(Nat, Su.owed(ws, ms), Su.owed(vs, ms), eo) : T.Le(Nat.add(Nat.mul(40n, r), _), Nat.add(160n, Su.cap(ws, ms)))
      %Equal.sym(Nat, Su.lefts(ws, ms), Su.lefts(vs, ms), el) : T.Le(Nat.add(Nat.mul(40n, r), Su.owed(vs, ms)), Nat.add(160n, Nat.add(Nat.mul(15n, M.len(ms)), Nat.mul(15n, _))))
      ho))))

def same_fresh({VW}, +ph: Nat, {GR}, +eo: {{Su.owed(ws, ms) == Su.owed(vs, ms) : Nat}}, +el: {{Su.lefts(ws, ms) == Su.lefts(vs, ms) : Nat}}, +ei: {{Su.idle(ws, ms) == Su.idle(vs, ms) : Bool}}, +ea: {{Fw.arm_at(ws, arm) == Fw.arm_at(vs, arm) : Su.Small}}, +eb: {{{AT("ws","belt")} == {AT("vs","belt")} : Su.Small}}, h: Su.Fresh(vs, ph, ms, belt, arm)) -> Su.Fresh(ws, ph, ms, belt, arm):
  (+hs, (+re, ho)) = h
  ((%Equal.sym(Su.Small, {AT("ws","belt")}, {AT("vs","belt")}, eb) : {{Su.s_of(_) == 0n : Nat}}
    hs), (Fw.ready_on(vs, ws, ph, ms, arm, ei, ea, re), (%Equal.sym(Nat, Su.owed(ws, ms), Su.owed(vs, ms), eo) : T.Le(_, Nat.add(200n, Su.cap(ws, ms)))
      %Equal.sym(Nat, Su.lefts(ws, ms), Su.lefts(vs, ms), el) : T.Le(Su.owed(vs, ms), Nat.add(200n, Nat.add(Nat.mul(15n, M.len(ms)), Nat.mul(15n, _))))
      ho)))

def same_flows(vs, ws, ph, ms, belt, arm, s, h):
  (+eo, (+el, (+ei, (+ea, eb)))) = s
  match h:
    case Inl{{h}}:
      Inl{{same_hold(vs, ws, ph, {gr}, eo, el, ea, eb, h)}}
    case Inr{{h}}:
      Inr{{same_fresh(vs, ws, ph, {gr}, eo, el, ei, ea, eb, h)}}

# Block k isn't one of the group.
def not_arm(arm: Maybe<&2, Nat>, +k: Nat) -> Bool:
  match arm:
    case None{{}}:
      True{{}}
    case Some{{a}}:
      Bool.not(Nat.is_eq(a, k))

def out(+k: Nat, {GR}) -> Bool:
  Bool.not(L.among(k, ms)) && (Bool.not(Nat.is_eq(belt, k)) && not_arm(arm, k))

def arm_past(+vs: +List<Su.Small>, +k: Nat, +x: Su.Small, arm: Maybe<&2, Nat>, +n: M.Yes(not_arm(arm, k))) -> {{Fw.arm_at({P}, arm) == Fw.arm_at(vs, arm) : Su.Small}}:
  match arm:
    case None{{}}:
      {{==}}
    case Some{{+a}}:
      Su.at_past(vs, k, a, x, Su.not_no(Nat.is_eq(a, k), n))

def put_out(+vs: +List<Su.Small>, +k: Nat, +x: Su.Small, {GR}, +o: M.Yes(out(k, {gr}))) -> Same(vs, {P}, {gr}):
  +n = {{Su.not_no(L.among(k, ms), L.and_l(Bool.not(L.among(k, ms)), Bool.not(Nat.is_eq(belt, k)) && not_arm(arm, k), o)) : M.No(L.among(k, ms))}}
  +r = {{L.and_r(Bool.not(L.among(k, ms)), Bool.not(Nat.is_eq(belt, k)) && not_arm(arm, k), o) : M.Yes(Bool.not(Nat.is_eq(belt, k)) && not_arm(arm, k))}}
  (Su.owed_past(vs, ms, k, x, n), (Su.lefts_past(vs, ms, k, x, n), (Su.idle_past(vs, ms, k, x, n),
    (arm_past(vs, k, x, arm, L.and_r(Bool.not(Nat.is_eq(belt, k)), not_arm(arm, k), r)), Su.at_past(vs, k, belt, x, Su.not_no(Nat.is_eq(belt, k), L.and_l(Bool.not(Nat.is_eq(belt, k)), not_arm(arm, k), r)))))))

def same_refl(+vs: +List<Su.Small>, {GR}) -> Same(vs, vs, {gr}):
  ({{==}}, ({{==}}, ({{==}}, ({{==}}, {{==}}))))

def same_then({VW}, +us: +List<Su.Small>, {GR}, a: Same(vs, ws, {gr}), b: Same(ws, us, {gr})) -> Same(vs, us, {gr}):
  (a1, (a2, (a3, (a4, a5)))) = a
  (b1, (b2, (b3, (b4, b5)))) = b
  (Equal.trans(Nat, Su.owed(us, ms), Su.owed(ws, ms), Su.owed(vs, ms), b1, a1), (Equal.trans(Nat, Su.lefts(us, ms), Su.lefts(ws, ms), Su.lefts(vs, ms), b2, a2), (Equal.trans(Bool, Su.idle(us, ms), Su.idle(ws, ms), Su.idle(vs, ms), b3, a3),
    (Equal.trans(Su.Small, Fw.arm_at(us, arm), Fw.arm_at(ws, arm), Fw.arm_at(vs, arm), b4, a4), Equal.trans(Su.Small, {AT("us","belt")}, {AT("ws","belt")}, {AT("vs","belt")}, b5, a5)))))

# ---- The belts ----

# A belt with items is awake.
def Belted(+q: Fl.Gear, s: S.Spot) -> Data:
  match s:
    case S.OnSlab{{+x}}:
      M.Both(Sl.Slat(q, x), St.OneOf({{Dr.many(S.s_due(x)) == 0n : Nat}}, {{S.s_nap(x) == 0n : Nat}}))
    case o:
      Unit

def Lanes(+q: Fl.Gear, zs: +List<S.Spot>) -> Data:
  match zs:
    case Nil{{}}:
      Unit
    case Con{{s, r}}:
      M.Both(Belted(q, s), Lanes(q, r))

def lanes_at(+q: Fl.Gear, zs: +List<S.Spot>, i: Nat, +s: S.Spot, +h: Lanes(q, zs), +e: {G("i","s")}) -> Belted(q, s):
  match zs i:
    case Nil{{}} 0n:
      Empty.absurd(Belted(q, s), S.none_some(~S.Spot, s, e))
    case Nil{{}} 1n+j:
      Empty.absurd(Belted(q, s), S.none_some(~S.Spot, s, e))
    case Con{{+x, +r}} 0n:
      %S.spot_eq(x, s, e) : Belted(q, _)
      M.fst(Belted(q, x), Lanes(q, r), h)
    case Con{{+x, +r}} 1n+j:
      lanes_at(q, r, j, s, M.snd(Belted(q, x), Lanes(q, r), h), e)

def lanes_set(+q: Fl.Gear, zs: +List<S.Spot>, i: Nat, +s: S.Spot, +h: Lanes(q, zs), +b: Belted(q, s)) -> Lanes(q, S.set(i, s, zs)):
  match zs i:
    case Nil{{}} 0n:
      Unit{{}}
    case Nil{{}} 1n+j:
      Unit{{}}
    case Con{{+x, +r}} 0n:
      (b, M.snd(Belted(q, x), Lanes(q, r), h))
    case Con{{+x, +r}} 1n++j:
      (M.fst(Belted(q, x), Lanes(q, r), h), lanes_set(q, r, j, s, M.snd(Belted(q, x), Lanes(q, r), h), b))

def flat_belted(+q: Fl.Gear, x: S.Spot, y: S.Spot, +h: S.Same(x, y), +b: Belted(q, x)) -> Belted(q, y):
  match x:
    case S.OnGate{{+f}}:
      match y:
        case S.OnSlab{{+z}}:
          Empty.absurd(Belted(q, S.OnSlab{{z}}), not_gate(S.ASlab{{}}, h, {{==}}))
        case S.OnStove{{z}}:
          Unit{{}}
        case S.OnEnd{{z}}:
          Unit{{}}
        case S.OnLink{{z}}:
          Unit{{}}
        case S.OnClaw{{z}}:
          Unit{{}}
        case S.OnGate{{z}}:
          Unit{{}}
        case S.OnBare{{n}}:
          Unit{{}}
        case S.OnStill{{}}:
          Unit{{}}
    case S.OnStove{{+z}}:
      %h : Belted(q, _)
      b
    case S.OnEnd{{+z}}:
      %h : Belted(q, _)
      b
    case S.OnLink{{+z}}:
      %h : Belted(q, _)
      b
    case S.OnSlab{{+z}}:
      %h : Belted(q, _)
      b
    case S.OnClaw{{+z}}:
      %h : Belted(q, _)
      b
    case S.OnBare{{+n}}:
      %h : Belted(q, _)
      b
    case S.OnStill{{}}:
      %h : Belted(q, _)
      b

def lanes_flat(+q: Fl.Gear, xs: +List<S.Spot>, ys: +List<S.Spot>, +h: S.Flat(xs, ys), +b: Lanes(q, xs)) -> Lanes(q, ys):
  match xs ys:
    case Nil{{}} Nil{{}}:
      Unit{{}}
    case Con{{+x, +r}} Con{{+y, +s}}:
      (flat_belted(q, x, y, M.fst(S.Same(x, y), S.Flat(r, s), h), M.fst(Belted(q, x), Lanes(q, r), b)), lanes_flat(q, r, s, M.snd(S.Same(x, y), S.Flat(r, s), h), M.snd(Belted(q, x), Lanes(q, r), b)))
    case Nil{{}} Con{{+y, +s}}:
      Empty.absurd(Lanes(q, Con{{y, s}}), h)
    case Con{{+x, +r}} Nil{{}}:
      Empty.absurd(Lanes(q, Nil{{}}), h)
'''
NG='''def gate_role(r: S.Role) -> Bool:
  match r:
    case S.AGate{}:
      True{}
    case o:
      False{}

def not_gate(+r: S.Role, +e: {S.AGate{} == r : S.Role}, +n: M.No(gate_role(r))) -> Empty:
  A.true_false(Equal.trans(Bool, True{}, gate_role(r), False{}, Equal.cong(S.Role, Bool, z => gate_role(z), S.AGate{}, r, e), n))

'''
src=src.replace("def flat_one(",NG+"def flat_one(")
open('/home/user/mindustry-wiki/model/NetTie.bend','w').write(src)
