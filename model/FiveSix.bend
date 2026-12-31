import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveBoard.bend as P
import ./FiveGive.bend as Fg
import ./FiveLift.bend as Li
import ./FivePull.bend as Pu
import ./FiveState.bend as F
import ./FourUp.bend as U
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as V
import ./PhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# What the unloader 6 of the print with five smelters does with coal or sand when
# that item has its turn, on numbers: A has room and gets one from the fuller of R
# and H; or R and H share. Its neighbours are A (behind the sorter j), R and H.

# ---- Its three neighbours, in any order ----

type Order is Data:
  ARH{}
  AHR{}
  RAH{}
  RHA{}
  HAR{}
  HRA{}

def pa(+u: Nat) -> B.Partner:
  B.Partner{1n, Game.West{}, u}

def pr(+u: Nat) -> B.Partner:
  B.Partner{3n, Game.East{}, u}

def ph(+u: Nat) -> B.Partner:
  B.Partner{5n, Game.North{}, u}

# ua, ur, uh: how long each has gone unused, in order.
def trio(o: Order, +ua: Nat, +ur: Nat, +uh: Nat) -> +List<B.Partner>:
  match o:
    case ARH{}:
      [pa(ua), pr(ur), ph(uh)]
    case AHR{}:
      [pa(ua), ph(uh), pr(ur)]
    case RAH{}:
      [pr(ur), pa(ua), ph(uh)]
    case RHA{}:
      [pr(ur), ph(uh), pa(ua)]
    case HAR{}:
      [ph(uh), pa(ua), pr(ur)]
    case HRA{}:
      [ph(uh), pr(ur), pa(ua)]

def three(o: Order, +x: B.Stat, +y: B.Stat, +z: B.Stat) -> +List<B.Stat>:
  match o:
    case ARH{}:
      [x, y, z]
    case AHR{}:
      [x, z, y]
    case RAH{}:
      [y, x, z]
    case RHA{}:
      [y, z, x]
    case HAR{}:
      [z, x, y]
    case HRA{}:
      [z, y, x]

def Sorts(+x: B.Stat, +y: B.Stat, +z: B.Stat, +ss: +List<B.Stat>) -> Data:
  Sigma<&2, &2, Order, +o => {ss == three(o, x, y, z) : +List<B.Stat>}>

def sort_yx(b: Bool, c: Bool, +x: B.Stat, +y: B.Stat, +z: B.Stat, +ex: {B.before(z, x) == c : Bool}, +ey: {B.before(z, y) == b : Bool}) -> Sorts(x, y, z, B.insert(z, [y, x])):
  match b c:
    case True{} _:
      %Equal.sym(Bool, B.before(z, y), True{}, ey) : Sorts(x, y, z, B.ins(_, z, y, [x], u => B.insert(z, [x])))
      (HRA{}, {==})
    case False{} True{}:
      %Equal.sym(Bool, B.before(z, y), False{}, ey) : Sorts(x, y, z, B.ins(_, z, y, [x], u => B.insert(z, [x])))
      %Equal.sym(Bool, B.before(z, x), True{}, ex) : Sorts(x, y, z, Con{y, B.ins(_, z, x, Nil{}, u => [z])})
      (RHA{}, {==})
    case False{} False{}:
      %Equal.sym(Bool, B.before(z, y), False{}, ey) : Sorts(x, y, z, B.ins(_, z, y, [x], u => B.insert(z, [x])))
      %Equal.sym(Bool, B.before(z, x), False{}, ex) : Sorts(x, y, z, Con{y, B.ins(_, z, x, Nil{}, u => [z])})
      (RAH{}, {==})

