import sys; sys.path.insert(0,'/tmp/gen')
from dress import BL
Z="R.Rate{0n, 0n}"
LD=lambda c,s:(lambda l1:f"B.join({l1}, n, B.join(B.led(e2, s2, B.next({l1}, n), x2, y2, f2, M.Sand{{}}, {s}), B.next({l1}, n), B.Leads{{Nil{{}}, Nil{{}}, Nil{{}}}}))")(f"B.led(e1, s1, n, x1, y1, f1, M.Coal{{}}, {c})")
SO=lambda c,s:f"B.site_of(ts, {LD(c,s)}, dr, grid)"
GA="+ts: +List<B.Tile>, +dr: B.Drains, +grid: +List<Game.Link>, +n: Nat, +s1: Maybe<&2, B.Spot>, +x1: Nat, +y1: Nat, +f1: Game.Rot, +s2: Maybe<&2, B.Spot>, +x2: Nat, +y2: Nat, +f2: Game.Rot, +c: R.Rate, +s: R.Rate"
GN="ts, dr, grid, n, s1, x1, y1, f1, s2, x2, y2, f2, c, s"
H=f'''# Where a print's coal and sand come in doesn't depend on the rates, unless an
# inlet is a linked phase conveyor: the site is worked out once.

# A phase conveyor with a link of its own: how it is supplied depends on the rate.
def beam_at(x: Maybe<&2, B.Spot>) -> Bool:
  match x:
    case None{{}}:
      False{{}}
    case Some{{B.Spot{{k, B.Tile{{b, x, y, rot, item, to, links}}}}}}:
      B.is_phase(b) && Bool.not(B.no_link(to))

# One coal inlet and then one sand inlet.
def ports_ok(d: B.Design) -> Bool:
  match d:
    case B.Design{{B.Layout{{w, h, +tiles}}, Con{{P.Inlet{{x, y, from, M.Coal{{}}, r}}, Con{{P.Inlet{{x2, y2, from2, M.Sand{{}}, r2}}, Nil{{}}}}}}, outs, grid}}:
      Bool.not(beam_at(B.find(B.shift(tiles), 0n, 4n+x, 4n+y))) && Bool.not(beam_at(B.find(B.shift(tiles), 0n, 4n+x2, 4n+y2)))
    case o:
      False{{}}

def entry_same(x: Maybe<&2, B.Spot>, +from: Game.Rot, +r: R.Rate, +r2: R.Rate, +h: M.Yes(Bool.not(beam_at(x)))) -> {{B.entry_kind(x, from, r) == B.entry_kind(x, from, r2) : B.Entry}}:
  match x:
    case None{{}}:
      {{==}}
'''
for b in BL:
    if b=="Phase":
        H+=f'''    case Some{{B.Spot{{+k, B.Tile{{B.Phase{{}}, +x, +y, +rot, +item, None{{}}, +links}}}}}}:
      {{==}}
    case Some{{B.Spot{{+k, B.Tile{{B.Phase{{}}, +x, +y, +rot, +item, Some{{+to}}, +links}}}}}}:
      Empty.absurd({{B.entry_kind(Some{{B.Spot{{k, B.Tile{{B.Phase{{}}, x, y, rot, item, Some{{to}}, links}}}}}}, from, r) == B.entry_kind(Some{{B.Spot{{k, B.Tile{{B.Phase{{}}, x, y, rot, item, Some{{to}}, links}}}}}}, from, r2) : B.Entry}}, M.clash(h))
'''
    else: H+=f"    case Some{{B.Spot{{+k, B.Tile{{B.{b}{{}}, +x, +y, +rot, +item, +to, +links}}}}}}:\n      {{==}}\n"
H+=f'''
# The site s with these two rates.
def refed(s: B.Site, +c: R.Rate, +d: R.Rate) -> B.Site:
  match s:
    case B.Site{{places, +feeds, nodes, own}}:
      B.Site{{places, K.two_fed(feeds, c, d), nodes, own}}

def site_go(e1: B.Entry, e2: B.Entry, {GA}) -> {{{SO("c","s")} == refed({SO(Z,Z)}, c, s) : B.Site}}:
  match e1 e2:
'''
E=[("Direct{}"),("Pushed{+b1}"),("Beamed{+b1}")]
for a in E:
    for b in E: H+=f"    case B.{a} B.{b.replace('b1','b2')}:\n      {{==}}\n"
