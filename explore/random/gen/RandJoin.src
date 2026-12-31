import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./RandAsk.bend as K
import ./RandBlocks.bend as X
import ./RandFrame.bend as Fr
import ./RandGive.bend as H
import ./RandLone.bend as L
import ./RandMore.bend as U
import ./RandMoves.bend as V
import ./RandRefs.bend as F
import ./RandSide.bend as S
import ./RandStill.bend as Q

# One visit in the whole print is one visit in one of its parts, and nothing in the other.

def cat(a: +List<Nat>, b: +List<Nat>) -> +List<Nat>:
  List.append(&2, Nat, a, b)

def cells_of(w: G.Work) -> +List<G.Cell>:
  G.cells_of(w)

def done_of(w: G.Work) -> +List<Nat>:
  match w:
    case G.Work{cells, done, todo, sold, wrong, lost}:
      done

# The two parts p (on side s) and q side by side, with the lists d and t of the whole print.
def mix(+s: Bool, +own: +List<Bool>, +p: G.Work, +q: G.Work, d: +List<Nat>, t: +List<Nat>) -> G.Work:
  G.Work{S.glue(s, cells_of(p), own, cells_of(q)), d, t, Nat.add(Fr.sold_of(p), Fr.sold_of(q)), Fr.wrong_of(p) || Fr.wrong_of(q), Fr.lost_of(p) || Fr.lost_of(q)}

# The places on side s.
def sift_if(yes: Bool, i: Nat, r: +List<Nat>) -> +List<Nat>:
  match yes:
    case True{}:
      i <> r
    case False{}:
      r

