import Base
import ./Arith.bend as A
import ./Game.bend as Game
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./SharedSize.bend as S
import ./SizesFlood.bend as Fl
import ./SizesKind.bend as K
import ./SizesScan.bend as Sc
import ./SizesWay.bend as W

# The second half of SizesWay.bend: the inlets of a dead board, and then every choice of blocks.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- The inlets ----

def fed_every(ss: +List<S.Cell>, +rs: +List<K.Row>, +c: S.Cell, +cs: +List<S.Cell>, +e: {K.grow(K.fuel(), [c], True{}, rs, Nil{}) == Some{cs} : Maybe<&2, +List<S.Cell>>}, f: W.Fed(rs, ss, c)) -> Yes(K.every_in(ss, cs)):
  match ss:
    case Nil{}:
      {==}
    case Con{+s, +r}:
      (a, b) = f
      Pl.and_i(S.has(cs, s), K.every_in(r, cs), W.flood_has(K.fuel(), True{}, rs, cs, c, s, e, a), fed_every(r, rs, c, cs, e, b))

def fed_all(m: Maybe<&2, +List<S.Cell>>, +rs: +List<K.Row>, +ss: +List<S.Cell>, +c: S.Cell, +e: {K.grow(K.fuel(), [c], True{}, rs, Nil{}) == m : Maybe<&2, +List<S.Cell>>}, f: W.Fed(rs, ss, c)) -> Yes(K.all_in(ss, m)):
  match m:
    case None{}:
      {==}
    case Some{+cs}:
      fed_every(ss, rs, c, cs, e, f)

def take_l(-a: Type, -b: Type, p: a & b) -> a:
  (x, y) = p
  x

def counted(b: Bool, +o: Nat, +r: Nat, +m: Nat, h: Yes(b), +l: Yes(Nat.is_le(m, o))) -> Yes(Nat.is_le(m, K.count_if(b, o, r))):
  match b:
    case True{}:
      A.le_trans(m, o, Nat.add(o, r), l, A.le_add_r(o, r))
    case False{}:
      Empty.absurd(Yes(Nat.is_le(m, r)), A.false_true(h))

def passed(b: Bool, +o: Nat, +r: Nat, +m: Nat, +l: Yes(Nat.is_le(m, r))) -> Yes(Nat.is_le(m, K.count_if(b, o, r))):
  match b:
    case True{}:
      A.le_trans(m, r, Nat.add(o, r), l, A.le_add_l(o, r))
    case False{}:
      l

def both_in(b: Bool, +o: Nat, +r: Nat, h: Yes(b), +l: Yes(Nat.is_le(1n, o)), +k: Yes(Nat.is_le(1n, r))) -> Yes(Nat.is_le(2n, K.count_if(b, o, r))):
  match b o r:
    case True{} 0n r:
      Empty.absurd(Yes(Nat.is_le(2n, r)), A.false_true(l))
    case True{} 1n+o 0n:
      Empty.absurd(Yes(Nat.is_le(2n, 1n+Nat.add(o, 0n))), A.false_true(k))
    case True{} 1n++o 1n++r:
      A.le_trans(1n, 1n+r, Nat.add(o, 1n+r), A.zero_le(r), A.le_add_l(o, 1n+r))
    case False{} o +r:
      Empty.absurd(Yes(Nat.is_le(2n, r)), A.false_true(h))

def some_out(o: Nat, h: Yes(Nat.is_le(1n, o))) -> Yes(Nat.is_lt(0n, o)):
  match o:
    case 0n:
      Empty.absurd(Yes(False{}), A.false_true(h))
    case 1n+o:
      {==}

