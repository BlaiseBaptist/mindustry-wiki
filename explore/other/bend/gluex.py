#!/usr/bin/env python3
"""The sand half over the turn of a tick and at the start, model/FiveSandGlueNight.bend and FiveSandGlueTurn.bend: gluex.py night turn. From explore/other/bend."""
import sys
from gluew import *
import gluew
IMP.update(Ng='FiveSandGlueNight',Sg='FiveSandGlueSand',Sm='FiveSeam',Od='FiveOrder',Sd='FiveSandIn')
TV='dd p l o g h r r2 n c v x w k9 y2'.split()
QT='Nat.mul(p, 20n)'
TA=dict(np='Nat.mul(n, p)',cp='Nat.mul(c, p)',vp='Nat.mul(v, p)',xp='Nat.mul(x, p)',ddp='Nat.mul(dd, p)',wq='Nat.mul(w, %s)'%QT,kq='Nat.mul(k9, %s)'%QT,n2p='Nat.mul(n2, p)',c2p='Nat.mul(c2, p)',w2q='Nat.mul(w2, %s)'%QT,x2p='Nat.mul(x2, p)',q=QT)
E=lambda l:put(le(l),TA)
LOST='M.Both(%s, M.Both(T.Le(n, Nat.add(Nat.add(x, Nat.mul(20n, k9)), 120n)), T.Le(10n, y2)))'%E('5*q <= h')
KEPT=E('g + o <= h + kq')
COVER='St.OneOf(%s, %s)'%(KEPT,LOST)
FULL='St.OneOf(%s, T.Le(10n, y2))'%E('1 + h <= q')
RISE='St.OneOf(%s, %s)'%(E('r2 + o <= r + 5*p'),E('(l + o) + r2 <= 1116*p + ddp'))
FACTS=[('m1',E('1 <= p')),('ho',E('o <= 5*p')),('v5',E('5 <= v')),('b0',E('l + vp <= np + 5*p + ddp')),('b1',E('l <= xp + 25*p + ddp + g')),('b3',E('wq <= g')),('b5',E('g <= 5*q')),('b6',E('l + vp + r <= np + cp + 5*p + ddp')),
  ('h5',E('h <= 5*q')),('cov',COVER),('full',FULL),('hr',E('r2 <= 120*p')),('rise',RISE)]
TT=nats(TV)+', '+al('+%s: %s'%f for f in FACTS);TN=al(TV+[f[0] for f in FACTS])
def by_cmp(name,args,a,b,clash,names=TN,more=''):
    """a <= b, as the other case is a clash"""
    G='T.Le(%s, %s)'%(a,b)
    return ('def %s_by(%s, k: St.OneOf(%s, T.Le(Nat.add(1n, %s), %s))) -> %s:\n  match k:\n    case Inl{+k1}:\n      k1\n    case Inr{+k1}:\n      Empty.absurd(%s, M.clash(%s))\n\n'%(name,args,G,b,a,G,G,clash)
      +'def %s(%s) -> %s:\n  %s_by(%s, S.cmp(%s, %s))\n\n'%(name,args,G,name,names,a,b))
