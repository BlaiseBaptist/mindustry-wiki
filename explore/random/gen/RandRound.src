import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./RandBlocks.bend as X
import ./RandFrame.bend as Fr
import ./RandJoin.bend as J
import ./RandLone.bend as L
import ./RandRefs.bend as F
import ./RandSide.bend as S
import ./RandStep.bend as T

# All visits of a tick in the whole print (round) are those of its two parts, each on its own.
# The part of side True comes first.

# ---- The two parts the other way round ----

def same_long(a: +List<S.Role>, b: +List<S.Role>) -> Bool:
  match a b:
    case Nil{} Nil{}:
      True{}
    case Nil{} Con{y, s}:
      False{}
    case Con{x, r} Nil{}:
      False{}
    case Con{x, r} Con{y, s}:
      same_long(r, s)

def pick_not(y: Bool, a: G.Cell, b: G.Cell) -> {S.pick(y, a, b) == S.pick(Bool.not(y), b, a) : G.Cell}:
  match y:
    case True{}:
      {==}
    case False{}:
      {==}

def pick_flip(+s: Bool, +own: +List<Bool>, +a: G.Cell, +b: G.Cell) -> {S.pick(S.on(s, own, 0n), a, b) == S.pick(S.on(Bool.not(s), own, 0n), b, a) : G.Cell}:
  %Equal.sym(Bool, S.on(Bool.not(s), own, 0n), Bool.not(S.on(s, own, 0n)), S.on_not(s, own, 0n)) : {S.pick(S.on(s, own, 0n), a, b) == S.pick(_, b, a) : G.Cell}
  pick_not(S.on(s, own, 0n), a, b)

def glue_flip(+s: Bool, a: +List<G.Cell>, +own: +List<Bool>, b: +List<G.Cell>, +k: Bool, +o: +List<Bool>, h: F.Yes(same_long(S.kinds(a, k, o), S.kinds(b, Bool.not(k), o)))) ->
    {S.glue(s, a, own, b) == S.glue(Bool.not(s), b, own, a) : +List<G.Cell>}:
  match a b:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{+y, +q}:
      Empty.absurd({S.glue(s, Nil{}, own, y <> q) == S.glue(Bool.not(s), y <> q, own, Nil{}) : +List<G.Cell>}, M.clash(h))
    case Con{+x, +r} Nil{}:
      Empty.absurd({S.glue(s, x <> r, own, Nil{}) == S.glue(Bool.not(s), Nil{}, own, x <> r) : +List<G.Cell>}, M.clash(h))
    case Con{+x, +r} Con{+y, +q}:
      %pick_flip(s, own, x, y) : {S.pick(S.on(s, own, 0n), x, y) <> S.glue(s, r, S.rest(own), q) == _ <> S.glue(Bool.not(s), q, S.rest(own), r) : +List<G.Cell>}
      %glue_flip(s, r, S.rest(own), q, k, o, h) : {S.pick(S.on(s, own, 0n), x, y) <> S.glue(s, r, S.rest(own), q) == S.pick(S.on(s, own, 0n), x, y) <> _ : +List<G.Cell>}
      {==}

