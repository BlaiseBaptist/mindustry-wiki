import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FourUp.bend as U
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as V

# One step of an unloader, as FourUp.pull_is, but it names the neighbours that are
# kept, with how long each has gone unused. Written by explore/three/gen/pull5.py.

# The work after item went to the neighbour at to.
def handed(+parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +w: B.Work, +to: Nat, +dir: Game.Rot) -> B.Work:
  B.hand(3n, parts, t, Some{to}, B.part_at(parts, Some{to}), B.cell_at(B.cells_of(w), Some{to}), dir, B.plain(me), item, w)

# One item from q to p.
def Went(+p: B.Partner, +q: B.Partner, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +w: B.Work, +now: U32, +full: U32, +qs: +List<B.Partner>, +out: B.Moved) -> Data:
  {out == U.gone(U.partner_to(q), item, now, full, qs, handed(parts, t, me, item, w, U.partner_to(p), U.partner_dir(p))) : B.Moved}

def sent_on(ok: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: M.Item, +sor: +List<B.Stat>, +now: U32, +full: U32, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +tk: M.Yes(ok)) ->
    {B.lifted(B.sent(ok, parts, t, Some{to}, dir, B.plain(me), item, w), from, to, item, sor, now, full, w) == U.gone(from, item, now, full, B.ranks(B.kept(sor, Some{from}, Some{to})), handed(parts, t, me, item, w, to, dir)) : B.Moved}:
  match ok:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({B.lifted(None{}, from, to, item, sor, now, full, w) == U.gone(from, item, now, full, B.ranks(B.kept(sor, Some{from}, Some{to})), handed(parts, t, me, item, w, to, dir)) : B.Moved}, A.false_true(tk))

def Pulled(+ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +w: B.Work, +now: U32, +full: U32,
  +out: B.Moved) -> Type:
  &p:B.Partner -> &q:B.Partner -> &qs:+List<B.Partner> -> ((U.Of(p, ps) & U.Of(q, ps)) &
    ((M.Yes(B.takes_of(U.look(parts, B.cells_of(w), me, item, p))) & M.Yes(B.gives_of(U.look(parts, B.cells_of(w), me, item, q)))) &
      ((U.Emptiest(p, ps, parts, B.cells_of(w), me, item) & U.Fullest(q, ps, parts, B.cells_of(w), me, item)) &
        (({qs == U.after(ps, parts, B.cells_of(w), me, item, None{}, None{}) : +List<B.Partner>} & U.Kept(p, q, parts, me, item, w, now, full, qs, out)) |
          ({qs == U.after(ps, parts, B.cells_of(w), me, item, Some{U.partner_to(q)}, Some{U.partner_to(p)}) : +List<B.Partner>} & Went(p, q, parts, t, me, item, w, now, full, qs, out))))))

def pulled_as(+p: B.Partner, +q: B.Partner, +qs: +List<B.Partner>, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat,
  +item: M.Item, +w: B.Work, +now: U32, +full: U32, +out: B.Moved, pair: U.Ends(p, q, ps, parts, B.cells_of(w), me, item),
  +tk: M.Yes(B.takes_of(U.look(parts, B.cells_of(w), me, item, p))), +gv: M.Yes(B.gives_of(U.look(parts, B.cells_of(w), me, item, q))),
  how: ({qs == U.after(ps, parts, B.cells_of(w), me, item, None{}, None{}) : +List<B.Partner>} & U.Kept(p, q, parts, me, item, w, now, full, qs, out)) |
    ({qs == U.after(ps, parts, B.cells_of(w), me, item, Some{U.partner_to(q)}, Some{U.partner_to(p)}) : +List<B.Partner>} & Went(p, q, parts, t, me, item, w, now, full, qs, out))) ->
    Pulled(ps, parts, t, me, item, w, now, full, out):
  (a, b) = pair
  (p, (q, (qs, (a, ((tk, gv), (b, how))))))

