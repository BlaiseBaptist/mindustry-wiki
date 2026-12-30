#!/usr/bin/env python3
"""cook5.py FOURCOOK: writes model/FiveCook.bend from model/FourCook.bend of claude/bend2-four (9893016): a smelter's update in numbers."""
import sys,re
s=open(sys.argv[1]).read()
def rep(a,b,n=1):
    global s
    assert s.count(a)>=1,a
    if n: assert s.count(a)==n,(s.count(a),a)
    s=s.replace(a,b)
rep('import ./FourBelt.bend as Fb\nimport ./FourBoard.bend as F\nimport ./FourMoves.bend as Fm\n','import ./FiveBoard.bend as P\nimport ./FiveLanes.bend as Fb\nimport ./FiveMoves.bend as Fm\nimport ./FiveState.bend as F\n')
rep("# A smelter's update in the 24-tile print, in numbers: what it used and made, how\n# far its craft is, and how many silicon went to its belt.","# A smelter's update in the print with five smelters, in numbers: what it used and\n# made, how far its craft is, and how many silicon went to its belt. Written by\n# explore/three/gen/cook5.py from FourCook.bend of claude/bend2-four.")
# the hand
a=s.index('def rear_of('); b=s.index('def Baked(')
s=s[:a]+'''# The belt took nothing, or an item went out, or nothing was made.
def Handed(+h: Fb.Hand, +made: Nat, +sum: Nat, +n: Nat) -> Data:
  St.OneOf({sum == made : Nat}, St.OneOf(T.Le(1n, n), NoRoom(h)))

'''+s[b:]
a=s.index('# On the fifth tick nothing waits'); b=s.index('# The belt took nothing, or an item')
s=s[:a]+'''def NoRoom(h: Fb.Hand) -> Data:
  match h:
    case Fb.Hand{t, l, b, k, +w, +z, todo, q}:
      Fb.Refused(Fm.src_side(w), Fm.my_lane(w, z))

# On the fifth tick nothing waits in it, or its belt let nothing in.
def Fired(+fire: Bool, +m: Nat, +n: Nat, +h: Fb.Hand) -> Data:
  St.OneOf({fire == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), NoRoom(h))))

'''+s[b:]
s=s.replace('rear_of(h)','h')
s=s.replace('M.Both(Cr.Craft(t, l, q), Fb.Gave(h, n, w))','M.Both(Cr.Craft(t, l, q), M.Both(Handed(h, made, Nat.add(m, n), n), Fb.Gave(h, n, w)))')
s=s.replace('M.Both(Fired(fire, m, n, h), Fb.Gave(h, n, w))','M.Both(Fired(fire, m, n, h), M.Both(Handed(h, made, Nat.add(m, n), n), Fb.Gave(h, n, w)))')
# the belt took nothing
a=s.index('# ---- The belt took nothing ----'); b=s.index('# ---- The craft ----')
s=s[:a]+'''# ---- The belt took nothing ----

def same_strip(+w: Fm.Src, +q: Fb.Gear, +s0: F.Strip, +s: F.Strip, +woke: Bool, h: Fb.Filled(q, w, 0n, s0, s, woke)) -> {s == s0 : F.Strip}:
  M.fst({s == s0 : F.Strip}, {woke == False{} : Bool}, h)

def stuck_go(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +w: Fm.Src, +z: F.Z, +todo: +List<Nat>, +q: Fb.Gear, +r: B.Work, g: Fb.GaveAt(b, w, z, todo, q, 0n, r),
  +no: Ov.Stuck(Ov.Oven{P.parts(t, l), k, Fm.src_at(w), P.near(l, Fm.src_at(w), Fm.src_base(w))}, r)) -> Fb.Refused(Fm.src_side(w), Fm.my_lane(w, z)):
  (wl, (+s, (+woke, (+g1, (+e, f))))) = g
  +no1 = {(%e : Mo.Nobody(P.near(l, Fm.src_at(w), Fm.src_base(w)), P.parts(t, l), B.cells_of(_), B.plain(Fm.src_at(w)), M.Silicon{})
    no) : Mo.Nobody(P.near(l, Fm.src_at(w), Fm.src_base(w)), P.parts(t, l), F.cells(b, Fb.put_on(w, s, g1, z)), B.plain(Fm.src_at(w)), M.Silicon{})}
  +x = {Fm.belt_full(w, t, l, b, Fb.put_on(w, s, g1, z), no1) : Fb.Refused(Fm.src_side(w), Fm.my_lane(w, Fb.put_on(w, s, g1, z)))}
  %same_strip(w, q, Fm.my_lane(w, z), s, woke, f) : Fb.Refused(Fm.src_side(w), _)
  %Fb.lane_put(w, s, g1, z) : Fb.Refused(Fm.src_side(w), _)
  x

def stuck_says(h: Fb.Hand, n: Nat, +r: B.Work, +g: Fb.Gave(h, n, r), +no: Ov.Stuck(Fb.oven_of(h), r)) -> St.OneOf(T.Le(1n, n), NoRoom(h)):
  match h n:
    case Fb.Hand{+t, +l, +b, +k, +w, +z, +todo, +q} 0n:
      Inr{stuck_go(t, l, b, k, w, z, todo, q, r, g, no)}
    case Fb.Hand{+t, +l, +b, +k, +w, +z, +todo, +q} 1n++m:
      Inl{A.zero_le(m)}

'''+s[b:]
s=s.replace(', +i: {M.one() == o_of(h) : U32}','').replace('stuck_says(h, n, w, i, g, no)','stuck_says(h, n, w, g, no)').replace('  for +i: {M.one() == o_of(h) : U32}\n','').replace('+i: {M.one() == o_of(h) : U32}, ','')
s=s.replace('w, i, f)','w, f)').replace('u, c, paid(h, fire, m, n, mm, w, i, ','u, c, paid(h, fire, m, n, mm, w, ').replace('paid_some(h, k, n, mm, w, i, y)','paid_some(h, k, n, mm, w, y)')
rep('def cooks_is(h, t, ready, fire, coal, sand, made, left, p, turn, w, i, cr, g):','def cooks_is(h, t, ready, fire, coal, sand, made, left, p, turn, w, cr, g):')
rep('def calm_fired(+fire: Bool, +mm: Nat, +n: Nat, +r: Nat,','def calm_fired(+fire: Bool, +mm: Nat, +n: Nat, +r: Fb.Hand,')
# bake and its callers
rep('+e: {sum == Nat.add(m, n) : Nat}, x: M.Both(','+e: {sum == Nat.add(m, n) : Nat}, +ha: Handed(h, made, sum, n), x: M.Both(')
rep('    u), (c, g)))))\n\ndef Works','    u), (c, ((%e : Handed(h, made, _, n)\n      ha), g))))))\n\ndef Works')
rep('plus_one(m, made, e), x, g)','plus_one(m, made, e), Inr{Inl{{==}}}, x, g)')
rep('plus_none(m, 1n+made, e), x, g)','plus_none(m, 1n+made, e), Inr{stuck_says(h, 0n, w, g, no)}, x, g)')
rep('plus_none(m, made, em),\n','plus_none(m, made, em), Inl{{==}},\n')
# standing still: sum is m, and m is made
rep('plus_none(m, m, {==}),\n','plus_none(m, m, {==}), Inl{em},\n')
# what was paid out is no less than before
rep('M.Both({Nat.add(m, n) == Nat.add(mm, nn) : Nat}, M.Both(','M.Both(M.Both({Nat.add(m, n) == Nat.add(mm, nn) : Nat}, T.Le(n, nn)), M.Both(')
rep("""(1n+n, ((%Equal.sym(Nat, mm, k, e)""","""(1n+n, (((%Equal.sym(Nat, mm, k, e)"""); rep("""A.add_succ(k, n))), (Inr{Inr""","""A.add_succ(k, n))), A.le_succ(n)), (Inr{Inr""")
rep("""(n, ((%Equal.sym(Nat, mm, 1n+k, e)""","""(n, (((%Equal.sym(Nat, mm, 1n+k, e)"""); rep("""        {==}), (Inr{Inr{stuck_says""","""        {==}), A.le_refl(n)), (Inr{Inr{stuck_says""")
rep("""  (n, ((%e : {Nat.add(_, n) == Nat.add(mm, n) : Nat}
    {==}), (calm""","""  (n, (((%e : {Nat.add(_, n) == Nat.add(mm, n) : Nat}
    {==}), A.le_refl(n)), (calm""")
