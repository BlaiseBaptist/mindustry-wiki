import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Swap.bend as Sw
import ./SwapNear.bend as Nr
import ./SwapParts.bend as Pa
import ./SwapSite.bend as Si
import ./SwapStep.bend as St

# Two neighbours in the file change places. For every luck of the new file there
# is a luck of the old one (ords, uses) with which the old machine starts as the
# new one does, with the two numbers changed.

# ---- The luck of the old file ----

def ords(ps: +List<B.Tile>, +k: Nat, +z: Nat, +places: +List<B.Tile>, +orders: +List<B.Row>) -> +List<B.Row>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{+t, r}:
      B.Row{Nr.recode(B.row_at(orders, Sw.no(z, k)), Nr.spot(z, places, t), B.near(places, 0n, t))} <> ords(r, 1n+k, z, places, orders)

def uses(ps: +List<B.Tile>, +k: Nat, +z: Nat, +used: +List<B.Row>) -> +List<B.Row>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      B.Row{B.row_at(used, Sw.no(z, k))} <> uses(r, 1n+k, z, used)

def code_of(m: Maybe<&2, B.Tile>, +k: Nat, +z: Nat, +places: +List<B.Tile>, +orders: +List<B.Row>) -> +List<Nat>:
  match m:
    case None{}:
      Nil{}
    case Some{+t}:
      Nr.recode(B.row_at(orders, Sw.no(z, k)), Nr.spot(z, places, t), B.near(places, 0n, t))

def used_of(m: Maybe<&2, B.Tile>, +k: Nat, +z: Nat, +used: +List<B.Row>) -> +List<Nat>:
  match m:
    case None{}:
      Nil{}
    case Some{t}:
      B.row_at(used, Sw.no(z, k))

def get_ords(ps: +List<B.Tile>, i: Nat, +k: Nat, +z: Nat, +places: +List<B.Tile>, +orders: +List<B.Row>) ->
    {B.row_at(ords(ps, k, z, places, orders), i) == code_of(List.get(&2, B.Tile, ps, i), Nr.from(i, k), z, places, orders) : +List<Nat>}:
  match ps i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+i:
      {==}
    case Con{t, r} 0n:
      {==}
    case Con{t, r} 1n+i:
      get_ords(r, i, 1n+k, z, places, orders)

def get_uses(ps: +List<B.Tile>, i: Nat, +k: Nat, +z: Nat, +used: +List<B.Row>) ->
    {B.row_at(uses(ps, k, z, used), i) == used_of(List.get(&2, B.Tile, ps, i), Nr.from(i, k), z, used) : +List<Nat>}:
  match ps i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+i:
      {==}
    case Con{t, r} 0n:
      {==}
    case Con{t, r} 1n+i:
      get_uses(r, i, 1n+k, z, used)

def old_ords(+z: Nat, +ts: +List<B.Tile>, +orders: +List<B.Row>) -> +List<B.Row>:
  ords(ts, 0n, z, ts, orders)

def old_uses(+z: Nat, +ts: +List<B.Tile>, +used: +List<B.Row>) -> +List<B.Row>:
  uses(ts, 0n, z, used)

# The neighbours of block q, in the order its luck gives.
def ways(+ts: +List<B.Tile>, +orders: +List<B.Row>, +k: Nat, +t: B.Tile) -> +List<B.Way>:
  B.permute(B.row_at(orders, k), B.near(ts, 0n, t))

