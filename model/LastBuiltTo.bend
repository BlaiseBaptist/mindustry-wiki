import Base
import ./BlockPlace.bend as BP
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Last.bend as Last
import ./LastAnyBuild.bend as X
import ./LastCanon.bend as K
import ./LastPlan.bend as W
import ./LastPlanned.bend as V
import ./LastPorts.bend as O
import ./LastRoles.bend as R
import ./LastSorted.bend as D
import ./LastWritten.bend as N
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# A print that has the blocks, inlets and outlets of a plan, wherever its box stands and in whatever order it lists them, doesn't work in every
# building order if the plan's run ends at an outlet.

def Yes(b: Bool) -> Data:
  M.Yes(b)

# ---- Slot by slot, what LastPlanned asks ----

def each_built(plan: +List<W.Slot>, ts: +List<B.Tile>, +dx: Nat, +dy: Nat, +c: Game.Link, +eto: Maybe<&2, Game.Link>, +h: Yes(N.each(plan, ts, dx, dy, c, eto))) -> Yes(V.built_to(plan, ts, dx, dy)):
  match plan ts:
    case Nil{} Nil{}:
      {==}
    case Con{+s, +p} Con{+t, +r}:
      +a = {V.fits(s, t, dx, dy) : Bool}
      +b = {N.link_ok(s, t, dx, dy, c, eto) : Bool}
      +m = {N.each(p, r, dx, dy, c, eto) : Bool}
      M.joined(a, V.built_to(p, r, dx, dy), M.left(a, b, M.left(a && b, m, h)), each_built(p, r, dx, dy, c, eto, M.right(a && b, m, h)))
    case Nil{} Con{t, r}:
      Empty.absurd(Yes(False{}), M.clash(h))
    case Con{s, p} Nil{}:
      Empty.absurd(Yes(False{}), M.clash(h))

# The starts of a slot alone.
def start_of(s: W.Slot, +dx: Nat, +dy: Nat) -> +List<Game.Link>:
  match s:
    case W.Slot{b, x, y, set, None{}}:
      Nil{}
    case W.Slot{b, x, y, set, Some{k}}:
      [Game.Link{Nat.add(dx, x), Nat.add(dy, y)}]

def starts_in(s: W.Slot, +p: +List<W.Slot>, +dx: Nat, +dy: Nat, +ss: +List<Game.Link>, +h: Yes(D.all_among(V.starts(s <> p, dx, dy), ss))) -> Yes(D.all_among(start_of(s, dx, dy), ss) && D.all_among(V.starts(p, dx, dy), ss)):
  match s:
    case W.Slot{b, x, y, set, None{}}:
      h
    case W.Slot{b, +x, +y, set, Some{k}}:
      +a = {D.among(ss, Game.Link{Nat.add(dx, x), Nat.add(dy, y)}) : Bool}
      +r = {D.all_among(V.starts(p, dx, dy), ss) : Bool}
      M.joined(a && True{}, r, M.joined(a, True{}, M.left(a, r, h), {==}), M.right(a, r, h))

def to_of(s: W.Slot, +dx: Nat, +dy: Nat) -> Maybe<&2, Game.Link>:
  match s:
    case W.Slot{b, x, y, set, to}:
      BP.move_to(to, dx, dy)

def tos_is(s: W.Slot, +p: +List<W.Slot>, +dx: Nat, +dy: Nat) -> {V.tos(s <> p, dx, dy) == to_of(s, dx, dy) <> V.tos(p, dx, dy) : +List<Maybe<&2, Game.Link>>}:
  match s:
    case W.Slot{b, x, y, set, to}:
      {==}

