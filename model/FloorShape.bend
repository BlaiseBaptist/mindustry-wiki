import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorFine.bend as FF
import ./FloorStir.bend as ST
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./FloorRoom.bend as R
import ./FloorTouch.bend as T
import ./Machine.bend as M
import ./Ports.bend as P

# WHETHER THE PARTS SUIT THE RULES (FloorStir.tidy) hangs on the kinds of the rules
# only, not on the cells, times and numbers in them (tidy_flat). So what is checked
# once for a print holds in every tick.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# What is known of a cell that stays: which machine it is, if it is one.
def blank(c: G.Cell) -> G.Cell:
  match c:
    case G.Craft{m, held, p, turn}:
      G.Craft{m, Nil{}, 0, 0n}
    case o:
      G.Still{}

def shape(r: ST.Rule) -> ST.Rule:
  match r:
    case ST.Heavy{k, v}:
      ST.Heavy{FF.Orb{0n, 0n, 0n, 0}, 0n}
    case ST.Same{c}:
      ST.Same{blank(c)}
    case ST.Dead{c}:
      ST.Dead{G.Still{}}
    case ST.Wall{d, c}:
      ST.Wall{d, G.Still{}}
    case ST.Fresh{p, n, a, b}:
      ST.Dead{G.Still{}}
    case o:
      o

def shapes(rs: +List<ST.Rule>) -> +List<ST.Rule>:
  match rs:
    case Nil{}:
      Nil{}
    case Con{r, q}:
      shape(r) <> shapes(q)

def flat_tally(h: Maybe<&2, ST.Tally>) -> Maybe<&2, ST.Tally>:
  match h:
    case None{}:
      None{}
    case Some{t}:
      Some{ST.Tally{0n, Nil{}}}

def flat(e: ST.Env) -> ST.Env:
  match e:
    case ST.Env{rs, goal, g, x, y, m, held}:
      ST.Env{shapes(rs), goal, g, x, y, m, flat_tally(held)}

def nth_flat(rs: +List<ST.Rule>, j: Nat) -> {ST.nth(shapes(rs), j) == shape(ST.nth(rs, j)) : ST.Rule}:
  match rs j:
    case Nil{} j:
      {==}
    case Con{r, q} 0n:
      {==}
    case Con{r, q} 1n+p:
      nth_flat(q, p)

def rules_flat(e: ST.Env) -> {ST.rules(flat(e)) == shapes(ST.rules(e)) : +List<ST.Rule>}:
  match e:
    case ST.Env{rs, goal, g, x, y, m, held}:
      {==}

def rule_flat(+e: ST.Env, me: Maybe<&2, Nat>) -> {ST.rule_at(flat(e), me) == shape(ST.rule_at(e, me)) : ST.Rule}:
  match me:
    case None{}:
      {==}
    case Some{+j}:
      %Equal.sym(+List<ST.Rule>, ST.rules(flat(e)), shapes(ST.rules(e)), rules_flat(e)) : {ST.nth(_, j) == shape(ST.nth(ST.rules(e), j)) : ST.Rule}
      nth_flat(ST.rules(e), j)

def bad_flat(e: ST.Env) -> {ST.bad(flat(e)) == ST.bad(e) : Nat}:
  match e:
    case ST.Env{rs, goal, g, x, y, m, held}:
      {==}

def goal_flat(e: ST.Env) -> {ST.goal(flat(e)) == ST.goal(e) : Nat}:
  match e:
    case ST.Env{rs, goal, g, x, y, m, held}:
      {==}

def loose_flat(e: ST.Env) -> {ST.loose(ST.tally(flat(e))) == ST.loose(ST.tally(e)) : Bool}:
  match e:
    case ST.Env{rs, goal, g, x, y, m, None{}}:
      {==}
    case ST.Env{rs, goal, g, x, y, m, Some{t}}:
      {==}

def strict_flat(r: ST.Rule) -> {ST.strict(shape(r)) == ST.strict(r) : Bool}:
  match r:
    case ST.Any{}:
      {==}
    case ST.Lacks{}:
      {==}
    case ST.Picks{}:
      {==}
    case ST.Den{}:
      {==}
    case ST.Free{}:
      {==}
    case ST.Near{}:
      {==}
    case ST.Heavy{k, v}:
      {==}
    case ST.Bin{}:
      {==}
    case ST.Mixer{}:
      {==}
    case ST.Same{c}:
      {==}
    case ST.Wall{d, w}:
      {==}
    case ST.Dead{c}:
      {==}
    case ST.Fresh{p1, n1, a1, b1}:
      {==}

def allows_flat(+e: ST.Env, q: ST.Rule, +item: Nat) -> {ST.allows(flat(e), shape(q), item) == ST.allows(e, q, item) : Bool}:
  match q:
    case ST.Lacks{}:
      Equal.cong(Nat, Bool, z => Bool.not(Nat.is_eq(item, z)), ST.bad(flat(e)), ST.bad(e), bad_flat(e))
    case ST.Any{}:
      {==}
    case ST.Picks{}:
      {==}
    case ST.Den{}:
      {==}
    case ST.Free{}:
      {==}
    case ST.Near{}:
      {==}
    case ST.Heavy{k, v}:
      {==}
    case ST.Bin{}:
      {==}
    case ST.Mixer{}:
      {==}
    case ST.Same{c}:
      {==}
    case ST.Wall{d, w}:
      {==}
    case ST.Dead{c}:
      {==}
    case ST.Fresh{p1, n1, a1, b1}:
      {==}

def may_flat(+r: ST.Rule, q: ST.Rule) -> {ST.may(shape(r), shape(q)) == ST.may(r, q) : Bool}:
  match q:
    case ST.Lacks{}:
      strict_flat(r)
    case ST.Any{}:
      {==}
    case ST.Picks{}:
      {==}
    case ST.Den{}:
      {==}
    case ST.Free{}:
      {==}
    case ST.Near{}:
      {==}
    case ST.Heavy{k, v}:
      {==}
    case ST.Bin{}:
      {==}
    case ST.Mixer{}:
      {==}
    case ST.Same{c}:
      {==}
    case ST.Wall{d, w}:
      {==}
    case ST.Dead{c}:
      {==}
    case ST.Fresh{p1, n1, a1, b1}:
      {==}

