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

# ---- A stored link that leads nowhere ----

# to leads from x, y neither along its row nor along its column.
def askew(+x: Nat, +y: Nat, to: Maybe<&2, Game.Link>) -> Bool:
  match to:
    case None{}:
      False{}
    case Some{Game.Link{u, v}}:
      Bool.not(Nat.is_eq(x, u) || Nat.is_eq(y, v))

def askew_at(e: Game.Link, to: Maybe<&2, Game.Link>) -> Bool:
  match e:
    case Game.Link{x, y}:
      askew(x, y, to)

def wiped(c: Bool, to: Maybe<&2, Game.Link>) -> Maybe<&2, Game.Link>:
  match c:
    case True{}:
      None{}
    case False{}:
      to

# The tile at the place e without its stored link, if that leads nowhere.
def wipe(+e: Game.Link, t: B.Tile) -> B.Tile:
  match t:
    case B.Tile{b, +x, +y, r, i, +to, ls}:
      B.Tile{b, x, y, r, i, wiped(D.same_spot(e, Game.Link{x, y}) && askew(x, y, to), to), ls}

def wipes(+e: Game.Link, ts: +List<B.Tile>) -> +List<B.Tile>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      wipe(e, t) <> wipes(e, r)

def spot_if(c: Bool, +e: Game.Link, s: Maybe<&2, B.Spot>) -> Maybe<&2, B.Spot>:
  match c s:
    case False{} s:
      s
    case True{} None{}:
      None{}
    case True{} Some{B.Spot{k, t}}:
      Some{B.Spot{k, wipe(e, t)}}

def covers_wipe(+e: Game.Link, t: B.Tile, +x: Nat, +y: Nat) -> {B.covers(wipe(e, t), x, y) == B.covers(t, x, y) : Bool}:
  match t:
    case B.Tile{b, u, v, r, i, to, ls}:
      {==}

def NearSpot(+e: Game.Link, +s: Maybe<&2, B.Spot>, +s2: Maybe<&2, B.Spot>) -> Type:
  &c:Bool -> {s2 == spot_if(c, e, s) : Maybe<&2, B.Spot>}

def hit_near(c: Bool, +e: Game.Link, +k: Nat, +t: B.Tile, +p: Maybe<&2, B.Spot>, +q: Maybe<&2, B.Spot>, h: NearSpot(e, p, q)) -> NearSpot(e, B.hit(c, k, t, _ => p), B.hit(c, k, wipe(e, t), _ => q)):
  match c:
    case True{}:
      (True{}, {==})
    case False{}:
      h

def find_near(ts: +List<B.Tile>, +tl: +List<B.Tile>, +e: Game.Link, +k: Nat, +x: Nat, +y: Nat) -> NearSpot(e, B.find(Z.cat(ts, tl), k, x, y), B.find(Z.cat(wipes(e, ts), tl), k, x, y)):
  match ts:
    case Nil{}:
      (False{}, {==})
    case Con{+t, +r}:
      %Equal.sym(Bool, B.covers(wipe(e, t), x, y), B.covers(t, x, y), covers_wipe(e, t, x, y)) : NearSpot(e, B.find(t <> Z.cat(r, tl), k, x, y), B.hit(_, k, wipe(e, t), _ => B.find(Z.cat(wipes(e, r), tl), 1n+k, x, y)))
      hit_near(B.covers(t, x, y), e, k, t, B.find(Z.cat(r, tl), 1n+k, x, y), B.find(Z.cat(wipes(e, r), tl), 1n+k, x, y), find_near(r, tl, e, 1n+k, x, y))

