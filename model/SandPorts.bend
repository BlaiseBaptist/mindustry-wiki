import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./KeepUp.bend as K
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R

# Written by explore/final46/make_sand.py.
# AutoPorts for a print with its sand inlet first.

# A phase conveyor with a link of its own: how it is supplied depends on the rate.
# The feeds with sand first: the rates x of sand and y of coal.
def two_fed(+fs: +List<B.Feed>, +x: R.Rate, +y: R.Rate) -> +List<B.Feed>:
  [K.fed_by(K.first_fed(fs), M.Sand{}, x), K.fed_by(K.first_fed(K.after_fed(fs)), M.Coal{}, y)]

def beam_at(x: Maybe<&2, B.Spot>) -> Bool:
  match x:
    case None{}:
      False{}
    case Some{B.Spot{k, B.Tile{b, x, y, rot, item, to, links}}}:
      B.is_phase(b) && Bool.not(B.no_link(to))

# One coal inlet and then one sand inlet.
def ports_ok(d: B.Design) -> Bool:
  match d:
    case B.Design{B.Layout{w, h, +tiles}, Con{P.Inlet{x, y, from, M.Sand{}, r}, Con{P.Inlet{x2, y2, from2, M.Coal{}, r2}, Nil{}}}, outs, grid}:
      Bool.not(beam_at(B.find(B.shift(tiles), 0n, 4n+x, 4n+y))) && Bool.not(beam_at(B.find(B.shift(tiles), 0n, 4n+x2, 4n+y2)))
    case o:
      False{}

def entry_same(x: Maybe<&2, B.Spot>, +from: Game.Rot, +r: R.Rate, +r2: R.Rate, +h: M.Yes(Bool.not(beam_at(x)))) -> {B.entry_kind(x, from, r) == B.entry_kind(x, from, r2) : B.Entry}:
  match x:
    case None{}:
      {==}
    case Some{B.Spot{+k, B.Tile{B.Smelter{}, +x, +y, +rot, +item, +to, +links}}}:
      {==}
    case Some{B.Spot{+k, B.Tile{B.Node{}, +x, +y, +rot, +item, +to, +links}}}:
      {==}
    case Some{B.Spot{+k, B.Tile{B.Conveyor{}, +x, +y, +rot, +item, +to, +links}}}:
      {==}
    case Some{B.Spot{+k, B.Tile{B.Titanium{}, +x, +y, +rot, +item, +to, +links}}}:
      {==}
    case Some{B.Spot{+k, B.Tile{B.Armored{}, +x, +y, +rot, +item, +to, +links}}}:
      {==}
    case Some{B.Spot{+k, B.Tile{B.Plastanium{}, +x, +y, +rot, +item, +to, +links}}}:
      {==}
    case Some{B.Spot{+k, B.Tile{B.Junction{}, +x, +y, +rot, +item, +to, +links}}}:
      {==}
    case Some{B.Spot{+k, B.Tile{B.Bridge{}, +x, +y, +rot, +item, +to, +links}}}:
      {==}
    case Some{B.Spot{+k, B.Tile{B.Phase{}, +x, +y, +rot, +item, None{}, +links}}}:
      {==}
    case Some{B.Spot{+k, B.Tile{B.Phase{}, +x, +y, +rot, +item, Some{+to}, +links}}}:
      Empty.absurd({B.entry_kind(Some{B.Spot{k, B.Tile{B.Phase{}, x, y, rot, item, Some{to}, links}}}, from, r) == B.entry_kind(Some{B.Spot{k, B.Tile{B.Phase{}, x, y, rot, item, Some{to}, links}}}, from, r2) : B.Entry}, M.clash(h))
    case Some{B.Spot{+k, B.Tile{B.Sorter{}, +x, +y, +rot, +item, +to, +links}}}:
      {==}
    case Some{B.Spot{+k, B.Tile{B.Inverted{}, +x, +y, +rot, +item, +to, +links}}}:
      {==}
    case Some{B.Spot{+k, B.Tile{B.Router{}, +x, +y, +rot, +item, +to, +links}}}:
      {==}
    case Some{B.Spot{+k, B.Tile{B.Distributor{}, +x, +y, +rot, +item, +to, +links}}}:
      {==}
    case Some{B.Spot{+k, B.Tile{B.Overflow{}, +x, +y, +rot, +item, +to, +links}}}:
      {==}
    case Some{B.Spot{+k, B.Tile{B.Underflow{}, +x, +y, +rot, +item, +to, +links}}}:
      {==}
    case Some{B.Spot{+k, B.Tile{B.Unloader{}, +x, +y, +rot, +item, +to, +links}}}:
      {==}
    case Some{B.Spot{+k, B.Tile{B.Driver{}, +x, +y, +rot, +item, +to, +links}}}:
      {==}
    case Some{B.Spot{+k, B.Tile{B.Void{}, +x, +y, +rot, +item, +to, +links}}}:
      {==}