def sort_xy(b: Bool, c: Bool, +x: B.Stat, +y: B.Stat, +z: B.Stat, +ex: {B.before(z, x) == b : Bool}, +ey: {B.before(z, y) == c : Bool}) -> Sorts(x, y, z, B.insert(z, [x, y])):
  match b c:
    case True{} _:
      %Equal.sym(Bool, B.before(z, x), True{}, ex) : Sorts(x, y, z, B.ins(_, z, x, [y], u => B.insert(z, [y])))
      (HAR{}, {==})
    case False{} True{}:
      %Equal.sym(Bool, B.before(z, x), False{}, ex) : Sorts(x, y, z, B.ins(_, z, x, [y], u => B.insert(z, [y])))
      %Equal.sym(Bool, B.before(z, y), True{}, ey) : Sorts(x, y, z, Con{x, B.ins(_, z, y, Nil{}, u => [z])})
      (AHR{}, {==})
    case False{} False{}:
      %Equal.sym(Bool, B.before(z, x), False{}, ex) : Sorts(x, y, z, B.ins(_, z, x, [y], u => B.insert(z, [y])))
      %Equal.sym(Bool, B.before(z, y), False{}, ey) : Sorts(x, y, z, Con{x, B.ins(_, z, y, Nil{}, u => [z])})
      (ARH{}, {==})

def sort_go(b1: Bool, +x: B.Stat, +y: B.Stat, +z: B.Stat, +zx: Bool, +zy: Bool, +ex: {B.before(z, x) == zx : Bool}, +ey: {B.before(z, y) == zy : Bool}) ->
    Sorts(x, y, z, B.insert(z, B.ins(b1, y, x, Nil{}, u => [y]))):
  match b1:
    case True{}:
      sort_yx(zy, zx, x, y, z, ex, ey)
    case False{}:
      sort_xy(zx, zy, x, y, z, ex, ey)

law sort3:
  for +x: B.Stat
  for +y: B.Stat
  for +z: B.Stat
  Sorts(x, y, z, B.sort([x, y, z], Nil{}))

def sort3(x, y, z):
  sort_go(B.before(y, x), x, y, z, B.before(z, x), B.before(z, y), {==}, {==})

# ---- What it remembers after a step ----

# With x and y the two that moved an item: their count starts again.
def fresh(q: Order, +x: Maybe<&2, Nat>, +y: Maybe<&2, Nat>, +ua: Nat, +ur: Nat, +uh: Nat) -> +List<B.Partner>:
  trio(q, B.zero_if(B.is_at(x, 1n) || B.is_at(y, 1n), 1n+ua), B.zero_if(B.is_at(x, 3n) || B.is_at(y, 3n), 1n+ur), B.zero_if(B.is_at(x, 5n) || B.is_at(y, 5n), 1n+uh))

# Each count is kept as the number of smaller ones.
def ranked(+q: Order, +ps: +List<B.Partner>, +va: Nat, +vr: Nat, +vh: Nat) -> +List<B.Partner>:
  trio(q, B.below(ps, va), B.below(ps, vr), B.below(ps, vh))

def ranks_is(q: Order, +va: Nat, +vr: Nat, +vh: Nat) -> {B.ranks(trio(q, va, vr, vh)) == ranked(q, trio(q, va, vr, vh), va, vr, vh) : +List<B.Partner>}:
  match q:
    case ARH{}:
      {==}
    case AHR{}:
      {==}
    case RAH{}:
      {==}
    case RHA{}:
      {==}
    case HAR{}:
      {==}
    case HRA{}:
      {==}

