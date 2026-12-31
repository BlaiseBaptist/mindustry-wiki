import re,sys
sys.path.insert(0,'/tmp/gen')
import thru1 as Z
D='/home/user/mindustry-wiki/model/'
GET,SET=Z.GET,Z.SET
import subprocess
fed=subprocess.run(['git','-C',D,'show','eae656a5:model/AutoFed.bend'],capture_output=True,text=True).stdout
books=fed[fed.index("# ---- The books of a feed ----"):fed.index("# ---- After the second feed ----")]
ITK=lambda f:f"Intake(e, xs, j, item, g, top, n, pp, came, dd, {f})"
MM="Sp.r_m(S.h_r(e))"; Q=f"Nat.mul({MM}, Sp.worth(item))"; OWE="Sp.r_owed(S.h_r(e))"
IL=f"Ta.InLine{{item, {MM}}}"
LV="Nat.add(Nat.mul(Nat.min(rest, 5n), 1n+pp), Dt.debt(rest, n, pp, came, dd))"
def INTX(w,h=None,ys=None):
    b=f"M.Both(Pu.Stand(e, None{{}}, ys, {w}), M.Both(Ta.Outlets(Pl.p_outs(S.h_p(e)), ys, 0n, 0n), M.Both(Pu.Fuel(Nat.mul(3n, top), top, {w}), M.Both({{Se.done_of({w}) == Nil{{}} : +List<Nat>}}, M.Both(Ki.Kin(item, xs, ys), M.Both(T.Le(Nat.add(Ta.sum(xs, {IL}), {OWE}), Ta.sum(ys, {IL})), M.Both(Arr.Covered(h, {Q}, 1n+pp, {LV}), Ti.Limits(item, h, ys))))))))"
    return f"Sigma<&2, &2, Nat, +h => Sigma<&2, &2, +List<Sp.Spot>, +ys => {b}>>"
o=f'''import Base
import ./Arith.bend as A
import ./Arrive.bend as Arr
import ./AutoCount.bend as Co
import ./AutoDrop.bend as De
import ./AutoExit.bend as Ex
import ./AutoFeed.bend as Fd
import ./AutoFire.bend as Fi
import ./AutoGauge.bend as Ga
import ./AutoHop.bend as Ho
import ./AutoInlet.bend as In
import ./AutoKin.bend as Ki
import ./AutoLine.bend as Li
import ./AutoPaid.bend as Pd
import ./AutoPhase.bend as Ph
import ./AutoPlan.bend as Pl
import ./AutoPut.bend as Pu
import ./AutoSpot.bend as Sp
import ./AutoState.bend as S
import ./AutoStep.bend as Se
import ./AutoTally.bend as Ta
import ./AutoList.bend as Ls
import ./AutoThru.bend as Th
import ./AutoTie.bend as Ti
import ./AutoTies.bend as Tz
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Stock.bend as St
import ./ThreeDebt.bend as Dt
import ./Timing.bend as T

# One inlet's turn, whatever block it stands before. h: the line's new credit,
# ys: the spots, of which only those of the item's own line changed.
def Intake(+e: S.Hall, +xs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +g: Nat, +top: Nat, +n: Nat, +pp: Nat, +came: Bool, +dd: Nat, f: B.Fill) -> Data:
  match f:
    case B.Fill{{+rest, +k, +w}}:
      {INTX("w")}

{books}'''
# numbers
LGT="Sp.lag(True{}, had, odd, f, True{})"
PICK="Pick(h, owed, q, k, n, had, odd, f)"
o+=f'''# ---- The numbers of a phase conveyor ----

def lag_any(b: Bool, had: Bool, odd: Bool, f: Bool) -> T.Le(Sp.lag_of(b, Sp.lag(True{{}}, had, odd, f, True{{}})), 3n):
  match b had odd f:
    case True{{}} had odd f:
      {{==}}
'''
for h in ("True{}","False{}"):
    for od in ("True{}","False{}"):
        for fu in ("True{}","False{}"):
            o+=f"    case False{{}} {h} {od} {fu}:\n      {{==}}\n"
