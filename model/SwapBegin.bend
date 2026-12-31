import Base
import ./Arith.bend as A
import ./BlockPlace.bend as Bp
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate
import ./Swap.bend as Sw
import ./SwapInit.bend as In
import ./SwapNear.bend as Nr
import ./SwapParts.bend as Pa
import ./SwapSite.bend as Si
import ./SwapStart.bend as Sr
import ./SwapStep.bend as St

# Two neighbours in the file change places. The new file's machine starts as the
# old one's does with the two numbers changed, in every order (start_at).

# ---- Small facts ----

def quad(x: Bool, p: Bool, q: Bool, +r: Bool) -> {((x && p) && (q && r)) == ((x && q) && (p && r)) : Bool}:
  match x p q:
    case True{} True{} True{}:
      {==}
    case True{} True{} False{}:
      {==}
    case True{} False{} True{}:
      {==}
    case True{} False{} False{}:
      {==}
    case False{} p q:
      {==}

def turn_and(a: Bool, b: Bool, +c: Bool) -> {(a && (b && c)) == (b && (a && c)) : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def turn_or(a: Bool, b: Bool, +c: Bool) -> {(a || (b || c)) == (b || (a || c)) : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

# ---- Placed ----

def clear_at(z: Nat, ps: +List<B.Tile>, +p: B.Tile) -> {B.clear_of(Sw.at(z, B.Tile, ps), p) == B.clear_of(ps, p) : Bool}:
  match z ps:
    case 0n Nil{}:
      {==}
    case 0n Con{a, Nil{}}:
      {==}
    case 0n Con{+a, Con{+b, +r}}:
      turn_and(Bool.not(B.overlap(p, b)), Bool.not(B.overlap(p, a)), B.clear_of(r, p))
    case 1n+z Nil{}:
      {==}
    case 1n++z Con{+a, +r}:
      Equal.cong(Bool, Bool, t => Bool.not(B.overlap(p, a)) && t, B.clear_of(Sw.at(z, B.Tile, r), p), B.clear_of(r, p), clear_at(z, r, p))

def apart_at(z: Nat, ps: +List<B.Tile>) -> {B.apart(Sw.at(z, B.Tile, ps)) == B.apart(ps) : Bool}:
  match z ps:
    case 0n Nil{}:
      {==}
    case 0n Con{a, Nil{}}:
      {==}
    case 0n Con{+a, Con{+b, +r}}:
      %Bp.overlap_comm(a, b) : {((Bool.not(_) && B.clear_of(r, b)) && (B.clear_of(r, a) && B.apart(r))) == B.apart(a <> b <> r) : Bool}
      quad(Bool.not(B.overlap(a, b)), B.clear_of(r, b), B.clear_of(r, a), B.apart(r))
    case 1n+z Nil{}:
      {==}
    case 1n++z Con{+a, +r}:
      %Equal.sym(Bool, B.clear_of(Sw.at(z, B.Tile, r), a), B.clear_of(r, a), clear_at(z, r, a)) : {(_ && B.apart(Sw.at(z, B.Tile, r))) == (B.clear_of(r, a) && B.apart(r)) : Bool}
      Equal.cong(Bool, Bool, t => B.clear_of(r, a) && t, B.apart(Sw.at(z, B.Tile, r)), B.apart(r), apart_at(z, r))

def modelled_at(z: Nat, ps: +List<B.Tile>) -> {B.all_modelled(Sw.at(z, B.Tile, ps)) == B.all_modelled(ps) : Bool}:
  match z ps:
    case 0n Nil{}:
      {==}
    case 0n Con{a, Nil{}}:
      {==}
    case 0n Con{+a, Con{+b, +r}}:
      turn_and(B.modelled(B.block_of(b)) || B.idle_driver(b), B.modelled(B.block_of(a)) || B.idle_driver(a), B.all_modelled(r))
    case 1n+z Nil{}:
      {==}
    case 1n++z Con{+a, +r}:
      Equal.cong(Bool, Bool, t => (B.modelled(B.block_of(a)) || B.idle_driver(a)) && t, B.all_modelled(Sw.at(z, B.Tile, r)), B.all_modelled(r), modelled_at(z, r))

def tray_at(z: Nat, ps: +List<B.Tile>) -> {B.has_tray(Sw.at(z, B.Tile, ps)) == B.has_tray(ps) : Bool}:
  match z ps:
    case 0n Nil{}:
      {==}
    case 0n Con{a, Nil{}}:
      {==}
    case 0n Con{+a, Con{+b, +r}}:
      turn_or(B.tray_tile(Some{b}), B.tray_tile(Some{a}), B.has_tray(r))
    case 1n+z Nil{}:
      {==}
    case 1n++z Con{+a, +r}:
      Equal.cong(Bool, Bool, t => B.tray_tile(Some{a}) || t, B.has_tray(Sw.at(z, B.Tile, r)), B.has_tray(r), tray_at(z, r))

def places_e(+z: Nat, s: B.Site) -> {B.places_of(In.e_Site(z, s)) == Pa.eL_Tile(z, B.places_of(s)) : +List<B.Tile>}:
  match s:
    case B.Site{places, feeds, nodes, own}:
      {==}

def places_at(+z: Nat, +d: B.Design, +y: M.Yes(In.ready(z, d))) -> {B.places_of(B.site(In.turned(z, d))) == Pa.eL_Tile(z, B.places_of(B.site(d))) : +List<B.Tile>}:
  Equal.trans(+List<B.Tile>, B.places_of(B.site(In.turned(z, d))), B.places_of(In.e_Site(z, B.site(d))), Pa.eL_Tile(z, B.places_of(B.site(d))),
    Equal.cong(B.Site, +List<B.Tile>, s => B.places_of(s), B.site(In.turned(z, d)), In.e_Site(z, B.site(d)), In.site_at(z, d, y)), places_e(z, B.site(d)))

def tiles_turned(+z: Nat, d: B.Design) -> {B.tiles_of(In.turned(z, d)) == Sw.at(z, B.Tile, B.tiles_of(d)) : +List<B.Tile>}:
  match d:
    case B.Design{B.Layout{w, h, tiles}, ins, outs, grid}:
      {==}

def placed_at(+z: Nat, +d: B.Design, +y: M.Yes(In.ready(z, d))) -> {B.placed(In.turned(z, d)) == B.placed(d) : Bool}:
  +ps = B.places_of(B.site(d))
  +ts = B.tiles_of(d)
  %Equal.sym(+List<B.Tile>, B.places_of(B.site(In.turned(z, d))), Pa.eL_Tile(z, ps), places_at(z, d, y)) : {(B.all_modelled(B.tiles_of(In.turned(z, d))) && B.apart(_)) == B.placed(d) : Bool}
  %Equal.sym(Bool, B.apart(Pa.eL_Tile(z, ps)), B.apart(ps), apart_at(z, ps)) : {(B.all_modelled(B.tiles_of(In.turned(z, d))) && _) == B.placed(d) : Bool}
  %Equal.sym(+List<B.Tile>, B.tiles_of(In.turned(z, d)), Sw.at(z, B.Tile, ts), tiles_turned(z, d)) : {(B.all_modelled(_) && B.apart(ps)) == B.placed(d) : Bool}
  Equal.cong(Bool, Bool, t => t && B.apart(ps), B.all_modelled(Sw.at(z, B.Tile, ts)), B.all_modelled(ts), modelled_at(z, ts))

# ---- No plastanium conveyor outside ----

def tray_app.go(u: Bool, +r: +List<B.Tile>, +bs: +List<B.Tile>, +a: {(u || B.has_tray(r)) == False{} : Bool}, +b: {B.has_tray(bs) == False{} : Bool},
  more: {B.has_tray(r) == False{} : Bool} -> {B.has_tray(In.app(r, bs)) == False{} : Bool}) -> {(u || B.has_tray(In.app(r, bs))) == False{} : Bool}:
  match u:
    case True{}:
      a
    case False{}:
      more(a)

def tray_app(as: +List<B.Tile>, +bs: +List<B.Tile>, +a: {B.has_tray(as) == False{} : Bool}, +b: {B.has_tray(bs) == False{} : Bool}) -> {B.has_tray(In.app(as, bs)) == False{} : Bool}:
  match as:
    case Nil{}:
      b
    case Con{+t, +r}:
      tray_app.go(B.tray_tile(Some{t}), r, bs, a, b, h => tray_app(r, bs, h, b))

def tray_shift(ts: +List<B.Tile>) -> {B.has_tray(B.shift(ts)) == B.has_tray(ts) : Bool}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, x, y, rot, i, t, l}, +r}:
      Equal.cong(Bool, Bool, t => B.stack_block(b) || t, B.has_tray(B.shift(r)), B.has_tray(r), tray_shift(r))

