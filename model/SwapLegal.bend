import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Swap.bend as Sw
import ./SwapBegin.bend as Be
import ./SwapInit.bend as In
import ./SwapNear.bend as Nr
import ./SwapParts.bend as Pa
import ./SwapSite.bend as Si
import ./SwapStart.bend as Sr
import ./SwapStep.bend as St

# Two neighbours in the file change places: the port rules (legal_at), what the
# outside may offer (offers_at) and the numbers of the updating blocks at any
# rates (order_rates).

# ---- The box ----

def min_comm(a: Nat, b: Nat) -> {Nat.min(a, b) == Nat.min(b, a) : Nat}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+b:
      {==}
    case 1n+a 0n:
      {==}
    case 1n++a 1n++b:
      Equal.cong(Nat, Nat, n => 1n+n, Nat.min(a, b), Nat.min(b, a), min_comm(a, b))

def max_comm(a: Nat, b: Nat) -> {Nat.max(a, b) == Nat.max(b, a) : Nat}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+b:
      {==}
    case 1n+a 0n:
      {==}
    case 1n++a 1n++b:
      Equal.cong(Nat, Nat, n => 1n+n, Nat.max(a, b), Nat.max(b, a), max_comm(a, b))

def min_turn(l: Nat, a: Nat, b: Nat) -> {Nat.min(Nat.min(l, a), b) == Nat.min(Nat.min(l, b), a) : Nat}:
  match l a b:
    case 0n a b:
      {==}
    case 1n+l 0n 0n:
      {==}
    case 1n+l 0n 1n+b:
      {==}
    case 1n+l 1n+a 0n:
      {==}
    case 1n++l 1n++a 1n++b:
      Equal.cong(Nat, Nat, n => 1n+n, Nat.min(Nat.min(l, a), b), Nat.min(Nat.min(l, b), a), min_turn(l, a, b))

def max_turn(l: Nat, +a: Nat, +b: Nat) -> {Nat.max(Nat.max(l, a), b) == Nat.max(Nat.max(l, b), a) : Nat}:
  match l a b:
    case 0n +a +b:
      max_comm(a, b)
    case 1n+l 0n 0n:
      {==}
    case 1n+l 0n 1n+b:
      {==}
    case 1n+l 1n+a 0n:
      {==}
    case 1n++l 1n++a 1n++b:
      Equal.cong(Nat, Nat, n => 1n+n, Nat.max(Nat.max(l, a), b), Nat.max(Nat.max(l, b), a), max_turn(l, a, b))

def box4(+a: Nat, +b: Nat, +c: Nat, +d: Nat, +a2: Nat, +b2: Nat, +c2: Nat, +d2: Nat, +e1: {a == a2 : Nat}, +e2: {b == b2 : Nat}, +e3: {c == c2 : Nat}, +e4: {d == d2 : Nat}) ->
    {B.Bounds{a, b, c, d} == B.Bounds{a2, b2, c2, d2} : B.Bounds}:
  %e1 : {B.Bounds{a, b, c, d} == B.Bounds{_, b2, c2, d2} : B.Bounds}
  %e2 : {B.Bounds{a, b, c, d} == B.Bounds{a, _, c2, d2} : B.Bounds}
  %e3 : {B.Bounds{a, b, c, d} == B.Bounds{a, b, _, d2} : B.Bounds}
  %e4 : {B.Bounds{a, b, c, d} == B.Bounds{a, b, c, _} : B.Bounds}
  {==}