def role_of(s: W.Slot, t: B.Tile, +dx: Nat, +dy: Nat, +c: Game.Link, +eto: Maybe<&2, Game.Link>, +ss: +List<Game.Link>, +i: Yes(D.all_among(start_of(s, dx, dy), ss)), +h: Yes(N.is_slot(s, t, dx, dy, c, eto))) -> Yes(R.role(ss, c, eto, t, to_of(s, dx, dy))):
  match s t:
    case W.Slot{+b, +x, +y, +set, None{}} B.Tile{+b2, +x2, +y2, +r, +i2, +to2, +ls}:
      +s0 = {W.Slot{b, x, y, set, None{}} : W.Slot}
      +t0 = {B.Tile{b2, x2, y2, r, i2, to2, ls} : B.Tile}
      +f = {V.fits(s0, t0, dx, dy) : Bool}
      +at = {D.same_spot(Game.Link{x2, y2}, Game.Link{Nat.add(dx, x), Nat.add(dy, y)}) : Bool}
      +l = {N.link_ok(s0, t0, dx, dy, c, eto) : Bool}
      +k = {Game.Link{x2, y2} : Game.Link}
      +e2 = {D.same_spot(c, k) && R.same_to(to2, eto) : Bool}
      +am = {D.among(ss, k) && R.same_to(to2, None{}) : Bool}
      +fin = {D.same_spot(c, k) && (R.same_to(to2, eto) && True{}) : Bool}
      %Equal.sym(B.Block, b2, b, V.block_true(b2, b, M.left(Nat.is_eq(V.code(b2), V.code(b)), at && V.set_ok(set, i2), M.left(f, l, h)))) : Yes(Bool.not(K.bridges(_)) || (R.is_phase(_) && (am || fin)))
      D.or_do(Bool.not(K.bridges(b)), R.is_phase(b) && e2, Yes(Bool.not(K.bridges(b)) || (R.is_phase(b) && (am || fin))), M.right(f, l, h),
        +z => D.or_l(Bool.not(K.bridges(b)), R.is_phase(b) && (am || fin), z),
        +z => D.or_r(Bool.not(K.bridges(b)), R.is_phase(b) && (am || fin), M.joined(R.is_phase(b), am || fin, M.left(R.is_phase(b), e2, z), D.or_r(am, fin,
          M.joined(D.same_spot(c, k), R.same_to(to2, eto) && True{}, M.left(D.same_spot(c, k), R.same_to(to2, eto), M.right(R.is_phase(b), e2, z)),
            M.joined(R.same_to(to2, eto), True{}, M.right(D.same_spot(c, k), R.same_to(to2, eto), M.right(R.is_phase(b), e2, z)), {==}))))))
    case W.Slot{+b, +x, +y, +set, Some{+j}} B.Tile{+b2, +x2, +y2, +r, +i2, +to2, +ls}:
      +s0 = {W.Slot{b, x, y, set, Some{j}} : W.Slot}
      +t0 = {B.Tile{b2, x2, y2, r, i2, to2, ls} : B.Tile}
      +f = {V.fits(s0, t0, dx, dy) : Bool}
      +at = {D.same_spot(Game.Link{x2, y2}, Game.Link{Nat.add(dx, x), Nat.add(dy, y)}) : Bool}
      +cd = {Nat.is_eq(V.code(b2), V.code(b)) : Bool}
      +l = {N.link_ok(s0, t0, dx, dy, c, eto) : Bool}
      +k = {Game.Link{x2, y2} : Game.Link}
      +to3 = {Some{BP.move_link(j, dx, dy)} : Maybe<&2, Game.Link>}
      +am = {D.among(ss, k) && R.same_to(to2, to3) : Bool}
      +fin = {D.same_spot(c, k) && (R.same_to(to2, eto) && False{}) : Bool}
      %Equal.sym(B.Block, b2, b, V.block_true(b2, b, M.left(cd, at && V.set_ok(set, i2), M.left(f, l, h)))) : Yes(Bool.not(K.bridges(_)) || (R.is_phase(_) && (am || fin)))
      D.or_do(Bool.not(K.bridges(b)), R.is_phase(b) && R.same_to(to2, to3), Yes(Bool.not(K.bridges(b)) || (R.is_phase(b) && (am || fin))), M.right(f, l, h),
        +z => D.or_l(Bool.not(K.bridges(b)), R.is_phase(b) && (am || fin), z),
        +z => D.or_r(Bool.not(K.bridges(b)), R.is_phase(b) && (am || fin), M.joined(R.is_phase(b), am || fin, M.left(R.is_phase(b), R.same_to(to2, to3), z), D.or_l(am, fin,
          M.joined(D.among(ss, k), R.same_to(to2, to3), (%Equal.sym(Game.Link, k, Game.Link{Nat.add(dx, x), Nat.add(dy, y)}, D.spot_true(k, Game.Link{Nat.add(dx, x), Nat.add(dy, y)}, M.left(at, V.set_ok(set, i2), M.right(cd, at && V.set_ok(set, i2), M.left(f, l, h))))) : Yes(D.among(ss, _))
            M.left(D.among(ss, Game.Link{Nat.add(dx, x), Nat.add(dy, y)}), True{}, i)), M.right(R.is_phase(b), R.same_to(to2, to3), z))))))

