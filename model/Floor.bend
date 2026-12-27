import Base
import ../Inventory.bend as Inv
import ./Arith.bend as A
import ./Game.bend as Game

# A lower bound on the area of a print with k running smelters, by counting.
# explore/floor/FLOOR.md has the argument on paper.

# Weighted pigeonhole
# -------------------

# A weight w at the point (x, y). Points are tiles of the plane, or tile
# indices i as (i, 0).
type Mark is Data:
  Mark{x: Nat, y: Nat, w: Nat}

# b ? n : 0
def when(b: Bool, n: Nat) -> Nat:
  match b:
    case False{}:
      0n
    case True{}:
      n

def same(+a: Nat, +b: Nat, c: Nat, d: Nat) -> Bool:
  Bool.and(Nat.is_eq(a, c), Nat.is_eq(b, d))

# The weight the marks put on the point (x, y).
def load(+x: Nat, +y: Nat, ms: +List<Mark>) -> Nat:
  match ms:
    case Nil{}:
      0n
    case Con{Mark{a, b, v}, t}:
      Nat.add(when(same(x, y, a, b), v), load(x, y, t))

def weigh(ms: +List<Mark>) -> Nat:
  match ms:
    case Nil{}:
      0n
    case Con{Mark{a, b, v}, t}:
      Nat.add(v, weigh(t))

# Some mark of dom sits at (x, y).
def found(dom: +List<Mark>, +x: Nat, +y: Nat) -> Bool:
  match dom:
    case Nil{}:
      False{}
    case Con{Mark{a, b, v}, t}:
      Bool.or(same(a, b, x, y), found(t, x, y))

# Every mark of ms sits on a point of dom.
def met(ms: +List<Mark>, +dom: +List<Mark>) -> Bool:
  match ms:
    case Nil{}:
      True{}
    case Con{Mark{a, b, v}, t}:
      Bool.and(found(dom, a, b), met(t, dom))

# Every point of dom carries no more of ms than its own weight.
def fits(dom: +List<Mark>, +ms: +List<Mark>) -> Bool:
  match dom:
    case Nil{}:
      True{}
    case Con{Mark{a, b, v}, t}:
      Bool.and(Nat.is_le(load(a, b, ms), v), fits(t, ms))

# The loads of ms, summed over the points of dom.
def total(dom: +List<Mark>, +ms: +List<Mark>) -> Nat:
  match dom:
    case Nil{}:
      0n
    case Con{Mark{a, b, v}, t}:
      Nat.add(load(a, b, ms), total(t, ms))

# What one mark (x, y, v) adds to total.
def spot(dom: +List<Mark>, +x: Nat, +y: Nat, +v: Nat) -> Nat:
  match dom:
    case Nil{}:
      0n
    case Con{Mark{a, b, w}, t}:
      Nat.add(when(same(a, b, x, y), v), spot(t, x, y, v))

def covers_trans(+a: Nat, +b: Nat, c: Nat, x: Inv.covers(a, b), y: Inv.covers(b, c)) ->
    Inv.covers(a, c):
  match a:
    case 0n:
      Unit{}
    case 1n++p:
      match b:
        case 0n:
          match x:
        case 1n++q:
          match c:
            case 0n:
              match y:
            case 1n+r:
              covers_trans(p, q, r, x, y)

def covers_refl(+a: Nat) -> Inv.covers(a, a):
  match a:
    case 0n:
      Unit{}
    case 1n++p:
      covers_refl(p)

def and_l(a: Bool, -b: Bool, e: {Bool.and(a, b) == True{} : Bool}) -> {a == True{} : Bool}:
  match a:
    case False{}:
      e
    case True{}:
      {==}

def and_r(a: Bool, -b: Bool, e: {Bool.and(a, b) == True{} : Bool}) -> {b == True{} : Bool}:
  match a:
    case False{}:
      Empty.absurd({b == True{} : Bool}, A.false_true(e))
    case True{}:
      e

# (a + b) + (c + d) == (a + c) + (b + d)
def swap4(+a: Nat, +b: Nat, +c: Nat, +d: Nat) ->
    {Nat.add(Nat.add(a, b), Nat.add(c, d)) == Nat.add(Nat.add(a, c), Nat.add(b, d)) : Nat}:
  Equal.trans(Nat, Nat.add(Nat.add(a, b), Nat.add(c, d)), Nat.add(a, Nat.add(b, Nat.add(c, d))),
    Nat.add(Nat.add(a, c), Nat.add(b, d)),
    A.add_assoc(a, b, Nat.add(c, d)),
    Equal.trans(Nat, Nat.add(a, Nat.add(b, Nat.add(c, d))), Nat.add(a, Nat.add(c, Nat.add(b, d))),
      Nat.add(Nat.add(a, c), Nat.add(b, d)),
      Equal.cong(Nat, Nat, n => Nat.add(a, n), Nat.add(b, Nat.add(c, d)), Nat.add(c, Nat.add(b, d)),
        A.add_left_comm(b, c, d)),
      Equal.sym(Nat, Nat.add(Nat.add(a, c), Nat.add(b, d)), Nat.add(a, Nat.add(c, Nat.add(b, d))),
        A.add_assoc(a, c, Nat.add(b, d)))))

# total over one more mark is spot plus the rest.
def split(+dom: +List<Mark>, +x: Nat, +y: Nat, +v: Nat, +ms: +List<Mark>) ->
    {total(dom, Mark{x, y, v} <> ms) == Nat.add(spot(dom, x, y, v), total(dom, ms)) : Nat}:
  match dom:
    case Nil{}:
      {==}
    case Con{Mark{a, b, w}, t}:
      %Equal.sym(Nat, total(t, Mark{x, y, v} <> ms), Nat.add(spot(t, x, y, v), total(t, ms)),
        split(t, x, y, v, ms)) :
        {Nat.add(Nat.add(when(same(a, b, x, y), v), load(a, b, ms)), _) ==
          Nat.add(Nat.add(when(same(a, b, x, y), v), spot(t, x, y, v)),
            Nat.add(load(a, b, ms), total(t, ms))) : Nat}
      swap4(when(same(a, b, x, y), v), load(a, b, ms), spot(t, x, y, v), total(t, ms))

