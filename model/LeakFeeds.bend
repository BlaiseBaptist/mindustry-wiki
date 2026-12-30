import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Final.bend as F
import ./Game.bend as Game
import ./LeakMouth.bend as Mo
import ./LeakNear.bend as N
import ./LeakPlace.bend as L
import ./LeakSetup.bend as G
import ./LeakVisit.bend as V
import ./Machine.bend as M
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./SharedSize.bend as S
import ./Slope.bend as Sl
import ./Timing.bend as T
import ./Yield.bend as Y

# The inlets feed neither the starved smelter nor the belt outside the outlet, and how many
# smelters have power.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

# ---- The leads one by one ----

def lskip(k: Nat, ls: +List<B.Lead>) -> +List<B.Lead>:
  match k ls:
    case 0n ls:
      ls
    case 1n+j Nil{}:
      Nil{}
    case 1n+j Con{l, r}:
      lskip(j, r)

def nil_lead(-Z: Type, -l: B.Lead, -r: +List<B.Lead>, e: {Nil{} == l <> r : +List<B.Lead>}) -> Z:
  Empty.absurd(Z, C.no_lead(0n, l, Equal.cong(+List<B.Lead>, Maybe<&2, B.Lead>, z => List.get(&2, B.Lead, z, 0n), Nil{}, l <> r, e)))

def lhead(k: Nat, ls: +List<B.Lead>, +l: B.Lead, +r: +List<B.Lead>, +e: {lskip(k, ls) == l <> r : +List<B.Lead>}) -> C.LeadAt(ls, k, l):
  match k ls:
    case 0n ls:
      Equal.cong(+List<B.Lead>, Maybe<&2, B.Lead>, z => List.get(&2, B.Lead, z, 0n), ls, l <> r, e)
    case 1n+j Nil{}:
      nil_lead(C.LeadAt(Nil{}, 1n+j, l), l, r, e)
    case 1n+j Con{h, t}:
      lhead(j, t, l, r, e)

def ltail_of(ls: +List<B.Lead>) -> +List<B.Lead>:
  match ls:
    case Nil{}:
      Nil{}
    case Con{h, t}:
      t

def ltail(k: Nat, ls: +List<B.Lead>, +l: B.Lead, +r: +List<B.Lead>, +e: {lskip(k, ls) == l <> r : +List<B.Lead>}) -> {lskip(1n+k, ls) == r : +List<B.Lead>}:
  match k ls:
    case 0n Nil{}:
      nil_lead({Nil{} == r : +List<B.Lead>}, l, r, e)
    case 0n Con{h, t}:
      Equal.cong(+List<B.Lead>, +List<B.Lead>, ltail_of, h <> t, l <> r, e)
    case 1n+j Nil{}:
      nil_lead({Nil{} == r : +List<B.Lead>}, l, r, e)
    case 1n+j Con{h, t}:
      ltail(j, t, l, r, e)

# ---- One lead ----

def Off(+us: +List<B.Tile>, +p: P.Inlet, +c: Nat, +z: Nat) -> Data:
  Yes(V.away(C.lead_entry(C.lead_in(us, p, c)), z))

def rot_is(l: Game.Link, -b: B.Block, +r: Game.Rot, -to: Maybe<&2, Game.Link>) -> {B.rot_of(B.outside(b, l, r, to)) == r : Game.Rot}:
  match l:
    case Game.Link{x, y}:
      {==}

def to_of(t: B.Tile) -> Maybe<&2, Game.Link>:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      to

def to_is(l: Game.Link, -b: B.Block, -r: Game.Rot, +to: Maybe<&2, Game.Link>) -> {to_of(B.outside(b, l, r, to)) == to : Maybe<&2, Game.Link>}:
  match l:
    case Game.Link{x, y}:
      {==}

