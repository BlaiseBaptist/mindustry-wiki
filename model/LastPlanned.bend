import Base
import ./Arith.bend as A
import ./BlockPlace.bend as BP
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Last.bend as Last
import ./LastCanon.bend as K
import ./LastFull.bend as U
import ./LastLoose.bend as Z
import ./LastPairs.bend as Q
import ./LastPlan.bend as W
import ./LastRoles.bend as R
import ./LastSet.bend as S
import ./LastSorted.bend as D
import ./LastWet.bend as X
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# A print built to a plan (LastPlan) with a run that ends at an outlet never works.

def Yes(b: Bool) -> Data:
  M.Yes(b)

# ---- Equal blocks and items, as in LastAnyBuild ----

def code(b: B.Block) -> Nat:
  match b:
    case B.Smelter{}:
      0n
    case B.Node{}:
      1n
    case B.Conveyor{}:
      2n
    case B.Titanium{}:
      3n
    case B.Armored{}:
      4n
    case B.Plastanium{}:
      5n
    case B.Junction{}:
      6n
    case B.Bridge{}:
      7n
    case B.Phase{}:
      8n
    case B.Sorter{}:
      9n
    case B.Inverted{}:
      10n
    case B.Router{}:
      11n
    case B.Distributor{}:
      12n
    case B.Overflow{}:
      13n
    case B.Underflow{}:
      14n
    case B.Unloader{}:
      15n
    case B.Driver{}:
      16n
    case B.Void{}:
      17n

def named(n: Nat) -> B.Block:
  match n:
    case 0n:
      B.Smelter{}
    case 1n:
      B.Node{}
    case 2n:
      B.Conveyor{}
    case 3n:
      B.Titanium{}
    case 4n:
      B.Armored{}
    case 5n:
      B.Plastanium{}
    case 6n:
      B.Junction{}
    case 7n:
      B.Bridge{}
    case 8n:
      B.Phase{}
    case 9n:
      B.Sorter{}
    case 10n:
      B.Inverted{}
    case 11n:
      B.Router{}
    case 12n:
      B.Distributor{}
    case 13n:
      B.Overflow{}
    case 14n:
      B.Underflow{}
    case 15n:
      B.Unloader{}
    case 16n:
      B.Driver{}
    case _:
      B.Void{}

def named_code(b: B.Block) -> {named(code(b)) == b : B.Block}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      {==}
    case B.Inverted{}:
      {==}
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      {==}
    case B.Underflow{}:
      {==}
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def set_is(a: Maybe<&2, M.Item>, b: Maybe<&2, M.Item>) -> Bool:
  match a b:
    case None{} None{}:
      True{}
    case Some{x} Some{y}:
      M.same_item(x, y)
    case _ _:
      False{}

def block_true(+a: B.Block, +b: B.Block, +h: Yes(Nat.is_eq(code(a), code(b)))) -> {a == b : B.Block}:
  Equal.trans(B.Block, a, named(code(a)), b, Equal.sym(B.Block, named(code(a)), a, named_code(a)),
    Equal.trans(B.Block, named(code(a)), named(code(b)), b, Equal.cong(Nat, B.Block, k => named(k), code(a), code(b), A.eq_of_is_eq(code(a), code(b), h)), named_code(b)))

def item_true(a: M.Item, b: M.Item, h: Yes(M.same_item(a, b))) -> {a == b : M.Item}:
  match a b:
    case M.Coal{} M.Coal{}:
      {==}
    case M.Sand{} M.Sand{}:
      {==}
    case M.Silicon{} M.Silicon{}:
      {==}
    case M.Coal{} M.Sand{}:
      Empty.absurd({M.Coal{} == M.Sand{} : M.Item}, M.clash(h))
    case M.Coal{} M.Silicon{}:
      Empty.absurd({M.Coal{} == M.Silicon{} : M.Item}, M.clash(h))
    case M.Sand{} M.Coal{}:
      Empty.absurd({M.Sand{} == M.Coal{} : M.Item}, M.clash(h))
    case M.Sand{} M.Silicon{}:
      Empty.absurd({M.Sand{} == M.Silicon{} : M.Item}, M.clash(h))
    case M.Silicon{} M.Coal{}:
      Empty.absurd({M.Silicon{} == M.Coal{} : M.Item}, M.clash(h))
    case M.Silicon{} M.Sand{}:
      Empty.absurd({M.Silicon{} == M.Sand{} : M.Item}, M.clash(h))