def spot_step(c: Bool, +v: Nat, s: Nat, -h: Bool, e: {Bool.or(c, h) == True{} : Bool},
    ih: {h == True{} : Bool} -> Inv.covers(v, s)) -> Inv.covers(v, Nat.add(when(c, v), s)):
  match c:
    case False{}:
      ih(e)
    case True{}:
      Inv.base(v, s)

# A mark whose point is in dom adds at least its weight to total.
def spot_ge(+dom: +List<Mark>, +x: Nat, +y: Nat, +v: Nat, e: {found(dom, x, y) == True{} : Bool}) ->
    Inv.covers(v, spot(dom, x, y, v)):
  match dom:
    case Nil{}:
      Empty.absurd(Inv.covers(v, 0n), A.false_true(e))
    case Con{Mark{a, b, w}, t}:
      spot_step(same(a, b, x, y), v, spot(t, x, y, v), found(t, x, y), e,
        h => spot_ge(t, x, y, v, h))

# Marks that all sit on points of dom weigh no more than their total there.
def cover(+ms: +List<Mark>, +dom: +List<Mark>, +e: {met(ms, dom) == True{} : Bool}) ->
    Inv.covers(weigh(ms), total(dom, ms)):
  match ms:
    case Nil{}:
      Unit{}
    case Con{Mark{a, b, v}, t}:
      %Equal.sym(Nat, total(dom, Mark{a, b, v} <> t), Nat.add(spot(dom, a, b, v), total(dom, t)),
        split(dom, a, b, v, t)) : Inv.covers(Nat.add(v, weigh(t)), _)
      Inv.combine(v, spot(dom, a, b, v), weigh(t), total(dom, t),
        spot_ge(dom, a, b, v, and_l(found(dom, a, b), met(t, dom), e)),
        cover(t, dom, and_r(found(dom, a, b), met(t, dom), e)))

# If no point is overloaded, the total is at most the weight of dom.
def fit(+dom: +List<Mark>, +ms: +List<Mark>, +e: {fits(dom, ms) == True{} : Bool}) ->
    Inv.covers(total(dom, ms), weigh(dom)):
  match dom:
    case Nil{}:
      Unit{}
    case Con{Mark{a, b, w}, t}:
      Inv.combine(load(a, b, ms), w, total(t, ms), weigh(t),
        A.covers_of_le(load(a, b, ms), w, and_l(Nat.is_le(load(a, b, ms), w), fits(t, ms), e)),
        fit(t, ms, and_r(Nat.is_le(load(a, b, ms), w), fits(t, ms), e)))

# The pigeonhole principle, weighted: marks on the points of dom, no point
# carrying more than its own weight, weigh at most as much as dom.
def pigeon(+ms: +List<Mark>, +dom: +List<Mark>, on: {met(ms, dom) == True{} : Bool},
    room: {fits(dom, ms) == True{} : Bool}) -> Inv.covers(weigh(ms), weigh(dom)):
  covers_trans(weigh(ms), total(dom, ms), weigh(dom), cover(ms, dom, on), fit(dom, ms, room))

# Lists of marks
# --------------