def sift(xs: +List<Nat>, +s: Bool, +own: +List<Bool>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{+i, r}:
      sift_if(S.on(s, own, i), i, sift(r, s, own))

# A part with these roles.
def Part(+s: Bool, +own: +List<Bool>, +ks: +List<S.Role>, +w: G.Work) -> Data:
  M.Both({S.glue(s, cells_of(w), own, Nil{}) == cells_of(w) : +List<G.Cell>}, {S.kinds(cells_of(w), s, own) == ks : +List<S.Role>})

# Its lists are those of the whole print, but that the last places may have to be moved to the front n times.
def Lists(+s: Bool, +own: +List<Bool>, +w: G.Work, +n: Nat, +d: +List<Nat>, +t: +List<Nat>) -> Data:
  M.Both({sift(d, s, own) == done_of(w) : +List<Nat>}, {sift(t, s, own) == L.shifts(n, L.todo_of(w)) : +List<Nat>})

# ---- Frames ----

# What is the same in all visits: the blocks, their roles, what is drawn.
def base(+s: Bool, +own: +List<Bool>, +parts: +List<G.Part>, +ks: +List<S.Role>, +js: +List<S.Role>, +outs: +List<+List<Nat>>) -> Fr.Frame:
  Fr.Frame{s, own, parts, ks, js, outs, Nil{}, Nil{}, Nil{}, 0n, False{}, False{}}

# Around part s: the other part q.
def beside(+s: Bool, +own: +List<Bool>, +parts: +List<G.Part>, +ks: +List<S.Role>, +js: +List<S.Role>, +outs: +List<+List<Nat>>, +q: G.Work, +d: +List<Nat>, +t: +List<Nat>) -> Fr.Frame:
  Fr.Frame{s, own, parts, ks, js, outs, cells_of(q), d, t, Fr.sold_of(q), Fr.wrong_of(q), Fr.lost_of(q)}

# Around part s: nothing.
def lone(+s: Bool, +own: +List<Bool>, +parts: +List<G.Part>, +ks: +List<S.Role>, +js: +List<S.Role>, +outs: +List<+List<Nat>>, +p: G.Work, +t: +List<Nat>) -> Fr.Frame:
  Fr.Frame{s, own, parts, ks, js, outs, Nil{}, done_of(p), t, 0n, False{}, False{}}

# The part without its lists.
def bare(+p: G.Work) -> G.Work:
  G.Work{cells_of(p), Nil{}, Nil{}, Fr.sold_of(p), Fr.wrong_of(p), Fr.lost_of(p)}

def with_todo(+p: G.Work, +t: +List<Nat>) -> G.Work:
  G.Work{cells_of(p), done_of(p), t, Fr.sold_of(p), Fr.wrong_of(p), Fr.lost_of(p)}

def cat_nil(a: +List<Nat>) -> {cat(a, Nil{}) == a : +List<Nat>}:
  match a:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      %Equal.sym(+List<Nat>, cat(r, Nil{}), r, cat_nil(r)) : {x <> _ == x <> r : +List<Nat>}
      {==}

def or_false(a: Bool) -> {(a || False{}) == a : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def whole_beside(+s: Bool, +own: +List<Bool>, +parts: +List<G.Part>, +ks: +List<S.Role>, +js: +List<S.Role>, +outs: +List<+List<Nat>>, +p: G.Work, +q: G.Work, +d: +List<Nat>, +t: +List<Nat>) ->
    {Fr.whole(beside(s, own, parts, ks, js, outs, q, d, t), bare(p)) == mix(s, own, p, q, d, t) : G.Work}:
  %Equal.sym(+List<Nat>, cat(t, Nil{}), t, cat_nil(t)) : {G.Work{S.glue(s, cells_of(p), own, cells_of(q)), d, _, Nat.add(Fr.sold_of(p), Fr.sold_of(q)), Fr.wrong_of(p) || Fr.wrong_of(q), Fr.lost_of(p) || Fr.lost_of(q)} == mix(s, own, p, q, d, t) : G.Work}
  {==}

def tidy_up(+cells: +List<G.Cell>, +x: +List<G.Cell>, +d: +List<Nat>, +t: +List<Nat>, +y: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, a: {x == cells : +List<G.Cell>}, b: {y == t : +List<Nat>}) ->
    {G.Work{x, d, y, Nat.add(sold, 0n), wrong || False{}, lost || False{}} == G.Work{cells, d, t, sold, wrong, lost} : G.Work}:
  %Equal.sym(+List<G.Cell>, x, cells, a) : {G.Work{_, d, y, Nat.add(sold, 0n), wrong || False{}, lost || False{}} == G.Work{cells, d, t, sold, wrong, lost} : G.Work}
  %Equal.sym(+List<Nat>, y, t, b) : {G.Work{cells, d, _, Nat.add(sold, 0n), wrong || False{}, lost || False{}} == G.Work{cells, d, t, sold, wrong, lost} : G.Work}
  %Equal.sym(Nat, Nat.add(sold, 0n), sold, A.add_zero(sold)) : {G.Work{cells, d, t, _, wrong || False{}, lost || False{}} == G.Work{cells, d, t, sold, wrong, lost} : G.Work}
  %Equal.sym(Bool, wrong || False{}, wrong, or_false(wrong)) : {G.Work{cells, d, t, sold, _, lost || False{}} == G.Work{cells, d, t, sold, wrong, lost} : G.Work}
  %Equal.sym(Bool, lost || False{}, lost, or_false(lost)) : {G.Work{cells, d, t, sold, wrong, _} == G.Work{cells, d, t, sold, wrong, lost} : G.Work}
  {==}

def alone_eq(-s: Bool, -own: +List<Bool>, -ks: +List<S.Role>, -w: G.Work, g: Part(s, own, ks, w)) -> {S.glue(s, cells_of(w), own, Nil{}) == cells_of(w) : +List<G.Cell>}:
  (a, k) = g
  a

def roles_eq(-s: Bool, -own: +List<Bool>, -ks: +List<S.Role>, -w: G.Work, g: Part(s, own, ks, w)) -> {S.kinds(cells_of(w), s, own) == ks : +List<S.Role>}:
  (a, k) = g
  k

def whole_lone(+s: Bool, +own: +List<Bool>, +parts: +List<G.Part>, +ks: +List<S.Role>, +js: +List<S.Role>, +outs: +List<+List<Nat>>, +p: G.Work, +t: +List<Nat>, g: Part(s, own, ks, p)) ->
    {Fr.whole(lone(s, own, parts, ks, js, outs, p, t), bare(p)) == with_todo(p, t) : G.Work}:
  tidy_up(cells_of(p), S.glue(s, cells_of(p), own, Nil{}), done_of(p), t, cat(t, Nil{}), Fr.sold_of(p), Fr.wrong_of(p), Fr.lost_of(p), alone_eq(s, own, ks, p, g), cat_nil(t))

# What an update of part s leaves (v, and what it woke) in the whole print.
def then_mix(+s: Bool, +own: +List<Bool>, +parts: +List<G.Part>, +ks: +List<S.Role>, +js: +List<S.Role>, +outs: +List<+List<Nat>>, +p: G.Work, +q: G.Work, +d: +List<Nat>, +t: +List<Nat>, +u: +List<Nat>, +v: G.Work,
  a: {S.glue(s, cells_of(v), own, Nil{}) == cells_of(v) : +List<G.Cell>}) ->
    {Fr.whole(beside(s, own, parts, ks, js, outs, q, d, t), v) == mix(s, own, Fr.whole(lone(s, own, parts, ks, js, outs, p, u), v), q, d, cat(t, Fr.todo_of(v))) : G.Work}:
  %Equal.sym(G.Work, Fr.whole(lone(s, own, parts, ks, js, outs, p, u), v), G.Work{cells_of(v), done_of(p), cat(u, Fr.todo_of(v)), Fr.sold_of(v), Fr.wrong_of(v), Fr.lost_of(v)},
    tidy_up(cells_of(v), S.glue(s, cells_of(v), own, Nil{}), done_of(p), cat(u, Fr.todo_of(v)), cat(u, Fr.todo_of(v)), Fr.sold_of(v), Fr.wrong_of(v), Fr.lost_of(v), a, {==})) :
    {Fr.whole(beside(s, own, parts, ks, js, outs, q, d, t), v) == mix(s, own, _, q, d, cat(t, Fr.todo_of(v))) : G.Work}
  {==}

# ---- Lists ----

def if_cat(b: Bool, +i: Nat, +x: +List<Nat>, +y: +List<Nat>) -> {sift_if(b, i, cat(x, y)) == cat(sift_if(b, i, x), y) : +List<Nat>}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def sift_cat(a: +List<Nat>, +b: +List<Nat>, +s: Bool, +own: +List<Bool>) -> {sift(cat(a, b), s, own) == cat(sift(a, s, own), sift(b, s, own)) : +List<Nat>}:
  match a:
    case Nil{}:
      {==}
    case Con{+i, +r}:
      %Equal.sym(+List<Nat>, sift(cat(r, b), s, own), cat(sift(r, s, own), sift(b, s, own)), sift_cat(r, b, s, own)) :
        {sift_if(S.on(s, own, i), i, _) == cat(sift_if(S.on(s, own, i), i, sift(r, s, own)), sift(b, s, own)) : +List<Nat>}
      if_cat(S.on(s, own, i), i, sift(r, s, own), sift(b, s, own))

def sift_all(xs: +List<Nat>, +c: Fr.Frame, +h: F.Yes(H.all_on(xs, c))) -> {sift(xs, Fr.side(c), Fr.own(c)) == xs : +List<Nat>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+i, +r}:
      %Equal.sym(Bool, S.on(Fr.side(c), Fr.own(c), i), True{}, M.left(Fr.in_part(c, i), H.all_on(r, c), h)) : {sift_if(_, i, sift(r, Fr.side(c), Fr.own(c))) == i <> r : +List<Nat>}
      %Equal.sym(+List<Nat>, sift(r, Fr.side(c), Fr.own(c)), r, sift_all(r, c, M.right(Fr.in_part(c, i), H.all_on(r, c), h))) : {i <> _ == i <> r : +List<Nat>}
      {==}

def off(+s: Bool, +own: +List<Bool>, +i: Nat, h: F.Yes(S.on(s, own, i))) -> F.No(S.on(Bool.not(s), own, i)):
  %Equal.sym(Bool, S.on(Bool.not(s), own, i), Bool.not(S.on(s, own, i)), S.on_not(s, own, i)) : F.No(_)
  Fr.no_not(S.on(s, own, i), h)

def sift_none(xs: +List<Nat>, +c: Fr.Frame, +h: F.Yes(H.all_on(xs, c))) -> {sift(xs, Bool.not(Fr.side(c)), Fr.own(c)) == Nil{} : +List<Nat>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+i, +r}:
      %Equal.sym(Bool, S.on(Bool.not(Fr.side(c)), Fr.own(c), i), False{}, off(Fr.side(c), Fr.own(c), i, M.left(Fr.in_part(c, i), H.all_on(r, c), h))) : {sift_if(_, i, sift(r, Bool.not(Fr.side(c)), Fr.own(c))) == Nil{} : +List<Nat>}
      sift_none(r, c, M.right(Fr.in_part(c, i), H.all_on(r, c), h))

# ---- The last one to the front ----

def swap_snoc.go(a: +List<Nat>, +h: Nat, +acc: +List<Nat>, +z: Nat) -> {M.swap.go(cat(a, [z]), h, acc) == z <> List.reverse.go(&2, Nat, h <> acc, a) : +List<Nat>}:
  match a:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      swap_snoc.go(r, x, h <> acc, z)

def swap_snoc(a: +List<Nat>, +z: Nat) -> {M.swap(cat(a, [z])) == z <> a : +List<Nat>}:
  match a:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      swap_snoc.go(r, x, Nil{}, z)

def init(r: +List<Nat>, x: Nat) -> +List<Nat>:
  match r:
    case Nil{}:
      Nil{}
    case Con{y, q}:
      x <> init(q, y)

def last(r: +List<Nat>, x: Nat) -> Nat:
  match r:
    case Nil{}:
      x
    case Con{y, q}:
      last(q, y)

def snoc_of(r: +List<Nat>, +x: Nat) -> {cat(init(r, x), [last(r, x)]) == x <> r : +List<Nat>}:
  match r:
    case Nil{}:
      {==}
    case Con{+y, +q}:
      %Equal.sym(+List<Nat>, cat(init(q, y), [last(q, y)]), y <> q, snoc_of(q, y)) : {x <> _ == x <> (y <> q) : +List<Nat>}
      {==}

# Is the last block of the list on side s?
def last_on(t: +List<Nat>, s: Bool, own: +List<Bool>) -> Bool:
  match t:
    case Nil{}:
      False{}
    case Con{x, r}:
      S.on(s, own, last(r, x))

def swap_split(b: Bool, +z: Nat, +a: +List<Nat>) -> {sift_if(b, z, a) == L.swap_if(b, cat(a, sift_if(b, z, Nil{}))) : +List<Nat>}:
  match b:
    case True{}:
      Equal.sym(+List<Nat>, M.swap(cat(a, [z])), z <> a, swap_snoc(a, z))
    case False{}:
      Equal.sym(+List<Nat>, cat(a, Nil{}), a, cat_nil(a))

# Moving the last block to the front does the same to a part's own list if that block is its own, else nothing.
def sift_swap(t: +List<Nat>, +s: Bool, +own: +List<Bool>) -> {sift(M.swap(t), s, own) == L.swap_if(last_on(t, s, own), sift(t, s, own)) : +List<Nat>}:
  match t:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      +a = init(r, x)
      +z = last(r, x)
      %snoc_of(r, x) : {sift(M.swap(_), s, own) == L.swap_if(S.on(s, own, z), sift(_, s, own)) : +List<Nat>}
      %Equal.sym(+List<Nat>, M.swap(cat(a, [z])), z <> a, swap_snoc(a, z)) : {sift(_, s, own) == L.swap_if(S.on(s, own, z), sift(cat(a, [z]), s, own)) : +List<Nat>}
      %Equal.sym(+List<Nat>, sift(cat(a, [z]), s, own), cat(sift(a, s, own), sift([z], s, own)), sift_cat(a, [z], s, own)) : {sift(z <> a, s, own) == L.swap_if(S.on(s, own, z), _) : +List<Nat>}
      swap_split(S.on(s, own, z), z, sift(a, s, own))

def one_more(b: Bool, n: Nat) -> Nat:
  match b:
    case True{}:
      1n+n
    case False{}:
      n

def more_shift(b: Bool, +n: Nat, +t: +List<Nat>) -> {L.swap_if(b, L.shifts(n, t)) == L.shifts(one_more(b, n), t) : +List<Nat>}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}
