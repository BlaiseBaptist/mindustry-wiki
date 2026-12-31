import re,sys; sys.path.insert(0,'/tmp/gen')
t=open('/tmp/gen/keep.py').read()
def rep(a,b,n=1):
    global t
    assert t.count(a)==n,(a[:90],t.count(a)); t=t.replace(a,b)
rep("+qc: Bool, +js: Nat, +qs: Bool","+qc: Pl.Lip, +js: Nat, +qs: Pl.Lip")
i=t.index(' ("kc","lead_ok'); j=t.index(' ("few","few_ok')
t=t[:i]+''' ("kc","stem_ok(ks, jc, M.Coal{}, qc)"),("ks_","stem_ok(ks, js, M.Sand{}, qs)"),
 ("lc","Ti.solo(ks, Pl.holder(jc, qc), M.Coal{})"),("ls","Ti.solo(ks, Pl.holder(js, qs), M.Sand{})"),("oc","Pl.lip_ok(k, M.Coal{}, qc)"),("os","Pl.lip_ok(k, M.Sand{}, qs)"),
 ("vc","gives_ok(bs, enc, jc, M.Coal{}, qc, dic, bac)"),("vs2","gives_ok(bs, ens, js, M.Sand{}, qs, dis, bas)"),
'''+t[j:]
rep('Pl.brim(k, M.Coal{}))"','Pl.brim(k, M.Coal{}, Pl.is_link(List.get(&2, Sp.Spot, ks, jc))))"'); rep('Pl.brim(k, M.Sand{}))"','Pl.brim(k, M.Sand{}, Pl.is_link(List.get(&2, Sp.Spot, ks, js))))"')
SD='''
# The link at the inlet, before anything went in, and its end.
def link_ok(x: Maybe<&2, Sp.Spot>, +item: M.Item, +far: Nat) -> Bool:
  match x:
    case Some{{Sp.Link{{False{{}}, it, 0n, False{{}}, False{{}}, fr}}}}:
      M.same_item(it, item) && Nat.is_eq(fr, far)
    case o:
      False{{}}

def tail_ok(x: Maybe<&2, Sp.Spot>, +item: M.Item, +from: Nat) -> Bool:
  match x:
    case Some{{Sp.Tail{{False{{}}, it, 0n, 0n, 0n, fr}}}}:
      M.same_item(it, item) && Nat.is_eq(fr, from)
    case o:
      False{{}}

LEMS
def stem_ok(+ks: +List<Sp.Spot>, +j: Nat, +item: M.Item, lip: Pl.Lip) -> Bool:
  match lip:
    case Pl.Onto{{+quick}}:
      lead_ok(List.get(&2, Sp.Spot, ks, j), item, quick)
    case Pl.Thru{{+far}}:
      link_ok(List.get(&2, Sp.Spot, ks, j), item, far) && tail_ok(List.get(&2, Sp.Spot, ks, far), item, j)

def stem_is(+ks: +List<Sp.Spot>, +j: Nat, +item: M.Item, lip: Pl.Lip, +h: M.Yes(stem_ok(ks, j, item, lip))) -> Ti.Stem(ks, j, item, lip):
  match lip:
    case Pl.Onto{{+quick}}:
      lead_sound(List.get(&2, Sp.Spot, ks, j), item, quick, h)
    case Pl.Thru{{+far}}:
      (link_sound(List.get(&2, Sp.Spot, ks, j), item, far, M.left(link_ok(List.get(&2, Sp.Spot, ks, j), item, far), tail_ok(List.get(&2, Sp.Spot, ks, far), item, j), h)),
        tail_sound(List.get(&2, Sp.Spot, ks, far), item, j, M.right(link_ok(List.get(&2, Sp.Spot, ks, j), item, far), tail_ok(List.get(&2, Sp.Spot, ks, far), item, j), h)))

# What the feed gives to.
def at_ok(e: Maybe<&2, Nat>, +j: Nat) -> Bool:
  match e:
    case None{{}}:
      False{{}}
    case Some{{k}}:
      Nat.is_eq(k, j)

def at_is(e: Maybe<&2, Nat>, +j: Nat, +h: M.Yes(at_ok(e, j))) -> {{e == Some{{j}} : Maybe<&2, Nat>}}:
  match e:
    case None{{}}:
      Empty.absurd({{None{{}} == Some{{j}} : Maybe<&2, Nat>}}, M.clash(h))
    case Some{{+k}}:
      %Equal.sym(Nat, k, j, A.eq_of_is_eq(k, j, h)) : {{Some{{_}} == Some{{j}} : Maybe<&2, Nat>}}
      {{==}}

def gives_ok(+bs: +List<B.Part>, +entry: Maybe<&2, Nat>, +j: Nat, +item: M.Item, lip: Pl.Lip, +dir: Game.Rot, +back: Nat) -> Bool:
  match lip:
    case Pl.Onto{{quick}}:
      Pl.every(Pl.Feeds{{j, item}}, D.ends(bs, entry, dir, B.supply(back), item)) && Pl.some(Pl.Opens{{j, False{{}}}}, D.ends(bs, entry, dir, B.supply(back), item))
    case Pl.Thru{{far}}:
      at_ok(entry, j) && Pl.opens_up(B.part_at(bs, Some{{j}}), dir)

def up_bare(x: Maybe<&2, B.Part>, +dir: Game.Rot) -> {{Pl.opens_up(D.bare_may(x), dir) == Pl.opens_up(x, dir) : Bool}}:
  match x:
    case None{{}}:
      {{==}}
UPS
def gives_is(+ps: +List<B.Part>, +bs: +List<B.Part>, +eb: {{D.bare_all(ps) == bs : +List<B.Part>}}, +entry: Maybe<&2, Nat>, +j: Nat, +item: M.Item, lip: Pl.Lip, +dir: Game.Rot, +back: Nat, +h: M.Yes(gives_ok(bs, entry, j, item, lip, dir, back))) -> Pl.Gives(ps, entry, j, item, lip, dir, back):
  match lip:
    case Pl.Onto{{+quick}}:
      (Ds.every_to(Pl.Feeds{{j, item}}, ps, bs, eb, entry, dir, B.supply(back), item, M.left(EVS, SOS, h)), Ds.some_to(Pl.Opens{{j, False{{}}}}, ps, bs, eb, entry, dir, B.supply(back), item, M.right(EVS, SOS, h)))
    case Pl.Thru{{+far}}:
      (at_is(entry, j, M.left(at_ok(entry, j), Pl.opens_up(B.part_at(bs, Some{{j}}), dir), h)),
        (%up_bare(B.part_at(ps, Some{{j}}), dir) : M.Yes(_)
          (%D.bare_at(ps, Some{{j}}) : M.Yes(Pl.opens_up(_, dir))
            (%Equal.sym(+List<B.Part>, D.bare_all(ps), bs, eb) : M.Yes(Pl.opens_up(B.part_at(_, Some{{j}}), dir))
              M.right(at_ok(entry, j), Pl.opens_up(B.part_at(bs, Some{{j}}), dir), h)))))

'''
SD=SD.replace("EVS","Pl.every(Pl.Feeds{{j, item}}, D.ends(bs, entry, dir, B.supply(back), item))").replace("SOS","Pl.some(Pl.Opens{{j, False{{}}}}, D.ends(bs, entry, dir, B.supply(back), item))")
# case lemmas
SP=[("Melt","did, out, gg, coal, sand, made, steps, rest"),("Head","it, quick, due, hh"),("Drain","quick, side, due, s"),("Idle",""),("Link","it, n, odd, had, fr"),("Tail","it, k, r, h9, fr")]
def pl(p): return re.sub(r'(?<![\w.])([a-z]\w*)(?=[,}])',lambda m:'+'+m.group(1),p)
def lemma(name,ok,arg,rhs,own,bads,good,item_k):
    g=lambda x:f"{{{x} == Some{{{rhs}}} : Maybe<&2, Sp.Spot>}}"
    it3=lambda a:rhs.replace('item',f'M.{a}{{}}')
    o=f"def {name}_as(it: M.Item, item: M.Item, +fr: Nat, +{arg}: Nat, +h: M.Yes(M.same_item(it, item) && Nat.is_eq(fr, {arg}))) -> {{Some{{{good}}} == Some{{{rhs}}} : Maybe<&2, Sp.Spot>}}:\n  match it item:\n"
    for a in ("Coal","Sand","Silicon"):
        for b in ("Coal","Sand","Silicon"):
            ga=re.sub(r'\bit\b',f'M.{a}{{}}',good); 
            if a==b:
                o+=f"    case M.{a}{{}} M.{b}{{}}:\n      %A.eq_of_is_eq(fr, {arg}, h) : {{Some{{{ga}}} == Some{{{it3(b).replace(arg+'}','_}')}}} : Maybe<&2, Sp.Spot>}}\n      {{==}}\n"
            else: o+=f"    case M.{a}{{}} M.{b}{{}}:\n      Empty.absurd({{Some{{{ga}}} == Some{{{it3(b)}}} : Maybe<&2, Sp.Spot>}}, M.clash(h))\n"
    o+=f"\ndef {name}_sound(x: Maybe<&2, Sp.Spot>, +item: M.Item, +{arg}: Nat, +h: M.Yes({name}_ok(x, item, {arg}))) -> {g('x')}:\n  match x:\n    case None{{}}:\n      Empty.absurd({g('None{}')}, M.clash(h))\n"
    def bad(p):
        q=p.replace('1n+m','1n+m'); return f"    case Some{{{pl(p).replace('1n+m','1n++m')}}}:\n      Empty.absurd({g('Some{'+q+'}')}, M.clash(h))\n"
    for n,f in SP:
        if n==own:
            for b in bads: o+=bad(b)
            o+=f"    case Some{{{pl(good)}}}:\n      {name}_as(it, item, fr, {arg}, h)\n"
        else: o+=bad(f"Sp.{n}{{fresh{', '+f if f else ''}}}")
    return o+bad("Sp.Rest{}")+"\n"