def has_link(m: Maybe<&2, Game.Link>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{l}:
      True{}

def not_back(s: Game.Rot, +e: {s == B.back(s) : Game.Rot}) -> Empty:
  match s:
    case Game.East{}:
      M.clash((%e : Yes(P.same_rot(_, Game.East{}))
        {==}))
    case Game.North{}:
      M.clash((%e : Yes(P.same_rot(_, Game.North{}))
        {==}))
    case Game.West{}:
      M.clash((%e : Yes(P.same_rot(_, Game.West{}))
        {==}))
    case Game.South{}:
      M.clash((%e : Yes(P.same_rot(_, Game.South{}))
        {==}))

def late_no(+n: Nat, +c: Nat, +i: Nat, +a: Yes(Nat.is_le(n, c)), +b: Yes(Nat.is_lt(i, n))) -> Yes(Bool.not(Nat.is_eq(c, i))):
  N.not_no(Nat.is_eq(c, i), N.lt_no(i, c, A.lt_le_trans(i, n, c, b, a), Nat.is_eq(c, i), {==}))

# The inlet's own block, where no belt is needed.
def own_spot(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +x: Nat, +y: Nat, -s: Game.Rot, +z: Nat, h: C.Port(B.shift(T), B.bounds(T), x, y, s), f: @a: Nat -> @t: B.Tile -> C.At(B.shift(T), a, t) -> Yes(B.is_port(B.block_of(t))) -> Yes(Bool.not(Nat.is_eq(a, z)))) -> Yes(V.away(B.spot_index(B.find(B.shift(T), 0n, 4n+x, 4n+y)), z)):
  (+a, h1) = h
  (+t, h2) = h1
  (+e, h3) = h2
  (+c, h4) = h3
  (+pt, lk) = h4
  %Equal.sym(Maybe<&2, B.Spot>, B.find(B.shift(T), 0n, 4n+x, 4n+y), Some{B.Spot{Nat.add(a, 0n), t}}, C.found_is(B.shift(T), a, 0n, t, C.port_cell(x, y), e, c, PF.apart_pre(B.shift(T), PF.outer(I, Os, B.shift(T)), C.world_apart(T, I, Os, w)))) : Yes(V.away(B.spot_index(_), z))
  %Equal.sym(Nat, Nat.add(a, 0n), a, A.add_zero(a)) : Yes(Bool.not(Nat.is_eq(_, z)))
  f(a)(t)(e)(pt)

def port_not_i(+T: +List<B.Tile>, +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +a: Nat, +t: B.Tile, +e: C.At(B.shift(T), a, t), +pt: Yes(B.is_port(B.block_of(t)))) -> Yes(Bool.not(Nat.is_eq(a, i))):
  N.not_no(Nat.is_eq(a, i), Pl.refute(Nat.is_eq(a, i), +y => L.port_sm(B.block_of(ti), (%L.same_at(B.shift(T), a, i, t, ti, M.nat_sound(a, i, y), e, ei) : Yes(B.is_port(B.block_of(_)))
    pt), si)))

def early_not(+T: +List<B.Tile>, +o: Nat, +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +a: Nat, +t: B.Tile, +e: C.At(B.shift(T), a, t)) -> Yes(Bool.not(Nat.is_eq(a, o))):
  N.not_no(Nat.is_eq(a, o), N.lt_no2(a, o, A.lt_le_trans(a, B.tlen(B.shift(T)), o, C.at_short(B.shift(T), a, t, e), no), Nat.is_eq(a, o), {==}))

def fit_low(-A: Data, -B: Data, -C: Data, h: M.Both(A, M.Both(B, C))) -> C:
  (a, r) = h
  (b, c) = r
  c

def fit_at(-A: Data, -B: Data, h: M.Both(A, B)) -> A:
  (a, b) = h
  a

def entry_i(en: B.Entry, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +x: Nat, +y: Nat, +s: Game.Rot, +it: M.Item, +q: Rate.Rate, +c: Nat, pt: C.Port(B.shift(T), B.bounds(T), x, y, s), ft: C.Fits(C.ext(en, x, y, s), C.ground(T, I, Os), B.tlen(B.shift(T)), C.low(T, I, Os), c)) ->
    Yes(V.away(C.lead_entry(PF.led_lead(B.led(en, B.find(B.shift(T), 0n, 4n+x, 4n+y), c, 4n+x, 4n+y, s, it, q))), i)):
  match en:
    case B.Direct{}:
      own_spot(T, I, Os, w, x, y, s, i, pt, +a => +t => +e => +p => port_not_i(T, i, ti, ei, si, a, t, e, p))
    case B.Pushed{b}:
      late_no(B.tlen(B.shift(T)), c, i, fit_low(C.At(C.ground(T, I, Os), c, C.in_tile(b, x, y, s)), Yes(Nat.is_lt(c, C.low(T, I, Os))), Yes(Nat.is_le(B.tlen(B.shift(T)), c)), ft), C.at_short(B.shift(T), i, ti, ei))
    case B.Beamed{b}:
      late_no(B.tlen(B.shift(T)), c, i, fit_low(C.At(C.ground(T, I, Os), c, C.far_tile(b, x, y, s)), Yes(Nat.is_lt(c, C.low(T, I, Os))), Yes(Nat.is_le(B.tlen(B.shift(T)), c)), ft), C.at_short(B.shift(T), i, ti, ei))

# A belt that leads in at another port isn't the belt o, which leads out.
def in_not_o(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +X: Nat, +Y: Nat, +S: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +lk: Yes(B.looks_out(B.bounds(T), x, y, s)), +c: Nat, +e: C.At(C.ground(T, I, Os), c, C.in_tile(b, x, y, s)), +y1: Yes(Nat.is_eq(c, o))) -> Empty:
  +q = {L.same_at(C.ground(T, I, Os), c, o, C.in_tile(b, x, y, s), C.out_tile(P.Outlet{X, Y, S}), M.nat_sound(c, o, y1), e, eo) : {C.in_tile(b, x, y, s) == C.out_tile(P.Outlet{X, Y, S}) : B.Tile}}
  +r0 = {Equal.cong(B.Tile, Game.Rot, t => B.rot_of(t), C.in_tile(b, x, y, s), C.out_tile(P.Outlet{X, Y, S}), q) : {B.rot_of(C.in_tile(b, x, y, s)) == B.rot_of(C.out_tile(P.Outlet{X, Y, S})) : Game.Rot}}
  +r1 = {(%rot_is(C.spot_out(x, y, s, C.G1{}), b, B.back(s), None{}) : {_ == B.rot_of(C.out_tile(P.Outlet{X, Y, S})) : Game.Rot}
    r0) : {B.back(s) == B.rot_of(C.out_tile(P.Outlet{X, Y, S})) : Game.Rot}}
  +r2 = {(%rot_is(C.spot_out(X, Y, S, C.G1{}), B.Conveyor{}, S, None{}) : {B.back(s) == _ : Game.Rot}
    r1) : {B.back(s) == S : Game.Rot}}
  +k0 = {Equal.cong(B.Tile, B.Block, t => B.block_of(t), C.in_tile(b, x, y, s), C.out_tile(P.Outlet{X, Y, S}), q) : {B.block_of(C.in_tile(b, x, y, s)) == B.block_of(C.out_tile(P.Outlet{X, Y, S})) : B.Block}}
  +k1 = {(%L.kind_is(C.spot_out(x, y, s, C.G1{}), b, B.back(s), None{}) : {_ == B.block_of(C.out_tile(P.Outlet{X, Y, S})) : B.Block}
    k0) : {b == B.block_of(C.out_tile(P.Outlet{X, Y, S})) : B.Block}}
  +k2 = {(%L.kind_is(C.spot_out(X, Y, S, C.G1{}), B.Conveyor{}, S, None{}) : {b == _ : B.Block}
    k1) : {b == B.Conveyor{} : B.Block}}
  +cc = {(%q : Yes(C.over_link(_, C.spot_out(x, y, s, C.G1{})))
    C.self_over(C.spot_out(x, y, s, C.G1{}), b, B.back(s), None{}, (%Equal.sym(B.Block, b, B.Conveyor{}, k2) : {B.size(_) == 1n : Nat}
      {==}))) : Yes(C.over_link(C.out_tile(P.Outlet{X, Y, S}), C.spot_out(x, y, s, C.G1{})))}
  +ce = {L.one_cell(C.spot_out(X, Y, S, C.G1{}), C.spot_out(x, y, s, C.G1{}), B.Conveyor{}, S, None{}, {==}, cc) : {C.spot_out(X, Y, S, C.G1{}) == C.spot_out(x, y, s, C.G1{}) : Game.Link}}
  +rs = {Sl.same_rot_e(S, s, M.left(P.same_rot(S, s), True{}, C.rim(B.bounds(T), s, C.G1{}, S, x, y, lk, L.back_in(T, k, tk, ek, X, Y, S, ck, C.spot_out(x, y, s, C.G1{}), ce)))) : {S == s : Game.Rot}}
  not_back(s, Equal.trans(Game.Rot, s, S, B.back(s), Equal.sym(Game.Rot, S, s, rs), Equal.sym(Game.Rot, B.back(s), S, r2)))

def far_not_o(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +X: Nat, +Y: Nat, +S: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +b: B.Block, +x: Nat, +y: Nat, +s: Game.Rot, +c: Nat, +e: C.At(C.ground(T, I, Os), c, C.far_tile(b, x, y, s)), +y1: Yes(Nat.is_eq(c, o))) -> Empty:
  +q = {L.same_at(C.ground(T, I, Os), c, o, C.far_tile(b, x, y, s), C.out_tile(P.Outlet{X, Y, S}), M.nat_sound(c, o, y1), e, eo) : {C.far_tile(b, x, y, s) == C.out_tile(P.Outlet{X, Y, S}) : B.Tile}}
  +r0 = {Equal.cong(B.Tile, Maybe<&2, Game.Link>, t => to_of(t), C.far_tile(b, x, y, s), C.out_tile(P.Outlet{X, Y, S}), q) : {to_of(C.far_tile(b, x, y, s)) == to_of(C.out_tile(P.Outlet{X, Y, S})) : Maybe<&2, Game.Link>}}
  +r1 = {(%to_is(C.spot_out(x, y, s, C.G2{}), b, B.back(s), Some{C.port_cell(x, y)}) : {_ == to_of(C.out_tile(P.Outlet{X, Y, S})) : Maybe<&2, Game.Link>}
    r0) : {Some{C.port_cell(x, y)} == to_of(C.out_tile(P.Outlet{X, Y, S})) : Maybe<&2, Game.Link>}}
  +r2 = {(%to_is(C.spot_out(X, Y, S, C.G1{}), B.Conveyor{}, S, None{}) : {Some{C.port_cell(x, y)} == _ : Maybe<&2, Game.Link>}
    r1) : {Some{C.port_cell(x, y)} == None{} : Maybe<&2, Game.Link>}}
  M.clash((%r2 : {has_link(_) == True{} : Bool}
    {==}))

def entry_o(en: B.Entry, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +X: Nat, +Y: Nat, +S: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +x: Nat, +y: Nat, +s: Game.Rot, +it: M.Item, +q: Rate.Rate, +c: Nat, pt: C.Port(B.shift(T), B.bounds(T), x, y, s), +lk: Yes(B.looks_out(B.bounds(T), x, y, s)), ft: C.Fits(C.ext(en, x, y, s), C.ground(T, I, Os), B.tlen(B.shift(T)), C.low(T, I, Os), c)) ->
    Yes(V.away(C.lead_entry(PF.led_lead(B.led(en, B.find(B.shift(T), 0n, 4n+x, 4n+y), c, 4n+x, 4n+y, s, it, q))), o)):
  match en:
    case B.Direct{}:
      own_spot(T, I, Os, w, x, y, s, o, pt, +a => +t => +e => +p => early_not(T, o, no, a, t, e))
    case B.Pushed{+b}:
      +e = {fit_at(C.At(C.ground(T, I, Os), c, C.in_tile(b, x, y, s)), M.Both(Yes(Nat.is_lt(c, C.low(T, I, Os))), Yes(Nat.is_le(B.tlen(B.shift(T)), c))), ft) : C.At(C.ground(T, I, Os), c, C.in_tile(b, x, y, s))}
      N.not_no(Nat.is_eq(c, o), Pl.refute(Nat.is_eq(c, o), +y1 => in_not_o(T, I, Os, w, k, tk, ek, X, Y, S, ck, o, eo, no, b, x, y, s, lk, c, e, y1)))
    case B.Beamed{+b}:
      +e = {fit_at(C.At(C.ground(T, I, Os), c, C.far_tile(b, x, y, s)), M.Both(Yes(Nat.is_lt(c, C.low(T, I, Os))), Yes(Nat.is_le(B.tlen(B.shift(T)), c))), ft) : C.At(C.ground(T, I, Os), c, C.far_tile(b, x, y, s))}
      N.not_no(Nat.is_eq(c, o), Pl.refute(Nat.is_eq(c, o), +y1 => far_not_o(T, I, Os, w, k, tk, ek, X, Y, S, ck, o, eo, no, b, x, y, s, c, e, y1)))

def fed_in(p: P.Inlet, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +x: Nat, +c: Nat, +l: B.Lead, +e: {l == C.lead_in(B.shift(T), p, c) : B.Lead}, +h: Yes(V.away(C.lead_entry(C.lead_in(B.shift(T), p, c)), x))) -> Yes(V.away(C.lead_entry(l), x)):
  %Equal.sym(B.Lead, l, C.lead_in(B.shift(T), p, c), e) : Yes(V.away(C.lead_entry(_), x))
  h

def inlet_i(p: P.Inlet, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +n: Nat, +c: Nat, +e: C.InAt(I, n, p), ft: C.Fits(C.ext_in(B.shift(T), p), C.ground(T, I, Os), B.tlen(B.shift(T)), C.low(T, I, Os), c)) -> Yes(V.away(C.lead_entry(C.lead_in(B.shift(T), p, c)), i)):
  match p:
    case P.Inlet{+x, +y, +s, +it, +q}:
      entry_i(B.entry_kind(B.find(B.shift(T), 0n, 4n+x, 4n+y), s, q), T, I, Os, w, i, ti, ei, si, x, y, s, it, q, c, L.in_look(T, I, Os, w, n, P.Inlet{x, y, s, it, q}, e), ft)

def inlet_o(p: P.Inlet, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +X: Nat, +Y: Nat, +S: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +n: Nat, +c: Nat, +e: C.InAt(I, n, p), ft: C.Fits(C.ext_in(B.shift(T), p), C.ground(T, I, Os), B.tlen(B.shift(T)), C.low(T, I, Os), c)) -> Yes(V.away(C.lead_entry(C.lead_in(B.shift(T), p, c)), o)):
  match p:
    case P.Inlet{+x, +y, +s, +it, +q}:
      entry_o(B.entry_kind(B.find(B.shift(T), 0n, 4n+x, 4n+y), s, q), T, I, Os, w, k, tk, ek, X, Y, S, ck, o, eo, no, x, y, s, it, q, c, L.in_look(T, I, Os, w, n, P.Inlet{x, y, s, it, q}, e), L.looks_of(T, x, y, s, L.in_look(T, I, Os, w, n, P.Inlet{x, y, s, it, q}, e)), ft)

def lead_i(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +l: B.Lead, h: C.Fed(T, I, Os, l)) -> Yes(V.away(C.lead_entry(l), i)):
  (+n, h1) = h
  (+p, h2) = h1
  (+c, h3) = h2
  (+e, h4) = h3
  (+el, ft) = h4
  fed_in(p, T, I, Os, w, i, c, l, el, inlet_i(p, T, I, Os, w, i, ti, ei, si, n, c, e, ft))

def lead_o(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +X: Nat, +Y: Nat, +S: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +l: B.Lead, h: C.Fed(T, I, Os, l)) -> Yes(V.away(C.lead_entry(l), o)):
  (+n, h1) = h
  (+p, h2) = h1
  (+c, h3) = h2
  (+e, h4) = h3
  (+el, ft) = h4
  fed_in(p, T, I, Os, w, o, c, l, el, inlet_o(p, T, I, Os, w, k, tk, ek, X, Y, S, ck, o, eo, no, n, c, e, ft))

def feed_one(l: B.Lead, +k: Nat, +r: +List<B.Lead>, +x: Nat, a: Yes(V.away(C.lead_entry(l), x)), b: Yes(G.unfed(B.feeds_of(r, 1n+k), x))) -> Yes(G.unfed(B.feeds_of(l <> r, k), x)):
  match l:
    case B.Lead{it, +en, at, dir, rate}:
      Pl.and_i(V.away(en, x), G.unfed(B.feeds_of(r, 1n+k), x), a, b)

def unfed_i(ls: +List<B.Lead>, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti)), +j: Nat, +k: Nat, +e: {lskip(j, C.back_leads(T, I)) == ls : +List<B.Lead>}) -> Yes(G.unfed(B.feeds_of(ls, k), i)):
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +r}:
      feed_one(l, k, r, i, lead_i(T, I, Os, w, i, ti, ei, si, l, C.lead_fed(T, I, Os, j, l, lhead(j, C.back_leads(T, I), l, r, e))), unfed_i(r, T, I, Os, w, i, ti, ei, si, 1n+j, 1n+k, ltail(j, C.back_leads(T, I), l, r, e)))

