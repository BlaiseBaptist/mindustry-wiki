import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorRoom.bend as R
import ./FloorTouch.bend as T
import ./FloorSite.bend as V
import ./FloorNeed.bend as N
import ./FloorGround.bend as U
import ./FloorRim.bend as Q
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# The outside blocks of a legal design touch none of its machines, so each
# machine that something hands to lies beside a carrying tile of the print.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- The block found at a tile covers it ----

def spot_is(k: U.Sort, s: Maybe<&2, G.Spot>, +ps: +List<G.Tile>) -> Bool:
  match s:
    case None{}:
      False{}
    case Some{G.Spot{j, +t}}:
      U.takes(k, t, ps)

def add_first(yes: Bool, +t: R.Sq, +os: +List<R.Sq>, +c: T.Cell, y: Yes(yes), h: Yes(T.covers(t, c))) -> Yes(T.held(U.add_if(yes, t, os), c)):
  match yes:
    case True{}:
      U.held_cons(t, os, c, h)
    case False{}:
      Empty.absurd(Yes(T.held(os, c)), M.clash(y))

def tile_covers(b: B.Bounds, t: G.Tile, +x: Nat, +y: Nat, +i: Yes(U.in_box(b, t)), +h: Yes(G.covers(t, x, y))) -> Yes(T.covers(U.sq(b, t), Q.cell(b, x, y))):
  match b t:
    case B.Bounds{+x0, +y0, +x1, +y1} G.Tile{+k, +p, +q, rot, item, to, links}:
      +bb = {B.Bounds{x0, y0, x1, y1} : B.Bounds}
      +s = {G.size(k) : Nat}
      +a = {M.left(M.inside(x, p, s), M.inside(y, q, s), h) : Yes(M.inside(x, p, s))}
      +c = {M.right(M.inside(x, p, s), M.inside(y, q, s), h) : Yes(M.inside(y, q, s))}
      R.and_i(R.on(Nat.sub(x, x0), Nat.sub(p, x0), s), R.on(Nat.sub(y, y0), Nat.sub(q, y0), s),
        Q.on_sub(x0, x, p, s, U.box_l(bb, p, q, s, i), M.left(Nat.is_le(p, x), Nat.is_lt(x, Nat.add(p, s)), a), M.right(Nat.is_le(p, x), Nat.is_lt(x, Nat.add(p, s)), a)),
        Q.on_sub(y0, y, q, s, U.box_b(bb, p, q, s, i), M.left(Nat.is_le(q, y), Nat.is_lt(y, Nat.add(q, s)), c), M.right(Nat.is_le(q, y), Nat.is_lt(y, Nat.add(q, s)), c)))

def hit_held(yes: Bool, +k: U.Sort, +j: Nat, +t: G.Tile, f: Unit -> Maybe<&2, G.Spot>, +os: +List<R.Sq>, +ps: +List<G.Tile>, +b: B.Bounds, +x: Nat, +y: Nat, +i: Yes(U.in_box(b, t)), e: {G.covers(t, x, y) == yes : Bool},
  h: Yes(spot_is(k, G.hit(yes, j, t, f), ps)), g: Yes(spot_is(k, f(Unit{}), ps)) -> Yes(T.held(os, Q.cell(b, x, y)))) -> Yes(T.held(U.add_if(U.takes(k, t, ps), U.sq(b, t), os), Q.cell(b, x, y))):
  match yes:
    case True{}:
      add_first(U.takes(k, t, ps), U.sq(b, t), os, Q.cell(b, x, y), h, tile_covers(b, t, x, y, i, e))
    case False{}:
      U.held_more(U.takes(k, t, ps), U.sq(b, t), os, Q.cell(b, x, y), g(h))

