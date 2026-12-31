import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorFine.bend as FF
import ./FloorFlow.bend as O
import ./FloorHand.bend as H
import ./FloorMade.bend as D
import ./FloorPass.bend as Q
import ./FloorRoom.bend as R
import ./FloorStill.bend as F
import ./FloorSums.bend as U
import ./FloorTake.bend as K
import ./FloorTouch.bend as T
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M

# As FloorFlow, for unloaders and plastanium conveyors, and with that for any block.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Le(+a: Nat, +b: Nat) -> Data:
  Yes(Nat.is_le(a, b))

# ---- An unloader takes only from a block that has the item ----

type Eye is Data:
  Eye{ps: +List<G.Part>, cs: +List<G.Cell>, item: Nat}

def has_it(k: Eye, +to: Nat) -> Bool:
  match k:
    case Eye{ps, cs, item}:
      G.gives_at(List.get(&2, G.Part, ps, to), List.get(&2, G.Cell, cs, to), item)

def owns(+k: Eye, +to: Nat, gives: Bool) -> Bool:
  Bool.or(Bool.not(gives), has_it(k, to))

def off_stats(ss: +List<B.Stat>, +k: Eye) -> Bool:
  match ss:
    case Nil{}:
      True{}
    case Con{B.Stat{+to, dir, used, load, +gives, takes}, r}:
      Bool.and(owns(k, to, gives), off_stats(r, k))

def off_stat(s: B.Stat, +k: Eye) -> Bool:
  match s:
    case B.Stat{+to, dir, used, load, +gives, takes}:
      owns(k, to, gives)

def off_maybe(s: Maybe<&2, B.Stat>, +k: Eye) -> Bool:
  match s:
    case None{}:
      True{}
    case Some{x}:
      off_stat(x, k)

def stat_first(s: B.Stat, +r: +List<B.Stat>, +k: Eye, +y: Yes(off_stats(s <> r, k))) -> Yes(off_stat(s, k)):
  match s:
    case B.Stat{+to, dir, used, load, +gives, takes}:
      R.and_l(owns(k, to, gives), off_stats(r, k), y)

def stat_rest(s: B.Stat, +r: +List<B.Stat>, +k: Eye, +y: Yes(off_stats(s <> r, k))) -> Yes(off_stats(r, k)):
  match s:
    case B.Stat{+to, dir, used, load, +gives, takes}:
      R.and_r(owns(k, to, gives), off_stats(r, k), y)

def stat_cons(s: B.Stat, +r: +List<B.Stat>, +k: Eye, x: Yes(off_stat(s, k)), y: Yes(off_stats(r, k))) -> Yes(off_stats(s <> r, k)):
  match s:
    case B.Stat{+to, dir, used, load, +gives, takes}:
      R.and_i(owns(k, to, gives), off_stats(r, k), x, y)

def bump_off(ss: +List<B.Stat>, +k: Eye, +y: Yes(off_stats(ss, k))) -> Yes(off_stats(B.bump(ss), k)):
  match ss:
    case Nil{}:
      {==}
    case Con{B.Stat{+to, dir, used, load, +gives, takes}, +r}:
      R.and_i(owns(k, to, gives), off_stats(B.bump(r), k), R.and_l(owns(k, to, gives), off_stats(r, k), y), bump_off(r, k, R.and_r(owns(k, to, gives), off_stats(r, k), y)))

def ins_off(yes: Bool, +x: B.Stat, +e: B.Stat, +rest: +List<B.Stat>, more: Unit -> +List<B.Stat>, +k: Eye, +a: Yes(off_stat(x, k)), +y: Yes(off_stats(e <> rest, k)), z: Yes(off_stats(more(Unit{}), k))) -> Yes(off_stats(B.ins(yes, x, e, rest, more), k)):
  match yes:
    case True{}:
      stat_cons(x, e <> rest, k, a, y)
    case False{}:
      +m = {more(Unit{}) : +List<B.Stat>}
      stat_cons(e, m, k, stat_first(e, rest, k, y), z)

def insert_off(+full: Nat, +x: B.Stat, ss: +List<B.Stat>, +k: Eye, +a: Yes(off_stat(x, k)), +y: Yes(off_stats(ss, k))) -> Yes(off_stats(G.insert(full, x, ss), k)):
  match ss:
    case Nil{}:
      stat_cons(x, Nil{}, k, a, {==})
    case Con{+e, +r}:
      ins_off(G.before(full, x, e), x, e, r, u => G.insert(full, x, r), k, a, y, insert_off(full, x, r, k, a, stat_rest(e, r, k, y)))

def sort_off(+full: Nat, ss: +List<B.Stat>, +acc: +List<B.Stat>, +k: Eye, +y: Yes(off_stats(ss, k)), +z: Yes(off_stats(acc, k))) -> Yes(off_stats(G.sort(full, ss, acc), k)):
  match ss:
    case Nil{}:
      z
    case Con{+s, +r}:
      sort_off(full, r, G.insert(full, s, acc), k, stat_rest(s, r, k, y), insert_off(full, s, acc, k, stat_first(s, r, k, y), z))

def first_off(yes: Bool, +s: B.Stat, rest: Unit -> Maybe<&2, B.Stat>, +k: Eye, x: Yes(off_stat(s, k)), y: Yes(off_maybe(rest(Unit{}), k))) -> Yes(off_maybe(B.first_if(yes, s, rest), k)):
  match yes:
    case True{}:
      x
    case False{}:
      y

def taker_off(ss: +List<B.Stat>, +k: Eye, +y: Yes(off_stats(ss, k))) -> Yes(off_maybe(B.first_taker(ss), k)):
  match ss:
    case Nil{}:
      {==}
    case Con{+s, +r}:
      first_off(B.takes_of(s), s, u => B.first_taker(r), k, stat_first(s, r, k, y), taker_off(r, k, stat_rest(s, r, k, y)))

def or_not_self(b: Bool) -> Yes(Bool.or(Bool.not(b), b)):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def stats_off(ps: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +item: Nat, +gr: G.Grain) -> Yes(off_stats(G.stats(ps, parts, cells, me, item, gr), Eye{parts, cells, item})):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, used}, +r}:
      +k = {Eye{parts, cells, item} : Eye}
      +gv = {G.gives_at(List.get(&2, G.Part, parts, to), List.get(&2, G.Cell, cells, to), item) : Bool}
      R.and_i(owns(k, to, gv), off_stats(G.stats(r, parts, cells, me, item, gr), k), or_not_self(gv), stats_off(r, parts, cells, me, item, gr))

def off_chosen(c: Maybe<&2, G.Chosen>, +parts: +List<G.Part>, +cells: +List<G.Cell>) -> Bool:
  match c:
    case None{}:
      True{}
    case Some{G.Chosen{item, ss}}:
      off_stats(ss, Eye{parts, cells, item})

def chosen_off(yes: Bool, +item: Nat, +ss: +List<B.Stat>, +parts: +List<G.Part>, +cells: +List<G.Cell>, y: Yes(off_stats(ss, Eye{parts, cells, item}))) -> Yes(off_chosen(G.chosen(yes, item, ss), parts, cells)):
  match yes:
    case True{}:
      y
    case False{}:
      {==}

def try_off(+ps: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +item: Nat, +gr: G.Grain) -> Yes(off_chosen(G.try(ps, parts, cells, me, item, gr), parts, cells)):
  chosen_off(B.distinct(G.stats(ps, parts, cells, me, item, gr), False{}, False{}), item, G.stats(ps, parts, cells, me, item, gr), parts, cells, stats_off(ps, parts, cells, me, item, gr))

def or_try_off(a: Maybe<&2, G.Chosen>, b: Unit -> Maybe<&2, G.Chosen>, +parts: +List<G.Part>, +cells: +List<G.Cell>, x: Yes(off_chosen(a, parts, cells)), y: Yes(off_chosen(b(Unit{}), parts, cells))) -> Yes(off_chosen(G.or_try(a, b), parts, cells)):
  match a:
    case Some{c}:
      x
    case None{}:
      y