def safe_flat(+p: Maybe<&2, G.Part>, +e: ST.Env, +me: Maybe<&2, Nat>, +item: Nat) -> {ST.safe(p, flat(e), ST.rule_at(flat(e), me), item) == ST.safe(p, e, ST.rule_at(e, me), item) : Bool}:
  %Equal.sym(ST.Rule, ST.rule_at(flat(e), me), shape(ST.rule_at(e, me)), rule_flat(e, me)) : {ST.safe(p, flat(e), _, item) == ST.safe(p, e, ST.rule_at(e, me), item) : Bool}
  Equal.cong(Bool, Bool, z => Bool.or(ST.shut(p), z), ST.allows(flat(e), shape(ST.rule_at(e, me)), item), ST.allows(e, ST.rule_at(e, me), item), allows_flat(e, ST.rule_at(e, me), item))

def clear_flat(+parts: +List<G.Part>, +e: ST.Env, +r: ST.Rule, +me: Maybe<&2, Nat>) -> {ST.clear(parts, flat(e), shape(r), me) == ST.clear(parts, e, r, me) : Bool}:
  %Equal.sym(ST.Rule, ST.rule_at(flat(e), me), shape(ST.rule_at(e, me)), rule_flat(e, me)) : {Bool.or(ST.shut(G.part_at(parts, me)), ST.may(shape(r), _)) == ST.clear(parts, e, r, me) : Bool}
  Equal.cong(Bool, Bool, z => Bool.or(ST.shut(G.part_at(parts, me)), z), ST.may(shape(r), shape(ST.rule_at(e, me))), ST.may(r, ST.rule_at(e, me)), may_flat(r, ST.rule_at(e, me)))

def both(+a: Bool, +b: Bool, +c: Bool, +d: Bool, +x: {a == b : Bool}, +y: {c == d : Bool}) -> {Bool.and(a, c) == Bool.and(b, d) : Bool}:
  Equal.trans(Bool, Bool.and(a, c), Bool.and(b, c), Bool.and(b, d), Equal.cong(Bool, Bool, z => Bool.and(z, c), a, b, x), Equal.cong(Bool, Bool, z => Bool.and(b, z), c, d, y))

def ways_flat(ws: +List<B.Way>, +parts: +List<G.Part>, +e: ST.Env, +r: ST.Rule) -> {ST.clear_ways(ws, parts, flat(e), shape(r)) == ST.clear_ways(ws, parts, e, r) : Bool}:
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+to, dir}, +q}:
      both(ST.clear(parts, flat(e), shape(r), Some{to}), ST.clear(parts, e, r, Some{to}), ST.clear_ways(q, parts, flat(e), shape(r)), ST.clear_ways(q, parts, e, r), clear_flat(parts, e, r, Some{to}), ways_flat(q, parts, e, r))

def orb(+a: Bool, +b: Bool, +c: Bool, +d: Bool, +x: {a == b : Bool}, +y: {c == d : Bool}) -> {Bool.or(a, c) == Bool.or(b, d) : Bool}:
  Equal.trans(Bool, Bool.or(a, c), Bool.or(b, c), Bool.or(b, d), Equal.cong(Bool, Bool, z => Bool.or(z, c), a, b, x), Equal.cong(Bool, Bool, z => Bool.or(b, z), c, d, y))

def good_flat(+m: G.Maker, e: ST.Env) -> {ST.good_maker(m, flat(e)) == ST.good_maker(m, e) : Bool}:
  match e:
    case ST.Env{rs, goal, g, x, y, m2, held}:
      {==}

def rest_flat(c: G.Cell, +e: ST.Env, +item: Nat) -> {ST.at_rest(blank(c), flat(e), item) == ST.at_rest(c, e, item) : Bool}:
  match c:
    case G.Craft{+m, held, p, turn}:
      both(ST.good_maker(m, flat(e)), ST.good_maker(m, e), Nat.is_eq(item, ST.goal(flat(e))), Nat.is_eq(item, ST.goal(e)), good_flat(m, e), Equal.cong(Nat, Bool, z => Nat.is_eq(item, z), ST.goal(flat(e)), ST.goal(e), goal_flat(e)))
    case G.Belt{+load, +low, +nap}:
      {==}
    case G.Held{+it, +fr, +gt, +ag, +ts}:
      {==}
    case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      {==}
    case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      {==}
    case G.Flips{+e1, +n1, +w1, +s1}:
      {==}
    case G.Lift{+tm, +ls, +pp}:
      {==}
    case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      {==}
    case G.Still{}:
      {==}

def rests_flat(p: Maybe<&2, G.Part>, +e: ST.Env, r: ST.Rule, +item: Nat) -> {ST.rests(p, flat(e), shape(r), item) == ST.rests(p, e, r, item) : Bool}:
  match p r:
    case None{} r:
      {==}
    case Some{G.Track{+sp, +ar, +ro, +fr, +al}} r:
      {==}
    case Some{G.Hub{+nr}} r:
      {==}
    case Some{G.Cross{+nr}} r:
      {==}
    case Some{G.Span{+ph, +pw, +tt, +op, +nr}} r:
      {==}
    case Some{G.Gate{+kd, +it, +nr}} r:
      {==}
    case Some{G.Lifter{+it, +ks, +gr, +un, +fu}} r:
      {==}
    case Some{G.Stack{+dk, +fr, +nr}} r:
      {==}
    case Some{G.Sink{+gl}} r:
      {==}
    case Some{G.Fixed{}} r:
      {==}
    case Some{G.Oven{pw, lt, gn, fu, nr}} ST.Same{c}:
      rest_flat(c, e, item)
    case Some{G.Oven{pw, lt, gn, fu, nr}} ST.Any{}:
      {==}
    case Some{G.Oven{pw, lt, gn, fu, nr}} ST.Lacks{}:
      {==}
    case Some{G.Oven{pw, lt, gn, fu, nr}} ST.Picks{}:
      {==}
    case Some{G.Oven{pw, lt, gn, fu, nr}} ST.Den{}:
      {==}
    case Some{G.Oven{pw, lt, gn, fu, nr}} ST.Free{}:
      {==}
    case Some{G.Oven{pw, lt, gn, fu, nr}} ST.Near{}:
      {==}
    case Some{G.Oven{pw, lt, gn, fu, nr}} ST.Heavy{k, v}:
      {==}
    case Some{G.Oven{pw, lt, gn, fu, nr}} ST.Bin{}:
      {==}
    case Some{G.Oven{pw, lt, gn, fu, nr}} ST.Mixer{}:
      {==}
    case Some{G.Oven{pw, lt, gn, fu, nr}} ST.Dead{c}:
      {==}
    case Some{G.Oven{pw, lt, gn, fu, nr}} ST.Wall{d, c}:
      {==}
    case Some{G.Oven{pw, lt, gn, fu, nr}} ST.Fresh{p1, n1, a1, b1}:
      {==}

