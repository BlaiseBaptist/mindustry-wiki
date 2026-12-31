f='AutoTie.bend'; s=open(f).read()
def r(a,b,n=1):
    global s
    assert s.count(a)>=1,a
    s=s.replace(a,b,n)
r("""    case Sp.Head{fresh, it, quick, due, h}:
      Bool.not(M.same_item(it, item))
""","""    case Sp.Head{fresh, it, quick, due, h}:
      Bool.not(M.same_item(it, item))
    case Sp.Tail{fresh, it, n, r, h, from}:
      Bool.not(M.same_item(it, item))
""")
r("""    case Sp.Head{fresh, +it, quick, due, +h}:
      Lim(it, item, c, h)
""","""    case Sp.Head{fresh, +it, quick, due, +h}:
      Lim(it, item, c, h)
    case Sp.Tail{fresh, +it, n, r, +h, from}:
      Lim(it, item, c, h)
""")
a,b=s.split("def limit_lone(",1); c,d=b.split("def limits_none(",1)
c=c.replace("+lh, +from}:\n      Unit{}","+lh, +from}:\n      lim_other(lit, item, c, lh, no)")
s=a+"def limit_lone("+c+"def limits_none("+d
r("+c: Nat, +fresh: Bool, +quick: Bool, +due: Dr.Due, +h: Nat, +no: M.Yes(solo(Pl.kinds_of(xs), j, item)), +get: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Head{fresh, item, quick, due, h}} : Maybe<&2, Sp.Spot>}, +le: T.Le(h, c)) -> Limits",
  "+c: Nat, +y: Sp.Spot, +no: M.Yes(solo(Pl.kinds_of(xs), j, item)), +get: {List.get(&2, Sp.Spot, xs, j) == Some{y} : Maybe<&2, Sp.Spot>}, +own: Limit(item, c, y)) -> Limits")
r("""      ((%Equal.sym(Sp.Spot, x, Sp.Head{fresh, item, quick, due, h}, Su.some_is(~Sp.Spot, x, Sp.Head{fresh, item, quick, due, h}, get)) : Limit(item, c, _)
        lim_own(item, c, h, le)), ""","""      ((%Equal.sym(Sp.Spot, x, y, Su.some_is(~Sp.Spot, x, y, get)) : Limit(item, c, _)
        own), """)
r("limits_solo(r, i, item, c, fresh, quick, due, h, M.right","limits_solo(r, i, item, c, y, M.right")
r("i, item), no), get, le))","i, item), no), get, own))")
a,b=s.split("def held_two(",1); c,d=b.split("def unders_two(",1)
c=c.replace("+lh, +from}:\n      Unit{}","+lh, +from}:\n      under_two(lit, c, s, lh, a, b)")
s=a+"def held_two("+c+"def unders_two("+d
r("""def item_of(x: Sp.Spot) -> M.Item:
  match x:
    case Sp.Head{fresh, item, quick, due, h}:
      item
""","""def item_of(x: Sp.Spot) -> M.Item:
  match x:
    case Sp.Head{fresh, item, quick, due, h}:
      item
    case Sp.Link{fresh, item, n, odd, had, far}:
      item
    case Sp.Tail{fresh, item, n, r, h, from}:
      item
""")
open(f,'w').write(s)