H='+ha: Handed(h, made, Nat.add(m, n), n), '
rep('def cooks_put(','''def handed_on(+h: Fb.Hand, +made: Nat, +sum: Nat, +n: Nat, +nn: Nat, +le: T.Le(n, nn), x: Handed(h, made, sum, n)) -> Handed(h, made, sum, nn):
  match x:
    case Inl{e}:
      Inl{e}
    case Inr{Inl{e}}:
      Inr{Inl{A.le_trans(1n, n, nn, e, le)}}
    case Inr{Inr{e}}:
      Inr{Inr{e}}

def cooks_put(''')
rep('+c: Cr.Craft(t, l, q), x: Paid(','+c: Cr.Craft(t, l, q), '+H+'x: Paid(')
rep('+c: Cr.Craft(t, l, q), x: Timed(','+c: Cr.Craft(t, l, q), '+H+'x: Timed(')
rep('turn, w, u, c, paid(','turn, w, u, c, ha, paid(')
rep("""  (+nn, (+e, (f, g))) = x
""","""  (+nn, (+el, (f, g))) = x
  +e = {M.fst({Nat.add(m, n) == Nat.add(mm, nn) : Nat}, T.Le(n, nn), el) : {Nat.add(m, n) == Nat.add(mm, nn) : Nat}}
  +le = {M.snd({Nat.add(m, n) == Nat.add(mm, nn) : Nat}, T.Le(n, nn), el) : T.Le(n, nn)}
""")
rep("""    u), (c, (f, g))))))""","""    u), (c, (f, ((%e : Handed(h, made, _, nn)
      handed_on(h, made, Nat.add(m, n), n, nn, le, ha)), g)))))))""")
rep('(+l, (+d, (+n, (+u, (+c, g))))) = x','(+l, (+d, (+n, (+u, (+c, (+ha, g)))))) = x')
s=s.replace(', w), i,\n',', w),\n')
i=s.index('def dumps('); j=s.index('Ov.dump_is(',i); k=s.rindex('\n',i,j); line=s[s.rindex('\n',i,k)+1:k]
assert line.endswith('u, c, i,'),line[-80:]
s=s[:k-len('i,')]+'ha,'+s[k:]
open('model/FiveCook.bend','w').write(s)
