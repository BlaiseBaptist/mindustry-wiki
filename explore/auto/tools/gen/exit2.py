exec(open('/tmp/gen/exit1.py').read())
Q="Nat.mul(m, Sp.worth(item))"
o+=f'''
# ---- The numbers of the line ----

def tail_ones(+fresh: Bool, item: M.Item, +n: Nat, +r: Nat, +h: Nat, +from: Nat, +m: Nat, +so: M.Yes(Co.solid(item))) -> {{Co.ones(Sp.Tail{{fresh, item, n, r, h, from}}, item, m) == Fw.only(Nat.add(Nat.mul({Q}, n), h)) : Co.Five}}:
  match item:
    case M.Coal{{}}:
      {{==}}
    case M.Sand{{}}:
      {{==}}
    case M.Silicon{{}}:
      Empty.absurd({{Co.ones(Sp.Tail{{fresh, M.Silicon{{}}, n, r, h, from}}, M.Silicon{{}}, m) == Fw.only(Nat.add(Nat.mul(Nat.mul(m, Sp.worth(M.Silicon{{}})), n), h)) : Co.Five}}, M.clash(so))

# xs: at the start of the update, ys: at its end with the old spot.
def flow_tail(+xs: +List<Sp.Spot>, +ys: +List<Sp.Spot>, +i: Nat, +item: M.Item, +fresh: Bool, +n: Nat, +k: Nat, +r: Nat, +r2: Nat, +h: Nat, +h2: Nat, +from: Nat, +m: Nat, +so: M.Yes(Co.solid(item)), +get: {GET("ys","i","Sp.Tail{fresh, item, n, r, h, from}")},
  +f: {{Co.more_here(Nat.mul(k, {Q}), Co.five(ys, item, m)) == Co.more_here(Nat.mul(n, {Q}), Co.five(xs, item, m)) : Co.Five}}) ->
    {{Co.more_here(h, Co.five({SET("ys","i","Sp.Tail{False{}, item, k, r2, h2, from}")}, item, m)) == Co.more_here(h2, Co.five(xs, item, m)) : Co.Five}}:
  +x = {{Sp.Tail{{fresh, item, n, r, h, from}} : Sp.Spot}}
  +y = {{Sp.Tail{{False{{}}, item, k, r2, h2, from}} : Sp.Spot}}
  +zs = {{{SET("ys","i","y")} : +List<Sp.Spot>}}
  +q = {{{Q} : Nat}}
  Fw.flow_five(Co.five(zs, item, m), Co.five(ys, item, m), Co.five(xs, item, m), q, n, k, h, h2,
    (%tail_ones(fresh, item, n, r, h, from, m, so) : {{Co.plus(Co.five(zs, item, m), _) == Co.plus(Co.five(ys, item, m), Fw.only(Nat.add(Nat.mul(q, k), h2))) : Co.Five}}
      %tail_ones(False{{}}, item, k, r2, h2, from, m, so) : {{Co.plus(Co.five(zs, item, m), Co.ones(x, item, m)) == Co.plus(Co.five(ys, item, m), _) : Co.Five}}
      Co.five_set(ys, i, x, y, item, m, get)), f)

def gave_num(+a: Nat, +q: Nat, +b: Nat) -> {{Nat.add(Nat.add(a, q), b) == Nat.add(a, Nat.add(q, b)) : Nat}}:
  A.add_assoc(a, q, b)

# A smelter got the item.
def flow_gave(a: Co.Five, +q: Nat, +k: Nat) -> {{Co.more_here(Nat.mul(k, q), Co.more_here(q, a)) == Co.more_here(Nat.mul(1n+k, q), a) : Co.Five}}:
  match a:
    case Co.Five{{+x, +o, +y, +d, +w}}:
      Co.five_is(Nat.add(Nat.add(x, q), Nat.mul(k, q)), o, y, d, w, Nat.add(x, Nat.add(q, Nat.mul(k, q))), o, y, d, w, gave_num(x, q, Nat.mul(k, q)), {{==}}, {{==}}, {{==}}, {{==}})

def here_eq(+g: Nat, +g2: Nat, +a: Co.Five, +b: Co.Five, +e: {{Co.more_here(g, a) == Co.more_here(g2, b) : Co.Five}}) -> {{Nat.add(g, Fw.c_here(a)) == Nat.add(g2, Fw.c_here(b)) : Nat}}:
  here_go(a, b, g, g2, Equal.cong(Co.Five, Nat, z => Fw.c_here(z), Co.more_here(g, a), Co.more_here(g2, b), e))

# The credit after a stuck update.
def Cut(+h: Nat, +owed: Nat, +q: Nat) -> Data:
  Sigma<&2, &2, Nat, +g => M.Both(T.Le(g, h), M.Both(T.Le(Nat.add(g, Nat.mul(3n, owed)), Nat.mul(5n, q)), St.OneOf({{g == h : Nat}}, T.Le(Nat.mul(5n, q), Nat.add(g, Nat.mul(3n, owed))))))>

def cut(b: Bool, +h: Nat, +owed: Nat, +q: Nat, +is0: {{Nat.is_le(Nat.add(h, Nat.mul(3n, owed)), Nat.mul(5n, q)) == b : Bool}}, +few: T.Le(Nat.mul(3n, owed), Nat.mul(5n, q))) -> Cut(h, owed, q):
  match b:
    case True{{}}:
      (h, (A.le_refl(h), (is0, Inl{{{{==}}}})))
    case False{{}}:
      +u = {{Nat.mul(3n, owed) : Nat}}
      +g = {{Nat.sub(Nat.mul(5n, q), u) : Nat}}
      +e = {{Equal.trans(Nat, Nat.add(g, u), Nat.add(u, g), Nat.mul(5n, q), A.add_comm(g, u), A.add_sub_of_le(u, Nat.mul(5n, q), few)) : {{Nat.add(g, u) == Nat.mul(5n, q) : Nat}}}}
      (g, (cut_low(g, h, u, Nat.mul(5n, q), e, A.lt_of_le_false(Nat.add(h, u), Nat.mul(5n, q), is0)), (A.le_of_eq(Nat.add(g, u), Nat.mul(5n, q), e), Inr{{A.le_of_eq(Nat.mul(5n, q), Nat.add(g, u), Equal.sym(Nat, Nat.add(g, u), Nat.mul(5n, q), e))}})))
'''
o=o.replace("def here_eq(",'''def here_go(a: Co.Five, b: Co.Five, +g: Nat, +g2: Nat, +e: {Fw.c_here(Co.more_here(g, a)) == Fw.c_here(Co.more_here(g2, b)) : Nat}) -> {Nat.add(g, Fw.c_here(a)) == Nat.add(g2, Fw.c_here(b)) : Nat}:
  match a b:
    case Co.Five{+x, +x1, +x2, +x3, +x4} Co.Five{+y, +y1, +y2, +y3, +y4}:
      Equal.trans(Nat, Nat.add(g, x), Nat.add(x, g), Nat.add(g2, y), A.add_comm(g, x), Equal.trans(Nat, Nat.add(x, g), Nat.add(y, g2), Nat.add(g2, y), e, A.add_comm(y, g2)))

def here_eq(''').replace("def cut(",'''def cut_low(+g: Nat, +h: Nat, +u: Nat, +f: Nat, +e: {Nat.add(g, u) == f : Nat}, +o: M.Yes(Nat.is_lt(f, Nat.add(h, u)))) -> T.Le(g, h):
  T.lin(T.Claim{T.V{0n}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.V{2n}}, T.V{3n}}, T.Claim{T.V{3n}, T.Plus{T.V{1n}, T.V{2n}}}], [g, h, u, f], (A.le_of_eq(Nat.add(g, u), f, e), (A.lt_le(f, Nat.add(h, u), o), Unit{})), {==})

def cut(''')
BR="Pl.brim(k, item, True{})"
o+=f'''
def link_few(+k: Nat, +item: M.Item, +h: M.Yes(Pl.link_ok(k, item))) -> T.Le(Nat.mul(4n, k), Sp.worth(item)):
  M.left(Nat.is_le(Nat.mul(4n, k), Sp.worth(item)), Nat.is_le(Nat.add({BR}, Nat.mul(3n, k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(25n, Sp.worth(item)))), h)

def link_brim(+k: Nat, +item: M.Item, +h: M.Yes(Pl.link_ok(k, item))) -> T.Le(Nat.add({BR}, Nat.mul(3n, k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(25n, Sp.worth(item)))):
  M.right(Nat.is_le(Nat.mul(4n, k), Sp.worth(item)), Nat.is_le(Nat.add({BR}, Nat.mul(3n, k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(25n, Sp.worth(item)))), h)

# What comes in during three ticks is less than an item.
def owed_few(+m: Nat, +k: Nat, +w: Nat, +owed: Nat, +a: T.Le(owed, Nat.mul(m, k)), +b: T.Le(Nat.mul(4n, k), w)) -> T.Le(Nat.mul(3n, owed), Nat.mul(5n, Nat.mul(m, w))):
  +c = {{(%Equal.sym(Nat, Nat.mul(4n, Nat.mul(m, k)), Nat.mul(m, Nat.mul(4n, k)), Ca.eight(4n, m, k)) : T.Le(_, Nat.mul(m, w))
    A.mul_le_mul_l(m, Nat.mul(4n, k), w, b)) : T.Le(Nat.mul(4n, Nat.mul(m, k)), Nat.mul(m, w))}}
  T.lin(T.Claim{{T.Times{{3n, T.V{{0n}}}}, T.Times{{5n, T.V{{2n}}}}}}, [T.Claim{{T.Times{{3n, T.V{{0n}}}}, T.Times{{3n, T.V{{1n}}}}}}, T.Claim{{T.Times{{4n, T.V{{1n}}}}, T.V{{2n}}}}], [owed, Nat.mul(m, k), Nat.mul(m, w)], (A.mul_le_mul_l(3n, owed, Nat.mul(m, k), a), (c, Unit{{}})), {{==}})

def twenty(+q: Nat, +n: Nat, +n3: Nat, +a: Nat, +g: Nat, +s: Nat, +hn: T.Le(10n, n), +h3: T.Le(10n, n3), +h: T.Le(Nat.add(a, Nat.add(Nat.add(Nat.mul(q, n), g), Nat.mul(q, n3))), s)) -> T.Le(Nat.add(a, Nat.add(Nat.mul(q, 20n), g)), s):
  %Equal.sym(Nat, Nat.mul(q, 20n), Nat.add(Nat.mul(q, 10n), Nat.mul(q, 10n)), A.mul_add(q, 10n, 10n)) : T.Le(Nat.add(a, Nat.add(_, g)), s)
  T.lin(T.Claim{{T.Plus{{T.V{{0n}}, T.Plus{{T.Plus{{T.V{{1n}}, T.V{{1n}}}}, T.V{{2n}}}}}}, T.V{{3n}}}}, [T.Claim{{T.V{{1n}}, T.V{{4n}}}}, T.Claim{{T.V{{1n}}, T.V{{5n}}}}, T.Claim{{T.Plus{{T.V{{0n}}, T.Plus{{T.Plus{{T.V{{4n}}, T.V{{2n}}}}, T.V{{5n}}}}}}, T.V{{3n}}}}], [a, Nat.mul(q, 10n), g, s, Nat.mul(q, n), Nat.mul(q, n3)],
    (A.mul_le_mul_l(q, 10n, n, hn), (A.mul_le_mul_l(q, 10n, n3, h3), (h, Unit{{}}))), {{==}})

# Both ends are full and so is every smelter: the line has all it needs.
def stuck_full(+m: Nat, +k: Nat, +owed: Nat, +zs: +List<Sp.Spot>, +i: Nat, +from: Nat, +item: M.Item, +n: Nat, +r: Nat, +g: Nat, +fr: Bool, +n3: Nat, +odd: Bool, +had: Bool,
  +hk: {{Ca.melts(Pl.kinds_of(zs)) == k : Nat}}, +hw: T.Le(owed, Nat.mul(m, k)), +ok: M.Yes(Pl.link_ok(k, item)), +ne: M.No(Nat.is_eq(from, i)), +hn: T.Le(10n, n), +h3: T.Le(10n, n3), +hg: T.Le(Nat.mul(5n, {Q}), Nat.add(g, Nat.mul(3n, owed))),
  +gx: {GET("zs","i","Sp.Tail{False{}, item, n, r, g, from}")}, +gy: {GET("zs","from","Sp.Link{fr, item, n3, odd, had, i}")}, +fu: Fl.Full(zs, item)) -> T.Le(Nat.add(Nat.mul(m, {BR}), Nat.mul(m, Ta.sum(zs, Ta.Yet{{}}))), Ta.sum(zs, Ta.InLine{{item, m}})):
  +a = {{Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), Ca.melts(Pl.kinds_of(zs))), Ta.sum(zs, Ta.Yet{{}}))) : Nat}}
  Ga.full_num(m, k, Sp.worth(item), {BR}, 3n, 20n, owed, g, Ta.sum(zs, Ta.Yet{{}}), Ta.sum(zs, Ta.InLine{{item, m}}), hw, hg,
    (%hk : T.Le(Nat.add(Nat.mul(m, Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), _), Ta.sum(zs, Ta.Yet{{}}))), Nat.add(Nat.mul({Q}, 20n), g)), Ta.sum(zs, Ta.InLine{{item, m}}))
      twenty({Q}, n, n3, a, g, Ta.sum(zs, Ta.InLine{{item, m}}), hn, h3,
        both_when(M.same_item(item, item), a, Nat.add(Nat.mul({Q}, n), g), Nat.mul({Q}, n3), Ta.sum(zs, Ta.InLine{{item, m}}), Ga.same_self(item),
          full_two(zs, i, from, item, m, Sp.Tail{{False{{}}, item, n, r, g, from}}, Sp.Link{{fr, item, n3, odd, had, i}}, {{==}}, {{==}}, {{==}}, {{==}}, ne, gx, gy, fu)))), link_brim(k, item, ok))
'''
o=o.replace("# Both ends are full",'''def both_when(b: Bool, +a: Nat, +x: Nat, +y: Nat, +s: Nat, +e: M.Yes(b), +h: T.Le(Nat.add(a, Nat.add(Ta.when(b, x), Ta.when(b, y))), s)) -> T.Le(Nat.add(a, Nat.add(x, y)), s):
  match b:
    case True{}:
      h
    case False{}:
      Empty.absurd(T.Le(Nat.add(a, Nat.add(x, y)), s), M.clash(e))

# Both ends are full''')
open(f,'w').write(o)