def find_held(ts: +List<G.Tile>, +j: Nat, +k: U.Sort, +ps: +List<G.Tile>, +b: B.Bounds, +x: Nat, +y: Nat, +i: Yes(U.all_in(ts, b)), h: Yes(spot_is(k, G.find(ts, j, x, y), ps))) -> Yes(T.held(U.picked(ts, k, ps, b), Q.cell(b, x, y))):
  match ts:
    case Nil{}:
      Empty.absurd(Yes(T.held(Nil{}, Q.cell(b, x, y))), M.clash(h))
    case Con{+t, +r}:
      hit_held(G.covers(t, x, y), k, j, t, u => G.find(r, 1n+j, x, y), U.picked(r, k, ps, b), ps, b, x, y, R.and_l(U.in_box(b, t), U.all_in(r, b), i), {==}, h,
        z => find_held(r, 1n+j, k, ps, b, x, y, R.and_r(U.in_box(b, t), U.all_in(r, b), i), z))

# ---- Inlets and outlets are gates ----

# A carrying tile of the print at x, y that looks out of the box on side dir.
def gate(+b: B.Bounds, +os: +List<R.Sq>, +x: Nat, +y: Nat, +dir: Game.Rot) -> Bool:
  Bool.and(B.looks_out(b, x, y, dir), T.held(os, Q.cell(b, x, y)))

def in_gates(ins: +List<G.Inlet>, +b: B.Bounds, +os: +List<R.Sq>) -> Bool:
  match ins:
    case Nil{}:
      True{}
    case Con{G.Inlet{x, y, from, item, rate}, r}:
      Bool.and(gate(b, os, x, y, from), in_gates(r, b, os))

def out_gates(outs: +List<P.Outlet>, +b: B.Bounds, +os: +List<R.Sq>) -> Bool:
  match outs:
    case Nil{}:
      True{}
    case Con{P.Outlet{x, y, dir}, r}:
      Bool.and(gate(b, os, x, y, dir), out_gates(r, b, os))

def in_at(s: Maybe<&2, G.Spot>, +r: G.Recipe, +b: B.Bounds, +x: Nat, +y: Nat, +from: Game.Rot, +item: Nat, +rate: Rate.Rate, +ps: +List<G.Tile>, +h: Yes(L.inlet_at(s, r, b, x, y, from, item, rate))) -> M.Both(Yes(B.looks_out(b, x, y, from)), Yes(spot_is(U.Ports{}, s, ps))):
  match s:
    case None{}:
      Empty.absurd(M.Both(Yes(B.looks_out(b, x, y, from)), Yes(False{})), M.clash(h))
    case Some{G.Spot{k, G.Tile{+blk, tx, ty, rot, set, to, links}}}:
      +e = {L.is_input(r, item) && Rate.is_le(rate, L.carries(blk)) : Bool}
      (M.left(B.looks_out(b, x, y, from), e, M.right(L.is_port(blk), B.looks_out(b, x, y, from) && e, h)), M.left(L.is_port(blk), B.looks_out(b, x, y, from) && e, h))

def out_at(s: Maybe<&2, G.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +dir: Game.Rot, +ps: +List<G.Tile>, +h: Yes(L.outlet_at(s, b, x, y, dir))) -> M.Both(Yes(B.looks_out(b, x, y, dir)), Yes(spot_is(U.Ports{}, s, ps))):
  match s:
    case None{}:
      Empty.absurd(M.Both(Yes(B.looks_out(b, x, y, dir)), Yes(False{})), M.clash(h))
    case Some{G.Spot{k, G.Tile{+blk, tx, ty, +rot, set, to, links}}}:
      +e = {Bool.not(G.is_belt(blk)) || P.same_rot(rot, dir) : Bool}
      (M.left(B.looks_out(b, x, y, dir), e, M.right(L.is_port(blk), B.looks_out(b, x, y, dir) && e, h)), M.left(L.is_port(blk), B.looks_out(b, x, y, dir) && e, h))

def gate_i(+ts: +List<G.Tile>, +ps: +List<G.Tile>, +b: B.Bounds, +x: Nat, +y: Nat, +dir: Game.Rot, +i: Yes(U.all_in(ts, b)), z: M.Both(Yes(B.looks_out(b, x, y, dir)), Yes(spot_is(U.Ports{}, G.find(ts, 0n, x, y), ps)))) -> Yes(gate(b, U.picked(ts, U.Ports{}, ps, b), x, y, dir)):
  (a, c) = z
  R.and_i(B.looks_out(b, x, y, dir), T.held(U.picked(ts, U.Ports{}, ps, b), Q.cell(b, x, y)), a, find_held(ts, 0n, U.Ports{}, ps, b, x, y, i, c))

