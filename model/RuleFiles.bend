import Base
import ../Ceiling.bend as Ceiling
import ../Generate.bend as G
import ../Inventory.bend as I
import ../Objective.bend as Obj
import ../Optimize.bend as Opt
import ../Probe.bend as Probe
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./BlockFile.bend as File
import ./BlockPlace.bend as Pl
import ./Blocks.bend as B
import ./Bytes.bend as Y
import ./Every.bend as E
import ./Files.bend as W
import ./Final.bend as Fi
import ./Finite.bend as F
import ./Game.bend as Game
import ./Home.bend as H
import ./Law.bend as L
import ./Machine.bend as M
import ./Msch.bend as Msch
import ./Ports.bend as P
import ./Rate.bend as R
import ./Rule.bend as Rule
import ./RuleGenerate.bend as RG
import ./RuleHome.bend as RH
import ./Schematic.bend as Sc
import ./Table.bend as Tb
import ./Timing.bend as T
import ./Yield.bend as Yi
import ./Zlib.bend as Z

# One function from a request to the bytes of a blueprint file, with its ports,
# grid links and number of copies, under the official law (Rule.works).
#
# RuleGenerate.generate gives the best design, but a design need not be one that
# a file can give: the format has at most 128 tiles a side, 16384 rows, 16-bit
# positions and 255 links a node. So this file does not turn that design into a
# file. It searches among the files themselves.
#
# Every file that our decoder reads has a sheet (BlockFile.canonical), and the
# format leaves finitely many sheets. The ports, the grid and the inlet rates
# that need trying are finitely many too (Home.settle_by). So for each area,
# number of copies and cost it can be decided whether some file has them and
# works, and Generate.minimize finds the best.
#
# generate(m, q) is the answer and generate_right(m, q) its theorem; neither has
# an open argument. The search is far too slow to run.

# ---- Every sheet the format allows ----

def twin(u: Unit, +n: Nat) -> +List<Nat>:
  [Nat.double(n), 1n+Nat.double(n)]

# The numbers below 2^k.
def numbers(k: Nat) -> +List<Nat>:
  match k:
    case 0n:
      [0n]
    case 1n+j:
      F.flat_map(~Unit, ~Nat, ~Nat, ~(u => +n => twin(u, n)), Unit{}, numbers(j))

def in_twin_next(-n: Nat, -h: Nat, t: F.In(Nat, n, [Nat.double(h), 1n+Nat.double(h)])) ->
    F.In(Nat, 1n+(1n+n), [1n+(1n+Nat.double(h)), 1n+(1n+(1n+Nat.double(h)))]):
  match t:
    case Inl{e}:
      Inl{Equal.cong(Nat, Nat, z => 1n+(1n+z), Nat.double(h), n, e)}
    case Inr{Inl{e}}:
      Inr{Inl{Equal.cong(Nat, Nat, z => 1n+(1n+z), 1n+Nat.double(h), n, e)}}
    case Inr{Inr{no}}:
      Empty.absurd(F.In(Nat, 1n+(1n+n), [1n+(1n+Nat.double(h)), 1n+(1n+(1n+Nat.double(h)))]), no)

def in_twin(n: Nat) -> F.In(Nat, n, [Nat.double(Y.half(n)), 1n+Nat.double(Y.half(n))]):
  match n:
    case 0n:
      Inl{{==}}
    case 1n+p:
      match p:
        case 0n:
          Inr{Inl{{==}}}
        case 1n+j:
          in_twin_next(j, Y.half(j), in_twin(j))

def zero_in(n: Nat, e: M.Yes(Y.is_zero(n))) -> F.In(Nat, n, [0n]):
  match n:
    case 0n:
      Inl{{==}}
    case 1n+p:
      Empty.absurd(F.In(Nat, 1n+p, [0n]), M.clash(e))

def in_numbers(k: Nat, +n: Nat, e: M.Yes(Y.fit(k, n))) -> F.In(Nat, n, numbers(k)):
  match k:
    case 0n:
      zero_in(n, e)
    case 1n++j:
      F.in_flat_map(~Unit, ~Nat, ~Nat, ~(u => +z => twin(u, z)), Unit{}, Y.half(n), n, numbers(j), in_numbers(j, Y.half(n), e), in_twin(n))

# The lists of less than 2^k things of us.
def lists_of(~X: Data, us: +List<X>, +n: Nat) -> +List<+List<X>>:
  F.lists(~X, n, us)

def some_lists(~X: Data, +k: Nat, +us: +List<X>) -> +List<+List<X>>:
  F.flat_map(~(+List<X>), ~Nat, ~(+List<X>), ~(us => +n => lists_of(~X, us, n)), us, numbers(k))

def in_some_lists(~X: Data, +k: Nat, +us: +List<X>, +xs: +List<X>, +e: M.Yes(Y.fit(k, List.length(&2, X, xs))), all: F.All(X, us, xs)) ->
    F.In(+List<X>, xs, some_lists(~X, k, us)):
  +n = List.length(&2, X, xs)
  F.in_flat_map(~(+List<X>), ~Nat, ~(+List<X>), ~(us => +n => lists_of(~X, us, n)), us, n, xs, numbers(k), in_numbers(k, n, e),
    F.in_lists(~X, xs, n, us, F.within(X, xs, n, us, A.le_refl(n), all)))

def plus_of(u: Unit, n: Nat) -> Y.Signed:
  Y.Plus{n}

def minus_of(u: Unit, n: Nat) -> Y.Signed:
  Y.Minus{n}

def shorts(+k: Nat) -> +List<Y.Signed>:
  List.append(&2, Y.Signed, F.map(~Unit, ~Nat, ~Y.Signed, ~plus_of, Unit{}, numbers(k)), F.map(~Unit, ~Nat, ~Y.Signed, ~minus_of, Unit{}, numbers(k)))

# The bounds stay variables in what follows: the kernel must not write out the
# numbers below 2^15.
def plus_in(+k: Nat, +n: Nat, e: M.Yes(Y.fit(k, n))) -> F.In(Y.Signed, Y.Plus{n}, shorts(k)):
  F.in_left(Y.Signed, Y.Plus{n}, F.map(~Unit, ~Nat, ~Y.Signed, ~plus_of, Unit{}, numbers(k)), F.map(~Unit, ~Nat, ~Y.Signed, ~minus_of, Unit{}, numbers(k)),
    F.in_map(~Unit, ~Nat, ~Y.Signed, ~plus_of, Unit{}, n, numbers(k), in_numbers(k, n, e)))

def minus_in(+k: Nat, +n: Nat, e: M.Yes(Y.fit(k, n))) -> F.In(Y.Signed, Y.Minus{n}, shorts(k)):
  F.in_right(Y.Signed, Y.Minus{n}, F.map(~Unit, ~Nat, ~Y.Signed, ~plus_of, Unit{}, numbers(k)), F.map(~Unit, ~Nat, ~Y.Signed, ~minus_of, Unit{}, numbers(k)),
    F.in_map(~Unit, ~Nat, ~Y.Signed, ~minus_of, Unit{}, n, numbers(k), in_numbers(k, n, e)))

def Short(+k: Nat, s: Y.Signed) -> Data:
  match s:
    case Y.Plus{n}:
      M.Yes(Y.fit(k, n))
    case Y.Minus{n}:
      M.Yes(Y.fit(k, n))

def short_is(s: Y.Signed, e: M.Yes(Sc.short_fits(s))) -> Short(15n, s):
  match s:
    case Y.Plus{n}:
      e
    case Y.Minus{n}:
      e

def short_in(+k: Nat, s: Y.Signed, e: Short(k, s)) -> F.In(Y.Signed, s, shorts(k)):
  match s:
    case Y.Plus{+n}:
      plus_in(k, n, e)
    case Y.Minus{+n}:
      minus_in(k, n, e)

def Point() -> Data:
  Y.Two<Y.Signed>

def point_of(u: Unit, p: F.Both(Y.Signed, Y.Signed)) -> Point():
  (a, b) = p
  Y.Two{a, b}

def points(+k: Nat) -> +List<Point()>:
  F.map(~Unit, ~F.Both(Y.Signed, Y.Signed), ~Point(), ~point_of, Unit{}, F.pairs(Y.Signed, Y.Signed, shorts(k), shorts(k)))

def Near(+k: Nat, p: Point()) -> Data:
  match p:
    case Y.Two{a, b}:
      M.Both(Short(k, a), Short(k, b))

def point_is(p: Point(), +e: M.Yes(Sc.point_fits(p))) -> Near(15n, p):
  match p:
    case Y.Two{+a, +b}:
      (short_is(a, M.left(Sc.short_fits(a), Sc.short_fits(b), e)), short_is(b, M.right(Sc.short_fits(a), Sc.short_fits(b), e)))

def point_in(+k: Nat, p: Point(), e: Near(k, p)) -> F.In(Point(), p, points(k)):
  match p:
    case Y.Two{+a, +b}:
      (x, y) = e
      F.in_map(~Unit, ~F.Both(Y.Signed, Y.Signed), ~Point(), ~point_of, Unit{}, (a, b), F.pairs(Y.Signed, Y.Signed, shorts(k), shorts(k)),
        F.in_pairs(Y.Signed, Y.Signed, a, b, shorts(k), shorts(k), short_in(k, a, x), short_in(k, b, y)))

def points_in(ps: +List<Point()>, +e: M.Yes(Sc.points_fit(ps))) -> F.All(Point(), points(15n), ps):
  match ps:
    case Nil{}:
      Unit{}
    case Con{+p, +t}:
      (point_in(15n, p, point_is(p, M.left(Sc.point_fits(p), Sc.points_fit(t), e))), points_in(t, M.right(Sc.point_fits(p), Sc.points_fit(t), e)))

def blocks() -> +List<B.Block>:
  B.Void{} <> E.blocks()

def block_in(b: B.Block) -> F.In(B.Block, b, blocks()):
  match b:
    case B.Void{}:
      Inl{{==}}
    case B.Smelter{}:
      Inr{Inl{{==}}}
    case B.Node{}:
      Inr{Inr{Inl{{==}}}}
    case B.Conveyor{}:
      Inr{Inr{Inr{Inl{{==}}}}}
    case B.Titanium{}:
      Inr{Inr{Inr{Inr{Inl{{==}}}}}}
    case B.Armored{}:
      Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}
    case B.Plastanium{}:
      Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}
    case B.Junction{}:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}
    case B.Bridge{}:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}
    case B.Phase{}:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}}
    case B.Sorter{}:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}}}
    case B.Inverted{}:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}}}}
    case B.Router{}:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}}}}}
    case B.Distributor{}:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}}}}}}
    case B.Overflow{}:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}}}}}}}
    case B.Underflow{}:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}}}}}}}}
    case B.Unloader{}:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}}}}}}}}}
    case B.Driver{}:
      Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inr{Inl{{==}}}}}}}}}}}}}}}}}}}