def none_left(ts: +List<B.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{t, r}:
      False{}

def lone(t: B.Tile) -> B.Bounds:
  match t:
    case B.Tile{+b, +x, +y, rot, item, to, links}:
      B.Bounds{x, y, Nat.add(x, B.size(b)), Nat.add(y, B.size(b))}

def wider(b: B.Bounds, t: B.Tile) -> B.Bounds:
  match t:
    case B.Tile{+k, x, y, rot, item, to, links}:
      B.widen(b, x, y, B.size(k))

def boxed(last: Bool, t: B.Tile, b: B.Bounds) -> B.Bounds:
  match last:
    case True{}:
      lone(t)
    case False{}:
      wider(b, t)

def bounds_con(t: B.Tile, r: +List<B.Tile>) -> {B.bounds(t <> r) == boxed(none_left(r), t, B.bounds(r)) : B.Bounds}:
  match t r:
    case B.Tile{b, x, y, rot, item, to, links} Nil{}:
      {==}
    case B.Tile{b, x, y, rot, item, to, links} Con{u, s}:
      {==}

def none_at(z: Nat, ts: +List<B.Tile>) -> {none_left(Sw.at(z, B.Tile, ts)) == none_left(ts) : Bool}:
  match z ts:
    case 0n Nil{}:
      {==}
    case 0n Con{a, Nil{}}:
      {==}
    case 0n Con{a, Con{b, r}}:
      {==}
    case 1n+z Nil{}:
      {==}
    case 1n+z Con{a, r}:
      {==}

def two_wide(b: B.Bounds, s: B.Tile, t: B.Tile) -> {wider(wider(b, s), t) == wider(wider(b, t), s) : B.Bounds}:
  match b s t:
    case B.Bounds{+l, +o, +r, +h} B.Tile{+b1, +x, +y, r1, i1, t1, l1} B.Tile{+b2, +v, +w, r2, i2, t2, l2}:
      +a = Nat.add(x, B.size(b1))
      +c = Nat.add(y, B.size(b1))
      +e = Nat.add(v, B.size(b2))
      +f = Nat.add(w, B.size(b2))
      box4(Nat.min(Nat.min(l, x), v), Nat.min(Nat.min(o, y), w), Nat.max(Nat.max(r, a), e), Nat.max(Nat.max(h, c), f),
        Nat.min(Nat.min(l, v), x), Nat.min(Nat.min(o, w), y), Nat.max(Nat.max(r, e), a), Nat.max(Nat.max(h, f), c),
        min_turn(l, x, v), min_turn(o, y, w), max_turn(r, a, e), max_turn(h, c, f))

def two_alone(s: B.Tile, t: B.Tile) -> {wider(lone(s), t) == wider(lone(t), s) : B.Bounds}:
  match s t:
    case B.Tile{+b1, +x, +y, r1, i1, t1, l1} B.Tile{+b2, +v, +w, r2, i2, t2, l2}:
      +a = Nat.add(x, B.size(b1))
      +c = Nat.add(y, B.size(b1))
      +e = Nat.add(v, B.size(b2))
      +f = Nat.add(w, B.size(b2))
      box4(Nat.min(x, v), Nat.min(y, w), Nat.max(a, e), Nat.max(c, f), Nat.min(v, x), Nat.min(w, y), Nat.max(e, a), Nat.max(f, c), min_comm(x, v), min_comm(y, w), max_comm(a, e), max_comm(c, f))

def two_boxed(last: Bool, +a: B.Tile, +b: B.Tile, +w: B.Bounds) -> {wider(boxed(last, a, w), b) == wider(boxed(last, b, w), a) : B.Bounds}:
  match last:
    case True{}:
      two_alone(a, b)
    case False{}:
      two_wide(w, a, b)

def bounds_two(+a: B.Tile, +b: B.Tile, +r: +List<B.Tile>) -> {B.bounds(a <> b <> r) == wider(boxed(none_left(r), b, B.bounds(r)), a) : B.Bounds}:
  Equal.trans(B.Bounds, B.bounds(a <> b <> r), wider(B.bounds(b <> r), a), wider(boxed(none_left(r), b, B.bounds(r)), a), bounds_con(a, b <> r),
    Equal.cong(B.Bounds, B.Bounds, w => wider(w, a), B.bounds(b <> r), boxed(none_left(r), b, B.bounds(r)), bounds_con(b, r)))

def bounds_at(z: Nat, ts: +List<B.Tile>) -> {B.bounds(Sw.at(z, B.Tile, ts)) == B.bounds(ts) : B.Bounds}:
  match z ts:
    case 0n Nil{}:
      {==}
    case 0n Con{a, Nil{}}:
      {==}
    case 0n Con{+a, Con{+b, +r}}:
      Equal.trans(B.Bounds, B.bounds(b <> a <> r), wider(boxed(none_left(r), a, B.bounds(r)), b), B.bounds(a <> b <> r), bounds_two(b, a, r),
        Equal.trans(B.Bounds, wider(boxed(none_left(r), a, B.bounds(r)), b), wider(boxed(none_left(r), b, B.bounds(r)), a), B.bounds(a <> b <> r), two_boxed(none_left(r), a, b, B.bounds(r)),
          Equal.sym(B.Bounds, B.bounds(a <> b <> r), wider(boxed(none_left(r), b, B.bounds(r)), a), bounds_two(a, b, r))))
    case 1n+z Nil{}:
      {==}
    case 1n++z Con{+a, +r}:
      %Equal.sym(B.Bounds, B.bounds(a <> Sw.at(z, B.Tile, r)), boxed(none_left(Sw.at(z, B.Tile, r)), a, B.bounds(Sw.at(z, B.Tile, r))), bounds_con(a, Sw.at(z, B.Tile, r))) : {_ == B.bounds(a <> r) : B.Bounds}
      %Equal.sym(B.Bounds, B.bounds(a <> r), boxed(none_left(r), a, B.bounds(r)), bounds_con(a, r)) : {boxed(none_left(Sw.at(z, B.Tile, r)), a, B.bounds(Sw.at(z, B.Tile, r))) == _ : B.Bounds}
      %Equal.sym(Bool, none_left(Sw.at(z, B.Tile, r)), none_left(r), none_at(z, r)) : {boxed(_, a, B.bounds(Sw.at(z, B.Tile, r))) == boxed(none_left(r), a, B.bounds(r)) : B.Bounds}
      Equal.cong(B.Bounds, B.Bounds, w => boxed(none_left(r), a, w), B.bounds(Sw.at(z, B.Tile, r)), B.bounds(r), bounds_at(z, r))

# ---- The other port rules ----

def is_oven(t: B.Tile) -> Bool:
  match t:
    case B.Tile{B.Smelter{}, x, y, rot, item, to, links}:
      True{}
    case t:
      False{}

def ovens_con(t: B.Tile, +r: +List<B.Tile>) -> {B.smelters(t <> r) == Nat.add(M.ones(is_oven(t)), B.smelters(r)) : Nat}:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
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

def ovens_at(z: Nat, ts: +List<B.Tile>) -> {B.smelters(Sw.at(z, B.Tile, ts)) == B.smelters(ts) : Nat}:
  match z ts:
    case 0n Nil{}:
      {==}
    case 0n Con{a, Nil{}}:
      {==}
    case 0n Con{+a, Con{+b, +r}}:
      %Equal.sym(Nat, B.smelters(b <> a <> r), Nat.add(M.ones(is_oven(b)), B.smelters(a <> r)), ovens_con(b, a <> r)) : {_ == B.smelters(a <> b <> r) : Nat}
      %Equal.sym(Nat, B.smelters(a <> r), Nat.add(M.ones(is_oven(a)), B.smelters(r)), ovens_con(a, r)) : {Nat.add(M.ones(is_oven(b)), _) == B.smelters(a <> b <> r) : Nat}
      %Equal.sym(Nat, B.smelters(a <> b <> r), Nat.add(M.ones(is_oven(a)), B.smelters(b <> r)), ovens_con(a, b <> r)) : {Nat.add(M.ones(is_oven(b)), Nat.add(M.ones(is_oven(a)), B.smelters(r))) == _ : Nat}
      %Equal.sym(Nat, B.smelters(b <> r), Nat.add(M.ones(is_oven(b)), B.smelters(r)), ovens_con(b, r)) : {Nat.add(M.ones(is_oven(b)), Nat.add(M.ones(is_oven(a)), B.smelters(r))) == Nat.add(M.ones(is_oven(a)), _) : Nat}
      A.add_left_comm(M.ones(is_oven(b)), M.ones(is_oven(a)), B.smelters(r))
    case 1n+z Nil{}:
      {==}
    case 1n++z Con{+a, +r}:
      %Equal.sym(Nat, B.smelters(a <> Sw.at(z, B.Tile, r)), Nat.add(M.ones(is_oven(a)), B.smelters(Sw.at(z, B.Tile, r))), ovens_con(a, Sw.at(z, B.Tile, r))) : {_ == B.smelters(a <> r) : Nat}
      %Equal.sym(Nat, B.smelters(a <> r), Nat.add(M.ones(is_oven(a)), B.smelters(r)), ovens_con(a, r)) : {Nat.add(M.ones(is_oven(a)), B.smelters(Sw.at(z, B.Tile, r))) == _ : Nat}
      Equal.cong(Nat, Nat, n => Nat.add(M.ones(is_oven(a)), n), B.smelters(Sw.at(z, B.Tile, r)), B.smelters(r), ovens_at(z, r))

def inlet_e(+z: Nat, s: Maybe<&2, B.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: Rate.Rate) -> {B.inlet_at(Pa.eM_Spot(z, s), b, x, y, from, item, rate) == B.inlet_at(s, b, x, y, from, item, rate) : Bool}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{b1, x1, y1, r1, i1, t1, l1}}}:
      {==}