# The three as a step sees them, sorted.
def arranged(o: Order, +q: Order, +t: M.Timing, +l: B.Luck, +cells: +List<B.Cell>, +c: M.Item, +ua: Nat, +ur: Nat, +uh: Nat) -> +List<B.Stat>:
  match o:
    case ARH{}:
      three(q, U.look(P.parts(t, l), cells, 2n, c, pa(ua)), U.look(P.parts(t, l), cells, 2n, c, pr(ur)), U.look(P.parts(t, l), cells, 2n, c, ph(uh)))
    case AHR{}:
      three(q, U.look(P.parts(t, l), cells, 2n, c, pa(ua)), U.look(P.parts(t, l), cells, 2n, c, ph(uh)), U.look(P.parts(t, l), cells, 2n, c, pr(ur)))
    case RAH{}:
      three(q, U.look(P.parts(t, l), cells, 2n, c, pr(ur)), U.look(P.parts(t, l), cells, 2n, c, pa(ua)), U.look(P.parts(t, l), cells, 2n, c, ph(uh)))
    case RHA{}:
      three(q, U.look(P.parts(t, l), cells, 2n, c, pr(ur)), U.look(P.parts(t, l), cells, 2n, c, ph(uh)), U.look(P.parts(t, l), cells, 2n, c, pa(ua)))
    case HAR{}:
      three(q, U.look(P.parts(t, l), cells, 2n, c, ph(uh)), U.look(P.parts(t, l), cells, 2n, c, pa(ua)), U.look(P.parts(t, l), cells, 2n, c, pr(ur)))
    case HRA{}:
      three(q, U.look(P.parts(t, l), cells, 2n, c, ph(uh)), U.look(P.parts(t, l), cells, 2n, c, pr(ur)), U.look(P.parts(t, l), cells, 2n, c, pa(ua)))

def sorts(o: Order, +t: M.Timing, +l: B.Luck, +cells: +List<B.Cell>, +c: M.Item, +ua: Nat, +ur: Nat, +uh: Nat) -> Sigma<&2, &2, Order, +q => {U.sorted(trio(o, ua, ur, uh), P.parts(t, l), cells, 2n, c) == arranged(o, q, t, l, cells, c, ua, ur, uh) : +List<B.Stat>}>:
  match o:
    case ARH{}:
      sort3(U.look(P.parts(t, l), cells, 2n, c, pa(ua)), U.look(P.parts(t, l), cells, 2n, c, pr(ur)), U.look(P.parts(t, l), cells, 2n, c, ph(uh)))
    case AHR{}:
      sort3(U.look(P.parts(t, l), cells, 2n, c, pa(ua)), U.look(P.parts(t, l), cells, 2n, c, ph(uh)), U.look(P.parts(t, l), cells, 2n, c, pr(ur)))
    case RAH{}:
      sort3(U.look(P.parts(t, l), cells, 2n, c, pr(ur)), U.look(P.parts(t, l), cells, 2n, c, pa(ua)), U.look(P.parts(t, l), cells, 2n, c, ph(uh)))
    case RHA{}:
      sort3(U.look(P.parts(t, l), cells, 2n, c, pr(ur)), U.look(P.parts(t, l), cells, 2n, c, ph(uh)), U.look(P.parts(t, l), cells, 2n, c, pa(ua)))
    case HAR{}:
      sort3(U.look(P.parts(t, l), cells, 2n, c, ph(uh)), U.look(P.parts(t, l), cells, 2n, c, pa(ua)), U.look(P.parts(t, l), cells, 2n, c, pr(ur)))
    case HRA{}:
      sort3(U.look(P.parts(t, l), cells, 2n, c, ph(uh)), U.look(P.parts(t, l), cells, 2n, c, pr(ur)), U.look(P.parts(t, l), cells, 2n, c, pa(ua)))

