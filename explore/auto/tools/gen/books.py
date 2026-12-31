import re,subprocess
S='/tmp/claude-0/s/748341760980/scratchpad/'
b1=open(S+'b1').read(); b2=open(S+'b2').read()
H='''import Base
import ./Arith.bend as A
import ./AutoCount.bend as Co
import ./AutoFire.bend as Fi
import ./AutoOpen.bend as Op
import ./AutoOutlet.bend as Ou
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoSell.bend as Sl
import ./AutoSold.bend as Sd
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoStow.bend as Sw
import ./AutoTally.bend as Ta
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Oven.bend as Ov
import ./Stock.bend as St
import ./Timing.bend as T

'''
f=['e','t','i','near','xs','x0','item','m','o','g','quick','side','z','n','top','had']
ty={'e':'S.Hall','t':'B.Tick','i':'Nat','near':'+List<B.Way>','xs':'+List<Sp.Spot>','x0':'Sp.Spot','item':'M.Item','m':'Nat','o':'Nat','g':'Nat','quick':'Bool','side':'Bool','z':'Pu.Sizes','n':'Nat','top':'Nat','had':'Nat'}
OW='Owner{'+', '.join(f)+'}'; POW='Owner{'+', '.join('+'+x for x in f)+'}'
s=H+'''# The whole update of a smelter: what it cooks and what it hands over. The books
# are those of ThreeRuns.bend, for any print.

# ---- What is kept while silicon leaves ----

# i: the smelter, near: its neighbours, x0: its spot, that keeps its old value. xs:
# the spots at the start. o: its outlet, that owes g rounds for an item.
type Owner is Data:
  Owner{'''+', '.join(x+': '+ty[x] for x in f)+'''}

def oven(u: Owner) -> Ov.Oven:
  match u:
    case '''+OW+''':
      Ov.Oven{S.h_parts(e), t, i, near}

def ts(u: Owner) -> M.Timing:
  match u:
    case '''+OW+''':
      Sp.r_t(S.h_r(e))

# had: sold before.
def had_of(u: Owner) -> Nat:
  match u:
    case '''+OW+''':
      had

# What was checked of its ways.
def Fixed(+u: Owner) -> Data:
  match u:
    case '''+POW+''':
      M.Both(M.Both(M.Yes(Pl.is_melt(Some{x0})), T.Le(1n, g)), M.Both(M.Both(M.Yes(Sw.sort_of(List.get(&2, Sp.Spot, Pl.p_kinds(S.h_p(e)), o), quick, side)), Pu.Gears(S.h_r(e), z)),
        M.Yes(Pl.all_ways(near, Pl.Drops{o, g, quick, side}, S.h_parts(e), i))))

def Now(+u: Owner, +k: Nat, +w: B.Work, +ys: +List<Sp.Spot>) -> Data:
  match u:
    case '''+POW+''':
      M.Both(Pu.Stand(e, Some{i}, ys, w), M.Both({Co.five(ys, item, m) == Co.more_worth(Nat.mul(40n, k), Co.five(xs, item, m)) : Co.Five},
        M.Both({List.get(&2, Sp.Spot, ys, i) == Some{x0} : Maybe<&2, Sp.Spot>}, M.Both(St.OneOf({k == 0n : Nat}, T.Le(1n, Ta.open_in(ys, o))),
          M.Both(Ta.Outlets(Pl.p_outs(S.h_p(e)), ys, o, Ou.given(g, k)), Pu.Fuel(Nat.add(k, n), top, w))))))

# k silicon left.
def Gives(+u: Owner, +k: Nat, +w: B.Work) -> Data:
  M.Both(M.Both(Fixed(u), T.Le(had_of(u), Sl.sold_of(w))), Sigma<&2, &2, +List<Sp.Spot>, +ys => Now(u, k, w, ys)>)

def gives_valves(+u: Owner, +k: Nat, +w: B.Work, +h: Gives(u, k, w)) -> Mo.Valves(Ov.parts_of(oven(u)), B.cells_of(w)):
  match u:
    case '''+POW+''':
      (l, s) = h
      (+ys, r) = s
      (+st, r1) = r
      S.b_valves(e, ys, B.cells_of(w), Pu.before(Some{i}, Se.todo_of(w)), Se.done_of(w), Fi.in_todo(e, Some{i}, ys, w, st))

def near_all(ws: +List<B.Way>, +y: B.Way, +q: Pl.Test, +ps: +List<B.Part>, +i: Nat, +h: M.Yes(Pl.all_ways(ws, q, ps, i)), n: Mo.Near(y, ws)) -> M.Yes(Pl.every(q, Pl.beyond(ps, i, y))):
  match ws:
    case Nil{}:
      Empty.absurd(M.Yes(Pl.every(q, Pl.beyond(ps, i, y))), n)
    case Con{+x, +r}:
      match n:
        case Inl{e}:
          %e : M.Yes(Pl.every(q, Pl.beyond(ps, i, _)))
          M.left(Pl.every(q, Pl.beyond(ps, i, x)), Pl.all_ways(r, q, ps, i), h)
        case Inr{j}:
          near_all(r, y, q, ps, i, M.right(Pl.every(q, Pl.beyond(ps, i, x)), Pl.all_ways(r, q, ps, i), h), j)

def beyond_real(+ps: +List<B.Part>, +i: Nat, y: B.Way) -> Mo.Real(ps, Mo.beyond(ps, B.plain(i), M.Silicon{}, y)):
  match y:
    case B.Way{+to, +dir}:
      Mo.outs_real(3n, B.part_at(ps, Some{to}), ps, Some{to}, dir, B.plain(i), M.Silicon{}, {==})

def same_beyond(+ps: +List<B.Part>, +i: Nat, y: B.Way) -> {Mo.beyond(ps, B.plain(i), M.Silicon{}, y) == Pl.beyond(ps, i, y) : +List<Mo.Door>}:
  match y:
    case B.Way{+to, +dir}:
      {==}

def worth_twice(+k: Nat, a: Co.Five) -> {Co.more_worth(40n, Co.more_worth(Nat.mul(40n, k), a)) == Co.more_worth(Nat.mul(40n, 1n+k), a) : Co.Five}:
  match a:
    case Co.Five{+h, +o, +y, +d, +w}:
      %Equal.sym(Nat, Nat.mul(40n, 1n+k), Nat.add(40n, Nat.mul(40n, k)), A.mul_succ(40n, k)) : {Co.Five{h, o, y, d, Nat.add(Nat.add(w, Nat.mul(40n, k)), 40n)} == Co.Five{h, o, y, d, Nat.add(w, _)} : Co.Five}
      %Equal.sym(Nat, Nat.add(Nat.add(w, Nat.mul(40n, k)), 40n), Nat.add(w, Nat.add(Nat.mul(40n, k), 40n)), A.add_assoc(w, Nat.mul(40n, k), 40n)) : {Co.Five{h, o, y, d, _} == Co.Five{h, o, y, d, Nat.add(w, Nat.add(40n, Nat.mul(40n, k)))} : Co.Five}
      %A.add_comm(40n, Nat.mul(40n, k)) : {Co.Five{h, o, y, d, Nat.add(w, _)} == Co.Five{h, o, y, d, Nat.add(w, Nat.add(40n, Nat.mul(40n, k)))} : Co.Five}
      {==}

def gives_on('''+', '.join('+%s: %s'%(x,ty[x]) for x in f)+''', +k: Nat, +v: B.Work, +ys: +List<Sp.Spot>, +fi: M.Both(Fixed('''+OW+'''), T.Le(had, Sl.sold_of(v))), +sum: {Co.five(ys, item, m) == Co.more_worth(Nat.mul(40n, k), Co.five(xs, item, m)) : Co.Five},
  h: Sw.Stows(e, Some{i}, ys, i, x0, item, m, Nat.add(k, n), top, o, g, Ou.given(g, k), v)) -> Gives('''+OW+''', 1n+k, v):
  (+zs, h1) = h
  (st, h2) = h1
  (+five, h3) = h2
  (get, h4) = h3
  (+op, h5) = h4
  (+ou, fu) = h5
  (fi, (zs, (st, (Equal.trans(Co.Five, Co.five(zs, item, m), Co.more_worth(40n, Co.five(ys, item, m)), Co.more_worth(Nat.mul(40n, 1n+k), Co.five(xs, item, m)), five,
      (%Equal.sym(Co.Five, Co.five(ys, item, m), Co.more_worth(Nat.mul(40n, k), Co.five(xs, item, m)), sum) : {Co.more_worth(40n, _) == Co.more_worth(Nat.mul(40n, 1n+k), Co.five(xs, item, m)) : Co.Five}
        worth_twice(k, Co.five(xs, item, m)))),
    (get, (Inr{op}, ((%Equal.sym(Nat, Ou.given(g, 1n+k), Nat.add(Nat.mul(40n, Nat.mul(5n, g)), Ou.given(g, k)), Ou.given_more(g, k)) : Ta.Outlets(Pl.p_outs(S.h_p(e)), zs, o, _)
      ou), fu)))))))

def gives_go('''+', '.join('+%s: %s'%(x,ty[x]) for x in f)+''', +k: Nat, +w: B.Work, +v: B.Work, +h: Gives('''+OW+''', k, w), l: T.Le(had, Sl.sold_of(v)) & Ov.Sends(oven('''+OW+'''), w, v)) -> Gives('''+OW+''', 1n+k, v):
  (fh, s) = h
  (+fi, hd) = fh
  (+a, b) = fi
  (+me, gs) = a
  (c, ev) = b
  (+so, gears) = c
  (+ys, r) = s
  (+st, r1) = r
  (+sum, r2) = r1
  (+get, r3) = r2
  (op, r4) = r3
  (+ou, fu) = r4
  (+hv, l0) = l
  (+y, l1) = l0
  (nr, l2) = l1
  gives_on('''+', '.join(f)+''', k, v, ys, (fi, hv), sum,
    Sw.stows_is(e, Some{i}, ys, i, x0, item, m, Nat.add(k, n), top, o, g, quick, side, Ou.given(g, k), z, gears, w, t, Mo.beyond(S.h_parts(e), B.plain(i), M.Silicon{}, y), v, get, me, gs, st, ou, fu, so, beyond_real(S.h_parts(e), i, y),
      (%Equal.sym(+List<Mo.Door>, Mo.beyond(S.h_parts(e), B.plain(i), M.Silicon{}, y), Pl.beyond(S.h_parts(e), i, y), same_beyond(S.h_parts(e), i, y)) : M.Yes(Pl.every(Pl.Drops{o, g, quick, side}, _))
        near_all(near, y, Pl.Drops{o, g, quick, side}, S.h_parts(e), i, ev, nr)), l2))

def sends_with(+x: Ov.Oven, +had: Nat, +w: B.Work, +v: B.Work, +y: B.Way, n: Mo.Near(y, Ov.near_of(x)), r: T.Le(had, Sl.sold_of(v)) & Mo.Landing(Ov.parts_of(x), Ov.tick_of(x), M.Silicon{}, Mo.beyond(Ov.parts_of(x), B.plain(Ov.me_of(x)), M.Silicon{}, y), w, v)) -> T.Le(had, Sl.sold_of(v)) & Ov.Sends(x, w, v):
  (le, l) = r
  (le, (y, (n, l)))

def sends_sold(+x: Ov.Oven, +had: Nat, +w: B.Work, +v: B.Work, +h: T.Le(had, Sl.sold_of(w)), l: Ov.Sends(x, w, v)) -> T.Le(had, Sl.sold_of(v)) & Ov.Sends(x, w, v):
  (+y, l1) = l
  (nr, l2) = l1
  sends_with(x, had, w, v, y, nr, Sd.pass_sold(had, Ov.parts_of(x), Ov.tick_of(x), M.Silicon{}, Mo.beyond(Ov.parts_of(x), B.plain(Ov.me_of(x)), M.Silicon{}, y), w, v, h, l2))

def gives_pass(+u: Owner, +k: Nat, +w: B.Work, +v: B.Work, +h: Gives(u, k, w), l: Ov.Sends(oven(u), w, v)) -> Gives(u, 1n+k, v):
  match u:
    case '''+POW+''':
      (+fh, s) = h
      gives_go('''+', '.join(f)+''', k, w, v, (fh, s), sends_sold(oven('''+OW+'''), had, w, v, M.snd(Fixed('''+OW+'''), T.Le(had, Sl.sold_of(w)), fh), l))

# ---- The books of one update ----

'''+b1+'\n\n# ---- Through B.cook and B.dump ----\n\n'
b2=re.sub(r'\bHere\b','Owner',b2).replace('OutWent','Gives').replace('a_oven','oven').replace('e_t(h_e(h))','ts(h)').replace('a_valves','gives_valves').replace('a_pass','gives_pass')
b2=re.sub(r'\ba_(lacked|worked|sent|ended|works|cooked|offers|timed|tock|tick|burns)\b',r'\1',b2).replace('ACooked','Cooked').replace('ADone','Done')
b2=b2.replace('~e => oven(e)','~oven')

