import re
p='AutoSpot.bend'; s=open(p).read()
def sub(a,b,n=1):
    global s
    assert s.count(a)>=1,(a[:80]); s=s.replace(a,b,n)
sub("import ./Order.bend as Or\n","import ./Order.bend as Or\nimport ./PhaseEnd.bend as En\n")
sub("""# s: an outlet is open again in s ticks (counted from the last tick's end).
type Spot is Data:
""","""# s: an outlet is open again in s ticks (counted from the last tick's end).
# Link: a linked phase conveyor at an inlet with n items; it sends one when its count,
# odd or not, reaches 2, and counts only once it had an update (had). far: its end.
# Tail: that end. h: the credit of the line. r: how many of the next items the inlet may refuse.
type Spot is Data:
""")
sub("""  Drain{fresh: Bool, quick: Bool, side: Bool, due: Dr.Due, s: Nat}
  Idle""","""  Drain{fresh: Bool, quick: Bool, side: Bool, due: Dr.Due, s: Nat}
  Link{fresh: Bool, item: M.Item, n: Nat, odd: Bool, had: Bool, far: Nat}
  Tail{fresh: Bool, item: M.Item, n: Nat, r: Nat, h: Nat, from: Nat}
  Idle""")
sub("""    case B.Oven{powered, gain, full, near}:
      near
""","""    case B.Oven{powered, gain, full, near}:
      near
    case B.Span{phase, powered, to, open, near}:
      near
""")
sub("""def is_melt(c: B.Cell) -> Bool:""","""# Of a phase conveyor: the way of its link, and its open sides.
def aim_of(p: B.Part) -> Game.Rot:
  match p:
    case B.Span{phase, powered, Some{B.Way{to, dir}}, open, near}:
      dir
    case o:
      Game.North{}

def open_of(p: B.Part) -> B.Sides:
  match p:
    case B.Span{phase, powered, to, open, near}:
      open
    case o:
      En.open3()

def power_of(p: B.Part) -> Bool:
  match p:
    case B.Span{phase, powered, to, open, near}:
      powered
    case o:
      True{}

def take_of(c: B.Cell) -> M.Item:
  match c:
    case B.Stock{sand, coal, silicon, take, turn, buffer, count, had}:
      take
    case o:
      M.Sand{}

def scan_of(c: B.Cell) -> Nat:
  match c:
    case B.Stock{sand, coal, silicon, take, turn, buffer, count, had}:
      turn
    case o:
      0n

def count_of(c: B.Cell) -> Nat:
  match c:
    case B.Stock{sand, coal, silicon, take, turn, buffer, count, had}:
      count
    case o:
      0n

def had_of(c: B.Cell) -> Bool:
  match c:
    case B.Stock{sand, coal, silicon, take, turn, buffer, count, had}:
      had
    case o:
      False{}

def ore(item: M.Item) -> En.Ore:
  match item:
    case M.Coal{}:
      En.Coal{}
    case o:
      En.Sand{}

def span_part(+far: Nat, +p: B.Part) -> B.Part:
  B.Span{True{}, True{}, Some{B.Way{far, aim_of(p)}}, open_of(p), near_of(p)}

# The end: its link comes in from the south, and nothing else is there.
def exit_part(+p: B.Part) -> B.Part:
  B.Span{True{}, power_of(p), None{}, En.open3(), near_of(p)}

def stock_cell(+item: M.Item, +n: Nat, +count: Nat, +had: Bool, +c: B.Cell) -> B.Cell:
  En.stock(ore(item), n, take_of(c), scan_of(c), count, had)

def is_melt(c: B.Cell) -> Bool:""")
sub("""def Fit(+e: Rule,""","""# In the first tick no phase conveyor had an update before.
def Kept(fresh: Bool, +had: Bool, +c0: B.Cell) -> Data:
  match fresh:
    case True{}:
      {had == had_of(c0) : Bool}
    case False{}:
      Unit

def Fit(+e: Rule,""")
sub("""    case Idle{fresh}:
      M.Both(M.No(is_melt(c0)), Lazy(part, cell))
""","""    case Link{+fresh, +item, +n, +odd, +had, +far}:
      M.Both(M.No(is_melt(c0)), M.Both(M.Both({part == span_part(far, part) : B.Part}, {cell == stock_cell(item, n, M.ones(odd), had, cell) : B.Cell}), M.Both(T.Le(n, 10n), Kept(fresh, had, c0))))
    case Tail{+fresh, +item, +n, +r, +h, +from}:
      M.Both(M.Both(M.No(is_melt(c0)), Under(r_cap(e), item, h)), M.Both(M.Both({part == exit_part(part) : B.Part}, {cell == stock_cell(item, n, count_of(cell), had_of(cell), cell) : B.Cell}),
        M.Both(T.Le(n, 10n), T.Le(Nat.add(h, Nat.mul(r, r_owed(e))), Nat.mul(5n, Nat.mul(r_m(e), worth(item)))))))
    case Idle{fresh}:
      M.Both(M.No(is_melt(c0)), Lazy(part, cell))
""")
sub("""    case Idle{fresh}:
      fresh
""","""    case Link{fresh, item, n, odd, had, far}:
      fresh
    case Tail{fresh, item, n, r, h, from}:
      fresh
    case Idle{fresh}:
      fresh
""")
sub("""    case Idle{fresh}:
      (n, r) = h
      lazy_plain(p, c, r)
""","""    case Link{fresh, +item, +i, +odd, +had, +far}:
      (n, r) = h
      (q, z) = r
      (a, y) = q
      plain_oven(p, span_part(far, p), a, {==})
    case Tail{fresh, +item, +i, k, g, from}:
      (n, r) = h
      (q, z) = r
      (a, y) = q
      plain_oven(p, exit_part(p), a, {==})
    case Idle{fresh}:
      (n, r) = h
      lazy_plain(p, c, r)
""")
sub("""    case Idle{+fresh}:
      fit_same(e, p, Idle""","""    case Link{+fresh, +item, +n, +odd, +had, +far}:
      fit_same(e, p, Link{fresh, item, n, odd, had, far}, c, d, c0, {==}, a, h)
    case Tail{+fresh, +item, +n, +r, +k, +from}:
      fit_same(e, p, Tail{fresh, item, n, r, k, from}, c, d, c0, {==}, a, h)
    case Idle{+fresh}:
      fit_same(e, p, Idle""")