# The row at c, a door with m outer sides from which every smelter is fed, counts.
def here(+k: K.Role, +c: S.Cell, +a: S.Cell, +m: Nat, +o: Nat, +ss: +List<S.Cell>, +rs: +List<K.Row>, +x: Yes(S.same(c, a) && (Nat.is_le(1n+m, o) && K.lets_in(k))), f: W.Fed(rs, ss, a)) ->
    Yes(Nat.is_lt(0n, o) && (K.lets_in(k) && K.all_in(ss, K.grow(K.fuel(), [c], True{}, rs, Nil{})))):
  +y = {Pl.and_r(S.same(c, a), Nat.is_le(1n+m, o) && K.lets_in(k), x) : Yes(Nat.is_le(1n+m, o) && K.lets_in(k))}
  Pl.and_i(Nat.is_lt(0n, o), K.lets_in(k) && K.all_in(ss, K.grow(K.fuel(), [c], True{}, rs, Nil{})), some_out(o, A.le_trans(1n, 1n+m, o, A.zero_le(m), Pl.and_l(Nat.is_le(1n+m, o), K.lets_in(k), y))),
    Pl.and_i(K.lets_in(k), K.all_in(ss, K.grow(K.fuel(), [c], True{}, rs, Nil{})), Pl.and_r(Nat.is_le(1n+m, o), K.lets_in(k), y),
      (%Equal.sym(S.Cell, c, a, S.same_eq(c, a, Pl.and_l(S.same(c, a), Nat.is_le(1n+m, o) && K.lets_in(k), x))) : Yes(K.all_in(ss, K.grow(K.fuel(), [_], True{}, rs, Nil{})))
      fed_all(K.grow(K.fuel(), [a], True{}, rs, Nil{}), rs, ss, a, {==}, f))))

def one_door(qs: +List<K.Row>, +ss: +List<S.Cell>, +rs: +List<K.Row>, +m: Nat, +a: S.Cell, h: Yes(W.door_at(qs, 1n+m, a)), f: W.Fed(rs, ss, a)) -> Yes(Nat.is_le(1n+m, K.gates(qs, ss, rs))):
  match qs:
    case Nil{}:
      Empty.absurd(Yes(Nat.is_le(1n+m, 0n)), A.false_true(h))
    case Con{K.Row{+c, +k, n, g, +o}, +r}:
      +b = {Nat.is_lt(0n, o) && (K.lets_in(k) && K.all_in(ss, K.grow(K.fuel(), [c], True{}, rs, Nil{}))) : Bool}
      +t = {S.same(c, a) && (Nat.is_le(1n+m, o) && K.lets_in(k)) : Bool}
      S.either(t, W.door_at(r, 1n+m, a), W.Fed(rs, ss, a) -> Yes(Nat.is_le(1n+m, K.count_if(b, o, K.gates(r, ss, rs)))), h,
        +x => e => counted(b, o, K.gates(r, ss, rs), 1n+m, here(k, c, a, m, o, ss, rs, x, e), Pl.and_l(Nat.is_le(1n+m, o), K.lets_in(k), Pl.and_r(S.same(c, a), Nat.is_le(1n+m, o) && K.lets_in(k), x))),
        x => e => passed(b, o, K.gates(r, ss, rs), 1n+m, one_door(r, ss, rs, m, a, x, e)))(f)

def same_two(+c: S.Cell, +a: S.Cell, +b: S.Cell, +x: Yes(S.same(c, a)), +y: Yes(S.same(c, b))) -> Yes(S.same(a, b)):
  %S.same_eq(c, a, x) : Yes(S.same(_, b))
  y

# a is this row, b a later one; and the other way round.
def pair_a(+k: K.Role, +c: S.Cell, +a: S.Cell, +b: S.Cell, +o: Nat, +r: +List<K.Row>, +ss: +List<S.Cell>, +rs: +List<K.Row>, +x: Yes(S.same(c, a) && (Nat.is_le(1n, o) && K.lets_in(k))), y: Yes(W.door_at(r, 1n, b)), e: W.Fed(rs, ss, a) & W.Fed(rs, ss, b)) ->
    Yes(Nat.is_le(2n, K.count_if(Nat.is_lt(0n, o) && (K.lets_in(k) && K.all_in(ss, K.grow(K.fuel(), [c], True{}, rs, Nil{}))), o, K.gates(r, ss, rs)))):
  (p, q) = e
  both_in(Nat.is_lt(0n, o) && (K.lets_in(k) && K.all_in(ss, K.grow(K.fuel(), [c], True{}, rs, Nil{}))), o, K.gates(r, ss, rs), here(k, c, a, 0n, o, ss, rs, x, p),
    Pl.and_l(Nat.is_le(1n, o), K.lets_in(k), Pl.and_r(S.same(c, a), Nat.is_le(1n, o) && K.lets_in(k), x)), one_door(r, ss, rs, 0n, b, y, q))

