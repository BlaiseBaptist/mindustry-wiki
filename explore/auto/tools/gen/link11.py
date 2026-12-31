s=open('AutoSites.bend').read()
key="M.left((Bool.not(Pl.by_link(p, item)) && Pl.line_ok(Pl.p_k(p), item, quick)), "
i=s.index(key, s.index("def site_new(")); j=i+len("M.left"); d=0
while True:
    c=s[j]
    d+= (c=='(')-(c==')'); j+=1
    if d==0: break
s=s[:i]+"head_line(Pl.by_link(p, item), Pl.line_ok(Pl.p_k(p), item, quick), "+s[i:j]+")"+s[j:]
hd=s[s.index("def near_dress("):s.index("def every_end(")]
import re
n=hd.replace("near_dress(","near_exit(").replace("Pl.is_run(b)","Pl.is_exit(b)")
n=re.sub(r"(case B\.Oven\{([^}]*)\} M\.(\w+)\{\}:\n)      \{==\}",lambda m:m.group(1)+"      Empty.absurd({Sp.near_of(Ds.dress(B.Oven{y0, y1, y2, y3}, M.%s{}, zs)) == zs : +List<B.Way>}, M.clash(h))"%m.group(3),n)
n=re.sub(r"(case B\.Span\{([^}]*)\} M\.(\w+)\{\}:\n)      Empty.*",lambda m:m.group(1)+"      {==}",n)
s=s.replace("def every_end(",n+'''def head_line(l: Bool, +a: Bool, h: M.Yes(Bool.not(l) && a)) -> M.Both(M.No(l), M.Yes(a)):
  match l:
    case True{}:
      Empty.absurd(M.Both(M.No(True{}), M.Yes(a)), M.clash(h))
    case False{}:
      ({==}, h)

def tail_parts(+a: Bool, +b: Bool, +c: Bool, +d: Bool, +e: Bool, +f: Bool, +g: Bool, +h: M.Yes(a && (b && (c && (d && (e && (f && g))))))) -> M.Both(M.Yes(a), M.Both(M.Both(M.Yes(b), M.Yes(c)), M.Both(M.Both(M.Yes(d), M.Yes(e)), M.Both(M.Yes(f), M.Yes(g))))):
  +h1 = {M.right(a, b && (c && (d && (e && (f && g)))), h) : M.Yes(b && (c && (d && (e && (f && g)))))}
  +h2 = {M.right(b, c && (d && (e && (f && g))), h1) : M.Yes(c && (d && (e && (f && g))))}
  +h3 = {M.right(c, d && (e && (f && g)), h2) : M.Yes(d && (e && (f && g)))}
  +h4 = {M.right(d, e && (f && g), h3) : M.Yes(e && (f && g))}
  +h5 = {M.right(e, f && g, h4) : M.Yes(f && g)}
  (M.left(a, b && (c && (d && (e && (f && g)))), h), ((M.left(b, c && (d && (e && (f && g))), h1), M.left(c, d && (e && (f && g)), h2)), ((M.left(d, e && (f && g), h3), M.left(e, f && g, h4)), (M.left(f, g, h5), M.right(f, g, h5)))))

def tail_site(+p: Pl.Plan, +parts: +List<B.Part>, +r: Sp.Rule, +olds: +List<B.Cell>, +ts: M.Timing, +i: Nat, +item: M.Item, +q: B.Part, +b: B.Part, +w: Pl.Ways, +cs: +List<Nat>, +hq: {q == Ds.dress(b, ts, B.permute(cs, Ds.ways_in(w))) : B.Part}, +eb: {D.bare_all(parts) == Pl.p_bare(p) : +List<B.Part>},
  h: M.Both(M.Yes(Pl.is_exit(b)), M.Both(M.Both(M.Yes(Co.solid(item)), M.Yes(Pl.link_ok(Pl.p_k(p), item))), M.Both(M.Both(M.Yes(Pl.by_link(p, item)), M.Yes(Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})))),
    M.Both(M.Yes(Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i)), M.Yes(Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item))))))) -> Sc.SiteTail(S.Hall{p, parts, olds, r}, i, Sp.near_of(q), item):
  (+a, h1) = h
  (b1, h2) = h1
  (c1, h3) = h2
  (+l, +so) = c1
  (+f, +g) = h3
  %Equal.sym(B.Part, q, Ds.dress(b, ts, B.permute(cs, Ds.ways_in(w))), hq) : Sc.SiteTail(S.Hall{p, parts, olds, r}, i, Sp.near_of(_), item)
  %Equal.sym(+List<B.Way>, Sp.near_of(Ds.dress(b, ts, B.permute(cs, Ds.ways_in(w)))), B.permute(cs, Ds.ways_in(w)), near_exit(b, ts, B.permute(cs, Ds.ways_in(w)), a)) : Sc.SiteTail(S.Hall{p, parts, olds, r}, i, _, item)
  (b1, ((l, En.perm_dir(cs, Ds.ways_in(w), Game.South{}, so)), (Ds.all_perm(cs, Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, parts, i, Ds.all_to(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, parts, Pl.p_bare(p), eb, i, f)),
    Ds.by_perm(Pl.p_kinds(p), 0n, cs, Ds.ways_in(w), parts, i, item, Ds.by_to(Pl.p_kinds(p), 0n, Ds.ways_in(w), parts, Pl.p_bare(p), eb, i, item, g)))))

def every_end(''',1)
s=s.replace('''    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      Unit{}
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      Unit{}
''','''    case Sp.Link{+fresh, +item, +n, +odd, +had, +far}:
      M.right(Pl.is_link_to(b, far), Co.solid(item), h)
    case Sp.Tail{+fresh, +item, +n, +k, +gg, +from}:
      tail_site(p, parts, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}, olds, ts, i, item, q, b, w, cs, hq, eb, tail_parts(Pl.is_exit(b), Co.solid(item), Pl.link_ok(Pl.p_k(p), item), Pl.by_link(p, item), Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})),
        Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i), Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item), h))
''',1)
s=s.replace("import ./Machine.bend as M\n","import ./Luck.bend as Lu\nimport ./Machine.bend as M\nimport ./PhaseEnd.bend as En\n",1)
open('AutoSites.bend','w').write(s)