def in_gates_ok(ins: +List<G.Inlet>, +r: G.Recipe, +ts: +List<G.Tile>, +ps: +List<G.Tile>, +b: B.Bounds, +i: Yes(U.all_in(ts, b)), +h: Yes(L.inlets_ok(ins, r, ts, b))) -> Yes(in_gates(ins, b, U.picked(ts, U.Ports{}, ps, b))):
  match ins:
    case Nil{}:
      {==}
    case Con{G.Inlet{+x, +y, +from, +item, +rate}, +rest}:
      +a = {L.inlet_at(G.find(ts, 0n, x, y), r, b, x, y, from, item, rate) : Bool}
      R.and_i(gate(b, U.picked(ts, U.Ports{}, ps, b), x, y, from), in_gates(rest, b, U.picked(ts, U.Ports{}, ps, b)),
        gate_i(ts, ps, b, x, y, from, i, in_at(G.find(ts, 0n, x, y), r, b, x, y, from, item, rate, ps, M.left(a, L.inlets_ok(rest, r, ts, b), h))),
        in_gates_ok(rest, r, ts, ps, b, i, M.right(a, L.inlets_ok(rest, r, ts, b), h)))

def out_gates_ok(outs: +List<P.Outlet>, +ts: +List<G.Tile>, +ps: +List<G.Tile>, +b: B.Bounds, +i: Yes(U.all_in(ts, b)), +h: Yes(L.outlets_ok(outs, ts, b))) -> Yes(out_gates(outs, b, U.picked(ts, U.Ports{}, ps, b))):
  match outs:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +dir}, +rest}:
      +a = {L.outlet_at(G.find(ts, 0n, x, y), b, x, y, dir) : Bool}
      R.and_i(gate(b, U.picked(ts, U.Ports{}, ps, b), x, y, dir), out_gates(rest, b, U.picked(ts, U.Ports{}, ps, b)),
        gate_i(ts, ps, b, x, y, dir, i, out_at(G.find(ts, 0n, x, y), b, x, y, dir, ps, M.left(a, L.outlets_ok(rest, ts, b), h))),
        out_gates_ok(rest, ts, ps, b, i, M.right(a, L.outlets_ok(rest, ts, b), h)))

# ---- Outside blocks ----

def unit(e: G.Entry) -> Bool:
  match e:
    case G.Direct{}:
      True{}
    case G.Pushed{b}:
      Nat.is_eq(G.size(b), 1n)
    case G.Beamed{b}:
      Nat.is_eq(G.size(b), 1n)

def belt_unit(al: Bool, b: G.Block, y: Yes(Nat.is_eq(G.size(b), 1n))) -> Yes(unit(G.belt_entry(al, b))):
  match al:
    case True{}:
      {==}
    case False{}:
      y

def bridge_unit(al: Bool, b: G.Block, y: Yes(Nat.is_eq(G.size(b), 1n))) -> Yes(unit(G.bridge_entry(al, b))):
  match al:
    case True{}:
      y
    case False{}:
      {==}

def entry_unit(b: G.Block, +al: Bool, +bare: Bool, +fast: Bool) -> Yes(unit(G.entry_of(b, al, bare, fast))):
  match b:
    case G.Factory{mk}:
      {==}
    case G.Node{}:
      {==}
    case G.Large{}:
      {==}
    case G.Conveyor{}:
      belt_unit(al, G.Conveyor{}, {==})
    case G.Titanium{}:
      belt_unit(al, G.Titanium{}, {==})
    case G.Armored{}:
      belt_unit(al, G.Armored{}, {==})
    case G.Plastanium{}:
      {==}
    case G.Junction{}:
      {==}
    case G.Bridge{}:
      bridge_unit(bare, G.Bridge{}, {==})
    case G.Phase{}:
      bridge_unit(bare || fast, G.Phase{}, {==})
    case G.Sorter{}:
      {==}
    case G.Inverted{}:
      {==}
    case G.Router{}:
      {==}
    case G.Distributor{}:
      {==}
    case G.Overflow{}:
      {==}
    case G.Underflow{}:
      {==}
    case G.Unloader{}:
      {==}
    case G.Driver{}:
      {==}
    case G.Void{}:
      {==}

