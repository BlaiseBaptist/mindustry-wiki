import Base
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Blocks.bend as B
import ./SharedSize.bend as S
import ./SizesDraw.bend as D

# Which drawings leave no way for coal, sand and silicon, whatever stands on the free cells.
#
# Of each free cell only the kind of its block matters: a node or nothing that carries, an unloader, a bridge
# or phase end that links to nothing, one that links in a direction, or any other block. Open: not chosen yet,
# so it may do what any of them does. A block hands an item to a block beside it, or along its link.

type Role is Data:
  Open{}
  Idle{}
  Oven{}
  Lift{}
  End{}
  Link{d: Game.Rot}
  Any{}

# A place next to another one, or ahead of it, and the way there.
type Pt is Data:
  Pt{d: Game.Rot, c: S.Cell}

# out: how many of its sides lie outside the box.
type Row is Data:
  Row{c: S.Cell, k: Role, near: +List<Pt>, far: +List<Pt>, out: Nat}

# ---- What hands to what ----

# Into a block of kind b, moving in direction d, from a block that is no link. full: it can be a stack, which any
# block takes that a plastanium conveyor faces.
def into(full: Bool, d: Game.Rot, b: Role) -> Bool:
  match b:
    case Open{}:
      True{}
    case Any{}:
      True{}
    case Link{e}:
      full || Bool.not(P.same_rot(d, B.back(e)))
    case Lift{}:
      full
    case End{}:
      full
    case Idle{}:
      False{}
    case Oven{}:
      False{}

# A smelter takes coal and sand only. (A stack of silicon it refuses too, but the lists of Chain.bend don't say so.)
def feeds(raw: Bool, full: Bool, d: Game.Rot, b: Role) -> Bool:
  match b:
    case Oven{}:
      raw || full
    case o:
      into(full, d, o)

# Out of a smelter: an unloader takes anything, silicon goes to other blocks by itself.
def leaves(raw: Bool, d: Game.Rot, b: Role) -> Bool:
  match b:
    case Lift{}:
      True{}
    case Open{}:
      True{}
    case o:
      Bool.not(raw) && into(False{}, d, o)

# From a block of kind a to one of kind b that touches it.
def beside(raw: Bool, a: Role, d: Game.Rot, b: Role) -> Bool:
  match a:
    case Open{}:
      feeds(raw, True{}, d, b)
    case Any{}:
      feeds(raw, True{}, d, b)
    case Lift{}:
      feeds(raw, False{}, d, b)
    case End{}:
      feeds(raw, False{}, d, b)
    case Oven{}:
      leaves(raw, d, b)
    case Link{e}:
      False{}
    case Idle{}:
      False{}

def spans(b: Role) -> Bool:
  match b:
    case Open{}:
      True{}
    case End{}:
      True{}
    case Link{e}:
      True{}
    case o:
      False{}

# Along a link, to a block ahead.
def flies(a: Role, d: Game.Rot, b: Role) -> Bool:
  match a:
    case Open{}:
      spans(b)
    case Link{e}:
      P.same_rot(e, d) && spans(b)
    case o:
      False{}

# Silicon can leave the print here; an item can come in here.
def lets_out(k: Role) -> Bool:
  match k:
    case Idle{}:
      False{}
    case Oven{}:
      False{}
    case Link{e}:
      False{}
    case o:
      True{}

def lets_in(k: Role) -> Bool:
  match k:
    case Idle{}:
      False{}
    case Oven{}:
      False{}
    case Lift{}:
      False{}
    case o:
      True{}

# ---- The flood ----

def pick(yes: Bool, k: Role, rest: Unit -> Role) -> Role:
  match yes:
    case True{}:
      k
    case False{}:
      rest(Unit{})

def kind_at(rs: +List<Row>, +c: S.Cell) -> Role:
  match rs:
    case Nil{}:
      Idle{}
    case Con{Row{b, k, n, f, o}, r}:
      pick(S.same(b, c), k, u => kind_at(r, c))

def nears(ps: +List<Pt>, +raw: Bool, +a: Role, +rs: +List<Row>, +more: +List<S.Cell>) -> +List<S.Cell>:
  match ps:
    case Nil{}:
      more
    case Con{Pt{d, +c}, r}:
      S.keep(beside(raw, a, d, kind_at(rs, c)), c, nears(r, raw, a, rs, more))

def fars(ps: +List<Pt>, +a: Role, +rs: +List<Row>, +more: +List<S.Cell>) -> +List<S.Cell>:
  match ps:
    case Nil{}:
      more
    case Con{Pt{d, +c}, r}:
      S.keep(flies(a, d, kind_at(rs, c)), c, fars(r, a, rs, more))

def from_row(+raw: Bool, +a: Role, near: +List<Pt>, far: +List<Pt>, +rs: +List<Row>, more: +List<S.Cell>) -> +List<S.Cell>:
  nears(near, raw, a, rs, fars(far, a, rs, more))