def set_true(a: Maybe<&2, M.Item>, b: Maybe<&2, M.Item>, +h: Yes(set_is(a, b))) -> {a == b : Maybe<&2, M.Item>}:
  match a b:
    case None{} None{}:
      {==}
    case None{} Some{y}:
      Empty.absurd({None{} == Some{y} : Maybe<&2, M.Item>}, M.clash(h))
    case Some{x} None{}:
      Empty.absurd({Some{x} == None{} : Maybe<&2, M.Item>}, M.clash(h))
    case Some{+x} Some{+y}:
      Equal.cong(M.Item, Maybe<&2, M.Item>, z => Some{z}, x, y, item_true(x, y, h))


# ---- Built to the plan ----

def starts(plan: +List<W.Slot>, +dx: Nat, +dy: Nat) -> +List<Game.Link>:
  match plan:
    case Nil{}:
      Nil{}
    case Con{W.Slot{b, x, y, set, None{}}, p}:
      starts(p, dx, dy)
    case Con{W.Slot{b, +x, +y, set, Some{k}}, p}:
      Game.Link{Nat.add(dx, x), Nat.add(dy, y)} <> starts(p, dx, dy)

def tos(plan: +List<W.Slot>, +dx: Nat, +dy: Nat) -> +List<Maybe<&2, Game.Link>>:
  match plan:
    case Nil{}:
      Nil{}
    case Con{W.Slot{b, x, y, set, to}, p}:
      BP.move_to(to, dx, dy) <> tos(p, dx, dy)

def set_ok(s: Maybe<&2, Maybe<&2, M.Item>>, i: Maybe<&2, M.Item>) -> Bool:
  match s:
    case None{}:
      True{}
    case Some{j}:
      set_is(i, j)

# The tile is the one that the plan has here: block, place, stored item if it counts, and its link (LastRoles.role).
def fits(s: W.Slot, t: B.Tile, +dx: Nat, +dy: Nat) -> Bool:
  match s t:
    case W.Slot{b, x, y, set, to} B.Tile{b2, x2, y2, r, i, to2, ls}:
      Nat.is_eq(code(b2), code(b)) && (D.same_spot(Game.Link{x2, y2}, Game.Link{Nat.add(dx, x), Nat.add(dy, y)}) && set_ok(set, i))

def built_to(plan: +List<W.Slot>, ts: +List<B.Tile>, +dx: Nat, +dy: Nat) -> Bool:
  match plan ts:
    case Nil{} Nil{}:
      True{}
    case Con{s, p} Con{t, r}:
      fits(s, t, dx, dy) && built_to(p, r, dx, dy)
    case Nil{} Con{t, r}:
      False{}
    case Con{s, p} Nil{}:
      False{}

def item_or(s: Maybe<&2, Maybe<&2, M.Item>>, +i: Maybe<&2, M.Item>, +h: Yes(set_ok(s, i))) -> {i == W.set_or(s, i) : Maybe<&2, M.Item>}:
  match s:
    case None{}:
      {==}
    case Some{+j}:
      set_true(i, j, h)

def tile_of(s: W.Slot, i: Maybe<&2, M.Item>, r: Game.Rot) -> B.Tile:
  match s:
    case W.Slot{b, x, y, set, to}:
      B.Tile{b, x, y, r, W.set_or(set, i), to, Nil{}}

def one_same(s: W.Slot, t: B.Tile, +rs: +List<B.Tile>, +dx: Nat, +dy: Nat, +h: Yes(fits(s, t, dx, dy))) -> {R.relinks(t <> rs, tos(s <> Nil{}, dx, dy)) == BP.move_tile(tile_of(s, W.store(t <> rs), W.turn(t <> rs)), dx, dy) <> R.relinks(rs, Nil{}) : +List<B.Tile>}:
  match s t:
    case W.Slot{+b, +x, +y, +set, +to} B.Tile{+b2, +x2, +y2, +r, +i, +to2, +ls}:
      +k1 = {Nat.is_eq(code(b2), code(b)) : Bool}
      +k2 = {D.same_spot(Game.Link{x2, y2}, Game.Link{Nat.add(dx, x), Nat.add(dy, y)}) : Bool}
      +k3 = {set_ok(set, i) : Bool}
      +h2 = {M.right(k1, k2 && k3, h) : Yes(k2 && k3)}
      +hs = {M.left(k2, k3, h2) : Yes(k2)}
      +l = {R.relinks(rs, Nil{}) : +List<B.Tile>}
      +was = {B.Tile{b2, x2, y2, r, i, BP.move_to(to, dx, dy), Nil{}} <> l : +List<B.Tile>}
      %block_true(b2, b, M.left(k1, k2 && k3, h)) : {was == B.Tile{_, Nat.add(dx, x), Nat.add(dy, y), r, W.set_or(set, i), BP.move_to(to, dx, dy), Nil{}} <> l : +List<B.Tile>}
      %A.eq_of_is_eq(x2, Nat.add(dx, x), M.left(Nat.is_eq(x2, Nat.add(dx, x)), Nat.is_eq(y2, Nat.add(dy, y)), hs)) : {was == B.Tile{b2, _, Nat.add(dy, y), r, W.set_or(set, i), BP.move_to(to, dx, dy), Nil{}} <> l : +List<B.Tile>}
      %A.eq_of_is_eq(y2, Nat.add(dy, y), M.right(Nat.is_eq(x2, Nat.add(dx, x)), Nat.is_eq(y2, Nat.add(dy, y)), hs)) : {was == B.Tile{b2, x2, _, r, W.set_or(set, i), BP.move_to(to, dx, dy), Nil{}} <> l : +List<B.Tile>}
      %item_or(set, i, M.right(k2, k3, h2)) : {was == B.Tile{b2, x2, y2, r, _, BP.move_to(to, dx, dy), Nil{}} <> l : +List<B.Tile>}
      {==}

