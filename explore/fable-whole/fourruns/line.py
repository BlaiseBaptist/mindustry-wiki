# Part 2b of model/FourRuns.bend: the schedule of one inlet line (coal: P = 40, sand: P = 20) and its events.
from linarith import lin, le
from belts import K

def common():
    return '''
# ---- The schedule of an inlet line ----

type Dl is Data:
  D0{}
  D1{d: Nat}
  D2{d: Nat, e: Nat}
  D3{d: Nat, e: Nat, f: Nat}

def yes_no(b: Bool, y: M.Yes(b), n: M.No(b)) -> Empty:
  match b:
    case True{}:
      A.false_true(Equal.sym(Bool, True{}, False{}, n))
    case False{}:
      A.false_true(y)

def pred_le(d: Nat) -> Le(A.pred(d), d):
  match d:
    case 0n:
      {==}
    case 1n+(+k):
      A.le_succ(k)

def le_succ_pred(d: Nat) -> Le(d, 1n+A.pred(d)):
  match d:
    case 0n:
      {==}
    case 1n+(+k):
      A.le_refl(1n+k)

def pred_step(e: Nat, h: Le(1n, e)) -> Le(1n+A.pred(e), e):
  match e:
    case 0n:
      Empty.absurd(Le(1n, 0n), M.clash(h))
    case 1n+(+k):
      A.le_refl(1n+k)

def mx_le.if(c: Bool, -a: Nat, -b: Nat, -r: Nat, ha: Le(a, r), hb: Le(b, r)) -> Le(pk(c, b, a), r):
  match c:
    case True{}:
      hb
    case False{}:
      ha

def mx_le(+a: Nat, +b: Nat, -r: Nat, ha: Le(a, r), hb: Le(b, r)) -> Le(mx(a, b), r):
  mx_le.if(Nat.is_le(a, b), a, b, r, ha, hb)

def mx_le3.if(c: Bool, -a: Nat, -b: Nat, -k: Nat, -j: Nat, -r: Nat, ha: Le(Nat.add(Nat.add(a, k), j), r), hb: Le(Nat.add(Nat.add(b, k), j), r)) ->
    Le(Nat.add(Nat.add(pk(c, b, a), k), j), r):
  match c:
    case True{}:
      hb
    case False{}:
      ha

def mx_le3(+a: Nat, +b: Nat, -k: Nat, -j: Nat, -r: Nat, ha: Le(Nat.add(Nat.add(a, k), j), r), hb: Le(Nat.add(Nat.add(b, k), j), r)) ->
    Le(Nat.add(Nat.add(mx(a, b), k), j), r):
  mx_le3.if(Nat.is_le(a, b), a, b, k, j, r, ha, hb)

# The lead item is not at the end after its move: it had at least one visit to go.
def not_end(d: Nat, +p1: U32, +ip1: T.Below(p1, M.one()), +e: M.No(U32.is_le(M.one(), p1)), +h: pos(A.pred(d), p1)) -> Le(1n+A.pred(d), d):
  match d:
    case 0n:
      Empty.absurd(Le(1n, 0n), yes_no(U32.is_le(M.one(), p1), pos_end(p1, ip1, h), e))
    case 1n+(+k):
      A.le_refl(1n+k)

# An inlet belt after its visit, x the stock of the smelter.
def moved(+x: Nat, b: Pos) -> Out:
  match b:
    case P0{}:
      Out{x, P0{}, M.one()}
    case P1{+p}:
      mv1(x, M.lead(p, speed(), M.one()))
    case P2{+p, +q}:
      mv2(x, M.lead(p, speed(), M.one()), q)
    case P3{+p, +q, +r}:
      mv3(x, M.lead(p, speed(), M.one()), q, r)

# What the entrance knows of the belt after a visit: lo is at or behind every item.
def LoF(b: Pos, dl: Dl, +lo: U32) -> Data:
  match b dl:
    case P0{} D0{}:
      T.Below(M.gap(), lo)
    case P1{+p} D1{+d}:
      M.Both(T.Below(lo, p), pos(d, lo))
    case P2{+p, +q} D2{+d, +e}:
      M.Both(T.Below(lo, p), M.Both(T.Below(lo, q), pos(e, lo)))
    case P3{+p, +q, +r} D3{+d, +e, +f}:
      M.Both(T.Below(lo, p), M.Both(T.Below(lo, q), M.Both(T.Below(lo, r), pos(f, lo))))
    case _ _:
      Empty
'''