def pair_b(+k: K.Role, +c: S.Cell, +a: S.Cell, +b: S.Cell, +o: Nat, +r: +List<K.Row>, +ss: +List<S.Cell>, +rs: +List<K.Row>, +x: Yes(S.same(c, b) && (Nat.is_le(1n, o) && K.lets_in(k))), y: Yes(W.door_at(r, 1n, a)), e: W.Fed(rs, ss, a) & W.Fed(rs, ss, b)) ->
    Yes(Nat.is_le(2n, K.count_if(Nat.is_lt(0n, o) && (K.lets_in(k) && K.all_in(ss, K.grow(K.fuel(), [c], True{}, rs, Nil{}))), o, K.gates(r, ss, rs)))):
  (p, q) = e
  pair_a(k, c, b, a, o, r, ss, rs, x, y, (q, p))

def two_doors(qs: +List<K.Row>, +ss: +List<S.Cell>, +rs: +List<K.Row>, +a: S.Cell, +b: S.Cell, +d: Yes(Bool.not(S.same(a, b))), h: Yes(W.door_at(qs, 1n, a)), +g: Yes(W.door_at(qs, 1n, b)), f: W.Fed(rs, ss, a) & W.Fed(rs, ss, b)) -> Yes(Nat.is_le(2n, K.gates(qs, ss, rs))):
  match qs:
    case Nil{}:
      Empty.absurd(Yes(Nat.is_le(2n, 0n)), A.false_true(h))
    case Con{K.Row{+c, +k, n, w, +o}, +r}:
      +i = {Nat.is_lt(0n, o) && (K.lets_in(k) && K.all_in(ss, K.grow(K.fuel(), [c], True{}, rs, Nil{}))) : Bool}
      +z = {Nat.is_le(1n, o) && K.lets_in(k) : Bool}
      +u = {K.gates(r, ss, rs) : Nat}
      S.either(S.same(c, a) && z, W.door_at(r, 1n, a), (W.Fed(rs, ss, a) & W.Fed(rs, ss, b)) -> Yes(Nat.is_le(2n, K.count_if(i, o, u))), h,
        +x => S.either(S.same(c, b) && z, W.door_at(r, 1n, b), (W.Fed(rs, ss, a) & W.Fed(rs, ss, b)) -> Yes(Nat.is_le(2n, K.count_if(i, o, u))), g,
          y => e => Empty.absurd(Yes(Nat.is_le(2n, K.count_if(i, o, u))), W.not_two(S.same(a, b), same_two(c, a, b, Pl.and_l(S.same(c, a), z, x), Pl.and_l(S.same(c, b), z, y)), d)),
          y => e => pair_a(k, c, a, b, o, r, ss, rs, x, y, e)),
        +x => S.either(S.same(c, b) && z, W.door_at(r, 1n, b), (W.Fed(rs, ss, a) & W.Fed(rs, ss, b)) -> Yes(Nat.is_le(2n, K.count_if(i, o, u))), g,
          +y => e => pair_b(k, c, a, b, o, r, ss, rs, y, x, e),
          y => e => passed(i, o, u, 2n, two_doors(r, ss, rs, a, b, d, x, y, e))))(f)

def doors_no(+ss: +List<S.Cell>, +rs: +List<K.Row>, y: Yes(Bool.not(Nat.is_le(2n, K.gates(rs, ss, rs)))), p: W.Outs(rs, ss) & (&a:S.Cell -> &b:S.Cell -> W.Doors(rs, ss, a, b))) -> Empty:
  (o, g1) = p
  (+a, g2) = g1
  (+b, g3) = g2
  (x, g4) = g3
  (z, g5) = g4
  (w, f) = g5
  W.not_two(Nat.is_le(2n, K.gates(rs, ss, rs)), S.either(Bool.not(S.same(a, b)), W.door_at(rs, 2n, a), (W.Fed(rs, ss, a) & W.Fed(rs, ss, b)) -> Yes(Nat.is_le(2n, K.gates(rs, ss, rs))), w, v => e => two_doors(rs, ss, rs, a, b, v, x, z, e),
    v => e => one_door(rs, ss, rs, 1n, a, v, take_l(W.Fed(rs, ss, a), W.Fed(rs, ss, b), e)))(f), y)

