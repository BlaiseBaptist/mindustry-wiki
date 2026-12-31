#!/usr/bin/env python3
"""Writes model/FivePull.bend: FourUp.pull_is, but the neighbours that are kept are named, not only that they are the same ones."""
import re
src=open('model/FourUp.bend').read()
names=re.findall(r'^(?:def|law) ([a-z_A-Z.]+)',src,re.M)
def block(kind,n):
    m=re.search(rf'^{kind} {re.escape(n)}\b.*?(?=^(?:def|law|#|type) |\Z)',src,re.M|re.S); return m.group(0)
own=['pulled_as','pull_go','pull','Moves','named','moved_is','moved_go','pull_is','Pulled']
out=[('def','Pulled'),('def','pulled_as'),('def','pull_go'),('def','pull'),('def','Moves'),('def','named'),('def','moved_is'),('def','moved_go'),('law','pull_is'),('def','pull_is')]
def pre(t):
    def f(m):
        w=m.group(0)
        return w if w in own else 'U.'+w
    # a call or a use as a name, not a field or a keyword argument
    return re.sub(r'(?<![\w.])('+'|'.join(sorted((re.escape(n) for n in names),key=len,reverse=True))+r')(?=\()',f,t)
s='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FourUp.bend as U
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as V

# One step of an unloader, as FourUp.pull_is, but it names the neighbours that are
# kept, with how long each has gone unused. Written by explore/three/gen/pull5.py.

'''
BODY='''  &p:B.Partner -> &q:B.Partner -> &qs:+List<B.Partner> -> ((U.Of(p, ps) & U.Of(q, ps)) &
    ((M.Yes(B.takes_of(U.look(parts, B.cells_of(w), me, item, p))) & M.Yes(B.gives_of(U.look(parts, B.cells_of(w), me, item, q)))) &
      (Found(p, q, ps, parts, B.cells_of(w), me, item) &
        (({qs == U.after(ps, parts, B.cells_of(w), me, item, None{}, None{}) : +List<B.Partner>} & U.Kept(p, q, parts, me, item, w, now, full, qs, out)) |
          ({qs == U.after(ps, parts, B.cells_of(w), me, item, Some{U.partner_to(q)}, Some{U.partner_to(p)}) : +List<B.Partner>} & (Moving(p, q, parts, B.cells_of(w), me, item) & U.Went(p, q, parts, t, me, item, w, now, full, qs, out)))))))

'''
HOW='({qs == U.after(ps, parts, B.cells_of(w), me, item, None{}, None{}) : +List<B.Partner>} & U.Kept(p, q, parts, me, item, w, now, full, qs, out)) |\n    ({qs == U.after(ps, parts, B.cells_of(w), me, item, Some{U.partner_to(q)}, Some{U.partner_to(p)}) : +List<B.Partner>} & (Moving(p, q, parts, B.cells_of(w), me, item) & U.Went(p, q, parts, t, me, item, w, now, full, qs, out)))'
WENT='''# They aren't equally full, or q itself has no room.
def Moving(+p: B.Partner, +q: B.Partner, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item) -> Data:
  M.Yes(Bool.not(Nat.is_eq(U.load_at(U.look(parts, cells, me, item, q)), U.load_at(U.look(parts, cells, me, item, p)))) || Bool.not(B.takes_of(U.look(parts, cells, me, item, q))))

# p is the first that takes the item in the sorted order, q the last that gives it.
def Found(+p: B.Partner, +q: B.Partner, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item) -> Data:
  M.Both({B.first_taker(U.sorted(ps, parts, cells, me, item)) == Some{U.look(parts, cells, me, item, p)} : Maybe<&2, B.Stat>},
    {B.last_giver(U.sorted(ps, parts, cells, me, item)) == Some{U.look(parts, cells, me, item, q)} : Maybe<&2, B.Stat>})

def Ends(+p: B.Partner, +q: B.Partner, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item) -> Type:
  (U.Of(p, ps) & U.Of(q, ps)) & Found(p, q, ps, parts, cells, me, item)

# The work after item went to the neighbour at to.
def handed(+parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +w: B.Work, +to: Nat, +dir: Game.Rot) -> B.Work:
  B.hand(3n, parts, t, Some{to}, B.part_at(parts, Some{to}), B.cell_at(B.cells_of(w), Some{to}), dir, B.plain(me), item, w)