def each_roles(plan: +List<W.Slot>, ts: +List<B.Tile>, +dx: Nat, +dy: Nat, +c: Game.Link, +eto: Maybe<&2, Game.Link>, +ss: +List<Game.Link>, +i: Yes(D.all_among(V.starts(plan, dx, dy), ss)), +h: Yes(N.each(plan, ts, dx, dy, c, eto))) -> Yes(R.roles(ss, c, eto, ts, V.tos(plan, dx, dy))):
  match plan ts:
    case Nil{} Nil{}:
      {==}
    case Con{+s, +p} Con{+t, +r}:
      +i2 = {starts_in(s, p, dx, dy, ss, i) : Yes(D.all_among(start_of(s, dx, dy), ss) && D.all_among(V.starts(p, dx, dy), ss))}
      +a = {N.is_slot(s, t, dx, dy, c, eto) : Bool}
      +m = {N.each(p, r, dx, dy, c, eto) : Bool}
      %Equal.sym(+List<Maybe<&2, Game.Link>>, V.tos(s <> p, dx, dy), to_of(s, dx, dy) <> V.tos(p, dx, dy), tos_is(s, p, dx, dy)) : Yes(R.roles(ss, c, eto, t <> r, _))
      M.joined(R.role(ss, c, eto, t, to_of(s, dx, dy)), R.roles(ss, c, eto, r, V.tos(p, dx, dy)),
        role_of(s, t, dx, dy, c, eto, ss, M.left(D.all_among(start_of(s, dx, dy), ss), D.all_among(V.starts(p, dx, dy), ss), i2), M.left(a, m, h)),
        each_roles(p, r, dx, dy, c, eto, ss, M.right(D.all_among(start_of(s, dx, dy), ss), D.all_among(V.starts(p, dx, dy), ss), i2), M.right(a, m, h)))
    case Nil{} Con{t, r}:
      Empty.absurd(Yes(R.roles(ss, c, eto, t <> r, Nil{})), M.clash(h))
    case Con{s, p} Nil{}:
      {==}

# ---- Where the box stands changes nothing about the plan ----

def eq_add(d: Nat, +a: Nat, +b: Nat) -> {Nat.is_eq(Nat.add(d, a), Nat.add(d, b)) == Nat.is_eq(a, b) : Bool}:
  match d:
    case 0n:
      {==}
    case 1n+k:
      eq_add(k, a, b)

def spot_add(+dx: Nat, +dy: Nat, +x: Nat, +y: Nat, +u: Nat, +v: Nat) -> {Nat.is_eq(Nat.add(dx, x), Nat.add(dx, u)) && Nat.is_eq(Nat.add(dy, y), Nat.add(dy, v)) == Nat.is_eq(x, u) && Nat.is_eq(y, v) : Bool}:
  %Equal.sym(Bool, Nat.is_eq(Nat.add(dx, x), Nat.add(dx, u)), Nat.is_eq(x, u), eq_add(dx, x, u)) : {_ && Nat.is_eq(Nat.add(dy, y), Nat.add(dy, v)) == Nat.is_eq(x, u) && Nat.is_eq(y, v) : Bool}
  %Equal.sym(Bool, Nat.is_eq(Nat.add(dy, y), Nat.add(dy, v)), Nat.is_eq(y, v), eq_add(dy, y, v)) : {Nat.is_eq(x, u) && _ == Nat.is_eq(x, u) && Nat.is_eq(y, v) : Bool}
  {==}

