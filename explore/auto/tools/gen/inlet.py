import sys; sys.path.insert(0,'/tmp/gen')
from feed import imports, EX
from tie import GET, MB
Q="Nat.mul(Sp.r_m(S.h_r(e)), Sp.worth(item))"; OW="Sp.r_owed(S.h_r(e))"
PR=[("e","S.Hall"),("t","B.Tick"),("z","Pu.Sizes"),("xs","+List<Sp.Spot>"),("j","Nat"),("item","M.Item"),("quick","Bool"),("entry","Maybe<&2, Nat>"),("dir","Game.Rot"),("back","Nat"),("fresh","Bool"),("due","Dr.Due"),("g","Nat"),("top","Nat")]
PT=", ".join(f"+{a}: {b}" for a,b in PR); PN=", ".join(a for a,b in PR)
CT=[("came","Bool"),("n","Nat"),("pp","Nat"),("l","Nat"),("dd","Nat")]
CTT=", ".join(f"+{a}: {b}" for a,b in CT); CN=", ".join(a for a,b in CT)
OUTS="Mo.outs(3n, S.h_parts(e), entry, B.part_at(S.h_parts(e), entry), dir, B.supply(back), item)"
HEAD="Sp.Head{fresh, item, quick, due, g}"
DOCK=lambda p:f"Fd.Dock{{e, t, xs, {HEAD}, j, {p}, item, quick, entry, dir, back, z, g, top}}"
FILL=lambda w:f"B.fill.go(6n, S.h_parts(e), t, entry, dir, back, 1n, item, B.Fill{{Nat.add(M.ones(came), l), 0n, {w}}})"
LOW=lambda r:f"T.Le(Dt.debt({r}, n, pp, came, dd), pp)"
SUP=[("cov",f"Arr.Covered(g, {Q}, 1n+pp, Nat.add(Nat.mul(l, 1n+pp), dd))"),("inn",f"T.Le(Nat.mul({OW}, 1n+pp), Nat.mul({Q}, n))"),("was","T.Le(dd, pp)")]
STA=[("free","{Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}"),("gears","Pu.Gears(S.h_r(e), z)"),("some","T.Le(1n, Sp.r_m(S.h_r(e)))"),("hw",f"T.Le({OW}, Nat.mul(Sp.r_m(S.h_r(e)), k))"),("so","M.Yes(Co.solid(item))"),("ok","M.Yes(Pl.line_ok(k, item, quick))"),
  ("ev",f"M.Yes(Pl.every(Pl.Feeds{{j, item}}, {OUTS}))"),("op",f"M.Yes(Pl.some(Pl.Opens{{j, False{{}}}}, {OUTS}))")]