# No dead board is good.
def dead_no(+ss: +List<S.Cell>, +rs: +List<K.Row>, h: Yes(K.dead(ss, rs)), g: W.Good(rs, ss)) -> Empty:
  (o, d) = g
  S.either(K.stuck(ss, rs), Bool.not(Nat.is_le(2n, K.gates(rs, ss, rs))), (W.Outs(rs, ss) & (&a:S.Cell -> &b:S.Cell -> W.Doors(rs, ss, a, b))) -> Empty, h, y => p => W.stuck_no(ss, rs, take_l(W.Outs(rs, ss), &a:S.Cell -> &b:S.Cell -> W.Doors(rs, ss, a, b), p), y),
    y => p => doors_no(ss, rs, y, p))((o, d))


# ---- Every choice ----

# What can stand on a cell that isn't left open and isn't the node's.
def fine(k: K.Role) -> Bool:
  match k:
    case K.Open{}:
      False{}
    case K.Idle{}:
      False{}
    case K.Oven{}:
      False{}
    case K.Lift{}:
      True{}
    case K.End{}:
      True{}
    case K.Link{d}:
      True{}
    case K.Any{}:
      True{}

def all_fine(cs: +List<S.Cell>, +ts: +List<K.Pick>) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{+c, r}:
      fine(K.role_in(ts, c)) && all_fine(r, ts)

# What none says of the rest with c chosen as k.
def rest(+r: +List<S.Cell>, +ss: +List<S.Cell>, +bs: +List<K.Row>, +ms: +List<K.Pick>, +c: S.Cell, +k: K.Role) -> Bool:
  K.none(r, ss, bs, K.Pick{c, k} <> ms)