def unfed_o(ls: +List<B.Lead>, +T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +w: C.World(T, I, Os), +k: Nat, +tk: B.Tile, +ek: C.At(B.shift(T), k, tk), +X: Nat, +Y: Nat, +S: Game.Rot, +ck: Yes(C.over_link(tk, C.port_cell(X, Y))), +o: Nat, +eo: C.At(C.ground(T, I, Os), o, C.out_tile(P.Outlet{X, Y, S})), +no: Yes(Nat.is_le(B.tlen(B.shift(T)), o)), +j: Nat, +m: Nat, +e: {lskip(j, C.back_leads(T, I)) == ls : +List<B.Lead>}) -> Yes(G.unfed(B.feeds_of(ls, m), o)):
  match ls:
    case Nil{}:
      {==}
    case Con{+l, +r}:
      feed_one(l, m, r, o, lead_o(T, I, Os, w, k, tk, ek, X, Y, S, ck, o, eo, no, l, C.lead_fed(T, I, Os, j, l, lhead(j, C.back_leads(T, I), l, r, e))), unfed_o(r, T, I, Os, w, k, tk, ek, X, Y, S, ck, o, eo, no, 1n+j, 1n+m, ltail(j, C.back_leads(T, I), l, r, e)))

# ---- Power ----

def lit_one(a: Bool, b: Bool) -> Yes(Nat.is_le(PF.bit(Bool.and(a, b)), PF.bit(b))):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def lights_low(ts: +List<B.Tile>, +k: Nat, +on: +List<Bool>) -> Yes(Nat.is_le(PF.lights(ts, k, on), PF.smelter_count(ts))):
  match ts:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      A.add_le_add(PF.bit(Bool.and(B.bool_at(on, k), PF.sm(t))), PF.bit(PF.sm(t)), PF.lights(r, 1n+k, on), PF.smelter_count(r), lit_one(B.bool_at(on, k), PF.sm(t)), lights_low(r, 1n+k, on))