def seek_item_off(n: Nat, +i: Nat, +kinds: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +gr: G.Grain) -> Yes(off_chosen(G.seek_item(n, i, kinds, ps, parts, cells, me, gr), parts, cells)):
  match n:
    case 0n:
      {==}
    case 1n++m:
      or_try_off(G.try(ps, parts, cells, me, i, gr), u => G.seek_item(m, G.wrapped(i, kinds), kinds, ps, parts, cells, me, gr), parts, cells, try_off(ps, parts, cells, me, i, gr), seek_item_off(m, G.wrapped(i, kinds), kinds, ps, parts, cells, me, gr))

def choose_off(set: Maybe<&2, Nat>, +last: Nat, +kinds: Nat, +ps: +List<B.Partner>, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Nat, +gr: G.Grain) -> Yes(off_chosen(G.choose(set, last, kinds, ps, parts, cells, me, gr), parts, cells)):
  match set:
    case Some{+item}:
      try_off(ps, parts, cells, me, item, gr)
    case None{}:
      seek_item_off(kinds, G.wrapped(last, kinds), kinds, ps, parts, cells, me, gr)

def giver_has(s: Maybe<&2, B.Stat>, +k: Eye) -> Bool:
  match s:
    case None{}:
      True{}
    case Some{B.Stat{+to, dir, used, load, gives, takes}}:
      has_it(k, to)

def last_off(later: Maybe<&2, B.Stat>, s: B.Stat, +k: Eye, x: Yes(off_stat(s, k)), y: Yes(giver_has(later, k))) -> Yes(giver_has(B.last_if(later, B.gives_of(s), s), k)):
  match later s:
    case Some{v} s:
      y
    case None{} B.Stat{+to, dir, used, load, True{}, takes}:
      x
    case None{} B.Stat{+to, dir, used, load, False{}, takes}:
      {==}

def giver_off(ss: +List<B.Stat>, +k: Eye, +y: Yes(off_stats(ss, k))) -> Yes(giver_has(B.last_giver(ss), k)):
  match ss:
    case Nil{}:
      {==}
    case Con{+s, +r}:
      last_off(B.last_giver(r), s, k, stat_first(s, r, k, y), giver_off(r, k, stat_rest(s, r, k, y)))

def not_none(n: Nat, y: Yes(Bool.not(Nat.is_eq(n, 0n)))) -> Yes(G.needed(n)):
  match n:
    case 0n:
      y
    case 1n+p:
      {==}

def tray_has(same: Bool, n: Nat, y: Yes(Bool.not(Nat.is_eq(B.count_if(same, n), 0n)))) -> Yes(Bool.and(same, G.needed(n))):
  match same:
    case True{}:
      not_none(n, y)
    case False{}:
      y

def gives_offers(p: Maybe<&2, G.Part>, c: Maybe<&2, G.Cell>, +item: Nat, +y: Yes(G.gives_at(p, c, item))) -> Yes(H.offers_at(c, item)):
  match p:
    case Some{G.Stack{+dock, front, near}}:
      match c:
        case Some{G.Tray{+last, +n, full, cool, warm, turn}}:
          tray_has(G.is_item(last, item), n, R.and_r(Bool.not(B.loads(dock)), Bool.not(Nat.is_eq(G.tray_count(last, n, item), 0n)), y))
        case Some{G.Craft{+m, +held, +p, +turn}}:
          Empty.absurd(Yes(G.needed(G.nth0(held, item))), M.clash(y))
        case None{}:
          y
        case Some{G.Belt{+load, +low, +nap}}:
          y
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          y
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          y
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          y
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          y
        case Some{G.Lift{+tm, +ls, +pp}}:
          y
        case Some{G.Still{}}:
          y
    case None{}:
      match c:
        case Some{G.Craft{+m, +held, +p, +turn}}:
          not_none(G.nth0(held, item), y)
        case Some{G.Tray{+last, +n, +full, +cool, +warm, +turn}}:
          Empty.absurd(Yes(H.has_last(last, n, item)), M.clash(y))
        case None{}:
          y
        case Some{G.Belt{+load, +low, +nap}}:
          y
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          y
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          y
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          y
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          y
        case Some{G.Lift{+tr, +ls, +pp}}:
          y
        case Some{G.Still{}}:
          y
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
      match c:
        case Some{G.Craft{+m, +held, +p, +turn}}:
          not_none(G.nth0(held, item), y)
        case Some{G.Tray{+last, +n, +full, +cool, +warm, +turn}}:
          Empty.absurd(Yes(H.has_last(last, n, item)), M.clash(y))
        case None{}:
          y
        case Some{G.Belt{+load, +low, +nap}}:
          y
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          y
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          y
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          y
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          y
        case Some{G.Lift{+tr, +ls, +pp}}:
          y
        case Some{G.Still{}}:
          y
    case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
      match c:
        case Some{G.Craft{+m, +held, +p, +turn}}:
          not_none(G.nth0(held, item), y)
        case Some{G.Tray{+last, +n, +full, +cool, +warm, +turn}}:
          Empty.absurd(Yes(H.has_last(last, n, item)), M.clash(y))
        case None{}:
          y
        case Some{G.Belt{+load, +low, +nap}}:
          y
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          y
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          y
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          y
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          y
        case Some{G.Lift{+tr, +ls, +pp}}:
          y
        case Some{G.Still{}}:
          y
    case Some{G.Hub{+nr}}:
      match c:
        case Some{G.Craft{+m, +held, +p, +turn}}:
          not_none(G.nth0(held, item), y)
        case Some{G.Tray{+last, +n, +full, +cool, +warm, +turn}}:
          Empty.absurd(Yes(H.has_last(last, n, item)), M.clash(y))
        case None{}:
          y
        case Some{G.Belt{+load, +low, +nap}}:
          y
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          y
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          y
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          y
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          y
        case Some{G.Lift{+tr, +ls, +pp}}:
          y
        case Some{G.Still{}}:
          y
    case Some{G.Cross{+nr}}:
      match c:
        case Some{G.Craft{+m, +held, +p, +turn}}:
          not_none(G.nth0(held, item), y)
        case Some{G.Tray{+last, +n, +full, +cool, +warm, +turn}}:
          Empty.absurd(Yes(H.has_last(last, n, item)), M.clash(y))
        case None{}:
          y
        case Some{G.Belt{+load, +low, +nap}}:
          y
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          y
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          y
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          y
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          y
        case Some{G.Lift{+tr, +ls, +pp}}:
          y
        case Some{G.Still{}}:
          y
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
      match c:
        case Some{G.Craft{+m, +held, +p, +turn}}:
          not_none(G.nth0(held, item), y)
        case Some{G.Tray{+last, +n, +full, +cool, +warm, +turn}}:
          Empty.absurd(Yes(H.has_last(last, n, item)), M.clash(y))
        case None{}:
          y
        case Some{G.Belt{+load, +low, +nap}}:
          y
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          y
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          y
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          y
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          y
        case Some{G.Lift{+tr, +ls, +pp}}:
          y
        case Some{G.Still{}}:
          y
    case Some{G.Gate{+kd, +it, +nr}}:
      match c:
        case Some{G.Craft{+m, +held, +p, +turn}}:
          not_none(G.nth0(held, item), y)
        case Some{G.Tray{+last, +n, +full, +cool, +warm, +turn}}:
          Empty.absurd(Yes(H.has_last(last, n, item)), M.clash(y))
        case None{}:
          y
        case Some{G.Belt{+load, +low, +nap}}:
          y
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          y
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          y
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          y
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          y
        case Some{G.Lift{+tr, +ls, +pp}}:
          y
        case Some{G.Still{}}:
          y
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
      match c:
        case Some{G.Craft{+m, +held, +p, +turn}}:
          not_none(G.nth0(held, item), y)
        case Some{G.Tray{+last, +n, +full, +cool, +warm, +turn}}:
          Empty.absurd(Yes(H.has_last(last, n, item)), M.clash(y))
        case None{}:
          y
        case Some{G.Belt{+load, +low, +nap}}:
          y
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          y
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          y
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          y
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          y
        case Some{G.Lift{+tr, +ls, +pp}}:
          y
        case Some{G.Still{}}:
          y
    case Some{G.Sink{+gl}}:
      match c:
        case Some{G.Craft{+m, +held, +p, +turn}}:
          not_none(G.nth0(held, item), y)
        case Some{G.Tray{+last, +n, +full, +cool, +warm, +turn}}:
          Empty.absurd(Yes(H.has_last(last, n, item)), M.clash(y))
        case None{}:
          y
        case Some{G.Belt{+load, +low, +nap}}:
          y
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          y
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          y
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          y
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          y
        case Some{G.Lift{+tr, +ls, +pp}}:
          y
        case Some{G.Still{}}:
          y
    case Some{G.Fixed{}}:
      match c:
        case Some{G.Craft{+m, +held, +p, +turn}}:
          not_none(G.nth0(held, item), y)
        case Some{G.Tray{+last, +n, +full, +cool, +warm, +turn}}:
          Empty.absurd(Yes(H.has_last(last, n, item)), M.clash(y))
        case None{}:
          y
        case Some{G.Belt{+load, +low, +nap}}:
          y
        case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
          y
        case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
          y
        case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
          y
        case Some{G.Flips{+e1, +n1, +w1, +s1}}:
          y
        case Some{G.Lift{+tr, +ls, +pp}}:
          y
        case Some{G.Still{}}:
          y

