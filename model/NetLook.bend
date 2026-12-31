import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveLift.bend as Li
import ./FourUp.bend as U
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./NetKin.bend as K
import ./NetLand.bend as L
import ./NetPut.bend as Pu
import ./NetSeam.bend as N
import ./NetState.bend as S
import ./PhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# What an unloader sees of its neighbours in any print: a smelter of its rope with
# n of the ore, or a block that neither gives nor takes, such as an end.

# ---- What the plan says ----

def dull(got: Maybe<&2, S.Role>) -> Bool:
  match got:
    case Some{S.AnEnd{o}}:
      True{}
    case Some{S.AClaw{i}}:
      True{}
    case o:
      False{}

def known(+ks: +List<S.Role>, +rope: +List<Nat>, +to: Nat) -> Bool:
  (L.among(to, rope) && L.hits(L.Smelters{}, List.get(&2, S.Role, ks, to))) || dull(List.get(&2, S.Role, ks, to))

def crewed(+ks: +List<S.Role>, +rope: +List<Nat>, ws: +List<B.Way>) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{B.Way{to, dir}, r}:
      known(ks, rope, to) && crewed(ks, rope, r)

def known_go(b: Bool, +ks: +List<S.Role>, +rope: +List<Nat>, +to: Nat, +dir: Game.Rot, +a: Nat, +d: Game.Rot, +r: +List<B.Way>, +q: {(Nat.is_eq(to, a) && B.same_rot(dir, d)) == b : Bool}, +c: M.Yes(known(ks, rope, a)), +e: M.Yes(b || K.is_way(to, dir, r)),
  more: @h:M.Yes(K.is_way(to, dir, r)) -> M.Yes(known(ks, rope, to))) -> M.Yes(known(ks, rope, to)):
  match b:
    case True{}:
      %Equal.sym(Nat, to, a, A.eq_of_is_eq(to, a, L.and_l(Nat.is_eq(to, a), B.same_rot(dir, d), q))) : M.Yes(known(ks, rope, _))
      c
    case False{}:
      more(e)

def known_way(+ks: +List<S.Role>, +rope: +List<Nat>, ws: +List<B.Way>, +to: Nat, +dir: Game.Rot, +c: M.Yes(crewed(ks, rope, ws)), +e: M.Yes(K.is_way(to, dir, ws))) -> M.Yes(known(ks, rope, to)):
  match ws:
    case Nil{}:
      Empty.absurd(M.Yes(known(ks, rope, to)), A.false_true(e))
    case Con{B.Way{+a, +d}, +r}:
      known_go(Nat.is_eq(to, a) && B.same_rot(dir, d), ks, rope, to, dir, a, d, r, {==}, L.and_l(known(ks, rope, a), crewed(ks, rope, r), c), e, h => known_way(ks, rope, r, to, dir, L.and_r(known(ks, rope, a), crewed(ks, rope, r), c), h))

# ---- A smelter with n of the ore ----

def stat(+n: Nat, +p: B.Partner) -> B.Stat:
  B.Stat{U.partner_to(p), U.partner_dir(p), 1n+K.used(p), Nat.mul(3n, n), Bool.not(Nat.is_eq(n, 0n)), Nat.is_lt(n, 10n)}

