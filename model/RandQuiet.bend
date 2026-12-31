import Base
import ./AnySupply.bend as S
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./Machine.bend as M
import ./Ports.bend as P
import ./RandBlocks.bend as X
import ./RandCycle.bend as C
import ./RandLaw.bend as L

# In most ticks no craft ends, and then the draw means nothing. tick here runs a print with
# draws of its own choice and says whether a draw was used. If none was, the print does the same
# for every draw (quiet). So the kernel only has to work out runs without unknowns, which is
# fast; on a term with unknowns in it, it does the same work again and again.

# ---- A visit that uses no draw ----

def ends_not(ready: Bool, progress: U32, gain: U32, full: U32) -> Bool:
  match ready:
    case True{}:
      U32.is_lt(M.rounded((progress + gain : U32)), full)
    case False{}:
      True{}

def still_oven(p: G.Part, c: G.Cell, t: B.Tick) -> Bool:
  match p:
    case G.Oven{powered, late, gain, full, near}:
      match c:
        case G.Craft{+k, +held, progress, turn}:
          ends_not((powered && ((Bool.not(late) || B.warm_of(t)) && Nat.is_lt(X.wares(held, G.needs_of(k)), G.cap_of(k)))) &&
            G.affords(held, G.needs_of(k)), progress, gain, full)
        case o:
          True{}
    case o:
      True{}

def still(item: Maybe<&2, Nat>, part: Maybe<&2, G.Part>, cell: Maybe<&2, G.Cell>, t: B.Tick) -> Bool:
  match item part cell:
    case Some{i} Some{p} Some{c}:
      still_oven(p, c, t)
    case _ _ _:
      True{}

def cook_same(ready: Bool, +a: Nat, +b: Nat, +k: G.Maker, +held: +List<Nat>, +progress: U32, +turn: Nat, +gain: U32, +full: U32,
  +parts: +List<G.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: G.Work, +h: M.Yes(ends_not(ready, progress, gain, full))) ->
    {X.cook(ready, b, k, held, progress, turn, gain, full, parts, t, me, near, w) == X.cook(ready, a, k, held, progress, turn, gain, full, parts, t, me, near, w) : G.Moved}:
  match ready:
    case True{}:
      +p = M.rounded((progress + gain : U32))
      %Equal.sym(Bool, U32.is_lt(p, full), True{}, h) :
        {X.heat(_, b, k, held, p, full, turn, parts, t, me, near, w) == X.heat(_, a, k, held, p, full, turn, parts, t, me, near, w) : G.Moved}
      {==}
    case False{}:
      {==}

# Both items or neither.
def Alike(a: Maybe<&2, Nat>, b: Maybe<&2, Nat>) -> Data:
  match a b:
    case None{} None{}:
      Unit
    case Some{x} Some{y}:
      Unit
    case _ _:
      Empty

def oven_same(p: G.Part, c: G.Cell, +a: Nat, +b: Nat, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +w: G.Work, +h: M.Yes(still_oven(p, c, t))) ->
    {X.update(Some{b}, Some{p}, c, parts, t, i, w) == X.update(Some{a}, Some{p}, c, parts, t, i, w) : G.Moved}:
  match p:
    case G.Oven{+powered, +late, +gain, +full, +near}:
      match c:
        case G.Craft{+k, +held, +progress, +turn}:
          +ready = (powered && ((Bool.not(late) || B.warm_of(t)) && Nat.is_lt(X.wares(held, G.needs_of(k)), G.cap_of(k)))) && G.affords(held, G.needs_of(k))
          %cook_same(ready, a, b, k, held, progress, turn, gain, full, parts, t, i, near, w, h) :
            {X.dump(B.fire_of(t), parts, t, i, near, X.cook(ready, b, k, held, progress, turn, gain, full, parts, t, i, near, w)) == X.dump(B.fire_of(t), parts, t, i, near, _) : G.Moved}
          {==}
        case G.Belt{l, lo, nap}:
          {==}
        case G.Held{it, from, gate, age, ts}:
          {==}
        case G.Lanes{s, e, n, u, v}:
          {==}
        case G.Stock{h2, take, tn, bu, co, had}:
          {==}
        case G.Flips{e, n, u, v}:
          {==}
        case G.Lift{ti, la, ps}:
          {==}
        case G.Tray{la, co, fu, cl, wa, tn}:
          {==}
        case G.Still{}:
          {==}
    case G.Track{s, ar, ro, fr, al}:
      {==}
    case G.Hub{n}:
      {==}
    case G.Cross{n}:
      {==}
    case G.Span{ph, po, to, op, n}:
      {==}
    case G.Gate{kd, it, n}:
      {==}
    case G.Lifter{it, ks, gr, un, fu}:
      {==}
    case G.Stack{dk, fr, n}:
      {==}
    case G.Sink{g}:
      {==}
    case G.Fixed{}:
      {==}

def visit_same(a: Maybe<&2, Nat>, b: Maybe<&2, Nat>, like: Alike(a, b), cell: Maybe<&2, G.Cell>, part: Maybe<&2, G.Part>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, w: G.Work,
  +h: M.Yes(still(a, part, cell, t))) -> {X.visit(b, cell, part, parts, t, i, w) == X.visit(a, cell, part, parts, t, i, w) : G.Work}:
  match a b:
    case None{} None{}:
      {==}
    case None{} Some{y}:
      Empty.absurd({X.visit(Some{y}, cell, part, parts, t, i, w) == X.visit(None{}, cell, part, parts, t, i, w) : G.Work}, like)
    case Some{x} None{}:
      Empty.absurd({X.visit(None{}, cell, part, parts, t, i, w) == X.visit(Some{x}, cell, part, parts, t, i, w) : G.Work}, like)
    case Some{+x} Some{+y}:
      match cell part:
        case None{} part:
          match w:
            case G.Work{cells, done, todo, sold, wrong, lost}:
              {==}
        case Some{c} None{}:
          {==}
        case Some{+c} Some{+p}:
          +v = w
          %oven_same(p, c, x, y, parts, t, i, v, h) : {G.settle(i, X.update(Some{y}, Some{p}, c, parts, t, i, v)) == G.settle(i, _) : G.Work}
          {==}