# Not pointed at along a row or a column by a link that leads neither along the one nor the other.
def not_back(+x: Nat, +y: Nat, +qx: Nat, +qy: Nat, +tx: Nat, +ty: Nat, qto: Maybe<&2, Game.Link>, +a: Yes(askew(qx, qy, qto)), +ex: Yes(Nat.is_eq(qx, tx)), +ey: Yes(Nat.is_eq(qy, ty)), +al: Yes(Nat.is_eq(x, tx) || Nat.is_eq(y, ty))) -> {B.points_at(qto, x, y) == False{} : Bool}:
  match qto:
    case None{}:
      {==}
    case Some{Game.Link{+u, +v}}:
      K.no_true(Nat.is_eq(u, x) && Nat.is_eq(v, y), D.not_if(Nat.is_eq(u, x) && Nat.is_eq(v, y), +p => D.both_ways(Nat.is_eq(qx, u) || Nat.is_eq(qy, v), a,
        D.or_do(Nat.is_eq(x, tx), Nat.is_eq(y, ty), Yes(Nat.is_eq(qx, u) || Nat.is_eq(qy, v)), al,
          +k => D.or_l(Nat.is_eq(qx, u), Nat.is_eq(qy, v), {%Equal.sym(Nat, u, x, A.eq_of_is_eq(u, x, M.left(Nat.is_eq(u, x), Nat.is_eq(v, y), p))) : Yes(Nat.is_eq(qx, _))
            %Equal.sym(Nat, x, tx, A.eq_of_is_eq(x, tx, k)) : Yes(Nat.is_eq(qx, _))
            ex : Yes(Nat.is_eq(qx, u))}),
          +k => D.or_r(Nat.is_eq(qx, u), Nat.is_eq(qy, v), {%Equal.sym(Nat, v, y, A.eq_of_is_eq(v, y, M.right(Nat.is_eq(u, x), Nat.is_eq(v, y), p))) : Yes(Nat.is_eq(qy, _))
            %Equal.sym(Nat, y, ty, A.eq_of_is_eq(y, ty, k)) : Yes(Nat.is_eq(qy, _))
            ey : Yes(Nat.is_eq(qy, v))})))))

def six(s: Bool, a: Bool, b: Bool, c: Bool, d: Bool, f: Bool, +g: Bool, h: @+a1:Yes(a) -> @+b1:Yes(b) -> @+c1:Yes(c) -> {g == False{} : Bool}) ->
    {(s && (a && (b && (c && (d && (f && Bool.not(g))))))) == (s && (a && (b && (c && (d && (f && True{})))))) : Bool}:
  match s a b c:
    case False{} a b c:
      {==}
    case True{} False{} b c:
      {==}
    case True{} True{} False{} c:
      {==}
    case True{} True{} True{} False{}:
      {==}
    case True{} True{} True{} True{}:
      Equal.cong(Bool, Bool, z => d && (f && Bool.not(z)), g, False{}, h({==}, {==}, {==}))

def hit_wiped(w: Bool, +b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat, +k: Nat, +qb: B.Block, +qx: Nat, +qy: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +qto: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +a: Yes(Bool.not(w) || askew(qx, qy, qto))) ->
    {B.link_hit(Some{B.Spot{k, B.Tile{qb, qx, qy, r, i, qto, ls}}}, b, x, y, tx, ty) == B.link_hit(Some{B.Spot{k, B.Tile{qb, qx, qy, r, i, wiped(w, qto), ls}}}, b, x, y, tx, ty) : Maybe<&2, B.Way>}:
  match w:
    case False{}:
      {==}
    case True{}:
      Equal.cong(Bool, Maybe<&2, B.Way>, z => B.way_or(z, B.Way{k, B.link_dir(x, y, tx, ty)}),
        B.same_span(b, qb) && (Nat.is_eq(qx, tx) && (Nat.is_eq(qy, ty) && ((Nat.is_eq(x, tx) || Nat.is_eq(y, ty)) && (Nat.is_le(B.dist(x, tx), B.reach(b)) && (Nat.is_le(B.dist(y, ty), B.reach(b)) && Bool.not(B.points_at(qto, x, y))))))),
        B.same_span(b, qb) && (Nat.is_eq(qx, tx) && (Nat.is_eq(qy, ty) && ((Nat.is_eq(x, tx) || Nat.is_eq(y, ty)) && (Nat.is_le(B.dist(x, tx), B.reach(b)) && (Nat.is_le(B.dist(y, ty), B.reach(b)) && True{}))))),
        six(B.same_span(b, qb), Nat.is_eq(qx, tx), Nat.is_eq(qy, ty), Nat.is_eq(x, tx) || Nat.is_eq(y, ty), Nat.is_le(B.dist(x, tx), B.reach(b)), Nat.is_le(B.dist(y, ty), B.reach(b)), B.points_at(qto, x, y),
          +a1 => +b1 => +c1 => not_back(x, y, qx, qy, tx, ty, qto, a, a1, b1, c1)))

def and_or(a: Bool, b: Bool) -> Yes(Bool.not(a && b) || b):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} b:
      {==}