def kind_unit(s: Maybe<&2, G.Spot>, +from: Game.Rot, +rate: Rate.Rate) -> Yes(unit(G.entry_kind(s, from, rate))):
  match s:
    case None{}:
      {==}
    case Some{G.Spot{k, G.Tile{b, x, y, rot, item, to, links}}}:
      entry_unit(b, P.same_rot(rot, B.back(from)), B.no_link(to), B.fast(rate))

def ahead_ok(+n: Nat, +dir: Game.Rot, +w: G.Block, +b: B.Bounds, +os: +List<R.Sq>, +mk: G.Block, +rot: Game.Rot, +it: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +p: Nat, +q: Nat, +i: Yes(U.within(b, p, q, G.size(mk))), +pt: Yes(Nat.is_lt(0n, G.size(mk))),
  +u: Yes(R.clear(os, U.sq(b, G.Tile{mk, p, q, rot, it, to, ls}))), +x: Nat, +y: Nat, +r2: Game.Rot, +t2: Maybe<&2, Game.Link>, +sz: Yes(Nat.is_eq(G.size(w), 1n)), +g: Yes(gate(b, os, x, y, dir)), +n3: Yes(Bool.and(Nat.is_lt(0n, n), Nat.is_le(n, 3n)))) ->
    Yes(V.off_tile(G.outside(w, B.ahead(4n+x, 4n+y, dir, n), r2, t2), U.moved(G.Tile{mk, p, q, rot, it, to, ls}))):
  Q.front(n, dir, w, b, os, mk, rot, it, to, ls, p, q, x, y, i, pt, u, R.and_r(B.looks_out(b, x, y, dir), T.held(os, Q.cell(b, x, y)), g), A.eq_of_is_eq(G.size(w), 1n, sz), r2, t2,
    Q.look(b, x, y, dir, R.and_l(B.looks_out(b, x, y, dir), T.held(os, Q.cell(b, x, y)), g)), n3)

def off_maybe(m: Maybe<&2, G.Tile>, +t: G.Tile) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{+q}:
      V.off_tile(q, t)

# The supply belt of a lead stands clear of t.
def lead_clear(l: G.Lead, +t: G.Tile) -> Bool:
  match l:
    case G.Lead{item, entry, at, dir, rate}:
      V.off_tile(G.outside(G.Conveyor{}, at, dir, None{}), t)

def leads_clear(ls: +List<G.Lead>, +t: G.Tile) -> Bool:
  match ls:
    case Nil{}:
      True{}
    case Con{l, r}:
      Bool.and(lead_clear(l, t), leads_clear(r, t))

def led_extra(e: G.Entry, +s: Maybe<&2, G.Spot>, +k0: Nat, +from: Game.Rot, +item: Nat, +rate: Rate.Rate, +b: B.Bounds, +os: +List<R.Sq>, +mk: G.Block, +rot: Game.Rot, +it: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +p: Nat, +q: Nat, +i: Yes(U.within(b, p, q, G.size(mk))), +pt: Yes(Nat.is_lt(0n, G.size(mk))),
  +u: Yes(R.clear(os, U.sq(b, G.Tile{mk, p, q, rot, it, to, ls}))), +x: Nat, +y: Nat, +o: Yes(unit(e)), +g: Yes(gate(b, os, x, y, from))) ->
    Yes(off_maybe(V.extra_led(G.led(e, s, k0, 4n+x, 4n+y, from, item, rate)), U.moved(G.Tile{mk, p, q, rot, it, to, ls}))):
  match e:
    case G.Direct{}:
      {==}
    case G.Pushed{+w}:
      ahead_ok(1n, from, w, b, os, mk, rot, it, to, ls, p, q, i, pt, u, x, y, B.back(from), None{}, o, g, {==})
    case G.Beamed{+w}:
      ahead_ok(2n, from, w, b, os, mk, rot, it, to, ls, p, q, i, pt, u, x, y, B.back(from), Some{Game.Link{4n+x, 4n+y}}, o, g, {==})