s+='''
# ---- The phase conveyor and its end ----

# How many of the next items the inlet may refuse while the conveyor is full. shut: nothing fits its end;
# due: unless the end is updated before it.
def lag(fresh: Bool, had: Bool, odd: Bool, full: Bool, end: Bool) -> Nat:
  match fresh had odd full end:
    case True{} False{} o f e:
      2n
    case False{} False{} o f e:
      3n
    case False{} True{} False{} f e:
      2n
    case False{} True{} True{} False{} e:
      1n
    case False{} True{} True{} True{} True{}:
      1n
    case False{} True{} True{} True{} False{}:
      3n
    case True{} True{} False{} False{} e:
      1n
    case True{} True{} False{} True{} True{}:
      1n
    case True{} True{} False{} True{} False{}:
      3n
    case True{} True{} True{} False{} e:
      0n
    case True{} True{} True{} True{} e:
      2n

def lag_of(room: Bool, n: Nat) -> Nat:
  match room:
    case True{}:
      0n
    case False{}:
      n

def is_full(n: Nat) -> Bool:
  Bool.not(Nat.is_lt(n, 10n))

# What the conveyor at j, whose end is y, asks of it.
def Drawn(+j: Nat, +fresh: Bool, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, y: Maybe<&2, Spot>) -> Data:
  match y:
    case Some{Tail{+end, +it, +k, +r, +h, +from}}:
      M.Both({it == item : M.Item}, M.Both({from == j : Nat}, T.Le(lag_of(Nat.is_lt(n, 10n), lag(fresh, had, odd, is_full(k), end)), r)))
    case o:
      Empty

# What the end at j asks of the block its link comes from.
def Pulls(+j: Nat, +item: M.Item, y: Maybe<&2, Spot>) -> Data:
  match y:
    case Some{Link{+fresh, +it, +n, +odd, +had, +far}}:
      M.Both({it == item : M.Item}, {far == j : Nat})
    case o:
      Empty

def Tie(+zs: +List<Spot>, +j: Nat, x: Spot) -> Data:
  match x:
    case Link{+fresh, +item, +n, +odd, +had, +far}:
      Drawn(j, fresh, item, n, odd, had, List.get(&2, Spot, zs, far))
    case Tail{+fresh, +item, +n, +r, +h, +from}:
      Pulls(j, item, List.get(&2, Spot, zs, from))
    case o:
      Unit

# Every phase conveyor of xs, whose first block is j, fits its other end among zs.
def Ties(xs: +List<Spot>, +zs: +List<Spot>, +j: Nat) -> Data:
  match xs:
    case Nil{}:
      Unit
    case Con{+x, +r}:
      M.Both(Tie(zs, j, x), Ties(r, zs, 1n+j))
'''
open(p,'w').write(s)
