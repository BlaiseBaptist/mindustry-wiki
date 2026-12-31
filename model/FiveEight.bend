import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveBoard.bend as P
import ./FivePull.bend as Pu
import ./FiveState.bend as F
import ./FourUp.bend as U
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as V
import ./Stock.bend as St
import ./Timing.bend as T

# The neighbours of the unloader 8 of the print with five smelters: R, H, E and
# the phase end P, in any order. A step keeps them.

# ---- Which one it is ----

type Near is Data:
  R{}
  H{}
  E{}
  P{}

def at(k: Near) -> Nat:
  match k:
    case R{}:
      3n
    case H{}:
      5n
    case E{}:
      9n
    case P{}:
      12n

def way(k: Near) -> Game.Rot:
  match k:
    case R{}:
      Game.South{}
    case H{}:
      Game.West{}
    case E{}:
      Game.East{}
    case P{}:
      Game.North{}

def one(+k: Near, +u: Nat) -> B.Partner:
  B.Partner{at(k), way(k), u}

def fits(+k: Near, +to: Nat, +dir: Game.Rot) -> Bool:
  Nat.is_eq(to, at(k)) && B.same_rot(dir, way(k))

def known(+to: Nat, +dir: Game.Rot) -> Bool:
  fits(R{}, to, dir) || (fits(H{}, to, dir) || (fits(E{}, to, dir) || fits(P{}, to, dir)))

def there(+k: Near, ps: +List<B.Partner>) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{B.Partner{+to, +dir, u}, r}:
      fits(k, to, dir) || there(k, r)