def among_add(plan: +List<W.Slot>, +dx: Nat, +dy: Nat, +u: Nat, +v: Nat) -> {D.among(N.corners(plan, dx, dy), Game.Link{Nat.add(dx, u), Nat.add(dy, v)}) == D.among(N.corners(plan, 0n, 0n), Game.Link{u, v}) : Bool}:
  match plan:
    case Nil{}:
      {==}
    case Con{W.Slot{b, +x, +y, set, to}, +p}:
      +end = {(Nat.is_eq(x, u) && Nat.is_eq(y, v)) || D.among(N.corners(p, 0n, 0n), Game.Link{u, v}) : Bool}
      %Equal.sym(Bool, Nat.is_eq(Nat.add(dx, x), Nat.add(dx, u)) && Nat.is_eq(Nat.add(dy, y), Nat.add(dy, v)), Nat.is_eq(x, u) && Nat.is_eq(y, v), spot_add(dx, dy, x, y, u, v)) : {_ || D.among(N.corners(p, dx, dy), Game.Link{Nat.add(dx, u), Nat.add(dy, v)}) == end : Bool}
      %Equal.sym(Bool, D.among(N.corners(p, dx, dy), Game.Link{Nat.add(dx, u), Nat.add(dy, v)}), D.among(N.corners(p, 0n, 0n), Game.Link{u, v}), among_add(p, dx, dy, u, v)) : {(Nat.is_eq(x, u) && Nat.is_eq(y, v)) || _ == end : Bool}
      {==}

def once_add(plan: +List<W.Slot>, +dx: Nat, +dy: Nat) -> {D.once(N.corners(plan, dx, dy)) == D.once(N.corners(plan, 0n, 0n)) : Bool}:
  match plan:
    case Nil{}:
      {==}
    case Con{W.Slot{b, +x, +y, set, to}, +p}:
      +end = {Bool.not(D.among(N.corners(p, 0n, 0n), Game.Link{x, y})) && D.once(N.corners(p, 0n, 0n)) : Bool}
      %Equal.sym(Bool, D.among(N.corners(p, dx, dy), Game.Link{Nat.add(dx, x), Nat.add(dy, y)}), D.among(N.corners(p, 0n, 0n), Game.Link{x, y}), among_add(p, dx, dy, x, y)) : {Bool.not(_) && D.once(N.corners(p, dx, dy)) == end : Bool}
      %Equal.sym(Bool, D.once(N.corners(p, dx, dy)), D.once(N.corners(p, 0n, 0n)), once_add(p, dx, dy)) : {Bool.not(D.among(N.corners(p, 0n, 0n), Game.Link{x, y})) && _ == end : Bool}
      {==}

def out_add(+dx: Nat, +dy: Nat, +x: Nat, +y: Nat, +u: Nat, +v: Nat, +z: Bool) -> {Nat.is_eq(Nat.add(dx, x), Nat.add(dx, u)) && (Nat.is_eq(Nat.add(dy, y), Nat.add(dy, v)) && z) == Nat.is_eq(x, u) && (Nat.is_eq(y, v) && z) : Bool}:
  %Equal.sym(Bool, Nat.is_eq(Nat.add(dx, x), Nat.add(dx, u)), Nat.is_eq(x, u), eq_add(dx, x, u)) : {_ && (Nat.is_eq(Nat.add(dy, y), Nat.add(dy, v)) && z) == Nat.is_eq(x, u) && (Nat.is_eq(y, v) && z) : Bool}
  %Equal.sym(Bool, Nat.is_eq(Nat.add(dy, y), Nat.add(dy, v)), Nat.is_eq(y, v), eq_add(dy, y, v)) : {Nat.is_eq(x, u) && (_ && z) == Nat.is_eq(x, u) && (Nat.is_eq(y, v) && z) : Bool}
  {==}

def has_add(ps: +List<P.Outlet>, +dx: Nat, +dy: Nat, +u: Nat, +v: Nat, +s: Game.Rot) -> {O.has(BP.move_outs(ps, dx, dy), P.Outlet{Nat.add(dx, u), Nat.add(dy, v), s}) == O.has(ps, P.Outlet{u, v, s}) : Bool}:
  match ps:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +r}, +p}:
      +o = {P.Outlet{Nat.add(dx, u), Nat.add(dy, v), s} : P.Outlet}
      +z = {P.same_rot(r, s) : Bool}
      +end = {(Nat.is_eq(x, u) && (Nat.is_eq(y, v) && z)) || O.has(p, P.Outlet{u, v, s}) : Bool}
      %Equal.sym(Bool, Nat.is_eq(Nat.add(dx, x), Nat.add(dx, u)) && (Nat.is_eq(Nat.add(dy, y), Nat.add(dy, v)) && z), Nat.is_eq(x, u) && (Nat.is_eq(y, v) && z), out_add(dx, dy, x, y, u, v, z)) : {_ || O.has(BP.move_outs(p, dx, dy), o) == end : Bool}
      %Equal.sym(Bool, O.has(BP.move_outs(p, dx, dy), o), O.has(p, P.Outlet{u, v, s}), has_add(p, dx, dy, u, v, s)) : {(Nat.is_eq(x, u) && (Nat.is_eq(y, v) && z)) || _ == end : Bool}
      {==}