def of_seven(k: K.Role, +r: +List<S.Cell>, +ss: +List<S.Cell>, +bs: +List<K.Row>, +ms: +List<K.Pick>, +c: S.Cell, f: Yes(fine(k)),
    h: Yes(rest(r, ss, bs, ms, c, K.Any{}) && (rest(r, ss, bs, ms, c, K.Lift{}) && (rest(r, ss, bs, ms, c, K.End{}) && (rest(r, ss, bs, ms, c, K.Link{Game.East{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.North{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.West{}}) && rest(r, ss, bs, ms, c, K.Link{Game.South{}})))))))) -> Yes(rest(r, ss, bs, ms, c, k)):
  match k:
    case K.Open{}:
      Empty.absurd(Yes(rest(r, ss, bs, ms, c, K.Open{})), A.false_true(f))
    case K.Idle{}:
      Empty.absurd(Yes(rest(r, ss, bs, ms, c, K.Idle{})), A.false_true(f))
    case K.Oven{}:
      Empty.absurd(Yes(rest(r, ss, bs, ms, c, K.Oven{})), A.false_true(f))
    case K.Any{}:
      Pl.and_l(rest(r, ss, bs, ms, c, K.Any{}), rest(r, ss, bs, ms, c, K.Lift{}) && (rest(r, ss, bs, ms, c, K.End{}) && (rest(r, ss, bs, ms, c, K.Link{Game.East{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.North{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.West{}}) && rest(r, ss, bs, ms, c, K.Link{Game.South{}}))))), h)
    case K.Lift{}:
      Pl.and_l(rest(r, ss, bs, ms, c, K.Lift{}), rest(r, ss, bs, ms, c, K.End{}) && (rest(r, ss, bs, ms, c, K.Link{Game.East{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.North{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.West{}}) && rest(r, ss, bs, ms, c, K.Link{Game.South{}})))), Pl.and_r(rest(r, ss, bs, ms, c, K.Any{}), rest(r, ss, bs, ms, c, K.Lift{}) && (rest(r, ss, bs, ms, c, K.End{}) && (rest(r, ss, bs, ms, c, K.Link{Game.East{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.North{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.West{}}) && rest(r, ss, bs, ms, c, K.Link{Game.South{}}))))), h))
    case K.End{}:
      Pl.and_l(rest(r, ss, bs, ms, c, K.End{}), rest(r, ss, bs, ms, c, K.Link{Game.East{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.North{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.West{}}) && rest(r, ss, bs, ms, c, K.Link{Game.South{}}))), Pl.and_r(rest(r, ss, bs, ms, c, K.Lift{}), rest(r, ss, bs, ms, c, K.End{}) && (rest(r, ss, bs, ms, c, K.Link{Game.East{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.North{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.West{}}) && rest(r, ss, bs, ms, c, K.Link{Game.South{}})))), Pl.and_r(rest(r, ss, bs, ms, c, K.Any{}), rest(r, ss, bs, ms, c, K.Lift{}) && (rest(r, ss, bs, ms, c, K.End{}) && (rest(r, ss, bs, ms, c, K.Link{Game.East{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.North{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.West{}}) && rest(r, ss, bs, ms, c, K.Link{Game.South{}}))))), h)))
    case K.Link{Game.East{}}:
      Pl.and_l(rest(r, ss, bs, ms, c, K.Link{Game.East{}}), rest(r, ss, bs, ms, c, K.Link{Game.North{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.West{}}) && rest(r, ss, bs, ms, c, K.Link{Game.South{}})), Pl.and_r(rest(r, ss, bs, ms, c, K.End{}), rest(r, ss, bs, ms, c, K.Link{Game.East{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.North{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.West{}}) && rest(r, ss, bs, ms, c, K.Link{Game.South{}}))), Pl.and_r(rest(r, ss, bs, ms, c, K.Lift{}), rest(r, ss, bs, ms, c, K.End{}) && (rest(r, ss, bs, ms, c, K.Link{Game.East{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.North{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.West{}}) && rest(r, ss, bs, ms, c, K.Link{Game.South{}})))), Pl.and_r(rest(r, ss, bs, ms, c, K.Any{}), rest(r, ss, bs, ms, c, K.Lift{}) && (rest(r, ss, bs, ms, c, K.End{}) && (rest(r, ss, bs, ms, c, K.Link{Game.East{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.North{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.West{}}) && rest(r, ss, bs, ms, c, K.Link{Game.South{}}))))), h))))
    case K.Link{Game.North{}}:
      Pl.and_l(rest(r, ss, bs, ms, c, K.Link{Game.North{}}), rest(r, ss, bs, ms, c, K.Link{Game.West{}}) && rest(r, ss, bs, ms, c, K.Link{Game.South{}}), Pl.and_r(rest(r, ss, bs, ms, c, K.Link{Game.East{}}), rest(r, ss, bs, ms, c, K.Link{Game.North{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.West{}}) && rest(r, ss, bs, ms, c, K.Link{Game.South{}})), Pl.and_r(rest(r, ss, bs, ms, c, K.End{}), rest(r, ss, bs, ms, c, K.Link{Game.East{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.North{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.West{}}) && rest(r, ss, bs, ms, c, K.Link{Game.South{}}))), Pl.and_r(rest(r, ss, bs, ms, c, K.Lift{}), rest(r, ss, bs, ms, c, K.End{}) && (rest(r, ss, bs, ms, c, K.Link{Game.East{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.North{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.West{}}) && rest(r, ss, bs, ms, c, K.Link{Game.South{}})))), Pl.and_r(rest(r, ss, bs, ms, c, K.Any{}), rest(r, ss, bs, ms, c, K.Lift{}) && (rest(r, ss, bs, ms, c, K.End{}) && (rest(r, ss, bs, ms, c, K.Link{Game.East{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.North{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.West{}}) && rest(r, ss, bs, ms, c, K.Link{Game.South{}}))))), h)))))
    case K.Link{Game.West{}}:
      Pl.and_l(rest(r, ss, bs, ms, c, K.Link{Game.West{}}), rest(r, ss, bs, ms, c, K.Link{Game.South{}}), Pl.and_r(rest(r, ss, bs, ms, c, K.Link{Game.North{}}), rest(r, ss, bs, ms, c, K.Link{Game.West{}}) && rest(r, ss, bs, ms, c, K.Link{Game.South{}}), Pl.and_r(rest(r, ss, bs, ms, c, K.Link{Game.East{}}), rest(r, ss, bs, ms, c, K.Link{Game.North{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.West{}}) && rest(r, ss, bs, ms, c, K.Link{Game.South{}})), Pl.and_r(rest(r, ss, bs, ms, c, K.End{}), rest(r, ss, bs, ms, c, K.Link{Game.East{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.North{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.West{}}) && rest(r, ss, bs, ms, c, K.Link{Game.South{}}))), Pl.and_r(rest(r, ss, bs, ms, c, K.Lift{}), rest(r, ss, bs, ms, c, K.End{}) && (rest(r, ss, bs, ms, c, K.Link{Game.East{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.North{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.West{}}) && rest(r, ss, bs, ms, c, K.Link{Game.South{}})))), Pl.and_r(rest(r, ss, bs, ms, c, K.Any{}), rest(r, ss, bs, ms, c, K.Lift{}) && (rest(r, ss, bs, ms, c, K.End{}) && (rest(r, ss, bs, ms, c, K.Link{Game.East{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.North{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.West{}}) && rest(r, ss, bs, ms, c, K.Link{Game.South{}}))))), h))))))
    case K.Link{Game.South{}}:
      Pl.and_r(rest(r, ss, bs, ms, c, K.Link{Game.West{}}), rest(r, ss, bs, ms, c, K.Link{Game.South{}}), Pl.and_r(rest(r, ss, bs, ms, c, K.Link{Game.North{}}), rest(r, ss, bs, ms, c, K.Link{Game.West{}}) && rest(r, ss, bs, ms, c, K.Link{Game.South{}}), Pl.and_r(rest(r, ss, bs, ms, c, K.Link{Game.East{}}), rest(r, ss, bs, ms, c, K.Link{Game.North{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.West{}}) && rest(r, ss, bs, ms, c, K.Link{Game.South{}})), Pl.and_r(rest(r, ss, bs, ms, c, K.End{}), rest(r, ss, bs, ms, c, K.Link{Game.East{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.North{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.West{}}) && rest(r, ss, bs, ms, c, K.Link{Game.South{}}))), Pl.and_r(rest(r, ss, bs, ms, c, K.Lift{}), rest(r, ss, bs, ms, c, K.End{}) && (rest(r, ss, bs, ms, c, K.Link{Game.East{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.North{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.West{}}) && rest(r, ss, bs, ms, c, K.Link{Game.South{}})))), Pl.and_r(rest(r, ss, bs, ms, c, K.Any{}), rest(r, ss, bs, ms, c, K.Lift{}) && (rest(r, ss, bs, ms, c, K.End{}) && (rest(r, ss, bs, ms, c, K.Link{Game.East{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.North{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.West{}}) && rest(r, ss, bs, ms, c, K.Link{Game.South{}}))))), h))))))