def head_of(-A: Data, ts: +List<A>, +d: A) -> A:
  match ts:
    case Nil{}:
      d
    case Con{t, r}:
      t

def step_same(s: W.Slot, +t: B.Tile, +rs: +List<B.Tile>, +p: +List<W.Slot>, +dx: Nat, +dy: Nat, +h: Yes(fits(s, t, dx, dy)), +e: {R.relinks(rs, tos(p, dx, dy)) == BP.move_tiles(W.clean(p, rs), dx, dy) : +List<B.Tile>}) ->
    {R.relinks(t <> rs, tos(s <> p, dx, dy)) == BP.move_tiles(W.clean(s <> p, t <> rs), dx, dy) : +List<B.Tile>}:
  match s:
    case W.Slot{+b, +x, +y, +set, +to}:
      +a = {R.relink(t, BP.move_to(to, dx, dy)) : B.Tile}
      +c = {BP.move_tile(B.Tile{b, x, y, W.turn(t <> rs), W.set_or(set, W.store(t <> rs)), to, Nil{}}, dx, dy) : B.Tile}
      %e : {a <> R.relinks(rs, tos(p, dx, dy)) == c <> _ : +List<B.Tile>}
      Equal.cong(B.Tile, +List<B.Tile>, z => z <> R.relinks(rs, tos(p, dx, dy)), a, c,
        Equal.cong(+List<B.Tile>, B.Tile, z => head_of(B.Tile, z, a), a <> R.relinks(rs, Nil{}), c <> R.relinks(rs, Nil{}), one_same(W.Slot{b, x, y, set, to}, t, rs, dx, dy, h)))

# The print with the links of the plan is the clean copy, moved.
def copy_same(plan: +List<W.Slot>, ts: +List<B.Tile>, +dx: Nat, +dy: Nat, +h: Yes(built_to(plan, ts, dx, dy))) -> {R.relinks(ts, tos(plan, dx, dy)) == BP.move_tiles(W.clean(plan, ts), dx, dy) : +List<B.Tile>}:
  match plan ts:
    case Nil{} Nil{}:
      {==}
    case Con{+s, +p} Con{+t, +r}:
      step_same(s, t, r, p, dx, dy, M.left(fits(s, t, dx, dy), built_to(p, r, dx, dy), h), copy_same(p, r, dx, dy, M.right(fits(s, t, dx, dy), built_to(p, r, dx, dy), h)))
    case Nil{} Con{t, r}:
      Empty.absurd({R.relinks(t <> r, Nil{}) == Nil{} : +List<B.Tile>}, M.clash(h))
    case Con{+s, +p} Nil{}:
      Empty.absurd({R.relinks(Nil{}, tos(s <> p, dx, dy)) == BP.move_tiles(W.clean(s <> p, Nil{}), dx, dy) : +List<B.Tile>}, M.clash(h))

# ---- The site counts from 4, 4 ----

def among_up(ss: +List<Game.Link>, k: Game.Link) -> {D.among(ss, k) == D.among(B.shift_links(ss), B.shift_link(k)) : Bool}:
  match ss k:
    case Nil{} k:
      {==}
    case Con{Game.Link{+u, +v}, +r} Game.Link{+x, +y}:
      Equal.cong(Bool, Bool, z => (Nat.is_eq(u, x) && Nat.is_eq(v, y)) || z, D.among(r, Game.Link{x, y}), D.among(B.shift_links(r), B.shift_link(Game.Link{x, y})), among_up(r, Game.Link{x, y}))