def outlet_e(+z: Nat, s: Maybe<&2, B.Spot>, +b: B.Bounds, +x: Nat, +y: Nat, +dir: Game.Rot) -> {B.outlet_at(Pa.eM_Spot(z, s), b, x, y, dir) == B.outlet_at(s, b, x, y, dir) : Bool}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{b1, x1, y1, r1, i1, t1, l1}}}:
      {==}

def takes_e(+z: Nat, s: Maybe<&2, B.Spot>, +r: Rate.Rate) -> {L.takes(Pa.eM_Spot(z, s), r) == L.takes(s, r) : Bool}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{b1, x1, y1, r1, i1, t1, l1}}}:
      {==}

def some_e(+z: Nat, m: Maybe<&2, Nat>) -> {B.is_some(St.eM_Nat(z, m)) == B.is_some(m) : Bool}:
  match m:
    case None{}:
      {==}
    case Some{k}:
      {==}

def inlets_at(+z: Nat, ins: +List<P.Inlet>, +ts: +List<B.Tile>, +b: B.Bounds, +h: M.Yes(Pa.fitsL_Tile(z, ts))) -> {B.inlets_ok(ins, Pa.eL_Tile(z, ts), b) == B.inlets_ok(ins, ts, b) : Bool}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +r}:
      +s = B.find(ts, 0n, x, y)
      %Equal.sym(Maybe<&2, B.Spot>, B.find(Pa.eL_Tile(z, ts), 0n, x, y), Pa.eM_Spot(z, s), Pa.same_find(z, ts, x, y, h)) :
        {(B.inlet_at(_, b, x, y, from, item, rate) && B.inlets_ok(r, Pa.eL_Tile(z, ts), b)) == (B.inlet_at(s, b, x, y, from, item, rate) && B.inlets_ok(r, ts, b)) : Bool}
      %Equal.sym(Bool, B.inlet_at(Pa.eM_Spot(z, s), b, x, y, from, item, rate), B.inlet_at(s, b, x, y, from, item, rate), inlet_e(z, s, b, x, y, from, item, rate)) :
        {(_ && B.inlets_ok(r, Pa.eL_Tile(z, ts), b)) == (B.inlet_at(s, b, x, y, from, item, rate) && B.inlets_ok(r, ts, b)) : Bool}
      Equal.cong(Bool, Bool, t => B.inlet_at(s, b, x, y, from, item, rate) && t, B.inlets_ok(r, Pa.eL_Tile(z, ts), b), B.inlets_ok(r, ts, b), inlets_at(z, r, ts, b, h))

def outlets_at(+z: Nat, outs: +List<P.Outlet>, +ts: +List<B.Tile>, +b: B.Bounds, +h: M.Yes(Pa.fitsL_Tile(z, ts))) -> {B.outlets_ok(outs, Pa.eL_Tile(z, ts), b) == B.outlets_ok(outs, ts, b) : Bool}:
  match outs:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +dir}, +r}:
      +s = B.find(ts, 0n, x, y)
      %Equal.sym(Maybe<&2, B.Spot>, B.find(Pa.eL_Tile(z, ts), 0n, x, y), Pa.eM_Spot(z, s), Pa.same_find(z, ts, x, y, h)) :
        {(B.outlet_at(_, b, x, y, dir) && B.outlets_ok(r, Pa.eL_Tile(z, ts), b)) == (B.outlet_at(s, b, x, y, dir) && B.outlets_ok(r, ts, b)) : Bool}
      %Equal.sym(Bool, B.outlet_at(Pa.eM_Spot(z, s), b, x, y, dir), B.outlet_at(s, b, x, y, dir), outlet_e(z, s, b, x, y, dir)) :
        {(_ && B.outlets_ok(r, Pa.eL_Tile(z, ts), b)) == (B.outlet_at(s, b, x, y, dir) && B.outlets_ok(r, ts, b)) : Bool}
      Equal.cong(Bool, Bool, t => B.outlet_at(s, b, x, y, dir) && t, B.outlets_ok(r, Pa.eL_Tile(z, ts), b), B.outlets_ok(r, ts, b), outlets_at(z, r, ts, b, h))

