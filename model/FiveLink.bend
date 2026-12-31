import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveBoard.bend as P
import ./FiveState.bend as F
import ./Game.bend as Game
import ./Machine.bend as M
import ./Order.bend as Or
import ./PhaseEnd.bend as En
import ./PhaseLink.bend as Li

# One visit of the phase conveyor outside, exactly: on every second tick it sends
# one sand to P, if it has one and P has room.

def is_go(b: F.Beat) -> Bool:
  match b:
    case F.Go{}:
      True{}
    case o:
      False{}

def some(n: Nat) -> Bool:
  match n:
    case 0n:
      False{}
    case 1n+k:
      True{}

def sends(+b: F.Beat, +z: F.Z) -> Bool:
  is_go(b) && (some(F.k_n(F.z_y(z))) && Nat.is_lt(F.k_n(F.z_p(z)), 10n))

def fuller(+k: F.Tank) -> F.Tank:
  F.Tank{1n+F.k_n(k), F.k_take(k), F.k_turn(k), F.k_seen(k)}

def filled(ok: Bool, +z: F.Z) -> F.Z:
  match ok:
    case True{}:
      F.set_end(fuller(F.z_p(z)), z)
    case False{}:
      z

def less(ok: Bool, n: Nat) -> Nat:
  match ok:
    case True{}:
      A.pred(n)
    case False{}:
      n

# The item it would take next; it only ever holds sand.
def take_of(go: Bool, n: Nat, take: M.Item) -> M.Item:
  match go n:
    case True{} 0n:
      Li.after(take)
    case True{} 1n+k:
      Li.past(En.Sand{})
    case False{} n:
      take

def after(+b: F.Beat, +z: F.Z) -> F.Z:
  F.set_done(Con{14n, F.z_done(z)}, F.set_link(F.Tank{less(sends(b, z), F.k_n(F.z_y(z))), take_of(is_go(b), F.k_n(F.z_y(z)), F.k_take(F.z_y(z))), F.k_turn(F.z_y(z)), True{}}, filled(sends(b, z), z)))

def now_at(+b: F.Beat, +z: F.Z, +warm: Bool, +seen: Bool) -> Nat:
  Nat.add(F.count_of(F.now_of(seen, b)), M.ones(warm && (True{} && F.had_of(F.now_of(seen, b)))))

def visit(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +n: Nat, +c: Nat) -> B.Work:
  B.settle(14n, Li.links(Nat.is_le(2n, c), En.Sand{}, n, F.k_take(F.z_y(z)), F.k_turn(F.z_y(z)), c, P.parts(t, l), k, 14n, 12n, Game.South{}, F.work_at(b, z, rest)))

def seen(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>) -> {Or.next(P.parts(t, l), k, F.work_at(b, z, Con{14n, rest})) == visit(t, l, b, k, z, rest, F.k_n(F.z_y(z)), now_at(b, z, B.warm_of(k), F.k_seen(F.z_y(z)))) : B.Work}:
  {==}

def gives(+t: M.Timing, +l: B.Luck, +k: B.Tick, +z: F.Z, +rest: +List<Nat>) -> Maybe<&2, B.Work>:
  B.give(P.parts(t, l), k, Some{12n}, Game.South{}, B.linked(14n), M.Sand{}, F.work_at(F.Go{}, z, rest))

def given(ok: Bool, +z: F.Z, +rest: +List<Nat>) -> Maybe<&2, B.Work>:
  match ok:
    case True{}:
      Some{F.work_at(F.Go{}, filled(True{}, z), rest)}
    case False{}:
      None{}