def lights_plus(us: +List<B.Tile>, +ou: +List<B.Tile>, +k: Nat, +on: +List<Bool>, +a: Yes(PF.light(ou))) -> {PF.lights(PF.plus(us, ou), k, on) == PF.lights(us, k, on) : Nat}:
  match us:
    case Nil{}:
      PF.lights_dark(ou, k, on, a)
    case Con{+t, +r}:
      Equal.cong(Nat, Nat, z => Nat.add(PF.bit(Bool.and(B.bool_at(on, k), PF.sm(t))), z), PF.lights(PF.plus(r, ou), 1n+k, on), PF.lights(r, 1n+k, on), lights_plus(r, ou, 1n+k, on, a))

def pred_up(n: Nat, +h: Yes(Nat.is_lt(0n, n))) -> {1n+A.pred(n) == n : Nat}:
  match n:
    case 0n:
      Empty.absurd({1n == 0n : Nat}, M.clash(h))
    case 1n+m:
      {==}

def some_sm(us: +List<B.Tile>, m: Nat, +t: B.Tile, +e: C.At(us, m, t), +s: Yes(PF.sm(t))) -> Yes(Nat.is_lt(0n, PF.smelter_count(us))):
  match us m:
    case Nil{} m:
      Empty.absurd(Yes(False{}), C.no_some(t, C.get_nil(m, t, e)))
    case Con{+u, +r} 0n:
      %Equal.sym(Bool, PF.sm(u), True{}, (%Equal.sym(B.Tile, u, t, C.some_eq(u, t, e)) : Yes(PF.sm(_))
        s)) : Yes(Nat.is_lt(0n, Nat.add(PF.bit(_), PF.smelter_count(r))))
      {==}
    case Con{+u, +r} 1n+j:
      A.lt_le_trans(0n, PF.smelter_count(r), Nat.add(PF.bit(PF.sm(u)), PF.smelter_count(r)), some_sm(r, j, t, e, s), A.le_add_l(PF.bit(PF.sm(u)), PF.smelter_count(r)))