def to_up(a: Maybe<&2, Game.Link>, b: Maybe<&2, Game.Link>) -> {R.same_to(a, b) == R.same_to(B.shift_to(a), B.shift_to(b)) : Bool}:
  match a b:
    case None{} None{}:
      {==}
    case Some{Game.Link{x, y}} Some{Game.Link{u, v}}:
      {==}
    case None{} Some{j}:
      {==}
    case Some{k} None{}:
      {==}

def aims_up(+ss: +List<Game.Link>, to: Maybe<&2, Game.Link>) -> {R.aims(ss, to) == R.aims(B.shift_links(ss), B.shift_to(to)) : Bool}:
  match to:
    case None{}:
      {==}
    case Some{+k}:
      Equal.cong(Bool, Bool, z => Bool.not(z), D.among(ss, k), D.among(B.shift_links(ss), B.shift_link(k)), among_up(ss, k))

def up(t: B.Tile) -> B.Tile:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      B.Tile{b, 4n+x, 4n+y, r, i, B.shift_to(to), B.shift_links(ls)}

def up_is(t: B.Tile, +r: +List<B.Tile>) -> {B.shift(t <> r) == up(t) <> B.shift(r) : +List<B.Tile>}:
  match t:
    case B.Tile{b, x, y, r0, i, to, ls}:
      {==}

def role_up(+ss: +List<Game.Link>, e: Game.Link, +eto: Maybe<&2, Game.Link>, t: B.Tile, +to2: Maybe<&2, Game.Link>) -> {R.role(ss, e, eto, t, to2) == R.role(B.shift_links(ss), B.shift_link(e), B.shift_to(eto), up(t), B.shift_to(to2)) : Bool}:
  match e t:
    case Game.Link{+ex, +ey} B.Tile{+b, +x, +y, r, i, +to, ls}:
      +ph = {R.is_phase(b) : Bool}
      +no = {Bool.not(K.bridges(b)) : Bool}
      +at = {D.same_spot(Game.Link{ex, ey}, Game.Link{x, y}) : Bool}
      +was = {R.role(ss, Game.Link{ex, ey}, eto, B.Tile{b, x, y, r, i, to, ls}, to2) : Bool}
      +s4 = {B.shift_links(ss) : +List<Game.Link>}
      %among_up(ss, Game.Link{x, y}) : {was == no || (ph && ((_ && R.same_to(B.shift_to(to), B.shift_to(to2))) || (at && (R.same_to(B.shift_to(to), B.shift_to(eto)) && R.same_to(None{}, B.shift_to(to2)))))) : Bool}
      +am = {D.among(ss, Game.Link{x, y}) : Bool}
      %to_up(to, to2) : {was == no || (ph && ((am && _) || (at && (R.same_to(B.shift_to(to), B.shift_to(eto)) && R.same_to(None{}, B.shift_to(to2)))))) : Bool}
      %to_up(to, eto) : {was == no || (ph && ((am && R.same_to(to, to2)) || (at && (_ && R.same_to(None{}, B.shift_to(to2)))))) : Bool}
      %to_up(None{}, to2) : {was == no || (ph && ((am && R.same_to(to, to2)) || (at && (R.same_to(to, eto) && _)))) : Bool}
      {==}

def tos_up(ps: +List<Maybe<&2, Game.Link>>) -> +List<Maybe<&2, Game.Link>>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{p, r}:
      B.shift_to(p) <> tos_up(r)

def roles_up(+ss: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, ts: +List<B.Tile>, ps: +List<Maybe<&2, Game.Link>>) -> {R.roles(ss, e, eto, ts, ps) == R.roles(B.shift_links(ss), B.shift_link(e), B.shift_to(eto), B.shift(ts), tos_up(ps)) : Bool}:
  match ts ps:
    case Nil{} ps:
      {==}
    case Con{+t, +r} Nil{}:
      +ss4 = {B.shift_links(ss) : +List<Game.Link>}
      %Equal.sym(+List<B.Tile>, B.shift(t <> r), up(t) <> B.shift(r), up_is(t, r)) : {R.roles(ss, e, eto, t <> r, Nil{}) == R.roles(ss4, B.shift_link(e), B.shift_to(eto), _, Nil{}) : Bool}
      %role_up(ss, e, eto, t, None{}) : {R.roles(ss, e, eto, t <> r, Nil{}) == _ && R.roles(ss4, B.shift_link(e), B.shift_to(eto), B.shift(r), Nil{}) : Bool}
      %roles_up(ss, e, eto, r, Nil{}) : {R.roles(ss, e, eto, t <> r, Nil{}) == R.role(ss, e, eto, t, None{}) && _ : Bool}
      {==}
    case Con{+t, +r} Con{+o, +s}:
      +ss4 = {B.shift_links(ss) : +List<Game.Link>}
      %Equal.sym(+List<B.Tile>, B.shift(t <> r), up(t) <> B.shift(r), up_is(t, r)) : {R.roles(ss, e, eto, t <> r, o <> s) == R.roles(ss4, B.shift_link(e), B.shift_to(eto), _, B.shift_to(o) <> tos_up(s)) : Bool}
      %role_up(ss, e, eto, t, o) : {R.roles(ss, e, eto, t <> r, o <> s) == _ && R.roles(ss4, B.shift_link(e), B.shift_to(eto), B.shift(r), tos_up(s)) : Bool}
      %roles_up(ss, e, eto, r, s) : {R.roles(ss, e, eto, t <> r, o <> s) == R.role(ss, e, eto, t, o) && _ : Bool}
      {==}