def pull_go(yes: Bool, +to: Nat, +dir: Game.Rot, +pu: Nat, +from: Nat, +qd: Game.Rot, +qu: Nat, +ps: +List<B.Partner>, +parts: +List<B.Part>,
  +t: B.Tick, +me: Nat, +item: M.Item, +w: B.Work, +now: U32, +full: U32, +v: V.Valves(parts, B.cells_of(w)),
  pair: U.Ends(B.Partner{to, dir, pu}, B.Partner{from, qd, qu}, ps, parts, B.cells_of(w), me, item),
  +tk: M.Yes(B.takes_of(U.look(parts, B.cells_of(w), me, item, B.Partner{to, dir, pu}))),
  +gv: M.Yes(B.gives_of(U.look(parts, B.cells_of(w), me, item, B.Partner{from, qd, qu}))),
  +c: {(Bool.not(Nat.is_eq(U.load_at(U.look(parts, B.cells_of(w), me, item, B.Partner{from, qd, qu})), U.load_at(U.look(parts, B.cells_of(w), me, item, B.Partner{to, dir, pu})))) ||
    Bool.not(B.takes_of(U.look(parts, B.cells_of(w), me, item, B.Partner{from, qd, qu})))) == yes : Bool}) ->
    Pulled(ps, parts, t, me, item, w, now, full, B.moving(yes, to, dir, from, item, U.sorted(ps, parts, B.cells_of(w), me, item), now, full, parts, t, me, w)):
  match yes:
    case True{}:
      pulled_as(B.Partner{to, dir, pu}, B.Partner{from, qd, qu}, U.after(ps, parts, B.cells_of(w), me, item, Some{from}, Some{to}), ps, parts, t, me, item, w,
        now, full, B.lifted(B.give(parts, t, Some{to}, dir, B.plain(me), item, w), from, to, item, U.sorted(ps, parts, B.cells_of(w), me, item), now, full, w),
        pair, tk, gv,
        Inr{({==}, sent_on(B.accepts(3n, parts, B.cells_of(w), Some{to}, B.part_at(parts, Some{to}), B.cell_at(B.cells_of(w), Some{to}), dir, B.plain(me), item), to, dir, from, item,
          U.sorted(ps, parts, B.cells_of(w), me, item), now, full, parts, t, me, w, tk))})
    case False{}:
      pulled_as(B.Partner{to, dir, pu}, B.Partner{from, qd, qu}, U.after(ps, parts, B.cells_of(w), me, item, None{}, None{}), ps, parts, t, me, item, w,
        now, full, B.Moved{B.Lift{M.lower(now, full), item, U.after(ps, parts, B.cells_of(w), me, item, None{}, None{})}, w},
        pair, tk, gv,
        Inl{({==}, U.kept_with(B.Partner{to, dir, pu}, B.Partner{from, qd, qu}, parts, me, item, w, now, full,
          U.after(ps, parts, B.cells_of(w), me, item, None{}, None{}),
          U.not_or(Nat.is_eq(U.load_at(U.look(parts, B.cells_of(w), me, item, B.Partner{from, qd, qu})), U.load_at(U.look(parts, B.cells_of(w), me, item, B.Partner{to, dir, pu}))),
            B.takes_of(U.look(parts, B.cells_of(w), me, item, B.Partner{from, qd, qu})), c)))})

def pull(p: B.Partner, q: B.Partner, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +w: B.Work, +now: U32,
  +full: U32, +v: V.Valves(parts, B.cells_of(w)), pair: U.Ends(p, q, ps, parts, B.cells_of(w), me, item),
  tk: M.Yes(B.takes_of(U.look(parts, B.cells_of(w), me, item, p))), gv: M.Yes(B.gives_of(U.look(parts, B.cells_of(w), me, item, q)))) ->
    Pulled(ps, parts, t, me, item, w, now, full, B.move(Some{U.look(parts, B.cells_of(w), me, item, p)}, Some{U.look(parts, B.cells_of(w), me, item, q)}, item,
      U.sorted(ps, parts, B.cells_of(w), me, item), now, full, parts, t, me, w)):
  match p q:
    case B.Partner{+to, +dir, +pu} B.Partner{+from, +qd, +qu}:
      pull_go(Bool.not(Nat.is_eq(U.load_at(U.look(parts, B.cells_of(w), me, item, B.Partner{from, qd, qu})), U.load_at(U.look(parts, B.cells_of(w), me, item, B.Partner{to, dir, pu})))) ||
        Bool.not(B.takes_of(U.look(parts, B.cells_of(w), me, item, B.Partner{from, qd, qu}))), to, dir, pu, from, qd, qu, ps, parts, t, me, item, w, now, full, v,
        pair, tk, gv, {==})

def Moves(+ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +w: B.Work, +now: U32, +full: U32,
  +x: B.Stat, +y: B.Stat) -> Type:
  Pulled(ps, parts, t, me, item, w, now, full, B.move(Some{x}, Some{y}, item, U.sorted(ps, parts, B.cells_of(w), me, item), now, full, parts, t, me, w))

