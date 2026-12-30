import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as V
import ./Timing.bend as T

# What an unloader does, for every plant. The prints for four smelters and more
# feed some smelters through an unloader only; these laws say what they can
# count on.
#
# turn_comes: an unset unloader passes over an item that can be moved at most
# twice in a row.
# lifter_is: one update moves nothing, or one item from the neighbour that sorts
# last among those that give it to the one that sorts first among those that
# take it, through gates if there are any, and changes nothing else.
# fore_key: what sorting first means.

# ---- Which item ----

# Whether one neighbour gives the item and another takes it.
def can(+ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item) -> Bool:
  B.distinct(B.stats(ps, parts, cells, me, item), False{}, False{})

# How many items are asked before i, after `last` was moved.
def wait(last: M.Item, i: M.Item) -> Nat:
  match last i:
    case M.Sand{} M.Coal{}:
      0n
    case M.Sand{} M.Silicon{}:
      1n
    case M.Sand{} M.Sand{}:
      2n
    case M.Coal{} M.Silicon{}:
      0n
    case M.Coal{} M.Sand{}:
      1n
    case M.Coal{} M.Coal{}:
      2n
    case M.Silicon{} M.Sand{}:
      0n
    case M.Silicon{} M.Coal{}:
      1n
    case M.Silicon{} M.Silicon{}:
      2n

def Nearer(+last: M.Item, +c: M.Item, +i: M.Item) -> Type:
  {c == i : M.Item} | T.Le(1n+wait(c, i), wait(last, i))

def nth(n: Nat, a: Bool, b: Bool, c: Bool) -> Bool:
  match n:
    case 0n:
      a
    case 1n+m:
      match m:
        case 0n:
          b
        case 1n+k:
          c

def first_near(last: M.Item, i: M.Item) -> Nearer(last, B.after_item(last), i):
  match last i:
    case M.Sand{} M.Coal{}:
      Inl{{==}}
    case M.Sand{} M.Silicon{}:
      Inr{{==}}
    case M.Sand{} M.Sand{}:
      Inr{{==}}
    case M.Coal{} M.Silicon{}:
      Inl{{==}}
    case M.Coal{} M.Sand{}:
      Inr{{==}}
    case M.Coal{} M.Coal{}:
      Inr{{==}}
    case M.Silicon{} M.Sand{}:
      Inl{{==}}
    case M.Silicon{} M.Coal{}:
      Inr{{==}}
    case M.Silicon{} M.Silicon{}:
      Inr{{==}}

def second_near(last: M.Item, i: M.Item, -b: Bool, -c: Bool, e: M.Yes(nth(wait(last, i), False{}, b, c))) ->
    Nearer(last, B.after_item(B.after_item(last)), i):
  match last i:
    case M.Sand{} M.Coal{}:
      Empty.absurd(Nearer(M.Sand{}, M.Silicon{}, M.Coal{}), M.clash(e))
    case M.Sand{} M.Silicon{}:
      Inl{{==}}
    case M.Sand{} M.Sand{}:
      Inr{{==}}
    case M.Coal{} M.Silicon{}:
      Empty.absurd(Nearer(M.Coal{}, M.Sand{}, M.Silicon{}), M.clash(e))
    case M.Coal{} M.Sand{}:
      Inl{{==}}
    case M.Coal{} M.Coal{}:
      Inr{{==}}
    case M.Silicon{} M.Sand{}:
      Empty.absurd(Nearer(M.Silicon{}, M.Coal{}, M.Sand{}), M.clash(e))
    case M.Silicon{} M.Coal{}:
      Inl{{==}}
    case M.Silicon{} M.Silicon{}:
      Inr{{==}}

def third_near(last: M.Item, i: M.Item, -c: Bool, e: M.Yes(nth(wait(last, i), False{}, False{}, c))) -> {last == i : M.Item}:
  match last i:
    case M.Sand{} M.Coal{}:
      Empty.absurd({M.Sand{} == M.Coal{} : M.Item}, M.clash(e))
    case M.Sand{} M.Silicon{}:
      Empty.absurd({M.Sand{} == M.Silicon{} : M.Item}, M.clash(e))
    case M.Sand{} M.Sand{}:
      {==}
    case M.Coal{} M.Silicon{}:
      Empty.absurd({M.Coal{} == M.Silicon{} : M.Item}, M.clash(e))
    case M.Coal{} M.Sand{}:
      Empty.absurd({M.Coal{} == M.Sand{} : M.Item}, M.clash(e))
    case M.Coal{} M.Coal{}:
      {==}
    case M.Silicon{} M.Sand{}:
      Empty.absurd({M.Silicon{} == M.Sand{} : M.Item}, M.clash(e))
    case M.Silicon{} M.Coal{}:
      Empty.absurd({M.Silicon{} == M.Coal{} : M.Item}, M.clash(e))
    case M.Silicon{} M.Silicon{}:
      {==}

def nth_never(n: Nat, e: M.Yes(nth(n, False{}, False{}, False{}))) -> Empty:
  match n:
    case 0n:
      M.clash(e)
    case 1n+m:
      match m:
        case 0n:
          M.clash(e)
        case 1n+k:
          M.clash(e)

def in_turn(last: M.Item, i: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat,
  e: M.Yes(can(ps, parts, cells, me, i))) ->
    M.Yes(nth(wait(last, i), can(ps, parts, cells, me, B.after_item(last)), can(ps, parts, cells, me, B.after_item(B.after_item(last))),
      can(ps, parts, cells, me, last))):
  match last i:
    case M.Sand{} M.Coal{}:
      e
    case M.Sand{} M.Silicon{}:
      e
    case M.Sand{} M.Sand{}:
      e
    case M.Coal{} M.Silicon{}:
      e
    case M.Coal{} M.Sand{}:
      e
    case M.Coal{} M.Coal{}:
      e
    case M.Silicon{} M.Sand{}:
      e
    case M.Silicon{} M.Coal{}:
      e
    case M.Silicon{} M.Silicon{}:
      e

def picked(+ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +c: M.Item) -> Maybe<&2, B.Chosen>:
  Some{B.Chosen{c, B.stats(ps, parts, cells, me, c)}}

def Served(+last: M.Item, +i: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat,
  +got: Maybe<&2, B.Chosen>) -> Type:
  &c:M.Item -> ({got == picked(ps, parts, cells, me, c) : Maybe<&2, B.Chosen>} & Nearer(last, c, i))

def served(b1: Bool, b2: Bool, b3: Bool, +last: M.Item, +i: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>,
  +me: Nat, +e: M.Yes(nth(wait(last, i), b1, b2, b3))) ->
    Served(last, i, ps, parts, cells, me, B.or_try(B.chosen(b1, B.after_item(last), B.stats(ps, parts, cells, me, B.after_item(last))),
      u => B.or_try(B.chosen(b2, B.after_item(B.after_item(last)), B.stats(ps, parts, cells, me, B.after_item(B.after_item(last)))),
        v => B.chosen(b3, last, B.stats(ps, parts, cells, me, last))))):
  match b1 b2 b3:
    case True{} _ _:
      (B.after_item(last), ({==}, first_near(last, i)))
    case False{} True{} +b3:
      (B.after_item(B.after_item(last)), ({==}, second_near(last, i, True{}, b3, e)))
    case False{} False{} True{}:
      (last, ({==}, Inl{third_near(last, i, True{}, e)}))
    case False{} False{} False{}:
      Empty.absurd(Served(last, i, ps, parts, cells, me, None{}), nth_never(wait(last, i), e))

# While i can be moved, every step takes i or an item after which i has fewer
# items before it: i goes within three steps.
law turn_comes:
  for +last: M.Item
  for +i: M.Item
  for +ps: +List<B.Partner>
  for +parts: +List<B.Part>
  for +cells: +List<B.Cell>
  for +me: Nat
  for +e: M.Yes(can(ps, parts, cells, me, i))
  Served(last, i, ps, parts, cells, me, B.choose(None{}, last, ps, parts, cells, me))

def turn_comes(last, i, ps, parts, cells, me, e):
  served(can(ps, parts, cells, me, B.after_item(last)), can(ps, parts, cells, me, B.after_item(B.after_item(last))),
    can(ps, parts, cells, me, last), last, i, ps, parts, cells, me, in_turn(last, i, ps, parts, cells, me, e))

# ---- The order of the neighbours ----

def key_of(s: B.Stat) -> Nat:
  match s:
    case B.Stat{to, dir, used, load, +gives, +takes}:
      B.key(load, gives, takes)

def used_of(s: B.Stat) -> Nat:
  match s:
    case B.Stat{to, dir, used, load, gives, takes}:
      used

def load_at(s: B.Stat) -> Nat:
  match s:
    case B.Stat{to, dir, used, load, gives, takes}:
      load

def lex(+x: Nat, +y: Nat, +u: Nat, +v: Nat) -> Bool:
  Nat.is_lt(x, y) || (Nat.is_eq(x, y) && Nat.is_lt(u, v))

def before_lex(a: B.Stat, b: B.Stat) -> {B.before(a, b) == lex(key_of(a), key_of(b), used_of(b), used_of(a)) : Bool}:
  match a:
    case B.Stat{at, ad, au, al, +ag, +ak}:
      match b:
        case B.Stat{bt, bd, bu, bl, +bg, +bk}:
          {==}

# What lex says.
def Ahead(+x: Nat, +y: Nat, +u: Nat, +v: Nat) -> Type:
  T.Le(1n+x, y) | (M.Yes(Nat.is_eq(x, y)) & T.Le(1n+u, v))

def ahead_go(lt: Bool, eq: Bool, +x: Nat, +y: Nat, +u: Nat, +v: Nat, +p: {Nat.is_lt(x, y) == lt : Bool}, +q: {Nat.is_eq(x, y) == eq : Bool},
  e: M.Yes(lt || (eq && Nat.is_lt(u, v)))) -> Ahead(x, y, u, v):
  match lt eq:
    case True{} _:
      Inl{(%A.lt_succ_le(x, y) : M.Yes(_)
        p)}
    case False{} True{}:
      Inr{(q, (%A.lt_succ_le(u, v) : M.Yes(_)
        e))}
    case False{} False{}:
      Empty.absurd(Ahead(x, y, u, v), M.clash(e))

