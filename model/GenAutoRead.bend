import Base
import ./Arith.bend as A
import ./GenAutoCert.bend as C
import ./GenBlocks.bend as G
import ./AutoSums.bend as Su
import ./GenAutoSpot.bend as Sp
import ./Blocks.bend as B
import ./Law.bend as L
import ./Machine.bend as M
import ./GenMoves.bend as Mo
import ./Timing.bend as T

# Block i of a print and what holds there (good_get), and that gates which turn on the way change nothing (good_flip):
# the laws of AutoSpot for any recipe.

def r_g(e: Sp.Rule) -> U32:
  match e:
    case Sp.Rule{t, mk, short, late, o, gap, vq, vs, m, owed, now, cap}:
      gap

def belt_cell(+c: G.Cell) -> G.Cell:
  G.Belt{Sp.load_of(c), Sp.low_of(c), Sp.nap_of(c)}

# ---- Reading one entry ----

def step_index(+j: Nat, +k: Nat, +i: Nat, e: {Nat.add(1n+j, k) == i : Nat}) -> {Nat.add(j, 1n+k) == i : Nat}:
  Equal.trans(Nat, Nat.add(j, 1n+k), 1n+Nat.add(j, k), i, A.add_succ(j, k), e)

# Block i, its spot x, and what holds there.
def Found(+e: Sp.Rule, +todo: +List<Nat>, +done: +List<Nat>, +i: Nat, +j: Nat, +x: C.Spot, +parts: +List<G.Part>, +cells: +List<G.Cell>, +olds: +List<G.Cell>) -> Data:
  Sigma<&2, &2, G.Part, +p => Sigma<&2, &2, G.Cell, +c => Sigma<&2, &2, G.Cell, +c0 =>
    M.Both(M.Both({List.get(&2, G.Part, parts, j) == Some{p} : Maybe<&2, G.Part>}, M.Both({List.get(&2, G.Cell, cells, j) == Some{c} : Maybe<&2, G.Cell>}, {List.get(&2, G.Cell, olds, j) == Some{c0} : Maybe<&2, G.Cell>})),
      M.Both(Sp.Fit(e, p, x, c, c0), Sp.Queue(i, x, c, todo, done)))>>>

law good_get:
  for parts: +List<G.Part>
  for spots: +List<C.Spot>
  for cells: +List<G.Cell>
  for olds: +List<G.Cell>
  for j: Nat
  for +e: Sp.Rule
  for +todo: +List<Nat>
  for +done: +List<Nat>
  for +k: Nat
  for +i: Nat
  for +x: C.Spot
  for +at: {Nat.add(j, k) == i : Nat}
  for +good: Sp.Good(parts, spots, cells, olds, e, todo, done, k)
  for +get: {List.get(&2, C.Spot, spots, j) == Some{x} : Maybe<&2, C.Spot>}
  Found(e, todo, done, i, j, x, parts, cells, olds)