def outs_add(ps: +List<P.Outlet>, +dx: Nat, +dy: Nat) -> {O.once(BP.move_outs(ps, dx, dy)) == O.once(ps) : Bool}:
  match ps:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +r}, +p}:
      +o = {P.Outlet{Nat.add(dx, x), Nat.add(dy, y), r} : P.Outlet}
      +end = {Bool.not(O.has(p, P.Outlet{x, y, r})) && O.once(p) : Bool}
      %Equal.sym(Bool, O.has(BP.move_outs(p, dx, dy), o), O.has(p, P.Outlet{x, y, r}), has_add(p, dx, dy, x, y, r)) : {Bool.not(_) && O.once(BP.move_outs(p, dx, dy)) == end : Bool}
      %Equal.sym(Bool, O.once(BP.move_outs(p, dx, dy)), O.once(p), outs_add(p, dx, dy)) : {Bool.not(O.has(p, P.Outlet{x, y, r})) && _ == end : Bool}
      {==}

# ---- The law ----

# The print has the plan's blocks: every tile is one of the plan's, no two stand on one place, and none is missing. e: where the end stands, eto: the
# link stored there, which leads to none of the linked phase conveyors.
def Blocks(+plan: +List<W.Slot>, +ts: +List<B.Tile>, +lx: Nat, +ly: Nat, +e: Game.Link, +eto: Maybe<&2, Game.Link>) -> Data:
  Yes((N.all_slots(ts, plan, lx, ly, e, eto) && (D.once(D.corners(ts)) && D.all_among(N.corners(plan, lx, ly), D.corners(ts)))) && R.aims(V.starts(plan, lx, ly), eto))

# The same for the outlets.
def Outs(+outs: +List<P.Outlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat) -> Data:
  Yes(O.once(os) && (O.all_in(os, BP.move_outs(outs, lx, ly)) && O.all_in(BP.move_outs(outs, lx, ly), os)))

# Seen by evaluation for each plan.
def Plain(+plan: +List<W.Slot>, +outs: +List<P.Outlet>) -> Data:
  Yes(V.can(plan) && (D.once(N.corners(plan, 0n, 0n)) && O.once(outs)))

# If it works, its smelters and linked phase conveyors have power.
def Powered(+q: Rate.Request, +n: Nat, +plan: +List<W.Slot>, +a: P.Inlet, +b: P.Inlet, +outs: +List<P.Outlet>, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>) -> Type:
  @+us:+List<B.Tile> -> @+vs:+List<P.Inlet> -> @+r:Yes(X.rearranged(ts, us)) -> L.works(q, V.stood(w, h, us, W.own(O.two(a, b), vs), outs, lx, ly, gr), n) -> Yes(V.bright(plan, K.lights(B.site(V.stood(w, h, us, O.two(a, b), outs, lx, ly, gr)))))