def later(+b: Nat, +n: Nat, +a: Nat, +c: Nat, +x: Nat, +cb: Yes(Nat.is_le(c, b)), +h: Yes(Nat.is_lt(0n, n)), +y: Yes(Nat.is_le(x, Nat.add(A.pred(n), a)))) -> Yes(Nat.is_le(Nat.add(c, x), Nat.add(A.pred(Nat.add(b, n)), a))):
  %pred_up(n, h) : Yes(Nat.is_le(Nat.add(c, x), Nat.add(A.pred(Nat.add(b, _)), a)))
  %Equal.sym(Nat, Nat.add(b, 1n+A.pred(n)), 1n+Nat.add(b, A.pred(n)), A.add_succ(b, A.pred(n))) : Yes(Nat.is_le(Nat.add(c, x), Nat.add(A.pred(_), a)))
  %Equal.sym(Nat, Nat.add(Nat.add(b, A.pred(n)), a), Nat.add(b, Nat.add(A.pred(n), a)), A.add_assoc(b, A.pred(n), a)) : Yes(Nat.is_le(Nat.add(c, x), _))
  A.add_le_add(c, b, x, Nat.add(A.pred(n), a), cb, y)

def head_lit(o: Bool, s: Bool, +x: Nat, +n: Nat, +y: Yes(s), +h: Yes(Nat.is_le(x, n))) -> Yes(Nat.is_le(Nat.add(PF.bit(Bool.and(o, s)), x), Nat.add(A.pred(Nat.add(PF.bit(s), n)), PF.bit(o)))):
  match o s:
    case True{} True{}:
      %A.add_comm(1n, n) : Yes(Nat.is_le(1n+x, _))
      h
    case False{} True{}:
      %Equal.sym(Nat, Nat.add(n, 0n), n, A.add_zero(n)) : Yes(Nat.is_le(x, _))
      h
    case True{} False{}:
      Empty.absurd(Yes(Nat.is_le(x, Nat.add(A.pred(n), 1n))), M.clash(y))
    case False{} False{}:
      Empty.absurd(Yes(Nat.is_le(x, Nat.add(A.pred(n), 0n))), M.clash(y))

