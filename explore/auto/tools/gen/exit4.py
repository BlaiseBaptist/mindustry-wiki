exec(open('/tmp/gen/exit3.py').read())
TXn=lambda n:TX.replace("item, n,","item, %s,"%n)
LKD=lambda l,n:"Linked(%s, from, i, item, %s, r)"%(l,n)
o+=f'''
# ---- The other end ----

def Linked(+ys: +List<Sp.Spot>, +from: Nat, +i: Nat, +item: M.Item, +n: Nat, +r: Nat) -> Data:
  Sigma<&2, &2, Bool, +fr => Sigma<&2, &2, Nat, +n3 => Sigma<&2, &2, Bool, +odd => Sigma<&2, &2, Bool, +had => M.Both({GET("ys","from",LK)}, {LG("n","True{}","r")})>>>>

def Pulled(+i: Nat, +item: M.Item, +y: Maybe<&2, Sp.Spot>) -> Data:
  Sigma<&2, &2, Bool, +fr => Sigma<&2, &2, Nat, +n3 => Sigma<&2, &2, Bool, +odd => Sigma<&2, &2, Bool, +had => {{y == Some{{{LK}}} : Maybe<&2, Sp.Spot>}}>>>>

def pulled_go(+i: Nat, +item: M.Item, +fr: Bool, +it: M.Item, +n3: Nat, +odd: Bool, +had: Bool, +far: Nat, +a: {{it == item : M.Item}}, +b: {{far == i : Nat}}) -> Pulled(i, item, Some{{Sp.Link{{fr, it, n3, odd, had, far}}}}):
  (fr, (n3, (odd, (had, (%a : {{Some{{Sp.Link{{fr, it, n3, odd, had, far}}}} == Some{{Sp.Link{{fr, _, n3, odd, had, i}}}} : Maybe<&2, Sp.Spot>}}
    %b : {{Some{{Sp.Link{{fr, it, n3, odd, had, far}}}} == Some{{Sp.Link{{fr, it, n3, odd, had, _}}}} : Maybe<&2, Sp.Spot>}}
    {{==}})))))

def pulled(y: Maybe<&2, Sp.Spot>, +i: Nat, +item: M.Item, d: Sp.Pulls(i, item, y)) -> Pulled(i, item, y):
  match y:
    case Some{{Sp.Link{{+fr, +it, +n3, +odd, +had, +far}}}}:
      (a, b) = d
      pulled_go(i, item, fr, it, n3, odd, had, far, a, b)
    case None{{}}:
      Empty.absurd(Pulled(i, item, None{{}}), d)
'''
for nn,ff in [("Sp.Melt","a0, a1, a2, a3, a4, a5, a6, a7, a8"),("Sp.Head","a0, a1, a2, a3, a4"),("Sp.Drain","a0, a1, a2, a3, a4"),("Sp.Idle","a0"),("Sp.Tail","a0, a1, a2, a3, a4, a5"),("Sp.Rest","")]:
    pf=", ".join("+"+q for q in ff.split(", ")) if ff else ""
    o+="    case Some{%s{%s}}:\n      Empty.absurd(Pulled(i, item, Some{%s{%s}}), d)\n"%(nn,pf,nn,ff)