def ahead_of(+x: Nat, +y: Nat, +u: Nat, +v: Nat, e: M.Yes(lex(x, y, u, v))) -> Ahead(x, y, u, v):
  ahead_go(Nat.is_lt(x, y), Nat.is_eq(x, y), x, y, u, v, {==}, {==}, e)

def or_true(a: Bool) -> M.Yes(a || True{}):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def of_ahead(+x: Nat, +y: Nat, +u: Nat, +v: Nat, h: Ahead(x, y, u, v)) -> M.Yes(lex(x, y, u, v)):
  match h:
    case Inl{a}:
      %Equal.sym(Bool, Nat.is_lt(x, y), True{}, (%Equal.sym(Bool, Nat.is_lt(x, y), Nat.is_le(1n+x, y), A.lt_succ_le(x, y)) : M.Yes(_)
        a)) : M.Yes(_ || (Nat.is_eq(x, y) && Nat.is_lt(u, v)))
      {==}
    case Inr{r}:
      (q, b) = r
      %Equal.sym(Bool, Nat.is_eq(x, y) && Nat.is_lt(u, v), True{}, M.joined(Nat.is_eq(x, y), Nat.is_lt(u, v), q,
        (%Equal.sym(Bool, Nat.is_lt(u, v), Nat.is_le(1n+u, v), A.lt_succ_le(u, v)) : M.Yes(_)
          b))) : M.Yes(Nat.is_lt(x, y) || _)
      or_true(Nat.is_lt(x, y))

def chain(+a: Nat, +b: Nat, +c: Nat, +x: T.Le(1n+a, b), +y: T.Le(1n+b, c)) -> T.Le(1n+a, c):
  T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}},
    [T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [a, b, c], (x, (y, Unit{})), {==})

def ahead_less(+x: Nat, +y: Nat, +z: Nat, +u: Nat, +v: Nat, +w: Nat, r: M.Yes(Nat.is_eq(x, y)) & T.Le(1n+v, u), +q: T.Le(1n+y, z)) ->
    Ahead(x, z, w, u):
  (p, h) = r
  Inl{(%Equal.sym(Nat, x, y, M.nat_sound(x, y, p)) : T.Le(1n+_, z)
    q)}

def less_ahead(+x: Nat, +y: Nat, +z: Nat, +u: Nat, +v: Nat, +w: Nat, +p: T.Le(1n+x, y), r: M.Yes(Nat.is_eq(y, z)) & T.Le(1n+w, v)) ->
    Ahead(x, z, w, u):
  (q, h) = r
  Inl{(%M.nat_sound(y, z, q) : T.Le(1n+x, _)
    p)}

def even_ahead(+x: Nat, +y: Nat, +z: Nat, +u: Nat, +v: Nat, +w: Nat, +p: M.Yes(Nat.is_eq(x, y)), +h: T.Le(1n+v, u),
  r: M.Yes(Nat.is_eq(y, z)) & T.Le(1n+w, v)) -> Ahead(x, z, w, u):
  (+q, +k) = r
  Inr{((%Equal.sym(Nat, x, y, M.nat_sound(x, y, p)) : M.Yes(Nat.is_eq(_, z))
    q), chain(w, v, u, k, h))}

def even_even(+x: Nat, +y: Nat, +z: Nat, +u: Nat, +v: Nat, +w: Nat, r: M.Yes(Nat.is_eq(x, y)) & T.Le(1n+v, u),
  s: M.Yes(Nat.is_eq(y, z)) & T.Le(1n+w, v)) -> Ahead(x, z, w, u):
  (+p, +h) = r
  even_ahead(x, y, z, u, v, w, p, h, s)

def ahead_chain(+x: Nat, +y: Nat, +z: Nat, +u: Nat, +v: Nat, +w: Nat, a: Ahead(x, y, v, u), b: Ahead(y, z, w, v)) -> Ahead(x, z, w, u):
  match a b:
    case Inl{+p} Inl{+q}:
      Inl{chain(x, y, z, p, q)}
    case Inl{+p} Inr{r}:
      less_ahead(x, y, z, u, v, w, p, r)
    case Inr{r} Inl{+q}:
      ahead_less(x, y, z, u, v, w, r, q)
    case Inr{r} Inr{s}:
      even_even(x, y, z, u, v, w, r, s)

def before_chain(+a: B.Stat, +b: B.Stat, +c: B.Stat, +p: M.Yes(B.before(a, b)), +q: M.Yes(B.before(b, c))) -> M.Yes(B.before(a, c)):
  %Equal.sym(Bool, B.before(a, c), lex(key_of(a), key_of(c), used_of(c), used_of(a)), before_lex(a, c)) : M.Yes(_)
  of_ahead(key_of(a), key_of(c), used_of(c), used_of(a), ahead_chain(key_of(a), key_of(b), key_of(c), used_of(a), used_of(b), used_of(c),
    ahead_of(key_of(a), key_of(b), used_of(b), used_of(a), (%before_lex(a, b) : M.Yes(_)
      p)),
    ahead_of(key_of(b), key_of(c), used_of(c), used_of(b), (%before_lex(b, c) : M.Yes(_)
      q))))

def never_less(+x: Nat, +a: T.Le(1n+x, x)) -> Empty:
  A.true_false(Equal.trans(Bool, True{}, Nat.is_lt(x, x), False{}, Equal.sym(Bool, Nat.is_lt(x, x), True{},
    (%Equal.sym(Bool, Nat.is_lt(x, x), Nat.is_le(1n+x, x), A.lt_succ_le(x, x)) : M.Yes(_)
      a)), A.lt_irrefl(x)))

def never_even(+x: Nat, +u: Nat, r: M.Yes(Nat.is_eq(x, x)) & T.Le(1n+u, u)) -> Empty:
  (q, b) = r
  never_less(u, b)

def never_ahead(+x: Nat, +u: Nat, h: Ahead(x, x, u, u)) -> Empty:
  match h:
    case Inl{a}:
      never_less(x, a)
    case Inr{r}:
      never_even(x, u, r)

def before_never(+a: B.Stat, +e: M.Yes(B.before(a, a))) -> Empty:
  never_ahead(key_of(a), used_of(a), ahead_of(key_of(a), key_of(a), used_of(a), used_of(a), (%before_lex(a, a) : M.Yes(_)
    e)))

# b does not sort before a: a may stand in front of it.
def Fore(+a: B.Stat, +b: B.Stat) -> Data:
  M.No(B.before(b, a))

def no_of(b: Bool, e: M.Yes(b) -> Empty) -> M.No(b):
  match b:
    case True{}:
      Empty.absurd(M.No(True{}), e({==}))
    case False{}:
      {==}

def yes_no(-b: Bool, x: M.Yes(b), y: M.No(b)) -> Empty:
  A.true_false(Equal.trans(Bool, True{}, b, False{}, Equal.sym(Bool, b, True{}, x), y))

def fore_same(+a: B.Stat) -> Fore(a, a):
  no_of(B.before(a, a), e => before_never(a, e))

def fore_of(+a: B.Stat, +b: B.Stat, +p: M.Yes(B.before(a, b))) -> Fore(a, b):
  no_of(B.before(b, a), e => before_never(a, before_chain(a, b, a, p, e)))

# a sorts before b, and b may stand in front of c.
def fore_on(+a: B.Stat, +b: B.Stat, +c: B.Stat, +p: M.Yes(B.before(a, b)), +q: Fore(b, c)) -> Fore(a, c):
  no_of(B.before(c, a), e => yes_no(B.before(c, b), before_chain(c, a, b, e, p), q))

def no_left(a: Bool, -b: Bool, e: M.No(a || b)) -> M.No(a):
  match a:
    case True{}:
      e
    case False{}:
      {==}

# So a stands no higher than b in the key: 0 for an empty block that only takes, such as a gate; 31 + load for a smelter
# that gives and takes; 93 + load for one that only gives.
law fore_key:
  for +a: B.Stat
  for +b: B.Stat
  for +h: Fore(a, b)
  T.Le(key_of(a), key_of(b))

def fore_key(a, b, h):
  A.le_of_lt_false(key_of(b), key_of(a), no_left(Nat.is_lt(key_of(b), key_of(a)), Nat.is_eq(key_of(b), key_of(a)) && Nat.is_lt(used_of(a), used_of(b)),
    (%before_lex(b, a) : M.No(_)
      h)))

# ---- The sorted neighbours ----

def All(+a: B.Stat, ss: +List<B.Stat>) -> Data:
  match ss:
    case Nil{}:
      Unit
    case Con{+s, rest}:
      M.Both(Fore(a, s), All(a, rest))

def Sorted(ss: +List<B.Stat>) -> Data:
  match ss:
    case Nil{}:
      Unit
    case Con{+s, +rest}:
      M.Both(All(s, rest), Sorted(rest))

def all_on(+a: B.Stat, +b: B.Stat, ss: +List<B.Stat>, +p: M.Yes(B.before(a, b)), +h: All(b, ss)) -> All(a, ss):
  match ss:
    case Nil{}:
      Unit{}
    case Con{+s, +rest}:
      (+x, +y) = h
      (fore_on(a, b, s, p, x), all_on(a, b, rest, p, y))

def all_ins(yes: Bool, +a: B.Stat, +x: B.Stat, +e: B.Stat, +rest: +List<B.Stat>, +p: Fore(a, x), +h: All(a, e <> rest),
  ih: All(a, B.insert(x, rest))) -> All(a, B.ins(yes, x, e, rest, u => B.insert(x, rest))):
  match yes:
    case True{}:
      (p, h)
    case False{}:
      (M.fst(Fore(a, e), All(a, rest), h), ih)

