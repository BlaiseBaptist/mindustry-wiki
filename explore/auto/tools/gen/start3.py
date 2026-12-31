import re,subprocess
F='/home/user/mindustry-wiki/model/AutoStart.bend'
s=subprocess.run(['git','-C','/home/user/mindustry-wiki','show','5b31de65:model/AutoStart.bend'],capture_output=True,text=True).stdout
def rep(a,b,n=1):
    global s
    assert s.count(a)==n,(a[:80],s.count(a)); s=s.replace(a,b)
rep("    case Sp.Link{fresh, lit, lk, odd, had, far}:\n      Sp.Idle{True{}}\n    case Sp.Tail{fresh, lit, lk, lr, lh, from}:\n      Sp.Idle{True{}}",
    "    case Sp.Link{fresh, item, lk, odd, had, far}:\n      Sp.Link{True{}, item, 0n, False{}, False{}, far}\n    case Sp.Tail{fresh, item, lk, lr, lh, from}:\n      Sp.Tail{True{}, item, 0n, 0n, 0n, from}")
OLD="((belted(bl) && Sp.is_track(b)) || (dull(bl) && Sp.is_end(b))) && Nat.is_eq(L.count(order, i), 1n)"
for k in ("Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}","Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}"):
    rep(f"    case {k}:\n      {OLD}",f"    case {k}:\n      phased(bl) && Nat.is_eq(L.count(order, i), 1n)")
BL="Smelter Node Conveyor Titanium Armored Plastanium Junction Bridge Phase Sorter Inverted Router Distributor Overflow Underflow Unloader Driver Void".split()
FS="B.Stock{0n, 0n, 0n, M.Sand{}, 0n, Nil{}, 0n, False{}}"
new="def phased(b: B.Block) -> Bool:\n  match b:\n"+"".join(f"    case B.{b}{{}}:\n      {'True' if b=='Phase' else 'False'}{{}}\n" for b in BL)+"\n"
i=s.index("def belted(b: B.Block)"); s=s[:i]+new+s[i:]
p2=f"def phase_new(b: B.Block, +rot: Game.Rot, +ws: +List<B.Way>, +us: +List<Nat>, +h: M.Yes(phased(b))) -> {{B.fresh(b, rot, ws, us) == {FS} : B.Cell}}:\n  match b:\n"
for b in BL: p2+=f"    case B.{b}{{}}:\n      "+("{==}" if b=='Phase' else f"Empty.absurd({{B.fresh(B.{b}{{}}, rot, ws, us) == {FS} : B.Cell}}, M.clash(h))")+"\n"
# parts
PT=[("Track",5),("Oven",4),("Hub",1),("Cross",1),("Gate",3),("Lifter",3),("Stack",3),("Sink",0),("Fixed",0)]
def lem(name,extra,rhs,cases,hyp):
    o=f"def {name}(b: B.Part{extra}, +t: M.Timing, +zs: +List<B.Way>, +h: {hyp}) -> {{Ds.dress(b, t, zs) == {rhs('Ds.dress(b, t, zs)')} : B.Part}}:\n  match b:\n"
    def bad(p):
        q=p.replace('+',''); return f"    case {p}:\n      Empty.absurd({{Ds.dress({q}, t, zs) == {rhs(f'Ds.dress({q}, t, zs)')} : B.Part}}, M.clash(h))\n"
    for n,k in PT: o+=bad(f"B.{n}{{{', '.join('+y%d'%j for j in range(k))}}}")
    return o+cases(bad)
sr=lambda x:f"Sp.span_part(far, {x})"; er=lambda x:f"Sp.exit_part({x})"
def c1(bad):
    return bad("B.Span{False{}, +y1, +y2, +y3, +y4}")+bad("B.Span{True{}, False{}, +y2, +y3, +y4}")+bad("B.Span{True{}, True{}, None{}, +y3, +y4}")+f"""    case B.Span{{True{{}}, True{{}}, Some{{B.Way{{+to, +dir}}}}, +y3, +y4}}:
      %A.eq_of_is_eq(to, far, h) : {{B.Span{{True{{}}, True{{}}, Some{{B.Way{{to, dir}}}}, y3, zs}} == B.Span{{True{{}}, True{{}}, Some{{B.Way{{_, dir}}}}, y3, zs}} : B.Part}}
      {{==}}
"""
def c2(bad):
    f=lambda sd:f"B.Span{{True{{}}, +y1, None{{}}, B.Sides{{{sd}}}, +y4}}"
    return bad("B.Span{False{}, +y1, +y2, +y3, +y4}")+bad("B.Span{True{}, +y1, Some{+y2}, +y3, +y4}")+bad(f("False{}, +a2, +a3, +a4"))+bad(f("True{}, False{}, +a3, +a4"))+bad(f("True{}, True{}, False{}, +a4"))+bad(f("True{}, True{}, True{}, True{}"))+f"    case {f('True{}, True{}, True{}, False{}')}:\n      {{==}}\n"