B=lambda n,m,pf:USE(n,{**TA,**m},pf)
SG2=lambda inner:'Sigma<&2, &2, Nat, %s>'%inner
def night():
    t=heads('A Bk C G H L M S St T','# The turn of a tick on plain numbers: the sand half with the lag and the sand that a new tick brings.\n').replace('gluez.py','gluex.py')
    t+='''# l: the lag, p parts a smelter-tick, o: what a tick asks for. g: parts of the sand due, h: the same after the tick's sand came, k9: the sand that came in.
# r, r2: the room of coal before and after. n, c, v, x, w: as in FiveSandGlueBook. y2: what the phase conveyor outside holds then.

# ---- Products ----

def twenties(+k: Nat, +p: Nat) -> {Nat.mul(Nat.mul(20n, k), p) == Nat.mul(k, Nat.mul(p, 20n)) : Nat}:
  %A.mul_comm(20n, p) : {Nat.mul(Nat.mul(20n, k), p) == Nat.mul(k, _) : Nat}
  %A.mul_assoc(k, 20n, p) : {Nat.mul(Nat.mul(20n, k), p) == _ : Nat}
  Equal.cong(Nat, Nat, s => Nat.mul(s, p), Nat.mul(20n, k), Nat.mul(k, 20n), A.mul_comm(20n, k))

def twenty_a(+k: Nat, +p: Nat) -> T.Le(Nat.mul(Nat.mul(20n, k), p), Nat.mul(k, Nat.mul(p, 20n))):
  A.le_of_eq(Nat.mul(Nat.mul(20n, k), p), Nat.mul(k, Nat.mul(p, 20n)), twenties(k, p))

def twenty_b(+k: Nat, +p: Nat) -> T.Le(Nat.mul(k, Nat.mul(p, 20n)), Nat.mul(Nat.mul(20n, k), p)):
  A.le_of_eq(Nat.mul(k, Nat.mul(p, 20n)), Nat.mul(Nat.mul(20n, k), p), Equal.sym(Nat, Nat.mul(Nat.mul(20n, k), p), Nat.mul(k, Nat.mul(p, 20n)), twenties(k, p)))

def one_a(+p: Nat) -> T.Le(Nat.mul(20n, p), Nat.mul(p, 20n)):
  A.le_of_eq(Nat.mul(20n, p), Nat.mul(p, 20n), A.mul_comm(20n, p))

def one_b(+p: Nat) -> T.Le(Nat.mul(p, 20n), Nat.mul(20n, p)):
  A.le_of_eq(Nat.mul(p, 20n), Nat.mul(20n, p), A.mul_comm(p, 20n))

'''
    # n2
    t+='# ---- The new n ----\n\n'+LA('fit_n',['l + vp <= np + 5*p + ddp','5*p <= vp','o <= 5*p'],['l + o <= np + (5*p + ddp)'])
    LO='Nat.add(l, o)';A0='Nat.add(Nat.mul(5n, p), Nat.mul(dd, p))'
    COVN=E('l + o <= n2p + (5*p + ddp)');STRN='St.OneOf(T.Le(n2, 0n), %s)'%E('1 + (n2p + (5*p + ddp)) <= (l + o) + p')
    V5='A.mul_le_mul_r(5n, v, p, v5)'
    t+='def new_n(%s) -> %s:\n  Bk.least_at(n, p, %s, %s, %s)\n\n'%(TT,SG2('+n2 => M.Both(T.Le(n2, n), M.Both(%s, %s))'%(COVN,STRN)),A0,LO,B('fit_n',{},['b0',V5,'ho']))
    # w2
    t+='# ---- The whole sands due ----\n\n'+LA('fit_w',['h <= 5*q','20*p <= q','1 <= p'],['1 + h <= 5*q + q'])+LA('less_w',['1 + (w2q + q) <= (1 + h) + q'],['w2q <= h'])
    W2A=E('w2q <= h');W2B=E('1 + h <= w2q + q')
    t+='def floor_a(+w2: Nat, +h: Nat, +q: Nat, k: St.OneOf(T.Le(w2, 0n), T.Le(Nat.add(1n, Nat.add(Nat.mul(w2, q), q)), Nat.add(Nat.add(1n, h), q)))) -> T.Le(Nat.mul(w2, q), h):\n  match k:\n    case Inl{+k1}:\n      A.le_trans(Nat.mul(w2, q), 0n, h, A.mul_le_mul_r(w2, 0n, q, k1), A.zero_le(h))\n    case Inr{+k1}:\n      less_w(Nat.mul(w2, q), q, h, k1)\n\n'
    FL=SG2('+w2 => M.Both(T.Le(w2, 5n), M.Both(%s, %s))'%(W2A,W2B))
    t+='def floor_in(+p: Nat, +h: Nat, +k: %s) -> %s:\n  (+w2, +k0) = k\n  (+k1, +k2) = k0\n  (+k3, +k4) = k2\n  (w2, (k1, (floor_a(w2, h, %s, k4), k3)))\n\n'%(SG2('+w2 => M.Both(T.Le(w2, 5n), M.Both(%s, St.OneOf(T.Le(w2, 0n), %s)))'%(W2B,E('1 + (w2q + q) <= (1 + h) + q'))),FL,QT)
    t+='def floor(+p: Nat, +h: Nat, +m1: T.Le(1n, p), +h5: %s) -> %s:\n  floor_in(p, h, Bk.least_at(5n, %s, %s, Nat.add(1n, h), fit_w(h, %s, p, h5, one_a(p), m1)))\n\n'%(E('h <= 5*q'),FL,QT,QT,QT)
    WT=', +w2: Nat, +wa: %s, +wb: %s'%(W2A,W2B);WN=', w2, wa, wb'
    NT=', +n2: Nat, +nn: T.Le(n2, n), +nc: %s, +ns: %s'%(COVN,STRN);NN=', n2, nn, nc, ns'
    t+=LA('w_kept',['wq <= g','g + o <= h + kq','1 + h <= w2q + q','(kq + w2q) + q <= wq'],['1 <= 0'])
    t+=LA('w_lost',['wq <= g','g <= 5*q','5*q + q <= wq','20*p <= q','1 <= p'],['1 <= 0'])
    t+=LA('w_five',['5*q <= h','1 + h <= w2q + q','w2q + q <= 5*q'],['1 <= 0'])
    t+=LA('push_1',['1 + (k + w2) <= w'],['(k + w2) + 1 <= w'])+LA('push_2',['1 + w2 <= 5'],['w2 + 1 <= 5'])+LA('push_3',['1 + 5 <= w'],['5 + 1 <= w'])+LA('push_4',['w <= 5','5 <= w2'],['w <= k + w2'])
    s1='Nat.add(k9, w2)'
    RF='A.le_refl(%s)'%s1
    LEM=lambda a,b:'join_q(k9, w2, w, %s, push_1(k9, w2, w, k1))'%QT
    t+=LA('joined',['sq + jq <= wq','kq + w2q <= sq','q <= jq'],['(kq + w2q) + q <= wq'])+LA('plus_00',['q <= q'],['q <= q + 0'])
    t+='def join_q(+a: Nat, +b: Nat, +w: Nat, +q: Nat, +h: T.Le(Nat.add(Nat.add(a, b), 1n), w)) -> T.Le(Nat.add(Nat.add(Nat.mul(a, q), Nat.mul(b, q)), q), Nat.mul(w, q)):\n  joined(Nat.mul(Nat.add(a, b), q), Nat.mul(1n, q), Nat.mul(w, q), Nat.mul(a, q), Nat.mul(b, q), q, Bk.mul21(Nat.add(a, b), 1n, w, q, h), Bk.mul21(a, b, Nat.add(a, b), q, A.le_refl(Nat.add(a, b))), plus_00(q, A.le_refl(q)))\n\n'
    t+=LA('add_1',['aq + jq <= bq','q <= jq'],['aq + q <= bq'])
    t+='def one_q(+a: Nat, +b: Nat, +q: Nat, +h: T.Le(Nat.add(a, 1n), b)) -> T.Le(Nat.add(Nat.mul(a, q), q), Nat.mul(b, q)):\n  add_1(Nat.mul(a, q), Nat.mul(1n, q), Nat.mul(b, q), q, Bk.mul21(a, 1n, b, q, h), plus_00(q, A.le_refl(q)))\n\n'
    t+=by_cmp('five_w',TT+WT+', +lo: %s'%E('5*q <= h'),'5n','w2',B('w_five',{},['lo','wb','one_q(w2, 5n, %s, push_2(w2, k1))'%QT]),TN+WN+', lo')
    t+=by_cmp('w_top',TT,'w','5n',B('w_lost',{},['b3','b5','one_q(5n, w, %s, push_3(w, k1))'%QT,'one_a(p)','m1']))
    t+=by_cmp('w_on_kept',TT+WT+', +ke: %s'%KEPT,'w','Nat.add(k9, w2)',B('w_kept',{},['b3','ke','wb',LEM(0,0)]),TN+WN+', ke')
    P1=LOST[LOST.index('(')+1:]
    LA_,LB_=E('5*q <= h'),LOST[len('M.Both(')+len(E('5*q <= h'))+2:-1]
    LN_='T.Le(n, Nat.add(Nat.add(x, Nat.mul(20n, k9)), 120n))';LC_='T.Le(10n, y2)'
    L1='M.fst(%s, %s, k1)'%(LA_,LB_);L23='M.snd(%s, %s, k1)'%(LA_,LB_);L2='M.fst(%s, %s, %s)'%(LN_,LC_,L23);L3='M.snd(%s, %s, %s)'%(LN_,LC_,L23)
    def cases(name,extra,exn,goal,k,l):
        return 'def %s_in(%s%s, k: %s) -> %s:\n  match k:\n    case Inl{+k1}:\n      %s\n    case Inr{+k1}:\n      %s\n\ndef %s(%s%s) -> %s:\n  %s_in(%s%s, cov)\n\n'%(name,TT,extra,COVER,goal,k,l,name,TT,extra,goal,name,TN,exn)
    t+=cases('w_on',WT,WN,'T.Le(w, Nat.add(k9, w2))','w_on_kept(%s%s, k1)'%(TN,WN),'push_4(w, w2, k9, w_top(%s), five_w(%s%s, %s))'%(TN,TN,WN,L1))
    # y2 = 0
    t+='# If nothing is outside, no whole sand is due.\n'+LA('none_due',['w2q <= h','1 + h <= q','q <= w2q'],['1 <= 0'])+LA('no_ten',['10 <= y2','y2 <= 0'],['1 <= 0'])+LA('times_1',['jq <= wq','q <= jq'],['q <= wq'])+LA('up_1',['1 + 0 <= w2'],['1 <= w2'])
    t+='def none_by(%s%s, +su: %s, k: St.OneOf(T.Le(w2, 0n), T.Le(Nat.add(1n, 0n), w2))) -> T.Le(w2, 0n):\n  match k:\n    case Inl{+k1}:\n      k1\n    case Inr{+k1}:\n      Empty.absurd(T.Le(w2, 0n), M.clash(%s))\n\n'%(TT,WT,E('1 + h <= q'),B('none_due',{},['wa','su','times_1(Nat.mul(1n, %s), Nat.mul(w2, %s), %s, A.mul_le_mul_r(1n, w2, %s, k1), plus_00(%s, A.le_refl(%s)))'%((QT,)*6)]))
    t+='def none_in(%s%s, +zero: T.Le(y2, 0n), k: %s) -> T.Le(w2, 0n):\n  match k:\n    case Inl{+k1}:\n      none_by(%s%s, k1, S.cmp(w2, 0n))\n    case Inr{+k1}:\n      Empty.absurd(T.Le(w2, 0n), M.clash(no_ten(y2, k1, zero)))\n\n'%(TT,WT,FULL,TN,WN)
    t+='def none(%s%s, +zero: T.Le(y2, 0n)) -> T.Le(w2, 0n):\n  none_in(%s%s, zero, full)\n\n'%(TT,WT,TN,WN)
    # count
    t+='# ---- The count and the second line of the books ----\n\n'
    X1='Nat.add(x, Nat.mul(20n, k9))';X2='Nat.add(%s, Nat.mul(20n, w2))'%X1;CNT='Nat.add(%s, 40n)'%X2
    ca=dict(x1p='Nat.mul(%s, p)'%X1,x2p='Nat.mul(%s, p)'%X2,k20='Nat.mul(Nat.mul(20n, k9), p)',w20='Nat.mul(Nat.mul(20n, w2), p)',d='Nat.mul(20n, p)')
    t+=LA('count_no',['1 + (n2p + (5*p + ddp)) <= (l + o) + p','l <= xp + 25*p + ddp + g','g + o <= h + kq','1 + h <= w2q + q','q <= 20*p','x2p + 41*p <= n2p','x1p + w20 <= x2p','xp + k20 <= x1p','kq <= k20','w2q <= w20'],['1 <= 0'])+LA('push_41',['1 + (s + 40) <= n2'],['s + 41 <= n2'])
    clash=B('count_no',ca,['st','b1','ke','wb','one_b(p)','Bk.mul21(%s, 41n, n2, p, push_41(%s, n2, k1))'%(X2,X2),'Bk.mul21(%s, Nat.mul(20n, w2), %s, p, A.le_refl(%s))'%(X1,X2,X2),'Bk.mul21(x, Nat.mul(20n, k9), %s, p, A.le_refl(%s))'%(X1,X1),'twenty_b(k9, p)','twenty_b(w2, p)'])
    t+=by_cmp('count_kept',TT+WT+', +n2: Nat, +st: %s, +ke: %s'%(E('1 + (n2p + (5*p + ddp)) <= (l + o) + p'),KEPT),'n2',CNT,clash,TN+WN+', n2, st, ke')
    t+='def count_st(%s%s, +n2: Nat, +ke: %s, k: %s) -> T.Le(n2, %s):\n  match k:\n    case Inl{+k1}:\n      A.le_trans(n2, 0n, %s, k1, A.zero_le(%s))\n    case Inr{+k1}:\n      count_kept(%s%s, n2, k1, ke)\n\n'%(TT,WT,KEPT,STRN,CNT,CNT,CNT,TN,WN)
    t+=LA('fifteen',['10 <= y2','5 <= w2'],['15 <= y2 + w2'])
    t+=cases('count',WT+NT,WN+NN,'St.OneOf(T.Le(15n, Nat.add(y2, w2)), T.Le(n2, %s))'%CNT,'Inr{count_st(%s%s, n2, k1, ns)}'%(TN,WN),'Inl{fifteen(y2, w2, %s, five_w(%s%s, %s))}'%(L3,TN,WN,L1))
    G1=E('l + o <= x2p + 25*p + ddp + h')
    t+=LA('due_kept',['l <= xp + 25*p + ddp + g','g + o <= h + kq','xp + k20 <= x1p','kq <= k20'],['l + o <= x1p + 25*p + ddp + h'])
    t+=LA('due_lost',['l + o <= n2p + (5*p + ddp)','n2p <= x1p + 120*p','5*q <= h','20*p <= q'],['l + o <= x1p + 25*p + ddp + h'])
    GD=put(le('l + o <= x1p + 25*p + ddp + h'),{**TA,**ca})
    t+=cases('due',NT,NN,GD,B('due_kept',ca,['b1','k1','Bk.mul21(x, Nat.mul(20n, k9), %s, p, A.le_refl(%s))'%(X1,X1),'twenty_b(k9, p)']),
      B('due_lost',ca,['nc','Bk.mul12(n2, %s, 120n, p, A.le_trans(n2, n, Nat.add(%s, 120n), nn, %s))'%(X1,X1,L2),L1,'one_a(p)']))
    # c2
    t+='# ---- The new room ----\n\n'
    GR='Nat.add(Nat.add(l, o), r2)';A2='Nat.add(Nat.mul(n2, p), %s)'%A0
    COVC=E('(l + o) + r2 <= c2p + (n2p + (5*p + ddp))')
    t+=LA('fit_c',['l + o <= n2p + (5*p + ddp)','r2 <= 120*p'],['(l + o) + r2 <= 120*p + (n2p + (5*p + ddp))'])
    STRC=E('1 + (c2p + (n2p + (5*p + ddp))) <= ((l + o) + r2) + p')
    MAY='St.OneOf(T.Le(Nat.add(n2, c2), Nat.add(n, c)), T.Le(Nat.add(n2, c2), 1116n))'
    CR=SG2('+c2 => M.Both(T.Le(c2, 120n), M.Both(%s, %s))'%(COVC,MAY))
    CT=NT+', +c2: Nat, +st: %s'%STRC;CN=NN+', c2, st'
    ma={'s2p':'Nat.mul(Nat.add(n2, c2), p)','sp':'Nat.mul(Nat.add(n, c), p)'}
    t+=LA('room_no',['1 + (c2p + (n2p + (5*p + ddp))) <= ((l + o) + r2) + p','l + vp + r <= np + cp + 5*p + ddp','5*p <= vp','r2 + o <= r + 5*p','s1p + p <= s2p','np + cp <= s1p','s2p <= n2p + c2p'],['1 <= 0'])+LA('push_s',['1 + a <= b'],['a + 1 <= b'])
    t+='def split_mul(+a: Nat, +b: Nat, +p: Nat) -> T.Le(Nat.mul(Nat.add(a, b), p), Nat.add(Nat.mul(a, p), Nat.mul(b, p))):\n  Bk.mul12(Nat.add(a, b), a, b, p, A.le_refl(Nat.add(a, b)))\n\n'
    SN,SC='Nat.add(n, c)','Nat.add(n2, c2)'
    t+=by_cmp('room_kept',TT+CT+', +up: %s'%E('r2 + o <= r + 5*p'),SC,SN,B('room_no',dict(s1p='Nat.mul(%s, p)'%SN,s2p='Nat.mul(%s, p)'%SC),['st','b6',V5,'up','one_q(%s, %s, p, push_s(%s, %s, k1))'%(SN,SC,SN,SC),'Bk.mul21(n, c, %s, p, A.le_refl(%s))'%(SN,SN),'split_mul(n2, c2, p)']),TN+CN+', up')
    t+=LA('room_low_no',['1 + (c2p + (n2p + (5*p + ddp))) <= ((l + o) + r2) + p','(l + o) + r2 <= 1116*p + ddp','1112*p <= n2p + c2p'],['1 <= 0'])
    t+=by_cmp('room_less',TT+CT+', +up: %s'%E('(l + o) + r2 <= 1116*p + ddp'),SC,'1116n',B('room_low_no',{},['st','up','Bk.mul12(1112n, n2, c2, p, A.le_trans(1112n, 1117n, %s, {==}, k1))'%SC]),TN+CN+', up')
    t+=LA('n_low_no',['1 + (n2p + (5*p + ddp)) <= (l + o) + p','(l + o) + r2 <= 1116*p + ddp','1112*p <= n2p'],['1 <= 0'])
    t+=by_cmp('n_low',TT+', +n2: Nat, +st: %s, +up: %s'%(E('1 + (n2p + (5*p + ddp)) <= (l + o) + p'),E('(l + o) + r2 <= 1116*p + ddp')),'n2','1116n',B('n_low_no',{},['st','up','A.mul_le_mul_r(1112n, n2, p, A.le_trans(1112n, 1117n, n2, {==}, k1))']),TN+', n2, st, up')
    t+='def n_less(%s, +n2: Nat, +up: %s, k: %s) -> T.Le(n2, 1116n):\n  match k:\n    case Inl{+k1}:\n      A.le_trans(n2, 0n, 1116n, k1, {==})\n    case Inr{+k1}:\n      n_low(%s, n2, k1, up)\n\n'%(TT,E('(l + o) + r2 <= 1116*p + ddp'),STRN,TN)
    t+=LA('none_a',['n2 <= n','c2 <= 0'],['n2 + c2 <= n + c'])+LA('none_b',['n2 <= 1116','c2 <= 0'],['n2 + c2 <= 1116'])
    t+='def may_be(%s%s, +c2: Nat, up: %s, k: St.OneOf(T.Le(c2, 0n), %s)) -> %s:\n  match up k:\n    case Inl{+u1} Inl{+k1}:\n      Inl{none_a(n2, n, c2, c, nn, k1)}\n    case Inl{+u1} Inr{+k1}:\n      Inl{room_kept(%s%s, c2, k1, u1)}\n    case Inr{+u1} Inl{+k1}:\n      Inr{none_b(n2, c2, n_less(%s, n2, u1, ns), k1)}\n    case Inr{+u1} Inr{+k1}:\n      Inr{room_less(%s%s, c2, k1, u1)}\n\n'%(TT,NT,RISE,STRC,MAY,TN,NN,TN,TN,NN)
    t+='def new_c_in(%s%s, +k: %s) -> %s:\n  (+c2, +k0) = k\n  (+k1, +k2) = k0\n  (+k3, +k4) = k2\n  (c2, (k1, (k3, may_be(%s%s, c2, rise, k4))))\n\n'%(TT,NT,SG2('+c2 => M.Both(T.Le(c2, 120n), M.Both(%s, St.OneOf(T.Le(c2, 0n), %s)))'%(COVC,STRC)),CR,TN,NN)
    t+='def new_c(%s%s) -> %s:\n  new_c_in(%s%s, Bk.least_at(120n, p, %s, %s, %s))\n\n'%(TT,NT,CR,TN,NN,A2,GR,B('fit_c',{},['nc','hr']))
    # the new books
    t+='# ---- The new books ----\n\n'
    X2V='x2'
    t+=LA('open_a',['l + o <= n2p + (5*p + ddp)'],['(l + o) + 0 <= n2p + 5*p + ddp'])+LA('open_b',['1 + (n2p + (5*p + ddp)) <= (l + o) + p'],['1 + n2p + 5*p + ddp <= (l + o) + 0 + p'])+LA('open_c',['(l + o) + r2 <= c2p + (n2p + (5*p + ddp))'],['(l + o) + 0 + r2 <= n2p + c2p + 5*p + ddp'])
    t+=LA('open_d',['l + o <= x1p + 25*p + ddp + h','x1p <= x2p'],['l + o <= x2p + 25*p + ddp + h'])
    t+='def open_e(+dd: Nat, +p: Nat, +l: Nat, +o: Nat, +n2: Nat, k: %s) -> %s:\n  match k:\n    case Inl{+k1}:\n      Inl{k1}\n    case Inr{+k1}:\n      Inr{%s}\n\n'%(STRN,'St.OneOf(T.Le(n2, 0n), %s)'%E('1 + n2p + 5*p + ddp <= (l + o) + 0 + p'),B('open_b',{},['k1']))
    bk=lambda x2,w='w2',y='':'Bk.BookOn(dd, p, Nat.add(l, o), h, r2, n2, c2, 0n, %s, w2)'%x2
    t+='def new_book(%s%s%s, +c2: Nat, +cc: %s, +x2: Nat, +xx: T.Le(%s, x2)) -> %s:\n  (%s, (%s, (open_e(dd, p, l, o, n2, ns), (wa, (wb, (h5, %s))))))\n\n'%(TT,WT,NT,COVC,X1,bk('x2'),B('open_a',{},['nc']),B('open_d',{'x1p':ca['x1p']},['due(%s%s)'%(TN,NN),'A.mul_le_mul_r(%s, x2, p, xx)'%X1]),B('open_c',{},['cc']))
    # ---- Held
    t+='# ---- The invariant with the new numbers ----\n\n'
    hs=nats(ARG);inv=lambda m={}:'S.Inv(%s)'%al(nat({**{x:Y('s'+x,'f'+x,'v'+x) for x in W},**{v:v for v in 'n c x6 x8 u6 u8 q k p z t'.split()},**m}[v]) for v in NUM)
    HD=lambda m={}:'H.Held(%s)'%al(m.get(v,v) for v in ARG)
    yv={x:Y('s'+x,'f'+x,'v'+x) for x in W}
    main=lambda n,c:['%s + %s <= 1225'%(n,c),'%s + %s + x6 <= 1165 + %s'%(n,c,yv['a']),'%s + %s + x8 <= 1165 + %s'%(n,c,yv['r']),'%s + %s + x6 + x8 <= 1105 + %s + %s'%(n,c,yv['a'],yv['r'])]
    hy=main('n','c')+['n2 + c2 <= n + c']
    t+='def swap_main(%s, +n2: Nat, +c2: Nat, %s) -> %s:\n  %s\n\n'%(hs,al('+m%d: %s'%(i,le(l)) for i,l in enumerate(hy)),conj([le(l) for l in main('n2','c2')]),prove_lines(main('n2','c2'),{l:'m%d'%i for i,l in enumerate(hy)}))
    t+='def swap_inv(%s, +n2: Nat, +c2: Nat, +i0: %s, +i1: %s, +le: T.Le(Nat.add(n2, c2), Nat.add(n, c))) -> %s:\n  (+main, +i2) = i0\n  (+m0, +t0) = main\n  (+m1, +t1) = t0\n  (+m2, +m3) = t1\n  (swap_main(%s, n2, c2, m0, m1, m2, m3, le), M.snd(%s, %s, i1))\n\n'%(hs,inv(),inv({'n':'n2'}),inv({'n':'n2','c':'c2'}),al(ARG),'S.Main(%s)'%inv({'n':'n2'})[6:-1],'@REST')
    N2=inv({'n':'n2'})[6:-1]
    t=t.replace('@REST','M.Both(S.Small(%s), M.Both(S.Count(%s), M.Both(S.Arm(%s), S.Mode(%s))))'%((N2,)*4))
    t+='def rests5(%s, +held: %s) -> M.Both(T.Le(u6, 5n), T.Le(u8, 5n)):\n  (+inv, +bh) = held\n  (+bins, +tl) = bh\n  (+h0, +tl0) = tl\n  tl0\n\n'%(hs,HD())
    t+='def invs(%s, +held: %s) -> %s:\n  (+inv, +bh) = held\n  inv\n\n'%(hs,HD(),inv())
    t+='def swap_held(%s, +n2: Nat, +c2: Nat, +i0: %s, +held: %s, +le: T.Le(Nat.add(n2, c2), Nat.add(n, c)), +hc: T.Le(c2, 120n)) -> %s:\n  (+inv, +bh) = held\n  (+bins, +tl) = bh\n  (+h0, +tl0) = tl\n  (swap_inv(%s, n2, c2, i0, inv, le), (bins, (hc, tl0)))\n\n'%(hs,inv(),HD({'n':'n2'}),HD({'n':'n2','c':'c2'}),al(ARG))
    t+='# The next n, and the clocks of rest run on.\ndef calm_n(%s, +n2: Nat, +held: %s, +nn: T.Le(n2, n), +uu: M.Both(T.Le(u6, 5n), T.Le(u8, 5n))) -> %s:\n  (+hu, +hv) = uu\n  H.calm(%s, n2, c, x6, x8, C.run_on(u6), C.run_on(u8), held, nn, A.le_refl(c), A.le_refl(x6), A.le_refl(x8), U.run_up(u6), U.run_up(u8), U.run_top(u6, hu), U.run_top(u8, hv))\n\n'%(hs,HD(),HD({'n':'n2','u6':'C.run_on(u6)','u8':'C.run_on(u8)'}),al(ARG))
    H2={'n':'n2','c':'c2','u6':'C.run_on(u6)','u8':'C.run_on(u8)'}
    t+='def calm_same(%s, +held: %s) -> %s:\n  held\n\n'%(hs,HD(),HD())
    AR2=al({'n':'n2','u6':'C.run_on(u6)','u8':'C.run_on(u8)'}.get(v,v) for v in ARG);ARU=al({'u6':'C.run_on(u6)','u8':'C.run_on(u8)'}.get(v,v) for v in ARG)
    t+='def with_new(%s, +n2: Nat, +c2: Nat, +held: %s, +nn: T.Le(n2, n), +hc: T.Le(c2, 120n), may: %s) -> %s:\n  match may:\n    case Inl{+k1}:\n      swap_held(%s, n2, c2, invs(%s, calm_n(%s, n, held, A.le_refl(n), rests5(%s, held))), calm_n(%s, n2, held, nn, rests5(%s, held)), k1, hc)\n    case Inr{+k1}:\n      R.low_held(%s, c2, calm_n(%s, n2, held, nn, rests5(%s, held)), k1, hc)\n\n'%(hs,HD(),MAY,HD(H2),ARU,ARU,al(ARG),al(ARG),al(ARG),al(ARG),AR2,al(ARG),al(ARG))
    t=t.replace('import ./FiveSandGlueHeld.bend as H\n','import ./FiveSandGlueHeld.bend as H\nimport ./FiveSandGlueLift.bend as U\nimport ./FiveSandGlueRoom.bend as R\n')
    # everything about the numbers
    t+='# ---- All new numbers ----\n\n'
    WW='T.Le(w, Nat.add(k9, w2))';OUTS='St.OneOf(T.Le(1n, y2), T.Le(w2, 0n))';CNO='St.OneOf(T.Le(15n, Nat.add(y2, w2)), T.Le(n2, %s))'%CNT
    t+='def Nums(%s) -> Data:\n  %s\n\n'%(nats('dd p l o h r2 n c x w k9 y2 x2 n2 c2 w2'.split()),conj(['T.Le(n2, n)','T.Le(c2, 120n)',MAY,WW,OUTS,CNO,bk('x2')]))
    NUA=lambda a='n2',b='c2',d='w2':'Nums(dd, p, l, o, h, r2, n, c, x, w, k9, y2, x2, %s, %s, %s)'%(a,b,d)
    XT=', +x2: Nat, +xx: T.Le(%s, x2)'%X1;XN=', x2, xx'
    t+='def out_or(%s%s, k: St.OneOf(T.Le(y2, 0n), T.Le(Nat.add(1n, 0n), y2))) -> %s:\n  match k:\n    case Inl{+k1}:\n      Inr{none(%s%s, k1)}\n    case Inr{+k1}:\n      Inl{k1}\n\n'%(TT,WT,OUTS,TN,WN)
    S3='Sigma<&2, &2, Nat, +n2 => Sigma<&2, &2, Nat, +c2 => Sigma<&2, &2, Nat, +w2 => %s>>>'%NUA()
    t+='def nums_3(%s%s%s%s, +k: %s) -> %s:\n  (+c2, +k0) = k\n  (+k1, +k2) = k0\n  (+k3, +k4) = k2\n  (n2, (c2, (w2, (nn, (k1, (k4, (w_on(%s%s), (out_or(%s%s, S.cmp(y2, 0n)), (count(%s%s%s), new_book(%s%s%s, c2, k3, x2, xx))))))))))\n\n'%(TT,WT,NT,XT,CR,S3,TN,WN,TN,WN,TN,WN,NN,TN,WN,NN)
    t+='def nums_2(%s%s%s, +k: %s) -> %s:\n  (+n2, +k0) = k\n  (+nn, +k1) = k0\n  (+nc, +ns) = k1\n  nums_3(%s%s%s%s, new_c(%s%s))\n\n'%(TT,WT,XT,SG2('+n2 => M.Both(T.Le(n2, n), M.Both(%s, %s))'%(COVN,STRN)),S3,TN,WN,NN,XN,TN,NN)
    t+='def nums_1(%s%s, +k: %s) -> %s:\n  (+w2, +k0) = k\n  (+k1, +k2) = k0\n  (+wa, +wb) = k2\n  nums_2(%s%s%s, new_n(%s))\n\n'%(TT,XT,FL,S3,TN,WN,XN,TN)
    t+='def nums(%s%s) -> %s:\n  nums_1(%s%s, floor(p, h, m1, h5))\n\n'%(TT,XT,S3,TN,XN)
    # held after the night
    t+='# ---- The invariant in the new tick ----\n\ndef run_a(u: Nat) -> T.Le(C.run_on(u), Nat.add(1n, A.pred(u))):\n  match u:\n    case 0n:\n      {==}\n    case 1n+j:\n      A.le_refl(1n+j)\n\ndef run_b(u: Nat) -> T.Le(Nat.add(1n, A.pred(u)), C.run_on(u)):\n  match u:\n    case 0n:\n      {==}\n    case 1n+j:\n      A.le_refl(1n+j)\n\n'
    AV=[v for v in ARG if v!='k'];Y2='Nat.add(k9, y)'
    SB=' + '.join(Y('s'+x,'f'+x,'0') for x in W);XSB=' + '.join('20*s%s + f%s'%(x,x) for x in W)+' + 20*q + 20*y'
    t+=LA('more_k',['w <= k9 + w2'],['y + w <= (k9 + y) + w2'])+LA('zero_k',['k9 + y <= 0','w2 <= 0'],['(k9 + y) + w2 <= 0'])
    t+=LA('cnt_k',['n2 <= ((%s) + 20*k9 + 20*w2) + 40'%XSB],['n2 <= %s + 20*q + 20*((k9 + y) + w2) + 40'%SB])
    XX=nat(XSB);CN2=lambda x:'St.OneOf(T.Le(15n, Nat.add(%s, w2)), T.Le(n2, Nat.add(Nat.add(Nat.add(%s, Nat.mul(20n, k9)), Nat.mul(20n, w2)), 40n)))'%(Y2,x)
    GOALC='St.OneOf(T.Le(15n, Nat.add(%s, w2)), %s)'%(Y2,le('n2 <= %s + 20*q + 20*((k9 + y) + w2) + 40'%SB))
    cv=[v for v in LAWS['cnt_k'][0]]
    t+='def cnt_in(%s, h: %s) -> %s:\n  match h:\n    case Inl{+w9}:\n      Inl{w9}\n    case Inr{+w9}:\n      Inr{cnt_k(%s, w9)}\n\n'%(nats(cv),CN2(XX),GOALC,al(cv))
    DW_='St.OneOf(M.Both(T.Le(Nat.add(1n, p), p2), T.Le(p2, Nat.add(1n, p))), M.Both(T.Le(%s, 0n), T.Le(p2, 0n)))'
    t+=LA('no_out',['1 <= y2','y2 <= 0'],['1 <= 0'])
    t+='def tens_in(+k9: Nat, +y: Nat, +w2: Nat, +p: Nat, +p2: Nat, d: %s, o: St.OneOf(T.Le(1n, %s), T.Le(w2, 0n))) -> %s:\n  match d o:\n    case Inl{+d1} +o1:\n      Inl{d1}\n    case Inr{+d1} Inr{+o1}:\n      Inr{(zero_k(k9, y, w2, M.fst(T.Le(%s, 0n), T.Le(p2, 0n), d1), o1), M.snd(T.Le(%s, 0n), T.Le(p2, 0n), d1))}\n    case Inr{+d1} Inl{+o1}:\n      Empty.absurd(%s, M.clash(no_out(%s, o1, M.fst(T.Le(%s, 0n), T.Le(p2, 0n), d1))))\n\n'%(DW_%Y2,Y2,DW_%('Nat.add(%s, w2)'%Y2),Y2,Y2,DW_%('Nat.add(%s, w2)'%Y2),Y2,Y2)
    o_=lambda m={}:[{'k':'Nat.add(y, w)',**m}.get(v,v) for v in ARG]
    nw={'n':'n2','c':'c2','x6':'A.pred(x6)','x8':'A.pred(x8)','u6':'A.pred(u6)','u8':'A.pred(u8)','k':'Nat.add(%s, w2)'%Y2,'p':'p2','z':'4n',**{'v'+x:'0n' for x in W}}
    mid={'n':'n2','c':'c2','u6':'C.run_on(u6)','u8':'C.run_on(u8)'}
    eq=lambda x:'{1n+A.pred(%s) == %s : Nat}'%(x,x)
    ql=lambda x:'A.le_of_eq(%s, 1n+A.pred(%s), Equal.sym(Nat, 1n+A.pred(%s), %s, e_%s)), A.le_of_eq(1n+A.pred(%s), %s, e_%s)'%(x,x,x,x,x,x,x,x)
    t+='def night_held(%s, +y: Nat, +w: Nat, +k9: Nat, +n2: Nat, +c2: Nat, +w2: Nat, +p2: Nat, +held: H.Held(%s), +nn: T.Le(n2, n), +hc: T.Le(c2, 120n), +may: %s, +ww: %s, +cnt: %s, %s, +e_x6: %s, +e_x8: %s, +hz: T.Le(z, 2n), +hp: T.Le(p2, 2n), +d: %s) -> H.Held(%s):\n'%(nats(AV),al(o_()),MAY,WW,CN2(XX),al('+h%s: T.Le(1n, v%s)'%(x,x) for x in W),eq('x6'),eq('x8'),DW_%('Nat.add(%s, w2)'%Y2),al(o_(nw)))
    t+='  H.night(%s, n2, A.pred(x6), A.pred(x8), A.pred(u6), A.pred(u8), Nat.add(%s, w2), p2, 4n, with_new(%s, n2, c2, held, nn, hc, may), %s, %s, %s, run_a(u6), run_b(u6), run_a(u8), run_b(u8), A.le_refl(n2), more_k(w, k9, w2, y, ww), hz, hp, {==}, {==}, d, cnt_in(%s, cnt))\n\n'%(al(o_(mid)),Y2,al(o_()),al('h'+x for x in W),ql('x6'),ql('x8'),al(cv))
    # the count bound if sand was thrown away
    t+='# ---- If items were thrown away ----\n\n'
    bi=['v%s <= 1'%x for x in W];S5=' + '.join(yv[x] for x in W);SUM5='(%s)'%S5
    goal='2*n <= 2*(%s) + 40*q + 640'%' + '.join('20*s%s + f%s'%(x,x) for x in W)
    h1=bi+['p <= 1','z <= 2','10 <= q','2*n + 20 <= 2*%s + 1020 + 5*z'%SUM5];h2=bi+['p <= 1','z <= 2','1 + q <= 10','2*n <= 2*%s + 40*q + 620 + 10*p'%SUM5]
    t+=LA('late_full',h1,[goal])+LA('late_open',h2,[goal])
    LV=nats('n q p z'.split()+BIN);bh=al('+b%d: %s'%(i,le(l)) for i,l in enumerate(bi+['p <= 1','z <= 2']))
    ARM='St.OneOf(M.Both(%s, %s), M.Both(%s, %s))'%tuple(le(l) for l in(h1[-2:]+h2[-2:]))
    us=lambda n,a,b:USE(n,{},['b%d'%i for i in range(7)]+['M.fst(%s, %s, a1)'%(le(a),le(b)),'M.snd(%s, %s, a1)'%(le(a),le(b))])
    t+='def late(%s, %s, arm: %s) -> %s:\n  match arm:\n    case Inl{+a1}:\n      %s\n    case Inr{+a1}:\n      %s\n\n'%(LV,bh,ARM,le(goal),us('late_full',*h1[-2:]),us('late_open',*h2[-2:]))
    lx='((%s) + 20*k9) + 120'%XSB
    t+=LA('late_2',[goal,'10 <= k9 + y'],['2*n <= 2*(%s)'%lx])+LA('half_no',['2*a <= 2*b','1 + b <= a'],['1 <= 0'])
    t+=by_cmp('half','+a: Nat, +b: Nat, +h: %s'%le('2*a <= 2*b'),'a','b','half_no(a, b, h, k1)','a, b, h')
    lv=LAWS['late_2'][0]
    t+='def late_in(%s, +h: %s, +u: %s) -> %s:\n  half(n, %s, late_2(%s, h, u))\n\n'%(nats(lv),le(goal),le('10 <= k9 + y'),le('n <= '+lx),nat(lx),al(lv))
    write('FiveSandGlueNight',t)