def AllAlike(as: +List<Maybe<&2, Nat>>, bs: +List<Maybe<&2, Nat>>) -> Data:
  match as bs:
    case Nil{} Nil{}:
      Unit
    case Con{a, r} Con{b, s}:
      M.Both(Alike(a, b), AllAlike(r, s))
    case _ _:
      Empty

def alike_at(as: +List<Maybe<&2, Nat>>, bs: +List<Maybe<&2, Nat>>, i: Nat, h: AllAlike(as, bs)) -> Alike(X.item_at(as, i), X.item_at(bs, i)):
  match as bs i:
    case Nil{} Nil{} i:
      Unit{}
    case Nil{} Con{b, s} i:
      Empty.absurd(Alike(X.item_at(Nil{}, i), X.item_at(b <> s, i)), h)
    case Con{a, r} Nil{} i:
      Empty.absurd(Alike(X.item_at(a <> r, i), X.item_at(Nil{}, i)), h)
    case Con{a, r} Con{b, s} 0n:
      (x, y) = h
      x
    case Con{a, r} Con{b, s} 1n+i:
      (x, y) = h
      alike_at(r, s, i, y)

def dealt_alike(ds: +List<+List<Nat>>, +ps: +List<Nat>, +qs: +List<Nat>) -> AllAlike(X.dealt(ds, ps), X.dealt(ds, qs)):
  match ds:
    case Nil{}:
      Unit{}
    case Con{Nil{}, +r}:
      (Unit{}, dealt_alike(r, P.tail0(ps), P.tail0(qs)))
    case Con{Con{x, o}, +r}:
      (Unit{}, dealt_alike(r, P.tail0(ps), P.tail0(qs)))

# ---- A tick ----

type Ran is Data:
  Ran{work: G.Work, calm: Bool}

def work_in(r: Ran) -> G.Work:
  match r:
    case Ran{w, c}:
      w

def calm_in(r: Ran) -> Bool:
  match r:
    case Ran{w, c}:
      c

# RandBlocks.run, and whether no draw was used.
def run(fuel: Nat, +items: +List<Maybe<&2, Nat>>, +parts: +List<G.Part>, +t: B.Tick, w: G.Work, calm: Bool) -> Ran:
  match fuel:
    case 0n:
      match w:
        case G.Work{cells, done, Nil{}, sold, wrong, lost}:
          Ran{G.Work{cells, done, Nil{}, sold, wrong, lost}, calm}
        case G.Work{cells, done, todo, sold, wrong, lost}:
          Ran{G.Work{cells, done, todo, sold, wrong, True{}}, calm}
    case 1n+f:
      match w:
        case G.Work{cells, done, Nil{}, sold, wrong, lost}:
          Ran{G.Work{cells, done, Nil{}, sold, wrong, lost}, calm}
        case G.Work{+cells, done, Con{+i, rest}, sold, wrong, lost}:
          run(f, items, parts, t, X.visit(X.item_at(items, i), List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i,
            G.Work{cells, done, rest, sold, wrong, lost}), calm && still(X.item_at(items, i), List.get(&2, G.Part, parts, i), List.get(&2, G.Cell, cells, i), t))

def run_calm(fuel: Nat, +items: +List<Maybe<&2, Nat>>, +parts: +List<G.Part>, +t: B.Tick, w: G.Work, +calm: Bool, h: M.Yes(calm_in(run(fuel, items, parts, t, w, calm)))) -> M.Yes(calm):
  match fuel:
    case 0n:
      match w:
        case G.Work{cells, done, Nil{}, sold, wrong, lost}:
          h
        case G.Work{cells, done, Con{i, rest}, sold, wrong, lost}:
          h
    case 1n++f:
      match w:
        case G.Work{cells, done, Nil{}, sold, wrong, lost}:
          h
        case G.Work{+cells, done, Con{+i, rest}, sold, wrong, lost}:
          +s = still(X.item_at(items, i), List.get(&2, G.Part, parts, i), List.get(&2, G.Cell, cells, i), t)
          M.left(calm, s, run_calm(f, items, parts, t, X.visit(X.item_at(items, i), List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i,
            G.Work{cells, done, rest, sold, wrong, lost}), calm && s, h))

def run_same(fuel: Nat, +a: +List<Maybe<&2, Nat>>, +b: +List<Maybe<&2, Nat>>, +like: AllAlike(a, b), +parts: +List<G.Part>, +t: B.Tick, w: G.Work, +calm: Bool,
  +h: M.Yes(calm_in(run(fuel, a, parts, t, w, calm)))) -> {X.run(fuel, b, parts, t, w) == work_in(run(fuel, a, parts, t, w, calm)) : G.Work}:
  match fuel:
    case 0n:
      match w:
        case G.Work{cells, done, Nil{}, sold, wrong, lost}:
          {==}
        case G.Work{cells, done, Con{i, rest}, sold, wrong, lost}:
          {==}
    case 1n++f:
      match w:
        case G.Work{cells, done, Nil{}, sold, wrong, lost}:
          {==}
        case G.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
          +s = still(X.item_at(a, i), List.get(&2, G.Part, parts, i), List.get(&2, G.Cell, cells, i), t)
          +v = {G.Work{cells, done, rest, sold, wrong, lost} : G.Work}
          +u = X.visit(X.item_at(a, i), List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, v)
          +ok = {M.right(calm, s, run_calm(f, a, parts, t, u, calm && s, h)) : M.Yes(s)}
          %Equal.sym(G.Work, X.visit(X.item_at(b, i), List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, v), u,
            visit_same(X.item_at(a, i), X.item_at(b, i), alike_at(a, b, i, like), List.get(&2, G.Cell, cells, i), List.get(&2, G.Part, parts, i), parts, t, i, v, ok)) :
            {X.run(f, b, parts, t, _) == work_in(run(f, a, parts, t, u, calm && s)) : G.Work}
          run_same(f, a, b, like, parts, t, u, calm && s, h)