# One item from q to p.
def Went(+p: B.Partner, +q: B.Partner, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +w: B.Work, +now: U32, +full: U32, +qs: +List<B.Partner>, +out: B.Moved) -> Data:
  {out == U.gone(U.partner_to(q), item, now, full, qs, handed(parts, t, me, item, w, U.partner_to(p), U.partner_dir(p))) : B.Moved}

def sent_on(ok: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: M.Item, +sor: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +tk: M.Yes(ok)) ->
    {B.lifted(B.sent(ok, parts, t, Some{to}, dir, B.plain(me), item, w), from, to, item, sor, now, full, w) == U.gone(from, item, now, full, B.ranks(B.kept(sor, Some{from}, Some{to})), handed(parts, t, me, item, w, to, dir)) : B.Moved}:
  match ok:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({B.lifted(None{}, from, to, item, sor, now, full, w) == U.gone(from, item, now, full, B.ranks(B.kept(sor, Some{from}, Some{to})), handed(parts, t, me, item, w, to, dir)) : B.Moved}, A.false_true(tk))

'''
NAMED='''def named(+x: B.Stat, +y: B.Stat, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +w: B.Work, +now: U32,
  +full: U32, +v: V.Valves(parts, B.cells_of(w)), +tk: M.Yes(B.takes_of(x)), +gv: M.Yes(B.gives_of(y)),
  +f: {B.first_taker(U.sorted(ps, parts, B.cells_of(w), me, item)) == Some{x} : Maybe<&2, B.Stat>}, +b: {B.last_giver(U.sorted(ps, parts, B.cells_of(w), me, item)) == Some{y} : Maybe<&2, B.Stat>},
  hx: U.Whose(x, ps, parts, B.cells_of(w), me, item), hy: U.Whose(y, ps, parts, B.cells_of(w), me, item)) ->
    Moves(ps, parts, t, me, item, w, now, full, x, y):
  (+p, r) = hx
  (op, +ep) = r
  (+q, s) = hy
  (oq, +eq) = s
  %ep : Moves(ps, parts, t, me, item, w, now, full, _, y)
  %eq : Moves(ps, parts, t, me, item, w, now, full, U.look(parts, B.cells_of(w), me, item, p), _)
  pull(p, q, ps, parts, t, me, item, w, now, full, v,
    ((op, oq), ((%Equal.sym(B.Stat, U.look(parts, B.cells_of(w), me, item, p), x, ep) : {B.first_taker(U.sorted(ps, parts, B.cells_of(w), me, item)) == Some{_} : Maybe<&2, B.Stat>}
        f), (%Equal.sym(B.Stat, U.look(parts, B.cells_of(w), me, item, q), y, eq) : {B.last_giver(U.sorted(ps, parts, B.cells_of(w), me, item)) == Some{_} : Maybe<&2, B.Stat>}
        b))),
    (%Equal.sym(B.Stat, U.look(parts, B.cells_of(w), me, item, p), x, ep) : M.Yes(B.takes_of(_))
      tk),
    (%Equal.sym(B.Stat, U.look(parts, B.cells_of(w), me, item, q), y, eq) : M.Yes(B.gives_of(_))
      gv))
'''
TAIL='''
# ---- What the order says ----

# Who else takes the item comes later in the order than p.
law first_of:
  for +p: B.Partner
  for +ps: +List<B.Partner>
  for +parts: +List<B.Part>
  for +cells: +List<B.Cell>
  for +me: Nat
  for +item: M.Item
  for +e: {B.first_taker(U.sorted(ps, parts, cells, me, item)) == Some{U.look(parts, cells, me, item, p)} : Maybe<&2, B.Stat>}
  for +r: B.Partner
  for m: U.Of(r, ps)
  for +k: M.Yes(B.takes_of(U.look(parts, cells, me, item, r)))
  U.Fore(U.look(parts, cells, me, item, p), U.look(parts, cells, me, item, r))

def front_at(+x: B.Stat, +ss: +List<B.Stat>, f: U.First(ss, Some{x}), +s: B.Stat, m: U.Among(s, ss), +e: M.Yes(B.takes_of(s))) -> U.Fore(x, s):
  (a, r) = f
  (b, c) = r
  c(s, m, e)

def first_of(p, ps, parts, cells, me, item, e, r, m, k):
  front_at(U.look(parts, cells, me, item, p), U.sorted(ps, parts, cells, me, item), (%e : U.First(U.sorted(ps, parts, cells, me, item), _)
    U.first_is(U.sorted(ps, parts, cells, me, item), U.sort_sorted(U.seen(ps, parts, cells, me, item), Nil{}, Unit{}))), U.look(parts, cells, me, item, r), U.seen_of(r, ps, parts, cells, me, item, m), k)