def rests_at(+p: Maybe<&2, G.Part>, +e: ST.Env, +me: Maybe<&2, Nat>, +item: Nat) -> {ST.rests(p, flat(e), ST.rule_at(flat(e), me), item) == ST.rests(p, e, ST.rule_at(e, me), item) : Bool}:
  %Equal.sym(ST.Rule, ST.rule_at(flat(e), me), shape(ST.rule_at(e, me)), rule_flat(e, me)) : {ST.rests(p, flat(e), _, item) == ST.rests(p, e, ST.rule_at(e, me), item) : Bool}
  rests_flat(p, e, ST.rule_at(e, me), item)

def offer_flat(ws: +List<B.Way>, +parts: +List<G.Part>, +e: ST.Env, +item: Nat) -> {ST.safe_ways(ws, parts, flat(e), item) == ST.safe_ways(ws, parts, e, item) : Bool}:
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+to, +dir}, +q}:
      +p = {G.part_at(parts, Some{to}) : Maybe<&2, G.Part>}
      both(ST.way_safe(p, dir, flat(e), ST.rule_at(flat(e), Some{to}), item), ST.way_safe(p, dir, e, ST.rule_at(e, Some{to}), item), ST.safe_ways(q, parts, flat(e), item), ST.safe_ways(q, parts, e, item),
        Equal.cong(Bool, Bool, z => Bool.or(ST.refuses(p, dir), z), Bool.or(ST.rests(p, flat(e), ST.rule_at(flat(e), Some{to}), item), ST.safe(p, flat(e), ST.rule_at(flat(e), Some{to}), item)), Bool.or(ST.rests(p, e, ST.rule_at(e, Some{to}), item), ST.safe(p, e, ST.rule_at(e, Some{to}), item)),
          orb(ST.rests(p, flat(e), ST.rule_at(flat(e), Some{to}), item), ST.rests(p, e, ST.rule_at(e, Some{to}), item), ST.safe(p, flat(e), ST.rule_at(flat(e), Some{to}), item), ST.safe(p, e, ST.rule_at(e, Some{to}), item), rests_at(p, e, Some{to}, item), safe_flat(p, e, Some{to}, item))), offer_flat(q, parts, e, item))

def four_flat(f: B.Four, +parts: +List<G.Part>, +e: ST.Env, +r: ST.Rule) -> {ST.clear_four(f, parts, flat(e), shape(r)) == ST.clear_four(f, parts, e, r) : Bool}:
  match f:
    case B.Four{+a, +b, +c, +d}:
      both(Bool.and(ST.clear(parts, flat(e), shape(r), a), ST.clear(parts, flat(e), shape(r), b)), Bool.and(ST.clear(parts, e, r, a), ST.clear(parts, e, r, b)), Bool.and(ST.clear(parts, flat(e), shape(r), c), ST.clear(parts, flat(e), shape(r), d)), Bool.and(ST.clear(parts, e, r, c), ST.clear(parts, e, r, d)),
        both(ST.clear(parts, flat(e), shape(r), a), ST.clear(parts, e, r, a), ST.clear(parts, flat(e), shape(r), b), ST.clear(parts, e, r, b), clear_flat(parts, e, r, a), clear_flat(parts, e, r, b)),
        both(ST.clear(parts, flat(e), shape(r), c), ST.clear(parts, e, r, c), ST.clear(parts, flat(e), shape(r), d), ST.clear(parts, e, r, d), clear_flat(parts, e, r, c), clear_flat(parts, e, r, d)))

def link_flat(to: Maybe<&2, B.Way>, +near: +List<B.Way>, +parts: +List<G.Part>, +e: ST.Env, +r: ST.Rule) -> {ST.clear_link(to, near, parts, flat(e), shape(r)) == ST.clear_link(to, near, parts, e, r) : Bool}:
  match to:
    case None{}:
      ways_flat(near, parts, e, r)
    case Some{B.Way{+j, dir}}:
      clear_flat(parts, e, r, Some{j})

def picks_flat(r: ST.Rule) -> {ST.is_picks(shape(r)) == ST.is_picks(r) : Bool}:
  match r:
    case ST.Any{}:
      {==}
    case ST.Lacks{}:
      {==}
    case ST.Picks{}:
      {==}
    case ST.Den{}:
      {==}
    case ST.Free{}:
      {==}
    case ST.Near{}:
      {==}
    case ST.Heavy{k, v}:
      {==}
    case ST.Bin{}:
      {==}
    case ST.Mixer{}:
      {==}
    case ST.Same{c}:
      {==}
    case ST.Wall{d, w}:
      {==}
    case ST.Dead{c}:
      {==}
    case ST.Fresh{p1, n1, a1, b1}:
      {==}

def wall_flat(r: ST.Rule) -> {ST.is_wall(shape(r)) == ST.is_wall(r) : Bool}:
  match r:
    case ST.Any{}:
      {==}
    case ST.Lacks{}:
      {==}
    case ST.Picks{}:
      {==}
    case ST.Den{}:
      {==}
    case ST.Free{}:
      {==}
    case ST.Near{}:
      {==}
    case ST.Heavy{k, v}:
      {==}
    case ST.Bin{}:
      {==}
    case ST.Mixer{}:
      {==}
    case ST.Same{c}:
      {==}
    case ST.Wall{d, w}:
      {==}
    case ST.Dead{c}:
      {==}
    case ST.Fresh{p1, n1, a1, b1}:
      {==}

def same_flat(r: ST.Rule) -> {ST.is_same(shape(r)) == ST.is_same(r) : Bool}:
  match r:
    case ST.Any{}:
      {==}
    case ST.Lacks{}:
      {==}
    case ST.Picks{}:
      {==}
    case ST.Den{}:
      {==}
    case ST.Free{}:
      {==}
    case ST.Near{}:
      {==}
    case ST.Heavy{k, v}:
      {==}
    case ST.Bin{}:
      {==}
    case ST.Mixer{}:
      {==}
    case ST.Same{c}:
      {==}
    case ST.Wall{d, w}:
      {==}
    case ST.Dead{c}:
      {==}
    case ST.Fresh{p1, n1, a1, b1}:
      {==}

