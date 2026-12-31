P='+f: Da.Fix, +x: Da.Past, +hc: Nat, +hs: Nat, +n: Nat, +z: Th.Z, +fa: Th.Facts(Da.env(f, x, hc, hs), n, z, Nil{})'
AR='f, x, hc, hs, n, z, fa'
E='Da.env(f, x, hc, hs)'
F=lambda k:'Th.facts_%s(%s, n, z, Nil{}, fa)'%(k,E)
O=lambda k:'Th.ord_%s(n, z, Nil{}, %s)'%(k,F('ord'))
D='dusk(x, z, hc, hs)'
def law(n,ty,b,ex=''): return '\ndef %s(%s%s) -> %s:\n%s\n'%(n,P,ex,ty,b)
o='''
# ---- After the last update ----

def len_rev(xs: +List<Nat>, +ys: +List<Nat>) -> {M.len(List.reverse.go(&2, Nat, xs, ys)) == Nat.add(M.len(xs), M.len(ys)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Equal.trans(Nat, M.len(List.reverse.go(&2, Nat, r, x <> ys)), Nat.add(M.len(r), 1n+M.len(ys)), 1n+Nat.add(M.len(r), M.len(ys)), len_rev(r, x <> ys), A.add_succ(M.len(r), M.len(ys)))

def tally_rev(+xs: +List<Nat>, +k: Nat) -> {Or.tally(List.reverse.go(&2, Nat, xs, Nil{}), k) == Or.tally(xs, k) : Nat}:
  Equal.trans(Nat, Or.tally(List.reverse.go(&2, Nat, xs, Nil{}), k), Nat.add(Or.tally(xs, k), 0n), Or.tally(xs, k), Or.count_reverse(xs, Nil{}, k), A.add_zero(Or.tally(xs, k)))

def once_rev(+xs: +List<Nat>, +k: Nat, +seen: Bool, +d: {Or.tally(xs, k) == M.ones(seen) : Nat}, +s: {seen == True{} : Bool}) -> {Or.tally(List.reverse.go(&2, Nat, xs, Nil{}), k) == 1n : Nat}:
  Equal.trans(Nat, Or.tally(List.reverse.go(&2, Nat, xs, Nil{}), k), Or.tally(xs, k), 1n, tally_rev(xs, k), Equal.trans(Nat, Or.tally(xs, k), M.ones(seen), 1n, d, Equal.cong(Bool, Nat, b => M.ones(b), seen, True{}, s)))

def in_rev(+xs: +List<Nat>, +k: Nat, +nod: Nat, +h: T.Le(1n, Nat.add(0n, Nat.add(Or.tally(xs, k), nod)))) -> T.Le(1n, Nat.add(Or.tally(List.reverse.go(&2, Nat, xs, Nil{}), k), nod)):
  %Equal.sym(Nat, Or.tally(List.reverse.go(&2, Nat, xs, Nil{}), k), Or.tally(xs, k), tally_rev(xs, k)) : T.Le(1n, Nat.add(_, nod))
  h

def short_rev(+xs: +List<Nat>, +doz: Nat, +h: T.Le(Nat.add(0n, Nat.add(M.len(xs), doz)), 11n)) -> T.Le(Nat.add(M.len(List.reverse.go(&2, Nat, xs, Nil{})), doz), 11n):
  %Equal.sym(Nat, M.len(List.reverse.go(&2, Nat, xs, Nil{})), Nat.add(M.len(xs), 0n), len_rev(xs, Nil{})) : T.Le(Nat.add(_, doz), 11n)
  %Equal.sym(Nat, Nat.add(M.len(xs), 0n), M.len(xs), A.add_zero(M.len(xs))) : T.Le(Nat.add(_, doz), 11n)
  h

def ready_end(+t: M.Timing, +p0: U32, +p: Th.Pot, +k: Th.PotOk(t, p0, p)) -> Da.Ready(t, cup(p)):
  (Th.potok_coal(t, p0, p, k), (Th.potok_sand(t, p0, p, k), Th.potok_craft(t, p0, p, k)))

def Drawn(+e: Th.Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +s: Th.Strip) -> Data:
  M.Both(St.Going(Th.e_m(e), Th.e_owed(e), Nat.mul(Th.e_m(e), p), p, full, a, h, y, 7n, Dr.rear(Th.s_due(s))), {Th.s_low(s) == Dr.lowest(Th.s_load(s)) : U32})

def drawn_end(+e: Th.Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +s: Th.Strip, x: Th.Drawing(e, p, full, a, h, y, s, 0n)) -> Drawn(e, p, full, a, h, y, s):
  match x:
    case Inl{y0}:
      y0
    case Inr{y0}:
      (g, w) = y0
      Empty.absurd(Drawn(e, p, full, a, h, y, s), A.false_true(w))

def going_of(+e: Th.Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +s: Th.Strip, x: Drawn(e, p, full, a, h, y, s)) -> St.Going(Th.e_m(e), Th.e_owed(e), Nat.mul(Th.e_m(e), p), p, full, a, h, y, 7n, Dr.rear(Th.s_due(s))):
  (a0, b0) = x
  a0

def low_of(+e: Th.Env, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +s: Th.Strip, x: Drawn(e, p, full, a, h, y, s)) -> {Th.s_low(s) == Dr.lowest(Th.s_load(s)) : U32}:
  (a0, b0) = x
  b0

def credit_most(+m: Nat, +owed: Nat, +q: Nat, +p: Nat, +full: Nat, +a: Nat, +h: Nat, +y: Nat, +d: Nat, +e: Nat, x: St.Going(m, owed, q, p, full, a, h, y, d, e)) -> T.Le(h, Nat.mul(5n, q)):
  (b, op) = x
  (h5, flow) = b
  h5

def fits_one(+m: Nat, +owed: Nat, +p: Nat, +full: Nat, x: St.Fits(m, owed, p, full)) -> T.Le(1n, m):
  (a, b) = x
  (c, d) = a
  c

def fits_owed(+m: Nat, +owed: Nat, +p: Nat, +full: Nat, x: St.Fits(m, owed, p, full)) -> T.Le(owed, Nat.mul(3n, m)):
  (a, b) = x
  (c, d) = a
  d
'''
for q,qn in (('a','qa'),('b','qb'),('c','qc')):
    o+=law('end_seen_'+q,'{Th.p_seen(Th.z_%s(z)) == True{} : Bool}'%q,'  seen_of(Th.p_seen(Th.z_%s(z)), %s)'%(q,O(qn)))