def turn():
    t=heads('A B Bk C Co Du En5 F Ff G H L M Ng Nw Od P R S Sd Sg Sm St T Tk Tu','''# The turn of a tick and the start of the print keep the sand half: FiveSeam.Turns and FiveSeam.Starts for FiveSandGlueSand.Sand.
''').replace('gluez.py','gluex.py')
    I_=lambda v:'L.count(F.z_done(z), %dn)'%v
    IDS=[0,2,3,5,7,8,9,12,14];SEQ=[0,2,3,5,None,7,8,9,12,None,14]
    ALLE=conj(['{%s == 1n : Nat}'%I_(i) for i in IDS])
    t+='# ---- Everyone was visited ----\n\ndef seen_in(+f: Du.Fix, +b: F.Beat, +ck: Nat, +z: F.Z, +o: Od.Ord(Ff.places(Ff.core(z)), Nil{}, F.z_done(z))) -> %s:\n'%ALLE
    last='o'
    for j,i in enumerate(SEQ): t+='  (+o%d, +r%d) = %s\n'%(j,j,last);last='r%d'%j
    t+='  %s\n\n'%pair(['o%d'%j for j,i in enumerate(SEQ) if i is not None])
    t+='def seen(+f: Du.Fix, +b: F.Beat, +ck: Nat, +z: F.Z, +fa: Ff.Facts(Du.env(f, b, ck), Ff.core(z), F.z_done(z), Nil{})) -> %s:\n  (+o, +r) = fa\n  seen_in(f, b, ck, z, o)\n\n'%ALLE
    t+='''# ---- The tens that O brings ----

def Brings(+p: Nat, +p2: Nat, +y2: Nat) -> Data:
  St.OneOf(M.Both(T.Le(Nat.add(1n, p), p2), T.Le(p2, Nat.add(1n, p))), M.Both(T.Le(y2, 0n), T.Le(p2, 0n)))

def brings_1(b: F.Beat, +y: Nat, y2: Nat) -> Brings(G.tens(b, 1n, y), G.tens(F.after(b), 0n, y2), y2):
  match b y2:
    case F.Cold{} _:
      Inl{({==}, {==})}
    case F.Rest{} 0n:
      Inr{({==}, {==})}
    case F.Rest{} 1n+j:
      Inl{({==}, {==})}
    case F.Go{} _:
      Inl{({==}, {==})}

def brings(+b: F.Beat, +vy: Nat, +y: Nat, +y2: Nat, +e: {vy == 1n : Nat}) -> Brings(G.tens(b, vy, y), G.tens(F.after(b), 0n, y2), y2):
  %Equal.sym(Nat, vy, 1n, e) : Brings(G.tens(b, _, y), G.tens(F.after(b), 0n, y2), y2)
  brings_1(b, y, y2)

def tens_1(b: F.Beat, +y: Nat) -> T.Le(G.tens(b, 1n, y), 1n):
  match b:
    case F.Cold{}:
      {==}
    case F.Rest{}:
      {==}
    case F.Go{}:
      {==}

def tens_one(+b: F.Beat, +vy: Nat, +y: Nat, +e: {vy == 1n : Nat}) -> T.Le(G.tens(b, vy, y), 1n):
  %Equal.sym(Nat, vy, 1n, e) : T.Le(G.tens(b, _, y), 1n)
  tens_1(b, y)

def tens_two(b: F.Beat, y: Nat) -> T.Le(G.tens(b, 0n, y), 2n):
  match b y:
    case F.Cold{} _:
      {==}
    case F.Rest{} _:
      {==}
    case F.Go{} 0n:
      {==}
    case F.Go{} 1n+j:
      {==}

def heap_two(+vp: Nat, +e: {vp == 1n : Nat}) -> T.Le(G.heap(vp), 2n):
  %Equal.sym(Nat, vp, 1n, e) : T.Le(G.heap(_), 2n)
  {==}

def once(+v: Nat, +e: {v == 1n : Nat}) -> T.Le(1n, v):
  A.le_of_eq(1n, v, Equal.sym(Nat, v, 1n, e))

'''
    CK='three, unit, full, time, last';CKT='+three: Bool, +unit: U32, +full: U32, +time: U32, +last: M.Item, +v: Nat, +x: Nat, +u: Nat'
    t+='''# ---- The clocks ----

def clock_1(%s, +e: {v == 1n : Nat}, +c: C.Clock(%s, v, x, u)) -> C.Clock(%s, 1n, x, u):
  %%e : C.Clock(%s, _, x, u)
  c

def night_clock(%s, +e: {v == 1n : Nat}, +c: C.Clock(%s, v, x, u)) -> C.Clock(%s, 0n, A.pred(x), A.pred(u)):
  C.night(%s, 0n, x, u, clock_1(%s, v, x, u, e, c))

def left_in(%s, +c: C.Clock(%s, 1n, x, u)) -> {1n+A.pred(x) == x : Nat}:
  (+c0, +r0) = c
  (+c1, +r1) = r0
  (+c2, +r2) = r1
  C.night_x(x, c2)

def left(%s, +e: {v == 1n : Nat}, +c: C.Clock(%s, v, x, u)) -> {1n+A.pred(x) == x : Nat}:
  left_in(%s, v, x, u, clock_1(%s, v, x, u, e, c))

'''%(CKT,CK,CK,CK,CKT,CK,CK,CK,CK,CKT,CK,CKT,CK,CK,CK)
    # late from held
    hs=nats(ARG);HD='H.Held(%s)'%al(ARG)
    gl=le('2*n <= 2*(%s) + 40*q + 640'%' + '.join('20*s%s + f%s'%(x,x) for x in W))
    NM=al(nat({**{x:Y('s'+x,'f'+x,'v'+x) for x in W},**{v:v for v in 'n c x6 x8 u6 u8 q k p z t'.split()}}[v]) for v in NUM)
    t+='# ---- From the invariant ----\n\ndef arm_in(%s, +inv: S.Inv(%s)) -> S.Arm(%s):\n  (+i0, +r0) = inv\n  (+i1, +r1) = r0\n  (+i2, +r2) = r1\n  (+i3, +r3) = r2\n  i3\n\n'%(hs,NM,NM)
    t+='def late_in(%s, +bins: H.Bins(%s), +hp: T.Le(p, 1n), +hz: T.Le(z, 2n), +arm: S.Arm(%s)) -> %s:\n'%(hs,al(BIN),NM,gl)
    last='bins'
    for i in range(15): t+='  (+b%d, +r%d) = %s\n'%(i,i,last);last='r%d'%i
    t+='  Ng.late(n, q, p, z, %s, %s, hp, hz, arm)\n\n'%(al(BIN),al('b%d'%BIN.index('v'+x) for x in W))
    t+='def late_of(%s, +held: %s, +hp: T.Le(p, 1n), +hz: T.Le(z, 2n)) -> %s:\n  (+inv, +bh) = held\n  (+bins, +tl) = bh\n  late_in(%s, bins, hp, hz, arm_in(%s, inv))\n\n'%(hs,HD,gl,al(ARG),al(ARG))
    # what came
    lvv=LAWS['late_2'][0]
    SH='T.Le(10n, Nat.add(k9, y))'
    sm={'y2':'Nat.add(k9, y)','x':nat(XS)}
    q_='Nat.mul(m, 20n)'
    MM={'p':'m','l':'l','o':'o','g':'g','h':'h'}
    def P2(s): return put(s,{'p':'m','y2':'Nat.add(k9, y)','x':nat(XS)})
    CAME='St.OneOf(M.Both(T.Le(Nat.add(g, o), Nat.add(h, Nat.mul(k9, Q))), M.Both(St.OneOf({h == 0n : Nat}, T.Le(Nat.add(h, Nat.mul(k9, Q)), Nat.add(g, o))), St.OneOf(T.Le(1n+h, Q), SHUT))), M.Both({h == Nat.mul(5n, Q) : Nat}, M.Both(T.Le(1n+Nat.add(Nat.mul(5n, Q), Nat.mul(k9, Q)), Nat.add(g, o)), SHUT)))'.replace('SHUT',SH).replace('Q',q_)
    cvs='m g o h '.split()+lvv
    CB=nats(cvs)
    CV=P2(COVER);FU=P2(FULL);LK=P2(KEPT);LL=P2(LOST)
    K1=CAME[len('St.OneOf('):CAME.index(', M.Both({h == Nat.mul(5n')]
    a1='St.OneOf({h == 0n : Nat}, T.Le(Nat.add(h, Nat.mul(k9, %s)), Nat.add(g, o)))'%q_
    K2='M.Both({h == Nat.mul(5n, %s) : Nat}, M.Both(T.Le(1n+Nat.add(Nat.mul(5n, %s), Nat.mul(k9, %s)), Nat.add(g, o)), %s))'%(q_,q_,q_,SH)
    CF='M.Both(%s, %s)'%(CV,FU)
    t+='def came_kept(%s, +k: %s) -> %s:\n  (+k0, +r0) = k\n  (+k1, +k2) = r0\n  (Inl{k0}, k2)\n\n'%(CB,K1,CF)
    t+='def came_lost(%s, +hl: %s, +k: %s) -> %s:\n  (+k0, +r0) = k\n  (+k1, +k2) = r0\n  (Inr{(A.le_of_eq(Nat.mul(5n, %s), h, Equal.sym(Nat, h, Nat.mul(5n, %s), k0)), (Ng.late_in(%s, hl, k2), k2))}, Inr{k2})\n\n'%(CB,gl,K2,CF,q_,q_,al(lvv))
    t+='def came(%s, +hl: %s, k: %s) -> %s:\n  match k:\n    case Inl{+k1}:\n      came_kept(%s, k1)\n    case Inr{+k1}:\n      came_lost(%s, hl, k1)\n\n'%(CB,gl,CAME,CF,al(cvs),al(cvs))
    t+=LA('five_seen',['1 <= '+'v'+x for x in W],['5 <= '+VIS])
    XK='(%s) + 20*k9'%XS;X_2=XS.replace('20*y','20*(k9 + y)')
    t+=LA('more_x',[],['%s <= %s'%(XK,X_2)]).replace('Nat, )','Nat)')
    # promise
    t+='''# ---- What the coal half has to show ----

# r, r2: the room before and after the turn, lag: before it. The tick asks for owed parts, and it may cost that much less five steps, or the lag is low.
def RiseR(+dd: Nat, +m: Nat, +owed: Nat, +lag: Nat, +r: Nat, +r2: Nat) -> Data:
  M.Both(T.Le(r2, Nat.mul(120n, m)), St.OneOf(T.Le(Nat.add(r2, owed), Nat.add(r, Nat.mul(5n, m))), Sg.LowLag(dd, m, Nat.add(lag, owed), r2)))

def Rise(~room: Sm.Spot -> Nat, +dd: Nat, +x: Sm.Spot, +h: Sm.Feed) -> Data:
  RiseR(dd, Sm.s_m(x), Sm.s_owed(x), Sm.s_lag(x), room(x), room(Sm.turned(x, h)))

def rise_form(+dd: Nat, +m: Nat, +o: Nat, +l: Nat, +r: Nat, +r2: Nat, h: St.OneOf(T.Le(Nat.add(r2, o), Nat.add(r, Nat.mul(5n, m))), Sg.LowLag(dd, m, Nat.add(l, o), r2))) -> %s:
  match h:
    case Inl{+w}:
      Inl{w}
    case Inr{+w}:
      Inr{Sg.low_form(dd, m, Nat.add(l, o), r2, w)}

# ---- The turn ----

'''%P2(RISE)
    # state
    VS='dd f m o b ck z l gs r r2 s k9 hs'.split();PT2=dict(f='Du.Fix',b='F.Beat',z='F.Z',s='F.Strip')
    HT=al('+%s: %s'%(v,PT2.get(v,'Nat')) for v in VS)+', '+nats(MEM);HN=al(VS+MEM)
    za=SZ('z');Z2='Tk.z_in(z, s, k9)';VZ=Xz(VIS);XZ=Xz(XS);yz=za['y'];Y2Z='Nat.add(k9, %s)'%yz;XZ2=nat(X_2);XZ2=put(XZ2,za)
    G0='Sg.Good(dd, f, m, b, z, l, gs, r, %s)'%mem()
    RES='Sigma<&2, &2, G.Mem, +h2 => Sg.Good(dd, f, m, F.after(b), %s, Nat.add(l, o), hs, r2, h2)>'%Z2
    EQ=al('+e%d: {%s == 1n : Nat}'%(i,I_(i)) for i in IDS);EN=al('e%d'%i for i in IDS)
    KN='G.Know(Du.f_t(f), b, %s, G.see(Du.f_l(f), z))'%mem()
    st=lambda s:put(s,{'p':'m','g':'gs','h':'hs','v':'@VV','x':'@XX','y2':'@YY'}).replace('@VV',VZ).replace('@XX',XZ).replace('@YY',Y2Z)
    TVZ=al(['dd','m','l','o','gs','hs','r','r2','n','c',VZ,XZ,'w','k9',Y2Z])
    NUT='Ng.Nums(dd, m, l, o, hs, r2, n, c, %s, w, k9, %s, %s, n2, c2, w2)'%(XZ,Y2Z,XZ2)
    SNU='Sigma<&2, &2, Nat, +n2 => Sigma<&2, &2, Nat, +c2 => Sigma<&2, &2, Nat, +w2 => %s>>>'%NUT
    ALLA=put(FIX(al('Nat.add(y, w)' if v=='k' else '@tens' if v=='p' else '@heap' if v=='z' else v for v in ARG)).replace('F.z_','@z_'),{v:za[v] for v in SEE if v!='z'})
    ALLA=ALLA.replace('@z_','F.z_')
    AVA=ALLA.split('!')[0]
    # argument list without k
    items=[('Nat.add(y, w)' if v=='k' else 'G.tens(b, vy, y)' if v=='p' else 'G.heap(vp)' if v=='z' else v) for v in ARG]
    zz=lambda s:put(s,{v:'@%s@'%v for v in SEE}).replace('@@','@@')
    def zz(s):
        s=re.sub(r'(?<![\w.])(%s)(?![\w(])'%'|'.join(sorted(SEE,key=len,reverse=True)),lambda g:za[g[1]],s);return s
    HA=al(zz(i) for i in items);AVZ=al(zz(i) for v,i in zip(ARG,items) if v!='k')
    CL=lambda three,arm:'%s, P.unit(Du.f_t(f)), P.full(Du.f_t(f)), F.m_time(F.z_%s(z)), F.m_last(F.z_%s(z))'%(three,arm,arm)
    C6=CL('True{}','u')+', %s, x6, u6'%I_(2);C8=CL('False{}','v')+', %s, x8, u8'%I_(8)
    KT='+held: H.Held(%s), +k6: C.Clock(%s), +k8: C.Clock(%s)'%(HA,C6,C8)
    OR={0:'a',3:'r',5:'h',7:'l',9:'e'};BY={v:k for k,v in OR.items()}
    p2='G.tens(F.after(b), 0n, %s)'%Y2Z
    opn='  (+n2, +a0) = nu\n  (+c2, +a1) = a0\n  (+w2, +a2) = a1\n  (+nn, +a3) = a2\n  (+hc, +a4) = a3\n  (+may, +a5) = a4\n  (+ww, +a6) = a5\n  (+outs, +a7) = a6\n  (+cnt, +bk) = a7\n'
    nh='Ng.night_held(%s, %s, w, k9, n2, c2, w2, %s, held, nn, hc, may, ww, cnt, %s, left(%s, e2, k6), left(%s, e8, k8), heap_two(%s, e12), tens_two(F.after(b), %s), Ng.tens_in(k9, %s, w2, G.tens(b, %s, %s), %s, brings(b, %s, %s, %s, e14), outs))'%(
        AVZ,yz,p2,al('once(%s, e%d)'%(I_(BY[x]),BY[x]) for x in W),C6,C8,I_(12),Y2Z,yz,I_(14),yz,p2,I_(14),yz,Y2Z)
    t+='def turn_end(%s, %s, %s, +nu: %s) -> %s:\n%s  (G.Mem{n2, c2, A.pred(x6), A.pred(x8), A.pred(u6), A.pred(u8), w2}, ((%s, (night_clock(%s, e2, k6), night_clock(%s, e8, k8))), bk))\n\n'%(HT,EQ,KT,SNU,RES,opn,nh,C6,C8)
    F1=[(a,st(b)) for a,b in FACTS]
    F1=[(a,b) for a,b in F1]
    five='five_seen(%s, %s)'%(al(za['v'+x] for x in LAWS_order('five_seen')),al('once(%s, e%d)'%(I_(BY[x]),BY[x]) for x in W)) if 0 else USE('five_seen',za,['once(%s, e%d)'%(I_(BY[x]),BY[x]) for x in W])
    CFZ='M.Both(%s, %s)'%(dict(F1)['cov'],dict(F1)['full'])
    bks=[(a,b) for a,b in F1 if a in('b0','b1','b3','b5','b6')];BKT=al('+%s: %s'%x for x in bks);BKN=al(a for a,b in bks)
    NUMH='+m1: T.Le(1n, m), +ho: T.Le(o, Nat.mul(5n, m)), +h5: T.Le(hs, Nat.mul(5n, Nat.mul(m, 20n))), +hr: T.Le(r2, Nat.mul(120n, m)), +rise: %s'%dict(F1)['rise'];NUMN='m1, ho, h5, hr, rise'
    t+='def turn_nums(%s, %s, %s, %s, %s, +cf: %s) -> %s:\n  (+cov, +full) = cf\n  turn_end(%s, %s, held, k6, k8, Ng.nums(%s, m1, ho, %s, b0, b1, b3, b5, b6, h5, cov, full, hr, rise, %s, more_x(%s)))\n\n'%(HT,EQ,KT,BKT,NUMH,CFZ,RES,HN,EN,TVZ,five,XZ2,al({**za,'k9':'k9'}[v] for v in LAWS['more_x'][0]))
    CMZ=re.sub(r'(?<![\w.])(g|h|y)(?!\w)',lambda g:{'g':'gs','h':'hs','y':yz}[g[1]],CAME)
    late='late_of(%s, held, tens_one(b, %s, %s, e14), heap_two(%s, e12))'%(HA,I_(14),yz,I_(12))
    t+='def turn_know(%s, %s, +know: %s, %s, %s, +cm: %s) -> %s:\n  (+held, +kk) = know\n  (+k6, +k8) = kk\n  turn_nums(%s, %s, held, k6, k8, %s, %s, came(m, gs, o, hs, %s, %s, cm))\n\n'%(HT,EQ,KN,BKT,NUMH,CMZ,RES,HN,EN,BKN,NUMN,al({**za,'k9':'k9','n':'n'}[v] for v in lvv),late)
    t+='def turn_book(%s, %s, +know: %s, +book: Bk.Book(dd, m, l, gs, r, %s, G.see(Du.f_l(f), z)), %s, +cm: %s) -> %s:\n  (+b0, +g0) = book\n  (+b1, +g1) = g0\n  (+b2, +g2) = g1\n  (+b3, +g3) = g2\n  (+b4, +g4) = g3\n  (+b5, +b6) = g4\n  turn_know(%s, %s, know, %s, %s, cm)\n\n'%(HT,EQ,KN,mem(),NUMH,CMZ,RES,HN,EN,BKN,NUMN)
    CAMET='Sm.Came(gs, o, Nat.mul(m, 20n), k9, hs, T.Le(10n, %s))'%Y2Z
    RR='RiseR(dd, m, o, l, r, r2)'
    t+='def turn_good(%s, +good: %s, +see: %s, +m1: T.Le(1n, m), +ho: T.Le(o, Nat.mul(5n, m)), +cm: %s, +g: %s) -> %s:\n  (+know, +book) = good\n  turn_see(%s, know, book, see, m1, ho, cm, g)\n\n'%(HT,G0,ALLE,CAMET,RR,RES,HN)
    i=t.rindex('def turn_good(')
    t=t[:i]+'def turn_came(%s, %s, +know: %s, +book: Bk.Book(dd, m, l, gs, r, %s, G.see(Du.f_l(f), z)), +m1: T.Le(1n, m), +ho: T.Le(o, Nat.mul(5n, m)), +cm: %s, +g: %s) -> %s:\n  (+h5, +cc) = cm\n  (+hr, +ri) = g\n  turn_book(%s, %s, know, book, m1, ho, h5, hr, rise_form(dd, m, o, l, r, r2, ri), cc)\n\n'%(HT,EQ,KN,mem(),CAMET,RR,RES,HN,EN)+\
      'def turn_see(%s, +know: %s, +book: Bk.Book(dd, m, l, gs, r, %s, G.see(Du.f_l(f), z)), +see: %s, +m1: T.Le(1n, m), +ho: T.Le(o, Nat.mul(5n, m)), +cm: %s, +g: %s) -> %s:\n'%(HT,KN,mem(),ALLE,CAMET,RR,RES)+\
      ''.join('  (+e%d, +%s) = %s\n'%(i,'y%d'%i if i!=12 else 'e14','see' if i==0 else 'y%d'%IDS[IDS.index(i)-1]) for i in IDS[:-1])+'  turn_came(%s, %s, know, book, m1, ho, cm, g)\n\n'%(HN,EN)+t[i:]
    HV=al('+%s: %s'%(v,PT2.get(v,'Nat')) for v in VS)
    t+='def turn_h(h: G.Mem, %s, +good: Sg.Good(dd, f, m, b, z, l, gs, r, h), +see: %s, +m1: T.Le(1n, m), +ho: T.Le(o, Nat.mul(5n, m)), +cm: %s, +g: %s) -> %s:\n  match h:\n    case G.Mem{%s}:\n      turn_good(%s, good, see, m1, ho, cm, g)\n\n'%(HV,ALLE,CAMET,RR,RES,al('+'+v for v in MEM),HN)
    t+='def turn_at(%s, +i: Sigma<&2, &2, G.Mem, +h => Sg.Good(dd, f, m, b, z, l, gs, r, h)>, +see: %s, +m1: T.Le(1n, m), +ho: T.Le(o, Nat.mul(5n, m)), +cm: %s, +g: %s) -> %s:\n  (+h, +good) = i\n  turn_h(h, %s, good, see, m1, ho, cm, g)\n\n'%(HV,ALLE,CAMET,RR,RES,al(VS))
    t+='''def fed_sand(+f: Du.Fix, +m: Nat, +o: Nat, +b: F.Beat, +ck: Nat, +z: F.Z, +gc: Nat, +gs: Nat, +k8: Nat, +s: F.Strip, +woke: Bool, +k9: Nat, +hc: Nat, +hs: Nat, +fe: Sm.Fed(f, m, o, b, ck, z, gc, gs, Sm.Feed{k8, s, woke, k9, hc, hs})) -> %s:
  (+f0, +r0) = fe
  (+f1, +r1) = r0
  (+f2, +f3) = r1
  f3

def turn_par(%s, +firm: Du.Firm(f), +pa: M.Both(T.Le(1n, m), M.Both(T.Le(o, Nat.mul(5n, m)), T.Le(ck, 19n))), +i: Sigma<&2, &2, G.Mem, +h => Sg.Good(dd, f, m, b, z, l, gs, r, h)>, +see: %s, +cm: %s, +g: %s) -> %s:
  (+m1, +r0) = pa
  (+ho, +hk) = r0
  turn_at(%s, i, see, m1, ho, cm, g)

def turns_r(x: Sm.Spot, h: Sm.Feed, +dd: Nat, +r: Nat, +r2: Nat, +p: Sm.Par(x), +i: Sg.SandR(dd, r, x), +t: Sm.Turn(x, h), +g: RiseR(dd, Sm.s_m(x), Sm.s_owed(x), Sm.s_lag(x), r, r2)) -> Sg.SandR(dd, r2, Sm.turned(x, h)):
  match x h:
    case Sm.Spot{+f, +m, +o, +b, +ck, +z, +l, +gc, +gs} Sm.Feed{+k8, +s, +woke, +k9, +hc, +hs}:
      (+firm, +pa) = p
      (+fa, +fe) = t
      turn_par(%s, firm, pa, i, seen(f, b, ck, z, fa), fed_sand(f, m, o, F.after(b), B.later(ck), z, gc, gs, k8, s, woke, k9, hc, hs, fe), g)

# FiveSeam.Turns for Sand, with what the coal half shows about the turn.
def sand_turns(~room: Sm.Spot -> Nat, +dd: Nat, +x: Sm.Spot, +h: Sm.Feed, +p: Sm.Par(x), +i: Sg.Sand(~room, dd, x), +t: Sm.Turn(x, h), +g: Rise(~room, dd, x, h)) -> Sg.Sand(~room, dd, Sm.turned(x, h)):
  turns_r(x, h, dd, room(x), room(Sm.turned(x, h)), p, i, t, g)

'''%(CAMET,HV,ALLE,CAMET,RR,RES,al(VS),al(VS))
    write('FiveSandGlueTurn',t)
