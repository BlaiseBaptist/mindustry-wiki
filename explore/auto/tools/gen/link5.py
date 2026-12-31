import re
def rd(p): return open(p+'.bend').read()
def wr(p,s): open(p+'.bend','w').write(s)
def owes(s,old,new,decl_end):
    """the recursive def/law `old` becomes `new` over Owes; returns text"""
    return s
# Melt
s=rd('AutoMelt')
a=s.index("def own_zero("); b=s.index("def pot_go("); t=s[a:b]
t=t.replace("own_zero","owe_zero").replace("Ta.Outlets(","Ta.Owes(").rstrip()+'''

def own_zero(+bs: +List<Nat>, +xs: +List<Sp.Spot>, +o: Nat, h: Ta.Outlets(bs, xs, 0n, 0n)) -> Ta.Outlets(bs, xs, o, 0n):
  (a, c) = h
  (owe_zero(bs, xs, o, a), c)

'''
s=s[:a]+t+s[b:]
a=s.index("def pot_most("); b=s.index("# One spot counts for no more than all."); t=s[a:b]
t=t.replace("pot_most","owe_most").replace("Ta.Outlets(","Ta.Owes(").rstrip()+'''

def pot_most(+bs: +List<Nat>, +xs: +List<Sp.Spot>, +o: Nat, h: Ta.Outlets(bs, xs, 0n, 0n), +i: M.Yes(B.has_nat(bs, o))) -> T.Le(Ta.sum(xs, Ta.Pot{o}), 1760n):
  (a, c) = h
  owe_most(bs, xs, o, a, i)

'''
s=s[:a]+t+s[b:]; wr('AutoMelt',s)
s=rd('AutoAny')
a=s.index("def within_new("); b=s.index("def within_tail("); t=s[a:b]
t=t.replace("within_new","within_owes").replace("Ta.Outlets(","Ta.Owes(").rstrip()+'''

def within_new(+bs: +List<Nat>, +xs: +List<Sp.Spot>, h: Ta.Outlets(bs, xs, 0n, 0n)) -> Within(bs, xs):
  (a, c) = h
  within_owes(bs, xs, a)

'''
s=s[:a]+t+s[b:]; wr('AutoAny',s)
# Wake
s=rd('AutoWake')
s=s.replace('''    case Sp.Link{fresh, lit, lk, odd, had, far}:
      Sp.Idle{Bool.not(nap)}
    case Sp.Tail{fresh, lit, lk, lr, lh, from}:
      Sp.Idle{Bool.not(nap)}
''','''    case Sp.Link{fresh, item, n, odd, had, far}:
      Sp.Link{True{}, item, n, odd, had, far}
    case Sp.Tail{fresh, item, n, r, h, from}:
      Sp.Tail{True{}, item, n, r, h, from}
''')
s=s.replace('''      (idle_new(p, c, c0, fit), queue_new(B.cell_asleep(c), k, done, due, same, q))
    case Sp.Tail{''','''      link_all(k, ts, o, g, vq, vs, m, owed, now, cap, due, done, p, c, c0, lit, lk, odd, had, far, same, q, fit)
    case Sp.Tail{''').replace('''      (idle_new(p, c, c0, fit), queue_new(B.cell_asleep(c), k, done, due, same, q))
    case Sp.Rest{}''','''      tail_all(k, ts, o, g, vq, vs, m, owed, now, cap, due, done, p, c, c0, lit, lk, lr, lh, from, same, q, fit)
    case Sp.Rest{}''')