def either_list(yes: Bool, a: Unit -> +List<S.Cell>, b: Unit -> +List<S.Cell>) -> +List<S.Cell>:
  match yes:
    case True{}:
      a(Unit{})
    case False{}:
      b(Unit{})

# All places that an item at one of `todo` can get to. None: out of fuel.

# Where an item at c goes next.
def next(qs: +List<Row>, +raw: Bool, +rs: +List<Row>, +c: S.Cell, +more: +List<S.Cell>) -> +List<S.Cell>:
  match qs:
    case Nil{}:
      more
    case Con{Row{b, +k, +n, +f, o}, r}:
      either_list(S.same(b, c), u => from_row(raw, k, n, f, rs, more), u => next(r, raw, rs, c, more))

def grow_on(yes: Bool, a: Unit -> Maybe<&2, +List<S.Cell>>, b: Unit -> Maybe<&2, +List<S.Cell>>) -> Maybe<&2, +List<S.Cell>>:
  match yes:
    case True{}:
      a(Unit{})
    case False{}:
      b(Unit{})

def grow(fuel: Nat, todo: +List<S.Cell>, +raw: Bool, +rs: +List<Row>, +seen: +List<S.Cell>) -> Maybe<&2, +List<S.Cell>>:
  match fuel todo:
    case _ Nil{}:
      Some{seen}
    case 0n Con{c, r}:
      None{}
    case 1n++f Con{+c, +r}:
      grow_on(S.has(seen, c), u => grow(f, r, raw, rs, seen), u => grow(f, next(rs, raw, rs, c, r), raw, rs, c <> seen))

# ---- A board: the free cells and the smelters of a drawing ----

# From a tile of side n at a to one of side m at c, as Blocks.touching.
def touch(a: S.Cell, +n: Nat, c: S.Cell, +m: Nat) -> Maybe<&2, Game.Rot>:
  match a c:
    case S.Cell{+px, +py} S.Cell{+qx, +qy}:
      +ox = Nat.is_lt(px, Nat.add(qx, m)) && Nat.is_lt(qx, Nat.add(px, n))
      +oy = Nat.is_lt(py, Nat.add(qy, m)) && Nat.is_lt(qy, Nat.add(py, n))
      M.toward(oy && Nat.is_eq(qx, Nat.add(px, n)), ox && Nat.is_eq(qy, Nat.add(py, n)), oy && Nat.is_eq(Nat.add(qx, m), px), ox && Nat.is_eq(Nat.add(qy, m), py))

def ahead(a: S.Cell, c: S.Cell) -> Maybe<&2, Game.Rot>:
  match a c:
    case S.Cell{+px, +py} S.Cell{+qx, +qy}:
      +ox = Nat.is_eq(px, qx)
      +oy = Nat.is_eq(py, qy)
      M.toward(oy && Nat.is_lt(px, qx), ox && Nat.is_lt(py, qy), oy && Nat.is_lt(qx, px), ox && Nat.is_lt(qy, py))

def put(d: Maybe<&2, Game.Rot>, c: S.Cell, r: +List<Pt>) -> +List<Pt>:
  match d:
    case None{}:
      r
    case Some{e}:
      Pt{e, c} <> r

def touched(cs: +List<S.Cell>, +a: S.Cell, +n: Nat, +m: Nat, +more: +List<Pt>) -> +List<Pt>:
  match cs:
    case Nil{}:
      more
    case Con{+c, r}:
      put(touch(a, n, c, m), c, touched(r, a, n, m, more))

def lined(cs: +List<S.Cell>, +a: S.Cell) -> +List<Pt>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{+c, r}:
      put(ahead(a, c), c, lined(r, a))

def tiles(cs: +List<S.Cell>, +fs: +List<S.Cell>, +ss: +List<S.Cell>, +w: Nat, +h: Nat, +more: +List<Row>) -> +List<Row>:
  match cs:
    case Nil{}:
      more
    case Con{+c, r}:
      Row{c, Open{}, touched(fs, c, 1n, 1n, touched(ss, c, 1n, 2n, Nil{})), lined(fs, c), D.outer_sides(w, h, c)} <> tiles(r, fs, ss, w, h, more)

def ovens(qs: +List<S.Cell>, +fs: +List<S.Cell>) -> +List<Row>:
  match qs:
    case Nil{}:
      Nil{}
    case Con{+s, r}:
      Row{s, Oven{}, touched(fs, s, 2n, 1n, Nil{}), Nil{}, 0n} <> ovens(r, fs)

def unused(cs: +List<S.Cell>, +ss: +List<S.Cell>) -> +List<S.Cell>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{+c, r}:
      S.keep(Bool.not(S.taken(ss, c)), c, unused(r, ss))

def board(+w: Nat, +h: Nat, +ss: +List<S.Cell>) -> +List<Row>:
  +fs = unused(S.cells(w, h), ss)
  tiles(fs, fs, ss, w, h, ovens(ss, fs))