def hit_if(c: Bool, +e: Game.Link, s: Maybe<&2, B.Spot>, +b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat) -> {B.link_hit(s, b, x, y, tx, ty) == B.link_hit(spot_if(c, e, s), b, x, y, tx, ty) : Maybe<&2, B.Way>}:
  match c s:
    case False{} s:
      {==}
    case True{} None{}:
      {==}
    case True{} Some{B.Spot{+k, B.Tile{+qb, +qx, +qy, +r, +i, +qto, +ls}}}:
      hit_wiped(D.same_spot(e, Game.Link{qx, qy}) && askew(qx, qy, qto), b, x, y, tx, ty, k, qb, qx, qy, r, i, qto, ls, and_or(D.same_spot(e, Game.Link{qx, qy}), askew(qx, qy, qto)))

def hit_by(+e: Game.Link, +s: Maybe<&2, B.Spot>, +s2: Maybe<&2, B.Spot>, h: NearSpot(e, s, s2), +b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat) -> {B.link_hit(s, b, x, y, tx, ty) == B.link_hit(s2, b, x, y, tx, ty) : Maybe<&2, B.Way>}:
  (+c, q) = h
  %Equal.sym(Maybe<&2, B.Spot>, s2, spot_if(c, e, s), q) : {B.link_hit(s, b, x, y, tx, ty) == B.link_hit(_, b, x, y, tx, ty) : Maybe<&2, B.Way>}
  hit_if(c, e, s, b, x, y, tx, ty)

def way_wipe(+e: Game.Link, +ts: +List<B.Tile>, +tl: +List<B.Tile>, t: B.Tile) -> {B.link_way(Z.cat(ts, tl), t) == B.link_way(Z.cat(wipes(e, ts), tl), t) : Maybe<&2, B.Way>}:
  match t:
    case B.Tile{+b, +x, +y, r, i, None{}, ls}:
      {==}
    case B.Tile{+b, +x, +y, r, i, Some{Game.Link{+tx, +ty}}, ls}:
      hit_by(e, B.find(Z.cat(ts, tl), 0n, tx, ty), B.find(Z.cat(wipes(e, ts), tl), 0n, tx, ty), find_near(ts, tl, e, 0n, tx, ty), b, x, y, tx, ty)

def never_all(a: Bool, b: Bool, c: Bool, +w: B.Way) -> {B.way_or(a && (b && (c && False{})), w) == None{} : Maybe<&2, B.Way>}:
  match a b c:
    case False{} b c:
      {==}
    case True{} False{} c:
      {==}
    case True{} True{} False{}:
      {==}
    case True{} True{} True{}:
      {==}

def off_line(s: Maybe<&2, B.Spot>, +b: B.Block, +x: Nat, +y: Nat, +tx: Nat, +ty: Nat, +a: Yes(Bool.not(Nat.is_eq(x, tx) || Nat.is_eq(y, ty)))) -> {B.link_hit(s, b, x, y, tx, ty) == None{} : Maybe<&2, B.Way>}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{+k, B.Tile{+qb, +qx, +qy, r, i, +qto, ls}}}:
      %Equal.sym(Bool, Nat.is_eq(x, tx) || Nat.is_eq(y, ty), False{}, K.no_true(Nat.is_eq(x, tx) || Nat.is_eq(y, ty), a)) :
        {B.way_or(B.same_span(b, qb) && (Nat.is_eq(qx, tx) && (Nat.is_eq(qy, ty) && (_ && (Nat.is_le(B.dist(x, tx), B.reach(b)) && (Nat.is_le(B.dist(y, ty), B.reach(b)) && Bool.not(B.points_at(qto, x, y))))))), B.Way{k, B.link_dir(x, y, tx, ty)}) == None{} : Maybe<&2, B.Way>}
      never_all(B.same_span(b, qb), Nat.is_eq(qx, tx), Nat.is_eq(qy, ty), B.Way{k, B.link_dir(x, y, tx, ty)})

def way_askew(w: Bool, +ps: +List<B.Tile>, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +a: Yes(Bool.not(w) || askew(x, y, to))) ->
    {B.link_way(ps, B.Tile{b, x, y, r, i, to, ls}) == B.link_way(ps, B.Tile{b, x, y, r, i, wiped(w, to), ls}) : Maybe<&2, B.Way>}:
  match w to:
    case False{} to:
      {==}
    case True{} None{}:
      {==}
    case True{} Some{Game.Link{+tx, +ty}}:
      off_line(B.find(ps, 0n, tx, ty), b, x, y, tx, ty, a)

