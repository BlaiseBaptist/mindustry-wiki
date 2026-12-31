import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as GL
import ./GenLiquids.bend as W
import ./KilnSize.bend as K
import ./Machine.bend as M
import ./Ports.bend as P
import ./RandBlocks.bend as X
import ./RandLaw.bend as L
import ./RandRecipes.bend as Rs
import ./Rate.bend as R
import ./Timing.bend as T

# Nothing smaller works. A print of separators has 8 tiles or more and one of
# disassemblers 12 or more, for every request, any number of copies and any sorting of
# the outlets. This follows from the rules a print must keep (RandLaw.legal) alone: it
# holds a machine, a power node of its own (small or large), a pipe for the slag and a
# block that gives the items out, and no two of them share a tile. The lemmas about boxes
# and places are KilnSize's.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# The box around the blocks and the pipes of a print.
def area(p: L.Plan) -> Nat:
  F.area_of(W.box(L.wet_of(p)))

# ---- A machine of s x s tiles ----

def foot(+s: Nat, t: G.Tile, +kx: Nat, +ky: Nat) -> Bool:
  match t:
    case G.Tile{b, x, y, rot, item, to, links}:
      Nat.is_eq(G.size(b), s) && (Nat.is_eq(x, kx) && Nat.is_eq(y, ky))

def stands(+s: Nat, ts: +List<G.Tile>, +kx: Nat, +ky: Nat) -> Bool:
  match ts:
    case Nil{}:
      False{}
    case Con{+t, r}:
      (K.isa(0n, t) && foot(s, t, kx, ky)) || stands(s, r, kx, ky)

def foot_there(+s: Nat, t: G.Tile, +kx: Nat, +ky: Nat, +x: Nat, +y: Nat, +h: Yes(foot(s, t, kx, ky)), +i: Yes(M.inside(x, kx, s) && M.inside(y, ky, s))) -> Yes(G.covers(t, x, y)):
  match t:
    case G.Tile{+b, +a, +c, rot, item, to, links}:
      +h2 = {K.right(Nat.is_eq(G.size(b), s), Nat.is_eq(a, kx) && Nat.is_eq(c, ky), h) : Yes(Nat.is_eq(a, kx) && Nat.is_eq(c, ky))}
      %Equal.sym(Nat, G.size(b), s, A.eq_of_is_eq(G.size(b), s, K.left(Nat.is_eq(G.size(b), s), Nat.is_eq(a, kx) && Nat.is_eq(c, ky), h))) : Yes(M.inside(x, a, _) && M.inside(y, c, _))
      %Equal.sym(Nat, a, kx, A.eq_of_is_eq(a, kx, K.left(Nat.is_eq(a, kx), Nat.is_eq(c, ky), h2))) : Yes(M.inside(x, _, s) && M.inside(y, c, s))
      %Equal.sym(Nat, c, ky, A.eq_of_is_eq(c, ky, K.right(Nat.is_eq(a, kx), Nat.is_eq(c, ky), h2))) : Yes(M.inside(x, kx, s) && M.inside(y, _, s))
      i

# It covers the s x s tiles from there on.
def under(+s: Nat, ts: +List<G.Tile>, +kx: Nat, +ky: Nat, +x: Nat, +y: Nat, +h: Yes(stands(s, ts, kx, ky)), +i: Yes(M.inside(x, kx, s) && M.inside(y, ky, s))) -> Yes(K.has(0n, ts, x, y)):
  match ts:
    case Nil{}:
      h
    case Con{+t, +r}:
      K.stand_go(K.isa(0n, t), foot(s, t, kx, ky), stands(s, r, kx, ky), G.covers(t, x, y), K.has(0n, r, x, y), h, e => foot_there(s, t, kx, ky, x, y, e, i), e => under(s, r, kx, ky, x, y, e, i))

# A machine in the print, and that something needs power.
def Fed(+s: Nat, +ts: +List<G.Tile>) -> Data:
  Sigma<&2, &2, Nat, x => Sigma<&2, &2, Nat, y => M.Both(Yes(GL.needs_power(ts)), Yes(stands(s, ts, x, y)))>>

def later(+s: Nat, t: G.Tile, +r: +List<G.Tile>, f: Fed(s, r)) -> Fed(s, t <> r):
  match t:
    case G.Tile{+b, +x, +y, +rot, +item, +to, +links}:
      (+kx, more) = f
      (+ky, rest) = more
      (pw, k) = rest
      (kx, (ky, (K.or_in(G.uses_power(b), GL.needs_power(r), pw), K.or_in(K.isa(0n, G.Tile{b, x, y, rot, item, to, links}) && foot(s, G.Tile{b, x, y, rot, item, to, links}, kx, ky), stands(s, r, kx, ky), k))))

def here(+s: Nat, +k: G.Maker, +x: Nat, +y: Nat, +rot: Game.Rot, +item: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +links: +List<Game.Link>, +r: +List<G.Tile>, z: M.Both({G.maker_size(k) == s : Nat}, Yes(G.power_of(k)))) ->
    Fed(s, G.Tile{G.Factory{k}, x, y, rot, item, to, links} <> r):
  (+e, pw) = z
  (x, (y, (K.or_a(G.power_of(k), GL.needs_power(r), pw),
    K.or_a(Nat.is_eq(G.maker_size(k), s) && (Nat.is_eq(x, x) && Nat.is_eq(y, y)), stands(s, r, x, y),
      K.both(Nat.is_eq(G.maker_size(k), s), Nat.is_eq(x, x) && Nat.is_eq(y, y), K.eq_yes(G.maker_size(k), s, e), K.both(Nat.is_eq(x, x), Nat.is_eq(y, y), A.is_eq_refl(x), A.is_eq_refl(y)))))))

def pick(+s: Nat, a: Bool, +n: Nat, c: Bool, d: Bool, e: Bool, +h: Yes((a && (Nat.is_eq(n, s) && (c && (Bool.not(Bool.xor(d, True{})) && e)))) || False{})) -> M.Both({n == s : Nat}, Yes(d)):
  match a c d:
    case True{} True{} True{}:
      (A.eq_of_is_eq(n, s, K.left(Nat.is_eq(n, s), e, K.or_out(Nat.is_eq(n, s) && e, h))), {==})
    case True{} True{} False{}:
      Empty.absurd(M.Both({n == s : Nat}, Yes(False{})), M.clash(K.right(Nat.is_eq(n, s), False{}, K.or_out(Nat.is_eq(n, s) && False{}, h))))
    case True{} False{} d:
      Empty.absurd(M.Both({n == s : Nat}, Yes(d)), M.clash(K.right(Nat.is_eq(n, s), False{}, K.or_out(Nat.is_eq(n, s) && False{}, h))))
    case False{} c d:
      Empty.absurd(M.Both({n == s : Nat}, Yes(d)), M.clash(h))