# ---- Taking one out ----

def all_lose(+k: FF.Orb, +old: Maybe<&2, G.Cell>, got: Maybe<&2, G.Cell>, +a: Nat) -> Bool:
  match got:
    case None{}:
      False{}
    case Some{+c}:
      D.loses(k, old, c, a)

def stack_less(+k: FF.Orb, last: Maybe<&2, Nat>, n: Nat, +item: Nat, +y: Yes(H.has_last(last, n, item))) -> Le(Nat.add(D.in_stack(k, last, Nat.sub(n, 1n)), D.wt(k, item)), D.in_stack(k, last, n)):
  match last n:
    case None{} n:
      Empty.absurd(Le(Nat.add(0n, D.wt(k, item)), 0n), M.clash(y))
    case Some{+i} 0n:
      Empty.absurd(Le(Nat.add(0n, D.wt(k, item)), 0n), M.clash(R.and_r(Nat.is_eq(i, item), False{}, y)))
    case Some{+i} 1n++p:
      %A.eq_of_is_eq(i, item, R.and_l(Nat.is_eq(i, item), True{}, y)) : Le(Nat.add(Nat.mul(Nat.sub(p, 0n), D.wt(k, i)), D.wt(k, _)), Nat.add(D.wt(k, i), Nat.mul(p, D.wt(k, i))))
      %Equal.sym(Nat, Nat.sub(p, 0n), p, K.sub_none(p)) : Le(Nat.add(Nat.mul(_, D.wt(k, i)), D.wt(k, i)), Nat.add(D.wt(k, i), Nat.mul(p, D.wt(k, i))))
      U.plain([D.wt(k, i), Nat.mul(p, D.wt(k, i))], U.P{U.V{1n}, U.V{0n}}, U.P{U.V{0n}, U.V{1n}}, {==})

def one_less(+k: FF.Orb, c: Maybe<&2, G.Cell>, +item: Nat, +y: Yes(H.offers_at(c, item))) -> Yes(all_lose(k, c, G.less_one(c, item), D.wt(k, item))):
  match c:
    case Some{G.Craft{+m, +held, +p, +turn}}:
      U.by([D.in_store(k, G.less_at(held, item)), D.in_store(k, held), D.made(k, p), D.wt(k, item)], U.P{U.P{U.V{0n}, U.V{2n}}, U.V{3n}}, U.P{U.V{1n}, U.V{2n}}, U.P{U.V{0n}, U.V{3n}}, U.V{1n}, {==}, K.less(k, held, item, y))
    case Some{G.Tray{+last, +n, full, cool, warm, turn}}:
      stack_less(k, last, n, item, y)
    case None{}:
      Empty.absurd(Yes(all_lose(k, None{}, G.less_one(None{}, item), D.wt(k, item))), M.clash(y))
    case Some{G.Belt{+load, +low, +nap}}:
      Empty.absurd(Yes(all_lose(k, Some{G.Belt{load, low, nap}}, G.less_one(Some{G.Belt{load, low, nap}}, item), D.wt(k, item))), M.clash(y))
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      Empty.absurd(Yes(all_lose(k, Some{G.Held{it, fr, gt, ag, ts}}, G.less_one(Some{G.Held{it, fr, gt, ag, ts}}, item), D.wt(k, item))), M.clash(y))
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(all_lose(k, Some{G.Lanes{sn, e1, n1, w1, s1}}, G.less_one(Some{G.Lanes{sn, e1, n1, w1, s1}}, item), D.wt(k, item))), M.clash(y))
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      Empty.absurd(Yes(all_lose(k, Some{G.Stock{hd, tk, tn, bf, ct, hh}}, G.less_one(Some{G.Stock{hd, tk, tn, bf, ct, hh}}, item), D.wt(k, item))), M.clash(y))
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      Empty.absurd(Yes(all_lose(k, Some{G.Flips{e1, n1, w1, s1}}, G.less_one(Some{G.Flips{e1, n1, w1, s1}}, item), D.wt(k, item))), M.clash(y))
    case Some{G.Lift{+tm, +ls, +pp}}:
      Empty.absurd(Yes(all_lose(k, Some{G.Lift{tm, ls, pp}}, G.less_one(Some{G.Lift{tm, ls, pp}}, item), D.wt(k, item))), M.clash(y))
    case Some{G.Still{}}:
      Empty.absurd(Yes(all_lose(k, Some{G.Still{}}, G.less_one(Some{G.Still{}}, item), D.wt(k, item))), M.clash(y))

def put_less(+k: FF.Orb, +u: D.Crew, +x: Maybe<&2, Nat>, +j: Nat, +c: G.Cell, w: G.Work, +a: Nat, +y: Yes(D.loses(k, List.get(&2, G.Cell, G.cells_of(w), j), c, a)), +f: Yes(F.off(j, x))) ->
    Yes(Bool.and(Nat.is_le(Nat.add(D.sum(k, u, G.put(j, c, False{}, w), x), a), D.sum(k, u, w, x)), Nat.is_le(D.order(u, G.put(j, c, False{}, w)), D.order(u, w)))):
  match w:
    case G.Work{+cells, +done, +todo, +sold, wrong, lost}:
      +s = {Nat.mul(sold, D.ticks(k)) : Nat}
      +q = {Nat.mul(D.count(k), D.turns(u, todo)) : Nat}
      +n = {D.total(k, List.set(&2, G.Cell, cells, j, c), x) : Nat}
      +m = {D.total(k, cells, x) : Nat}
      +z = {Nat.add(D.turns(u, done), D.turns(u, todo)) : Nat}
      R.and_i(Nat.is_le(Nat.add(Nat.add(s, Nat.add(n, q)), a), Nat.add(s, Nat.add(m, q))), Nat.is_le(z, z),
        U.by([s, n, m, q, a], U.P{U.P{U.V{0n}, U.P{U.V{1n}, U.V{3n}}}, U.V{4n}}, U.P{U.V{0n}, U.P{U.V{2n}, U.V{3n}}}, U.P{U.V{1n}, U.V{4n}}, U.V{2n}, {==}, D.set_loses(k, cells, j, x, c, a, y, f)), A.le_refl(z))