def all(ps: +List<B.Partner>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{B.Partner{+to, +dir, u}, r}:
      known(to, dir) && all(r)

def Ok(+ps: +List<B.Partner>) -> Data:
  M.Both(M.Yes(all(ps)), M.Both(M.Yes(there(R{}, ps)), M.Both(M.Yes(there(H{}, ps)), M.Yes(there(E{}, ps)))))

# ---- Yes and no as facts ----

def rot_is(a: Game.Rot, b: Game.Rot, e: M.Yes(B.same_rot(a, b))) -> {a == b : Game.Rot}:
  match a b:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      Empty.absurd({Game.East{} == Game.North{} : Game.Rot}, A.false_true(e))
    case Game.East{} Game.West{}:
      Empty.absurd({Game.East{} == Game.West{} : Game.Rot}, A.false_true(e))
    case Game.East{} Game.South{}:
      Empty.absurd({Game.East{} == Game.South{} : Game.Rot}, A.false_true(e))
    case Game.North{} Game.East{}:
      Empty.absurd({Game.North{} == Game.East{} : Game.Rot}, A.false_true(e))
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      Empty.absurd({Game.North{} == Game.West{} : Game.Rot}, A.false_true(e))
    case Game.North{} Game.South{}:
      Empty.absurd({Game.North{} == Game.South{} : Game.Rot}, A.false_true(e))
    case Game.West{} Game.East{}:
      Empty.absurd({Game.West{} == Game.East{} : Game.Rot}, A.false_true(e))
    case Game.West{} Game.North{}:
      Empty.absurd({Game.West{} == Game.North{} : Game.Rot}, A.false_true(e))
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      Empty.absurd({Game.West{} == Game.South{} : Game.Rot}, A.false_true(e))
    case Game.South{} Game.East{}:
      Empty.absurd({Game.South{} == Game.East{} : Game.Rot}, A.false_true(e))
    case Game.South{} Game.North{}:
      Empty.absurd({Game.South{} == Game.North{} : Game.Rot}, A.false_true(e))
    case Game.South{} Game.West{}:
      Empty.absurd({Game.South{} == Game.West{} : Game.Rot}, A.false_true(e))
    case Game.South{} Game.South{}:
      {==}

def rot_self(a: Game.Rot) -> M.Yes(B.same_rot(a, a)):
  match a:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def both(a: Bool, b: Bool, e: M.Yes(a && b)) -> M.Both(M.Yes(a), M.Yes(b)):
  match a b:
    case True{} True{}:
      ({==}, {==})
    case True{} False{}:
      Empty.absurd(M.Both(M.Yes(True{}), M.Yes(False{})), A.false_true(e))
    case False{} +b:
      Empty.absurd(M.Both(M.Yes(False{}), M.Yes(b)), A.false_true(e))

def either(a: Bool, +b: Bool, +e: M.Yes(a || b)) -> St.OneOf(M.Yes(a), M.Yes(b)):
  match a:
    case True{}:
      Inl{{==}}
    case False{}:
      Inr{e}

def is_at(+k: Near, +to: Nat, +dir: Game.Rot, +e: M.Yes(fits(k, to, dir))) -> M.Both({to == at(k) : Nat}, {dir == way(k) : Game.Rot}):
  +y = {both(Nat.is_eq(to, at(k)), B.same_rot(dir, way(k)), e) : M.Both(M.Yes(Nat.is_eq(to, at(k))), M.Yes(B.same_rot(dir, way(k))))}
  (A.eq_of_is_eq(to, at(k), M.fst(M.Yes(Nat.is_eq(to, at(k))), M.Yes(B.same_rot(dir, way(k))), y)), rot_is(dir, way(k), M.snd(M.Yes(Nat.is_eq(to, at(k))), M.Yes(B.same_rot(dir, way(k))), y)))

def is_self(+k: Near) -> M.Yes(fits(k, at(k), way(k))):
  %Equal.sym(Bool, Nat.is_eq(at(k), at(k)), True{}, A.is_eq_refl(at(k))) : M.Yes(_ && B.same_rot(way(k), way(k)))
  rot_self(way(k))

# ---- There and the machine's Has ----

def yes_or_l(+a: Bool, +b: Bool, e: M.Yes(a)) -> M.Yes(a || b):
  %Equal.sym(Bool, a, True{}, e) : M.Yes(_ || b)
  {==}

def yes_or_r(a: Bool, b: Bool, +e: M.Yes(b)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      e

def has_go(+k: Near, +to: Nat, +dir: Game.Rot, +u: Nat, +r: +List<B.Partner>, x: St.OneOf(M.Yes(fits(k, to, dir)), M.Yes(there(k, r))), f: M.Yes(there(k, r)) -> U.Has(at(k), way(k), r)) -> U.Has(at(k), way(k), Con{B.Partner{to, dir, u}, r}):
  match x:
    case Inl{+a}:
      +y = {is_at(k, to, dir, a) : M.Both({to == at(k) : Nat}, {dir == way(k) : Game.Rot})}
      Inl{(M.fst({to == at(k) : Nat}, {dir == way(k) : Game.Rot}, y), M.snd({to == at(k) : Nat}, {dir == way(k) : Game.Rot}, y))}
    case Inr{+b}:
      Inr{f(b)}

def has_of(+k: Near, ps: +List<B.Partner>, +e: M.Yes(there(k, ps))) -> U.Has(at(k), way(k), ps):
  match ps:
    case Nil{}:
      Empty.absurd(U.Has(at(k), way(k), Nil{}), A.false_true(e))
    case Con{B.Partner{+to, +dir, +u}, +r}:
      has_go(k, to, dir, u, r, either(fits(k, to, dir), there(k, r), e), h => has_of(k, r, h))

def there_of(+k: Near, ps: +List<B.Partner>, h: U.Has(at(k), way(k), ps)) -> M.Yes(there(k, ps)):
  match ps:
    case Nil{}:
      Empty.absurd(M.Yes(False{}), h)
    case Con{B.Partner{+to, +dir, +u}, +r}:
      match h:
        case Inl{x}:
          (+a, b) = x
          yes_or_l(fits(k, to, dir), there(k, r), (%Equal.sym(Nat, to, at(k), a) : M.Yes(fits(k, _, dir))
            (%Equal.sym(Game.Rot, dir, way(k), b) : M.Yes(fits(k, at(k), _))
              is_self(k))))
        case Inr{y}:
          yes_or_r(fits(k, to, dir), there(k, r), there_of(k, r, y))

def known_of(ps: +List<B.Partner>, +to: Nat, +dir: Game.Rot, +e: M.Yes(all(ps)), h: U.Has(to, dir, ps)) -> M.Yes(known(to, dir)):
  match ps:
    case Nil{}:
      Empty.absurd(M.Yes(known(to, dir)), h)
    case Con{B.Partner{+t, +d, +u}, +r}:
      match h:
        case Inl{x}:
          (a, b) = x
          %a : M.Yes(known(_, dir))
          %b : M.Yes(known(t, _))
          M.fst(M.Yes(known(t, d)), M.Yes(all(r)), both(known(t, d), all(r), e))
        case Inr{z}:
          known_of(r, to, dir, M.snd(M.Yes(known(t, d)), M.Yes(all(r)), both(known(t, d), all(r), e)), z)

# One that isn't known.
def Odd(+ps: +List<B.Partner>) -> Type:
  &to:Nat -> &dir:Game.Rot -> (M.No(known(to, dir)) & U.Has(to, dir, ps))

def odd_on(+p: B.Partner, +r: +List<B.Partner>, o: Odd(r)) -> Odd(Con{p, r}):
  (+to, x) = o
  (+dir, y) = x
  (n, h) = y
  (to, (dir, (n, Inr{h})))

def odd_go(+to: Nat, +dir: Game.Rot, +u: Nat, +r: +List<B.Partner>, a: Bool, +q: {known(to, dir) == a : Bool}, +e: M.No(a && all(r)), f: M.No(all(r)) -> Odd(r)) -> Odd(Con{B.Partner{to, dir, u}, r}):
  match a:
    case True{}:
      odd_on(B.Partner{to, dir, u}, r, f(e))
    case False{}:
      (to, (dir, (q, Inl{({==}, {==})})))

def odd_of(ps: +List<B.Partner>, +e: M.No(all(ps))) -> Odd(ps):
  match ps:
    case Nil{}:
      Empty.absurd(Odd(Nil{}), A.true_false(e))
    case Con{B.Partner{+to, +dir, +u}, +r}:
      odd_go(to, dir, u, r, known(to, dir), {==}, e, h => odd_of(r, h))

# ---- A step keeps the four ----

def onto(+to: Nat, +dir: Game.Rot, +ps: +List<B.Partner>, +qs: +List<B.Partner>, x: (U.Has(to, dir, ps) -> U.Has(to, dir, qs)) & (U.Has(to, dir, qs) -> U.Has(to, dir, ps)), h: U.Has(to, dir, ps)) -> U.Has(to, dir, qs):
  (f, g) = x
  f(h)

def back(+to: Nat, +dir: Game.Rot, +ps: +List<B.Partner>, +qs: +List<B.Partner>, x: (U.Has(to, dir, ps) -> U.Has(to, dir, qs)) & (U.Has(to, dir, qs) -> U.Has(to, dir, ps)), h: U.Has(to, dir, qs)) -> U.Has(to, dir, ps):
  (f, g) = x
  g(h)

def no_odd(+ps: +List<B.Partner>, +qs: +List<B.Partner>, x: U.Kin(ps, qs), +e: M.Yes(all(ps)), o: Odd(qs)) -> Empty:
  (+to, y) = o
  (+dir, z) = y
  (n, h) = z
  A.true_false(Equal.trans(Bool, True{}, known(to, dir), False{}, Equal.sym(Bool, known(to, dir), True{}, known_of(ps, to, dir, e, back(to, dir, ps, qs, x(to, dir), h))), n))

def keeps_there(+k: Near, +ps: +List<B.Partner>, +qs: +List<B.Partner>, x: U.Kin(ps, qs), +e: M.Yes(there(k, ps))) -> M.Yes(there(k, qs)):
  there_of(k, qs, onto(at(k), way(k), ps, qs, x(at(k), way(k)), has_of(k, ps, e)))

def keeps_all(b: Bool, +ps: +List<B.Partner>, +qs: +List<B.Partner>, x: U.Kin(ps, qs), +e: M.Yes(all(ps)), +q: {all(qs) == b : Bool}) -> M.Yes(all(qs)):
  match b:
    case True{}:
      q
    case False{}:
      Empty.absurd(M.Yes(all(qs)), no_odd(ps, qs, x, e, odd_of(qs, q)))

law ok_after:
  for +ps: +List<B.Partner>
  for +parts: +List<B.Part>
  for +cells: +List<B.Cell>
  for +me: Nat
  for +item: M.Item
  for +a: Maybe<&2, Nat>
  for +b: Maybe<&2, Nat>
  for +h: Ok(ps)
  Ok(U.after(ps, parts, cells, me, item, a, b))

def ok_after(ps, parts, cells, me, item, a, b, h):
  (+h1, h2) = h
  (+h3, h4) = h2
  (+h5, +h6) = h4
  +qs = {U.after(ps, parts, cells, me, item, a, b) : +List<B.Partner>}
  (keeps_all(all(qs), ps, qs, U.kin(ps, parts, cells, me, item, a, b), h1, {==}), (keeps_there(R{}, ps, qs, U.kin(ps, parts, cells, me, item, a, b), h3),
    (keeps_there(H{}, ps, qs, U.kin(ps, parts, cells, me, item, a, b), h5), keeps_there(E{}, ps, qs, U.kin(ps, parts, cells, me, item, a, b), h6))))

# ---- Finding them in the list ----

def Seen(+k: Near, +ps: +List<B.Partner>) -> Type:
  &u:Nat -> U.Of(one(k, u), ps)

def seen_on(+k: Near, +p: B.Partner, +r: +List<B.Partner>, x: Seen(k, r)) -> Seen(k, Con{p, r}):
  (v, m) = x
  (v, Inr{m})

def seen_go(+k: Near, +to: Nat, +dir: Game.Rot, +u: Nat, +r: +List<B.Partner>, x: St.OneOf(M.Yes(fits(k, to, dir)), M.Yes(there(k, r))), f: M.Yes(there(k, r)) -> Seen(k, r)) -> Seen(k, Con{B.Partner{to, dir, u}, r}):
  match x:
    case Inl{+a}:
      +y = {is_at(k, to, dir, a) : M.Both({to == at(k) : Nat}, {dir == way(k) : Game.Rot})}
      (u, Inl{(%M.fst({to == at(k) : Nat}, {dir == way(k) : Game.Rot}, y) : {B.Partner{to, dir, u} == B.Partner{_, way(k), u} : B.Partner}
        (%M.snd({to == at(k) : Nat}, {dir == way(k) : Game.Rot}, y) : {B.Partner{to, dir, u} == B.Partner{to, _, u} : B.Partner}
          {==}))})
    case Inr{+b}:
      seen_on(k, B.Partner{to, dir, u}, r, f(b))

law seen:
  for +k: Near
  for ps: +List<B.Partner>
  for +e: M.Yes(there(k, ps))
  Seen(k, ps)

def seen(k, ps, e):
  match ps:
    case Nil{}:
      Empty.absurd(Seen(k, Nil{}), A.false_true(e))
    case Con{B.Partner{+to, +dir, +u}, +r}:
      seen_go(k, to, dir, u, r, either(fits(k, to, dir), there(k, r), e), h => seen(k, r, h))

def Named(+p: B.Partner) -> Data:
  Sigma<&2, &2, Near, +k => Sigma<&2, &2, Nat, +u => {p == one(k, u) : B.Partner}>>

def of_has(+p: B.Partner, ps: +List<B.Partner>, m: U.Of(p, ps)) -> U.Has(U.partner_to(p), U.partner_dir(p), ps):
  match ps:
    case Nil{}:
      Empty.absurd(Empty, m)
    case Con{+x, +r}:
      match m:
        case Inl{+e}:
          Inl{(Equal.cong(B.Partner, Nat, y => U.partner_to(y), x, p, e), Equal.cong(B.Partner, Game.Rot, y => U.partner_dir(y), x, p, e))}
        case Inr{o}:
          Inr{of_has(p, r, o)}

def named_as(+k: Near, +to: Nat, +dir: Game.Rot, +u: Nat, +e: M.Yes(fits(k, to, dir))) -> Named(B.Partner{to, dir, u}):
  +y = {is_at(k, to, dir, e) : M.Both({to == at(k) : Nat}, {dir == way(k) : Game.Rot})}
  (k, (u, (%M.fst({to == at(k) : Nat}, {dir == way(k) : Game.Rot}, y) : {B.Partner{to, dir, u} == B.Partner{_, way(k), u} : B.Partner}
    (%M.snd({to == at(k) : Nat}, {dir == way(k) : Game.Rot}, y) : {B.Partner{to, dir, u} == B.Partner{to, _, u} : B.Partner}
      {==}))))

def name4(+to: Nat, +dir: Game.Rot, +u: Nat, x: St.OneOf(M.Yes(fits(E{}, to, dir)), M.Yes(fits(P{}, to, dir)))) -> Named(B.Partner{to, dir, u}):
  match x:
    case Inl{+a}:
      named_as(E{}, to, dir, u, a)
    case Inr{+b}:
      named_as(P{}, to, dir, u, b)

def name3(+to: Nat, +dir: Game.Rot, +u: Nat, x: St.OneOf(M.Yes(fits(H{}, to, dir)), M.Yes(fits(E{}, to, dir) || fits(P{}, to, dir)))) -> Named(B.Partner{to, dir, u}):
  match x:
    case Inl{+a}:
      named_as(H{}, to, dir, u, a)
    case Inr{+b}:
      name4(to, dir, u, either(fits(E{}, to, dir), fits(P{}, to, dir), b))

def name2(+to: Nat, +dir: Game.Rot, +u: Nat, x: St.OneOf(M.Yes(fits(R{}, to, dir)), M.Yes(fits(H{}, to, dir) || (fits(E{}, to, dir) || fits(P{}, to, dir))))) -> Named(B.Partner{to, dir, u}):
  match x:
    case Inl{+a}:
      named_as(R{}, to, dir, u, a)
    case Inr{+b}:
      name3(to, dir, u, either(fits(H{}, to, dir), fits(E{}, to, dir) || fits(P{}, to, dir), b))

law named:
  for p: B.Partner
  for +ps: +List<B.Partner>
  for +h: M.Yes(all(ps))
  for m: U.Of(p, ps)
  Named(p)

def named(p, ps, h, m):
  match p:
    case B.Partner{+to, +dir, +u}:
      name2(to, dir, u, either(fits(R{}, to, dir), fits(H{}, to, dir) || (fits(E{}, to, dir) || fits(P{}, to, dir)), known_of(ps, to, dir, h, of_has(B.Partner{to, dir, u}, ps, m))))

# There are at least two.
def clash(+to: Nat, +dir: Game.Rot, +a: M.Yes(fits(R{}, to, dir)), +b: M.Yes(fits(H{}, to, dir))) -> Empty:
  +x = {is_at(R{}, to, dir, a) : M.Both({to == 3n : Nat}, {dir == Game.South{} : Game.Rot})}
  +y = {is_at(H{}, to, dir, b) : M.Both({to == 5n : Nat}, {dir == Game.West{} : Game.Rot})}
  A.false_true(Equal.trans(Bool, False{}, Nat.is_eq(3n, 5n), True{}, {==}, A.is_eq_of_eq(3n, 5n, Equal.trans(Nat, 3n, to, 5n, Equal.sym(Nat, to, 3n, M.fst({to == 3n : Nat}, {dir == Game.South{} : Game.Rot}, x)), M.fst({to == 5n : Nat}, {dir == Game.West{} : Game.Rot}, y)))))

def under_none(n: Nat) -> {Nat.is_lt(n, 0n) == False{} : Bool}:
  match n:
    case 0n:
      {==}
    case 1n+k:
      {==}

law many:
  for ps: +List<B.Partner>
  for +a: M.Yes(there(R{}, ps))
  for +b: M.Yes(there(H{}, ps))
  {Nat.is_lt(List.length(&2, B.Partner, ps), 2n) == False{} : Bool}

def lone(b: Bool, +e: M.Yes(b || False{})) -> M.Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      e

def many(ps, a, b):
  match ps:
    case Nil{}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(a))
    case Con{B.Partner{+to, +dir, u}, Nil{}}:
      Empty.absurd({True{} == False{} : Bool}, clash(to, dir, lone(fits(R{}, to, dir), a), lone(fits(H{}, to, dir), b)))
    case Con{x, Con{y, r}}:
      under_none(List.length(&2, B.Partner, r))

# ---- If the item can't move ----

def bare(+parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, p: B.Partner) -> B.Stat:
  match p:
    case B.Partner{+to, +dir, u}:
      B.Stat{to, dir, u, B.load_of(List.get(&2, B.Cell, cells, to), item), B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), item),
        B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, B.plain(me), item)}