def keeps(o: Order, q: Order, +t: M.Timing, +l: B.Luck, +cells: +List<B.Cell>, +c: M.Item, +x: Maybe<&2, Nat>, +y: Maybe<&2, Nat>, +ua: Nat, +ur: Nat, +uh: Nat) ->
    Sigma<&2, &2, Order, +g => {B.kept(arranged(o, q, t, l, cells, c, ua, ur, uh), x, y) == fresh(g, x, y, ua, ur, uh) : +List<B.Partner>}>:
  match o q:
    case ARH{} ARH{}:
      (ARH{}, {==})
    case ARH{} AHR{}:
      (AHR{}, {==})
    case ARH{} RAH{}:
      (RAH{}, {==})
    case ARH{} RHA{}:
      (RHA{}, {==})
    case ARH{} HAR{}:
      (HAR{}, {==})
    case ARH{} HRA{}:
      (HRA{}, {==})
    case AHR{} ARH{}:
      (AHR{}, {==})
    case AHR{} AHR{}:
      (ARH{}, {==})
    case AHR{} RAH{}:
      (HAR{}, {==})
    case AHR{} RHA{}:
      (HRA{}, {==})
    case AHR{} HAR{}:
      (RAH{}, {==})
    case AHR{} HRA{}:
      (RHA{}, {==})
    case RAH{} ARH{}:
      (RAH{}, {==})
    case RAH{} AHR{}:
      (RHA{}, {==})
    case RAH{} RAH{}:
      (ARH{}, {==})
    case RAH{} RHA{}:
      (AHR{}, {==})
    case RAH{} HAR{}:
      (HRA{}, {==})
    case RAH{} HRA{}:
      (HAR{}, {==})
    case RHA{} ARH{}:
      (RHA{}, {==})
    case RHA{} AHR{}:
      (RAH{}, {==})
    case RHA{} RAH{}:
      (HRA{}, {==})
    case RHA{} RHA{}:
      (HAR{}, {==})
    case RHA{} HAR{}:
      (ARH{}, {==})
    case RHA{} HRA{}:
      (AHR{}, {==})
    case HAR{} ARH{}:
      (HAR{}, {==})
    case HAR{} AHR{}:
      (HRA{}, {==})
    case HAR{} RAH{}:
      (AHR{}, {==})
    case HAR{} RHA{}:
      (ARH{}, {==})
    case HAR{} HAR{}:
      (RHA{}, {==})
    case HAR{} HRA{}:
      (RAH{}, {==})
    case HRA{} ARH{}:
      (HRA{}, {==})
    case HRA{} AHR{}:
      (HAR{}, {==})
    case HRA{} RAH{}:
      (RHA{}, {==})
    case HRA{} RHA{}:
      (RAH{}, {==})
    case HRA{} HAR{}:
      (AHR{}, {==})
    case HRA{} HRA{}:
      (ARH{}, {==})

def After(+x: Maybe<&2, Nat>, +y: Maybe<&2, Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +qs: +List<B.Partner>) -> Data:
  Sigma<&2, &2, Order, +g => {qs == ranked(g, fresh(g, x, y, ua, ur, uh), B.zero_if(B.is_at(x, 1n) || B.is_at(y, 1n), 1n+ua), B.zero_if(B.is_at(x, 3n) || B.is_at(y, 3n), 1n+ur), B.zero_if(B.is_at(x, 5n) || B.is_at(y, 5n), 1n+uh)) : +List<B.Partner>}>

law after_is:
  for +o: Order
  for +t: M.Timing
  for +l: B.Luck
  for +cells: +List<B.Cell>
  for +c: M.Item
  for +x: Maybe<&2, Nat>
  for +y: Maybe<&2, Nat>
  for +ua: Nat
  for +ur: Nat
  for +uh: Nat
  After(x, y, ua, ur, uh, U.after(trio(o, ua, ur, uh), P.parts(t, l), cells, 2n, c, x, y))