def stored_less(+k: FF.Orb, +u: D.Crew, +x: Maybe<&2, Nat>, got: Maybe<&2, G.Cell>, +j: Nat, +w: G.Work, +a: Nat, +y: Yes(all_lose(k, List.get(&2, G.Cell, G.cells_of(w), j), got, a)), +f: Yes(F.off(j, x))) ->
    Yes(Bool.and(Nat.is_le(Nat.add(D.sum(k, u, G.stored(got, False{}, Some{j}, w), x), a), D.sum(k, u, w, x)), Nat.is_le(D.order(u, G.stored(got, False{}, Some{j}, w)), D.order(u, w)))):
  match got:
    case None{}:
      Empty.absurd(Yes(Bool.and(Nat.is_le(Nat.add(D.sum(k, u, G.lose(w), x), a), D.sum(k, u, w, x)), Nat.is_le(D.order(u, G.lose(w)), D.order(u, w)))), M.clash(y))
    case Some{+c}:
      put_less(k, u, x, j, c, w, a, y, f)

# The unloader itself, at x, has nothing to give.
def apart_go(b: Bool, +x: Nat, +j: Nat, +cs: +List<G.Cell>, +g: Nat, e: {Nat.is_eq(x, j) == b : Bool}, y: Yes(H.offers_at(List.get(&2, G.Cell, cs, j), g)), n: Yes(Bool.not(H.offers_at(List.get(&2, G.Cell, cs, x), g)))) -> Yes(Bool.not(b)):
  match b:
    case False{}:
      {==}
    case True{}:
      Empty.absurd(Yes(False{}), R.not_both(H.offers_at(List.get(&2, G.Cell, cs, j), g), y,
        (%A.eq_of_is_eq(x, j, e) : Yes(Bool.not(H.offers_at(List.get(&2, G.Cell, cs, _), g))); n)))

def nothing(c: Maybe<&2, G.Cell>) -> Bool:
  match c:
    case Some{G.Craft{m, held, p, turn}}:
      False{}
    case Some{G.Tray{last, n, full, cool, warm, turn}}:
      False{}
    case o:
      True{}

def nothing_offers(c: Maybe<&2, G.Cell>, +g: Nat, y: Yes(nothing(c))) -> Yes(Bool.not(H.offers_at(c, g))):
  match c:
    case Some{G.Craft{+m, +held, +p, +turn}}:
      Empty.absurd(Yes(Bool.not(G.needed(G.nth0(held, g)))), M.clash(y))
    case Some{G.Tray{+last, +n, +full, +cool, +warm, +turn}}:
      Empty.absurd(Yes(Bool.not(H.has_last(last, n, g))), M.clash(y))
    case None{}:
      {==}
    case Some{G.Belt{+load, +low, +nap}}:
      {==}
    case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
      {==}
    case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
      {==}
    case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
      {==}
    case Some{G.Flips{+e1, +n1, +w1, +s1}}:
      {==}
    case Some{G.Lift{+tm, +ls, +pp}}:
      {==}
    case Some{G.Still{}}:
      {==}

def apart(x: Maybe<&2, Nat>, +j: Nat, +cs: +List<G.Cell>, +g: Nat, y: Yes(H.offers_at(List.get(&2, G.Cell, cs, j), g)), n: Yes(nothing(G.cell_at(cs, x)))) -> Yes(F.off(j, x)):
  match x:
    case None{}:
      {==}
    case Some{+i}:
      apart_go(Nat.is_eq(i, j), i, j, cs, g, {==}, y, nothing_offers(List.get(&2, G.Cell, cs, i), g, n))

# ---- Unloaders ----

def lifted_ok(+o: D.Box, got: Maybe<&2, G.Work>, +from: Nat, +to: Nat, +item: Nat, +ss: +List<B.Stat>, +now: U32, +full: U32, +w: G.Work, +a: Nat, y: D.Fits(o, w, a), +z: Yes(H.gone(D.orb(o), D.crew(o), D.left_out(o), got, w, D.wt(D.orb(o), item))), +s: Yes(H.gone_stays(got, from, item)), +f: Yes(F.off(from, D.left_out(o)))) ->
    O.Ok(G.lifted(got, from, to, item, ss, now, full, w), o, a):
  match got:
    case None{}:
      D.on(o, w, G.lose(w), 0n, a, y, D.lost(D.orb(o), D.crew(o), D.left_out(o), w, 0n))
    case Some{+v}:
      +c = {G.less_one(G.cell_at(G.cells_of(v), Some{from}), item) : Maybe<&2, G.Cell>}
      +v2 = {G.stored(c, False{}, Some{from}, v) : G.Work}
      +l = {stored_less(D.orb(o), D.crew(o), D.left_out(o), c, from, v, D.wt(D.orb(o), item), one_less(D.orb(o), List.get(&2, G.Cell, G.cells_of(v), from), item, s), f) :
        Yes(Bool.and(Nat.is_le(Nat.add(D.sum(D.orb(o), D.crew(o), v2, D.left_out(o)), D.wt(D.orb(o), item)), D.sum(D.orb(o), D.crew(o), v, D.left_out(o))), Nat.is_le(D.order(D.crew(o), v2), D.order(D.crew(o), v))))}
      +s2 = {D.sum(D.orb(o), D.crew(o), v2, D.left_out(o)) : Nat}
      +s1 = {D.sum(D.orb(o), D.crew(o), v, D.left_out(o)) : Nat}
      +s0 = {D.sum(D.orb(o), D.crew(o), w, D.left_out(o)) : Nat}
      +t = {D.wt(D.orb(o), item) : Nat}
      +o2 = {D.order(D.crew(o), v2) : Nat}
      +o1 = {D.order(D.crew(o), v) : Nat}
      +o0 = {D.order(D.crew(o), w) : Nat}
      D.on(o, w, v2, 0n, a, y, R.and_i(Nat.is_le(s2, Nat.add(s0, 0n)), Nat.is_le(o2, o0),
        U.by([s2, s0, t], U.V{0n}, U.P{U.V{1n}, U.O{}}, U.P{U.V{0n}, U.V{2n}}, U.P{U.V{1n}, U.V{2n}}, {==}, A.le_trans(Nat.add(s2, t), s1, Nat.add(s0, t), R.and_l(Nat.is_le(Nat.add(s2, t), s1), Nat.is_le(o2, o1), l), R.and_l(Nat.is_le(s1, Nat.add(s0, t)), Nat.is_le(o1, o0), z))),
        A.le_trans(o2, o1, o0, R.and_r(Nat.is_le(Nat.add(s2, t), s1), Nat.is_le(o2, o1), l), R.and_r(Nat.is_le(s1, Nat.add(s0, t)), Nat.is_le(o1, o0), z))))

def moving_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, yes: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: Nat, +ss: +List<B.Stat>, +now: U32, +full: U32, +i: Nat, +w: G.Work, +a: Nat, y: D.Fits(o, w, a), +ne: Yes(nothing(G.cell_at(G.cells_of(w), D.left_out(o)))), +h: Yes(H.offers_at(List.get(&2, G.Cell, G.cells_of(w), from), item))) ->
    O.Ok(G.moving(yes, to, dir, from, item, ss, now, full, D.parts_of(D.crew(o)), t, i, w), o, a):
  match yes:
    case True{}:
      lifted_ok(o, G.give(D.parts_of(D.crew(o)), t, Some{to}, dir, B.plain(i), item, w), from, to, item, ss, now, full, w, a, y, H.give_step(D.orb(o), D.crew(o), D.left_out(o), tm, t, Some{to}, dir, B.plain(i), item, w), H.give_stays(D.parts_of(D.crew(o)), t, Some{to}, dir, B.plain(i), item, w, from, item, h),
        apart(D.left_out(o), from, G.cells_of(w), item, h, ne))
    case False{}:
      y