def way_self(+e: Game.Link, +ps: +List<B.Tile>, t: B.Tile) -> {B.link_way(ps, t) == B.link_way(ps, wipe(e, t)) : Maybe<&2, B.Way>}:
  match t:
    case B.Tile{+b, +x, +y, +r, +i, +to, +ls}:
      way_askew(D.same_spot(e, Game.Link{x, y}) && askew(x, y, to), ps, b, x, y, r, i, to, ls, and_or(D.same_spot(e, Game.Link{x, y}), askew(x, y, to)))

def ways_tail(us: +List<B.Tile>, +e: Game.Link, +ts: +List<B.Tile>, +tl: +List<B.Tile>) -> {Z.ways(us, Z.cat(ts, tl)) == Z.ways(us, Z.cat(wipes(e, ts), tl)) : +List<Maybe<&2, B.Way>>}:
  match us:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      %way_wipe(e, ts, tl, t) : {Z.ways(t <> r, Z.cat(ts, tl)) == _ <> Z.ways(r, Z.cat(wipes(e, ts), tl)) : +List<Maybe<&2, B.Way>>}
      %ways_tail(r, e, ts, tl) : {Z.ways(t <> r, Z.cat(ts, tl)) == B.link_way(Z.cat(ts, tl), t) <> _ : +List<Maybe<&2, B.Way>>}
      {==}

def ways_wipe(us: +List<B.Tile>, +e: Game.Link, +ts: +List<B.Tile>, +tl: +List<B.Tile>) -> {Z.ways(Z.cat(us, tl), Z.cat(ts, tl)) == Z.ways(Z.cat(wipes(e, us), tl), Z.cat(wipes(e, ts), tl)) : +List<Maybe<&2, B.Way>>}:
  match us:
    case Nil{}:
      ways_tail(tl, e, ts, tl)
    case Con{+t, +r}:
      +ps = {Z.cat(ts, tl) : +List<B.Tile>}
      +qs = {Z.cat(wipes(e, ts), tl) : +List<B.Tile>}
      %way_self(e, qs, t) : {Z.ways(t <> Z.cat(r, tl), ps) == _ <> Z.ways(Z.cat(wipes(e, r), tl), qs) : +List<Maybe<&2, B.Way>>}
      %way_wipe(e, ts, tl, t) : {Z.ways(t <> Z.cat(r, tl), ps) == _ <> Z.ways(Z.cat(wipes(e, r), tl), qs) : +List<Maybe<&2, B.Way>>}
      %ways_wipe(r, e, ts, tl) : {Z.ways(t <> Z.cat(r, tl), ps) == B.link_way(ps, t) <> _ : +List<Maybe<&2, B.Way>>}
      {==}

def cuts_wipe(ts: +List<B.Tile>, +e: Game.Link) -> {Z.cuts(ts) == Z.cuts(wipes(e, ts)) : +List<B.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, +x, +y, +r, +i, +to, +ls}, +s}:
      Equal.cong(+List<B.Tile>, +List<B.Tile>, z => Z.cut(B.Tile{b, x, y, r, i, to, ls}) <> z, Z.cuts(s), Z.cuts(wipes(e, s)), cuts_wipe(s, e))

def relinks_wipe(ts: +List<B.Tile>, ps: +List<Maybe<&2, Game.Link>>, +e: Game.Link) -> {R.relinks(ts, ps) == R.relinks(wipes(e, ts), ps) : +List<B.Tile>}:
  match ts ps:
    case Nil{} ps:
      {==}
    case Con{B.Tile{+b, +x, +y, +r, +i, +to, +ls}, +s} Nil{}:
      Equal.cong(+List<B.Tile>, +List<B.Tile>, z => B.Tile{b, x, y, r, i, None{}, Nil{}} <> z, R.relinks(s, Nil{}), R.relinks(wipes(e, s), Nil{}), relinks_wipe(s, Nil{}, e))
    case Con{B.Tile{+b, +x, +y, +r, +i, +to, +ls}, +s} Con{+o, +q}:
      Equal.cong(+List<B.Tile>, +List<B.Tile>, z => B.Tile{b, x, y, r, i, o, Nil{}} <> z, R.relinks(s, q), R.relinks(wipes(e, s), q), relinks_wipe(s, q, e))