def among(+p: B.Partner, ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, m: U.Of(p, ps)) -> U.Among(bare(parts, cells, me, item, p), B.stats(ps, parts, cells, me, item)):
  match ps:
    case Nil{}:
      Empty.absurd(Empty, m)
    case Con{B.Partner{+to, +dir, +u}, +r}:
      match m:
        case Inl{+q}:
          Inl{(%q : {bare(parts, cells, me, item, B.Partner{to, dir, u}) == bare(parts, cells, me, item, _) : B.Stat}
            {==})}
        case Inr{o}:
          Inr{among(p, r, parts, cells, me, item, o)}

def or_true(b: Bool) -> M.Yes(b || True{}):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def takes_now(x: B.Stat, +r: +List<B.Stat>, +t: Bool, +e: M.Yes(B.takes_of(x))) -> M.Yes(B.distinct(Con{x, r}, True{}, t)):
  match x:
    case B.Stat{to, dir, used, load, +gives, +takes}:
      %Equal.sym(Bool, takes, True{}, e) : M.Yes(((True{} && _) || (t && gives)) || B.distinct(r, True{}, t || _))
      {==}

def takes_on(x: B.Stat, +r: +List<B.Stat>, +t: Bool, +h: M.Yes(B.distinct(r, True{}, t || B.takes_of(x)))) -> M.Yes(B.distinct(Con{x, r}, True{}, t)):
  match x:
    case B.Stat{to, dir, used, load, +gives, +takes}:
      yes_or_r(takes || (t && gives), B.distinct(r, True{}, t || takes), h)