def move_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, to: Maybe<&2, B.Stat>, from: Maybe<&2, B.Stat>, +item: Nat, +ss: +List<B.Stat>, +now: U32, +full: U32, +i: Nat, +w: G.Work, +a: Nat, y: D.Fits(o, w, a), +ne: Yes(nothing(G.cell_at(G.cells_of(w), D.left_out(o)))), +h: Yes(giver_has(from, Eye{D.parts_of(D.crew(o)), G.cells_of(w), item}))) ->
    O.Ok(G.move(to, from, item, ss, now, full, D.parts_of(D.crew(o)), t, i, w), o, a):
  match to from:
    case Some{B.Stat{+tk, +td, tu, +tl, tg, tt}} Some{B.Stat{+fk, fd, fu, +fl, fg, +ft}}:
      moving_ok(o, tm, t, Bool.or(Bool.not(Nat.is_eq(fl, tl)), Bool.not(ft)), tk, td, fk, item, ss, now, full, i, w, a, y, ne, gives_offers(List.get(&2, G.Part, D.parts_of(D.crew(o)), fk), List.get(&2, G.Cell, G.cells_of(w), fk), item, h))
    case None{} from:
      y
    case Some{B.Stat{tk, td, tu, tl, tg, tt}} None{}:
      y

def act_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, c: Maybe<&2, G.Chosen>, +gr: G.Grain, +now: U32, +full: U32, +last: Nat, +ps: +List<B.Partner>, +i: Nat, +w: G.Work, +a: Nat, y: D.Fits(o, w, a), +ne: Yes(nothing(G.cell_at(G.cells_of(w), D.left_out(o)))), +h: Yes(off_chosen(c, D.parts_of(D.crew(o)), G.cells_of(w)))) ->
    O.Ok(G.act(c, gr, now, full, last, ps, D.parts_of(D.crew(o)), t, i, w), o, a):
  match c:
    case None{}:
      y
    case Some{G.Chosen{+item, +ss}}:
      +k = {Eye{D.parts_of(D.crew(o)), G.cells_of(w), item} : Eye}
      +so = {G.sort(G.full_of(gr), B.bump(ss), Nil{}) : +List<B.Stat>}
      move_ok(o, tm, t, B.first_taker(so), B.last_giver(so), item, so, now, full, i, w, a, y, ne, giver_off(so, k, sort_off(G.full_of(gr), B.bump(ss), Nil{}, k, bump_off(ss, k, h), {==})))

def lifting_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, few: Bool, wait: Bool, +set: Maybe<&2, Nat>, +kinds: Nat, +gr: G.Grain, +timer: U32, +now: U32, +full: U32, +last: Nat, +ps: +List<B.Partner>, +i: Nat, +w: G.Work, +a: Nat, y: D.Fits(o, w, a), +ne: Yes(nothing(G.cell_at(G.cells_of(w), D.left_out(o))))) ->
    O.Ok(G.lifting(few, wait, set, kinds, gr, timer, now, full, last, ps, D.parts_of(D.crew(o)), t, i, w), o, a):
  match few wait:
    case True{} wait:
      y
    case False{} True{}:
      y
    case False{} False{}:
      act_ok(o, tm, t, G.choose(set, last, kinds, ps, D.parts_of(D.crew(o)), G.cells_of(w), i, gr), gr, now, full, last, ps, i, w, a, y, ne, choose_off(set, last, kinds, ps, D.parts_of(D.crew(o)), G.cells_of(w), i, gr))

# ---- Plastanium conveyors ----

def stack_none(+k: FF.Orb, last: Maybe<&2, Nat>) -> {D.in_stack(k, last, 0n) == 0n : Nat}:
  match last:
    case None{}:
      {==}
    case Some{i}:
      {==}

# One of n went.
def last_one(+k: FF.Orb, last: Maybe<&2, Nat>, +item: Nat, +p: Nat, y: Yes(G.is_item(last, item))) -> Le(Nat.add(D.wt(k, item), D.in_stack(k, last, p)), D.in_stack(k, last, 1n+p)):
  match last:
    case None{}:
      Empty.absurd(Le(Nat.add(D.wt(k, item), 0n), 0n), M.clash(y))
    case Some{+i}:
      %A.eq_of_is_eq(i, item, y) : Le(Nat.add(D.wt(k, _), Nat.mul(p, D.wt(k, i))), Nat.add(D.wt(k, i), Nat.mul(p, D.wt(k, i))))
      A.le_refl(Nat.add(D.wt(k, i), Nat.mul(p, D.wt(k, i))))

def sent_last(x: Maybe<&2, G.Sent>, last: Maybe<&2, Nat>) -> Bool:
  match x:
    case None{}:
      True{}
    case Some{G.Sent{turn, item, v}}:
      G.is_item(last, item)

def is_same(+i: Nat, +item: Nat, y: Yes(Nat.is_eq(item, i))) -> Yes(Nat.is_eq(i, item)):
  %A.eq_of_is_eq(item, i, y) : Yes(Nat.is_eq(_, item))
  A.is_eq_refl(item)

def no_offer(x: Maybe<&2, G.Sent>, y: Yes(Q.good_sent(x, Q.Store{Nil{}}))) -> Yes(sent_last(x, None{})):
  match x:
    case None{}:
      {==}
    case Some{G.Sent{turn, item, v}}:
      y

def just_last(x: Maybe<&2, G.Sent>, +i: Nat, y: Yes(Q.good_sent(x, Q.Just{i}))) -> Yes(sent_last(x, Some{i})):
  match x:
    case None{}:
      {==}
    case Some{G.Sent{turn, +item, v}}:
      is_same(i, item, y)

def offer_last(last: Maybe<&2, Nat>, +parts: +List<G.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +turn: Nat, +w: G.Work) -> Yes(sent_last(G.unload(parts, t, i, near, turn, G.tray_offer(last), w), last)):
  match last:
    case None{}:
      no_offer(G.unload(parts, t, i, near, turn, G.Offer{Nil{}, B.all_sides(), None{}}, w), Q.emit_good(G.scan(near, turn, parts, G.cells_of(w), B.plain(i), G.Offer{Nil{}, B.all_sides(), None{}}), parts, t, B.plain(i), w, Q.Store{Nil{}},
        Q.scan_good(near, turn, parts, G.cells_of(w), B.plain(i), G.Offer{Nil{}, B.all_sides(), None{}}, Q.Store{Nil{}}, {==})))
    case Some{+it}:
      +of = {G.only(it, None{}) : G.Offer}
      just_last(G.unload(parts, t, i, near, turn, of, w), it, Q.emit_good(G.scan(near, turn, parts, G.cells_of(w), B.plain(i), of), parts, t, B.plain(i), w, Q.Just{it}, Q.scan_good(near, turn, parts, G.cells_of(w), B.plain(i), of, Q.Just{it}, R.and_i(Nat.is_eq(it, it), True{}, A.is_eq_refl(it), {==}))))

def tray_done_ok(+o: D.Box, done: Bool, +j: Nat, +v: G.Work, more: Nat -> G.Work -> G.Moved, +a: Nat, +y: D.Fits(o, v, a), z: O.Ok(more(j, v), o, a)) -> O.Ok(G.tray_done(done, j, v, more), o, a):
  match done:
    case True{}:
      y
    case False{}:
      z