def pack(xs):
    return xs[0] if len(xs) == 1 else '(%s, %s)' % (xs[0], pack(xs[1:]))

def both(xs):
    return xs[0] if len(xs) == 1 else 'M.Both(%s, %s)' % (xs[0], both(xs[1:]))

def line(P):
    S = str(P)
    AT = dict(dp='A.pred(d)', ep='A.pred(e)', fp='A.pred(f)',
              en='mx(A.pred(e), Nat.add(12n, A.pred(d)))',
              fn='mx(A.pred(f), Nat.add(12n, mx(A.pred(e), Nat.add(12n, A.pred(d)))))')
    def L(goal, hyps): return lin(goal.replace('P*', S + '*'), [(h.replace('P*', S + '*'), p) for h, p in hyps], AT)
    I = lambda j, d, vb='vb', x='x': 'I%s(c, %s, %sn, %s, vs, %s)' % (S, x, j, d, vb)
    F = lambda n, x='x': 'F%s(c, %s, %sn, tu)' % (S, x, n)
    LEAD = lambda p: 'M.lead(%s, speed(), M.one())' % p
    FOL = lambda q, a: 'M.follow(%s, %s, speed(), M.one())' % (q, a)
    IN = lambda p: 'T.Below(%s, M.one())' % p
    DP = 'A.pred(d)'; EN = AT['en']; FN = AT['fn']
    G1 = K('T.Below(M.gap(), M.one())')
    t = f'''
# ---- A line with period {S} ----

def I{S}(+c: Nat, +x: Nat, +j: Nat, +d: Nat, +vs: Nat, +vb: Nat) -> Data:
  {le('d + 80 + vb <= c + P*(x + j) + vs'.replace('P*', S + '*'))}

def F{S}(+c: Nat, +x: Nat, +n: Nat, +tu: Nat) -> Data:
  {le('109 + tu <= c + P*(x + n + 1)'.replace('P*', S + '*'))}

# c = cc + sigma, x the stock, vs and vb: the smelter and this belt were visited in this tick (0 or 1).
def Sch{S}(+c: Nat, +x: Nat, +vs: Nat, +vb: Nat, +tu: Nat, b: Pos, dl: Dl) -> Data:
  match b dl:
    case P0{{}} D0{{}}:
      {F(0)}
    case P1{{+p}} D1{{+d}}:
      {both([IN('p'), 'pos(d, p)', I(1, 'd'), F(1), 'Le(d, 53n)'])}
    case P2{{+p, +q}} D2{{+d, +e}}:
      {both([IN('p'), IN('q'), 'pos(d, p)', 'pos(e, q)', I(1, 'd'), I(2, 'e'), F(2), 'Le(d, e)', 'Le(12n, e)', 'Le(e, 53n)', 'Le(Nat.add(d, 12n), 53n)'])}
    case P3{{+p, +q, +r}} D3{{+d, +e, +f}}:
      {both([IN('p'), IN('q'), IN('r'), 'pos(d, p)', 'pos(e, q)', 'pos(f, r)', I(1, 'd'), I(2, 'e'), I(3, 'f'), F(3), 'Le(d, e)', 'Le(e, f)', 'Le(12n, e)', 'Le(12n, f)',
              'Le(f, 53n)', 'Le(Nat.add(e, 12n), 53n)', 'Le(Nat.add(d, 24n), 53n)'])}
    case _ _:
      Empty

# After the belt's visit: new deadlines for what is left on it.
def Res{S}(+c: Nat, +vs: Nat, +tu: Nat, o: Out) -> Data:
  match o:
    case Out{{+x, +b, +lo}}:
      Sigma<&2, &2, Dl, dl => M.Both(Sch{S}(c, x, vs, 1n, tu, b, dl), LoF(b, dl, lo))>

def core1_{S}.at(end: Bool, room: Bool, +c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p1: U32, +d: Nat,
  +ip1: {IN('p1')}, +pp1: pos({DP}, p1), +i1: {I(1, 'd', '0n')}, +ff: {F(1)}, +bd: Le(d, 53n),
  +e1: {{U32.is_le(M.one(), p1) == end : Bool}}, +e2: {{Nat.is_lt(x, 10n) == room : Bool}}) -> Res{S}(c, vs, tu, m1(end, room, x, p1)):
  match end:
    case False{{}}:
      (D1{{{DP}}}, ({pack(['ip1', 'pp1', L('dp + 80 + 1 <= c + P*(x + 1) + vs', [('d + 80 + 0 <= c + P*(x + 1) + vs', 'i1'), ('1 + dp <= d', 'not_end(d, p1, ip1, e1, pp1)')]),
          'ff', L('dp <= 53', [('d <= 53', 'bd'), ('dp <= d', 'pred_le(d)')])])}, (below_refl(p1), pp1)))
    case True{{}}:
      match room:
        case True{{}}:
          (D0{{}}, ({L('109 + tu <= c + P*(1 + x + 0 + 1)', [('109 + tu <= c + P*(x + 1 + 1)', 'ff')])}, {G1}))
        case False{{}}:
          (D1{{{DP}}}, ({pack(['ip1', 'pp1', L('dp + 80 + 1 <= c + P*(x + 1) + vs', [('10 <= x', 'A.le_of_lt_false(x, 10n, e2)'), ('dp <= 53', L('dp <= 53', [('d <= 53', 'bd'), ('dp <= d', 'pred_le(d)')]))]),
          'ff', L('dp <= 53', [('d <= 53', 'bd'), ('dp <= d', 'pred_le(d)')])])}, (below_refl(p1), pp1)))

def core1_{S}(+c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p: U32, +d: Nat,
  +ip: {IN('p')}, +pp: pos(d, p), +i1: {I(1, 'd', '0n')}, +ff: {F(1)}, +bd: Le(d, 53n)) -> Res{S}(c, vs, tu, mv1(x, {LEAD('p')})):
  core1_{S}.at(U32.is_le(M.one(), {LEAD('p')}), Nat.is_lt(x, 10n), c, x, vs, tu, {LEAD('p')}, d,
    in_belt({LEAD('p')}, M.lead_ok(p, speed(), M.one())), lead_far(p, {DP}, ip, pos_mono(d, 1n+{DP}, p, ip, le_succ_pred(d), pp)), i1, ff, bd, {{==}}, {{==}})
'''
    return t + line_more(S, AT, L, I, F, LEAD, FOL, IN, DP, EN, FN, G1)