type Tick is Data:
  Tick{live: X.Live, calm: Bool}

def live_in(k: Tick) -> X.Live:
  match k:
    case Tick{x, c}:
      x

def calm_of(k: Tick) -> Bool:
  match k:
    case Tick{x, c}:
      c

def pack(r: Ran, levels: +List<Nat>, ds: +List<+List<Nat>>, m: G.Plant, now: Nat, fault: Bool) -> Tick:
  match r:
    case Ran{w, c}:
      Tick{X.close(G.Pour{levels, w}, ds, m, now, fault), c}

def ran(+items: +List<Maybe<&2, Nat>>, +parts: +List<G.Part>, +t: B.Tick, p: G.Pour, ds: +List<+List<Nat>>, m: G.Plant, now: Nat, fault: Bool) -> Tick:
  match p:
    case G.Pour{levels, w}:
      pack(run(Nat.mul(4n, List.length(&2, G.Part, parts)), items, parts, t, w, True{}), levels, ds, m, now, fault)

# RandBlocks.turn, and whether no draw was used.
def tick(+items: +List<Maybe<&2, Nat>>, x: X.Live) -> Tick:
  match x:
    case X.Live{ds, G.Plant{+parts, +feeds, +gauge}, s, old}:
      match s:
        case G.State{cells, order, +levels, clock, warm, fault}:
          +now = B.later(clock)
          +t = B.tick_of(now, warm)
          ran(items, parts, t, G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}}), ds, G.Plant{parts, feeds, gauge}, now, fault)

def pack_live(r: Ran, levels: +List<Nat>, ds: +List<+List<Nat>>, m: G.Plant, now: Nat, fault: Bool) ->
    {live_in(pack(r, levels, ds, m, now, fault)) == X.close(G.Pour{levels, work_in(r)}, ds, m, now, fault) : X.Live}:
  match r:
    case Ran{w, c}:
      {==}

def pack_calm(r: Ran, levels: +List<Nat>, ds: +List<+List<Nat>>, m: G.Plant, now: Nat, fault: Bool) ->
    {calm_of(pack(r, levels, ds, m, now, fault)) == calm_in(r) : Bool}:
  match r:
    case Ran{w, c}:
      {==}

def ran_same(p: G.Pour, +a: +List<Maybe<&2, Nat>>, +b: +List<Maybe<&2, Nat>>, +like: AllAlike(a, b), +parts: +List<G.Part>, +t: B.Tick, +ds: +List<+List<Nat>>, +m: G.Plant, +now: Nat, +fault: Bool,
  h: M.Yes(calm_of(ran(a, parts, t, p, ds, m, now, fault)))) -> {X.close(X.ran(b, parts, t, p), ds, m, now, fault) == live_in(ran(a, parts, t, p, ds, m, now, fault)) : X.Live}:
  match p:
    case G.Pour{+levels, +w}:
      +f = Nat.mul(4n, List.length(&2, G.Part, parts))
      +r = run(f, a, parts, t, w, True{})
      +ok = {(%pack_calm(r, levels, ds, m, now, fault) : M.Yes(_); h) : M.Yes(calm_in(r))}
      %Equal.sym(X.Live, live_in(pack(r, levels, ds, m, now, fault)), X.close(G.Pour{levels, work_in(r)}, ds, m, now, fault), pack_live(r, levels, ds, m, now, fault)) :
        {X.close(G.Pour{levels, X.run(f, b, parts, t, w)}, ds, m, now, fault) == _ : X.Live}
      %run_same(f, a, b, like, parts, t, w, True{}, ok) :
        {X.close(G.Pour{levels, X.run(f, b, parts, t, w)}, ds, m, now, fault) == X.close(G.Pour{levels, _}, ds, m, now, fault) : X.Live}
      {==}

def tick_same(+a: +List<Maybe<&2, Nat>>, +b: +List<Maybe<&2, Nat>>, +like: AllAlike(a, b), x: X.Live, h: M.Yes(calm_of(tick(a, x)))) -> {X.turn(b, x) == live_in(tick(a, x)) : X.Live}:
  match x:
    case X.Live{+ds, G.Plant{+parts, +feeds, +gauge}, G.State{cells, order, +levels, +clock, +warm, +fault}, old}:
      +now = B.later(clock)
      +t = B.tick_of(now, warm)
      ran_same(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}}), a, b, like, parts, t, ds, G.Plant{parts, feeds, gauge}, now, fault, h)

# ---- The tally of a tick ----

# No craft of a maker that draws ended.
def no_end(items: +List<Maybe<&2, Nat>>, xs: +List<G.Cell>, ys: +List<G.Cell>) -> Bool:
  match items xs ys:
    case Con{Some{i}, r} Con{G.Craft{k, h, p, t}, s} Con{G.Craft{k2, h2, q, t2}, u}:
      Bool.not(U32.is_lt(q, p)) && no_end(r, s, u)
    case Con{i, r} Con{x, s} Con{y, u}:
      no_end(r, s, u)
    case _ _ _:
      True{}

def not_false(b: Bool, h: M.Yes(Bool.not(b))) -> {b == False{} : Bool}:
  match b:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, A.false_true(h))
    case False{}:
      {==}