def poured_ok(+o: D.Box, out: Maybe<&2, G.Sent>, +last: Maybe<&2, Nat>, +p: Nat, +turn: Nat, +w: G.Work, more: Nat -> G.Work -> G.Moved, +a: Nat, y: D.Fits(o, w, Nat.add(D.in_stack(D.orb(o), last, 1n+p), a)), z: Yes(H.off_to(D.orb(o), D.crew(o), D.left_out(o), out, w)), s: Yes(sent_last(out, last)),
  f: @+j:Nat -> @+v:G.Work -> D.Fits(o, v, Nat.add(D.in_stack(D.orb(o), last, p), a)) -> O.Ok(more(j, v), o, a)) -> O.Ok(G.poured(out, last, 1n+p, turn, w, more), o, a):
  match out:
    case None{}:
      y
    case Some{G.Sent{+j, +item, +v}}:
      +l = {last_one(D.orb(o), last, item, p, s) : Le(Nat.add(D.wt(D.orb(o), item), D.in_stack(D.orb(o), last, p)), D.in_stack(D.orb(o), last, 1n+p))}
      +y2 = {O.pass(o, w, v, D.wt(D.orb(o), item), Nat.add(D.in_stack(D.orb(o), last, p), a), Nat.add(D.in_stack(D.orb(o), last, 1n+p), a), y,
        U.by([D.wt(D.orb(o), item), D.in_stack(D.orb(o), last, p), D.in_stack(D.orb(o), last, 1n+p), a], U.P{U.V{0n}, U.P{U.V{1n}, U.V{3n}}}, U.P{U.V{2n}, U.V{3n}}, U.P{U.V{0n}, U.V{1n}}, U.V{2n}, {==}, l), z) : D.Fits(o, v, Nat.add(D.in_stack(D.orb(o), last, p), a))}
      tray_done_ok(o, Nat.is_eq(1n+p, 1n), j, v, more, a, D.shift(o, v, Nat.add(D.in_stack(D.orb(o), last, p), a), a, y2, A.le_add_l(D.in_stack(D.orb(o), last, p), a)), f(j, v, y2))

def pour_out_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, n: Nat, +last: Maybe<&2, Nat>, +turn: Nat, +i: Nat, +near: +List<B.Way>, +w: G.Work, +a: Nat, y: D.Fits(o, w, Nat.add(D.in_stack(D.orb(o), last, n), a))) -> O.Ok(G.pour_out(n, last, n, turn, D.parts_of(D.crew(o)), t, i, near, w), o, a):
  match n:
    case 0n:
      y
    case 1n++p:
      poured_ok(o, G.unload(D.parts_of(D.crew(o)), t, i, near, turn, G.tray_offer(last), w), last, p, turn, w, j => v => G.pour_out(p, last, Nat.sub(1n+p, 1n), j, D.parts_of(D.crew(o)), t, i, near, v), a, y, H.unload_step(D.orb(o), D.crew(o), D.left_out(o), tm, t, i, near, turn, G.tray_offer(last), w), offer_last(last, D.parts_of(D.crew(o)), t, i, near, turn, w),
        +j => +v => z => %Equal.sym(Nat, Nat.sub(p, 0n), p, K.sub_none(p)) : O.Ok(G.pour_out(p, last, _, j, D.parts_of(D.crew(o)), t, i, near, v), o, a)
          pour_out_ok(o, tm, t, p, last, j, i, near, v, a, z))

def empty_adds(+k: FF.Orb, +l2: Maybe<&2, Nat>, c2: Nat, +cool: Nat, +warm: Nat, +t2: Nat, +last: Maybe<&2, Nat>, +n: Nat, +c: Nat, +d: Nat, +f: Nat, h: Yes(Nat.is_eq(c2, 0n))) -> Yes(D.adds(k, Some{G.Tray{l2, c2, False{}, cool, warm, t2}}, G.Tray{last, Nat.add(c2, n), True{}, c, d, f}, D.in_stack(k, last, n))):
  match c2:
    case 0n:
      A.le_add_l(D.in_stack(k, l2, 0n), D.in_stack(k, last, n))
    case 1n+p:
      Empty.absurd(Yes(D.adds(k, Some{G.Tray{l2, 1n+p, False{}, cool, warm, t2}}, G.Tray{last, Nat.add(1n+p, n), True{}, c, d, f}, D.in_stack(k, last, n))), M.clash(h))

def pass_to_ok(+o: D.Box, front: Maybe<&2, Nat>, part: Maybe<&2, G.Part>, cell: Maybe<&2, G.Cell>, +last: Maybe<&2, Nat>, +n: Nat, +warm: Nat, +turn: Nat, +w: G.Work, +a: Nat, y: D.Fits(o, w, Nat.add(D.in_stack(D.orb(o), last, n), a)),
  +e2: {G.cell_at(G.cells_of(w), front) == cell : Maybe<&2, G.Cell>}, +fc: Yes(FF.fits_at(None{}, cell, D.orb(o)))) -> O.Ok(G.pass_to(front, part, cell, last, n, warm, turn, w), o, a):
  match front:
    case None{}:
      y
    case Some{+j}:
      match part:
        case Some{G.Stack{d2, f2, n2}}:
          match cell:
            case Some{G.Tray{l2, +c2, True{}, cool2, warm2, +t2}}:
              y
            case Some{G.Tray{+l2, +c2, False{}, +cool2, +warm2, +t2}}:
              +c = {G.Tray{last, Nat.add(c2, n), True{}, 16n, 0n, t2} : G.Cell}
              D.on(o, w, G.put(j, c, False{}, w), D.in_stack(D.orb(o), last, n), Nat.add(D.in_stack(D.orb(o), last, 0n), a),
                (%Equal.sym(Nat, D.in_stack(D.orb(o), last, 0n), 0n, stack_none(D.orb(o), last)) : D.Fits(o, w, Nat.add(D.in_stack(D.orb(o), last, n), Nat.add(_, a))); y),
                D.put_step(D.orb(o), D.crew(o), D.left_out(o), j, c, False{}, w, D.in_stack(D.orb(o), last, n),
                  (%Equal.sym(Maybe<&2, G.Cell>, List.get(&2, G.Cell, G.cells_of(w), j), Some{G.Tray{l2, c2, False{}, cool2, warm2, t2}}, e2) : Yes(D.adds(D.orb(o), _, c, D.in_stack(D.orb(o), last, n))); empty_adds(D.orb(o), l2, c2, cool2, warm2, t2, last, n, 16n, 0n, t2, fc)), {==}))
            case None{}:
              y
            case Some{G.Belt{+load, +low, +nap}}:
              y
            case Some{G.Craft{+mk, +hd, +pg, +tn}}:
              y
            case Some{G.Held{+it, +fr, +gt, +ag, +ts}}:
              y
            case Some{G.Lanes{+sn, +e1, +n1, +w1, +s1}}:
              y
            case Some{G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}}:
              y
            case Some{G.Flips{+e1, +n1, +w1, +s1}}:
              y
            case Some{G.Lift{+tm, +ls, +pp}}:
              y
            case Some{G.Still{}}:
              y
        case None{}:
          y
        case Some{G.Track{+sp, +ar, +ro, +fr, +al}}:
          y
        case Some{G.Oven{+pw, +lt, +gn, +fu, +nr}}:
          y
        case Some{G.Hub{+nr}}:
          y
        case Some{G.Cross{+nr}}:
          y
        case Some{G.Span{+ph, +pw, +tt, +op, +nr}}:
          y
        case Some{G.Gate{+kd, +it, +nr}}:
          y
        case Some{G.Lifter{+it, +ks, +gr, +un, +fu}}:
          y
        case Some{G.Sink{+gl}}:
          y
        case Some{G.Fixed{}}:
          y

def seen_any(front: Maybe<&2, Nat>, +cs: +List<G.Cell>, +k: FF.Orb, y: Yes(FF.clean(cs, k))) -> Yes(FF.fits_at(None{}, G.cell_at(cs, front), k)):
  match front:
    case None{}:
      {==}
    case Some{+j}:
      FF.seen_any(cs, j, None{}, k, y)

def pass_on_ok(+o: D.Box, go: Bool, +front: Maybe<&2, Nat>, +last: Maybe<&2, Nat>, +n: Nat, +warm: Nat, +turn: Nat, +w: G.Work, +a: Nat, y: D.Fits(o, w, Nat.add(D.in_stack(D.orb(o), last, n), a)), +fc: Yes(FF.clean(G.cells_of(w), D.orb(o)))) -> O.Ok(G.pass_on(go, front, last, n, warm, turn, D.parts_of(D.crew(o)), w), o, a):
  match go:
    case False{}:
      y
    case True{}:
      pass_to_ok(o, front, G.part_at(D.parts_of(D.crew(o)), front), G.cell_at(G.cells_of(w), front), last, n, warm, turn, w, a, y, {==}, seen_any(front, G.cells_of(w), D.orb(o), fc))