def ways_at(+z: Nat, +ts: +List<B.Tile>, +orders: +List<B.Row>, +q: Nat, +t: B.Tile, +e: {List.get(&2, B.Tile, ts, q) == Some{t} : Maybe<&2, B.Tile>}, +h: M.Yes(Pa.fitsL_Tile(z, ts))) ->
    {ways(Pa.eL_Tile(z, ts), orders, Sw.no(z, q), t) == St.eL_Way(z, ways(ts, old_ords(z, ts, orders), q, t)) : +List<B.Way>}:
  +cs = B.row_at(orders, Sw.no(z, q))
  +m = Nr.spot(z, ts, t)
  +n = B.near(ts, 0n, t)
  +end = St.eL_Way(z, B.permute(Nr.recode(cs, m, n), n))
  %Equal.sym(+List<Nat>, B.row_at(old_ords(z, ts, orders), q), Nr.recode(cs, m, n),
    Equal.trans(+List<Nat>, B.row_at(old_ords(z, ts, orders), q), code_of(List.get(&2, B.Tile, ts, q), Nr.from(q, 0n), z, ts, orders), Nr.recode(cs, m, n), get_ords(ts, q, 0n, z, ts, orders),
      (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, q), Some{t}, e) : {code_of(_, Nr.from(q, 0n), z, ts, orders) == Nr.recode(cs, m, n) : +List<Nat>}
       %Equal.sym(Nat, Nr.from(q, 0n), q, Nr.from_zero(q)) : {code_of(Some{t}, _, z, ts, orders) == Nr.recode(cs, m, n) : +List<Nat>}
       {==}))) :
    {B.permute(cs, B.near(Pa.eL_Tile(z, ts), 0n, t)) == St.eL_Way(z, B.permute(_, n)) : +List<B.Way>}
  %Equal.sym(+List<B.Way>, B.near(Pa.eL_Tile(z, ts), 0n, t), St.eL_Way(z, Nr.atm(m, n)), Nr.near_at(z, ts, t, Si.fit_of(z, ts, h))) : {B.permute(cs, _) == end : +List<B.Way>}
  %Equal.sym(+List<B.Way>, B.permute(cs, St.eL_Way(z, Nr.atm(m, n))), St.eL_Way(z, B.permute(cs, Nr.atm(m, n))), Nr.permute_map(z, cs, Nr.atm(m, n))) : {_ == end : +List<B.Way>}
  Equal.cong(+List<B.Way>, +List<B.Way>, t => St.eL_Way(z, t), B.permute(cs, Nr.atm(m, n)), B.permute(Nr.recode(cs, m, n), n), Nr.recoded(cs, m, n))

# ---- The parts ----

def part_get(m: Maybe<&2, B.Tile>, +k: Nat, +places: +List<B.Tile>, +tm: M.Timing, +on: +List<Bool>, +orders: +List<B.Row>) -> Maybe<&2, B.Part>:
  match m:
    case None{}:
      None{}
    case Some{+t}:
      Some{B.part_of(B.block_of(t), B.rot_of(t), B.set_of(t), t, tm, places, k, B.bool_at(on, k), ways(places, orders, k, t))}

def get_parts(ps: +List<B.Tile>, i: Nat, +k: Nat, +places: +List<B.Tile>, +tm: M.Timing, +on: +List<Bool>, +orders: +List<B.Row>) ->
    {List.get(&2, B.Part, B.parts(ps, k, places, tm, on, orders), i) == part_get(List.get(&2, B.Tile, ps, i), Nr.from(i, k), places, tm, on, orders) : Maybe<&2, B.Part>}:
  match ps i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+i:
      {==}
    case Con{t, r} 0n:
      {==}
    case Con{t, r} 1n+i:
      get_parts(r, i, 1n+k, places, tm, on, orders)

def parts_fit(z: Nat, ps: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +tm: M.Timing, +on: +List<Bool>, +orders: +List<B.Row>, f: M.Yes(Sw.fits(z, B.Tile, ps))) ->
    M.Yes(St.fitsL_Part(z, B.parts(ps, k, places, tm, on, orders))):
  match z ps:
    case 0n Nil{}:
      f
    case 0n Con{a, Nil{}}:
      f
    case 0n Con{a, Con{b, r}}:
      {==}
    case 1n+z Nil{}:
      f
    case 1n+z Con{a, r}:
      parts_fit(z, r, 1n+k, places, tm, on, orders, f)

