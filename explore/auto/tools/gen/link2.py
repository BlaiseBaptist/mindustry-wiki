p='AutoPlan.bend'; s=open(p).read()
def sub(a,b,n=1):
    global s
    assert s.count(a)>=1,(a[:80]); s=s.replace(a,b,n)
sub("# first. Mouth: into the smelter j." if "# first. Mouth: into the smelter j." in s else "Mouth: into the smelter j.","Mouth: into the smelter j. Into: the same for a given item.")
sub("  Mouth{j: Nat}\n","  Mouth{j: Nat}\n  Into{j: Nat, item: M.Item}\n")
sub("""    case Mouth{j}:
      B.is_place(door_to(e), j) && is_oven(part_in(e))
""","""    case Mouth{j}:
      B.is_place(door_to(e), j) && is_oven(part_in(e))
    case Into{j, item}:
      B.is_place(door_to(e), j) && is_oven(part_in(e))
""")
sub("""    case Mouth{+j} Mo.Door{+to, +dir, +f, +p}:
      %Equal.sym(Bool, is_oven(D.bare_may(p)), is_oven(p), oven_bare(p)) : {B.is_place(to, j) && _ == passes(Mouth{j}, Mo.Door{to, dir, f, p}) : Bool}
      {==}
""","""    case Mouth{+j} Mo.Door{+to, +dir, +f, +p}:
      %Equal.sym(Bool, is_oven(D.bare_may(p)), is_oven(p), oven_bare(p)) : {B.is_place(to, j) && _ == passes(Mouth{j}, Mo.Door{to, dir, f, p}) : Bool}
      {==}
    case Into{+j, +item} Mo.Door{+to, +dir, +f, +p}:
      %Equal.sym(Bool, is_oven(D.bare_may(p)), is_oven(p), oven_bare(p)) : {B.is_place(to, j) && _ == passes(Into{j, item}, Mo.Door{to, dir, f, p}) : Bool}
      {==}
""")
sub("""    case Sp.Idle{fresh}:
      Sp.Idle{False{}}
""","""    case Sp.Link{fresh, item, n, odd, had, far}:
      Sp.Link{False{}, item, 0n, False{}, False{}, far}
    case Sp.Tail{fresh, item, n, r, h, from}:
      Sp.Tail{False{}, item, 0n, 0n, 0n, from}
    case Sp.Idle{fresh}:
      Sp.Idle{False{}}
""")
sub("""# Where the silicon of the smelter i ends that it offers to a neighbour.
def beyond(+ps: +List<B.Part>, +i: Nat, w: B.Way) -> +List<Mo.Door>:
  match w:
    case B.Way{to, +dir}:
      D.ends(ps, Some{to}, dir, B.plain(i), M.Silicon{})
""","""# The item a test is about, silicon if it names none.
def about(q: Test) -> M.Item:
  match q:
    case Melts{xs, item}:
      item
    case Feeds{j, item}:
      item
    case Into{j, item}:
      item
    case o:
      M.Silicon{}

# Where an item of the block i ends that it offers to a neighbour.
def beyond(+ps: +List<B.Part>, +i: Nat, item: M.Item, w: B.Way) -> +List<Mo.Door>:
  match w:
    case B.Way{to, +dir}:
      D.ends(ps, Some{to}, dir, B.plain(i), item)
""")
s=s.replace("every(q, beyond(ps, i, w))","every(q, beyond(ps, i, about(q), w))").replace("some(q, beyond(ps, i, w))","some(q, beyond(ps, i, about(q), w))")
sub("""# The least a line and the smelters hold""","""# The same beyond the neighbours of the block i.
def reaches_by(xs: +List<Sp.Spot>, +k: Nat, +ws: +List<B.Way>, +ps: +List<B.Part>, +i: Nat, +item: M.Item) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      (Bool.not(is_melt(Some{x})) || some_way(ws, Into{k, item}, ps, i)) && reaches_by(r, 1n+k, ws, ps, i, item)

def is_link(x: Maybe<&2, Sp.Spot>) -> Bool:
  match x:
    case Some{Sp.Link{fresh, item, n, odd, had, far}}:
      True{}
    case o:
      False{}

# Whether the item comes in through a phase conveyor.
def by_link(+p: Plan, +item: M.Item) -> Bool:
  is_link(List.get(&2, Sp.Spot, p_kinds(p), g_head(p_gate(p, item))))

# How many items a line holds with the credit.
def room_for(link: Bool) -> Nat:
  match link:
    case True{}:
      25n
    case False{}:
      8n

# The least a line and the smelters hold""")
sub("def brim(+k: Nat, +item: M.Item) -> Nat:","def brim(+k: Nat, +item: M.Item, +link: Bool) -> Nat:")
sub("40n), Nat.mul(8n, w)))\n","40n), Nat.mul(room_for(link), w)))\n")
s=s.replace("brim(k, item)","brim(k, item, False{})")
sub("""def is_belt(p: B.Part,""","""# The numbers of a line whose head is a phase conveyor.
def link_ok(+k: Nat, +item: M.Item) -> Bool:
  +w = {Sp.worth(item) : Nat}
  Nat.is_le(Nat.mul(4n, k), w) && Nat.is_le(Nat.add(brim(k, item, True{}), Nat.mul(3n, k)), Nat.add(Nat.mul(Nat.mul(10n, w), k), Nat.mul(25n, w)))

def is_belt(p: B.Part,""")
# ok_at and its helpers are used by nobody
a=s.index("def is_gate("); s=s[:a].rstrip()+'\n'
open(p,'w').write(s)