def all_insert(+a: B.Stat, +x: B.Stat, ss: +List<B.Stat>, +p: Fore(a, x), +h: All(a, ss)) -> All(a, B.insert(x, ss)):
  match ss:
    case Nil{}:
      (p, Unit{})
    case Con{+e, +rest}:
      all_ins(B.before(x, e), a, x, e, rest, p, h, all_insert(a, x, rest, p, M.snd(Fore(a, e), All(a, rest), h)))

def ins_sorted(yes: Bool, +x: B.Stat, +e: B.Stat, +rest: +List<B.Stat>, +q: {B.before(x, e) == yes : Bool}, +h: Sorted(e <> rest),
  ih: Sorted(B.insert(x, rest))) -> Sorted(B.ins(yes, x, e, rest, u => B.insert(x, rest))):
  match yes:
    case True{}:
      ((fore_of(x, e, q), all_on(x, e, rest, q, M.fst(All(e, rest), Sorted(rest), h))), h)
    case False{}:
      (all_insert(e, x, rest, q, M.fst(All(e, rest), Sorted(rest), h)), ih)

def insert_sorted(+x: B.Stat, ss: +List<B.Stat>, +h: Sorted(ss)) -> Sorted(B.insert(x, ss)):
  match ss:
    case Nil{}:
      (Unit{}, Unit{})
    case Con{+e, +rest}:
      ins_sorted(B.before(x, e), x, e, rest, {==}, h, insert_sorted(x, rest, M.snd(All(e, rest), Sorted(rest), h)))

def sort_sorted(ss: +List<B.Stat>, +acc: +List<B.Stat>, +h: Sorted(acc)) -> Sorted(B.sort(ss, acc)):
  match ss:
    case Nil{}:
      h
    case Con{+s, +rest}:
      sort_sorted(rest, B.insert(s, acc), insert_sorted(s, acc, h))

# ---- Nobody is lost in the sorting ----

def Among(+s: B.Stat, ss: +List<B.Stat>) -> Type:
  match ss:
    case Nil{}:
      Empty
    case Con{x, rest}:
      {x == s : B.Stat} | Among(s, rest)

def ins_new(yes: Bool, +x: B.Stat, +e: B.Stat, +rest: +List<B.Stat>, ih: Among(x, B.insert(x, rest))) ->
    Among(x, B.ins(yes, x, e, rest, u => B.insert(x, rest))):
  match yes:
    case True{}:
      Inl{{==}}
    case False{}:
      Inr{ih}

def insert_new(+x: B.Stat, ss: +List<B.Stat>) -> Among(x, B.insert(x, ss)):
  match ss:
    case Nil{}:
      Inl{{==}}
    case Con{+e, +rest}:
      ins_new(B.before(x, e), x, e, rest, insert_new(x, rest))

def ins_old(yes: Bool, +s: B.Stat, +x: B.Stat, +e: B.Stat, +rest: +List<B.Stat>, h: Among(s, e <> rest),
  ih: Among(s, rest) -> Among(s, B.insert(x, rest))) -> Among(s, B.ins(yes, x, e, rest, u => B.insert(x, rest))):
  match yes:
    case True{}:
      Inr{h}
    case False{}:
      match h:
        case Inl{q}:
          Inl{q}
        case Inr{r}:
          Inr{ih(r)}

def insert_old(+s: B.Stat, +x: B.Stat, ss: +List<B.Stat>, h: Among(s, ss)) -> Among(s, B.insert(x, ss)):
  match ss:
    case Nil{}:
      Inr{h}
    case Con{+e, +rest}:
      ins_old(B.before(x, e), s, x, e, rest, h, r => insert_old(s, x, rest, r))

def deeper(+s: B.Stat, +x: B.Stat, +e: B.Stat, +rest: +List<B.Stat>, h: {x == s : B.Stat} | Among(s, rest)) ->
    {x == s : B.Stat} | Among(s, e <> rest):
  match h:
    case Inl{q}:
      Inl{q}
    case Inr{t}:
      Inr{Inr{t}}

def ins_from(yes: Bool, +s: B.Stat, +x: B.Stat, +e: B.Stat, +rest: +List<B.Stat>, h: Among(s, B.ins(yes, x, e, rest, u => B.insert(x, rest))),
  ih: Among(s, B.insert(x, rest)) -> ({x == s : B.Stat} | Among(s, rest))) -> {x == s : B.Stat} | Among(s, e <> rest):
  match yes:
    case True{}:
      h
    case False{}:
      match h:
        case Inl{q}:
          Inr{Inl{q}}
        case Inr{r}:
          deeper(s, x, e, rest, ih(r))

def insert_from(+s: B.Stat, +x: B.Stat, ss: +List<B.Stat>, h: Among(s, B.insert(x, ss))) -> {x == s : B.Stat} | Among(s, ss):
  match ss:
    case Nil{}:
      h
    case Con{+e, +rest}:
      ins_from(B.before(x, e), s, x, e, rest, h, r => insert_from(s, x, rest, r))

def sort_keeps(+s: B.Stat, ss: +List<B.Stat>, +acc: +List<B.Stat>, h: Among(s, ss) | Among(s, acc)) -> Among(s, B.sort(ss, acc)):
  match ss:
    case Nil{}:
      match h:
        case Inl{e}:
          Empty.absurd(Among(s, acc), e)
        case Inr{r}:
          r
    case Con{+x, +rest}:
      match h:
        case Inl{l}:
          match l:
            case Inl{+q}:
              sort_keeps(s, rest, B.insert(x, acc), Inr{(%Equal.sym(B.Stat, x, s, q) : Among(s, B.insert(_, acc))
                insert_new(s, acc))})
            case Inr{r}:
              sort_keeps(s, rest, B.insert(x, acc), Inl{r})
        case Inr{r}:
          sort_keeps(s, rest, B.insert(x, acc), Inr{insert_old(s, x, acc, r)})

def either(+s: B.Stat, +x: B.Stat, +rest: +List<B.Stat>, +acc: +List<B.Stat>, h: {x == s : B.Stat} | Among(s, acc)) ->
    Among(s, x <> rest) | Among(s, acc):
  match h:
    case Inl{q}:
      Inl{Inl{q}}
    case Inr{r}:
      Inr{r}

def sort_from.go(+s: B.Stat, +x: B.Stat, +rest: +List<B.Stat>, +acc: +List<B.Stat>, h: Among(s, rest) | Among(s, B.insert(x, acc))) ->
    Among(s, x <> rest) | Among(s, acc):
  match h:
    case Inl{r}:
      Inl{Inr{r}}
    case Inr{a}:
      either(s, x, rest, acc, insert_from(s, x, acc, a))

def sort_from(+s: B.Stat, ss: +List<B.Stat>, +acc: +List<B.Stat>, h: Among(s, B.sort(ss, acc))) -> Among(s, ss) | Among(s, acc):
  match ss:
    case Nil{}:
      Inr{h}
    case Con{+x, +rest}:
      sort_from.go(s, x, rest, acc, sort_from(s, rest, B.insert(x, acc), h))

# ---- The first that takes, the last that gives ----

def all_at(+a: B.Stat, +s: B.Stat, ss: +List<B.Stat>, +h: All(a, ss), m: Among(s, ss)) -> Fore(a, s):
  match ss:
    case Nil{}:
      Empty.absurd(Fore(a, s), m)
    case Con{+x, +rest}:
      match m:
        case Inl{+q}:
          %q : Fore(a, _)
          M.fst(Fore(a, x), All(a, rest), h)
        case Inr{r}:
          all_at(a, s, rest, M.snd(Fore(a, x), All(a, rest), h), r)

# t stands in front of all that take the item.
def Front(+t: B.Stat, +ss: +List<B.Stat>) -> Type:
  @+s:B.Stat -> @m:Among(s, ss) -> @e:M.Yes(B.takes_of(s)) -> Fore(t, s)

# g stands behind all that give it.
def Back(+g: B.Stat, +ss: +List<B.Stat>) -> Type:
  @+s:B.Stat -> @m:Among(s, ss) -> @e:M.Yes(B.gives_of(s)) -> Fore(s, g)

def First(+ss: +List<B.Stat>, got: Maybe<&2, B.Stat>) -> Type:
  match got:
    case None{}:
      @+s:B.Stat -> @m:Among(s, ss) -> M.No(B.takes_of(s))
    case Some{+t}:
      Among(t, ss) & (M.Yes(B.takes_of(t)) & Front(t, ss))

def Last(+ss: +List<B.Stat>, got: Maybe<&2, B.Stat>) -> Type:
  match got:
    case None{}:
      @+s:B.Stat -> @m:Among(s, ss) -> M.No(B.gives_of(s))
    case Some{+g}:
      Among(g, ss) & (M.Yes(B.gives_of(g)) & Back(g, ss))

def front_head(+x: B.Stat, +rest: +List<B.Stat>, +h: All(x, rest), +s: B.Stat, m: Among(s, x <> rest)) -> Fore(x, s):
  match m:
    case Inl{+q}:
      %q : Fore(x, _)
      fore_same(x)
    case Inr{r}:
      all_at(x, s, rest, h, r)

def none_on(+x: B.Stat, +rest: +List<B.Stat>, +s: B.Stat, +no: M.No(B.takes_of(x)), m: Among(s, x <> rest),
  ih: Among(s, rest) -> M.No(B.takes_of(s))) -> M.No(B.takes_of(s)):
  match m:
    case Inl{+q}:
      %q : M.No(B.takes_of(_))
      no
    case Inr{r}:
      ih(r)

def front_on(+x: B.Stat, +t: B.Stat, +rest: +List<B.Stat>, +s: B.Stat, +no: M.No(B.takes_of(x)), m: Among(s, x <> rest),
  +e: M.Yes(B.takes_of(s)), ih: Among(s, rest) -> M.Yes(B.takes_of(s)) -> Fore(t, s)) -> Fore(t, s):
  match m:
    case Inl{+q}:
      Empty.absurd(Fore(t, s), yes_no(B.takes_of(s), e, (%q : M.No(B.takes_of(_))
        no)))
    case Inr{r}:
      ih(r, e)