def named(+x: B.Stat, +y: B.Stat, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +w: B.Work, +now: U32,
  +full: U32, +v: V.Valves(parts, B.cells_of(w)), +tk: M.Yes(B.takes_of(x)), +gv: M.Yes(B.gives_of(y)),
  f: U.Front(x, U.sorted(ps, parts, B.cells_of(w), me, item)), b: U.Back(y, U.sorted(ps, parts, B.cells_of(w), me, item)),
  hx: U.Whose(x, ps, parts, B.cells_of(w), me, item), hy: U.Whose(y, ps, parts, B.cells_of(w), me, item)) ->
    Moves(ps, parts, t, me, item, w, now, full, x, y):
  (+p, r) = hx
  (op, +ep) = r
  (+q, s) = hy
  (oq, +eq) = s
  %ep : Moves(ps, parts, t, me, item, w, now, full, _, y)
  %eq : Moves(ps, parts, t, me, item, w, now, full, U.look(parts, B.cells_of(w), me, item, p), _)
  pull(p, q, ps, parts, t, me, item, w, now, full, v,
    ((op, oq), (r2 => m => e => (%Equal.sym(B.Stat, U.look(parts, B.cells_of(w), me, item, p), x, ep) : U.Fore(_, U.look(parts, B.cells_of(w), me, item, r2))
        f(U.look(parts, B.cells_of(w), me, item, r2), U.seen_of(r2, ps, parts, B.cells_of(w), me, item, m), e)),
      r2 => m => e => (%Equal.sym(B.Stat, U.look(parts, B.cells_of(w), me, item, q), y, eq) : U.Fore(U.look(parts, B.cells_of(w), me, item, r2), _)
        b(U.look(parts, B.cells_of(w), me, item, r2), U.seen_of(r2, ps, parts, B.cells_of(w), me, item, m), e)))),
    (%Equal.sym(B.Stat, U.look(parts, B.cells_of(w), me, item, p), x, ep) : M.Yes(B.takes_of(_))
      tk),
    (%Equal.sym(B.Stat, U.look(parts, B.cells_of(w), me, item, q), y, eq) : M.Yes(B.gives_of(_))
      gv))

def moved_is(to: Maybe<&2, B.Stat>, from: Maybe<&2, B.Stat>, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item,
  +w: B.Work, +now: U32, +full: U32, +v: V.Valves(parts, B.cells_of(w)),
  f: U.First(U.sorted(ps, parts, B.cells_of(w), me, item), to), l: U.Last(U.sorted(ps, parts, B.cells_of(w), me, item), from),
  tk: U.Taker(U.sorted(ps, parts, B.cells_of(w), me, item)), gv: U.Giver(U.sorted(ps, parts, B.cells_of(w), me, item))) ->
    Pulled(ps, parts, t, me, item, w, now, full, B.move(to, from, item, U.sorted(ps, parts, B.cells_of(w), me, item), now, full, parts, t, me, w)):
  match to from:
    case None{} +fr:
      U.no_taker(Pulled(ps, parts, t, me, item, w, now, full, B.move(None{}, fr, item, U.sorted(ps, parts, B.cells_of(w), me, item), now, full, parts, t, me, w)),
        U.sorted(ps, parts, B.cells_of(w), me, item), f, tk)
    case Some{+x} None{}:
      U.no_giver(Pulled(ps, parts, t, me, item, w, now, full, B.move(Some{x}, None{}, item, U.sorted(ps, parts, B.cells_of(w), me, item), now, full, parts, t, me, w)),
        U.sorted(ps, parts, B.cells_of(w), me, item), l, gv)
    case Some{+x} Some{+y}:
      (a, r1) = f
      (b, c) = r1
      (d, r2) = l
      (e, g) = r2
      named(x, y, ps, parts, t, me, item, w, now, full, v, b, e, c, g, U.whose_sorted(x, ps, parts, B.cells_of(w), me, item, a),
        U.whose_sorted(y, ps, parts, B.cells_of(w), me, item, d))

def moved_go(+ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +w: B.Work, +now: U32, +full: U32,
  +v: V.Valves(parts, B.cells_of(w)), +so: U.Sorted(U.sorted(ps, parts, B.cells_of(w), me, item)),
  h: U.Giver(U.sorted(ps, parts, B.cells_of(w), me, item)) & U.Taker(U.sorted(ps, parts, B.cells_of(w), me, item))) ->
    Pulled(ps, parts, t, me, item, w, now, full, B.sorted_move(item, U.sorted(ps, parts, B.cells_of(w), me, item), now, full, parts, t, me, w)):
  (a, b) = h
  moved_is(B.first_taker(U.sorted(ps, parts, B.cells_of(w), me, item)), B.last_giver(U.sorted(ps, parts, B.cells_of(w), me, item)), ps, parts, t, me,
    item, w, now, full, v, U.first_is(U.sorted(ps, parts, B.cells_of(w), me, item), so), U.last_is(U.sorted(ps, parts, B.cells_of(w), me, item), so), b, a)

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
  for +e: M.Yes(U.can(ps, parts, B.cells_of(w), me, item))
  Pulled(ps, parts, t, me, item, w, now, full,
    B.sorted_move(item, B.sort(B.bump(B.stats(ps, parts, B.cells_of(w), me, item)), Nil{}), now, full, parts, t, me, w))

def pull_is(ps, parts, t, me, item, w, now, full, v, e):
  moved_go(ps, parts, t, me, item, w, now, full, v, U.sort_sorted(U.seen(ps, parts, B.cells_of(w), me, item), Nil{}, Unit{}),
    U.halves(B.stats(ps, parts, B.cells_of(w), me, item), U.two_of(B.stats(ps, parts, B.cells_of(w), me, item), False{}, False{}, e)))
