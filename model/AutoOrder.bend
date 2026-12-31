import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./AutoAny.bend as An
import ./AutoCaps.bend as Ca
import ./AutoDoor.bend as D
import ./AutoDress.bend as Ds
import ./AutoGauge.bend as Ga
import ./AutoKeep.bend as Kp
import ./AutoPlan.bend as Pl
import ./AutoSites.bend as Si
import ./AutoSpot.bend as Sp
import ./AutoStart.bend as Sa
import ./AutoState.bend as S
import ./AutoTally.bend as Ta
import ./AutoTie.bend as Ti
import ./Blocks.bend as B
import ./Built.bend as Bu
import ./Calm.bend as C
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M

# What Auto checks of a print holds for every order in which its blocks may have been
# built, if it holds for the order of the file (checks_in): the order matters only through
# which blocks are in it, how often, and how many there are.

def born_at_in(+bl: B.Block, +b: B.Part, x: Sp.Spot, +old: +List<Nat>, +new: +List<Nat>, +i: Nat, +e: {L.count(old, i) == L.count(new, i) : Nat}, +h: M.Yes(Sa.born_at(bl, b, x, old, i))) -> M.Yes(Sa.born_at(bl, b, x, new, i)):
  match x:
    case Sp.Melt{+fresh, +did, +out, +gg, +coal, +sand, +made, +steps, +rest}:
      %e : M.Yes(Sa.smelts(bl) && Nat.is_eq(_, 1n))
      h
    case Sp.Head{+fresh, +item, +quick, +due, +hh}:
      %e : M.Yes(Sa.belted(bl) && Nat.is_eq(_, 1n))
      h
    case Sp.Drain{+fresh, +quick, +side, +due, +s}:
      %e : M.Yes(Sa.belted(bl) && Nat.is_eq(_, 1n))
      h
    case Sp.Idle{+fresh}:
      %e : M.Yes(((Sa.belted(bl) && Sp.is_track(b)) || (Sa.dull(bl) && Sp.is_end(b))) && Nat.is_eq(_, 1n))
      h
    case Sp.Rest{}:
      %e : M.Yes(Sa.quiet(bl) && Nat.is_eq(_, 0n))
      h