def is_stat(o: En.Ore, +t: M.Timing, y: S.Stove, +near: +List<B.Way>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +to: Nat, +dir: Game.Rot, +u: Nat) ->
    {B.Stat{to, dir, 1n+u, B.load_of(Some{S.cell(N.Go{}, S.OnStove{y})}, En.item(o)), B.gives_at(Some{S.oven(t, near)}, Some{S.cell(N.Go{}, S.OnStove{y})}, En.item(o)),
      B.accepts(3n, parts, cells, Some{to}, Some{S.oven(t, near)}, Some{S.cell(N.Go{}, S.OnStove{y})}, dir, B.plain(me), En.item(o))} == stat(Pu.ore(o, y), B.Partner{to, dir, u}) : B.Stat}:
  match o y:
    case En.Coal{} S.Stove{+coal, +sand, +made, +prog, +turn, +left, +seen, +did, +from}:
      Equal.cong(Bool, B.Stat, z => B.Stat{to, dir, 1n+u, Nat.mul(3n, coal), Bool.not(Nat.is_eq(coal, 0n)), z}, B.taken(B.guard(Nat.is_lt(coal, 10n), B.Smelt{1n+coal, sand, made, prog, turn})), Nat.is_lt(coal, 10n), Pu.guard_is(Nat.is_lt(coal, 10n), B.Smelt{1n+coal, sand, made, prog, turn}))
    case En.Sand{} S.Stove{+coal, +sand, +made, +prog, +turn, +left, +seen, +did, +from}:
      Equal.cong(Bool, B.Stat, z => B.Stat{to, dir, 1n+u, Nat.mul(3n, sand), Bool.not(Nat.is_eq(sand, 0n)), z}, B.taken(B.guard(Nat.is_lt(sand, 10n), B.Smelt{coal, 1n+sand, made, prog, turn})), Nat.is_lt(sand, 10n), Pu.guard_is(Nat.is_lt(sand, 10n), B.Smelt{coal, 1n+sand, made, prog, turn}))

def stove_cell(+b: N.Beat, y: S.Stove) -> {S.cell(b, S.OnStove{y}) == S.cell(N.Go{}, S.OnStove{y}) : B.Cell}:
  match y:
    case S.Stove{coal, sand, made, prog, turn, left, seen, did, from}:
      {==}

# What the block at c sees from outside.
def face(+parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, p: B.Partner, part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>) -> B.Stat:
  match p:
    case B.Partner{+to, +dir, u}:
      +q = part
      +c = cell
      B.Stat{to, dir, 1n+u, B.load_of(c, item), B.gives_at(q, c, item), B.accepts(3n, parts, cells, Some{to}, q, c, dir, B.plain(me), item)}

def look_face(+parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, p: B.Partner) -> {face(parts, cells, me, item, p, List.get(&2, B.Part, parts, U.partner_to(p)), List.get(&2, B.Cell, cells, U.partner_to(p))) == U.look(parts, cells, me, item, p) : B.Stat}:
  match p:
    case B.Partner{+to, +dir, u}:
      {==}

def face_as(+parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, +p: B.Partner, +q: B.Part, +c: B.Cell, +eq: {List.get(&2, B.Part, parts, U.partner_to(p)) == Some{q} : Maybe<&2, B.Part>}, +ec: {List.get(&2, B.Cell, cells, U.partner_to(p)) == Some{c} : Maybe<&2, B.Cell>}) ->
    {U.look(parts, cells, me, item, p) == face(parts, cells, me, item, p, Some{q}, Some{c}) : B.Stat}:
  %look_face(parts, cells, me, item, p) : {_ == face(parts, cells, me, item, p, Some{q}, Some{c}) : B.Stat}
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, U.partner_to(p)), Some{q}, eq) : {face(parts, cells, me, item, p, _, List.get(&2, B.Cell, cells, U.partner_to(p))) == face(parts, cells, me, item, p, Some{q}, Some{c}) : B.Stat}
  %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, cells, U.partner_to(p)), Some{c}, ec) : {face(parts, cells, me, item, p, Some{q}, _) == face(parts, cells, me, item, p, Some{q}, Some{c}) : B.Stat}
  {==}

def stove_stat(+o: En.Ore, +t: M.Timing, +y: S.Stove, +near: +List<B.Way>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, p: B.Partner) -> {face(parts, cells, me, En.item(o), p, Some{S.oven(t, near)}, Some{S.cell(N.Go{}, S.OnStove{y})}) == stat(Pu.ore(o, y), p) : B.Stat}:
  match p:
    case B.Partner{+to, +dir, +u}:
      is_stat(o, t, y, near, parts, cells, me, to, dir, u)

# ---- What the look gives ----