def led_lead(e: G.Entry, +s: Maybe<&2, G.Spot>, +k0: Nat, +from: Game.Rot, +item: Nat, +rate: Rate.Rate, +b: B.Bounds, +os: +List<R.Sq>, +mk: G.Block, +rot: Game.Rot, +it: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +p: Nat, +q: Nat, +i: Yes(U.within(b, p, q, G.size(mk))), +pt: Yes(Nat.is_lt(0n, G.size(mk))),
  +u: Yes(R.clear(os, U.sq(b, G.Tile{mk, p, q, rot, it, to, ls}))), +x: Nat, +y: Nat, +g: Yes(gate(b, os, x, y, from))) ->
    Yes(lead_clear(V.lead_of(G.led(e, s, k0, 4n+x, 4n+y, from, item, rate)), U.moved(G.Tile{mk, p, q, rot, it, to, ls}))):
  match e:
    case G.Direct{}:
      ahead_ok(1n, from, G.Conveyor{}, b, os, mk, rot, it, to, ls, p, q, i, pt, u, x, y, B.back(from), None{}, {==}, g, {==})
    case G.Pushed{w}:
      ahead_ok(2n, from, G.Conveyor{}, b, os, mk, rot, it, to, ls, p, q, i, pt, u, x, y, B.back(from), None{}, {==}, g, {==})
    case G.Beamed{+w}:
      ahead_ok(3n, from, G.Conveyor{}, b, os, mk, rot, it, to, ls, p, q, i, pt, u, x, y, B.back(from), None{}, {==}, g, {==})

def cons_clear(m: Maybe<&2, G.Tile>, +es: +List<G.Tile>, +t: G.Tile, a: Yes(off_maybe(m, t)), +c: Yes(V.clear(es, t))) -> Yes(V.clear(G.cons_tile(m, es), t)):
  match m:
    case None{}:
      c
    case Some{+q}:
      R.and_i(V.off_tile(q, t), V.clear(es, t), a, c)

def join_clear(l: G.Led, k0: Nat, rest: G.Leads, +t: G.Tile, a: Yes(off_maybe(V.extra_led(l), t)), +a2: Yes(lead_clear(V.lead_of(l), t)), +c: Yes(V.clear(G.extra_of(rest), t)), +c2: Yes(leads_clear(G.leads_of(rest), t))) ->
    M.Both(Yes(V.clear(G.extra_of(G.join(l, k0, rest)), t)), Yes(leads_clear(G.leads_of(G.join(l, k0, rest)), t))):
  match l rest:
    case G.Led{extra, +lead, own} G.Leads{+es, +ls, gs}:
      (cons_clear(extra, es, t, a, c), R.and_i(lead_clear(lead, t), leads_clear(ls, t), a2, c2))