T_,F_="True{}","False{}"
L=lemma("link","", "far","Sp.Link{False{}, item, 0n, False{}, False{}, far}","Link",
  ["Sp.Link{True{}, it, n, odd, had, fr}","Sp.Link{False{}, it, 1n+m, odd, had, fr}","Sp.Link{False{}, it, 0n, True{}, had, fr}","Sp.Link{False{}, it, 0n, False{}, True{}, fr}"],"Sp.Link{False{}, it, 0n, False{}, False{}, fr}",0)
L+=lemma("tail","", "from","Sp.Tail{False{}, item, 0n, 0n, 0n, from}","Tail",
  ["Sp.Tail{True{}, it, k, r, h9, fr}","Sp.Tail{False{}, it, 1n+m, r, h9, fr}","Sp.Tail{False{}, it, 0n, 1n+m, h9, fr}","Sp.Tail{False{}, it, 0n, 0n, 1n+m, fr}"],"Sp.Tail{False{}, it, 0n, 0n, 0n, fr}",0)
U="".join(f"    case Some{{B.{n}{{{', '.join('+y%d'%j for j in range(k))}}}}}:\n      {{==}}\n" for n,k in [("Track",5),("Oven",4),("Hub",1),("Cross",1),("Span",5),("Gate",3),("Lifter",3),("Stack",3),("Sink",0),("Fixed",0)])
esc=lambda x:x.replace("{","{{").replace("}","}}")
SD=SD.replace("LEMS\n",esc(L)).replace("UPS\n",esc(U)+"\n")
rep("\n# No outlet's smelters give more than its belt makes room for.\n","@@SD@@\n# No outlet's smelters give more than its belt makes room for.\n"); t=t.replace("@@SD@@",SD)
rep("lead_sound(List.get(&2, Sp.Spot, ks, jc), M.Coal{{}}, qc,","stem_is(ks, jc, M.Coal{{}}, qc,",2); rep("lead_sound(List.get(&2, Sp.Spot, ks, js), M.Sand{{}}, qs,","stem_is(ks, js, M.Sand{{}}, qs,",2)
i=t.index("      ({toparts(\"every_to\",\"Pl.Feeds{jc"); j=t.index("\n",i)
t=t[:i]+'''      (gives_is({LP}, bs, eb, enc, jc, M.Coal{{}}, qc, dic, bac, {cc["vc"]}), (gives_is({LP}, bs, eb, ens, js, M.Sand{{}}, qs, dis, bas, {cc["vs2"]}),'''+t[j:]
rep('({cc["bc"]}, {cc["bs_"]}))))))))))))))))))','({cc["bc"]}, {cc["bs_"]}))))))))))))))))')
rep('eb, en, ge, one, hw, hd, h), ({{==}},\n','eb, en, ge, one, hw, hd, h), ((A.zero_le(19n), Inr{{Sa.bare_new(places, 0n, places, orders, used)}}),\n')
rep("for kk,f in SPX:","for kk,f in list(SPX)+[(a,b) for a,b in [('Link','fresh lit lk odd had far'),('Tail','fresh lit lk lr lh from')] if a not in dict(SPX)]:")
rep('(((ge, {{==}}), ','(((ge, ({{==}}, Inl{{{{==}}}})), ')
exec(compile(t.replace("if __name__==\"__main__\": ",""),'keep','exec'))