SHUT="St.OneOf(M.No(Nat.is_lt(Nat.add(k, n), 10n)), T.Le(1n, k))"
NUM="+g: Nat, +owed: Nat, +q: Nat, +h: Nat, +n: Nat, +had: Bool, +odd: Bool, +f: Bool, +r: Nat"
o+=f'''
# r2: how many ticks the end may still wait.
def Pick(+h: Nat, +owed: Nat, +q: Nat, +k: Nat, +n: Nat, +had: Bool, +odd: Bool, +f: Bool) -> Data:
  Sigma<&2, &2, Nat, +r2 => M.Both(T.Le(Nat.add(h, Nat.mul(r2, owed)), Nat.mul(5n, q)), T.Le(Sp.lag_of(Nat.is_lt(Nat.add(k, n), 10n), {LGT}), r2))>

# An item went in, or less than an item is owed: three ticks are free.
def pick_three(+owed: Nat, +q: Nat, +h: Nat, +k: Nat, +n: Nat, +had: Bool, +odd: Bool, +f: Bool, +le: T.Le(Nat.add(h, Nat.mul(3n, owed)), Nat.mul(5n, q))) -> {PICK}:
  (3n, (le, lag_any(Nat.is_lt(Nat.add(k, n), 10n), had, odd, f)))

def went_in(+g: Nat, +owed: Nat, +q: Nat, +h: Nat, +kq: Nat, +r: Nat, +four: T.Le(Nat.mul(4n, owed), q), +low: T.Le(Nat.add(g, Nat.mul(r, owed)), Nat.mul(5n, q)), up: Either<&2, &2, {{h == 0n : Nat}}, T.Le(Nat.add(h, Nat.add(q, kq)), Nat.add(g, owed))>) -> T.Le(Nat.add(h, Nat.mul(3n, owed)), Nat.mul(5n, q)):
  match up:
    case Inl{{+z}}:
      %Equal.sym(Nat, h, 0n, z) : T.Le(Nat.add(_, Nat.mul(3n, owed)), Nat.mul(5n, q))
      T.lin(T.Claim{{T.Times{{3n, T.V{{0n}}}}, T.Times{{5n, T.V{{1n}}}}}}, [T.Claim{{T.Times{{4n, T.V{{0n}}}}, T.V{{1n}}}}], [owed, q], (four, Unit{{}}), {{==}})
    case Inr{{+u}}:
      T.lin(T.Claim{{T.Plus{{T.V{{0n}}, T.Times{{3n, T.V{{1n}}}}}}, T.Times{{5n, T.V{{2n}}}}}},
        [T.Claim{{T.Times{{4n, T.V{{1n}}}}, T.V{{2n}}}}, T.Claim{{T.Plus{{T.V{{0n}}, T.Plus{{T.V{{2n}}, T.V{{3n}}}}}}, T.Plus{{T.V{{4n}}, T.V{{1n}}}}}}, T.Claim{{T.Plus{{T.V{{4n}}, T.V{{5n}}}}, T.Times{{5n, T.V{{2n}}}}}}], [h, owed, q, kq, g, Nat.mul(r, owed)],
        (four, (u, (low, Unit{{}}))), {{==}})

def less_one(+owed: Nat, +q: Nat, +h: Nat, +four: T.Le(Nat.mul(4n, owed), q), +l: T.Le(1n+h, q)) -> T.Le(Nat.add(h, Nat.mul(3n, owed)), Nat.mul(5n, q)):
  T.lin(T.Claim{{T.Plus{{T.V{{0n}}, T.Times{{3n, T.V{{1n}}}}}}, T.Times{{5n, T.V{{2n}}}}}}, [T.Claim{{T.Times{{4n, T.V{{1n}}}}, T.V{{2n}}}}, T.Claim{{T.Plus{{T.K{{1n}}, T.V{{0n}}}}, T.V{{2n}}}}], [h, owed, q], (four, (l, Unit{{}})), {{==}})

# It is full: the end has a tick more than it needs, and this is that tick.
def pick_full(+g: Nat, +owed: Nat, +q: Nat, +h: Nat, +n: Nat, +had: Bool, +odd: Bool, +f: Bool, r: Nat, +no: M.No(Nat.is_lt(n, 10n)), +low: T.Le(Nat.add(g, Nat.mul(r, owed)), Nat.mul(5n, q)), +st: T.Le(1n+{LGT}, r), +up: T.Le(h, Nat.add(g, owed))) -> Pick(h, owed, q, 0n, n, had, odd, f):
  match r:
    case 0n:
      Empty.absurd(Pick(h, owed, q, 0n, n, had, odd, f), A.false_true(st))
    case 1n++s:
      (s, (T.lin(T.Claim{{T.Plus{{T.V{{0n}}, T.V{{1n}}}}, T.Times{{5n, T.V{{2n}}}}}}, [T.Claim{{T.Plus{{T.V{{3n}}, T.Plus{{T.V{{4n}}, T.V{{1n}}}}}}, T.Times{{5n, T.V{{2n}}}}}}, T.Claim{{T.V{{0n}}, T.Plus{{T.V{{3n}}, T.V{{4n}}}}}}], [h, Nat.mul(s, owed), q, g, owed], (low, (up, Unit{{}})), {{==}}),
        (%Equal.sym(Bool, Nat.is_lt(n, 10n), False{{}}, no) : T.Le(Sp.lag_of(_, {LGT}), s)
          st)))

def open_tie(+n: Nat, +x: Nat, +r: Nat, +no: M.No(Nat.is_lt(n, 10n)), +h: T.Le(Sp.lag_of(Nat.is_lt(n, 10n), x), r)) -> T.Le(x, r):
  (%no : T.Le(Sp.lag_of(_, x), r)
    h)

def zero_up(+g: Nat, +owed: Nat, +h: Nat, up: Either<&2, &2, {{h == 0n : Nat}}, T.Le(Nat.add(h, 0n), Nat.add(g, owed))>) -> T.Le(h, Nat.add(g, owed)):
  match up:
    case Inl{{+z}}:
      %Equal.sym(Nat, h, 0n, z) : T.Le(_, Nat.add(g, owed))
      A.zero_le(Nat.add(g, owed))
    case Inr{{+u}}:
      %A.add_zero(h) : T.Le(_, Nat.add(g, owed))
      u

UPX
def pick_shut({NUM}, k: Nat, +four: T.Le(Nat.mul(4n, owed), q), +low: T.Le(Nat.add(g, Nat.mul(r, owed)), Nat.mul(5n, q)), +st: T.Le(Sp.lag_of(Nat.is_lt(n, 10n), 1n+{LGT}), r), +up: UPK, end: {SHUT}) -> {PICK}:
  match k end:
    case 1n++i e:
      pick_three(owed, q, h, 1n+i, n, had, odd, f, went_in(g, owed, q, h, Nat.mul(i, q), r, four, low, up))
    case 0n Inl{{+no}}:
      pick_full(g, owed, q, h, n, had, odd, f, r, no, low, open_tie(n, 1n+{LGT}, r, no, st), zero_up(g, owed, h, up))
    case 0n Inr{{+one}}:
      Empty.absurd(Pick(h, owed, q, 0n, n, had, odd, f), A.false_true(one))

# The credit never passes five items.
def over_go(+g: Nat, +owed: Nat, +q: Nat, +n: Nat, r: Nat, +x: Nat, k: Nat, +four: T.Le(Nat.mul(4n, owed), q), +low: T.Le(Nat.add(g, Nat.mul(r, owed)), Nat.mul(5n, q)), +st: T.Le(Sp.lag_of(Nat.is_lt(n, 10n), 1n+x), r), +ov: T.Le(1n+Nat.add(Nat.mul(5n, q), Nat.mul(k, q)), Nat.add(g, owed)), end: {SHUT}) -> Empty:
  match r k end:
    case r 1n++i e:
      A.false_true(T.lin(T.Claim{{T.K{{1n}}, T.K{{0n}}}}, [T.Claim{{T.Times{{4n, T.V{{0n}}}}, T.V{{1n}}}}, T.Claim{{T.Plus{{T.V{{2n}}, T.V{{3n}}}}, T.Times{{5n, T.V{{1n}}}}}}, T.Claim{{T.Plus{{T.K{{1n}}, T.Plus{{T.Times{{5n, T.V{{1n}}}}, T.Plus{{T.V{{1n}}, T.V{{4n}}}}}}}}, T.Plus{{T.V{{2n}}, T.V{{0n}}}}}}], [owed, q, g, Nat.mul(r, owed), Nat.mul(i, q)], (four, (low, (ov, Unit{{}}))), {{==}}))
    case 0n 0n Inl{{+no}}:
      A.false_true(open_tie(n, 1n+x, 0n, no, st))
    case 1n++s 0n Inl{{+no}}:
      A.false_true(T.lin(T.Claim{{T.K{{1n}}, T.K{{0n}}}}, [T.Claim{{T.Plus{{T.V{{2n}}, T.Plus{{T.V{{0n}}, T.V{{3n}}}}}}, T.Times{{5n, T.V{{1n}}}}}}, T.Claim{{T.Plus{{T.K{{1n}}, T.Plus{{T.Times{{5n, T.V{{1n}}}}, T.K{{0n}}}}}}, T.Plus{{T.V{{2n}}, T.V{{0n}}}}}}], [owed, q, g, Nat.mul(s, owed)], (low, (ov, Unit{{}})), {{==}}))
    case 0n 0n Inr{{+one}}:
      A.false_true(one)
    case 1n++s 0n Inr{{+one}}:
      A.false_true(one)
'''.replace("UPX\n","").replace("UPK","Either<&2, &2, {h == 0n : Nat}, T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, owed))>")
UPK="Either<&2, &2, {h == 0n : Nat}, T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, owed))>"
CH=f"M.Both(T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, q))), {PICK})"
ARG="g, owed, q, h, n, had, odd, f, r"
o+=f'''
def up_data(+h: Nat, +a: Nat, +b: Nat, u: {{h == 0n : Nat}} | T.Le(a, b)) -> Either<&2, &2, {{h == 0n : Nat}}, T.Le(a, b)>:
  match u:
    case Inl{{+x}}:
      Inl{{x}}
    case Inr{{+x}}:
      Inr{{x}}

def pick_end({NUM}, +k: Nat, +four: T.Le(Nat.mul(4n, owed), q), +low: T.Le(Nat.add(g, Nat.mul(r, owed)), Nat.mul(5n, q)), +st: T.Le(Sp.lag_of(Nat.is_lt(n, 10n), 1n+{LGT}), r), +up: {UPK}, end: T.Le(1n+h, q) | {SHUT}) -> {PICK}:
  match end:
    case Inl{{+l}}:
      pick_three(owed, q, h, k, n, had, odd, f, less_one(owed, q, h, four, l))
    case Inr{{s}}:
      pick_shut({ARG}, k, four, low, st, up, s)

def pick_is({NUM}, +k: Nat, +four: T.Le(Nat.mul(4n, owed), q), +low: T.Le(Nat.add(g, Nat.mul(r, owed)), Nat.mul(5n, q)), +st: T.Le(Sp.lag_of(Nat.is_lt(n, 10n), 1n+{LGT}), r), a: Arr.Arrival(g, owed, q, k, h, {SHUT})) -> {CH}:
  (most, x) = a
  match x:
    case Inl{{y}}:
      (+in, y1) = y
      (up, end) = y1
      (in, pick_end({ARG}, k, four, low, st, up_data(h, Nat.add(h, Nat.mul(k, q)), Nat.add(g, owed), up), end))
    case Inr{{y}}:
      (e, y1) = y
      (ov, s) = y1
      Empty.absurd({CH}, over_go(g, owed, q, n, r, {LGT}, k, four, low, st, ov, s))
'''
# books of three changes
T3="Sp.Tail{True{}, item, n2, 3n, 0n, j}"
Tg="Sp.Tail{True{}, item, n2, r, g, j}"
Tr="Sp.Tail{True{}, item, n2, r2, h, j}"
Ln=Z.L("n"); Lk=Z.L("Nat.add(k, n)")
BA=SET("xs","far",T3); Y2=SET(BA,"j",Lk); Y3=SET(Y2,"far",Tr)
o+=f'''
# ---- The books of the three notes ----

def val_tail(+item: M.Item, +m: Nat, +n: Nat, +r: Nat, +h: Nat, +from: Nat) -> {{Ta.val(Ta.InLine{{item, m}}, Sp.Tail{{True{{}}, item, n, r, h, from}}) == Nat.add(Nat.mul(Nat.mul(m, Sp.worth(item)), n), h) : Nat}}:
  %Equal.sym(Bool, M.same_item(item, item), True{{}}, Ga.same_self(item)) : {{Ta.when(_, Nat.add(Nat.mul(Nat.mul(m, Sp.worth(item)), n), h)) == Nat.add(Nat.mul(Nat.mul(m, Sp.worth(item)), n), h) : Nat}}
  {{==}}

def val_link(+item: M.Item, +m: Nat, +n: Nat, +odd: Bool, +had: Bool, +far: Nat) -> {{Ta.val(Ta.InLine{{item, m}}, Sp.Link{{True{{}}, item, n, odd, had, far}}) == Nat.mul(Nat.mul(m, Sp.worth(item)), n) : Nat}}:
  %Equal.sym(Bool, M.same_item(item, item), True{{}}, Ga.same_self(item)) : {{Ta.when(_, Nat.mul(Nat.mul(m, Sp.worth(item)), n)) == Nat.mul(Nat.mul(m, Sp.worth(item)), n) : Nat}}
  {{==}}

def three_steps(+s0: Nat, +s1: Nat, +s2: Nat, +s3: Nat, +t0: Nat, +tg: Nat, +th: Nat, +l0: Nat, +l1: Nat, +q: Nat, +n2: Nat, +n: Nat, +k: Nat, +g: Nat, +h: Nat, +owed: Nat,
  +e1: {{Nat.add(s1, tg) == Nat.add(s0, t0) : Nat}}, +e2: {{Nat.add(s2, l0) == Nat.add(s1, l1) : Nat}}, +e3: {{Nat.add(s3, t0) == Nat.add(s2, th) : Nat}},
  +vg: {{tg == Nat.add(Nat.mul(q, n2), g) : Nat}}, +vh: {{th == Nat.add(Nat.mul(q, n2), h) : Nat}}, +v0: {{l0 == Nat.mul(q, n) : Nat}}, +v1: {{l1 == Nat.mul(q, Nat.add(k, n)) : Nat}}, +in: T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, q)))) -> T.Le(Nat.add(s0, owed), s3):
  +mv = {{Equal.trans(Nat, Nat.mul(q, Nat.add(k, n)), Nat.add(Nat.mul(q, k), Nat.mul(q, n)), Nat.add(Nat.mul(k, q), Nat.mul(q, n)), A.mul_add(q, k, n), Equal.cong(Nat, Nat, y => Nat.add(y, Nat.mul(q, n)), Nat.mul(q, k), Nat.mul(k, q), A.mul_comm(q, k))) : {{Nat.mul(q, Nat.add(k, n)) == Nat.add(Nat.mul(k, q), Nat.mul(q, n)) : Nat}}}}
  T.lin(T.Claim{{T.Plus{{T.V{{0n}}, T.V{{1n}}}}, T.V{{2n}}}},
    [T.Claim{{T.Plus{{T.V{{0n}}, T.V{{3n}}}}, T.Plus{{T.V{{4n}}, T.V{{5n}}}}}}, T.Claim{{T.Plus{{T.V{{4n}}, T.V{{6n}}}}, T.Plus{{T.V{{7n}}, T.V{{8n}}}}}}, T.Claim{{T.Plus{{T.V{{7n}}, T.V{{9n}}}}, T.Plus{{T.V{{2n}}, T.V{{3n}}}}}},
     T.Claim{{T.V{{5n}}, T.Plus{{T.V{{10n}}, T.V{{11n}}}}}}, T.Claim{{T.Plus{{T.V{{10n}}, T.V{{12n}}}}, T.V{{9n}}}}, T.Claim{{T.V{{8n}}, T.V{{13n}}}}, T.Claim{{T.Plus{{T.V{{14n}}, T.V{{13n}}}}, T.V{{6n}}}}, T.Claim{{T.Plus{{T.V{{11n}}, T.V{{1n}}}}, T.Plus{{T.V{{12n}}, T.V{{14n}}}}}}],
    [s0, owed, s3, t0, s1, tg, l1, s2, l0, th, Nat.mul(q, n2), g, h, Nat.mul(q, n), Nat.mul(k, q)],
    (A.le_of_eq(Nat.add(s0, t0), Nat.add(s1, tg), Equal.sym(Nat, Nat.add(s1, tg), Nat.add(s0, t0), e1)), (A.le_of_eq(Nat.add(s1, l1), Nat.add(s2, l0), Equal.sym(Nat, Nat.add(s2, l0), Nat.add(s1, l1), e2)), (A.le_of_eq(Nat.add(s2, th), Nat.add(s3, t0), Equal.sym(Nat, Nat.add(s3, t0), Nat.add(s2, th), e3)),
      (A.le_of_eq(tg, Nat.add(Nat.mul(q, n2), g), vg), (A.le_of_eq(Nat.add(Nat.mul(q, n2), h), th, Equal.sym(Nat, th, Nat.add(Nat.mul(q, n2), h), vh)), (A.le_of_eq(l0, Nat.mul(q, n), v0), (A.le_of_eq(Nat.add(Nat.mul(k, q), Nat.mul(q, n)), l1, Equal.sym(Nat, l1, Nat.add(Nat.mul(k, q), Nat.mul(q, n)), Equal.trans(Nat, l1, Nat.mul(q, Nat.add(k, n)), Nat.add(Nat.mul(k, q), Nat.mul(q, n)), v1, mv))), (in, Unit{{}})))))))), {{==}})

# ---- The end's note ----

def note_in(+e: S.Hall, +zs: +List<Sp.Spot>, w: B.Work, +far: Nat, +p: B.Part, +c: B.Cell, +c0: B.Cell, +x: Sp.Spot, +y: Sp.Spot,
  +get: {GET("zs","far","x")}, +gp: {{List.get(&2, B.Part, S.h_parts(e), far) == Some{{p}} : Maybe<&2, B.Part>}}, +gc: {{List.get(&2, B.Cell, B.cells_of(w), far) == Some{{c}} : Maybe<&2, B.Cell>}}, +go: {{List.get(&2, B.Cell, S.h_olds(e), far) == Some{{c0}} : Maybe<&2, B.Cell>}},
  +pl: M.Yes(Mo.plain(Some{{p}})), +same: {{Pl.kind(x) == Pl.kind(y) : Sp.Spot}}, +l: M.Yes(Sp.live(x)), +fit: Sp.Fit(S.h_r(e), p, y, c, c0), +q: Sp.Queue(far, y, c, Pu.before(None{{}}, Se.todo_of(w)), Se.done_of(w)), all: Pu.Stand(e, None{{}}, zs, w)) -> Pu.Stand(e, None{{}}, {SET("zs","far","y")}, w):
  match w:
    case B.Work{{+cells, +done, +todo, +sold, +wrong, +lost}}:
      (+b, ok) = all
      ((%Pd.set_same(cells, far, c, gc) : S.Blocks(e, {SET("zs","far","y")}, _, todo, done)
        S.blocks_set(e, zs, cells, Ls.Keep{{}}, far, todo, done, p, c0, x, y, c, get, gp, go, pl, same, l, fit, q, b)), ok)

def tail_fit(+r0: Sp.Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +item: M.Item, +n2: Nat, +r: Nat, +h: Nat, +r2: Nat, +h2: Nat, +j: Nat, +free: {{Sp.r_cap(r0) == Sp.Free{{}} : Sp.Caps}}, +low: T.Le(Nat.add(h2, Nat.mul(r2, Sp.r_owed(r0))), Nat.mul(5n, Nat.mul(Sp.r_m(r0), Sp.worth(item)))), f: Sp.Fit(r0, p, Sp.Tail{{True{{}}, item, n2, r, h, j}}, c, c0)) -> Sp.Fit(r0, p, Sp.Tail{{True{{}}, item, n2, r2, h2, j}}, c, c0):
  (a, f1) = f
  (nm, un) = a
  (pc, f2) = f1
  (ten, lo) = f2
  ((nm, Pd.free_under(Sp.r_cap(r0), item, h2, free)), (pc, (ten, low)))

def note_with(+e: S.Hall, +zs: +List<Sp.Spot>, +w: B.Work, +far: Nat, +item: M.Item, +n2: Nat, +r: Nat, +h: Nat, +r2: Nat, +h2: Nat, +j: Nat, +free: {{Sp.r_cap(S.h_r(e)) == Sp.Free{{}} : Sp.Caps}}, +low: T.Le(Nat.add(h2, Nat.mul(r2, {OWE})), Nat.mul(5n, {Q})), +get: {GET("zs","far","Sp.Tail{True{}, item, n2, r, h, j}")}, +st: Pu.Stand(e, None{{}}, zs, w),
  +p: B.Part, +c: B.Cell, +c0: B.Cell, +gp: {{List.get(&2, B.Part, S.h_parts(e), far) == Some{{p}} : Maybe<&2, B.Part>}}, +g2: {{List.get(&2, B.Cell, B.cells_of(w), far) == Some{{c}} : Maybe<&2, B.Cell>}}, +g3: {{List.get(&2, B.Cell, S.h_olds(e), far) == Some{{c0}} : Maybe<&2, B.Cell>}}, +fit: Sp.Fit(S.h_r(e), p, Sp.Tail{{True{{}}, item, n2, r, h, j}}, c, c0), +q: Sp.Queue(far, Sp.Tail{{True{{}}, item, n2, r, h, j}}, c, Pu.before(None{{}}, Se.todo_of(w)), Se.done_of(w))) -> Pu.Stand(e, None{{}}, {SET("zs","far","Sp.Tail{True{}, item, n2, r2, h2, j}")}, w):
  note_in(e, zs, w, far, p, c, c0, Sp.Tail{{True{{}}, item, n2, r, h, j}}, Sp.Tail{{True{{}}, item, n2, r2, h2, j}}, get, gp, g2, g3, Ho.exit_plain(p, Ph.tail_part(S.h_r(e), p, c, c0, True{{}}, item, n2, r, h, j, fit)), {{==}}, {{==}}, tail_fit(S.h_r(e), p, c, c0, item, n2, r, h, r2, h2, j, free, low, fit), q, st)

def note_found(+e: S.Hall, +zs: +List<Sp.Spot>, +w: B.Work, +far: Nat, +item: M.Item, +n2: Nat, +r: Nat, +h: Nat, +r2: Nat, +h2: Nat, +j: Nat, +free: {{Sp.r_cap(S.h_r(e)) == Sp.Free{{}} : Sp.Caps}}, +low: T.Le(Nat.add(h2, Nat.mul(r2, {OWE})), Nat.mul(5n, {Q})), +get: {GET("zs","far","Sp.Tail{True{}, item, n2, r, h, j}")}, +st: Pu.Stand(e, None{{}}, zs, w),
  fo: Sp.Found(S.h_r(e), Pu.before(None{{}}, Se.todo_of(w)), Se.done_of(w), far, far, Sp.Tail{{True{{}}, item, n2, r, h, j}}, S.h_parts(e), B.cells_of(w), S.h_olds(e))) -> Pu.Stand(e, None{{}}, {SET("zs","far","Sp.Tail{True{}, item, n2, r2, h2, j}")}, w):
  (+p, r1) = fo
  (+c, r3) = r1
  (+c0, r4) = r3
  (gs, r5) = r4
  (gp, g23) = gs
  (g2, g3) = g23
  (fit, q) = r5
  note_with(e, zs, w, far, item, n2, r, h, r2, h2, j, free, low, get, st, p, c, c0, gp, g2, g3, fit, q)

def tail_note(+e: S.Hall, +zs: +List<Sp.Spot>, +w: B.Work, +far: Nat, +item: M.Item, +n2: Nat, +r: Nat, +h: Nat, +r2: Nat, +h2: Nat, +j: Nat, +free: {{Sp.r_cap(S.h_r(e)) == Sp.Free{{}} : Sp.Caps}}, +low: T.Le(Nat.add(h2, Nat.mul(r2, {OWE})), Nat.mul(5n, {Q})), +get: {GET("zs","far","Sp.Tail{True{}, item, n2, r, h, j}")}, +st: Pu.Stand(e, None{{}}, zs, w)) -> Pu.Stand(e, None{{}}, {SET("zs","far","Sp.Tail{True{}, item, n2, r2, h2, j}")}, w):
  note_found(e, zs, w, far, item, n2, r, h, r2, h2, j, free, low, get, st, Fi.found(e, None{{}}, zs, w, far, Sp.Tail{{True{{}}, item, n2, r, h, j}}, get, st))
'''
o+=f'''
def spot_same(xs: +List<Sp.Spot>, j: Nat, +x: Sp.Spot, +h: {GET("xs","j","x")}) -> {{List.set(&2, Sp.Spot, xs, j, x) == xs : +List<Sp.Spot>}}:
  match xs j:
    case Nil{{}} i:
      {{==}}
    case Con{{+a, +r}} 0n:
      Equal.cong(Sp.Spot, +List<Sp.Spot>, s => s <> r, x, a, Equal.sym(Sp.Spot, a, x, Su.some_is(~Sp.Spot, a, x, h)))
    case Con{{+a, +r}} 1n++m:
      Equal.cong(+List<Sp.Spot>, +List<Sp.Spot>, s => a <> s, List.set(&2, Sp.Spot, r, m, x), r, spot_same(r, m, x, h))

# ---- What the three notes leave as it was ----

def meets_link(+zs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, +n2: Nat, +r: Nat, +gl: {GET("zs","j",Ln)}, +le: T.Le(Sp.lag_of(Nat.is_lt(n, 10n), Sp.lag(True{{}}, had, odd, Sp.is_full(n2), True{{}})), r)) -> Tz.Meets(List.get(&2, Sp.Spot, zs, j), True{{}}, n2, r):
  %Equal.sym(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, zs, j), Some{{{Ln}}}, gl) : Tz.Meets(_, True{{}}, n2, r)
  le

def pulled(+zs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, +gl: {GET("zs","j",Ln)}) -> Sp.Pulls(far, item, List.get(&2, Sp.Spot, zs, j)):
  %Equal.sym(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, zs, j), Some{{{Ln}}}, gl) : Sp.Pulls(far, item, _)
  ({{==}}, {{==}})

def drawn(+zs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, +n2: Nat, +r: Nat, +h: Nat, +gt: {GET("zs","far","Sp.Tail{True{}, item, n2, r, h, j}")}, +le: T.Le(Sp.lag_of(Nat.is_lt(n, 10n), Sp.lag(True{{}}, had, odd, Sp.is_full(n2), True{{}})), r)) -> Sp.Drawn(j, True{{}}, item, n, odd, had, List.get(&2, Sp.Spot, zs, far)):
  %Equal.sym(Maybe<&2, Sp.Spot>, List.get(&2, Sp.Spot, zs, far), Some{{Sp.Tail{{True{{}}, item, n2, r, h, j}}}}, gt) : Sp.Drawn(j, True{{}}, item, n, odd, had, _)
  ({{==}}, ({{==}}, le))

# The end's note changed.
def outs_note(+bs: +List<Nat>, +zs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, +n2: Nat, +r: Nat, +h: Nat, +r2: Nat, +h2: Nat, +ne: M.No(Nat.is_eq(far, j)), +gl: {GET("zs","j",Ln)}, +gt: {GET("zs","far","Sp.Tail{True{}, item, n2, r, h, j}")}, +le: T.Le(Sp.lag_of(Nat.is_lt(n, 10n), Sp.lag(True{{}}, had, odd, Sp.is_full(n2), True{{}})), r2), +ou: Ta.Outlets(bs, zs, 0n, 0n)) -> Ta.Outlets(bs, {SET("zs","far","Sp.Tail{True{}, item, n2, r2, h2, j}")}, 0n, 0n):
  Ph.outlets_phase(bs, zs, 0n, 0n, far, Sp.Tail{{True{{}}, item, n2, r, h, j}}, Sp.Tail{{True{{}}, item, n2, r2, h2, j}}, gt, {{==}}, {{==}}, ({{==}}, ({{==}}, meets_link(zs, j, item, n, odd, had, far, n2, r2, gl, le))),
    pulled({SET("zs","far","Sp.Tail{True{}, item, n2, r2, h2, j}")}, j, item, n, odd, had, far, Ho.far_gone(zs, far, j, Sp.Tail{{True{{}}, item, n2, r2, h2, j}}, {Ln}, ne, gl)), ou)

def outs_more(+bs: +List<Nat>, +zs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +far: Nat, +n2: Nat, +k: Nat, +ne: M.No(Nat.is_eq(j, far)), +gl: {GET("zs","j",Ln)}, +gt: {GET("zs","far",T3)}, +ou: Ta.Outlets(bs, zs, 0n, 0n)) -> Ta.Outlets(bs, {SET("zs","j",Lk)}, 0n, 0n):
  Ph.outlets_phase(bs, zs, 0n, 0n, j, {Ln}, {Lk}, gl, {{==}}, {{==}}, ({{==}}, {{==}}),
    drawn({SET("zs","j",Lk)}, j, item, Nat.add(k, n), odd, had, far, n2, 3n, 0n, Ho.far_gone(zs, j, far, {Lk}, {T3}, ne, gt), lag_any(Nat.is_lt(Nat.add(k, n), 10n), had, odd, Sp.is_full(n2))), ou)
'''
C2="+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +j: Nat, +far: Nat, +item: M.Item, +lodd: Bool"
# context of the finish
CC="+e: S.Hall, +xs: +List<Sp.Spot>, +j: Nat, +far: Nat, +item: M.Item, +n0: Nat, +odd: Bool, +had: Bool, +n2: Nat, +r: Nat, +g: Nat, +top: Nat, +n: Nat, +pp: Nat, +came: Bool, +dd: Nat"
cCC="e, xs, j, far, item, n0, odd, had, n2, r, g, top, n, pp, came, dd"
L0=Z.L("n0"); Lk0=Z.L("Nat.add(k, n0)")
Y20=SET(BA,"j",Lk0); Y30=SET(Y20,"far",Tr)
SHUT0=SHUT.replace("Nat.add(k, n)","Nat.add(k, n0)")
HY=f"+free: {{Sp.r_cap(S.h_r(e)) == Sp.Free{{}} : Sp.Caps}}, +ne: M.No(Nat.is_eq(j, far)), +gl: {GET('xs','j',L0)}, +gt: {GET('xs','far',Tg)}, +sol: M.Yes(Ti.solo(Pl.p_kinds(S.h_p(e)), far, item)), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n)"
cHY="free, ne, gl, gt, sol, ou"
LG0="Sp.lag(True{}, had, odd, Sp.is_full(n2), True{})"
o+=f'''
# ---- After the rounds ----

def thru_end({CC}, {HY}, +rest: Nat, +k: Nat, +w: B.Work, +h: Nat, +r2: Nat, +st: Pu.Stand(e, None{{}}, {Y20}, w), +dn: {{Se.done_of(w) == Nil{{}} : +List<Nat>}}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +cv: Arr.Covered(h, {Q}, 1n+pp, {LV}),
  +in: T.Le(Nat.add(g, {OWE}), Nat.add(h, Nat.mul(k, {Q}))), +low: T.Le(Nat.add(h, Nat.mul(r2, {OWE})), Nat.mul(5n, {Q})), +tie: T.Le(Sp.lag_of(Nat.is_lt(Nat.add(k, n0), 10n), {LG0}), r2)) -> {ITK("B.Fill{rest, k, w}")}:
  +en = {{Ho.turn_ne(j, far, ne) : M.No(Nat.is_eq(far, j))}}
  +g1 = {{Ta.get_set(xs, far, {Tg}, {T3}, gt) : {GET(BA,"far",T3)}}}
  +l1 = {{Ho.far_gone(xs, far, j, {T3}, {L0}, en, gl) : {GET(BA,"j",L0)}}}
  +g2 = {{Ho.far_gone({BA}, j, far, {Lk0}, {T3}, ne, g1) : {GET(Y20,"far",T3)}}}
  +l2 = {{Ta.get_set({BA}, j, {L0}, {Lk0}, l1) : {GET(Y20,"j",Lk0)}}}
  +ys = {{{Y30} : +List<Sp.Spot>}}
  +sy = {{tail_note(e, {Y20}, w, far, item, n2, 3n, 0n, r2, h, j, free, low, g2, st) : Pu.Stand(e, None{{}}, ys, w)}}
  (h, (ys, (sy, (outs_note(Pl.p_outs(S.h_p(e)), {Y20}, j, item, Nat.add(k, n0), odd, had, far, n2, 3n, 0n, r2, h, en, l2, g2, tie, outs_more(Pl.p_outs(S.h_p(e)), {BA}, j, item, n0, odd, had, far, n2, k, ne, l1, g1,
      outs_note(Pl.p_outs(S.h_p(e)), xs, j, item, n0, odd, had, far, n2, r, g, 3n, 0n, en, gl, gt, lag_any(Nat.is_lt(n0, 10n), had, odd, Sp.is_full(n2)), ou))),
    (fu, (dn, (Ki.kin_trans(item, xs, {Y20}, ys, Ki.kin_trans(item, xs, {BA}, {Y20}, Ki.kin_set(item, xs, far, {Tg}, {T3}, gt, {{==}}, {{==}}), Ki.kin_set(item, {BA}, j, {L0}, {Lk0}, l1, {{==}}, {{==}})), Ki.kin_set(item, {Y20}, far, {T3}, {Tr}, g2, {{==}}, {{==}})),
      (three_steps(Ta.sum(xs, {IL}), Ta.sum({BA}, {IL}), Ta.sum({Y20}, {IL}), Ta.sum({Y30}, {IL}), Ta.val({IL}, {T3}), Ta.val({IL}, {Tg}), Ta.val({IL}, {Tr}), Ta.val({IL}, {L0}), Ta.val({IL}, {Lk0}), {Q}, n2, n0, k, g, h, {OWE},
          Ta.sum_set(xs, far, {IL}, {Tg}, {T3}, gt), Ta.sum_set({BA}, j, {IL}, {L0}, {Lk0}, l1), Ta.sum_set({Y20}, far, {IL}, {T3}, {Tr}, g2),
          val_tail(item, {MM}, n2, r, g, j), val_tail(item, {MM}, n2, r2, h, j), val_link(item, {MM}, n0, odd, had, far), val_link(item, {MM}, Nat.add(k, n0), odd, had, far), in),
        (cv, Ti.limits_solo({Y30}, far, item, h, {Tr}, (%Equal.sym(+List<Sp.Spot>, Pl.kinds_of(ys), Pl.p_kinds(S.h_p(e)), Go.stand_kinds(e, None{{}}, ys, w, sy)) : M.Yes(Ti.solo(_, far, item))
          sol), Ta.get_set({Y20}, far, {T3}, {Tr}, g2), Ti.lim_own(item, h, h, A.le_refl(h))))))))))))

def thru_pick({CC}, {HY}, +rest: Nat, +k: Nat, +w: B.Work, +h: Nat, +st: Pu.Stand(e, None{{}}, {Y20}, w), +dn: {{Se.done_of(w) == Nil{{}} : +List<Nat>}}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +cv: Arr.Covered(h, {Q}, 1n+pp, {LV}),
  x: M.Both(T.Le(Nat.add(g, {OWE}), Nat.add(h, Nat.mul(k, {Q}))), Pick(h, {OWE}, {Q}, k, n0, had, odd, Sp.is_full(n2)))) -> {ITK("B.Fill{rest, k, w}")}:
  (+in, y) = x
  (+r2, z) = y
  (low, tie) = z
  thru_end({cCC}, {cHY}, rest, k, w, h, r2, st, dn, fu, cv, in, low, tie)

NUMDEF
def thru_paid({CC}, {HY}, NUMS, +rest: Nat, +k: Nat, +w: B.Work, +st: Pu.Stand(e, None{{}}, {Y20}, w), +dn: {{Se.done_of(w) == Nil{{}} : +List<Nat>}}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w),
  cr: Dt.Credited(g, {OWE}, {Q}, k, 1n+pp, {LV}, {SHUT0})) -> {ITK("B.Fill{rest, k, w}")}:
  (+h, cx) = cr
  (ar, cv) = cx
  thru_pick({cCC}, {cHY}, rest, k, w, h, st, dn, fu, cv, pick_is(g, {OWE}, {Q}, h, n0, had, odd, Sp.is_full(n2), r, k, four, low, tie, ar))

def shut_type(+rest: Nat, -Sh: Data, s: St.OneOf(T.Le(1n+rest, 1n), Sh)) -> T.Le(1n+rest, 1n) | Sh:
  match s:
    case Inl{{x}}:
      Inl{{x}}
    case Inr{{x}}:
      Inr{{x}}

def thru_room({CC}, {HY}, NUMS, +l: Nat, +qp: T.Le(1n, {Q}), +cov: Arr.Covered(g, {Q}, 1n+pp, Nat.add(Nat.mul(l, 1n+pp), dd)), +inn: T.Le(Nat.mul({OWE}, 1n+pp), Nat.mul({Q}, n)), +was: T.Le(dd, pp), +rest: Nat, +k: Nat, +w: B.Work, +dl: T.Le(Dt.debt(rest, n, pp, came, dd), pp), +sum: {{Nat.add(rest, k) == Nat.add(M.ones(came), l) : Nat}}, +s: St.OneOf(T.Le(1n+rest, 1n), {SHUT0}),
  rm: M.Both(Pu.Stand(e, None{{}}, {Y20}, w), M.Both({{Se.done_of(w) == Nil{{}} : +List<Nat>}}, Pu.Fuel(Nat.mul(3n, top), top, w)))) -> {ITK("B.Fill{rest, k, w}")}:
  (st, x) = rm
  (dn, fu) = x
  thru_paid({cCC}, {cHY}, cNUMS, rest, k, w, st, dn, fu, Dt.credit_on(g, {OWE}, {Q}, k, n, pp, l, dd, came, rest, {SHUT0}, qp, cov, inn, was, dl, sum, shut_type(rest, {SHUT0}, s)))

def thru_fell({CC}, {HY}, NUMS, +l: Nat, +qp: T.Le(1n, {Q}), +cov: Arr.Covered(g, {Q}, 1n+pp, Nat.add(Nat.mul(l, 1n+pp), dd)), +inn: T.Le(Nat.mul({OWE}, 1n+pp), Nat.mul({Q}, n)), +was: T.Le(dd, pp), +t: B.Tick, +dir: Game.Rot, +back: Nat, f: B.Fill, +dl: T.Le(Dt.debt(In.rest_of(f), n, pp, came, dd), pp), x: Th.Fell(e, t, xs, j, far, item, n0, odd, had, n2, dir, back, top, Nat.add(M.ones(came), l), f)) -> {ITK("f")}:
  match f:
    case B.Fill{{+rest, +k, +w}}:
      (rm, y) = x
      (sum, s) = y
      thru_room({cCC}, {cHY}, cNUMS, l, qp, cov, inn, was, rest, k, w, dl, sum, s, rm)

'''.replace("cNUMS","four, low, tie").replace("NUMS",f"+four: T.Le(Nat.mul(4n, {OWE}), {Q}), +low: T.Le(Nat.add(g, Nat.mul(r, {OWE})), Nat.mul(5n, {Q})), +tie: T.Le(Sp.lag_of(Nat.is_lt(n0, 10n), 1n+{LG0}), r)").replace("NUMDEF\n","")
o=o.replace("import ./AutoGauge.bend as Ga\n","import ./AutoGauge.bend as Ga\nimport ./AutoGoes.bend as Go\n").replace("import ./AutoTally.bend as Ta\n","import ./AutoSums.bend as Su\nimport ./AutoTally.bend as Ta\n",1)
if __name__=="__main__": open(D+'AutoIntake.bend','w').write(o)
P=D+'AutoPlan.bend'; s=open(P).read()
if "def lip_ok" not in s:
    s=s.rstrip("\n")+'''

# The numbers of the line that starts at a first block of this kind.
def lip_ok(+k: Nat, +item: M.Item, lip: Lip) -> Bool:
  match lip:
    case Onto{+quick}:
      line_ok(k, item, quick)
    case Thru{far}:
      link_ok(k, item)

# The inlet gives the item to the block j and to no other. Before a phase
# conveyor it has to stand itself.
def Gives(+parts: +List<B.Part>, +entry: Maybe<&2, Nat>, +j: Nat, +item: M.Item, lip: Lip, +dir: Game.Rot, +back: Nat) -> Data:
  match lip:
    case Onto{quick}:
      M.Both(M.Yes(every(Feeds{j, item}, Mo.outs(3n, parts, entry, B.part_at(parts, entry), dir, B.supply(back), item))),
        M.Yes(some(Opens{j, False{}}, Mo.outs(3n, parts, entry, B.part_at(parts, entry), dir, B.supply(back), item))))
    case Thru{far}:
      M.Both({entry == Some{j} : Maybe<&2, Nat>}, M.Yes(opens_up(B.part_at(parts, Some{j}), dir)))
'''
    open(P,'w').write(s)