def good_get(parts, spots, cells, olds, j, e, todo, done, k, i, x, at, good, get):
  match parts spots cells olds j:
    case Con{+p, +ps} Con{+y, +xs} Con{+c, +cs} Con{+c0, +os} 0n:
      %Su.some_is(~C.Spot, y, x, get) : Found(e, todo, done, i, 0n, _, p <> ps, c <> cs, c0 <> os)
      %at : Found(e, todo, done, _, 0n, y, p <> ps, c <> cs, c0 <> os)
      (p, (c, (c0, (({==}, ({==}, {==})), M.fst(M.Both(Sp.Fit(e, p, y, c, c0), Sp.Queue(k, y, c, todo, done)), Sp.Good(ps, xs, cs, os, e, todo, done, 1n+k), good)))))
    case Con{+p, +ps} Con{+y, +xs} Con{+c, +cs} Con{+c0, +os} 1n++m:
      good_get(ps, xs, cs, os, m, e, todo, done, 1n+k, i, x, step_index(m, k, i, at), M.snd(M.Both(Sp.Fit(e, p, y, c, c0), Sp.Queue(k, y, c, todo, done)), Sp.Good(ps, xs, cs, os, e, todo, done, 1n+k), good), get)
    case Nil{} Nil{} Nil{} Nil{} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, Nil{}, Nil{}, Nil{}), Su.none_no(~C.Spot, x, get))
    case Nil{} Nil{} Nil{} Con{+d0, +d1} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, Nil{}, Nil{}, (d0 <> d1)), good)
    case Nil{} Nil{} Con{+c0, +c1} Nil{} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, Nil{}, (c0 <> c1), Nil{}), good)
    case Nil{} Nil{} Con{+c0, +c1} Con{+d0, +d1} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, Nil{}, (c0 <> c1), (d0 <> d1)), good)
    case Nil{} Con{+b0, +b1} Nil{} Nil{} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, Nil{}, Nil{}, Nil{}), good)
    case Nil{} Con{+b0, +b1} Nil{} Con{+d0, +d1} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, Nil{}, Nil{}, (d0 <> d1)), good)
    case Nil{} Con{+b0, +b1} Con{+c0, +c1} Nil{} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, Nil{}, (c0 <> c1), Nil{}), good)
    case Nil{} Con{+b0, +b1} Con{+c0, +c1} Con{+d0, +d1} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, Nil{}, (c0 <> c1), (d0 <> d1)), good)
    case Con{+a0, +a1} Nil{} Nil{} Nil{} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, (a0 <> a1), Nil{}, Nil{}), good)
    case Con{+a0, +a1} Nil{} Nil{} Con{+d0, +d1} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, (a0 <> a1), Nil{}, (d0 <> d1)), good)
    case Con{+a0, +a1} Nil{} Con{+c0, +c1} Nil{} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, (a0 <> a1), (c0 <> c1), Nil{}), good)
    case Con{+a0, +a1} Nil{} Con{+c0, +c1} Con{+d0, +d1} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, (a0 <> a1), (c0 <> c1), (d0 <> d1)), good)
    case Con{+a0, +a1} Con{+b0, +b1} Nil{} Nil{} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, (a0 <> a1), Nil{}, Nil{}), good)
    case Con{+a0, +a1} Con{+b0, +b1} Nil{} Con{+d0, +d1} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, (a0 <> a1), Nil{}, (d0 <> d1)), good)
    case Con{+a0, +a1} Con{+b0, +b1} Con{+c0, +c1} Nil{} +n:
      Empty.absurd(Found(e, todo, done, i, n, x, (a0 <> a1), (c0 <> c1), Nil{}), good)

# ---- Gates may turn ----

def plain_oven(+p: G.Part, +q: G.Part, +e: {p == q : G.Part}, +h: M.Yes(Mo.plain(Some{q}))) -> M.Yes(Mo.plain(Some{p})):
  %Equal.sym(G.Part, p, q, e) : M.Yes(Mo.plain(Some{_}))
  h

def track_plain(p: G.Part, h: M.Yes(Sp.is_track(p))) -> M.Yes(Mo.plain(Some{p})):
  match p:
    case G.Gate{kind, set, near}:
      Empty.absurd(M.Yes(Mo.plain(Some{G.Gate{kind, set, near}})), M.clash(h))
    case G.Track{y0, y1, y2, y3, y4}:
      {==}
    case G.Sink{+goal}:
      {==}
    case G.Oven{y0, y1l, y1, y2, y3}:
      {==}
    case G.Hub{y0}:
      {==}
    case G.Cross{y0}:
      {==}
    case G.Span{y0, y1, y2, y3, y4}:
      {==}
    case G.Lifter{y0, y1k, y1g, y1, y2}:
      {==}
    case G.Stack{y0, y1, y2}:
      {==}
    case G.Fixed{}:
      {==}

def end_plain(p: G.Part, h: M.Yes(Sp.is_end(p))) -> M.Yes(Mo.plain(Some{p})):
  match p:
    case G.Gate{kind, set, near}:
      Empty.absurd(M.Yes(Mo.plain(Some{G.Gate{kind, set, near}})), M.clash(h))
    case G.Track{y0, y1, y2, y3, y4}:
      {==}
    case G.Sink{+goal}:
      {==}
    case G.Oven{y0, y1l, y1, y2, y3}:
      {==}
    case G.Hub{y0}:
      {==}
    case G.Cross{y0}:
      {==}
    case G.Span{y0, y1, y2, y3, y4}:
      {==}
    case G.Lifter{y0, y1k, y1g, y1, y2}:
      {==}
    case G.Stack{y0, y1, y2}:
      {==}
    case G.Fixed{}:
      {==}