def Smelter(+o: En.Ore, +zs: +List<S.Spot>, +rope: +List<Nat>, +p: B.Partner, +s: B.Stat) -> Data:
  Sigma<&2, &2, S.Stove, +y => M.Both(M.Yes(L.among(U.partner_to(p), rope)), M.Both({S.get(zs, U.partner_to(p)) == Some{S.OnStove{y}} : Maybe<&2, S.Spot>}, {s == stat(Pu.ore(o, y), p) : B.Stat}))>

def Dull(+s: B.Stat) -> Data:
  M.Both(M.No(B.gives_of(s)), M.No(B.takes_of(s)))

def View(+o: En.Ore, +zs: +List<S.Spot>, +rope: +List<Nat>, +p: B.Partner, +s: B.Stat) -> Data:
  Either<&2, &2, Smelter(o, zs, rope, p, s), Dull(s)>

def smelter_go(+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +zs: +List<S.Spot>, +me: Nat, +o: En.Ore, +rope: +List<Nat>, +p: B.Partner, +am: M.Yes(L.among(U.partner_to(p), rope)), +s: S.Spot, +g: {S.get(zs, U.partner_to(p)) == Some{s} : Maybe<&2, S.Spot>}, isk: Pu.Is_stove(s), f: S.Fitted(t, S.AStove{}, List.get(&2, B.Part, ps, U.partner_to(p)))) ->
    Smelter(o, zs, rope, p, U.look(ps, S.cells(b, zs), me, En.item(o), p)):
  (+y, +e) = isk
  (+q, (+gq, ft)) = f
  +g1 = {(%e : {S.get(zs, U.partner_to(p)) == Some{_} : Maybe<&2, S.Spot>}
    g) : {S.get(zs, U.partner_to(p)) == Some{S.OnStove{y}} : Maybe<&2, S.Spot>}}
  (y, (am, (g1, Equal.trans(B.Stat, U.look(ps, S.cells(b, zs), me, En.item(o), p), face(ps, S.cells(b, zs), me, En.item(o), p, Some{S.oven(t, S.near_of(q))}, Some{S.cell(N.Go{}, S.OnStove{y})}), stat(Pu.ore(o, y), p),
    face_as(ps, S.cells(b, zs), me, En.item(o), p, S.oven(t, S.near_of(q)), S.cell(N.Go{}, S.OnStove{y}), (%ft : {List.get(&2, B.Part, ps, U.partner_to(p)) == Some{_} : Maybe<&2, B.Part>}
      gq), (%stove_cell(b, y) : {List.get(&2, B.Cell, S.cells(b, zs), U.partner_to(p)) == Some{_} : Maybe<&2, B.Cell>}
      S.get_cell(b, zs, U.partner_to(p), S.OnStove{y}, g1))), stove_stat(o, t, y, S.near_of(q), ps, S.cells(b, zs), me, p)))))

def smelter_at(+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +zs: +List<S.Spot>, +me: Nat, +o: En.Ore, +rope: +List<Nat>, +p: B.Partner, +am: M.Yes(L.among(U.partner_to(p), rope)), sn: Pu.Seen(zs, U.partner_to(p), S.AStove{}), +f: S.Fitted(t, S.AStove{}, List.get(&2, B.Part, ps, U.partner_to(p)))) ->
    Smelter(o, zs, rope, p, U.look(ps, S.cells(b, zs), me, En.item(o), p)):
  (+s, (+g, k)) = sn
  smelter_go(t, ps, b, zs, me, o, rope, p, am, s, g, Pu.is_stove(s, k), f)

# ---- Blocks that do nothing ----