def nodes_at(+z: Nat, gs: +List<Game.Link>, +ts: +List<B.Tile>, +h: M.Yes(Pa.fitsL_Tile(z, ts))) -> {B.all_nodes(gs, Pa.eL_Tile(z, ts)) == B.all_nodes(gs, ts) : Bool}:
  match gs:
    case Nil{}:
      {==}
    case Con{Game.Link{+x, +y}, +r}:
      +s = B.find(ts, 0n, x, y)
      +end = B.is_some(B.is_node_spot(s)) && B.all_nodes(r, ts)
      %Equal.sym(Maybe<&2, B.Spot>, B.find(Pa.eL_Tile(z, ts), 0n, x, y), Pa.eM_Spot(z, s), Pa.same_find(z, ts, x, y, h)) : {(B.is_some(B.is_node_spot(_)) && B.all_nodes(r, Pa.eL_Tile(z, ts))) == end : Bool}
      %Equal.sym(Maybe<&2, Nat>, B.is_node_spot(Pa.eM_Spot(z, s)), St.eM_Nat(z, B.is_node_spot(s)), In.node_at(z, s)) : {(B.is_some(_) && B.all_nodes(r, Pa.eL_Tile(z, ts))) == end : Bool}
      %Equal.sym(Bool, B.is_some(St.eM_Nat(z, B.is_node_spot(s))), B.is_some(B.is_node_spot(s)), some_e(z, B.is_node_spot(s))) : {(_ && B.all_nodes(r, Pa.eL_Tile(z, ts))) == end : Bool}
      Equal.cong(Bool, Bool, t => B.is_some(B.is_node_spot(s)) && t, B.all_nodes(r, Pa.eL_Tile(z, ts)), B.all_nodes(r, ts), nodes_at(z, r, ts, h))

def rules(+b: B.Bounds, +n: Nat, +ins: +List<P.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +c: Rate.Rate, +s: Rate.Rate, +i: Bool, +o: Bool, +g: Bool) -> Bool:
  B.box_ok(b) && (Nat.is_lt(0n, n) && (B.some_outlet(outs) &&
    (i && (o &&
    (Rate.is_le(P.total(ins, M.Coal{}), c) && (Rate.is_le(P.total(ins, M.Sand{}), s) &&
    (B.minimal(B.inlets_of(ins, M.Coal{}), c) && (B.minimal(B.inlets_of(ins, M.Sand{}), s) &&
    (B.some_link(grid) && (P.distinct(grid) && g))))))))))

def ports_at(+z: Nat, d: B.Design, q: Rate.Request, +h: M.Yes(Pa.fitsL_Tile(z, B.tiles_of(d)))) -> {B.ports_ok(In.turned(z, d), q) == B.ports_ok(d, q) : Bool}:
  match d q:
    case B.Design{B.Layout{w, k, +ts}, +ins, +outs, +grid} Rate.Request{wanted, +c, +s}:
      +te = Pa.eL_Tile(z, ts)
      +b = B.bounds(ts)
      +end = rules(b, B.smelters(ts), ins, outs, grid, c, s, B.inlets_ok(ins, ts, b), B.outlets_ok(outs, ts, b), B.all_nodes(grid, ts))
      %Equal.sym(B.Bounds, B.bounds(te), b, bounds_at(z, ts)) : {rules(_, B.smelters(te), ins, outs, grid, c, s, B.inlets_ok(ins, te, _), B.outlets_ok(outs, te, _), B.all_nodes(grid, te)) == end : Bool}
      %Equal.sym(Nat, B.smelters(te), B.smelters(ts), ovens_at(z, ts)) : {rules(b, _, ins, outs, grid, c, s, B.inlets_ok(ins, te, b), B.outlets_ok(outs, te, b), B.all_nodes(grid, te)) == end : Bool}
      %Equal.sym(Bool, B.inlets_ok(ins, te, b), B.inlets_ok(ins, ts, b), inlets_at(z, ins, ts, b, h)) : {rules(b, B.smelters(ts), ins, outs, grid, c, s, _, B.outlets_ok(outs, te, b), B.all_nodes(grid, te)) == end : Bool}
      %Equal.sym(Bool, B.outlets_ok(outs, te, b), B.outlets_ok(outs, ts, b), outlets_at(z, outs, ts, b, h)) : {rules(b, B.smelters(ts), ins, outs, grid, c, s, B.inlets_ok(ins, ts, b), _, B.all_nodes(grid, te)) == end : Bool}
      %Equal.sym(Bool, B.all_nodes(grid, te), B.all_nodes(grid, ts), nodes_at(z, grid, ts, h)) : {rules(b, B.smelters(ts), ins, outs, grid, c, s, B.inlets_ok(ins, ts, b), B.outlets_ok(outs, ts, b), _) == end : Bool}
      {==}

def inlets_turned(+z: Nat, d: B.Design) -> {L.inlets(In.turned(z, d)) == L.inlets(d) : +List<P.Inlet>}:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, outs, grid}:
      {==}

def legal_at(+z: Nat, +d: B.Design, +q: Rate.Request, +y: M.Yes(In.ready(z, d)), +h: M.Yes(Pa.fitsL_Tile(z, B.tiles_of(d)))) -> {L.legal(In.turned(z, d), q) == L.legal(d, q) : Bool}:
  +c = L.use(q, M.Coal{})
  +s = L.use(q, M.Sand{})
  %Equal.sym(+List<P.Inlet>, L.inlets(In.turned(z, d)), L.inlets(d), inlets_turned(z, d)) :
    {((B.placed(In.turned(z, d)) && B.ports_ok(In.turned(z, d), q)) && (L.enough(_, M.Coal{}, c) && L.enough(_, M.Sand{}, s))) == L.legal(d, q) : Bool}
  %Equal.sym(Bool, B.placed(In.turned(z, d)), B.placed(d), Be.placed_at(z, d, y)) :
    {((_ && B.ports_ok(In.turned(z, d), q)) && (L.enough(L.inlets(d), M.Coal{}, c) && L.enough(L.inlets(d), M.Sand{}, s))) == L.legal(d, q) : Bool}
  %Equal.sym(Bool, B.ports_ok(In.turned(z, d), q), B.ports_ok(d, q), ports_at(z, d, q, h)) :
    {((B.placed(d) && _) && (L.enough(L.inlets(d), M.Coal{}, c) && L.enough(L.inlets(d), M.Sand{}, s))) == L.legal(d, q) : Bool}
  {==}