def busy_same(a: +List<Maybe<&2, Nat>>, b: +List<Maybe<&2, Nat>>, xs: +List<G.Cell>, ys: +List<G.Cell>, like: AllAlike(a, b)) -> {L.busy(b, xs, ys) == L.busy(a, xs, ys) : Nat}:
  match a b xs ys:
    case Nil{} Nil{} xs ys:
      {==}
    case Nil{} Con{j, s} xs ys:
      Empty.absurd({L.busy((j <> s), xs, ys) == L.busy(Nil{}, xs, ys) : Nat}, like)
    case Con{i, r} Nil{} xs ys:
      Empty.absurd({L.busy(Nil{}, xs, ys) == L.busy((i <> r), xs, ys) : Nat}, like)
    case Con{None{}, r} Con{Some{j}, s} xs ys:
      (no, m) = like
      Empty.absurd({L.busy((Some{j} <> s), xs, ys) == L.busy((None{} <> r), xs, ys) : Nat}, no)
    case Con{Some{i}, r} Con{None{}, s} xs ys:
      (no, m) = like
      Empty.absurd({L.busy((None{} <> s), xs, ys) == L.busy((Some{i} <> r), xs, ys) : Nat}, no)
    case Con{None{}, r} Con{None{}, s} Nil{} ys:
      {==}
    case Con{None{}, r} Con{None{}, s} Con{x, u} Nil{}:
      {==}
    case Con{Some{i}, r} Con{Some{j}, s} Nil{} ys:
      {==}
    case Con{Some{i}, r} Con{Some{j}, s} Con{x, u} Nil{}:
      {==}
    case Con{None{}, r} Con{None{}, s} Con{x, u} Con{y, v}:
      (no, m) = like
      busy_same(r, s, u, v, m)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Belt{l, lo, nap}, u} Con{y, v}:
      (no, m) = like
      busy_same(r, s, u, v, m)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Held{it, fm, ga, ag, ts}, u} Con{y, v}:
      (no, m) = like
      busy_same(r, s, u, v, m)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Lanes{s1, e1, n1, u1, v1}, u} Con{y, v}:
      (no, m) = like
      busy_same(r, s, u, v, m)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Stock{h2, tk, tn, bu, co, had}, u} Con{y, v}:
      (no, m) = like
      busy_same(r, s, u, v, m)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Flips{e1, n1, u1, v1}, u} Con{y, v}:
      (no, m) = like
      busy_same(r, s, u, v, m)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Lift{ti, la, ps}, u} Con{y, v}:
      (no, m) = like
      busy_same(r, s, u, v, m)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Tray{la, co, fu, cl, wa, tn}, u} Con{y, v}:
      (no, m) = like
      busy_same(r, s, u, v, m)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Still{}, u} Con{y, v}:
      (no, m) = like
      busy_same(r, s, u, v, m)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Craft{k, hh, p, t}, u} Con{G.Belt{lb, lob, napb}, v}:
      (no, m) = like
      busy_same(r, s, u, v, m)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Craft{k, hh, p, t}, u} Con{G.Held{itb, fmb, gab, agb, tsb}, v}:
      (no, m) = like
      busy_same(r, s, u, v, m)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Craft{k, hh, p, t}, u} Con{G.Lanes{s1b, e1b, n1b, u1b, v1b}, v}:
      (no, m) = like
      busy_same(r, s, u, v, m)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Craft{k, hh, p, t}, u} Con{G.Stock{h2b, tkb, tnb, bub, cob, hadb}, v}:
      (no, m) = like
      busy_same(r, s, u, v, m)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Craft{k, hh, p, t}, u} Con{G.Flips{e1b, n1b, u1b, v1b}, v}:
      (no, m) = like
      busy_same(r, s, u, v, m)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Craft{k, hh, p, t}, u} Con{G.Lift{tib, lab, psb}, v}:
      (no, m) = like
      busy_same(r, s, u, v, m)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Craft{k, hh, p, t}, u} Con{G.Tray{lab, cob, fub, clb, wab, tnb}, v}:
      (no, m) = like
      busy_same(r, s, u, v, m)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Craft{k, hh, p, t}, u} Con{G.Still{}, v}:
      (no, m) = like
      busy_same(r, s, u, v, m)
    case Con{Some{i}, +r} Con{Some{j}, +s} Con{G.Craft{k, hh, +p, t}, +u} Con{G.Craft{k2, h2, +q, t2}, +v}:
      (no, m) = like
      %busy_same(r, s, u, v, m) : {Nat.add(M.ones(Bool.not(U32.is_eq(p, q))), L.busy(s, u, v)) == Nat.add(M.ones(Bool.not(U32.is_eq(p, q))), _) : Nat}
      {==}