def after_go(+o: Order, +q: Order, +t: M.Timing, +l: B.Luck, +cells: +List<B.Cell>, +c: M.Item, +x: Maybe<&2, Nat>, +y: Maybe<&2, Nat>, +ua: Nat, +ur: Nat, +uh: Nat, +e: {U.sorted(trio(o, ua, ur, uh), P.parts(t, l), cells, 2n, c) == arranged(o, q, t, l, cells, c, ua, ur, uh) : +List<B.Stat>},
  k: Sigma<&2, &2, Order, +g => {B.kept(arranged(o, q, t, l, cells, c, ua, ur, uh), x, y) == fresh(g, x, y, ua, ur, uh) : +List<B.Partner>}>) -> After(x, y, ua, ur, uh, B.ranks(B.kept(U.sorted(trio(o, ua, ur, uh), P.parts(t, l), cells, 2n, c), x, y))):
  (+g, +f) = k
  %Equal.sym(+List<B.Stat>, U.sorted(trio(o, ua, ur, uh), P.parts(t, l), cells, 2n, c), arranged(o, q, t, l, cells, c, ua, ur, uh), e) : After(x, y, ua, ur, uh, B.ranks(B.kept(_, x, y)))
  %Equal.sym(+List<B.Partner>, B.kept(arranged(o, q, t, l, cells, c, ua, ur, uh), x, y), fresh(g, x, y, ua, ur, uh), f) : After(x, y, ua, ur, uh, B.ranks(_))
  (g, ranks_is(g, B.zero_if(B.is_at(x, 1n) || B.is_at(y, 1n), 1n+ua), B.zero_if(B.is_at(x, 3n) || B.is_at(y, 3n), 1n+ur), B.zero_if(B.is_at(x, 5n) || B.is_at(y, 5n), 1n+uh)))

def after_sorts(+o: Order, +t: M.Timing, +l: B.Luck, +cells: +List<B.Cell>, +c: M.Item, +x: Maybe<&2, Nat>, +y: Maybe<&2, Nat>, +ua: Nat, +ur: Nat, +uh: Nat,
  k: Sigma<&2, &2, Order, +q => {U.sorted(trio(o, ua, ur, uh), P.parts(t, l), cells, 2n, c) == arranged(o, q, t, l, cells, c, ua, ur, uh) : +List<B.Stat>}>) -> After(x, y, ua, ur, uh, B.ranks(B.kept(U.sorted(trio(o, ua, ur, uh), P.parts(t, l), cells, 2n, c), x, y))):
  (+q, +e) = k
  after_go(o, q, t, l, cells, c, x, y, ua, ur, uh, e, keeps(o, q, t, l, cells, c, x, y, ua, ur, uh))

def after_is(o, t, l, cells, c, x, y, ua, ur, uh):
  after_sorts(o, t, l, cells, c, x, y, ua, ur, uh, sorts(o, t, l, cells, c, ua, ur, uh))

# ---- A smaller count stays smaller ----

def up_or(x: Bool, y: Bool, +u: Nat, +a: Nat, +b: Nat, +h: T.Le(a, b), +ex: {Nat.is_lt(u, a) == x : Bool}, +ey: {Nat.is_lt(u, b) == y : Bool}) -> T.Le(M.ones(x), M.ones(y)):
  match x y:
    case False{} +y:
      A.zero_le(M.ones(y))
    case True{} True{}:
      {==}
    case True{} False{}:
      Empty.absurd(T.Le(1n, 0n), A.true_false(Equal.trans(Bool, True{}, Nat.is_lt(u, b), False{}, Equal.sym(Bool, Nat.is_lt(u, b), True{}, A.lt_le_trans(u, a, b, ex, h)), ey)))

def ones_up(+u: Nat, +a: Nat, +b: Nat, +h: T.Le(a, b)) -> T.Le(M.ones(Nat.is_lt(u, a)), M.ones(Nat.is_lt(u, b))):
  up_or(Nat.is_lt(u, a), Nat.is_lt(u, b), u, a, b, h, {==}, {==})

def below_up(ps: +List<B.Partner>, +a: Nat, +b: Nat, +h: T.Le(a, b)) -> T.Le(B.below(ps, a), B.below(ps, b)):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{to, dir, +u}, +r}:
      A.add_le_add(M.ones(Nat.is_lt(u, a)), M.ones(Nat.is_lt(u, b)), B.below(r, a), B.below(r, b), ones_up(u, a, b, h), below_up(r, a, b, h))