def wiped_up(c: Bool, to: Maybe<&2, Game.Link>) -> {wiped(c, B.shift_to(to)) == B.shift_to(wiped(c, to)) : Maybe<&2, Game.Link>}:
  match c:
    case True{}:
      {==}
    case False{}:
      {==}

def askew_up(+x: Nat, +y: Nat, to: Maybe<&2, Game.Link>) -> {askew(4n+x, 4n+y, B.shift_to(to)) == askew(x, y, to) : Bool}:
  match to:
    case None{}:
      {==}
    case Some{Game.Link{u, v}}:
      {==}

def wipes_up(ts: +List<B.Tile>, +ex: Nat, +ey: Nat) -> {wipes(Game.Link{4n+ex, 4n+ey}, B.shift(ts)) == B.shift(wipes(Game.Link{ex, ey}, ts)) : +List<B.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, +x, +y, +r, +i, +to, +ls}, +s}:
      +c = {D.same_spot(Game.Link{ex, ey}, Game.Link{x, y}) : Bool}
      +end = {B.shift(wipes(Game.Link{ex, ey}, B.Tile{b, x, y, r, i, to, ls} <> s)) : +List<B.Tile>}
      %Equal.sym(+List<B.Tile>, wipes(Game.Link{4n+ex, 4n+ey}, B.shift(s)), B.shift(wipes(Game.Link{ex, ey}, s)), wipes_up(s, ex, ey)) : {B.Tile{b, 4n+x, 4n+y, r, i, wiped(c && askew(4n+x, 4n+y, B.shift_to(to)), B.shift_to(to)), B.shift_links(ls)} <> _ == end : +List<B.Tile>}
      %Equal.sym(Bool, askew(4n+x, 4n+y, B.shift_to(to)), askew(x, y, to), askew_up(x, y, to)) : {B.Tile{b, 4n+x, 4n+y, r, i, wiped(c && _, B.shift_to(to)), B.shift_links(ls)} <> B.shift(wipes(Game.Link{ex, ey}, s)) == end : +List<B.Tile>}
      %Equal.sym(Maybe<&2, Game.Link>, wiped(c && askew(x, y, to), B.shift_to(to)), B.shift_to(wiped(c && askew(x, y, to), to)), wiped_up(c && askew(x, y, to), to)) : {B.Tile{b, 4n+x, 4n+y, r, i, _, B.shift_links(ls)} <> B.shift(wipes(Game.Link{ex, ey}, s)) == end : +List<B.Tile>}
      {==}

# The print with that link wiped out has the same linked pairs.
def pairs_wiped(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gr: +List<Game.Link>, +ex: Nat, +ey: Nat, +y: Yes(Z.dry(ins, B.shift(ts)))) ->
    {Z.pairs(B.Design{B.Layout{w, h, ts}, ins, outs, gr}) == Z.pairs(B.Design{B.Layout{w, h, wipes(Game.Link{ex, ey}, ts)}, ins, outs, gr}) : +List<Maybe<&2, B.Way>>}:
  +e4 = {Game.Link{4n+ex, 4n+ey} : Game.Link}
  +t4 = {B.shift(ts) : +List<B.Tile>}
  +u4 = {wipes(e4, t4) : +List<B.Tile>}
  +cy = {cuts_wipe(t4, e4) : {Z.cuts(t4) == Z.cuts(u4) : +List<B.Tile>}}
  +yu = {dry_same(u4, t4, ins, y, Equal.sym(+List<B.Tile>, Z.cuts(t4), Z.cuts(u4), cy)) : Yes(Z.dry(ins, u4))}
  +tl = {Q.tail_of(t4, ins, outs) : +List<B.Tile>}
  +was = {Z.ways(Z.cat(t4, tl), Z.cat(t4, tl)) : +List<Maybe<&2, B.Way>>}
  %wipes_up(ts, ex, ey) : {was == Z.ways(Z.cat(_, Q.tail_of(_, ins, outs)), Z.cat(_, Q.tail_of(_, ins, outs))) : +List<Maybe<&2, B.Way>>}
  %tail_same(t4, u4, ins, outs, y, yu, cy) : {was == Z.ways(Z.cat(u4, _), Z.cat(u4, _)) : +List<Maybe<&2, B.Way>>}
  ways_wipe(t4, e4, t4, tl)