def ended_same(a: +List<Maybe<&2, Nat>>, b: +List<Maybe<&2, Nat>>, xs: +List<G.Cell>, ys: +List<G.Cell>, like: AllAlike(a, b), h: M.Yes(no_end(a, xs, ys))) -> {L.ended(b, xs, ys) == L.ended(a, xs, ys) : +List<Nat>}:
  match a b xs ys:
    case Nil{} Nil{} xs ys:
      {==}
    case Nil{} Con{j, s} xs ys:
      Empty.absurd({L.ended((j <> s), xs, ys) == L.ended(Nil{}, xs, ys) : +List<Nat>}, like)
    case Con{i, r} Nil{} xs ys:
      Empty.absurd({L.ended(Nil{}, xs, ys) == L.ended((i <> r), xs, ys) : +List<Nat>}, like)
    case Con{None{}, r} Con{Some{j}, s} xs ys:
      (no, m) = like
      Empty.absurd({L.ended((Some{j} <> s), xs, ys) == L.ended((None{} <> r), xs, ys) : +List<Nat>}, no)
    case Con{Some{i}, r} Con{None{}, s} xs ys:
      (no, m) = like
      Empty.absurd({L.ended((None{} <> s), xs, ys) == L.ended((Some{i} <> r), xs, ys) : +List<Nat>}, no)
    case Con{None{}, r} Con{None{}, s} Nil{} ys:
      {==}
    case Con{None{}, r} Con{None{}, s} Con{x, u} Nil{}:
      {==}
    case Con{Some{i}, r} Con{Some{j}, s} Nil{} ys:
      {==}
    case Con{Some{i}, r} Con{Some{j}, s} Con{x, u} Nil{}:
      {==}
    case Con{None{}, r} Con{None{}, s} Con{x, u} Con{y, v}:
      (no, m) = like
      ended_same(r, s, u, v, m, h)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Belt{l, lo, nap}, u} Con{y, v}:
      (no, m) = like
      ended_same(r, s, u, v, m, h)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Held{it, fm, ga, ag, ts}, u} Con{y, v}:
      (no, m) = like
      ended_same(r, s, u, v, m, h)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Lanes{s1, e1, n1, u1, v1}, u} Con{y, v}:
      (no, m) = like
      ended_same(r, s, u, v, m, h)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Stock{h2, tk, tn, bu, co, had}, u} Con{y, v}:
      (no, m) = like
      ended_same(r, s, u, v, m, h)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Flips{e1, n1, u1, v1}, u} Con{y, v}:
      (no, m) = like
      ended_same(r, s, u, v, m, h)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Lift{ti, la, ps}, u} Con{y, v}:
      (no, m) = like
      ended_same(r, s, u, v, m, h)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Tray{la, co, fu, cl, wa, tn}, u} Con{y, v}:
      (no, m) = like
      ended_same(r, s, u, v, m, h)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Still{}, u} Con{y, v}:
      (no, m) = like
      ended_same(r, s, u, v, m, h)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Craft{k, hh, p, t}, u} Con{G.Belt{lb, lob, napb}, v}:
      (no, m) = like
      ended_same(r, s, u, v, m, h)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Craft{k, hh, p, t}, u} Con{G.Held{itb, fmb, gab, agb, tsb}, v}:
      (no, m) = like
      ended_same(r, s, u, v, m, h)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Craft{k, hh, p, t}, u} Con{G.Lanes{s1b, e1b, n1b, u1b, v1b}, v}:
      (no, m) = like
      ended_same(r, s, u, v, m, h)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Craft{k, hh, p, t}, u} Con{G.Stock{h2b, tkb, tnb, bub, cob, hadb}, v}:
      (no, m) = like
      ended_same(r, s, u, v, m, h)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Craft{k, hh, p, t}, u} Con{G.Flips{e1b, n1b, u1b, v1b}, v}:
      (no, m) = like
      ended_same(r, s, u, v, m, h)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Craft{k, hh, p, t}, u} Con{G.Lift{tib, lab, psb}, v}:
      (no, m) = like
      ended_same(r, s, u, v, m, h)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Craft{k, hh, p, t}, u} Con{G.Tray{lab, cob, fub, clb, wab, tnb}, v}:
      (no, m) = like
      ended_same(r, s, u, v, m, h)
    case Con{Some{i}, r} Con{Some{j}, s} Con{G.Craft{k, hh, p, t}, u} Con{G.Still{}, v}:
      (no, m) = like
      ended_same(r, s, u, v, m, h)
    case Con{Some{+i}, +r} Con{Some{+j}, +s} Con{G.Craft{k, hh, +p, t}, +u} Con{G.Craft{k2, h2, +q, t2}, +v}:
      (no, m) = like
      +g = h
      %Equal.sym(Bool, U32.is_lt(q, p), False{}, not_false(U32.is_lt(q, p), M.left(Bool.not(U32.is_lt(q, p)), no_end(r, u, v), g))) :
        {L.made_if(_, j, L.ended(s, u, v)) == L.made_if(_, i, L.ended(r, u, v)) : +List<Nat>}
      ended_same(r, s, u, v, m, M.right(Bool.not(U32.is_lt(q, p)), no_end(r, u, v), g))

def tallied_same(+a: +List<Maybe<&2, Nat>>, +b: +List<Maybe<&2, Nat>>, +like: AllAlike(a, b), +xs: +List<G.Cell>, y: X.Live, +ss: +List<L.Sort>, +h: M.Yes(no_end(a, xs, L.cells_of(y)))) ->
    {L.tallied(b, xs, y, ss) == L.tallied(a, xs, y, ss) : L.Tally}:
  match y:
    case X.Live{ds, m, G.State{+ys, o, l, c, w, +fault}, +got}:
      %busy_same(a, b, xs, ys, like) : {L.tallied(b, xs, X.Live{ds, m, G.State{ys, o, l, c, w, fault}, got}, ss) == L.Tally{_, L.ended(a, xs, ys), L.all_of(got), Bool.not(fault) && L.all_fit(ss, got)} : L.Tally}
      %ended_same(a, b, xs, ys, like, h) : {L.tallied(b, xs, X.Live{ds, m, G.State{ys, o, l, c, w, fault}, got}, ss) == L.Tally{L.busy(b, xs, ys), _, L.all_of(got), Bool.not(fault) && L.all_fit(ss, got)} : L.Tally}
      {==}

# ---- Many ticks ----

# No inlets for items.
def dry(x: X.Live) -> Bool:
  match x:
    case X.Live{ds, G.Plant{parts, Nil{}, gauge}, s, got}:
      True{}
    case X.Live{ds, G.Plant{parts, Con{f, r}, gauge}, s, got}:
      False{}

# A print after some ticks, what it did in them, and whether no draw was used.
type Out is Data:
  Out{live: X.Live, tally: L.Tally, calm: Bool}

def live_out(o: Out) -> X.Live:
  match o:
    case Out{x, t, c}:
      x

def tally_out(o: Out) -> L.Tally:
  match o:
    case Out{x, t, c}:
      t

def calm_out(o: Out) -> Bool:
  match o:
    case Out{x, t, c}:
      c