def Aim() -> Data:
  F.Both(Game.Rot, +List<Point()>)

def Spot() -> Data:
  F.Both(Point(), Aim())

def Made() -> Data:
  F.Both(B.Block, Maybe<&2, M.Item>)

def row_of(u: Unit, p: F.Both(Made(), Spot())) -> File.Row:
  ((b, i), (at, (rot, ls))) = p
  File.Row{b, i, at, rot, ls}

# ps: the points, k: a node has less than 2^k links.
def aims(+ps: +List<Point()>, +k: Nat) -> +List<Aim()>:
  F.pairs(Game.Rot, +List<Point()>, E.rots(), some_lists(~Point(), k, ps))

def spots(+ps: +List<Point()>, +k: Nat) -> +List<Spot()>:
  F.pairs(Point(), Aim(), ps, aims(ps, k))

def mades() -> +List<Made()>:
  F.pairs(B.Block, Maybe<&2, M.Item>, blocks(), E.settings())

def rows(+ps: +List<Point()>, +k: Nat) -> +List<File.Row>:
  F.map(~Unit, ~F.Both(Made(), Spot()), ~File.Row, ~row_of, Unit{}, F.pairs(Made(), Spot(), mades(), spots(ps, k)))

def row_put(+ps: +List<Point()>, +k: Nat, +b: B.Block, +i: Maybe<&2, M.Item>, +at: Point(), +rot: Game.Rot, +ls: +List<Point()>,
  here: F.In(Point(), at, ps), +few: M.Yes(Y.fit(k, List.length(&2, Point(), ls))), all: F.All(Point(), ps, ls)) -> F.In(File.Row, File.Row{b, i, at, rot, ls}, rows(ps, k)):
  F.in_map(~Unit, ~F.Both(Made(), Spot()), ~File.Row, ~row_of, Unit{}, ((b, i), (at, (rot, ls))), F.pairs(Made(), Spot(), mades(), spots(ps, k)),
    F.in_pairs(Made(), Spot(), (b, i), (at, (rot, ls)), mades(), spots(ps, k),
      F.in_pairs(B.Block, Maybe<&2, M.Item>, b, i, blocks(), E.settings(), block_in(b), E.in_settings(i)),
      F.in_pairs(Point(), Aim(), at, (rot, ls), ps, aims(ps, k), here,
        F.in_pairs(Game.Rot, +List<Point()>, rot, ls, E.rots(), some_lists(~Point(), k, ps), E.in_rots(rot), in_some_lists(~Point(), k, ps, ls, few, all)))))

def row_in(r: File.Row, +e: M.Yes(Sc.mark_ok(File.mark(r)))) -> F.In(File.Row, r, rows(points(15n), 8n)):
  match r:
    case File.Row{+b, +i, +at, +rot, +ls}:
      +few = Y.fit(8n, List.length(&2, Point(), ls))
      +two = {M.right(Sc.point_fits(at), few && Sc.points_fit(ls), e) : M.Yes(few && Sc.points_fit(ls))}
      row_put(points(15n), 8n, b, i, at, rot, ls, point_in(15n, at, point_is(at, M.left(Sc.point_fits(at), few && Sc.points_fit(ls), e))),
        M.left(few, Sc.points_fit(ls), two), points_in(ls, M.right(few, Sc.points_fit(ls), two)))

def rows_in(rs: +List<File.Row>, +e: M.Yes(Sc.marks_ok(File.marks(rs)))) -> F.All(File.Row, rows(points(15n), 8n), rs):
  match rs:
    case Nil{}:
      Unit{}
    case Con{+r, +t}:
      +one = Sc.mark_ok(File.mark(r))
      (row_in(r, M.left(one, Sc.marks_ok(File.marks(t)), e)), rows_in(t, M.right(one, Sc.marks_ok(File.marks(t)), e)))

def marks_many(rs: +List<File.Row>) -> {List.length(&2, Sc.Mark, File.marks(rs)) == List.length(&2, File.Row, rs) : Nat}:
  match rs:
    case Nil{}:
      {==}
    case Con{r, t}:
      A.succ_cong(List.length(&2, Sc.Mark, File.marks(t)), List.length(&2, File.Row, t), marks_many(t))

def Sides() -> Data:
  F.Both(Nat, Nat)

def sheet_of(u: Unit, p: F.Both(Sides(), +List<File.Row>)) -> File.Sheet:
  ((w, h), rs) = p
  File.Sheet{w, h, rs}

def sides(+top: Nat) -> +List<Sides()>:
  F.pairs(Nat, Nat, F.below(1n+top), F.below(1n+top))

# top: the longest side, k: less than 2^k rows, us: the rows.
def sheets_of(+top: Nat, +k: Nat, +us: +List<File.Row>) -> +List<File.Sheet>:
  F.map(~Unit, ~F.Both(Sides(), +List<File.Row>), ~File.Sheet, ~sheet_of, Unit{},
    F.pairs(Sides(), +List<File.Row>, sides(top), some_lists(~File.Row, k, us)))

def side_in(+top: Nat, +n: Nat, +e: M.Yes(Nat.is_le(n, top))) -> F.In(Nat, n, F.below(1n+top)):
  F.in_below(1n+top, n, A.le_lt_trans(n, top, 1n+top, e, A.lt_succ(top)))

def sheet_put(+top: Nat, +k: Nat, +us: +List<File.Row>, +w: Nat, +h: Nat, +rs: +List<File.Row>, +a: M.Yes(Nat.is_le(w, top)), +b: M.Yes(Nat.is_le(h, top)),
  +few: M.Yes(Y.fit(k, List.length(&2, File.Row, rs))), all: F.All(File.Row, us, rs)) -> F.In(File.Sheet, File.Sheet{w, h, rs}, sheets_of(top, k, us)):
  F.in_map(~Unit, ~F.Both(Sides(), +List<File.Row>), ~File.Sheet, ~sheet_of, Unit{}, ((w, h), rs), F.pairs(Sides(), +List<File.Row>, sides(top), some_lists(~File.Row, k, us)),
    F.in_pairs(Sides(), +List<File.Row>, (w, h), rs, sides(top), some_lists(~File.Row, k, us),
      F.in_pairs(Nat, Nat, w, h, F.below(1n+top), F.below(1n+top), side_in(top, w, a), side_in(top, h, b)),
      in_some_lists(~File.Row, k, us, rs, few, all)))

# Whatever our decoder reads has its sheet in sheets_of(128, 15, rows): the
# format's limits are at most 128 tiles a side, 16384 rows, positions and link
# offsets below 2^15 either way, and 255 links.
def sheet_in(p: File.Sheet, +ok: M.Yes(File.sheet_ok(p))) -> F.In(File.Sheet, p, sheets_of(Game.max_side(), 15n, rows(points(15n), 8n))):
  match p:
    case File.Sheet{+w, +h, +rs}:
      +ms = File.marks(rs)
      +a = Nat.is_le(w, Game.max_side())
      +b = Nat.is_le(h, Game.max_side())
      +c = Sc.few(List.length(&2, Sc.Mark, ms))
      +d = Sc.marks_ok(ms)
      +e0 = {M.left(a && (b && (c && d)), File.rows_set(rs), ok) : M.Yes(a && (b && (c && d)))}
      +e1 = {M.right(a, b && (c && d), e0) : M.Yes(b && (c && d))}
      +e2 = {M.right(b, c && d, e1) : M.Yes(c && d)}
      sheet_put(Game.max_side(), 15n, rows(points(15n), 8n), w, h, rs, M.left(a, b && (c && d), e0), M.left(b, c && d, e1),
        (%marks_many(rs) : M.Yes(Y.fit(15n, _)); Sc.upto_fits(14n, List.length(&2, Sc.Mark, ms), M.left(c, d, e2))),
        rows_in(rs, M.right(c, d, e2)))

# ---- The ports and grids to try on a print ----

def right_of(b: B.Bounds) -> Nat:
  match b:
    case B.Bounds{l, o, r, p}:
      r

def top_of(b: B.Bounds) -> Nat:
  match b:
    case B.Bounds{l, o, r, p}:
      p

# Every place from 0, 0 to the far corner of the print's box. A file's print may
# lie anywhere, so the box need not start at a fixed corner as in Every.bend.
def zone(+b: B.Bounds, +rates: +List<R.Rate>, +most: Nat) -> E.Zone:
  E.Zone{0n, right_of(b), top_of(b), 0n, 0n, rates, most}

def before_right(b: B.Bounds, +x: Nat, +y: Nat, +i: M.Yes(E.in_box(b, x, y))) -> M.Yes(Nat.is_lt(x, right_of(b))):
  match b:
    case B.Bounds{+l, +o, +r, +p}:
      M.left(Nat.is_lt(x, r), Nat.is_lt(y, p), M.right(Nat.is_le(l, x) && Nat.is_le(o, y), Nat.is_lt(x, r) && Nat.is_lt(y, p), i))

def before_top(b: B.Bounds, +x: Nat, +y: Nat, +i: M.Yes(E.in_box(b, x, y))) -> M.Yes(Nat.is_lt(y, top_of(b))):
  match b:
    case B.Bounds{+l, +o, +r, +p}:
      M.right(Nat.is_lt(x, r), Nat.is_lt(y, p), M.right(Nat.is_le(l, x) && Nat.is_le(o, y), Nat.is_lt(x, r) && Nat.is_lt(y, p), i))

def place_in(+b: B.Bounds, +rates: +List<R.Rate>, +most: Nat, +x: Nat, +y: Nat, +i: M.Yes(E.in_box(b, x, y))) ->
    F.In(Game.Link, Game.Link{x, y}, E.places(zone(b, rates, most))):
  E.in_places(0n, right_of(b), top_of(b), 0n, 0n, rates, most, x, y, A.zero_le(x), before_right(b, x, y, i), A.zero_le(y), before_top(b, x, y, i))

def spot_in(+ts: +List<B.Tile>, +rates: +List<R.Rate>, +most: Nat, +x: Nat, +y: Nat, e: M.Yes(E.some_spot(B.find(ts, 0n, x, y)))) ->
    F.In(Game.Link, Game.Link{x, y}, E.places(zone(B.bounds(ts), rates, most))):
  place_in(B.bounds(ts), rates, most, x, y, E.found_box(ts, 0n, x, y, B.bounds(ts), E.in_bounds(ts), e))

