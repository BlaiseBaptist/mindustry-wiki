import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorBan.bend as J
import ./FloorFine.bend as FF
import ./FloorPlan.bend as N
import ./FloorRoom.bend as R
import ./FloorShape.bend as Sh
import ./FloorStir.bend as ST
import ./FloorTouch.bend as T
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M

# WHAT OTHERS LEAVE ALONE. hp is a plan in which some places are kept (N.Keep): every
# visit elsewhere leaves their cells as they are. skip: the places the plan does not
# answer for, whose own visits are looked at one by one.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Two(A: Data, B: Data) -> Data:
  M.Both(A, B)

def in_list(+x: Nat, ps: +List<Nat>) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{p, r}:
      Bool.or(Nat.is_eq(x, p), in_list(x, r))

def all_mild(ks: +List<N.Role>, +x: Nat, +parts: +List<G.Part>, +skip: +List<Nat>) -> Bool:
  match ks:
    case Nil{}:
      True{}
    case Con{a, r}:
      Bool.and(Bool.or(in_list(x, skip), J.mild(a, ST.is_sink(List.get(&2, G.Part, parts, x)))), all_mild(r, 1n+x, parts, skip))

def mild_at(ks: +List<N.Role>, cs: +List<G.Cell>, p: Nat, +o: Nat, +x: Nat, +parts: +List<G.Part>, +skip: +List<Nat>, +c: G.Cell, +f: ST.Env, +s: {Nat.add(p, o) == x : Nat}, +y: Yes(all_mild(ks, o, parts, skip)), +e: {List.get(&2, G.Cell, cs, p) == Some{c} : Maybe<&2, G.Cell>}, rd: N.Ready(ks, cs, f)) ->
    Yes(Bool.or(in_list(x, skip), J.mild(N.role_at(ks, p), ST.is_sink(List.get(&2, G.Part, parts, x))))):
  match ks cs p:
    case +ks Nil{} +p:
      Empty.absurd(Yes(Bool.or(in_list(x, skip), J.mild(N.role_at(ks, p), ST.is_sink(List.get(&2, G.Part, parts, x))))), M.clash(Equal.cong(Maybe<&2, G.Cell>, Bool, z => G.taken(z), None{}, Some{c}, e)))
    case Nil{} Con{d, t} +p:
      Empty.absurd(Yes(Bool.or(in_list(x, skip), False{})), M.clash(rd))
    case Con{+a, +r} Con{d, t} 0n:
      %s : Yes(Bool.or(in_list(_, skip), J.mild(a, ST.is_sink(List.get(&2, G.Part, parts, _)))))
      R.and_l(Bool.or(in_list(o, skip), J.mild(a, ST.is_sink(List.get(&2, G.Part, parts, o)))), all_mild(r, 1n+o, parts, skip), y)
    case Con{+a, +r} Con{d, +t} 1n++q:
      (r1, r2) = rd
      mild_at(r, t, q, 1n+o, x, parts, skip, c, f, Equal.trans(Nat, Nat.add(q, 1n+o), 1n+Nat.add(q, o), x, A.add_succ(q, o), s), R.and_r(Bool.or(in_list(o, skip), J.mild(a, ST.is_sink(List.get(&2, G.Part, parts, o)))), all_mild(r, 1n+o, parts, skip), y), e, r2)

# What is asked of the plan.
def fine_plan(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +m: G.Maker, +skip: +List<Nat>, +feeds: +List<G.Feed>) -> Bool:
  Bool.and(Bool.and(ST.tidy(parts, N.world(k, N.looks(hp), bad, m, None{})), N.calm(hp)), Bool.and(all_mild(hp, 0n, parts, skip), ST.feeds_ok(feeds, parts, N.world(k, N.looks(hp), bad, m, None{}))))