def shut(a: Bool, +c: B.Cell) -> M.No(B.taken(B.guard(a && False{}, c))):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def end_dull(i: M.Item, +b: N.Beat, x: S.Vat, +open: B.Sides, +near: +List<B.Way>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, p: B.Partner) -> Dull(face(parts, cells, me, i, p, Some{S.end_part(open, near)}, Some{S.cell(b, S.OnEnd{x})})):
  match i x p:
    case M.Coal{} S.Vat{En.Coal{}, +n, +take, +turn, seen} B.Partner{+to, +dir, u}:
      ({==}, shut(Nat.is_lt(Nat.add(n, 0n), 10n), B.Stock{0n, 1n+n, 0n, take, turn, Nil{}, 0n, False{}}))
    case M.Coal{} S.Vat{En.Sand{}, +n, +take, +turn, seen} B.Partner{+to, +dir, u}:
      ({==}, shut(Nat.is_lt(Nat.add(n, 0n), 10n), B.Stock{n, 1n+0n, 0n, take, turn, Nil{}, 0n, False{}}))
    case M.Sand{} S.Vat{En.Coal{}, +n, +take, +turn, seen} B.Partner{+to, +dir, u}:
      ({==}, shut(Nat.is_lt(Nat.add(n, 0n), 10n), B.Stock{1n+0n, n, 0n, take, turn, Nil{}, 0n, False{}}))
    case M.Sand{} S.Vat{En.Sand{}, +n, +take, +turn, seen} B.Partner{+to, +dir, u}:
      ({==}, shut(Nat.is_lt(Nat.add(n, 0n), 10n), B.Stock{1n+n, 0n, 0n, take, turn, Nil{}, 0n, False{}}))
    case M.Silicon{} S.Vat{En.Coal{}, +n, +take, +turn, seen} B.Partner{+to, +dir, u}:
      ({==}, shut(Nat.is_lt(Nat.add(n, 0n), 10n), B.Stock{0n, n, 1n+0n, take, turn, Nil{}, 0n, False{}}))
    case M.Silicon{} S.Vat{En.Sand{}, +n, +take, +turn, seen} B.Partner{+to, +dir, u}:
      ({==}, shut(Nat.is_lt(Nat.add(n, 0n), 10n), B.Stock{n, 0n, 1n+0n, take, turn, Nil{}, 0n, False{}}))
def claw_dull(i: M.Item, t: M.Timing, +j: M.Item, +b: N.Beat, x: S.Claw, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, p: B.Partner) -> Dull(face(parts, cells, me, i, p, Some{B.lifter_part(t, Some{j})}, Some{S.cell(b, S.OnClaw{x})})):
  match t x p:
    case M.Float{} S.Claw{item, time, last, qs, k, us, seen} B.Partner{+to, +dir, u}:
      ({==}, {==})
    case M.Nominal{} S.Claw{item, time, last, qs, k, us, seen} B.Partner{+to, +dir, u}:
      ({==}, {==})

def flag_claw(r: S.Role) -> Bool:
  match r:
    case S.AClaw{i}:
      True{}
    case o:
      False{}

def Is_claw(+s: S.Spot) -> Data:
  Sigma<&2, &2, S.Claw, +x => {s == S.OnClaw{x} : S.Spot}>

def is_claw(+i: M.Item, s: S.Spot, +e: {S.kind(s) == S.AClaw{i} : S.Role}) -> Is_claw(s):
  match s:
    case S.OnStove{+x}:
      Empty.absurd(Is_claw(S.OnStove{x}), A.false_true(Equal.cong(S.Role, Bool, z => flag_claw(z), S.kind(S.OnStove{x}), S.AClaw{i}, e)))
    case S.OnEnd{+x}:
      Empty.absurd(Is_claw(S.OnEnd{x}), A.false_true(Equal.cong(S.Role, Bool, z => flag_claw(z), S.kind(S.OnEnd{x}), S.AClaw{i}, e)))
    case S.OnLink{+x}:
      Empty.absurd(Is_claw(S.OnLink{x}), A.false_true(Equal.cong(S.Role, Bool, z => flag_claw(z), S.kind(S.OnLink{x}), S.AClaw{i}, e)))
    case S.OnSlab{+x}:
      Empty.absurd(Is_claw(S.OnSlab{x}), A.false_true(Equal.cong(S.Role, Bool, z => flag_claw(z), S.kind(S.OnSlab{x}), S.AClaw{i}, e)))
    case S.OnClaw{+x}:
      (x, {==})
    case S.OnGate{+f}:
      Empty.absurd(Is_claw(S.OnGate{f}), A.false_true(Equal.cong(S.Role, Bool, z => flag_claw(z), S.kind(S.OnGate{f}), S.AClaw{i}, e)))
    case S.OnBare{+nap}:
      Empty.absurd(Is_claw(S.OnBare{nap}), A.false_true(Equal.cong(S.Role, Bool, z => flag_claw(z), S.kind(S.OnBare{nap}), S.AClaw{i}, e)))
    case S.OnStill{}:
      Empty.absurd(Is_claw(S.OnStill{}), A.false_true(Equal.cong(S.Role, Bool, z => flag_claw(z), S.kind(S.OnStill{}), S.AClaw{i}, e)))