def skips_flat(r: ST.Rule, +p: G.Part) -> {ST.skips(shape(r), p) == ST.skips(r, p) : Bool}:
  match r:
    case ST.Any{}:
      {==}
    case ST.Lacks{}:
      {==}
    case ST.Picks{}:
      {==}
    case ST.Den{}:
      {==}
    case ST.Free{}:
      {==}
    case ST.Near{}:
      {==}
    case ST.Heavy{k, v}:
      {==}
    case ST.Bin{}:
      {==}
    case ST.Mixer{}:
      {==}
    case ST.Same{c}:
      {==}
    case ST.Wall{d, w}:
      {==}
    case ST.Dead{c}:
      {==}
    case ST.Fresh{p1, n1, a1, b1}:
      {==}

def set_flat(item: Maybe<&2, Nat>, +e: ST.Env) -> {ST.set_off(item, flat(e)) == ST.set_off(item, e) : Bool}:
  match item:
    case None{}:
      {==}
    case Some{+i}:
      Equal.cong(Nat, Bool, z => Bool.not(Nat.is_eq(i, z)), ST.bad(flat(e)), ST.bad(e), bad_flat(e))

def minds_flat(p: G.Part, +parts: +List<G.Part>, +e: ST.Env, +r: ST.Rule) -> {ST.minds(p, parts, flat(e), shape(r)) == ST.minds(p, parts, e, r) : Bool}:
  match p:
    case G.Track{speed, armored, rot, +front, aligned}:
      clear_flat(parts, e, r, front)
    case G.Oven{powered, late, gain, full, +near}:
      %Equal.sym(Nat, ST.goal(flat(e)), ST.goal(e), goal_flat(e)) : {ST.safe_ways(near, parts, flat(e), _) == ST.safe_ways(near, parts, e, ST.goal(e)) : Bool}
      offer_flat(near, parts, e, ST.goal(e))
    case G.Hub{+near}:
      ways_flat(near, parts, e, r)
    case G.Cross{+near}:
      four_flat(near, parts, e, r)
    case G.Gate{kind, item, +near}:
      four_flat(near, parts, e, r)
    case G.Span{phase, powered, +to, open, +near}:
      link_flat(to, near, parts, e, r)
    case G.Stack{dock, +front, +near}:
      both(ST.clear(parts, flat(e), shape(r), front), ST.clear(parts, e, r, front), ST.clear_ways(near, parts, flat(e), shape(r)), ST.clear_ways(near, parts, e, r), clear_flat(parts, e, r, front), ways_flat(near, parts, e, r))
    case G.Lifter{+item, kinds, grain, unit, full}:
      orb(Bool.not(ST.is_picks(shape(r))), Bool.not(ST.is_picks(r)), ST.set_off(item, flat(e)), ST.set_off(item, e), Equal.cong(Bool, Bool, z => Bool.not(z), ST.is_picks(shape(r)), ST.is_picks(r), picks_flat(r)), set_flat(item, e))
    case G.Sink{+gl}:
      {==}
    case G.Fixed{}:
      {==}