# Afterwards: the plan still holds, and the kept cells are as before.
def Same(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +m: G.Maker, +skip: +List<Nat>, +cells: +List<G.Cell>, +ds: +List<G.Cell>) -> Data:
  Two(N.Ready(hp, cells, N.world(k, N.looks(hp), bad, m, None{})), Two(N.Ready(hp, ds, N.world(k, N.looks(hp), bad, m, None{})), ST.Holds(ds, N.snaps(k, hp, cells), N.world(k, N.snaps(k, hp, cells), bad, m, None{}))))

def ready_after(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +m: G.Maker, +skip: +List<Nat>, +cells: +List<G.Cell>, +ds: +List<G.Cell>, +y: Same(k, parts, hp, bad, m, skip, cells, ds)) -> N.Ready(hp, ds, N.world(k, N.looks(hp), bad, m, None{})):
  (a, b) = y
  ST.fst(N.Ready(hp, ds, N.world(k, N.looks(hp), bad, m, None{})), ST.Holds(ds, N.snaps(k, hp, cells), N.world(k, N.snaps(k, hp, cells), bad, m, None{})), b)

def kept(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +m: G.Maker, +skip: +List<Nat>, +cells: +List<G.Cell>, +ds: +List<G.Cell>, +p: Nat, +s: Yes(N.stays(N.role_at(hp, p))), +y: Same(k, parts, hp, bad, m, skip, cells, ds)) -> {List.get(&2, G.Cell, ds, p) == List.get(&2, G.Cell, cells, p) : Maybe<&2, G.Cell>}:
  (a, b) = y
  N.keep_at(k, hp, cells, ds, p, N.world(k, N.snaps(k, hp, cells), bad, m, None{}), N.world(k, N.looks(hp), bad, m, None{}), a, ST.snd(N.Ready(hp, ds, N.world(k, N.looks(hp), bad, m, None{})), ST.Holds(ds, N.snaps(k, hp, cells), N.world(k, N.snaps(k, hp, cells), bad, m, None{})), b), s)

def is_keep(a: N.Role) -> Bool:
  match a:
    case N.Keep{}:
      True{}
    case o:
      False{}

def keep_stays(a: N.Role, y: Yes(is_keep(a))) -> Yes(N.stays(a)):
  match a:
    case N.Idle{m}:
      {==}
    case N.Keep{}:
      {==}
    case N.Own{r}:
      y
    case N.Weigh{}:
      y
    case N.Cook{}:
      y
    case N.Face{d}:
      y

def keep_ready(a: N.Role, +c: G.Cell, +f: ST.Env, y: Yes(is_keep(a)), d: Yes(ST.is_dull(c))) -> N.Ready1(a, c, f):
  match a:
    case N.Keep{}:
      d
    case N.Idle{+m}:
      Empty.absurd(N.Ready1(N.Idle{m}, c, f), M.clash(y))
    case N.Own{+r}:
      Empty.absurd(N.Ready1(N.Own{r}, c, f), M.clash(y))
    case N.Weigh{}:
      Empty.absurd(N.Ready1(N.Weigh{}, c, f), M.clash(y))
    case N.Cook{}:
      Empty.absurd(N.Ready1(N.Cook{}, c, f), M.clash(y))
    case N.Face{+w}:
      Empty.absurd(N.Ready1(N.Face{w}, c, f), M.clash(y))

# A kept place may be given another cell at its own visit.
def ready_set(ks: +List<N.Role>, cs: +List<G.Cell>, p: Nat, +c: G.Cell, +f: ST.Env, nw: N.Ready1(N.role_at(ks, p), c, f), rd: N.Ready(ks, cs, f)) -> N.Ready(ks, List.set(&2, G.Cell, cs, p, c), f):
  match ks cs p:
    case Nil{} Nil{} p:
      Unit{}
    case Nil{} Con{+d, +t} +p:
      Empty.absurd(N.Ready(Nil{}, List.set(&2, G.Cell, d <> t, p, c), f), M.clash(rd))
    case Con{+a, +r} Nil{} p:
      rd
    case Con{+a, +r} Con{+d, +t} 0n:
      (r1, r2) = rd
      (nw, r2)
    case Con{+a, +r} Con{+d, +t} 1n++q:
      (r1, r2) = rd
      (r1, ready_set(r, t, q, c, f, nw, r2))