def rot_self(d: Game.Rot) -> Yes(Sc.same_role(K.Link{d}, K.Link{d})):
  match d:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def role_self(k: K.Role) -> Yes(Sc.same_role(k, k)):
  match k:
    case K.Open{}:
      {==}
    case K.Idle{}:
      {==}
    case K.Oven{}:
      {==}
    case K.Lift{}:
      {==}
    case K.End{}:
      {==}
    case K.Link{d}:
      rot_self(d)
    case K.Any{}:
      {==}

def dead_up(+ss: +List<S.Cell>, +bs: +List<K.Row>, +ms: +List<K.Pick>, +ts: +List<K.Pick>, +i: Yes(Sc.within(ms, ts)), h: Yes(K.dead(ss, K.paint(bs, ms))), g: W.Good(K.paint(bs, ts), ss)) -> Empty:
  dead_no(ss, K.paint(bs, ms), h, W.good_up(bs, ss, ms, ts, i, g))

def none_no(cs: +List<S.Cell>, +ss: +List<S.Cell>, +bs: +List<K.Row>, +ms: +List<K.Pick>, +ts: +List<K.Pick>, +i: Yes(Sc.within(ms, ts)), +f: Yes(all_fine(cs, ts)), h: Yes(K.none(cs, ss, bs, ms)), g: W.Good(K.paint(bs, ts), ss)) -> Empty:
  match cs:
    case Nil{}:
      dead_up(ss, bs, ms, ts, i, h, g)
    case Con{+c, +r}:
      +k = {K.role_in(ts, c) : K.Role}
      S.either(K.dead(ss, K.paint(bs, ms)), rest(r, ss, bs, ms, c, K.Any{}) && (rest(r, ss, bs, ms, c, K.Lift{}) && (rest(r, ss, bs, ms, c, K.End{}) && (rest(r, ss, bs, ms, c, K.Link{Game.East{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.North{}}) && (rest(r, ss, bs, ms, c, K.Link{Game.West{}}) && rest(r, ss, bs, ms, c, K.Link{Game.South{}})))))),
        W.Good(K.paint(bs, ts), ss) -> Empty, h, y => w => dead_up(ss, bs, ms, ts, i, y, w),
        y => w => none_no(r, ss, bs, K.Pick{c, k} <> ms, ts, Pl.and_i(Sc.same_role(k, K.role_in(ts, c)), Sc.within(ms, ts), role_self(k), i), Pl.and_r(fine(k), all_fine(r, ts), f), of_seven(k, r, ss, bs, ms, c, Pl.and_l(fine(k), all_fine(r, ts), f), y), w))(g)