def lazy_plain(+p: G.Part, +c: G.Cell, h: Sp.Lazy(p, c)) -> M.Yes(Mo.plain(Some{p})):
  match h:
    case Inl{x}:
      (a, y) = x
      track_plain(p, a)
    case Inr{x}:
      (a, y) = x
      end_plain(p, a)

# A spot that isn't C.Rest is no gate.
def fit_plain(x: C.Spot, +e: Sp.Rule, +p: G.Part, +c: G.Cell, +c0: G.Cell, +l: M.Yes(Sp.live(x)), +h: Sp.Fit(e, p, x, c, c0)) -> M.Yes(Mo.plain(Some{p})):
  match x:
    case C.Make{+fresh, +did, out, g, +coal, +steps, +rest}:
      (a, r) = h
      plain_oven(p, Sp.oven_part(Sp.r_t(e), Sp.r_mk(e), p), a, {==})
    case C.Head{fresh, +item, +quick, +due, k}:
      (n, r) = h
      (q, z) = r
      (a, y) = q
      plain_oven(p, Sp.belt_part(quick, p), a, {==})
    case C.Drain{fresh, +quick, side, +due, s}:
      (n, r) = h
      (q, z) = r
      (a, y) = q
      plain_oven(p, Sp.belt_part(quick, p), a, {==})
    case C.Link{fresh, +item, +i, +odd, +had, +far}:
      (n, r) = h
      (q, z) = r
      (a, y) = q
      plain_oven(p, Sp.span_part(far, p), a, {==})
    case C.Tail{fresh, +item, +i, k, g, from, +side}:
      (n, r) = h
      (q, z) = r
      (a, y) = q
      plain_oven(p, Sp.exit_part(side, p), a, {==})
    case C.Idle{fresh}:
      (n, r) = h
      lazy_plain(p, c, r)
    case C.Rest{}:
      Empty.absurd(M.Yes(Mo.plain(Some{p})), M.clash(l))

# Two cells with the same place in every count.
def Twin(+c: G.Cell, +d: G.Cell) -> Data:
  M.Both({Sp.is_craft(c) == Sp.is_craft(d) : Bool}, {G.cell_asleep(c) == G.cell_asleep(d) : Bool})

def flips_twin(+kind: B.Valve, +set: Maybe<&2, Nat>, +near: B.Four, c: G.Cell, h: Mo.Sound(Some{G.Gate{kind, set, near}}, Some{c})) -> M.Both({Sp.is_craft(c) == False{} : Bool}, {G.cell_asleep(c) == False{} : Bool}):
  match c:
    case G.Flips{e, n, w, s}:
      ({==}, {==})
    case G.Belt{+u0, +u1, +u2}:
      Empty.absurd(M.Both({Sp.is_craft(G.Belt{u0, u1, u2}) == False{} : Bool}, {G.cell_asleep(G.Belt{u0, u1, u2}) == False{} : Bool}), h)
    case G.Craft{+u0, +u1, +u3, +u4}:
      Empty.absurd(M.Both({Sp.is_craft(G.Craft{u0, u1, u3, u4}) == False{} : Bool}, {G.cell_asleep(G.Craft{u0, u1, u3, u4}) == False{} : Bool}), h)
    case G.Held{+u0, +u1, +u2, +u3, +u4}:
      Empty.absurd(M.Both({Sp.is_craft(G.Held{u0, u1, u2, u3, u4}) == False{} : Bool}, {G.cell_asleep(G.Held{u0, u1, u2, u3, u4}) == False{} : Bool}), h)
    case G.Lanes{+u0, +u1, +u2, +u3, +u4}:
      Empty.absurd(M.Both({Sp.is_craft(G.Lanes{u0, u1, u2, u3, u4}) == False{} : Bool}, {G.cell_asleep(G.Lanes{u0, u1, u2, u3, u4}) == False{} : Bool}), h)
    case G.Stock{+u0, +u3, +u4, +u5, +u6, +u7}:
      Empty.absurd(M.Both({Sp.is_craft(G.Stock{u0, u3, u4, u5, u6, u7}) == False{} : Bool}, {G.cell_asleep(G.Stock{u0, u3, u4, u5, u6, u7}) == False{} : Bool}), h)
    case G.Lift{+u0, +u1, +u2}:
      Empty.absurd(M.Both({Sp.is_craft(G.Lift{u0, u1, u2}) == False{} : Bool}, {G.cell_asleep(G.Lift{u0, u1, u2}) == False{} : Bool}), h)
    case G.Tray{+u0, +u1, +u2, +u3, +u4, +u5}:
      Empty.absurd(M.Both({Sp.is_craft(G.Tray{u0, u1, u2, u3, u4, u5}) == False{} : Bool}, {G.cell_asleep(G.Tray{u0, u1, u2, u3, u4, u5}) == False{} : Bool}), h)
    case G.Still{}:
      Empty.absurd(M.Both({Sp.is_craft(G.Still{}) == False{} : Bool}, {G.cell_asleep(G.Still{}) == False{} : Bool}), h)