def part_same(m: Maybe<&2, B.Tile>, +z: Nat, +q: Nat, +ts: +List<B.Tile>, +tm: M.Timing, +on: +List<Bool>, +orders: +List<B.Row>, +e: {List.get(&2, B.Tile, ts, q) == m : Maybe<&2, B.Tile>},
  +h: M.Yes(Pa.fitsL_Tile(z, ts)), +g: M.Yes(Sw.fits(z, Bool, on))) ->
    {part_get(m, Sw.no(z, q), Pa.eL_Tile(z, ts), tm, Sw.at(z, Bool, on), orders) == St.eM_Part(z, part_get(m, q, ts, tm, on, old_ords(z, ts, orders))) : Maybe<&2, B.Part>}:
  match m:
    case None{}:
      {==}
    case Some{+t}:
      +w = ways(ts, old_ords(z, ts, orders), q, t)
      +end = St.eM_Part(z, part_get(Some{t}, q, ts, tm, on, old_ords(z, ts, orders)))
      +te = Pa.eL_Tile(z, ts)
      %Equal.sym(Bool, B.bool_at(Sw.at(z, Bool, on), Sw.no(z, q)), B.bool_at(on, q), Si.on_at(z, on, q, g)) :
        {Some{B.part_of(B.block_of(t), B.rot_of(t), B.set_of(t), t, tm, te, Sw.no(z, q), _, ways(te, orders, Sw.no(z, q), t))} == end : Maybe<&2, B.Part>}
      %Equal.sym(+List<B.Way>, ways(te, orders, Sw.no(z, q), t), St.eL_Way(z, w), ways_at(z, ts, orders, q, t, e, h)) :
        {Some{B.part_of(B.block_of(t), B.rot_of(t), B.set_of(t), t, tm, te, Sw.no(z, q), B.bool_at(on, q), _)} == end : Maybe<&2, B.Part>}
      Equal.cong(B.Part, Maybe<&2, B.Part>, p => Some{p}, B.part_of(B.block_of(t), B.rot_of(t), B.set_of(t), t, tm, te, Sw.no(z, q), B.bool_at(on, q), St.eL_Way(z, w)),
        St.e_Part(z, B.part_of(B.block_of(t), B.rot_of(t), B.set_of(t), t, tm, ts, q, B.bool_at(on, q), w)), Pa.same_part_of(z, B.block_of(t), B.rot_of(t), B.set_of(t), t, tm, ts, q, B.bool_at(on, q), w, h))

def old_parts(+z: Nat, +ts: +List<B.Tile>, +tm: M.Timing, +on: +List<Bool>, +orders: +List<B.Row>) -> +List<B.Part>:
  B.parts(ts, 0n, ts, tm, on, old_ords(z, ts, orders))

def new_parts(+z: Nat, +ts: +List<B.Tile>, +tm: M.Timing, +on: +List<Bool>, +orders: +List<B.Row>) -> +List<B.Part>:
  B.parts(Pa.eL_Tile(z, ts), 0n, Pa.eL_Tile(z, ts), tm, Sw.at(z, Bool, on), orders)

def part_place(+z: Nat, +q: Nat, +ts: +List<B.Tile>, +tm: M.Timing, +on: +List<Bool>, +orders: +List<B.Row>, +h: M.Yes(Pa.fitsL_Tile(z, ts)), +g: M.Yes(Sw.fits(z, Bool, on))) ->
    {List.get(&2, B.Part, new_parts(z, ts, tm, on, orders), Sw.no(z, q)) == List.get(&2, B.Part, St.eL_Part(z, old_parts(z, ts, tm, on, orders)), Sw.no(z, q)) : Maybe<&2, B.Part>}:
  +te = Pa.eL_Tile(z, ts)
  +oe = Sw.at(z, Bool, on)
  +od = old_ords(z, ts, orders)
  +old = old_parts(z, ts, tm, on, orders)
  +end = List.get(&2, B.Part, St.eL_Part(z, old), Sw.no(z, q))
  +mt = List.get(&2, B.Tile, ts, q)
  %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, new_parts(z, ts, tm, on, orders), Sw.no(z, q)), part_get(List.get(&2, B.Tile, te, Sw.no(z, q)), Nr.from(Sw.no(z, q), 0n), te, tm, oe, orders),
    get_parts(te, Sw.no(z, q), 0n, te, tm, oe, orders)) : {_ == end : Maybe<&2, B.Part>}
  %Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, te, Sw.no(z, q)), mt, Pa.get_Tile(z, ts, q, h)) : {part_get(_, Nr.from(Sw.no(z, q), 0n), te, tm, oe, orders) == end : Maybe<&2, B.Part>}
  %Equal.sym(Nat, Nr.from(Sw.no(z, q), 0n), Sw.no(z, q), Nr.from_zero(Sw.no(z, q))) : {part_get(mt, _, te, tm, oe, orders) == end : Maybe<&2, B.Part>}
  %Equal.sym(Maybe<&2, B.Part>, part_get(mt, Sw.no(z, q), te, tm, oe, orders), St.eM_Part(z, part_get(mt, q, ts, tm, on, od)), part_same(mt, z, q, ts, tm, on, orders, {==}, h, g)) : {_ == end : Maybe<&2, B.Part>}
  %Nr.from_zero(q) : {St.eM_Part(z, part_get(mt, _, ts, tm, on, od)) == end : Maybe<&2, B.Part>}
  %get_parts(ts, q, 0n, ts, tm, on, od) : {St.eM_Part(z, _) == end : Maybe<&2, B.Part>}
  Equal.sym(Maybe<&2, B.Part>, end, St.eM_Part(z, List.get(&2, B.Part, old, q)), St.get_Part(z, old, q, parts_fit(z, ts, 0n, ts, tm, on, od, Si.fit_of(z, ts, h))))