seen=lambda q:'end_seen_%s(%s)'%(q,AR)
for q,strip,v in (('a','out','v6'),('b','out','v6'),('c','side','v10')):
    o+=law('end_time_'+q,'Th.Timer(B.fire_of(Da.tick(x)), True{}, Th.p_made(Th.z_%s(z)), Th.z_%s(z), Dr.rear(Th.s_due(Th.z_%s(z))))'%(q,v,strip),
     '  %%%s : Th.Timer(B.fire_of(Da.tick(x)), _, Th.p_made(Th.z_%s(z)), Th.z_%s(z), Dr.rear(Th.s_due(Th.z_%s(z))))\n  %s'%(seen(q),q,v,strip,F('t'+q)))
    o+=law('end_shift_'+q,'Th.Shift(Da.f_t(f), True{}, Th.p_did(Th.z_%s(z)), Da.c_prog(Da.x_%s(x)), Th.p_prog(Th.z_%s(z)))'%(q,q,q),
     '  %%%s : Th.Shift(Da.f_t(f), _, Th.p_did(Th.z_%s(z)), Da.c_prog(Da.x_%s(x)), Th.p_prog(Th.z_%s(z)))\n  Th.potok_shift(Da.f_t(f), Da.c_prog(Da.x_%s(x)), Th.z_%s(z), %s)'%(seen(q),q,q,q,q,q,F(q)))