def inlet_in(+ts: +List<B.Tile>, +rates: +List<R.Rate>, +most: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: R.Rate,
  known: M.Yes(E.rate_in(rates, rate)), p: M.Yes(E.some_spot(B.find(ts, 0n, x, y))) & M.Yes(B.is_input(item))) ->
    F.In(P.Inlet, P.Inlet{x, y, from, item, rate}, E.all_inlets(zone(B.bounds(ts), rates, most))):
  (some, input) = p
  E.in_all_inlets(zone(B.bounds(ts), rates, most), x, y, from, item, rate, spot_in(ts, rates, most, x, y, some), input, known)

def inlets_in(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +rates: +List<R.Rate>, +most: Nat, +ok: M.Yes(B.inlets_ok(ins, ts, B.bounds(ts))),
  +known: M.Yes(E.rates_in(ins, rates))) -> F.All(P.Inlet, E.all_inlets(zone(B.bounds(ts), rates, most)), ins):
  match ins:
    case Nil{}:
      Unit{}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +rest}:
      +b = B.bounds(ts)
      +one = B.inlet_at(B.find(ts, 0n, x, y), b, x, y, from, item, rate)
      (inlet_in(ts, rates, most, x, y, from, item, rate, M.left(E.rate_in(rates, rate), E.rates_in(rest, rates), known),
        E.inlet_facts(B.find(ts, 0n, x, y), b, x, y, from, item, rate, M.left(one, B.inlets_ok(rest, ts, b), ok))),
       inlets_in(rest, ts, rates, most, M.right(one, B.inlets_ok(rest, ts, b), ok), M.right(E.rate_in(rates, rate), E.rates_in(rest, rates), known)))

def in_inlet_lists(+ins: +List<P.Inlet>, +ts: +List<B.Tile>, +rates: +List<R.Rate>, +coal: R.Rate, +sand: R.Rate, +e: Nat,
  +ok: M.Yes(B.inlets_ok(ins, ts, B.bounds(ts))), +known: M.Yes(E.rates_in(ins, rates)), mc: M.Yes(B.minimal(B.inlets_of(ins, M.Coal{}), M.share(coal, e))),
  ms: M.Yes(B.minimal(B.inlets_of(ins, M.Sand{}), M.share(sand, e)))) ->
    F.In(+List<P.Inlet>, ins, E.inlet_lists(zone(B.bounds(ts), rates, Nat.add(E.most_inlets(coal), E.most_inlets(sand))))):
  +most = Nat.add(E.most_inlets(coal), E.most_inlets(sand))
  +us = E.all_inlets(zone(B.bounds(ts), rates, most))
  F.in_lists(~P.Inlet, ins, most, us, F.within(P.Inlet, ins, most, us,
    (%Equal.sym(Nat, List.length(&2, P.Inlet, ins), Nat.add(B.inlets_of(ins, M.Coal{}), B.inlets_of(ins, M.Sand{})), E.inlets_count(ins, ts, B.bounds(ts), ok)) :
        M.Yes(Nat.is_le(_, most))
     A.add_le_add(B.inlets_of(ins, M.Coal{}), E.most_inlets(coal), B.inlets_of(ins, M.Sand{}), E.most_inlets(sand),
       E.minimal_most(B.inlets_of(ins, M.Coal{}), coal, e, mc), E.minimal_most(B.inlets_of(ins, M.Sand{}), sand, e, ms))),
    inlets_in(ins, ts, rates, most, ok, known)))

def outlets_in(outs: +List<P.Outlet>, +ts: +List<B.Tile>, +rates: +List<R.Rate>, +most: Nat, +ok: M.Yes(B.outlets_ok(outs, ts, B.bounds(ts)))) ->
    F.All(P.Outlet, E.all_outlets(zone(B.bounds(ts), rates, most)), outs):
  match outs:
    case Nil{}:
      Unit{}
    case Con{P.Outlet{+x, +y, +dir}, +rest}:
      +b = B.bounds(ts)
      +one = B.outlet_at(B.find(ts, 0n, x, y), b, x, y, dir)
      (E.in_all_outlets(zone(b, rates, most), x, y, dir,
        spot_in(ts, rates, most, x, y, E.outlet_spot(B.find(ts, 0n, x, y), b, x, y, dir, M.left(one, B.outlets_ok(rest, ts, b), ok)))),
       outlets_in(rest, ts, rates, most, M.right(one, B.outlets_ok(rest, ts, b), ok)))

def in_outlet_lists(+outs: +List<P.Outlet>, +ts: +List<B.Tile>, +rates: +List<R.Rate>, +most: Nat, +ok: M.Yes(B.outlets_ok(outs, ts, B.bounds(ts))),
  +far: M.Yes(B.apart(E.sinks(outs, B.shift(ts))))) -> F.In(+List<P.Outlet>, outs, E.outlet_lists(zone(B.bounds(ts), rates, most))):
  +us = E.all_outlets(zone(B.bounds(ts), rates, most))
  E.in_packs(~P.Outlet, ~E.new_outlet, outs, List.length(&2, P.Outlet, us), us,
    F.within(P.Outlet, outs, List.length(&2, P.Outlet, us), us,
      E.short(P.Outlet, outs, us, outlets_in(outs, ts, rates, most, ok), E.outlets_apart(outs, B.shift(ts), far)),
      outlets_in(outs, ts, rates, most, ok)),
    E.outlet_tails(outs, E.outlets_apart(outs, B.shift(ts), far)))

def grid_in(ks: +List<Game.Link>, +ts: +List<B.Tile>, +rates: +List<R.Rate>, +most: Nat, +ok: M.Yes(B.all_nodes(ks, ts))) ->
    F.All(Game.Link, E.places(zone(B.bounds(ts), rates, most)), ks):
  match ks:
    case Nil{}:
      Unit{}
    case Con{Game.Link{+x, +y}, +rest}:
      +one = B.is_some(B.is_node_spot(B.find(ts, 0n, x, y)))
      (spot_in(ts, rates, most, x, y, E.node_spot(B.find(ts, 0n, x, y), M.left(one, B.all_nodes(rest, ts), ok))),
       grid_in(rest, ts, rates, most, M.right(one, B.all_nodes(rest, ts), ok)))

def in_grids(+ks: +List<Game.Link>, +ts: +List<B.Tile>, +rates: +List<R.Rate>, +most: Nat, +ok: M.Yes(B.all_nodes(ks, ts)), +sep: M.Yes(P.distinct(ks))) ->
    F.In(+List<Game.Link>, ks, E.grids(zone(B.bounds(ts), rates, most))):
  +us = E.places(zone(B.bounds(ts), rates, most))
  E.in_packs(~Game.Link, ~E.new_link, ks, List.length(&2, Game.Link, us), us,
    F.within(Game.Link, ks, List.length(&2, Game.Link, us), us,
      E.short(Game.Link, ks, us, grid_in(ks, ts, rates, most, ok), E.grid_distinct(ks, sep)),
      grid_in(ks, ts, rates, most, ok)), E.grid_tails(ks, sep))

# The ports of a legal print, with inlet rates from a list, are in the lists.
def ports_at(+wanted: R.Rate, +coal: R.Rate, +sand: R.Rate, +e: Nat, +rates: +List<R.Rate>, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>,
  +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +known: M.Yes(E.rates_in(ins, rates)),
  +ok: M.Yes(B.legal(B.Design{B.Layout{w, h, ts}, ins, outs, grid}, M.split(R.Request{wanted, coal, sand}, e)))) ->
    F.In(E.Ports(), (ins, (outs, grid)), E.port_lists(zone(B.bounds(ts), rates, Nat.add(E.most_inlets(coal), E.most_inlets(sand))))):
  +d = {B.Design{B.Layout{w, h, ts}, ins, outs, grid} : B.Design}
  +q = {M.split(R.Request{wanted, coal, sand}, e) : R.Request}
  +most = Nat.add(E.most_inlets(coal), E.most_inlets(sand))
  +b = B.bounds(ts)
  +z = {zone(b, rates, most) : E.Zone}
  +pl = {M.left(B.placed(d), B.ports_ok(d, q), ok) : M.Yes(B.placed(d))}
  +po = {M.right(B.placed(d), B.ports_ok(d, q), ok) : M.Yes(B.ports_ok(d, q))}
  +site = {M.right(B.all_modelled(ts), B.apart(B.places_of(B.site(d))), pl) : M.Yes(B.apart(B.places_of(B.site(d))))}
  +us = B.shift(ts)
  +ld = B.leads(ins, us, B.tlen(us))
  +dr = B.drains(outs, us)
  +t3 = List.append(&2, B.Tile, B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr))
  +t2 = List.append(&2, B.Tile, B.drain_extra(dr), t3)
  +t1 = List.append(&2, B.Tile, B.extra_of(ld), t2)
  +voids = E.apart_back(B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr), E.apart_back(B.drain_extra(dr), t3,
    E.apart_back(B.extra_of(ld), t2, E.apart_back(us, t1, site))))
  +far = {(%E.sinks_are(outs, us) : M.Yes(B.apart(_)); voids) : M.Yes(B.apart(E.sinks(outs, us)))}
  +c1 = Nat.is_lt(0n, B.smelters(ts))
  +c2 = B.some_outlet(outs)
  +c3 = B.inlets_ok(ins, ts, b)
  +c4 = B.outlets_ok(outs, ts, b)
  +c5 = R.is_le(P.total(ins, M.Coal{}), M.share(coal, e))
  +c6 = R.is_le(P.total(ins, M.Sand{}), M.share(sand, e))
  +c7 = B.minimal(B.inlets_of(ins, M.Coal{}), M.share(coal, e))
  +c8 = B.minimal(B.inlets_of(ins, M.Sand{}), M.share(sand, e))
  +c9 = B.some_link(grid)
  +c10 = P.distinct(grid)
  +c11 = B.all_nodes(grid, ts)
  +p1 = M.right(B.box_ok(b), c1 && (c2 && (c3 && (c4 && (c5 && (c6 && (c7 && (c8 && (c9 && (c10 && c11))))))))), po)
  +p2 = M.right(c1, c2 && (c3 && (c4 && (c5 && (c6 && (c7 && (c8 && (c9 && (c10 && c11)))))))), p1)
  +p3 = M.right(c2, c3 && (c4 && (c5 && (c6 && (c7 && (c8 && (c9 && (c10 && c11))))))), p2)
  +p4 = M.right(c3, c4 && (c5 && (c6 && (c7 && (c8 && (c9 && (c10 && c11)))))), p3)
  +p5 = M.right(c4, c5 && (c6 && (c7 && (c8 && (c9 && (c10 && c11))))), p4)
  +p6 = M.right(c5, c6 && (c7 && (c8 && (c9 && (c10 && c11)))), p5)
  +p7 = M.right(c6, c7 && (c8 && (c9 && (c10 && c11))), p6)
  +p8 = M.right(c7, c8 && (c9 && (c10 && c11)), p7)
  +p9 = M.right(c8, c9 && (c10 && c11), p8)
  +p10 = M.right(c9, c10 && c11, p9)
  F.in_pairs(+List<P.Inlet>, E.Outside(), ins, (outs, grid), E.inlet_lists(z), E.outsides(z),
    in_inlet_lists(ins, ts, rates, coal, sand, e, M.left(c3, c4 && (c5 && (c6 && (c7 && (c8 && (c9 && (c10 && c11)))))), p3), known,
      M.left(c7, c8 && (c9 && (c10 && c11)), p7), M.left(c8, c9 && (c10 && c11), p8)),
    F.in_pairs(+List<P.Outlet>, +List<Game.Link>, outs, grid, E.outlet_lists(z), E.grids(z),
      in_outlet_lists(outs, ts, rates, most, M.left(c4, c5 && (c6 && (c7 && (c8 && (c9 && (c10 && c11))))), p4), far),
      in_grids(grid, ts, rates, most, M.right(c10, c11, p10), M.left(c10, c11, p10))))

