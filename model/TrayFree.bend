import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./Game.bend as Game
import ./Handover.bend as H
import ./Machine.bend as M

# A plastanium conveyor that loads is faced by no plastanium conveyor placed before it. Chain.loads_face says that it
# faces one itself. So of two that face each other at most one loads, and of Chain's steps into a plastanium conveyor
# only those into a loading one are real. The same road as Chain's docks_ok, with another thing to keep.

def Yes(b: Bool) -> Data:
  M.Yes(b)

# Block k is faced by no plastanium conveyor before it.
def unfaced(+ts: +List<B.Tile>, +t: B.Tile, +k: Nat) -> Bool:
  Bool.not(B.faced(B.near(ts, 0n, t), ts, k))

def calm(+ts: +List<B.Tile>, m: Maybe<&2, B.Tile>, +k: Nat, d: B.Dock) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{+t}:
      H.imp(B.loads(d), unfaced(ts, t, k))

def calms(ds: +List<B.Dock>, qs: +List<B.Tile>, +k: Nat, +ts: +List<B.Tile>) -> Bool:
  match ds qs:
    case Con{d, r} Con{t, s}:
      calm(ts, Some{t}, k, d) && calms(r, s, 1n+k, ts)
    case _ _:
      True{}

def hauls_calm(qs: +List<B.Tile>, +k: Nat, +ts: +List<B.Tile>) -> Yes(calms(B.hauls(qs), qs, k, ts)):
  match qs:
    case Nil{}:
      {==}
    case Con{t, r}:
      hauls_calm(r, 1n+k, ts)

def calms_set(ds: +List<B.Dock>, qs: +List<B.Tile>, i: Nat, +k: Nat, +d: B.Dock, +ts: +List<B.Tile>, +h: Yes(calms(ds, qs, k, ts)), +n: Yes(calm(ts, List.get(&2, B.Tile, qs, i), Nat.add(i, k), d))) ->
    Yes(calms(List.set(&2, B.Dock, ds, i, d), qs, k, ts)):
  match ds qs i:
    case Nil{} Nil{} 0n:
      {==}
    case Nil{} Nil{} 1n+j:
      {==}
    case Nil{} Con{t, s} 0n:
      {==}
    case Nil{} Con{t, s} 1n+j:
      {==}
    case Con{x, r} Nil{} 0n:
      {==}
    case Con{x, r} Nil{} 1n+j:
      {==}
    case Con{+x, +r} Con{+t, +s} 0n:
      M.joined(calm(ts, Some{t}, k, d), calms(r, s, 1n+k, ts), n, M.right(calm(ts, Some{t}, k, x), calms(r, s, 1n+k, ts), h))
    case Con{+x, +r} Con{+t, +s} 1n++j:
      M.joined(calm(ts, Some{t}, k, x), calms(List.set(&2, B.Dock, r, j, d), s, 1n+k, ts), M.left(calm(ts, Some{t}, k, x), calms(r, s, 1n+k, ts), h),
        calms_set(r, s, j, 1n+k, d, ts, M.right(calm(ts, Some{t}, k, x), calms(r, s, 1n+k, ts), h),
          (%Equal.sym(Nat, Nat.add(j, 1n+k), 1n+Nat.add(j, k), A.add_succ(j, k)) : Yes(calm(ts, List.get(&2, B.Tile, s, j), _, d)) n)))

def calm_get(ds: +List<B.Dock>, qs: +List<B.Tile>, i: Nat, +k: Nat, +t: B.Tile, +ts: +List<B.Tile>, +h: Yes(calms(ds, qs, k, ts)), +e: C.At(qs, i, t)) ->
    Yes(calm(ts, Some{t}, Nat.add(i, k), B.dock_get(List.get(&2, B.Dock, ds, i)))):
  match ds qs i:
    case Nil{} qs 0n:
      {==}
    case Nil{} qs 1n+j:
      {==}
    case Con{+x, r} Nil{} 0n:
      Empty.absurd(Yes(calm(ts, Some{t}, k, x)), C.no_some(t, e))
    case Con{x, +r} Nil{} 1n++j:
      Empty.absurd(Yes(calm(ts, Some{t}, 1n+Nat.add(j, k), B.dock_get(List.get(&2, B.Dock, r, j)))), C.no_some(t, e))
    case Con{+x, +r} Con{+u, +s} 0n:
      %e : Yes(calm(ts, _, k, x))
      M.left(calm(ts, Some{u}, k, x), calms(r, s, 1n+k, ts), h)
    case Con{+x, +r} Con{+u, +s} 1n++j:
      %A.add_succ(j, k) : Yes(calm(ts, Some{t}, _, B.dock_get(List.get(&2, B.Dock, r, j))))
      calm_get(r, s, j, 1n+k, t, ts, M.right(calm(ts, Some{u}, k, x), calms(r, s, 1n+k, ts), h), e)