# The site s with these two rates.
def refed(s: B.Site, +c: R.Rate, +d: R.Rate) -> B.Site:
  match s:
    case B.Site{places, +feeds, nodes, own}:
      B.Site{places, two_fed(feeds, c, d), nodes, own}

def site_go(e1: B.Entry, e2: B.Entry, +ts: +List<B.Tile>, +dr: B.Drains, +grid: +List<Game.Link>, +n: Nat, +s1: Maybe<&2, B.Spot>, +x1: Nat, +y1: Nat, +f1: Game.Rot, +s2: Maybe<&2, B.Spot>, +x2: Nat, +y2: Nat, +f2: Game.Rot, +c: R.Rate, +s: R.Rate) -> {B.site_of(ts, B.join(B.led(e1, s1, n, x1, y1, f1, M.Sand{}, c), n, B.join(B.led(e2, s2, B.next(B.led(e1, s1, n, x1, y1, f1, M.Sand{}, c), n), x2, y2, f2, M.Coal{}, s), B.next(B.led(e1, s1, n, x1, y1, f1, M.Sand{}, c), n), B.Leads{Nil{}, Nil{}, Nil{}})), dr, grid) == refed(B.site_of(ts, B.join(B.led(e1, s1, n, x1, y1, f1, M.Sand{}, R.Rate{0n, 0n}), n, B.join(B.led(e2, s2, B.next(B.led(e1, s1, n, x1, y1, f1, M.Sand{}, R.Rate{0n, 0n}), n), x2, y2, f2, M.Coal{}, R.Rate{0n, 0n}), B.next(B.led(e1, s1, n, x1, y1, f1, M.Sand{}, R.Rate{0n, 0n}), n), B.Leads{Nil{}, Nil{}, Nil{}})), dr, grid), c, s) : B.Site}:
  match e1 e2:
    case B.Direct{} B.Direct{}:
      {==}
    case B.Direct{} B.Pushed{+b2}:
      {==}
    case B.Direct{} B.Beamed{+b2}:
      {==}
    case B.Pushed{+b1} B.Direct{}:
      {==}
    case B.Pushed{+b1} B.Pushed{+b2}:
      {==}
    case B.Pushed{+b1} B.Beamed{+b2}:
      {==}
    case B.Beamed{+b1} B.Direct{}:
      {==}
    case B.Beamed{+b1} B.Pushed{+b2}:
      {==}
    case B.Beamed{+b1} B.Beamed{+b2}:
      {==}

law site_is:
  for d: B.Design
  for +c: R.Rate
  for +s: R.Rate
  for +h: M.Yes(ports_ok(d))
  {B.site(L.supplied(d, [c, s])) == refed(B.site(L.supplied(d, [R.Rate{0n, 0n}, R.Rate{0n, 0n}])), c, s) : B.Site}