def hauling_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, go: Bool, dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, Nat>, +n: Nat, +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +i: Nat, +w: G.Work, +a: Nat, y: D.Fits(o, w, Nat.add(D.in_stack(D.orb(o), last, n), a)), +fc: Yes(FF.clean(G.cells_of(w), D.orb(o)))) ->
    O.Ok(G.hauling(go, dock, front, near, last, n, full, cool, warm, turn, D.parts_of(D.crew(o)), t, i, w), o, a):
  match go dock:
    case False{} dock:
      y
    case True{} B.Unloads{}:
      pour_out_ok(o, tm, t, n, last, turn, i, near, w, a, y)
    case True{} B.Loads{}:
      pass_on_ok(o, Nat.is_lt(9n, n), front, last, n, warm, turn, w, a, y, fc)
    case True{} B.Hauls{}:
      pass_on_ok(o, True{}, front, last, n, warm, turn, w, a, y, fc)

# ---- Every update ----

# n is what a machine's tick counts, or the machine lacks something.
def pays(c: G.Cell, +n: Nat, +k: FF.Orb) -> Bool:
  match c:
    case G.Craft{m, held, p, turn}:
      Bool.or(Bool.not(G.affords(held, G.needs_of(m))), Nat.is_eq(n, D.count(k)))
    case o:
      True{}

def pays_at(part: Maybe<&2, G.Part>, c: G.Cell, +n: Nat, +k: FF.Orb) -> Bool:
  match part:
    case Some{G.Oven{powered, late, gain, full, near}}:
      pays(c, n, k)
    case o:
      True{}

def idle(r: Bool, a: Bool, y: Yes(Bool.not(a))) -> {Bool.and(r, a) == False{} : Bool}:
  match r a:
    case True{} True{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(y))
    case True{} False{}:
      {==}
    case False{} a:
      {==}

def oven_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, r: Bool, +m: G.Maker, +held: +List<Nat>, +p: U32, +turn: Nat, +gain: U32, +full: U32, +i: Nat, +near: +List<B.Way>, +w: G.Work, +n: Nat, +a: Nat, y: D.Fits(o, w, Nat.add(D.mass(D.orb(o), G.Craft{m, held, p, turn}), Nat.add(n, a))),
  +l: Yes(O.beat(U32.is_lt(M.rounded((p + gain : U32)), full), M.rounded((p + gain : U32)), full, D.orb(o), m, D.place(D.ticks(D.orb(o)), p))), +e: {G.count_of(m) == D.count(D.orb(o)) : Nat}, h: Yes(Bool.or(Bool.not(G.affords(held, G.needs_of(m))), Nat.is_eq(n, D.count(D.orb(o)))))) ->
    O.Ok(G.cook(Bool.and(r, G.affords(held, G.needs_of(m))), m, held, p, turn, gain, full, D.parts_of(D.crew(o)), t, i, near, w), o, a):
  +b = {G.affords(held, G.needs_of(m)) : Bool}
  +y1 = {y : D.Fits(o, w, Nat.add(D.mass(D.orb(o), G.Craft{m, held, p, turn}), Nat.add(n, a)))}
  +r1 = {r : Bool}
  T.either(Bool.not(b), Nat.is_eq(n, D.count(D.orb(o))), O.Ok(G.cook(Bool.and(r1, b), m, held, p, turn, gain, full, D.parts_of(D.crew(o)), t, i, near, w), o, a), h,
    z => %Equal.sym(Bool, Bool.and(r1, b), False{}, idle(r1, b, z)) : O.Ok(G.cook(_, m, held, p, turn, gain, full, D.parts_of(D.crew(o)), t, i, near, w), o, a)
      O.ease(G.Moved{G.Craft{m, held, p, turn}, w}, o, Nat.add(n, a), a, y1, A.le_add_l(n, a)),
    z => O.cook_ok(o, tm, t, Bool.and(r1, b), m, held, p, turn, gain, full, i, near, w, a, (%A.eq_of_is_eq(n, D.count(D.orb(o)), z) : D.Fits(o, w, Nat.add(D.mass(D.orb(o), G.Craft{m, held, p, turn}), Nat.add(_, a))); y1), l, e))

def kind_right(k: FF.Orb, +m: G.Maker, km: Yes(FF.is_kind(m, k))) -> Yes(Nat.is_eq(G.makes_of(m), D.goal(k))):
  %O.kind_makes(k, m, km) : Yes(Nat.is_eq(G.makes_of(m), _))
  A.is_eq_refl(G.makes_of(m))