def note(k: Tick, +items: +List<Maybe<&2, Nat>>, +xs: +List<G.Cell>, +ss: +List<L.Sort>, t: L.Tally, calm: Bool, dry: Bool) -> Out:
  match k:
    case Tick{+y, c}:
      Out{y, L.add(t, L.tallied(items, xs, y, ss)), calm && (dry && (c && no_end(items, xs, L.cells_of(y))))}

# One more tick, with the draws that no numbers give.
def one(+ss: +List<L.Sort>, o: Out) -> Out:
  match o:
    case Out{+x, t, calm}:
      +items = X.dealt(X.draws_in(x), Nil{})
      note(tick(items, x), items, L.cells_of(x), ss, t, calm, dry(x))

def play(n: Nat, +ss: +List<L.Sort>, +o: Out) -> Out:
  match n:
    case 0n:
      o
    case 1n+k:
      play(k, ss, one(ss, o))

def fed_dry(+h: S.Haul, x: X.Live, d: M.Yes(dry(x))) -> {L.fed(h, x) == x : X.Live}:
  match x:
    case X.Live{ds, G.Plant{parts, Nil{}, gauge}, s, got}:
      {==}
    case X.Live{ds, G.Plant{parts, Con{f, r}, gauge}, s, got}:
      Empty.absurd({L.fed(h, X.Live{ds, G.Plant{parts, f <> r, gauge}, s, got}) == X.Live{ds, G.Plant{parts, f <> r, gauge}, s, got} : X.Live}, A.false_true(d))

def note_calm(k: Tick, +items: +List<Maybe<&2, Nat>>, +xs: +List<G.Cell>, +ss: +List<L.Sort>, +t: L.Tally, +calm: Bool, +dry: Bool) ->
    {calm_out(note(k, items, xs, ss, t, calm, dry)) == (calm && (dry && (calm_of(k) && no_end(items, xs, L.cells_of(live_in(k)))))) : Bool}:
  match k:
    case Tick{y, c}:
      {==}

def note_live(k: Tick, +items: +List<Maybe<&2, Nat>>, +xs: +List<G.Cell>, +ss: +List<L.Sort>, +t: L.Tally, +calm: Bool, +dry: Bool) ->
    {note(k, items, xs, ss, t, calm, dry) == Out{live_in(k), L.add(t, L.tallied(items, xs, live_in(k), ss)), calm_out(note(k, items, xs, ss, t, calm, dry))} : Out}:
  match k:
    case Tick{y, c}:
      {==}

# A tick in which no draw is used is the same tick for every day.
def one_live(+x: X.Live, +ss: +List<L.Sort>, +d: L.Day, +wet: M.Yes(dry(x)), +c: M.Yes(calm_of(tick(X.dealt(X.draws_in(x), Nil{}), x)))) ->
    {L.next(d, x) == live_in(tick(X.dealt(X.draws_in(x), Nil{}), x)) : X.Live}:
  %Equal.sym(X.Live, L.fed(L.haul_of(d), x), x, fed_dry(L.haul_of(d), x, wet)) : {X.step(L.rolls_of(d), _) == live_in(tick(X.dealt(X.draws_in(x), Nil{}), x)) : X.Live}
  tick_same(X.dealt(X.draws_in(x), Nil{}), X.dealt(X.draws_in(x), L.rolls_of(d)), dealt_alike(X.draws_in(x), Nil{}, L.rolls_of(d)), x, c)

def one_tally(+x: X.Live, +ss: +List<L.Sort>, +d: L.Day, +wet: M.Yes(dry(x)), +c: M.Yes(calm_of(tick(X.dealt(X.draws_in(x), Nil{}), x))),
  +e: M.Yes(no_end(X.dealt(X.draws_in(x), Nil{}), L.cells_of(x), L.cells_of(live_in(tick(X.dealt(X.draws_in(x), Nil{}), x)))))) ->
    {L.day(d, x, ss) == L.tallied(X.dealt(X.draws_in(x), Nil{}), L.cells_of(x), live_in(tick(X.dealt(X.draws_in(x), Nil{}), x)), ss) : L.Tally}:
  %Equal.sym(X.Live, L.next(d, x), live_in(tick(X.dealt(X.draws_in(x), Nil{}), x)), one_live(x, ss, d, wet, c)) :
    {L.tallied(X.dealt(X.draws_in(x), L.rolls_of(d)), L.cells_of(x), _, ss) == L.tallied(X.dealt(X.draws_in(x), Nil{}), L.cells_of(x), live_in(tick(X.dealt(X.draws_in(x), Nil{}), x)), ss) : L.Tally}
  tallied_same(X.dealt(X.draws_in(x), Nil{}), X.dealt(X.draws_in(x), L.rolls_of(d)), dealt_alike(X.draws_in(x), Nil{}, L.rolls_of(d)), L.cells_of(x), live_in(tick(X.dealt(X.draws_in(x), Nil{}), x)), ss, e)