def twin_of(p: G.Part, +c: G.Cell, +d: G.Cell, +h: Mo.Alike(p, c, d)) -> Twin(c, d):
  match p:
    case G.Gate{+kind, +set, +near}:
      (a, b) = h
      +u = {flips_twin(kind, set, near, c, a) : M.Both({Sp.is_craft(c) == False{} : Bool}, {G.cell_asleep(c) == False{} : Bool})}
      +v = {flips_twin(kind, set, near, d, b) : M.Both({Sp.is_craft(d) == False{} : Bool}, {G.cell_asleep(d) == False{} : Bool})}
      (Equal.trans(Bool, Sp.is_craft(c), False{}, Sp.is_craft(d), M.fst({Sp.is_craft(c) == False{} : Bool}, {G.cell_asleep(c) == False{} : Bool}, u), Equal.sym(Bool, Sp.is_craft(d), False{}, M.fst({Sp.is_craft(d) == False{} : Bool}, {G.cell_asleep(d) == False{} : Bool}, v))),
        Equal.trans(Bool, G.cell_asleep(c), False{}, G.cell_asleep(d), M.snd({Sp.is_craft(c) == False{} : Bool}, {G.cell_asleep(c) == False{} : Bool}, u), Equal.sym(Bool, G.cell_asleep(d), False{}, M.snd({Sp.is_craft(d) == False{} : Bool}, {G.cell_asleep(d) == False{} : Bool}, v))))
    case G.Sink{+goal}:
      %h : Twin(c, _)
      ({==}, {==})
    case G.Track{y0, y1, y2, y3, y4}:
      %h : Twin(c, _)
      ({==}, {==})
    case G.Oven{y0, y1l, y1, y2, y3}:
      %h : Twin(c, _)
      ({==}, {==})
    case G.Hub{y0}:
      %h : Twin(c, _)
      ({==}, {==})
    case G.Cross{y0}:
      %h : Twin(c, _)
      ({==}, {==})
    case G.Span{y0, y1, y2, y3, y4}:
      %h : Twin(c, _)
      ({==}, {==})
    case G.Lifter{y0, y1k, y1g, y1, y2}:
      %h : Twin(c, _)
      ({==}, {==})
    case G.Stack{y0, y1, y2}:
      %h : Twin(c, _)
      ({==}, {==})
    case G.Fixed{}:
      %h : Twin(c, _)
      ({==}, {==})