def first_later(got: Maybe<&2, B.Stat>, +x: B.Stat, +rest: +List<B.Stat>, +no: M.No(B.takes_of(x)), f: First(rest, got)) ->
    First(x <> rest, got):
  match got:
    case None{}:
      s => m => none_on(x, rest, s, no, m, r => f(s, r))
    case Some{+t}:
      (a, r1) = f
      (b, c) = r1
      (Inr{a}, (b, s => m => e => front_on(x, t, rest, s, no, m, e, r => f2 => c(s, r, f2))))

def first_here(yes: Bool, +x: B.Stat, +rest: +List<B.Stat>, +q: {B.takes_of(x) == yes : Bool}, +h: All(x, rest),
  ih: First(rest, B.first_taker(rest))) -> First(x <> rest, B.first_if(yes, x, u => B.first_taker(rest))):
  match yes:
    case True{}:
      (Inl{{==}}, (q, s => m => e => front_head(x, rest, h, s, m)))
    case False{}:
      first_later(B.first_taker(rest), x, rest, q, ih)

def first_is(ss: +List<B.Stat>, +h: Sorted(ss)) -> First(ss, B.first_taker(ss)):
  match ss:
    case Nil{}:
      s => m => Empty.absurd(M.No(B.takes_of(s)), m)
    case Con{+x, +rest}:
      first_here(B.takes_of(x), x, rest, {==}, M.fst(All(x, rest), Sorted(rest), h), first_is(rest, M.snd(All(x, rest), Sorted(rest), h)))

def back_on(+x: B.Stat, +g: B.Stat, +rest: +List<B.Stat>, +h: Fore(x, g), +s: B.Stat, m: Among(s, x <> rest),
  ih: Among(s, rest) -> Fore(s, g)) -> Fore(s, g):
  match m:
    case Inl{+q}:
      %q : Fore(_, g)
      h
    case Inr{r}:
      ih(r)

def back_head(+x: B.Stat, +rest: +List<B.Stat>, +s: B.Stat, m: Among(s, x <> rest), +e: M.Yes(B.gives_of(s)),
  ih: Among(s, rest) -> M.No(B.gives_of(s))) -> Fore(s, x):
  match m:
    case Inl{+q}:
      %q : Fore(_, x)
      fore_same(x)
    case Inr{r}:
      Empty.absurd(Fore(s, x), yes_no(B.gives_of(s), e, ih(r)))

def none_gives(+x: B.Stat, +rest: +List<B.Stat>, +s: B.Stat, +no: M.No(B.gives_of(x)), m: Among(s, x <> rest),
  ih: Among(s, rest) -> M.No(B.gives_of(s))) -> M.No(B.gives_of(s)):
  match m:
    case Inl{+q}:
      %q : M.No(B.gives_of(_))
      no
    case Inr{r}:
      ih(r)

def last_found(+x: B.Stat, +g: B.Stat, +rest: +List<B.Stat>, +h: All(x, rest), +b: M.Yes(B.gives_of(g)), c: Back(g, rest), +f: Fore(x, g),
  a: Among(g, rest)) -> Last(x <> rest, Some{g}):
  (Inr{a}, (b, s => m => e => back_on(x, g, rest, f, s, m, r => c(s, r, e))))

def twice_on(+s: B.Stat, +x: B.Stat, +rest: +List<B.Stat>, two: Among(s, rest) & Among(s, rest)) -> Among(s, x <> rest) & Among(s, x <> rest):
  (a, b) = two
  (Inr{a}, Inr{b})

# The place of s, twice.
def among_twice(+s: B.Stat, ss: +List<B.Stat>, m: Among(s, ss)) -> Among(s, ss) & Among(s, ss):
  match ss:
    case Nil{}:
      Empty.absurd(Empty & Empty, m)
    case Con{+x, +rest}:
      match m:
        case Inl{+q}:
          (Inl{q}, Inl{q})
        case Inr{r}:
          twice_on(s, x, rest, among_twice(s, rest, r))

def last_later(+x: B.Stat, +g: B.Stat, +rest: +List<B.Stat>, +h: All(x, rest), +b: M.Yes(B.gives_of(g)), c: Back(g, rest),
  two: Among(g, rest) & Among(g, rest)) -> Last(x <> rest, Some{g}):
  (a, a2) = two
  last_found(x, g, rest, h, b, c, all_at(x, g, rest, h, a), a2)

def last_here(got: Maybe<&2, B.Stat>, yes: Bool, +x: B.Stat, +rest: +List<B.Stat>, +q: {B.gives_of(x) == yes : Bool}, +h: All(x, rest),
  f: Last(rest, got)) -> Last(x <> rest, B.last_if(got, yes, x)):
  match got yes:
    case Some{+g} _:
      (a, r1) = f
      (b, c) = r1
      last_later(x, g, rest, h, b, c, among_twice(g, rest, a))
    case None{} True{}:
      (Inl{{==}}, (q, s => m => e => back_head(x, rest, s, m, e, r => f(s, r))))
    case None{} False{}:
      s => m => none_gives(x, rest, s, q, m, r => f(s, r))

def last_is(ss: +List<B.Stat>, +h: Sorted(ss)) -> Last(ss, B.last_giver(ss)):
  match ss:
    case Nil{}:
      s => m => Empty.absurd(M.No(B.gives_of(s)), m)
    case Con{+x, +rest}:
      last_here(B.last_giver(rest), B.gives_of(x), x, rest, {==}, M.fst(All(x, rest), Sorted(rest), h),
        last_is(rest, M.snd(All(x, rest), Sorted(rest), h)))

# ---- The neighbours as they are kept, and as a step sees them ----

def Of(+p: B.Partner, ps: +List<B.Partner>) -> Type:
  match ps:
    case Nil{}:
      Empty
    case Con{x, rest}:
      {x == p : B.Partner} | Of(p, rest)

# What a step sees of a neighbour, one step longer unused.
def look(+parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, p: B.Partner) -> B.Stat:
  match p:
    case B.Partner{+to, +dir, used}:
      B.Stat{to, dir, 1n+used, B.load_of(List.get(&2, B.Cell, cells, to), item),
        B.gives_at(List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), item),
        B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, B.plain(me), item)}

def seen(+ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item) -> +List<B.Stat>:
  B.bump(B.stats(ps, parts, cells, me, item))

def looked(+p: B.Partner, ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, m: Of(p, ps)) ->
    Among(look(parts, cells, me, item, p), seen(ps, parts, cells, me, item)):
  match ps:
    case Nil{}:
      Empty.absurd(Empty, m)
    case Con{B.Partner{+to, +dir, +used}, +rest}:
      match m:
        case Inl{+q}:
          Inl{(%q : {look(parts, cells, me, item, B.Partner{to, dir, used}) == look(parts, cells, me, item, _) : B.Stat}
            {==})}
        case Inr{r}:
          Inr{looked(p, rest, parts, cells, me, item, r)}

def Whose(+s: B.Stat, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item) -> Type:
  &p:B.Partner -> (Of(p, ps) & {look(parts, cells, me, item, p) == s : B.Stat})

def whose_on(+x: B.Partner, +s: B.Stat, +rest: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item,
  h: Whose(s, rest, parts, cells, me, item)) -> Whose(s, x <> rest, parts, cells, me, item):
  (p, r) = h
  (a, b) = r
  (p, (Inr{a}, b))

def whose(+s: B.Stat, ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item,
  m: Among(s, seen(ps, parts, cells, me, item))) -> Whose(s, ps, parts, cells, me, item):
  match ps:
    case Nil{}:
      Empty.absurd(Whose(s, Nil{}, parts, cells, me, item), m)
    case Con{B.Partner{+to, +dir, +used}, +rest}:
      match m:
        case Inl{+q}:
          (B.Partner{to, dir, used}, (Inl{{==}}, q))
        case Inr{r}:
          whose_on(B.Partner{to, dir, used}, s, rest, parts, cells, me, item, whose(s, rest, parts, cells, me, item, r))

# ---- Someone gives, someone takes ----

def Giver(+ss: +List<B.Stat>) -> Type:
  &s:B.Stat -> (Among(s, ss) & M.Yes(B.gives_of(s)))

def Taker(+ss: +List<B.Stat>) -> Type:
  &s:B.Stat -> (Among(s, ss) & M.Yes(B.takes_of(s)))

def giver_on(+x: B.Stat, +ss: +List<B.Stat>, h: Giver(ss)) -> Giver(x <> ss):
  (s, r) = h
  (a, b) = r
  (s, (Inr{a}, b))

def taker_on(+x: B.Stat, +ss: +List<B.Stat>, h: Taker(ss)) -> Taker(x <> ss):
  (s, r) = h
  (a, b) = r
  (s, (Inr{a}, b))

def giver_or(g: Bool, +x: B.Stat, +ss: +List<B.Stat>, h: M.Yes(g || B.gives_of(x)) | Giver(ss)) -> M.Yes(g) | Giver(x <> ss):
  match g h:
    case True{} _:
      Inl{{==}}
    case False{} Inl{e}:
      Inr{(x, (Inl{{==}}, e))}
    case False{} Inr{r}:
      Inr{giver_on(x, ss, r)}

def taker_or(t: Bool, +x: B.Stat, +ss: +List<B.Stat>, h: M.Yes(t || B.takes_of(x)) | Taker(ss)) -> M.Yes(t) | Taker(x <> ss):
  match t h:
    case True{} _:
      Inl{{==}}
    case False{} Inl{e}:
      Inr{(x, (Inl{{==}}, e))}
    case False{} Inr{r}:
      Inr{taker_on(x, ss, r)}

