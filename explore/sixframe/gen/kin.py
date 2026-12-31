o='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FourUp.bend as U
import ./Game.bend as Game
import ./Machine.bend as M
import ./NetLand.bend as L
import ./NetSeam.bend as N
import ./Timing.bend as T

# The neighbours that an unloader of any print keeps, in any order and with any
# counters: they stay the same, and of two smelters of its rope the one with the
# smaller counter took part no longer ago.

def used(p: B.Partner) -> Nat:
  match p:
    case B.Partner{to, dir, u}:
      u

def zero_or(yes: Bool, n: Nat) -> Nat:
  match yes:
    case True{}:
      0n
    case False{}:
      1n+n

# The place of block c on the rope.
def place(rope: +List<Nat>, +c: Nat) -> Nat:
  match rope:
    case Nil{}:
      0n
    case Con{k, r}:
      zero_or(Nat.is_eq(c, k), place(r, c))

# How many moves ago c took part.
def wait(+rope: +List<Nat>, +us: +List<Nat>, +c: Nat) -> Nat:
  N.num(us, place(rope, c))

def fair(+rope: +List<Nat>, +us: +List<Nat>, +p: B.Partner, +q: B.Partner) -> Bool:
  Bool.not(L.among(U.partner_to(p), rope)) || (Bool.not(L.among(U.partner_to(q), rope)) || (Bool.not(Nat.is_le(used(p), used(q))) || Nat.is_le(wait(rope, us, U.partner_to(p)), wait(rope, us, U.partner_to(q)))))

def fair_to(+rope: +List<Nat>, +us: +List<Nat>, +p: B.Partner, qs: +List<B.Partner>) -> Bool:
  match qs:
    case Nil{}:
      True{}
    case Con{q, r}:
      fair(rope, us, p, q) && fair_to(rope, us, p, r)

def fairs(+rope: +List<Nat>, +us: +List<Nat>, ps: +List<B.Partner>, +qs: +List<B.Partner>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, r}:
      fair_to(rope, us, p, qs) && fairs(rope, us, r, qs)

# A neighbour as the print has it.
def is_way(+to: Nat, +dir: Game.Rot, ws: +List<B.Way>) -> Bool:
  match ws:
    case Nil{}:
      False{}
    case Con{B.Way{a, d}, r}:
      (Nat.is_eq(to, a) && B.same_rot(dir, d)) || is_way(to, dir, r)