def part_each(n: Nat, +z: Nat, +ts: +List<B.Tile>, +tm: M.Timing, +on: +List<Bool>, +orders: +List<B.Row>, +h: M.Yes(Pa.fitsL_Tile(z, ts)), +g: M.Yes(Sw.fits(z, Bool, on))) ->
    Si.Each(n, B.Part, new_parts(z, ts, tm, on, orders), St.eL_Part(z, old_parts(z, ts, tm, on, orders))):
  match n:
    case 0n:
      Unit{}
    case 1n++p:
      (Si.at_new(z, B.Part, new_parts(z, ts, tm, on, orders), St.eL_Part(z, old_parts(z, ts, tm, on, orders)), p, part_place(z, Sw.no(z, p), ts, tm, on, orders, h, g)),
        part_each(p, z, ts, tm, on, orders, h, g))

def parts_at(+z: Nat, +ts: +List<B.Tile>, +tm: M.Timing, +on: +List<Bool>, +orders: +List<B.Row>, +h: M.Yes(Pa.fitsL_Tile(z, ts)), +g: M.Yes(Sw.fits(z, Bool, on))) ->
    {new_parts(z, ts, tm, on, orders) == St.eL_Part(z, old_parts(z, ts, tm, on, orders)) : +List<B.Part>}:
  +new = new_parts(z, ts, tm, on, orders)
  Si.alike(B.Part, new, St.eL_Part(z, old_parts(z, ts, tm, on, orders)), part_each(1n+List.length(&2, B.Part, new), z, ts, tm, on, orders, h, g))

# ---- The cells ----

def cell_get(m: Maybe<&2, B.Tile>, +k: Nat, +places: +List<B.Tile>, +orders: +List<B.Row>, +used: +List<B.Row>) -> Maybe<&2, B.Cell>:
  match m:
    case None{}:
      None{}
    case Some{+t}:
      Some{B.fresh(B.block_of(t), B.rot_of(t), ways(places, orders, k, t), B.row_at(used, k))}

def get_cells(ps: +List<B.Tile>, i: Nat, +k: Nat, +places: +List<B.Tile>, +orders: +List<B.Row>, +used: +List<B.Row>) ->
    {List.get(&2, B.Cell, B.cells(ps, k, places, orders, used), i) == cell_get(List.get(&2, B.Tile, ps, i), Nr.from(i, k), places, orders, used) : Maybe<&2, B.Cell>}:
  match ps i:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+i:
      {==}
    case Con{t, r} 0n:
      {==}
    case Con{t, r} 1n+i:
      get_cells(r, i, 1n+k, places, orders, used)

def cells_fit(z: Nat, ps: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +orders: +List<B.Row>, +used: +List<B.Row>, f: M.Yes(Sw.fits(z, B.Tile, ps))) ->
    M.Yes(St.fitsL_Cell(z, B.cells(ps, k, places, orders, used))):
  match z ps:
    case 0n Nil{}:
      f
    case 0n Con{a, Nil{}}:
      f
    case 0n Con{a, Con{b, r}}:
      {==}
    case 1n+z Nil{}:
      f
    case 1n+z Con{a, r}:
      cells_fit(z, r, 1n+k, places, orders, used, f)

def partners_map(+z: Nat, ws: +List<B.Way>, +used: +List<Nat>) -> {B.partners(St.eL_Way(z, ws), used) == St.eL_Partner(z, B.partners(ws, used)) : +List<B.Partner>}:
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{+k, +d}, +r}:
      Equal.cong(+List<B.Partner>, +List<B.Partner>, t => B.Partner{Sw.no(z, k), d, P.head0(used)} <> t, B.partners(St.eL_Way(z, r), P.tail0(used)), St.eL_Partner(z, B.partners(r, P.tail0(used))), partners_map(z, r, P.tail0(used)))