def Two(g: Bool, t: Bool, +ss: +List<B.Stat>) -> Type:
  (M.Yes(g) | Giver(ss)) & (M.Yes(t) | Taker(ss))

def two_on(+g: Bool, +t: Bool, +x: B.Stat, +ss: +List<B.Stat>, h: Two(g || B.gives_of(x), t || B.takes_of(x), ss)) -> Two(g, t, x <> ss):
  (a, b) = h
  (giver_or(g, x, ss, a), taker_or(t, x, ss, b))

def or_none(a: Bool, e: M.Yes(a || False{})) -> M.Yes(a):
  match a:
    case True{}:
      {==}
    case False{}:
      e

def two_here(g: Bool, t: Bool, +gives: Bool, +takes: Bool, +x: B.Stat, +ss: +List<B.Stat>, +p: {B.gives_of(x) == gives : Bool},
  +q: {B.takes_of(x) == takes : Bool}, +e: M.Yes((g && takes) || (t && gives))) -> Two(g, t, x <> ss):
  match g t:
    case True{} True{}:
      (Inl{{==}}, Inl{{==}})
    case True{} False{}:
      (Inl{{==}}, Inr{(x, (Inl{{==}}, Equal.trans(Bool, B.takes_of(x), takes, True{}, q, or_none(takes, e))))})
    case False{} True{}:
      (Inr{(x, (Inl{{==}}, Equal.trans(Bool, B.gives_of(x), gives, True{}, p, e)))}, Inl{{==}})
    case False{} False{}:
      Empty.absurd(Two(False{}, False{}, x <> ss), M.clash(e))

def two_go(now: Bool, +g: Bool, +t: Bool, +x: B.Stat, +ss: +List<B.Stat>, +q: {((g && B.takes_of(x)) || (t && B.gives_of(x))) == now : Bool},
  +e: M.Yes(now || B.distinct(ss, g || B.gives_of(x), t || B.takes_of(x))),
  ih: M.Yes(B.distinct(ss, g || B.gives_of(x), t || B.takes_of(x))) -> Two(g || B.gives_of(x), t || B.takes_of(x), ss)) -> Two(g, t, x <> ss):
  match now:
    case True{}:
      two_here(g, t, B.gives_of(x), B.takes_of(x), x, ss, {==}, {==}, q)
    case False{}:
      two_on(g, t, x, ss, ih(e))

def two_of(ss: +List<B.Stat>, +g: Bool, +t: Bool, +e: M.Yes(B.distinct(ss, g, t))) -> Two(g, t, ss):
  match ss:
    case Nil{}:
      Empty.absurd(Two(g, t, Nil{}), M.clash(e))
    case Con{B.Stat{+to, +dir, +used, +load, +gives, +takes}, +rest}:
      two_go((g && takes) || (t && gives), g, t, B.Stat{to, dir, used, load, gives, takes}, rest, {==}, e,
        d => two_of(rest, g || gives, t || takes, d))

# ---- The neighbours stay the same ----

def partner_to(p: B.Partner) -> Nat:
  match p:
    case B.Partner{to, dir, used}:
      to

def partner_dir(p: B.Partner) -> Game.Rot:
  match p:
    case B.Partner{to, dir, used}:
      dir

def stat_to(s: B.Stat) -> Nat:
  match s:
    case B.Stat{to, dir, used, load, gives, takes}:
      to

def stat_dir(s: B.Stat) -> Game.Rot:
  match s:
    case B.Stat{to, dir, used, load, gives, takes}:
      dir

# The neighbour at to, in direction dir, is one of ps.
def Has(+to: Nat, +dir: Game.Rot, ps: +List<B.Partner>) -> Type:
  match ps:
    case Nil{}:
      Empty
    case Con{x, rest}:
      +y = x
      ({partner_to(y) == to : Nat} & {partner_dir(y) == dir : Game.Rot}) | Has(to, dir, rest)

def Sees(+to: Nat, +dir: Game.Rot, ss: +List<B.Stat>) -> Type:
  match ss:
    case Nil{}:
      Empty
    case Con{x, rest}:
      +y = x
      ({stat_to(y) == to : Nat} & {stat_dir(y) == dir : Game.Rot}) | Sees(to, dir, rest)

# ps and qs have the same neighbours.
def Kin(+ps: +List<B.Partner>, +qs: +List<B.Partner>) -> Type:
  @+to:Nat -> @+dir:Game.Rot -> ((Has(to, dir, ps) -> Has(to, dir, qs)) & (Has(to, dir, qs) -> Has(to, dir, ps)))

def seen_has(+to: Nat, +dir: Game.Rot, ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item,
  h: Has(to, dir, ps)) -> Sees(to, dir, seen(ps, parts, cells, me, item)):
  match ps:
    case Nil{}:
      h
    case Con{B.Partner{+t, +d, +u}, +rest}:
      match h:
        case Inl{q}:
          Inl{q}
        case Inr{r}:
          Inr{seen_has(to, dir, rest, parts, cells, me, item, r)}

def has_seen(+to: Nat, +dir: Game.Rot, ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item,
  h: Sees(to, dir, seen(ps, parts, cells, me, item))) -> Has(to, dir, ps):
  match ps:
    case Nil{}:
      h
    case Con{B.Partner{+t, +d, +u}, +rest}:
      match h:
        case Inl{q}:
          Inl{q}
        case Inr{r}:
          Inr{has_seen(to, dir, rest, parts, cells, me, item, r)}

def Spot(+to: Nat, +dir: Game.Rot, +ss: +List<B.Stat>) -> Type:
  &s:B.Stat -> (Among(s, ss) & ({stat_to(s) == to : Nat} & {stat_dir(s) == dir : Game.Rot}))

def spot_on(+to: Nat, +dir: Game.Rot, +x: B.Stat, +ss: +List<B.Stat>, h: Spot(to, dir, ss)) -> Spot(to, dir, x <> ss):
  (s, r) = h
  (a, b) = r
  (s, (Inr{a}, b))

def spot(+to: Nat, +dir: Game.Rot, ss: +List<B.Stat>, h: Sees(to, dir, ss)) -> Spot(to, dir, ss):
  match ss:
    case Nil{}:
      Empty.absurd(Spot(to, dir, Nil{}), h)
    case Con{+x, +rest}:
      match h:
        case Inl{q}:
          (x, (Inl{{==}}, q))
        case Inr{r}:
          spot_on(to, dir, x, rest, spot(to, dir, rest, r))

def sees(+to: Nat, +dir: Game.Rot, +s: B.Stat, ss: +List<B.Stat>, m: Among(s, ss),
  q: {stat_to(s) == to : Nat} & {stat_dir(s) == dir : Game.Rot}) -> Sees(to, dir, ss):
  match ss:
    case Nil{}:
      m
    case Con{+x, +rest}:
      match m:
        case Inl{+e}:
          Inl{(%Equal.sym(B.Stat, x, s, e) : {stat_to(_) == to : Nat} & {stat_dir(_) == dir : Game.Rot}
            q)}
        case Inr{r}:
          Inr{sees(to, dir, s, rest, r, q)}

def sorted_sees(+to: Nat, +dir: Game.Rot, +ss: +List<B.Stat>, h: Spot(to, dir, ss)) -> Sees(to, dir, B.sort(ss, Nil{})):
  (+s, r) = h
  (a, b) = r
  sees(to, dir, s, B.sort(ss, Nil{}), sort_keeps(s, ss, Nil{}, Inl{a}), b)

def only_left(+s: B.Stat, +ss: +List<B.Stat>, h: Among(s, ss) | Among(s, Nil{})) -> Among(s, ss):
  match h:
    case Inl{a}:
      a
    case Inr{e}:
      Empty.absurd(Among(s, ss), e)

def sees_sorted(+to: Nat, +dir: Game.Rot, +ss: +List<B.Stat>, h: Spot(to, dir, B.sort(ss, Nil{}))) -> Sees(to, dir, ss):
  (+s, r) = h
  (a, b) = r
  sees(to, dir, s, ss, only_left(s, ss, sort_from(s, ss, Nil{}, a)), b)

def kept_has(+to: Nat, +dir: Game.Rot, ss: +List<B.Stat>, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, +all: +List<B.Partner>,
  h: Sees(to, dir, ss)) -> Has(to, dir, B.ranks.go(B.kept(ss, a, b), all)):
  match ss:
    case Nil{}:
      h
    case Con{B.Stat{+t, +d, +u, +l, +g, +k}, +rest}:
      match h:
        case Inl{q}:
          Inl{q}
        case Inr{r}:
          Inr{kept_has(to, dir, rest, a, b, all, r)}

def has_kept(+to: Nat, +dir: Game.Rot, ss: +List<B.Stat>, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, +all: +List<B.Partner>,
  h: Has(to, dir, B.ranks.go(B.kept(ss, a, b), all))) -> Sees(to, dir, ss):
  match ss:
    case Nil{}:
      h
    case Con{B.Stat{+t, +d, +u, +l, +g, +k}, +rest}:
      match h:
        case Inl{q}:
          Inl{q}
        case Inr{r}:
          Inr{has_kept(to, dir, rest, a, b, all, r)}

def sorted(+ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item) -> +List<B.Stat>:
  B.sort(seen(ps, parts, cells, me, item), Nil{})

def after(+ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, +a: Maybe<&2, Nat>,
  +b: Maybe<&2, Nat>) -> +List<B.Partner>:
  B.ranks(B.kept(sorted(ps, parts, cells, me, item), a, b))

def kin(+ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, +a: Maybe<&2, Nat>,
  +b: Maybe<&2, Nat>) -> Kin(ps, after(ps, parts, cells, me, item, a, b)):
  to => dir => (h => kept_has(to, dir, sorted(ps, parts, cells, me, item), a, b, B.kept(sorted(ps, parts, cells, me, item), a, b),
      sorted_sees(to, dir, seen(ps, parts, cells, me, item), spot(to, dir, seen(ps, parts, cells, me, item),
        seen_has(to, dir, ps, parts, cells, me, item, h)))),
    h => has_seen(to, dir, ps, parts, cells, me, item, sees_sorted(to, dir, seen(ps, parts, cells, me, item),
      spot(to, dir, sorted(ps, parts, cells, me, item),
        has_kept(to, dir, sorted(ps, parts, cells, me, item), a, b, B.kept(sorted(ps, parts, cells, me, item), a, b), h)))))

