import Base
import ./Blocks.bend as B
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./GenAutoCert.bend as C
import ./GenAutoDoor.bend as D
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenLuck.bend as Lu
import ./GenMoves.bend as Mo
import ./GenPhaseEnd.bend as En
import ./GenUp.bend as Up
import ./Law.bend as Lw
import ./Machine.bend as M
import ./Rate.bend as R

# The check of a print with its certificate: ok(rec, p, cert). For a print given in full the kernel works it out to
# True. GenAuto.sound is to say that then the print keeps up (GenAutoInv.Sound). Only definitions here.
# It is Auto.ok for any recipe with one kind of maker, any number of lines, and GenBlocks.

# ---- The recipe ----

def no_maker() -> G.Maker:
  G.Maker{0n, 1n, 0n, False{}, 1n, 1, 1, 0n, 0n, Nil{}, 0n, 0n}

def maker_in(ms: +List<G.Maker>) -> G.Maker:
  match ms:
    case Con{k, r}:
      k
    case Nil{}:
      no_maker()

def the_maker(r: G.Recipe) -> G.Maker:
  maker_in(G.makers_of(r))

def one_maker(ms: +List<G.Maker>) -> Bool:
  match ms:
    case Con{k, Nil{}}:
      True{}
    case o:
      False{}

# An item of the goal uses n / c of each item. More than one craft's worth fits.
def uses_ok(us: +List<R.Rate>, ns: +List<Nat>, +c: Nat, +cap: Nat) -> Bool:
  match us ns:
    case Nil{} Nil{}:
      True{}
    case Con{+u, r} Con{+n, s}:
      Nat.is_eq(Nat.mul(R.num(u), c), Nat.mul(n, R.den(u))) && (Nat.is_le(n, cap) && uses_ok(r, s, c, cap))
    case _ _:
      False{}

# The work of an item of the goal is T / c ticks.
def toils_ok(ts: +List<G.Toil>, +mk: G.Maker) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{G.Toil{name, +w}, Nil{}}:
      Nat.is_eq(name, G.name_of(mk)) && Nat.is_eq(Nat.mul(R.num(w), G.count_of(mk)), Nat.mul(G.ticks_of(mk), R.den(w)))
    case o:
      False{}

# How many ticks more than T a craft may take.
def late_of(ts: +List<G.Toil>) -> Nat:
  match ts:
    case Nil{}:
      0n
    case Con{t, r}:
      1n

def recipe_ok(+r: G.Recipe, +mk: G.Maker) -> Bool:
  one_maker(G.makers_of(r)) && (Nat.is_eq(G.goal_of(r), G.makes_of(mk)) && (Nat.is_lt(G.goal_of(r), G.kinds_of(r)) && (Nat.is_eq(C.need(mk, G.goal_of(r)), 0n) &&
    (Nat.is_le(1n, G.count_of(mk)) && (Nat.is_le(G.count_of(mk), G.cap_of(mk)) && (Nat.is_le(2n, G.ticks_of(mk)) &&
      (uses_ok(G.uses_of(r), G.needs_of(mk), G.count_of(mk), G.cap_of(mk)) && toils_ok(G.toils_of(r), mk))))))))

# ---- The blocks ----

# What the updates and the neighbour order don't change.
def bare(p: G.Part) -> G.Part:
  match p:
    case G.Oven{powered, late, gain, full, near}:
      G.Oven{powered, late, 0, 0, Nil{}}
    case G.Span{phase, powered, to, open, near}:
      G.Span{phase, powered, to, open, Nil{}}
    case o:
      o

type Ways is Data:
  Ways{ws: +List<B.Way>}

def ways_in(w: Ways) -> +List<B.Way>:
  match w:
    case Ways{ws}:
      ws

def bares(ts: +List<G.Tile>, +k: Nat, +rec: G.Recipe, +places: +List<G.Tile>, +on: +List<Bool>) -> +List<G.Part>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{+t, r}:
      bare(G.part_of(G.block_of(t), G.rot_of(t), G.set_of(t), t, rec, M.Nominal{}, places, k, B.bool_at(on, k), G.near(places, 0n, t))) <> bares(r, 1n+k, rec, places, on)