# The kind of a dull block.
def Bore(+k: S.Role) -> Data:
  Either<&2, &2, Sigma<&2, &2, En.Ore, +o => {k == S.AnEnd{o} : S.Role}>, Sigma<&2, &2, M.Item, +i => {k == S.AClaw{i} : S.Role}>>

def At(+got: Maybe<&2, S.Role>) -> Data:
  Sigma<&2, &2, S.Role, +k => M.Both({got == Some{k} : Maybe<&2, S.Role>}, Bore(k))>

def bore(got: Maybe<&2, S.Role>, +e: M.Yes(dull(got))) -> At(got):
  match got:
    case Some{S.AnEnd{+o}}:
      (S.AnEnd{o}, ({==}, Inl{(o, {==})}))
    case Some{S.AClaw{+i}}:
      (S.AClaw{i}, ({==}, Inr{(i, {==})}))
    case None{}:
      Empty.absurd(At(None{}), A.false_true(e))
    case Some{S.AStove{}}:
      Empty.absurd(At(Some{S.AStove{}}), A.false_true(e))
    case Some{S.ALink{+o}}:
      Empty.absurd(At(Some{S.ALink{o}}), A.false_true(e))
    case Some{S.ASlab{}}:
      Empty.absurd(At(Some{S.ASlab{}}), A.false_true(e))
    case Some{S.AGate{}}:
      Empty.absurd(At(Some{S.AGate{}}), A.false_true(e))
    case Some{S.ABare{}}:
      Empty.absurd(At(Some{S.ABare{}}), A.false_true(e))
    case Some{S.AStill{}}:
      Empty.absurd(At(Some{S.AStill{}}), A.false_true(e))

def dull_end(+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +zs: +List<S.Spot>, +me: Nat, +i: M.Item, +p: B.Partner, +o: En.Ore, +s: S.Spot, +g: {S.get(zs, U.partner_to(p)) == Some{s} : Maybe<&2, S.Spot>}, isk: Pu.Is_end(o, s), f: S.Fitted(t, S.AnEnd{o}, List.get(&2, B.Part, ps, U.partner_to(p)))) ->
    Dull(U.look(ps, S.cells(b, zs), me, i, p)):
  (+x, (+e, oo)) = isk
  (+q, (+gq, ft)) = f
  %Equal.sym(B.Stat, U.look(ps, S.cells(b, zs), me, i, p), face(ps, S.cells(b, zs), me, i, p, Some{S.end_part(S.open_of(q), S.near_of(q))}, Some{S.cell(b, S.OnEnd{x})}), face_as(ps, S.cells(b, zs), me, i, p, S.end_part(S.open_of(q), S.near_of(q)), S.cell(b, S.OnEnd{x}),
    (%ft : {List.get(&2, B.Part, ps, U.partner_to(p)) == Some{_} : Maybe<&2, B.Part>}
      gq), S.get_cell(b, zs, U.partner_to(p), S.OnEnd{x}, (%e : {S.get(zs, U.partner_to(p)) == Some{_} : Maybe<&2, S.Spot>}
      g)))) : Dull(_)
  end_dull(i, b, x, S.open_of(q), S.near_of(q), ps, S.cells(b, zs), me, p)