# ---- Who faces it before k faces it later on too ----

def widen(a: Bool, b: Bool, +c: Bool, -r: Bool, -s: Bool, h: Yes((a && c) || r), f: Yes(a) -> Yes(b), g: Yes(r) -> Yes(s)) -> Yes((b && c) || s):
  match a b:
    case True{} True{}:
      C.or_do(c, r, Yes(c || s), h, x => C.or_l(c, s, x), x => C.or_r(c, s, g(x)))
    case True{} False{}:
      Empty.absurd(Yes(s), M.clash(f({==})))
    case False{} True{}:
      C.or_r(c, s, g(h))
    case False{} False{}:
      g(h)

def faced_on(ws: +List<B.Way>, +ts: +List<B.Tile>, +k: Nat, +p: Nat, +l: Yes(Nat.is_lt(k, p)), h: Yes(B.faced(ws, ts, k))) -> Yes(B.faced(ws, ts, p)):
  match ws:
    case Nil{}:
      h
    case Con{B.Way{+to, +dir}, +rest}:
      widen(Nat.is_lt(to, k), Nat.is_lt(to, p), B.is_tray(ts, Some{to}) && B.turned(B.rot_at(ts, Some{to}), B.back(dir)), B.faced(rest, ts, k), B.faced(rest, ts, p), h,
        x => A.lt_trans(to, k, p, x, l), y => faced_on(rest, ts, k, p, l, y))

def not_on(a: Bool, b: Bool, f: Yes(a) -> Yes(b), h: Yes(Bool.not(b))) -> Yes(Bool.not(a)):
  match a b:
    case False{} b:
      {==}
    case True{} True{}:
      h
    case True{} False{}:
      Empty.absurd(Yes(False{}), M.clash(f({==})))

def picked(straight: Bool, front: Bool, behind: Bool, free: Bool, -z: Bool, k: Yes(free) -> Yes(z)) -> Yes(H.imp(B.loads(B.choose_dock(straight, front, behind, free)), z)):
  match straight front behind free:
    case False{} front behind free:
      {==}
    case True{} True{} behind True{}:
      k({==})
    case True{} True{} behind False{}:
      {==}
    case True{} False{} True{} free:
      {==}
    case True{} False{} False{} free:
      {==}

def new_in(+ts: +List<B.Tile>, +ws: +List<B.Way>, +rot: Game.Rot, +placed: Nat, +docks: +List<B.Dock>, +k: Nat, +l: Yes(Nat.is_lt(k, placed))) -> Yes(H.imp(B.loads(B.new_dock(ts, ws, rot, placed, docks)), Bool.not(B.faced(ws, ts, k)))):
  +o = B.beside(ws, B.back(rot), placed)
  +behind = B.blend_back(ts, docks, o, rot)
  +a = Bool.not(behind) || (B.is_tray(ts, o) && B.unloads(B.dock_at(docks, o)))
  picked(Bool.not(B.blend_side(ts, docks, B.beside(ws, B.right(rot), placed), B.right(rot))) && Bool.not(B.blend_side(ts, docks, B.beside(ws, B.left(rot), placed), B.left(rot))),
    B.is_tray(ts, B.beside(ws, rot, placed)), behind, a && Bool.not(B.faced(ws, ts, placed)), Bool.not(B.faced(ws, ts, k)),
    x => not_on(B.faced(ws, ts, k), B.faced(ws, ts, placed), y => faced_on(ws, ts, k, placed, l, y), M.right(a, Bool.not(B.faced(ws, ts, placed)), x)))