def pat(i1,i2,more="Nil{}"): return f"B.Design{{B.Layout{{+w, +h2, +tiles}}, Con{{P.Inlet{{+x, +y, +from, M.{i1}{{}}, +r}}, Con{{P.Inlet{{+x2, +y2, +from2, M.{i2}{{}}, +r2}}, {more}}}}}, +outs, +grid}}"
def unp(p): return p.replace("+","")
G=lambda D:f"{{B.site(L.supplied({D}, [c, s])) == refed(B.site(L.supplied({D}, [{Z}, {Z}])), c, s) : B.Site}}"
H+=f'''
law site_is:
  for d: B.Design
  for +c: R.Rate
  for +s: R.Rate
  for +h: M.Yes(ports_ok(d))
  {G("d")}

def site_is(d, c, s, h):
  match d:
'''
its=["Coal","Sand","Silicon"]
def bad(p): return f"    case {p}:\n      Empty.absurd({G(unp(p))}, M.clash(h))\n"
for a in its:
    for b in its:
        if (a,b)==("Coal","Sand"):
            sp1="B.find(B.shift(tiles), 0n, 4n+x, 4n+y)"; sp2="B.find(B.shift(tiles), 0n, 4n+x2, 4n+y2)"
            n="B.tlen(B.shift(tiles))"
            def so(e1,e2): 
                import re
                m={"ts":"B.shift(tiles)","dr":"B.drains(outs, B.shift(tiles))","n":n,"s1":sp1,"x1":"4n+x","y1":"4n+y","f1":"from","s2":sp2,"x2":"4n+x2","y2":"4n+y2","f2":"from2","e1":e1,"e2":e2}
                return re.sub(r"(?<![\w.])("+"|".join(m)+r")(?!\w)",lambda q:m[q.group(1)],SO("c","s"))
            z1,z2=f"B.entry_kind({sp1}, from, {Z})",f"B.entry_kind({sp2}, from2, {Z})"
            c1,c2=f"B.entry_kind({sp1}, from, c)",f"B.entry_kind({sp2}, from2, s)"
            R0=f"refed(B.site(L.supplied({unp(pat(a,b))}, [{Z}, {Z}])), c, s)"
            b1,b2=f"Bool.not(beam_at({sp1}))",f"Bool.not(beam_at({sp2}))"
            H+=f'''    case {pat(a,b)}:
      %entry_same({sp1}, from, {Z}, c, M.left({b1}, {b2}, h)) : {{{so("_",c2)} == {R0} : B.Site}}
      %entry_same({sp2}, from2, {Z}, s, M.right({b1}, {b2}, h)) : {{{so(z1,"_")} == {R0} : B.Site}}
      site_go({z1}, {z2}, B.shift(tiles), B.drains(outs, B.shift(tiles)), grid, {n}, {sp1}, 4n+x, 4n+y, from, {sp2}, 4n+x2, 4n+y2, from2, c, s)
'''
            H+=bad(pat(a,b,"Con{+i3, +r3}"))
        else: H+=bad(pat(a,b,"+r3"))
for a in its: H+=bad(f"B.Design{{B.Layout{{+w, +h2, +tiles}}, Con{{P.Inlet{{+x, +y, +from, M.{a}{{}}, +r}}, Nil{{}}}}, +outs, +grid}}")
H+=bad("B.Design{B.Layout{+w, +h2, +tiles}, Nil{}, +outs, +grid}")
H+=f'''
def tiles_same(d: B.Design, +rs: +List<R.Rate>, +ss: +List<R.Rate>) -> {{B.tiles_of(L.supplied(d, rs)) == B.tiles_of(L.supplied(d, ss)) : +List<B.Tile>}}:
  match d:
    case B.Design{{B.Layout{{+w, +h, +tiles}}, +ins, +outs, +grid}}:
      {{==}}

def refed_places(s: B.Site, +c: R.Rate, +d: R.Rate) -> {{B.places_of(refed(s, c, d)) == B.places_of(s) : +List<B.Tile>}}:
  match s:
    case B.Site{{+places, +feeds, +nodes, +own}}:
      {{==}}

# The rates don't matter for whether the blocks have room.
def placed_same(+d: B.Design, +c: R.Rate, +s: R.Rate, +h: M.Yes(ports_ok(d)), +k: M.Yes(B.placed(L.supplied(d, [{Z}, {Z}])))) -> M.Yes(B.placed(L.supplied(d, [c, s]))):
  %tiles_same(d, [{Z}, {Z}], [c, s]) : M.Yes(B.all_modelled(_) && B.apart(B.places_of(B.site(L.supplied(d, [c, s])))))
  %Equal.sym(B.Site, B.site(L.supplied(d, [c, s])), refed(B.site(L.supplied(d, [{Z}, {Z}])), c, s), site_is(d, c, s, h)) : M.Yes(B.all_modelled(B.tiles_of(L.supplied(d, [{Z}, {Z}]))) && B.apart(B.places_of(_)))
  %Equal.sym(+List<B.Tile>, B.places_of(refed(B.site(L.supplied(d, [{Z}, {Z}])), c, s)), B.places_of(B.site(L.supplied(d, [{Z}, {Z}]))), refed_places(B.site(L.supplied(d, [{Z}, {Z}])), c, s)) : M.Yes(B.all_modelled(B.tiles_of(L.supplied(d, [{Z}, {Z}]))) && B.apart(_))
  k
'''
I="".join(f"import ./{f}.bend as {n}\n" for f,n in [("Blocks","B"),("Game","Game"),("KeepUp","K"),("Law","L"),("Machine","M"),("Ports","P"),("Rate","R")])
if __name__=="__main__": open('/home/user/mindustry-wiki/model/AutoPorts.bend','w').write("import Base\n"+I+"\n"+H)