HQ="+hq: {q == Ds.dress(b, t, zs) : B.Part}"
p2+="\n# A phase conveyor's own part, with its link or as the end of one.\n"
p2+=lem("span_new",", +far: Nat",sr,c1,"M.Yes(Pl.is_link_to(b, far))")+"\n"+lem("exit_new","",er,c2,"M.Yes(Pl.is_exit(b))")
p2+=f"""
def span_q(+q: B.Part, +b: B.Part, +far: Nat, +t: M.Timing, +zs: +List<B.Way>, {HQ}, +h: M.Yes(Pl.is_link_to(b, far))) -> {{q == Sp.span_part(far, q) : B.Part}}:
  %Equal.sym(B.Part, q, Ds.dress(b, t, zs), hq) : {{_ == Sp.span_part(far, _) : B.Part}}
  span_new(b, far, t, zs, h)

def exit_q(+q: B.Part, +b: B.Part, +t: M.Timing, +zs: +List<B.Way>, {HQ}, +h: M.Yes(Pl.is_exit(b))) -> {{q == Sp.exit_part(q) : B.Part}}:
  %Equal.sym(B.Part, q, Ds.dress(b, t, zs), hq) : {{_ == Sp.exit_part(_) : B.Part}}
  exit_new(b, t, zs, h)

def stock_new(item: M.Item) -> {{{FS} == Sp.stock_cell(item, 0n, 0n, False{{}}, {FS}) : B.Cell}}:
  match item:
    case M.Coal{{}}:
      {{==}}
    case M.Sand{{}}:
      {{==}}
    case M.Silicon{{}}:
      {{==}}

# A phase conveyor before its first turn, with a link and without one.
"""
RA="+ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat"; RU="Sp.Rule{ts, o, g, vq, vs, m, owed, 1n, Sp.Free{}}"
def goal(sp,c): return f"M.Both(Sp.Fit({RU}, q, {sp}, {c}, {c}), Sp.Queue(i, {sp}, {c}, order, Nil{{}}))"
L1="Sp.Link{True{}, item, 0n, False{}, False{}, far}"; T1="Sp.Tail{True{}, item, 0n, 0n, 0n, from}"
CM=f"+q: B.Part, +c: B.Cell, +i: Nat, +order: +List<Nat>, {RA}, +item: M.Item"
E=f"+ec: {{c == {FS} : B.Cell}}, +e: {{L.count(order, i) == 1n : Nat}}"
p2+=f"""def link_new({CM}, +far: Nat, +hs: {{q == Sp.span_part(far, q) : B.Part}}, {E}) -> {goal(L1,'c')}:
  %Equal.sym(B.Cell, c, {FS}, ec) : {goal(L1,'_')}
  (({{==}}, ((hs, stock_new(item)), (A.zero_le(10n), {{==}}))), (e, ({{==}}, {{==}})))

def tail_new({CM}, +from: Nat, +hs: {{q == Sp.exit_part(q) : B.Part}}, {E}) -> {goal(T1,'c')}:
  %Equal.sym(B.Cell, c, {FS}, ec) : {goal(T1,'_')}
  ((({{==}}, Unit{{}}), ((hs, stock_new(item)), (A.zero_le(10n), A.zero_le(Nat.mul(5n, Nat.mul(m, Sp.worth(item))))))), (e, ({{==}}, {{==}})))

"""
i=s.index("# The block i, awake at the start, fits its spot"); s=s[:i]+p2+s[i:]
rep('Co.solid(item) && (Pl.line_ok(Pl.p_k(p), item, quick) && ','Co.solid(item) && ((Bool.not(Pl.by_link(p, item)) && Pl.line_ok(Pl.p_k(p), item, quick)) && ')
FC="B.fresh(bl, rot, ws, us)"
# one_new cases
j=s.index("    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:\n      +lz"); k=s.index("    case Sp.Rest{}:",j)
CT="L.count(order, i)"
def wl(x,r): return f"M.left({x}, {r}, hf)"
WI="Ds.ways_in(w)"
rl="Co.solid(lit)"
rt=f"Co.solid(lit) && (Pl.link_ok(Pl.p_k(p), lit) && (Pl.by_link(p, lit) && (Bool.not(Lu.has_dir({WI}, Game.South{{}})) && (Pl.all_ways({WI}, Pl.Melts{{Pl.p_kinds(p), lit}}, Pl.p_bare(p), i) && Pl.reaches_by(Pl.p_kinds(p), 0n, {WI}, Pl.p_bare(p), i, lit)))))"
fin=f"phase_new(bl, rot, ws, us, M.left(phased(bl), Nat.is_eq({CT}, 1n), hb)), due_once(order, i, 1n, M.right(phased(bl), Nat.is_eq({CT}, 1n), hb))"
s=s[:j]+f"""    case Sp.Link{{+fresh, +lit, +lk, +odd, +had, +far}}:
      link_new(q, {FC}, i, order, ts, o, g, vq, vs, m, owed, lit, far, span_q(q, b, far, ts, zs, hq, {wl('Pl.is_link_to(b, far)',rl)}), {fin})
    case Sp.Tail{{+fresh, +lit, +lk, +lr, +lh, +from}}:
      tail_new(q, {FC}, i, order, ts, o, g, vq, vs, m, owed, lit, from, exit_q(q, b, ts, zs, hq, {wl('Pl.is_exit(b)',rt)}), {fin})
"""+s[k:]
if "./LuckAny" not in s:
    imp=re.search(r"import \./(\w+)\.bend as Lu\n",open(F.replace('AutoStart','AutoSites')).read()).group(0)
    if imp not in s: s=s.replace("import ./Machine.bend as M\n",imp+"import ./Machine.bend as M\n",1)