# The zone of a print in n copies: the rates are those that Home.settle gives.
def zone_for(+q: R.Request, +n: Nat, +l: B.Layout) -> E.Zone:
  zone(B.bounds(Pl.tiles(l)), H.rate_table(q, n), E.slots(q))

def settled_ports(q: R.Request, l: B.Layout, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +n: Nat, +pos: E.Pos(n),
  +ok: M.Yes(L.legal(B.Design{l, ins, outs, grid}, H.share_of(q, n))), +ok2: M.Yes(L.legal(B.Design{l, H.settle(ins, H.share_of(q, n)), outs, grid}, H.share_of(q, n)))) ->
    F.In(E.Ports(), (H.settle(ins, H.share_of(q, n)), (outs, grid)), E.port_lists(zone_for(q, n, l))):
  match q l:
    case R.Request{+w, +cb, +sb} B.Layout{+lw, +lh, +ts}:
      +q0 = {R.Request{w, cb, sb} : R.Request}
      +j = Nat.sub(n, 1n)
      +s = H.share_of(q0, n)
      +d = {B.Design{B.Layout{lw, lh, ts}, ins, outs, grid} : B.Design}
      +po = M.right(B.placed(d), B.ports_ok(d, s), H.budget_legal(q0, d, n, ok))
      +c = M.share(cb, j)
      +b = M.share(sb, j)
      +a = M.share(w, j)
      ports_at(w, cb, sb, j, H.rate_table(q0, n), lw, lh, ts, H.settle(ins, s), outs, grid,
        H.toned_in(ins, q0, E.slots(q0), n, j, H.others(ins, M.Coal{}), H.others(ins, M.Sand{}), H.real_ok(ins, ts, B.bounds(ts), E.port_three(ts, ins, outs, grid, c, b, a, lw, lh, po)),
          H.under(n, n, pos, A.le_refl(n)),
          H.few_others(ins, M.Coal{}, cb, j, E.slots(q0), E.port_seven(ts, ins, outs, grid, c, b, a, lw, lh, po), A.le_add_r(E.most_inlets(cb), E.most_inlets(sb))),
          H.few_others(ins, M.Sand{}, sb, j, E.slots(q0), E.port_eight(ts, ins, outs, grid, c, b, a, lw, lh, po), A.le_add_l(E.most_inlets(cb), E.most_inlets(sb)))),
        H.budget_legal(q0, B.Design{B.Layout{lw, lh, ts}, H.settle(ins, s), outs, grid}, n, ok2))

# ---- A legal print has a tile ----

def sub_pos(l: Nat, r: Nat, e: M.Yes(Nat.is_lt(l, r))) -> M.Yes(Nat.is_lt(0n, Nat.sub(r, l))):
  match l r:
    case 0n 0n:
      e
    case 0n 1n+k:
      {==}
    case 1n+j 0n:
      Empty.absurd(M.Yes(Nat.is_lt(0n, Nat.sub(0n, 1n+j))), M.clash(e))
    case 1n+j 1n+k:
      sub_pos(j, k, e)

def box_open(b: B.Bounds, +x: Nat, +y: Nat, +i: M.Yes(E.in_box(b, x, y))) -> M.Yes(Nat.is_lt(0n, Pl.box_area(b))):
  match b:
    case B.Bounds{+l, +o, +r, +p}:
      +i1 = M.left(Nat.is_le(l, x) && Nat.is_le(o, y), Nat.is_lt(x, r) && Nat.is_lt(y, p), i)
      +i2 = M.right(Nat.is_le(l, x) && Nat.is_le(o, y), Nat.is_lt(x, r) && Nat.is_lt(y, p), i)
      A.mul_pos(Nat.sub(r, l), Nat.sub(p, o),
        sub_pos(l, r, A.le_lt_trans(l, x, r, M.left(Nat.is_le(l, x), Nat.is_le(o, y), i1), M.left(Nat.is_lt(x, r), Nat.is_lt(y, p), i2))),
        sub_pos(o, p, A.le_lt_trans(o, y, p, M.right(Nat.is_le(l, x), Nat.is_le(o, y), i1), M.right(Nat.is_lt(x, r), Nat.is_lt(y, p), i2))))

def tiles_open(ts: +List<B.Tile>, some: M.Yes(Nat.is_lt(0n, B.smelters(ts)))) -> M.Yes(Nat.is_lt(0n, Pl.box_area(B.bounds(ts)))):
  match ts:
    case Nil{}:
      Empty.absurd(M.Yes(Nat.is_lt(0n, Pl.box_area(B.bounds(Nil{})))), M.clash(some))
    case Con{B.Tile{+k, +x, +y, +rot, +item, +to, +ks}, +rest}:
      +t = {B.Tile{k, x, y, rot, item, to, ks} : B.Tile}
      +b = B.bounds(t <> rest)
      box_open(b, x, y, E.held_box(b, k, x, y, rot, item, to, ks, M.left(E.held(b, t), E.all_held(rest, b), E.in_bounds(t <> rest))))

def legal_open(l: B.Layout, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +q: R.Request, +ok: M.Yes(B.legal(B.Design{l, ins, outs, grid}, q))) ->
    M.Yes(Nat.is_lt(0n, Pl.area(l))):
  match l q:
    case B.Layout{+w, +h, +ts} R.Request{+x, +cb, +sb}:
      +d = {B.Design{B.Layout{w, h, ts}, ins, outs, grid} : B.Design}
      +po = {M.right(B.placed(d), B.ports_ok(d, R.Request{x, cb, sb}), ok) : M.Yes(B.ports_ok(d, R.Request{x, cb, sb}))}
      +b = B.bounds(ts)
      +more = B.some_outlet(outs) && (B.inlets_ok(ins, ts, b) && (B.outlets_ok(outs, ts, b) && (R.is_le(P.total(ins, M.Coal{}), cb) && (R.is_le(P.total(ins, M.Sand{}), sb) &&
        (B.minimal(B.inlets_of(ins, M.Coal{}), cb) && (B.minimal(B.inlets_of(ins, M.Sand{}), sb) && (B.some_link(grid) && (P.distinct(grid) && B.all_nodes(grid, ts)))))))))
      +c1 = Nat.is_lt(0n, B.smelters(ts))
      tiles_open(ts, M.left(c1, more, M.right(B.box_ok(b), c1 && more, po)))

# ---- What a file is worth, from its bytes ----

# How files are measured, and the request.
def Task() -> Data:
  F.Both(W.Measure, R.Request)

def request_of(r: Task()) -> R.Request:
  (m, q) = r
  q

# The bytes are a blueprint file.
def placed(+x: +List<U32>) -> Type:
  &l:B.Layout -> {File.decode(x) == Some{l} : File.Print()}

# The official law in the form that Files.bend takes.
def official(q: R.Request, d: B.Design, n: Nat) -> Type:
  +a = q
  +b = d
  +c = n
  Rule.works(a, b, c)

# With some ports and some grid links, n copies of what the file builds meet the
# official law. (Files.Counts, for some ports and grid.)
def serves(+q: R.Request, +x: +List<U32>, +n: Nat) -> Type:
  &ins:+List<P.Inlet> -> &outs:+List<P.Outlet> -> &grid:+List<Game.Link> -> &l:B.Layout -> W.Counts(official, q, W.Entry{x, ins, outs, grid, n}, l)

def box(m: W.Measure, +l: B.Layout) -> B.Bounds:
  match m:
    case W.Own{}:
      B.bounds(Pl.tiles(l))
    case W.Built{}:
      B.bounds(Pl.tiles(Pl.built(l)))

def span_x(b: B.Bounds) -> Nat:
  match b:
    case B.Bounds{l, o, r, p}:
      Nat.sub(r, l)

def span_y(b: B.Bounds) -> Nat:
  match b:
    case B.Bounds{l, o, r, p}:
      Nat.sub(p, o)

def wide_in(+m: W.Measure, l: File.Print()) -> Nat:
  match l:
    case None{}:
      0n
    case Some{+a}:
      span_x(box(m, a))

def high_in(+m: W.Measure, l: File.Print()) -> Nat:
  match l:
    case None{}:
      0n
    case Some{+a}:
      span_y(box(m, a))

def items_in(+m: W.Measure, l: File.Print()) -> Nat:
  match l:
    case None{}:
      0n
    case Some{+a}:
      W.cost(m, a)

def measure_of(r: Task()) -> W.Measure:
  (m, q) = r
  m

# Bytes that are no file measure 0.
def wide(+m: W.Measure, +x: +List<U32>) -> Nat:
  wide_in(m, File.decode(x))

def high(+m: W.Measure, +x: +List<U32>) -> Nat:
  high_in(m, File.decode(x))

def items(+m: W.Measure, +x: +List<U32>) -> Nat:
  items_in(m, File.decode(x))

def box_spans(b: B.Bounds) -> {Nat.mul(span_x(b), span_y(b)) == Pl.box_area(b) : Nat}:
  match b:
    case B.Bounds{l, o, r, p}:
      {==}