# What one says holds for every day.
def one_all(+x: X.Live, +t: L.Tally, +calm: Bool, +ss: +List<L.Sort>, +h: M.Yes(calm_out(one(ss, Out{x, t, calm})))) ->
    M.Yes(calm) & (@+d:L.Day -> {one(ss, Out{x, t, calm}) == Out{L.next(d, x), L.add(t, L.day(d, x, ss)), True{}} : Out}):
  +its = X.dealt(X.draws_in(x), Nil{})
  +k = tick(its, x)
  +xs = L.cells_of(x)
  +n = {(%note_calm(k, its, xs, ss, t, calm, dry(x)) : M.Yes(_); h) : M.Yes(calm && (dry(x) && (calm_of(k) && no_end(its, xs, L.cells_of(live_in(k))))))}
  +n1 = {M.right(calm, dry(x) && (calm_of(k) && no_end(its, xs, L.cells_of(live_in(k)))), n) : M.Yes(dry(x) && (calm_of(k) && no_end(its, xs, L.cells_of(live_in(k)))))}
  +wet = {M.left(dry(x), calm_of(k) && no_end(its, xs, L.cells_of(live_in(k))), n1) : M.Yes(dry(x))}
  +n2 = {M.right(dry(x), calm_of(k) && no_end(its, xs, L.cells_of(live_in(k))), n1) : M.Yes(calm_of(k) && no_end(its, xs, L.cells_of(live_in(k))))}
  +c = {M.left(calm_of(k), no_end(its, xs, L.cells_of(live_in(k))), n2) : M.Yes(calm_of(k))}
  +e = {M.right(calm_of(k), no_end(its, xs, L.cells_of(live_in(k))), n2) : M.Yes(no_end(its, xs, L.cells_of(live_in(k))))}
  (M.left(calm, dry(x) && (calm_of(k) && no_end(its, xs, L.cells_of(live_in(k)))), n),
    (+d =>
      %Equal.sym(X.Live, L.next(d, x), live_in(k), one_live(x, ss, d, wet, c)) : {one(ss, Out{x, t, calm}) == Out{_, L.add(t, L.day(d, x, ss)), True{}} : Out}
      %Equal.sym(L.Tally, L.day(d, x, ss), L.tallied(its, xs, live_in(k), ss), one_tally(x, ss, d, wet, c, e)) : {one(ss, Out{x, t, calm}) == Out{live_in(k), L.add(t, _), True{}} : Out}
      %h : {one(ss, Out{x, t, calm}) == Out{live_in(k), L.add(t, L.tallied(its, xs, live_in(k), ss)), _} : Out}
      note_live(k, its, xs, ss, t, calm, dry(x))))

def and_true(b: Bool) -> {(b && True{}) == b : Bool}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def one_calm(-x: X.Live, -t: L.Tally, -calm: Bool, -ss: +List<L.Sort>,
  p: M.Yes(calm) & (@+d:L.Day -> {one(ss, Out{x, t, calm}) == Out{L.next(d, x), L.add(t, L.day(d, x, ss)), True{}} : Out})) -> M.Yes(calm):
  (a, b) = p
  a

def one_day.at(-x: X.Live, -t: L.Tally, -calm: Bool, -ss: +List<L.Sort>, +d: L.Day,
  p: M.Yes(calm) & (@+d:L.Day -> {one(ss, Out{x, t, calm}) == Out{L.next(d, x), L.add(t, L.day(d, x, ss)), True{}} : Out})) ->
    {one(ss, Out{x, t, calm}) == Out{L.next(d, x), L.add(t, L.day(d, x, ss)), True{}} : Out}:
  (a, b) = p
  b(d)

def one_day(+x: X.Live, +t: L.Tally, +calm: Bool, +ss: +List<L.Sort>, +d: L.Day, +h: M.Yes(calm_out(one(ss, Out{x, t, calm})))) ->
    {one(ss, Out{x, t, calm}) == Out{L.next(d, x), L.add(t, L.day(d, x, ss)), True{}} : Out}:
  one_day.at(x, t, calm, ss, d, one_all(x, t, calm, ss, h))

def add_nothing(t: L.Tally) -> {L.add(t, L.zero()) == t : L.Tally}:
  match t:
    case L.Tally{+w, +m, +g, +c}:
      C.tally_eq(Nat.add(w, 0n), w, L.plus(m, Nil{}), m, L.plus(g, Nil{}), g, c && True{}, c, A.add_zero(w), C.plus_nil(m), C.plus_nil(g), and_true(c))

def Played(+n: Nat, +ss: +List<L.Sort>, +x: X.Live, +t: L.Tally, +calm: Bool, +v: C.Days(n)) -> Data:
  {play(n, ss, Out{x, t, calm}) == Out{C.after(C.list(n, v), x), L.add(t, L.total(C.list(n, v), x, ss)), True{}} : Out}

def play_step(+k: Nat, +ss: +List<L.Sort>, +x: X.Live, +t: L.Tally, +calm: Bool, +v: C.Days(1n+k),
  +one_is: {one(ss, Out{x, t, calm}) == Out{L.next(C.first(k, v), x), L.add(t, L.day(C.first(k, v), x, ss)), True{}} : Out},
  +more: Played(k, ss, L.next(C.first(k, v), x), L.add(t, L.day(C.first(k, v), x, ss)), True{}, C.others(k, v))) -> Played(1n+k, ss, x, t, calm, v):
  +d = C.first(k, v)
  +r = C.list(k, C.others(k, v))
  %Equal.sym(Out, one(ss, Out{x, t, calm}), Out{L.next(d, x), L.add(t, L.day(d, x, ss)), True{}}, one_is) :
    {play(k, ss, _) == Out{C.after(r, L.next(d, x)), L.add(t, L.add(L.day(d, x, ss), L.total(r, L.next(d, x), ss))), True{}} : Out}
  %Equal.sym(L.Tally, L.add(t, L.add(L.day(d, x, ss), L.total(r, L.next(d, x), ss))), L.add(L.add(t, L.day(d, x, ss)), L.total(r, L.next(d, x), ss)), C.add_assoc(t, L.day(d, x, ss), L.total(r, L.next(d, x), ss))) :
    {play(k, ss, Out{L.next(d, x), L.add(t, L.day(d, x, ss)), True{}}) == Out{C.after(r, L.next(d, x)), _, True{}} : Out}
  more

def opened(o: Out) -> {o == Out{live_out(o), tally_out(o), calm_out(o)} : Out}:
  match o:
    case Out{x, t, c}:
      {==}

def play_calm(n: Nat, +ss: +List<L.Sort>, o: Out, h: M.Yes(calm_out(play(n, ss, o)))) -> M.Yes(calm_out(o)):
  match n:
    case 0n:
      h
    case 1n++k:
      match o:
        case Out{+x, +t, +c}:
          one_calm(x, t, c, ss, one_all(x, t, c, ss, play_calm(k, ss, one(ss, Out{x, t, c}), h)))