def visit_keep(cell: Maybe<&2, G.Cell>, +k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +m: G.Maker, +skip: +List<Nat>, +feeds: +List<G.Feed>, +t: B.Tick, +x: Nat, +cells: +List<G.Cell>, +done: +List<Nat>, +r: +List<Nat>, +sold: Nat, +w1: Bool, +w2: Bool, +e: {List.get(&2, G.Cell, cells, x) == cell : Maybe<&2, G.Cell>},
  +fp: Yes(fine_plan(k, parts, hp, bad, m, skip, feeds)), +sp: Yes(Bool.not(in_list(x, skip))), +rd: N.Ready(hp, cells, N.world(k, N.looks(hp), bad, m, None{}))) ->
    Same(k, parts, hp, bad, m, skip, cells, G.cells_of(G.visit(cell, List.get(&2, G.Part, parts, x), parts, t, x, G.Work{cells, done, r, sold, w1, w2}))):
  match cell:
    case None{}:
      +eh = {N.world(k, N.snaps(k, hp, cells), bad, m, None{}) : ST.Env}
      +sk = {ST.is_sink(List.get(&2, G.Part, parts, x)) : Bool}
      +p1 = {Bool.and(ST.tidy(parts, N.world(k, N.looks(hp), bad, m, None{})), N.calm(hp)) : Bool}
      +p2 = {Bool.and(all_mild(hp, 0n, parts, skip), ST.feeds_ok(feeds, parts, N.world(k, N.looks(hp), bad, m, None{}))) : Bool}
      +ti = {R.and_l(ST.tidy(parts, N.world(k, N.looks(hp), bad, m, None{})), N.calm(hp), R.and_l(p1, p2, fp)) : Yes(ST.tidy(parts, N.world(k, N.looks(hp), bad, m, None{})))}
      +cl = {R.and_r(ST.tidy(parts, N.world(k, N.looks(hp), bad, m, None{})), N.calm(hp), R.and_l(p1, p2, fp)) : Yes(N.calm(hp))}
      +mi = {R.and_l(all_mild(hp, 0n, parts, skip), ST.feeds_ok(feeds, parts, N.world(k, N.looks(hp), bad, m, None{})), R.and_r(p1, p2, fp)) : Yes(all_mild(hp, 0n, parts, skip))}
      +fl = {N.world_flat(k, hp, cells, bad, m, None{}, N.world(k, N.looks(hp), bad, m, None{}), rd) : {Sh.flat(eh) == N.world(k, N.looks(hp), bad, m, None{}) : ST.Env}}
      +re = {(%Equal.sym(ST.Env, Sh.flat(eh), N.world(k, N.looks(hp), bad, m, None{}), fl) : N.Ready(hp, cells, _); rd) : N.Ready(hp, cells, Sh.flat(eh))}
      +h0 = {N.begin(k, hp, cells, eh, cl, N.snaps_plain(k, hp, cells, N.world(k, N.looks(hp), bad, m, None{}), cl, rd), {==}, re) : ST.Holds(cells, ST.rules(eh), eh)}
      (rd, (rd, h0))
    case Some{+c}:
      +eh = {N.world(k, N.snaps(k, hp, cells), bad, m, None{}) : ST.Env}
      +sk = {ST.is_sink(List.get(&2, G.Part, parts, x)) : Bool}
      +p1 = {Bool.and(ST.tidy(parts, N.world(k, N.looks(hp), bad, m, None{})), N.calm(hp)) : Bool}
      +p2 = {Bool.and(all_mild(hp, 0n, parts, skip), ST.feeds_ok(feeds, parts, N.world(k, N.looks(hp), bad, m, None{}))) : Bool}
      +ti = {R.and_l(ST.tidy(parts, N.world(k, N.looks(hp), bad, m, None{})), N.calm(hp), R.and_l(p1, p2, fp)) : Yes(ST.tidy(parts, N.world(k, N.looks(hp), bad, m, None{})))}
      +cl = {R.and_r(ST.tidy(parts, N.world(k, N.looks(hp), bad, m, None{})), N.calm(hp), R.and_l(p1, p2, fp)) : Yes(N.calm(hp))}
      +mi = {R.and_l(all_mild(hp, 0n, parts, skip), ST.feeds_ok(feeds, parts, N.world(k, N.looks(hp), bad, m, None{})), R.and_r(p1, p2, fp)) : Yes(all_mild(hp, 0n, parts, skip))}
      +fl = {N.world_flat(k, hp, cells, bad, m, None{}, N.world(k, N.looks(hp), bad, m, None{}), rd) : {Sh.flat(eh) == N.world(k, N.looks(hp), bad, m, None{}) : ST.Env}}
      +re = {(%Equal.sym(ST.Env, Sh.flat(eh), N.world(k, N.looks(hp), bad, m, None{}), fl) : N.Ready(hp, cells, _); rd) : N.Ready(hp, cells, Sh.flat(eh))}
      +h0 = {N.begin(k, hp, cells, eh, cl, N.snaps_plain(k, hp, cells, N.world(k, N.looks(hp), bad, m, None{}), cl, rd), {==}, re) : ST.Holds(cells, ST.rules(eh), eh)}
      +w0 = {G.Work{cells, done, r, sold, w1, w2} : G.Work}
      +ds = {G.cells_of(G.visit(Some{c}, List.get(&2, G.Part, parts, x), parts, t, x, w0)) : +List<G.Cell>}
      +lo = {Sh.tidy_flat(parts, eh, (%Equal.sym(ST.Env, Sh.flat(eh), N.world(k, N.looks(hp), bad, m, None{}), fl) : Yes(ST.tidy(parts, _)); ti)) : Yes(ST.tidy(parts, eh))}
      +ml = {T.either(in_list(x, skip), J.mild(N.role_at(hp, x), sk), Yes(J.mild(N.role_at(hp, x), sk)), mild_at(hp, cells, x, 0n, x, parts, skip, c, N.world(k, N.looks(hp), bad, m, None{}), A.add_zero(x), mi, e, rd), z => Empty.absurd(Yes(J.mild(N.role_at(hp, x), sk)), R.not_both(in_list(x, skip), z, sp)), z => z) : Yes(J.mild(N.role_at(hp, x), sk))}
      +ta = {(%Equal.sym(ST.Rule, ST.nth(ST.rules(eh), x), N.snap(k, N.role_at(hp, x), c), N.rule_here(k, hp, cells, x, c, N.world(k, N.looks(hp), bad, m, None{}), rd, e)) : Yes(ST.tame(_, sk)); J.mild_tame(N.role_at(hp, x), k, c, sk, ml)) : Yes(ST.tame(ST.nth(ST.rules(eh), x), sk))}
      +hv = {ST.any_visit(Some{c}, List.get(&2, G.Part, parts, x), parts, t, x, w0, eh, lo, {==}, ta, ST.tidy_at(parts, Some{x}, eh, lo), (%e : ST.FitsAt(ST.nth(ST.rules(eh), x), _, eh); ST.seen(cells, Some{x}, eh, h0)), h0) : ST.Holds(ds, N.snaps(k, hp, cells), eh)}
      (rd, ((%fl : N.Ready(hp, ds, _); N.again(k, hp, cells, ds, eh, cl, re, hv)), hv))