def separator_size(k: G.Maker, h: Yes(GL.one_of([Rs.separator()], k))) -> M.Both({G.maker_size(k) == 2n : Nat}, Yes(G.power_of(k))):
  match k:
    case G.Maker{a0, +a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11}:
      pick(2n, Nat.is_eq(a0, 12n), a1, Nat.is_eq(a2, 55n), a3, Nat.is_eq(a4, 35n) && (U32.is_eq(a5, 30678338) && (U32.is_eq(a6, 1073741824) && (Nat.is_eq(a7, 10n) && (Nat.is_eq(a8, 3n) && (GL.same_nats(a9, [0n, 0n, 0n, 0n]) && (Nat.is_eq(a10, 4n) && Nat.is_eq(a11, 0n))))))), h)

# A legal print holds one.
def separator_in(ts: +List<G.Tile>, +kn: Yes(GL.all_known(ts, Rs.separating())), +some: Yes(Nat.is_lt(0n, GL.makers(ts)))) -> Fed(2n, ts):
  match ts:
    case Nil{}:
      Empty.absurd(Fed(2n, Nil{}), M.clash(some))
    case Con{G.Tile{G.Factory{+k}, +x, +y, +rot, +item, +to, +links}, +r}:
      here(2n, k, x, y, rot, item, to, links, r, separator_size(k, K.left(GL.one_of([Rs.separator()], k), GL.set_ok(item, Rs.separating()), K.left(GL.one_of([Rs.separator()], k) && GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn))))
    case Con{G.Tile{G.Node{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(2n, G.Tile{G.Node{}, x, y, rot, item, to, links}, r, separator_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some))
    case Con{G.Tile{G.Large{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(2n, G.Tile{G.Large{}, x, y, rot, item, to, links}, r, separator_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some))
    case Con{G.Tile{G.Conveyor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(2n, G.Tile{G.Conveyor{}, x, y, rot, item, to, links}, r, separator_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some))
    case Con{G.Tile{G.Titanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(2n, G.Tile{G.Titanium{}, x, y, rot, item, to, links}, r, separator_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some))
    case Con{G.Tile{G.Armored{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(2n, G.Tile{G.Armored{}, x, y, rot, item, to, links}, r, separator_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some))
    case Con{G.Tile{G.Plastanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(2n, G.Tile{G.Plastanium{}, x, y, rot, item, to, links}, r, separator_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some))
    case Con{G.Tile{G.Junction{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(2n, G.Tile{G.Junction{}, x, y, rot, item, to, links}, r, separator_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some))
    case Con{G.Tile{G.Bridge{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(2n, G.Tile{G.Bridge{}, x, y, rot, item, to, links}, r, separator_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some))
    case Con{G.Tile{G.Phase{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(2n, G.Tile{G.Phase{}, x, y, rot, item, to, links}, r, separator_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some))
    case Con{G.Tile{G.Sorter{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(2n, G.Tile{G.Sorter{}, x, y, rot, item, to, links}, r, separator_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some))
    case Con{G.Tile{G.Inverted{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(2n, G.Tile{G.Inverted{}, x, y, rot, item, to, links}, r, separator_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some))
    case Con{G.Tile{G.Router{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(2n, G.Tile{G.Router{}, x, y, rot, item, to, links}, r, separator_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some))
    case Con{G.Tile{G.Distributor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(2n, G.Tile{G.Distributor{}, x, y, rot, item, to, links}, r, separator_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some))
    case Con{G.Tile{G.Overflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(2n, G.Tile{G.Overflow{}, x, y, rot, item, to, links}, r, separator_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some))
    case Con{G.Tile{G.Underflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(2n, G.Tile{G.Underflow{}, x, y, rot, item, to, links}, r, separator_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some))
    case Con{G.Tile{G.Unloader{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(2n, G.Tile{G.Unloader{}, x, y, rot, item, to, links}, r, separator_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some))
    case Con{G.Tile{G.Driver{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(2n, G.Tile{G.Driver{}, x, y, rot, item, to, links}, r, separator_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some))
    case Con{G.Tile{G.Void{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(2n, G.Tile{G.Void{}, x, y, rot, item, to, links}, r, separator_in(r, K.right(GL.set_ok(item, Rs.separating()), GL.all_known(r, Rs.separating()), kn), some))

def disassembler_size(k: G.Maker, h: Yes(GL.one_of([Rs.disassembler()], k))) -> M.Both({G.maker_size(k) == 3n : Nat}, Yes(G.power_of(k))):
  match k:
    case G.Maker{a0, +a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11}:
      pick(3n, Nat.is_eq(a0, 13n), a1, Nat.is_eq(a2, 370n), a3, Nat.is_eq(a4, 15n) && (U32.is_eq(a5, 71582792) && (U32.is_eq(a6, 1073741824) && (Nat.is_eq(a7, 20n) && (Nat.is_eq(a8, 3n) && (GL.same_nats(a9, [0n, 0n, 0n, 0n, 1n]) && (Nat.is_eq(a10, 5n) && Nat.is_eq(a11, 0n))))))), h)

# A legal print holds one.
def disassembler_in(ts: +List<G.Tile>, +kn: Yes(GL.all_known(ts, Rs.disassembling())), +some: Yes(Nat.is_lt(0n, GL.makers(ts)))) -> Fed(3n, ts):
  match ts:
    case Nil{}:
      Empty.absurd(Fed(3n, Nil{}), M.clash(some))
    case Con{G.Tile{G.Factory{+k}, +x, +y, +rot, +item, +to, +links}, +r}:
      here(3n, k, x, y, rot, item, to, links, r, disassembler_size(k, K.left(GL.one_of([Rs.disassembler()], k), GL.set_ok(item, Rs.disassembling()), K.left(GL.one_of([Rs.disassembler()], k) && GL.set_ok(item, Rs.disassembling()), GL.all_known(r, Rs.disassembling()), kn))))
    case Con{G.Tile{G.Node{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(3n, G.Tile{G.Node{}, x, y, rot, item, to, links}, r, disassembler_in(r, K.right(GL.set_ok(item, Rs.disassembling()), GL.all_known(r, Rs.disassembling()), kn), some))
    case Con{G.Tile{G.Large{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(3n, G.Tile{G.Large{}, x, y, rot, item, to, links}, r, disassembler_in(r, K.right(GL.set_ok(item, Rs.disassembling()), GL.all_known(r, Rs.disassembling()), kn), some))
    case Con{G.Tile{G.Conveyor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(3n, G.Tile{G.Conveyor{}, x, y, rot, item, to, links}, r, disassembler_in(r, K.right(GL.set_ok(item, Rs.disassembling()), GL.all_known(r, Rs.disassembling()), kn), some))
    case Con{G.Tile{G.Titanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(3n, G.Tile{G.Titanium{}, x, y, rot, item, to, links}, r, disassembler_in(r, K.right(GL.set_ok(item, Rs.disassembling()), GL.all_known(r, Rs.disassembling()), kn), some))
    case Con{G.Tile{G.Armored{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(3n, G.Tile{G.Armored{}, x, y, rot, item, to, links}, r, disassembler_in(r, K.right(GL.set_ok(item, Rs.disassembling()), GL.all_known(r, Rs.disassembling()), kn), some))
    case Con{G.Tile{G.Plastanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(3n, G.Tile{G.Plastanium{}, x, y, rot, item, to, links}, r, disassembler_in(r, K.right(GL.set_ok(item, Rs.disassembling()), GL.all_known(r, Rs.disassembling()), kn), some))
    case Con{G.Tile{G.Junction{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(3n, G.Tile{G.Junction{}, x, y, rot, item, to, links}, r, disassembler_in(r, K.right(GL.set_ok(item, Rs.disassembling()), GL.all_known(r, Rs.disassembling()), kn), some))
    case Con{G.Tile{G.Bridge{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(3n, G.Tile{G.Bridge{}, x, y, rot, item, to, links}, r, disassembler_in(r, K.right(GL.set_ok(item, Rs.disassembling()), GL.all_known(r, Rs.disassembling()), kn), some))
    case Con{G.Tile{G.Phase{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(3n, G.Tile{G.Phase{}, x, y, rot, item, to, links}, r, disassembler_in(r, K.right(GL.set_ok(item, Rs.disassembling()), GL.all_known(r, Rs.disassembling()), kn), some))
    case Con{G.Tile{G.Sorter{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(3n, G.Tile{G.Sorter{}, x, y, rot, item, to, links}, r, disassembler_in(r, K.right(GL.set_ok(item, Rs.disassembling()), GL.all_known(r, Rs.disassembling()), kn), some))
    case Con{G.Tile{G.Inverted{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(3n, G.Tile{G.Inverted{}, x, y, rot, item, to, links}, r, disassembler_in(r, K.right(GL.set_ok(item, Rs.disassembling()), GL.all_known(r, Rs.disassembling()), kn), some))
    case Con{G.Tile{G.Router{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(3n, G.Tile{G.Router{}, x, y, rot, item, to, links}, r, disassembler_in(r, K.right(GL.set_ok(item, Rs.disassembling()), GL.all_known(r, Rs.disassembling()), kn), some))
    case Con{G.Tile{G.Distributor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(3n, G.Tile{G.Distributor{}, x, y, rot, item, to, links}, r, disassembler_in(r, K.right(GL.set_ok(item, Rs.disassembling()), GL.all_known(r, Rs.disassembling()), kn), some))
    case Con{G.Tile{G.Overflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(3n, G.Tile{G.Overflow{}, x, y, rot, item, to, links}, r, disassembler_in(r, K.right(GL.set_ok(item, Rs.disassembling()), GL.all_known(r, Rs.disassembling()), kn), some))
    case Con{G.Tile{G.Underflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(3n, G.Tile{G.Underflow{}, x, y, rot, item, to, links}, r, disassembler_in(r, K.right(GL.set_ok(item, Rs.disassembling()), GL.all_known(r, Rs.disassembling()), kn), some))
    case Con{G.Tile{G.Unloader{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(3n, G.Tile{G.Unloader{}, x, y, rot, item, to, links}, r, disassembler_in(r, K.right(GL.set_ok(item, Rs.disassembling()), GL.all_known(r, Rs.disassembling()), kn), some))
    case Con{G.Tile{G.Driver{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(3n, G.Tile{G.Driver{}, x, y, rot, item, to, links}, r, disassembler_in(r, K.right(GL.set_ok(item, Rs.disassembling()), GL.all_known(r, Rs.disassembling()), kn), some))
    case Con{G.Tile{G.Void{}, +x, +y, +rot, +item, +to, +links}, +r}:
      later(3n, G.Tile{G.Void{}, x, y, rot, item, to, links}, r, disassembler_in(r, K.right(GL.set_ok(item, Rs.disassembling()), GL.all_known(r, Rs.disassembling()), kn), some))

# ---- One block a place ----

def too_many(a: Nat, b: Nat, c: Nat, h: T.Le(Nat.add(a, Nat.add(b, c)), 1n), p: T.Le(1n, a), q: T.Le(1n, b)) -> Empty:
  match a b:
    case 0n b:
      M.clash(p)
    case 1n+a 0n:
      M.clash(q)
    case 1n 1n+b:
      M.clash(h)
    case 2n+a 1n+b:
      M.clash(h)

# Nothing of xs and ys stands at one place, if all that is placed is apart.
def two_there(+xs: +List<G.Tile>, +ys: +List<G.Tile>, +zs: +List<G.Tile>, +z: Game.Link, +h: Yes(G.apart(List.append(&2, G.Tile, xs, List.append(&2, G.Tile, ys, zs)))),
  p: T.Le(1n, K.cover(xs, z)), q: T.Le(1n, K.cover(ys, z))) -> Empty:
  too_many(K.cover(xs, z), K.cover(ys, z), K.cover(zs, z),
    (%K.cov_append(ys, zs, z) : T.Le(Nat.add(K.cover(xs, z), _), 1n)
      %K.cov_append(xs, List.append(&2, G.Tile, ys, zs), z) : T.Le(_, 1n)
      K.one_there(List.append(&2, G.Tile, xs, List.append(&2, G.Tile, ys, zs)), K.at_x(z), K.at_y(z), h)), p, q)

def apart_back(xs: +List<G.Tile>, +ys: +List<G.Tile>, +h: Yes(G.apart(List.append(&2, G.Tile, xs, ys)))) -> Yes(G.apart(ys)):
  match xs:
    case Nil{}:
      h
    case Con{+t, +r}:
      apart_back(r, ys, K.right(G.clear_of(List.append(&2, G.Tile, r, ys), t), G.apart(List.append(&2, G.Tile, r, ys)), h))

# ---- The first pipe ----

def self_in(+x: Nat, k: W.Pipe) -> Yes(M.inside(x, x, G.size(W.foot_block(k)))):
  match k:
    case W.Conduit{}:
      K.one_in(x)
    case W.Pulse{}:
      K.one_in(x)
    case W.Plated{}:
      K.one_in(x)
    case W.Hub{}:
      K.one_in(x)
    case W.Box{}:
      K.first_in(x)
    case W.Tank{}:
      K.both(Nat.is_le(x, x), Nat.is_lt(x, Nat.add(x, 3n)), A.le_refl(x), (%A.add_comm(3n, x) : Yes(Nat.is_lt(x, _)); A.lt_trans(x, 1n+x, 3n+x, A.lt_succ(x), A.lt_trans(1n+x, 2n+x, 3n+x, A.lt_succ(1n+x), A.lt_succ(2n+x)))))
    case W.Cross{}:
      K.one_in(x)
    case W.Near{}:
      K.one_in(x)
    case W.Far{}:
      K.one_in(x)

def self_both(+x: Nat, +y: Nat, +k: W.Pipe) -> Yes(M.inside(x, x, G.size(W.foot_block(k))) && M.inside(y, y, G.size(W.foot_block(k)))):
  K.both(M.inside(x, x, G.size(W.foot_block(k))), M.inside(y, y, G.size(W.foot_block(k))), self_in(x, k), self_in(y, k))

# The box around the pipes too holds the box of the blocks.
def around_in(ps: +List<W.Pipes>, +b: B.Bounds, +x: Nat, +y: Nat, +h: Yes(K.cell_in(b, x, y))) -> Yes(K.cell_in(W.around_all(ps, b), x, y)):
  match ps:
    case Nil{}:
      h
    case Con{W.Laid{+k, +a, +c, rot, to}, +r}:
      K.wider(W.around_all(r, b), a, c, G.size(W.foot_block(k)), x, y, around_in(r, b, x, y, h))

def any_pipe(ps: +List<W.Pipes>) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{p, r}:
      True{}

# A pipe of the print and where it stands.
def Piped(+ps: +List<W.Pipes>, +b: B.Bounds) -> Data:
  Sigma<&2, &2, Nat, x => Sigma<&2, &2, Nat, y => M.Both(Yes(K.cell_in(W.around_all(ps, b), x, y)), T.Le(1n, K.cover(G.shift(W.feet(ps)), Game.Link{4n+x, 4n+y})))>>

def more_there(a: Nat, +b: Nat, h: T.Le(1n, a)) -> T.Le(1n, Nat.add(a, b)):
  match a:
    case 0n:
      Empty.absurd(T.Le(1n, b), M.clash(h))
    case 1n++a:
      A.zero_le(Nat.add(a, b))

def piped(ps: +List<W.Pipes>, +b: B.Bounds, +some: Yes(any_pipe(ps))) -> Piped(ps, b):
  match ps:
    case Nil{}:
      Empty.absurd(Piped(Nil{}, b), M.clash(some))
    case Con{W.Laid{+k, +x, +y, +rot, +to}, +r}:
      (x, (y, (K.own(W.around_all(r, b), x, y, G.size(W.foot_block(k)), x, y, self_both(x, y, k)),
        more_there(M.ones(M.inside(x, x, G.size(W.foot_block(k))) && M.inside(y, y, G.size(W.foot_block(k)))), K.cover(G.shift(W.feet(r)), Game.Link{4n+x, 4n+y}),
          K.ones_yes(M.inside(x, x, G.size(W.foot_block(k))) && M.inside(y, y, G.size(W.foot_block(k))), self_both(x, y, k))))))

# A source needs a pipe.
def source_pipe(ps: +List<W.Pipes>, s: W.Source, +b: B.Bounds, h: Yes(W.source_ok(s, ps, b))) -> Yes(any_pipe(ps)):
  match ps s:
    case Nil{} W.Source{x, y, from, rate}:
      Empty.absurd(Yes(False{}), M.clash(h))
    case Con{p, r} s:
      {==}
# ---- What a legal print has ----

def rest_of(+ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>) -> +List<G.Tile>:
  +ld = {G.leads(ins, G.shift(ts), G.tlen(G.shift(ts))) : G.Leads}
  +dr = {G.drains(outs, G.shift(ts)) : G.Drains}
  List.append(&2, G.Tile, G.extra_of(ld), List.append(&2, G.Tile, G.drain_extra(dr), List.append(&2, G.Tile, G.backs(G.grouped(G.leads_of(ld))), G.voids_of(dr))))

def all_there(+ps: +List<W.Pipes>, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>) -> +List<G.Tile>:
  List.append(&2, G.Tile, G.shift(W.feet(ps)), List.append(&2, G.Tile, G.shift(ts), rest_of(ts, ins, outs, grid)))

# The rules that the size follows from. rec: the recipe.
def Kept(+rec: G.Recipe, +ps: +List<W.Pipes>, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>) -> Data:
  M.Both(M.Both(Yes(GL.all_known(ts, rec)), Yes(Nat.is_lt(0n, GL.makers(ts)))),
    M.Both(M.Both(Yes(B.some_outlet(outs)), Yes(GL.outlets_ok(outs, ts, GL.bounds(ts)))),
      M.Both(M.Both(Yes(B.some_link(grid) || Bool.not(GL.needs_power(ts))), Yes(GL.all_nodes(grid, ts))),
        M.Both(Yes(G.apart(all_there(ps, ts, ins, outs, grid))), Yes(any_pipe(ps))))))

def first_source(ss: +List<W.Source>, +ps: +List<W.Pipes>, +ts: +List<G.Tile>, +b: B.Bounds, +l: Nat, +per: R.Rate, +names: +List<Nat>, +more: +List<W.Drink>, h: Yes(W.drinks_ok(W.Drink{l, per, names} <> more, ss, ps, ts, b))) -> Yes(any_pipe(ps)):
  match ss:
    case Nil{}:
      Empty.absurd(Yes(any_pipe(ps)), M.clash(h))
    case Con{+s, +r}:
      source_pipe(ps, s, b, K.left(W.source_ok(s, ps, b), W.served(W.jets(ps, s), names, ts, ps), K.left(W.source_ok(s, ps, b) && W.served(W.jets(ps, s), names, ts, ps), W.drinks_ok(more, r, ps, ts, b), h)))

# dry: the rules for the blocks. wet: those for the pipes.
def kept(+rec: G.Recipe, +w: R.Rate, +bs: +List<R.Rate>, +ps: +List<W.Pipes>, +ss: +List<W.Source>, +wide: Nat, +high: Nat, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>,
  +l: Nat, +per: R.Rate, +names: +List<Nat>, +more: +List<W.Drink>,
  +dry: Yes(GL.legal(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, GL.Request{rec, w, bs})), +wet: Yes(W.laid(W.Drink{l, per, names} <> more, W.Wet{G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, ps, ss}))) ->
    Kept(rec, ps, ts, ins, outs, grid):
  +d1 = {G.Design{G.Layout{wide, high, ts}, ins, outs, grid} : G.Design}
  +q = {GL.Request{rec, w, bs} : GL.Request}
  +b = {GL.bounds(ts) : B.Bounds}
  +front = {K.left(GL.all_known(ts, rec) && G.placed(d1), GL.ports_ok(d1, q) && GL.supplied_ok(G.kinds_of(rec), 0n, ins, q), dry) : Yes(GL.all_known(ts, rec) && G.placed(d1))}
  +rest = {K.right(GL.all_known(ts, rec) && G.placed(d1), GL.ports_ok(d1, q) && GL.supplied_ok(G.kinds_of(rec), 0n, ins, q), dry) : Yes(GL.ports_ok(d1, q) && GL.supplied_ok(G.kinds_of(rec), 0n, ins, q))}
  +G5 = {P.distinct(grid) && GL.all_nodes(grid, ts) : Bool}
  +G4 = {(B.some_link(grid) || Bool.not(GL.needs_power(ts))) && G5 : Bool}
  +G3 = {GL.outlets_ok(outs, ts, b) && G4 : Bool}
  +G2 = {GL.inlets_ok(ins, rec, ts, b) && G3 : Bool}
  +G1 = {B.some_outlet(outs) && G2 : Bool}
  +G0 = {Nat.is_lt(0n, GL.makers(ts)) && G1 : Bool}
  +p0 = {K.right(B.box_ok(b), G0, K.left(GL.ports_ok(d1, q), GL.supplied_ok(G.kinds_of(rec), 0n, ins, q), rest)) : Yes(G0)}
  +p1 = {K.right(Nat.is_lt(0n, GL.makers(ts)), G1, p0) : Yes(G1)}
  +p2 = {K.right(B.some_outlet(outs), G2, p1) : Yes(G2)}
  +p3 = {K.right(GL.inlets_ok(ins, rec, ts, b), G3, p2) : Yes(G3)}
  +p4 = {K.right(GL.outlets_ok(outs, ts, b), G4, p3) : Yes(G4)}
  +p5 = {K.right(B.some_link(grid) || Bool.not(GL.needs_power(ts)), G5, p4) : Yes(G5)}
  +c = {W.around_all(ps, b) : B.Bounds}
  +ds = {W.Drink{l, per, names} <> more : +List<W.Drink>}
  +w1 = {K.right(B.box_ok(c) && W.ports_out(d1, c), (G.apart(all_there(ps, ts, ins, outs, grid)) && W.links_ok(ps, ps)) && W.drinks_ok(ds, ss, ps, ts, c), wet) : Yes((G.apart(all_there(ps, ts, ins, outs, grid)) && W.links_ok(ps, ps)) && W.drinks_ok(ds, ss, ps, ts, c))}
  ((K.left(GL.all_known(ts, rec), G.placed(d1), front), K.left(Nat.is_lt(0n, GL.makers(ts)), G1, p0)),
    ((K.left(B.some_outlet(outs), G2, p1), K.left(GL.outlets_ok(outs, ts, b), G4, p3)),
      ((K.left(B.some_link(grid) || Bool.not(GL.needs_power(ts)), G5, p4), K.right(P.distinct(grid), GL.all_nodes(grid, ts), p5)),
        (K.left(G.apart(all_there(ps, ts, ins, outs, grid)), W.links_ok(ps, ps), K.left(G.apart(all_there(ps, ts, ins, outs, grid)) && W.links_ok(ps, ps), W.drinks_ok(ds, ss, ps, ts, c), w1)),
          first_source(ss, ps, ts, c, l, per, names, more, K.right(G.apart(all_there(ps, ts, ins, outs, grid)) && W.links_ok(ps, ps), W.drinks_ok(ds, ss, ps, ts, c), w1))))))

def Node(+ts: +List<G.Tile>) -> Data:
  Sigma<&2, &2, Nat, x => Sigma<&2, &2, Nat, y => Yes(K.has(1n, ts, x, y))>>

def powered(+s: Nat, +ts: +List<G.Tile>, f: Fed(s, ts)) -> Yes(GL.needs_power(ts)):
  (x, g) = f
  (y, h) = g
  (p, k) = h
  p

def node(+s: Nat, +ts: +List<G.Tile>, +grid: +List<Game.Link>, f: Fed(s, ts), a: Yes(B.some_link(grid) || Bool.not(GL.needs_power(ts))), n: Yes(GL.all_nodes(grid, ts))) -> Node(ts):
  K.linked(grid, ts, K.granted(B.some_link(grid), GL.needs_power(ts), powered(s, ts, f), a), n)

def Gives(+ts: +List<G.Tile>) -> Data:
  Sigma<&2, &2, Nat, x => Sigma<&2, &2, Nat, y => Yes(K.has(2n, ts, x, y))>>

# The block at the first outlet.
def gives(outs: +List<P.Outlet>, +ts: +List<G.Tile>, so: Yes(B.some_outlet(outs)), +ok: Yes(GL.outlets_ok(outs, ts, GL.bounds(ts)))) -> Gives(ts):
  match outs:
    case Nil{}:
      Empty.absurd(Gives(ts), M.clash(so))
    case Con{P.Outlet{+u, +v, +dir}, +r}:
      +b = {GL.bounds(ts) : B.Bounds}
      +s = {G.find(ts, 0n, u, v) : Maybe<&2, G.Spot>}
      (u, (v, K.found(2n, ts, 0n, u, v, M.fst(Yes(K.spot_isa(2n, s)), Yes(B.looks_out(b, u, v, dir)), K.out_port(s, b, u, v, dir, K.left(GL.outlet_at(s, b, u, v, dir), GL.outlets_ok(r, ts, b), ok))))))

# ---- Two kinds of block, or a block and a pipe, share no tile ----

def off(+i: Nat, +j: Nat, +ts: +List<G.Tile>, +gx: Nat, +gy: Nat, +x: Nat, +y: Nat, +h: Yes(G.apart(G.shift(ts))), +d: Yes(Nat.is_lt(i, j)), +d3: Yes(Nat.is_lt(j, 3n)), +g: Yes(K.has(i, ts, gx, gy)), +a: Yes(K.has(j, ts, x, y))) -> K.Off(gx, gy, x, y):
  K.never(Nat.is_eq(x, gx) && Nat.is_eq(y, gy), +e => K.not_there(i, j, ts, x, y, h, d, d3,
    (%Equal.sym(Nat, x, gx, A.eq_of_is_eq(x, gx, K.left(Nat.is_eq(x, gx), Nat.is_eq(y, gy), e))) : Yes(K.has(i, ts, _, y)); %Equal.sym(Nat, y, gy, A.eq_of_is_eq(y, gy, K.right(Nat.is_eq(x, gx), Nat.is_eq(y, gy), e))) : Yes(K.has(i, ts, gx, _)); g), a))

# No block of the print is where a pipe stands.
def dry_there(+j: Nat, +ps: +List<W.Pipes>, +ts: +List<G.Tile>, +zs: +List<G.Tile>, +x: Nat, +y: Nat, +h: Yes(G.apart(List.append(&2, G.Tile, G.shift(W.feet(ps)), List.append(&2, G.Tile, G.shift(ts), zs)))),
  +v: T.Le(1n, K.cover(G.shift(W.feet(ps)), Game.Link{4n+x, 4n+y})), +a: Yes(K.has(j, ts, x, y))) -> Empty:
  two_there(G.shift(W.feet(ps)), G.shift(ts), zs, Game.Link{4n+x, 4n+y}, h, v, K.has_cov(j, G.shift(ts), 4n+x, 4n+y, K.has_moved(j, ts, x, y, a)))

def off_pipe(+j: Nat, +ps: +List<W.Pipes>, +ts: +List<G.Tile>, +zs: +List<G.Tile>, +gx: Nat, +gy: Nat, +x: Nat, +y: Nat, +h: Yes(G.apart(List.append(&2, G.Tile, G.shift(W.feet(ps)), List.append(&2, G.Tile, G.shift(ts), zs)))),
  +v: T.Le(1n, K.cover(G.shift(W.feet(ps)), Game.Link{4n+x, 4n+y})), +g: Yes(K.has(j, ts, gx, gy))) -> K.Off(gx, gy, x, y):
  K.never(Nat.is_eq(x, gx) && Nat.is_eq(y, gy), +e => dry_there(j, ps, ts, zs, x, y, h, v,
    (%Equal.sym(Nat, x, gx, A.eq_of_is_eq(x, gx, K.left(Nat.is_eq(x, gx), Nat.is_eq(y, gy), e))) : Yes(K.has(j, ts, _, y)); %Equal.sym(Nat, y, gy, A.eq_of_is_eq(y, gy, K.right(Nat.is_eq(x, gx), Nat.is_eq(y, gy), e))) : Yes(K.has(j, ts, gx, _)); g)))

# ---- Separators: 8 tiles ----

def met(+l: Nat, +d: Nat, +r: Nat, +t: Nat, +ux: Nat, +uy: Nat, +vx: Nat, +vy: Nat, p: K.Port(l, d, r, t, ux, uy, vx, vy)) -> M.Both({ux == vx : Nat}, {uy == vy : Nat}):
  M.fst(M.Both({ux == vx : Nat}, {uy == vy : Nat}), M.Both(K.No(Nat.is_le(r, 1n+ux) && Nat.is_le(ux, l)), K.No(Nat.is_le(t, 1n+uy) && Nat.is_le(uy, d))), p)

# In a box c of fewer than 8 tiles the machine at kx, ky, the node at gx, gy, the block at
# ux, uy and the pipe at vx, vy can't be four things.
def no_room(c: B.Bounds, +kx: Nat, +ky: Nat, +gx: Nat, +gy: Nat, +ux: Nat, +uy: Nat, +vx: Nat, +vy: Nat,
  +k: Yes(K.cell_in(c, kx, ky)), +k1: Yes(K.cell_in(c, 1n+kx, 1n+ky)), +small: Yes(Nat.is_lt(F.area_of(c), 8n)),
  +g: K.Site(c, kx, ky, gx, gy), +u: K.Site(c, kx, ky, ux, uy), +v: K.Site(c, kx, ky, vx, vy), +gu: K.Off(gx, gy, ux, uy), +gv: K.Off(gx, gy, vx, vy), +uv: K.Off(ux, uy, vx, vy)) -> Empty:
  match c:
    case B.Bounds{+l, +d, +r, +t}:
      +same = {met(l, d, r, t, ux, uy, vx, vy, K.port(l, d, r, t, kx, ky, gx, gy, ux, uy, vx, vy, k, k1, small, g, u, v, gu, gv)) : M.Both({ux == vx : Nat}, {uy == vy : Nat})}
      K.yes_no(Nat.is_eq(vx, ux) && Nat.is_eq(vy, uy),
        K.both(Nat.is_eq(vx, ux), Nat.is_eq(vy, uy), K.eq_yes(vx, ux, Equal.sym(Nat, ux, vx, M.fst({ux == vx : Nat}, {uy == vy : Nat}, same))), K.eq_yes(vy, uy, Equal.sym(Nat, uy, vy, M.snd({ux == vx : Nat}, {uy == vy : Nat}, same)))), uv)

def crowded8(+ps: +List<W.Pipes>, +ts: +List<G.Tile>, +zs: +List<G.Tile>, fed: Fed(2n, ts), nd: Node(ts), gv: Gives(ts), pp: Piped(ps, GL.bounds(ts)),
  +h: Yes(G.apart(List.append(&2, G.Tile, G.shift(W.feet(ps)), List.append(&2, G.Tile, G.shift(ts), zs)))), +small: Yes(Nat.is_lt(F.area_of(W.around_all(ps, GL.bounds(ts))), 8n))) -> Empty:
  (+kx, f1) = fed
  (+ky, f2) = f1
  (pw, +k) = f2
  (+gx, n1) = nd
  (+gy, +g) = n1
  (+ux, o1) = gv
  (+uy, +u) = o1
  (+vx, v1) = pp
  (+vy, v2) = v1
  (+vin, +v) = v2
  +b = {GL.bounds(ts) : B.Bounds}
  +c = {W.around_all(ps, b) : B.Bounds}
  +ap = {K.apart_front(G.shift(ts), zs, apart_back(G.shift(W.feet(ps)), List.append(&2, G.Tile, G.shift(ts), zs), h)) : Yes(G.apart(G.shift(ts)))}
  no_room(c, kx, ky, gx, gy, ux, uy, vx, vy,
    around_in(ps, b, kx, ky, K.in_box(0n, ts, kx, ky, under(2n, ts, kx, ky, kx, ky, k, K.both(M.inside(kx, kx, 2n), M.inside(ky, ky, 2n), K.first_in(kx), K.first_in(ky))))),
    around_in(ps, b, 1n+kx, 1n+ky, K.in_box(0n, ts, 1n+kx, 1n+ky, under(2n, ts, kx, ky, 1n+kx, 1n+ky, k, K.both(M.inside(1n+kx, kx, 2n), M.inside(1n+ky, ky, 2n), K.corner_in(kx), K.corner_in(ky))))),
    small,
    (around_in(ps, b, gx, gy, K.in_box(1n, ts, gx, gy, g)), K.never(M.inside(gx, kx, 2n) && M.inside(gy, ky, 2n), i => K.not_there(0n, 1n, ts, gx, gy, ap, {==}, {==}, under(2n, ts, kx, ky, gx, gy, k, i), g))),
    (around_in(ps, b, ux, uy, K.in_box(2n, ts, ux, uy, u)), K.never(M.inside(ux, kx, 2n) && M.inside(uy, ky, 2n), i => K.not_there(0n, 2n, ts, ux, uy, ap, {==}, {==}, under(2n, ts, kx, ky, ux, uy, k, i), u))),
    (vin, K.never(M.inside(vx, kx, 2n) && M.inside(vy, ky, 2n), i => dry_there(0n, ps, ts, zs, vx, vy, h, v, under(2n, ts, kx, ky, vx, vy, k, i)))),
    off(1n, 2n, ts, gx, gy, ux, uy, ap, {==}, {==}, g, u), off_pipe(1n, ps, ts, zs, gx, gy, vx, vy, h, v, g), off_pipe(2n, ps, ts, zs, ux, uy, vx, vy, h, v, u))

def eight_go(+ps: +List<W.Pipes>, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, k: Kept(Rs.separating(), ps, ts, ins, outs, grid), +small: Yes(Nat.is_lt(F.area_of(W.around_all(ps, GL.bounds(ts))), 8n))) -> Empty:
  (a, k1) = k
  (+kn, mk) = a
  (b, k2) = k1
  (so, ok) = b
  (c, d) = k2
  (pw, nd) = c
  (+h, pp) = d
  +fed = {separator_in(ts, kn, mk) : Fed(2n, ts)}
  crowded8(ps, ts, rest_of(ts, ins, outs, grid), fed, node(2n, ts, grid, fed, pw, nd), gives(outs, ts, so, ok), piped(ps, GL.bounds(ts), pp), h, small)

# EVERY PRINT OF SEPARATORS HAS 8 TILES OR MORE: for every goal and sorting, every request
# and every number of copies. How well it keeps up plays no part.
law eight:
  for +goal: Maybe<&2, Nat>
  for +want: R.Rate
  for +bs: +List<R.Rate>
  for +there: +List<R.Rate>
  for p: L.Plan
  for +n: Nat
  for +h: Yes(L.legal(L.Ask{Rs.separating(), [Rs.separator_mix()], Rs.separator_drinks(), goal, want, bs, there}, p, n))
  Yes(Nat.is_le(8n, area(p)))

def eight(goal, want, bs, there, p, n, h):
  match p:
    case L.Plan{W.Wet{G.Design{G.Layout{+wide, +high, +ts}, +ins, +outs, +grid}, +ps, +ss}, +sorts}:
      +w = {W.Wet{G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, ps, ss} : W.Wet}
      +a = {L.Ask{Rs.separating(), [Rs.separator_mix()], Rs.separator_drinks(), goal, want, bs, there} : L.Ask}
      +dry = {GL.legal(L.dry(L.Plan{w, sorts}), GL.split(L.request(a), Nat.sub(n, 1n))) : Bool}
      +h1 = {K.right(L.marked(a, L.Plan{w, sorts}), W.plumbed(L.order(a), w, n) && dry, h) : Yes(W.plumbed(L.order(a), w, n) && dry)}
      K.ended(Nat.is_le(8n, F.area_of(W.around_all(ps, GL.bounds(ts)))), F.area_of(W.around_all(ps, GL.bounds(ts))), {==}, small =>
        eight_go(ps, ts, ins, outs, grid, kept(Rs.separating(), M.share(want, Nat.sub(n, 1n)), GL.shares(bs, Nat.sub(n, 1n)), ps, ss, wide, high, ts, ins, outs, grid, 1n, R.Rate{7n, 2n}, [12n], [],
          K.right(W.plumbed(L.order(a), w, n), dry, h1),
          K.left(W.laid(Rs.separator_drinks(), w), W.enough(Rs.separator_drinks(), ss, there, M.share(want, Nat.sub(n, 1n)), Nat.sub(n, 1n)), K.left(W.plumbed(L.order(a), w, n), dry, h1))), small))

# ---- Disassemblers: 12 tiles ----

# From l to r there are fewer than 4 places, and 3 from k on: all of them are those 3.
def narrow(l: Nat, r: Nat, k: Nat, x: Nat, a: Yes(Nat.is_le(l, k)), b: Yes(Nat.is_lt(2n+k, r)), c: Yes(Nat.is_le(l, x)), d: Yes(Nat.is_lt(x, r)), w: Yes(Nat.is_lt(Nat.sub(r, l), 4n))) -> Yes(M.inside(x, k, 3n)):
  match l r k x:
    case 0n 0n k x:
      Empty.absurd(Yes(M.inside(x, k, 3n)), M.clash(b))
    case 0n 1n k x:
      Empty.absurd(Yes(M.inside(x, k, 3n)), M.clash(b))
    case 0n 2n k x:
      Empty.absurd(Yes(M.inside(x, k, 3n)), A.not_lt_zero(k, b))
    case 0n 3n 0n x:
      K.both(Nat.is_le(0n, x), Nat.is_lt(x, 3n), A.zero_le(x), d)
    case 0n 3n 1n+k x:
      Empty.absurd(Yes(M.inside(x, 1n+k, 3n)), A.not_lt_zero(k, b))
    case 0n 4n++r k x:
      Empty.absurd(Yes(M.inside(x, k, 3n)), A.not_lt_zero(r, w))
    case 1n+l 0n k x:
      Empty.absurd(Yes(M.inside(x, k, 3n)), M.clash(b))
    case 1n+l 1n+r 0n x:
      Empty.absurd(Yes(M.inside(x, 0n, 3n)), M.clash(a))
    case 1n+l 1n+r 1n+k 0n:
      Empty.absurd(Yes(M.inside(0n, 1n+k, 3n)), M.clash(c))
    case 1n+l 1n+r 1n+k 1n+x:
      narrow(l, r, k, x, a, b, c, d, w)

# Three places between l and r.
def three_wide(l: Nat, r: Nat, k: Nat, a: Yes(Nat.is_le(l, k)), b: Yes(Nat.is_lt(2n+k, r))) -> Yes(Nat.is_le(3n, Nat.sub(r, l))):
  match l r k:
    case 0n 0n k:
      Empty.absurd(Yes(False{}), M.clash(b))
    case 0n 1n k:
      Empty.absurd(Yes(False{}), M.clash(b))
    case 0n 2n k:
      Empty.absurd(Yes(False{}), A.not_lt_zero(k, b))
    case 0n 3n++r k:
      A.zero_le(r)
    case 1n+l 0n k:
      Empty.absurd(Yes(False{}), M.clash(b))
    case 1n+l 1n+r 0n:
      Empty.absurd(Yes(Nat.is_le(3n, Nat.sub(r, l))), M.clash(a))
    case 1n+l 1n+r 1n+k:
      three_wide(l, r, k, a, b)

def fewer(+w: Nat, +h: Nat, +m: Nat, +n: Nat, +b: Yes(Nat.is_le(n, h)), +c: Yes(Nat.is_le(12n, Nat.mul(m, n))), +l: Yes(Nat.is_lt(Nat.mul(w, h), 12n)), o: Yes(Nat.is_lt(w, m)) | Yes(Nat.is_le(m, w))) -> Yes(Nat.is_lt(w, m)):
  match o:
    case Inl{x}:
      x
    case Inr{+a}:
      Empty.absurd(Yes(Nat.is_lt(w, m)), K.yes_no(Nat.is_le(12n, Nat.mul(w, h)), A.le_trans(12n, Nat.mul(m, n), Nat.mul(w, h), c, A.mul_le_mul(m, w, n, h, a, b)), K.never(Nat.is_le(12n, Nat.mul(w, h)), A.lt_not_le(Nat.mul(w, h), 12n, l))))

# In a box c of fewer than 12 tiles nothing stands beside a machine of 3 x 3.
def full3(c: B.Bounds, +kx: Nat, +ky: Nat, +gx: Nat, +gy: Nat, +k: Yes(K.cell_in(c, kx, ky)), +k2: Yes(K.cell_in(c, 2n+kx, 2n+ky)), +g: Yes(K.cell_in(c, gx, gy)), +small: Yes(Nat.is_lt(F.area_of(c), 12n))) ->
    Yes(M.inside(gx, kx, 3n) && M.inside(gy, ky, 3n)):
  match c:
    case B.Bounds{+l, +d, +r, +t}:
      +W = {Nat.sub(r, l) : Nat}
      +H = {Nat.sub(t, d) : Nat}
      +w3 = {three_wide(l, r, kx, K.in_l(l, d, r, t, kx, ky, k), K.in_r(l, d, r, t, 2n+kx, 2n+ky, k2)) : Yes(Nat.is_le(3n, W))}
      +h3 = {three_wide(d, t, ky, K.in_d(l, d, r, t, kx, ky, k), K.in_t(l, d, r, t, 2n+kx, 2n+ky, k2)) : Yes(Nat.is_le(3n, H))}
      K.both(M.inside(gx, kx, 3n), M.inside(gy, ky, 3n),
        narrow(l, r, kx, gx, K.in_l(l, d, r, t, kx, ky, k), K.in_r(l, d, r, t, 2n+kx, 2n+ky, k2), K.in_l(l, d, r, t, gx, gy, g), K.in_r(l, d, r, t, gx, gy, g), fewer(W, H, 4n, 3n, h3, {==}, small, A.lt_or_ge(W, 4n))),
        narrow(d, t, ky, gy, K.in_d(l, d, r, t, kx, ky, k), K.in_t(l, d, r, t, 2n+kx, 2n+ky, k2), K.in_d(l, d, r, t, gx, gy, g), K.in_t(l, d, r, t, gx, gy, g),
          fewer(H, W, 4n, 3n, w3, {==}, (%A.mul_comm(W, H) : Yes(Nat.is_lt(_, 12n)); small), A.lt_or_ge(H, 4n))))

def near_in(+x: Nat) -> Yes(M.inside(x, x, 3n)):
  self_in(x, W.Tank{})

def last_in(+x: Nat) -> Yes(M.inside(2n+x, x, 3n)):
  K.both(Nat.is_le(x, 2n+x), Nat.is_lt(2n+x, Nat.add(x, 3n)), A.le_trans(x, 1n+x, 2n+x, A.le_succ(x), A.le_succ(1n+x)), (%A.add_comm(3n, x) : Yes(Nat.is_lt(2n+x, _)); A.lt_succ(2n+x)))

def crowded12(+ps: +List<W.Pipes>, +ts: +List<G.Tile>, +zs: +List<G.Tile>, fed: Fed(3n, ts), nd: Node(ts),
  +h: Yes(G.apart(List.append(&2, G.Tile, G.shift(W.feet(ps)), List.append(&2, G.Tile, G.shift(ts), zs)))), +small: Yes(Nat.is_lt(F.area_of(W.around_all(ps, GL.bounds(ts))), 12n))) -> Empty:
  (+kx, f1) = fed
  (+ky, f2) = f1
  (pw, +k) = f2
  (+gx, n1) = nd
  (+gy, +g) = n1
  +b = {GL.bounds(ts) : B.Bounds}
  +ap = {K.apart_front(G.shift(ts), zs, apart_back(G.shift(W.feet(ps)), List.append(&2, G.Tile, G.shift(ts), zs), h)) : Yes(G.apart(G.shift(ts)))}
  K.not_there(0n, 1n, ts, gx, gy, ap, {==}, {==}, under(3n, ts, kx, ky, gx, gy, k,
    full3(W.around_all(ps, b), kx, ky, gx, gy,
      around_in(ps, b, kx, ky, K.in_box(0n, ts, kx, ky, under(3n, ts, kx, ky, kx, ky, k, K.both(M.inside(kx, kx, 3n), M.inside(ky, ky, 3n), near_in(kx), near_in(ky))))),
      around_in(ps, b, 2n+kx, 2n+ky, K.in_box(0n, ts, 2n+kx, 2n+ky, under(3n, ts, kx, ky, 2n+kx, 2n+ky, k, K.both(M.inside(2n+kx, kx, 3n), M.inside(2n+ky, ky, 3n), last_in(kx), last_in(ky))))),
      around_in(ps, b, gx, gy, K.in_box(1n, ts, gx, gy, g)), small)), g)

def twelve_go(+ps: +List<W.Pipes>, +ts: +List<G.Tile>, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, k: Kept(Rs.disassembling(), ps, ts, ins, outs, grid), +small: Yes(Nat.is_lt(F.area_of(W.around_all(ps, GL.bounds(ts))), 12n))) -> Empty:
  (a, k1) = k
  (+kn, mk) = a
  (b, k2) = k1
  (c, d) = k2
  (pw, nd) = c
  (+h, pp) = d
  +fed = {disassembler_in(ts, kn, mk) : Fed(3n, ts)}
  crowded12(ps, ts, rest_of(ts, ins, outs, grid), fed, node(3n, ts, grid, fed, pw, nd), h, small)

def ended12(b: Bool, +n: Nat, e: {Nat.is_le(12n, n) == b : Bool}, f: Yes(Nat.is_lt(n, 12n)) -> Empty) -> Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(False{}), f(A.lt_of_le_false(12n, n, e)))

# EVERY PRINT OF DISASSEMBLERS HAS 12 TILES OR MORE.
law twelve:
  for +goal: Maybe<&2, Nat>
  for +want: R.Rate
  for +bs: +List<R.Rate>
  for +there: +List<R.Rate>
  for p: L.Plan
  for +n: Nat
  for +h: Yes(L.legal(L.Ask{Rs.disassembling(), [Rs.disassembler_mix()], Rs.disassembler_drinks(), goal, want, bs, there}, p, n))
  Yes(Nat.is_le(12n, area(p)))

def twelve(goal, want, bs, there, p, n, h):
  match p:
    case L.Plan{W.Wet{G.Design{G.Layout{+wide, +high, +ts}, +ins, +outs, +grid}, +ps, +ss}, +sorts}:
      +w = {W.Wet{G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, ps, ss} : W.Wet}
      +a = {L.Ask{Rs.disassembling(), [Rs.disassembler_mix()], Rs.disassembler_drinks(), goal, want, bs, there} : L.Ask}
      +dry = {GL.legal(L.dry(L.Plan{w, sorts}), GL.split(L.request(a), Nat.sub(n, 1n))) : Bool}
      +h1 = {K.right(L.marked(a, L.Plan{w, sorts}), W.plumbed(L.order(a), w, n) && dry, h) : Yes(W.plumbed(L.order(a), w, n) && dry)}
      ended12(Nat.is_le(12n, F.area_of(W.around_all(ps, GL.bounds(ts)))), F.area_of(W.around_all(ps, GL.bounds(ts))), {==}, small =>
        twelve_go(ps, ts, ins, outs, grid, kept(Rs.disassembling(), M.share(want, Nat.sub(n, 1n)), GL.shares(bs, Nat.sub(n, 1n)), ps, ss, wide, high, ts, ins, outs, grid, 1n, R.Rate{9n, 4n}, [13n], [],
          K.right(W.plumbed(L.order(a), w, n), dry, h1),
          K.left(W.laid(Rs.disassembler_drinks(), w), W.enough(Rs.disassembler_drinks(), ss, there, M.share(want, Nat.sub(n, 1n)), Nat.sub(n, 1n)), K.left(W.plumbed(L.order(a), w, n), dry, h1))), small))