o+=f'''
def drawn_lag(+from: Nat, +fr: Bool, +item: M.Item, +n3: Nat, +odd: Bool, +had: Bool, +n: Nat, +r: Nat, +h: Nat, d: Sp.Drawn(from, fr, item, n3, odd, had, Some{{{TX}}})) -> {LG("n","True{}","r")}:
  (a, d1) = d
  (b, le) = d1
  le

def linked_go(+ys: +List<Sp.Spot>, +from: Nat, +i: Nat, +item: M.Item, +n: Nat, +r: Nat, +h: Nat, +gx: {GET("ys","i",TX)}, +ti: Sp.Ties(ys, ys, 0n), pu: Pulled(i, item, List.get(&2, Sp.Spot, ys, from))) -> {LKD("ys","n")}:
  (+fr, p1) = pu
  (+n3, p2) = p1
  (+odd, p3) = p2
  (+had, +gl) = p3
  (fr, (n3, (odd, (had, (gl, drawn_lag(from, fr, item, n3, odd, had, n, r, h,
    (%gx : Sp.Drawn(from, fr, item, n3, odd, had, _)
      Tz.tie_at(ys, from, {LK}, gl, ti))))))))

def linked(+bs: +List<Nat>, +ys: +List<Sp.Spot>, +from: Nat, +i: Nat, +item: M.Item, +n: Nat, +r: Nat, +h: Nat, +gx: {GET("ys","i",TX)}, +ou: Ta.Outlets(bs, ys, 0n, 0n)) -> {LKD("ys","n")}:
  +ti = {{M.snd(Ta.Owes(bs, ys, 0n, 0n), Sp.Ties(ys, ys, 0n), ou) : Sp.Ties(ys, ys, 0n)}}
  linked_go(ys, from, i, item, n, r, h, gx, ti, pulled(List.get(&2, Sp.Spot, ys, from), i, item, Tz.tie_at(ys, i, {TX}, gx, ti)))

# ---- Three ways out ----

def lag_gave(fr: Bool, had: Bool, odd: Bool, f: Bool) -> T.Le(Sp.lag(fr, had, odd, False{{}}, False{{}}), Sp.lag(fr, had, odd, f, True{{}})):
  match fr had odd f:
'''
for a in range(16):
    o+="    case %s:\n      {==}\n"%" ".join("True{}" if a>>j&1 else "False{}" for j in range(4))
o+=f'''
def lag_three(b: Bool, fr: Bool, had: Bool, odd: Bool, f: Bool) -> T.Le(Sp.lag_of(b, Sp.lag(fr, had, odd, f, False{{}})), 3n):
  match b fr had odd f:
    case True{{}} fr had odd f:
      {{==}}
'''
for a in range(16):
    o+="    case False{} %s:\n      {==}\n"%" ".join("True{}" if a>>j&1 else "False{}" for j in range(4))
CO="+e: S.Hall, +t: B.Tick, +z: Pu.Sizes, +v: Sc.Eve, +top: Nat, +n0: Nat, +xs: +List<Sp.Spot>, +w: B.Work, +i: Nat, +item: M.Item, +r: Nat, +h: Nat, +from: Nat, +tk: M.Item, +tu: Nat, +count: Nat, +hd: Bool"
CN="e, t, z, v, top, n0, xs, w, i, item, r, h, from, tk, tu, count, hd"
def CF(n): return (f"+fi: Sc.Firm(e, t, z), +so: M.Yes(Co.solid(item)), +bl: M.Yes(Pl.by_link(S.h_p(e), item)), +lk: M.Yes(Pl.link_ok(Pl.p_k(S.h_p(e)), item)), +gx: {GET('xs','i',TXn(n))}, +nt: T.Le({n}, 10n), +dp: T.Le(Nat.add(h, Nat.mul(r, Sp.r_owed({R}))), Nat.mul(5n, {qm})),\n"
  f"  +st: Pu.Stand(e, Some{{i}}, xs, w), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +fu: Pu.Fuel(n0, top, w), +lv: Sc.Level(e, B.warm_of(t), v, xs, w)")
