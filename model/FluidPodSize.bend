import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./FluidPodFirst.bend as C
import ./FluidRoom.bend as X
import ./FluidSize.bend as Fz
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenLiquids.bend as W
import ./GenWet.bend as Wet
import ./KilnSize.bend as Z
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Timing.bend as T

# No print that makes coal from oil or spores from water has fewer than 8 tiles, in
# any number of copies: a maker of 2x2, a power node of its own, a block where the
# items leave and a pipe where the liquid comes in, in a box of at least 2 by 2.
# Written by explore/fluids/proof/pre.py from podsize.src.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def fine_of(z: C.Goal, k: G.Maker, h: Yes(L.one_of(G.makers_of(C.recipe(z)), k))) -> Fz.Fine(k, 2n):
  match z k:
    case C.Coal{} G.Maker{a0, +a1, a2, +a3, a4, a5, a6, a7, a8, a9, a10, a11}:
      Fz.pick_fine(Nat.is_eq(a0, 16n), Nat.is_eq(a1, 2n), Nat.is_eq(a2, 90n), a3, Nat.is_eq(a4, 30n) && (U32.is_eq(a5, 17895698) && (U32.is_eq(a6, 536870912) && (Nat.is_eq(a7, 10n) && (Nat.is_eq(a8, 3n) && (L.same_nats(a9, [0n]) && (Nat.is_eq(a10, 0n) && Nat.is_eq(a11, 1n))))))), h)
    case C.Spores{} G.Maker{a0, +a1, a2, +a3, a4, a5, a6, a7, a8, a9, a10, a11}:
      Fz.pick_fine(Nat.is_eq(a0, 18n), Nat.is_eq(a1, 2n), Nat.is_eq(a2, 60n), a3, Nat.is_eq(a4, 100n) && (U32.is_eq(a5, 5368709) && (U32.is_eq(a6, 536870912) && (Nat.is_eq(a7, 10n) && (Nat.is_eq(a8, 3n) && (L.same_nats(a9, [0n]) && (Nat.is_eq(a10, 0n) && Nat.is_eq(a11, 1n))))))), h)