def born_in(tl: +List<B.Tile>, bs: +List<B.Part>, ks: +List<Sp.Spot>, +old: +List<Nat>, +new: +List<Nat>, +i: Nat, +so: M.Yes(L.shuffled(new, old)), +h: M.Yes(Sa.born(tl, bs, ks, old, i))) -> M.Yes(Sa.born(tl, bs, ks, new, i)):
  match tl bs ks:
    case Con{+q, +qr} Con{+b, +br} Con{+k, +kr}:
      +a = Sa.born_at(B.block_of(q), b, k, old, i)
      +r = Sa.born(qr, br, kr, old, 1n+i)
      M.joined(Sa.born_at(B.block_of(q), b, k, new, i), Sa.born(qr, br, kr, new, 1n+i),
        born_at_in(B.block_of(q), b, k, old, new, i, Equal.sym(Nat, L.count(new, i), L.count(old, i), Bu.count_same(new, old, i, so)), M.left(a, r, h)),
        born_in(qr, br, kr, old, new, 1n+i, so, M.right(a, r, h)))
    case Nil{} Nil{} Nil{}:
      {==}
    case Nil{} Nil{} Con{+k, +kr}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case Nil{} Con{+b, +br} Nil{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case Nil{} Con{+b, +br} Con{+k, +kr}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case Con{+q, +qr} Nil{} Nil{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case Con{+q, +qr} Nil{} Con{+k, +kr}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case Con{+q, +qr} Con{+b, +br} Nil{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))

# ---- Every block in the order has a use ----

def one_known(same: Bool, +x: Nat, +j: Nat, +r: +List<Nat>, +ks: +List<Sp.Spot>, +e: {Nat.is_eq(x, j) == same : Bool}, +g: M.Yes(S.known(ks, x)), o: I.covers(1n, Nat.add(M.ones(same), L.count(r, j))), more: I.covers(1n, L.count(r, j)) -> M.Yes(S.known(ks, j))) -> M.Yes(S.known(ks, j)):
  match same:
    case True{}:
      %A.eq_of_is_eq(x, j, e) : M.Yes(S.known(ks, _))
      g
    case False{}:
      more(o)

def known_in(ys: +List<Nat>, +j: Nat, +ks: +List<Sp.Spot>, +a: M.Yes(Sa.dues(ys, ks)), o: I.covers(1n, L.count(ys, j))) -> M.Yes(S.known(ks, j)):
  match ys:
    case Nil{}:
      Empty.absurd(M.Yes(S.known(ks, j)), o)
    case Con{+x, +r}:
      one_known(Nat.is_eq(x, j), x, j, r, ks, {==}, M.left(S.known(ks, x), Sa.dues(r, ks), a), o, y => known_in(r, j, ks, M.right(S.known(ks, x), Sa.dues(r, ks), a), y))

def dues_go(xs: +List<Nat>, +all: +List<Nat>, +ys: +List<Nat>, +ks: +List<Sp.Spot>, o: C.In(xs, all), +w: M.Yes(L.within(xs, all, ys)), +a: M.Yes(Sa.dues(ys, ks))) -> M.Yes(Sa.dues(xs, ks)):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      (i, more) = o
      M.joined(S.known(ks, x), Sa.dues(r, ks), known_in(ys, x, ks, a, (%A.eq_of_is_eq(L.count(all, x), L.count(ys, x), M.left(Nat.is_eq(L.count(all, x), L.count(ys, x)), L.within(r, all, ys), w)) : I.covers(1n, _); i)),
        dues_go(r, all, ys, ks, more, M.right(Nat.is_eq(L.count(all, x), L.count(ys, x)), L.within(r, all, ys), w), a))

def dues_in(+old: +List<Nat>, +new: +List<Nat>, +ks: +List<Sp.Spot>, +so: M.Yes(L.shuffled(new, old)), +a: M.Yes(Sa.dues(old, ks))) -> M.Yes(Sa.dues(new, ks)):
  dues_go(new, new, old, ks, C.in_self(new), M.left(L.within(new, new, old), L.within(old, old, new), so), a)

def ready_in(+p: Pl.Plan, +old: +List<Nat>, +new: +List<Nat>, +top: Nat, +n: Nat, +l: M.Listed(n, old), +so: M.Yes(L.shuffled(new, old)), +h: M.Yes(Sa.ready(p, old, top))) -> M.Yes(Sa.ready(p, new, top)):
  +r = Nat.is_eq(Ta.sum(Sa.starts(Pl.p_kinds(p)), Ta.Yet{}), Pl.p_k(p)) && Nat.is_eq(Ta.sum(Sa.starts(Pl.p_kinds(p)), Ta.Did{}), 0n)
  +v = Sa.outs_new(Pl.p_outs(p), Sa.starts(Pl.p_kinds(p)))
  +g = {M.right(Sa.dues(old, Pl.p_kinds(p)), v && (Nat.is_le(M.len(old), top) && r), h) : M.Yes(v && (Nat.is_le(M.len(old), top) && r))}
  M.joined(Sa.dues(new, Pl.p_kinds(p)), v && (Nat.is_le(M.len(new), top) && r), dues_in(old, new, Pl.p_kinds(p), so, M.left(Sa.dues(old, Pl.p_kinds(p)), v && (Nat.is_le(M.len(old), top) && r), h)),
    (%Equal.sym(Nat, M.len(new), M.len(old), Bu.len_same(new, old, n, so, l)) : M.Yes(v && (Nat.is_le(_, top) && r))
      g))

law checks_in:
  for +places: +List<B.Tile>
  for +bs: +List<B.Part>
  for +ns: +List<Pl.Ways>
  for +ks: +List<Sp.Spot>
  for +outs: +List<Nat>
  for +enc: Maybe<&2, Nat>
  for +dic: Game.Rot
  for +bac: Nat
  for +ens: Maybe<&2, Nat>
  for +dis: Game.Rot
  for +bas: Nat
  for +jc: Nat
  for +qc: Bool
  for +js: Nat
  for +qs: Bool
  for +k: Nat
  for +top: Nat
  for +old: +List<Nat>
  for +new: +List<Nat>
  for +n: Nat
  for +l: M.Listed(n, old)
  for +so: M.Yes(L.shuffled(new, old))
  for +h: M.Yes(Kp.checks(places, bs, ns, ks, old, outs, enc, dic, bac, ens, dis, bas, jc, qc, js, qs, k, top))
  M.Yes(Kp.checks(places, bs, ns, ks, new, outs, enc, dic, bac, ens, dis, bas, jc, qc, js, qs, k, top))

def checks_in(places, bs, ns, ks, outs, enc, dic, bac, ens, dis, bas, jc, qc, js, qs, k, top, old, new, n, l, so, h):
  +u = (Kp.lead_ok(List.get(&2, Sp.Spot, ks, jc), M.Coal{}, qc) && (Kp.lead_ok(List.get(&2, Sp.Spot, ks, js), M.Sand{}, qs) && (Ti.solo(ks, jc, M.Coal{}) && (Ti.solo(ks, js, M.Sand{}) && (Pl.line_ok(k, M.Coal{}, qc) && (Pl.line_ok(k, M.Sand{}, qs) && (Pl.every(Pl.Feeds{jc, M.Coal{}}, D.ends(bs, enc, dic, B.supply(bac), M.Coal{})) && (Pl.every(Pl.Feeds{js, M.Sand{}}, D.ends(bs, ens, dis, B.supply(bas), M.Sand{})) && (Pl.some(Pl.Opens{jc, False{}}, D.ends(bs, enc, dic, B.supply(bac), M.Coal{})) && (Pl.some(Pl.Opens{js, False{}}, D.ends(bs, ens, dis, B.supply(bas), M.Sand{})) && (Kp.few_ok(outs, ks) && (Nat.is_le(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, B.Part, bs))) && (Nat.is_eq(Ca.melts(ks), k) && (Nat.is_le(1n+k, Pl.brim(k, M.Coal{})) && (Nat.is_le(1n+k, Pl.brim(k, M.Sand{})) && (Ga.room_ok(Pl.Plan{bs, ns, ks, outs, Pl.Gate{enc, dic, bac, jc, qc}, Pl.Gate{ens, dis, bas, js, qs}, k}, M.Coal{}) && (Ga.room_ok(Pl.Plan{bs, ns, ks, outs, Pl.Gate{enc, dic, bac, jc, qc}, Pl.Gate{ens, dis, bas, js, qs}, k}, M.Sand{}) && (An.outs_ok(outs, ks)))))))))))))))))))
  +h1 = {M.right(Ds.plain_all(places, places), Si.fits(Pl.Plan{bs, ns, ks, outs, Pl.Gate{enc, dic, bac, jc, qc}, Pl.Gate{ens, dis, bas, js, qs}, k}, bs, ns, ks, 0n) && (Sa.born(places, bs, ks, old, 0n) && (Sa.ready(Pl.Plan{bs, ns, ks, outs, Pl.Gate{enc, dic, bac, jc, qc}, Pl.Gate{ens, dis, bas, js, qs}, k}, old, 1n+top) && u)), h) : M.Yes(Si.fits(Pl.Plan{bs, ns, ks, outs, Pl.Gate{enc, dic, bac, jc, qc}, Pl.Gate{ens, dis, bas, js, qs}, k}, bs, ns, ks, 0n) && (Sa.born(places, bs, ks, old, 0n) && (Sa.ready(Pl.Plan{bs, ns, ks, outs, Pl.Gate{enc, dic, bac, jc, qc}, Pl.Gate{ens, dis, bas, js, qs}, k}, old, 1n+top) && u)))}
  +h2 = {M.right(Si.fits(Pl.Plan{bs, ns, ks, outs, Pl.Gate{enc, dic, bac, jc, qc}, Pl.Gate{ens, dis, bas, js, qs}, k}, bs, ns, ks, 0n), Sa.born(places, bs, ks, old, 0n) && (Sa.ready(Pl.Plan{bs, ns, ks, outs, Pl.Gate{enc, dic, bac, jc, qc}, Pl.Gate{ens, dis, bas, js, qs}, k}, old, 1n+top) && u), h1) : M.Yes(Sa.born(places, bs, ks, old, 0n) && (Sa.ready(Pl.Plan{bs, ns, ks, outs, Pl.Gate{enc, dic, bac, jc, qc}, Pl.Gate{ens, dis, bas, js, qs}, k}, old, 1n+top) && u))}
  +h3 = {M.right(Sa.born(places, bs, ks, old, 0n), Sa.ready(Pl.Plan{bs, ns, ks, outs, Pl.Gate{enc, dic, bac, jc, qc}, Pl.Gate{ens, dis, bas, js, qs}, k}, old, 1n+top) && u, h2) : M.Yes(Sa.ready(Pl.Plan{bs, ns, ks, outs, Pl.Gate{enc, dic, bac, jc, qc}, Pl.Gate{ens, dis, bas, js, qs}, k}, old, 1n+top) && u)}
  M.joined(Ds.plain_all(places, places), Si.fits(Pl.Plan{bs, ns, ks, outs, Pl.Gate{enc, dic, bac, jc, qc}, Pl.Gate{ens, dis, bas, js, qs}, k}, bs, ns, ks, 0n) && (Sa.born(places, bs, ks, new, 0n) && (Sa.ready(Pl.Plan{bs, ns, ks, outs, Pl.Gate{enc, dic, bac, jc, qc}, Pl.Gate{ens, dis, bas, js, qs}, k}, new, 1n+top) && u)), M.left(Ds.plain_all(places, places), Si.fits(Pl.Plan{bs, ns, ks, outs, Pl.Gate{enc, dic, bac, jc, qc}, Pl.Gate{ens, dis, bas, js, qs}, k}, bs, ns, ks, 0n) && (Sa.born(places, bs, ks, old, 0n) && (Sa.ready(Pl.Plan{bs, ns, ks, outs, Pl.Gate{enc, dic, bac, jc, qc}, Pl.Gate{ens, dis, bas, js, qs}, k}, old, 1n+top) && u)), h),
    M.joined(Si.fits(Pl.Plan{bs, ns, ks, outs, Pl.Gate{enc, dic, bac, jc, qc}, Pl.Gate{ens, dis, bas, js, qs}, k}, bs, ns, ks, 0n), Sa.born(places, bs, ks, new, 0n) && (Sa.ready(Pl.Plan{bs, ns, ks, outs, Pl.Gate{enc, dic, bac, jc, qc}, Pl.Gate{ens, dis, bas, js, qs}, k}, new, 1n+top) && u), M.left(Si.fits(Pl.Plan{bs, ns, ks, outs, Pl.Gate{enc, dic, bac, jc, qc}, Pl.Gate{ens, dis, bas, js, qs}, k}, bs, ns, ks, 0n), Sa.born(places, bs, ks, old, 0n) && (Sa.ready(Pl.Plan{bs, ns, ks, outs, Pl.Gate{enc, dic, bac, jc, qc}, Pl.Gate{ens, dis, bas, js, qs}, k}, old, 1n+top) && u), h1),
      M.joined(Sa.born(places, bs, ks, new, 0n), Sa.ready(Pl.Plan{bs, ns, ks, outs, Pl.Gate{enc, dic, bac, jc, qc}, Pl.Gate{ens, dis, bas, js, qs}, k}, new, 1n+top) && u, born_in(places, bs, ks, old, new, 0n, so, M.left(Sa.born(places, bs, ks, old, 0n), Sa.ready(Pl.Plan{bs, ns, ks, outs, Pl.Gate{enc, dic, bac, jc, qc}, Pl.Gate{ens, dis, bas, js, qs}, k}, old, 1n+top) && u, h2)),
        M.joined(Sa.ready(Pl.Plan{bs, ns, ks, outs, Pl.Gate{enc, dic, bac, jc, qc}, Pl.Gate{ens, dis, bas, js, qs}, k}, new, 1n+top), u, ready_in(Pl.Plan{bs, ns, ks, outs, Pl.Gate{enc, dic, bac, jc, qc}, Pl.Gate{ens, dis, bas, js, qs}, k}, old, new, 1n+top, n, l, so, M.left(Sa.ready(Pl.Plan{bs, ns, ks, outs, Pl.Gate{enc, dic, bac, jc, qc}, Pl.Gate{ens, dis, bas, js, qs}, k}, old, 1n+top), u, h3)), M.right(Sa.ready(Pl.Plan{bs, ns, ks, outs, Pl.Gate{enc, dic, bac, jc, qc}, Pl.Gate{ens, dis, bas, js, qs}, k}, old, 1n+top), u, h3)))))