def relink_up(t: B.Tile, +to2: Maybe<&2, Game.Link>) -> {up(R.relink(t, to2)) == R.relink(up(t), B.shift_to(to2)) : B.Tile}:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      {==}

def relinks_up(ts: +List<B.Tile>, ps: +List<Maybe<&2, Game.Link>>) -> {B.shift(R.relinks(ts, ps)) == R.relinks(B.shift(ts), tos_up(ps)) : +List<B.Tile>}:
  match ts ps:
    case Nil{} ps:
      {==}
    case Con{B.Tile{+b, +x, +y, +r0, +i, +to, +ls}, +r} Nil{}:
      Equal.cong(+List<B.Tile>, +List<B.Tile>, z => B.Tile{b, 4n+x, 4n+y, r0, i, None{}, Nil{}} <> z, B.shift(R.relinks(r, Nil{})), R.relinks(B.shift(r), Nil{}), relinks_up(r, Nil{}))
    case Con{B.Tile{+b, +x, +y, +r0, +i, +to, +ls}, +r} Con{+o, +s}:
      Equal.cong(+List<B.Tile>, +List<B.Tile>, z => B.Tile{b, 4n+x, 4n+y, r0, i, B.shift_to(o), Nil{}} <> z, B.shift(R.relinks(r, s)), R.relinks(B.shift(r), tos_up(s)), relinks_up(r, s))

# ---- The linked pairs of the print and of its copy ----

# Tiles that differ in their links only have the same blocks outside.
def tail_cut(+ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +y: Yes(Z.dry(ins, ts))) -> {Q.tail_of(ts, ins, outs) == Q.tail_of(Z.cuts(ts), ins, outs) : +List<B.Tile>}:
  +ld = {B.leads(ins, ts, B.tlen(ts)) : B.Leads}
  %Z.ins_cut(ins, ts, y) : {Q.tail_of(ts, ins, outs) == Z.outer(_, B.drains(outs, Z.cuts(ts))) : +List<B.Tile>}
  %Z.drains_cut(outs, ts) : {Q.tail_of(ts, ins, outs) == Z.outer(ld, _) : +List<B.Tile>}
  {==}

def tail_same(+ts: +List<B.Tile>, +us: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +y: Yes(Z.dry(ins, ts)), +y2: Yes(Z.dry(ins, us)), +e: {Z.cuts(ts) == Z.cuts(us) : +List<B.Tile>}) -> {Q.tail_of(ts, ins, outs) == Q.tail_of(us, ins, outs) : +List<B.Tile>}:
  Equal.trans(+List<B.Tile>, Q.tail_of(ts, ins, outs), Q.tail_of(Z.cuts(ts), ins, outs), Q.tail_of(us, ins, outs), tail_cut(ts, ins, outs, y),
    Equal.trans(+List<B.Tile>, Q.tail_of(Z.cuts(ts), ins, outs), Q.tail_of(Z.cuts(us), ins, outs), Q.tail_of(us, ins, outs), Equal.cong(+List<B.Tile>, +List<B.Tile>, z => Q.tail_of(z, ins, outs), Z.cuts(ts), Z.cuts(us), e),
      Equal.sym(+List<B.Tile>, Q.tail_of(us, ins, outs), Q.tail_of(Z.cuts(us), ins, outs), tail_cut(us, ins, outs, y2))))

def dry_same(+ts: +List<B.Tile>, +us: +List<B.Tile>, +ins: +List<P.Inlet>, +y: Yes(Z.dry(ins, us)), +e: {Z.cuts(ts) == Z.cuts(us) : +List<B.Tile>}) -> Yes(Z.dry(ins, ts)):
  Equal.trans(Bool, Z.dry(ins, ts), Z.dry(ins, Z.cuts(ts)), True{}, S.dry_cut(ins, ts),
    Equal.trans(Bool, Z.dry(ins, Z.cuts(ts)), Z.dry(ins, Z.cuts(us)), True{}, Equal.cong(+List<B.Tile>, Bool, z => Z.dry(ins, z), Z.cuts(ts), Z.cuts(us), e),
      Equal.trans(Bool, Z.dry(ins, Z.cuts(us)), Z.dry(ins, us), True{}, Equal.sym(Bool, Z.dry(ins, us), Z.dry(ins, Z.cuts(us)), S.dry_cut(ins, us)), y)))