def leads_both(ins: +List<G.Inlet>, +ts: +List<G.Tile>, +k0: Nat, +b: B.Bounds, +os: +List<R.Sq>, +mk: G.Block, +rot: Game.Rot, +it: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +p: Nat, +q: Nat, +i: Yes(U.within(b, p, q, G.size(mk))), +pt: Yes(Nat.is_lt(0n, G.size(mk))),
  +u: Yes(R.clear(os, U.sq(b, G.Tile{mk, p, q, rot, it, to, ls}))), +g: Yes(in_gates(ins, b, os))) ->
    M.Both(Yes(V.clear(G.extra_of(G.leads(ins, ts, k0)), U.moved(G.Tile{mk, p, q, rot, it, to, ls}))), Yes(leads_clear(G.leads_of(G.leads(ins, ts, k0)), U.moved(G.Tile{mk, p, q, rot, it, to, ls})))):
  match ins:
    case Nil{}:
      ({==}, {==})
    case Con{G.Inlet{+x, +y, +from, +item, +rate}, +rest}:
      +sp = {G.find(ts, 0n, 4n+x, 4n+y) : Maybe<&2, G.Spot>}
      +d = {G.led(G.entry_kind(sp, from, rate), sp, k0, 4n+x, 4n+y, from, item, rate) : G.Led}
      +m = {U.moved(G.Tile{mk, p, q, rot, it, to, ls}) : G.Tile}
      +o = {R.and_l(gate(b, os, x, y, from), in_gates(rest, b, os), g) : Yes(gate(b, os, x, y, from))}
      +rs = {G.leads(rest, ts, G.next(d, k0)) : G.Leads}
      +z = {leads_both(rest, ts, G.next(d, k0), b, os, mk, rot, it, to, ls, p, q, i, pt, u, R.and_r(gate(b, os, x, y, from), in_gates(rest, b, os), g)) : M.Both(Yes(V.clear(G.extra_of(rs), m)), Yes(leads_clear(G.leads_of(rs), m)))}
      join_clear(d, k0, rs, m, led_extra(G.entry_kind(sp, from, rate), sp, k0, from, item, rate, b, os, mk, rot, it, to, ls, p, q, i, pt, u, x, y, kind_unit(sp, from, rate), o),
        led_lead(G.entry_kind(sp, from, rate), sp, k0, from, item, rate, b, os, mk, rot, it, to, ls, p, q, i, pt, u, x, y, o),
        M.fst(Yes(V.clear(G.extra_of(rs), m)), Yes(leads_clear(G.leads_of(rs), m)), z), M.snd(Yes(V.clear(G.extra_of(rs), m)), Yes(leads_clear(G.leads_of(rs), m)), z))

def keep_clear(yes: Bool, +l: G.Lead, +rest: +List<G.Lead>, +t: G.Tile, a: Yes(lead_clear(l, t)), +c: Yes(leads_clear(rest, t))) -> Yes(leads_clear(G.keep(yes, l, rest), t)):
  match yes:
    case True{}:
      R.and_i(lead_clear(l, t), leads_clear(rest, t), a, c)
    case False{}:
      c

def group_clear(ls: +List<G.Lead>, +item: Nat, +want: Bool, +t: G.Tile, +h: Yes(leads_clear(ls, t))) -> Yes(leads_clear(G.group(ls, item, want), t)):
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +r}:
      keep_clear(Bool.not(Bool.xor(Nat.is_eq(G.lead_item(l), item), want)), l, G.group(r, item, want), t, R.and_l(lead_clear(l, t), leads_clear(r, t), h), group_clear(r, item, want, t, R.and_r(lead_clear(l, t), leads_clear(r, t), h)))

def both_clear(a: +List<G.Lead>, +c: +List<G.Lead>, +t: G.Tile, +x: Yes(leads_clear(a, t)), +y: Yes(leads_clear(c, t))) -> Yes(leads_clear(List.append(&2, G.Lead, a, c), t)):
  match a:
    case Nil{}:
      y
    case Con{+l, +r}:
      R.and_i(lead_clear(l, t), leads_clear(List.append(&2, G.Lead, r, c), t), R.and_l(lead_clear(l, t), leads_clear(r, t), x), both_clear(r, c, t, R.and_r(lead_clear(l, t), leads_clear(r, t), x), y))

def backs_clear(ls: +List<G.Lead>, +t: G.Tile, +h: Yes(leads_clear(ls, t))) -> Yes(V.clear(G.backs(ls), t)):
  match ls:
    case Nil{}:
      {==}
    case Con{G.Lead{item, entry, +at, +dir, rate}, +r}:
      +a = {V.off_tile(G.outside(G.Conveyor{}, at, dir, None{}), t) : Bool}
      R.and_i(a, V.clear(G.backs(r), t), R.and_l(a, leads_clear(r, t), h), backs_clear(r, t, R.and_r(a, leads_clear(r, t), h)))