def dull_claw(+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +zs: +List<S.Spot>, +me: Nat, +i: M.Item, +p: B.Partner, +j: M.Item, +s: S.Spot, +g: {S.get(zs, U.partner_to(p)) == Some{s} : Maybe<&2, S.Spot>}, isk: Is_claw(s), f: S.Fitted(t, S.AClaw{j}, List.get(&2, B.Part, ps, U.partner_to(p)))) ->
    Dull(U.look(ps, S.cells(b, zs), me, i, p)):
  (+x, +e) = isk
  (+q, (+gq, ft)) = f
  %Equal.sym(B.Stat, U.look(ps, S.cells(b, zs), me, i, p), face(ps, S.cells(b, zs), me, i, p, Some{B.lifter_part(t, Some{j})}, Some{S.cell(b, S.OnClaw{x})}), face_as(ps, S.cells(b, zs), me, i, p, B.lifter_part(t, Some{j}), S.cell(b, S.OnClaw{x}),
    (%ft : {List.get(&2, B.Part, ps, U.partner_to(p)) == Some{_} : Maybe<&2, B.Part>}
      gq), S.get_cell(b, zs, U.partner_to(p), S.OnClaw{x}, (%e : {S.get(zs, U.partner_to(p)) == Some{_} : Maybe<&2, S.Spot>}
      g)))) : Dull(_)
  claw_dull(i, t, j, b, x, ps, S.cells(b, zs), me, p)

def dull_seen_end(+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +zs: +List<S.Spot>, +me: Nat, +i: M.Item, +p: B.Partner, +o: En.Ore, sn: Pu.Seen(zs, U.partner_to(p), S.AnEnd{o}), +f: S.Fitted(t, S.AnEnd{o}, List.get(&2, B.Part, ps, U.partner_to(p)))) -> Dull(U.look(ps, S.cells(b, zs), me, i, p)):
  (+s, (+g, k)) = sn
  dull_end(t, ps, b, zs, me, i, p, o, s, g, Pu.is_end(o, s, k), f)

def dull_seen_claw(+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +zs: +List<S.Spot>, +me: Nat, +i: M.Item, +p: B.Partner, +j: M.Item, sn: Pu.Seen(zs, U.partner_to(p), S.AClaw{j}), +f: S.Fitted(t, S.AClaw{j}, List.get(&2, B.Part, ps, U.partner_to(p)))) -> Dull(U.look(ps, S.cells(b, zs), me, i, p)):
  (+s, (+g, k)) = sn
  dull_claw(t, ps, b, zs, me, i, p, j, s, g, is_claw(j, s, k), f)

def dull_at(+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +zs: +List<S.Spot>, +me: Nat, +i: M.Item, +p: B.Partner, +fits: S.Fits(t, S.kinds(zs), ps), +k: S.Role, +e: {List.get(&2, S.Role, S.kinds(zs), U.partner_to(p)) == Some{k} : Maybe<&2, S.Role>}, h: Bore(k)) ->
    Dull(U.look(ps, S.cells(b, zs), me, i, p)):
  match h:
    case Inl{y}:
      (+o, +q) = y
      +e1 = {(%q : {List.get(&2, S.Role, S.kinds(zs), U.partner_to(p)) == Some{_} : Maybe<&2, S.Role>}
        e) : {List.get(&2, S.Role, S.kinds(zs), U.partner_to(p)) == Some{S.AnEnd{o}} : Maybe<&2, S.Role>}}
      dull_seen_end(t, ps, b, zs, me, i, p, o, Pu.seen(zs, U.partner_to(p), S.AnEnd{o}, e1), S.fit_get(t, S.kinds(zs), ps, U.partner_to(p), S.AnEnd{o}, fits, e1))
    case Inr{y}:
      (+j, +q) = y
      +e1 = {(%q : {List.get(&2, S.Role, S.kinds(zs), U.partner_to(p)) == Some{_} : Maybe<&2, S.Role>}
        e) : {List.get(&2, S.Role, S.kinds(zs), U.partner_to(p)) == Some{S.AClaw{j}} : Maybe<&2, S.Role>}}
      dull_seen_claw(t, ps, b, zs, me, i, p, j, Pu.seen(zs, U.partner_to(p), S.AClaw{j}, e1), S.fit_get(t, S.kinds(zs), ps, U.partner_to(p), S.AClaw{j}, fits, e1))