# ---- What the outside may offer ----

def offer_at(+z: Nat, ins: +List<P.Inlet>, rs: +List<Rate.Rate>, +before: +List<P.Inlet>, +ts: +List<B.Tile>, +q: Rate.Request, +h: M.Yes(Pa.fitsL_Tile(z, ts))) ->
    {L.offer(ins, rs, before, Pa.eL_Tile(z, ts), q) == L.offer(ins, rs, before, ts, q) : Bool}:
  match ins rs:
    case Nil{} rs:
      {==}
    case Con{i, r} Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest} Con{+r, +more}:
      +s = B.find(ts, 0n, x, y)
      +te = Pa.eL_Tile(z, ts)
      +k = Rate.is_le(old, r) || Rate.is_le(L.use(q, item), P.total(P.Inlet{x, y, from, item, r} <> List.append(&2, P.Inlet, before, rest), item))
      +b2 = {P.Inlet{x, y, from, item, old} <> before : +List<P.Inlet>}
      +end = L.takes(s, r) && (k && L.offer(rest, more, b2, ts, q))
      %Equal.sym(Maybe<&2, B.Spot>, B.find(te, 0n, x, y), Pa.eM_Spot(z, s), Pa.same_find(z, ts, x, y, h)) : {(L.takes(_, r) && (k && L.offer(rest, more, b2, te, q))) == end : Bool}
      %Equal.sym(Bool, L.takes(Pa.eM_Spot(z, s), r), L.takes(s, r), takes_e(z, s, r)) : {(_ && (k && L.offer(rest, more, b2, te, q))) == end : Bool}
      Equal.cong(Bool, Bool, t => L.takes(s, r) && (k && t), L.offer(rest, more, b2, te, q), L.offer(rest, more, b2, ts, q), offer_at(z, rest, more, b2, ts, q, h))

def offers_at(+z: Nat, d: B.Design, +rs: +List<Rate.Rate>, +q: Rate.Request, +h: M.Yes(Pa.fitsL_Tile(z, B.tiles_of(d)))) -> {L.offers(In.turned(z, d), rs, q) == L.offers(d, rs, q) : Bool}:
  match d:
    case B.Design{B.Layout{w, k, +ts}, +ins, +outs, +grid}:
      offer_at(z, ins, rs, Nil{}, ts, q, h)

def supplied_turned(+z: Nat, d: B.Design, +rs: +List<Rate.Rate>) -> {L.supplied(In.turned(z, d), rs) == In.turned(z, L.supplied(d, rs)) : B.Design}:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, outs, grid}:
      {==}

def supplied_tiles(d: B.Design, +rs: +List<Rate.Rate>) -> {B.tiles_of(L.supplied(d, rs)) == B.tiles_of(d) : +List<B.Tile>}:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, outs, grid}:
      {==}

# ---- Which numbers update, at any rates ----

def flags(ts: +List<B.Tile>) -> +List<Bool>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      B.updates(B.block_of(t)) <> flags(r)

def marks(fs: +List<Bool>, +k: Nat) -> +List<Nat>:
  match fs:
    case Nil{}:
      Nil{}
    case Con{f, r}:
      B.cons_nat(f, k, marks(r, 1n+k))

def order_marks(ts: +List<B.Tile>, +k: Nat) -> {B.order(ts, k) == marks(flags(ts), k) : +List<Nat>}:
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      Equal.cong(+List<Nat>, +List<Nat>, s => B.cons_nat(B.updates(B.block_of(t)), k, s), B.order(r, 1n+k), marks(flags(r), 1n+k), order_marks(r, 1n+k))

def flags_app(as: +List<B.Tile>, +bs: +List<B.Tile>) -> {flags(In.app(as, bs)) == List.append(&2, Bool, flags(as), flags(bs)) : +List<Bool>}:
  match as:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      Equal.cong(+List<Bool>, +List<Bool>, s => B.updates(B.block_of(t)) <> s, flags(In.app(r, bs)), List.append(&2, Bool, flags(r), flags(bs)), flags_app(r, bs))

def same_app(+as: +List<B.Tile>, +as2: +List<B.Tile>, +bs: +List<B.Tile>, +bs2: +List<B.Tile>, +a: {flags(as) == flags(as2) : +List<Bool>}, +b: {flags(bs) == flags(bs2) : +List<Bool>}) -> {flags(In.app(as, bs)) == flags(In.app(as2, bs2)) : +List<Bool>}:
  %Equal.sym(+List<Bool>, flags(In.app(as, bs)), List.append(&2, Bool, flags(as), flags(bs)), flags_app(as, bs)) : {_ == flags(In.app(as2, bs2)) : +List<Bool>}
  %Equal.sym(+List<Bool>, flags(In.app(as2, bs2)), List.append(&2, Bool, flags(as2), flags(bs2)), flags_app(as2, bs2)) : {List.append(&2, Bool, flags(as), flags(bs)) == _ : +List<Bool>}
  %a : {List.append(&2, Bool, flags(as), flags(bs)) == List.append(&2, Bool, _, flags(bs2)) : +List<Bool>}
  %b : {List.append(&2, Bool, flags(as), flags(bs)) == List.append(&2, Bool, flags(as), _) : +List<Bool>}
  {==}