def mind_flat(p: G.Part, +parts: +List<G.Part>, +e: ST.Env, +r: ST.Rule) -> {ST.mind(p, parts, flat(e), shape(r)) == ST.mind(p, parts, e, r) : Bool}:
  match p:
    case G.Sink{g}:
      both(Bool.not(ST.is_wall(shape(r))), Bool.not(ST.is_wall(r)), Bool.or(ST.loose(ST.tally(flat(e))), ST.is_same(shape(r))), Bool.or(ST.loose(ST.tally(e)), ST.is_same(r)),
        Equal.cong(Bool, Bool, z => Bool.not(z), ST.is_wall(shape(r)), ST.is_wall(r), wall_flat(r)), orb(ST.loose(ST.tally(flat(e))), ST.loose(ST.tally(e)), ST.is_same(shape(r)), ST.is_same(r), loose_flat(e), same_flat(r)))
    case G.Track{+sp, +ar, +ro, +fr, +al}:
      orb(ST.skips(shape(r), G.Track{sp, ar, ro, fr, al}), ST.skips(r, G.Track{sp, ar, ro, fr, al}), Bool.and(Bool.not(ST.is_wall(shape(r))), ST.minds(G.Track{sp, ar, ro, fr, al}, parts, flat(e), shape(r))), Bool.and(Bool.not(ST.is_wall(r)), ST.minds(G.Track{sp, ar, ro, fr, al}, parts, e, r)), skips_flat(r, G.Track{sp, ar, ro, fr, al}),
        both(Bool.not(ST.is_wall(shape(r))), Bool.not(ST.is_wall(r)), ST.minds(G.Track{sp, ar, ro, fr, al}, parts, flat(e), shape(r)), ST.minds(G.Track{sp, ar, ro, fr, al}, parts, e, r), Equal.cong(Bool, Bool, z => Bool.not(z), ST.is_wall(shape(r)), ST.is_wall(r), wall_flat(r)), minds_flat(G.Track{sp, ar, ro, fr, al}, parts, e, r)))
    case G.Oven{+pw, +lt, +gn, +fu, +nr}:
      orb(ST.skips(shape(r), G.Oven{pw, lt, gn, fu, nr}), ST.skips(r, G.Oven{pw, lt, gn, fu, nr}), Bool.and(Bool.not(ST.is_wall(shape(r))), ST.minds(G.Oven{pw, lt, gn, fu, nr}, parts, flat(e), shape(r))), Bool.and(Bool.not(ST.is_wall(r)), ST.minds(G.Oven{pw, lt, gn, fu, nr}, parts, e, r)), skips_flat(r, G.Oven{pw, lt, gn, fu, nr}),
        both(Bool.not(ST.is_wall(shape(r))), Bool.not(ST.is_wall(r)), ST.minds(G.Oven{pw, lt, gn, fu, nr}, parts, flat(e), shape(r)), ST.minds(G.Oven{pw, lt, gn, fu, nr}, parts, e, r), Equal.cong(Bool, Bool, z => Bool.not(z), ST.is_wall(shape(r)), ST.is_wall(r), wall_flat(r)), minds_flat(G.Oven{pw, lt, gn, fu, nr}, parts, e, r)))
    case G.Hub{+nr}:
      orb(ST.skips(shape(r), G.Hub{nr}), ST.skips(r, G.Hub{nr}), Bool.and(Bool.not(ST.is_wall(shape(r))), ST.minds(G.Hub{nr}, parts, flat(e), shape(r))), Bool.and(Bool.not(ST.is_wall(r)), ST.minds(G.Hub{nr}, parts, e, r)), skips_flat(r, G.Hub{nr}),
        both(Bool.not(ST.is_wall(shape(r))), Bool.not(ST.is_wall(r)), ST.minds(G.Hub{nr}, parts, flat(e), shape(r)), ST.minds(G.Hub{nr}, parts, e, r), Equal.cong(Bool, Bool, z => Bool.not(z), ST.is_wall(shape(r)), ST.is_wall(r), wall_flat(r)), minds_flat(G.Hub{nr}, parts, e, r)))
    case G.Cross{+nr}:
      orb(ST.skips(shape(r), G.Cross{nr}), ST.skips(r, G.Cross{nr}), Bool.and(Bool.not(ST.is_wall(shape(r))), ST.minds(G.Cross{nr}, parts, flat(e), shape(r))), Bool.and(Bool.not(ST.is_wall(r)), ST.minds(G.Cross{nr}, parts, e, r)), skips_flat(r, G.Cross{nr}),
        both(Bool.not(ST.is_wall(shape(r))), Bool.not(ST.is_wall(r)), ST.minds(G.Cross{nr}, parts, flat(e), shape(r)), ST.minds(G.Cross{nr}, parts, e, r), Equal.cong(Bool, Bool, z => Bool.not(z), ST.is_wall(shape(r)), ST.is_wall(r), wall_flat(r)), minds_flat(G.Cross{nr}, parts, e, r)))
    case G.Span{+ph, +pw, +tt, +op, +nr}:
      orb(ST.skips(shape(r), G.Span{ph, pw, tt, op, nr}), ST.skips(r, G.Span{ph, pw, tt, op, nr}), Bool.and(Bool.not(ST.is_wall(shape(r))), ST.minds(G.Span{ph, pw, tt, op, nr}, parts, flat(e), shape(r))), Bool.and(Bool.not(ST.is_wall(r)), ST.minds(G.Span{ph, pw, tt, op, nr}, parts, e, r)), skips_flat(r, G.Span{ph, pw, tt, op, nr}),
        both(Bool.not(ST.is_wall(shape(r))), Bool.not(ST.is_wall(r)), ST.minds(G.Span{ph, pw, tt, op, nr}, parts, flat(e), shape(r)), ST.minds(G.Span{ph, pw, tt, op, nr}, parts, e, r), Equal.cong(Bool, Bool, z => Bool.not(z), ST.is_wall(shape(r)), ST.is_wall(r), wall_flat(r)), minds_flat(G.Span{ph, pw, tt, op, nr}, parts, e, r)))
    case G.Gate{+kd, +it, +nr}:
      orb(ST.skips(shape(r), G.Gate{kd, it, nr}), ST.skips(r, G.Gate{kd, it, nr}), Bool.and(Bool.not(ST.is_wall(shape(r))), ST.minds(G.Gate{kd, it, nr}, parts, flat(e), shape(r))), Bool.and(Bool.not(ST.is_wall(r)), ST.minds(G.Gate{kd, it, nr}, parts, e, r)), skips_flat(r, G.Gate{kd, it, nr}),
        both(Bool.not(ST.is_wall(shape(r))), Bool.not(ST.is_wall(r)), ST.minds(G.Gate{kd, it, nr}, parts, flat(e), shape(r)), ST.minds(G.Gate{kd, it, nr}, parts, e, r), Equal.cong(Bool, Bool, z => Bool.not(z), ST.is_wall(shape(r)), ST.is_wall(r), wall_flat(r)), minds_flat(G.Gate{kd, it, nr}, parts, e, r)))
    case G.Lifter{+it, +ks, +gr, +un, +fu}:
      orb(ST.skips(shape(r), G.Lifter{it, ks, gr, un, fu}), ST.skips(r, G.Lifter{it, ks, gr, un, fu}), Bool.and(Bool.not(ST.is_wall(shape(r))), ST.minds(G.Lifter{it, ks, gr, un, fu}, parts, flat(e), shape(r))), Bool.and(Bool.not(ST.is_wall(r)), ST.minds(G.Lifter{it, ks, gr, un, fu}, parts, e, r)), skips_flat(r, G.Lifter{it, ks, gr, un, fu}),
        both(Bool.not(ST.is_wall(shape(r))), Bool.not(ST.is_wall(r)), ST.minds(G.Lifter{it, ks, gr, un, fu}, parts, flat(e), shape(r)), ST.minds(G.Lifter{it, ks, gr, un, fu}, parts, e, r), Equal.cong(Bool, Bool, z => Bool.not(z), ST.is_wall(shape(r)), ST.is_wall(r), wall_flat(r)), minds_flat(G.Lifter{it, ks, gr, un, fu}, parts, e, r)))
    case G.Stack{+dk, +fr, +nr}:
      orb(ST.skips(shape(r), G.Stack{dk, fr, nr}), ST.skips(r, G.Stack{dk, fr, nr}), Bool.and(Bool.not(ST.is_wall(shape(r))), ST.minds(G.Stack{dk, fr, nr}, parts, flat(e), shape(r))), Bool.and(Bool.not(ST.is_wall(r)), ST.minds(G.Stack{dk, fr, nr}, parts, e, r)), skips_flat(r, G.Stack{dk, fr, nr}),
        both(Bool.not(ST.is_wall(shape(r))), Bool.not(ST.is_wall(r)), ST.minds(G.Stack{dk, fr, nr}, parts, flat(e), shape(r)), ST.minds(G.Stack{dk, fr, nr}, parts, e, r), Equal.cong(Bool, Bool, z => Bool.not(z), ST.is_wall(shape(r)), ST.is_wall(r), wall_flat(r)), minds_flat(G.Stack{dk, fr, nr}, parts, e, r)))
    case G.Fixed{}:
      orb(ST.skips(shape(r), G.Fixed{}), ST.skips(r, G.Fixed{}), Bool.and(Bool.not(ST.is_wall(shape(r))), ST.minds(G.Fixed{}, parts, flat(e), shape(r))), Bool.and(Bool.not(ST.is_wall(r)), ST.minds(G.Fixed{}, parts, e, r)), skips_flat(r, G.Fixed{}),
        both(Bool.not(ST.is_wall(shape(r))), Bool.not(ST.is_wall(r)), ST.minds(G.Fixed{}, parts, flat(e), shape(r)), ST.minds(G.Fixed{}, parts, e, r), Equal.cong(Bool, Bool, z => Bool.not(z), ST.is_wall(shape(r)), ST.is_wall(r), wall_flat(r)), minds_flat(G.Fixed{}, parts, e, r)))