def node_no(vs: +List<S.Cell>, +fs: +List<S.Cell>, +ss: +List<S.Cell>, +bs: +List<K.Row>, +ts: +List<K.Pick>, +v: S.Cell, +m: Yes(S.has(vs, v)), +n: Yes(Sc.same_role(K.Idle{}, K.role_in(ts, v))), +f: Yes(all_fine(K.drop(fs, v), ts)), +h: Yes(K.no_node(vs, fs, ss, bs)), g: W.Good(K.paint(bs, ts), ss)) -> Empty:
  match vs:
    case Nil{}:
      A.false_true(m)
    case Con{+c, +r}:
      +l = {K.none(K.drop(fs, c), ss, bs, [K.Pick{c, K.Idle{}}]) : Bool}
      S.either(S.same(c, v), S.has(r, v), W.Good(K.paint(bs, ts), ss) -> Empty, m,
        y => w => none_no(K.drop(fs, v), ss, bs, [K.Pick{v, K.Idle{}}], ts, Pl.and_i(Sc.same_role(K.Idle{}, K.role_in(ts, v)), True{}, n, {==}), f,
          (%S.same_eq(c, v, y) : Yes(K.none(K.drop(fs, _), ss, bs, [K.Pick{_, K.Idle{}}]))
          Pl.and_l(l, K.no_node(r, fs, ss, bs), h)), w),
        y => w => node_no(r, fs, ss, bs, ts, v, y, n, f, Pl.and_r(l, K.no_node(r, fs, ss, bs), h), w))(g)

# On a barren drawing no choice of blocks is good. v: where the node is.
def barren_no(+w: Nat, +h: Nat, +ss: +List<S.Cell>, +ts: +List<K.Pick>, +v: S.Cell, +b: Yes(K.barren(w, h, ss)), +m: Yes(S.has(K.unused(S.cells(w, h), ss), v)), +n: Yes(Sc.same_role(K.Idle{}, K.role_in(ts, v))), +f: Yes(all_fine(K.drop(K.unused(S.cells(w, h), ss), v), ts)), g: W.Good(K.paint(K.board(w, h, ss), ts), ss)) -> Empty:
  +fs = {K.unused(S.cells(w, h), ss) : +List<S.Cell>}
  node_no(fs, fs, ss, K.board(w, h, ss), ts, v, m, n, f, b, g)