def clear_app(a: +List<G.Tile>, +c: +List<G.Tile>, +t: G.Tile, +x: Yes(V.clear(a, t)), +y: Yes(V.clear(c, t))) -> Yes(V.clear(V.app(a, c), t)):
  match a:
    case Nil{}:
      y
    case Con{+q, +r}:
      R.and_i(V.off_tile(q, t), V.clear(V.app(r, c), t), R.and_l(V.off_tile(q, t), V.clear(r, t), x), clear_app(r, c, t, R.and_r(V.off_tile(q, t), V.clear(r, t), x), y))

def void_clear(at: Game.Link, rot: Game.Rot, +t: G.Tile) -> Yes(V.off_tile(G.outside(G.Void{}, at, rot, None{}), t)):
  match at:
    case Game.Link{x, y}:
      {==}

def drain_clear(direct: Bool, +dir: Game.Rot, rest: G.Drains, +b: B.Bounds, +os: +List<R.Sq>, +mk: G.Block, +rot: Game.Rot, +it: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +p: Nat, +q: Nat, +i: Yes(U.within(b, p, q, G.size(mk))), +pt: Yes(Nat.is_lt(0n, G.size(mk))),
  +u: Yes(R.clear(os, U.sq(b, G.Tile{mk, p, q, rot, it, to, ls}))), +x: Nat, +y: Nat, +g: Yes(gate(b, os, x, y, dir)), +c: Yes(V.clear(G.drain_extra(rest), U.moved(G.Tile{mk, p, q, rot, it, to, ls}))), +c2: Yes(V.clear(G.voids_of(rest), U.moved(G.Tile{mk, p, q, rot, it, to, ls})))) ->
    M.Both(Yes(V.clear(G.drain_extra(G.drain(direct, 4n+x, 4n+y, dir, rest)), U.moved(G.Tile{mk, p, q, rot, it, to, ls}))), Yes(V.clear(G.voids_of(G.drain(direct, 4n+x, 4n+y, dir, rest)), U.moved(G.Tile{mk, p, q, rot, it, to, ls})))):
  match direct rest:
    case True{} G.Drains{+es, +vs}:
      +m = {U.moved(G.Tile{mk, p, q, rot, it, to, ls}) : G.Tile}
      (c, R.and_i(V.off_tile(G.outside(G.Void{}, B.ahead(4n+x, 4n+y, dir, 1n), dir, None{}), m), V.clear(vs, m), void_clear(B.ahead(4n+x, 4n+y, dir, 1n), dir, m), c2))
    case False{} G.Drains{+es, +vs}:
      +m = {U.moved(G.Tile{mk, p, q, rot, it, to, ls}) : G.Tile}
      (R.and_i(V.off_tile(G.outside(G.Conveyor{}, B.ahead(4n+x, 4n+y, dir, 1n), dir, None{}), m), V.clear(es, m), ahead_ok(1n, dir, G.Conveyor{}, b, os, mk, rot, it, to, ls, p, q, i, pt, u, x, y, dir, None{}, {==}, g, {==}), c),
        R.and_i(V.off_tile(G.outside(G.Void{}, B.ahead(4n+x, 4n+y, dir, 2n), dir, None{}), m), V.clear(vs, m), void_clear(B.ahead(4n+x, 4n+y, dir, 2n), dir, m), c2))