def gives_in(+g: Bool, +takes: Bool, +r: +List<B.Stat>) -> M.Yes(((g && takes) || True{}) || B.distinct(r, g || True{}, True{})):
  yes_or_l((g && takes) || True{}, B.distinct(r, g || True{}, True{}), or_true(g && takes))

def gives_now(x: B.Stat, +r: +List<B.Stat>, +g: Bool, +e: M.Yes(B.gives_of(x))) -> M.Yes(B.distinct(Con{x, r}, g, True{})):
  match x:
    case B.Stat{to, dir, used, load, +gives, +takes}:
      %Equal.sym(Bool, gives, True{}, e) : M.Yes(((g && takes) || (True{} && _)) || B.distinct(r, g || _, True{}))
      gives_in(g, takes, r)

def gives_on(x: B.Stat, +r: +List<B.Stat>, +g: Bool, +h: M.Yes(B.distinct(r, g || B.gives_of(x), True{}))) -> M.Yes(B.distinct(Con{x, r}, g, True{})):
  match x:
    case B.Stat{to, dir, used, load, +gives, +takes}:
      yes_or_r((g && takes) || gives, B.distinct(r, g || gives, True{}), h)

def same_or(a: Bool) -> {(a || True{}) == True{} : Bool}:
  or_true(a)