def flips_same(+z: Nat, rot: Game.Rot) -> {B.flips_of(rot) == St.e_Cell(z, B.flips_of(rot)) : B.Cell}:
  match rot:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def fresh_at(+z: Nat, b: B.Block, +rot: Game.Rot, +ws: +List<B.Way>, +used: +List<Nat>) -> {B.fresh(b, rot, St.eL_Way(z, ws), used) == St.e_Cell(z, B.fresh(b, rot, ws, used)) : B.Cell}:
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
      flips_same(z, rot)
    case B.Inverted{}:
      flips_same(z, rot)
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      flips_same(z, rot)
    case B.Underflow{}:
      flips_same(z, rot)
    case B.Unloader{}:
      %Equal.sym(+List<B.Partner>, B.partners(St.eL_Way(z, ws), used), St.eL_Partner(z, B.partners(ws, used)), partners_map(z, ws, used)) :
        {B.Lift{0, M.Silicon{}, B.ranks(_)} == B.Lift{0, M.Silicon{}, St.eL_Partner(z, B.ranks(B.partners(ws, used)))} : B.Cell}
      Equal.cong(+List<B.Partner>, B.Cell, t => B.Lift{0, M.Silicon{}, t}, B.ranks(St.eL_Partner(z, B.partners(ws, used))), St.eL_Partner(z, B.ranks(B.partners(ws, used))), St.same_ranks(z, B.partners(ws, used)))
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def uses_at(+z: Nat, +ts: +List<B.Tile>, +used: +List<B.Row>, +q: Nat, +t: B.Tile, +e: {List.get(&2, B.Tile, ts, q) == Some{t} : Maybe<&2, B.Tile>}) ->
    {B.row_at(old_uses(z, ts, used), q) == B.row_at(used, Sw.no(z, q)) : +List<Nat>}:
  Equal.trans(+List<Nat>, B.row_at(old_uses(z, ts, used), q), used_of(List.get(&2, B.Tile, ts, q), Nr.from(q, 0n), z, used), B.row_at(used, Sw.no(z, q)), get_uses(ts, q, 0n, z, used),
    (%Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, ts, q), Some{t}, e) : {used_of(_, Nr.from(q, 0n), z, used) == B.row_at(used, Sw.no(z, q)) : +List<Nat>}
     %Equal.sym(Nat, Nr.from(q, 0n), q, Nr.from_zero(q)) : {used_of(Some{t}, _, z, used) == B.row_at(used, Sw.no(z, q)) : +List<Nat>}
     {==}))

def cell_same(m: Maybe<&2, B.Tile>, +z: Nat, +q: Nat, +ts: +List<B.Tile>, +orders: +List<B.Row>, +used: +List<B.Row>, +e: {List.get(&2, B.Tile, ts, q) == m : Maybe<&2, B.Tile>}, +h: M.Yes(Pa.fitsL_Tile(z, ts))) ->
    {cell_get(m, Sw.no(z, q), Pa.eL_Tile(z, ts), orders, used) == St.eM_Cell(z, cell_get(m, q, ts, old_ords(z, ts, orders), old_uses(z, ts, used))) : Maybe<&2, B.Cell>}:
  match m:
    case None{}:
      {==}
    case Some{+t}:
      +w = ways(ts, old_ords(z, ts, orders), q, t)
      +u = B.row_at(used, Sw.no(z, q))
      %Equal.sym(+List<Nat>, B.row_at(old_uses(z, ts, used), q), u, uses_at(z, ts, used, q, t, e)) :
        {Some{B.fresh(B.block_of(t), B.rot_of(t), ways(Pa.eL_Tile(z, ts), orders, Sw.no(z, q), t), u)} == Some{St.e_Cell(z, B.fresh(B.block_of(t), B.rot_of(t), w, _))} : Maybe<&2, B.Cell>}
      %Equal.sym(+List<B.Way>, ways(Pa.eL_Tile(z, ts), orders, Sw.no(z, q), t), St.eL_Way(z, w), ways_at(z, ts, orders, q, t, e, h)) :
        {Some{B.fresh(B.block_of(t), B.rot_of(t), _, u)} == Some{St.e_Cell(z, B.fresh(B.block_of(t), B.rot_of(t), w, u))} : Maybe<&2, B.Cell>}
      Equal.cong(B.Cell, Maybe<&2, B.Cell>, p => Some{p}, B.fresh(B.block_of(t), B.rot_of(t), St.eL_Way(z, w), u), St.e_Cell(z, B.fresh(B.block_of(t), B.rot_of(t), w, u)), fresh_at(z, B.block_of(t), B.rot_of(t), w, u))