CFN="fi, so, bl, lk, gx, nt, dp, st, ou, fu, lv"
LL="+fr: Bool, +n3: Nat, +odd: Bool, +had: Bool"
LLN="fr, n3, odd, had"
AFT="Sc.After(e, B.warm_of(t), v, n0, top, %s)"
def stk(k): return STK.replace("item), k,","item), %s,"%k)
def OUTk(k,w): return "B.settle(i, B.Moved{%s, %s})"%(stk(k),w)
ROW="Sp.r_m(S.h_r(e))"
o+=f'''
# It keeps what it has.
def exit_quiet({CO}, +n: Nat, {LL}, {CF("n")},
  +gl: {GET("xs","from",LK)}, +lg: {LG("n","False{}","r")}, +ne: M.No(Nat.is_eq(from, i))) -> {AFT%OUTk("n","w")}:
  +out = {{{OUTk("n","w")} : B.Work}}
  +cl = {{exit_closed(e, top, n0, xs, w, i, item, n, n, r, r, h, h, from, tk, tu, count, hd, gx, nt, A.le_refl(h), dp, st, fu, Fi.found(e, Some{{i}}, xs, w, i, {TX}, gx, st)) : Ph.Closed(e, xs, i, {TY1.replace("k,","n,")}, n0, top, w, out)}}
  exit_after(e, B.warm_of(t), v, top, n0, xs, w, i, item, n, n, r, r, h, h, from, {LLN}, out, gx, gl, ne, ou, lg, cl,
    exit_level(e, B.warm_of(t), v, xs, {SET("xs","i",TY1.replace("k,","n,"))}, w, out, item, h, h, so, bl, A.le_refl(h), flow_tail(xs, xs, i, item, True{{}}, n, n, r, r, h, h, from, {ROW}, so, gx, {{==}}), Inl{{{{==}}}},
      A.le_of_eq(Sl.sold_of(w), Sl.sold_of(out), Equal.sym(Nat, Sl.sold_of(out), Sl.sold_of(w), Ph.closed_sold(e, xs, i, {TY1.replace("k,","n,")}, n0, top, w, out, cl))), lv))

# Both ends are full, and so is every smelter.
def exit_raise({CO}, +n: Nat, {LL}, {CF("n")},
  +gl: {GET("xs","from",LK)}, +ne: M.No(Nat.is_eq(from, i)), +hn: T.Le(10n, n), +h3: T.Le(10n, n3), +fl: Fl.Full(xs, item), cu: Cut(h, Sp.r_owed({R}), {qm})) -> {AFT%OUTk("n","w")}:
  (+h2, c1) = cu
  (hh, c2) = c1
  (few, ei) = c2
  exit_raised({CN}, n, {LLN}, {CFN}, gl, ne, hn, h3, fl, h2, hh, few, ei)

def exit_none({CO}, +n: Nat, b: Bool, b3: Bool, {LL}, +is0: {{Nat.is_lt(n, 10n) == b : Bool}}, +is3: {{Nat.is_lt(n3, 10n) == b3 : Bool}}, {CF("n")},
  +gl: {GET("xs","from",LK)}, +lg: {LG("n","True{}","r")}, +ne: M.No(Nat.is_eq(from, i)), +rb: M.Yes(Pl.reaches_by(Pl.p_kinds(S.h_p(e)), 0n, ws, S.h_parts(e), i, item)), no: {{n == 0n : Nat}} | Mo.Nobody(ws, S.h_parts(e), B.cells_of(w), B.plain(i), item)) -> {AFT%OUTk("n","w")}:
  match b b3 no:
    case True{{}} b3 no:
      exit_quiet({CN}, n, {LLN}, {CFN}, gl, few_lag(n, Nat.is_lt(n3, 10n), {LLN.replace("n3, odd, had","had, odd")}, r, is0, lg), ne)
    case False{{}} True{{}} no:
      exit_quiet({CN}, n, {LLN}, {CFN}, gl, Ho.lag_open(Nat.is_lt(n3, 10n), Sp.lag(fr, had, odd, Sp.is_full(n), False{{}}), r, is3), ne)
    case False{{}} False{{}} Inl{{+n1}}:
      Empty.absurd({AFT%OUTk("n","w")}, A.true_false((%is0 : {{True{{}} == _ : Bool}}
        %Equal.sym(Nat, n, 0n, n1) : {{True{{}} == Nat.is_lt(_, 10n) : Bool}}
        {{==}})))
    case False{{}} False{{}} Inr{{+nb}}:
      exit_raise({CN}, n, {LLN}, {CFN}, gl, ne, A.le_of_lt_false(n, 10n, is0), A.le_of_lt_false(n3, 10n, is3), full_is(e, Some{{i}}, xs, w, i, item, ws, st, rb, nb),
        cut(Nat.is_le(Nat.add(h, Nat.mul(3n, Sp.r_owed({R}))), Nat.mul(5n, {qm})), h, Sp.r_owed({R}), {qm}, {{==}}, owed_few({ROW}, Pl.p_k(S.h_p(e)), Sp.worth(item), Sp.r_owed({R}), Sc.firm_owed(e, t, z, fi), link_few(Pl.p_k(S.h_p(e)), item, lk))))
'''
o=o.replace("def exit_none(","""def few_lag(+n: Nat, b: Bool, +fr: Bool, +had: Bool, +odd: Bool, +r: Nat, +is0: M.Yes(Nat.is_lt(n, 10n)), +h: T.Le(Sp.lag_of(b, Sp.lag(fr, had, odd, Sp.is_full(n), True{})), r)) -> T.Le(Sp.lag_of(b, Sp.lag(fr, had, odd, Sp.is_full(n), False{})), r):
  match b:
    case True{}:
      h
    case False{}:
      %Equal.sym(Bool, Nat.is_lt(n, 10n), True{}, is0) : T.Le(Sp.lag(fr, had, odd, Bool.not(_), False{}), r)
      A.le_trans(Sp.lag(fr, had, odd, False{}, False{}), Sp.lag(fr, had, odd, Sp.is_full(n), True{}), r, lag_gave(fr, had, odd, Sp.is_full(n)), h)

def exit_none(""",1).replace(f"+n: Nat, b: Bool, b3: Bool",f"+n: Nat, +ws: +List<B.Way>, b: Bool, b3: Bool")
T3=TY3
o=o.replace("# Both ends are full, and so is every smelter.\n",f'''def exit_raised({CO}, +n: Nat, {LL}, {CF("n")},
  +gl: {GET("xs","from",LK)}, +ne: M.No(Nat.is_eq(from, i)), +hn: T.Le(10n, n), +h3: T.Le(10n, n3), +fl: Fl.Full(xs, item), +h2: Nat, +hh: T.Le(h2, h), +few: T.Le(Nat.add(h2, Nat.mul(3n, Sp.r_owed({R}))), Nat.mul(5n, {qm})), ei: St.OneOf({{h2 == h : Nat}}, T.Le(Nat.mul(5n, {qm}), Nat.add(h2, Nat.mul(3n, Sp.r_owed({R})))))) -> {AFT%OUTk("n","w")}:
  +out = {{{OUTk("n","w")} : B.Work}}
  +zs = {{{SET("xs","i",T3)} : +List<Sp.Spot>}}
  +cl = {{exit_closed(e, top, n0, xs, w, i, item, n, n, r, 3n, h, h2, from, tk, tu, count, hd, gx, nt, hh, few, st, fu, Fi.found(e, Some{{i}}, xs, w, i, {TX}, gx, st)) : Ph.Closed(e, xs, i, {T3}, n0, top, w, out)}}
  exit_after(e, B.warm_of(t), v, top, n0, xs, w, i, item, n, n, r, 3n, h, h2, from, {LLN}, out, gx, gl, ne, ou, lag_three(Nat.is_lt(n3, 10n), fr, had, odd, Sp.is_full(n)), cl,
    exit_level(e, B.warm_of(t), v, xs, zs, w, out, item, h, h2, so, bl, hh, flow_tail(xs, xs, i, item, True{{}}, n, n, r, 3n, h, h2, from, {ROW}, so, gx, {{==}}),
      stuck_or(h2, h, Nat.mul(5n, {qm}), Nat.add(h2, Nat.mul(3n, Sp.r_owed({R}))), T.Le(Nat.add(Nat.mul({ROW}, Pl.brim(Pl.p_k(S.h_p(e)), item, True{{}})), Nat.mul({ROW}, Ta.sum(zs, Ta.Yet{{}}))), Ta.sum(zs, Ta.InLine{{item, {ROW}}})), ei,
        hg => stuck_full({ROW}, Pl.p_k(S.h_p(e)), Sp.r_owed({R}), zs, i, from, item, n, 3n, h2, {LLN}, Le.melts_are(e, t, z, None{{}}, zs, out, Ph.closed_stand(e, xs, i, {T3}, n0, top, w, out, cl), fi), Sc.firm_owed(e, t, z, fi), lk, ne, hn, h3, hg,
          Ta.get_set(xs, i, {TX}, {T3}, gx), Ho.far_gone(xs, i, from, {T3}, {LK}, Ho.turn_ne(from, i, ne), gl), full_set(xs, i, item, {T3}, Unit{{}}, fl))),
      A.le_of_eq(Sl.sold_of(w), Sl.sold_of(out), Equal.sym(Nat, Sl.sold_of(out), Sl.sold_of(w), Ph.closed_sold(e, xs, i, {T3}, n0, top, w, out, cl))), lv))

# Both ends are full, and so is every smelter.
''',1).replace("def exit_raised(",'''def stuck_or(+h2: Nat, +h: Nat, +a: Nat, +b: Nat, -C: Data, ei: St.OneOf({h2 == h : Nat}, T.Le(a, b)), f: T.Le(a, b) -> C) -> St.OneOf({h2 == h : Nat}, C):
  match ei:
    case Inl{x}:
      Inl{x}
    case Inr{x}:
      Inr{f(x)}

def exit_raised(''',1)
open(f,'w').write(o)
