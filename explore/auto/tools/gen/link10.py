def rd(p): return open(p+'.bend').read()
def wr(p,s): open(p+'.bend','w').write(s)
def sub(s,a,b,n=1):
    assert s.count(a)>=1,a[:100]; return s.replace(a,b,n)
s=rd('AutoPlan')
s=s.rstrip()+'''

# An unlinked phase conveyor that a link reaches from the south.
def is_exit(b: B.Part) -> Bool:
  match b:
    case B.Span{True{}, powered, None{}, B.Sides{True{}, True{}, True{}, False{}}, near}:
      True{}
    case o:
      False{}

# A powered phase conveyor that is linked to the block far.
def is_link_to(b: B.Part, far: Nat) -> Bool:
  match b:
    case B.Span{True{}, True{}, Some{B.Way{to, dir}}, open, near}:
      Nat.is_eq(to, far)
    case o:
      False{}
'''
wr('AutoPlan',s)
s=rd('AutoScene')
s=sub(s,'''def Site(+e: S.Hall,''','''def SiteTail(+e: S.Hall, +i: Nat, +near: +List<B.Way>, +item: M.Item) -> Data:
  M.Both(M.Both(M.Yes(Co.solid(item)), M.Yes(Pl.link_ok(Pl.p_k(S.h_p(e)), item))),
    M.Both(M.Both(M.Yes(Pl.by_link(S.h_p(e), item)), M.Yes(Bool.not(Lu.has_dir(near, Game.South{})))),
      M.Both(M.Yes(Pl.all_ways(near, Pl.Melts{Pl.p_kinds(S.h_p(e)), item}, S.h_parts(e), i)), M.Yes(Pl.reaches_by(Pl.p_kinds(S.h_p(e)), 0n, near, S.h_parts(e), i, item)))))

def Site(+e: S.Hall,''')
s=sub(s,"M.Both(M.Both(M.Yes(Co.solid(item)), M.Yes(Pl.line_ok(Pl.p_k(S.h_p(e)), item, quick))),","M.Both(M.Both(M.Yes(Co.solid(item)), M.Both(M.No(Pl.by_link(S.h_p(e), item)), M.Yes(Pl.line_ok(Pl.p_k(S.h_p(e)), item, quick)))),")
s=sub(s,'''    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      Unit
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      Unit
''','''    case Sp.Link{+fresh, +item, +n, +odd, +had, +far}:
      M.Yes(Co.solid(item))
    case Sp.Tail{+fresh, +item, +n, +k, +g, +from}:
      SiteTail(e, i, Sp.near_of(p), item)
''')
s=sub(s,'''    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      Unit{}
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      Unit{}
''','''    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      h
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      h
''')
s=sub(s,'''# z: the sizes of belts.
def Firm(''','''# No phase conveyor had an update before.
def Bare(cs: +List<B.Cell>) -> Data:
  match cs:
    case Nil{}:
      Unit
    case Con{+c, r}:
      M.Both({Sp.had_of(c) == False{} : Bool}, Bare(r))

# Without power it is the first tick.
def Lit(+warm: Bool, +cs: +List<B.Cell>) -> Data:
  St.OneOf({warm == True{} : Bool}, Bare(cs))

def bare_get(cs: +List<B.Cell>, i: Nat, +c: B.Cell, +get: {List.get(&2, B.Cell, cs, i) == Some{c} : Maybe<&2, B.Cell>}, h: Bare(cs)) -> {Sp.had_of(c) == False{} : Bool}:
  match cs i:
    case Nil{} +i:
      Empty.absurd({Sp.had_of(c) == False{} : Bool}, Su.none_no(~B.Cell, c, get))
    case Con{+x, +r} 0n:
      (a, b) = h
      %Su.some_is(~B.Cell, x, c, get) : {Sp.had_of(_) == False{} : Bool}
      a
    case Con{+x, +r} 1n++i:
      (a, b) = h
      bare_get(r, i, c, get, b)

# z: the sizes of belts.
def Firm(''')
s=sub(s,"M.Both(Pu.Gears(S.h_r(e), z), {B.fire_of(t) == Nat.is_eq(B.rem5(Sp.r_now(S.h_r(e))), 0n) : Bool})","M.Both(Pu.Gears(S.h_r(e), z), M.Both({B.fire_of(t) == Nat.is_eq(B.rem5(Sp.r_now(S.h_r(e))), 0n) : Bool}, Lit(B.warm_of(t), S.h_olds(e))))")
s=sub(s,'''  (a, b) = h
  (c, d) = a
  d
''','''  (a, b) = h
  (c, d) = a
  (f, l) = d
  f

def firm_lit(+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, h: Firm(e, t, z)) -> Lit(B.warm_of(t), S.h_olds(e)):
  (a, b) = h
  (c, d) = a
  (f, l) = d
  l
''')
s=sub(s,"import ./Machine.bend as M\n","import ./Game.bend as Game\nimport ./Luck.bend as Lu\nimport ./Machine.bend as M\n")
s=sub(s,"import ./Timing.bend as T\n","import ./Stock.bend as St\nimport ./Timing.bend as T\n")
wr('AutoScene',s)
s=rd('AutoSites')
s=sub(s,'''    case Sp.Link{+fresh, +lit, +lk, +odd, +had, +far}:
      True{}
    case Sp.Tail{+fresh, +lit, +lk, +lr, +lh, +from}:
      True{}
''','''    case Sp.Link{+fresh, +item, +n, +odd, +had, +far}:
      Pl.is_link_to(b, far) && Co.solid(item)
    case Sp.Tail{+fresh, +item, +n, +k, +g, +from}:
      Pl.is_exit(b) && (Co.solid(item) && (Pl.link_ok(Pl.p_k(p), item) && (Pl.by_link(p, item) && (Bool.not(Lu.has_dir(Ds.ways_in(w), Game.South{})) &&
        (Pl.all_ways(Ds.ways_in(w), Pl.Melts{Pl.p_kinds(p), item}, Pl.p_bare(p), i) && Pl.reaches_by(Pl.p_kinds(p), 0n, Ds.ways_in(w), Pl.p_bare(p), i, item))))))
''')
old="Pl.is_belt(b, quick) && (Co.solid(item) && ("
assert s.count("Co.solid(item) && (Pl.line_ok(Pl.p_k(p), item, quick)")>=2
s=s.replace("Pl.line_ok(Pl.p_k(p), item, quick)","(Bool.not(Pl.by_link(p, item)) && Pl.line_ok(Pl.p_k(p), item, quick))")
wr('AutoSites',s)