did=lambda q:'did_most(Da.f_t(f), True{}, Th.p_did(Th.z_%s(z)), Da.c_prog(Da.x_%s(x)), Th.p_prog(Th.z_%s(z)), end_shift_%s(%s))'%(q,q,q,q,AR)
o+=law('end_few','T.Le(Th.works(z), 3n)','  three_most(Th.p_did(Th.z_a(z)), Th.p_did(Th.z_b(z)), Th.p_did(Th.z_c(z)), %s, %s, %s)'%(did('a'),did('b'),did('c')))
lf=lambda q:'left_most(Da.f_t(f), Th.p_left(Th.z_%s(z)), Th.p_prog(Th.z_%s(z)), Th.potok_craft(Da.f_t(f), Da.c_prog(Da.x_%s(x)), Th.z_%s(z), %s))'%(q,q,q,q,F(q))
o+=law('end_lefts','T.Le(Th.lefts(z), 117n)','  lefts_most(Th.p_left(Th.z_a(z)), Th.p_left(Th.z_b(z)), Th.p_left(Th.z_c(z)), %s, %s, %s)'%(lf('a'),lf('b'),lf('c')))
for n,p,full,ac,hh,g in (('coal','40','1237','e_ac','hc','c'),('sand','20','697','e_as_','hs','s')):
    a='Th.%s(%s)'%(ac,E); y='Nat.add(Th.%s_x(z), Th.works(z))'%n
    o+=law('end_drawn_'+n,'Drawn(%s, %sn, %sn, %s, %s, %s, Th.z_%s(z))'%(E,p,full,a,hh,y,n),'  drawn_end(%s, %sn, %sn, %s, %s, %s, Th.z_%s(z), %s)'%(E,p,full,a,hh,y,n,F('c'+'i' if n=='coal' else 'si')))
    go='going_of(%s, %sn, %sn, %s, %s, %s, Th.z_%s(z), end_drawn_%s(%s))'%(E,p,full,a,hh,y,n,n,AR)
    rest='St.Rest(Da.f_owed(f), Nat.mul(Da.f_m(f), %sn), %sn, %sn, %s, Th.%s_x(z), Dr.rear(Th.s_due(Th.z_%s(z))))'%(p,p,full,hh,n,n)
    phi='Nat.add(Nat.mul(Da.f_m(f), Th.%s_x(Da.dawn(x))), Da.x_g%s(x))'%(n,g)
    line='St.Line(Da.f_m(f), Da.f_owed(f), %sn, %s, %s, Th.%s_x(z), Th.works(z))'%(full,phi,hh,n)
    o+='\ndef end_both_%s(%s, +fm: Da.Firm(f)) -> %s & %s:\n'%(n,P,rest,line)
    o+='  St.line_ends(Da.f_m(f), Da.f_owed(f), Nat.mul(Da.f_m(f), %sn), %sn, %sn, %s, %s, %s, Dr.rear(Th.s_due(Th.z_%s(z))), Th.%s_x(z), Th.works(z), fits_one(Da.f_m(f), Da.f_owed(f), %sn, %sn, Da.firm_%s(f, fm)), end_few(%s), A.le_refl(%s), %s)\n'%(p,p,full,phi,hh,y,n,n,p,full,n,AR,y,go)
    o+='\ndef end_low_%s(%s) -> {Th.s_low(Th.z_%s(z)) == Dr.lowest(Th.s_load(Th.z_%s(z))) : U32}:\n  low_of(%s, %sn, %sn, %s, %s, %s, Th.z_%s(z), end_drawn_%s(%s))\n'%(n,P,n,n,E,p,full,a,hh,y,n,n,AR)
    o+='\ndef end_most_%s(%s) -> T.Le(%s, Nat.mul(5n, Nat.mul(Da.f_m(f), %sn))):\n  credit_most(Da.f_m(f), Da.f_owed(f), Nat.mul(Da.f_m(f), %sn), %sn, %sn, %s, %s, %s, 7n, Dr.rear(Th.s_due(Th.z_%s(z))), %s)\n'%(n,P,hh,p,p,p,full,phi,hh,y,n,go)