def ten_or(n: Nat, +t: M.Timing, +l: B.Luck, +k: B.Tick, +rest: +List<Nat>, +tk: M.Item, +tn: Nat, +sn: Bool, +a: F.Pot, +r: F.Pot, +h: F.Pot, +l1: F.Pot, +e: F.Pot, +y: F.Tank, +kk: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat) ->
    {gives(t, l, k, F.Z{a, r, h, l1, e, F.Tank{n, tk, tn, sn}, y, kk, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, rest) == given(Nat.is_lt(n, 10n), F.Z{a, r, h, l1, e, F.Tank{n, tk, tn, sn}, y, kk, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, rest) : Maybe<&2, B.Work>}:
  match n:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n+m:
      {==}

def gives_is(+t: M.Timing, +l: B.Luck, +k: B.Tick, z: F.Z, +rest: +List<Nat>) -> {gives(t, l, k, z, rest) == given(Nat.is_lt(F.k_n(F.z_p(z)), 10n), z, rest) : Maybe<&2, B.Work>}:
  match z:
    case F.Z{+a, +r, +h, +l1, +e, F.Tank{+n, +tk, +tn, +sn}, +y, +kk, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      ten_or(n, t, l, k, rest, tk, tn, sn, a, r, h, l1, e, y, kk, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold)

def back_of(ok: Bool, +m: Nat, +z: F.Z, +rest: +List<Nat>) ->
    {Li.back(given(ok, z, rest), En.Sand{}, m, M.Coal{}, F.k_turn(F.z_y(z)), 0n, F.work_at(F.Go{}, z, rest)) == B.Moved{En.stock(En.Sand{}, less(ok, 1n+m), M.Coal{}, F.k_turn(F.z_y(z)), 0n, True{}), F.work_at(F.Go{}, filled(ok, z), rest)} : B.Moved}:
  match ok:
    case True{}:
      Li.back_some(En.Sand{}, F.work_at(F.Go{}, filled(True{}, z), rest), m, M.Coal{}, F.k_turn(F.z_y(z)), 0n, F.work_at(F.Go{}, z, rest))
    case False{}:
      Li.back_none(En.Sand{}, m, M.Coal{}, F.k_turn(F.z_y(z)), 0n, F.work_at(F.Go{}, z, rest))

def go_on(+m: Nat, +t: M.Timing, +l: B.Luck, +k: B.Tick, +z: F.Z, +rest: +List<Nat>) ->
    {visit(t, l, F.Go{}, k, z, rest, 1n+m, 2n) == B.settle(14n, B.Moved{En.stock(En.Sand{}, less(Nat.is_lt(F.k_n(F.z_p(z)), 10n), 1n+m), M.Coal{}, F.k_turn(F.z_y(z)), 0n, True{}), F.work_at(F.Go{}, filled(Nat.is_lt(F.k_n(F.z_p(z)), 10n), z), rest)}) : B.Work}:
  %back_of(Nat.is_lt(F.k_n(F.z_p(z)), 10n), m, z, rest) : {visit(t, l, F.Go{}, k, z, rest, 1n+m, 2n) == B.settle(14n, _) : B.Work}
  %gives_is(t, l, k, z, rest) : {visit(t, l, F.Go{}, k, z, rest, 1n+m, 2n) == B.settle(14n, Li.back(_, En.Sand{}, m, M.Coal{}, F.k_turn(F.z_y(z)), 0n, F.work_at(F.Go{}, z, rest))) : B.Work}
  Equal.cong(B.Moved, B.Work, r => B.settle(14n, r), Li.links(True{}, En.Sand{}, 1n+m, F.k_take(F.z_y(z)), F.k_turn(F.z_y(z)), 2n, P.parts(t, l), k, 14n, 12n, Game.South{}, F.work_at(F.Go{}, z, rest)),
    Li.back(gives(t, l, k, z, rest), En.Sand{}, m, M.Coal{}, F.k_turn(F.z_y(z)), 0n, F.work_at(F.Go{}, z, rest)), Li.go_some(En.Sand{}, F.k_take(F.z_y(z)), m, F.k_turn(F.z_y(z)), 2n, P.parts(t, l), k, 14n, 12n, Game.South{}, F.work_at(F.Go{}, z, rest)))

def go(n: Nat, +t: M.Timing, +l: B.Luck, +k: B.Tick, +z: F.Z, +rest: +List<Nat>) ->
    {visit(t, l, F.Go{}, k, z, rest, n, 2n) == B.settle(14n, B.Moved{En.stock(En.Sand{}, less(some(n) && Nat.is_lt(F.k_n(F.z_p(z)), 10n), n), take_of(True{}, n, F.k_take(F.z_y(z))), F.k_turn(F.z_y(z)), 0n, True{}), F.work_at(F.Go{}, filled(some(n) && Nat.is_lt(F.k_n(F.z_p(z)), 10n), z), rest)}) : B.Work}:
  match n:
    case 0n:
      Equal.cong(B.Moved, B.Work, r => B.settle(14n, r), Li.links(True{}, En.Sand{}, 0n, F.k_take(F.z_y(z)), F.k_turn(F.z_y(z)), 2n, P.parts(t, l), k, 14n, 12n, Game.South{}, F.work_at(F.Go{}, z, rest)),
        B.Moved{En.stock(En.Sand{}, 0n, Li.after(F.k_take(F.z_y(z))), F.k_turn(F.z_y(z)), 0n, True{}), F.work_at(F.Go{}, z, rest)}, Li.go_none(En.Sand{}, F.k_take(F.z_y(z)), F.k_turn(F.z_y(z)), 2n, P.parts(t, l), k, 14n, 12n, Game.South{}, F.work_at(F.Go{}, z, rest)))
    case 1n+m:
      go_on(m, t, l, k, z, rest)

def rested(ok: Bool, +n: Nat, +tk: M.Item, +z: F.Z, +rest: +List<Nat>) ->
    {B.settle(14n, B.Moved{En.stock(En.Sand{}, n, tk, F.k_turn(F.z_y(z)), 0n, True{}), F.work_at(F.Go{}, filled(ok, z), rest)}) == F.work_at(F.Go{}, F.set_done(Con{14n, F.z_done(z)}, F.set_link(F.Tank{n, tk, F.k_turn(F.z_y(z)), True{}}, filled(ok, z))), rest) : B.Work}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def beat(b: F.Beat, +t: M.Timing, +l: B.Luck, +k: B.Tick, +z: F.Z, +rest: +List<Nat>) ->
    {visit(t, l, b, k, z, rest, F.k_n(F.z_y(z)), now_at(b, z, True{}, False{})) == F.work_at(b, after(b, z), rest) : B.Work}:
  match b:
    case F.Cold{}:
      {==}
    case F.Rest{}:
      {==}
    case F.Go{}:
      %rested(some(F.k_n(F.z_y(z))) && Nat.is_lt(F.k_n(F.z_p(z)), 10n), less(some(F.k_n(F.z_y(z))) && Nat.is_lt(F.k_n(F.z_p(z)), 10n), F.k_n(F.z_y(z))), take_of(True{}, F.k_n(F.z_y(z)), F.k_take(F.z_y(z))), z, rest) :
        {visit(t, l, F.Go{}, k, z, rest, F.k_n(F.z_y(z)), 2n) == _ : B.Work}
      go(F.k_n(F.z_y(z)), t, l, k, z, rest)

# In a tick with power, if it wasn't visited yet.
law link_goes:
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +k: B.Tick
  for +z: F.Z
  for +rest: +List<Nat>
  for +warm: {B.warm_of(k) == True{} : Bool}
  for +new: {F.k_seen(F.z_y(z)) == False{} : Bool}
  {Or.next(P.parts(t, l), k, F.work_at(b, z, Con{14n, rest})) == F.work_at(b, after(b, z), rest) : B.Work}

def link_goes(t, l, b, k, z, rest, warm, new):
  %Equal.sym(B.Work, Or.next(P.parts(t, l), k, F.work_at(b, z, Con{14n, rest})), visit(t, l, b, k, z, rest, F.k_n(F.z_y(z)), now_at(b, z, B.warm_of(k), F.k_seen(F.z_y(z)))), seen(t, l, b, k, z, rest)) : {_ == F.work_at(b, after(b, z), rest) : B.Work}
  %Equal.sym(Bool, B.warm_of(k), True{}, warm) : {visit(t, l, b, k, z, rest, F.k_n(F.z_y(z)), now_at(b, z, _, F.k_seen(F.z_y(z)))) == F.work_at(b, after(b, z), rest) : B.Work}
  %Equal.sym(Bool, F.k_seen(F.z_y(z)), False{}, new) : {visit(t, l, b, k, z, rest, F.k_n(F.z_y(z)), now_at(b, z, True{}, _)) == F.work_at(b, after(b, z), rest) : B.Work}
  beat(b, t, l, k, z, rest)

# The same with the first tick, when there is no power yet: it only remembers that it waited.
def beats(b: F.Beat, +t: M.Timing, +l: B.Luck, +k: B.Tick, +z: F.Z, +rest: +List<Nat>) ->
    {visit(t, l, b, k, z, rest, F.k_n(F.z_y(z)), now_at(b, z, F.had_of(b), False{})) == F.work_at(b, after(b, z), rest) : B.Work}:
  match b:
    case F.Cold{}:
      {==}
    case F.Rest{}:
      beat(F.Rest{}, t, l, k, z, rest)
    case F.Go{}:
      beat(F.Go{}, t, l, k, z, rest)

law link_beats:
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +k: B.Tick
  for +z: F.Z
  for +rest: +List<Nat>
  for +warm: {B.warm_of(k) == F.had_of(b) : Bool}
  for +new: {F.k_seen(F.z_y(z)) == False{} : Bool}
  {Or.next(P.parts(t, l), k, F.work_at(b, z, Con{14n, rest})) == F.work_at(b, after(b, z), rest) : B.Work}

def link_beats(t, l, b, k, z, rest, warm, new):
  %Equal.sym(B.Work, Or.next(P.parts(t, l), k, F.work_at(b, z, Con{14n, rest})), visit(t, l, b, k, z, rest, F.k_n(F.z_y(z)), now_at(b, z, B.warm_of(k), F.k_seen(F.z_y(z)))), seen(t, l, b, k, z, rest)) : {_ == F.work_at(b, after(b, z), rest) : B.Work}
  %Equal.sym(Bool, B.warm_of(k), F.had_of(b), warm) : {visit(t, l, b, k, z, rest, F.k_n(F.z_y(z)), now_at(b, z, _, F.k_seen(F.z_y(z)))) == F.work_at(b, after(b, z), rest) : B.Work}
  %Equal.sym(Bool, F.k_seen(F.z_y(z)), False{}, new) : {visit(t, l, b, k, z, rest, F.k_n(F.z_y(z)), now_at(b, z, F.had_of(b), _)) == F.work_at(b, after(b, z), rest) : B.Work}
  beats(b, t, l, k, z, rest)