def site_is(d, c, s, h):
  match d:
    case B.Design{B.Layout{+w, +h2, +tiles}, Con{P.Inlet{+x, +y, +from, M.Sand{}, +r}, Con{P.Inlet{+x2, +y2, +from2, M.Sand{}, +r2}, +r3}}, +outs, +grid}:
      Empty.absurd({B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Con{P.Inlet{x, y, from, M.Sand{}, r}, Con{P.Inlet{x2, y2, from2, M.Sand{}, r2}, r3}}, outs, grid}, [c, s])) == refed(B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Con{P.Inlet{x, y, from, M.Sand{}, r}, Con{P.Inlet{x2, y2, from2, M.Sand{}, r2}, r3}}, outs, grid}, [R.Rate{0n, 0n}, R.Rate{0n, 0n}])), c, s) : B.Site}, M.clash(h))
    case B.Design{B.Layout{+w, +h2, +tiles}, Con{P.Inlet{+x, +y, +from, M.Sand{}, +r}, Con{P.Inlet{+x2, +y2, +from2, M.Coal{}, +r2}, Nil{}}}, +outs, +grid}:
      %entry_same(B.find(B.shift(tiles), 0n, 4n+x, 4n+y), from, R.Rate{0n, 0n}, c, M.left(Bool.not(beam_at(B.find(B.shift(tiles), 0n, 4n+x, 4n+y))), Bool.not(beam_at(B.find(B.shift(tiles), 0n, 4n+x2, 4n+y2))), h)) : {B.site_of(B.shift(tiles), B.join(B.led(_, B.find(B.shift(tiles), 0n, 4n+x, 4n+y), B.tlen(B.shift(tiles)), 4n+x, 4n+y, from, M.Sand{}, c), B.tlen(B.shift(tiles)), B.join(B.led(B.entry_kind(B.find(B.shift(tiles), 0n, 4n+x2, 4n+y2), from2, s), B.find(B.shift(tiles), 0n, 4n+x2, 4n+y2), B.next(B.led(_, B.find(B.shift(tiles), 0n, 4n+x, 4n+y), B.tlen(B.shift(tiles)), 4n+x, 4n+y, from, M.Sand{}, c), B.tlen(B.shift(tiles))), 4n+x2, 4n+y2, from2, M.Coal{}, s), B.next(B.led(_, B.find(B.shift(tiles), 0n, 4n+x, 4n+y), B.tlen(B.shift(tiles)), 4n+x, 4n+y, from, M.Sand{}, c), B.tlen(B.shift(tiles))), B.Leads{Nil{}, Nil{}, Nil{}})), B.drains(outs, B.shift(tiles)), grid) == refed(B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Con{P.Inlet{x, y, from, M.Sand{}, r}, Con{P.Inlet{x2, y2, from2, M.Coal{}, r2}, Nil{}}}, outs, grid}, [R.Rate{0n, 0n}, R.Rate{0n, 0n}])), c, s) : B.Site}
      %entry_same(B.find(B.shift(tiles), 0n, 4n+x2, 4n+y2), from2, R.Rate{0n, 0n}, s, M.right(Bool.not(beam_at(B.find(B.shift(tiles), 0n, 4n+x, 4n+y))), Bool.not(beam_at(B.find(B.shift(tiles), 0n, 4n+x2, 4n+y2))), h)) : {B.site_of(B.shift(tiles), B.join(B.led(B.entry_kind(B.find(B.shift(tiles), 0n, 4n+x, 4n+y), from, R.Rate{0n, 0n}), B.find(B.shift(tiles), 0n, 4n+x, 4n+y), B.tlen(B.shift(tiles)), 4n+x, 4n+y, from, M.Sand{}, c), B.tlen(B.shift(tiles)), B.join(B.led(_, B.find(B.shift(tiles), 0n, 4n+x2, 4n+y2), B.next(B.led(B.entry_kind(B.find(B.shift(tiles), 0n, 4n+x, 4n+y), from, R.Rate{0n, 0n}), B.find(B.shift(tiles), 0n, 4n+x, 4n+y), B.tlen(B.shift(tiles)), 4n+x, 4n+y, from, M.Sand{}, c), B.tlen(B.shift(tiles))), 4n+x2, 4n+y2, from2, M.Coal{}, s), B.next(B.led(B.entry_kind(B.find(B.shift(tiles), 0n, 4n+x, 4n+y), from, R.Rate{0n, 0n}), B.find(B.shift(tiles), 0n, 4n+x, 4n+y), B.tlen(B.shift(tiles)), 4n+x, 4n+y, from, M.Sand{}, c), B.tlen(B.shift(tiles))), B.Leads{Nil{}, Nil{}, Nil{}})), B.drains(outs, B.shift(tiles)), grid) == refed(B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Con{P.Inlet{x, y, from, M.Sand{}, r}, Con{P.Inlet{x2, y2, from2, M.Coal{}, r2}, Nil{}}}, outs, grid}, [R.Rate{0n, 0n}, R.Rate{0n, 0n}])), c, s) : B.Site}
      site_go(B.entry_kind(B.find(B.shift(tiles), 0n, 4n+x, 4n+y), from, R.Rate{0n, 0n}), B.entry_kind(B.find(B.shift(tiles), 0n, 4n+x2, 4n+y2), from2, R.Rate{0n, 0n}), B.shift(tiles), B.drains(outs, B.shift(tiles)), grid, B.tlen(B.shift(tiles)), B.find(B.shift(tiles), 0n, 4n+x, 4n+y), 4n+x, 4n+y, from, B.find(B.shift(tiles), 0n, 4n+x2, 4n+y2), 4n+x2, 4n+y2, from2, c, s)
    case B.Design{B.Layout{+w, +h2, +tiles}, Con{P.Inlet{+x, +y, +from, M.Sand{}, +r}, Con{P.Inlet{+x2, +y2, +from2, M.Coal{}, +r2}, Con{+i3, +r3}}}, +outs, +grid}:
      Empty.absurd({B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Con{P.Inlet{x, y, from, M.Sand{}, r}, Con{P.Inlet{x2, y2, from2, M.Coal{}, r2}, Con{i3, r3}}}, outs, grid}, [c, s])) == refed(B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Con{P.Inlet{x, y, from, M.Sand{}, r}, Con{P.Inlet{x2, y2, from2, M.Coal{}, r2}, Con{i3, r3}}}, outs, grid}, [R.Rate{0n, 0n}, R.Rate{0n, 0n}])), c, s) : B.Site}, M.clash(h))
    case B.Design{B.Layout{+w, +h2, +tiles}, Con{P.Inlet{+x, +y, +from, M.Sand{}, +r}, Con{P.Inlet{+x2, +y2, +from2, M.Silicon{}, +r2}, +r3}}, +outs, +grid}:
      Empty.absurd({B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Con{P.Inlet{x, y, from, M.Sand{}, r}, Con{P.Inlet{x2, y2, from2, M.Silicon{}, r2}, r3}}, outs, grid}, [c, s])) == refed(B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Con{P.Inlet{x, y, from, M.Sand{}, r}, Con{P.Inlet{x2, y2, from2, M.Silicon{}, r2}, r3}}, outs, grid}, [R.Rate{0n, 0n}, R.Rate{0n, 0n}])), c, s) : B.Site}, M.clash(h))
    case B.Design{B.Layout{+w, +h2, +tiles}, Con{P.Inlet{+x, +y, +from, M.Coal{}, +r}, Con{P.Inlet{+x2, +y2, +from2, M.Sand{}, +r2}, +r3}}, +outs, +grid}:
      Empty.absurd({B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Con{P.Inlet{x, y, from, M.Coal{}, r}, Con{P.Inlet{x2, y2, from2, M.Sand{}, r2}, r3}}, outs, grid}, [c, s])) == refed(B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Con{P.Inlet{x, y, from, M.Coal{}, r}, Con{P.Inlet{x2, y2, from2, M.Sand{}, r2}, r3}}, outs, grid}, [R.Rate{0n, 0n}, R.Rate{0n, 0n}])), c, s) : B.Site}, M.clash(h))
    case B.Design{B.Layout{+w, +h2, +tiles}, Con{P.Inlet{+x, +y, +from, M.Coal{}, +r}, Con{P.Inlet{+x2, +y2, +from2, M.Coal{}, +r2}, +r3}}, +outs, +grid}:
      Empty.absurd({B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Con{P.Inlet{x, y, from, M.Coal{}, r}, Con{P.Inlet{x2, y2, from2, M.Coal{}, r2}, r3}}, outs, grid}, [c, s])) == refed(B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Con{P.Inlet{x, y, from, M.Coal{}, r}, Con{P.Inlet{x2, y2, from2, M.Coal{}, r2}, r3}}, outs, grid}, [R.Rate{0n, 0n}, R.Rate{0n, 0n}])), c, s) : B.Site}, M.clash(h))
    case B.Design{B.Layout{+w, +h2, +tiles}, Con{P.Inlet{+x, +y, +from, M.Coal{}, +r}, Con{P.Inlet{+x2, +y2, +from2, M.Silicon{}, +r2}, +r3}}, +outs, +grid}:
      Empty.absurd({B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Con{P.Inlet{x, y, from, M.Coal{}, r}, Con{P.Inlet{x2, y2, from2, M.Silicon{}, r2}, r3}}, outs, grid}, [c, s])) == refed(B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Con{P.Inlet{x, y, from, M.Coal{}, r}, Con{P.Inlet{x2, y2, from2, M.Silicon{}, r2}, r3}}, outs, grid}, [R.Rate{0n, 0n}, R.Rate{0n, 0n}])), c, s) : B.Site}, M.clash(h))
    case B.Design{B.Layout{+w, +h2, +tiles}, Con{P.Inlet{+x, +y, +from, M.Silicon{}, +r}, Con{P.Inlet{+x2, +y2, +from2, M.Sand{}, +r2}, +r3}}, +outs, +grid}:
      Empty.absurd({B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Con{P.Inlet{x, y, from, M.Silicon{}, r}, Con{P.Inlet{x2, y2, from2, M.Sand{}, r2}, r3}}, outs, grid}, [c, s])) == refed(B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Con{P.Inlet{x, y, from, M.Silicon{}, r}, Con{P.Inlet{x2, y2, from2, M.Sand{}, r2}, r3}}, outs, grid}, [R.Rate{0n, 0n}, R.Rate{0n, 0n}])), c, s) : B.Site}, M.clash(h))
    case B.Design{B.Layout{+w, +h2, +tiles}, Con{P.Inlet{+x, +y, +from, M.Silicon{}, +r}, Con{P.Inlet{+x2, +y2, +from2, M.Coal{}, +r2}, +r3}}, +outs, +grid}:
      Empty.absurd({B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Con{P.Inlet{x, y, from, M.Silicon{}, r}, Con{P.Inlet{x2, y2, from2, M.Coal{}, r2}, r3}}, outs, grid}, [c, s])) == refed(B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Con{P.Inlet{x, y, from, M.Silicon{}, r}, Con{P.Inlet{x2, y2, from2, M.Coal{}, r2}, r3}}, outs, grid}, [R.Rate{0n, 0n}, R.Rate{0n, 0n}])), c, s) : B.Site}, M.clash(h))
    case B.Design{B.Layout{+w, +h2, +tiles}, Con{P.Inlet{+x, +y, +from, M.Silicon{}, +r}, Con{P.Inlet{+x2, +y2, +from2, M.Silicon{}, +r2}, +r3}}, +outs, +grid}:
      Empty.absurd({B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Con{P.Inlet{x, y, from, M.Silicon{}, r}, Con{P.Inlet{x2, y2, from2, M.Silicon{}, r2}, r3}}, outs, grid}, [c, s])) == refed(B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Con{P.Inlet{x, y, from, M.Silicon{}, r}, Con{P.Inlet{x2, y2, from2, M.Silicon{}, r2}, r3}}, outs, grid}, [R.Rate{0n, 0n}, R.Rate{0n, 0n}])), c, s) : B.Site}, M.clash(h))
    case B.Design{B.Layout{+w, +h2, +tiles}, Con{P.Inlet{+x, +y, +from, M.Sand{}, +r}, Nil{}}, +outs, +grid}:
      Empty.absurd({B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Con{P.Inlet{x, y, from, M.Sand{}, r}, Nil{}}, outs, grid}, [c, s])) == refed(B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Con{P.Inlet{x, y, from, M.Sand{}, r}, Nil{}}, outs, grid}, [R.Rate{0n, 0n}, R.Rate{0n, 0n}])), c, s) : B.Site}, M.clash(h))
    case B.Design{B.Layout{+w, +h2, +tiles}, Con{P.Inlet{+x, +y, +from, M.Coal{}, +r}, Nil{}}, +outs, +grid}:
      Empty.absurd({B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Con{P.Inlet{x, y, from, M.Coal{}, r}, Nil{}}, outs, grid}, [c, s])) == refed(B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Con{P.Inlet{x, y, from, M.Coal{}, r}, Nil{}}, outs, grid}, [R.Rate{0n, 0n}, R.Rate{0n, 0n}])), c, s) : B.Site}, M.clash(h))
    case B.Design{B.Layout{+w, +h2, +tiles}, Con{P.Inlet{+x, +y, +from, M.Silicon{}, +r}, Nil{}}, +outs, +grid}:
      Empty.absurd({B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Con{P.Inlet{x, y, from, M.Silicon{}, r}, Nil{}}, outs, grid}, [c, s])) == refed(B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Con{P.Inlet{x, y, from, M.Silicon{}, r}, Nil{}}, outs, grid}, [R.Rate{0n, 0n}, R.Rate{0n, 0n}])), c, s) : B.Site}, M.clash(h))
    case B.Design{B.Layout{+w, +h2, +tiles}, Nil{}, +outs, +grid}:
      Empty.absurd({B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Nil{}, outs, grid}, [c, s])) == refed(B.site(L.supplied(B.Design{B.Layout{w, h2, tiles}, Nil{}, outs, grid}, [R.Rate{0n, 0n}, R.Rate{0n, 0n}])), c, s) : B.Site}, M.clash(h))