FILL="B.fill.go(6n, S.h_parts(e), t, entry, dir, back, 1n, item, B.Fill{Nat.add(M.ones(came), l), 0n, w})"
FILJ=FILL.replace("t, entry","t, Some{j}")
UN=f"T.Le(Dt.debt(In.rest_of(FF), n, pp, came, dd), pp)"
COM=f"+free: {{Sp.r_cap(S.h_r(e)) == Sp.Free{{}} : Sp.Caps}}, +gears: Pu.Gears(S.h_r(e), z), +some: T.Le(1n, {MM}), +hw: T.Le({OWE}, Nat.mul({MM}, kk)), +so: M.Yes(Co.solid(item))"
REST=f"+ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +st: Pu.Stand(e, None{{}}, xs, w), +dn: {{Se.done_of(w) == Nil{{}} : +List<Nat>}}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w), +cov: Arr.Covered(g, {Q}, 1n+pp, Nat.add(Nat.mul(l, 1n+pp), dd)), +inn: T.Le(Nat.mul({OWE}, 1n+pp), Nat.mul({Q}, n)), +was: T.Le(dd, pp)"
V="+e: S.Hall, +t: B.Tick, +xs: +List<Sp.Spot>, +j: Nat, +item: M.Item, +dir: Game.Rot, +back: Nat, +g: Nat, +top: Nat, +came: Bool, +n: Nat, +pp: Nat, +l: Nat, +dd: Nat, +kk: Nat, +w: B.Work"
cV="e, t, xs, j, item, dir, back, g, top, came, n, pp, l, dd, kk, w"
YH="{SET}".replace("{SET}",SET("xs","j","Sp.Head{fr, item, quick, du, h}"))
XH="Sp.Head{fresh, item, quick, due, g}"
YHH="Sp.Head{fr, item, quick, du, h}"
o+=f'''def three_owed(+owed: Nat, +q: Nat, +four: T.Le(Nat.mul(4n, owed), q)) -> T.Le(Nat.add(0n, Nat.mul(3n, owed)), Nat.mul(5n, q)):
  T.lin(T.Claim{{T.Times{{3n, T.V{{0n}}}}, T.Times{{5n, T.V{{1n}}}}}}, [T.Claim{{T.Times{{4n, T.V{{0n}}}}, T.V{{1n}}}}], [owed, q], (four, Unit{{}}), {{==}})

def thru_is({V}, +far: Nat, +n0: Nat, +odd: Bool, +had: Bool, +n2: Nat, +r: Nat, {COM.replace("+gears: Pu.Gears(S.h_r(e), z), ","")}, +ne: M.No(Nat.is_eq(j, far)), +gl: {GET('xs','j',L0)}, +gt: {GET('xs','far',Tg)}, +sol: M.Yes(Ti.solo(Pl.p_kinds(S.h_p(e)), far, item)), +ap: M.Yes(Pl.opens_up(B.part_at(S.h_parts(e), Some{{j}}), dir)), +four: T.Le(Nat.mul(4n, {OWE}), {Q}), +low: T.Le(Nat.add(g, Nat.mul(r, {OWE})), Nat.mul(5n, {Q})), +tie: T.Le(Sp.lag_of(Nat.is_lt(n0, 10n), 1n+{LG0}), r), {REST}, +dl: {UN.replace("FF",FILJ)}) -> {ITK(FILJ)}:
  +l1 = {{Ho.far_gone(xs, far, j, {T3}, {L0}, Ho.turn_ne(j, far, ne), gl) : {GET(BA,"j",L0)}}}
  +s1 = {{tail_note(e, xs, w, far, item, n2, r, g, 3n, 0n, j, free, three_owed({OWE}, {Q}, four), gt, st) : Pu.Stand(e, None{{}}, {BA}, w)}}
  thru_fell({cCC}, {cHY}, four, low, tie, l, In.worth_some({MM}, item, so, some), cov, inn, was, t, dir, back, {FILJ}, dl,
    Th.fell_is(6n, e, t, xs, j, far, item, n0, odd, had, n2, dir, back, top, so, l1, ap, Nat.add(M.ones(came), l), Nat.add(M.ones(came), l), 0n, w,
      ((%Equal.sym(+List<Sp.Spot>, {SET(BA,"j",L0)}, {BA}, spot_same({BA}, j, {L0}, l1)) : Pu.Stand(e, None{{}}, _, w)
        s1), (dn, fu)), A.add_zero(Nat.add(M.ones(came), l)), {{==}}))

# ---- The line that starts with a belt ----

def onto_end({V}, +quick: Bool, +fresh: Bool, +due: Dr.Due, +rest: Nat, +k: Nat, +w2: B.Work, +h: Nat, +du: Dr.Due, +fr: Bool, +gl: {GET("xs","j",XH)}, +sol: M.Yes(Ti.solo(Pl.p_kinds(S.h_p(e)), j, item)), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), +sy: Pu.Stand(e, None{{}}, {YH}, w2), +wn: Li.Went(g, {OWE}, {Q}, k, h), +cv: Arr.Covered(h, {Q}, 1n+pp, {LV}), +mn: {{Dr.many(du) == Nat.add(k, Dr.many(due)) : Nat}}, +dn: {{Se.done_of(w2) == Nil{{}} : +List<Nat>}}, +fu: Pu.Fuel(Nat.mul(3n, top), top, w2)) -> {ITK("B.Fill{rest, k, w2}")}:
  +ys = {{{YH} : +List<Sp.Spot>}}
  (h, (ys, (sy, (Ta.outlets_same(Pl.p_outs(S.h_p(e)), xs, 0n, 0n, j, {XH}, {YHH}, gl, {{==}}, ou), (fu, (dn, (Ki.kin_set(item, xs, j, {XH}, {YHH}, gl, {{==}}, {{==}}),
    (grew({MM}, Sp.worth(item), g, h, k, {OWE}, Ta.sum(xs, {IL}), Ta.sum({YH}, {IL}), Dr.many(due), Dr.many(du),
        (%Ga.same_self(item) : {{Nat.add(Ta.sum({YH}, {IL}), Ta.when(_, Nat.add(Nat.mul({Q}, Dr.many(due)), g))) == Nat.add(Ta.sum(xs, {IL}), Ta.when(_, Nat.add(Nat.mul({Q}, Dr.many(du)), h))) : Nat}}
          Ta.sum_set(xs, j, {IL}, {XH}, {YHH}, gl)), mn, went_grew(g, {OWE}, {Q}, k, h, wn)),
      (cv, Ti.limits_solo({YH}, j, item, h, {YHH}, (%Equal.sym(+List<Sp.Spot>, Pl.kinds_of(ys), Pl.p_kinds(S.h_p(e)), Go.stand_kinds(e, None{{}}, ys, w2, sy)) : M.Yes(Ti.solo(_, j, item))
        sol), Ta.get_set(xs, j, {XH}, {YHH}, gl), Ti.lim_own(item, h, h, A.le_refl(h))))))))))))

def onto_is({V}, +z: Pu.Sizes, +entry: Maybe<&2, Nat>, +quick: Bool, +fresh: Bool, +due: Dr.Due, +gl: {GET("xs","j",XH)}, +sol: M.Yes(Ti.solo(Pl.p_kinds(S.h_p(e)), j, item)), +ou: Ta.Outlets(Pl.p_outs(S.h_p(e)), xs, 0n, 0n), f: B.Fill, x: In.Taken(e, t, z, xs, j, item, quick, entry, dir, back, fresh, due, g, top, n, pp, came, dd, f)) -> {ITK("f")}:
  match f:
    case B.Fill{{+rest, +k, +w2}}:
      (+h, x1) = x
      (+du, x2) = x1
      (+fr, x3) = x2
      (sy, x4) = x3
      (hm, x5) = x4
      (wn, x6) = x5
      (cv, x7) = x6
      (mn, x8) = x7
      (dn, fu) = x8
      onto_end({cV}, quick, fresh, due, rest, k, w2, h, du, fr, gl, sol, ou, sy, wn, cv, mn, dn, fu)

# ---- Both ----

def four_owed(+owed: Nat, +m: Nat, +k: Nat, +item: M.Item, +hw: T.Le(owed, Nat.mul(m, k)), +ok: M.Yes(Pl.link_ok(k, item))) -> T.Le(Nat.mul(4n, owed), Nat.mul(m, Sp.worth(item))):
  In.scale_num(owed, m, k, Sp.worth(item), 4n, hw, (%Equal.sym(Nat, Nat.mul(1n, Sp.worth(item)), Sp.worth(item), A.one_mul(Sp.worth(item))) : T.Le(Nat.mul(4n, k), _)
    M.left(Nat.is_le(Nat.mul(4n, k), Sp.worth(item)), Nat.is_le(Nat.add(Pl.brim(k, item, True{{}}), Nat.mul(3n, k)), Nat.add(Nat.mul(Nat.mul(10n, Sp.worth(item)), k), Nat.mul(25n, Sp.worth(item)))), ok)))

law intake_is:
'''
AR=[x for x in V.split(", +")]
args=["lip: Pl.Lip"]+["+"+x.lstrip("+") for x in AR]+["+z: Pu.Sizes","+entry: Maybe<&2, Nat>"]
hyp=["+free: {Sp.r_cap(S.h_r(e)) == Sp.Free{} : Sp.Caps}","+gears: Pu.Gears(S.h_r(e), z)",f"+some: T.Le(1n, {MM})",f"+hw: T.Le({OWE}, Nat.mul({MM}, kk))","+so: M.Yes(Co.solid(item))","+ok: M.Yes(Pl.lip_ok(kk, item, lip))","+gi: Pl.Gives(S.h_parts(e), entry, j, item, lip, dir, back)","+sol: M.Yes(Ti.solo(Pl.p_kinds(S.h_p(e)), Pl.holder(j, lip), item))",f"fr: Mr.Front(xs, j, item, lip, {OWE}, {Q}, g)"]
hyp+=["+"+x for x in re.split(r", \+(?=\w+: )",REST.lstrip("+"))]+[f"+dl: {UN.replace('FF',FILL)}"]
o+="\n".join("  for "+a for a in args+hyp)+f"\n  {ITK(FILL)}\n\n"
names=[re.match(r"\+?(\w+):",a).group(1) for a in args+hyp]
o+=f'''def intake_is({", ".join(names)}):
  match lip:
    case Pl.Onto{{+quick}}:
      (ev, op) = gi
      (+fresh, x1) = fr
      (+due, x2) = x1
      (+gl, ca) = x2
      onto_is({cV}, z, entry, quick, fresh, due, gl, sol, ou, {FILL},
        In.inlet_is(e, t, z, xs, j, item, quick, entry, dir, back, fresh, due, g, top, came, n, pp, l, dd, kk, w, free, gears, some, hw, so, ok, ev, op, gl, ca, st, dn, fu, cov, inn, was, dl))
    case Pl.Thru{{+far}}:
      (+en, +ap) = gi
      (+n0, x1) = fr
      (+odd, x2) = x1
      (+had, x3) = x2
      (+n2, x4) = x3
      (+r, x5) = x4
      (+gl, x6) = x5
      (+gt, x7) = x6
      (tie, low) = x7
      %Equal.sym(Maybe<&2, Nat>, entry, Some{{j}}, en) : {ITK(FILL.replace("t, entry","t, _"))}
      thru_is({cV}, far, n0, odd, had, n2, r, free, some, hw, so, Ho.two_places(Nat.is_eq(j, far), xs, j, far, {L0}, {Tg}, {{==}}, gl, gt, {{==}}, {{==}}), gl, gt, sol, ap, four_owed({OWE}, {MM}, kk, item, hw, ok), low, tie, ou, st, dn, fu, cov, inn, was,
        (%en : {UN.replace("FF",FILL.replace("t, entry","t, _"))}
          dl))
'''
o=o.replace("import ./AutoLine.bend as Li\n","import ./AutoLine.bend as Li\nimport ./AutoMorn.bend as Mr\n",1)
if __name__=="__main__": open(D+'AutoIntake.bend','w').write(o)