# With i among them, all but i give at most the others.
def lights_i(us: +List<B.Tile>, m: Nat, +k: Nat, +t: B.Tile, +on: +List<Bool>, +e: C.At(us, m, t), +s: Yes(PF.sm(t))) -> Yes(Nat.is_le(PF.lights(us, k, on), Nat.add(A.pred(PF.smelter_count(us)), PF.bit(B.bool_at(on, Nat.add(m, k)))))):
  match us m:
    case Nil{} +m:
      A.zero_le(PF.bit(B.bool_at(on, Nat.add(m, k))))
    case Con{+u, +r} 0n:
      head_lit(B.bool_at(on, k), PF.sm(u), PF.lights(r, 1n+k, on), PF.smelter_count(r), (%Equal.sym(B.Tile, u, t, C.some_eq(u, t, e)) : Yes(PF.sm(_))
        s), lights_low(r, 1n+k, on))
    case Con{+u, +r} 1n++j:
      later(PF.bit(PF.sm(u)), PF.smelter_count(r), PF.bit(B.bool_at(on, 1n+Nat.add(j, k))), PF.bit(Bool.and(B.bool_at(on, k), PF.sm(u))), PF.lights(r, 1n+k, on), lit_one(B.bool_at(on, k), PF.sm(u)), some_sm(r, j, t, e, s),
        (%A.add_succ(j, k) : Yes(Nat.is_le(PF.lights(r, 1n+k, on), Nat.add(A.pred(PF.smelter_count(r)), PF.bit(B.bool_at(on, _)))))
          lights_i(r, j, {1n+k : Nat}, t, on, e, s)))