DY=[("get",GET("xs","j",HEAD)),("ca",f"Li.Calm(g, {OW}, {Q}, Sp.room(quick, False{{}}), 0n, Dr.rear(due))"),("st","Pu.Stand(e, None{}, xs, w)"),("dn","{Se.done_of(w) == Nil{} : +List<Nat>}"),("fu","Pu.Fuel(Nat.mul(3n, top), top, w)")]
T_=lambda L:", ".join(f"+{a}: {b}" for a,b in L); N_=lambda L:", ".join(a for a,b in L)
F_=lambda L:"\n  ".join(f"for +{a}: {b}" for a,b in L)
KW=[("k","Nat"),("w","B.Work")]
H=f'''# One inlet's turn in a tick: the items that fit go into the head of its line,
# and the line's credit keeps the books.

def rest_of(f: B.Fill) -> Nat:
  match f:
    case B.Fill{{rest, k, w}}:
      rest

def ate(due: Dr.Due) -> Nat:
  Dr.many(due)

# What is left behind. k: the items that went in, h: the new credit.
def Taken({PT}, +n: Nat, +pp: Nat, +came: Bool, +dd: Nat, f: B.Fill) -> Data:
  match f:
    case B.Fill{{+rest, +k, +w}}:
      Sigma<&2, &2, Nat, +h => Sigma<&2, &2, Dr.Due, +du => Sigma<&2, &2, Bool, +fr => M.Both(Pu.Stand(e, None{{}}, List.set(&2, Sp.Spot, xs, j, Sp.Head{{fr, item, quick, du, h}}), w), M.Both(T.Le(h, Nat.mul(5n, {Q})), M.Both(Li.Went(g, {OW}, {Q}, k, h),
        M.Both(Arr.Covered(h, {Q}, 1n+pp, Nat.add(Nat.mul(Nat.min(rest, 5n), 1n+pp), Dt.debt(rest, n, pp, came, dd))), M.Both({{Dr.many(du) == Nat.add(k, Dr.many(due)) : Nat}}, M.Both({{Se.done_of(w) == Nil{{}} : +List<Nat>}}, Pu.Fuel(Nat.mul(3n, top), top, w)))))))>>>

# ---- The numbers of the line ----

def scale_num(+owed: Nat, +m: Nat, +k: Nat, +w: Nat, +l: Nat, +hw: T.Le(owed, Nat.mul(m, k)), +h: T.Le(Nat.mul(l, k), Nat.mul(1n, w))) -> T.Le(Nat.mul(l, owed), Nat.mul(m, w)):
  A.le_trans(Nat.mul(l, owed), Nat.mul(m, Nat.mul(l, k)), Nat.mul(m, w), (%Ca.eight(l, m, k) : T.Le(Nat.mul(l, owed), _)
    A.mul_le_mul_l(l, owed, Nat.mul(m, k), hw)), A.mul_le_mul_l(m, Nat.mul(l, k), w, (%A.one_mul(w) : T.Le(Nat.mul(l, k), _)
      h)))

def Fine(+k: Nat, +w: Nat, +quick: Bool) -> Data:
  M.Both(T.Le(Nat.mul(Sp.apart(quick), k), Nat.mul(1n, w)), T.Le(Nat.mul(Nat.sub(1n+Sp.whole(quick), Sp.room(quick, False{{}})), k), Nat.mul(1n, w)))

def and_go(a: Bool, b: Bool, c: Bool, h: M.Yes((a && b) && c)) -> M.Both(M.Yes(a), M.Yes(b)):
  match a b:
    case True{{}} True{{}}:
      ({{==}}, {{==}})
    case True{{}} False{{}}:
      Empty.absurd(M.Both(M.Yes(True{{}}), M.Yes(False{{}})), M.clash(h))
    case False{{}} b2:
      Empty.absurd(M.Both(M.Yes(False{{}}), M.Yes(b2)), M.clash(h))

def fine_is(+k: Nat, +item: M.Item, +quick: Bool, +h: M.Yes(Pl.line_ok(k, item, quick))) -> Fine(k, Sp.worth(item), quick):
  and_go(Nat.is_le(Nat.mul(Sp.apart(quick), k), Nat.mul(1n, Sp.worth(item))), Nat.is_le(Nat.mul(Nat.sub(1n+Sp.whole(quick), Sp.room(quick, False{{}})), k), Nat.mul(1n, Sp.worth(item))),
    (Nat.is_le(Nat.mul(Nat.sub(1n+Nat.add(Nat.add(Sp.whole(quick), Sp.apart(quick)), Sp.apart(quick)), Sp.room(quick, False{{}})), k), Nat.mul(4n, Sp.worth(item))) &&
      (Nat.is_le(Nat.add(Pl.brim(k, item), Nat.mul(Nat.sub(Sp.whole(quick), Sp.room(quick, False{{}})), k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(7n, Sp.worth(item)))) &&
        Nat.is_le(Nat.add(Pl.brim(k, item), Nat.mul(Nat.sub(Nat.add(Sp.whole(quick), Sp.apart(quick)), Sp.room(quick, False{{}})), k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(8n, Sp.worth(item)))))), h)

def worth_some(+m: Nat, item: M.Item, +so: M.Yes(Co.solid(item)), +h: T.Le(1n, m)) -> T.Le(1n, Nat.mul(m, Sp.worth(item))):
  match item:
    case M.Coal{{}}:
      A.le_trans(1n, m, Nat.mul(m, 40n), h, (%Equal.sym(Nat, Nat.mul(m, 40n), Nat.add(m, Nat.mul(m, 39n)), A.mul_succ(m, 39n)) : T.Le(m, _)
        A.le_add_r(m, Nat.mul(m, 39n))))
    case M.Sand{{}}:
      A.le_trans(1n, m, Nat.mul(m, 20n), h, (%Equal.sym(Nat, Nat.mul(m, 20n), Nat.add(m, Nat.mul(m, 19n)), A.mul_succ(m, 19n)) : T.Le(m, _)
        A.le_add_r(m, Nat.mul(m, 19n))))
    case M.Silicon{{}}:
      Empty.absurd(T.Le(1n, Nat.mul(m, 0n)), M.clash(so))

# ---- The feed ----

def inlet_by({PT}, {CTT}, {T_(KW)}, +p: B.Part, {T_(STA)}, {T_(SUP)}, f: B.Fill, +low: {LOW("rest_of(f)")}, h: Fl.Filled(~Fd.Dock, ~(d => k => w => Fd.Fed(d, k, w)), ~(d => Fd.site(d)), {DOCK("p")}, 1n, Nat.add(M.ones(came), l), f)) -> Taken({PN}, n, pp, came, dd, f):
  match f:
    case B.Fill{{+rest, +k2, +w2}}:
      Pd.paid_is(e, t, xs, {HEAD}, j, p, item, quick, entry, dir, back, z, g, top, k2, w2, came, n, pp, l, dd, rest, worth_some(Sp.r_m(S.h_r(e)), item, so, some), cov, inn, was, low, Sc.far_is(S.h_r(e), item, quick, k, hw, ok), free, h)

def fed_new({PT}, {T_(KW)}, +p: B.Part, {T_(STA)}, {T_(DY)}, +gp: {{List.get(&2, B.Part, S.h_parts(e), j) == Some{{p}} : Maybe<&2, B.Part>}}, +fi: Fine(k, Sp.worth(item), quick)) -> Fd.Fed({DOCK("p")}, 0n, w):
  +long = {{Sc.long_is(S.h_r(e), item, quick, k, hw, ok) : Bo.Long(S.h_r(e), item, quick)}}
  ((gears, (long, (get, (gp, (ev, (op, (went_five(g, {OW}, {Q}, Sp.room(quick, False{{}}), Dr.rear(due), ca),
      (scale_num({OW}, Sp.r_m(S.h_r(e)), k, Sp.worth(item), Sp.apart(quick), hw, M.fst(T.Le(Nat.mul(Sp.apart(quick), k), Nat.mul(1n, Sp.worth(item))), T.Le(Nat.mul(Nat.sub(1n+Sp.whole(quick), Sp.room(quick, False{{}})), k), Nat.mul(1n, Sp.worth(item))), fi)),
        scale_num({OW}, Sp.r_m(S.h_r(e)), k, Sp.worth(item), Nat.sub(1n+Sp.whole(quick), Sp.room(quick, False{{}})), hw, M.snd(T.Le(Nat.mul(Sp.apart(quick), k), Nat.mul(1n, Sp.worth(item))), T.Le(Nat.mul(Nat.sub(1n+Sp.whole(quick), Sp.room(quick, False{{}})), k), Nat.mul(1n, Sp.worth(item))), fi)))))))))),
    (due, (fresh, (Ti.zero_head(e, xs, w, j, fresh, item, quick, due, g, long, get, st), (ca, ({{==}}, (dn, fu)))))))

def inlet_found({PT}, {CTT}, {T_(KW)}, {T_(STA)}, {T_(DY)}, {T_(SUP)}, +low: {LOW("rest_of("+FILL("w")+")")},
  fo: Sp.Found(S.h_r(e), Pu.before(None{{}}, Se.todo_of(w)), Se.done_of(w), j, j, {HEAD}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> Taken({PN}, n, pp, came, dd, {FILL("w")}):
  (+p, r1) = fo
  (+c, r2) = r1
  (+c0, r3) = r2
  (gs, r4) = r3
  (+gp, g23) = gs
  inlet_by({PN}, {CN}, k, w, p, {N_(STA)}, {N_(SUP)}, {FILL("w")}, low,
    Fd.feed_is({DOCK("p")}, 1n, Nat.add(M.ones(came), l), w, fed_new({PN}, k, w, p, {N_(STA)}, {N_(DY)}, gp, fine_is(k, item, quick, ok))))

# came: an item came in this tick, l: those that waited, dd: what the supply
# still owes. n in 1 + pp ticks: what it guarantees.
law inlet_is:
  {F_(PR)}
  {F_(CT)}
  {F_(KW)}
  {F_(STA)}
  {F_(DY)}
  {F_(SUP)}
  for +low: {LOW("rest_of("+FILL("w")+")")}
  Taken({PN}, n, pp, came, dd, {FILL("w")})

def inlet_is({PN}, {CN}, k, w, {N_(STA)}, {N_(DY)}, {N_(SUP)}, low):
  inlet_found({PN}, {CN}, k, w, {N_(STA)}, {N_(DY)}, {N_(SUP)}, low, Fi.found(e, None{{}}, xs, w, j, {HEAD}, get, st))
'''
H=H.replace('''def ate(due: Dr.Due) -> Nat:
  Dr.many(due)

''','').replace("# ---- The feed ----\n",'''def went_five(+g: Nat, +owed: Nat, +q: Nat, +z: Nat, +r: Nat, +h: Li.Calm(g, owed, q, z, 0n, r)) -> T.Le(g, Nat.mul(5n, q)):
  Ca.calm_five(g, owed, q, z, r, h)

# ---- The feed ----
''')
EX3=EX+[f"import ./{f}.bend as {n}" for f,n in [("AutoPaid","Pd"),("AutoFeed","Fd"),("AutoTie","Ti"),("AutoCaps","Ca"),("AutoScene","Sc"),("AutoCount","Co"),("ThreeDebt","Dt")]]
if __name__=="__main__":
    open('/home/user/mindustry-wiki/model/AutoInlet.bend','w').write(imports(H,EX3)+H)