# The end's stored link leads to none of the linked phase conveyors, or it leads nowhere.
def safe(+ss: +List<Game.Link>, e: Game.Link, +eto: Maybe<&2, Game.Link>) -> Bool:
  match e:
    case Game.Link{+x, +y}:
      R.aims(ss, eto) || (askew(x, y, eto) && Bool.not(D.among(ss, Game.Link{x, y})))

def wiped_if(c: Bool, to: Maybe<&2, Game.Link>, +h: Yes(c)) -> {wiped(c, to) == None{} : Maybe<&2, Game.Link>}:
  match c:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({to == None{} : Maybe<&2, Game.Link>}, M.clash(h))

def kept_if(c: Bool, +to: Maybe<&2, Game.Link>, +h: Yes(Bool.not(c))) -> {wiped(c, to) == to : Maybe<&2, Game.Link>}:
  match c:
    case True{}:
      Empty.absurd({None{} == to : Maybe<&2, Game.Link>}, M.clash(h))
    case False{}:
      {==}

def turned_to(+ex: Nat, +ey: Nat, +x: Nat, +y: Nat, +eto: Maybe<&2, Game.Link>, +q: {Game.Link{ex, ey} == Game.Link{x, y} : Game.Link}, +a: Yes(askew(ex, ey, eto))) -> Yes(askew(x, y, eto)):
  %q : Yes(askew_at(_, eto))
  a

def role_wiped(+ss: +List<Game.Link>, +ex: Nat, +ey: Nat, +eto: Maybe<&2, Game.Link>, t: B.Tile, +to2: Maybe<&2, Game.Link>, +a: Yes(askew(ex, ey, eto)), +n: Yes(Bool.not(D.among(ss, Game.Link{ex, ey}))), +h: Yes(R.role(ss, Game.Link{ex, ey}, eto, t, to2))) ->
    Yes(R.role(ss, Game.Link{ex, ey}, None{}, wipe(Game.Link{ex, ey}, t), to2)):
  match t:
    case B.Tile{+b, +x, +y, +r, +i, +to, +ls}:
      +e = {Game.Link{ex, ey} : Game.Link}
      +c = {Game.Link{x, y} : Game.Link}
      +k = {D.same_spot(e, c) && askew(x, y, to) : Bool}
      +s = {D.among(ss, c) && R.same_to(to, to2) : Bool}
      +f = {D.same_spot(e, c) && (R.same_to(to, eto) && R.same_to(None{}, to2)) : Bool}
      +s2 = {D.among(ss, c) && R.same_to(wiped(k, to), to2) : Bool}
      +f2 = {D.same_spot(e, c) && (R.same_to(wiped(k, to), None{}) && R.same_to(None{}, to2)) : Bool}
      D.or_do(Bool.not(K.bridges(b)), R.is_phase(b) && (s || f), Yes(Bool.not(K.bridges(b)) || (R.is_phase(b) && (s2 || f2))), h,
        +z => D.or_l(Bool.not(K.bridges(b)), R.is_phase(b) && (s2 || f2), z),
        +z => D.or_r(Bool.not(K.bridges(b)), R.is_phase(b) && (s2 || f2), M.joined(R.is_phase(b), s2 || f2, M.left(R.is_phase(b), s || f, z), D.or_do(s, f, Yes(s2 || f2), M.right(R.is_phase(b), s || f, z),
          +g => D.or_l(s2, f2, {%Equal.sym(Maybe<&2, Game.Link>, wiped(k, to), to, kept_if(k, to, D.not_if(k, +j => D.both_ways(D.among(ss, e), n, R.among_spot(ss, e, c, M.left(D.same_spot(e, c), askew(x, y, to), j), M.left(D.among(ss, c), R.same_to(to, to2), g)))))) : Yes(D.among(ss, c) && R.same_to(_, to2))
            g : Yes(s2)}),
          +g => D.or_r(s2, f2, {%Equal.sym(Maybe<&2, Game.Link>, wiped(k, to), None{}, wiped_if(k, to, M.joined(D.same_spot(e, c), askew(x, y, to), M.left(D.same_spot(e, c), R.same_to(to, eto) && R.same_to(None{}, to2), g),
              {%Equal.sym(Maybe<&2, Game.Link>, to, eto, R.to_true(to, eto, M.left(R.same_to(to, eto), R.same_to(None{}, to2), M.right(D.same_spot(e, c), R.same_to(to, eto) && R.same_to(None{}, to2), g)))) : Yes(askew(x, y, _))
                turned_to(ex, ey, x, y, eto, D.spot_true(e, c, M.left(D.same_spot(e, c), R.same_to(to, eto) && R.same_to(None{}, to2), g)), a) : Yes(askew(x, y, to))}))) : Yes(D.same_spot(e, c) && (R.same_to(_, None{}) && R.same_to(None{}, to2)))
            M.joined(D.same_spot(e, c), R.same_to(None{}, to2), M.left(D.same_spot(e, c), R.same_to(to, eto) && R.same_to(None{}, to2), g), M.right(R.same_to(to, eto), R.same_to(None{}, to2), M.right(D.same_spot(e, c), R.same_to(to, eto) && R.same_to(None{}, to2), g))) : Yes(f2)})))))