def old_cells(+z: Nat, +ts: +List<B.Tile>, +orders: +List<B.Row>, +used: +List<B.Row>) -> +List<B.Cell>:
  B.cells(ts, 0n, ts, old_ords(z, ts, orders), old_uses(z, ts, used))

def new_cells(+z: Nat, +ts: +List<B.Tile>, +orders: +List<B.Row>, +used: +List<B.Row>) -> +List<B.Cell>:
  B.cells(Pa.eL_Tile(z, ts), 0n, Pa.eL_Tile(z, ts), orders, used)

def cell_place(+z: Nat, +q: Nat, +ts: +List<B.Tile>, +orders: +List<B.Row>, +used: +List<B.Row>, +h: M.Yes(Pa.fitsL_Tile(z, ts))) ->
    {List.get(&2, B.Cell, new_cells(z, ts, orders, used), Sw.no(z, q)) == List.get(&2, B.Cell, St.eL_Cell(z, old_cells(z, ts, orders, used)), Sw.no(z, q)) : Maybe<&2, B.Cell>}:
  +te = Pa.eL_Tile(z, ts)
  +od = old_ords(z, ts, orders)
  +ud = old_uses(z, ts, used)
  +old = old_cells(z, ts, orders, used)
  +end = List.get(&2, B.Cell, St.eL_Cell(z, old), Sw.no(z, q))
  +mt = List.get(&2, B.Tile, ts, q)
  %Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, new_cells(z, ts, orders, used), Sw.no(z, q)), cell_get(List.get(&2, B.Tile, te, Sw.no(z, q)), Nr.from(Sw.no(z, q), 0n), te, orders, used),
    get_cells(te, Sw.no(z, q), 0n, te, orders, used)) : {_ == end : Maybe<&2, B.Cell>}
  %Equal.sym(Maybe<&2, B.Tile>, List.get(&2, B.Tile, te, Sw.no(z, q)), mt, Pa.get_Tile(z, ts, q, h)) : {cell_get(_, Nr.from(Sw.no(z, q), 0n), te, orders, used) == end : Maybe<&2, B.Cell>}
  %Equal.sym(Nat, Nr.from(Sw.no(z, q), 0n), Sw.no(z, q), Nr.from_zero(Sw.no(z, q))) : {cell_get(mt, _, te, orders, used) == end : Maybe<&2, B.Cell>}
  %Equal.sym(Maybe<&2, B.Cell>, cell_get(mt, Sw.no(z, q), te, orders, used), St.eM_Cell(z, cell_get(mt, q, ts, od, ud)), cell_same(mt, z, q, ts, orders, used, {==}, h)) : {_ == end : Maybe<&2, B.Cell>}
  %Nr.from_zero(q) : {St.eM_Cell(z, cell_get(mt, _, ts, od, ud)) == end : Maybe<&2, B.Cell>}
  %get_cells(ts, q, 0n, ts, od, ud) : {St.eM_Cell(z, _) == end : Maybe<&2, B.Cell>}
  Equal.sym(Maybe<&2, B.Cell>, end, St.eM_Cell(z, List.get(&2, B.Cell, old, q)), St.get_Cell(z, old, q, cells_fit(z, ts, 0n, ts, od, ud, Si.fit_of(z, ts, h))))

def cell_each(n: Nat, +z: Nat, +ts: +List<B.Tile>, +orders: +List<B.Row>, +used: +List<B.Row>, +h: M.Yes(Pa.fitsL_Tile(z, ts))) ->
    Si.Each(n, B.Cell, new_cells(z, ts, orders, used), St.eL_Cell(z, old_cells(z, ts, orders, used))):
  match n:
    case 0n:
      Unit{}
    case 1n++p:
      (Si.at_new(z, B.Cell, new_cells(z, ts, orders, used), St.eL_Cell(z, old_cells(z, ts, orders, used)), p, cell_place(z, Sw.no(z, p), ts, orders, used, h)),
        cell_each(p, z, ts, orders, used, h))