def sides(ts: +List<G.Tile>, +z: C.Goal, +kn: Yes(L.all_known(ts, C.recipe(z)))) -> Yes(X.all_sided(ts, 2n)):
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{G.Factory{+k}, +x, +y, +rot, +item, +to, +links}, +r}:
      Z.both(Nat.is_eq(G.maker_size(k), 2n), X.all_sided(r, 2n), M.fst(Yes(Nat.is_eq(G.maker_size(k), 2n)), Yes(G.power_of(k)), fine_of(z, k, Z.left(L.one_of(G.makers_of(C.recipe(z)), k), L.set_ok(item, C.recipe(z)), Z.left(L.one_of(G.makers_of(C.recipe(z)), k) && L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn)))), sides(r, z, Z.right(L.one_of(G.makers_of(C.recipe(z)), k) && L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn)))
    case Con{G.Tile{G.Node{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn))
    case Con{G.Tile{G.Large{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn))
    case Con{G.Tile{G.Conveyor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn))
    case Con{G.Tile{G.Titanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn))
    case Con{G.Tile{G.Armored{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn))
    case Con{G.Tile{G.Plastanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn))
    case Con{G.Tile{G.Junction{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn))
    case Con{G.Tile{G.Bridge{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn))
    case Con{G.Tile{G.Phase{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn))
    case Con{G.Tile{G.Sorter{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn))
    case Con{G.Tile{G.Inverted{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn))
    case Con{G.Tile{G.Router{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn))
    case Con{G.Tile{G.Distributor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn))
    case Con{G.Tile{G.Overflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn))
    case Con{G.Tile{G.Underflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn))
    case Con{G.Tile{G.Unloader{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn))
    case Con{G.Tile{G.Driver{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn))
    case Con{G.Tile{G.Void{}, +x, +y, +rot, +item, +to, +links}, +r}:
      sides(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn))

def powers(ts: +List<G.Tile>, +z: C.Goal, +kn: Yes(L.all_known(ts, C.recipe(z))), +some: Yes(Nat.is_lt(0n, L.makers(ts)))) -> M.Both(T.Le(1n, X.held(0n, ts)), Yes(L.needs_power(ts))):
  match ts:
    case Nil{}:
      Empty.absurd(M.Both(T.Le(1n, 0n), Yes(False{})), M.clash(some))
    case Con{G.Tile{G.Factory{+k}, +x, +y, +rot, +item, +to, +links}, +r}:
      (A.zero_le(X.held(0n, r)), Z.or_a(G.power_of(k), L.needs_power(r), M.snd(Yes(Nat.is_eq(G.maker_size(k), 2n)), Yes(G.power_of(k)), fine_of(z, k, Z.left(L.one_of(G.makers_of(C.recipe(z)), k), L.set_ok(item, C.recipe(z)), Z.left(L.one_of(G.makers_of(C.recipe(z)), k) && L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn))))))
    case Con{G.Tile{G.Node{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Node{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some))))
    case Con{G.Tile{G.Large{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Large{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some))))
    case Con{G.Tile{G.Conveyor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Conveyor{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some))))
    case Con{G.Tile{G.Titanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Titanium{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some))))
    case Con{G.Tile{G.Armored{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Armored{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some))))
    case Con{G.Tile{G.Plastanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Plastanium{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some))))
    case Con{G.Tile{G.Junction{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Junction{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some))))
    case Con{G.Tile{G.Bridge{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Bridge{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some))))
    case Con{G.Tile{G.Phase{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Phase{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some))))
    case Con{G.Tile{G.Sorter{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Sorter{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some))))
    case Con{G.Tile{G.Inverted{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Inverted{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some))))
    case Con{G.Tile{G.Router{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Router{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some))))
    case Con{G.Tile{G.Distributor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Distributor{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some))))
    case Con{G.Tile{G.Overflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Overflow{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some))))
    case Con{G.Tile{G.Underflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Underflow{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some))))
    case Con{G.Tile{G.Unloader{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Unloader{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some))))
    case Con{G.Tile{G.Driver{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Driver{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some))))
    case Con{G.Tile{G.Void{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (M.fst(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some)), Z.or_in(G.uses_power(G.Void{}), L.needs_power(r), M.snd(T.Le(1n, X.held(0n, r)), Yes(L.needs_power(r)), powers(r, z, Z.right(L.set_ok(item, C.recipe(z)), L.all_known(r, C.recipe(z)), kn), some))))

# ---- The port and the pipe ----

def leaves(outs: +List<P.Outlet>, +ts: +List<G.Tile>, +b: B.Bounds, +some: Yes(B.some_outlet(outs)), +h: Yes(L.outlets_ok(outs, ts, b))) -> T.Le(1n, X.held(2n, ts)):
  match outs:
    case Nil{}:
      Empty.absurd(T.Le(1n, X.held(2n, ts)), M.clash(some))
    case Con{P.Outlet{+x, +y, +dir}, +r}:
      +z = {Z.out_port(G.find(ts, 0n, x, y), b, x, y, dir, Z.left(L.outlet_at(G.find(ts, 0n, x, y), b, x, y, dir), L.outlets_ok(r, ts, b), h)) : Z.Both(Yes(Z.spot_isa(2n, G.find(ts, 0n, x, y))), Yes(B.looks_out(b, x, y, dir)))}
      X.there(ts, 2n, x, y, Z.found(2n, ts, 0n, x, y, M.fst(Yes(Z.spot_isa(2n, G.find(ts, 0n, x, y))), Yes(B.looks_out(b, x, y, dir)), z)))

def unfed(s: W.Source, +names: +List<Nat>, +more: Bool, +ts: +List<G.Tile>, +b: B.Bounds, h: Yes((W.source_ok(s, Nil{}, b) && W.served(W.jets(Nil{}, s), names, ts, Nil{})) && more)) -> Empty:
  match s:
    case W.Source{+x, +y, +from, +rate}:
      M.clash(h)

def piped(ps: +List<W.Pipes>, z: C.Goal, ss: +List<W.Source>, +ts: +List<G.Tile>, +b: B.Bounds, h: Yes(W.drinks_ok(C.drinks(z), ss, ps, ts, b))) -> Yes(Nat.is_lt(0n, List.length(&2, W.Pipes, ps))):
  match ps z ss:
    case Con{p, r} z ss:
      {==}
    case Nil{} C.Coal{} Nil{}:
      Empty.absurd(Yes(False{}), M.clash(h))
    case Nil{} C.Spores{} Nil{}:
      Empty.absurd(Yes(False{}), M.clash(h))
    case Nil{} C.Coal{} Con{+s, +r}:
      Empty.absurd(Yes(False{}), unfed(s, [16n], W.drinks_ok(Nil{}, r, Nil{}, ts, b), ts, b, h))
    case Nil{} C.Spores{} Con{+s, +r}:
      Empty.absurd(Yes(False{}), unfed(s, [18n], W.drinks_ok(Nil{}, r, Nil{}, ts, b), ts, b, h))

# ---- The tiles ----

def print_least(+z: C.Goal, +w: Rate.Rate, +bs: +List<Rate.Rate>, +wide: Nat, +high: Nat, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +ps: +List<W.Pipes>, +ss: +List<W.Source>,
  +laid: Yes(W.laid(C.drinks(z), W.Wet{G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, ps, ss})), +h: Yes(L.legal(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, L.Request{C.recipe(z), w, bs}))) -> T.Le(8n, F.area_of(W.around_all(ps, L.bounds(ts)))):
  +rec = {C.recipe(z) : G.Recipe}
  +q = {L.Request{C.recipe(z), w, bs} : L.Request}
  +b = {L.bounds(ts) : B.Bounds}
  +sup = {L.supplied_ok(G.kinds_of(rec), 0n, ins, q) : Bool}
  +front = {Z.left(L.all_known(ts, rec) && G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), L.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q) && sup, h) : Yes(L.all_known(ts, rec) && G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}))}
  +rest = {Z.right(L.all_known(ts, rec) && G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), L.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q) && sup, h) : Yes(L.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q) && sup)}
  +kn = {Z.left(L.all_known(ts, rec), G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), front) : Yes(L.all_known(ts, rec))}
  +G5 = {P.distinct(grid) && L.all_nodes(grid, ts) : Bool}
  +G4 = {(B.some_link(grid) || Bool.not(L.needs_power(ts))) && G5 : Bool}
  +G3 = {L.outlets_ok(outs, ts, b) && G4 : Bool}
  +G2 = {L.inlets_ok(ins, rec, ts, b) && G3 : Bool}
  +G1 = {B.some_outlet(outs) && G2 : Bool}
  +G0 = {Nat.is_lt(0n, L.makers(ts)) && G1 : Bool}
  +p0 = {Z.right(B.box_ok(b), G0, Z.left(L.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q), sup, rest)) : Yes(G0)}
  +p1 = {Z.right(Nat.is_lt(0n, L.makers(ts)), G1, p0) : Yes(G1)}
  +p2 = {Z.right(B.some_outlet(outs), G2, p1) : Yes(G2)}
  +p3 = {Z.right(L.inlets_ok(ins, rec, ts, b), G3, p2) : Yes(G3)}
  +p4 = {Z.right(L.outlets_ok(outs, ts, b), G4, p3) : Yes(G4)}
  +p5 = {Z.right(B.some_link(grid) || Bool.not(L.needs_power(ts)), G5, p4) : Yes(G5)}
  +some = {Z.left(Nat.is_lt(0n, L.makers(ts)), G1, p0) : Yes(Nat.is_lt(0n, L.makers(ts)))}
  +sd = {sides(ts, z, kn) : Yes(X.all_sided(ts, 2n))}
  +pw = {powers(ts, z, kn, some) : M.Both(T.Le(1n, X.held(0n, ts)), Yes(L.needs_power(ts)))}
  +node = {Fz.node_there(ts, Z.linked(grid, ts, Z.granted(B.some_link(grid), L.needs_power(ts), M.snd(T.Le(1n, X.held(0n, ts)), Yes(L.needs_power(ts)), pw), Z.left(B.some_link(grid) || Bool.not(L.needs_power(ts)), G5, p4)), Z.right(P.distinct(grid), L.all_nodes(grid, ts), p5))) : T.Le(1n, X.held(1n, ts))}
  +port = {leaves(outs, ts, b, Z.left(B.some_outlet(outs), G2, p1), Z.left(L.outlets_ok(outs, ts, b), G4, p3)) : T.Le(1n, X.held(2n, ts))}
  +A2 = {G.apart(List.append(&2, G.Tile, G.shift(W.feet(ps)), G.places_of(G.site(G.Design{G.Layout{wide, high, ts}, ins, outs, grid})))) : Bool}
  +A3 = {W.drinks_ok(C.drinks(z), ss, ps, ts, W.around_all(ps, L.bounds(ts))) : Bool}
  +in = {Z.right(B.box_ok(W.around_all(ps, L.bounds(ts))) && W.ports_out(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, W.around_all(ps, L.bounds(ts))), (A2 && W.links_ok(ps, ps)) && A3, laid) : Yes((A2 && W.links_ok(ps, ps)) && A3)}
  +ap = {Z.left(A2, W.links_ok(ps, ps), Z.left(A2 && W.links_ok(ps, ps), A3, in)) : Yes(A2)}
  +ld = {G.leads(ins, G.shift(ts), G.tlen(G.shift(ts))) : G.Leads}
  +dr = {G.drains(outs, G.shift(ts)) : G.Drains}
  +all = {X.whole(ps, ts, List.append(&2, G.Tile, G.extra_of(ld), List.append(&2, G.Tile, G.drain_extra(dr), List.append(&2, G.Tile, G.backs(G.grouped(G.leads_of(ld))), G.voids_of(dr)))), ap) : T.Le(Nat.add(X.mass(W.feet(ps)), X.mass(ts)), F.area_of(W.around_all(ps, L.bounds(ts))))}
  +sum = {Fz.summed(2n, ts, ps, F.area_of(W.around_all(ps, L.bounds(ts))), sd, M.fst(T.Le(1n, X.held(0n, ts)), Yes(L.needs_power(ts)), pw), node, port, X.one_pipe(ps, piped(ps, z, ss, ts, W.around_all(ps, L.bounds(ts)), Z.right(A2 && W.links_ok(ps, ps), A3, in))), all) : T.Le(7n, F.area_of(W.around_all(ps, L.bounds(ts))))}
  +rm = {Fz.roomy(ts, 2n, W.around_all(ps, L.bounds(ts)), X.tiles_in(ps, ts, L.bounds(ts), X.in_bounds(ts)), sd, some) : Fz.Roomy(W.around_all(ps, L.bounds(ts)), 2n)}
  %X.area_is(W.around_all(ps, L.bounds(ts))) : T.Le(8n, _)
  Fz.seven(X.wide(W.around_all(ps, L.bounds(ts))), X.high(W.around_all(ps, L.bounds(ts))), M.fst(T.Le(2n, X.wide(W.around_all(ps, L.bounds(ts)))), T.Le(2n, X.high(W.around_all(ps, L.bounds(ts)))), rm), M.snd(T.Le(2n, X.wide(W.around_all(ps, L.bounds(ts)))), T.Le(2n, X.high(W.around_all(ps, L.bounds(ts)))), rm),
    (%Equal.sym(Nat, Nat.mul(X.wide(W.around_all(ps, L.bounds(ts))), X.high(W.around_all(ps, L.bounds(ts)))), F.area_of(W.around_all(ps, L.bounds(ts))), X.area_is(W.around_all(ps, L.bounds(ts)))) : T.Le(7n, _)
      sum))

# EVERY PRINT THAT MAKES COAL FROM OIL, OR SPORES FROM WATER, HAS 8 TILES OR MORE.
# n: how many copies share the request. w: any rate. Small and large nodes are allowed.
law any_pod:
  for +z: C.Goal
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for +there: +List<Rate.Rate>
  for d: W.Wet
  for +n: Nat
  for h: W.works(W.Order{L.Request{C.recipe(z), w, bs}, C.drinks(z), there}, d, n)
  Yes(Nat.is_le(8n, Wet.area(d)))

def any_pod(z, w, bs, there, d, n, h):
  match d:
    case W.Wet{G.Design{G.Layout{+wide, +high, +ts}, +ins, +outs, +grid}, +ps, +ss}:
      (+pl, more) = h
      (+lg, keeps) = more
      +k = {Nat.sub(n, 1n) : Nat}
      +x = {W.Wet{G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, ps, ss} : W.Wet}
      print_least(z, M.share(w, k), L.shares(bs, k), wide, high, ts, ins, outs, grid, ps, ss, Z.left(W.laid(C.drinks(z), x), W.enough(C.drinks(z), ss, there, M.share(w, k), k), pl), lg)