def new_ok(m: Maybe<&2, B.Tile>, +ts: +List<B.Tile>, +placed: Nat, +docks: +List<B.Dock>, +k: Nat, +l: Yes(Nat.is_lt(k, placed))) -> Yes(calm(ts, m, k, B.new_dock(ts, C.near_some(m, ts), B.rot_get(m), placed, docks))):
  match m:
    case None{}:
      {==}
    case Some{+t}:
      new_in(ts, B.near(ts, 0n, t), B.rot_get(Some{t}), placed, docks, k, l)

def new_here(+ts: +List<B.Tile>, +k: Nat, +placed: Nat, +docks: +List<B.Dock>, +tray: Yes(B.is_tray(ts, Some{k})), +l: Yes(Nat.is_lt(k, placed))) ->
    Yes(calm(ts, List.get(&2, B.Tile, ts, k), k, B.new_dock(ts, B.ring_at(B.rings(ts, 0n, ts, Nil{}), k), B.rot_at(ts, Some{k}), placed, docks))):
  %C.ring_some(List.get(&2, B.Tile, ts, k), ts, k, {==}, tray) : Yes(calm(ts, List.get(&2, B.Tile, ts, k), k, B.new_dock(ts, _, B.rot_at(ts, Some{k}), placed, docks)))
  new_ok(List.get(&2, B.Tile, ts, k), ts, placed, docks, k, l)

# ---- Through the walk that sets the docks ----

def net_calm(n: B.Net, +ts: +List<B.Tile>) -> Bool:
  calms(B.docks_of(n), ts, 0n, ts)

def entered_calm(changed: Bool, +to: Nat, +d: B.Dock, ws: +List<B.Way>, stack: +List<B.Frame>, net: B.Net, +ts: +List<B.Tile>, +h: Yes(net_calm(net, ts)), +n: Yes(calm(ts, List.get(&2, B.Tile, ts, to), to, d))) ->
    Yes(net_calm(B.net_of(B.entered(changed, to, d, ws, stack, net)), ts)):
  match changed net:
    case False{} net:
      h
    case True{} B.Net{+docks, busy, short}:
      calms_set(docks, ts, to, 0n, d, ts, h, (%Equal.sym(Nat, Nat.add(to, 0n), to, A.add_zero(to)) : Yes(calm(ts, List.get(&2, B.Tile, ts, to), _, d)) n))

def call_calm(ok: Bool, +to: Nat, +ts: +List<B.Tile>, +placed: Nat, stack: +List<B.Frame>, +net: B.Net, +h: Yes(net_calm(net, ts)), +tray: Yes(H.imp(ok, B.is_tray(ts, Some{to}))), +l: Yes(H.imp(ok, Nat.is_lt(to, placed)))) ->
    Yes(net_calm(B.net_of(B.call_on(ok, to, ts, B.rings(ts, 0n, ts, Nil{}), placed, stack, net)), ts)):
  match ok:
    case False{}:
      h
    case True{}:
      +rs = B.rings(ts, 0n, ts, Nil{})
      +d = B.new_dock(ts, B.ring_at(rs, to), B.rot_at(ts, Some{to}), placed, B.docks_of(net))
      entered_calm(Bool.not(B.same_docks(d, B.dock_at(B.docks_of(net), Some{to}))), to, d, B.ring_at(rs, to), stack, net, ts, h, new_here(ts, to, placed, B.docks_of(net), tray, l))

def told_placed(+to: Nat, +ts: +List<B.Tile>, +placed: Nat, +net: B.Net) -> Yes(H.imp(B.told(to, ts, placed, net), Nat.is_lt(to, placed))):
  +a = Nat.is_lt(to, placed)
  +b = B.is_tray(ts, Some{to})
  +c = Bool.not(B.bool_at(B.busy_of(net), to) && Bool.not(B.unloads(B.dock_at(B.docks_of(net), Some{to}))))
  H.imp_fn(a && (b && c), a, h => M.left(a, b && c, h))

def busy_calm(n: B.Net, -i: Nat, -b: Bool, +ts: +List<B.Tile>, +h: Yes(net_calm(n, ts))) -> Yes(net_calm(B.set_busy(n, i, b), ts)):
  match n:
    case B.Net{docks, busy, short}:
      h