def cells_at(+z: Nat, +ts: +List<B.Tile>, +orders: +List<B.Row>, +used: +List<B.Row>, +h: M.Yes(Pa.fitsL_Tile(z, ts))) ->
    {new_cells(z, ts, orders, used) == St.eL_Cell(z, old_cells(z, ts, orders, used)) : +List<B.Cell>}:
  +new = new_cells(z, ts, orders, used)
  Si.alike(B.Cell, new, St.eL_Cell(z, old_cells(z, ts, orders, used)), cell_each(1n+List.length(&2, B.Cell, new), z, ts, orders, used, h))

# ---- The update order ----

def count_if(yes: Bool, +k: Nat, +ks: +List<Nat>, +j: Nat) -> {L.count(B.cons_nat(yes, k, ks), j) == Nat.add(M.ones(yes && Nat.is_eq(k, j)), L.count(ks, j)) : Nat}:
  match yes:
    case True{}:
      {==}
    case False{}:
      {==}

def nos_if(yes: Bool, +z: Nat, +k: Nat, +ks: +List<Nat>) -> {St.eL_Nat(z, B.cons_nat(yes, k, ks)) == B.cons_nat(yes, Sw.no(z, k), St.eL_Nat(z, ks)) : +List<Nat>}:
  match yes:
    case True{}:
      {==}
    case False{}:
      {==}

def order_tail(+z: Nat, ps: +List<B.Tile>, +k: Nat, +l: M.Yes(Nat.is_le(2n+z, k))) -> {St.eL_Nat(z, B.order(ps, k)) == B.order(ps, k) : +List<Nat>}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +r}:
      +u = B.updates(B.block_of(t))
      %Equal.sym(+List<Nat>, St.eL_Nat(z, B.cons_nat(u, k, B.order(r, 1n+k))), B.cons_nat(u, Sw.no(z, k), St.eL_Nat(z, B.order(r, 1n+k))), nos_if(u, z, k, B.order(r, 1n+k))) : {_ == B.cons_nat(u, k, B.order(r, 1n+k)) : +List<Nat>}
      %Equal.sym(Nat, Sw.no(z, k), k, Nr.high(z, k, l)) : {B.cons_nat(u, _, St.eL_Nat(z, B.order(r, 1n+k))) == B.cons_nat(u, k, B.order(r, 1n+k)) : +List<Nat>}
      Equal.cong(+List<Nat>, +List<Nat>, t => B.cons_nat(u, k, t), St.eL_Nat(z, B.order(r, 1n+k)), B.order(r, 1n+k), order_tail(z, r, 1n+k, Si.next_le(z, k, l)))