def or_flip(a: Bool, b: Bool) -> {(a || b) == (b || a) : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def mix_flip(+s: Bool, +own: +List<Bool>, +ks: +List<S.Role>, +js: +List<S.Role>, +p: G.Work, +q: G.Work, +d: +List<Nat>, +t: +List<Nat>, +n: F.Yes(same_long(ks, js)), gp: J.Part(s, own, ks, p), gq: J.Part(Bool.not(s), own, js, q)) ->
    {J.mix(s, own, p, q, d, t) == J.mix(Bool.not(s), own, q, p, d, t) : G.Work}:
  %glue_flip(s, J.cells_of(p), own, J.cells_of(q), s, own,
    (%Equal.sym(+List<S.Role>, S.kinds(J.cells_of(p), s, own), ks, J.roles_eq(s, own, ks, p, gp)) : F.Yes(same_long(_, S.kinds(J.cells_of(q), Bool.not(s), own)));
     %Equal.sym(+List<S.Role>, S.kinds(J.cells_of(q), Bool.not(s), own), js, J.roles_eq(Bool.not(s), own, js, q, gq)) : F.Yes(same_long(ks, _)); n)) :
    {J.mix(s, own, p, q, d, t) == G.Work{_, d, t, Nat.add(Fr.sold_of(q), Fr.sold_of(p)), Fr.wrong_of(q) || Fr.wrong_of(p), Fr.lost_of(q) || Fr.lost_of(p)} : G.Work}
  %A.add_comm(Fr.sold_of(p), Fr.sold_of(q)) : {J.mix(s, own, p, q, d, t) == G.Work{S.glue(s, J.cells_of(p), own, J.cells_of(q)), d, t, _, Fr.wrong_of(q) || Fr.wrong_of(p), Fr.lost_of(q) || Fr.lost_of(p)} : G.Work}
  %or_flip(Fr.wrong_of(p), Fr.wrong_of(q)) : {J.mix(s, own, p, q, d, t) == G.Work{S.glue(s, J.cells_of(p), own, J.cells_of(q)), d, t, Nat.add(Fr.sold_of(p), Fr.sold_of(q)), _, Fr.lost_of(q) || Fr.lost_of(p)} : G.Work}
  %or_flip(Fr.lost_of(p), Fr.lost_of(q)) : {J.mix(s, own, p, q, d, t) == G.Work{S.glue(s, J.cells_of(p), own, J.cells_of(q)), d, t, Nat.add(Fr.sold_of(p), Fr.sold_of(q)), Fr.wrong_of(p) || Fr.wrong_of(q), _} : G.Work}
  {==}

# ---- Are any blocks left? ----

def some_left(t: +List<Nat>) -> Bool:
  Bool.not(L.none_left(t))

def swap_some(t: +List<Nat>, +h: Nat, +acc: +List<Nat>) -> {some_left(M.swap.go(t, h, acc)) == True{} : Bool}:
  match t:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      swap_some(r, x, h <> acc)

def swap_left(t: +List<Nat>) -> {some_left(M.swap(t)) == some_left(t) : Bool}:
  match t:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      swap_some(r, x, Nil{})

def shift_left(n: Nat, +t: +List<Nat>) -> {some_left(L.shifts(n, t)) == some_left(t) : Bool}:
  match n:
    case 0n:
      {==}
    case 1n++k:
      Equal.trans(Bool, some_left(M.swap(L.shifts(k, t))), some_left(L.shifts(k, t)), some_left(t), swap_left(L.shifts(k, t)), shift_left(k, t))

def or_true(a: Bool) -> {True{} == (a || True{}) : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def left_if(b: Bool, +c: Bool, i: Nat, +x: +List<Nat>, +y: +List<Nat>, h: {c == Bool.not(b) : Bool}) -> {True{} == (some_left(J.sift_if(b, i, x)) || some_left(J.sift_if(c, i, y))) : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Bool, c, True{}, h) : {True{} == (some_left(x) || some_left(J.sift_if(_, i, y))) : Bool}
      or_true(some_left(x))

def left_split(t: +List<Nat>, +own: +List<Bool>) -> {some_left(t) == (some_left(J.sift(t, True{}, own)) || some_left(J.sift(t, False{}, own))) : Bool}:
  match t:
    case Nil{}:
      {==}
    case Con{+i, +r}:
      left_if(S.on(True{}, own, i), S.on(False{}, own, i), i, J.sift(r, True{}, own), J.sift(r, False{}, own), S.on_not(True{}, own, i))

# ---- The end of the run ----

def or_four(a: Bool, b: Bool, c: Bool, d: Bool) -> {((a || b) || (c || d)) == ((a || c) || (b || d)) : Bool}:
  match a b c d:
    case True{} _ _ _:
      {==}
    case False{} True{} True{} _:
      {==}
    case False{} True{} False{} _:
      {==}
    case False{} False{} True{} _:
      {==}
    case False{} False{} False{} _:
      {==}

def ends(+own: +List<Bool>, +ks: +List<S.Role>, +js: +List<S.Role>, p: G.Work, q: G.Work, +d: +List<Nat>, +t: +List<Nat>, +n: Nat, +m: Nat,
  +gp: J.Part(True{}, own, ks, p), +gq: J.Part(False{}, own, js, q), +lp: J.Lists(True{}, own, p, n, d, t), +lq: J.Lists(False{}, own, q, m, d, t)) ->
    T.Halves(True{}, own, ks, js, G.Work{S.glue(True{}, J.cells_of(p), own, J.cells_of(q)), d, t, Nat.add(Fr.sold_of(p), Fr.sold_of(q)), Fr.wrong_of(p) || Fr.wrong_of(q), (Fr.lost_of(p) || Fr.lost_of(q)) || some_left(t)}, L.ended(n, p), L.ended(m, q), 0n, 0n):
  match p q:
    case G.Work{+cells, +dn, +td, +sold, +wr, +ls} G.Work{+cells2, +dn2, +td2, +sold2, +wr2, +ls2}:
      +p1 = {G.Work{cells, dn, td, sold, wr, ls} : G.Work}
      +q1 = {G.Work{cells2, dn2, td2, sold2, wr2, ls2} : G.Work}
      +ea = T.todo_eq(True{}, own, p1, n, d, t, lp)
      +eb = T.todo_eq(False{}, own, q1, m, d, t, lq)
      (d, (t, (
        (%or_four(ls, ls2, some_left(td), some_left(td2)) : {G.Work{S.glue(True{}, cells, own, cells2), d, t, Nat.add(sold, sold2), wr || wr2, (ls || ls2) || some_left(t)} == G.Work{S.glue(True{}, cells, own, cells2), d, t, Nat.add(sold, sold2), wr || wr2, _} : G.Work};
         %shift_left(n, td) : {G.Work{S.glue(True{}, cells, own, cells2), d, t, Nat.add(sold, sold2), wr || wr2, (ls || ls2) || some_left(t)} == G.Work{S.glue(True{}, cells, own, cells2), d, t, Nat.add(sold, sold2), wr || wr2, (ls || ls2) || (_ || some_left(td2))} : G.Work};
         %shift_left(m, td2) : {G.Work{S.glue(True{}, cells, own, cells2), d, t, Nat.add(sold, sold2), wr || wr2, (ls || ls2) || some_left(t)} == G.Work{S.glue(True{}, cells, own, cells2), d, t, Nat.add(sold, sold2), wr || wr2, (ls || ls2) || (some_left(L.shifts(n, td)) || _)} : G.Work};
         %ea : {G.Work{S.glue(True{}, cells, own, cells2), d, t, Nat.add(sold, sold2), wr || wr2, (ls || ls2) || some_left(t)} == G.Work{S.glue(True{}, cells, own, cells2), d, t, Nat.add(sold, sold2), wr || wr2, (ls || ls2) || (some_left(_) || some_left(L.shifts(m, td2)))} : G.Work};
         %eb : {G.Work{S.glue(True{}, cells, own, cells2), d, t, Nat.add(sold, sold2), wr || wr2, (ls || ls2) || some_left(t)} == G.Work{S.glue(True{}, cells, own, cells2), d, t, Nat.add(sold, sold2), wr || wr2, (ls || ls2) || (some_left(J.sift(t, True{}, own)) || some_left(_))} : G.Work};
         %left_split(t, own) : {G.Work{S.glue(True{}, cells, own, cells2), d, t, Nat.add(sold, sold2), wr || wr2, (ls || ls2) || some_left(t)} == G.Work{S.glue(True{}, cells, own, cells2), d, t, Nat.add(sold, sold2), wr || wr2, (ls || ls2) || _} : G.Work}; {==}),
        ((gp, gq), ((T.done_eq(True{}, own, p1, n, d, t, lp), ea), (T.done_eq(False{}, own, q1, m, d, t, lq), eb))))))

# ---- The run ----

def left_of(w: G.Work) -> Bool:
  some_left(L.todo_of(w))

# x, the work of the whole print after at most f visits, is that of the parts for some airs a and b.
# Each stir had a block to visit; and if blocks are left over, there were f visits.
def Ran(+f: Nat, +own: +List<Bool>, +ks: +List<S.Role>, +js: +List<S.Role>, +items: +List<Maybe<&2, Nat>>, +parts: +List<G.Part>, +tk: B.Tick, +x: G.Work, +p: G.Work, +q: G.Work) -> Data:
  Sigma<&2, &2, L.Air, +a => Sigma<&2, &2, L.Air, +b =>
    M.Both(T.Halves(True{}, own, ks, js, x, L.visited(a, items, parts, tk, p), L.visited(b, items, parts, tk, q), 0n, 0n),
      M.Both(M.Both(F.Yes(L.fits(a, items, parts, tk, p)), F.Yes(L.fits(b, items, parts, tk, q))),
        F.Yes(Bool.not(L.over(a, items, parts, tk, p) || L.over(b, items, parts, tk, q)) || Nat.is_eq(Nat.add(L.visits(a), L.visits(b)), f))))>>

def more_a.go(a: L.Air, b: L.Air, +f: Nat, +own: +List<Bool>, +ks: +List<S.Role>, +js: +List<S.Role>, +items: +List<Maybe<&2, Nat>>, +parts: +List<G.Part>, +tk: B.Tick, -x: G.Work, +p: G.Work, +q: G.Work, +n: Nat, +w: Bool, l: F.Yes(left_of(p)),
  h: T.Halves(True{}, own, ks, js, x, L.visited(a, items, parts, tk, L.turn(w, items, parts, tk, L.shifts(n, L.todo_of(p)), p)), L.visited(b, items, parts, tk, q), 0n, 0n),
  ua: F.Yes(L.fits(a, items, parts, tk, L.turn(w, items, parts, tk, L.shifts(n, L.todo_of(p)), p))), ub: F.Yes(L.fits(b, items, parts, tk, q)),
  k: F.Yes(Bool.not(L.over(a, items, parts, tk, L.turn(w, items, parts, tk, L.shifts(n, L.todo_of(p)), p)) || L.over(b, items, parts, tk, q)) || Nat.is_eq(Nat.add(L.visits(a), L.visits(b)), f))) ->
    Ran(1n+f, own, ks, js, items, parts, tk, x, p, q):
  match a b:
    case L.Air{+ss, +la} L.Air{+sb, +lb}:
      (L.Air{L.Stir{n, w} <> ss, la}, (L.Air{sb, lb}, (h, ((M.joined(left_of(p), L.used(ss, items, parts, tk, L.turn(w, items, parts, tk, L.shifts(n, L.todo_of(p)), p)), l, ua), ub), k))))

def more_a(+f: Nat, +own: +List<Bool>, +ks: +List<S.Role>, +js: +List<S.Role>, +items: +List<Maybe<&2, Nat>>, +parts: +List<G.Part>, +tk: B.Tick, -x: G.Work, +p: G.Work, +q: G.Work, +n: Nat, +w: Bool, l: F.Yes(left_of(p)),
  r: Ran(f, own, ks, js, items, parts, tk, x, L.turn(w, items, parts, tk, L.shifts(n, L.todo_of(p)), p), q)) -> Ran(1n+f, own, ks, js, items, parts, tk, x, p, q):
  (a, r1) = r
  (b, r2) = r1
  (h, r3) = r2
  (u, k) = r3
  (ua, ub) = u
  more_a.go(a, b, f, own, ks, js, items, parts, tk, x, p, q, n, w, l, h, ua, ub, k)

def more_b.go(a: L.Air, b: L.Air, +f: Nat, +own: +List<Bool>, +ks: +List<S.Role>, +js: +List<S.Role>, +items: +List<Maybe<&2, Nat>>, +parts: +List<G.Part>, +tk: B.Tick, -x: G.Work, +p: G.Work, +q: G.Work, +n: Nat, +w: Bool, l: F.Yes(left_of(q)),
  h: T.Halves(True{}, own, ks, js, x, L.visited(a, items, parts, tk, p), L.visited(b, items, parts, tk, L.turn(w, items, parts, tk, L.shifts(n, L.todo_of(q)), q)), 0n, 0n),
  ua: F.Yes(L.fits(a, items, parts, tk, p)), ub: F.Yes(L.fits(b, items, parts, tk, L.turn(w, items, parts, tk, L.shifts(n, L.todo_of(q)), q))),
  k: F.Yes(Bool.not(L.over(a, items, parts, tk, p) || L.over(b, items, parts, tk, L.turn(w, items, parts, tk, L.shifts(n, L.todo_of(q)), q))) || Nat.is_eq(Nat.add(L.visits(a), L.visits(b)), f))) ->
    Ran(1n+f, own, ks, js, items, parts, tk, x, p, q):
  match a b:
    case L.Air{+ss, +la} L.Air{+sb, +lb}:
      +q1 = L.turn(w, items, parts, tk, L.shifts(n, L.todo_of(q)), q)
      (L.Air{ss, la}, (L.Air{L.Stir{n, w} <> sb, lb}, (h, ((ua, M.joined(left_of(q), L.used(sb, items, parts, tk, q1), l, ub)),
        (%Equal.sym(Nat, Nat.add(List.length(&2, L.Stir, ss), 1n+List.length(&2, L.Stir, sb)), 1n+Nat.add(List.length(&2, L.Stir, ss), List.length(&2, L.Stir, sb)), A.add_succ(List.length(&2, L.Stir, ss), List.length(&2, L.Stir, sb))) :
          F.Yes(Bool.not(L.over(L.Air{ss, la}, items, parts, tk, p) || L.over(L.Air{sb, lb}, items, parts, tk, q1)) || Nat.is_eq(_, 1n+f)); k)))))

def more_b(+f: Nat, +own: +List<Bool>, +ks: +List<S.Role>, +js: +List<S.Role>, +items: +List<Maybe<&2, Nat>>, +parts: +List<G.Part>, +tk: B.Tick, -x: G.Work, +p: G.Work, +q: G.Work, +n: Nat, +w: Bool, l: F.Yes(left_of(q)),
  r: Ran(f, own, ks, js, items, parts, tk, x, p, L.turn(w, items, parts, tk, L.shifts(n, L.todo_of(q)), q))) -> Ran(1n+f, own, ks, js, items, parts, tk, x, p, q):
  (a, r1) = r
  (b, r2) = r1
  (h, r3) = r2
  (u, k) = r3
  (ua, ub) = u
  more_b.go(a, b, f, own, ks, js, items, parts, tk, x, p, q, n, w, l, h, ua, ub, k)

def some_first(+n: Nat, +t: +List<Nat>, +s: Bool, +own: +List<Bool>, +i: Nat, +r: +List<Nat>, o: F.Yes(S.on(s, own, i)), h: {J.sift(i <> r, s, own) == L.shifts(n, t) : +List<Nat>}) -> F.Yes(some_left(t)):
  %shift_left(n, t) : F.Yes(_)
  %h : F.Yes(some_left(_))
  %Equal.sym(Bool, S.on(s, own, i), True{}, o) : F.Yes(some_left(J.sift_if(_, i, J.sift(r, s, own))))
  {==}

# Reading a step.
def from_step(+s: Bool, +own: +List<Bool>, +ks: +List<S.Role>, +js: +List<S.Role>, -x: G.Work, -f: Bool -> G.Work, -q: G.Work, st: T.Step(s, own, ks, js, x, f, q), -P: G.Work -> Data,
  k: @+w:Bool -> @+m:Nat -> @+d:+List<Nat> -> @+t:+List<Nat> -> J.Part(s, own, ks, f(w)) -> J.Part(Bool.not(s), own, js, q) -> J.Lists(s, own, f(w), 0n, d, t) -> J.Lists(Bool.not(s), own, q, m, d, t) -> P(J.mix(s, own, f(w), q, d, t))) -> P(x):
  (w, s1) = st
  (m, s2) = s1
  (d, s3) = s2
  (t, s4) = s3
  (e, s5) = s4
  (g, l) = s5
  (gp, gq) = g
  (lp, lq) = l
  +ww = w
  +dd = d
  +tt = t
  %Equal.sym(G.Work, x, J.mix(s, own, f(ww), q, dd, tt), e) : P(_)
  k(ww, m, dd, tt, gp, gq, lp, lq)

# No visit is left.
def stopped(+f: Nat, +own: +List<Bool>, +ks: +List<S.Role>, +js: +List<S.Role>, +items: +List<Maybe<&2, Nat>>, +parts: +List<G.Part>, +tk: B.Tick, +p: G.Work, +q: G.Work, +n: Nat, +m: Nat, -x: G.Work,
  h: T.Halves(True{}, own, ks, js, x, L.ended(n, p), L.ended(m, q), 0n, 0n), k: F.Yes(Bool.not(left_of(p) || left_of(q)) || Nat.is_eq(0n, f))) -> Ran(f, own, ks, js, items, parts, tk, x, p, q):
  (L.Air{Nil{}, n}, (L.Air{Nil{}, m}, (h, (({==}, {==}), k))))

def none_left_both(+own: +List<Bool>, +p: G.Work, +q: G.Work, +n: Nat, +m: Nat, ea: {Nil{} == L.shifts(n, L.todo_of(p)) : +List<Nat>}, eb: {Nil{} == L.shifts(m, L.todo_of(q)) : +List<Nat>}) -> {(left_of(p) || left_of(q)) == False{} : Bool}:
  %shift_left(n, L.todo_of(p)) : {(_ || left_of(q)) == False{} : Bool}
  %shift_left(m, L.todo_of(q)) : {(some_left(L.shifts(n, L.todo_of(p))) || _) == False{} : Bool}
  %ea : {(some_left(_) || some_left(L.shifts(m, L.todo_of(q)))) == False{} : Bool}
  %eb : {some_left(_) == False{} : Bool}
  {==}

def or_eq_true(a: Bool) -> F.Yes(Bool.not(a) || True{}):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def nothing(+f: Nat, +own: +List<Bool>, +ks: +List<S.Role>, +js: +List<S.Role>, +items: +List<Maybe<&2, Nat>>, +parts: +List<G.Part>, +tk: B.Tick, +p: G.Work, +q: G.Work, +d: +List<Nat>, +n: Nat, +m: Nat,
  +gp: J.Part(True{}, own, ks, p), +gq: J.Part(False{}, own, js, q), +lp: J.Lists(True{}, own, p, n, d, Nil{}), +lq: J.Lists(False{}, own, q, m, d, Nil{})) ->
    Ran(f, own, ks, js, items, parts, tk, J.mix(True{}, own, p, q, d, Nil{}), p, q):
  stopped(f, own, ks, js, items, parts, tk, p, q, n, m, J.mix(True{}, own, p, q, d, Nil{}),
    (%J.or_false(Fr.lost_of(p) || Fr.lost_of(q)) : T.Halves(True{}, own, ks, js, G.Work{S.glue(True{}, J.cells_of(p), own, J.cells_of(q)), d, Nil{}, Nat.add(Fr.sold_of(p), Fr.sold_of(q)), Fr.wrong_of(p) || Fr.wrong_of(q), _}, L.ended(n, p), L.ended(m, q), 0n, 0n);
     ends(own, ks, js, p, q, d, Nil{}, n, m, gp, gq, lp, lq)),
    (%Equal.sym(Bool, left_of(p) || left_of(q), False{}, none_left_both(own, p, q, n, m, T.todo_eq(True{}, own, p, n, d, Nil{}, lp), T.todo_eq(False{}, own, q, m, d, Nil{}, lq))) : F.Yes(Bool.not(_) || Nat.is_eq(0n, f)); {==}))

def full_stop(+own: +List<Bool>, +ks: +List<S.Role>, +js: +List<S.Role>, +items: +List<Maybe<&2, Nat>>, +parts: +List<G.Part>, +tk: B.Tick, +p: G.Work, +q: G.Work, +d: +List<Nat>, +i: Nat, +r: +List<Nat>, +n: Nat, +m: Nat,
  +gp: J.Part(True{}, own, ks, p), +gq: J.Part(False{}, own, js, q), +lp: J.Lists(True{}, own, p, n, d, i <> r), +lq: J.Lists(False{}, own, q, m, d, i <> r)) ->
    Ran(0n, own, ks, js, items, parts, tk, X.run(0n, items, parts, tk, J.mix(True{}, own, p, q, d, i <> r)), p, q):
  +x = X.run(0n, items, parts, tk, J.mix(True{}, own, p, q, d, i <> r))
  stopped(0n, own, ks, js, items, parts, tk, p, q, n, m, x,
    (%Equal.sym(Bool, True{}, (Fr.lost_of(p) || Fr.lost_of(q)) || True{}, or_true(Fr.lost_of(p) || Fr.lost_of(q))) : T.Halves(True{}, own, ks, js, G.Work{S.glue(True{}, J.cells_of(p), own, J.cells_of(q)), d, i <> r, Nat.add(Fr.sold_of(p), Fr.sold_of(q)), Fr.wrong_of(p) || Fr.wrong_of(q), _}, L.ended(n, p), L.ended(m, q), 0n, 0n);
     ends(own, ks, js, p, q, d, i <> r, n, m, gp, gq, lp, lq)), or_eq_true(left_of(p) || left_of(q)))

def seen_from(+own: +List<Bool>, +i: Nat, h: F.No(S.on(True{}, own, i))) -> F.Yes(S.on(False{}, own, i)):
  %Equal.sym(Bool, S.on(False{}, own, i), Bool.not(S.on(True{}, own, i)), S.on_not(True{}, own, i)) : F.Yes(_)
  %Equal.sym(Bool, S.on(True{}, own, i), False{}, h) : F.Yes(Bool.not(_))
  {==}

# The first block of the list belongs to one of the parts. k: the rest of the run.
def visit_one(+own: +List<Bool>, +i: Nat, w: Fr.Dec(S.on(True{}, own, i)), +g: Nat, +ks: +List<S.Role>, +js: +List<S.Role>, +items: +List<Maybe<&2, Nat>>, +parts: +List<G.Part>, +outs: +List<+List<Nat>>, +tk: B.Tick, +p: G.Work, +q: G.Work, +d: +List<Nat>, +r: +List<Nat>, +n: Nat, +m: Nat,
  +ca: T.Closed(True{}, own, parts, ks, js, outs), +cb: T.Closed(False{}, own, parts, js, ks, outs), +ln: F.Yes(same_long(ks, js)), +fa: F.Yes(T.fair(items, outs)),
  +gp: J.Part(True{}, own, ks, p), +gq: J.Part(False{}, own, js, q), +lp: J.Lists(True{}, own, p, n, d, i <> r), +lq: J.Lists(False{}, own, q, m, d, i <> r),
  k: @+p1:G.Work -> @+q1:G.Work -> @+d1:+List<Nat> -> @+t1:+List<Nat> -> @+n1:Nat -> @+m1:Nat -> J.Part(True{}, own, ks, p1) -> J.Part(False{}, own, js, q1) -> J.Lists(True{}, own, p1, n1, d1, t1) -> J.Lists(False{}, own, q1, m1, d1, t1) ->
    Ran(g, own, ks, js, items, parts, tk, X.run(g, items, parts, tk, J.mix(True{}, own, p1, q1, d1, t1)), p1, q1)) ->
    Ran(1n+g, own, ks, js, items, parts, tk, X.run(1n+g, items, parts, tk, J.mix(True{}, own, p, q, d, i <> r)), p, q):
  match w:
    case Inl{+o}:
      from_step(True{}, own, ks, js, X.visit(X.item_at(items, i), S.get(S.glue(True{}, J.cells_of(p), own, J.cells_of(q)), i), List.get(&2, G.Part, parts, i), parts, tk, i, J.mix(True{}, own, p, q, d, r)),
        sw => L.turn(sw, items, parts, tk, L.shifts(n, L.todo_of(p)), p), q,
        T.step(items, True{}, own, parts, ks, js, outs, tk, p, q, i, d, r, n, m, ca, fa, o, gp, gq, lp, lq),
        z => Ran(1n+g, own, ks, js, items, parts, tk, X.run(g, items, parts, tk, z), p, q),
        +sw => +m1 => +d1 => +t1 => +g1 => +g2 => +l1 => +l2 =>
          more_a(g, own, ks, js, items, parts, tk, X.run(g, items, parts, tk, J.mix(True{}, own, L.turn(sw, items, parts, tk, L.shifts(n, L.todo_of(p)), p), q, d1, t1)), p, q, n, sw,
            some_first(n, L.todo_of(p), True{}, own, i, r, o, T.todo_eq(True{}, own, p, n, d, i <> r, lp)),
            k(L.turn(sw, items, parts, tk, L.shifts(n, L.todo_of(p)), p), q, d1, t1, 0n, m1, g1, g2, l1, l2)))
    case Inr{e}:
      +o = seen_from(own, i, e)
      %Equal.sym(G.Work, J.mix(True{}, own, p, q, d, i <> r), J.mix(False{}, own, q, p, d, i <> r), mix_flip(True{}, own, ks, js, p, q, d, i <> r, ln, gp, gq)) :
        Ran(1n+g, own, ks, js, items, parts, tk, X.run(1n+g, items, parts, tk, _), p, q)
      from_step(False{}, own, js, ks, X.visit(X.item_at(items, i), S.get(S.glue(False{}, J.cells_of(q), own, J.cells_of(p)), i), List.get(&2, G.Part, parts, i), parts, tk, i, J.mix(False{}, own, q, p, d, r)),
        sw => L.turn(sw, items, parts, tk, L.shifts(m, L.todo_of(q)), q), p,
        T.step(items, False{}, own, parts, js, ks, outs, tk, q, p, i, d, r, m, n, cb, fa, o, gq, gp, lq, lp),
        z => Ran(1n+g, own, ks, js, items, parts, tk, X.run(g, items, parts, tk, z), p, q),
        +sw => +n1 => +d1 => +t1 => +g1 => +g2 => +l1 => +l2 =>
          (%mix_flip(True{}, own, ks, js, p, L.turn(sw, items, parts, tk, L.shifts(m, L.todo_of(q)), q), d1, t1, ln, g2, g1) : Ran(1n+g, own, ks, js, items, parts, tk, X.run(g, items, parts, tk, _), p, q);
          more_b(g, own, ks, js, items, parts, tk, X.run(g, items, parts, tk, J.mix(True{}, own, p, L.turn(sw, items, parts, tk, L.shifts(m, L.todo_of(q)), q), d1, t1)), p, q, m, sw,
            some_first(m, L.todo_of(q), False{}, own, i, r, o, T.todo_eq(False{}, own, q, m, d, i <> r, lq)),
            k(p, L.turn(sw, items, parts, tk, L.shifts(m, L.todo_of(q)), q), d1, t1, n1, 0n, g2, g1, l2, l1))))

def round(f: Nat, +own: +List<Bool>, +ks: +List<S.Role>, +js: +List<S.Role>, +items: +List<Maybe<&2, Nat>>, +parts: +List<G.Part>, +outs: +List<+List<Nat>>, +tk: B.Tick, +p: G.Work, +q: G.Work, +d: +List<Nat>, t: +List<Nat>, +n: Nat, +m: Nat,
  +ca: T.Closed(True{}, own, parts, ks, js, outs), +cb: T.Closed(False{}, own, parts, js, ks, outs), +ln: F.Yes(same_long(ks, js)), +fa: F.Yes(T.fair(items, outs)),
  +gp: J.Part(True{}, own, ks, p), +gq: J.Part(False{}, own, js, q), +lp: J.Lists(True{}, own, p, n, d, t), +lq: J.Lists(False{}, own, q, m, d, t)) ->
    Ran(f, own, ks, js, items, parts, tk, X.run(f, items, parts, tk, J.mix(True{}, own, p, q, d, t)), p, q):
  match f t:
    case 0n Nil{}:
      nothing(0n, own, ks, js, items, parts, tk, p, q, d, n, m, gp, gq, lp, lq)
    case 1n++g Nil{}:
      nothing(1n+g, own, ks, js, items, parts, tk, p, q, d, n, m, gp, gq, lp, lq)
    case 0n Con{+i, +r}:
      full_stop(own, ks, js, items, parts, tk, p, q, d, i, r, n, m, gp, gq, lp, lq)
    case 1n++g Con{+i, +r}:
      visit_one(own, i, Fr.dec(S.on(True{}, own, i)), g, ks, js, items, parts, outs, tk, p, q, d, r, n, m, ca, cb, ln, fa, gp, gq, lp, lq,
        +p1 => +q1 => +d1 => +t1 => +n1 => +m1 => +g1 => +g2 => +l1 => +l2 => round(g, own, ks, js, items, parts, outs, tk, p1, q1, d1, t1, n1, m1, ca, cb, ln, fa, g1, g2, l1, l2))