# Quiet: if play used no draw, every run of n days ends as it says.
def quiet(n: Nat, +ss: +List<L.Sort>, +x: X.Live, +t: L.Tally, +calm: Bool, +v: C.Days(n), +h: M.Yes(calm_out(play(n, ss, Out{x, t, calm})))) -> Played(n, ss, x, t, calm, v):
  match n:
    case 0n:
      %Equal.sym(L.Tally, L.add(t, L.zero()), t, add_nothing(t)) : {Out{x, t, calm} == Out{x, _, True{}} : Out}
      %h : {Out{x, t, calm} == Out{x, t, _} : Out}
      {==}
    case 1n++k:
      +b = {one_day(x, t, calm, ss, C.first(k, v), play_calm(k, ss, one(ss, Out{x, t, calm}), h)) :
        {one(ss, Out{x, t, calm}) == Out{L.next(C.first(k, v), x), L.add(t, L.day(C.first(k, v), x, ss)), True{}} : Out}}
      play_step(k, ss, x, t, calm, v, b,
        quiet(k, ss, L.next(C.first(k, v), x), L.add(t, L.day(C.first(k, v), x, ss)), True{}, C.others(k, v), (%b : M.Yes(calm_out(play(k, ss, _))); h)))

# ---- The tick of a draw ----

# A tick with the draws of these numbers.
def last(+ss: +List<L.Sort>, +rolls: +List<Nat>, o: Out) -> Out:
  match o:
    case Out{+x, t, c}:
      +y = X.step(rolls, x)
      Out{y, L.add(t, L.tallied(X.dealt(X.draws_in(x), rolls), L.cells_of(x), y, ss)), c && dry(x)}

def last_same(+ss: +List<L.Sort>, +rolls: +List<Nat>, +x: X.Live, +t: L.Tally, +d: L.Day, +wet: M.Yes(dry(x)),
  +e: {X.dealt(X.draws_in(x), L.rolls_of(d)) == X.dealt(X.draws_in(x), rolls) : +List<Maybe<&2, Nat>>}) ->
    {last(ss, rolls, Out{x, t, True{}}) == Out{L.next(d, x), L.add(t, L.day(d, x, ss)), True{}} : Out}:
  +y = X.step(rolls, x)
  +n = {(%Equal.sym(X.Live, L.fed(L.haul_of(d), x), x, fed_dry(L.haul_of(d), x, wet)) : {X.step(L.rolls_of(d), _) == y : X.Live}
    %Equal.sym(+List<Maybe<&2, Nat>>, X.dealt(X.draws_in(x), L.rolls_of(d)), X.dealt(X.draws_in(x), rolls), e) : {X.turn(_, x) == y : X.Live}
    {==}) : {L.next(d, x) == y : X.Live}}
  %Equal.sym(X.Live, L.next(d, x), y, n) : {last(ss, rolls, Out{x, t, True{}}) == Out{_, L.add(t, L.tallied(X.dealt(X.draws_in(x), L.rolls_of(d)), L.cells_of(x), _, ss)), True{}} : Out}
  %Equal.sym(+List<Maybe<&2, Nat>>, X.dealt(X.draws_in(x), L.rolls_of(d)), X.dealt(X.draws_in(x), rolls), e) :
    {last(ss, rolls, Out{x, t, True{}}) == Out{y, L.add(t, L.tallied(_, L.cells_of(x), y, ss)), True{}} : Out}
  %Equal.sym(Bool, dry(x), True{}, wet) : {Out{y, L.add(t, L.tallied(X.dealt(X.draws_in(x), rolls), L.cells_of(x), y, ss)), _} == Out{y, L.add(t, L.tallied(X.dealt(X.draws_in(x), rolls), L.cells_of(x), y, ss)), True{}} : Out}
  {==}

# ---- What draws there are doesn't change ----

def looked_draws(l: X.Shelf, -ds: +List<+List<Nat>>, m: G.Plant, order: +List<Nat>, levels: +List<Nat>, clock: Nat, fault: Bool) -> {X.draws_in(X.looked(l, ds, m, order, levels, clock, fault)) == ds : +List<+List<Nat>>}:
  match l:
    case X.Shelf{got, cells}:
      {==}

def close_draws(p: G.Pour, +ds: +List<+List<Nat>>, m: G.Plant, clock: Nat, +fault: Bool) -> {X.draws_in(X.close(p, ds, m, clock, fault)) == ds : +List<+List<Nat>>}:
  match p:
    case G.Pour{levels, G.Work{cells, done, todo, sold, wrong, lost}}:
      looked_draws(X.empty_jars(cells), ds, m, List.reverse.go(&2, Nat, done, todo), levels, clock, fault || (lost || wrong))

def next_draws(+d: L.Day, x: X.Live) -> {X.draws_in(L.next(d, x)) == X.draws_in(x) : +List<+List<Nat>>}:
  match x:
    case X.Live{+ds, G.Plant{+parts, +feeds, +gauge}, G.State{cells, order, +levels, +clock, +warm, +fault}, got}:
      +fs = GL.loaded(feeds, S.brings_of(L.haul_of(d)))
      +now = B.later(clock)
      +t = B.tick_of(now, warm)
      close_draws(X.ran(X.dealt(ds, L.rolls_of(d)), parts, t, G.pour(fs, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})), ds, G.Plant{parts, fs, gauge}, now, fault)

def after_draws(w: +List<L.Day>, +x: X.Live) -> {X.draws_in(C.after(w, x)) == X.draws_in(x) : +List<+List<Nat>>}:
  match w:
    case Nil{}:
      {==}
    case Con{+d, +r}:
      %next_draws(d, x) : {X.draws_in(C.after(r, L.next(d, x))) == _ : +List<+List<Nat>>}
      after_draws(r, L.next(d, x))
