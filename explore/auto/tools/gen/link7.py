p='AutoCaps.bend'; s=open(p).read()
def sub(a,b):
    global s
    assert s.count(a)==1,(s.count(a),a[:90]); s=s.replace(a,b)
sub('''    case Sp.Link{fresh, lit, lk, odd, had, far}:
      0n
    case Sp.Tail{fresh, lit, lk, lr, lh, from}:
      0n
''','''    case Sp.Link{fresh, it, n, odd, had, far}:
      Ta.when(M.same_item(it, item), Nat.mul(10n, Sp.worth(item)))
    case Sp.Tail{fresh, it, n, r, h, from}:
      Ta.when(M.same_item(it, item), Nat.mul(15n, Sp.worth(item)))
''')
items=['Coal','Sand','Silicon']
def table(good):
    o=''
    for a in items:
        for b in items:
            o+='    case M.%s{} M.%s{}:\n      %s\n'%(a,b,good.replace('IT','M.%s{}'%a) if a==b else 'A.zero_le(Nat.mul(m, 0n))')
    return o
sub('''# n: how much of the item it has at most.
def melt_cap(''','''def link_most(+q: Nat, +n: Nat, +a: T.Le(n, 10n)) -> T.Le(Nat.mul(q, n), Nat.mul(10n, q)):
  %A.mul_comm(q, 10n) : T.Le(Nat.mul(q, n), _)
  A.mul_le_mul_l(q, n, 10n, a)

def link_ten(+m: Nat, +w: Nat, +n: Nat, +a: T.Le(n, 10n)) -> T.Le(Nat.mul(Nat.mul(m, w), n), Nat.mul(m, Nat.mul(10n, w))):
  %eight(10n, m, w) : T.Le(Nat.mul(Nat.mul(m, w), n), _)
  link_most(Nat.mul(m, w), n, a)

def tail_most(+q: Nat, +n: Nat, +g: Nat, +a: T.Le(n, 10n), +b: T.Le(g, Nat.mul(5n, q))) -> T.Le(Nat.add(Nat.mul(q, n), g), Nat.mul(15n, q)):
  T.lin(T.Claim{T.Plus{T.V{1n}, T.V{2n}}, T.Times{15n, T.V{0n}}}, [T.Claim{T.V{1n}, T.Times{10n, T.V{0n}}}, T.Claim{T.V{2n}, T.Times{5n, T.V{0n}}}], [q, Nat.mul(q, n), g], (link_most(q, n, a), (b, Unit{})), {==})

def tail_ten(+m: Nat, +w: Nat, +n: Nat, +g: Nat, +a: T.Le(n, 10n), +b: T.Le(g, Nat.mul(5n, Nat.mul(m, w)))) -> T.Le(Nat.add(Nat.mul(Nat.mul(m, w), n), g), Nat.mul(m, Nat.mul(15n, w))):
  %eight(15n, m, w) : T.Le(Nat.add(Nat.mul(Nat.mul(m, w), n), g), _)
  tail_most(Nat.mul(m, w), n, g, a, b)

def link_cap(it: M.Item, item: M.Item, +fresh: Bool, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, +m: Nat, +h: T.Le(n, 10n)) -> T.Le(Ta.val(Ta.InLine{item, m}, Sp.Link{fresh, it, n, odd, had, far}), Nat.mul(m, cap(Sp.Link{fresh, it, n, odd, had, far}, item))):
  match it item:
'''+table('link_ten(m, Sp.worth(IT), n, h)')+'''
def tail_cap(it: M.Item, item: M.Item, +fresh: Bool, +n: Nat, +r: Nat, +g: Nat, +from: Nat, +m: Nat, +h: T.Le(n, 10n), +b: T.Le(g, Nat.mul(5n, Nat.mul(m, Sp.worth(it))))) -> T.Le(Ta.val(Ta.InLine{item, m}, Sp.Tail{fresh, it, n, r, g, from}), Nat.mul(m, cap(Sp.Tail{fresh, it, n, r, g, from}, item))):
  match it item:
'''+table('tail_ten(m, Sp.worth(IT), n, g, h, b)')+'''
# n: how much of the item it has at most.
def melt_cap(''')
sub('''def nothing(item: M.Item,''','''def link_fit(+r: Sp.Rule, +item: M.Item, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +it: M.Item, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, h: Sp.Fit(r, p, Sp.Link{fresh, it, n, odd, had, far}, c, c0)) ->
    T.Le(Ta.val(Ta.InLine{item, Sp.r_m(r)}, Sp.Link{fresh, it, n, odd, had, far}), Nat.mul(Sp.r_m(r), cap(Sp.Link{fresh, it, n, odd, had, far}, item))):
  (a, h1) = h
  (b, h2) = h1
  (t, k) = h2
  link_cap(it, item, fresh, n, odd, had, far, Sp.r_m(r), t)

def tail_fit(+r: Sp.Rule, +item: M.Item, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +it: M.Item, +n: Nat, +k: Nat, +g: Nat, +from: Nat, h: Sp.Fit(r, p, Sp.Tail{fresh, it, n, k, g, from}, c, c0)) ->
    T.Le(Ta.val(Ta.InLine{item, Sp.r_m(r)}, Sp.Tail{fresh, it, n, k, g, from}), Nat.mul(Sp.r_m(r), cap(Sp.Tail{fresh, it, n, k, g, from}, item))):
  (a, h1) = h
  (b, h2) = h1
  (t, u) = h2
  tail_cap(it, item, fresh, n, k, g, from, Sp.r_m(r), t, A.le_trans(g, Nat.add(g, Nat.mul(k, Sp.r_owed(r))), Nat.mul(5n, Nat.mul(Sp.r_m(r), Sp.worth(it))), A.le_add_r(g, Nat.mul(k, Sp.r_owed(r))), u))

def nothing(item: M.Item,''')
sub('''    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      A.zero_le(Nat.mul(Sp.r_m(r), 0n))
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      A.zero_le(Nat.mul(Sp.r_m(r), 0n))
''','''    case Sp.Link{+fresh, +it, +n, +odd, +had, +far}:
      link_fit(r, item, p, c, c0, fresh, it, n, odd, had, far, h)
    case Sp.Tail{+fresh, +it, +n, +k, +g, +from}:
      tail_fit(r, item, p, c, c0, fresh, it, n, k, g, from, h)
''')
# full_at: general in the spot
a=s.index("# What the head has comes on top."); t=s[a:]
H="Sp.Head{fresh, it, quick, due, g}"
P="+fresh: Bool, +it: M.Item, +quick: Bool, +due: Dr.Due, +g: Nat"
g=t.replace("# What the head has comes on top.","# What a spot has comes on top, if it is no smelter.").replace("def full_head(","def full_one(").replace(P,"+y: Sp.Spot, +no: {part_of(y, item) == part_of(Sp.Rest{}, item) : Nat}").replace("full_head(xr, i, item, m, fresh, it, quick, due, g, e, b)","full_one(xr, i, item, m, y, ny, vy, e, b)").replace(H,"y")
g=g.replace("+no: {part_of(y, item) == part_of(Sp.Rest{}, item) : Nat}","+ny: M.No(Pl.is_melt(Some{Pl.kind(y)})), +vy: {Ta.val(Ta.Yet{}, y) == 0n : Nat}")
open('/tmp/fullone.txt','w').write(g)
g=g.replace("      full_here(","      %Equal.sym(Bool, Pl.is_melt(Some{Pl.kind(y)}), False{}, ny) : T.Le(Nat.add(Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), Nat.add(M.ones(_), melts(Pl.kinds_of(xr)))), Nat.add(Ta.val(Ta.Yet{}, y), Ta.sum(xr, Ta.Yet{})))), Ta.val(Ta.InLine{item, m}, y)), Nat.add(Ta.val(Ta.InLine{item, m}, y), Ta.sum(xr, Ta.InLine{item, m})))\n      %Equal.sym(Nat, Ta.val(Ta.Yet{}, y), 0n, vy) : T.Le(Nat.add(Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), melts(Pl.kinds_of(xr))), Nat.add(_, Ta.sum(xr, Ta.Yet{})))), Ta.val(Ta.InLine{item, m}, y)), Nat.add(Ta.val(Ta.InLine{item, m}, y), Ta.sum(xr, Ta.InLine{item, m})))\n      full_here(",1)
hd=t[t.index("def full_head("):t.index("  match xs j:")]
hd=hd.replace("xs: +List","+xs: +List",1).replace(", j: Nat",", +j: Nat",1)
s=s[:a]+g.rstrip()+'\n\n# What the head has.\n'+hd+"  full_one(xs, j, item, m, "+H+", {==}, {==}, e, h)\n"
open(p,'w').write(s)