o+='''
def pair_a(-A: Type, -B: Type, p: A & B) -> A:
  (a, b) = p
  a

def pair_b(-A: Type, -B: Type, p: A & B) -> B:
  (a, b) = p
  b
'''
o+='''
def two_ones(+a: Bool, +b: Bool) -> T.Le(Nat.add(M.ones(a), M.ones(b)), 2n):
  A.add_le_add(M.ones(a), 1n, M.ones(b), 1n, ones_most(a), ones_most(b))
'''
c='Da.x_clock(x)'
o+=law('end_o6','Da.Exit(2n, Th.z_out(z), wait(B.fire_of(Da.tick(x)), Th.z_v6(z), Th.z_l6(z)), Nat.mul(36n, Nat.add(Th.p_made(Th.z_a(z)), Th.p_made(Th.z_b(z)))), Nat.add(Th.p_left(Th.z_a(z)), Th.p_left(Th.z_b(z))), B.rem5(B.later(%s)))'%c,
 '  exit_end(%s, %s, 2n, Th.z_out(z), Th.z_v6(z), Th.z_l6(z), Nat.mul(36n, Nat.add(Th.p_made(Th.z_a(z)), Th.p_made(Th.z_b(z)))), Nat.add(Th.p_left(Th.z_a(z)), Th.p_left(Th.z_b(z))), Nat.add(M.ones(Th.p_seen(Th.z_a(z))), M.ones(Th.p_seen(Th.z_b(z)))), two_ones(Th.p_seen(Th.z_a(z)), Th.p_seen(Th.z_b(z))), {==},\n    quiet_two(B.fire_of(Da.tick(x)), Th.z_v6(z), Dr.rear(Th.s_due(Th.z_out(z))), Th.p_made(Th.z_a(z)), Th.p_made(Th.z_b(z)), end_time_a(%s), end_time_b(%s)), %s)'%(E,c,AR,AR,F('o6')))
o+=law('end_o10','Da.Exit(1n, Th.z_side(z), wait(B.fire_of(Da.tick(x)), Th.z_v10(z), Th.z_l10(z)), Nat.mul(34n, Th.p_made(Th.z_c(z))), Th.p_left(Th.z_c(z)), B.rem5(B.later(%s)))'%c,
 '  exit_end(%s, %s, 1n, Th.z_side(z), Th.z_v10(z), Th.z_l10(z), Nat.mul(34n, Th.p_made(Th.z_c(z))), Th.p_left(Th.z_c(z)), M.ones(Th.p_seen(Th.z_c(z))), ones_most(Th.p_seen(Th.z_c(z))), {==},\n    quiet_one(B.fire_of(Da.tick(x)), Th.z_v10(z), Dr.rear(Th.s_due(Th.z_side(z))), Th.p_made(Th.z_c(z)), 34n, end_time_c(%s)), %s)'%(E,c,AR,F('o10')))
on=lambda q,k,d:'once_rev(Th.z_done(z), %sn, Th.p_seen(Th.z_%s(z)), %s, %s)'%(k,q,O(d),seen(q))
inn=lambda n,k:'in_rev(Th.z_done(z), %sn, Th.nods(Th.s_nap(Th.z_%s(z))), %s)'%(k,n,O('in_'+n))
o+=law('end_list','Da.Listed(%s)'%D,'  (%s, (%s, (%s, (%s, (%s, (%s, (%s, (Or.all_reverse(~Th.known, Th.z_done(z), Nil{}, %s, Unit{}), short_rev(Th.z_done(z), Th.dozing(z), %s)))))))))'%(on('a','0','da'),on('b','4','db'),on('c','3','dc'),inn('coal','8'),inn('sand','9'),inn('out','6'),inn('side','10'),O('done'),O('len')))
sub='sub_covers(Nat.add(Da.x_h0(x), Th.works(z)), Nat.mul(40n, Th.z_sold(z)), Nat.is_le(Nat.mul(40n, Th.z_sold(z)), Nat.add(Da.x_h0(x), Th.works(z))), {==})'
o+='''
def kept_join(t: M.Timing, +h0: Nat, +w: Nat, +l: Nat, +si: Nat, k: Th.Kept(t, h0, w, l, si)) -> Th.Kept(t, h0, w, l, si):
  k
'''.replace('\ndef kept_join','\ndef kept_join') if False else ''
o+=law('end_kept','Th.Kept(Da.f_t(f), Da.x_h0(%s), 0n, Th.lefts(z), Th.silicon(Da.dawn(%s)))'%(D,D),
 '  kept_end(Da.f_t(f), Da.x_h0(x), Th.works(z), Th.lefts(z), Th.three(Th.p_made(Th.z_a(z)), Th.p_made(Th.z_b(z)), Th.p_made(Th.z_c(z))), Dr.many(Th.s_due(Th.z_out(z))), Dr.many(Th.s_due(Th.z_side(z))), Th.z_sold(z), end_lefts(%s), %s,\n    %s)'%(AR,F('kept'),sub))
