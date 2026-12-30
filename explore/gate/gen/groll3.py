from stock import L
from lib import bundle
CT=['B.Smelt{+q0, +q1, +q2, +q3, +q4}']
import re
src=open('../../../model/Blocks.bend').read()
blk=src[src.index('type Cell is Data:'):].split('\n\n')[0]
ctrs=[]
for l in blk.split('\n')[1:]:
    m=re.match(r'(\w+)\{(.*)\}$',l.strip())
    if m and m[1]!='Belt': ctrs.append(f"B.{m[1]}{{{', '.join('+q%d'%i for i in range(len(m[2].split(':'))-1))}}}")
MK='mk: Marks(o, g, gg, qq, pp)'
U='+o: U32, +g: U32, +gg: U32, +qq: U32, +pp: U32'; UA='o, g, gg, qq, pp'
PL='+parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane'
SP='+s: U32, +v: Nat, +c: Nat, +ok: D.Speed(o, g, s, v, c)'; SA='s, v, c, ok'
m=lambda x: f'marks_{x}({UA}, mk)'
o='''
# ---- A visit keeps the gaps ----

def Kept(+gg: U32, +qq: U32, +pp: U32, r: B.Moved) -> Data:
  match r:
    case B.Moved{B.Belt{+load, +low, +nap}, +w}:
      Apart(gg, qq, pp, load)
    case o:
      Empty

def pick_least(b: Bool, +x: U32, +y: U32, +n: Nat, a: T.Le(n, T.val(x)), c: T.Le(n, T.val(y))) -> T.Le(n, T.val(M.pick(b, x, y))):
  match b:
    case True{}:
      a
    case False{}:
      c

# Literals stay folded: M.one() is named o.
def in_one(+o: U32, +p: U32, +i: {M.one() == o : U32}, +tp: T.Below(p, M.one())) -> T.Le(T.val(p), T.val(o)):
  T.le_val(p, o, (%i : T.Below(p, _)
    tp))

def to_one(+o: U32, +i: {M.one() == o : U32}, +n: Nat, +h: T.Le(n, T.val(o))) -> T.Le(n, T.val(M.one())):
  %Equal.sym(U32, M.one(), o, i) : T.Le(n, T.val(_))
  h

# The first item never falls back.
'''+f'''def lead_up(+o: U32, +g: U32, {SP}, +p: U32, +n: Nat, +tp: T.Below(p, M.one()), +h: T.Le(n, T.val(p))) -> T.Le(n, T.val(M.lead(p, s, M.one()))):
  +ys = {{D.speed_short(o, g, {SA}) : T.Under(s, 536870912)}}
  +a = {{D.round_lo(p, s, s, tp, D.below_refl(s), ys, D.speed_cap(o, g, {SA})) : T.Le(T.val((p + s : U32)), Nat.add(T.val(M.rounded((p + s : U32))), 32n))}}
  +b = {{T.add_least(p, s, T.small(p, M.one(), tp, D.k1()), T.small(s, 536870912, T.lt_le(s, 536870912, ys), D.k2())) : T.Le(Nat.add(T.val(p), T.val(s)), T.val((p + s : U32)))}}
  +r = {{{L('n <= r',[('n <= p','h'),('u <= r+32','a'),('p+s <= u','b'),('v+32 <= s',f'D.speed_step(o, g, {SA})')],dict(r='T.val(M.rounded((p + s : U32)))',u='T.val((p + s : U32))',p='T.val(p)',s='T.val(s)'))} : T.Le(n, T.val(M.rounded((p + s : U32))))}}
  +e = {{to_one(o, D.speed_one(o, g, {SA}), n, A.le_trans(n, T.val(p), T.val(o), h, in_one(o, p, D.speed_one(o, g, {SA}), tp))) : T.Le(n, T.val(M.one()))}}
  pick_least(U32.is_lt(M.one(), M.lower(M.rounded((p + s : U32)), M.one())), M.one(), M.lower(M.rounded((p + s : U32)), M.one()), n, e,
    pick_least(U32.is_lt(M.one(), M.rounded((p + s : U32))), M.one(), M.rounded((p + s : U32)), n, e, r))

def space_near({U}, +{MK}, +p: U32, +q: U32, +s: U32, +tp: T.Below(p, M.one()), +tq: T.Below(q, M.one()), +hq: T.Below(q, gg), b: Bool, +e: {{U32.is_le(pp, p) == b : Bool}}) ->
    Either<&2, &2, T.Below(M.follow(q, p, s, M.one()), gg), T.Le(T.val(pp), T.val(p))>:
  match b:
    case True{{}}:
      Inr{{T.le_val(pp, p, e)}}
    case False{{}}:
      Inl{{held(o, g, q, p, s, gg, {m('one')}, {m('gap')}, {m('gcap')}, {m('gtop')}, tq, tp, hq, {L('p+64 <= gg+g',[('1+p <= pp','T.nle_val(pp, p, e)'),('pp+96 <= gg+g',m('near'))],dict(p='T.val(p)',pp='T.val(pp)',gg='T.val(gg)',g='T.val(g)'))})}}

def space_on({U}, +{MK}, +p: U32, +q: U32, +s: U32, +tp: T.Below(p, M.one()), +tq: T.Below(q, M.one()), x: Either<&2, &2, T.Below(q, gg), T.Le(T.val(pp), T.val(p))>) ->
    Either<&2, &2, T.Below(M.follow(q, p, s, M.one()), gg), T.Le(T.val(pp), T.val(p))>:
  match x:
    case Inl{{h}}:
      space_near({UA}, mk, p, q, s, tp, tq, h, U32.is_le(pp, p), {{==}})
    case Inr{{h}}:
      Inr{{h}}

def spaced_on({U}, +{MK}, +p: U32, +q: U32, +s: U32, +tp: T.Below(p, M.one()), +tq: T.Below(q, M.one()), x: Spaced(gg, qq, pp, p, q)) -> Spaced(gg, qq, pp, p, M.follow(q, p, s, M.one())):
  (hq, y) = x
  (held(o, g, q, p, s, qq, {m('one')}, {m('gap')}, {m('qcap')}, {m('qtop')}, tq, tp, hq, {L('p+64 <= qq+g',[('p <= o','in_one(o, p, %s, tp)'%m('one')),('o+96 <= qq+g',m('far'))],dict(p='T.val(p)',o='T.val(o)',qq='T.val(qq)',g='T.val(g)'))}),
    space_on({UA}, mk, p, q, s, tp, tq, y))

def third_on({U}, +{MK}, +q: U32, +r: U32, +s: U32, +tq: T.Below(q, M.one()), +tr: T.Below(r, M.one()), +hq: T.Below(q, qq), +hr: T.Below(r, gg)) -> T.Below(M.follow(r, q, s, M.one()), gg):
  held(o, g, r, q, s, gg, {m('one')}, {m('gap')}, {m('gcap')}, {m('gtop')}, tr, tq, hr, {L('q+64 <= gg+g',[('q <= qq','T.le_val(q, qq, hq)'),('qq+96 <= gg+g',m('mid'))],dict(q='T.val(q)',qq='T.val(qq)',gg='T.val(gg)',g='T.val(g)'))})

def lone(gone: Maybe<&2, B.Work>, -gg: U32, -qq: U32, -pp: U32, +a: M.Item, +p: U32, +w: B.Work) -> Kept(gg, qq, pp, B.one.go(gone, a, p, w)):
  match gone:
    case Some{{v}}:
      Unit{{}}
    case None{{}}:
      Unit{{}}

def kept_two(gone: Maybe<&2, B.Work>, {U}, +{MK}, +s: U32, +a: M.Item, +p: U32, +b: M.Item, +q: U32, {PL}, +w: B.Work, +tp: T.Below(p, M.one()), +tq: T.Below(q, M.one()), +x: Spaced(gg, qq, pp, p, q)) ->
    Kept(gg, qq, pp, B.two.go(gone, a, p, b, q, s, M.one(), parts, t, ln, w)):
  match gone:
    case Some{{+v}}:
      lone(B.leave(M.lead(q, s, M.one()), parts, t, ln, b, v), gg, qq, pp, b, M.lead(q, s, M.one()), v)
    case None{{}}:
      spaced_on({UA}, mk, p, q, s, tp, tq, x)

def kept_three(gone: Maybe<&2, B.Work>, {U}, +{MK}, +s: U32, +a: M.Item, +p: U32, +b: M.Item, +q: U32, +k: M.Item, +r: U32, {PL}, +w: B.Work, +tp: T.Below(p, M.one()), +tq: T.Below(q, M.one()), +tr: T.Below(r, M.one()),
  +x: Spaced(gg, qq, pp, p, q), +hr: T.Below(r, gg)) -> Kept(gg, qq, pp, B.three.go(gone, a, p, b, q, k, r, s, M.one(), parts, t, ln, w)):
  match gone:
    case Some{{+v}}:
      kept_two(B.leave(M.lead(q, s, M.one()), parts, t, ln, b, v), {UA}, mk, s, b, M.lead(q, s, M.one()), k, r, parts, t, ln, v, D.cut_in(M.lower(M.rounded((q + s : U32)), M.one())), tr,
        (T.below_trans(r, gg, qq, hr, {m('order')}), Inl{{hr}}))
    case None{{}}:
      +y = {{spaced_on({UA}, mk, p, q, s, tp, tq, x) : Spaced(gg, qq, pp, p, M.follow(q, p, s, M.one()))}}
      (y, third_on({UA}, mk, M.follow(q, p, s, M.one()), r, s, D.cut_in(M.lower(M.rounded((q + M.lower(M.above(M.above(p, M.gap()), q), s) : U32)), M.one())), tr,
        D.fst(T.Below(M.follow(q, p, s, M.one()), qq), Either<&2, &2, T.Below(M.follow(q, p, s, M.one()), gg), T.Le(T.val(pp), T.val(p))>, y), hr))

def lead_space({U}, {SP}, +p: U32, +q: U32, +tp: T.Below(p, M.one()), x: Spaced(gg, qq, pp, p, q)) -> Spaced(gg, qq, pp, M.lead(p, s, M.one()), q):
  (hq, y) = x
  match y:
    case Inl{{h}}:
      (hq, Inl{{h}})
    case Inr{{h}}:
      (hq, Inr{{lead_up(o, g, {SA}, p, T.val(pp), tp, h)}})

# All positions on the belt.
def Inside(load: M.Load) -> Data:
  match load:
    case M.Empty{{}}:
      Unit
    case M.One{{+a, +p}}:
      T.Below(p, M.one())
    case M.Two{{+a, +p, +b, +q}}:
      M.Both(T.Below(p, M.one()), T.Below(q, M.one()))
    case M.Three{{+a, +p, +b, +q, +k, +r}}:
      M.Both(T.Below(p, M.one()), M.Both(T.Below(q, M.one()), T.Below(r, M.one())))

def roll_keeps(load: M.Load, {U}, +{MK}, {SP}, +nap: Nat, {PL}, +w: B.Work, +ins: Inside(load), +x: Apart(gg, qq, pp, load)) -> Kept(gg, qq, pp, B.roll(load, nap, s, M.one(), parts, t, ln, w)):
  match load:
    case M.Empty{{}}:
      Unit{{}}
    case M.One{{+a, +p}}:
      lone(B.leave(M.lead(p, s, M.one()), parts, t, ln, a, w), gg, qq, pp, a, M.lead(p, s, M.one()), w)
    case M.Two{{+a, +p, +b, +q}}:
      kept_two(B.leave(M.lead(p, s, M.one()), parts, t, ln, a, w), {UA}, mk, s, a, M.lead(p, s, M.one()), b, q, parts, t, ln, w, D.cut_in(M.lower(M.rounded((p + s : U32)), M.one())),
        D.snd(T.Below(p, M.one()), T.Below(q, M.one()), ins), lead_space({UA}, {SA}, p, q, D.fst(T.Below(p, M.one()), T.Below(q, M.one()), ins), x))
    case M.Three{{+a, +p, +b, +q, +k, +r}}:
      +i2 = {{D.snd(T.Below(p, M.one()), M.Both(T.Below(q, M.one()), T.Below(r, M.one())), ins) : M.Both(T.Below(q, M.one()), T.Below(r, M.one()))}}
      kept_three(B.leave(M.lead(p, s, M.one()), parts, t, ln, a, w), {UA}, mk, s, a, M.lead(p, s, M.one()), b, q, k, r, parts, t, ln, w, D.cut_in(M.lower(M.rounded((p + s : U32)), M.one())),
        D.fst(T.Below(q, M.one()), T.Below(r, M.one()), i2), D.snd(T.Below(q, M.one()), T.Below(r, M.one()), i2),
        lead_space({UA}, {SA}, p, q, D.fst(T.Below(p, M.one()), M.Both(T.Below(q, M.one()), T.Below(r, M.one())), ins), D.fst(Spaced(gg, qq, pp, p, q), T.Below(r, gg), x)), D.snd(Spaced(gg, qq, pp, p, q), T.Below(r, gg), x))

# ---- How far the last item can be ----

# Some item is at y or less.
def Young(+y: U32, load: M.Load) -> Data:
  match load:
    case M.Empty{{}}:
      Empty
    case M.One{{+a, +p}}:
      T.Below(p, y)
    case M.Two{{+a, +p, +b, +q}}:
      Either<&2, &2, T.Below(p, y), T.Below(q, y)>
    case M.Three{{+a, +p, +b, +q, +k, +r}}:
      Either<&2, &2, T.Below(p, y), Either<&2, &2, T.Below(q, y), T.Below(r, y)>>

# A step from y ends at z at most, short of the end.
{bundle('Step','+y: U32, +s: U32, +z: U32','y, s, z',[('cap','M.Yes(T.capped((y + s : U32), z))'),('top','T.Under((y + s : U32), 1073741824)'),('ty','M.No(T.tall32(y))'),('ts','M.No(T.tall32(s))'),('no','M.No(U32.is_le(M.one(), z))')])}
def stepped(+y: U32, +s: U32, +z: U32, +st: Step(y, s, z), +p: U32, +m: U32, +hp: T.Below(p, y), +hm: T.Below(m, s)) -> T.Below(M.within(M.lower(M.rounded((p + m : U32)), M.one())), z):
  +le = {{D.add_le(p, m, y, s, step_ty(y, s, z, st), step_ts(y, s, z, st), hp, hm) : T.Below((p + m : U32), (y + s : U32))}}
  cut_top(M.rounded((p + m : U32)), z, T.rounded_under((p + m : U32), (y + s : U32), z, le, T.lt_of((p + m : U32), (y + s : U32), 1073741824, le, step_top(y, s, z, st)), step_cap(y, s, z, st)))

def lead_young(+y: U32, +s: U32, +z: U32, +st: Step(y, s, z), +p: U32, +hp: T.Below(p, y)) -> T.Below(M.lead(p, s, M.one()), z):
  stepped(y, s, z, st, p, s, hp, D.below_refl(s))

def follow_young(+y: U32, +s: U32, +z: U32, +st: Step(y, s, z), +q: U32, +ahead: U32, +hq: T.Below(q, y)) -> T.Below(M.follow(q, ahead, s, M.one()), z):
  +a = {{M.above(M.above(ahead, M.gap()), q) : U32}}
  stepped(y, s, z, st, q, M.lower(a, s), hq, D.lower_right(a, s, U32.is_lt(s, a), {{==}}))

def short_end(+p: U32, +z: U32, +hp: T.Below(p, z), +no: M.No(U32.is_le(M.one(), z)), b: Bool, +e: {{U32.is_le(M.one(), p) == b : Bool}}) -> {{b == False{{}} : Bool}}:
  match b:
    case False{{}}:
      {{==}}
    case True{{}}:
      Empty.absurd({{True{{}} == False{{}} : Bool}}, A.false_true(Equal.trans(Bool, False{{}}, U32.is_le(M.one(), z), True{{}}, Equal.sym(Bool, U32.is_le(M.one(), z), False{{}}, no), T.below_trans(M.one(), p, z, e, hp))))

# Short of the end, nothing leaves.
def stays(+p: U32, +z: U32, +hp: T.Below(p, z), +no: M.No(U32.is_le(M.one(), z)), {PL}, +a: M.Item, +w: B.Work) -> {{B.leave(p, parts, t, ln, a, w) == None{{}} : Maybe<&2, B.Work>}}:
  %Equal.sym(Bool, U32.is_le(M.one(), p), False{{}}, short_end(p, z, hp, no, U32.is_le(M.one(), p), {{==}})) : {{B.exits(_, parts, t, ln, a, w) == None{{}} : Maybe<&2, B.Work>}}
  {{==}}

def Fresh(+z: U32, r: B.Moved) -> Data:
  match r:
    case B.Moved{{B.Belt{{+load, +low, +nap}}, +w}}:
      Young(z, load)
    case o:
      Empty

def fresh_one(+z: U32, +no: M.No(U32.is_le(M.one(), z)), +a: M.Item, +p: U32, {PL}, +w: B.Work, +hp: T.Below(p, z)) -> Fresh(z, B.move1(a, p, parts, t, ln, w)):
  %Equal.sym(Maybe<&2, B.Work>, B.leave(p, parts, t, ln, a, w), None{{}}, stays(p, z, hp, no, parts, t, ln, a, w)) : Fresh(z, B.one.go(_, a, p, w))
  hp

def fresh_two_b(gone: Maybe<&2, B.Work>, +y: U32, +s: U32, +z: U32, +st: Step(y, s, z), +a: M.Item, +p: U32, +b: M.Item, +q: U32, {PL}, +w: B.Work, +hq: T.Below(q, y)) -> Fresh(z, B.two.go(gone, a, p, b, q, s, M.one(), parts, t, ln, w)):
  match gone:
    case Some{{+v}}:
      fresh_one(z, step_no(y, s, z, st), b, M.lead(q, s, M.one()), parts, t, ln, v, lead_young(y, s, z, st, q, hq))
    case None{{}}:
      Inr{{follow_young(y, s, z, st, q, p, hq)}}

def fresh_two(+y: U32, +s: U32, +z: U32, +st: Step(y, s, z), +a: M.Item, +p: U32, +b: M.Item, +q: U32, {PL}, +w: B.Work, x: Either<&2, &2, T.Below(p, z), T.Below(q, y)>) -> Fresh(z, B.move2(a, p, b, q, s, M.one(), parts, t, ln, w)):
  match x:
    case Inl{{+hp}}:
      %Equal.sym(Maybe<&2, B.Work>, B.leave(p, parts, t, ln, a, w), None{{}}, stays(p, z, hp, step_no(y, s, z, st), parts, t, ln, a, w)) : Fresh(z, B.two.go(_, a, p, b, q, s, M.one(), parts, t, ln, w))
      Inl{{hp}}
    case Inr{{+hq}}:
      fresh_two_b(B.leave(p, parts, t, ln, a, w), y, s, z, st, a, p, b, q, parts, t, ln, w, hq)

def fresh_three_b(gone: Maybe<&2, B.Work>, +y: U32, +s: U32, +z: U32, +st: Step(y, s, z), +a: M.Item, +p: U32, +b: M.Item, +q: U32, +k: M.Item, +r: U32, {PL}, +w: B.Work, x: Either<&2, &2, T.Below(q, y), T.Below(r, y)>) ->
    Fresh(z, B.three.go(gone, a, p, b, q, k, r, s, M.one(), parts, t, ln, w)):
  match gone x:
    case Some{{+v}} Inl{{+h}}:
      fresh_two(y, s, z, st, b, M.lead(q, s, M.one()), k, r, parts, t, ln, v, Inl{{lead_young(y, s, z, st, q, h)}})
    case Some{{+v}} Inr{{+h}}:
      fresh_two(y, s, z, st, b, M.lead(q, s, M.one()), k, r, parts, t, ln, v, Inr{{h}})
    case None{{}} Inl{{+h}}:
      Inr{{Inl{{follow_young(y, s, z, st, q, p, h)}}}}
    case None{{}} Inr{{+h}}:
      Inr{{Inr{{follow_young(y, s, z, st, r, M.follow(q, p, s, M.one()), h)}}}}

def fresh_three(+y: U32, +s: U32, +z: U32, +st: Step(y, s, z), +a: M.Item, +p: U32, +b: M.Item, +q: U32, +k: M.Item, +r: U32, {PL}, +w: B.Work, x: Either<&2, &2, T.Below(p, z), Either<&2, &2, T.Below(q, y), T.Below(r, y)>>) ->
    Fresh(z, B.move3(a, p, b, q, k, r, s, M.one(), parts, t, ln, w)):
  match x:
    case Inl{{+hp}}:
      %Equal.sym(Maybe<&2, B.Work>, B.leave(p, parts, t, ln, a, w), None{{}}, stays(p, z, hp, step_no(y, s, z, st), parts, t, ln, a, w)) : Fresh(z, B.three.go(_, a, p, b, q, k, r, s, M.one(), parts, t, ln, w))
      Inl{{hp}}
    case Inr{{h}}:
      fresh_three_b(B.leave(p, parts, t, ln, a, w), y, s, z, st, a, p, b, q, k, r, parts, t, ln, w, h)

# After a visit some item is at z or less, and the belt isn't empty.
def roll_fresh(load: M.Load, +y: U32, +s: U32, +z: U32, +st: Step(y, s, z), +nap: Nat, {PL}, +w: B.Work, +x: Young(y, load)) -> Fresh(z, B.roll(load, nap, s, M.one(), parts, t, ln, w)):
  match load:
    case M.Empty{{}}:
      Empty.absurd(Fresh(z, B.roll(M.Empty{{}}, nap, s, M.one(), parts, t, ln, w)), x)
    case M.One{{+a, +p}}:
      fresh_one(z, step_no(y, s, z, st), a, M.lead(p, s, M.one()), parts, t, ln, w, lead_young(y, s, z, st, p, x))
    case M.Two{{+a, +p, +b, +q}}:
      fresh_two(y, s, z, st, a, M.lead(p, s, M.one()), b, q, parts, t, ln, w, first_lead(y, s, z, st, p, T.Below(q, y), x))
    case M.Three{{+a, +p, +b, +q, +k, +r}}:
      fresh_three(y, s, z, st, a, M.lead(p, s, M.one()), b, q, k, r, parts, t, ln, w, first_lead(y, s, z, st, p, Either<&2, &2, T.Below(q, y), T.Below(r, y)>, x))

# The entrance is no further than that item.
def young_low(load: M.Load, +y: U32, x: Young(y, load)) -> T.Below(D.lowest(load), y):
  match load x:
    case M.Empty{{}} z:
      Empty.absurd(T.Below(M.one(), y), z)
    case M.One{{+a, +p}} z:
      z
    case M.Two{{+a, +p, +b, +q}} Inl{{z}}:
      T.below_trans(M.lower(p, q), p, y, T.lower_le(p, q, U32.is_lt(q, p), {{==}}), z)
    case M.Two{{+a, +p, +b, +q}} Inr{{z}}:
      T.below_trans(M.lower(p, q), q, y, D.lower_right(p, q, U32.is_lt(q, p), {{==}}), z)
    case M.Three{{+a, +p, +b, +q, +k, +r}} Inl{{z}}:
      T.below_trans(M.lower(M.lower(p, q), r), M.lower(p, q), y, T.lower_le(M.lower(p, q), r, U32.is_lt(r, M.lower(p, q)), {{==}}), T.below_trans(M.lower(p, q), p, y, T.lower_le(p, q, U32.is_lt(q, p), {{==}}), z))
    case M.Three{{+a, +p, +b, +q, +k, +r}} Inr{{Inl{{z}}}}:
      T.below_trans(M.lower(M.lower(p, q), r), M.lower(p, q), y, T.lower_le(M.lower(p, q), r, U32.is_lt(r, M.lower(p, q)), {{==}}), T.below_trans(M.lower(p, q), q, y, D.lower_right(p, q, U32.is_lt(q, p), {{==}}), z))
    case M.Three{{+a, +p, +b, +q, +k, +r}} Inr{{Inr{{z}}}}:
      T.below_trans(M.lower(M.lower(p, q), r), r, y, D.lower_right(M.lower(p, q), r, U32.is_lt(r, M.lower(p, q)), {{==}}), z)

def low_two(b: Bool, +p: U32, +q: U32, +y: U32, x: T.Below(M.pick(b, q, p), y)) -> Either<&2, &2, T.Below(p, y), T.Below(q, y)>:
  match b:
    case True{{}}:
      Inr{{x}}
    case False{{}}:
      Inl{{x}}

def low_three(+p: U32, +q: U32, +r: U32, +y: U32, x: Either<&2, &2, T.Below(M.lower(p, q), y), T.Below(r, y)>) -> Either<&2, &2, T.Below(p, y), Either<&2, &2, T.Below(q, y), T.Below(r, y)>>:
  match x:
    case Inl{{z}}:
      low_first(low_two(U32.is_lt(q, p), p, q, y, z))
    case Inr{{z}}:
      Inr{{Inr{{z}}}}

# And some item is there.
def low_young(load: M.Load, +y: U32, +no: M.No(U32.is_le(M.one(), y)), x: T.Below(D.lowest(load), y)) -> Young(y, load):
  match load:
    case M.Empty{{}}:
      A.false_true(Equal.trans(Bool, False{{}}, U32.is_le(M.one(), y), True{{}}, Equal.sym(Bool, U32.is_le(M.one(), y), False{{}}, no), x))
    case M.One{{+a, +p}}:
      x
    case M.Two{{+a, +p, +b, +q}}:
      low_two(U32.is_lt(q, p), p, q, y, x)
    case M.Three{{+a, +p, +b, +q, +k, +r}}:
      low_three(p, q, r, y, low_two(U32.is_lt(r, M.lower(p, q)), M.lower(p, q), r, y, x))
'''
o=o.replace('def low_three(','''def low_first(-A: Data, -B: Data, -C: Data, x: Either<&2, &2, A, B>) -> Either<&2, &2, A, Either<&2, &2, B, C>>:
  match x:
    case Inl{z}:
      Inl{z}
    case Inr{z}:
      Inr{Inl{z}}

def low_three(''',1).replace('low_first(low_two','low_first(T.Below(p, y), T.Below(q, y), T.Below(r, y), low_two')
o=o.replace('# After a visit some item is at z','''def first_lead(+y: U32, +s: U32, +z: U32, +st: Step(y, s, z), +p: U32, -R: Data, x: Either<&2, &2, T.Below(p, y), R>) -> Either<&2, &2, T.Below(M.lead(p, s, M.one()), z), R>:
  match x:
    case Inl{h}:
      Inl{lead_young(y, s, z, st, p, h)}
    case Inr{h}:
      Inr{h}

# After a visit some item is at z''',1)
open('/tmp/claude-0/s/650155330408/scratchpad/roll3.bend','w').write(o)
