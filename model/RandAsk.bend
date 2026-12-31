import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./RandFrame.bend as Fr
import ./RandRefs.bend as F
import ./RandSide.bend as S

# What a block of a part finds out about its neighbours is the same for the part alone and in
# the whole print: whether they accept an item, and which one is the first to do so.

# The cells of the whole print.
def full(+c: Fr.Frame, cs: +List<G.Cell>) -> +List<G.Cell>:
  S.glue(Fr.side(c), cs, Fr.own(c), Fr.others(c))

# These are the cells of the part alone.
def Alone(+c: Fr.Frame, +cs: +List<G.Cell>) -> Data:
  {S.glue(Fr.side(c), cs, Fr.own(c), Nil{}) == cs : +List<G.Cell>}

def onm(+c: Fr.Frame, m: Maybe<&2, Nat>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{k}:
      Fr.in_part(c, k)

# ---- Blocks of the other part refuse in both ----

def fit_refuses(xs: +List<G.Cell>, +c: Fr.Frame, f: Fr.fits(xs, c), +p: Maybe<&2, G.Part>, +k: Nat, +item: Nat, h: F.Yes(F.refuses(p, S.kind_at(Fr.away(c), k), item))) ->
    F.Yes(F.refuses(p, S.kind_at(S.kinds(xs, Bool.not(Fr.side(c)), Fr.own(c)), k), item)):
  match xs:
    case Nil{}:
      F.refuse_none(p, S.kind_at(Fr.away(c), k), item, h)
    case Con{+x, +r}:
      %Equal.sym(+List<S.Role>, S.kinds(x <> r, Bool.not(Fr.side(c)), Fr.own(c)), Fr.away(c), f) : F.Yes(F.refuses(p, S.kind_at(_, k), item))
      h

# The place k of the other part, in the whole print and for the part alone.
def far_whole(+c: Fr.Frame, +fit: Fr.Fit(c), +cs: +List<G.Cell>, +k: Nat, +item: Nat, h: F.Yes(Fr.ref(c, k, item)), +off: F.No(Fr.in_part(c, k))) ->
    F.Yes(F.refuses(List.get(&2, G.Part, Fr.parts(c), k), S.kindm(S.get(full(c, cs), k), Bool.not(Fr.side(c)), Fr.own(c)), item)):
  Fr.away_refuses(cs, k, Fr.side(c), Fr.own(c), Fr.others(c), List.get(&2, G.Part, Fr.parts(c), k), item, Bool.not(Fr.side(c)), Fr.own(c),
    fit_refuses(Fr.others(c), c, fit, List.get(&2, G.Part, Fr.parts(c), k), k, item,
      Fr.drop_no(Fr.in_part(c, k), F.refuses(List.get(&2, G.Part, Fr.parts(c), k), S.kind_at(Fr.away(c), k), item), h, off)), off)

def far_alone(+c: Fr.Frame, +cs: +List<G.Cell>, +al: Alone(c, cs), +k: Nat, +item: Nat, h: F.Yes(Fr.ref(c, k, item)), +off: F.No(Fr.in_part(c, k))) ->
    F.Yes(F.refuses(List.get(&2, G.Part, Fr.parts(c), k), S.kindm(S.get(cs, k), Bool.not(Fr.side(c)), Fr.own(c)), item)):
  %al : F.Yes(F.refuses(List.get(&2, G.Part, Fr.parts(c), k), S.kindm(S.get(_, k), Bool.not(Fr.side(c)), Fr.own(c)), item))
  Fr.away_refuses(cs, k, Fr.side(c), Fr.own(c), Nil{}, List.get(&2, G.Part, Fr.parts(c), k), item, Bool.not(Fr.side(c)), Fr.own(c),
    F.refuse_none(List.get(&2, G.Part, Fr.parts(c), k), S.kind_at(Fr.away(c), k), item,
      Fr.drop_no(Fr.in_part(c, k), F.refuses(List.get(&2, G.Part, Fr.parts(c), k), S.kind_at(Fr.away(c), k), item), h, off)), off)

def both_no(-a: Bool, -b: Bool, x: F.No(a), y: F.No(b)) -> {a == b : Bool}:
  Equal.trans(Bool, a, False{}, b, x, Equal.sym(Bool, b, False{}, y))

# ---- Accepting ----

# a, b: what stands at me in the whole print and for the part alone.
def Same(n: Nat, +c: Fr.Frame, +cs: +List<G.Cell>, +me: Maybe<&2, Nat>, +a: Maybe<&2, G.Cell>, +b: Maybe<&2, G.Cell>, +dir: Game.Rot, +f: B.From, +item: Nat) -> Data:
  +k = n
  {G.accepts(k, Fr.parts(c), full(c, cs), me, G.part_at(Fr.parts(c), me), a, dir, f, item) == G.accepts(k, Fr.parts(c), cs, me, G.part_at(Fr.parts(c), me), b, dir, f, item) : Bool}

def ask.go(+n: Nat, +c: Fr.Frame, +fit: Fr.Fit(c), +cs: +List<G.Cell>, +al: Alone(c, cs), me: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, h: F.Yes(Fr.refm(c, me, item)),
  d: Fr.Dec(onm(c, me)), r: F.Yes(onm(c, me)) -> Same(n, c, cs, me, G.cell_at(cs, me), G.cell_at(cs, me), dir, f, item)) ->
    Same(n, c, cs, me, G.cell_at(full(c, cs), me), G.cell_at(cs, me), dir, f, item):
  match me d:
    case None{} _:
      both_no(G.accepts(n, Fr.parts(c), full(c, cs), None{}, None{}, None{}, dir, f, item), G.accepts(n, Fr.parts(c), cs, None{}, None{}, None{}, dir, f, item),
        F.refused(n, Fr.parts(c), full(c, cs), None{}, None{}, None{}, dir, f, item, True{}, Nil{}, {==}), F.refused(n, Fr.parts(c), cs, None{}, None{}, None{}, dir, f, item, True{}, Nil{}, {==}))
    case Some{+k} Inl{+e}:
      %Equal.sym(Maybe<&2, G.Cell>, S.get(full(c, cs), k), S.get(cs, k), S.get_on(Fr.side(c), cs, Fr.own(c), Fr.others(c), k, e)) : Same(n, c, cs, Some{k}, _, S.get(cs, k), dir, f, item)
      r(e)
    case Some{+k} Inr{+e}:
      +hh = h
      both_no(G.accepts(n, Fr.parts(c), full(c, cs), Some{k}, List.get(&2, G.Part, Fr.parts(c), k), S.get(full(c, cs), k), dir, f, item),
        G.accepts(n, Fr.parts(c), cs, Some{k}, List.get(&2, G.Part, Fr.parts(c), k), S.get(cs, k), dir, f, item),
        F.refused(n, Fr.parts(c), full(c, cs), Some{k}, List.get(&2, G.Part, Fr.parts(c), k), S.get(full(c, cs), k), dir, f, item, Bool.not(Fr.side(c)), Fr.own(c), far_whole(c, fit, cs, k, item, hh, e)),
        F.refused(n, Fr.parts(c), cs, Some{k}, List.get(&2, G.Part, Fr.parts(c), k), S.get(cs, k), dir, f, item, Bool.not(Fr.side(c)), Fr.own(c), far_alone(c, cs, al, k, item, hh, e)))

def gate_free(p: Maybe<&2, G.Part>, +c: Fr.Frame) -> Bool:
  match p:
    case Some{G.Gate{kind, set, near}}:
      Fr.free4(c, near)
    case o:
      True{}

def gate_of(p: Maybe<&2, G.Part>, +c: Fr.Frame, +i: Nat, h: Fr.ShutM(c, p, i)) -> F.Yes(gate_free(p, c)):
  match p:
    case None{}:
      {==}
    case Some{G.Gate{kind, set, near}}:
      h
    case Some{G.Track{+speed0, +armored0, +rot0, +front0, +aligned0}}:
      {==}
    case Some{G.Oven{+powered0, +late0, +gain0, +full0, +near0}}:
      {==}
    case Some{G.Hub{+near0}}:
      {==}
    case Some{G.Cross{+near0}}:
      {==}
    case Some{G.Span{+phase0, +powered0, +to0, +open0, +near0}}:
      {==}
    case Some{G.Lifter{+set0, +kinds0, +grain0, +unit0, +full0}}:
      {==}
    case Some{G.Stack{+dock0, +front0, +near0}}:
      {==}
    case Some{G.Sink{+goal0}}:
      {==}
    case Some{G.Fixed{}}:
      {==}

def gate_at(+c: Fr.Frame, +sh: Fr.Shut(c), m: Maybe<&2, Nat>, e: F.Yes(onm(c, m))) -> F.Yes(gate_free(G.part_at(Fr.parts(c), m), c)):
  match m:
    case None{}:
      {==}
    case Some{+k}:
      gate_of(List.get(&2, G.Part, Fr.parts(c), k), c, k, Fr.shut_of(c, k, sh, e))

# With the same block and cell at hand: a sorter asks further on.
def ask.at(n: Nat, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +cs: +List<G.Cell>, +al: Alone(c, cs), +me: Maybe<&2, Nat>, +p: Maybe<&2, G.Part>, +b: Maybe<&2, G.Cell>,
  +dir: Game.Rot, +f: B.From, +item: Nat, +g: F.Yes(gate_free(p, c))) ->
    {G.accepts(n, Fr.parts(c), full(c, cs), me, p, b, dir, f, item) == G.accepts(n, Fr.parts(c), cs, me, p, b, dir, f, item) : Bool}:
  match n p b:
    case 0n _ _:
      {==}
    case 1n++m None{} _:
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} None{}:
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Flips{+e, +n2, +w, +s}}:
      +go = B.onward(me, kind, f)
      +l = B.left(dir)
      +r = B.right(dir)
      +x1 = G.accepts(m, Fr.parts(c), cs, B.pick4(near, dir), G.part_at(Fr.parts(c), B.pick4(near, dir)), G.cell_at(cs, B.pick4(near, dir)), dir, go, item)
      +x2 = G.accepts(m, Fr.parts(c), cs, B.pick4(near, r), G.part_at(Fr.parts(c), B.pick4(near, r)), G.cell_at(cs, B.pick4(near, r)), r, go, item)
      +x3 = G.accepts(m, Fr.parts(c), cs, B.pick4(near, l), G.part_at(Fr.parts(c), B.pick4(near, l)), G.cell_at(cs, B.pick4(near, l)), l, go, item)
      +y1 = G.accepts(m, Fr.parts(c), full(c, cs), B.pick4(near, dir), G.part_at(Fr.parts(c), B.pick4(near, dir)), G.cell_at(full(c, cs), B.pick4(near, dir)), dir, go, item)
      +y2 = G.accepts(m, Fr.parts(c), full(c, cs), B.pick4(near, r), G.part_at(Fr.parts(c), B.pick4(near, r)), G.cell_at(full(c, cs), B.pick4(near, r)), r, go, item)
      +y3 = G.accepts(m, Fr.parts(c), full(c, cs), B.pick4(near, l), G.part_at(Fr.parts(c), B.pick4(near, l)), G.cell_at(full(c, cs), B.pick4(near, l)), l, go, item)
      +fine = Bool.not(B.third_of(f)) && B.going(B.plan(kind, G.straight(kind, set, item), dir, x1, x2, x3, B.Sides{e, n2, w, s}))
      %Equal.sym(Bool, y1, x1, ask.go(m, c, fit, cs, al, B.pick4(near, dir), dir, go, item, Fr.refm_of(c, B.pick4(near, dir), item, Fr.pick_free(c, near, dir, g)), Fr.dec(onm(c, B.pick4(near, dir))),
        q => ask.at(m, c, fit, sh, cs, al, B.pick4(near, dir), G.part_at(Fr.parts(c), B.pick4(near, dir)), G.cell_at(cs, B.pick4(near, dir)), dir, go, item, gate_at(c, sh, B.pick4(near, dir), q)))) :
        {Bool.not(B.third_of(f)) && B.going(B.plan(kind, G.straight(kind, set, item), dir, _, y2, y3, B.Sides{e, n2, w, s})) == fine : Bool}
      %Equal.sym(Bool, y2, x2, ask.go(m, c, fit, cs, al, B.pick4(near, r), r, go, item, Fr.refm_of(c, B.pick4(near, r), item, Fr.pick_free(c, near, r, g)), Fr.dec(onm(c, B.pick4(near, r))),
        q => ask.at(m, c, fit, sh, cs, al, B.pick4(near, r), G.part_at(Fr.parts(c), B.pick4(near, r)), G.cell_at(cs, B.pick4(near, r)), r, go, item, gate_at(c, sh, B.pick4(near, r), q)))) :
        {Bool.not(B.third_of(f)) && B.going(B.plan(kind, G.straight(kind, set, item), dir, x1, _, y3, B.Sides{e, n2, w, s})) == fine : Bool}
      %Equal.sym(Bool, y3, x3, ask.go(m, c, fit, cs, al, B.pick4(near, l), l, go, item, Fr.refm_of(c, B.pick4(near, l), item, Fr.pick_free(c, near, l, g)), Fr.dec(onm(c, B.pick4(near, l))),
        q => ask.at(m, c, fit, sh, cs, al, B.pick4(near, l), G.part_at(Fr.parts(c), B.pick4(near, l)), G.cell_at(cs, B.pick4(near, l)), l, go, item, gate_at(c, sh, B.pick4(near, l), q)))) :
        {Bool.not(B.third_of(f)) && B.going(B.plan(kind, G.straight(kind, set, item), dir, x1, x2, _, B.Sides{e, n2, w, s})) == fine : Bool}
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Belt{+load, +low, +nap}}:
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Craft{+k0, +held0, +progress0, +turn0}}:
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Held{+held0, +from0, +gate0, +age0, +turns0}}:
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Lanes{+seen0, +e0, +n0, +w0, +s0}}:
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}}:
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Lift{+timer0, +last0, +ps0}}:
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}}:
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Still{}}:
      {==}
    case 1n++m Some{G.Track{+speed0, +armored0, +rot0, +front0, +aligned0}} _:
      {==}
    case 1n++m Some{G.Oven{+powered0, +late0, +gain0, +full0, +near0}} _:
      {==}
    case 1n++m Some{G.Hub{+near0}} _:
      {==}
    case 1n++m Some{G.Cross{+near0}} _:
      {==}
    case 1n++m Some{G.Span{+phase0, +powered0, +to0, +open0, +near0}} _:
      {==}
    case 1n++m Some{G.Lifter{+set0, +kinds0, +grain0, +unit0, +full0}} _:
      {==}
    case 1n++m Some{G.Stack{+dock0, +front0, +near0}} _:
      {==}
    case 1n++m Some{G.Sink{+goal0}} _:
      {==}
    case 1n++m Some{G.Fixed{}} _:
      {==}

# Whether the block at me accepts the item.
def ask(+n: Nat, +c: Fr.Frame, +fit: Fr.Fit(c), +sh: Fr.Shut(c), +cs: +List<G.Cell>, +al: Alone(c, cs), +me: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: Nat, h: F.Yes(Fr.refm(c, me, item))) ->
    Same(n, c, cs, me, G.cell_at(full(c, cs), me), G.cell_at(cs, me), dir, f, item):
  ask.go(n, c, fit, cs, al, me, dir, f, item, h, Fr.dec(onm(c, me)),
    q => ask.at(n, c, fit, sh, cs, al, me, G.part_at(Fr.parts(c), me), G.cell_at(cs, me), dir, f, item, gate_at(c, sh, me, q)))