def from_flat(ps: +List<G.Part>, +j: Nat, +parts: +List<G.Part>, +e: ST.Env) -> {ST.tidy_from(ps, j, parts, flat(e)) == ST.tidy_from(ps, j, parts, e) : Bool}:
  match ps:
    case Nil{}:
      {==}
    case Con{+p, +q}:
      +r = {ST.rule_at(e, Some{j}) : ST.Rule}
      both(ST.mind(p, parts, flat(e), ST.rule_at(flat(e), Some{j})), ST.mind(p, parts, e, r), ST.tidy_from(q, 1n+j, parts, flat(e)), ST.tidy_from(q, 1n+j, parts, e),
        (%Equal.sym(ST.Rule, ST.rule_at(flat(e), Some{j}), shape(r), rule_flat(e, Some{j})) : {ST.mind(p, parts, flat(e), _) == ST.mind(p, parts, e, r) : Bool}; mind_flat(p, parts, e, r)), from_flat(q, 1n+j, parts, e))

law tidy_flat:
  for +parts: +List<G.Part>
  for +e: ST.Env
  for y: Yes(ST.tidy(parts, flat(e)))
  Yes(ST.tidy(parts, e))

def tidy_flat(parts, e, y):
  %both(Bool.not(Nat.is_eq(ST.goal(flat(e)), ST.bad(flat(e)))), Bool.not(Nat.is_eq(ST.goal(e), ST.bad(e))), ST.tidy_from(parts, 0n, parts, flat(e)), ST.tidy_from(parts, 0n, parts, e),
    (%goal_flat(e) : {Bool.not(Nat.is_eq(ST.goal(flat(e)), ST.bad(flat(e)))) == Bool.not(Nat.is_eq(_, ST.bad(e))) : Bool}; (%bad_flat(e) : {Bool.not(Nat.is_eq(ST.goal(flat(e)), ST.bad(flat(e)))) == Bool.not(Nat.is_eq(ST.goal(flat(e)), _)) : Bool}; {==})), from_flat(parts, 0n, parts, e)) : Yes(_)
  y

# ---- What the cells hold, by the shapes ----

# The cells that the rules name are such as the shapes stand for.
def plain(r: ST.Rule) -> Bool:
  match r:
    case ST.Wall{d, w}:
      ST.is_dull(w)
    case ST.Fresh{p, n, a, b}:
      Bool.and(Bool.not(a), Bool.not(b))
    case o:
      True{}

def all_plain(rs: +List<ST.Rule>) -> Bool:
  match rs:
    case Nil{}:
      True{}
    case Con{r, q}:
      Bool.and(plain(r), all_plain(q))

def nth_plain(rs: +List<ST.Rule>, j: Nat, y: Yes(all_plain(rs))) -> Yes(plain(ST.nth(rs, j))):
  match rs j:
    case Nil{} j:
      {==}
    case Con{+r, +q} 0n:
      R.and_l(plain(r), all_plain(q), y)
    case Con{+r, +q} 1n+p:
      nth_plain(q, p, R.and_r(plain(r), all_plain(q), y))

def side_flat(q: ST.Rule, +dir: Game.Rot, +p: Yes(plain(q)), y: Yes(ST.off_side(shape(q), dir))) -> Yes(ST.off_side(q, dir)):
  match q:
    case ST.Wall{None{}, +w}:
      p
    case ST.Wall{Some{+rot}, +w}:
      R.and_i(ST.is_dull(w), P.same_rot(B.back(dir), rot), p, y)
    case ST.Any{}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case ST.Lacks{}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case ST.Picks{}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case ST.Den{}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case ST.Free{}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case ST.Near{}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case ST.Heavy{k, v}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case ST.Bin{}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case ST.Mixer{}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case ST.Same{c}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case ST.Dead{c}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case ST.Fresh{p1, n1, a1, b1}:
      Empty.absurd(Yes(False{}), M.clash(y))

def side_shape(q: ST.Rule, +dir: Game.Rot, y: Yes(ST.off_side(q, dir))) -> Yes(ST.off_side(shape(q), dir)):
  match q:
    case ST.Wall{None{}, +w}:
      {==}
    case ST.Wall{Some{+rot}, +w}:
      R.and_r(ST.is_dull(w), P.same_rot(B.back(dir), rot), y)
    case ST.Any{}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case ST.Lacks{}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case ST.Picks{}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case ST.Den{}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case ST.Free{}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case ST.Near{}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case ST.Heavy{k, v}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case ST.Bin{}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case ST.Mixer{}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case ST.Same{c}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case ST.Dead{c}:
      Empty.absurd(Yes(False{}), M.clash(y))
    case ST.Fresh{p1, n1, a1, b1}:
      Empty.absurd(Yes(False{}), M.clash(y))

def pal_flat(q: ST.Rule, +r: ST.Rule, +p: Yes(plain(q)), y: Yes(ST.pal(r, shape(q)))) -> Yes(ST.pal(r, q)):
  match q:
    case ST.Fresh{+u, +n, +a, +b}:
      R.and_i(ST.is_mixer(r), Bool.and(Bool.not(a), Bool.not(b)), y, p)
    case ST.Any{}:
      y
    case ST.Lacks{}:
      y
    case ST.Picks{}:
      y
    case ST.Den{}:
      y
    case ST.Free{}:
      y
    case ST.Near{}:
      y
    case ST.Heavy{k, v}:
      y
    case ST.Bin{}:
      y
    case ST.Mixer{}:
      y
    case ST.Same{c}:
      y
    case ST.Dead{c}:
      y
    case ST.Wall{d, w}:
      y

def pal_shape(q: ST.Rule, +r: ST.Rule, y: Yes(ST.pal(r, q))) -> Yes(ST.pal(r, shape(q))):
  match q:
    case ST.Fresh{+u, +n, +a, +b}:
      R.and_l(ST.is_mixer(r), Bool.and(Bool.not(a), Bool.not(b)), y)
    case ST.Any{}:
      y
    case ST.Lacks{}:
      y
    case ST.Picks{}:
      y
    case ST.Den{}:
      y
    case ST.Free{}:
      y
    case ST.Near{}:
      y
    case ST.Heavy{k, v}:
      y
    case ST.Bin{}:
      y
    case ST.Mixer{}:
      y
    case ST.Same{c}:
      y
    case ST.Dead{c}:
      y
    case ST.Wall{d, w}:
      y

