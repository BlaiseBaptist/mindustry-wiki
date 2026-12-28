from vis import *
s=IMP+'''# Visits of the 6x4 print's two silicon belts. They end at sinks, which take all.

'''+HERE+VALVES+'''def nods_zero(+n: Nat, +e: {n == 0n : Nat}) -> {S.nods(n) == 0n : Nat}:
  Equal.cong(Nat, Nat, x => S.nods(x), n, 0n, e)

def near_least(b: Bool, +o: U32, +p: U32, +q: U32, +x: Nat, +a: Dr.Near(o, p, x), +c: Dr.Near(o, q, x)) -> Dr.Near(o, M.pick(b, p, q), x):
  match b:
    case True{}:
      a
    case False{}:
      c

def nearer(+o: U32, +p: U32, +v: Nat, +e: Nat, +f: Nat, +le: T.Le(e, f), +h: Dr.Near(o, p, Nat.mul(e, v))) -> Dr.Near(o, p, Nat.mul(f, v)):
  A.le_trans(T.val(o), Nat.add(T.val(p), Nat.mul(e, v)), Nat.add(T.val(p), Nat.mul(f, v)), h, A.add_le_add_l(T.val(p), Nat.mul(e, v), Nat.mul(f, v), A.mul_le_mul_r(e, f, v, le)))

def near_self(+o: U32, +x: Nat) -> Dr.Near(o, o, x):
  A.le_add_r(T.val(o), x)

def low_as(+o: U32, +x: Nat, +p: U32, +one: {p == o : U32}) -> Dr.Near(o, p, x):
  %Equal.sym(U32, p, o, one) : Dr.Near(o, _, x)
  near_self(o, x)

def low_none(+o: U32, +v: Nat, +one: {M.one() == o : U32}) -> Dr.Near(o, Dr.lowest(M.Empty{}), Nat.mul(0n, v)):
  low_as(o, Nat.mul(0n, v), Dr.lowest(M.Empty{}), one)

def apart(+e: Nat, +c: Nat, +f: Nat, +h: T.Le(Nat.add(e, c), f)) -> T.Le(e, f):
  A.le_trans(e, Nat.add(e, c), f, A.le_add_r(e, c), h)

# A belt's low is no farther from the end than its last item.
def low_near(+o: U32, +v: Nat, +c: Nat, +it: M.Item, d: Dr.Due, load: M.Load, +one: {M.one() == o : U32}, +row: Dr.Row(o, v, c, it, d, load)) -> Dr.Near(o, Dr.lowest(load), Nat.mul(Dr.rear(d), v)):
  match d load:
    case Dr.D0{} M.Empty{}:
      low_none(o, v, one)
    case Dr.D1{+e} M.One{+a, +p}:
      Dr.item_near(o, v, it, a, p, e, row)
    case Dr.D2{+e, +f} M.Two{+a, +p, +b, +q}:
      near_least(U32.is_lt(q, p), o, q, p, Nat.mul(f, v), Dr.item_near(o, v, it, b, q, f, Dr.item2(o, v, c, it, a, p, b, q, e, f, row)),
        nearer(o, p, v, e, f, apart(e, c, f, Dr.gap2(o, v, c, it, a, p, b, q, e, f, row)), Dr.item_near(o, v, it, a, p, e, Dr.item1(o, v, c, it, a, p, b, q, e, f, row))))
    case Dr.D3{+e, +f, +h} M.Three{+a, +p, +b, +q, +k, +r}:
      +fh = {apart(f, c, h, Dr.gap3b(o, v, c, it, a, p, b, q, k, r, e, f, h, row)) : T.Le(f, h)}
      +eh = {A.le_trans(e, f, h, apart(e, c, f, Dr.gap3(o, v, c, it, a, p, b, q, k, r, e, f, h, row)), fh) : T.Le(e, h)}
      near_least(U32.is_lt(r, M.lower(p, q)), o, r, M.lower(p, q), Nat.mul(h, v), Dr.item_near(o, v, it, k, r, h, Dr.third3(o, v, c, it, a, p, b, q, k, r, e, f, h, row)),
        near_least(U32.is_lt(q, p), o, q, p, Nat.mul(h, v), nearer(o, q, v, f, h, fh, Dr.item_near(o, v, it, b, q, f, Dr.second3(o, v, c, it, a, p, b, q, k, r, e, f, h, row))),
          nearer(o, p, v, e, h, eh, Dr.item_near(o, v, it, a, p, e, Dr.first3(o, v, c, it, a, p, b, q, k, r, e, f, h, row)))))
    case Dr.D0{} M.One{a, p}:
      Empty.absurd(Dr.Near(o, Dr.lowest(M.One{a, p}), 0n), row)
    case Dr.D0{} M.Two{a, p, b, q}:
      Empty.absurd(Dr.Near(o, Dr.lowest(M.Two{a, p, b, q}), 0n), row)
    case Dr.D0{} M.Three{a, p, b, q, k, r}:
      Empty.absurd(Dr.Near(o, Dr.lowest(M.Three{a, p, b, q, k, r}), 0n), row)
ABS
# A belt without deadlines is empty.
def bare_is(+o: U32, +v: Nat, +c: Nat, +it: M.Item, d: Dr.Due, load: M.Load, +row: Dr.Row(o, v, c, it, d, load), +no: {Nat.is_le(1n, Dr.many(d)) == False{} : Bool}) -> M.Both({load == M.Empty{} : M.Load}, {d == Dr.D0{} : Dr.Due}):
  match d load:
    case Dr.D0{} M.Empty{}:
      ({==}, {==})
    case Dr.D0{} +l:
      BAD0
    case +x +l:
      BADX

def one_of(+e: S.Env, h: S.Gear(e)) -> {M.one() == S.e_o(e) : U32}:
  Dr.speed_one(S.e_o(e), S.e_g(e), 18790482, S.e_u(e), 12n, S.gear_slow(e, h))

def kept_same(t: M.Timing, +h0: Nat, +d: Nat, +l: Nat, +a: Nat, +b: Nat, +le: T.Le(a, b), h: S.Kept(t, h0, d, l, a)) -> S.Kept(t, h0, d, l, b):
  match t:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      A.le_trans(Nat.add(h0, Nat.add(d, l)), Nat.add(Nat.mul(40n, a), 156n), Nat.add(Nat.mul(40n, b), 156n), h, A.add_le_add_r(Nat.mul(40n, a), Nat.mul(40n, b), 156n, A.mul_le_mul_l(40n, a, b, le)))

'''
loads={"Empty":[],"One":["+a","+p"],"Two":["+a","+p","+b","+q"],"Three":["+a","+p","+b","+q","+k","+r"]}
dues={"D0":[],"D1":["+e"],"D2":["+e","+f"],"D3":["+e","+f","+h"]}
ok={"D0":"Empty","D1":"One","D2":"Two","D3":"Three"}
c=lambda m,n,a:f"{m}.{n}{{{', '.join(a)}}}"
u=lambda a:[x.lstrip('+') for x in a]
ab="";
i=s.index("    case Dr.D0{} M.One{a, p}:"); j=s.index("ABS\n")
bads=[(d,l) for d in dues for l in loads if ok[d]!=l]
for d,l in bads:
    ab+=f"    case {c('Dr',d,dues[d])} {c('M',l,loads[l])}:\n      Empty.absurd(Dr.Near(o, Dr.lowest({c('M',l,u(loads[l]))}), Nat.mul({'0n' if d=='D0' else u(dues[d])[-1]}, v)), row)\n"