def nears(ts: +List<G.Tile>, +places: +List<G.Tile>) -> +List<Ways>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{+t, r}:
      Ways{G.near(places, 0n, t)} <> nears(r, places)

# The blocks of the class. UNLOADERS (claude/bend2-genunload), ROUTERS and JUNCTIONS (claude/bend2-genlines)
# are let in here, each with its case of fit_at.
def known(b: G.Block, +mk: G.Maker) -> Bool:
  match b:
    case G.Factory{+k}:
      L.same_maker(k, mk)
    case G.Node{}:
      True{}
    case G.Large{}:
      True{}
    case G.Conveyor{}:
      True{}
    case G.Titanium{}:
      True{}
    case G.Armored{}:
      True{}
    case G.Sorter{}:
      True{}
    case G.Inverted{}:
      True{}
    case G.Overflow{}:
      True{}
    case G.Underflow{}:
      True{}
    case G.Void{}:
      True{}
    case G.Phase{}:
      True{}
    case o:
      False{}

# One neighbour a side, where that matters: then their order doesn't.
def single(b: G.Block, +ws: +List<B.Way>) -> Bool:
  match b:
    case G.Factory{k}:
      True{}
    case G.Node{}:
      True{}
    case G.Large{}:
      True{}
    case G.Void{}:
      True{}
    case o:
      Lu.spread(ws)