# Each block is as often in the new file's order as in the old one's with the numbers changed.
def order_at(i: Nat, ps: +List<B.Tile>, +k: Nat, +j: Nat, f: M.Yes(Sw.fits(i, B.Tile, ps))) -> {L.count(B.order(Sw.at(i, B.Tile, ps), k), j) == L.count(St.eL_Nat(Nr.from(i, k), B.order(ps, k)), j) : Nat}:
  match i ps:
    case 0n Nil{}:
      {==}
    case 0n Con{+a, Nil{}}:
      Empty.absurd({L.count(B.order([a], k), j) == L.count(St.eL_Nat(k, B.order([a], k)), j) : Nat}, M.clash(f))
    case 0n Con{+a, Con{+b, +r}}:
      +ua = B.updates(B.block_of(a))
      +ub = B.updates(B.block_of(b))
      +o = B.order(r, 2n+k)
      +end = L.count(St.eL_Nat(k, B.cons_nat(ua, k, B.cons_nat(ub, 1n+k, o))), j)
      %Equal.sym(Nat, L.count(B.cons_nat(ub, k, B.cons_nat(ua, 1n+k, o)), j), Nat.add(M.ones(ub && Nat.is_eq(k, j)), L.count(B.cons_nat(ua, 1n+k, o), j)), count_if(ub, k, B.cons_nat(ua, 1n+k, o), j)) : {_ == end : Nat}
      %Equal.sym(Nat, L.count(B.cons_nat(ua, 1n+k, o), j), Nat.add(M.ones(ua && Nat.is_eq(1n+k, j)), L.count(o, j)), count_if(ua, 1n+k, o, j)) : {Nat.add(M.ones(ub && Nat.is_eq(k, j)), _) == end : Nat}
      +lhs = Nat.add(M.ones(ub && Nat.is_eq(k, j)), Nat.add(M.ones(ua && Nat.is_eq(1n+k, j)), L.count(o, j)))
      %Equal.sym(+List<Nat>, St.eL_Nat(k, B.cons_nat(ua, k, B.cons_nat(ub, 1n+k, o))), B.cons_nat(ua, Sw.no(k, k), St.eL_Nat(k, B.cons_nat(ub, 1n+k, o))), nos_if(ua, k, k, B.cons_nat(ub, 1n+k, o))) : {lhs == L.count(_, j) : Nat}
      %Equal.sym(+List<Nat>, St.eL_Nat(k, B.cons_nat(ub, 1n+k, o)), B.cons_nat(ub, Sw.no(k, 1n+k), St.eL_Nat(k, o)), nos_if(ub, k, 1n+k, o)) : {lhs == L.count(B.cons_nat(ua, Sw.no(k, k), _), j) : Nat}
      %Equal.sym(Nat, Sw.no(k, k), 1n+k, Nr.first_no(k)) : {lhs == L.count(B.cons_nat(ua, _, B.cons_nat(ub, Sw.no(k, 1n+k), St.eL_Nat(k, o))), j) : Nat}
      %Equal.sym(Nat, Sw.no(k, 1n+k), k, Nr.second_no(k)) : {lhs == L.count(B.cons_nat(ua, 1n+k, B.cons_nat(ub, _, St.eL_Nat(k, o))), j) : Nat}
      %Equal.sym(+List<Nat>, St.eL_Nat(k, o), o, order_tail(k, r, 2n+k, A.le_refl(k))) : {lhs == L.count(B.cons_nat(ua, 1n+k, B.cons_nat(ub, k, _)), j) : Nat}
      %Equal.sym(Nat, L.count(B.cons_nat(ua, 1n+k, B.cons_nat(ub, k, o)), j), Nat.add(M.ones(ua && Nat.is_eq(1n+k, j)), L.count(B.cons_nat(ub, k, o), j)), count_if(ua, 1n+k, B.cons_nat(ub, k, o), j)) : {lhs == _ : Nat}
      %Equal.sym(Nat, L.count(B.cons_nat(ub, k, o), j), Nat.add(M.ones(ub && Nat.is_eq(k, j)), L.count(o, j)), count_if(ub, k, o, j)) : {lhs == Nat.add(M.ones(ua && Nat.is_eq(1n+k, j)), _) : Nat}
      A.add_left_comm(M.ones(ub && Nat.is_eq(k, j)), M.ones(ua && Nat.is_eq(1n+k, j)), L.count(o, j))
    case 1n+i Nil{}:
      {==}
    case 1n++i Con{+t, +r}:
      +z = Nr.from(i, 1n+k)
      +u = B.updates(B.block_of(t))
      +x = B.order(Sw.at(i, B.Tile, r), 1n+k)
      +y = B.order(r, 1n+k)
      %Equal.sym(+List<Nat>, St.eL_Nat(z, B.cons_nat(u, k, y)), B.cons_nat(u, Sw.no(z, k), St.eL_Nat(z, y)), nos_if(u, z, k, y)) : {L.count(B.cons_nat(u, k, x), j) == L.count(_, j) : Nat}
      %Equal.sym(Nat, Sw.no(z, k), k, Nr.low(z, k, Si.before(i, k, 1n+k, A.lt_succ(k)))) : {L.count(B.cons_nat(u, k, x), j) == L.count(B.cons_nat(u, _, St.eL_Nat(z, y)), j) : Nat}
      %Equal.sym(Nat, L.count(B.cons_nat(u, k, x), j), Nat.add(M.ones(u && Nat.is_eq(k, j)), L.count(x, j)), count_if(u, k, x, j)) : {_ == L.count(B.cons_nat(u, k, St.eL_Nat(z, y)), j) : Nat}
      %Equal.sym(Nat, L.count(B.cons_nat(u, k, St.eL_Nat(z, y)), j), Nat.add(M.ones(u && Nat.is_eq(k, j)), L.count(St.eL_Nat(z, y), j)), count_if(u, k, St.eL_Nat(z, y), j)) : {Nat.add(M.ones(u && Nat.is_eq(k, j)), L.count(x, j)) == _ : Nat}
      Equal.cong(Nat, Nat, n => Nat.add(M.ones(u && Nat.is_eq(k, j)), n), L.count(x, j), L.count(St.eL_Nat(z, y), j), order_at(i, r, 1n+k, j, f))