b2=b2.replace("a, s, m, q), Gives(h, n, w))>>>>","a, s, m, q), M.Both(T.Le(n, 1n), Gives(h, n, w)))>>>>")
b2=b2.replace("a, s, m, q), M.Both(Gives(h, n, w), St.OneOf","a, s, m, q), M.Both(M.Both(T.Le(n, 2n), Gives(h, n, w)), St.OneOf")
b2=re.sub(r"\((books_(?:lack|on|gave|kept)\(.*\)), i\)\)\)\)\)",r"(\1, ({==}, i))))))",b2)
b2=b2.replace("+b: Books(ts(h), p, ready, n, lf, did, fin, a, s, m0, q), ","+b: Books(ts(h), p, ready, n, lf, did, fin, a, s, m0, q), +le: T.Le(n, 1n), ")
b2=re.sub(r"(books_more\(.*?b\)), \(i, ",r"\1, ((le, i), ",b2).replace("(fin, (b, (i, ","(fin, (b, ((A.le_trans(n, 1n, 2n, le, {==}), i), ")
b2=b2.replace("n, lf, did, fin, fire, m0, b, i)","n, lf, did, fin, fire, m0, b, le, i)").replace("  (b, i) = x4","  (+b, i0) = x4\n  (+le, i) = i0").replace("lf, did, fin, b, B.dump","lf, did, fin, b, le, B.dump")
s+=b2+'\n'
# destructuring: last names without +
s=s.replace('(+me, +gs) = a','(+me, gs) = a').replace('(c, +ev) = b','(c, ev) = b').replace('(+so, +gears) = c','(+so, gears) = c').replace('(+ou, +fu) = r4','(+ou, fu) = r4')
open('/home/user/mindustry-wiki/model/AutoBooks.bend','w').write(s)
