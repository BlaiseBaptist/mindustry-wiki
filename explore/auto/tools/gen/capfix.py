import re
D='/home/user/mindustry-wiki/model/'
def ed(f,subs):
    s=open(D+f).read()
    for a,b,*n in subs:
        assert a in s,(f,a[:80]); s=s.replace(a,b,*(n or [])) 
    open(D+f,'w').write(s)
ed('AutoSpot.bend',[
("type Rule is Data:\n","""# How much credit a head may have: any, or at most c for coal and s for sand.
type Caps is Data:
  Free{}
  Tied{c: Nat, s: Nat}

type Rule is Data:
"""),
("owed: Nat, now: Nat}","owed: Nat, now: Nat, cap: Caps}"),
("m, owed, now}:","m, owed, now, cap}:"),
("# What is checked" if False else "def r_now(e: Rule) -> Nat:","""def r_cap(e: Rule) -> Caps:
  match e:
    case Rule{t, o, g, vq, vs, m, owed, now, cap}:
      cap

def Under(a: Caps, item: M.Item, +h: Nat) -> Data:
  match a item:
    case Free{} i:
      Unit
    case Tied{+c, +s} M.Coal{}:
      T.Le(h, c)
    case Tied{+c, +s} M.Sand{}:
      T.Le(h, s)
    case Tied{+c, +s} M.Silicon{}:
      Unit

def under_low(a: Caps, item: M.Item, +h: Nat, +g: Nat, +le: T.Le(g, h), +u: Under(a, item, h)) -> Under(a, item, g):
  match a item:
    case Free{} i:
      Unit{}
    case Tied{+c, +s} M.Coal{}:
      A.le_trans(g, h, c, le, u)
    case Tied{+c, +s} M.Sand{}:
      A.le_trans(g, h, s, le, u)
    case Tied{+c, +s} M.Silicon{}:
      Unit{}

def under_none(+a: Caps, +item: M.Item, +h: Nat, +u: Under(a, item, h)) -> Under(a, item, 0n):
  under_low(a, item, h, 0n, A.zero_le(h), u)

def r_now(e: Rule) -> Nat:"""),
("""      M.Both(M.No(is_melt(c0)), M.Both(Runs(e, item, quick, part, cell, due),
        Li.Calm(""","""      M.Both(M.Both(M.No(is_melt(c0)), Under(r_cap(e), item, h)), M.Both(Runs(e, item, quick, part, cell, due),
        Li.Calm("""),
])
s=open(D+'AutoSpot.bend').read()
ed('AutoBoard.bend',[
("""c, c0)) -> M.No(Sp.is_melt(c0)):
  (a, h1) = h
  a
""","""c, c0)) -> M.No(Sp.is_melt(c0)):
  (a, h1) = h
  (b, u) = a
  b

def head_under(+r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +fresh: Bool, +item: M.Item, +quick: Bool, +due: Dr.Due, +g: Nat, h: Sp.Fit(r, p, Sp.Head{fresh, item, quick, due, g}, c, c0)) -> Sp.Under(Sp.r_cap(r), item, g):
  (a, h1) = h
  (b, u) = a
  u
"""),
("      (head_belt(S.h_r(e), p, c, c0, fresh, item, quick, due, g, fit), (ru, free","      ((head_belt(S.h_r(e), p, c, c0, fresh, item, quick, due, g, fit), Sp.under_none(Sp.r_cap(S.h_r(e)), item, g, head_under(S.h_r(e), p, c, c0, fresh, item, quick, due, g, fit))), (ru, free"),
])
ed('AutoRun.bend',[
("+nm: M.No(Sp.is_melt(c0)), +q: Sp.Queue(i, Sp.Head{True{}, item, quick, due, g}","+nm: M.No(Sp.is_melt(c0)), +un: Sp.Under(Sp.r_cap(S.h_r(e)), item, g), +q: Sp.Queue(i, Sp.Head{True{}, item, quick, due, g}"),
("  (calm, cr) = k\n","  (calm, +cr) = k\n"),
("      (nm, ((ep, ({==}, (row, (A.le","      ((nm, Sp.under_low(Sp.r_cap(S.h_r(e)), item, g, g2, credit_low(S.h_r(e), item, quick, g, g2, d, ys, cr), un)), ((ep, ({==}, (row, (A.le"),
("# w: the work at the end of the update,","""def credit_low(+r: Sp.Rule, +item: M.Item, +quick: Bool, +g: Nat, +g2: Nat, +d: Dr.Due, +ys: +List<Sp.Spot>, c: Credit(r, item, quick, g, g2, d, ys)) -> T.Le(g2, g):
  match c:
    case Inl{e}:
      A.le_of_eq(g2, g, e)
    case Inr{x}:
      (a, x1) = x
      a

# w: the work at the end of the update,"""),
])
ed('AutoRoll.bend',[("Bo.head_belt(S.h_r(e), p, c, c0, True{}, item, quick, due, g, fit), q","Bo.head_belt(S.h_r(e), p, c, c0, True{}, item, quick, due, g, fit), Bo.head_under(S.h_r(e), p, c, c0, True{}, item, quick, due, g, fit), q")])