def box_is(m: W.Measure, +l: B.Layout) -> {Nat.mul(span_x(box(m, l)), span_y(box(m, l))) == W.area(m, l) : Nat}:
  match m:
    case W.Own{}:
      Equal.trans(Nat, Nat.mul(span_x(B.bounds(Pl.tiles(l))), span_y(B.bounds(Pl.tiles(l)))), Pl.box_area(B.bounds(Pl.tiles(l))), Pl.area(l),
        box_spans(B.bounds(Pl.tiles(l))), Equal.sym(Nat, Pl.area(l), Pl.box_area(B.bounds(Pl.tiles(l))), Pl.area_of(l)))
    case W.Built{}:
      +k = {Pl.built(l) : B.Layout}
      Equal.trans(Nat, Nat.mul(span_x(B.bounds(Pl.tiles(k))), span_y(B.bounds(Pl.tiles(k)))), Pl.box_area(B.bounds(Pl.tiles(k))), Pl.area(k),
        box_spans(B.bounds(Pl.tiles(k))), Equal.sym(Nat, Pl.area(k), Pl.box_area(B.bounds(Pl.tiles(k))), Pl.area_of(k)))

def size_is(+m: W.Measure, +x: +List<U32>, +l: B.Layout, +e: {File.decode(x) == Some{l} : File.Print()}) -> {Nat.mul(wide(m, x), high(m, x)) == W.area(m, l) : Nat}:
  %Equal.sym(File.Print(), File.decode(x), Some{l}, e) : {Nat.mul(wide_in(m, _), high_in(m, _)) == W.area(m, l) : Nat}
  box_is(m, l)

def items_is(+m: W.Measure, +x: +List<U32>, +l: B.Layout, +e: {File.decode(x) == Some{l} : File.Print()}) -> {items(m, x) == W.cost(m, l) : Nat}:
  %Equal.sym(File.Print(), File.decode(x), Some{l}, e) : {items_in(m, _) == W.cost(m, l) : Nat}
  {==}

# n copies of some file, each of a tiles, cost c in all and serve the request.
def Has(+r: Task(), a: Nat, n: Nat, c: Nat) -> Type:
  Opt.feasible(Task(), r, x => placed(x), t => x => k => serves(request_of(t), x, k), {x => wide(measure_of(r), x) : +List<U32> -> Nat}, {x => high(measure_of(r), x) : +List<U32> -> Nat}, {x => items(measure_of(r), x) : +List<U32> -> Nat}, a, n, c)

# What a file with these ports builds is no larger than the file, so a file that
# works has a tile either way it is measured.
def works_open(+m: W.Measure, +q: R.Request, +l: B.Layout, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +n: Nat,
  +ok: M.Yes(L.legal(Pl.pasted(l, ins, outs, grid), H.share_of(q, n)))) -> M.Yes(Nat.is_lt(0n, W.area(m, l))):
  +d = {Pl.pasted(l, ins, outs, grid) : B.Design}
  A.lt_le_trans(0n, Fi.area(d), W.area(m, l),
    (%Equal.sym(Nat, Fi.area(d), Pl.area(Pl.layout(d)), W.design_area(d)) : M.Yes(Nat.is_lt(0n, _));
     legal_open(Pl.built(l), ins, outs, grid, H.share_of(q, n), H.budget_legal(q, d, n, ok))),
    W.no_larger(m, l, ins, outs, grid))

def has_file(+m: W.Measure, +q: R.Request, +x: +List<U32>, +l: B.Layout, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +n: Nat,
  +e: {File.decode(x) == Some{l} : File.Print()}, +pos: M.Yes(Nat.is_lt(0n, n)), +open: M.Yes(Nat.is_lt(0n, W.area(m, l))), w: Rule.works(q, Pl.pasted(l, ins, outs, grid), n)) ->
    Has((m, q), W.area(m, l), n, Nat.mul(n, W.cost(m, l))):
  +s = {size_is(m, x, l, e) : {Nat.mul(wide(m, x), high(m, x)) == W.area(m, l) : Nat}}
  (x, (pos, (((l, e), (%Equal.sym(Nat, Nat.mul(wide(m, x), high(m, x)), W.area(m, l), s) : M.Yes(Nat.is_lt(0n, _)); open)),
    ((ins, (outs, (grid, (l, (e, (pos, w)))))),
     (Equal.sym(Nat, Nat.mul(wide(m, x), high(m, x)), W.area(m, l), s),
      %Equal.sym(Nat, items(m, x), W.cost(m, l), items_is(m, x, l, e)) : {Nat.mul(n, W.cost(m, l)) == Nat.mul(n, _) : Nat}
      {==})))))

# ---- The finite list ----

# A sheet with its ports and grid.
def Case() -> Data:
  F.Both(File.Sheet, E.Ports())

def case_of(p: File.Sheet, s: E.Ports()) -> Case():
  (p, s)

def Copies() -> Data:
  F.Both(R.Request, Nat)

def ports_for(r: Copies(), +p: File.Sheet) -> +List<E.Ports()>:
  (+q, +n) = r
  E.port_lists(zone_for(q, n, Pl.built(File.settle(p))))

def cases_on(r: Copies(), +p: File.Sheet) -> +List<Case()>:
  F.map(~File.Sheet, ~E.Ports(), ~Case(), ~case_of, p, ports_for(r, p))

# us: the sheets.
def cases(+q: R.Request, +n: Nat, +us: +List<File.Sheet>) -> +List<Case()>:
  F.flat_map(~Copies(), ~File.Sheet, ~Case(), ~(r => +p => cases_on(r, p)), (q, n), us)

def in_cases(+q: R.Request, +n: Nat, +us: +List<File.Sheet>, +p: File.Sheet, +s: E.Ports(), a: F.In(File.Sheet, p, us),
  b: F.In(E.Ports(), s, E.port_lists(zone_for(q, n, Pl.built(File.settle(p)))))) -> F.In(Case(), (p, s), cases(q, n, us)):
  F.in_flat_map(~Copies(), ~File.Sheet, ~Case(), ~(r => +t => cases_on(r, t)), (q, n), p, (p, s), us, a,
    F.in_map(~File.Sheet, ~E.Ports(), ~Case(), ~case_of, p, s, E.port_lists(zone_for(q, n, Pl.built(File.settle(p)))), b))

# The part of a case that is a plain test: the format can say the sheet, and n
# copies have the area a and the cost c.
def meets(+m: W.Measure, +a: Nat, +n: Nat, +c: Nat, +p: File.Sheet) -> Bool:
  File.sheet_ok(p) && (Nat.is_lt(0n, n) && (Nat.is_lt(0n, W.area(m, File.settle(p))) && (Nat.is_eq(W.area(m, File.settle(p)), a) && Nat.is_eq(Nat.mul(n, W.cost(m, File.settle(p))), c))))

def case_design(k: Case()) -> B.Design:
  (+p, (ins, (outs, grid))) = k
  Pl.pasted(File.settle(p), ins, outs, grid)

def case_sheet(k: Case()) -> File.Sheet:
  (p, s) = k
  p

def Fits(+m: W.Measure, +q: R.Request, +a: Nat, +n: Nat, +c: Nat, +k: Case()) -> Type:
  M.Yes(meets(m, a, n, c, case_sheet(k))) & Rule.works(q, case_design(k), n)

def yes_of(-X: Type, -Y: Type, p: X & Y) -> X:
  (x, y) = p
  x

def works_go(+q: R.Request, +d: B.Design, +n: Nat, t: M.Yes(L.legal(d, H.share_of(q, n))) | (M.Yes(L.legal(d, H.share_of(q, n))) -> Empty)) ->
    Rule.works(q, d, n) | (Rule.works(q, d, n) -> Empty):
  match t:
    case Inl{+ok}:
      RH.works_if(q, d, n, ok, S.any_decided(q, d, n))
    case Inr{no}:
      Inr{w => no(yes_of(M.Yes(L.legal(d, H.share_of(q, n))), S.keeps_any(L.Filed{}, q, d, n), w))}

def works_test(+q: R.Request, +d: B.Design, +n: Nat) -> Rule.works(q, d, n) | (Rule.works(q, d, n) -> Empty):
  works_go(q, d, n, RH.is_test(L.legal(d, H.share_of(q, n))))

def fits_with(+m: W.Measure, +q: R.Request, +a: Nat, +n: Nat, +c: Nat, +k: Case(), +yes: M.Yes(meets(m, a, n, c, case_sheet(k))),
  t: Rule.works(q, case_design(k), n) | (Rule.works(q, case_design(k), n) -> Empty)) -> Fits(m, q, a, n, c, k) | (Fits(m, q, a, n, c, k) -> Empty):
  match t:
    case Inl{w}:
      Inl{(yes, w)}
    case Inr{no}:
      Inr{f => no(RH.other_of(M.Yes(meets(m, a, n, c, case_sheet(k))), Rule.works(q, case_design(k), n), f))}

def fits_go(+m: W.Measure, +q: R.Request, +a: Nat, +n: Nat, +c: Nat, +k: Case(), t: M.Yes(meets(m, a, n, c, case_sheet(k))) | (M.Yes(meets(m, a, n, c, case_sheet(k))) -> Empty)) ->
    Fits(m, q, a, n, c, k) | (Fits(m, q, a, n, c, k) -> Empty):
  match t:
    case Inl{+yes}:
      fits_with(m, q, a, n, c, k, yes, works_test(q, case_design(k), n))
    case Inr{no}:
      Inr{f => no(yes_of(M.Yes(meets(m, a, n, c, case_sheet(k))), Rule.works(q, case_design(k), n), f))}

def Hunt(+m: W.Measure, +q: R.Request, +a: Nat, +n: Nat, +c: Nat, +ks: +List<Case()>) -> Type:
  (&k:Case() -> Fits(m, q, a, n, c, k)) | (@k:Case() -> F.In(Case(), k, ks) -> Fits(m, q, a, n, c, k) -> Empty)

def hunt_first(+m: W.Measure, +q: R.Request, +a: Nat, +n: Nat, +c: Nat, +h: Case(), +t: +List<Case()>, no: Fits(m, q, a, n, c, h) -> Empty,
  more: @k:Case() -> F.In(Case(), k, t) -> Fits(m, q, a, n, c, k) -> Empty, +k: Case(), i: F.In(Case(), k, h <> t), f: Fits(m, q, a, n, c, k)) -> Empty:
  match i:
    case Inl{e}:
      no(%Equal.sym(Case(), h, k, e) : Fits(m, q, a, n, c, _); f)
    case Inr{r}:
      more(k, r, f)