def pairs_same(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +ps: +List<Maybe<&2, Game.Link>>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gr: +List<Game.Link>, +gr2: +List<Game.Link>, +ss: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +a: Yes(R.aims(ss, eto)), +r: Yes(R.roles(ss, e, eto, ts, ps)),
    +y: Yes(Z.dry(ins, B.shift(R.relinks(ts, ps))))) ->
    {Z.pairs(B.Design{B.Layout{w, h, ts}, ins, outs, gr}) == Z.pairs(B.Design{B.Layout{w, h, R.relinks(ts, ps)}, ins, outs, gr2}) : +List<Maybe<&2, B.Way>>}:
  +us = {R.relinks(ts, ps) : +List<B.Tile>}
  +t4 = {B.shift(ts) : +List<B.Tile>}
  +u4 = {B.shift(us) : +List<B.Tile>}
  +cy = {Equal.trans(+List<B.Tile>, Z.cuts(t4), B.shift(Z.cuts(ts)), Z.cuts(u4), Z.shift_cut(ts),
    Equal.trans(+List<B.Tile>, B.shift(Z.cuts(ts)), B.shift(Z.cuts(us)), Z.cuts(u4), Equal.cong(+List<B.Tile>, +List<B.Tile>, z => B.shift(z), Z.cuts(ts), Z.cuts(us), R.cuts_relink(ts, ps)),
      Equal.sym(+List<B.Tile>, Z.cuts(u4), B.shift(Z.cuts(us)), Z.shift_cut(us)))) : {Z.cuts(t4) == Z.cuts(u4) : +List<B.Tile>}}
  +yt = {dry_same(t4, u4, ins, y, cy) : Yes(Z.dry(ins, t4))}
  +tl = {Q.tail_of(t4, ins, outs) : +List<B.Tile>}
  +was = {Z.ways(Z.cat(t4, tl), Z.cat(t4, tl)) : +List<Maybe<&2, B.Way>>}
  %tail_same(t4, u4, ins, outs, yt, y, cy) : {was == Z.ways(Z.cat(u4, _), Z.cat(u4, _)) : +List<Maybe<&2, B.Way>>}
  %Equal.sym(+List<B.Tile>, u4, R.relinks(t4, tos_up(ps)), relinks_up(ts, ps)) : {was == Z.ways(Z.cat(_, tl), Z.cat(_, tl)) : +List<Maybe<&2, B.Way>>}
  R.all_ways(B.shift_links(ss), B.shift_link(e), B.shift_to(eto), t4, tos_up(ps), tl, Equal.trans(Bool, R.aims(B.shift_links(ss), B.shift_to(eto)), R.aims(ss, eto), True{}, Equal.sym(Bool, R.aims(ss, eto), R.aims(B.shift_links(ss), B.shift_to(eto)), aims_up(ss, eto)), a),
    Q.tail_bare(t4, ins, outs, yt), Equal.trans(Bool, R.roles(B.shift_links(ss), B.shift_link(e), B.shift_to(eto), t4, tos_up(ps)), R.roles(ss, e, eto, ts, ps), True{},
      Equal.sym(Bool, R.roles(ss, e, eto, ts, ps), R.roles(B.shift_links(ss), B.shift_link(e), B.shift_to(eto), t4, tos_up(ps)), roles_up(ss, e, eto, ts, ps)), r))

# ---- Power ----

# The smelters and the linked phase conveyors of the plan have power.
def bright(plan: +List<W.Slot>, on: +List<Bool>) -> Bool:
  match plan on:
    case Nil{} on:
      True{}
    case Con{s, p} Con{b, r}:
      (Bool.not(W.needs(s)) || b) && bright(p, r)
    case Con{s, p} Nil{}:
      False{}