# ---- One item moves ----

# The step moves item from neighbour q to neighbour p of ps, or finds both equally full and moves nothing.
def Kept(+p: B.Partner, +q: B.Partner, +parts: +List<B.Part>, +me: Nat, +item: M.Item, +w: B.Work, +now: U32, +full: U32,
  +qs: +List<B.Partner>, +out: B.Moved) -> Type:
  M.Yes(Nat.is_eq(load_at(look(parts, B.cells_of(w), me, item, q)), load_at(look(parts, B.cells_of(w), me, item, p)))) &
    (M.Yes(B.takes_of(look(parts, B.cells_of(w), me, item, q))) & {out == B.Moved{B.Lift{M.lower(now, full), item, qs}, w} : B.Moved})

def Went(+p: B.Partner, +q: B.Partner, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +w: B.Work, +now: U32, +full: U32,
  +qs: +List<B.Partner>, +out: B.Moved) -> Type:
  &v:B.Work -> (V.Landing(parts, t, item, V.beyond(parts, B.plain(me), item, B.Way{partner_to(p), partner_dir(p)}), w, v) &
    {out == B.Moved{B.Lift{(now - full : U32), item, qs}, B.stored(B.less_one(B.cell_at(B.cells_of(v), Some{partner_to(q)}), item), False{},
      Some{partner_to(q)}, v)} : B.Moved})

def Emptiest(+p: B.Partner, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item) -> Type:
  @+r:B.Partner -> @m:Of(r, ps) -> @e:M.Yes(B.takes_of(look(parts, cells, me, item, r))) ->
    Fore(look(parts, cells, me, item, p), look(parts, cells, me, item, r))

def Fullest(+q: B.Partner, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item) -> Type:
  @+r:B.Partner -> @m:Of(r, ps) -> @e:M.Yes(B.gives_of(look(parts, cells, me, item, r))) ->
    Fore(look(parts, cells, me, item, r), look(parts, cells, me, item, q))

def Pulled(+ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +w: B.Work, +now: U32, +full: U32,
  +out: B.Moved) -> Type:
  &p:B.Partner -> &q:B.Partner -> &qs:+List<B.Partner> -> ((Of(p, ps) & Of(q, ps)) &
    ((M.Yes(B.takes_of(look(parts, B.cells_of(w), me, item, p))) & M.Yes(B.gives_of(look(parts, B.cells_of(w), me, item, q)))) &
      ((Emptiest(p, ps, parts, B.cells_of(w), me, item) & Fullest(q, ps, parts, B.cells_of(w), me, item)) &
        (Kin(ps, qs) & (Kept(p, q, parts, me, item, w, now, full, qs, out) | Went(p, q, parts, t, me, item, w, now, full, qs, out))))))

# What is known of p and q before the step is worked out.
def Ends(+p: B.Partner, +q: B.Partner, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item) -> Type:
  (Of(p, ps) & Of(q, ps)) & (Emptiest(p, ps, parts, cells, me, item) & Fullest(q, ps, parts, cells, me, item))

def not_or(a: Bool, b: Bool, e: M.No(Bool.not(a) || Bool.not(b))) -> M.Yes(a) & M.Yes(b):
  match a b:
    case True{} True{}:
      ({==}, {==})
    case True{} False{}:
      Empty.absurd(M.Yes(True{}) & M.Yes(False{}), A.true_false(e))
    case False{} b:
      Empty.absurd(M.Yes(False{}) & M.Yes(b), A.true_false(e))

def kept_with(+p: B.Partner, +q: B.Partner, +parts: +List<B.Part>, +me: Nat, +item: M.Item, +w: B.Work, +now: U32, +full: U32,
  +qs: +List<B.Partner>,
  h: M.Yes(Nat.is_eq(load_at(look(parts, B.cells_of(w), me, item, q)), load_at(look(parts, B.cells_of(w), me, item, p)))) &
    M.Yes(B.takes_of(look(parts, B.cells_of(w), me, item, q)))) ->
    Kept(p, q, parts, me, item, w, now, full, qs, B.Moved{B.Lift{M.lower(now, full), item, qs}, w}):
  (a, b) = h
  (a, (b, {==}))

def pulled_as(+p: B.Partner, +q: B.Partner, +qs: +List<B.Partner>, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat,
  +item: M.Item, +w: B.Work, +now: U32, +full: U32, +out: B.Moved, pair: Ends(p, q, ps, parts, B.cells_of(w), me, item),
  +tk: M.Yes(B.takes_of(look(parts, B.cells_of(w), me, item, p))), +gv: M.Yes(B.gives_of(look(parts, B.cells_of(w), me, item, q))),
  k: Kin(ps, qs), how: Kept(p, q, parts, me, item, w, now, full, qs, out) | Went(p, q, parts, t, me, item, w, now, full, qs, out)) ->
    Pulled(ps, parts, t, me, item, w, now, full, out):
  (a, b) = pair
  (p, (q, (qs, (a, ((tk, gv), (b, (k, how)))))))

def taken_as(+parts: +List<B.Part>, +w: B.Work, +me: Nat, +item: M.Item, +v: V.Valves(parts, B.cells_of(w)), +to: Nat, +dir: Game.Rot,
  +tk: M.Yes(B.accepts(3n, parts, B.cells_of(w), Some{to}, B.part_at(parts, Some{to}), B.cell_at(B.cells_of(w), Some{to}), dir, B.plain(me), item))) ->
    M.Yes(V.any(V.outs(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.plain(me), item), B.cells_of(w), item)):
  %V.accepts_is(3n, B.part_at(parts, Some{to}), B.cell_at(B.cells_of(w), Some{to}), parts, B.cells_of(w), Some{to}, dir, B.plain(me), item, v,
    V.sound_at(parts, B.cells_of(w), Some{to}, v), {==}) : M.Yes(_)
  tk

def gone(+from: Nat, +item: M.Item, +now: U32, +full: U32, +qs: +List<B.Partner>, +v: B.Work) -> B.Moved:
  B.Moved{B.Lift{(now - full : U32), item, qs}, B.stored(B.less_one(B.cell_at(B.cells_of(v), Some{from}), item), False{}, Some{from}, v)}

def went(got: Maybe<&2, B.Work>, +to: Nat, +dir: Game.Rot, +pu: Nat, +from: Nat, +qd: Game.Rot, +qu: Nat, +sor: +List<B.Stat>, +parts: +List<B.Part>,
  +t: B.Tick, +me: Nat, +item: M.Item, +w: B.Work, +now: U32, +full: U32,
  +ok: M.Yes(V.any(V.outs(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.plain(me), item), B.cells_of(w), item)),
  g: V.Given(parts, t, item, V.outs(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.plain(me), item), w, got)) ->
    Went(B.Partner{to, dir, pu}, B.Partner{from, qd, qu}, parts, t, me, item, w, now, full, B.ranks(B.kept(sor, Some{from}, Some{to})),
      B.lifted(got, from, to, item, sor, now, full, w)):
  match g:
    case Inl{r}:
      (a, b) = r
      Empty.absurd(Went(B.Partner{to, dir, pu}, B.Partner{from, qd, qu}, parts, t, me, item, w, now, full, B.ranks(B.kept(sor, Some{from}, Some{to})),
        B.lifted(got, from, to, item, sor, now, full, w)),
        yes_no(V.any(V.outs(3n, parts, Some{to}, B.part_at(parts, Some{to}), dir, B.plain(me), item), B.cells_of(w), item), ok, b))
    case Inr{r}:
      (+v, s) = r
      (+q, l) = s
      (v, (l, (%Equal.sym(Maybe<&2, B.Work>, got, Some{v}, q) :
          {B.lifted(_, from, to, item, sor, now, full, w) == gone(from, item, now, full, B.ranks(B.kept(sor, Some{from}, Some{to})), v) : B.Moved}
        {==})))

def pull_go(yes: Bool, +to: Nat, +dir: Game.Rot, +pu: Nat, +from: Nat, +qd: Game.Rot, +qu: Nat, +ps: +List<B.Partner>, +parts: +List<B.Part>,
  +t: B.Tick, +me: Nat, +item: M.Item, +w: B.Work, +now: U32, +full: U32, +v: V.Valves(parts, B.cells_of(w)),
  pair: Ends(B.Partner{to, dir, pu}, B.Partner{from, qd, qu}, ps, parts, B.cells_of(w), me, item),
  +tk: M.Yes(B.takes_of(look(parts, B.cells_of(w), me, item, B.Partner{to, dir, pu}))),
  +gv: M.Yes(B.gives_of(look(parts, B.cells_of(w), me, item, B.Partner{from, qd, qu}))),
  +c: {(Bool.not(Nat.is_eq(load_at(look(parts, B.cells_of(w), me, item, B.Partner{from, qd, qu})), load_at(look(parts, B.cells_of(w), me, item, B.Partner{to, dir, pu})))) ||
    Bool.not(B.takes_of(look(parts, B.cells_of(w), me, item, B.Partner{from, qd, qu})))) == yes : Bool}) ->
    Pulled(ps, parts, t, me, item, w, now, full, B.moving(yes, to, dir, from, item, sorted(ps, parts, B.cells_of(w), me, item), now, full, parts, t, me, w)):
  match yes:
    case True{}:
      pulled_as(B.Partner{to, dir, pu}, B.Partner{from, qd, qu}, after(ps, parts, B.cells_of(w), me, item, Some{from}, Some{to}), ps, parts, t, me, item, w,
        now, full, B.lifted(B.give(parts, t, Some{to}, dir, B.plain(me), item, w), from, to, item, sorted(ps, parts, B.cells_of(w), me, item), now, full, w),
        pair, tk, gv, kin(ps, parts, B.cells_of(w), me, item, Some{from}, Some{to}),
        Inr{went(B.give(parts, t, Some{to}, dir, B.plain(me), item, w), to, dir, pu, from, qd, qu, sorted(ps, parts, B.cells_of(w), me, item), parts, t, me,
          item, w, now, full, taken_as(parts, w, me, item, v, to, dir, tk),
          V.give_is(parts, t, Some{to}, dir, B.plain(me), item, w, v))})
    case False{}:
      pulled_as(B.Partner{to, dir, pu}, B.Partner{from, qd, qu}, after(ps, parts, B.cells_of(w), me, item, None{}, None{}), ps, parts, t, me, item, w,
        now, full, B.Moved{B.Lift{M.lower(now, full), item, after(ps, parts, B.cells_of(w), me, item, None{}, None{})}, w},
        pair, tk, gv, kin(ps, parts, B.cells_of(w), me, item, None{}, None{}),
        Inl{kept_with(B.Partner{to, dir, pu}, B.Partner{from, qd, qu}, parts, me, item, w, now, full,
          after(ps, parts, B.cells_of(w), me, item, None{}, None{}),
          not_or(Nat.is_eq(load_at(look(parts, B.cells_of(w), me, item, B.Partner{from, qd, qu})), load_at(look(parts, B.cells_of(w), me, item, B.Partner{to, dir, pu}))),
            B.takes_of(look(parts, B.cells_of(w), me, item, B.Partner{from, qd, qu})), c))})