# One more block outside the inlet, or none.
def adds(e: B.Entry) -> Bool:
  match e:
    case B.Direct{}:
      False{}
    case o:
      True{}

def put(yes: Bool, fs: +List<Bool>) -> +List<Bool>:
  match yes:
    case True{}:
      True{} <> fs
    case False{}:
      fs

def flags_out(+b: B.Block, at: Game.Link, +rot: Game.Rot, +to: Maybe<&2, Game.Link>, +r: +List<B.Tile>, +h: {B.updates(b) == True{} : Bool}) -> {flags(B.outside(b, at, rot, to) <> r) == True{} <> flags(r) : +List<Bool>}:
  match at:
    case Game.Link{x, y}:
      Equal.cong(Bool, +List<Bool>, f => f <> flags(r), B.updates(b), True{}, h)

def join_flags(e: B.Entry, +s: Maybe<&2, B.Spot>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: Rate.Rate, rest: B.Leads, +h: M.Yes(Be.plain(Be.stands(e)))) ->
    {flags(B.extra_of(B.join(B.led(e, s, k, x, y, from, item, rate), k, rest))) == put(adds(e), flags(B.extra_of(rest))) : +List<Bool>}:
  match e rest:
    case B.Direct{} B.Leads{es, ls, gs}:
      {==}
    case B.Pushed{+b} B.Leads{+es, ls, gs}:
      flags_out(b, B.ahead(x, y, from, 1n), B.back(from), None{}, es, M.right(Bool.not(B.stack_block(b)), B.updates(b), h))
    case B.Beamed{+b} B.Leads{+es, ls, gs}:
      flags_out(b, B.ahead(x, y, from, 2n), B.back(from), Some{Game.Link{x, y}}, es, M.right(Bool.not(B.stack_block(b)), B.updates(b), h))

def belt_adds(yes: Bool, +b: B.Block) -> {adds(B.belt_entry(yes, b)) == Bool.not(yes) : Bool}:
  match yes:
    case True{}:
      {==}
    case False{}:
      {==}

def bridge_adds(yes: Bool, +b: B.Block) -> {adds(B.bridge_entry(yes, b)) == True{} : Bool}:
  match yes:
    case True{}:
      {==}
    case False{}:
      {==}

def of_adds(b: B.Block, +al: Bool, +bare: Bool, +f: Bool, +g: Bool) -> {adds(B.entry_of(b, al, bare, f)) == adds(B.entry_of(b, al, bare, g)) : Bool}:
  match b:
    case B.Phase{}:
      Equal.trans(Bool, adds(B.bridge_entry(bare || f, B.Phase{})), True{}, adds(B.bridge_entry(bare || g, B.Phase{})), bridge_adds(bare || f, B.Phase{}), Equal.sym(Bool, adds(B.bridge_entry(bare || g, B.Phase{})), True{}, bridge_adds(bare || g, B.Phase{})))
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

def kind_adds(s: Maybe<&2, B.Spot>, +from: Game.Rot, +r: Rate.Rate, +t: Rate.Rate) -> {adds(B.entry_kind(s, from, r)) == adds(B.entry_kind(s, from, t)) : Bool}:
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{b, x, y, rot, item, to, links}}}:
      of_adds(b, P.same_rot(rot, B.back(from)), B.no_link(to), B.fast(r), B.fast(t))

# The leads' items, in order.
def items(ls: +List<B.Lead>) -> +List<M.Item>:
  match ls:
    case Nil{}:
      Nil{}
    case Con{l, r}:
      B.lead_item(l) <> items(r)

def join_items(e: B.Entry, +s: Maybe<&2, B.Spot>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: Rate.Rate, rest: B.Leads) ->
    {items(B.leads_of(B.join(B.led(e, s, k, x, y, from, item, rate), k, rest))) == item <> items(B.leads_of(rest)) : +List<M.Item>}:
  match e rest:
    case B.Direct{} B.Leads{es, ls, gs}:
      {==}
    case B.Pushed{b} B.Leads{es, ls, gs}:
      {==}
    case B.Beamed{b} B.Leads{es, ls, gs}:
      {==}

def rated_step(+s: Maybe<&2, B.Spot>, +k: Nat, +j: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +r: Rate.Rate, +t: Rate.Rate, +u: B.Leads, +v: B.Leads,
  h: M.Both({flags(B.extra_of(u)) == flags(B.extra_of(v)) : +List<Bool>}, {items(B.leads_of(u)) == items(B.leads_of(v)) : +List<M.Item>})) ->
    M.Both({flags(B.extra_of(B.join(B.led(B.entry_kind(s, from, r), s, k, 4n+x, 4n+y, from, item, r), k, u))) == flags(B.extra_of(B.join(B.led(B.entry_kind(s, from, t), s, j, 4n+x, 4n+y, from, item, t), j, v))) : +List<Bool>},
      {items(B.leads_of(B.join(B.led(B.entry_kind(s, from, r), s, k, 4n+x, 4n+y, from, item, r), k, u))) == items(B.leads_of(B.join(B.led(B.entry_kind(s, from, t), s, j, 4n+x, 4n+y, from, item, t), j, v))) : +List<M.Item>}):
  (+a, +b) = h
  +e = B.entry_kind(s, from, r)
  +g = B.entry_kind(s, from, t)
  +ju = B.join(B.led(e, s, k, 4n+x, 4n+y, from, item, r), k, u)
  +jv = B.join(B.led(g, s, j, 4n+x, 4n+y, from, item, t), j, v)
  +fu = flags(B.extra_of(u))
  +fv = flags(B.extra_of(v))
  (Equal.trans(+List<Bool>, flags(B.extra_of(ju)), put(adds(e), fu), flags(B.extra_of(jv)), join_flags(e, s, k, 4n+x, 4n+y, from, item, r, u, Be.plain_kind(s, from, r)),
    Equal.trans(+List<Bool>, put(adds(e), fu), put(adds(g), fv), flags(B.extra_of(jv)),
      (%kind_adds(s, from, r, t) : {put(adds(e), fu) == put(_, fv) : +List<Bool>}
       Equal.cong(+List<Bool>, +List<Bool>, w => put(adds(e), w), fu, fv, a)),
      Equal.sym(+List<Bool>, flags(B.extra_of(jv)), put(adds(g), fv), join_flags(g, s, j, 4n+x, 4n+y, from, item, t, v, Be.plain_kind(s, from, t))))),
   Equal.trans(+List<M.Item>, items(B.leads_of(ju)), item <> items(B.leads_of(u)), items(B.leads_of(jv)), join_items(e, s, k, 4n+x, 4n+y, from, item, r, u),
    Equal.trans(+List<M.Item>, item <> items(B.leads_of(u)), item <> items(B.leads_of(v)), items(B.leads_of(jv)), Equal.cong(+List<M.Item>, +List<M.Item>, w => item <> w, items(B.leads_of(u)), items(B.leads_of(v)), b),
      Equal.sym(+List<M.Item>, items(B.leads_of(jv)), item <> items(B.leads_of(v)), join_items(g, s, j, 4n+x, 4n+y, from, item, t, v)))))