rd=lambda q:'ready_end(Da.f_t(f), Da.c_prog(Da.x_%s(x)), Th.z_%s(z), %s)'%(q,q,F(q))
def rest(n,p,full,hh): return 'St.Rest(Da.f_owed(f), Nat.mul(Da.f_m(f), %sn), %sn, %sn, %s, Th.%s_x(z), Dr.rear(Th.s_due(Th.z_%s(z))))'%(p,p,full,hh,n,n)
def line(n,full,hh,g): return 'St.Line(Da.f_m(f), Da.f_owed(f), %sn, Nat.add(Nat.mul(Da.f_m(f), Th.%s_x(Da.dawn(x))), Da.x_g%s(x)), %s, Th.%s_x(z), Th.works(z))'%(full,n,g,hh,n)
RC,LC=rest('coal','40','1237','hc'),line('coal','1237','hc','c'); RS,LS=rest('sand','20','697','hs'),line('sand','697','hs','s')
seq=[rd('a'),rd('b'),rd('c'),F('coal'),F('sand'),F('out'),F('side'),'pair_a(%s, %s, end_both_coal(%s, fm))'%(RC,LC,AR),'end_low_coal(%s)'%AR,'pair_a(%s, %s, end_both_sand(%s, fm))'%(RS,LS,AR),'end_low_sand(%s)'%AR,'Inl{{==}}','end_o6(%s)'%AR,'end_o10(%s)'%AR,'end_kept(%s)'%AR,'end_list(%s)'%AR]
t=seq[-1]
for q in reversed(seq[:-1]): t='(%s,\n    %s)'%(q,t)
o+='\n# The print is ready for the next tick.'+law('dusk_dawn','Da.Dawn(f, %s)'%D,'  '+t,', +fm: Da.Firm(f)')
o+='''
# ---- The books of the tick ----

# The work a line's stock is worth: an item in the print or its credit outside.
def coal_on(+f: Da.Fix, +x: Da.Past) -> Nat:
  Nat.add(Nat.mul(Da.f_m(f), Th.coal_x(Da.dawn(x))), Da.x_gc(x))

def sand_on(+f: Da.Fix, +x: Da.Past) -> Nat:
  Nat.add(Nat.mul(Da.f_m(f), Th.sand_x(Da.dawn(x))), Da.x_gs(x))

def coal_top(+f: Da.Fix) -> Nat:
  1n+Nat.mul(Da.f_m(f), 1237n)

def sand_top(+f: Da.Fix) -> Nat:
  1n+Nat.mul(Da.f_m(f), 697n)

def line_more(+a: Nat, +owed: Nat, +b: Nat, +d: Nat, +d2: Nat, +full: Nat, +le: T.Le(d, d2), x: T.Le(Nat.add(a, owed), Nat.add(b, d)) | T.Le(full, b)) -> Be.Line(a, b, owed, d2, full):
  match x:
    case Inl{y}:
      Inl{A.le_trans(Nat.add(a, owed), Nat.add(b, d), Nat.add(b, d2), y, A.add_le_add_l(b, d, d2, le))}
    case Inr{y}:
      Inr{y}

# w: the tick's work as the dials show it.
def line_coal(@P@, +fm: Da.Firm(f), +w: Nat, +le: T.Le(Th.works(z), w)) -> Be.Line(coal_on(f, x), coal_on(f, @D@), Da.f_owed(f), Nat.mul(Da.f_m(f), w), coal_top(f)):
  line_more(coal_on(f, x), Da.f_owed(f), coal_on(f, @D@), Nat.mul(Da.f_m(f), Th.works(z)), Nat.mul(Da.f_m(f), w), coal_top(f), A.mul_le_mul_l(Da.f_m(f), Th.works(z), w, le), pair_b(@RC@, @LC@, end_both_coal(@AR@, fm)))

def line_sand(@P@, +fm: Da.Firm(f), +w: Nat, +le: T.Le(Th.works(z), w)) -> Be.Line(sand_on(f, x), sand_on(f, @D@), Da.f_owed(f), Nat.mul(Da.f_m(f), w), sand_top(f)):
  line_more(sand_on(f, x), Da.f_owed(f), sand_on(f, @D@), Nat.mul(Da.f_m(f), Th.works(z)), Nat.mul(Da.f_m(f), w), sand_top(f), A.mul_le_mul_l(Da.f_m(f), Th.works(z), w, le), pair_b(@RS@, @LS@, end_both_sand(@AR@, fm)))

def five_of(+m: Nat, +p: Nat) -> {Nat.mul(5n, Nat.mul(m, p)) == Nat.mul(m, Nat.mul(5n, p)) : Nat}:
  %A.mul_assoc(5n, m, p) : {_ == Nat.mul(m, Nat.mul(5n, p)) : Nat}
  %A.mul_comm(m, 5n) : {Nat.mul(_, p) == Nat.mul(m, Nat.mul(5n, p)) : Nat}
  A.mul_assoc(m, 5n, p)

# x steps of work and five items waiting: less than the line's top.
def low_line(+m: Nat, +x: Nat, +h: Nat, +p: Nat, +a: Nat, +lx: T.Le(x, a), +lh: T.Le(h, Nat.mul(5n, Nat.mul(m, p)))) -> T.Le(1n+Nat.add(Nat.mul(m, x), h), 1n+Nat.mul(m, Nat.add(a, Nat.mul(5n, p)))):
  %Equal.sym(Nat, Nat.mul(m, Nat.add(a, Nat.mul(5n, p))), Nat.add(Nat.mul(m, a), Nat.mul(m, Nat.mul(5n, p))), A.mul_add(m, a, Nat.mul(5n, p))) : T.Le(1n+Nat.add(Nat.mul(m, x), h), 1n+_)
  %five_of(m, p) : T.Le(1n+Nat.add(Nat.mul(m, x), h), 1n+Nat.add(Nat.mul(m, a), _))
  A.add_le_add(Nat.mul(m, x), Nat.mul(m, a), h, Nat.mul(5n, Nat.mul(m, p)), A.mul_le_mul_l(m, x, a, lx), lh)

def all_work(+m: Nat, +owed: Nat, +w: Nat, +some: T.Le(3n, w), +fit: T.Le(owed, Nat.mul(3n, m))) -> T.Le(owed, Nat.mul(m, w)):
  A.le_trans(owed, Nat.mul(3n, m), Nat.mul(m, w), fit, (%A.mul_comm(m, 3n) : T.Le(_, Nat.mul(m, w))
    A.mul_le_mul_l(m, 3n, w, some)))

def reason_go(+m: Nat, +owed: Nat, +wk: Nat, +w: Nat, +cx: Nat, +sx: Nat, +hc: Nat, +hs: Nat, +le: T.Le(wk, w), +fit: T.Le(owed, Nat.mul(3n, m)), +bc: T.Le(hc, Nat.mul(5n, Nat.mul(m, 40n))), +bs: T.Le(hs, Nat.mul(5n, Nat.mul(m, 20n))), x: Th.Stall(3n, wk, cx, sx)) ->
    Be.Reason(owed, Nat.mul(m, w), Nat.add(Nat.mul(m, cx), hc), 1n+Nat.mul(m, 1237n), Nat.add(Nat.mul(m, sx), hs), 1n+Nat.mul(m, 697n)):
  match x:
    case Inl{y}:
      Inl{all_work(m, owed, w, A.le_trans(3n, wk, w, y, le), fit)}
    case Inr{Inl{y}}:
      Inr{Inl{low_line(m, cx, hc, 40n, 1037n, y, bc)}}
    case Inr{Inr{y}}:
      Inr{Inr{low_line(m, sx, hs, 20n, 597n, y, bs)}}

def stall_end(@P@) -> Th.Stall(3n, Th.works(z), Th.coal_x(z), Th.sand_x(z)):
  %@SA@ : Th.Stall(Th.three(M.ones(_), 1n, 1n), Th.works(z), Th.coal_x(z), Th.sand_x(z))
  %@SB@ : Th.Stall(Th.three(M.ones(Th.p_seen(Th.z_a(z))), M.ones(_), 1n), Th.works(z), Th.coal_x(z), Th.sand_x(z))
  %@SC@ : Th.Stall(Th.three(M.ones(Th.p_seen(Th.z_a(z))), M.ones(Th.p_seen(Th.z_b(z))), M.ones(_)), Th.works(z), Th.coal_x(z), Th.sand_x(z))
  @ST@

def reason_end(@P@, +fm: Da.Firm(f), +w: Nat, +le: T.Le(Th.works(z), w)) -> Be.Reason(Da.f_owed(f), Nat.mul(Da.f_m(f), w), coal_on(f, @D@), coal_top(f), sand_on(f, @D@), sand_top(f)):
  reason_go(Da.f_m(f), Da.f_owed(f), Th.works(z), w, Th.coal_x(z), Th.sand_x(z), hc, hs, le, fits_owed(Da.f_m(f), Da.f_owed(f), 40n, 1237n, Da.firm_coal(f, fm)), end_most_coal(@AR@), end_most_sand(@AR@), stall_end(@AR@))

# The dials.
def work_shown(@P@) -> T.Le(Th.works(z), counted(Da.f_t(f), x, z)):
  sum_up(@ABC@, @SHOWS@)

def work_nom(@PN@) -> T.Le(counted(Da.f_t(f), x, z), Th.works(z)):
  @NOM@

def work_paid(+x: Da.Past, +z: Th.Z, +hc: Nat, +hs: Nat) -> T.Le(Nat.add(Th.works(z), Da.x_h0(x)), Nat.add(Nat.mul(40n, Th.z_sold(z)), Da.x_h0(@D@))):
  %A.add_comm(Da.x_h0(x), Th.works(z)) : T.Le(_, Nat.add(Nat.mul(40n, Th.z_sold(z)), Da.x_h0(@D@)))
  paid(Nat.add(Da.x_h0(x), Th.works(z)), Nat.mul(40n, Th.z_sold(z)), @SUB@)
'''
eq=lambda q:'U32.is_eq(Th.p_prog(Th.z_%s(z)), T.pace(Da.f_t(f), Da.c_prog(Da.x_%s(x))))'%(q,q)
ABC=', '.join('Th.p_did(Th.z_%s(z))'%q for q in 'abc')+', '+', '.join('M.ones(%s)'%eq(q) for q in 'abc')
SH=', '.join('shows(Da.f_t(f), Th.p_did(Th.z_%s(z)), Da.c_prog(Da.x_%s(x)), Th.p_prog(Th.z_%s(z)), end_shift_%s(%s))'%(q,q,q,q,AR) for q in 'abc')
NM='sum_down(%s, %s)'%(ABC,', '.join('shows_by(Da.f_t(f), Th.p_did(Th.z_%s(z)), Da.c_prog(Da.x_%s(x)), Th.p_prog(Th.z_%s(z)), Da.c_left(Da.x_%s(x)), nom, Da.ready_craft(Da.f_t(f), Da.x_%s(x), Da.dawn_%s(f, x, dn)), end_shift_%s(%s))'%(q,q,q,q,q,q,q,AR) for q in 'abc'))
PN=P+', +dn: Da.Dawn(f, x), +nom: {M.Nominal{} == Da.f_t(f) : M.Timing}'
for a,b in [('@P@',P),('@D@',D),('@AR@',AR),('@RC@',RC),('@LC@',LC),('@RS@',RS),('@LS@',LS),('@SA@',seen('a')),('@SB@',seen('b')),('@SC@',seen('c')),('@ST@',F('stall')),('@ABC@',ABC),('@SHOWS@',SH),('@NOM@',NM),('@PN@',PN),('@SUB@',sub)]: o=o.replace(a,b)
o=o.replace('\ndef work_nom(','''
def shows_by(t: M.Timing, +did: Nat, +p0: U32, +p: U32, +r: Nat, +nom: {M.Nominal{} == t : M.Timing}, +c: Cr.Craft(t, r, p0), +x: Th.Shift(t, True{}, did, p0, p)) -> T.Le(M.ones(U32.is_eq(p, T.pace(t, p0))), did):
  match t:
    case M.Nominal{}:
      shows_nom(did, p0, p, r, c, x)
    case M.Float{}:
      Empty.absurd(T.Le(M.ones(U32.is_eq(p, T.pace(M.Float{}, p0))), did), A.true_false(Equal.cong(M.Timing, Bool, y => is_nom(y), M.Nominal{}, M.Float{}, nom)))

def work_nom(''').replace('\ndef shows_by(','''
def is_nom(t: M.Timing) -> Bool:
  match t:
    case M.Nominal{}:
      True{}
    case M.Float{}:
      False{}

def shows_by(''')
import sys
b=open('explore/three/gen/dusk_head.bend').read()
open('model/ThreeDusk.bend','w').write(b.rstrip()+'\n'+o)