def to_flat(+q: ST.Rule, +r: ST.Rule, +dir: Game.Rot, +p: Yes(plain(q)), y: Yes(ST.pal_to(r, shape(q), dir))) -> Yes(ST.pal_to(r, q, dir)):
  T.either(ST.off_side(shape(q), dir), ST.pal(r, shape(q)), Yes(ST.pal_to(r, q, dir)), y,
    z => T.or_l(ST.off_side(q, dir), ST.pal(r, q), side_flat(q, dir, p, z)), z => T.or_r(ST.off_side(q, dir), ST.pal(r, q), pal_flat(q, r, p, z)))

def to_shape(+q: ST.Rule, +r: ST.Rule, +dir: Game.Rot, y: Yes(ST.pal_to(r, q, dir))) -> Yes(ST.pal_to(r, shape(q), dir)):
  T.either(ST.off_side(q, dir), ST.pal(r, q), Yes(ST.pal_to(r, shape(q), dir)), y,
    z => T.or_l(ST.off_side(shape(q), dir), ST.pal(r, shape(q)), side_shape(q, dir, z)), z => T.or_r(ST.off_side(shape(q), dir), ST.pal(r, shape(q)), pal_shape(q, r, z)))

def pals_flat(ps: +List<B.Partner>, +e: ST.Env, +r: ST.Rule, +p: Yes(all_plain(ST.rules(e))), +y: Yes(ST.pals(ps, flat(e), r))) -> Yes(ST.pals(ps, e, r)):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, used}, +q}:
      +a = {ST.pal_to(r, ST.rule_at(e, Some{to}), dir) : Bool}
      +b = {ST.pal_to(r, ST.rule_at(flat(e), Some{to}), dir) : Bool}
      R.and_i(a, ST.pals(q, e, r), to_flat(ST.rule_at(e, Some{to}), r, dir, nth_plain(ST.rules(e), to, p), (%rule_flat(e, Some{to}) : Yes(ST.pal_to(r, _, dir)); R.and_l(b, ST.pals(q, flat(e), r), y))),
        pals_flat(q, e, r, p, R.and_r(b, ST.pals(q, flat(e), r), y)))

def pals_shape(ps: +List<B.Partner>, +e: ST.Env, +r: ST.Rule, +y: Yes(ST.pals(ps, e, r))) -> Yes(ST.pals(ps, flat(e), r)):
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, used}, +q}:
      +a = {ST.pal_to(r, ST.rule_at(e, Some{to}), dir) : Bool}
      +b = {ST.pal_to(r, ST.rule_at(flat(e), Some{to}), dir) : Bool}
      R.and_i(b, ST.pals(q, flat(e), r), (%Equal.sym(ST.Rule, ST.rule_at(flat(e), Some{to}), shape(ST.rule_at(e, Some{to})), rule_flat(e, Some{to})) : Yes(ST.pal_to(r, _, dir)); to_shape(ST.rule_at(e, Some{to}), r, dir, R.and_l(a, ST.pals(q, e, r), y))),
        pals_shape(q, e, r, R.and_r(a, ST.pals(q, e, r), y)))

def sends_flat(+e: ST.Env, +r: ST.Rule, +item: Nat) -> {ST.sends(flat(e), r, item) == ST.sends(e, r, item) : Bool}:
  Equal.cong(Nat, Bool, z => Bool.or(Bool.not(ST.strict(r)), Bool.not(Nat.is_eq(item, z))), ST.bad(flat(e)), ST.bad(e), bad_flat(e))

def one_flat(m: Maybe<&2, Nat>, +e: ST.Env, +r: ST.Rule) -> {ST.pure_one(m, flat(e), r) == ST.pure_one(m, e, r) : Bool}:
  match m:
    case None{}:
      {==}
    case Some{+i}:
      sends_flat(e, r, i)

def queue_flat(q: +List<G.Parcel>, +e: ST.Env, +r: ST.Rule) -> {ST.pure_queue(q, flat(e), r) == ST.pure_queue(q, e, r) : Bool}:
  match q:
    case Nil{}:
      {==}
    case Con{G.Parcel{+item, age}, +s}:
      both(ST.sends(flat(e), r, item), ST.sends(e, r, item), ST.pure_queue(s, flat(e), r), ST.pure_queue(s, e, r), sends_flat(e, r, item), queue_flat(s, e, r))

def load_flat(l: G.Load, +e: ST.Env, +r: ST.Rule) -> {ST.pure_load(l, flat(e), r) == ST.pure_load(l, e, r) : Bool}:
  match l:
    case G.Empty{}:
      {==}
    case G.One{+a, p}:
      sends_flat(e, r, a)
    case G.Two{+a, p, +b, q}:
      both(ST.sends(flat(e), r, a), ST.sends(e, r, a), ST.sends(flat(e), r, b), ST.sends(e, r, b), sends_flat(e, r, a), sends_flat(e, r, b))
    case G.Three{+a, p, +b, q, +c, s}:
      both(ST.sends(flat(e), r, a), ST.sends(e, r, a), Bool.and(ST.sends(flat(e), r, b), ST.sends(flat(e), r, c)), Bool.and(ST.sends(e, r, b), ST.sends(e, r, c)), sends_flat(e, r, a),
        both(ST.sends(flat(e), r, b), ST.sends(e, r, b), ST.sends(flat(e), r, c), ST.sends(e, r, c), sends_flat(e, r, b), sends_flat(e, r, c)))

def held_flat(+held: +List<Nat>, +e: ST.Env, +r: ST.Rule) -> {ST.none_of(held, flat(e), r) == ST.none_of(held, e, r) : Bool}:
  Equal.cong(Nat, Bool, z => Bool.or(Bool.not(ST.strict(r)), ST.zero_at(held, z)), ST.bad(flat(e)), ST.bad(e), bad_flat(e))

def is_lift(c: G.Cell) -> Bool:
  match c:
    case G.Lift{timer, last, ps}:
      True{}
    case o:
      False{}