def plain_all(ts: +List<G.Tile>, +mk: G.Maker, +places: +List<G.Tile>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{+t, r}:
      (known(G.block_of(t), mk) && single(G.block_of(t), G.near(places, 0n, t))) && plain_all(r, mk, places)

# ---- What a block is for fits the block ----

# bare: the blocks. near: their neighbours, as placed. spots: what each is for. outs: the outlets.
type Plan is Data:
  Plan{mk: G.Maker, bare: +List<G.Part>, near: +List<Ways>, spots: +List<C.Spot>, outs: +List<Nat>, k: Nat, short: Nat}

def front_of(p: G.Part) -> Maybe<&2, Nat>:
  match p:
    case G.Track{speed, armored, rot, front, aligned}:
      front
    case o:
      None{}

def rot_of(p: G.Part) -> Game.Rot:
  match p:
    case G.Track{speed, armored, rot, front, aligned}:
      rot
    case o:
      Game.East{}

def is_belt(p: G.Part, +quick: Bool) -> Bool:
  match p:
    case G.Track{speed, armored, rot, front, aligned}:
      U32.is_eq(speed, C.speed(quick)) && Bool.not(aligned)
    case o:
      False{}

def is_track(p: G.Part) -> Bool:
  match p:
    case G.Track{speed, armored, rot, front, aligned}:
      True{}
    case o:
      False{}

# A maker with power, if it needs any.
def is_run(p: G.Part) -> Bool:
  match p:
    case G.Oven{powered, late, gain, full, near}:
      powered
    case o:
      False{}

# A block that is updated and never does anything.
def is_end(p: G.Part) -> Bool:
  match p:
    case G.Sink{g}:
      True{}
    case G.Fixed{}:
      True{}
    case o:
      False{}

def is_con(es: +List<Mo.Door>) -> Bool:
  match es:
    case Nil{}:
      False{}
    case Con{e, r}:
      True{}

# Where the items of the belt i end.
def leaves(+ps: +List<G.Part>, +i: Nat, +b: G.Part, +item: Nat) -> +List<Mo.Door>:
  D.ends(ps, front_of(b), rot_of(b), D.on_belt(i), item)

# The outlet at a block: its Drops test for entries of g rounds.
def drops(x: Maybe<&2, C.Spot>, +out: Nat, +g: Nat) -> Maybe<&2, D.Test>:
  match x:
    case Some{C.Drain{fresh, quick, side, due, s}}:
      Some{D.Drops{out, g, quick, side}}
    case o:
      None{}

def opens(x: Maybe<&2, C.Spot>, +out: Nat) -> Maybe<&2, D.Test>:
  match x:
    case Some{C.Drain{fresh, quick, side, due, s}}:
      Some{D.Opens{out, side}}
    case o:
      None{}

def all_may(q: Maybe<&2, D.Test>, +ws: +List<B.Way>, +ps: +List<G.Part>, +i: Nat, +item: Nat) -> Bool:
  match q:
    case None{}:
      False{}
    case Some{+t}:
      D.all_ways(ws, t, ps, i, item)

def some_may(q: Maybe<&2, D.Test>, +ws: +List<B.Way>, +ps: +List<G.Part>, +i: Nat, +item: Nat) -> Bool:
  match q:
    case None{}:
      False{}
    case Some{+t}:
      D.some_way(ws, t, ps, i, item)

# An item leaves a line only into makers, and every maker has a way of its own.
def feeds_all(+xs: +List<C.Spot>, +es: +List<Mo.Door>) -> Bool:
  D.every(D.Makes{xs, True{}}, es) && D.reaches(xs, 0n, es)

# ---- A phase conveyor and its end ----

# A phase conveyor that is linked to the block far and has power.
def is_link(p: G.Part, +far: Nat) -> Bool:
  match p:
    case G.Span{True{}, True{}, Some{B.Way{to, dir}}, open, near}:
      Nat.is_eq(to, far)
    case o:
      False{}

def same_sides(a: B.Sides, b: B.Sides) -> Bool:
  match a b:
    case B.Sides{e, n, w, s} B.Sides{e2, n2, w2, s2}:
      (Bool.not(Bool.xor(e, e2)) && Bool.not(Bool.xor(n, n2))) && (Bool.not(Bool.xor(w, w2)) && Bool.not(Bool.xor(s, s2)))

# One without a link, that a link reaches from side and from nowhere else. Handing on takes no power.
def is_exit(p: G.Part, side: Game.Rot) -> Bool:
  match p:
    case G.Span{True{}, powered, None{}, open, near}:
      same_sides(open, En.open_but(side))
    case o:
      False{}

# An item that the makers use, so it has a place in their needs (GenAutoSpot.ore).
def used(+mk: G.Maker, +item: Nat) -> Bool:
  Nat.is_lt(item, M.len(G.needs_of(mk))) && Nat.is_le(1n, C.need(mk, item))

# The block far is the end of the phase conveyor i, for the same item.
def ends_at(x: Maybe<&2, C.Spot>, +item: Nat, +i: Nat) -> Bool:
  match x:
    case Some{C.Tail{fresh, it, n, r, h, from, side}}:
      Nat.is_eq(it, item) && Nat.is_eq(from, i)
    case o:
      False{}

# The block from is linked to the end i, for the same item.
def links_to(x: Maybe<&2, C.Spot>, +item: Nat, +i: Nat) -> Bool:
  match x:
    case Some{C.Link{fresh, it, n, odd, had, far}}:
      Nat.is_eq(it, item) && Nat.is_eq(far, i)
    case o:
      False{}

# Every maker can be reached over one of these neighbours of the block i.
def reaches_by(xs: +List<C.Spot>, +k: Nat, +ws: +List<B.Way>, +ps: +List<G.Part>, +i: Nat, +item: Nat) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      (Bool.not(D.is_make(Some{x})) || D.some_way(ws, D.Mouth{k}, ps, i, item)) && reaches_by(r, 1n+k, ws, ps, i, item)

# feeds_all for a block that offers its items to all its neighbours.
def feeds_by(+xs: +List<C.Spot>, +ws: +List<B.Way>, +ps: +List<G.Part>, +i: Nat, +item: Nat) -> Bool:
  D.all_ways(ws, D.Makes{xs, True{}}, ps, i, item) && reaches_by(xs, 0n, ws, ps, i, item)

def fit_at(p: Plan, +i: Nat, +b: G.Part, +w: Ways, x: C.Spot) -> Bool:
  match p x:
    case Plan{+mk, +ps, near, +xs, +outs, +k, +short} C.Make{fresh, did, +out, +g, held, steps, rest}:
      (is_run(b) && (C.small(mk, short, g) && B.has_nat(outs, out))) &&
        (all_may(drops(List.get(&2, C.Spot, xs, out), out, g), ways_in(w), ps, i, G.makes_of(mk)) &&
          some_may(opens(List.get(&2, C.Spot, xs, out), out), ways_in(w), ps, i, G.makes_of(mk)))
    case Plan{+mk, +ps, near, +xs, +outs, +k, +short} C.Head{fresh, +item, +quick, due, h}:
      is_belt(b, quick) && feeds_all(xs, leaves(ps, i, b, item))
    case Plan{+mk, +ps, near, +xs, +outs, +k, +short} C.Drain{fresh, +quick, side, due, s}:
      is_belt(b, quick) && (B.has_nat(outs, i) && (C.out_ok(mk, short, xs, i) &&
        (is_con(leaves(ps, i, b, G.makes_of(mk))) && D.every(D.Sells{G.makes_of(mk)}, leaves(ps, i, b, G.makes_of(mk))))))
    case Plan{+mk, +ps, near, +xs, +outs, +k, +short} C.Idle{fresh}:
      is_track(b) || is_end(b)
    case Plan{+mk, +ps, near, +xs, +outs, +k, +short} C.Rest{}:
      True{}
    case Plan{+mk, +ps, near, +xs, +outs, +k, +short} C.Link{fresh, +item, n, odd, had, +far}:
      is_link(b, far) && (used(mk, item) && ends_at(List.get(&2, C.Spot, xs, far), item, i))
    case Plan{+mk, +ps, near, +xs, +outs, +k, +short} C.Tail{fresh, +item, n, r, h, +from, +side}:
      +ws = {ways_in(w) : +List<B.Way>}
      (is_exit(b, side) && (used(mk, item) && links_to(List.get(&2, C.Spot, xs, from), item, i))) &&
        (Bool.not(Lu.has_dir(ws, side)) && feeds_by(xs, ws, ps, i, item))

def fit_all(+p: Plan, bs: +List<G.Part>, ns: +List<Ways>, xs: +List<C.Spot>, +i: Nat) -> Bool:
  match bs ns xs:
    case Con{+b, br} Con{+w, nr} Con{+x, xr}:
      fit_at(p, i, b, w, x) && fit_all(p, br, nr, xr, 1n+i)
    case Nil{} Nil{} Nil{}:
      True{}
    case _ _ _:
      False{}

# The blocks that are updated are in the order once.
def turns(x: C.Spot) -> Nat:
  match x:
    case C.Rest{}:
      0n
    case o:
      1n

def ranks(xs: +List<C.Spot>, bs: +List<G.Tile>, +order: +List<Nat>, +i: Nat) -> Bool:
  match xs bs:
    case Nil{} Nil{}:
      True{}
    case Con{+x, xr} Con{+t, br}:
      (Nat.is_eq(M.ones(G.updates(G.block_of(t))), turns(x)) && Nat.is_eq(Lw.count(order, i), turns(x))) && ranks(xr, br, order, 1n+i)
    case _ _:
      False{}

def makers_in(xs: +List<C.Spot>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{x, r}:
      Nat.add(M.ones(D.is_make(Some{x})), makers_in(r))

# The most a spot has of an item, on it and as credit: an item counts T (GenAutoCert.brim).
def cap(x: C.Spot, +mk: G.Maker, +item: Nat) -> Nat:
  match x:
    case C.Make{fresh, did, out, g, held, steps, rest}:
      Nat.mul(G.ticks_of(mk), Nat.add(G.cap_of(mk), C.need(mk, item)))
    case C.Head{fresh, +i, quick, due, h}:
      C.when(Nat.is_eq(i, item), Nat.mul(8n, G.ticks_of(mk)))
    case C.Link{fresh, +i, n, odd, had, far}:
      C.when(Nat.is_eq(i, item), Nat.mul(10n, G.ticks_of(mk)))
    case C.Tail{fresh, +i, n, r, h, from, side}:
      C.when(Nat.is_eq(i, item), Nat.mul(15n, G.ticks_of(mk)))
    case o:
      0n

def caps(xs: +List<C.Spot>, +mk: G.Maker, +item: Nat) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{+x, r}:
      Nat.add(cap(x, mk, item), caps(r, mk, item))

# With one maker short of the item, holding less than a craft needs, the line and the makers have less than brim.
def tight(+mk: G.Maker, +k: Nat, +xs: +List<C.Spot>, +item: Nat, +lip: C.Lip) -> Bool:
  +t = {G.ticks_of(mk) : Nat}
  +n = {C.need(mk, item) : Nat}
  Nat.is_le(1n+Nat.add(caps(xs, mk, item), Nat.mul(t, Nat.add(Nat.sub(n, 1n), n))), Nat.add(C.brim(mk, k, item, lip), Nat.mul(t, Nat.add(G.cap_of(mk), n))))

# Every spot as at the start: nothing held. n: the items of the recipe, t: ticks of a craft.
def fresh_spot(+n: Nat, +t: Nat, x: C.Spot) -> C.Spot:
  match x:
    case C.Make{fresh, did, out, g, held, steps, rest}:
      C.Make{True{}, False{}, out, g, G.zeros0(n), 0n, t}
    case C.Head{fresh, item, quick, due, h}:
      C.Head{True{}, item, quick, Dr.D0{}, 0n}
    case C.Drain{fresh, quick, side, due, s}:
      C.Drain{True{}, quick, side, Dr.D0{}, 0n}
    case C.Link{fresh, item, i, odd, had, far}:
      C.Link{True{}, item, 0n, False{}, False{}, far}
    case C.Tail{fresh, item, i, r, h, from, side}:
      C.Tail{True{}, item, 0n, 3n, 0n, from, side}
    case C.Idle{fresh}:
      C.Idle{True{}}
    case C.Rest{}:
      C.Rest{}

def starts(xs: +List<C.Spot>, +n: Nat, +t: Nat) -> +List<C.Spot>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      fresh_spot(n, t, x) <> starts(r, n, t)

# ---- The lines ----

def line_item(x: C.Line) -> Nat:
  match x:
    case C.Line{item, blocks, lip}:
      item

def lines_of(xs: +List<C.Line>, +item: Nat) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{+x, r}:
      Nat.add(M.ones(Nat.is_eq(line_item(x), item)), lines_of(r, item))

# n: items still to look at, from i on. One line for each item that is used, none for others.
def lined(n: Nat, +i: Nat, +mk: G.Maker, +xs: +List<C.Line>) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n+r:
      Nat.is_eq(lines_of(xs, i), M.ones(Nat.is_le(1n, C.need(mk, i)))) && lined(r, 1n+i, mk, xs)

def heads_of(xs: +List<C.Spot>, +item: Nat) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{C.Head{fresh, i, quick, due, h}, r}:
      Nat.add(M.ones(Nat.is_eq(i, item)), heads_of(r, item))
    case Con{C.Tail{fresh, i, n, k, h, from, side}, r}:
      Nat.add(M.ones(Nat.is_eq(i, item)), heads_of(r, item))
    case Con{o, r}:
      heads_of(r, item)

def head_at(x: Maybe<&2, C.Spot>, +item: Nat, +quick: Bool) -> Bool:
  match x:
    case Some{C.Head{fresh, i, q, due, h}}:
      Nat.is_eq(i, item) && Bool.not(Bool.xor(q, quick))
    case o:
      False{}

# A phase conveyor that takes items going to dir from any block.
def opens_up(p: Maybe<&2, G.Part>, +dir: Game.Rot) -> Bool:
  match p:
    case Some{G.Span{phase, powered, to, open, near}}:
      B.not_ahead(to, dir)
    case o:
      False{}

def link_at(x: Maybe<&2, C.Spot>, +item: Nat, +far: Nat) -> Bool:
  match x:
    case Some{C.Link{fresh, i, n, odd, had, f}}:
      Nat.is_eq(i, item) && Nat.is_eq(f, far)
    case o:
      False{}

# The feed gives to the first block of its line and to no other. A phase conveyor has to be the feed's own entry. LONGER LINES (claude/bend2-genlines): here `blocks`
# has to be the head alone, and line_ok has to hold with what waits in the other blocks.
def line_at(p: Plan, f: G.Feed, x: C.Line) -> Bool:
  match p f x:
    case Plan{+mk, +ps, near, +xs, outs, +k, +short} G.Feed{+entry, +dir, +back, item, rate} C.Line{+it, Con{+j, Nil{}}, C.Onto{+quick}}:
      Nat.is_eq(item, it) && (head_at(List.get(&2, C.Spot, xs, j), it, quick) && (Nat.is_eq(heads_of(xs, it), 1n) && ((C.line_ok(mk, k, short, it, C.Onto{quick}) && tight(mk, k, xs, it, C.Onto{quick})) &&
        (D.every(D.Feeds{j}, D.ends(ps, entry, dir, B.supply(back), it)) && D.some(D.Opens{j, False{}}, D.ends(ps, entry, dir, B.supply(back), it))))))
    case Plan{+mk, +ps, near, +xs, outs, +k, +short} G.Feed{+entry, +dir, back, item, rate} C.Line{+it, Con{+j, Con{+f, Nil{}}}, C.Thru{+far}}:
      (Nat.is_eq(item, it) && (Nat.is_eq(f, far) && link_at(List.get(&2, C.Spot, xs, j), it, far))) && (Nat.is_eq(heads_of(xs, it), 1n) &&
        ((C.line_ok(mk, k, short, it, C.Thru{far}) && tight(mk, k, xs, it, C.Thru{far})) && (B.is_place(entry, j) && opens_up(G.part_at(ps, entry), dir))))
    case _ _ _:
      False{}

def lines_ok(+p: Plan, fs: +List<G.Feed>, xs: +List<C.Line>) -> Bool:
  match fs xs:
    case Nil{} Nil{}:
      True{}
    case Con{f, r} Con{x, s}:
      line_at(p, f, x) && lines_ok(p, r, s)
    case _ _:
      False{}

# ---- The print ----

def is_some_drain(x: Maybe<&2, C.Spot>) -> Bool:
  match x:
    case Some{C.Drain{fresh, quick, side, due, s}}:
      True{}
    case o:
      False{}

# No outlet is listed twice.
def drains_ok(xs: +List<Nat>, +ks: +List<C.Spot>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{+b, +r}:
      (Bool.not(B.has_nat(r, b)) && is_some_drain(List.get(&2, C.Spot, ks, b))) && drains_ok(r, ks)

def site_ok(+rec: G.Recipe, x: G.Site, c: C.Cert) -> Bool:
  match x c:
    case G.Site{+places, +feeds, +nodes, +own} C.Cert{+spots, +lines, +outs, +k, +top, +short}:
      +mk = {the_maker(rec) : G.Maker}
      +ks = {starts(spots, G.kinds_of(rec), G.ticks_of(mk)) : +List<C.Spot>}
      +bs = {bares(places, 0n, rec, places, G.power(places, nodes, own)) : +List<G.Part>}
      +ns = {nears(places, places) : +List<Ways>}
      +p = {Plan{mk, bs, ns, ks, outs, k, short} : Plan}
      (recipe_ok(rec, mk) && (C.clock_ok(mk, short, late_of(G.toils_of(rec))) && (Bool.not(G.has_tray(places)) && plain_all(places, mk, places)))) &&
        ((fit_all(p, bs, ns, ks, 0n) && (ranks(ks, places, G.order(places, 0n), 0n) && drains_ok(outs, ks))) &&
          ((lines_ok(p, feeds, lines) && lined(G.kinds_of(rec), 0n, mk, lines)) &&
            ((Nat.is_eq(makers_in(ks), k) && Nat.is_le(1n, k)) && (Nat.is_le(M.len(G.order(places, 0n)), 1n+top) && Nat.is_le(Nat.mul(3n, 1n+top), Nat.mul(4n, List.length(&2, G.Part, bs)))))))

# Rates of nothing at every inlet.
def no_rates(ins: +List<G.Inlet>) -> +List<R.Rate>:
  match ins:
    case Nil{}:
      Nil{}
    case Con{i, r}:
      R.Rate{0n, 0n} <> no_rates(r)

# No inlet's block carries more than 30 a second.
def carry_ok(ins: +List<G.Inlet>, +tiles: +List<G.Tile>) -> Bool:
  match ins:
    case Nil{}:
      True{}
    case Con{G.Inlet{+x, +y, from, item, rate}, r}:
      R.is_le(Up.carried(G.find(tiles, 0n, x, y)), R.Rate{30n, 0n}) && carry_ok(r, tiles)

# The rates at the inlets of p don't matter.
def ok(+rec: G.Recipe, +p: Up.Print, +c: C.Cert) -> Bool:
  +d = {Up.base_of(p) : G.Design}
  +e = {L.supplied(d, no_rates(L.inlets(d))) : G.Design}
  G.placed(e) && (carry_ok(L.inlets(d), G.tiles_of(d)) && site_ok(rec, G.site(e), c))