def short_calm(n: B.Net, +ts: +List<B.Tile>, +h: Yes(net_calm(n, ts))) -> Yes(net_calm(B.ran_short(n), ts)):
  match n:
    case B.Net{docks, busy, short}:
      h

def walk_calm(fuel: Nat, stack: +List<B.Frame>, +ts: +List<B.Tile>, +placed: Nat, +net: B.Net, +h: Yes(net_calm(net, ts))) ->
    Yes(net_calm(B.walk(fuel, stack, ts, B.rings(ts, 0n, ts, Nil{}), placed, net), ts)):
  match fuel stack:
    case 0n Nil{}:
      h
    case 0n Con{f, more}:
      short_calm(net, ts, h)
    case 1n+p Nil{}:
      h
    case 1n++p Con{B.Frame{+at, Nil{}}, +more}:
      walk_calm(p, more, ts, placed, B.set_busy(net, at, False{}), busy_calm(net, at, False{}, ts, h))
    case 1n++p Con{B.Frame{+at, Con{B.Way{+to, dir}, +rest}}, +more}:
      +r = B.call_on(B.told(to, ts, placed, net), to, ts, B.rings(ts, 0n, ts, Nil{}), placed, B.Frame{at, rest} <> more, net)
      walk_calm(p, B.stack_of(r), ts, placed, B.net_of(r), call_calm(B.told(to, ts, placed, net), to, ts, placed, B.Frame{at, rest} <> more, net, h, C.told_tray(to, ts, placed, net), told_placed(to, ts, placed, net)))

def lay_calm(ps: +List<B.Tile>, +i: Nat, +ts: +List<B.Tile>, +fuel: Nat, +net: B.Net, +h: Yes(net_calm(net, ts))) ->
    Yes(net_calm(B.lay(ps, i, ts, B.rings(ts, 0n, ts, Nil{}), fuel, net), ts)):
  match ps:
    case Nil{}:
      h
    case Con{t, +rest}:
      +st = {[B.Frame{i, B.Way{i, Game.East{}} <> B.ring_at(B.rings(ts, 0n, ts, Nil{}), i)}] : +List<B.Frame>}
      lay_calm(rest, {1n+i : Nat}, ts, fuel, B.walk(fuel, st, ts, B.rings(ts, 0n, ts, Nil{}), {1n+i : Nat}, net), walk_calm(fuel, st, ts, {1n+i : Nat}, net, h))

def no_calm(qs: +List<B.Tile>, +ts: +List<B.Tile>) -> Yes(calms(Nil{}, qs, 0n, ts)):
  match qs:
    case Nil{}:
      {==}
    case Con{t, r}:
      {==}

def docked_calm(any: Bool, +ts: +List<B.Tile>) -> Yes(net_calm(B.docked(any, ts, Nil{}), ts)):
  match any:
    case False{}:
      no_calm(ts, ts)
    case True{}:
      lay_calm(ts, 0n, ts, Nat.mul(64n, 1n+B.tlen(ts)), B.Net{B.hauls(ts), B.idle(ts), False{}}, hauls_calm(ts, 0n, ts))

# ts: a site. A plastanium conveyor that loads is faced by none before it.
law loads_free:
  for +ts: +List<B.Tile>
  for +k: Nat
  for +t: B.Tile
  for +e: C.At(ts, k, t)
  for +h: Yes(B.loads(B.dock_at(B.docks_of(B.docks(ts, Nil{})), Some{k})))
  Yes(unfaced(ts, t, k))

def loads_free(ts, k, t, e, h):
  H.imp_get(B.loads(B.dock_at(B.docks_of(B.docks(ts, Nil{})), Some{k})), unfaced(ts, t, k),
    (%A.add_zero(k) : Yes(H.imp(B.loads(B.dock_at(B.docks_of(B.docks(ts, Nil{})), Some{k})), unfaced(ts, t, _)))
     calm_get(B.docks_of(B.docks(ts, Nil{})), ts, k, 0n, t, ts, docked_calm(B.has_tray(ts), ts), e)), h)