def places_meet(ts: +List<B.Tile>, +plan: +List<W.Slot>, +dx: Nat, +dy: Nat, +c: Game.Link, +eto: Maybe<&2, Game.Link>, +h: Yes(N.all_slots(ts, plan, dx, dy, c, eto))) -> Yes(D.all_among(D.corners(ts), N.corners(plan, dx, dy))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      M.joined(D.among(N.corners(plan, dx, dy), D.corner(t)), D.all_among(D.corners(r), N.corners(plan, dx, dy)), N.some_at(plan, t, dx, dy, c, eto, M.left(N.some_slot(plan, t, dx, dy, c, eto), N.all_slots(r, plan, dx, dy, c, eto), h)),
        places_meet(r, plan, dx, dy, c, eto, M.right(N.some_slot(plan, t, dx, dy, c, eto), N.all_slots(r, plan, dx, dy, c, eto), h)))

law built_fails:
  for +q: Rate.Request
  for +n: Nat
  for +plan: +List<W.Slot>
  for +a: P.Inlet
  for +b: P.Inlet
  for +outs: +List<P.Outlet>
  for +w: Nat
  for +h: Nat
  for +ts: +List<B.Tile>
  for +ins: +List<P.Inlet>
  for +os: +List<P.Outlet>
  for +lx: Nat
  for +ly: Nat
  for +gr: +List<Game.Link>
  for +e: Game.Link
  for +eto: Maybe<&2, Game.Link>
  for +four: Last.Needs_four(q, n)
  for run: W.Runs(plan, O.two(a, b), outs)
  for calm: W.Calm(plan, O.two(a, b), outs)
  for full: V.Full(plan, O.two(a, b))
  for +pl: Plain(plan, outs)
  for +bl: Blocks(plan, ts, lx, ly, e, eto)
  for +i: Yes(O.either(a, b, ins, lx, ly))
  for +o: Outs(outs, os, lx, ly)
  for pw: Powered(q, n, plan, a, b, outs, w, h, ts, lx, ly, gr)
  for x: X.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)
  Empty

def lit_ends(+q: Rate.Request, +n: Nat, +plan: +List<W.Slot>, +a: P.Inlet, +b: P.Inlet, +outs: +List<P.Outlet>, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +us: +List<B.Tile>, +vs: +List<P.Inlet>, +four: Last.Needs_four(q, n), run: W.Runs(plan, O.two(a, b), outs), calm: W.Calm(plan, O.two(a, b), outs), full: V.Full(plan, O.two(a, b)),
    +ok: Yes(V.can(plan)), +g: Yes(N.each(plan, us, lx, ly, e, eto)), +ai: Yes(R.aims(V.starts(plan, lx, ly), eto)), pw: L.works(q, V.stood(w, h, us, W.own(O.two(a, b), vs), outs, lx, ly, gr), n) -> Yes(V.bright(plan, K.lights(B.site(V.stood(w, h, us, O.two(a, b), outs, lx, ly, gr))))),
    lb: Bool, +el: {V.bright(plan, K.lights(B.site(V.stood(w, h, us, O.two(a, b), outs, lx, ly, gr)))) == lb : Bool}, x: L.works(q, V.stood(w, h, us, W.own(O.two(a, b), vs), outs, lx, ly, gr), n)) -> Empty:
  match lb:
    case True{}:
      +ss = {V.starts(plan, lx, ly) : +List<Game.Link>}
      V.planned_fails(q, n, plan, O.two(a, b), outs, w, h, us, vs, lx, ly, gr, e, eto, four, run, calm, full, ok, each_built(plan, us, lx, ly, e, eto, g), (ai, each_roles(plan, us, lx, ly, e, eto, ss, N.among_self(ss), g)), el, x)
    case False{}:
      D.both_ways(V.bright(plan, K.lights(B.site(V.stood(w, h, us, O.two(a, b), outs, lx, ly, gr)))), (%Equal.sym(Bool, V.bright(plan, K.lights(B.site(V.stood(w, h, us, O.two(a, b), outs, lx, ly, gr)))), False{}, el) : Yes(Bool.not(_))
        {==}), pw(x))