def tray_backs(ls: +List<B.Lead>) -> {B.has_tray(B.backs(ls)) == False{} : Bool}:
  match ls:
    case Nil{}:
      {==}
    case Con{B.Lead{item, entry, Game.Link{x, y}, dir, rate}, +r}:
      tray_backs(r)

def tray_extra(d: B.Drains, direct: Bool, +x: Nat, +y: Nat, dir: Game.Rot, +e: {B.has_tray(B.drain_extra(d)) == False{} : Bool}) -> {B.has_tray(B.drain_extra(B.drain(direct, x, y, dir, d))) == False{} : Bool}:
  match d direct dir:
    case B.Drains{es, vs} True{} dir:
      e
    case B.Drains{es, vs} False{} Game.East{}:
      e
    case B.Drains{es, vs} False{} Game.North{}:
      e
    case B.Drains{es, vs} False{} Game.West{}:
      e
    case B.Drains{es, vs} False{} Game.South{}:
      e

def tray_void(d: B.Drains, direct: Bool, +x: Nat, +y: Nat, dir: Game.Rot, +e: {B.has_tray(B.voids_of(d)) == False{} : Bool}) -> {B.has_tray(B.voids_of(B.drain(direct, x, y, dir, d))) == False{} : Bool}:
  match d direct dir:
    case B.Drains{es, vs} True{} Game.East{}:
      e
    case B.Drains{es, vs} True{} Game.North{}:
      e
    case B.Drains{es, vs} True{} Game.West{}:
      e
    case B.Drains{es, vs} True{} Game.South{}:
      e
    case B.Drains{es, vs} False{} Game.East{}:
      e
    case B.Drains{es, vs} False{} Game.North{}:
      e
    case B.Drains{es, vs} False{} Game.West{}:
      e
    case B.Drains{es, vs} False{} Game.South{}:
      e

