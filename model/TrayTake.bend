import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Chain.bend as C
import ./ChainLoad.bend as CL
import ./Flow.bend as Fl
import ./Game.bend as Game
import ./Machine.bend as M
import ./PortFacts.bend as PF
import ./TrayFree.bend as TF

# What ChainLoad's stronger `takes` says of a plastanium conveyor, block k of the site: it faces a plastanium conveyor,
# and none placed before it faces it.

def Yes(b: Bool) -> Data:
  M.Yes(b)

# Some block at x, y loads: which one.
def Loader(-ds: +List<B.Dock>, -qs: +List<B.Tile>, -x: Nat, -y: Nat) -> Type:
  &i: Nat -> (&t: B.Tile -> (C.At(qs, i, t) & (Yes(CL.is_xy(t, x, y)) & Yes(B.loads(B.dock_get(List.get(&2, B.Dock, ds, i)))))))

def loader_next(-d: B.Dock, -r: +List<B.Dock>, -u: B.Tile, -s: +List<B.Tile>, -x: Nat, -y: Nat, h: Loader(r, s, x, y)) -> Loader(d <> r, u <> s, x, y):
  (i, a) = h
  (t, b) = a
  (1n+i, (t, b))

def loader(ds: +List<B.Dock>, qs: +List<B.Tile>, +x: Nat, +y: Nat, h: Yes(CL.loads_xy(ds, qs, x, y))) -> Loader(ds, qs, x, y):
  match ds qs:
    case Nil{} qs:
      Empty.absurd(Loader(Nil{}, qs, x, y), M.clash(h))
    case Con{d, r} Nil{}:
      Empty.absurd(Loader(d <> r, Nil{}, x, y), M.clash(h))
    case Con{+d, +r} Con{+u, +s}:
      C.or_do(B.loads(d) && CL.is_xy(u, x, y), CL.loads_xy(r, s, x, y), Loader(d <> r, u <> s, x, y), h,
        +z => (0n, (u, ({==}, (M.right(B.loads(d), CL.is_xy(u, x, y), z), M.left(B.loads(d), CL.is_xy(u, x, y), z))))),
        z => loader_next(d, r, u, s, x, y, loader(r, s, x, y, z)))

def tile_xy(t: B.Tile, +x: Nat, +y: Nat, +h: Yes(CL.is_xy(t, x, y))) -> Yes(C.over_link(t, Game.Link{x, y})):
  match t:
    case B.Tile{+b, +u, +v, rot, set, to, ls}:
      %PF.same_nat(u, x, M.left(Nat.is_eq(u, x), Nat.is_eq(v, y), h)) : Yes(M.inside(_, u, B.size(b)) && M.inside(y, v, B.size(b)))
      %PF.same_nat(v, y, M.right(Nat.is_eq(u, x), Nat.is_eq(v, y), h)) : Yes(M.inside(u, u, B.size(b)) && M.inside(_, v, B.size(b)))
      M.joined(M.inside(u, u, B.size(b)), M.inside(v, v, B.size(b)), Fl.self_in(u, B.size(b), PF.size_pos(b)), Fl.self_in(v, B.size(b), PF.size_pos(b)))

def same_place(+ts: +List<B.Tile>, +ap: Yes(B.apart(ts)), +k: Nat, +t: B.Tile, +ek: C.At(ts, k, t), +x: Nat, +y: Nat, +s: Yes(CL.is_xy(t, x, y)), l: Loader(B.docks_of(B.docks(ts, Nil{})), ts, x, y)) -> Yes(B.loads(B.dock_at(B.docks_of(B.docks(ts, Nil{})), Some{k}))):
  (+i, a) = l
  (+u, b) = a
  (+ei, c) = b
  (su, z) = c
  %Fl.one_index(ts, i, k, u, t, x, y, ap, ei, ek, tile_xy(u, x, y, su), tile_xy(t, x, y, s)) : Yes(B.loads(B.dock_get(List.get(&2, B.Dock, B.docks_of(B.docks(ts, Nil{})), _))))
  z

law tray_takes:
  for +ts: +List<B.Tile>
  for +ap: Yes(B.apart(ts))
  for +k: Nat
  for +x: Nat
  for +y: Nat
  for +rot: Game.Rot
  for +set: Maybe<&2, M.Item>
  for +to: Maybe<&2, Game.Link>
  for +ls: +List<Game.Link>
  for +ek: C.At(ts, k, B.Tile{B.Plastanium{}, x, y, rot, set, to, ls})
  for +dir: Game.Rot
  for +belt: Bool
  for +item: M.Item
  for h: Yes(CL.takes(B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}, ts, dir, belt, item))
  Yes(B.is_tray(ts, C.ahead_of(ts, B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}))) & Yes(TF.unfaced(ts, B.Tile{B.Plastanium{}, x, y, rot, set, to, ls}, k))

def tray_takes(ts, ap, k, x, y, rot, set, to, ls, ek, dir, belt, item, h):
  +t = {B.Tile{B.Plastanium{}, x, y, rot, set, to, ls} : B.Tile}
  +l = {same_place(ts, ap, k, t, ek, x, y, M.joined(Nat.is_eq(x, x), Nat.is_eq(y, y), A.is_eq_refl(x), A.is_eq_refl(y)), loader(B.docks_of(B.docks(ts, Nil{})), ts, x, y, h)) : Yes(B.loads(B.dock_at(B.docks_of(B.docks(ts, Nil{})), Some{k})))}
  (C.loads_face(ts, k, t, ek, l), TF.loads_free(ts, k, t, ek, l))