def hunt_step(+m: W.Measure, +q: R.Request, +a: Nat, +n: Nat, +c: Nat, +h: Case(), +t: +List<Case()>, one: Fits(m, q, a, n, c, h) | (Fits(m, q, a, n, c, h) -> Empty),
  rest: Hunt(m, q, a, n, c, t)) -> Hunt(m, q, a, n, c, h <> t):
  match one rest:
    case Inl{f} o:
      Inl{(h, f)}
    case Inr{no} Inl{found}:
      Inl{found}
    case Inr{no} Inr{more}:
      Inr{+k => i => f => hunt_first(m, q, a, n, c, h, t, no, more, k, i, f)}

def hunt(+m: W.Measure, +q: R.Request, +a: Nat, +n: Nat, +c: Nat, ks: +List<Case()>) -> Hunt(m, q, a, n, c, ks):
  match ks:
    case Nil{}:
      Inr{k => i => f => i}
    case Con{+h, +t}:
      hunt_step(m, q, a, n, c, h, t, fits_go(m, q, a, n, c, h, RH.is_test(meets(m, a, n, c, case_sheet(h)))), hunt(m, q, a, n, c, t))

# ---- Every file is in the list ----

def meets_of(+m: W.Measure, +n: Nat, +p: File.Sheet, +ok: M.Yes(File.sheet_ok(p)), +pos: M.Yes(Nat.is_lt(0n, n)), +open: M.Yes(Nat.is_lt(0n, W.area(m, File.settle(p))))) ->
    M.Yes(meets(m, W.area(m, File.settle(p)), n, Nat.mul(n, W.cost(m, File.settle(p))), p)):
  +a = W.area(m, File.settle(p))
  +c = Nat.mul(n, W.cost(m, File.settle(p)))
  M.joined(File.sheet_ok(p), Nat.is_lt(0n, n) && (Nat.is_lt(0n, a) && (Nat.is_eq(a, a) && Nat.is_eq(c, c))), ok,
    M.joined(Nat.is_lt(0n, n), Nat.is_lt(0n, a) && (Nat.is_eq(a, a) && Nat.is_eq(c, c)), pos,
      M.joined(Nat.is_lt(0n, a), Nat.is_eq(a, a) && Nat.is_eq(c, c), open,
        M.joined(Nat.is_eq(a, a), Nat.is_eq(c, c), A.is_eq_refl(a), A.is_eq_refl(c)))))

# With the rates that Home.settle gives, the ports are in the list and the print
# still works.
def Listed(+m: W.Measure, +q: R.Request, +a: Nat, +n: Nat, +c: Nat, +ks: +List<Case()>) -> Type:
  &k:Case() -> F.In(Case(), k, ks) & Fits(m, q, a, n, c, k)

def list_settled(+m: W.Measure, +q: R.Request, +us: +List<File.Sheet>, +p: File.Sheet, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +n: Nat,
  here: F.In(File.Sheet, p, us), +ok: M.Yes(File.sheet_ok(p)), +pos: M.Yes(Nat.is_lt(0n, n)), +legal: M.Yes(L.legal(Pl.pasted(File.settle(p), ins, outs, grid), H.share_of(q, n))),
  s: H.Stands_by(RH.Works, q, H.with_rates(Pl.pasted(File.settle(p), ins, outs, grid), H.share_of(q, n)), n)) ->
    Listed(m, q, W.area(m, File.settle(p)), n, Nat.mul(n, W.cost(m, File.settle(p))), cases(q, n, us)):
  (same, +legal2, w) = s
  +l = {File.settle(p) : B.Layout}
  +qs = {H.settle(ins, H.share_of(q, n)) : +List<P.Inlet>}
  ((p, (qs, (outs, grid))),
   (in_cases(q, n, us, p, (qs, (outs, grid)), here, settled_ports(q, Pl.built(l), ins, outs, grid, n, pos, legal, legal2)),
    (meets_of(m, n, p, ok, pos, works_open(m, q, l, ins, outs, grid, n, legal)), w)))

def list_sheet(+m: W.Measure, +q: R.Request, +us: +List<File.Sheet>, +p: File.Sheet, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +n: Nat,
  here: F.In(File.Sheet, p, us), +ok: M.Yes(File.sheet_ok(p)), +pos: M.Yes(Nat.is_lt(0n, n)), w: Rule.works(q, Pl.pasted(File.settle(p), ins, outs, grid), n)) ->
    Listed(m, q, W.area(m, File.settle(p)), n, Nat.mul(n, W.cost(m, File.settle(p))), cases(q, n, us)):
  (+legal, k) = w
  +d = {Pl.pasted(File.settle(p), ins, outs, grid) : B.Design}
  list_settled(m, q, us, p, ins, outs, grid, n, here, ok, pos, legal,
    H.settle_by(~RH.Works, ~(+x => +y => +z => v => RH.works_strict(x, y, z, v)), ~(+x => +y => +z => +o => v => RH.works_settled(x, y, z, o, v)), q, d, n, H.wants(q, d, n, legal), legal, (legal, k)))

# us holds every sheet that the format allows.
def Full(+us: +List<File.Sheet>) -> Type:
  @p:File.Sheet -> M.Yes(File.sheet_ok(p)) -> F.In(File.Sheet, p, us)

def Sheeted(+x: +List<U32>, +l: B.Layout) -> Type:
  &p:File.Sheet -> M.Yes(File.sheet_ok(p)) & ({File.settle(p) == l : B.Layout} & {File.decode(File.encode_sheet(p)) == File.decode(x) : File.Print()})

def list_layout(+m: W.Measure, +q: R.Request, +us: +List<File.Sheet>, full: Full(us), +x: +List<U32>, +l: B.Layout, s: Sheeted(x, l), +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +n: Nat,
  +pos: M.Yes(Nat.is_lt(0n, n)), w: Rule.works(q, Pl.pasted(l, ins, outs, grid), n)) -> Listed(m, q, W.area(m, l), n, Nat.mul(n, W.cost(m, l)), cases(q, n, us)):
  (+p, (+ok, (+same, back))) = s
  %same : Listed(m, q, W.area(m, _), n, Nat.mul(n, W.cost(m, _)), cases(q, n, us))
  list_sheet(m, q, us, p, ins, outs, grid, n, full(p, ok), ok, pos,
    (%Equal.sym(B.Layout, File.settle(p), l, same) : Rule.works(q, Pl.pasted(_, ins, outs, grid), n); w))

# Whatever scores a file of any bytes has, some case of the list has them too.
def list_file(+m: W.Measure, +q: R.Request, +us: +List<File.Sheet>, full: Full(us), +a: Nat, +n: Nat, +c: Nat, h: Has((m, q), a, n, c)) -> Listed(m, q, a, n, c, cases(q, n, us)):
  (+x, (+pos, (legal, ((+ins, (+outs, (+grid, (+l, (+e, (pos2, w)))))), (ea, ec))))) = h
  %Equal.trans(Nat, W.area(m, l), Nat.mul(wide(m, x), high(m, x)), a, Equal.sym(Nat, Nat.mul(wide(m, x), high(m, x)), W.area(m, l), size_is(m, x, l, e)),
      Equal.sym(Nat, a, Nat.mul(wide(m, x), high(m, x)), ea)) : Listed(m, q, _, n, c, cases(q, n, us))
  %Equal.trans(Nat, Nat.mul(n, W.cost(m, l)), Nat.mul(n, items(m, x)), c, Equal.cong(Nat, Nat, z => Nat.mul(n, z), W.cost(m, l), items(m, x), Equal.sym(Nat, items(m, x), W.cost(m, l), items_is(m, x, l, e))),
      Equal.sym(Nat, c, Nat.mul(n, items(m, x)), ec)) : Listed(m, q, W.area(m, l), n, _, cases(q, n, us))
  list_layout(m, q, us, full, x, l, File.canonical(x, l, e), ins, outs, grid, n, pos, w)

# A case that fits is a file.
def case_put(+m: W.Measure, +q: R.Request, +a: Nat, +n: Nat, +c: Nat, +p: File.Sheet, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>,
  f: Fits(m, q, a, n, c, (p, (ins, (outs, grid))))) -> Has((m, q), a, n, c):
  (+yes, w) = f
  +l = {File.settle(p) : B.Layout}
  +t1 = File.sheet_ok(p)
  +t2 = Nat.is_lt(0n, n)
  +t3 = Nat.is_lt(0n, W.area(m, l))
  +t4 = Nat.is_eq(W.area(m, l), a)
  +t5 = Nat.is_eq(Nat.mul(n, W.cost(m, l)), c)
  +y1 = {M.right(t1, t2 && (t3 && (t4 && t5)), yes) : M.Yes(t2 && (t3 && (t4 && t5)))}
  +y2 = {M.right(t2, t3 && (t4 && t5), y1) : M.Yes(t3 && (t4 && t5))}
  +y3 = {M.right(t3, t4 && t5, y2) : M.Yes(t4 && t5)}
  %A.eq_of_is_eq(W.area(m, l), a, M.left(t4, t5, y3)) : Has((m, q), _, n, c)
  %A.eq_of_is_eq(Nat.mul(n, W.cost(m, l)), c, M.right(t4, t5, y3)) : Has((m, q), W.area(m, l), n, _)
  has_file(m, q, File.encode_sheet(p), l, ins, outs, grid, n, File.round_sheet(p, M.left(t1, t2 && (t3 && (t4 && t5)), yes)), M.left(t2, t3 && (t4 && t5), y1), M.left(t3, t4 && t5, y2), w)

def case_file(+m: W.Measure, +q: R.Request, +a: Nat, +n: Nat, +c: Nat, k: Case(), f: Fits(m, q, a, n, c, k)) -> Has((m, q), a, n, c):
  (p, (ins, (outs, grid))) = k
  case_put(m, q, a, n, c, p, ins, outs, grid, f)

def refute(+m: W.Measure, +q: R.Request, +a: Nat, +n: Nat, +c: Nat, +ks: +List<Case()>, no: @k:Case() -> F.In(Case(), k, ks) -> Fits(m, q, a, n, c, k) -> Empty,
  s: Listed(m, q, a, n, c, ks)) -> Empty:
  (+k, (i, f)) = s
  no(k, i, f)

def decide_from(+m: W.Measure, +q: R.Request, +us: +List<File.Sheet>, full: Full(us), +a: Nat, +n: Nat, +c: Nat, t: Hunt(m, q, a, n, c, cases(q, n, us))) -> G.decide(Has((m, q), a, n, c)):
  match t:
    case Inl{(+k, f)}:
      Inl{case_file(m, q, a, n, c, k, f)}
    case Inr{no}:
      Inr{h => refute(m, q, a, n, c, cases(q, n, us), no, list_file(m, q, us, full, a, n, c, h))}