def queue_twin(+k: Nat, +x: C.Spot, +c: G.Cell, +d: G.Cell, +todo: +List<Nat>, +done: +List<Nat>, +w: Twin(c, d), +h: Sp.Queue(k, x, c, todo, done)) -> Sp.Queue(k, x, d, todo, done):
  (a, b) = h
  (u, v) = b
  +z = {M.snd({Sp.is_craft(c) == Sp.is_craft(d) : Bool}, {G.cell_asleep(c) == G.cell_asleep(d) : Bool}, w) : {G.cell_asleep(c) == G.cell_asleep(d) : Bool}}
  (a, ((%z : {L.count(done, k) == M.ones(Sp.live(x) && (Bool.not(Sp.fresh_of(x)) && Bool.not(_))) : Nat}
      u), (%z : M.No(Sp.fresh_of(x) && _)
      v)))

def rest_twin(+e: Sp.Rule, +p: G.Part, +c: G.Cell, +d: G.Cell, +c0: G.Cell, +w: Twin(c, d), +h: Sp.Fit(e, p, C.Rest{}, c, c0)) -> Sp.Fit(e, p, C.Rest{}, d, c0):
  (y, z) = w
  (a, b) = h
  (u, v) = b
  (a, ((%y : M.No(_)
      u), (%z : M.No(_)
      v)))

def fit_same(+e: Sp.Rule, +p: G.Part, +x: C.Spot, +c: G.Cell, +d: G.Cell, +c0: G.Cell, +l: M.Yes(Sp.live(x)), +a: Mo.Alike(p, c, d), +h: Sp.Fit(e, p, x, c, c0)) -> Sp.Fit(e, p, x, d, c0):
  %Su.some_is(~G.Cell, c, d, Mo.alike_same(p, c, d, a, fit_plain(x, e, p, c, c0, l, h))) : Sp.Fit(e, p, x, _, c0)
  h

def fit_flip(x: C.Spot, +e: Sp.Rule, +p: G.Part, +c: G.Cell, +d: G.Cell, +c0: G.Cell, +a: Mo.Alike(p, c, d), +h: Sp.Fit(e, p, x, c, c0)) -> Sp.Fit(e, p, x, d, c0):
  match x:
    case C.Make{+fresh, +did, +out, +g, +coal, +steps, +rest}:
      fit_same(e, p, C.Make{fresh, did, out, g, coal, steps, rest}, c, d, c0, {==}, a, h)
    case C.Head{+fresh, +item, +quick, +due, +k}:
      fit_same(e, p, C.Head{fresh, item, quick, due, k}, c, d, c0, {==}, a, h)
    case C.Drain{+fresh, +quick, +side, +due, +s}:
      fit_same(e, p, C.Drain{fresh, quick, side, due, s}, c, d, c0, {==}, a, h)
    case C.Link{+fresh, +item, +n, +odd, +had, +far}:
      fit_same(e, p, C.Link{fresh, item, n, odd, had, far}, c, d, c0, {==}, a, h)
    case C.Tail{+fresh, +item, +n, +r, +k, +from, +froms}:
      fit_same(e, p, C.Tail{fresh, item, n, r, k, from, froms}, c, d, c0, {==}, a, h)
    case C.Idle{+fresh}:
      fit_same(e, p, C.Idle{fresh}, c, d, c0, {==}, a, h)
    case C.Rest{}:
      rest_twin(e, p, c, d, c0, twin_of(p, c, d, a), h)

law good_flip:
  for parts: +List<G.Part>
  for spots: +List<C.Spot>
  for cells: +List<G.Cell>
  for olds: +List<G.Cell>
  for news: +List<G.Cell>
  for +e: Sp.Rule
  for +todo: +List<Nat>
  for +done: +List<Nat>
  for +k: Nat
  for +good: Sp.Good(parts, spots, cells, olds, e, todo, done, k)
  for +fl: Mo.Flipped(parts, cells, news)
  Sp.Good(parts, spots, news, olds, e, todo, done, k)