def ways(+ws: +List<B.Way>, ps: +List<B.Partner>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{+p, r}:
      is_way(U.partner_to(p), U.partner_dir(p), ws) && ways(ws, r)

def has(+k: Nat, ps: +List<B.Partner>) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{p, r}:
      Nat.is_eq(U.partner_to(p), k) || has(k, r)

def all_has(rope: +List<Nat>, +ps: +List<B.Partner>) -> Bool:
  match rope:
    case Nil{}:
      True{}
    case Con{k, r}:
      has(k, ps) && all_has(r, ps)

def Crew(+rope: +List<Nat>, +ws: +List<B.Way>, +us: +List<Nat>, +ps: +List<B.Partner>) -> Data:
  M.Both(M.Yes(ways(ws, ps)), M.Both(M.Yes(all_has(rope, ps)), M.Both(M.Yes(fairs(rope, us, ps, ps)), {M.len(us) == M.len(rope) : Nat})))

# ---- Found in the list ----

def and_no(a: Bool, +b: Bool, +e: M.No(a && b)) -> Either<&2, &2, M.No(a), M.No(b)>:
  match a:
    case True{}:
      Inr{e}
    case False{}:
      Inl{{==}}

def fair_1(+rope: +List<Nat>, +us: +List<Nat>, +p: B.Partner, +q: B.Partner, qs: +List<B.Partner>, +e: M.Yes(fair_to(rope, us, p, qs)), m: U.Of(q, qs)) -> M.Yes(fair(rope, us, p, q)):
  match qs m:
    case Nil{} m:
      Empty.absurd(M.Yes(fair(rope, us, p, q)), m)
    case Con{+x, +r} Inl{+h}:
      %h : M.Yes(fair(rope, us, p, _))
      L.and_l(fair(rope, us, p, x), fair_to(rope, us, p, r), e)
    case Con{+x, +r} Inr{h}:
      fair_1(rope, us, p, q, r, L.and_r(fair(rope, us, p, x), fair_to(rope, us, p, r), e), h)

def fair_at(+rope: +List<Nat>, +us: +List<Nat>, +p: B.Partner, +q: B.Partner, ps: +List<B.Partner>, +qs: +List<B.Partner>, +e: M.Yes(fairs(rope, us, ps, qs)), m: U.Of(p, ps), n: U.Of(q, qs)) -> M.Yes(fair(rope, us, p, q)):
  match ps m:
    case Nil{} m:
      Empty.absurd(M.Yes(fair(rope, us, p, q)), m)
    case Con{+x, +r} Inl{+h}:
      fair_1(rope, us, p, q, qs, (%h : M.Yes(fair_to(rope, us, _, qs))
        L.and_l(fair_to(rope, us, x, qs), fairs(rope, us, r, qs), e)), n)
    case Con{+x, +r} Inr{h}:
      fair_at(rope, us, p, q, r, qs, L.and_r(fair_to(rope, us, x, qs), fairs(rope, us, r, qs), e), h, n)

# Two for which it isn't so.
def Odd_1(+rope: +List<Nat>, +us: +List<Nat>, +p: B.Partner, +qs: +List<B.Partner>) -> Type:
  &q:B.Partner -> (U.Of(q, qs) & M.No(fair(rope, us, p, q)))

def Odd(+rope: +List<Nat>, +us: +List<Nat>, +ps: +List<B.Partner>, +qs: +List<B.Partner>) -> Type:
  &p:B.Partner -> &q:B.Partner -> ((U.Of(p, ps) & U.Of(q, qs)) & M.No(fair(rope, us, p, q)))

def odd_1on(+rope: +List<Nat>, +us: +List<Nat>, +p: B.Partner, +x: B.Partner, +r: +List<B.Partner>, h: Odd_1(rope, us, p, r)) -> Odd_1(rope, us, p, Con{x, r}):
  (+q, a) = h
  (m, e) = a
  (q, (Inr{m}, e))

def odd_1go(+rope: +List<Nat>, +us: +List<Nat>, +p: B.Partner, +x: B.Partner, +r: +List<B.Partner>, more: @h:M.No(fair_to(rope, us, p, r)) -> Odd_1(rope, us, p, r),
  y: Either<&2, &2, M.No(fair(rope, us, p, x)), M.No(fair_to(rope, us, p, r))>) -> Odd_1(rope, us, p, Con{x, r}):
  match y:
    case Inl{h}:
      (x, (Inl{{==}}, h))
    case Inr{h}:
      odd_1on(rope, us, p, x, r, more(h))

def odd_1(+rope: +List<Nat>, +us: +List<Nat>, +p: B.Partner, qs: +List<B.Partner>, +e: M.No(fair_to(rope, us, p, qs))) -> Odd_1(rope, us, p, qs):
  match qs:
    case Nil{}:
      Empty.absurd(Odd_1(rope, us, p, Nil{}), A.true_false(e))
    case Con{+x, +r}:
      odd_1go(rope, us, p, x, r, h => odd_1(rope, us, p, r, h), and_no(fair(rope, us, p, x), fair_to(rope, us, p, r), e))

def odd_first(+rope: +List<Nat>, +us: +List<Nat>, +p: B.Partner, +r: +List<B.Partner>, +qs: +List<B.Partner>, h: Odd_1(rope, us, p, qs)) -> Odd(rope, us, Con{p, r}, qs):
  (+q, a) = h
  (m, e) = a
  (p, (q, ((Inl{{==}}, m), e)))

def odd_later(+rope: +List<Nat>, +us: +List<Nat>, +x: B.Partner, +r: +List<B.Partner>, +qs: +List<B.Partner>, h: Odd(rope, us, r, qs)) -> Odd(rope, us, Con{x, r}, qs):
  (+p, a) = h
  (+q, b) = a
  (mm, e) = b
  (m, n) = mm
  (p, (q, ((Inr{m}, n), e)))

def odd_go(+rope: +List<Nat>, +us: +List<Nat>, +x: B.Partner, +r: +List<B.Partner>, +qs: +List<B.Partner>, more: @h:M.No(fairs(rope, us, r, qs)) -> Odd(rope, us, r, qs),
  y: Either<&2, &2, M.No(fair_to(rope, us, x, qs)), M.No(fairs(rope, us, r, qs))>) -> Odd(rope, us, Con{x, r}, qs):
  match y:
    case Inl{+h}:
      odd_first(rope, us, x, r, qs, odd_1(rope, us, x, qs, h))
    case Inr{h}:
      odd_later(rope, us, x, r, qs, more(h))

def odd(+rope: +List<Nat>, +us: +List<Nat>, ps: +List<B.Partner>, +qs: +List<B.Partner>, +e: M.No(fairs(rope, us, ps, qs))) -> Odd(rope, us, ps, qs):
  match ps:
    case Nil{}:
      Empty.absurd(Odd(rope, us, Nil{}, qs), A.true_false(e))
    case Con{+x, +r}:
      odd_go(rope, us, x, r, qs, h => odd(rope, us, r, qs, h), and_no(fair_to(rope, us, x, qs), fairs(rope, us, r, qs), e))

# ---- Where a neighbour comes from after a step ----

def moved_at(+a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, +to: Nat) -> Bool:
  B.is_at(a, to) || B.is_at(b, to)

# r after a step: p before it. v: its counter before the counters are ranked.
def Was(+r: B.Partner, +ps: +List<B.Partner>, +qs: +List<B.Partner>, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>) -> Type:
  &p:B.Partner -> ((U.Of(p, ps) & U.Of(B.Partner{U.partner_to(p), U.partner_dir(p), B.zero_if(moved_at(a, b, U.partner_to(p)), 1n+used(p))}, qs)) &
    {r == B.Partner{U.partner_to(p), U.partner_dir(p), B.below(qs, B.zero_if(moved_at(a, b, U.partner_to(p)), 1n+used(p)))} : B.Partner})

def Ranked(+r: B.Partner, +ps: +List<B.Partner>, +all: +List<B.Partner>) -> Type:
  &p:B.Partner -> (U.Of(p, ps) & {r == B.Partner{U.partner_to(p), U.partner_dir(p), B.below(all, used(p))} : B.Partner})

def ranked_on(+r: B.Partner, +x: B.Partner, +rest: +List<B.Partner>, +all: +List<B.Partner>, h: Ranked(r, rest, all)) -> Ranked(r, Con{x, rest}, all):
  (+p, a) = h
  (m, e) = a
  (p, (Inr{m}, e))

def ranked(+r: B.Partner, ps: +List<B.Partner>, +all: +List<B.Partner>, m: U.Of(r, B.ranks.go(ps, all))) -> Ranked(r, ps, all):
  match ps:
    case Nil{}:
      Empty.absurd(Ranked(r, Nil{}, all), m)
    case Con{B.Partner{+to, +dir, +u}, +rest}:
      match m:
        case Inl{+q}:
          (B.Partner{to, dir, u}, (Inl{{==}}, Equal.sym(B.Partner, B.Partner{to, dir, B.below(all, u)}, r, q)))
        case Inr{h}:
          ranked_on(r, B.Partner{to, dir, u}, rest, all, ranked(r, rest, all, h))

def Kept(+p: B.Partner, +ss: +List<B.Stat>, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>) -> Type:
  &s:B.Stat -> (U.Among(s, ss) & {p == B.Partner{U.stat_to(s), U.stat_dir(s), B.zero_if(moved_at(a, b, U.stat_to(s)), U.used_of(s))} : B.Partner})

def kept_on(+p: B.Partner, +x: B.Stat, +rest: +List<B.Stat>, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, h: Kept(p, rest, a, b)) -> Kept(p, Con{x, rest}, a, b):
  (+s, c) = h
  (m, e) = c
  (s, (Inr{m}, e))

def kept(+p: B.Partner, ss: +List<B.Stat>, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, m: U.Of(p, B.kept(ss, a, b))) -> Kept(p, ss, a, b):
  match ss:
    case Nil{}:
      Empty.absurd(Kept(p, Nil{}, a, b), m)
    case Con{B.Stat{+to, +dir, +u, +load, +gives, +takes}, +rest}:
      match m:
        case Inl{+q}:
          (B.Stat{to, dir, u, load, gives, takes}, (Inl{{==}}, Equal.sym(B.Partner, B.Partner{to, dir, B.zero_if(moved_at(a, b, to), u)}, p, q)))
        case Inr{h}:
          kept_on(p, B.Stat{to, dir, u, load, gives, takes}, rest, a, b, kept(p, rest, a, b, h))

def seen_as(p: B.Partner, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>) ->
    {B.Partner{U.stat_to(U.look(parts, cells, me, item, p)), U.stat_dir(U.look(parts, cells, me, item, p)), B.zero_if(moved_at(a, b, U.stat_to(U.look(parts, cells, me, item, p))), U.used_of(U.look(parts, cells, me, item, p)))} ==
      B.Partner{U.partner_to(p), U.partner_dir(p), B.zero_if(moved_at(a, b, U.partner_to(p)), 1n+used(p))} : B.Partner}:
  match p:
    case B.Partner{to, dir, u}:
      {==}

def was_3(+r: B.Partner, +ps: +List<B.Partner>, +qs: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, +o: B.Partner, +s: B.Stat,
  +e: {r == B.Partner{U.partner_to(o), U.partner_dir(o), B.below(qs, used(o))} : B.Partner}, m: U.Of(o, qs), +f: {o == B.Partner{U.stat_to(s), U.stat_dir(s), B.zero_if(moved_at(a, b, U.stat_to(s)), U.used_of(s))} : B.Partner},
  h: U.Whose(s, ps, parts, cells, me, item)) -> Was(r, ps, qs, a, b):
  (+p, c) = h
  (n, +g) = c
  +x = {B.Partner{U.partner_to(p), U.partner_dir(p), B.zero_if(moved_at(a, b, U.partner_to(p)), 1n+used(p))} : B.Partner}
  +k = {Equal.trans(B.Partner, o, B.Partner{U.stat_to(s), U.stat_dir(s), B.zero_if(moved_at(a, b, U.stat_to(s)), U.used_of(s))}, x, f, (%g : {B.Partner{U.stat_to(_), U.stat_dir(_), B.zero_if(moved_at(a, b, U.stat_to(_)), U.used_of(_))} == x : B.Partner}
    seen_as(p, parts, cells, me, item, a, b))) : {o == x : B.Partner}}
  (p, ((n, (%k : U.Of(_, qs)
    m)), (%k : {r == B.Partner{U.partner_to(_), U.partner_dir(_), B.below(qs, used(_))} : B.Partner}
    e)))

def was_2(+r: B.Partner, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, +o: B.Partner,
  +e: {r == B.Partner{U.partner_to(o), U.partner_dir(o), B.below(B.kept(U.sorted(ps, parts, cells, me, item), a, b), used(o))} : B.Partner}, m: U.Of(o, B.kept(U.sorted(ps, parts, cells, me, item), a, b)), h: Kept(o, U.sorted(ps, parts, cells, me, item), a, b)) ->
    Was(r, ps, B.kept(U.sorted(ps, parts, cells, me, item), a, b), a, b):
  (+s, c) = h
  (n, +f) = c
  was_3(r, ps, B.kept(U.sorted(ps, parts, cells, me, item), a, b), parts, cells, me, item, a, b, o, s, e, m, f, U.whose_sorted(s, ps, parts, cells, me, item, n))

def of_both(+p: B.Partner, +x: B.Partner, +r: +List<B.Partner>, h: U.Of(p, r) & U.Of(p, r)) -> U.Of(p, Con{x, r}) & U.Of(p, Con{x, r}):
  (a, b) = h
  (Inr{a}, Inr{b})

def of_twice(+p: B.Partner, ps: +List<B.Partner>, m: U.Of(p, ps)) -> U.Of(p, ps) & U.Of(p, ps):
  match ps m:
    case Nil{} m:
      Empty.absurd(U.Of(p, Nil{}) & U.Of(p, Nil{}), m)
    case Con{+x, +r} Inl{+h}:
      (Inl{h}, Inl{h})
    case Con{+x, +r} Inr{h}:
      of_both(p, x, r, of_twice(p, r, h))

def was_1go(+r: B.Partner, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, +o: B.Partner,
  +e: {r == B.Partner{U.partner_to(o), U.partner_dir(o), B.below(B.kept(U.sorted(ps, parts, cells, me, item), a, b), used(o))} : B.Partner},
  mm: U.Of(o, B.kept(U.sorted(ps, parts, cells, me, item), a, b)) & U.Of(o, B.kept(U.sorted(ps, parts, cells, me, item), a, b))) -> Was(r, ps, B.kept(U.sorted(ps, parts, cells, me, item), a, b), a, b):
  (m1, m2) = mm
  was_2(r, ps, parts, cells, me, item, a, b, o, e, m1, kept(o, U.sorted(ps, parts, cells, me, item), a, b, m2))

def was_1(+r: B.Partner, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>,
  h: Ranked(r, B.kept(U.sorted(ps, parts, cells, me, item), a, b), B.kept(U.sorted(ps, parts, cells, me, item), a, b))) -> Was(r, ps, B.kept(U.sorted(ps, parts, cells, me, item), a, b), a, b):
  (+o, c) = h
  (m, +e) = c
  was_1go(r, ps, parts, cells, me, item, a, b, o, e, of_twice(o, B.kept(U.sorted(ps, parts, cells, me, item), a, b), m))

law was:
  for +r: B.Partner
  for +ps: +List<B.Partner>
  for +parts: +List<B.Part>
  for +cells: +List<B.Cell>
  for +me: Nat
  for +item: M.Item
  for +a: Maybe<&2, Nat>
  for +b: Maybe<&2, Nat>
  for m: U.Of(r, U.after(ps, parts, cells, me, item, a, b))
  Was(r, ps, B.kept(U.sorted(ps, parts, cells, me, item), a, b), a, b)

def was(r, ps, parts, cells, me, item, a, b, m):
  was_1(r, ps, parts, cells, me, item, a, b, ranked(r, B.kept(U.sorted(ps, parts, cells, me, item), a, b), B.kept(U.sorted(ps, parts, cells, me, item), a, b), m))

# ---- A step keeps the crew ----

def ways_of(+ws: +List<B.Way>, +r: B.Partner, ps: +List<B.Partner>, +e: M.Yes(ways(ws, ps)), m: U.Of(r, ps)) -> M.Yes(is_way(U.partner_to(r), U.partner_dir(r), ws)):
  match ps m:
    case Nil{} m:
      Empty.absurd(M.Yes(is_way(U.partner_to(r), U.partner_dir(r), ws)), m)
    case Con{+x, +q} Inl{+h}:
      %h : M.Yes(is_way(U.partner_to(_), U.partner_dir(_), ws))
      L.and_l(is_way(U.partner_to(x), U.partner_dir(x), ws), ways(ws, q), e)
    case Con{+x, +q} Inr{h}:
      ways_of(ws, r, q, L.and_r(is_way(U.partner_to(x), U.partner_dir(x), ws), ways(ws, q), e), h)

def Astray(+ws: +List<B.Way>, +ps: +List<B.Partner>) -> Type:
  &r:B.Partner -> (U.Of(r, ps) & M.No(is_way(U.partner_to(r), U.partner_dir(r), ws)))

def astray_on(+ws: +List<B.Way>, +x: B.Partner, +r: +List<B.Partner>, h: Astray(ws, r)) -> Astray(ws, Con{x, r}):
  (+p, a) = h
  (m, e) = a
  (p, (Inr{m}, e))

def astray_go(+ws: +List<B.Way>, +x: B.Partner, +r: +List<B.Partner>, more: @h:M.No(ways(ws, r)) -> Astray(ws, r), y: Either<&2, &2, M.No(is_way(U.partner_to(x), U.partner_dir(x), ws)), M.No(ways(ws, r))>) -> Astray(ws, Con{x, r}):
  match y:
    case Inl{h}:
      (x, (Inl{{==}}, h))
    case Inr{h}:
      astray_on(ws, x, r, more(h))

def astray(+ws: +List<B.Way>, ps: +List<B.Partner>, +e: M.No(ways(ws, ps))) -> Astray(ws, ps):
  match ps:
    case Nil{}:
      Empty.absurd(Astray(ws, Nil{}), A.true_false(e))
    case Con{+x, +r}:
      astray_go(ws, x, r, h => astray(ws, r, h), and_no(is_way(U.partner_to(x), U.partner_dir(x), ws), ways(ws, r), e))

def ways_not(+ws: +List<B.Way>, +ps: +List<B.Partner>, +qs: +List<B.Partner>, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, +r: B.Partner, +no: M.No(is_way(U.partner_to(r), U.partner_dir(r), ws)), +e: M.Yes(ways(ws, ps)), h: Was(r, ps, qs, a, b)) -> Empty:
  (+p, c) = h
  (mm, +q) = c
  (m, n) = mm
  U.yes_no(is_way(U.partner_to(p), U.partner_dir(p), ws), ways_of(ws, p, ps, e, m), (%q : M.No(is_way(U.partner_to(_), U.partner_dir(_), ws))
    no))

def ways_go(+ws: +List<B.Way>, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, +e: M.Yes(ways(ws, ps)), h: Astray(ws, U.after(ps, parts, cells, me, item, a, b))) -> Empty:
  (+r, c) = h
  (m, no) = c
  ways_not(ws, ps, B.kept(U.sorted(ps, parts, cells, me, item), a, b), a, b, r, no, e, was(r, ps, parts, cells, me, item, a, b, m))

def ways_keep(y: Bool, +ws: +List<B.Way>, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, +e: M.Yes(ways(ws, ps)),
  +q: {ways(ws, U.after(ps, parts, cells, me, item, a, b)) == y : Bool}) -> M.Yes(ways(ws, U.after(ps, parts, cells, me, item, a, b))):
  match y:
    case True{}:
      q
    case False{}:
      Empty.absurd(M.Yes(ways(ws, U.after(ps, parts, cells, me, item, a, b))), ways_go(ws, ps, parts, cells, me, item, a, b, e, astray(ws, U.after(ps, parts, cells, me, item, a, b), q)))

# ---- Everyone on the rope is still there ----

def Seat(+k: Nat, +ps: +List<B.Partner>) -> Type:
  &dir:Game.Rot -> U.Has(k, dir, ps)

def seat_on(+k: Nat, +x: B.Partner, +r: +List<B.Partner>, h: Seat(k, r)) -> Seat(k, Con{x, r}):
  (+dir, m) = h
  (dir, Inr{m})

def seat_go(b: Bool, +k: Nat, +x: B.Partner, +r: +List<B.Partner>, +q: {Nat.is_eq(U.partner_to(x), k) == b : Bool}, +e: M.Yes(b || has(k, r)), more: @h:M.Yes(has(k, r)) -> Seat(k, r)) -> Seat(k, Con{x, r}):
  match b:
    case True{}:
      (U.partner_dir(x), Inl{(A.eq_of_is_eq(U.partner_to(x), k, q), {==})})
    case False{}:
      seat_on(k, x, r, more(e))

def seat(+k: Nat, ps: +List<B.Partner>, +e: M.Yes(has(k, ps))) -> Seat(k, ps):
  match ps:
    case Nil{}:
      Empty.absurd(Seat(k, Nil{}), A.false_true(e))
    case Con{+x, +r}:
      seat_go(Nat.is_eq(U.partner_to(x), k), k, x, r, {==}, e, h => seat(k, r, h))

def or_r(a: Bool, +b: Bool, +e: M.Yes(b)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      e

def seated(+k: Nat, +dir: Game.Rot, ps: +List<B.Partner>, h: U.Has(k, dir, ps)) -> M.Yes(has(k, ps)):
  match ps h:
    case Nil{} h:
      Empty.absurd(M.Yes(has(k, Nil{})), h)
    case Con{+x, +r} Inl{h}:
      (+e, f) = h
      %Equal.sym(Nat, U.partner_to(x), k, e) : M.Yes(Nat.is_eq(_, k) || has(k, r))
      %Equal.sym(Bool, Nat.is_eq(k, k), True{}, A.is_eq_refl(k)) : M.Yes(_ || has(k, r))
      {==}
    case Con{+x, +r} Inr{h}:
      or_r(Nat.is_eq(U.partner_to(x), k), has(k, r), seated(k, dir, r, h))

def across(+k: Nat, +dir: Game.Rot, +ps: +List<B.Partner>, +qs: +List<B.Partner>, x: (U.Has(k, dir, ps) -> U.Has(k, dir, qs)) & (U.Has(k, dir, qs) -> U.Has(k, dir, ps)), h: U.Has(k, dir, ps)) -> U.Has(k, dir, qs):
  (f, g) = x
  f(h)

def has_go(+k: Nat, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, h: Seat(k, ps)) -> M.Yes(has(k, U.after(ps, parts, cells, me, item, a, b))):
  (+dir, m) = h
  +qs = {U.after(ps, parts, cells, me, item, a, b) : +List<B.Partner>}
  seated(k, dir, qs, across(k, dir, ps, qs, U.kin(ps, parts, cells, me, item, a, b)(k, dir), m))

def has_keep(rope: +List<Nat>, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, +e: M.Yes(all_has(rope, ps))) -> M.Yes(all_has(rope, U.after(ps, parts, cells, me, item, a, b))):
  match rope:
    case Nil{}:
      {==}
    case Con{+k, +r}:
      M.joined(has(k, U.after(ps, parts, cells, me, item, a, b)), all_has(r, U.after(ps, parts, cells, me, item, a, b)), has_go(k, ps, parts, cells, me, item, a, b, seat(k, ps, L.and_l(has(k, ps), all_has(r, ps), e))),
        has_keep(r, ps, parts, cells, me, item, a, b, L.and_r(has(k, ps), all_has(r, ps), e)))

# ---- The counters after a step ----

def gone(yes: Bool, +n: Nat) -> Nat:
  B.zero_if(yes, n)

# Two that aren't fair in full.
def Unfair(+rope: +List<Nat>, +us: +List<Nat>, +p: B.Partner, +q: B.Partner) -> Data:
  M.Both(M.Yes(L.among(U.partner_to(p), rope)), M.Both(M.Yes(L.among(U.partner_to(q), rope)), M.Both(T.Le(used(p), used(q)), M.No(Nat.is_le(wait(rope, us, U.partner_to(p)), wait(rope, us, U.partner_to(q)))))))

def four_no(a: Bool, b: Bool, c: Bool, +d: Bool, +e: M.No(Bool.not(a) || (Bool.not(b) || (Bool.not(c) || d)))) -> M.Both(M.Yes(a), M.Both(M.Yes(b), M.Both(M.Yes(c), M.No(d)))):
  match a b c:
    case True{} True{} True{}:
      ({==}, ({==}, ({==}, e)))
    case True{} True{} False{}:
      Empty.absurd(M.Both(M.Yes(True{}), M.Both(M.Yes(True{}), M.Both(M.Yes(False{}), M.No(d)))), A.true_false(e))
    case True{} False{} +c:
      Empty.absurd(M.Both(M.Yes(True{}), M.Both(M.Yes(False{}), M.Both(M.Yes(c), M.No(d)))), A.true_false(e))
    case False{} +b +c:
      Empty.absurd(M.Both(M.Yes(False{}), M.Both(M.Yes(b), M.Both(M.Yes(c), M.No(d)))), A.true_false(e))

def four_yes(+a: Bool, +b: Bool, +c: Bool, +d: Bool, +e: M.Yes(Bool.not(a) || (Bool.not(b) || (Bool.not(c) || d))), +x: M.Yes(a), +y: M.Yes(b), +z: M.Yes(c)) -> M.Yes(d):
  (%z : M.Yes(Bool.not(_) || d)
    (%y : M.Yes(Bool.not(_) || (Bool.not(c) || d))
      (%x : M.Yes(Bool.not(_) || (Bool.not(b) || (Bool.not(c) || d)))
        e)))
'''
open("model/NetKin.bend","w").write(o)