s=s[:i]+ab+"\n"+s[j+4:]
i=s.index("    case Dr.D0{} +l:\n      BAD0"); j=s.index("BADX\n")
ab=""
for d in dues:
    for l in loads:
        if d=="D0" and l=="Empty": continue
        G=f"M.Both({{{c('M',l,u(loads[l]))} == M.Empty{{}} : M.Load}}, {{{c('Dr',d,u(dues[d]))} == Dr.D0{{}} : Dr.Due}})"
        ab+=f"    case {c('Dr',d,dues[d])} {c('M',l,loads[l])}:\n      Empty.absurd({G}, {'row' if ok[d]!=l else 'A.true_false(no)'})\n"
s=s[:i]+ab+s[j+5:]
for k,me,to,rot,fw,fr,p,q in ((6,"west",14,"West","fw","west","a","c"),(9,"east",15,"East","fe","east","d","e")):
    X=f"x{k}"; SITE=f"site_{k}(h)"
    s+=f'''def site_{k}(+h: Here) -> Dr.Site:
  Dr.Site{{S.plan(h_e(h)), S.e_k(h_e(h)), {k}n, Some{{{to}n}}, Game.{rot}{{}}, M.Silicon{{}}}}

def out_{k}(+h: Here, +g4: B.Sides, +g5: B.Sides, +k: Nat) -> B.Work:
  B.Work{{{B_('h_z(h)',x4='g4',x5='g5')}, S.z_done(h_z(h)), h_rest(h), k, False{{}}, False{{}}}}

# n of the belt's items are still on it.
def Out_{k}(+h: Here, +n: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, B.Sides, +g4 => Sigma<&2, &2, B.Sides, +g5 => Sigma<&2, &2, Nat, +k => M.Both({{w == out_{k}(h, g4, g5, k) : B.Work}}, {{Nat.add(n, k) == Nat.add(Dr.many(S.s_due(S.z_{me}(h_z(h)))), S.z_sold(h_z(h))) : Nat}})>>>

def valves_{k}(+h: Here, +n: Nat, +w: B.Work, +p: Out_{k}(h, n, w)) -> Mo.Valves(Dr.parts_of(site_{k}(h)), B.cells_of(w)):
  (+g4, p1) = p
  (+g5, p2) = p1
  (+k, p3) = p2
  (eq, sum) = p3
  %Equal.sym(B.Work, w, out_{k}(h, g4, g5, k), eq) : Mo.Valves(S.plan(h_e(h)), B.cells_of(_))
  valves(S.e_t(h_e(h)), S.e_l(h_e(h)), {', '.join(('g4' if i==4 else 'g5' if i==5 else x.format(z='h_z(h)')) for i,x in enumerate(CELLS))})

def land_{k}(+h: Here, +n: Nat, +v: B.Work, +g4: B.Sides, +g5: B.Sides, +k: Nat, +sum: {{Nat.add(1n+n, k) == Nat.add(Dr.many(S.s_due(S.z_{me}(h_z(h)))), S.z_sold(h_z(h))) : Nat}}, +ds: +List<B.Cell>, +d: Mo.Door,
  tu: S.Turned({cellargs('h_z(h)')}, ds), i: Mo.In(d, Dr.doors(site_{k}(h))), +out: {{v == Mo.land(d, M.Silicon{{}}, S.e_k(h_e(h)), Mo.recell(out_{k}(h, g4, g5, k), ds)) : B.Work}}) -> Out_{k}(h, n, v):
  (+j4, t1) = tu
  (+j5, +same) = t1
  match i:
    case Inl{{+q}}:
      +o1 = {{(%Equal.sym(Mo.Door, Mo.Door{{Some{{{to}n}}, Game.{rot}{{}}, Dr.giver(site_{k}(h)), Some{{B.Sink{{}}}}}}, d, q) : {{v == Mo.land(_, M.Silicon{{}}, S.e_k(h_e(h)), Mo.recell(out_{k}(h, g4, g5, k), ds)) : B.Work}}
        out) : {{v == B.Work{{ds, S.z_done(h_z(h)), h_rest(h), 1n+k, False{{}}, False{{}}}} : B.Work}}}}
      (j4, (j5, (1n+k, ((%Equal.sym(+List<B.Cell>, {B_('h_z(h)',x4='j4',x5='j5')}, ds, same) : {{v == B.Work{{_, S.z_done(h_z(h)), h_rest(h), 1n+k, False{{}}, False{{}}}} : B.Work}}
        o1), Equal.trans(Nat, Nat.add(n, 1n+k), 1n+Nat.add(n, k), Nat.add(Dr.many(S.s_due(S.z_{me}(h_z(h)))), S.z_sold(h_z(h))), A.add_succ(n, k), sum)))))
    case Inr{{q}}:
      Empty.absurd(Out_{k}(h, n, v), q)

def take_{k}(+h: Here, +n: Nat, +v: B.Work, +g4: B.Sides, +g5: B.Sides, +k: Nat, +sum: {{Nat.add(1n+n, k) == Nat.add(Dr.many(S.s_due(S.z_{me}(h_z(h)))), S.z_sold(h_z(h))) : Nat}}, l: Dr.Passes(site_{k}(h), out_{k}(h, g4, g5, k), v)) -> Out_{k}(h, n, v):
  (+ds, l1) = l
  (+d, l2) = l1
  (fl, l3) = l2
  (i, l4) = l3
  (tk, out) = l4
  land_{k}(h, n, v, g4, g5, k, sum, ds, d, S.turned(S.e_t(h_e(h)), S.e_l(h_e(h)), {cellargs('h_z(h)')}, g4, g5, ds, fl), i, out)

def pass_{k}(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, +p: Out_{k}(h, 1n+n, w), l: Dr.Passes(site_{k}(h), w, v)) -> Out_{k}(h, n, v):
  (+g4, p1) = p
  (+g5, p2) = p1
  (+k, p3) = p2
  pass_on_{k}(h, n, w, v, g4, g5, k, p3, l)

def pass_on_{k}(+h: Here, +n: Nat, +w: B.Work, +v: B.Work, +g4: B.Sides, +g5: B.Sides, +k: Nat, p: M.Both({{w == out_{k}(h, g4, g5, k) : B.Work}}, {{Nat.add(1n+n, k) == Nat.add(Dr.many(S.s_due(S.z_{me}(h_z(h)))), S.z_sold(h_z(h))) : Nat}}), l: Dr.Passes(site_{k}(h), w, v)) -> Out_{k}(h, n, v):
  (eq, sum) = p
  take_{k}(h, n, v, g4, g5, k, sum, (%eq : Dr.Passes(site_{k}(h), _, v)
    l))

'''
open('model/SixByFourRoads.bend','w').write(topo(s))