def tray_drains(outs: +List<P.Outlet>, +ts: +List<B.Tile>) -> {B.has_tray(B.drain_extra(B.drains(outs, ts))) == False{} : Bool}:
  match outs:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +dir}, +r}:
      tray_extra(B.drains(r, ts), B.faces_out(B.find(ts, 0n, 4n+x, 4n+y), dir), 4n+x, 4n+y, dir, tray_drains(r, ts))

def tray_voids(outs: +List<P.Outlet>, +ts: +List<B.Tile>) -> {B.has_tray(B.voids_of(B.drains(outs, ts))) == False{} : Bool}:
  match outs:
    case Nil{}:
      {==}
    case Con{P.Outlet{+x, +y, +dir}, +r}:
      tray_void(B.drains(r, ts), B.faces_out(B.find(ts, 0n, 4n+x, 4n+y), dir), 4n+x, 4n+y, dir, tray_voids(r, ts))

# The block that stands outside an inlet, whatever the rate.
def stands(e: B.Entry) -> Maybe<&2, B.Block>:
  match e:
    case B.Direct{}:
      None{}
    case B.Pushed{b}:
      Some{b}
    case B.Beamed{b}:
      Some{b}

# It is no plastanium conveyor, and it takes a turn in the update order.
def plain(m: Maybe<&2, B.Block>) -> Bool:
  match m:
    case None{}:
      True{}
    case Some{+b}:
      Bool.not(B.stack_block(b)) && B.updates(b)

def plain_belt(yes: Bool, +b: B.Block, +h: M.Yes(plain(Some{b}))) -> M.Yes(plain(stands(B.belt_entry(yes, b)))):
  match yes:
    case True{}:
      {==}
    case False{}:
      h

def plain_bridge(yes: Bool, +b: B.Block, +h: M.Yes(plain(Some{b}))) -> M.Yes(plain(stands(B.bridge_entry(yes, b)))):
  match yes:
    case True{}:
      h
    case False{}:
      {==}