def head_takes(x: B.Stat, +r: +List<B.Stat>, +g: Bool, +t: Bool, +e: M.Yes(B.takes_of(x)), +h: M.Yes(B.distinct(r, g || B.gives_of(x), True{}))) -> M.Yes(B.distinct(Con{x, r}, g, t)):
  match x:
    case B.Stat{to, dir, used, load, +gives, +takes}:
      yes_or_r((g && takes) || (t && gives), B.distinct(r, g || gives, t || takes), (%Equal.sym(Bool, takes, True{}, e) : M.Yes(B.distinct(r, g || gives, t || _))
        (%Equal.sym(Bool, t || True{}, True{}, same_or(t)) : M.Yes(B.distinct(r, g || gives, _))
          h)))

def head_gives(x: B.Stat, +r: +List<B.Stat>, +g: Bool, +t: Bool, +e: M.Yes(B.gives_of(x)), +h: M.Yes(B.distinct(r, True{}, t || B.takes_of(x)))) -> M.Yes(B.distinct(Con{x, r}, g, t)):
  match x:
    case B.Stat{to, dir, used, load, +gives, +takes}:
      yes_or_r((g && takes) || (t && gives), B.distinct(r, g || gives, t || takes), (%Equal.sym(Bool, gives, True{}, e) : M.Yes(B.distinct(r, g || _, t || takes))
        (%Equal.sym(Bool, g || True{}, True{}, same_or(g)) : M.Yes(B.distinct(r, _, t || takes))
          h)))