rep("""      Empty.absurd(Mo.Sound(Some{B.part_of(B.Phase{}, r2, it, tl, t, places, i, on, w2)}, Some{B.fresh(B.Phase{}, rot, ws, us)}), M.clash(kn))""","      Unit{}")
s=s.replace("import ./AutoSpot.bend as Sp\n","import ./AutoScene.bend as Sc\nimport ./AutoSpot.bend as Sp\n",1).replace("import ./AutoTally.bend as Ta\n","import ./AutoTally.bend as Ta\nimport ./AutoTie.bend as Ti\n",1)
# fronts
i=s.index("def front_new("); j=s.index("# ---- The first morning")
s=s[:i]+f"""def front_new(+ks: +List<Sp.Spot>, +j: Nat, +item: M.Item, lip: Pl.Lip, +owed: Nat, +q: Nat, h: Ti.Stem(ks, j, item, lip)) -> Mr.Front(starts(ks), j, item, lip, owed, q, 0n):
  match lip:
    case Pl.Onto{{+quick}}:
      (True{{}}, (Dr.D0{{}}, (starts_get(ks, j, Sp.Head{{False{{}}, item, quick, Dr.D0{{}}, 0n}}, h), calm_new(owed, q, Sp.room(quick, False{{}})))))
    case Pl.Thru{{+far}}:
      (a, b) = h
      (0n, (False{{}}, (False{{}}, (0n, (0n, (starts_get(ks, j, Sp.Link{{False{{}}, item, 0n, False{{}}, False{{}}, far}}, a), (starts_get(ks, far, Sp.Tail{{False{{}}, item, 0n, 0n, 0n, j}}, b), ({{==}}, A.zero_le(Nat.mul(5n, q))))))))))

# Nothing has passed an end yet.
def one_bare(b: B.Block, +rot: Game.Rot, +ws: +List<B.Way>, +us: +List<Nat>) -> {{Sp.had_of(B.fresh(b, rot, ws, us)) == False{{}} : Bool}}:
  match b:
"""+"".join(f"    case B.{b}{{}}:\n      "+("flips_bare(rot)" if b in ("Sorter","Inverted","Overflow","Underflow") else "{==}")+"\n" for b in BL)+"""
def bare_new(tl: +List<B.Tile>, +i: Nat, +places: +List<B.Tile>, +orders: +List<B.Row>, +used: +List<B.Row>) -> Sc.Bare(B.cells(tl, i, places, orders, used)):
  match tl:
    case Nil{}:
      Unit{}
    case Con{+a, +r}:
      (one_bare(B.block_of(a), B.rot_of(a), B.permute(B.row_at(orders, i), B.near(places, 0n, a)), B.row_at(used, i)), bare_new(r, 1n+i, places, orders, used))

"""+s[j:]
i=s.index("# Nothing has passed an end yet.")
s=s[:i]+"def flips_bare(rot: Game.Rot) -> {Sp.had_of(B.flips_of(rot)) == False{} : Bool}:\n  match rot:\n"+"".join(f"    case Game.{r}{{}}:\n      {{==}}\n" for r in ("East","North","West","South"))+"\n"+s[i:]
rep("  for +qc: Bool","  for +qc: Pl.Lip"); rep("  for +qs: Bool","  for +qs: Pl.Lip")
s,n=re.subn(r"  for \+kc: .*\n  for \+ks: .*\n","  for +kc: Ti.Stem(Pl.p_kinds(p), jc, M.Coal{}, qc)\n  for +ks: Ti.Stem(Pl.p_kinds(p), js, M.Sand{}, qs)\n",s); assert n==1
TIE='# ---- Both ends of a link ----\n\ndef same_as(a: M.Item, b: M.Item, +h: M.Yes(M.same_item(a, b))) -> {a == b : M.Item}:\n  match a b:\n    case M.Coal{} M.Coal{}:\n      {==}\n    case M.Coal{} M.Sand{}:\n      Empty.absurd({M.Coal{} == M.Sand{} : M.Item}, M.clash(h))\n    case M.Coal{} M.Silicon{}:\n      Empty.absurd({M.Coal{} == M.Silicon{} : M.Item}, M.clash(h))\n    case M.Sand{} M.Coal{}:\n      Empty.absurd({M.Sand{} == M.Coal{} : M.Item}, M.clash(h))\n    case M.Sand{} M.Sand{}:\n      {==}\n    case M.Sand{} M.Silicon{}:\n      Empty.absurd({M.Sand{} == M.Silicon{} : M.Item}, M.clash(h))\n    case M.Silicon{} M.Coal{}:\n      Empty.absurd({M.Silicon{} == M.Coal{} : M.Item}, M.clash(h))\n    case M.Silicon{} M.Sand{}:\n      Empty.absurd({M.Silicon{} == M.Sand{} : M.Item}, M.clash(h))\n    case M.Silicon{} M.Silicon{}:\n      {==}\n\n# The end a link gives to, and the block an end takes from.\ndef draws(y: Maybe<&2, Sp.Spot>, +j: Nat, +f1: Bool, +item: M.Item, +n1: Nat, +odd1: Bool, +had1: Bool) -> Bool:\n  match y:\n    case Some{Sp.Tail{+fresh, +it, +k, +r, +h, +from}}:\n      M.same_item(it, item) && (Nat.is_eq(from, j) && Nat.is_le(Sp.lag_of(Nat.is_lt(n1, 10n), Sp.lag(f1, had1, odd1, Sp.is_full(k), fresh)), r))\n    case o:\n      False{}\n\ndef pulled(y: Maybe<&2, Sp.Spot>, +j: Nat, +item: M.Item) -> Bool:\n  match y:\n    case Some{Sp.Link{+fresh, +it, +n, +odd, +had, +far}}:\n      M.same_item(it, item) && Nat.is_eq(far, j)\n    case o:\n      False{}\n\ndef draws_is(y: Maybe<&2, Sp.Spot>, +j: Nat, +f1: Bool, +item: M.Item, +n1: Nat, +odd1: Bool, +had1: Bool, +ok: M.Yes(draws(y, j, f1, item, n1, odd1, had1))) -> Sp.Drawn(j, f1, item, n1, odd1, had1, y):\n  match y:\n    case None{}:\n      Empty.absurd(Sp.Drawn(j, f1, item, n1, odd1, had1, None{}), M.clash(ok))\n    case Some{Sp.Melt{+fresh, +did, +out, +gg, +coal, +sand, +made, +steps, +rest}}:\n      Empty.absurd(Sp.Drawn(j, f1, item, n1, odd1, had1, Some{Sp.Melt{fresh, did, out, gg, coal, sand, made, steps, rest}}), M.clash(ok))\n    case Some{Sp.Head{+fresh, +item, +quick, +due, +hh}}:\n      Empty.absurd(Sp.Drawn(j, f1, item, n1, odd1, had1, Some{Sp.Head{fresh, item, quick, due, hh}}), M.clash(ok))\n    case Some{Sp.Drain{+fresh, +quick, +side, +due, +s}}:\n      Empty.absurd(Sp.Drawn(j, f1, item, n1, odd1, had1, Some{Sp.Drain{fresh, quick, side, due, s}}), M.clash(ok))\n    case Some{Sp.Idle{+fresh}}:\n      Empty.absurd(Sp.Drawn(j, f1, item, n1, odd1, had1, Some{Sp.Idle{fresh}}), M.clash(ok))\n    case Some{Sp.Link{+fresh, +it, +n, +odd, +had, +far}}:\n      Empty.absurd(Sp.Drawn(j, f1, item, n1, odd1, had1, Some{Sp.Link{fresh, it, n, odd, had, far}}), M.clash(ok))\n    case Some{Sp.Tail{+fresh, +it, +k, +r, +h, +from}}:\n      (same_as(it, item, M.left(M.same_item(it, item), Nat.is_eq(from, j) && Nat.is_le(Sp.lag_of(Nat.is_lt(n1, 10n), Sp.lag(f1, had1, odd1, Sp.is_full(k), fresh)), r), ok)), (A.eq_of_is_eq(from, j, M.left(Nat.is_eq(from, j), Nat.is_le(Sp.lag_of(Nat.is_lt(n1, 10n), Sp.lag(f1, had1, odd1, Sp.is_full(k), fresh)), r), M.right(M.same_item(it, item), Nat.is_eq(from, j) && Nat.is_le(Sp.lag_of(Nat.is_lt(n1, 10n), Sp.lag(f1, had1, odd1, Sp.is_full(k), fresh)), r), ok))), M.right(Nat.is_eq(from, j), Nat.is_le(Sp.lag_of(Nat.is_lt(n1, 10n), Sp.lag(f1, had1, odd1, Sp.is_full(k), fresh)), r), M.right(M.same_item(it, item), Nat.is_eq(from, j) && Nat.is_le(Sp.lag_of(Nat.is_lt(n1, 10n), Sp.lag(f1, had1, odd1, Sp.is_full(k), fresh)), r), ok))))\n    case Some{Sp.Rest{}}:\n      Empty.absurd(Sp.Drawn(j, f1, item, n1, odd1, had1, Some{Sp.Rest{}}), M.clash(ok))\n\ndef pulled_is(y: Maybe<&2, Sp.Spot>, +j: Nat, +item: M.Item, +ok: M.Yes(pulled(y, j, item))) -> Sp.Pulls(j, item, y):\n  match y:\n    case None{}:\n      Empty.absurd(Sp.Pulls(j, item, None{}), M.clash(ok))\n    case Some{Sp.Melt{+fresh, +did, +out, +gg, +coal, +sand, +made, +steps, +rest}}:\n      Empty.absurd(Sp.Pulls(j, item, Some{Sp.Melt{fresh, did, out, gg, coal, sand, made, steps, rest}}), M.clash(ok))\n    case Some{Sp.Head{+fresh, +item, +quick, +due, +hh}}:\n      Empty.absurd(Sp.Pulls(j, item, Some{Sp.Head{fresh, item, quick, due, hh}}), M.clash(ok))\n    case Some{Sp.Drain{+fresh, +quick, +side, +due, +s}}:\n      Empty.absurd(Sp.Pulls(j, item, Some{Sp.Drain{fresh, quick, side, due, s}}), M.clash(ok))\n    case Some{Sp.Idle{+fresh}}:\n      Empty.absurd(Sp.Pulls(j, item, Some{Sp.Idle{fresh}}), M.clash(ok))\n    case Some{Sp.Link{+fresh, +it, +n, +odd, +had, +far}}:\n      (same_as(it, item, M.left(M.same_item(it, item), Nat.is_eq(far, j), ok)), A.eq_of_is_eq(far, j, M.right(M.same_item(it, item), Nat.is_eq(far, j), ok)))\n    case Some{Sp.Tail{+fresh, +it, +k, +r, +h, +from}}:\n      Empty.absurd(Sp.Pulls(j, item, Some{Sp.Tail{fresh, it, k, r, h, from}}), M.clash(ok))\n    case Some{Sp.Rest{}}:\n      Empty.absurd(Sp.Pulls(j, item, Some{Sp.Rest{}}), M.clash(ok))\n\ndef tied(x: Sp.Spot, +zs: +List<Sp.Spot>, +j: Nat) -> Bool:\n  match x:\n    case Sp.Link{+fresh, +item, +n, +odd, +had, +far}:\n      draws(List.get(&2, Sp.Spot, zs, far), j, fresh, item, n, odd, had)\n    case Sp.Tail{+fresh, +item, +n, +r, +h, +from}:\n      pulled(List.get(&2, Sp.Spot, zs, from), j, item)\n    case o:\n      True{}\n\ndef tied_is(x: Sp.Spot, +zs: +List<Sp.Spot>, +j: Nat, +ok: M.Yes(tied(x, zs, j))) -> Sp.Tie(zs, j, x):\n  match x:\n    case Sp.Melt{+fresh, +did, +out, +gg, +coal, +sand, +made, +steps, +rest}:\n      Unit{}\n    case Sp.Head{+fresh, +item, +quick, +due, +hh}:\n      Unit{}\n    case Sp.Drain{+fresh, +quick, +side, +due, +s}:\n      Unit{}\n    case Sp.Idle{+fresh}:\n      Unit{}\n    case Sp.Link{+fresh, +it, +n, +odd, +had, +far}:\n      draws_is(List.get(&2, Sp.Spot, zs, far), j, fresh, it, n, odd, had, ok)\n    case Sp.Tail{+fresh, +it, +k, +r, +h, +from}:\n      pulled_is(List.get(&2, Sp.Spot, zs, from), j, it, ok)\n    case Sp.Rest{}:\n      Unit{}\n\ndef all_tied(xs: +List<Sp.Spot>, +zs: +List<Sp.Spot>, +j: Nat) -> Bool:\n  match xs:\n    case Nil{}:\n      True{}\n    case Con{+x, +r}:\n      tied(x, zs, j) && all_tied(r, zs, 1n+j)\n\ndef ties_new(xs: +List<Sp.Spot>, +zs: +List<Sp.Spot>, +j: Nat, +ok: M.Yes(all_tied(xs, zs, j))) -> Sp.Ties(xs, zs, j):\n  match xs:\n    case Nil{}:\n      Unit{}\n    case Con{+x, +r}:\n      (tied_is(x, zs, j, M.left(tied(x, zs, j), all_tied(r, zs, 1n+j), ok)), ties_new(r, zs, 1n+j, M.right(tied(x, zs, j), all_tied(r, zs, 1n+j), ok)))\n\n# The outlets, and the links.\ndef outs_all(+bs: +List<Nat>, +xs: +List<Sp.Spot>) -> Bool:\n  outs_new(bs, xs) && all_tied(xs, xs, 0n)\n\ndef outlets_all(+bs: +List<Nat>, +xs: +List<Sp.Spot>, +h: M.Yes(outs_all(bs, xs))) -> Ta.Outlets(bs, xs, 0n, 0n):\n  (outlets_new(bs, xs, M.left(outs_new(bs, xs), all_tied(xs, xs, 0n), h)), ties_new(xs, xs, 0n, M.right(outs_new(bs, xs), all_tied(xs, xs, 0n), h)))\n\n'
rep("+h: M.Yes(outs_new(bs, xs))) -> Ta.Outlets(bs, xs, 0n, 0n)","+h: M.Yes(outs_new(bs, xs))) -> Ta.Owes(bs, xs, 0n, 0n)")
i=s.index("def front_new("); s=s[:i]+TIE+s[i:]
i=s.index("# ---- The first morning"); s=s[:i]+s[i:].replace("outs_new(","outs_all(").replace("outlets_new(","outlets_all(")
open(F,'w').write(s)