def bits(b: Bool) -> {PF.bit(b) == M.ones(b) : Nat}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def oven_raw(t: B.Tile, +ts: +List<B.Tile>, +on: +List<Bool>, +k: Nat, +s: Yes(PF.sm(t))) -> {PF.bit(B.bool_at(on, k)) == Y.oven_on(Some{C.raw_part(ts, on, k, t)}) : Nat}:
  match t:
    case B.Tile{b, x, y, r, it, to, ls}:
      match b:
        case B.Smelter{}:
          bits(B.bool_at(on, k))
        case B.Node{}:
          Empty.absurd({PF.bit(B.bool_at(on, k)) == Y.oven_on(Some{C.raw_part(ts, on, k, B.Tile{B.Node{}, x, y, r, it, to, ls})}) : Nat}, M.clash(s))
        case B.Conveyor{}:
          Empty.absurd({PF.bit(B.bool_at(on, k)) == Y.oven_on(Some{C.raw_part(ts, on, k, B.Tile{B.Conveyor{}, x, y, r, it, to, ls})}) : Nat}, M.clash(s))
        case B.Titanium{}:
          Empty.absurd({PF.bit(B.bool_at(on, k)) == Y.oven_on(Some{C.raw_part(ts, on, k, B.Tile{B.Titanium{}, x, y, r, it, to, ls})}) : Nat}, M.clash(s))
        case B.Armored{}:
          Empty.absurd({PF.bit(B.bool_at(on, k)) == Y.oven_on(Some{C.raw_part(ts, on, k, B.Tile{B.Armored{}, x, y, r, it, to, ls})}) : Nat}, M.clash(s))
        case B.Plastanium{}:
          Empty.absurd({PF.bit(B.bool_at(on, k)) == Y.oven_on(Some{C.raw_part(ts, on, k, B.Tile{B.Plastanium{}, x, y, r, it, to, ls})}) : Nat}, M.clash(s))
        case B.Junction{}:
          Empty.absurd({PF.bit(B.bool_at(on, k)) == Y.oven_on(Some{C.raw_part(ts, on, k, B.Tile{B.Junction{}, x, y, r, it, to, ls})}) : Nat}, M.clash(s))
        case B.Bridge{}:
          Empty.absurd({PF.bit(B.bool_at(on, k)) == Y.oven_on(Some{C.raw_part(ts, on, k, B.Tile{B.Bridge{}, x, y, r, it, to, ls})}) : Nat}, M.clash(s))
        case B.Phase{}:
          Empty.absurd({PF.bit(B.bool_at(on, k)) == Y.oven_on(Some{C.raw_part(ts, on, k, B.Tile{B.Phase{}, x, y, r, it, to, ls})}) : Nat}, M.clash(s))
        case B.Sorter{}:
          Empty.absurd({PF.bit(B.bool_at(on, k)) == Y.oven_on(Some{C.raw_part(ts, on, k, B.Tile{B.Sorter{}, x, y, r, it, to, ls})}) : Nat}, M.clash(s))
        case B.Inverted{}:
          Empty.absurd({PF.bit(B.bool_at(on, k)) == Y.oven_on(Some{C.raw_part(ts, on, k, B.Tile{B.Inverted{}, x, y, r, it, to, ls})}) : Nat}, M.clash(s))
        case B.Router{}:
          Empty.absurd({PF.bit(B.bool_at(on, k)) == Y.oven_on(Some{C.raw_part(ts, on, k, B.Tile{B.Router{}, x, y, r, it, to, ls})}) : Nat}, M.clash(s))
        case B.Distributor{}:
          Empty.absurd({PF.bit(B.bool_at(on, k)) == Y.oven_on(Some{C.raw_part(ts, on, k, B.Tile{B.Distributor{}, x, y, r, it, to, ls})}) : Nat}, M.clash(s))
        case B.Overflow{}:
          Empty.absurd({PF.bit(B.bool_at(on, k)) == Y.oven_on(Some{C.raw_part(ts, on, k, B.Tile{B.Overflow{}, x, y, r, it, to, ls})}) : Nat}, M.clash(s))
        case B.Underflow{}:
          Empty.absurd({PF.bit(B.bool_at(on, k)) == Y.oven_on(Some{C.raw_part(ts, on, k, B.Tile{B.Underflow{}, x, y, r, it, to, ls})}) : Nat}, M.clash(s))
        case B.Unloader{}:
          Empty.absurd({PF.bit(B.bool_at(on, k)) == Y.oven_on(Some{C.raw_part(ts, on, k, B.Tile{B.Unloader{}, x, y, r, it, to, ls})}) : Nat}, M.clash(s))
        case B.Driver{}:
          Empty.absurd({PF.bit(B.bool_at(on, k)) == Y.oven_on(Some{C.raw_part(ts, on, k, B.Tile{B.Driver{}, x, y, r, it, to, ls})}) : Nat}, M.clash(s))
        case B.Void{}:
          Empty.absurd({PF.bit(B.bool_at(on, k)) == Y.oven_on(Some{C.raw_part(ts, on, k, B.Tile{B.Void{}, x, y, r, it, to, ls})}) : Nat}, M.clash(s))