def plain_of(b: B.Block, +aligned: Bool, +bare: Bool, +fast: Bool) -> M.Yes(plain(stands(B.entry_of(b, aligned, bare, fast)))):
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      plain_belt(aligned, B.Conveyor{}, {==})
    case B.Titanium{}:
      plain_belt(aligned, B.Titanium{}, {==})
    case B.Armored{}:
      plain_belt(aligned, B.Armored{}, {==})
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      plain_bridge(bare, B.Bridge{}, {==})
    case B.Phase{}:
      plain_bridge(bare || fast, B.Phase{}, {==})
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

def plain_kind(s: Maybe<&2, B.Spot>, +from: Game.Rot, +rate: Rate.Rate) -> M.Yes(plain(stands(B.entry_kind(s, from, rate)))):
  match s:
    case None{}:
      {==}
    case Some{B.Spot{k, B.Tile{b, x, y, rot, item, to, links}}}:
      plain_of(b, P.same_rot(rot, B.back(from)), B.no_link(to), B.fast(rate))

def off(b: Bool, +h: M.Yes(Bool.not(b))) -> {b == False{} : Bool}:
  match b:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(h))
    case False{}:
      {==}

def tray_outside(+b: B.Block, at: Game.Link, +rot: Game.Rot, +to: Maybe<&2, Game.Link>, +r: +List<B.Tile>, +h: M.Yes(Bool.not(B.stack_block(b))), +e: {B.has_tray(r) == False{} : Bool}) ->
    {B.has_tray(B.outside(b, at, rot, to) <> r) == False{} : Bool}:
  match at:
    case Game.Link{x, y}:
      %Equal.sym(Bool, B.stack_block(b), False{}, off(B.stack_block(b), h)) : {(_ || B.has_tray(r)) == False{} : Bool}
      e

def tray_join(e: B.Entry, +s: Maybe<&2, B.Spot>, +k: Nat, +x: Nat, +y: Nat, +from: Game.Rot, +item: M.Item, +rate: Rate.Rate, rest: B.Leads, +h: M.Yes(plain(stands(e))),
  +t: {B.has_tray(B.extra_of(rest)) == False{} : Bool}) -> {B.has_tray(B.extra_of(B.join(B.led(e, s, k, x, y, from, item, rate), k, rest))) == False{} : Bool}:
  match e rest:
    case B.Direct{} B.Leads{es, ls, gs}:
      t
    case B.Pushed{+b} B.Leads{+es, ls, gs}:
      tray_outside(b, B.ahead(x, y, from, 1n), B.back(from), None{}, es, M.left(Bool.not(B.stack_block(b)), B.updates(b), h), t)
    case B.Beamed{+b} B.Leads{+es, ls, gs}:
      tray_outside(b, B.ahead(x, y, from, 2n), B.back(from), Some{Game.Link{x, y}}, es, M.left(Bool.not(B.stack_block(b)), B.updates(b), h), t)

def tray_leads(ins: +List<P.Inlet>, +ts: +List<B.Tile>, +k: Nat) -> {B.has_tray(B.extra_of(B.leads(ins, ts, k))) == False{} : Bool}:
  match ins:
    case Nil{}:
      {==}
    case Con{P.Inlet{+x, +y, +from, +item, +rate}, +r}:
      +s = B.find(ts, 0n, 4n+x, 4n+y)
      +ld = B.led(B.entry_kind(s, from, rate), s, k, 4n+x, 4n+y, from, item, rate)
      tray_join(B.entry_kind(s, from, rate), s, k, 4n+x, 4n+y, from, item, rate, B.leads(r, ts, B.next(ld, k)), plain_kind(s, from, rate), tray_leads(r, ts, B.next(ld, k)))

# A print without plastanium conveyors has none on its site.
def no_tray(d: B.Design, +h: {B.has_tray(B.tiles_of(d)) == False{} : Bool}) -> {B.has_tray(B.places_of(B.site(d))) == False{} : Bool}:
  match d:
    case B.Design{B.Layout{w, k, +tiles}, +ins, +outs, +grid}:
      +ts = B.shift(tiles)
      +ld = B.leads(ins, ts, B.tlen(ts))
      +dr = B.drains(outs, ts)
      tray_app(ts, In.around(ld, dr), Equal.trans(Bool, B.has_tray(ts), B.has_tray(tiles), False{}, tray_shift(tiles), h),
        tray_app(B.extra_of(ld), In.app(B.drain_extra(dr), In.app(B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr))), tray_leads(ins, ts, B.tlen(ts)),
          tray_app(B.drain_extra(dr), In.app(B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr)), tray_drains(outs, ts),
            tray_app(B.backs(B.grouped(B.leads_of(ld))), B.voids_of(dr), tray_backs(B.grouped(B.leads_of(ld))), tray_voids(outs, ts)))))