# ---- The search ----

# Every sheet of the format: at most 128 tiles a side, 16384 rows, positions and
# link offsets below 2^15 either way, and 255 links.
def Sheets() -> Type:
  &us:+List<File.Sheet> -> Full(us)

# The limits stay variables, known by equations, so that the kernel never writes
# the list out.
def sheet_at(+top: Nat, +a: Nat, +b: Nat, +et: {Game.max_side() == top : Nat}, +ea: {15n == a : Nat}, +eb: {8n == b : Nat}, +p: File.Sheet, +ok: M.Yes(File.sheet_ok(p))) ->
    F.In(File.Sheet, p, sheets_of(top, a, rows(points(a), b))):
  %et : F.In(File.Sheet, p, sheets_of(_, a, rows(points(a), b)))
  %ea : F.In(File.Sheet, p, sheets_of(Game.max_side(), _, rows(points(_), b)))
  %eb : F.In(File.Sheet, p, sheets_of(Game.max_side(), 15n, rows(points(15n), _)))
  sheet_in(p, ok)

def sheets_full(+top: Nat, +a: Nat, +b: Nat, +et: {Game.max_side() == top : Nat}, +ea: {15n == a : Nat}, +eb: {8n == b : Nat}) -> Full(sheets_of(top, a, rows(points(a), b))):
  +p => +ok => sheet_at(top, a, b, et, ea, eb, p, ok)

def sheets_with(+top: Nat, +a: Nat, +b: Nat, +et: {Game.max_side() == top : Nat}, +ea: {15n == a : Nat}, +eb: {8n == b : Nat}) -> Sheets():
  (sheets_of(top, a, rows(points(a), b)), sheets_full(top, a, b, et, ea, eb))

def sheets() -> Sheets():
  sheets_with(Game.max_side(), 15n, 8n, {==}, {==}, {==})

def decide_at(+m: W.Measure, +q: R.Request, +a: Nat, +n: Nat, +c: Nat, u: Sheets()) -> G.decide(Has((m, q), a, n, c)):
  (+us, all) = u
  decide_from(m, q, us, all, a, n, c, hunt(m, q, a, n, c, cases(q, n, us)))

# Whether some file has this area, number of copies and cost and works.
def decide_has(r: Task(), +a: Nat, +n: Nat, +c: Nat) -> G.decide(Has(r, a, n, c)):
  (m, q) = r
  decide_at(m, q, a, n, c, sheets())

# No file costs more than all sheets together.
def dearest(+m: W.Measure, us: +List<File.Sheet>) -> Nat:
  match us:
    case Nil{}:
      0n
    case Con{+p, t}:
      Nat.add(W.cost(m, File.settle(p)), dearest(m, t))

def dear_in(+m: W.Measure, us: +List<File.Sheet>, +p: File.Sheet, i: F.In(File.Sheet, p, us)) -> M.Yes(Nat.is_le(W.cost(m, File.settle(p)), dearest(m, us))):
  match us:
    case Nil{}:
      Empty.absurd(M.Yes(Nat.is_le(W.cost(m, File.settle(p)), dearest(m, Nil{}))), i)
    case Con{+h, +t}:
      match i:
        case Inl{e}:
          %e : M.Yes(Nat.is_le(W.cost(m, File.settle(_)), Nat.add(W.cost(m, File.settle(h)), dearest(m, t))))
          A.le_add_r(W.cost(m, File.settle(h)), dearest(m, t))
        case Inr{r}:
          A.le_trans(W.cost(m, File.settle(p)), dearest(m, t), Nat.add(W.cost(m, File.settle(h)), dearest(m, t)), dear_in(m, t, p, r),
            A.le_add_l(W.cost(m, File.settle(h)), dearest(m, t)))

def dear_layout(+m: W.Measure, +us: +List<File.Sheet>, all: Full(us), +x: +List<U32>, +l: B.Layout, s: Sheeted(x, l)) -> M.Yes(Nat.is_le(W.cost(m, l), dearest(m, us))):
  (+p, (+ok, (same, back))) = s
  %same : M.Yes(Nat.is_le(W.cost(m, _), dearest(m, us)))
  dear_in(m, us, p, all(p, ok))

def dear_from(+m: W.Measure, +us: +List<File.Sheet>, all: Full(us), +n: Nat, +c: Nat, +x: +List<U32>, +l: B.Layout, +e: {File.decode(x) == Some{l} : File.Print()},
  ec: {c == Nat.mul(n, items(m, x)) : Nat}) -> I.covers(c, Nat.mul(n, dearest(m, us))):
  %Equal.sym(Nat, c, Nat.mul(n, items(m, x)), ec) : I.covers(_, Nat.mul(n, dearest(m, us)))
  %Equal.sym(Nat, items(m, x), W.cost(m, l), items_is(m, x, l, e)) : I.covers(Nat.mul(n, _), Nat.mul(n, dearest(m, us)))
  A.covers_of_le(Nat.mul(n, W.cost(m, l)), Nat.mul(n, dearest(m, us)),
    A.mul_le_mul_l(n, W.cost(m, l), dearest(m, us), dear_layout(m, us, all, x, l, File.canonical(x, l, e))))

def dear_file(+m: W.Measure, +q: R.Request, +us: +List<File.Sheet>, all: Full(us), +a: Nat, +n: Nat, +c: Nat, h: Has((m, q), a, n, c)) -> I.covers(c, Nat.mul(n, dearest(m, us))):
  (+x, (pos, (((+l, e), open), (runs, (ea, ec))))) = h
  dear_from(m, us, all, n, c, x, l, e, ec)

def cap_with(+m: W.Measure, +q: R.Request, +a: Nat, +n: Nat, +us: +List<File.Sheet>, all: Full(us), +c: Nat, h: Has((m, q), a, n, Probe.index(c, 0n))) -> I.covers(c, Nat.mul(n, dearest(m, us))):
  dear_file(m, q, us, all, a, n, c, %Probe.identity(c) : Has((m, q), a, n, _); h)

def cap_in(+m: W.Measure, +q: R.Request, +a: Nat, +n: Nat, u: Sheets()) -> G.bounds(Has((m, q)), a, n):
  (+us, all) = u
  (Nat.mul(n, dearest(m, us)),
   Ceiling.below(c => Has((m, q), a, n, Probe.index(c, 0n)), Nat.mul(n, dearest(m, us)), +c => h => cap_with(m, q, a, n, us, all, c, h)))

def cap(+m: W.Measure, +q: R.Request, +a: Nat, +n: Nat) -> G.bounds(Has((m, q)), a, n):
  cap_in(m, q, a, n, sheets())

def cap_column(+m: W.Measure, +q: R.Request, k: Nat, +a: Nat) -> G.ceilings(k, Has((m, q)), a):
  match k:
    case 0n:
      cap(m, q, a, 0n)
    case 1n++j:
      (cap(m, q, a, 1n+j), cap_column(m, q, j, a))

def caps(+m: W.Measure, +q: R.Request, i: Nat, +k: Nat) -> G.limits(i, k, Has((m, q))):
  match i:
    case 0n:
      cap_column(m, q, k, 0n)
    case 1n++j:
      (cap_column(m, q, k, 1n+j), caps(m, q, j, k))

# ---- One file to start from ----

def counts_works(+m: W.Measure, +q: R.Request, +x: +List<U32>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +n: Nat, +l: B.Layout,
  +e: {File.decode(x) == Some{l} : File.Print()}, +pos: M.Yes(Nat.is_lt(0n, n)), w: Rule.works(q, Pl.pasted(l, ins, outs, grid), n)) ->
    Has((m, q), W.area(m, l), n, Nat.mul(n, W.cost(m, l))):
  (+ok, k) = w
  has_file(m, q, x, l, ins, outs, grid, n, e, pos, works_open(m, q, l, ins, outs, grid, n, ok), (ok, k))

def counts_has(+m: W.Measure, +q: R.Request, e: W.Entry, +l: B.Layout, c: W.Counts(official, q, e, l)) ->
    Has((m, q), W.area(m, l), W.copies(e), Nat.mul(W.copies(e), W.cost(m, l))):
  match e:
    case W.Entry{+x, +ins, +outs, +grid, +n}:
      (+back, (+pos, w)) = c
      counts_works(m, q, x, ins, outs, grid, n, l, back, pos, w)

# The 4x2 in this many copies.
def first_design(+q: R.Request) -> B.Design:
  Tb.design_of(Tb.chosen(1n), q, Tb.times(30n, q))

def good_counts(-q: R.Request, -e: W.Entry, -l: B.Layout, g: W.Good(official, q, e, l)) -> W.Counts(official, q, e, l):
  (c, rest) = g
  c

def seed_put(+m: W.Measure, +q: R.Request, w: E.Pos(Tb.times(30n, q)) & Rule.works(q, first_design(q), Tb.times(30n, q))) ->
    Has((m, q), W.area(m, Tb.layout_in(Tb.chosen(1n))), Tb.times(30n, q), Nat.mul(Tb.times(30n, q), W.cost(m, Tb.layout_in(Tb.chosen(1n))))):
  (pos, works) = w
  counts_has(m, q, W.entry(first_design(q), Tb.times(30n, q)), Tb.layout_in(Tb.chosen(1n)),
    good_counts(q, W.entry(first_design(q), Tb.times(30n, q)), Tb.layout_in(Tb.chosen(1n)),
      W.entry_good(official, q, first_design(q), Tb.times(30n, q), {==}, pos, works)))

def seed(+m: W.Measure, +q: R.Request, +want: Yi.Wants(q), +fit: RG.FitsData(q)) ->
    Has((m, q), W.area(m, Tb.layout_in(Tb.chosen(1n))), Tb.times(30n, q), Nat.mul(Tb.times(30n, q), W.cost(m, Tb.layout_in(Tb.chosen(1n))))):
  seed_put(m, q, RG.always_served(q, want, fit))

# ---- The best file ----

# The bytes and copies of a file that is minimal under Objective.no_worse.
def Best(+m: W.Measure, +q: R.Request) -> Type:
  Opt.result(Task(), (m, q), x => placed(x), t => x => k => serves(request_of(t), x, k), {x => wide(m, x) : +List<U32> -> Nat}, {x => high(m, x) : +List<U32> -> Nat}, {x => items(m, x) : +List<U32> -> Nat})