# Any item: this neighbour neither gives it nor takes it.
law dulls:
  for +t: M.Timing
  for +ps: +List<B.Part>
  for +b: N.Beat
  for +zs: +List<S.Spot>
  for +me: Nat
  for +i: M.Item
  for +p: B.Partner
  for +fits: S.Fits(t, S.kinds(zs), ps)
  for +e: M.Yes(dull(List.get(&2, S.Role, S.kinds(zs), U.partner_to(p))))
  Dull(U.look(ps, S.cells(b, zs), me, i, p))

def dulls_go(+t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +zs: +List<S.Spot>, +me: Nat, +i: M.Item, +p: B.Partner, +fits: S.Fits(t, S.kinds(zs), ps), h: At(List.get(&2, S.Role, S.kinds(zs), U.partner_to(p)))) -> Dull(U.look(ps, S.cells(b, zs), me, i, p)):
  (+k, (+e, r)) = h
  dull_at(t, ps, b, zs, me, i, p, fits, k, e, r)

def dulls(t, ps, b, zs, me, i, p, fits, e):
  dulls_go(t, ps, b, zs, me, i, p, fits, bore(List.get(&2, S.Role, S.kinds(zs), U.partner_to(p)), e))

def view_go(x: Bool, +t: M.Timing, +ps: +List<B.Part>, +b: N.Beat, +zs: +List<S.Spot>, +me: Nat, +o: En.Ore, +rope: +List<Nat>, +p: B.Partner, +fits: S.Fits(t, S.kinds(zs), ps),
  +q: {(L.among(U.partner_to(p), rope) && L.hits(L.Smelters{}, List.get(&2, S.Role, S.kinds(zs), U.partner_to(p)))) == x : Bool}, +e: M.Yes(x || dull(List.get(&2, S.Role, S.kinds(zs), U.partner_to(p))))) -> View(o, zs, rope, p, U.look(ps, S.cells(b, zs), me, En.item(o), p)):
  match x:
    case True{}:
      +e1 = {L.hits_is(L.Smelters{}, List.get(&2, S.Role, S.kinds(zs), U.partner_to(p)), L.and_r(L.among(U.partner_to(p), rope), L.hits(L.Smelters{}, List.get(&2, S.Role, S.kinds(zs), U.partner_to(p))), q)) : {List.get(&2, S.Role, S.kinds(zs), U.partner_to(p)) == Some{S.AStove{}} : Maybe<&2, S.Role>}}
      Inl{smelter_at(t, ps, b, zs, me, o, rope, p, L.and_l(L.among(U.partner_to(p), rope), L.hits(L.Smelters{}, List.get(&2, S.Role, S.kinds(zs), U.partner_to(p))), q), Pu.seen(zs, U.partner_to(p), S.AStove{}, e1), S.fit_get(t, S.kinds(zs), ps, U.partner_to(p), S.AStove{}, fits, e1))}
    case False{}:
      Inr{dulls(t, ps, b, zs, me, En.item(o), p, fits, e)}

law views:
  for +t: M.Timing
  for +ps: +List<B.Part>
  for +b: N.Beat
  for +zs: +List<S.Spot>
  for +me: Nat
  for +o: En.Ore
  for +rope: +List<Nat>
  for +ws: +List<B.Way>
  for +qs: +List<B.Partner>
  for +p: B.Partner
  for +fits: S.Fits(t, S.kinds(zs), ps)
  for +c: M.Yes(crewed(S.kinds(zs), rope, ws))
  for +w: M.Yes(K.ways(ws, qs))
  for m: U.Of(p, qs)
  View(o, zs, rope, p, U.look(ps, S.cells(b, zs), me, En.item(o), p))

def views(t, ps, b, zs, me, o, rope, ws, qs, p, fits, c, w, m):
  view_go(L.among(U.partner_to(p), rope) && L.hits(L.Smelters{}, List.get(&2, S.Role, S.kinds(zs), U.partner_to(p))), t, ps, b, zs, me, o, rope, p, fits, {==},
    known_way(S.kinds(zs), rope, ws, U.partner_to(p), U.partner_dir(p), c, K.ways_of(ws, p, qs, w, m)))