def line_more(S, AT, L, I, F, LEAD, FOL, IN, DP, EN, FN, G1):
    from linarith import nat
    RHS = lambda j: nat(('c + P*(x + %d) + vs' % j).replace('P*', S + '*'), AT)
    Q = FOL('q', 'p1'); R = FOL('r', Q)
    i1_free = L('dp + 80 + 1 <= c + P*(x + 1) + vs', [('d + 80 + 0 <= c + P*(x + 1) + vs', 'i1'), ('1 + dp <= d', 'not_end(d, p1, ip1, e1, pp1)')])
    def i1_shut(bd): return L('dp + 80 + 1 <= c + P*(x + 1) + vs', [('10 <= x', 'A.le_of_lt_false(x, 10n, e2)'), ('dp <= 53', bd)])
    def lets2(bdtext):
        return f"""  +iQ = {{in_belt({Q}, M.follow_ok(q, p1, speed(), M.one())) : {IN(Q)}}}
  +pQ = {{follow_far(q, p1, e, {DP}, iq, ip1, pq, pp1, {L('dp <= 54', [(bdtext, 'bd'), ('dp <= d', 'pred_le(d)')])}) : pos({EN}, {Q})}}
  +le12 = {{le_mx_r(A.pred(e), Nat.add(12n, {DP})) : Le(Nat.add(12n, {DP}), {EN})}}
  +de1 = {{{L('dp <= en', [('12 + dp <= en', 'le12')])} : Le({DP}, {EN})}}
  +i2n = {{mx_le3(A.pred(e), Nat.add(12n, {DP}), 80n, 1n, {RHS(2)},
      {L('ep + 80 + 1 <= c + P*(x + 2) + vs', [('e + 80 + 0 <= c + P*(x + 2) + vs', 'i2'), ('1 + ep <= e', 'pred_step(e, %s)' % L('1 <= e', [('12 <= e', 'e12')]))])},
      {L('12 + dp + 80 + 1 <= c + P*(x + 2) + vs', [('dp + 80 + 1 <= c + P*(x + 1) + vs', 'i1n')])}) : {I(2, EN, '1n')}}}
"""
    t = f"""
def stay2_{S}(+c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p1: U32, +q: U32, +d: Nat, +e: Nat,
  +ip1: {IN('p1')}, +iq: {IN('q')}, +pp1: pos({DP}, p1), +pq: pos(e, q), +i1n: {I(1, DP, '1n')}, +i2: {I(2, 'e', '0n')}, +ff: {F(2)},
  +de: Le(d, e), +e12: Le(12n, e), +be: Le(e, 53n), +bd: Le(Nat.add(d, 12n), 53n)) -> Res{S}(c, vs, tu, stay2(x, p1, {Q})):
{lets2('d + 12 <= 53')}  (D2{{{DP}, {EN}}}, ({pack(['ip1', 'iQ', 'pp1', 'pQ', 'i1n', 'i2n', 'ff', 'de1', L('12 <= en', [('12 + dp <= en', 'le12')]),
      'mx_le(A.pred(e), Nat.add(12n, %s), 53n, %s, %s)' % (DP, L('ep <= 53', [('e <= 53', 'be'), ('ep <= e', 'pred_le(e)')]), L('12 + dp <= 53', [('d + 12 <= 53', 'bd'), ('dp <= d', 'pred_le(d)')])),
      L('dp + 12 <= 53', [('d + 12 <= 53', 'bd'), ('dp <= d', 'pred_le(d)')])])},
    {pack(['low_l(p1, %s)' % Q, 'low_r(p1, %s)' % Q, 'pos_low(%s, p1, %s, pos_mono(%s, %s, p1, ip1, de1, pp1), pQ)' % (EN, Q, DP, EN)])}))

def core2_{S}.at(end: Bool, room: Bool, +c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p1: U32, +q: U32, +d: Nat, +e: Nat,
  +ip1: {IN('p1')}, +iq: {IN('q')}, +pp1: pos({DP}, p1), +pq: pos(e, q), +i1: {I(1, 'd', '0n')}, +i2: {I(2, 'e', '0n')}, +ff: {F(2)},
  +de: Le(d, e), +e12: Le(12n, e), +be: Le(e, 53n), +bd: Le(Nat.add(d, 12n), 53n),
  +e1: {{U32.is_le(M.one(), p1) == end : Bool}}, +e2: {{Nat.is_lt(x, 10n) == room : Bool}}) -> Res{S}(c, vs, tu, m2(end, room, x, p1, q)):
  match end:
    case False{{}}:
      stay2_{S}(c, x, vs, tu, p1, q, d, e, ip1, iq, pp1, pq, {i1_free}, i2, ff, de, e12, be, bd)
    case True{{}}:
      match room:
        case True{{}}:
          core1_{S}(c, 1n+x, vs, tu, q, e, iq, pq, {L('e + 80 + 0 <= c + P*(1 + x + 1) + vs', [('e + 80 + 0 <= c + P*(x + 2) + vs', 'i2')])},
            {L('109 + tu <= c + P*(1 + x + 1 + 1)', [('109 + tu <= c + P*(x + 2 + 1)', 'ff')])}, be)
        case False{{}}:
          stay2_{S}(c, x, vs, tu, p1, q, d, e, ip1, iq, pp1, pq, {i1_shut(L('dp <= 53', [('d + 12 <= 53', 'bd'), ('dp <= d', 'pred_le(d)')]))}, i2, ff, de, e12, be, bd)

def core2_{S}(+c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p: U32, +q: U32, +d: Nat, +e: Nat,
  +ip: {IN('p')}, +iq: {IN('q')}, +pp: pos(d, p), +pq: pos(e, q), +i1: {I(1, 'd', '0n')}, +i2: {I(2, 'e', '0n')}, +ff: {F(2)},
  +de: Le(d, e), +e12: Le(12n, e), +be: Le(e, 53n), +bd: Le(Nat.add(d, 12n), 53n)) -> Res{S}(c, vs, tu, mv2(x, {LEAD('p')}, q)):
  core2_{S}.at(U32.is_le(M.one(), {LEAD('p')}), Nat.is_lt(x, 10n), c, x, vs, tu, {LEAD('p')}, q, d, e,
    in_belt({LEAD('p')}, M.lead_ok(p, speed(), M.one())), iq, lead_far(p, {DP}, ip, pos_mono(d, 1n+{DP}, p, ip, le_succ_pred(d), pp)), pq, i1, i2, ff, de, e12, be, bd, {{==}}, {{==}})

def stay3_{S}(+c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p1: U32, +q: U32, +r: U32, +d: Nat, +e: Nat, +f: Nat,
  +ip1: {IN('p1')}, +iq: {IN('q')}, +ir: {IN('r')}, +pp1: pos({DP}, p1), +pq: pos(e, q), +pr: pos(f, r),
  +i1n: {I(1, DP, '1n')}, +i2: {I(2, 'e', '0n')}, +i3: {I(3, 'f', '0n')}, +ff: {F(3)},
  +de: Le(d, e), +ef: Le(e, f), +e12: Le(12n, e), +f12: Le(12n, f), +bf: Le(f, 53n), +be: Le(Nat.add(e, 12n), 53n), +bd: Le(Nat.add(d, 24n), 53n)) ->
    Res{S}(c, vs, tu, stay3q(x, p1, {Q}, r)):
{lets2('d + 24 <= 53')}  +be1 = {{mx_add_le(A.pred(e), Nat.add(12n, {DP}), 12n, 53n, {L('ep + 12 <= 53', [('e + 12 <= 53', 'be'), ('ep <= e', 'pred_le(e)')])},
      {L('12 + dp + 12 <= 53', [('d + 24 <= 53', 'bd'), ('dp <= d', 'pred_le(d)')])}) : Le(Nat.add({EN}, 12n), 53n)}}
  +iR = {{in_belt({R}, M.follow_ok(r, {Q}, speed(), M.one())) : {IN(R)}}}
  +pR = {{follow_far(r, {Q}, f, {EN}, ir, iQ, pr, pQ, {L('en <= 54', [('en + 12 <= 53', 'be1')])}) : pos({FN}, {R})}}
  +lf12 = {{le_mx_r(A.pred(f), Nat.add(12n, {EN})) : Le(Nat.add(12n, {EN}), {FN})}}
  +ef1 = {{{L('en <= fn', [('12 + en <= fn', 'lf12')])} : Le({EN}, {FN})}}
  +i3n = {{mx_le3(A.pred(f), Nat.add(12n, {EN}), 80n, 1n, {RHS(3)},
      {L('fp + 80 + 1 <= c + P*(x + 3) + vs', [('f + 80 + 0 <= c + P*(x + 3) + vs', 'i3'), ('1 + fp <= f', 'pred_step(f, %s)' % L('1 <= f', [('12 <= f', 'f12')]))])},
      {L('12 + en + 80 + 1 <= c + P*(x + 3) + vs', [('en + 80 + 1 <= c + P*(x + 2) + vs', 'i2n')])}) : {I(3, FN, '1n')}}}
  +lo2 = {{M.lower(p1, {Q}) : U32}}
  (D3{{{DP}, {EN}, {FN}}}, ({pack(['ip1', 'iQ', 'iR', 'pp1', 'pQ', 'pR', 'i1n', 'i2n', 'i3n', 'ff', 'de1', 'ef1', L('12 <= en', [('12 + dp <= en', 'le12')]), L('12 <= fn', [('12 + en <= fn', 'lf12')]),
      'mx_le(A.pred(f), Nat.add(12n, %s), 53n, %s, %s)' % (EN, L('fp <= 53', [('f <= 53', 'bf'), ('fp <= f', 'pred_le(f)')]), L('12 + en <= 53', [('en + 12 <= 53', 'be1')])),
      'be1', L('dp + 24 <= 53', [('d + 24 <= 53', 'bd'), ('dp <= d', 'pred_le(d)')])])},
    {pack(['T.below_trans(M.lower(lo2, %s), lo2, p1, low_l(lo2, %s), low_l(p1, %s))' % (R, R, Q), 'T.below_trans(M.lower(lo2, %s), lo2, %s, low_l(lo2, %s), low_r(p1, %s))' % (R, Q, R, Q), 'low_r(lo2, %s)' % R,
      'pos_low(%s, lo2, %s, pos_low(%s, p1, %s, pos_mono(%s, %s, p1, ip1, %s, pp1), pos_mono(%s, %s, %s, iQ, ef1, pQ)), pR)' % (FN, R, FN, Q, DP, FN, L('dp <= fn', [('dp <= en', 'de1'), ('en <= fn', 'ef1')]), EN, FN, Q)])}))

def core3_{S}.at(end: Bool, room: Bool, +c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p1: U32, +q: U32, +r: U32, +d: Nat, +e: Nat, +f: Nat,
  +ip1: {IN('p1')}, +iq: {IN('q')}, +ir: {IN('r')}, +pp1: pos({DP}, p1), +pq: pos(e, q), +pr: pos(f, r),
  +i1: {I(1, 'd', '0n')}, +i2: {I(2, 'e', '0n')}, +i3: {I(3, 'f', '0n')}, +ff: {F(3)},
  +de: Le(d, e), +ef: Le(e, f), +e12: Le(12n, e), +f12: Le(12n, f), +bf: Le(f, 53n), +be: Le(Nat.add(e, 12n), 53n), +bd: Le(Nat.add(d, 24n), 53n),
  +e1: {{U32.is_le(M.one(), p1) == end : Bool}}, +e2: {{Nat.is_lt(x, 10n) == room : Bool}}) -> Res{S}(c, vs, tu, m3(end, room, x, p1, q, r)):
  match end:
    case False{{}}:
      stay3_{S}(c, x, vs, tu, p1, q, r, d, e, f, ip1, iq, ir, pp1, pq, pr, {i1_free}, i2, i3, ff, de, ef, e12, f12, bf, be, bd)
    case True{{}}:
      match room:
        case True{{}}:
          core2_{S}(c, 1n+x, vs, tu, q, r, e, f, iq, ir, pq, pr, {L('e + 80 + 0 <= c + P*(1 + x + 1) + vs', [('e + 80 + 0 <= c + P*(x + 2) + vs', 'i2')])},
            {L('f + 80 + 0 <= c + P*(1 + x + 2) + vs', [('f + 80 + 0 <= c + P*(x + 3) + vs', 'i3')])},
            {L('109 + tu <= c + P*(1 + x + 2 + 1)', [('109 + tu <= c + P*(x + 3 + 1)', 'ff')])}, ef, f12, bf, be)
        case False{{}}:
          stay3_{S}(c, x, vs, tu, p1, q, r, d, e, f, ip1, iq, ir, pp1, pq, pr, {i1_shut(L('dp <= 53', [('d + 24 <= 53', 'bd'), ('dp <= d', 'pred_le(d)')]))}, i2, i3, ff, de, ef, e12, f12, bf, be, bd)

def core3_{S}(+c: Nat, +x: Nat, +vs: Nat, +tu: Nat, +p: U32, +q: U32, +r: U32, +d: Nat, +e: Nat, +f: Nat,
  +ip: {IN('p')}, +iq: {IN('q')}, +ir: {IN('r')}, +pp: pos(d, p), +pq: pos(e, q), +pr: pos(f, r),
  +i1: {I(1, 'd', '0n')}, +i2: {I(2, 'e', '0n')}, +i3: {I(3, 'f', '0n')}, +ff: {F(3)},
  +de: Le(d, e), +ef: Le(e, f), +e12: Le(12n, e), +f12: Le(12n, f), +bf: Le(f, 53n), +be: Le(Nat.add(e, 12n), 53n), +bd: Le(Nat.add(d, 24n), 53n)) ->
    Res{S}(c, vs, tu, mv3(x, {LEAD('p')}, q, r)):
  core3_{S}.at(U32.is_le(M.one(), {LEAD('p')}), Nat.is_lt(x, 10n), c, x, vs, tu, {LEAD('p')}, q, r, d, e, f,
    in_belt({LEAD('p')}, M.lead_ok(p, speed(), M.one())), iq, ir, lead_far(p, {DP}, ip, pos_mono(d, 1n+{DP}, p, ip, le_succ_pred(d), pp)), pq, pr,
    i1, i2, i3, ff, de, ef, e12, f12, bf, be, bd, {{==}}, {{==}})
"""
    bpat = ['P0{}', 'P1{+p}', 'P2{+p, +q}', 'P3{+p, +q, +r}']
    bval = ['P0{}', 'P1{p}', 'P2{p, q}', 'P3{p, q, r}']
    dpat = ['D0{}', 'D1{+d}', 'D2{+d, +e}', 'D3{+d, +e, +f}']
    t += f"""
def visit_{S}(+c: Nat, +x: Nat, +vs: Nat, +tu: Nat, b: Pos, dl: Dl, +sch: Sch{S}(c, x, vs, 0n, tu, b, dl)) -> Res{S}(c, vs, tu, moved(x, b)):
  match b dl:
    case P0{{}} D0{{}}:
      (D0{{}}, (sch, {G1}))
    case P1{{+p}} D1{{+d}}:
{unpack('sch', F1, '      ')}
      core1_{S}(c, x, vs, tu, p, d, {', '.join(F1)})
    case P2{{+p, +q}} D2{{+d, +e}}:
{unpack('sch', F2, '      ')}
      core2_{S}(c, x, vs, tu, p, q, d, e, {', '.join(F2)})
    case P3{{+p, +q, +r}} D3{{+d, +e, +f}}:
{unpack('sch', F3, '      ')}
      core3_{S}(c, x, vs, tu, p, q, r, d, e, f, {', '.join(F3)})
"""
    for i in range(4):
        for j in range(4):
            if i != j:
                t += f"    case {bpat[i]} {dpat[j]}:\n      Empty.absurd(Res{S}(c, vs, tu, moved(x, {bval[i]})), sch)\n"
    return t

# The fields of a schedule, by the number of items.
F1 = ['ip', 'pp', 'i1', 'ff', 'bd']
F2 = ['ip', 'iq', 'pp', 'pq', 'i1', 'i2', 'ff', 'de', 'e12', 'be', 'bd']
F3 = ['ip', 'iq', 'ir', 'pp', 'pq', 'pr', 'i1', 'i2', 'i3', 'ff', 'de', 'ef', 'e12', 'f12', 'bf', 'be', 'bd']

def unpack(src, names, ind):
    out = []; cur = src
    for i, n in enumerate(names[:-1]):
        nxt = names[-1] if i == len(names) - 2 else 'r%d' % i
        out.append('%s(+%s, +%s) = %s' % (ind, n, nxt, cur)); cur = nxt
    return '\n'.join(out)
