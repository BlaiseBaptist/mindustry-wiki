import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorFine.bend as FF
import ./FloorStir.bend as ST
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M

# WHETHER THE PARTS SUIT THE RULES (FloorStir.tidy) hangs on the kinds of the rules
# only, not on the cells, times and numbers in them (tidy_flat). So what is checked
# once for a print holds in every tick.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def shape(r: ST.Rule) -> ST.Rule:
  match r:
    case ST.Heavy{k, v}:
      ST.Heavy{FF.Orb{0n, 0n, 0n, 0}, 0n}
    case ST.Same{c}:
      ST.Same{G.Still{}}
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

def offer_flat(ws: +List<B.Way>, +parts: +List<G.Part>, +e: ST.Env, +item: Nat) -> {ST.safe_ways(ws, parts, flat(e), item) == ST.safe_ways(ws, parts, e, item) : Bool}:
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+to, +dir}, +q}:
      +p = {G.part_at(parts, Some{to}) : Maybe<&2, G.Part>}
      both(ST.way_safe(p, dir, flat(e), ST.rule_at(flat(e), Some{to}), item), ST.way_safe(p, dir, e, ST.rule_at(e, Some{to}), item), ST.safe_ways(q, parts, flat(e), item), ST.safe_ways(q, parts, e, item),
        Equal.cong(Bool, Bool, z => Bool.or(ST.refuses(p, dir), z), ST.safe(p, flat(e), ST.rule_at(flat(e), Some{to}), item), ST.safe(p, e, ST.rule_at(e, Some{to}), item), safe_flat(p, e, Some{to}, item)), offer_flat(q, parts, e, item))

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

def orb(+a: Bool, +b: Bool, +c: Bool, +d: Bool, +x: {a == b : Bool}, +y: {c == d : Bool}) -> {Bool.or(a, c) == Bool.or(b, d) : Bool}:
  Equal.trans(Bool, Bool.or(a, c), Bool.or(b, c), Bool.or(b, d), Equal.cong(Bool, Bool, z => Bool.or(z, c), a, b, x), Equal.cong(Bool, Bool, z => Bool.or(b, z), c, d, y))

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