def rated_none(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +k: Nat, +j: Nat) ->
    M.Both({flags(B.extra_of(B.leads(ins, ts, k))) == flags(B.extra_of(B.leads(ins, ts, j))) : +List<Bool>}, {items(B.leads_of(B.leads(ins, ts, k))) == items(B.leads_of(B.leads(ins, ts, j))) : +List<M.Item>}):
  match ins:
    case Nil{}:
      ({==}, {==})
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest}:
      +s = B.find(ts, 0n, 4n+x, 4n+y)
      +a = B.next(B.led(B.entry_kind(s, from, old), s, k, 4n+x, 4n+y, from, item, old), k)
      +b = B.next(B.led(B.entry_kind(s, from, old), s, j, 4n+x, 4n+y, from, item, old), j)
      rated_step(s, k, j, x, y, from, item, old, old, B.leads(rest, ts, a), B.leads(rest, ts, b), rated_none(rest, ts, a, b))

# Two lists of inlets that differ only in their rates.
def rated(ins: +List<P.Inlet>, rs: +List<Rate.Rate>, +ts: +List<B.Tile>, +k: Nat, +j: Nat) ->
    M.Both({flags(B.extra_of(B.leads(L.refit(ins, rs), ts, k))) == flags(B.extra_of(B.leads(ins, ts, j))) : +List<Bool>}, {items(B.leads_of(B.leads(L.refit(ins, rs), ts, k))) == items(B.leads_of(B.leads(ins, ts, j))) : +List<M.Item>}):
  match ins rs:
    case Nil{} Nil{}:
      ({==}, {==})
    case Nil{} Con{r, more}:
      ({==}, {==})
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest} Nil{}:
      +s = B.find(ts, 0n, 4n+x, 4n+y)
      rated_step(s, k, j, x, y, from, item, old, old, B.leads(rest, ts, B.next(B.led(B.entry_kind(s, from, old), s, k, 4n+x, 4n+y, from, item, old), k)), B.leads(rest, ts, B.next(B.led(B.entry_kind(s, from, old), s, j, 4n+x, 4n+y, from, item, old), j)),
        rated_none(rest, ts, B.next(B.led(B.entry_kind(s, from, old), s, k, 4n+x, 4n+y, from, item, old), k), B.next(B.led(B.entry_kind(s, from, old), s, j, 4n+x, 4n+y, from, item, old), j)))
    case Con{P.Inlet{+x, +y, +from, +item, +old}, +rest} Con{+r, +more}:
      +s = B.find(ts, 0n, 4n+x, 4n+y)
      +a = B.next(B.led(B.entry_kind(s, from, r), s, k, 4n+x, 4n+y, from, item, r), k)
      +b = B.next(B.led(B.entry_kind(s, from, old), s, j, 4n+x, 4n+y, from, item, old), j)
      rated_step(s, k, j, x, y, from, item, r, old, B.leads(L.refit(rest, more), ts, a), B.leads(rest, ts, b), rated(rest, more, ts, a, b))

def pick(ks: +List<M.Item>, +item: M.Item, +want: Bool) -> +List<Bool>:
  match ks:
    case Nil{}:
      Nil{}
    case Con{k, r}:
      put(Bool.not(Bool.xor(M.same_item(k, item), want)), pick(r, item, want))

def first(ks: +List<M.Item>) -> M.Item:
  match ks:
    case Nil{}:
      M.Coal{}
    case Con{k, r}:
      k

def first_of(ls: +List<B.Lead>) -> {B.first_item(ls) == first(items(ls)) : M.Item}:
  match ls:
    case Nil{}:
      {==}
    case Con{l, r}:
      {==}

def back_put(yes: Bool, l: B.Lead, +r: +List<B.Lead>) -> {flags(B.backs(B.keep(yes, l, r))) == put(yes, flags(B.backs(r))) : +List<Bool>}:
  match yes l:
    case True{} B.Lead{item, entry, at, dir, rate}:
      flags_out(B.Conveyor{}, at, dir, None{}, B.backs(r), {==})
    case False{} l:
      {==}