def on_both(x: B.Stat, +r: +List<B.Stat>, +g: Bool, +t: Bool, +h: M.Yes(B.distinct(r, g || B.gives_of(x), t || B.takes_of(x)))) -> M.Yes(B.distinct(Con{x, r}, g, t)):
  match x:
    case B.Stat{to, dir, used, load, +gives, +takes}:
      yes_or_r((g && takes) || (t && gives), B.distinct(r, g || gives, t || takes), h)

# One has given, another takes: the item can move. Or the other way round.
def then_takes(+s: B.Stat, ss: +List<B.Stat>, +t: Bool, m: U.Among(s, ss), +e: M.Yes(B.takes_of(s))) -> M.Yes(B.distinct(ss, True{}, t)):
  match ss:
    case Nil{}:
      Empty.absurd(M.Yes(B.distinct(Nil{}, True{}, t)), m)
    case Con{+x, +r}:
      match m:
        case Inl{+q}:
          takes_now(x, r, t, (%Equal.sym(B.Stat, x, s, q) : M.Yes(B.takes_of(_))
            e))
        case Inr{o}:
          takes_on(x, r, t, then_takes(s, r, t || B.takes_of(x), o, e))

def then_gives(+s: B.Stat, ss: +List<B.Stat>, +g: Bool, m: U.Among(s, ss), +e: M.Yes(B.gives_of(s))) -> M.Yes(B.distinct(ss, g, True{})):
  match ss:
    case Nil{}:
      Empty.absurd(M.Yes(B.distinct(Nil{}, g, True{})), m)
    case Con{+x, +r}:
      match m:
        case Inl{+q}:
          gives_now(x, r, g, (%Equal.sym(B.Stat, x, s, q) : M.Yes(B.gives_of(_))
            e))
        case Inr{o}:
          gives_on(x, r, g, then_gives(s, r, g || B.gives_of(x), o, e))