def tiles_same(d: B.Design, +rs: +List<R.Rate>, +ss: +List<R.Rate>) -> {B.tiles_of(L.supplied(d, rs)) == B.tiles_of(L.supplied(d, ss)) : +List<B.Tile>}:
  match d:
    case B.Design{B.Layout{+w, +h, +tiles}, +ins, +outs, +grid}:
      {==}

def refed_places(s: B.Site, +c: R.Rate, +d: R.Rate) -> {B.places_of(refed(s, c, d)) == B.places_of(s) : +List<B.Tile>}:
  match s:
    case B.Site{+places, +feeds, +nodes, +own}:
      {==}

# The rates don't matter for whether the blocks have room.
def placed_same(+d: B.Design, +c: R.Rate, +s: R.Rate, +h: M.Yes(ports_ok(d)), +k: M.Yes(B.placed(L.supplied(d, [R.Rate{0n, 0n}, R.Rate{0n, 0n}])))) -> M.Yes(B.placed(L.supplied(d, [c, s]))):
  %tiles_same(d, [R.Rate{0n, 0n}, R.Rate{0n, 0n}], [c, s]) : M.Yes(B.all_modelled(_) && B.apart(B.places_of(B.site(L.supplied(d, [c, s])))))
  %Equal.sym(B.Site, B.site(L.supplied(d, [c, s])), refed(B.site(L.supplied(d, [R.Rate{0n, 0n}, R.Rate{0n, 0n}])), c, s), site_is(d, c, s, h)) : M.Yes(B.all_modelled(B.tiles_of(L.supplied(d, [R.Rate{0n, 0n}, R.Rate{0n, 0n}]))) && B.apart(B.places_of(_)))
  %Equal.sym(+List<B.Tile>, B.places_of(refed(B.site(L.supplied(d, [R.Rate{0n, 0n}, R.Rate{0n, 0n}])), c, s)), B.places_of(B.site(L.supplied(d, [R.Rate{0n, 0n}, R.Rate{0n, 0n}]))), refed_places(B.site(L.supplied(d, [R.Rate{0n, 0n}, R.Rate{0n, 0n}])), c, s)) : M.Yes(B.all_modelled(B.tiles_of(L.supplied(d, [R.Rate{0n, 0n}, R.Rate{0n, 0n}]))) && B.apart(_))
  k
