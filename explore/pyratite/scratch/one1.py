p='/home/user/mindustry-wiki/model/PyraOne.bend';s=open(p).read()
i=s.index("def offer_lead.at(") if "def offer_lead.at(" in s else s.index("OFFERS")
s=s[:i]
if "PyraGate" not in s: s=s.replace("import ./PyraLine.bend","import ./PyraGate.bend as Ga\nimport ./PyraLine.bend")
R="+S: Bt, +O: Bt, +L: Bt, +C: Bt, +x: Nat, +y: Nat, +z: Nat"
PV="+late: Bool, +gain: U32, +full: U32, +near: +List<B.Way>, +t: B.Tick"
W="+done: +List<Nat>, +todo: +List<Nat>, +sold: Nat"
P="parts(late, gain, full, near)"
MW="Maybe<&2, G.Work>"
def data(v):
    mx={"a":"a","s":"s","c":"c"}; mx[v]="1n+"+v
    return f"Mx{{{mx['a']}, {mx['s']}, {mx['c']}, p, tn}}", f"G.Craft{{Rs.pyratite_mixer(), [{mx['a']}, {mx['s']}, {mx['c']}, 0n], p, tn}}"
VARS="+a: Nat, +s: Nat, +c: Nat, +p: U32, +tn: Nat"
def w0(L="L"): return f"work(Mx{{a, s, c, p, tn}}, S, O, {L}, C, x, y, z, done, todo, sold)"
out=""
new,cr=data("s")
w1=f"work({new}, S, O, L, C, x, y, z, done, todo, sold)"
F="B.From{1n, True{}, False{}, False{}, False{}, False{}}"
out+=f'''def offer_sand.at(room: Bool, {VARS}, {R}, {PV}, {W}, +e: {{Nat.is_lt(s, 10n) == room : Bool}}) ->
    {{Li.offer(1n, {P}, t, lane(1n, 0n, Game.East{{}}), {w0()}) == gave(room, {w1}) : {MW}}}:
  match room:
    case True{{}}:
      %Equal.sym(Bool, Nat.is_lt(s, 10n), True{{}}, e) :
        {{G.sent(G.taken(G.guard(_, {cr})), {P}, t, Some{{0n}}, Game.East{{}}, {F}, 1n, {w0()}) == Some{{{w1}}} : {MW}}}
      %Equal.sym(Bool, Nat.is_lt(s, 10n), True{{}}, e) :
        {{Some{{G.stored(G.guard(_, {cr}), False{{}}, Some{{0n}}, {w0()})}} == Some{{{w1}}} : {MW}}}
      {{==}}
    case False{{}}:
      %Equal.sym(Bool, Nat.is_lt(s, 10n), False{{}}, e) :
        {{G.sent(G.taken(G.guard(_, {cr})), {P}, t, Some{{0n}}, Game.East{{}}, {F}, 1n, {w0()}) == None{{}} : {MW}}}
      {{==}}

'''
NEAR="four(Some{0n}, Some{6n}, Some{5n}, Some{1n})"; SD="B.Sides{False{}, False{}, False{}, False{}}"
for nm,item,v,src,dr,L in (("lead","0n","a",5,"Game.East{}","L"),("coal","2n","c",6,"Game.South{}","Bt{lb, ll, ln}")):
    new,cr=data(v); w=w0(L)
    w1=f"work({new}, S, O, {L}, C, x, y, z, done, todo, sold)"
    F=f"B.From{{{src}n, True{{}}, False{{}}, False{{}}, False{{}}, False{{}}}}"
    pk=(lambda h: f"B.or_front(B.Stay{{}}, G.taken(G.guard({h}, {cr})), Game.East{{}})") if v=="a" else (lambda h: f"B.split(Game.West{{}}, False{{}}, Game.East{{}}, G.taken(G.guard({h}, {cr})), Game.South{{}}, False{{}})")
    RR=R if v=="a" else R.replace("+L: Bt","+lb: Li.Pos, +ll: U32, +ln: Nat")
    G1=lambda g: f"Ga.gate_gives({SD}, {g}, {P}, t, 2n, B.Invert{{}}, Some{{2n}}, {NEAR}, {dr}, {F}, {item}, {w}, (%Equal.sym(Bool, Nat.is_lt({v}, 10n), ROOM, e) : {{{pk('_')} == {g} : B.Pick}}; {{==}}), {{==}}, {{==}}, {{==}})"
    VIA=lambda g: f"Ga.via({g}, {P}, t, 2n, B.Invert{{}}, {NEAR}, {SD}, {dr}, {F}, {item}, {w})"
    OF=f"Li.offer({item}, {P}, t, lane({src}n, 2n, {dr}), {w})"
    go="B.Go{Game.East{}, None{}}"; st="B.Stay{}"
    out+=f'''def offer_{nm}.at(room: Bool, {VARS}, {RR}, {PV}, {W}, +e: {{Nat.is_lt({v}, 10n) == room : Bool}}) ->
    {{{OF} == gave(room, {w1}) : {MW}}}:
  match room:
    case True{{}}:
      %Equal.sym({MW}, {OF}, {VIA(go)}, {G1(go).replace("ROOM","True{}")}) :
        {{_ == Some{{{w1}}} : {MW}}}
      %Equal.sym(Bool, Nat.is_lt({v}, 10n), True{{}}, e) :
        {{Some{{G.stored(G.guard(_, {cr}), False{{}}, Some{{0n}}, {w})}} == Some{{{w1}}} : {MW}}}
      {{==}}
    case False{{}}:
      {G1(st).replace("ROOM","False{}")}

'''
out+="# The three offers\n"
s+=out
open(p,'w').write(s)