def no_stack_sm(b: B.Block, +s: Yes(PF.smelts(b))) -> No(B.stack_block(b)):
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
      Empty.absurd(No(True{}), M.clash(s))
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

def spare(+T: +List<B.Tile>, +I: +List<P.Inlet>, +Os: +List<P.Outlet>, +on: +List<Bool>, +i: Nat, +ti: B.Tile, +ei: C.At(B.shift(T), i, ti), +si: Yes(PF.sm(ti))) -> T.Le(Y.ovens(C.site_parts(C.ground(T, I, Os), on)), Nat.add(A.pred(B.smelters(T)), Y.oven_on(List.get(&2, B.Part, C.site_parts(C.ground(T, I, Os), on), i)))):
  +P = {C.site_parts(C.ground(T, I, Os), on) : +List<B.Part>}
  +us = {B.shift(T) : +List<B.Tile>}
  +ou = {PF.outer(I, Os, us) : +List<B.Tile>}
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, P, i), Some{C.raw_part(C.ground(T, I, Os), on, i, ti)}, Mo.part_raw(C.ground(T, I, Os), on, i, ti, C.in_site(T, I, Os, i, ti, ei), no_stack_sm(B.block_of(ti), si))) : Yes(Nat.is_le(Y.ovens(P), Nat.add(A.pred(B.smelters(T)), Y.oven_on(_))))
  %oven_raw(ti, C.ground(T, I, Os), on, i, si) : Yes(Nat.is_le(Y.ovens(P), Nat.add(A.pred(B.smelters(T)), _)))
  %Equal.sym(Nat, B.smelters(T), PF.smelter_count(T), PF.smelters_are(T)) : Yes(Nat.is_le(Y.ovens(P), Nat.add(A.pred(_), PF.bit(B.bool_at(on, i)))))
  %S.count_shift(T) : Yes(Nat.is_le(Y.ovens(P), Nat.add(A.pred(_), PF.bit(B.bool_at(on, i)))))
  %Equal.sym(Nat, Y.ovens(P), Y.lit_ovens(P), Y.lit_same(P)) : Yes(Nat.is_le(_, Nat.add(A.pred(PF.smelter_count(us)), PF.bit(B.bool_at(on, i)))))
  %F.lit_same(P) : Yes(Nat.is_le(_, Nat.add(A.pred(PF.smelter_count(us)), PF.bit(B.bool_at(on, i)))))
  %PF.lit_is(P) : Yes(Nat.is_le(_, Nat.add(A.pred(PF.smelter_count(us)), PF.bit(B.bool_at(on, i)))))
  A.le_trans(PF.ovens(P), PF.lights(us, 0n, on), Nat.add(A.pred(PF.smelter_count(us)), PF.bit(B.bool_at(on, i))),
    (%lights_plus(us, ou, 0n, on, PF.outer_light(I, Os, us)) : Yes(Nat.is_le(PF.ovens(P), _))
      %PF.ovens_parts(C.ground(T, I, Os), 0n, C.ground(T, I, Os), M.Nominal{}, on, Nil{}) : Yes(Nat.is_le(PF.ovens(P), _))
      PF.ovens_trays(B.has_tray(C.ground(T, I, Os)), B.parts(C.ground(T, I, Os), 0n, C.ground(T, I, Os), M.Nominal{}, on, Nil{}), C.ground(T, I, Os), Nil{})),
    (%A.add_zero(i) : Yes(Nat.is_le(PF.lights(us, 0n, on), Nat.add(A.pred(PF.smelter_count(us)), PF.bit(B.bool_at(on, _)))))
      lights_i(us, i, 0n, ti, on, ei, si)))