def pull(p: B.Partner, q: B.Partner, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +w: B.Work, +now: U32,
  +full: U32, +v: V.Valves(parts, B.cells_of(w)), pair: Ends(p, q, ps, parts, B.cells_of(w), me, item),
  tk: M.Yes(B.takes_of(look(parts, B.cells_of(w), me, item, p))), gv: M.Yes(B.gives_of(look(parts, B.cells_of(w), me, item, q)))) ->
    Pulled(ps, parts, t, me, item, w, now, full, B.move(Some{look(parts, B.cells_of(w), me, item, p)}, Some{look(parts, B.cells_of(w), me, item, q)}, item,
      sorted(ps, parts, B.cells_of(w), me, item), now, full, parts, t, me, w)):
  match p q:
    case B.Partner{+to, +dir, +pu} B.Partner{+from, +qd, +qu}:
      pull_go(Bool.not(Nat.is_eq(load_at(look(parts, B.cells_of(w), me, item, B.Partner{from, qd, qu})), load_at(look(parts, B.cells_of(w), me, item, B.Partner{to, dir, pu})))) ||
        Bool.not(B.takes_of(look(parts, B.cells_of(w), me, item, B.Partner{from, qd, qu}))), to, dir, pu, from, qd, qu, ps, parts, t, me, item, w, now, full, v,
        pair, tk, gv, {==})

# ---- One update ----

def bumped(s: B.Stat) -> B.Stat:
  match s:
    case B.Stat{to, dir, used, load, gives, takes}:
      B.Stat{to, dir, 1n+used, load, gives, takes}

def bumped_takes(s: B.Stat) -> {B.takes_of(bumped(s)) == B.takes_of(s) : Bool}:
  match s:
    case B.Stat{+to, +dir, +used, +load, +gives, +takes}:
      {==}

def bumped_gives(s: B.Stat) -> {B.gives_of(bumped(s)) == B.gives_of(s) : Bool}:
  match s:
    case B.Stat{+to, +dir, +used, +load, +gives, +takes}:
      {==}

def among_bump(+s: B.Stat, ss: +List<B.Stat>, m: Among(s, ss)) -> Among(bumped(s), B.bump(ss)):
  match ss:
    case Nil{}:
      m
    case Con{B.Stat{+to, +dir, +used, +load, +gives, +takes}, +rest}:
      match m:
        case Inl{+q}:
          Inl{(%q : {bumped(B.Stat{to, dir, used, load, gives, takes}) == bumped(_) : B.Stat}
            {==})}
        case Inr{r}:
          Inr{among_bump(s, rest, r)}

def taker_sorted(+ss: +List<B.Stat>, h: Taker(ss)) -> Taker(B.sort(B.bump(ss), Nil{})):
  (+s, r) = h
  (a, b) = r
  (bumped(s), (sort_keeps(bumped(s), B.bump(ss), Nil{}, Inl{among_bump(s, ss, a)}),
    Equal.trans(Bool, B.takes_of(bumped(s)), B.takes_of(s), True{}, bumped_takes(s), b)))

def giver_sorted(+ss: +List<B.Stat>, h: Giver(ss)) -> Giver(B.sort(B.bump(ss), Nil{})):
  (+s, r) = h
  (a, b) = r
  (bumped(s), (sort_keeps(bumped(s), B.bump(ss), Nil{}, Inl{among_bump(s, ss, a)}),
    Equal.trans(Bool, B.gives_of(bumped(s)), B.gives_of(s), True{}, bumped_gives(s), b)))

def no_taker(-T: Type, +ss: +List<B.Stat>, no: @+s:B.Stat -> @m:Among(s, ss) -> M.No(B.takes_of(s)), h: Taker(ss)) -> T:
  (+s, r) = h
  (a, b) = r
  Empty.absurd(T, yes_no(B.takes_of(s), b, no(s, a)))

def no_giver(-T: Type, +ss: +List<B.Stat>, no: @+s:B.Stat -> @m:Among(s, ss) -> M.No(B.gives_of(s)), h: Giver(ss)) -> T:
  (+s, r) = h
  (a, b) = r
  Empty.absurd(T, yes_no(B.gives_of(s), b, no(s, a)))

def false_or(-T: Type, h: M.Yes(False{}) | T) -> T:
  match h:
    case Inl{e}:
      Empty.absurd(T, M.clash(e))
    case Inr{t}:
      t

def seen_of(+r: B.Partner, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, m: Of(r, ps)) ->
    Among(look(parts, cells, me, item, r), sorted(ps, parts, cells, me, item)):
  sort_keeps(look(parts, cells, me, item, r), seen(ps, parts, cells, me, item), Nil{}, Inl{looked(r, ps, parts, cells, me, item, m)})

def whose_sorted(+s: B.Stat, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item,
  m: Among(s, sorted(ps, parts, cells, me, item))) -> Whose(s, ps, parts, cells, me, item):
  whose(s, ps, parts, cells, me, item, only_left(s, seen(ps, parts, cells, me, item), sort_from(s, seen(ps, parts, cells, me, item), Nil{}, m)))

def Moves(+ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +w: B.Work, +now: U32, +full: U32,
  +x: B.Stat, +y: B.Stat) -> Type:
  Pulled(ps, parts, t, me, item, w, now, full, B.move(Some{x}, Some{y}, item, sorted(ps, parts, B.cells_of(w), me, item), now, full, parts, t, me, w))

def named(+x: B.Stat, +y: B.Stat, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +w: B.Work, +now: U32,
  +full: U32, +v: V.Valves(parts, B.cells_of(w)), +tk: M.Yes(B.takes_of(x)), +gv: M.Yes(B.gives_of(y)),
  f: Front(x, sorted(ps, parts, B.cells_of(w), me, item)), b: Back(y, sorted(ps, parts, B.cells_of(w), me, item)),
  hx: Whose(x, ps, parts, B.cells_of(w), me, item), hy: Whose(y, ps, parts, B.cells_of(w), me, item)) ->
    Moves(ps, parts, t, me, item, w, now, full, x, y):
  (+p, r) = hx
  (op, +ep) = r
  (+q, s) = hy
  (oq, +eq) = s
  %ep : Moves(ps, parts, t, me, item, w, now, full, _, y)
  %eq : Moves(ps, parts, t, me, item, w, now, full, look(parts, B.cells_of(w), me, item, p), _)
  pull(p, q, ps, parts, t, me, item, w, now, full, v,
    ((op, oq), (r2 => m => e => (%Equal.sym(B.Stat, look(parts, B.cells_of(w), me, item, p), x, ep) : Fore(_, look(parts, B.cells_of(w), me, item, r2))
        f(look(parts, B.cells_of(w), me, item, r2), seen_of(r2, ps, parts, B.cells_of(w), me, item, m), e)),
      r2 => m => e => (%Equal.sym(B.Stat, look(parts, B.cells_of(w), me, item, q), y, eq) : Fore(look(parts, B.cells_of(w), me, item, r2), _)
        b(look(parts, B.cells_of(w), me, item, r2), seen_of(r2, ps, parts, B.cells_of(w), me, item, m), e)))),
    (%Equal.sym(B.Stat, look(parts, B.cells_of(w), me, item, p), x, ep) : M.Yes(B.takes_of(_))
      tk),
    (%Equal.sym(B.Stat, look(parts, B.cells_of(w), me, item, q), y, eq) : M.Yes(B.gives_of(_))
      gv))

def moved_is(to: Maybe<&2, B.Stat>, from: Maybe<&2, B.Stat>, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item,
  +w: B.Work, +now: U32, +full: U32, +v: V.Valves(parts, B.cells_of(w)),
  f: First(sorted(ps, parts, B.cells_of(w), me, item), to), l: Last(sorted(ps, parts, B.cells_of(w), me, item), from),
  tk: Taker(sorted(ps, parts, B.cells_of(w), me, item)), gv: Giver(sorted(ps, parts, B.cells_of(w), me, item))) ->
    Pulled(ps, parts, t, me, item, w, now, full, B.move(to, from, item, sorted(ps, parts, B.cells_of(w), me, item), now, full, parts, t, me, w)):
  match to from:
    case None{} +fr:
      no_taker(Pulled(ps, parts, t, me, item, w, now, full, B.move(None{}, fr, item, sorted(ps, parts, B.cells_of(w), me, item), now, full, parts, t, me, w)),
        sorted(ps, parts, B.cells_of(w), me, item), f, tk)
    case Some{+x} None{}:
      no_giver(Pulled(ps, parts, t, me, item, w, now, full, B.move(Some{x}, None{}, item, sorted(ps, parts, B.cells_of(w), me, item), now, full, parts, t, me, w)),
        sorted(ps, parts, B.cells_of(w), me, item), l, gv)
    case Some{+x} Some{+y}:
      (a, r1) = f
      (b, c) = r1
      (d, r2) = l
      (e, g) = r2
      named(x, y, ps, parts, t, me, item, w, now, full, v, b, e, c, g, whose_sorted(x, ps, parts, B.cells_of(w), me, item, a),
        whose_sorted(y, ps, parts, B.cells_of(w), me, item, d))