def group_flags(ls: +List<B.Lead>, +item: M.Item, +want: Bool) -> {flags(B.backs(B.group(ls, item, want))) == pick(items(ls), item, want) : +List<Bool>}:
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +r}:
      +y = Bool.not(Bool.xor(M.same_item(B.lead_item(l), item), want))
      Equal.trans(+List<Bool>, flags(B.backs(B.keep(y, l, B.group(r, item, want)))), put(y, flags(B.backs(B.group(r, item, want)))), put(y, pick(items(r), item, want)), back_put(y, l, B.group(r, item, want)),
        Equal.cong(+List<Bool>, +List<Bool>, w => put(y, w), flags(B.backs(B.group(r, item, want))), pick(items(r), item, want), group_flags(r, item, want)))

def backs_app(as: +List<B.Lead>, +bs: +List<B.Lead>) -> {flags(B.backs(List.append(&2, B.Lead, as, bs))) == List.append(&2, Bool, flags(B.backs(as)), flags(B.backs(bs))) : +List<Bool>}:
  match as:
    case Nil{}:
      {==}
    case Con{B.Lead{item, entry, +at, +dir, rate}, +r}:
      Equal.cong(+List<Bool>, +List<Bool>, w => B.updates(B.block_of(B.outside(B.Conveyor{}, at, dir, None{}))) <> w, flags(B.backs(List.append(&2, B.Lead, r, bs))), List.append(&2, Bool, flags(B.backs(r)), flags(B.backs(bs))), backs_app(r, bs))

def gathered(+ks: +List<M.Item>) -> +List<Bool>:
  List.append(&2, Bool, pick(ks, first(ks), True{}), pick(ks, first(ks), False{}))

def backs_flags(+ls: +List<B.Lead>) -> {flags(B.backs(B.grouped(ls))) == gathered(items(ls)) : +List<Bool>}:
  +i = B.first_item(ls)
  +ks = items(ls)
  %Equal.sym(+List<Bool>, flags(B.backs(B.grouped(ls))), List.append(&2, Bool, flags(B.backs(B.group(ls, i, True{}))), flags(B.backs(B.group(ls, i, False{})))), backs_app(B.group(ls, i, True{}), B.group(ls, i, False{}))) : {_ == gathered(ks) : +List<Bool>}
  %Equal.sym(+List<Bool>, flags(B.backs(B.group(ls, i, True{}))), pick(ks, i, True{}), group_flags(ls, i, True{})) : {List.append(&2, Bool, _, flags(B.backs(B.group(ls, i, False{})))) == gathered(ks) : +List<Bool>}
  %Equal.sym(+List<Bool>, flags(B.backs(B.group(ls, i, False{}))), pick(ks, i, False{}), group_flags(ls, i, False{})) : {List.append(&2, Bool, pick(ks, i, True{}), _) == gathered(ks) : +List<Bool>}
  %first_of(ls) : {List.append(&2, Bool, pick(ks, i, True{}), pick(ks, i, False{})) == List.append(&2, Bool, pick(ks, _, True{}), pick(ks, _, False{})) : +List<Bool>}
  {==}

def around_rates(+u: B.Leads, +v: B.Leads, +dr: B.Drains, h: M.Both({flags(B.extra_of(u)) == flags(B.extra_of(v)) : +List<Bool>}, {items(B.leads_of(u)) == items(B.leads_of(v)) : +List<M.Item>})) ->
    {flags(In.around(u, dr)) == flags(In.around(v, dr)) : +List<Bool>}:
  (+a, +b) = h
  +bu = B.backs(B.grouped(B.leads_of(u)))
  +bv = B.backs(B.grouped(B.leads_of(v)))
  same_app(B.extra_of(u), B.extra_of(v), In.app(B.drain_extra(dr), In.app(bu, B.voids_of(dr))), In.app(B.drain_extra(dr), In.app(bv, B.voids_of(dr))), a,
    same_app(B.drain_extra(dr), B.drain_extra(dr), In.app(bu, B.voids_of(dr)), In.app(bv, B.voids_of(dr)), {==},
      same_app(bu, bv, B.voids_of(dr), B.voids_of(dr),
        Equal.trans(+List<Bool>, flags(bu), gathered(items(B.leads_of(u))), flags(bv), backs_flags(B.leads_of(u)),
          Equal.trans(+List<Bool>, gathered(items(B.leads_of(u))), gathered(items(B.leads_of(v))), flags(bv), Equal.cong(+List<M.Item>, +List<Bool>, k => gathered(k), items(B.leads_of(u)), items(B.leads_of(v)), b),
            Equal.sym(+List<Bool>, flags(bv), gathered(items(B.leads_of(v))), backs_flags(B.leads_of(v))))), {==})))

# At any rates the same numbers update.
def order_rates(d: B.Design, +rs: +List<Rate.Rate>) -> {B.order(B.places_of(B.site(L.supplied(d, rs))), 0n) == B.order(B.places_of(B.site(d)), 0n) : +List<Nat>}:
  match d:
    case B.Design{B.Layout{w, h, +tiles}, +ins, +outs, +grid}:
      +ts = B.shift(tiles)
      +dr = B.drains(outs, ts)
      +u = B.leads(L.refit(ins, rs), ts, B.tlen(ts))
      +v = B.leads(ins, ts, B.tlen(ts))
      +ps = In.app(ts, In.around(u, dr))
      +qs = In.app(ts, In.around(v, dr))
      Equal.trans(+List<Nat>, B.order(ps, 0n), marks(flags(ps), 0n), B.order(qs, 0n), order_marks(ps, 0n),
        Equal.trans(+List<Nat>, marks(flags(ps), 0n), marks(flags(qs), 0n), B.order(qs, 0n),
          Equal.cong(+List<Bool>, +List<Nat>, f => marks(f, 0n), flags(ps), flags(qs), same_app(ts, ts, In.around(u, dr), In.around(v, dr), {==}, around_rates(u, v, dr, rated(ins, rs, ts, B.tlen(ts), B.tlen(ts))))),
          Equal.sym(+List<Nat>, B.order(qs, 0n), marks(flags(qs), 0n), order_marks(qs, 0n))))