def roles_wiped(+ss: +List<Game.Link>, +ex: Nat, +ey: Nat, +eto: Maybe<&2, Game.Link>, ts: +List<B.Tile>, ps: +List<Maybe<&2, Game.Link>>, +a: Yes(askew(ex, ey, eto)), +n: Yes(Bool.not(D.among(ss, Game.Link{ex, ey}))), +h: Yes(R.roles(ss, Game.Link{ex, ey}, eto, ts, ps))) ->
    Yes(R.roles(ss, Game.Link{ex, ey}, None{}, wipes(Game.Link{ex, ey}, ts), ps)):
  match ts ps:
    case Nil{} ps:
      {==}
    case Con{+t, +r} Nil{}:
      +e = {Game.Link{ex, ey} : Game.Link}
      +j = {R.role(ss, e, eto, t, None{}) : Bool}
      +w = {R.roles(ss, e, eto, r, Nil{}) : Bool}
      M.joined(R.role(ss, e, None{}, wipe(e, t), None{}), R.roles(ss, e, None{}, wipes(e, r), Nil{}), role_wiped(ss, ex, ey, eto, t, None{}, a, n, M.left(j, w, h)), roles_wiped(ss, ex, ey, eto, r, Nil{}, a, n, M.right(j, w, h)))
    case Con{+t, +r} Con{+o, +s}:
      +e = {Game.Link{ex, ey} : Game.Link}
      +j = {R.role(ss, e, eto, t, o) : Bool}
      +w = {R.roles(ss, e, eto, r, s) : Bool}
      M.joined(R.role(ss, e, None{}, wipe(e, t), o), R.roles(ss, e, None{}, wipes(e, r), s), role_wiped(ss, ex, ey, eto, t, o, a, n, M.left(j, w, h)), roles_wiped(ss, ex, ey, eto, r, s, a, n, M.right(j, w, h)))

def dry_links(+ts: +List<B.Tile>, +ps: +List<Maybe<&2, Game.Link>>, +ins: +List<P.Inlet>, +y: Yes(Z.dry(ins, B.shift(R.relinks(ts, ps))))) -> Yes(Z.dry(ins, B.shift(ts))):
  +us = {R.relinks(ts, ps) : +List<B.Tile>}
  dry_same(B.shift(ts), B.shift(us), ins, y, Equal.trans(+List<B.Tile>, Z.cuts(B.shift(ts)), B.shift(Z.cuts(ts)), Z.cuts(B.shift(us)), Z.shift_cut(ts),
    Equal.trans(+List<B.Tile>, B.shift(Z.cuts(ts)), B.shift(Z.cuts(us)), Z.cuts(B.shift(us)), Equal.cong(+List<B.Tile>, +List<B.Tile>, z => B.shift(z), Z.cuts(ts), Z.cuts(us), R.cuts_relink(ts, ps)),
      Equal.sym(+List<B.Tile>, Z.cuts(B.shift(us)), B.shift(Z.cuts(us)), Z.shift_cut(us)))))