def ordered(+q: Rate.Request, +n: Nat, +plan: +List<W.Slot>, +a: P.Inlet, +b: P.Inlet, +outs: +List<P.Outlet>, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n), run: W.Runs(plan, O.two(a, b), outs), calm: W.Calm(plan, O.two(a, b), outs), full: V.Full(plan, O.two(a, b)),
    +ok: Yes(V.can(plan)), +oc: Yes(D.once(N.corners(plan, lx, ly))), +al: Yes(N.all_slots(ts, plan, lx, ly, e, eto)), +ai: Yes(R.aims(V.starts(plan, lx, ly), eto)), +mo: Yes(X.outlets_mixed(os, BP.move_outs(outs, lx, ly))),
    pw: Powered(q, n, plan, a, b, outs, w, h, ts, lx, ly, gr), so: N.Sorted(~X.tile_is, N.corners(plan, lx, ly), ts), si: O.Ins(a, b, ins, lx, ly), x: X.Built(q, B.Design{B.Layout{w, h, ts}, ins, os, gr}, n)) -> Empty:
  (+us, s1) = so
  (+m, +al2) = s1
  (+vs, s2) = si
  (+mi, +ev) = s2
  +mx = {N.mixed_same(ts, us, m) : Yes(X.rearranged(ts, us))}
  +g = {N.each_is(plan, us, lx, ly, e, eto, oc, al2, N.carried(ts, us, mx, plan, lx, ly, e, eto, al)) : Yes(N.each(plan, us, lx, ly, e, eto))}
  lit_ends(q, n, plan, a, b, outs, w, h, ts, lx, ly, gr, e, eto, us, vs, four, run, calm, full, ok, g, ai, pw(us, vs, mx), V.bright(plan, K.lights(B.site(V.stood(w, h, us, O.two(a, b), outs, lx, ly, gr)))), {==},
    (%Equal.sym(+List<P.Inlet>, BP.move_ins(W.own(O.two(a, b), vs), lx, ly), vs, ev) : L.works(q, B.Design{B.Layout{w, h, us}, _, BP.move_outs(outs, lx, ly), gr}, n)
      x(us, mx, vs, mi, BP.move_outs(outs, lx, ly), mo)))

def self_tile(+t: B.Tile) -> Yes(X.tile_is(t, t)):
  X.tile_self(t)

def built_fails(q, n, plan, a, b, outs, w, h, ts, ins, os, lx, ly, gr, e, eto, four, run, calm, full, pl, bl, i, o, pw, x):
  +pc = {N.corners(plan, lx, ly) : +List<Game.Link>}
  +tc = {D.corners(ts) : +List<Game.Link>}
  +mo = {BP.move_outs(outs, lx, ly) : +List<P.Outlet>}
  +al = {N.all_slots(ts, plan, lx, ly, e, eto) : Bool}
  +b2 = {D.once(tc) && D.all_among(pc, tc) : Bool}
  +am = {R.aims(V.starts(plan, lx, ly), eto) : Bool}
  +p2 = {D.once(N.corners(plan, 0n, 0n)) && O.once(outs) : Bool}
  +h1 = {M.left(al && b2, am, bl) : Yes(al && b2)}
  +h2 = {M.left(al, b2, h1) : Yes(al)}
  +h3 = {M.right(al, b2, h1) : Yes(b2)}
  +h4 = {M.right(V.can(plan), p2, pl) : Yes(p2)}
  +h5 = {M.right(O.once(os), O.all_in(os, mo) && O.all_in(mo, os), o) : Yes(O.all_in(os, mo) && O.all_in(mo, os))}
  +oc = {Equal.trans(Bool, D.once(pc), D.once(N.corners(plan, 0n, 0n)), True{}, once_add(plan, lx, ly), M.left(D.once(N.corners(plan, 0n, 0n)), O.once(outs), h4)) : Yes(D.once(pc))}
  +om = {Equal.trans(Bool, O.once(mo), O.once(outs), True{}, outs_add(outs, lx, ly), M.right(D.once(N.corners(plan, 0n, 0n)), O.once(outs), h4)) : Yes(O.once(mo))}
  +me = {M.joined(D.once(pc), D.once(tc) && (D.all_among(tc, pc) && D.all_among(pc, tc)), oc, M.joined(D.once(tc), D.all_among(tc, pc) && D.all_among(pc, tc), M.left(D.once(tc), D.all_among(pc, tc), h3),
    M.joined(D.all_among(tc, pc), D.all_among(pc, tc), places_meet(ts, plan, lx, ly, e, eto, h2), M.right(D.once(tc), D.all_among(pc, tc), h3)))) : N.Meets(pc, ts)}
  ordered(q, n, plan, a, b, outs, w, h, ts, ins, os, lx, ly, gr, e, eto, four, run, calm, full, M.left(V.can(plan), p2, pl), oc, h2, M.right(al && b2, am, bl),
    O.outs_mix(os, mo, M.left(O.once(os), O.all_in(os, mo) && O.all_in(mo, os), o), om, M.left(O.all_in(os, mo), O.all_in(mo, os), h5), M.right(O.all_in(os, mo), O.all_in(mo, os), h5)),
    pw, N.sort(~X.tile_is, ~X.tile_true, ~self_tile, pc, ts, me), O.ins_mix(a, b, ins, lx, ly, i), x)