def start():
    t=heads('A B Bk C Co Du En5 F Ff G H L M Ng Nw P R S Sd Sg Sm St T Tk Tu','''# The start of the print meets the sand half: FiveSeam.Starts for FiveSandGlueSand.Sand.
''').replace('gluez.py','gluex.py')
    fix={'x6':'16','x8':'10','u6':'0','u8':'0','q':'0','p':'0','z':'4',**{'s'+x:'0' for x in W},**{'f'+x:'39' for x in W},**{'v'+x:'0' for x in W}}
    Y0=Y('0','39','0');sb={x:Y0 for x in W};S0=' + '.join([Y0]*5)
    m=lambda s:s
    hy=['n <= 195','c <= 120','t <= 1'];pf={h:'h%d'%i for i,h in enumerate(hy)}
    P=lambda ls:prove_lines(ls,pf);TY_=lambda ls:conj([le(l) for l in ls])
    MA=['n + c <= 1225','n + c + 16 <= 1165 + %s'%Y0,'n + c + 10 <= 1165 + %s'%Y0,'n + c + 16 + 10 <= 1105 + %s + %s'%(Y0,Y0)]
    t+='''# ---- On numbers ----

# The empty print: no sand, 39 steps left everywhere, nobody visited, O brings nothing in the first tick.
def start_main(+n: Nat, +c: Nat, +h0: T.Le(n, 195n), +h1: T.Le(c, 120n)) -> %s:
  %s

'''%(TY_(MA),prove_lines(MA,{h:pf[h] for h in hy[:2]}))
    one=lambda nm,l,hs:'def %s(%s, %s) -> %s:\n  %s\n\n'%(nm,nats([v for v in 'nkt' if re.search(r'\b%s\b'%v,l) or any(re.search(r'\b%s\b'%v,h) for h in hs)]),al('+h%d: %s'%(i,le(h)) for i,h in enumerate(hs)),le(l),prove_lines([l],{h:'h%d'%i for i,h in enumerate(hs)}))
    t+=one('start_count','n <= %s + 20*0 + 20*k + 40'%S0,['n <= 195'])+one('start_arm','2*n <= 2*(%s) + 40*0 + 620 + 10*0'%S0,['n <= 195'])
    t+=one('start_open','n <= %s + 40 + 20*0 + 10*0'%S0,['n <= 195'])+one('start_full','n <= %s + 40 + 10*4'%S0,['n <= 195'])
    v=dict(n='n',c='c',t='t',k='k',**fix);A_=al(nat(v[a]) for a in ARG)
    t+='def start_held(+n: Nat, +c: Nat, +k: Nat, +t: Nat, +h0: T.Le(n, 195n), +h1: T.Le(c, 120n), +ht: T.Le(t, 1n)) -> H.Held(%s):\n'%A_
    e='{==}'
    bins=pair([e]*17)
    t+='  ((start_main(n, c, h0, h1), (%s, (start_count(n, k, h0), (Inr{({==}, start_arm(n, h0))}, Inl{(start_open(n, h0), start_full(n, h0))})))), (%s, (h1, ({==}, {==}))))\n\n'%(pair([e]*7+['ht',e]),bins)
    t+='''def ones_low(b: Bool) -> T.Le(M.ones(b), 1n):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

# ---- The clocks ----

# The timers are empty and silicon went last. On numbers: t0 is 0, w turns of others come first, f fills a timer, a visit adds u.
def clock_n(+w: Nat, +x: Nat, +t0: Nat, +f: Nat, +u: Nat, +top: Nat, +turns: Nat, +e0: {0n == t0 : Nat}, +hw: T.Le(1n+w, 1n+top), +hr: T.Le(Nat.mul(1n+top, f), Nat.mul(turns, u)), +e: T.Le(turns, 1n+x)) ->
    M.Both(T.Le(t0, f), M.Both(Tu.Due(t0, w, 1n+x, u, f), M.Both(T.Le(1n, 1n+x), T.Le(t0, f)))):
  %e0 : M.Both(T.Le(_, f), M.Both(Tu.Due(_, w, 1n+x, u, f), M.Both(T.Le(1n, 1n+x), T.Le(_, f))))
  (A.zero_le(f), (A.le_trans(Nat.mul(1n+w, f), Nat.mul(1n+top, f), Nat.mul(1n+x, u), A.mul_le_mul_r(1n+w, 1n+top, f, hw), A.le_trans(Nat.mul(1n+top, f), Nat.mul(turns, u), Nat.mul(1n+x, u), hr, A.mul_le_mul_r(turns, 1n+x, u, e))), (A.zero_le(x), A.zero_le(f))))

def val_0() -> {0n == T.val(0) : Nat}:
  {==}

# The time stays a letter here: the kernel would double 32 times to find that T.val(0) is 0.
def clock_t(+three: Bool, +unit: U32, +full: U32, +time: U32, +x: Nat, +s: C.Speed(unit, full), +e0: {0n == T.val(time) : Nat}, +e: T.Le(C.turns(three), 1n+x)) -> C.Clock(three, unit, full, time, M.Silicon{}, 0n, x, 0n):
  clock_n(Tu.away(three, M.Silicon{}, M.Sand{}), x, T.val(time), T.val(full), T.val(unit), Tu.top(three), C.turns(three), e0, Tu.away_top(three, M.Silicon{}, M.Sand{}), C.round(three, unit, full, s), e)

def clock_arm(+three: Bool, +l: M.Timing, +u: F.Arm, +tu: U32, +x: Nat, +eu: {tu == F.m_time(u) : U32}, +lu: {M.Silicon{} == F.m_last(u) : M.Item}, +zu: {0n == T.val(tu) : Nat}, +e: T.Le(C.turns(three), 1n+x)) ->
    C.Clock(three, P.unit(l), P.full(l), F.m_time(u), F.m_last(u), 0n, x, 0n):
  %eu : C.Clock(three, P.unit(l), P.full(l), _, F.m_last(u), 0n, x, 0n)
  %lu : C.Clock(three, P.unit(l), P.full(l), tu, _, 0n, x, 0n)
  clock_t(three, P.unit(l), P.full(l), tu, x, C.speed(l), zu, e)

# What is known of the empty print, for any two arms: tu, tv their times. Said for a letter in place of what is seen of the print.
def know_new(+l: M.Timing, +n: Nat, +c: Nat, +k9: Nat, +w: Nat, +t: Nat, +u: F.Arm, +v: F.Arm, +tu: U32, +tv: U32, +see: G.See,
    +e: {G.See{0n, 39n, 0n, 0n, 39n, 0n, 0n, 39n, 0n, 0n, 39n, 0n, 0n, 39n, 0n, 0n, Nat.add(k9, 0n), 0n, 0n, t, u, 0n, v, 0n} == see : G.See},
    +eu: {tu == F.m_time(u) : U32}, +ev: {tv == F.m_time(v) : U32}, +lu: {M.Silicon{} == F.m_last(u) : M.Item}, +lv: {M.Silicon{} == F.m_last(v) : M.Item}, +zu: {0n == T.val(tu) : Nat}, +zv: {0n == T.val(tv) : Nat},
    +hn: T.Le(n, 195n), +hc: T.Le(c, 120n), +ht: T.Le(t, 1n)) -> G.Know(l, F.Cold{}, G.Mem{n, c, 16n, 10n, 0n, 0n, w}, see):
  %e : G.Know(l, F.Cold{}, G.Mem{n, c, 16n, 10n, 0n, 0n, w}, _)
  (start_held(n, c, Nat.add(Nat.add(k9, 0n), w), t, hn, hc, ht), (clock_arm(True{}, l, u, tu, 16n, eu, lu, zu, {==}), clock_arm(False{}, l, v, tv, 10n, ev, lv, zv, {==})))

'''
    LG='Nat.mul(195n, m)';put_=lambda s:put(s,{'p':'m','l':LG,'h':'hs'})
    A0='Nat.add(Nat.mul(5n, m), Nat.mul(dd, m))'
    t+=LA('fit_195',['o <= 5*p'],['195*p + o <= 195*p + (5*p + ddp)'])
    t+=LA('due_195',['o <= 5*p','195*p <= xp'],['195*p + o <= xp + 25*p + ddp + h'])
    XZ0=nat('(20*0 + 39 + 20*0 + 39 + 20*0 + 39 + 20*0 + 39 + 20*0 + 39 + 20*0) + 20*(k9 + 0)')
    XX0=nat(' + '.join(['20*0 + 39']*5)+' + 20*0 + 20*(k9 + 0)')
    t+='def x_195(+k9: Nat) -> T.Le(195n, %s):\n  %s\n\n'%(XX0,lin('195 <= '+' + '.join(['20*0 + 39']*5)+' + 20*0 + 20*(k9 + 0)',[],{}))
    HT='+dd: Nat, +f: Du.Fix, +m: Nat, +o: Nat, +s: F.Strip, +k9: Nat, +hs: Nat, +r: Nat';HN='dd, f, m, o, s, k9, hs, r'
    Z2='Tk.z_in(Nw.new_z(Du.f_l(f)), s, k9)';LO='Nat.add(%s, o)'%LG
    G2='Sg.Good(dd, f, m, F.Cold{}, %s, %s, hs, r, h)'%(Z2,LO);RES='Sigma<&2, &2, G.Mem, +h => %s>'%G2
    def S2(s):return put_(put(le(s),TA))
    STRN='St.OneOf(T.Le(n2, 0n), %s)'%S2('1 + (n2p + (5*p + ddp)) <= (l + o) + p');COVN=S2('l + o <= n2p + (5*p + ddp)')
    SN='Sigma<&2, &2, Nat, +n2 => M.Both(T.Le(n2, 195n), M.Both(%s, %s))>'%(COVN,STRN)
    COVC=put_(put(le('(l + o) + r <= c2p + (n2p + (5*p + ddp))'),TA))
    STRC=put_(put(le('1 + (c2p + (n2p + (5*p + ddp))) <= ((l + o) + r) + p'),TA))
    SC='Sigma<&2, &2, Nat, +c2 => M.Both(T.Le(c2, 120n), M.Both(%s, St.OneOf(T.Le(c2, 0n), %s)))>'%(COVC,STRC)
    SW='Sigma<&2, &2, Nat, +w2 => M.Both(T.Le(w2, 5n), M.Both(%s, %s))>'%(S2('w2q <= h'),S2('1 + h <= w2q + q'))
    HY='+m1: T.Le(1n, m), +ho: T.Le(o, Nat.mul(5n, m)), +h5: T.Le(hs, Nat.mul(5n, Nat.mul(m, 20n))), +hr: T.Le(r, Nat.mul(120n, m))';HYN='m1, ho, h5, hr'
    T_='M.ones(En5.east_next(En5.six(Du.f_l(f)), 0n))'
    us=lambda n,mm,pf:'Ng.'+USE(n,{**{k:put_(v) for k,v in TA.items()},'p':'m','l':LG,'h':'hs','r2':'r',**mm},pf)
    t+='def start_3(%s, %s, +n2: Nat, +hn: T.Le(n2, 195n), +nc: %s, +ns: %s, +w2: Nat, +wa: %s, +wb: %s, +k: %s) -> %s:\n  (+c2, +k0) = k\n  (+hc, +k1) = k0\n  (+cc, +k2) = k1\n  (G.Mem{n2, c2, 16n, 10n, 0n, 0n, w2}, (know_new(Du.f_t(f), n2, c2, k9, w2, %s, Nw.arm0(Du.f_l(f), 2n, P.base_six()), Nw.arm0(Du.f_l(f), 8n, P.base_eight()), 0, 0, G.see(Du.f_l(f), Tk.z_in(Nw.new_z(Du.f_l(f)), s, k9)), {==}, {==}, {==}, {==}, {==}, val_0(), val_0(), hn, hc, ones_low(En5.east_next(En5.six(Du.f_l(f)), 0n))),\n    (%s, (%s, (Ng.open_e(dd, m, %s, o, n2, ns), (wa, (wb, (h5, %s))))))))\n\n'%(HT,HY,COVN,STRN,S2('w2q <= h'),S2('1 + h <= w2q + q'),SC,RES,T_,
      us('open_a',{},['nc']),USE('due_195',{'o':'o','p':'m','xp':'Nat.mul(%s, m)'%XX0,'ddp':'Nat.mul(dd, m)','h':'hs'},['ho','A.mul_le_mul_r(195n, %s, m, x_195(k9))'%XX0]),LG,us('open_c',{},['cc']))
    PA='Nat.add(Nat.mul(n2, m), %s)'%A0
    t+='def start_2(%s, %s, +n2: Nat, +hn: T.Le(n2, 195n), +nc: %s, +ns: %s, +k: %s) -> %s:\n  (+w2, +k0) = k\n  (+k1, +k2) = k0\n  (+wa, +wb) = k2\n  start_3(%s, %s, n2, hn, nc, ns, w2, wa, wb, Bk.least_at(120n, m, %s, Nat.add(%s, r), %s))\n\n'%(HT,HY,COVN,STRN,SW,RES,HN,HYN,PA,LO,us('fit_c',{},['nc','hr']))
    t+='def start_1(%s, %s, +k: %s) -> %s:\n  (+n2, +k0) = k\n  (+hn, +k1) = k0\n  (+nc, +ns) = k1\n  start_2(%s, %s, n2, hn, nc, ns, Ng.floor(m, hs, m1, h5))\n\n'%(HT,HY,SN,RES,HN,HYN)
    t+='def start_all(%s, %s) -> %s:\n  start_1(%s, %s, Bk.least_at(195n, m, %s, %s, fit_195(o, m, Nat.mul(dd, m), ho)))\n\n'%(HT,HY,RES,HN,HYN,A0,LO)
    BG='Sm.begun(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), Nat.mul(195n, m), h)';FE='Sm.Fed(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), 0n, 0n, h)'
    t+='''def low_h(+f: Du.Fix, +m: Nat, +o: Nat, +b: F.Beat, +ck: Nat, +z: F.Z, +gc: Nat, +gs: Nat, +k8: Nat, +s: F.Strip, +woke: Bool, +k9: Nat, +hc: Nat, +hs: Nat, +fe: Sm.Fed(f, m, o, b, ck, z, gc, gs, Sm.Feed{k8, s, woke, k9, hc, hs})) -> T.Le(hs, Nat.mul(5n, Nat.mul(m, 20n))):
  (+f0, +r0) = fe
  (+f1, +r1) = r0
  (+f2, +f3) = r1
  (+f4, +f5) = f3
  f4

# ---- The seam ----

def starts_r(h: Sm.Feed, +dd: Nat, +r: Nat, +f: Du.Fix, +m: Nat, +owed: Nat, +p: Sm.Par(%s), +fed: %s, +hr: T.Le(r, Nat.mul(120n, m))) -> Sg.SandR(dd, r, %s):
  match h:
    case Sm.Feed{+k8, +s, +woke, +k9, +hc, +hs}:
      (+firm, +p1) = p
      (+m1, +p2) = p1
      (+ho, +p3) = p2
      start_all(dd, f, m, owed, s, k9, hs, r, m1, ho, low_h(f, m, owed, F.Cold{}, 0n, Nw.new_z(Du.f_l(f)), 0n, 0n, k8, s, woke, k9, hc, hs, fed), hr)

# FiveSeam.Starts for Sand: the room of coal is at most 120 m at the start.
def sand_starts(~room: Sm.Spot -> Nat, +dd: Nat, +f: Du.Fix, +m: Nat, +owed: Nat, +h: Sm.Feed, +p: Sm.Par(%s), +fed: %s, +hr: T.Le(room(%s), Nat.mul(120n, m))) -> Sg.Sand(~room, dd, %s):
  starts_r(h, dd, room(%s), f, m, owed, p, fed, hr)

'''%(BG,FE,BG,BG,FE,BG,BG,BG)
    write('FiveSandGlueStart',t)
if __name__=='__main__':
    gluew.write=lambda *a:None
    book();gluew.write=write;args=sys.argv[1:]
    if 'night' not in args:w=write;write=lambda *a:None;night();write=w
    for a in args:globals()[a]()