# ---- The start ----

def going(+s: B.Site, +t: M.Timing, +l: B.Luck, +p: Bool, +ks: +List<Nat>) -> B.Live:
  L.reorder(B.Live{B.plant_of(s, t, l), B.start(s, l, Bool.not(p) || B.dock_short(s, l))}, ks)

def old_luck(+z: Nat, +ps: +List<B.Tile>, l: B.Luck) -> B.Luck:
  match l:
    case B.Luck{orders, used}:
      B.Luck{Sr.old_ords(z, ps, orders), Sr.old_uses(z, ps, used)}

# The site, with both places, apart, at most one node and no plastanium.
def fine(+z: Nat, +ps: +List<B.Tile>) -> Bool:
  Pa.fitsL_Tile(z, ps) && (Si.calm(z, ps) && Bool.not(B.has_tray(ps)))

def begun(+ps: +List<B.Tile>, +fs: +List<B.Feed>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +os: +List<B.Row>, +levels: +List<Nat>, +ks: +List<Nat>, +p: Bool, +tray: Bool) -> B.Live:
  B.Live{B.Plant{B.trays(tray, parts, ps, os), fs}, B.State{cells, ks, levels, 0n, False{}, Bool.not(p) || B.short_of(B.docked(tray, ps, os))}}

law going_at:
  for +z: Nat
  for s: B.Site
  for +t: M.Timing
  for l: B.Luck
  for +p: Bool
  for +ks: +List<Nat>
  for +h: M.Yes(fine(z, B.places_of(s)))
  {going(In.e_Site(z, s), t, l, p, ks) == St.e_Live(z, going(s, t, old_luck(z, B.places_of(s), l), p, St.eL_Nat(z, ks))) : B.Live}