def drains_clear(outs: +List<P.Outlet>, +ts: +List<G.Tile>, +b: B.Bounds, +os: +List<R.Sq>, +mk: G.Block, +rot: Game.Rot, +it: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +p: Nat, +q: Nat, +i: Yes(U.within(b, p, q, G.size(mk))), +pt: Yes(Nat.is_lt(0n, G.size(mk))),
  +u: Yes(R.clear(os, U.sq(b, G.Tile{mk, p, q, rot, it, to, ls}))), +g: Yes(out_gates(outs, b, os))) ->
    M.Both(Yes(V.clear(G.drain_extra(G.drains(outs, ts)), U.moved(G.Tile{mk, p, q, rot, it, to, ls}))), Yes(V.clear(G.voids_of(G.drains(outs, ts)), U.moved(G.Tile{mk, p, q, rot, it, to, ls})))):
  match outs:
    case Nil{}:
      ({==}, {==})
    case Con{P.Outlet{+x, +y, +dir}, +rest}:
      +m = {U.moved(G.Tile{mk, p, q, rot, it, to, ls}) : G.Tile}
      +ds = {G.drains(rest, ts) : G.Drains}
      +z = {drains_clear(rest, ts, b, os, mk, rot, it, to, ls, p, q, i, pt, u, R.and_r(gate(b, os, x, y, dir), out_gates(rest, b, os), g)) : M.Both(Yes(V.clear(G.drain_extra(ds), m)), Yes(V.clear(G.voids_of(ds), m)))}
      drain_clear(G.faces_out(G.find(ts, 0n, 4n+x, 4n+y), dir), dir, ds, b, os, mk, rot, it, to, ls, p, q, i, pt, u, x, y, R.and_l(gate(b, os, x, y, dir), out_gates(rest, b, os), g),
        M.fst(Yes(V.clear(G.drain_extra(ds), m)), Yes(V.clear(G.voids_of(ds), m)), z), M.snd(Yes(V.clear(G.drain_extra(ds), m)), Yes(V.clear(G.voids_of(ds), m)), z))

# NOTHING OUTSIDE TOUCHES A MACHINE. ins, outs: gates of the print; the machine
# lies in the box and covers no carrying tile.
law around_clear:
  for +ins: +List<G.Inlet>
  for +outs: +List<P.Outlet>
  for +ts: +List<G.Tile>
  for +b: B.Bounds
  for +os: +List<R.Sq>
  for +t: G.Tile
  for +i: Yes(U.in_box(b, t))
  for +pt: Yes(Nat.is_lt(0n, U.tile_side(t)))
  for +u: Yes(R.clear(os, U.sq(b, t)))
  for +g: Yes(in_gates(ins, b, os))
  for +g2: Yes(out_gates(outs, b, os))
  Yes(V.clear(V.around(ins, outs, ts), U.moved(t)))

def around_clear(ins, outs, ts, b, os, t, i, pt, u, g, g2):
  match t:
    case G.Tile{+mk, +p, +q, +rot, +it, +to, +ls}:
      +m = {U.moved(G.Tile{mk, p, q, rot, it, to, ls}) : G.Tile}
      +ld = {G.leads(ins, ts, G.tlen(ts)) : G.Leads}
      +dr = {G.drains(outs, ts) : G.Drains}
      +l = {G.leads_of(ld) : +List<G.Lead>}
      +bs = {G.backs(G.grouped(l)) : +List<G.Tile>}
      +z = {leads_both(ins, ts, G.tlen(ts), b, os, mk, rot, it, to, ls, p, q, i, pt, u, g) : M.Both(Yes(V.clear(G.extra_of(ld), m)), Yes(leads_clear(l, m)))}
      +w = {drains_clear(outs, ts, b, os, mk, rot, it, to, ls, p, q, i, pt, u, g2) : M.Both(Yes(V.clear(G.drain_extra(dr), m)), Yes(V.clear(G.voids_of(dr), m)))}
      +lc = {M.snd(Yes(V.clear(G.extra_of(ld), m)), Yes(leads_clear(l, m)), z) : Yes(leads_clear(l, m))}
      clear_app(G.extra_of(ld), V.app(G.drain_extra(dr), V.app(bs, G.voids_of(dr))), m, M.fst(Yes(V.clear(G.extra_of(ld), m)), Yes(leads_clear(l, m)), z),
        clear_app(G.drain_extra(dr), V.app(bs, G.voids_of(dr)), m, M.fst(Yes(V.clear(G.drain_extra(dr), m)), Yes(V.clear(G.voids_of(dr), m)), w),
          clear_app(bs, G.voids_of(dr), m, backs_clear(G.grouped(l), m, both_clear(G.group(l, G.first_item(l), True{}), G.group(l, G.first_item(l), False{}), m, group_clear(l, G.first_item(l), True{}, m, lc), group_clear(l, G.first_item(l), False{}, m, lc))),
            M.snd(Yes(V.clear(G.drain_extra(dr), m)), Yes(V.clear(G.voids_of(dr), m)), w))))