# But for an unloader, what a cell may hold is the same by the shapes.
def pure_flat(c: G.Cell, +e: ST.Env, +r: ST.Rule, n: Yes(Bool.not(is_lift(c)))) -> {ST.pure(c, flat(e), r) == ST.pure(c, e, r) : Bool}:
  match c:
    case G.Belt{load, low, nap}:
      load_flat(load, e, r)
    case G.Craft{+m, +held, p, turn}:
      both(ST.good_maker(m, flat(e)), ST.good_maker(m, e), ST.none_of(held, flat(e), r), ST.none_of(held, e, r), good_flat(m, e), held_flat(held, e, r))
    case G.Held{item, from, gate, age, turns}:
      one_flat(item, e, r)
    case G.Lanes{seen, +a, +b, +c2, +d}:
      both(Bool.and(ST.pure_queue(a, flat(e), r), ST.pure_queue(b, flat(e), r)), Bool.and(ST.pure_queue(a, e, r), ST.pure_queue(b, e, r)), Bool.and(ST.pure_queue(c2, flat(e), r), ST.pure_queue(d, flat(e), r)), Bool.and(ST.pure_queue(c2, e, r), ST.pure_queue(d, e, r)),
        both(ST.pure_queue(a, flat(e), r), ST.pure_queue(a, e, r), ST.pure_queue(b, flat(e), r), ST.pure_queue(b, e, r), queue_flat(a, e, r), queue_flat(b, e, r)),
        both(ST.pure_queue(c2, flat(e), r), ST.pure_queue(c2, e, r), ST.pure_queue(d, flat(e), r), ST.pure_queue(d, e, r), queue_flat(c2, e, r), queue_flat(d, e, r)))
    case G.Stock{+held, take, turn, +buffer, count, had}:
      both(ST.none_of(held, flat(e), r), ST.none_of(held, e, r), ST.pure_queue(buffer, flat(e), r), ST.pure_queue(buffer, e, r), held_flat(held, e, r), queue_flat(buffer, e, r))
    case G.Tray{last, count, full, cool, warm, turn}:
      one_flat(last, e, r)
    case G.Lift{timer, last, +ps}:
      Empty.absurd({ST.pals(ps, flat(e), r) == ST.pals(ps, e, r) : Bool}, M.clash(n))
    case G.Flips{+e1, +n1, +w1, +s1}:
      {==}
    case G.Still{}:
      {==}

def of_shape(c: G.Cell, +e: ST.Env, +r: ST.Rule, +p: Yes(all_plain(ST.rules(e))), +y: Yes(ST.pure(c, flat(e), r))) -> Yes(ST.pure(c, e, r)):
  match c:
    case G.Lift{timer, last, +ps}:
      pals_flat(ps, e, r, p, y)
    case G.Belt{+load, +low, +nap}:
      %pure_flat(G.Belt{load, low, nap}, e, r, {==}) : Yes(_)
      y
    case G.Craft{+mk, +hd, +pg, +tn}:
      %pure_flat(G.Craft{mk, hd, pg, tn}, e, r, {==}) : Yes(_)
      y
    case G.Held{+it, +fr, +gt, +ag, +ts}:
      %pure_flat(G.Held{it, fr, gt, ag, ts}, e, r, {==}) : Yes(_)
      y
    case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      %pure_flat(G.Lanes{sn, e1, n1, w1, s1}, e, r, {==}) : Yes(_)
      y
    case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      %pure_flat(G.Stock{hd, tk, tn, bf, ct, hh}, e, r, {==}) : Yes(_)
      y
    case G.Flips{+e1, +n1, +w1, +s1}:
      %pure_flat(G.Flips{e1, n1, w1, s1}, e, r, {==}) : Yes(_)
      y
    case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      %pure_flat(G.Tray{ls, ct, fl, cl, wm, tn}, e, r, {==}) : Yes(_)
      y
    case G.Still{}:
      %pure_flat(G.Still{}, e, r, {==}) : Yes(_)
      y

def in_shape(c: G.Cell, +e: ST.Env, +r: ST.Rule, +y: Yes(ST.pure(c, e, r))) -> Yes(ST.pure(c, flat(e), r)):
  match c:
    case G.Lift{timer, last, +ps}:
      pals_shape(ps, e, r, y)
    case G.Belt{+load, +low, +nap}:
      %Equal.sym(Bool, ST.pure(G.Belt{load, low, nap}, flat(e), r), ST.pure(G.Belt{load, low, nap}, e, r), pure_flat(G.Belt{load, low, nap}, e, r, {==})) : Yes(_)
      y
    case G.Craft{+mk, +hd, +pg, +tn}:
      %Equal.sym(Bool, ST.pure(G.Craft{mk, hd, pg, tn}, flat(e), r), ST.pure(G.Craft{mk, hd, pg, tn}, e, r), pure_flat(G.Craft{mk, hd, pg, tn}, e, r, {==})) : Yes(_)
      y
    case G.Held{+it, +fr, +gt, +ag, +ts}:
      %Equal.sym(Bool, ST.pure(G.Held{it, fr, gt, ag, ts}, flat(e), r), ST.pure(G.Held{it, fr, gt, ag, ts}, e, r), pure_flat(G.Held{it, fr, gt, ag, ts}, e, r, {==})) : Yes(_)
      y
    case G.Lanes{+sn, +e1, +n1, +w1, +s1}:
      %Equal.sym(Bool, ST.pure(G.Lanes{sn, e1, n1, w1, s1}, flat(e), r), ST.pure(G.Lanes{sn, e1, n1, w1, s1}, e, r), pure_flat(G.Lanes{sn, e1, n1, w1, s1}, e, r, {==})) : Yes(_)
      y
    case G.Stock{+hd, +tk, +tn, +bf, +ct, +hh}:
      %Equal.sym(Bool, ST.pure(G.Stock{hd, tk, tn, bf, ct, hh}, flat(e), r), ST.pure(G.Stock{hd, tk, tn, bf, ct, hh}, e, r), pure_flat(G.Stock{hd, tk, tn, bf, ct, hh}, e, r, {==})) : Yes(_)
      y
    case G.Flips{+e1, +n1, +w1, +s1}:
      %Equal.sym(Bool, ST.pure(G.Flips{e1, n1, w1, s1}, flat(e), r), ST.pure(G.Flips{e1, n1, w1, s1}, e, r), pure_flat(G.Flips{e1, n1, w1, s1}, e, r, {==})) : Yes(_)
      y
    case G.Tray{+ls, +ct, +fl, +cl, +wm, +tn}:
      %Equal.sym(Bool, ST.pure(G.Tray{ls, ct, fl, cl, wm, tn}, flat(e), r), ST.pure(G.Tray{ls, ct, fl, cl, wm, tn}, e, r), pure_flat(G.Tray{ls, ct, fl, cl, wm, tn}, e, r, {==})) : Yes(_)
      y
    case G.Still{}:
      %Equal.sym(Bool, ST.pure(G.Still{}, flat(e), r), ST.pure(G.Still{}, e, r), pure_flat(G.Still{}, e, r, {==})) : Yes(_)
      y