# ---- Nothing can work ----

def fuel() -> Nat:
  200n

# One of these is a tile where silicon gets out.
def exits(+cs: +List<S.Cell>, rs: +List<Row>) -> Bool:
  match rs:
    case Nil{}:
      False{}
    case Con{Row{+c, k, n, f, o}, r}:
      (Nat.is_lt(0n, o) && (lets_out(k) && S.has(cs, c))) || exits(cs, r)

def shut(m: Maybe<&2, +List<S.Cell>>, +rs: +List<Row>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{+cs}:
      Bool.not(exits(cs, rs))

# The silicon of one of these smelters can't leave.
def stuck(ss: +List<S.Cell>, +rs: +List<Row>) -> Bool:
  match ss:
    case Nil{}:
      False{}
    case Con{s, r}:
      shut(grow(fuel(), [s], False{}, rs, Nil{}), rs) || stuck(r, rs)

def every_in(ss: +List<S.Cell>, +cs: +List<S.Cell>) -> Bool:
  match ss:
    case Nil{}:
      True{}
    case Con{s, r}:
      S.has(cs, s) && every_in(r, cs)

def all_in(ss: +List<S.Cell>, m: Maybe<&2, +List<S.Cell>>) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{+cs}:
      every_in(ss, cs)

def count_if(yes: Bool, n: Nat, r: Nat) -> Nat:
  match yes:
    case True{}:
      Nat.add(n, r)
    case False{}:
      r

# The outer sides where an ore could come in and get to every smelter.
def gates(qs: +List<Row>, +ss: +List<S.Cell>, +rs: +List<Row>) -> Nat:
  match qs:
    case Nil{}:
      0n
    case Con{Row{+c, k, n, f, +o}, r}:
      count_if(Nat.is_lt(0n, o) && (lets_in(k) && all_in(ss, grow(fuel(), [c], True{}, rs, Nil{}))), o, gates(r, ss, rs))

def dead(+ss: +List<S.Cell>, +rs: +List<Row>) -> Bool:
  stuck(ss, rs) || Bool.not(Nat.is_le(2n, gates(rs, ss, rs)))

# ---- Every choice ----

type Pick is Data:
  Pick{c: S.Cell, k: Role}

def role_in(ms: +List<Pick>, +c: S.Cell) -> Role:
  match ms:
    case Nil{}:
      Open{}
    case Con{Pick{b, k}, r}:
      pick(S.same(b, c), k, u => role_in(r, c))

# Smelters stay smelters.
def coat(old: Role, new: Role) -> Role:
  match old:
    case Oven{}:
      Oven{}
    case o:
      new

# The board with what is chosen so far.
def paint(bs: +List<Row>, +ms: +List<Pick>) -> +List<Row>:
  match bs:
    case Nil{}:
      Nil{}
    case Con{Row{+c, k, n, f, o}, r}:
      Row{c, coat(k, role_in(ms, c)), n, f, o} <> paint(r, ms)

# cs: the cells still to choose. A link never points out of the box here: such a block counts as any other.
def none(cs: +List<S.Cell>, +ss: +List<S.Cell>, +bs: +List<Row>, +ms: +List<Pick>) -> Bool:
  match cs:
    case Nil{}:
      dead(ss, paint(bs, ms))
    case Con{+c, +r}:
      dead(ss, paint(bs, ms)) ||
        (none(r, ss, bs, Pick{c, Any{}} <> ms) && (none(r, ss, bs, Pick{c, Lift{}} <> ms) && (none(r, ss, bs, Pick{c, End{}} <> ms) &&
        (none(r, ss, bs, Pick{c, Link{Game.East{}}} <> ms) && (none(r, ss, bs, Pick{c, Link{Game.North{}}} <> ms) &&
        (none(r, ss, bs, Pick{c, Link{Game.West{}}} <> ms) && none(r, ss, bs, Pick{c, Link{Game.South{}}} <> ms)))))))

def drop(cs: +List<S.Cell>, +v: S.Cell) -> +List<S.Cell>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{+c, r}:
      S.keep(Bool.not(S.same(c, v)), c, drop(r, v))

# Wherever the node stands.
def no_node(vs: +List<S.Cell>, +fs: +List<S.Cell>, +ss: +List<S.Cell>, +bs: +List<Row>) -> Bool:
  match vs:
    case Nil{}:
      True{}
    case Con{+v, r}:
      none(drop(fs, v), ss, bs, [Pick{v, Idle{}}]) && no_node(r, fs, ss, bs)

# Nothing works on this drawing: every smelter is to get coal and sand from one inlet each and to be rid of its silicon.
def barren(+w: Nat, +h: Nat, +ss: +List<S.Cell>) -> Bool:
  no_node(unused(S.cells(w, h), ss), unused(S.cells(w, h), ss), ss, board(w, h, ss))