def halves(+ss: +List<B.Stat>, h: Two(False{}, False{}, ss)) -> Giver(B.sort(B.bump(ss), Nil{})) & Taker(B.sort(B.bump(ss), Nil{})):
  (a, b) = h
  (giver_sorted(ss, false_or(Giver(ss), a)), taker_sorted(ss, false_or(Taker(ss), b)))

def moved_go(+ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +w: B.Work, +now: U32, +full: U32,
  +v: V.Valves(parts, B.cells_of(w)), +so: Sorted(sorted(ps, parts, B.cells_of(w), me, item)),
  h: Giver(sorted(ps, parts, B.cells_of(w), me, item)) & Taker(sorted(ps, parts, B.cells_of(w), me, item))) ->
    Pulled(ps, parts, t, me, item, w, now, full, B.sorted_move(item, sorted(ps, parts, B.cells_of(w), me, item), now, full, parts, t, me, w)):
  (a, b) = h
  moved_is(B.first_taker(sorted(ps, parts, B.cells_of(w), me, item)), B.last_giver(sorted(ps, parts, B.cells_of(w), me, item)), ps, parts, t, me,
    item, w, now, full, v, first_is(sorted(ps, parts, B.cells_of(w), me, item), so), last_is(sorted(ps, parts, B.cells_of(w), me, item), so), b, a)

# A step for an item that can be moved.
law pull_is:
  for +ps: +List<B.Partner>
  for +parts: +List<B.Part>
  for +t: B.Tick
  for +me: Nat
  for +item: M.Item
  for +w: B.Work
  for +now: U32
  for +full: U32
  for +v: V.Valves(parts, B.cells_of(w))
  for +e: M.Yes(can(ps, parts, B.cells_of(w), me, item))
  Pulled(ps, parts, t, me, item, w, now, full,
    B.sorted_move(item, B.sort(B.bump(B.stats(ps, parts, B.cells_of(w), me, item)), Nil{}), now, full, parts, t, me, w))

def pull_is(ps, parts, t, me, item, w, now, full, v, e):
  moved_go(ps, parts, t, me, item, w, now, full, v, sort_sorted(seen(ps, parts, B.cells_of(w), me, item), Nil{}, Unit{}),
    halves(B.stats(ps, parts, B.cells_of(w), me, item), two_of(B.stats(ps, parts, B.cells_of(w), me, item), False{}, False{}, e)))

# What is chosen can be moved.
def Picks(+ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +got: Maybe<&2, B.Chosen>) -> Type:
  {got == None{} : Maybe<&2, B.Chosen>} |
    (&c:M.Item -> ({got == picked(ps, parts, cells, me, c) : Maybe<&2, B.Chosen>} & M.Yes(can(ps, parts, cells, me, c))))

def chosen_is(yes: Bool, +c: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat,
  +q: {can(ps, parts, cells, me, c) == yes : Bool}) -> Picks(ps, parts, cells, me, B.chosen(yes, c, B.stats(ps, parts, cells, me, c))):
  match yes:
    case True{}:
      Inr{(c, ({==}, q))}
    case False{}:
      Inl{{==}}

def try_is(+c: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat) ->
    Picks(ps, parts, cells, me, B.try(ps, parts, cells, me, c)):
  chosen_is(can(ps, parts, cells, me, c), c, ps, parts, cells, me, {==})

def or_is(a: Maybe<&2, B.Chosen>, b: Unit -> Maybe<&2, B.Chosen>, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat,
  x: Picks(ps, parts, cells, me, a), y: @u:Unit -> Picks(ps, parts, cells, me, b(u))) -> Picks(ps, parts, cells, me, B.or_try(a, b)):
  match a:
    case Some{c}:
      x
    case None{}:
      y(Unit{})

def choose_is(set: Maybe<&2, M.Item>, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat) ->
    Picks(ps, parts, cells, me, B.choose(set, last, ps, parts, cells, me)):
  match set:
    case Some{+c}:
      try_is(c, ps, parts, cells, me)
    case None{}:
      or_is(B.try(ps, parts, cells, me, B.after_item(last)),
        u => B.or_try(B.try(ps, parts, cells, me, B.after_item(B.after_item(last))), v => B.try(ps, parts, cells, me, last)), ps, parts, cells, me,
        try_is(B.after_item(last), ps, parts, cells, me),
        u => or_is(B.try(ps, parts, cells, me, B.after_item(B.after_item(last))), v => B.try(ps, parts, cells, me, last), ps, parts, cells, me,
          try_is(B.after_item(B.after_item(last)), ps, parts, cells, me), v => try_is(last, ps, parts, cells, me)))

def Acted(+set: Maybe<&2, M.Item>, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat,
  +w: B.Work, +out: B.Moved) -> Type:
  ({B.choose(set, last, ps, parts, B.cells_of(w), me) == None{} : Maybe<&2, B.Chosen>} &
      {out == B.Moved{B.Lift{M.lower(now, full), last, ps}, w} : B.Moved}) |
    (&c:M.Item -> ({B.choose(set, last, ps, parts, B.cells_of(w), me) == picked(ps, parts, B.cells_of(w), me, c) : Maybe<&2, B.Chosen>} &
      Pulled(ps, parts, t, me, c, w, now, full, out)))

# An update moves nothing: fewer than two neighbours, or the timer still runs. Or it is a step.
def Lifted(+set: Maybe<&2, M.Item>, +unit: U32, +full: U32, +timer: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick,
  +me: Nat, +w: B.Work, +out: B.Moved) -> Type:
  (M.Yes(Nat.is_lt(List.length(&2, B.Partner, ps), 2n)) & {out == B.Moved{B.Lift{timer, last, ps}, w} : B.Moved}) |
    ((M.Yes(U32.is_lt((timer + unit : U32), full)) & {out == B.Moved{B.Lift{(timer + unit : U32), last, ps}, w} : B.Moved}) |
      (M.No(U32.is_lt((timer + unit : U32), full)) & Acted(set, (timer + unit : U32), full, last, ps, parts, t, me, w, out)))

def acted(+set: Maybe<&2, M.Item>, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat,
  +w: B.Work, +v: V.Valves(parts, B.cells_of(w)), h: Picks(ps, parts, B.cells_of(w), me, B.choose(set, last, ps, parts, B.cells_of(w), me))) ->
    Acted(set, now, full, last, ps, parts, t, me, w, B.act(B.choose(set, last, ps, parts, B.cells_of(w), me), now, full, last, ps, parts, t, me, w)):
  match h:
    case Inl{+q}:
      Inl{(q, (%Equal.sym(Maybe<&2, B.Chosen>, B.choose(set, last, ps, parts, B.cells_of(w), me), None{}, q) :
          {B.act(_, now, full, last, ps, parts, t, me, w) == B.Moved{B.Lift{M.lower(now, full), last, ps}, w} : B.Moved}
        {==}))}
    case Inr{r}:
      (+c, s) = r
      (+q, e) = s
      Inr{(c, (q, (%Equal.sym(Maybe<&2, B.Chosen>, B.choose(set, last, ps, parts, B.cells_of(w), me), picked(ps, parts, B.cells_of(w), me, c), q) :
          Pulled(ps, parts, t, me, c, w, now, full, B.act(_, now, full, last, ps, parts, t, me, w))
        pull_is(ps, parts, t, me, c, w, now, full, v, e))))}

def lifted_go(few: Bool, run: Bool, +set: Maybe<&2, M.Item>, +unit: U32, +full: U32, +timer: U32, +last: M.Item, +ps: +List<B.Partner>,
  +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +v: V.Valves(parts, B.cells_of(w)),
  +a: {Nat.is_lt(List.length(&2, B.Partner, ps), 2n) == few : Bool}, +b: {U32.is_lt((timer + unit : U32), full) == run : Bool}) ->
    Lifted(set, unit, full, timer, last, ps, parts, t, me, w, B.lifting(few, run, set, timer, (timer + unit : U32), full, last, ps, parts, t, me, w)):
  match few run:
    case True{} _:
      Inl{(a, {==})}
    case False{} True{}:
      Inr{Inl{(b, {==})}}
    case False{} False{}:
      Inr{Inr{(b, acted(set, (timer + unit : U32), full, last, ps, parts, t, me, w, v, choose_is(set, last, ps, parts, B.cells_of(w), me)))}}

law lifter_is:
  for +set: Maybe<&2, M.Item>
  for +unit: U32
  for +full: U32
  for +timer: U32
  for +last: M.Item
  for +ps: +List<B.Partner>
  for +parts: +List<B.Part>
  for +t: B.Tick
  for +me: Nat
  for +w: B.Work
  for +v: V.Valves(parts, B.cells_of(w))
  Lifted(set, unit, full, timer, last, ps, parts, t, me, w, B.lifter(set, unit, full, timer, last, ps, parts, t, me, w))

def lifter_is(set, unit, full, timer, last, ps, parts, t, me, w, v):
  lifted_go(Nat.is_lt(List.length(&2, B.Partner, ps), 2n), U32.is_lt((timer + unit : U32), full), set, unit, full, timer, last, ps, parts, t, me, w, v,
    {==}, {==})