def going_at(z, s, t, l, p, ks, h):
  match s l:
    case B.Site{+ps, +fs, +nodes, +own} B.Luck{+orders, +used}:
      +fi = {M.left(Pa.fitsL_Tile(z, ps), Si.calm(z, ps) && Bool.not(B.has_tray(ps)), h) : M.Yes(Pa.fitsL_Tile(z, ps))}
      +more = {M.right(Pa.fitsL_Tile(z, ps), Si.calm(z, ps) && Bool.not(B.has_tray(ps)), h) : M.Yes(Si.calm(z, ps) && Bool.not(B.has_tray(ps)))}
      +c = {M.left(Si.calm(z, ps), Bool.not(B.has_tray(ps)), more) : M.Yes(Si.calm(z, ps))}
      +no = {off(B.has_tray(ps), M.right(Si.calm(z, ps), Bool.not(B.has_tray(ps)), more)) : {B.has_tray(ps) == False{} : Bool}}
      +pe = Pa.eL_Tile(z, ps)
      +fe = St.eL_Feed(z, fs)
      +od = Sr.old_ords(z, ps, orders)
      +ud = Sr.old_uses(z, ps, used)
      +on = B.power(ps, nodes, own)
      +g = {Si.power_fits(z, ps, nodes, own, Si.fit_of(z, ps, fi)) : M.Yes(Sw.fits(z, Bool, on))}
      +old = Sr.old_parts(z, ps, t, on, orders)
      +co = Sr.old_cells(z, ps, orders, used)
      +kd = St.eL_Nat(z, ks)
      +pt = {%Equal.sym(+List<Bool>, B.power(pe, St.eL_Nat(z, nodes), St.eL_Nat(z, own)), Sw.at(z, Bool, on), Si.power_at(z, ps, nodes, own, fi, c)) : {B.parts(pe, 0n, pe, t, _, orders) == St.eL_Part(z, old) : +List<B.Part>}
        Sr.parts_at(z, ps, t, on, orders, fi, g) : {B.parts(pe, 0n, pe, t, B.power(pe, St.eL_Nat(z, nodes), St.eL_Nat(z, own)), orders) == St.eL_Part(z, old) : +List<B.Part>}}
      +end = St.e_Live(z, begun(ps, fs, old, co, od, B.zeros(fs), kd, p, B.has_tray(ps)))
      %Equal.sym(Bool, B.has_tray(pe), B.has_tray(ps), tray_at(z, ps)) :
        {begun(pe, fe, B.parts(pe, 0n, pe, t, B.power(pe, St.eL_Nat(z, nodes), St.eL_Nat(z, own)), orders), Sr.new_cells(z, ps, orders, used), orders, B.zeros(fe), ks, p, _) == end : B.Live}
      %Equal.sym(Bool, B.has_tray(ps), False{}, no) :
        {begun(pe, fe, B.parts(pe, 0n, pe, t, B.power(pe, St.eL_Nat(z, nodes), St.eL_Nat(z, own)), orders), Sr.new_cells(z, ps, orders, used), orders, B.zeros(fe), ks, p, _) == St.e_Live(z, begun(ps, fs, old, co, od, B.zeros(fs), kd, p, _)) : B.Live}
      %Equal.sym(+List<B.Part>, B.parts(pe, 0n, pe, t, B.power(pe, St.eL_Nat(z, nodes), St.eL_Nat(z, own)), orders), St.eL_Part(z, old), pt) :
        {begun(pe, fe, _, Sr.new_cells(z, ps, orders, used), orders, B.zeros(fe), ks, p, False{}) == St.e_Live(z, begun(ps, fs, old, co, od, B.zeros(fs), kd, p, False{})) : B.Live}
      %Equal.sym(+List<B.Cell>, Sr.new_cells(z, ps, orders, used), St.eL_Cell(z, co), Sr.cells_at(z, ps, orders, used, fi)) :
        {begun(pe, fe, St.eL_Part(z, old), _, orders, B.zeros(fe), ks, p, False{}) == St.e_Live(z, begun(ps, fs, old, co, od, B.zeros(fs), kd, p, False{})) : B.Live}
      %Equal.sym(+List<Nat>, B.zeros(fe), B.zeros(fs), In.zeros_at(z, fs)) :
        {begun(pe, fe, St.eL_Part(z, old), St.eL_Cell(z, co), orders, _, ks, p, False{}) == St.e_Live(z, begun(ps, fs, old, co, od, B.zeros(fs), kd, p, False{})) : B.Live}
      %In.nos_nos(z, ks) : {begun(pe, fe, St.eL_Part(z, old), St.eL_Cell(z, co), orders, B.zeros(fs), _, p, False{}) == St.e_Live(z, begun(ps, fs, old, co, od, B.zeros(fs), kd, p, False{})) : B.Live}
      {==}

def going_fits(+z: Nat, s: B.Site, +t: M.Timing, l: B.Luck, +p: Bool, +ks: +List<Nat>, +h: M.Yes(fine(z, B.places_of(s)))) -> M.Yes(St.fits_Live(z, going(s, t, l, p, ks))):
  match s l:
    case B.Site{+ps, +fs, +nodes, +own} B.Luck{+orders, +used}:
      +f = {Si.fit_of(z, ps, M.left(Pa.fitsL_Tile(z, ps), Si.calm(z, ps) && Bool.not(B.has_tray(ps)), h)) : M.Yes(Sw.fits(z, B.Tile, ps))}
      +more = {M.right(Pa.fitsL_Tile(z, ps), Si.calm(z, ps) && Bool.not(B.has_tray(ps)), h) : M.Yes(Si.calm(z, ps) && Bool.not(B.has_tray(ps)))}
      +pt = B.parts(ps, 0n, ps, t, B.power(ps, nodes, own), orders)
      +ce = B.cells(ps, 0n, ps, orders, used)
      %Equal.sym(Bool, B.has_tray(ps), False{}, off(B.has_tray(ps), M.right(Si.calm(z, ps), Bool.not(B.has_tray(ps)), more))) :
        M.Yes(St.fitsL_Part(z, B.trays(_, pt, ps, orders)) && St.fitsL_Cell(z, ce))
      M.joined(St.fitsL_Part(z, pt), St.fitsL_Cell(z, ce), Sr.parts_fit(z, ps, 0n, ps, t, B.power(ps, nodes, own), orders, f), Sr.cells_fit(z, ps, 0n, ps, orders, used, f))