# The one that has count a itself is counted below b, not below a.
def more_on(p: B.Partner, +r: +List<B.Partner>, +a: Nat, +b: Nat, +h: T.Le(1n+a, b), +ih: T.Le(1n+B.below(r, a), B.below(r, b))) -> T.Le(1n+B.below(Con{p, r}, a), B.below(Con{p, r}, b)):
  match p:
    case B.Partner{t, d, +u}:
      T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.V{1n}}}, T.Plus{T.V{2n}, T.V{3n}}}, [T.Claim{T.V{0n}, T.V{2n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{3n}}], [M.ones(Nat.is_lt(u, a)), B.below(r, a), M.ones(Nat.is_lt(u, b)), B.below(r, b)],
        (ones_up(u, a, b, A.le_trans(a, 1n+a, b, A.le_succ(a), h)), (ih, Unit{})), {==})

def below_more(ps: +List<B.Partner>, +to: Nat, +dir: Game.Rot, +a: Nat, +b: Nat, +h: T.Le(1n+a, b), m: U.Of(B.Partner{to, dir, a}, ps)) -> T.Le(1n+B.below(ps, a), B.below(ps, b)):
  match ps:
    case Nil{}:
      Empty.absurd(T.Le(1n+B.below(Nil{}, a), B.below(Nil{}, b)), m)
    case Con{+p, +r}:
      match m:
        case Inl{+q}:
          %Equal.sym(B.Partner, p, B.Partner{to, dir, a}, q) : T.Le(1n+B.below(Con{_, r}, a), B.below(Con{_, r}, b))
          %Equal.sym(Bool, Nat.is_lt(a, a), False{}, A.lt_irrefl(a)) : T.Le(1n+Nat.add(M.ones(_), B.below(r, a)), Nat.add(M.ones(Nat.is_lt(a, b)), B.below(r, b)))
          %Equal.sym(Bool, Nat.is_lt(a, b), True{}, A.lt_of_succ_le(a, b, h)) : T.Le(1n+Nat.add(0n, B.below(r, a)), Nat.add(M.ones(_), B.below(r, b)))
          below_up(r, a, b, A.le_trans(a, 1n+a, b, A.le_succ(a), h))
        case Inr{o}:
          more_on(p, r, a, b, h, below_more(r, to, dir, a, b, h, o))

def of_r(o: Order, +ua: Nat, +ur: Nat, +uh: Nat) -> U.Of(pr(ur), trio(o, ua, ur, uh)):
  match o:
    case ARH{}:
      Inr{Inl{{==}}}
    case AHR{}:
      Inr{Inr{Inl{{==}}}}
    case RAH{}:
      Inl{{==}}
    case RHA{}:
      Inl{{==}}
    case HAR{}:
      Inr{Inr{Inl{{==}}}}
    case HRA{}:
      Inr{Inl{{==}}}

def of_h(o: Order, +ua: Nat, +ur: Nat, +uh: Nat) -> U.Of(ph(uh), trio(o, ua, ur, uh)):
  match o:
    case ARH{}:
      Inr{Inr{Inl{{==}}}}
    case AHR{}:
      Inr{Inl{{==}}}
    case RAH{}:
      Inr{Inr{Inl{{==}}}}
    case RHA{}:
      Inr{Inl{{==}}}
    case HAR{}:
      Inl{{==}}
    case HRA{}:
      Inl{{==}}

def of_a(o: Order, +ua: Nat, +ur: Nat, +uh: Nat) -> U.Of(pa(ua), trio(o, ua, ur, uh)):
  match o:
    case ARH{}:
      Inl{{==}}
    case AHR{}:
      Inl{{==}}
    case RAH{}:
      Inr{Inl{{==}}}
    case RHA{}:
      Inr{Inr{Inl{{==}}}}
    case HAR{}:
      Inr{Inl{{==}}}
    case HRA{}:
      Inr{Inr{Inl{{==}}}}