def good_flip(parts, spots, cells, olds, news, e, todo, done, k, good, fl):
  match parts spots cells olds news:
    case Nil{} Nil{} Nil{} Nil{} Nil{}:
      Unit{}
    case Nil{} Nil{} Nil{} Nil{} Con{+d, +ds}:
      Empty.absurd(Sp.Good(Nil{}, Nil{}, d <> ds, Nil{}, e, todo, done, k), A.false_true(Equal.cong(+List<G.Cell>, Bool, z => List.is_empty(&2, G.Cell, z), d <> ds, Nil{}, Equal.sym(+List<G.Cell>, Nil{}, d <> ds, fl))))
    case Con{+p, +ps} Con{+x, +xs} Con{+c, +cs} Con{+c0, +os} Nil{}:
      Empty.absurd(Sp.Good(p <> ps, x <> xs, Nil{}, c0 <> os, e, todo, done, k), fl)
    case Con{+p, +ps} Con{+x, +xs} Con{+c, +cs} Con{+c0, +os} Con{+d, +ds}:
      (h, r) = good
      (f, q) = h
      (+a, more) = fl
      ((fit_flip(x, e, p, c, d, c0, a, f), queue_twin(k, x, c, d, todo, done, twin_of(p, c, d, a), q)), good_flip(ps, xs, cs, os, ds, e, todo, done, 1n+k, r, more))
    case Nil{} Nil{} Nil{} Con{+d0, +d1} +n:
      Empty.absurd(Sp.Good(Nil{}, Nil{}, n, (d0 <> d1), e, todo, done, k), good)
    case Nil{} Nil{} Con{+c0, +c1} Nil{} +n:
      Empty.absurd(Sp.Good(Nil{}, Nil{}, n, Nil{}, e, todo, done, k), good)
    case Nil{} Nil{} Con{+c0, +c1} Con{+d0, +d1} +n:
      Empty.absurd(Sp.Good(Nil{}, Nil{}, n, (d0 <> d1), e, todo, done, k), good)
    case Nil{} Con{+b0, +b1} Nil{} Nil{} +n:
      Empty.absurd(Sp.Good(Nil{}, (b0 <> b1), n, Nil{}, e, todo, done, k), good)
    case Nil{} Con{+b0, +b1} Nil{} Con{+d0, +d1} +n:
      Empty.absurd(Sp.Good(Nil{}, (b0 <> b1), n, (d0 <> d1), e, todo, done, k), good)
    case Nil{} Con{+b0, +b1} Con{+c0, +c1} Nil{} +n:
      Empty.absurd(Sp.Good(Nil{}, (b0 <> b1), n, Nil{}, e, todo, done, k), good)
    case Nil{} Con{+b0, +b1} Con{+c0, +c1} Con{+d0, +d1} +n:
      Empty.absurd(Sp.Good(Nil{}, (b0 <> b1), n, (d0 <> d1), e, todo, done, k), good)
    case Con{+a0, +a1} Nil{} Nil{} Nil{} +n:
      Empty.absurd(Sp.Good((a0 <> a1), Nil{}, n, Nil{}, e, todo, done, k), good)
    case Con{+a0, +a1} Nil{} Nil{} Con{+d0, +d1} +n:
      Empty.absurd(Sp.Good((a0 <> a1), Nil{}, n, (d0 <> d1), e, todo, done, k), good)
    case Con{+a0, +a1} Nil{} Con{+c0, +c1} Nil{} +n:
      Empty.absurd(Sp.Good((a0 <> a1), Nil{}, n, Nil{}, e, todo, done, k), good)
    case Con{+a0, +a1} Nil{} Con{+c0, +c1} Con{+d0, +d1} +n:
      Empty.absurd(Sp.Good((a0 <> a1), Nil{}, n, (d0 <> d1), e, todo, done, k), good)
    case Con{+a0, +a1} Con{+b0, +b1} Nil{} Nil{} +n:
      Empty.absurd(Sp.Good((a0 <> a1), (b0 <> b1), n, Nil{}, e, todo, done, k), good)
    case Con{+a0, +a1} Con{+b0, +b1} Nil{} Con{+d0, +d1} +n:
      Empty.absurd(Sp.Good((a0 <> a1), (b0 <> b1), n, (d0 <> d1), e, todo, done, k), good)
    case Con{+a0, +a1} Con{+b0, +b1} Con{+c0, +c1} Nil{} +n:
      Empty.absurd(Sp.Good((a0 <> a1), (b0 <> b1), n, Nil{}, e, todo, done, k), good)