law could:
  for +p: B.Stat
  for +q: B.Stat
  for ss: +List<B.Stat>
  for +g: Bool
  for +t: Bool
  for n: {p == q : B.Stat} -> Empty
  for m: U.Among(p, ss)
  for o: U.Among(q, ss)
  for +a: M.Yes(B.takes_of(p))
  for +b: M.Yes(B.gives_of(q))
  M.Yes(B.distinct(ss, g, t))

def could(p, q, ss, g, t, n, m, o, a, b):
  match ss:
    case Nil{}:
      Empty.absurd(M.Yes(B.distinct(Nil{}, g, t)), m)
    case Con{+x, +r}:
      match m o:
        case Inl{+e} Inl{+f}:
          Empty.absurd(M.Yes(B.distinct(Con{x, r}, g, t)), n(Equal.trans(B.Stat, p, x, q, Equal.sym(B.Stat, x, p, e), f)))
        case Inl{+e} Inr{k}:
          head_takes(x, r, g, t, (%Equal.sym(B.Stat, x, p, e) : M.Yes(B.takes_of(_))
            a), then_gives(q, r, g || B.gives_of(x), k, b))
        case Inr{k} Inl{+f}:
          head_gives(x, r, g, t, (%Equal.sym(B.Stat, x, q, f) : M.Yes(B.gives_of(_))
            b), then_takes(p, r, t || B.takes_of(x), k, a))
        case Inr{k} Inr{j}:
          on_both(x, r, g, t, could(p, q, r, g || B.gives_of(x), t || B.takes_of(x), n, k, j, a, b))