def update_ok(+o: D.Box, +tm: Yes(FF.all_timed(D.parts_of(D.crew(o)), D.orb(o))), +t: B.Tick, part: Maybe<&2, G.Part>, c: G.Cell, +i: Nat, +w: G.Work, +n: Nat, +a: Nat, y: D.Fits(o, w, Nat.add(D.mass(D.orb(o), c), Nat.add(n, a))), +ev: Yes(O.even(D.orb(o))), +tp: Yes(FF.timed(part, D.orb(o))), +fi: Yes(FF.fine(c, D.orb(o))), +fc: Yes(FF.clean(G.cells_of(w), D.orb(o))), h: Yes(pays_at(part, c, n, D.orb(o))),
  +ne: {G.cell_at(G.cells_of(w), D.left_out(o)) == Some{c} : Maybe<&2, G.Cell>}) -> O.Ok(G.update(part, c, D.parts_of(D.crew(o)), t, i, w), o, a):
  match part:
    case None{}:
      O.ease(G.Moved{c, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
    case Some{G.Track{+speed, armored, +rot, +front, +aligned}}:
      match c:
        case G.Belt{+load, +low, +nap}:
          O.roll_ok(o, tm, t, load, nap, speed, G.limit(aligned, front, G.cells_of(w)), B.Lane{i, front, rot}, w, a, O.ease(G.Moved{G.Belt{load, low, nap}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a)))
        case G.Craft{+mk, +hd, +pg, +tn}:
          O.ease(G.Moved{G.Craft{mk, hd, pg, tn}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          O.ease(G.Moved{G.Held{it, fr, gt, ag, ts}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          O.ease(G.Moved{G.Lanes{sn, e1, n1, w1, s1}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          O.ease(G.Moved{G.Stock{hd, tk, tn, bf, ct, hh}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Flips{+e1, +n1, +w1, +s1}:
          O.ease(G.Moved{G.Flips{e1, n1, w1, s1}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Lift{+tm, +ls, +pp}:
          O.ease(G.Moved{G.Lift{tm, ls, pp}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          O.ease(G.Moved{G.Tray{ls, ct, fl, cl, wm, tn}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Still{}:
          O.ease(G.Moved{G.Still{}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
    case Some{G.Oven{+powered, +late, +gain, +full, +near}}:
      match c:
        case G.Craft{+m, +held, +p, +turn}:
          +r = {Bool.and(powered, Bool.and(Bool.or(Bool.not(late), B.warm_of(t)), G.has_room(m, G.nth0(held, G.makes_of(m))))) : Bool}
          +km = {R.and_l(FF.is_kind(m, D.orb(o)), FF.in_time(D.orb(o), p), fi) : Yes(FF.is_kind(m, D.orb(o)))}
          +mk = {kind_right(D.orb(o), m, km) : Yes(Nat.is_eq(G.makes_of(m), D.goal(D.orb(o))))}
          O.dump_ok(o, tm, t, B.fire_of(t), i, near, G.cook(Bool.and(r, G.affords(held, G.needs_of(m))), m, held, p, turn, gain, full, D.parts_of(D.crew(o)), t, i, near, w), a,
            oven_ok(o, tm, t, r, m, held, p, turn, gain, full, i, near, w, n, a, y,
              O.beats(D.orb(o), m, p, gain, full, ev, km, R.and_r(FF.is_kind(m, D.orb(o)), FF.in_time(D.orb(o), p), fi), FF.gain_one(D.orb(o), powered, late, gain, full, near, tp), FF.full_all(D.orb(o), powered, late, gain, full, near, tp)), O.kind_count(D.orb(o), m, km), h),
            O.cook_right(o, tm, t, Bool.and(r, G.affords(held, G.needs_of(m))), m, held, p, turn, gain, full, i, near, w, mk))
        case G.Belt{+load, +low, +nap}:
          O.ease(G.Moved{G.Belt{load, low, nap}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          O.ease(G.Moved{G.Held{it, fr, gt, ag, ts}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          O.ease(G.Moved{G.Lanes{sn, e1, n1, w1, s1}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          O.ease(G.Moved{G.Stock{hd, tk, tn, bf, ct, hh}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Flips{+e1, +n1, +w1, +s1}:
          O.ease(G.Moved{G.Flips{e1, n1, w1, s1}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Lift{+tm, +ls, +pp}:
          O.ease(G.Moved{G.Lift{tm, ls, pp}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          O.ease(G.Moved{G.Tray{ls, ct, fl, cl, wm, tn}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Still{}:
          O.ease(G.Moved{G.Still{}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
    case Some{G.Hub{+near}}:
      match c:
        case G.Held{+held, +from, +gate, +age, +turns}:
          Q.hub_ok(o, tm, t, held, from, gate, age, turns, i, near, w, a, O.ease(G.Moved{G.Held{held, from, gate, age, turns}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a)))
        case G.Belt{+load, +low, +nap}:
          O.ease(G.Moved{G.Belt{load, low, nap}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Craft{+mk, +hd, +pg, +tn}:
          O.ease(G.Moved{G.Craft{mk, hd, pg, tn}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          O.ease(G.Moved{G.Lanes{sn, e1, n1, w1, s1}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          O.ease(G.Moved{G.Stock{hd, tk, tn, bf, ct, hh}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Flips{+e1, +n1, +w1, +s1}:
          O.ease(G.Moved{G.Flips{e1, n1, w1, s1}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Lift{+tm, +ls, +pp}:
          O.ease(G.Moved{G.Lift{tm, ls, pp}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          O.ease(G.Moved{G.Tray{ls, ct, fl, cl, wm, tn}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Still{}:
          O.ease(G.Moved{G.Still{}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
    case Some{G.Cross{+near}}:
      match c:
        case G.Lanes{+sn, +e, +n1, +w2, +s}:
          Q.cross_ok(o, tm, t, sn, e, n1, w2, s, i, near, w, a, O.ease(G.Moved{G.Lanes{sn, e, n1, w2, s}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a)))
        case G.Belt{+load, +low, +nap}:
          O.ease(G.Moved{G.Belt{load, low, nap}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Craft{+mk, +hd, +pg, +tn}:
          O.ease(G.Moved{G.Craft{mk, hd, pg, tn}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          O.ease(G.Moved{G.Held{it, fr, gt, ag, ts}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          O.ease(G.Moved{G.Stock{hd, tk, tn, bf, ct, hh}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Flips{+e1, +n1, +w1, +s1}:
          O.ease(G.Moved{G.Flips{e1, n1, w1, s1}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Lift{+tm, +ls, +pp}:
          O.ease(G.Moved{G.Lift{tm, ls, pp}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          O.ease(G.Moved{G.Tray{ls, ct, fl, cl, wm, tn}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Still{}:
          O.ease(G.Moved{G.Still{}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
    case Some{G.Span{+phase, +powered, +to, +open, +near}}:
      match c:
        case G.Stock{+held, +take, +turn, +buffer, +ct, +had}:
          Q.span_ok(o, tm, t, to, phase, powered, open, near, held, take, turn, buffer, ct, had, i, w, a, O.ease(G.Moved{G.Stock{held, take, turn, buffer, ct, had}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a)))
        case G.Belt{+load, +low, +nap}:
          O.ease(G.Moved{G.Belt{load, low, nap}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Craft{+mk, +hd, +pg, +tn}:
          O.ease(G.Moved{G.Craft{mk, hd, pg, tn}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          O.ease(G.Moved{G.Held{it, fr, gt, ag, ts}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          O.ease(G.Moved{G.Lanes{sn, e1, n1, w1, s1}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Flips{+e1, +n1, +w1, +s1}:
          O.ease(G.Moved{G.Flips{e1, n1, w1, s1}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Lift{+tm, +ls, +pp}:
          O.ease(G.Moved{G.Lift{tm, ls, pp}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          O.ease(G.Moved{G.Tray{ls, ct, fl, cl, wm, tn}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Still{}:
          O.ease(G.Moved{G.Still{}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
    case Some{G.Lifter{+set, +kinds, +grain, +unit, +full}}:
      match c:
        case G.Lift{+timer, +last, +ps}:
          +now = {(timer + unit : U32) : U32}
          lifting_ok(o, tm, t, Nat.is_lt(List.length(&2, B.Partner, ps), 2n), U32.is_lt(now, full), set, kinds, grain, timer, now, full, last, ps, i, w, a, O.ease(G.Moved{G.Lift{timer, last, ps}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a)),
            (%Equal.sym(Maybe<&2, G.Cell>, G.cell_at(G.cells_of(w), D.left_out(o)), Some{G.Lift{timer, last, ps}}, ne) : Yes(nothing(_)); {==}))
        case G.Belt{+load, +low, +nap}:
          O.ease(G.Moved{G.Belt{load, low, nap}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Craft{+mk, +hd, +pg, +tn}:
          O.ease(G.Moved{G.Craft{mk, hd, pg, tn}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          O.ease(G.Moved{G.Held{it, fr, gt, ag, ts}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          O.ease(G.Moved{G.Lanes{sn, e1, n1, w1, s1}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          O.ease(G.Moved{G.Stock{hd, tk, tn, bf, ct, hh}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Flips{+e1, +n1, +w1, +s1}:
          O.ease(G.Moved{G.Flips{e1, n1, w1, s1}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
          O.ease(G.Moved{G.Tray{ls, ct, fl, cl, wm, tn}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Still{}:
          O.ease(G.Moved{G.Still{}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
    case Some{G.Stack{+dock, +front, +near}}:
      match c:
        case G.Tray{+last, +ct, +full, +cool, +warm, +turn}:
          hauling_ok(o, tm, t, Bool.and(full, Nat.is_eq(Nat.sub(cool, 1n), 0n)), dock, front, near, last, ct, full, Nat.sub(cool, 1n), Nat.sub(warm, 1n), turn, i, w, a, O.ease(G.Moved{G.Tray{last, ct, full, cool, warm, turn}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a)), fc)
        case G.Belt{+load, +low, +nap}:
          O.ease(G.Moved{G.Belt{load, low, nap}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Craft{+mk, +hd, +pg, +tn}:
          O.ease(G.Moved{G.Craft{mk, hd, pg, tn}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Held{+it, +fr, +gt, +ag, +ts}:
          O.ease(G.Moved{G.Held{it, fr, gt, ag, ts}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
          O.ease(G.Moved{G.Lanes{sn, e1, n1, w1, s1}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
          O.ease(G.Moved{G.Stock{hd, tk, tn, bf, ct, hh}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Flips{+e1, +n1, +w1, +s1}:
          O.ease(G.Moved{G.Flips{e1, n1, w1, s1}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Lift{+tm, +ls, +pp}:
          O.ease(G.Moved{G.Lift{tm, ls, pp}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
        case G.Still{}:
          O.ease(G.Moved{G.Still{}, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
    case None{}:
      O.ease(G.Moved{c, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
    case Some{G.Gate{+kd, +it, +nr}}:
      O.ease(G.Moved{c, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
    case Some{G.Sink{+gl}}:
      O.ease(G.Moved{c, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
    case Some{G.Fixed{}}:
      O.ease(G.Moved{c, w}, o, Nat.add(n, a), a, y, A.le_add_l(n, a))