def pour_keep(+k: FF.Orb, +parts: +List<G.Part>, +hp: +List<N.Role>, +bad: Nat, +m: G.Maker, +skip: +List<Nat>, +feeds: +List<G.Feed>, +t: B.Tick, +levels: +List<Nat>, +cells: +List<G.Cell>, +order: +List<Nat>, +fp: Yes(fine_plan(k, parts, hp, bad, m, skip, feeds)), +rd: N.Ready(hp, cells, N.world(k, N.looks(hp), bad, m, None{}))) ->
    Same(k, parts, hp, bad, m, skip, cells, G.cells_of(G.work_of(G.pour(feeds, parts, t, levels, G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}})))):
  +eh = {N.world(k, N.snaps(k, hp, cells), bad, m, None{}) : ST.Env}
  +p0 = {G.Pour{Nil{}, G.Work{cells, Nil{}, order, 0n, False{}, False{}}} : G.Pour}
  +pp = {G.pour(feeds, parts, t, levels, p0) : G.Pour}
  +ds = {G.cells_of(G.work_of(pp)) : +List<G.Cell>}
  +p1 = {Bool.and(ST.tidy(parts, N.world(k, N.looks(hp), bad, m, None{})), N.calm(hp)) : Bool}
  +p2 = {Bool.and(all_mild(hp, 0n, parts, skip), ST.feeds_ok(feeds, parts, N.world(k, N.looks(hp), bad, m, None{}))) : Bool}
  +ti = {R.and_l(ST.tidy(parts, N.world(k, N.looks(hp), bad, m, None{})), N.calm(hp), R.and_l(p1, p2, fp)) : Yes(ST.tidy(parts, N.world(k, N.looks(hp), bad, m, None{})))}
  +cl = {R.and_r(ST.tidy(parts, N.world(k, N.looks(hp), bad, m, None{})), N.calm(hp), R.and_l(p1, p2, fp)) : Yes(N.calm(hp))}
  +fo = {R.and_r(all_mild(hp, 0n, parts, skip), ST.feeds_ok(feeds, parts, N.world(k, N.looks(hp), bad, m, None{})), R.and_r(p1, p2, fp)) : Yes(ST.feeds_ok(feeds, parts, N.world(k, N.looks(hp), bad, m, None{})))}
  +fl = {N.world_flat(k, hp, cells, bad, m, None{}, N.world(k, N.looks(hp), bad, m, None{}), rd) : {Sh.flat(eh) == N.world(k, N.looks(hp), bad, m, None{}) : ST.Env}}
  +re = {(%Equal.sym(ST.Env, Sh.flat(eh), N.world(k, N.looks(hp), bad, m, None{}), fl) : N.Ready(hp, cells, _); rd) : N.Ready(hp, cells, Sh.flat(eh))}
  +h0 = {N.begin(k, hp, cells, eh, cl, N.snaps_plain(k, hp, cells, N.world(k, N.looks(hp), bad, m, None{}), cl, rd), {==}, re) : ST.Holds(cells, ST.rules(eh), eh)}
  +lo = {Sh.tidy_flat(parts, eh, (%Equal.sym(ST.Env, Sh.flat(eh), N.world(k, N.looks(hp), bad, m, None{}), fl) : Yes(ST.tidy(parts, _)); ti)) : Yes(ST.tidy(parts, eh))}
  +fe = {(%J.feeds_flat(feeds, parts, eh) : Yes(_); (%Equal.sym(ST.Env, Sh.flat(eh), N.world(k, N.looks(hp), bad, m, None{}), fl) : Yes(ST.feeds_ok(feeds, parts, _)); fo)) : Yes(ST.feeds_ok(feeds, parts, eh))}
  +hv = {ST.held_all(G.work_of(pp), eh, ST.pour_ok(feeds, parts, t, levels, p0, eh, lo, fe, ST.good_of(G.work_of(p0), eh, {==}, h0))) : ST.Holds(ds, N.snaps(k, hp, cells), eh)}
  (rd, ((%fl : N.Ready(hp, ds, _); N.again(k, hp, cells, ds, eh, cl, re, hv)), hv))
