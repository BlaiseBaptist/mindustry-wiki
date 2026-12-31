s=open('AutoSites.bend').read()
a=s.index("  h: M.Both(M.Yes(Pl.is_exit(b)), M.Both(M.Both(M.Yes(Co.solid(item))"); b=s.index("  %Equal.sym(B.Part, q",a)
s=s[:a]+'''  +a: M.Yes(Pl.is_exit(b)), +b1: M.Both(M.Yes(Co.solid(item)), M.Yes(Pl.link_ok(Pl.p_k(p), item))), +l: M.Yes(Pl.by_link(p, item)), +so: M.Yes(Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{}))),
  +f: M.Yes(Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i)), +g: M.Yes(Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item))) -> Sc.SiteTail(S.Hall{p, parts, olds, r}, i, Sp.near_of(q), item):
'''+s[b:]
a=s.index("def tail_parts("); b=s.index("def tail_site(")
s=s[:a]+s[b:]
a=s.index("      tail_site(p, parts, Sp.Rule"); b=s.index("    case Sp.Rest{}:",a)
A="Pl.is_exit(b)|Co.solid(item)|Pl.link_ok(Pl.p_k(p), item)|Pl.by_link(p, item)|Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{}))|Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i)|Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item)".split('|')
def rest(k): return A[k] if k==6 else A[k]+" && ("+rest(k+1)+")"
def proof(k):
    return "h" if k==0 else "M.right(%s, %s, %s)"%(A[k-1],rest(k),proof(k-1))
def left(k): return proof(6) if k==6 else "M.left(%s, %s, %s)"%(A[k],rest(k+1),proof(k))
s=s[:a]+"      tail_site(p, parts, Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}, olds, ts, i, item, q, b, w, cs, hq, eb,\n        "+left(0)+", ("+left(1)+", "+left(2)+"),\n        "+",\n        ".join(left(k) for k in (3,4,5,6))+")\n"+s[b:]
open('AutoSites.bend','w').write(s)