# As pairs_same, for every end that is safe.
def pairs_safe(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +ps: +List<Maybe<&2, Game.Link>>, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +gr: +List<Game.Link>, +gr2: +List<Game.Link>, +ss: +List<Game.Link>, e: Game.Link, +eto: Maybe<&2, Game.Link>, +a: Yes(safe(ss, e, eto)), +r: Yes(R.roles(ss, e, eto, ts, ps)),
    +y: Yes(Z.dry(ins, B.shift(R.relinks(ts, ps))))) ->
    {Z.pairs(B.Design{B.Layout{w, h, ts}, ins, outs, gr}) == Z.pairs(B.Design{B.Layout{w, h, R.relinks(ts, ps)}, ins, outs, gr2}) : +List<Maybe<&2, B.Way>>}:
  match e:
    case Game.Link{+ex, +ey}:
      +us = {wipes(Game.Link{ex, ey}, ts) : +List<B.Tile>}
      +ku = {askew(ex, ey, eto) : Bool}
      +kn = {Bool.not(D.among(ss, Game.Link{ex, ey})) : Bool}
      +was = {Z.pairs(B.Design{B.Layout{w, h, ts}, ins, outs, gr}) : +List<Maybe<&2, B.Way>>}
      +rl = {relinks_wipe(ts, ps, Game.Link{ex, ey}) : {R.relinks(ts, ps) == R.relinks(us, ps) : +List<B.Tile>}}
      D.or_do(R.aims(ss, eto), ku && kn, {was == Z.pairs(B.Design{B.Layout{w, h, R.relinks(ts, ps)}, ins, outs, gr2}) : +List<Maybe<&2, B.Way>>}, a,
        +z => pairs_same(w, h, ts, ps, ins, outs, gr, gr2, ss, Game.Link{ex, ey}, eto, z, r, y),
        +z => {%Equal.sym(+List<B.Tile>, R.relinks(ts, ps), R.relinks(us, ps), rl) : {was == Z.pairs(B.Design{B.Layout{w, h, _}, ins, outs, gr2}) : +List<Maybe<&2, B.Way>>}
          Equal.trans(+List<Maybe<&2, B.Way>>, was, Z.pairs(B.Design{B.Layout{w, h, us}, ins, outs, gr}), Z.pairs(B.Design{B.Layout{w, h, R.relinks(us, ps)}, ins, outs, gr2}), pairs_wiped(w, h, ts, ins, outs, gr, ex, ey, dry_links(ts, ps, ins, y)),
            pairs_same(w, h, us, ps, ins, outs, gr, gr2, ss, Game.Link{ex, ey}, None{}, {==}, roles_wiped(ss, ex, ey, eto, ts, ps, M.left(ku, kn, z), M.right(ku, kn, z), r), {%rl : Yes(Z.dry(ins, B.shift(_)))
              y : Yes(Z.dry(ins, B.shift(R.relinks(us, ps))))})) : {was == Z.pairs(B.Design{B.Layout{w, h, R.relinks(ts, ps)}, ins, outs, gr2}) : +List<Maybe<&2, B.Way>>}})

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
  M.Both(Yes(safe(starts(plan, lx, ly), e, eto)), Yes(R.roles(starts(plan, lx, ly), e, eto, ts, tos(plan, lx, ly))))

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
    +ok: Yes(can(plan)), +b: Yes(built_to(plan, ts, lx, ly)), +a: Yes(safe(starts(plan, lx, ly), e, eto)), +r: Yes(R.roles(starts(plan, lx, ly), e, eto, ts, tos(plan, lx, ly))),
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
      pairs_safe(w, h, ts, ps, mi, mt, gr, Nil{}, starts(plan, lx, ly), e, eto, a, r, {%Equal.sym(+List<B.Tile>, rl, mu, cd) : Yes(Z.dry(mi, B.shift(_)))
        dy : Yes(Z.dry(mi, B.shift(rl)))}) : {Z.pairs(B.Design{B.Layout{w, h, ts}, mi, mt, gr}) == Z.pairs(B.Design{B.Layout{w, h, mu}, mi, mt, Nil{}}) : +List<Maybe<&2, B.Way>>}},
    lit_is(plan, on, p), X.soaks_faults(K.fresh(ev, W.lit(plan, on), W.luck()), run(w, h, ts, on)), o)

def planned_fails(q, n, plan, ins, outs, w, h, ts, vs, lx, ly, gr, e, eto, four, run, calm, full, ok, b, k, p, o):
  (+a, +r) = k
  planned(q, n, plan, ins, outs, w, h, ts, vs, lx, ly, gr, e, eto, four, run, calm(w, h, ts), full(ts, vs), ok, b, a, r, p, o)