def best_from(+m: W.Measure, +q: R.Request, +a: Nat, +n: Nat, +c: Nat, h: Has((m, q), a, n, c)) -> Best(m, q):
  Opt.certify(Task(), (m, q), x => placed(x), t => x => k => serves(request_of(t), x, k), x => wide(m, x), x => high(m, x), x => items(m, x),
    G.minimize(~Task(), ~(r => x => y => z => Has(r, x, y, z)), ~(r => +x => +y => +z => decide_has(r, x, y, z)), (m, q), a, n, c, h, caps(m, q, Obj.span(a, n), Obj.span(a, n))))

# Nothing: no file, with any ports, grid links and copies, serves the request.
type Answer is Data:
  Nothing{}
  Build{entry: W.Entry}

# No file our decoder reads, with any ports, grid links and copies, that meets
# the official law has a lower score than e, the same score with fewer copies, or
# the same with both at a lower total cost.
def Unbeaten(+m: W.Measure, +q: R.Request, +a: Nat, +n: Nat, +c: Nat) -> Type:
  @e:W.Entry -> @l:B.Layout -> W.Counts(official, q, e, l) -> Obj.no_worse(a, n, c, W.area(m, l), W.copies(e), Nat.mul(W.copies(e), W.cost(m, l)))

# The entry's bytes are bytes, our decoder reads them as a layout l, and what a
# paste of l builds meets Rule.works with the entry's ports and grid in the
# entry's copies (Files.Counts); and no file beats it.
def Top(+m: W.Measure, +q: R.Request, +e: W.Entry) -> Type:
  &l:B.Layout -> W.Counts(official, q, e, l) & (M.Yes(Z.bytes(W.bytes(e), True{})) & Unbeaten(m, q, W.area(m, l), W.copies(e), Nat.mul(W.copies(e), W.cost(m, l))))

def Right(+m: W.Measure, +q: R.Request, a: Answer) -> Type:
  match a:
    case Nothing{}:
      W.Unserved(official, q)
    case Build{+e}:
      Top(m, q, e)

def Solved(+m: W.Measure, +q: R.Request) -> Type:
  &a:Answer -> Right(m, q, a)

# From bytes back to layouts: the search's order against one rival.
def rival_works(+m: W.Measure, +q: R.Request, +a: Nat, +n: Nat, +c: Nat,
  best: @y:+List<U32> -> @k:Nat -> M.Yes(Nat.is_lt(0n, k)) -> (placed(y) & M.Yes(Nat.is_lt(0n, Nat.mul(wide(m, y), high(m, y))))) -> serves(q, y, k) ->
    Obj.no_worse(a, n, c, Nat.mul(wide(m, y), high(m, y)), k, Nat.mul(k, items(m, y))),
  +x: +List<U32>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +k: Nat, +l: B.Layout,
  +e: {File.decode(x) == Some{l} : File.Print()}, +pos: M.Yes(Nat.is_lt(0n, k)), w: Rule.works(q, Pl.pasted(l, ins, outs, grid), k)) ->
    Obj.no_worse(a, n, c, W.area(m, l), k, Nat.mul(k, W.cost(m, l))):
  (+ok, f) = w
  %size_is(m, x, l, e) : Obj.no_worse(a, n, c, _, k, Nat.mul(k, W.cost(m, l)))
  %items_is(m, x, l, e) : Obj.no_worse(a, n, c, Nat.mul(wide(m, x), high(m, x)), k, Nat.mul(k, _))
  best(x, k, pos,
    ((l, e), (%Equal.sym(Nat, Nat.mul(wide(m, x), high(m, x)), W.area(m, l), size_is(m, x, l, e)) : M.Yes(Nat.is_lt(0n, _)); works_open(m, q, l, ins, outs, grid, k, ok))),
    (ins, (outs, (grid, (l, (e, (pos, (ok, f))))))))

def rival_one(+m: W.Measure, +q: R.Request, +a: Nat, +n: Nat, +c: Nat,
  best: @y:+List<U32> -> @k:Nat -> M.Yes(Nat.is_lt(0n, k)) -> (placed(y) & M.Yes(Nat.is_lt(0n, Nat.mul(wide(m, y), high(m, y))))) -> serves(q, y, k) ->
    Obj.no_worse(a, n, c, Nat.mul(wide(m, y), high(m, y)), k, Nat.mul(k, items(m, y))),
  e: W.Entry, +l: B.Layout, x: W.Counts(official, q, e, l)) -> Obj.no_worse(a, n, c, W.area(m, l), W.copies(e), Nat.mul(W.copies(e), W.cost(m, l))):
  match e:
    case W.Entry{+y, +ins, +outs, +grid, +k}:
      (+back, (+pos, w)) = x
      rival_works(m, q, a, n, c, best, y, ins, outs, grid, k, l, back, pos, w)

def sheet_bytes(+p: File.Sheet) -> M.Yes(Z.bytes(File.encode_sheet(p), True{})):
  Z.stored_bytes(File.write_sheet(p), Msch.raw_bytes(File.write_sheet(p), File.sheet_raw(p)))

# The same file in bytes that we write: a list of numbers read as a file may hold
# numbers that are no bytes.
def written(+m: W.Measure, +q: R.Request, +x: +List<U32>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +n: Nat, +l: B.Layout,
  +e: {File.decode(x) == Some{l} : File.Print()}, pos: M.Yes(Nat.is_lt(0n, n)), w: Rule.works(q, Pl.pasted(l, ins, outs, grid), n),
  top: Unbeaten(m, q, W.area(m, l), n, Nat.mul(n, W.cost(m, l))), s: Sheeted(x, l)) -> Solved(m, q):
  (+p, (ok, (same, back))) = s
  (Build{W.Entry{File.encode_sheet(p), ins, outs, grid, n}},
    (l, ((Equal.trans(File.Print(), File.decode(File.encode_sheet(p)), File.decode(x), Some{l}, back, e), (pos, w)), (sheet_bytes(p), top))))

def unbeaten(+m: W.Measure, +q: R.Request, +x: +List<U32>, +l: B.Layout, +n: Nat, +e: {File.decode(x) == Some{l} : File.Print()},
  best: @y:+List<U32> -> @k:Nat -> M.Yes(Nat.is_lt(0n, k)) -> (placed(y) & M.Yes(Nat.is_lt(0n, Nat.mul(wide(m, y), high(m, y))))) -> serves(q, y, k) ->
    Obj.no_worse(Nat.mul(wide(m, x), high(m, x)), n, Nat.mul(n, items(m, x)), Nat.mul(wide(m, y), high(m, y)), k, Nat.mul(k, items(m, y)))) ->
    Unbeaten(m, q, W.area(m, l), n, Nat.mul(n, W.cost(m, l))):
  r => +k => c =>
    %size_is(m, x, l, e) : Obj.no_worse(_, n, Nat.mul(n, W.cost(m, l)), W.area(m, k), W.copies(r), Nat.mul(W.copies(r), W.cost(m, k)))
    %items_is(m, x, l, e) : Obj.no_worse(Nat.mul(wide(m, x), high(m, x)), n, Nat.mul(n, _), W.area(m, k), W.copies(r), Nat.mul(W.copies(r), W.cost(m, k)))
    rival_one(m, q, Nat.mul(wide(m, x), high(m, x)), n, Nat.mul(n, items(m, x)), best, r, k, c)

def from_best(+m: W.Measure, +q: R.Request, b: Best(m, q)) -> Solved(m, q):
  (+x, (+n, (+pos, (legal, ((+ins, (+outs, (+grid, (+l, (+e, (pos2, w)))))), (open, best)))))) = b
  written(m, q, x, ins, outs, grid, n, l, e, pos, w,
    unbeaten(m, q, x, l, n, e, best),
    File.canonical(x, l, e))

# ---- The answer, with nothing left open ----

def never_one(+q: R.Request, no: RG.Never(q), e: W.Entry, +l: B.Layout, c: W.Counts(official, q, e, l)) -> Empty:
  match e:
    case W.Entry{+x, +ins, +outs, +grid, +n}:
      (back, (pos, w)) = c
      no(Pl.pasted(l, ins, outs, grid), n, w)

def never_file(+q: R.Request, no: RG.Never(q)) -> W.Unserved(official, q):
  e => +l => c => never_one(q, no, e, l, c)

def nothing(+m: W.Measure, +q: R.Request, no: RG.Never(q)) -> Solved(m, q):
  (Nothing{}, never_file(q, no))

def solve_fit(+m: W.Measure, +q: R.Request, +want: Yi.Wants(q), t: M.Yes(RG.fits_bool(q)) | {RG.fits_bool(q) == False{} : Bool}) -> Solved(m, q):
  match t:
    case Inl{+yes}:
      from_best(m, q, best_from(m, q, W.area(m, Tb.layout_in(Tb.chosen(1n))), Tb.times(30n, q), Nat.mul(Tb.times(30n, q), W.cost(m, Tb.layout_in(Tb.chosen(1n)))),
        seed(m, q, want, RG.fits_right(q, yes))))
    case Inr{+no}:
      nothing(m, q, RG.nothing_unfit(q, f => RG.fits_left(q, no, f)))

def solve_go(+m: W.Measure, +q: R.Request, t: M.Yes(Nat.is_eq(R.num(T.wanted_of(q)), 0n)) | Yi.Wants(q)) -> Solved(m, q):
  match t:
    case Inl{+none}:
      nothing(m, q, RG.nothing_idle(q, none))
    case Inr{+want}:
      solve_fit(m, q, want, F.cases(RG.fits_bool(q)))

def solved(+m: W.Measure, +q: R.Request) -> Solved(m, q):
  solve_go(m, q, RG.wants_go(q, R.num(T.wanted_of(q)), {==}))

def answer_in(-m: W.Measure, -q: R.Request, s: Solved(m, q)) -> Answer:
  (a, r) = s
  a

def right_in(-m: W.Measure, -q: R.Request, s: Solved(m, q)) -> Right(m, q, answer_in(m, q, s)):
  (a, r) = s
  r

# From the request to the best blueprint file, with its ports, grid links and
# number of copies, or to Nothing. m says how files are measured: by the tiles
# in the file (Own) or by what a paste of it builds (Built).
def generate(+m: W.Measure, +q: R.Request) -> Answer:
  answer_in(m, q, solved(m, q))

# THE THEOREM, for every request q and either measure m. If generate(m, q) is
# Build{e}: e's bytes are read by our decoder, what they build meets Rule.works
# with e's ports, grid and copies, and no file our decoder reads, with any ports,
# grid links and copies, that meets Rule.works has a lower score, the same score
# with fewer copies, or the same with both at a lower total cost. If it is
# Nothing: no such file meets Rule.works.
law generate_right:
  for +m: W.Measure
  for +q: R.Request
  Right(m, q, generate(m, q))

def generate_right(m, q):
  right_in(m, q, solved(m, q))