# Who else gives it comes before q.
law last_of:
  for +q: B.Partner
  for +ps: +List<B.Partner>
  for +parts: +List<B.Part>
  for +cells: +List<B.Cell>
  for +me: Nat
  for +item: M.Item
  for +e: {B.last_giver(U.sorted(ps, parts, cells, me, item)) == Some{U.look(parts, cells, me, item, q)} : Maybe<&2, B.Stat>}
  for +r: B.Partner
  for m: U.Of(r, ps)
  for +k: M.Yes(B.gives_of(U.look(parts, cells, me, item, r)))
  U.Fore(U.look(parts, cells, me, item, r), U.look(parts, cells, me, item, q))

def back_at(+y: B.Stat, +ss: +List<B.Stat>, f: U.Last(ss, Some{y}), +s: B.Stat, m: U.Among(s, ss), +e: M.Yes(B.gives_of(s))) -> U.Fore(s, y):
  (a, r) = f
  (b, c) = r
  c(s, m, e)

def last_of(q, ps, parts, cells, me, item, e, r, m, k):
  back_at(U.look(parts, cells, me, item, q), U.sorted(ps, parts, cells, me, item), (%e : U.Last(U.sorted(ps, parts, cells, me, item), _)
    U.last_is(U.sorted(ps, parts, cells, me, item), U.sort_sorted(U.seen(ps, parts, cells, me, item), Nil{}, Unit{}))), U.look(parts, cells, me, item, r), U.seen_of(r, ps, parts, cells, me, item, m), k)
'''
for k,n in out:
    t=pre(block(k,n))
    if n=='Pulled': t=t[:t.index('  &p:')]+BODY
    if n=='pulled_as':
        t=re.sub(r'\n  k: U\.Kin\(ps, qs\), how: .*?\)\) ->',lambda m:'\n  how: '+HOW+') ->',t,flags=re.S).replace('(b, (k, how))','(b, how)')
    if n=='pull_go':
        t=re.sub(r' U\.kin\(ps, .*?\),\n',r'\n',t).replace('        Inr{U.went(','        Inr{({==}, U.went(').replace('        Inl{U.kept_with(','        Inl{({==}, U.kept_with(')
        t=t.replace('item, w, v))})','item, w, v)))})').replace('item, q))), c))})','item, q))), c)))})').replace("B.Partner{from, qd, qu}))), c))})","B.Partner{from, qd, qu}))), c)))})")
        t=re.sub(r'c\)\)\}\)',r'c)))})',t) if 'c)))})' not in t else t
    if n=='pull_go':
        i=t.index('        Inr{({==}, U.went('); j=t.index('    case False{}:',i)
        t=t[:i]+'''        Inr{({==}, (c, sent_on(B.accepts(3n, parts, B.cells_of(w), Some{to}, B.part_at(parts, Some{to}), B.cell_at(B.cells_of(w), Some{to}), dir, B.plain(me), item), to, dir, from, item,
          U.sorted(ps, parts, B.cells_of(w), me, item), now, full, parts, t, me, w, tk)))})
'''+t[j:]
    if n=='Pulled': s+=WENT
    t=t.replace('U.Went(','Went(').replace('U.Ends(','Ends(')
    if n=='named': t=NAMED
    if n=='moved_is':
        t=t.replace('def moved_is(to: Maybe<&2, B.Stat>, from: Maybe<&2, B.Stat>,','def moved_is(to: Maybe<&2, B.Stat>, from: Maybe<&2, B.Stat>,',1)
        t=t.replace('gv: U.Giver(U.sorted(ps, parts, B.cells_of(w), me, item))) ->','gv: U.Giver(U.sorted(ps, parts, B.cells_of(w), me, item)),\n  +e1: {B.first_taker(U.sorted(ps, parts, B.cells_of(w), me, item)) == to : Maybe<&2, B.Stat>}, +e2: {B.last_giver(U.sorted(ps, parts, B.cells_of(w), me, item)) == from : Maybe<&2, B.Stat>}) ->')
        t=t.replace('v, b, e, c, g, U.whose_sorted','v, b, e, e1, e2, U.whose_sorted')
    if n=='moved_go': t=t.rstrip('\n'); assert t.endswith('so), b, a)'); t=t[:-1]+', {==}, {==})'
    s+=t.rstrip('\n')+'\n\n'
open('model/FivePull.bend','w').write(s.rstrip('\n')+'\n'+TAIL)