def weigh_append(+xs: +List<Mark>, +ys: +List<Mark>) ->
    {weigh(List.append(&2, Mark, xs, ys)) == Nat.add(weigh(xs), weigh(ys)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{Mark{a, b, v}, t}:
      %Equal.sym(Nat, weigh(List.append(&2, Mark, t, ys)), Nat.add(weigh(t), weigh(ys)),
        weigh_append(t, ys)) : {Nat.add(v, _) == Nat.add(Nat.add(v, weigh(t)), weigh(ys)) : Nat}
      Equal.sym(Nat, Nat.add(Nat.add(v, weigh(t)), weigh(ys)), Nat.add(v, Nat.add(weigh(t), weigh(ys))),
        A.add_assoc(v, weigh(t), weigh(ys)))

# The box
# -------

# The tiles (x, y) with x < w, each of weight 1.
def row(w: Nat, +y: Nat) -> +List<Mark>:
  match w:
    case 0n:
      Nil{}
    case 1n++p:
      Mark{p, y, 1n} <> row(p, y)

# The tiles of a w by h box, each of weight 1.
def box(+w: Nat, h: Nat) -> +List<Mark>:
  match h:
    case 0n:
      Nil{}
    case 1n++p:
      List.append(&2, Mark, row(w, p), box(w, p))

def weigh_row(+w: Nat, +y: Nat) -> {weigh(row(w, y)) == w : Nat}:
  match w:
    case 0n:
      {==}
    case 1n++p:
      A.succ_cong(weigh(row(p, y)), p, weigh_row(p, y))

def weigh_box(+w: Nat, +h: Nat) -> {weigh(box(w, h)) == Nat.mul(h, w) : Nat}:
  match h:
    case 0n:
      {==}
    case 1n++p:
      %Equal.sym(Nat, weigh(List.append(&2, Mark, row(w, p), box(w, p))),
        Nat.add(weigh(row(w, p)), weigh(box(w, p))), weigh_append(row(w, p), box(w, p))) :
        {_ == Nat.add(w, Nat.mul(p, w)) : Nat}
      %Equal.sym(Nat, weigh(row(w, p)), w, weigh_row(w, p)) :
        {Nat.add(_, weigh(box(w, p))) == Nat.add(w, Nat.mul(p, w)) : Nat}
      Equal.cong(Nat, Nat, n => Nat.add(w, n), weigh(box(w, p)), Nat.mul(p, w), weigh_box(w, p))

# The tiles a block covers, each of weight 1.
def foot(b: Game.Block, +x: Nat, +y: Nat) -> +List<Mark>:
  match b:
    case Game.Smelter{}:
      [Mark{x, y, 1n}, Mark{1n+x, y, 1n}, Mark{x, 1n+y, 1n}, Mark{1n+x, 1n+y, 1n}]
    case Game.Conveyor{}:
      [Mark{x, y, 1n}]
    case Game.Titanium{}:
      [Mark{x, y, 1n}]
    case Game.Node{}:
      [Mark{x, y, 1n}]

def cells(ts: +List<Game.Tile>) -> +List<Mark>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{Game.Tile{b, +x, +y, r, ls}, t}:
      List.append(&2, Mark, foot(b, x, y), cells(t))

# A print inside a w by h box whose blocks don't overlap covers at most w * h
# tiles. inside: every covered tile is a tile of the box. apart: no tile of
# the box is covered twice.
def area(+w: Nat, +h: Nat, +ts: +List<Game.Tile>,
    inside: {met(cells(ts), box(w, h)) == True{} : Bool},
    apart: {fits(box(w, h), cells(ts)) == True{} : Bool}) ->
    Inv.covers(weigh(cells(ts)), Nat.mul(h, w)):
  %weigh_box(w, h) : Inv.covers(weigh(cells(ts)), _)
  pigeon(cells(ts), box(w, h), inside, apart)

# Roles
# -----

# What a tile does for the running smelters, as the flow argument assigns it.
# A tile has one role: a belt that carries coal to one smelter can't also
# carry its silicon away (FLOOR.md).
type Role is Data:
  Body{}
  Coal{}
  Sand{}
  Sil{}
  Power{}
  Idle{}

def code(r: Role) -> Nat:
  match r:
    case Body{}:
      0n
    case Coal{}:
      1n
    case Sand{}:
      2n
    case Sil{}:
      3n
    case Power{}:
      4n
    case Idle{}:
      5n

def plays(a: Role, b: Role) -> Bool:
  Nat.is_eq(code(a), code(b))

# Tile i and its successors, weight m where the role is r.
def tally(+r: Role, rs: +List<Role>, +m: Nat, +i: Nat) -> +List<Mark>:
  match rs:
    case Nil{}:
      Nil{}
    case Con{s, t}:
      Mark{i, 0n, when(plays(r, s), m)} <> tally(r, t, m, 1n+i)

# The tiles listed in at, each of weight v.
def asks(at: +List<Nat>, +v: Nat) -> +List<Mark>:
  match at:
    case Nil{}:
      Nil{}
    case Con{i, t}:
      Mark{i, 0n, v} <> asks(t, v)

def weigh_asks(+at: +List<Nat>, +v: Nat) ->
    {weigh(asks(at, v)) == Nat.mul(List.length(&2, Nat, at), v) : Nat}:
  match at:
    case Nil{}:
      {==}
    case Con{i, t}:
      Equal.cong(Nat, Nat, n => Nat.add(v, n), weigh(asks(t, v)),
        Nat.mul(List.length(&2, Nat, t), v), weigh_asks(t, v))

def when_scale(c: Bool, +m: Nat) -> {when(c, m) == Nat.mul(when(c, 1n), m) : Nat}:
  match c:
    case False{}:
      {==}
    case True{}:
      Equal.sym(Nat, Nat.add(m, 0n), m, A.add_zero(m))

def tally_scale(+r: Role, +rs: +List<Role>, +m: Nat, +i: Nat) ->
    {weigh(tally(r, rs, m, i)) == Nat.mul(weigh(tally(r, rs, 1n, i)), m) : Nat}:
  match rs:
    case Nil{}:
      {==}
    case Con{s, t}:
      %Equal.sym(Nat, Nat.mul(Nat.add(when(plays(r, s), 1n), weigh(tally(r, t, 1n, 1n+i))), m),
        Nat.add(Nat.mul(when(plays(r, s), 1n), m), Nat.mul(weigh(tally(r, t, 1n, 1n+i)), m)),
        A.add_mul(when(plays(r, s), 1n), weigh(tally(r, t, 1n, 1n+i)), m)) :
        {Nat.add(when(plays(r, s), m), weigh(tally(r, t, m, 1n+i))) == _ : Nat}
      %Equal.sym(Nat, weigh(tally(r, t, m, 1n+i)), Nat.mul(weigh(tally(r, t, 1n, 1n+i)), m),
        tally_scale(r, t, m, 1n+i)) :
        {Nat.add(when(plays(r, s), m), _) ==
          Nat.add(Nat.mul(when(plays(r, s), 1n), m), Nat.mul(weigh(tally(r, t, 1n, 1n+i)), m)) : Nat}
      Equal.cong(Nat, Nat, n => Nat.add(n, Nat.mul(weigh(tally(r, t, 1n, 1n+i)), m)),
        when(plays(r, s), m), Nat.mul(when(plays(r, s), 1n), m), when_scale(plays(r, s), m))

# Demands at tiles of one role. The listed demands, of weight v each, need a
# tile each (on) and no tile takes more than m of weight, nor any unless its
# role is r (room). Then they weigh no more than m per tile of role r.
def served(+r: Role, +m: Nat, +v: Nat, +rs: +List<Role>, +at: +List<Nat>,
    on: {met(asks(at, v), tally(r, rs, m, 0n)) == True{} : Bool},
    room: {fits(tally(r, rs, m, 0n), asks(at, v)) == True{} : Bool}) ->
    Inv.covers(Nat.mul(List.length(&2, Nat, at), v), Nat.mul(weigh(tally(r, rs, 1n, 0n)), m)):
  %weigh_asks(at, v) : Inv.covers(_, Nat.mul(weigh(tally(r, rs, 1n, 0n)), m))
  %tally_scale(r, rs, m, 0n) : Inv.covers(weigh(asks(at, v)), _)
  pigeon(asks(at, v), tally(r, rs, m, 0n), on, room)

# Roles to tiles
# --------------

def is_smelter(b: Game.Block) -> Bool:
  match b:
    case Game.Smelter{}:
      True{}
    case Game.Conveyor{}:
      False{}
    case Game.Titanium{}:
      False{}
    case Game.Node{}:
      False{}

def suits(b: Game.Block, r: Role) -> Bool:
  match r:
    case Body{}:
      is_smelter(b)
    case Coal{}:
      True{}
    case Sand{}:
      True{}
    case Sil{}:
      True{}
    case Power{}:
      True{}
    case Idle{}:
      True{}

# One role per tile, and only smelters are bodies.
def typed(ts: +List<Game.Tile>, rs: +List<Role>) -> Bool:
  match ts rs:
    case Nil{} Nil{}:
      True{}
    case Nil{} Con{s, u}:
      False{}
    case Con{t, v} Nil{}:
      False{}
    case Con{Game.Tile{b, x, y, o, ls}, v} Con{s, u}:
      Bool.and(suits(b, s), typed(v, u))

# The tiles each role needs: 4 per body, 1 per other active role, from tile i on.
def need_at(+rs: +List<Role>, +i: Nat) -> Nat:
  Nat.add(weigh(tally(Body{}, rs, 4n, i)),
    Nat.add(weigh(tally(Coal{}, rs, 1n, i)),
      Nat.add(weigh(tally(Sand{}, rs, 1n, i)),
        Nat.add(weigh(tally(Sil{}, rs, 1n, i)), weigh(tally(Power{}, rs, 1n, i))))))

def need_one(+s: Role) -> Nat:
  Nat.add(when(plays(Body{}, s), 4n),
    Nat.add(when(plays(Coal{}, s), 1n),
      Nat.add(when(plays(Sand{}, s), 1n),
        Nat.add(when(plays(Sil{}, s), 1n), when(plays(Power{}, s), 1n)))))

def lift(+a1: Nat, +a2: Nat, -l: Nat, +r1: Nat, +r2: Nat, e: {l == Nat.add(r1, r2) : Nat}) ->
    {Nat.add(Nat.add(a1, a2), l) == Nat.add(Nat.add(a1, r1), Nat.add(a2, r2)) : Nat}:
  %Equal.sym(Nat, l, Nat.add(r1, r2), e) : {Nat.add(Nat.add(a1, a2), _) == Nat.add(Nat.add(a1, r1), Nat.add(a2, r2)) : Nat}
  swap4(a1, a2, r1, r2)

def regroup(+a1: Nat, +a2: Nat, +b1: Nat, +b2: Nat, +c1: Nat, +c2: Nat, +d1: Nat, +d2: Nat,
    +e1: Nat, +e2: Nat) ->
    {Nat.add(Nat.add(a1, a2), Nat.add(Nat.add(b1, b2), Nat.add(Nat.add(c1, c2),
      Nat.add(Nat.add(d1, d2), Nat.add(e1, e2))))) ==
     Nat.add(Nat.add(a1, Nat.add(b1, Nat.add(c1, Nat.add(d1, e1)))),
       Nat.add(a2, Nat.add(b2, Nat.add(c2, Nat.add(d2, e2))))) : Nat}:
  lift(a1, a2, Nat.add(Nat.add(b1, b2), Nat.add(Nat.add(c1, c2), Nat.add(Nat.add(d1, d2), Nat.add(e1, e2)))),
    Nat.add(b1, Nat.add(c1, Nat.add(d1, e1))), Nat.add(b2, Nat.add(c2, Nat.add(d2, e2))),
    lift(b1, b2, Nat.add(Nat.add(c1, c2), Nat.add(Nat.add(d1, d2), Nat.add(e1, e2))),
      Nat.add(c1, Nat.add(d1, e1)), Nat.add(c2, Nat.add(d2, e2)),
      lift(c1, c2, Nat.add(Nat.add(d1, d2), Nat.add(e1, e2)), Nat.add(d1, e1), Nat.add(d2, e2),
        swap4(d1, d2, e1, e2))))

def belt_fits(-b: Game.Block, s: Role, n: {is_smelter(b) == False{} : Bool},
    e: {suits(b, s) == True{} : Bool}) -> Inv.covers(need_one(s), 1n):
  match s:
    case Body{}:
      A.false_true(Equal.trans(Bool, False{}, is_smelter(b), True{},
        Equal.sym(Bool, is_smelter(b), False{}, n), e))
    case Coal{}:
      Unit{}
    case Sand{}:
      Unit{}
    case Sil{}:
      Unit{}
    case Power{}:
      Unit{}
    case Idle{}:
      Unit{}

def body_fits(s: Role) -> Inv.covers(need_one(s), 4n):
  match s:
    case Body{}:
      Unit{}
    case Coal{}:
      Unit{}
    case Sand{}:
      Unit{}
    case Sil{}:
      Unit{}
    case Power{}:
      Unit{}
    case Idle{}:
      Unit{}

# A tile covers at least the tiles its role needs.
def one_fits(b: Game.Block, s: Role, -x: Nat, -y: Nat, e: {suits(b, s) == True{} : Bool}) ->
    Inv.covers(need_one(s), weigh(foot(b, x, y))):
  match b:
    case Game.Smelter{}:
      body_fits(s)
    case Game.Conveyor{}:
      belt_fits(Game.Conveyor{}, s, {==}, e)
    case Game.Titanium{}:
      belt_fits(Game.Titanium{}, s, {==}, e)
    case Game.Node{}:
      belt_fits(Game.Node{}, s, {==}, e)

# The tiles the roles need are at most the tiles the print covers.
def needs_fit(+ts: +List<Game.Tile>, +rs: +List<Role>, +i: Nat, +e: {typed(ts, rs) == True{} : Bool}) ->
    Inv.covers(need_at(rs, i), weigh(cells(ts))):
  match ts rs:
    case Nil{} Nil{}:
      Unit{}
    case Nil{} Con{s, u}:
      Empty.absurd(Inv.covers(need_at(s <> u, i), 0n), A.false_true(e))
    case Con{Game.Tile{b, x, y, o, ls}, v} Nil{}:
      Unit{}
    case Con{Game.Tile{b, x, y, o, ls}, v} Con{s, u}:
      %Equal.sym(Nat, weigh(List.append(&2, Mark, foot(b, x, y), cells(v))),
        Nat.add(weigh(foot(b, x, y)), weigh(cells(v))), weigh_append(foot(b, x, y), cells(v))) :
        Inv.covers(need_at(s <> u, i), _)
      %Equal.sym(Nat,
        Nat.add(Nat.add(when(plays(Body{}, s), 4n), weigh(tally(Body{}, u, 4n, 1n+i))),
          Nat.add(Nat.add(when(plays(Coal{}, s), 1n), weigh(tally(Coal{}, u, 1n, 1n+i))),
            Nat.add(Nat.add(when(plays(Sand{}, s), 1n), weigh(tally(Sand{}, u, 1n, 1n+i))),
              Nat.add(Nat.add(when(plays(Sil{}, s), 1n), weigh(tally(Sil{}, u, 1n, 1n+i))),
                Nat.add(when(plays(Power{}, s), 1n), weigh(tally(Power{}, u, 1n, 1n+i))))))),
        Nat.add(need_one(s), need_at(u, 1n+i)),
        regroup(when(plays(Body{}, s), 4n), weigh(tally(Body{}, u, 4n, 1n+i)),
          when(plays(Coal{}, s), 1n), weigh(tally(Coal{}, u, 1n, 1n+i)),
          when(plays(Sand{}, s), 1n), weigh(tally(Sand{}, u, 1n, 1n+i)),
          when(plays(Sil{}, s), 1n), weigh(tally(Sil{}, u, 1n, 1n+i)),
          when(plays(Power{}, s), 1n), weigh(tally(Power{}, u, 1n, 1n+i)))) :
        Inv.covers(_, Nat.add(weigh(foot(b, x, y)), weigh(cells(v))))
      Inv.combine(need_one(s), weigh(foot(b, x, y)), need_at(u, 1n+i), weigh(cells(v)),
        one_fits(b, s, x, y, and_l(suits(b, s), typed(v, u), e)),
        needs_fit(v, u, 1n+i, and_r(suits(b, s), typed(v, u), e)))

# Rounding up
# -----------

# The least o from o0 on with k <= o * m, searching fuel steps.
def least(fuel: Nat, +o: Nat, +m: Nat, +k: Nat) -> Nat:
  match fuel:
    case 0n:
      o
    case 1n+f:
      Bool.pick(Nat, Nat.is_le(k, Nat.mul(o, m)), o, least(f, 1n+o, m, k))

# up(k, m) is k / m rounded up, for m > 0.
def up(+k: Nat, +m: Nat) -> Nat:
  least(k, 0n, m, k)

def strict(+o: Nat, +c: Nat, oc: Inv.covers(o, c), ne: {o == c : Nat} -> Empty) ->
    Inv.covers(1n+o, c):
  match o c:
    case 0n 0n:
      Empty.absurd(Empty, ne({==}))
    case 0n 1n++q:
      Unit{}
    case 1n++p 0n:
      oc
    case 1n++p 1n++q:
      strict(p, q, oc, e => ne(A.succ_cong(p, q, e)))

def least_step(b: Bool, +o: Nat, +c: Nat, -k: Nat, -m: Nat, -rest: Nat,
    eb: {Nat.is_le(k, Nat.mul(o, m)) == b : Bool}, +hit: {Nat.is_le(k, Nat.mul(c, m)) == True{} : Bool},
    oc: Inv.covers(o, c), ih: Inv.covers(1n+o, c) -> Inv.covers(rest, c)) ->
    Inv.covers(Bool.pick(Nat, b, o, rest), c):
  match b:
    case True{}:
      oc
    case False{}:
      ih(strict(o, c, oc, e => A.true_false(Equal.trans(Bool, True{}, Nat.is_le(k, Nat.mul(o, m)), False{},
        Equal.sym(Bool, Nat.is_le(k, Nat.mul(o, m)), True{},
          %Equal.sym(Nat, o, c, e) : {Nat.is_le(k, Nat.mul(_, m)) == True{} : Bool}
          hit),
        eb))))

# The search never passes a c with k <= c * m.
def least_le(fuel: Nat, +o: Nat, +m: Nat, +k: Nat, +c: Nat,
    +hit: {Nat.is_le(k, Nat.mul(c, m)) == True{} : Bool}, oc: Inv.covers(o, c)) ->
    Inv.covers(least(fuel, o, m, k), c):
  match fuel:
    case 0n:
      oc
    case 1n+f:
      least_step(Nat.is_le(k, Nat.mul(o, m)), o, c, k, m, least(f, 1n+o, m, k), {==}, hit, oc,
        x => least_le(f, 1n+o, m, k, c, hit, x))

def up_le(+k: Nat, +m: Nat, +c: Nat, h: Inv.covers(k, Nat.mul(c, m))) -> Inv.covers(up(k, m), c):
  least_le(k, 0n, m, k, c, A.le_of_covers(k, Nat.mul(c, m), h), Unit{})

# The floor
# ---------

# 6k + up(k, 3) + up(k, 14), written as 4k + k + k + up(k, 3) + up(k, 14).
def floor(+k: Nat) -> Nat:
  Nat.add(Nat.mul(k, 4n), Nat.add(k, Nat.add(k, Nat.add(up(k, 3n), up(k, 14n)))))

# served, with the count of demands named k.
def served_k(+r: Role, +m: Nat, +v: Nat, +rs: +List<Role>, +at: +List<Nat>, -k: Nat,
    len: {List.length(&2, Nat, at) == k : Nat},
    on: {met(asks(at, v), tally(r, rs, m, 0n)) == True{} : Bool},
    room: {fits(tally(r, rs, m, 0n), asks(at, v)) == True{} : Bool}) ->
    Inv.covers(Nat.mul(k, v), Nat.mul(weigh(tally(r, rs, 1n, 0n)), m)):
  %len : Inv.covers(Nat.mul(_, v), Nat.mul(weigh(tally(r, rs, 1n, 0n)), m))
  served(r, m, v, rs, at, on, room)

# One demand of weight 1 per running smelter, at most m per tile.
def shared(+r: Role, +m: Nat, +rs: +List<Role>, +at: +List<Nat>, +k: Nat,
    len: {List.length(&2, Nat, at) == k : Nat},
    on: {met(asks(at, 1n), tally(r, rs, m, 0n)) == True{} : Bool},
    room: {fits(tally(r, rs, m, 0n), asks(at, 1n)) == True{} : Bool}) ->
    Inv.covers(k, Nat.mul(weigh(tally(r, rs, 1n, 0n)), m)):
  %A.mul_one(k) : Inv.covers(_, Nat.mul(weigh(tally(r, rs, 1n, 0n)), m))
  served_k(r, m, 1n, rs, at, k, len, on, room)

def body_part(+rs: +List<Role>, +at: +List<Nat>, +k: Nat, len: {List.length(&2, Nat, at) == k : Nat},
    on: {met(asks(at, 4n), tally(Body{}, rs, 4n, 0n)) == True{} : Bool},
    room: {fits(tally(Body{}, rs, 4n, 0n), asks(at, 4n)) == True{} : Bool}) ->
    Inv.covers(Nat.mul(k, 4n), weigh(tally(Body{}, rs, 4n, 0n))):
  %Equal.sym(Nat, weigh(tally(Body{}, rs, 4n, 0n)), Nat.mul(weigh(tally(Body{}, rs, 1n, 0n)), 4n),
    tally_scale(Body{}, rs, 4n, 0n)) : Inv.covers(Nat.mul(k, 4n), _)
  served_k(Body{}, 4n, 4n, rs, at, k, len, on, room)

def one_part(+r: Role, +rs: +List<Role>, +at: +List<Nat>, +k: Nat, len: {List.length(&2, Nat, at) == k : Nat},
    on: {met(asks(at, 1n), tally(r, rs, 1n, 0n)) == True{} : Bool},
    room: {fits(tally(r, rs, 1n, 0n), asks(at, 1n)) == True{} : Bool}) ->
    Inv.covers(k, weigh(tally(r, rs, 1n, 0n))):
  %A.mul_one(weigh(tally(r, rs, 1n, 0n))) : Inv.covers(k, _)
  shared(r, 1n, rs, at, k, len, on, room)

# THE FLOOR. A print in a w by h box (inside, apart) with k running smelters
# has w * h >= floor(k) = 6k + ceil(k/3) + ceil(k/14).
#
# The roles rs give each tile of ts one role (typed). The flow facts are the
# arguments below, one pair per role: `*_on` says each listed tile exists,
# `*_room` caps what one tile can do (FLOOR.md argues each from the port rules):
#   bodies: tile of running smelter j; a smelter tile is one smelter.
#   coals, sands: the inlet carrying smelter j's coal (sand). A belt has one
#     exit and items only leave a belt at its front, so an inlet's items reach
#     one smelter: no tile is the coal inlet of two smelters.
#   sils: a silicon belt next to smelter j. Its front is not a smelter, so it
#     touches at most 3 smelters.
#   nodes: a node powering smelter j: at most 4 by touch and 10 by link.
def bound(+w: Nat, +h: Nat, +ts: +List<Game.Tile>, +rs: +List<Role>, +k: Nat,
    +bodies: +List<Nat>, +coals: +List<Nat>, +sands: +List<Nat>, +sils: +List<Nat>, +nodes: +List<Nat>,
    inside: {met(cells(ts), box(w, h)) == True{} : Bool},
    apart: {fits(box(w, h), cells(ts)) == True{} : Bool},
    roles: {typed(ts, rs) == True{} : Bool},
    nb: {List.length(&2, Nat, bodies) == k : Nat},
    nc: {List.length(&2, Nat, coals) == k : Nat},
    ns: {List.length(&2, Nat, sands) == k : Nat},
    no: {List.length(&2, Nat, sils) == k : Nat},
    np: {List.length(&2, Nat, nodes) == k : Nat},
    body_on: {met(asks(bodies, 4n), tally(Body{}, rs, 4n, 0n)) == True{} : Bool},
    body_room: {fits(tally(Body{}, rs, 4n, 0n), asks(bodies, 4n)) == True{} : Bool},
    coal_on: {met(asks(coals, 1n), tally(Coal{}, rs, 1n, 0n)) == True{} : Bool},
    coal_room: {fits(tally(Coal{}, rs, 1n, 0n), asks(coals, 1n)) == True{} : Bool},
    sand_on: {met(asks(sands, 1n), tally(Sand{}, rs, 1n, 0n)) == True{} : Bool},
    sand_room: {fits(tally(Sand{}, rs, 1n, 0n), asks(sands, 1n)) == True{} : Bool},
    sil_on: {met(asks(sils, 1n), tally(Sil{}, rs, 3n, 0n)) == True{} : Bool},
    sil_room: {fits(tally(Sil{}, rs, 3n, 0n), asks(sils, 1n)) == True{} : Bool},
    node_on: {met(asks(nodes, 1n), tally(Power{}, rs, 14n, 0n)) == True{} : Bool},
    node_room: {fits(tally(Power{}, rs, 14n, 0n), asks(nodes, 1n)) == True{} : Bool}) ->
    Inv.covers(floor(k), Nat.mul(h, w)):
  covers_trans(floor(k), need_at(rs, 0n), Nat.mul(h, w),
    Inv.combine(Nat.mul(k, 4n), weigh(tally(Body{}, rs, 4n, 0n)),
      Nat.add(k, Nat.add(k, Nat.add(up(k, 3n), up(k, 14n)))),
      Nat.add(weigh(tally(Coal{}, rs, 1n, 0n)), Nat.add(weigh(tally(Sand{}, rs, 1n, 0n)),
        Nat.add(weigh(tally(Sil{}, rs, 1n, 0n)), weigh(tally(Power{}, rs, 1n, 0n))))),
      body_part(rs, bodies, k, nb, body_on, body_room),
      Inv.combine(k, weigh(tally(Coal{}, rs, 1n, 0n)), Nat.add(k, Nat.add(up(k, 3n), up(k, 14n))),
        Nat.add(weigh(tally(Sand{}, rs, 1n, 0n)),
          Nat.add(weigh(tally(Sil{}, rs, 1n, 0n)), weigh(tally(Power{}, rs, 1n, 0n)))),
        one_part(Coal{}, rs, coals, k, nc, coal_on, coal_room),
        Inv.combine(k, weigh(tally(Sand{}, rs, 1n, 0n)), Nat.add(up(k, 3n), up(k, 14n)),
          Nat.add(weigh(tally(Sil{}, rs, 1n, 0n)), weigh(tally(Power{}, rs, 1n, 0n))),
          one_part(Sand{}, rs, sands, k, ns, sand_on, sand_room),
          Inv.combine(up(k, 3n), weigh(tally(Sil{}, rs, 1n, 0n)), up(k, 14n),
            weigh(tally(Power{}, rs, 1n, 0n)),
            up_le(k, 3n, weigh(tally(Sil{}, rs, 1n, 0n)),
              shared(Sil{}, 3n, rs, sils, k, no, sil_on, sil_room)),
            up_le(k, 14n, weigh(tally(Power{}, rs, 1n, 0n)),
              shared(Power{}, 14n, rs, nodes, k, np, node_on, node_room)))))),
    covers_trans(need_at(rs, 0n), weigh(cells(ts)), Nat.mul(h, w), needs_fit(ts, rs, 0n, roles),
      area(w, h, ts, inside, apart)))

# The edge
# --------

# The tiles (x, 1..h), each of weight 1.
def col(+x: Nat, h: Nat) -> +List<Mark>:
  match h:
    case 0n:
      Nil{}
    case 1n++p:
      Mark{x, 1n+p, 1n} <> col(x, p)

def weigh_col(+x: Nat, +h: Nat) -> {weigh(col(x, h)) == h : Nat}:
  match h:
    case 0n:
      {==}
    case 1n++p:
      A.succ_cong(weigh(col(x, p)), p, weigh_col(x, p))

# The edge tiles of a (2 + w) by (2 + h) box.
def edge(+w: Nat, +h: Nat) -> +List<Mark>:
  List.append(&2, Mark, row(2n+w, 0n), List.append(&2, Mark, row(2n+w, 1n+h),
    List.append(&2, Mark, col(0n, h), col(1n+w, h))))

def perimeter(+w: Nat, +h: Nat) -> Nat:
  Nat.add(2n+w, Nat.add(2n+w, Nat.add(h, h)))

def weigh_edge(+w: Nat, +h: Nat) -> {weigh(edge(w, h)) == perimeter(w, h) : Nat}:
  %Equal.sym(Nat, weigh(edge(w, h)), Nat.add(weigh(row(2n+w, 0n)), weigh(List.append(&2, Mark, row(2n+w, 1n+h),
    List.append(&2, Mark, col(0n, h), col(1n+w, h))))),
    weigh_append(row(2n+w, 0n), List.append(&2, Mark, row(2n+w, 1n+h),
      List.append(&2, Mark, col(0n, h), col(1n+w, h))))) : {_ == perimeter(w, h) : Nat}
  %Equal.sym(Nat, weigh(List.append(&2, Mark, row(2n+w, 1n+h), List.append(&2, Mark, col(0n, h), col(1n+w, h)))),
    Nat.add(weigh(row(2n+w, 1n+h)), weigh(List.append(&2, Mark, col(0n, h), col(1n+w, h)))),
    weigh_append(row(2n+w, 1n+h), List.append(&2, Mark, col(0n, h), col(1n+w, h)))) :
    {Nat.add(weigh(row(2n+w, 0n)), _) == perimeter(w, h) : Nat}
  %Equal.sym(Nat, weigh(List.append(&2, Mark, col(0n, h), col(1n+w, h))),
    Nat.add(weigh(col(0n, h)), weigh(col(1n+w, h))), weigh_append(col(0n, h), col(1n+w, h))) :
    {Nat.add(weigh(row(2n+w, 0n)), Nat.add(weigh(row(2n+w, 1n+h)), _)) == perimeter(w, h) : Nat}
  %Equal.sym(Nat, weigh(row(2n+w, 0n)), 2n+w, weigh_row(2n+w, 0n)) :
    {Nat.add(_, Nat.add(weigh(row(2n+w, 1n+h)), Nat.add(weigh(col(0n, h)), weigh(col(1n+w, h))))) ==
      perimeter(w, h) : Nat}
  %Equal.sym(Nat, weigh(row(2n+w, 1n+h)), 2n+w, weigh_row(2n+w, 1n+h)) :
    {Nat.add(2n+w, Nat.add(_, Nat.add(weigh(col(0n, h)), weigh(col(1n+w, h))))) == perimeter(w, h) : Nat}
  %Equal.sym(Nat, weigh(col(0n, h)), h, weigh_col(0n, h)) :
    {Nat.add(2n+w, Nat.add(2n+w, Nat.add(_, weigh(col(1n+w, h))))) == perimeter(w, h) : Nat}
  %Equal.sym(Nat, weigh(col(1n+w, h)), h, weigh_col(1n+w, h)) :
    {Nat.add(2n+w, Nat.add(2n+w, Nat.add(h, _))) == perimeter(w, h) : Nat}
  {==}

def is_port(+s: Role) -> Bool:
  Bool.or(plays(Coal{}, s), plays(Sand{}, s))

def keep(c: Bool, +m: Mark, rest: +List<Mark>) -> +List<Mark>:
  match c:
    case False{}:
      rest
    case True{}:
      m <> rest

# The tiles of the inlets: the tiles whose role is Coal or Sand.
def ports(ts: +List<Game.Tile>, rs: +List<Role>) -> +List<Mark>:
  match ts rs:
    case Nil{} _:
      Nil{}
    case Con{t, v} Nil{}:
      Nil{}
    case Con{Game.Tile{b, x, y, o, ls}, v} Con{s, u}:
      keep(is_port(s), Mark{x, y, 1n}, ports(v, u))

def weigh_keep(c: Bool, -x: Nat, -y: Nat, -rest: +List<Mark>) ->
    {weigh(keep(c, Mark{x, y, 1n}, rest)) == Nat.add(when(c, 1n), weigh(rest)) : Nat}:
  match c:
    case False{}:
      {==}
    case True{}:
      {==}

def port_one(s: Role) -> {when(is_port(s), 1n) == Nat.add(when(plays(Coal{}, s), 1n), when(plays(Sand{}, s), 1n)) : Nat}:
  match s:
    case Body{}:
      {==}
    case Coal{}:
      {==}
    case Sand{}:
      {==}
    case Sil{}:
      {==}
    case Power{}:
      {==}
    case Idle{}:
      {==}

# The inlet tiles are the Coal and Sand tiles.
def weigh_ports(+ts: +List<Game.Tile>, +rs: +List<Role>, +i: Nat, +e: {typed(ts, rs) == True{} : Bool}) ->
    {Nat.add(weigh(tally(Coal{}, rs, 1n, i)), weigh(tally(Sand{}, rs, 1n, i))) == weigh(ports(ts, rs)) : Nat}:
  match ts rs:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{s, u}:
      Empty.absurd({Nat.add(weigh(tally(Coal{}, s <> u, 1n, i)), weigh(tally(Sand{}, s <> u, 1n, i))) == 0n : Nat},
        A.false_true(e))
    case Con{Game.Tile{b, x, y, o, ls}, v} Nil{}:
      {==}
    case Con{Game.Tile{b, x, y, o, ls}, v} Con{s, u}:
      %Equal.sym(Nat, weigh(keep(is_port(s), Mark{x, y, 1n}, ports(v, u))),
        Nat.add(when(is_port(s), 1n), weigh(ports(v, u))), weigh_keep(is_port(s), x, y, ports(v, u))) :
        {Nat.add(Nat.add(when(plays(Coal{}, s), 1n), weigh(tally(Coal{}, u, 1n, 1n+i))),
          Nat.add(when(plays(Sand{}, s), 1n), weigh(tally(Sand{}, u, 1n, 1n+i)))) == _ : Nat}
      %Equal.sym(Nat, when(is_port(s), 1n), Nat.add(when(plays(Coal{}, s), 1n), when(plays(Sand{}, s), 1n)),
        port_one(s)) :
        {Nat.add(Nat.add(when(plays(Coal{}, s), 1n), weigh(tally(Coal{}, u, 1n, 1n+i))),
          Nat.add(when(plays(Sand{}, s), 1n), weigh(tally(Sand{}, u, 1n, 1n+i)))) ==
          Nat.add(_, weigh(ports(v, u))) : Nat}
      %weigh_ports(v, u, 1n+i, and_r(suits(b, s), typed(v, u), e)) :
        {Nat.add(Nat.add(when(plays(Coal{}, s), 1n), weigh(tally(Coal{}, u, 1n, 1n+i))),
          Nat.add(when(plays(Sand{}, s), 1n), weigh(tally(Sand{}, u, 1n, 1n+i)))) ==
          Nat.add(Nat.add(when(plays(Coal{}, s), 1n), when(plays(Sand{}, s), 1n)), _) : Nat}
      swap4(when(plays(Coal{}, s), 1n), weigh(tally(Coal{}, u, 1n, 1n+i)),
        when(plays(Sand{}, s), 1n), weigh(tally(Sand{}, u, 1n, 1n+i)))

# THE EDGE. In a (2 + w) by (2 + h) box, with the inlets on its edge (P2) and
# no two on one tile, 2k <= 2(2 + w) + 2h: the box's width plus height is at
# least k + 2. With sides of at most 128, a print runs at most 254 smelters.
def edge_bound(+w: Nat, +h: Nat, +ts: +List<Game.Tile>, +rs: +List<Role>, +k: Nat,
    +coals: +List<Nat>, +sands: +List<Nat>,
    roles: {typed(ts, rs) == True{} : Bool},
    nc: {List.length(&2, Nat, coals) == k : Nat},
    ns: {List.length(&2, Nat, sands) == k : Nat},
    coal_on: {met(asks(coals, 1n), tally(Coal{}, rs, 1n, 0n)) == True{} : Bool},
    coal_room: {fits(tally(Coal{}, rs, 1n, 0n), asks(coals, 1n)) == True{} : Bool},
    sand_on: {met(asks(sands, 1n), tally(Sand{}, rs, 1n, 0n)) == True{} : Bool},
    sand_room: {fits(tally(Sand{}, rs, 1n, 0n), asks(sands, 1n)) == True{} : Bool},
    on_edge: {met(ports(ts, rs), edge(w, h)) == True{} : Bool},
    edge_apart: {fits(edge(w, h), ports(ts, rs)) == True{} : Bool}) ->
    Inv.covers(Nat.add(k, k), perimeter(w, h)):
  %weigh_edge(w, h) : Inv.covers(Nat.add(k, k), _)
  covers_trans(Nat.add(k, k), weigh(ports(ts, rs)), weigh(edge(w, h)),
    %weigh_ports(ts, rs, 0n, roles) : Inv.covers(Nat.add(k, k), _)
    Inv.combine(k, weigh(tally(Coal{}, rs, 1n, 0n)), k, weigh(tally(Sand{}, rs, 1n, 0n)),
      one_part(Coal{}, rs, coals, k, nc, coal_on, coal_room),
      one_part(Sand{}, rs, sands, k, ns, sand_on, sand_room)),
    pigeon(ports(ts, rs), edge(w, h), on_edge, edge_apart))

# Hand-built prints that meet the floor
# -------------------------------------
# These instantiate both theorems, so the kernel checks them, and show the
# floor is reached at k = 1 and k = 2. explore/floor/LAYOUTS.md draws them.

def tile(b: Game.Block, x: Nat, y: Nat, r: Game.Rot) -> Game.Tile:
  Game.Tile{b, x, y, r, []}

# k = 1, 4 by 2: the repository's oven (model/Best.bend), with roles.
def oven() -> +List<Game.Tile>:
  [tile(Game.Smelter{}, 1n, 0n, Game.East{}), tile(Game.Conveyor{}, 0n, 0n, Game.East{}),
   tile(Game.Conveyor{}, 0n, 1n, Game.East{}), tile(Game.Conveyor{}, 3n, 0n, Game.East{}),
   tile(Game.Node{}, 3n, 1n, Game.East{})]

def oven_roles() -> +List<Role>:
  [Body{}, Coal{}, Sand{}, Sil{}, Power{}]

def oven_floor() -> Inv.covers(floor(1n), Nat.mul(2n, 4n)):
  bound(4n, 2n, oven(), oven_roles(), 1n, [0n], [1n], [2n], [3n], [4n],
    {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==},
    {==}, {==})

def oven_edge() -> Inv.covers(2n, perimeter(2n, 0n)):
  edge_bound(2n, 0n, oven(), oven_roles(), 1n, [1n], [2n], {==}, {==}, {==}, {==}, {==}, {==}, {==},
    {==}, {==})

# k = 2, 7 by 2: two ovens facing each other, sharing the outlet (pointing
# south, fed from both sides) and the node (touching both).
def pair() -> +List<Game.Tile>:
  [tile(Game.Smelter{}, 1n, 0n, Game.East{}), tile(Game.Smelter{}, 4n, 0n, Game.East{}),
   tile(Game.Conveyor{}, 0n, 0n, Game.East{}), tile(Game.Conveyor{}, 0n, 1n, Game.East{}),
   tile(Game.Conveyor{}, 6n, 0n, Game.West{}), tile(Game.Conveyor{}, 6n, 1n, Game.West{}),
   tile(Game.Conveyor{}, 3n, 0n, Game.South{}), tile(Game.Node{}, 3n, 1n, Game.East{})]

def pair_roles() -> +List<Role>:
  [Body{}, Body{}, Coal{}, Sand{}, Coal{}, Sand{}, Sil{}, Power{}]

def pair_floor() -> Inv.covers(floor(2n), Nat.mul(2n, 7n)):
  bound(7n, 2n, pair(), pair_roles(), 2n, [0n, 1n], [2n, 4n], [3n, 5n], [6n, 6n], [7n, 7n],
    {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==}, {==},
    {==}, {==})

def pair_edge() -> Inv.covers(4n, perimeter(5n, 0n)):
  edge_bound(5n, 0n, pair(), pair_roles(), 2n, [2n, 4n], [3n, 5n], {==}, {==}, {==}, {==}, {==}, {==},
    {==}, {==}, {==})

# floor(k) at the sizes the report tabulates.
def floor_values() -> {[floor(1n), floor(2n), floor(3n), floor(4n), floor(7n), floor(14n), floor(15n)] ==
    [8n, 14n, 20n, 27n, 46n, 90n, 97n] : List<Nat>}:
  {==}