s=s.replace('''def turns_go(''','''def stock_is(item: M.Item, +n: Nat, +t: M.Item, +u: Nat, +k: Nat, +had: Bool) -> M.Both({B.cell_asleep(En.stock(Sp.ore(item), n, t, u, k, had)) == False{} : Bool}, M.Both({Sp.is_melt(En.stock(Sp.ore(item), n, t, u, k, had)) == False{} : Bool}, {Sp.had_of(En.stock(Sp.ore(item), n, t, u, k, had)) == had : Bool})):
  match item:
    case M.Coal{}:
      ({==}, ({==}, {==}))
    case M.Sand{}:
      ({==}, ({==}, {==}))
    case M.Silicon{}:
      ({==}, ({==}, {==}))

def Stocked(+c: B.Cell, +had: Bool) -> Data:
  M.Both({B.cell_asleep(c) == False{} : Bool}, M.Both({Sp.is_melt(c) == False{} : Bool}, {Sp.had_of(c) == had : Bool}))

# The cell of a phase conveyor or its end.
def stocked(+c: B.Cell, +item: M.Item, +n: Nat, +k: Nat, +had: Bool, +e: {c == Sp.stock_cell(item, n, k, had, c) : B.Cell}) -> Stocked(c, had):
  %Equal.sym(B.Cell, c, Sp.stock_cell(item, n, k, had, c), e) : Stocked(_, had)
  stock_is(item, n, Sp.take_of(c), Sp.scan_of(c), k, had)

def link_was(+r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, h: Sp.Fit(r, p, Sp.Link{False{}, item, n, odd, had, far}, c, c0)) -> Stocked(c, had):
  (a, h1) = h
  (h2, h3) = h1
  (b, e) = h2
  stocked(c, item, n, M.ones(odd), had, e)

def tail_was(+r: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +item: M.Item, +n: Nat, +k: Nat, +g: Nat, +from: Nat, h: Sp.Fit(r, p, Sp.Tail{False{}, item, n, k, g, from}, c, c0)) -> Stocked(c, Sp.had_of(c)):
  (a, h1) = h
  (h2, h3) = h1
  (b, e) = h2
  stocked(c, item, n, Sp.count_of(c), Sp.had_of(c), e)

def link_new(+r: Sp.Rule, +r2: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, h: Sp.Fit(r, p, Sp.Link{False{}, item, n, odd, had, far}, c, c0), +w: Stocked(c, had)) -> Sp.Fit(r2, p, Sp.Link{True{}, item, n, odd, had, far}, c, c):
  (a, h1) = h
  (h2, h3) = h1
  (t, k) = h3
  (M.fst({Sp.is_melt(c) == False{} : Bool}, {Sp.had_of(c) == had : Bool}, M.snd({B.cell_asleep(c) == False{} : Bool}, M.Both({Sp.is_melt(c) == False{} : Bool}, {Sp.had_of(c) == had : Bool}), w)), (h2, (t,
    Equal.sym(Bool, Sp.had_of(c), had, M.snd({Sp.is_melt(c) == False{} : Bool}, {Sp.had_of(c) == had : Bool}, M.snd({B.cell_asleep(c) == False{} : Bool}, M.Both({Sp.is_melt(c) == False{} : Bool}, {Sp.had_of(c) == had : Bool}), w))))))

def tail_new(+ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +now: Nat, +cap: Sp.Caps, +p: B.Part, +c: B.Cell, +c0: B.Cell, +item: M.Item, +n: Nat, +k: Nat, +gg: Nat, +from: Nat, h: Sp.Fit(Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}, p, Sp.Tail{False{}, item, n, k, gg, from}, c, c0), +w: Stocked(c, Sp.had_of(c))) ->
    Sp.Fit(Sp.Rule{ts, o, g, vq, vs, m, owed, B.later(now), cap}, p, Sp.Tail{True{}, item, n, k, gg, from}, c, c):
  (a, h1) = h
  (b, u) = a
  ((M.fst({Sp.is_melt(c) == False{} : Bool}, {Sp.had_of(c) == Sp.had_of(c) : Bool}, M.snd({B.cell_asleep(c) == False{} : Bool}, M.Both({Sp.is_melt(c) == False{} : Bool}, {Sp.had_of(c) == Sp.had_of(c) : Bool}), w)), u), h1)

def link_all(+k: Nat, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +now: Nat, +cap: Sp.Caps, +due: +List<Nat>, +done: +List<Nat>, +p: B.Part, +c: B.Cell, +c0: B.Cell, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, +same: {L.count(due, k) == L.count(done, k) : Nat}, +q: {L.count(done, k) == M.ones(Bool.not(B.cell_asleep(c))) : Nat},
  +h: Sp.Fit(Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}, p, Sp.Link{False{}, item, n, odd, had, far}, c, c0)) -> Turns(k, Sp.Link{False{}, item, n, odd, had, far}, p, c, ts, o, g, vq, vs, m, owed, now, cap, due):
  +w = {link_was(Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}, p, c, c0, item, n, odd, had, far, h) : Stocked(c, had)}
  (link_new(Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}, Sp.Rule{ts, o, g, vq, vs, m, owed, B.later(now), cap}, p, c, c0, item, n, odd, had, far, h, w),
    melt_turn(k, c, done, due, same, q, M.fst({B.cell_asleep(c) == False{} : Bool}, M.Both({Sp.is_melt(c) == False{} : Bool}, {Sp.had_of(c) == had : Bool}), w)))

def tail_all(+k: Nat, +ts: M.Timing, +o: U32, +g: U32, +vq: Nat, +vs: Nat, +m: Nat, +owed: Nat, +now: Nat, +cap: Sp.Caps, +due: +List<Nat>, +done: +List<Nat>, +p: B.Part, +c: B.Cell, +c0: B.Cell, +item: M.Item, +n: Nat, +r: Nat, +gg: Nat, +from: Nat, +same: {L.count(due, k) == L.count(done, k) : Nat}, +q: {L.count(done, k) == M.ones(Bool.not(B.cell_asleep(c))) : Nat},
  +h: Sp.Fit(Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}, p, Sp.Tail{False{}, item, n, r, gg, from}, c, c0)) -> Turns(k, Sp.Tail{False{}, item, n, r, gg, from}, p, c, ts, o, g, vq, vs, m, owed, now, cap, due):
  +w = {tail_was(Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}, p, c, c0, item, n, r, gg, from, h) : Stocked(c, Sp.had_of(c))}
  (tail_new(ts, o, g, vq, vs, m, owed, now, cap, p, c, c0, item, n, r, gg, from, h, w),
    melt_turn(k, c, done, due, same, q, M.fst({B.cell_asleep(c) == False{} : Bool}, M.Both({Sp.is_melt(c) == False{} : Bool}, {Sp.had_of(c) == Sp.had_of(c) : Bool}), w)))

def turns_go(''',1)
if 'PhaseEnd' not in s: s=s.replace("import ./Moves.bend as Mo\n","import ./Moves.bend as Mo\nimport ./PhaseEnd.bend as En\n",1)
if 'PhaseEnd' not in s: s=s.replace("import ./Timing.bend as T\n","import ./PhaseEnd.bend as En\nimport ./Timing.bend as T\n",1)
wr('AutoWake',s)