def lit_bit(a: Bool, b: Bool, +h: Yes(Bool.not(a) || b)) -> {b == a || b : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      Empty.absurd({False{} == True{} : Bool}, M.clash(h))
    case False{} b:
      {==}

def lit_is(plan: +List<W.Slot>, on: +List<Bool>, +h: Yes(bright(plan, on))) -> {on == W.lit(plan, on) : +List<Bool>}:
  match plan on:
    case Nil{} on:
      {==}
    case Con{+s, +p} Con{+b, +r}:
      %lit_bit(W.needs(s), b, M.left(Bool.not(W.needs(s)) || b, bright(p, r), h)) : {b <> r == _ <> W.lit(p, r) : +List<Bool>}
      %lit_is(p, r, M.right(Bool.not(W.needs(s)) || b, bright(p, r), h)) : {b <> r == b <> _ : +List<Bool>}
      {==}
    case Con{+s, +p} Nil{}:
      Empty.absurd({Nil{} == W.lit(s <> p, Nil{}) : +List<Bool>}, M.clash(h))

# ---- The law ----

# Every block of the plan is one that Blocks models.
def can(plan: +List<W.Slot>) -> Bool:
  match plan:
    case Nil{}:
      True{}
    case Con{W.Slot{b, x, y, set, to}, p}:
      B.modelled(b) && can(p)

def modelled_or(+m: Bool, +i: Bool, +h: Yes(m)) -> Yes(m || i):
  D.or_l(m, i, h)

def can_do(plan: +List<W.Slot>, ts: +List<B.Tile>, +dx: Nat, +dy: Nat, +c: Yes(can(plan)), +h: Yes(built_to(plan, ts, dx, dy))) -> Yes(B.all_modelled(ts)):
  match plan ts:
    case Nil{} Nil{}:
      {==}
    case Con{W.Slot{+b, +x, +y, +set, +to}, +p} Con{B.Tile{+b2, +x2, +y2, +r0, +i, +to2, +ls}, +r}:
      +s = {W.Slot{b, x, y, set, to} : W.Slot}
      +t = {B.Tile{b2, x2, y2, r0, i, to2, ls} : B.Tile}
      +f = {M.left(fits(s, t, dx, dy), built_to(p, r, dx, dy), h) : Yes(fits(s, t, dx, dy))}
      M.joined(B.modelled(b2) || B.idle_driver(t), B.all_modelled(r),
        modelled_or(B.modelled(b2), B.idle_driver(t), {%Equal.sym(B.Block, b2, b, block_true(b2, b, M.left(Nat.is_eq(code(b2), code(b)), D.same_spot(Game.Link{x2, y2}, Game.Link{Nat.add(dx, x), Nat.add(dy, y)}) && set_ok(set, i), f))) : Yes(B.modelled(_))
          M.left(B.modelled(b), can(p), c) : Yes(B.modelled(b2))}),
        can_do(p, r, dx, dy, M.right(B.modelled(b), can(p), c), M.right(fits(s, t, dx, dy), built_to(p, r, dx, dy), h)))
    case Nil{} Con{t, r}:
      Empty.absurd(Yes(B.all_modelled(t <> r)), M.clash(h))
    case Con{s, p} Nil{}:
      {==}

# With every inlet at the most that its block carries the print is the one that was run.
def Full(+plan: +List<W.Slot>, +ins: +List<P.Inlet>) -> Type:
  @+ts:+List<B.Tile> -> @+vs:+List<P.Inlet> -> {L.refit(W.own(ins, vs), Last.tops(W.own(ins, vs), W.clean(plan, ts))) == ins : +List<P.Inlet>}

# What the linked phase conveyors are and what the end stores. e: where the end stands.
def Linked(+plan: +List<W.Slot>, +ts: +List<B.Tile>, +lx: Nat, +ly: Nat, +e: Game.Link, +eto: Maybe<&2, Game.Link>) -> Data:
  M.Both(Yes(R.aims(starts(plan, lx, ly), eto)), Yes(R.roles(starts(plan, lx, ly), e, eto, ts, tos(plan, lx, ly))))

# d: the print as it stands, with the inlets' own rates.
def stood(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>) -> B.Design:
  B.Design{B.Layout{w, h, ts}, BP.move_ins(ins, lx, ly), BP.move_outs(outs, lx, ly), gr}

law planned_fails:
  for +q: Rate.Request
  for +n: Nat
  for +plan: +List<W.Slot>
  for +ins: +List<P.Inlet>
  for +outs: +List<P.Outlet>
  for +w: Nat
  for +h: Nat
  for +ts: +List<B.Tile>
  for +vs: +List<P.Inlet>
  for +lx: Nat
  for +ly: Nat
  for +gr: +List<Game.Link>
  for +e: Game.Link
  for +eto: Maybe<&2, Game.Link>
  for +four: Last.Needs_four(q, n)
  for run: W.Runs(plan, ins, outs)
  for calm: W.Calm(plan, ins, outs)
  for full: Full(plan, ins)
  for +ok: Yes(can(plan))
  for +b: Yes(built_to(plan, ts, lx, ly))
  for +k: Linked(plan, ts, lx, ly, e, eto)
  for +p: Yes(bright(plan, K.lights(B.site(stood(w, h, ts, ins, outs, lx, ly, gr)))))
  for o: L.works(q, stood(w, h, ts, W.own(ins, vs), outs, lx, ly, gr), n)
  Empty

def planned(+q: Rate.Request, +n: Nat, +plan: +List<W.Slot>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +vs: +List<P.Inlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>,
    +four: Last.Needs_four(q, n), run: W.Runs(plan, ins, outs), +c: Yes(S.calm(W.copy(plan, ins, outs, w, h, ts))), +fi: {L.refit(W.own(ins, vs), Last.tops(W.own(ins, vs), W.clean(plan, ts))) == ins : +List<P.Inlet>},
    +ok: Yes(can(plan)), +b: Yes(built_to(plan, ts, lx, ly)), +a: Yes(R.aims(starts(plan, lx, ly), eto)), +r: Yes(R.roles(starts(plan, lx, ly), e, eto, ts, tos(plan, lx, ly))),
    +p: Yes(bright(plan, K.lights(B.site(stood(w, h, ts, ins, outs, lx, ly, gr))))), o: L.works(q, stood(w, h, ts, W.own(ins, vs), outs, lx, ly, gr), n)) -> Empty:
  +us = {W.clean(plan, ts) : +List<B.Tile>}
  +mu = {BP.move_tiles(us, lx, ly) : +List<B.Tile>}
  +ps = {tos(plan, lx, ly) : +List<Maybe<&2, Game.Link>>}
  +rl = {R.relinks(ts, ps) : +List<B.Tile>}
  +mi = {BP.move_ins(ins, lx, ly) : +List<P.Inlet>}
  +mt = {BP.move_outs(outs, lx, ly) : +List<P.Outlet>}
  +on = {K.lights(B.site(stood(w, h, ts, ins, outs, lx, ly, gr))) : +List<Bool>}
  +cd = {copy_same(plan, ts, lx, ly, b) : {rl == mu : +List<B.Tile>}}
  +ev = {W.copy(plan, ins, outs, w, h, ts) : B.Design}
  +cm = {Equal.trans(Bool, S.calm(BP.move(ev, lx, ly)), S.calm(ev), True{}, Equal.sym(Bool, S.calm(ev), S.calm(BP.move(ev, lx, ly)), S.calm_move(lx, ly, ev)), c) : Yes(S.calm(BP.move(ev, lx, ly)))}
  +pl = {B.places_of(B.site(BP.move(ev, lx, ly))) : +List<B.Tile>}
  +dy = {M.right(B.apart(pl), Z.dry(mi, B.shift(mu)), M.right(Bool.not(B.has_tray(pl)), B.apart(pl) && Z.dry(mi, B.shift(mu)), cm)) : Yes(Z.dry(mi, B.shift(mu)))}
  U.ended(q, n, w, h, lx, ly, ts, us, W.own(ins, vs), ins, outs, gr, Nil{}, W.lit(plan, on), W.luck(), four, can_do(plan, ts, lx, ly, ok, b), c,
    Equal.trans(+List<B.Tile>, Z.cuts(ts), Z.cuts(rl), Z.cuts(mu), R.cuts_relink(ts, ps), Equal.cong(+List<B.Tile>, +List<B.Tile>, z => Z.cuts(z), rl, mu, cd)), fi,
    {%cd : {Z.pairs(B.Design{B.Layout{w, h, ts}, mi, mt, gr}) == Z.pairs(B.Design{B.Layout{w, h, _}, mi, mt, Nil{}}) : +List<Maybe<&2, B.Way>>}
      pairs_same(w, h, ts, ps, mi, mt, gr, Nil{}, starts(plan, lx, ly), e, eto, a, r, {%Equal.sym(+List<B.Tile>, rl, mu, cd) : Yes(Z.dry(mi, B.shift(_)))
        dy : Yes(Z.dry(mi, B.shift(rl)))}) : {Z.pairs(B.Design{B.Layout{w, h, ts}, mi, mt, gr}) == Z.pairs(B.Design{B.Layout{w, h, mu}, mi, mt, Nil{}}) : +List<Maybe<&2, B.Way>>}},
    lit_is(plan, on, p), X.soaks_faults(K.fresh(ev, W.lit(plan, on), W.luck()), run(w, h, ts, on)), o)

def planned_fails(q, n, plan, ins, outs, w, h, ts, vs, lx, ly, gr, e, eto, four, run, calm, full, ok, b, k, p, o):
  (+a, +r) = k
  planned(q, n, plan, ins, outs, w, h, ts, vs, lx, ly, gr, e, eto, four, run, calm(w, h, ts), full(ts, vs), ok, b, a, r, p, o)
