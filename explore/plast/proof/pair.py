"""Writes pair.src: the 4x3 for two plastanium compressors and what its blocks hand over.

  python3 explore/plast/proof/pair.py > explore/plast/proof/pair.src
"""
head = r'''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FourRuns.bend as Fo
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PlastClock.bend as C
import ./PlastOne.bend as P
import ./PlastRow.bend as R
import ./Timing.bend as T

# The print of 4 by 3 for two plastanium compressors, and what its blocks hand over.
# Written by explore/plast/proof/pair.py and pre.py.
#
# Blocks 0 and 1 are the compressors A (left) and B (above on the right). 2 is the
# underflow gate between them, 3 the sorter right of it, set to titanium. Belt 5 brings the
# titanium from below into the gate: A gets it while it has fewer than ten, else B. Both
# give plastanium to the gate; it goes on to the sorter and down onto belt 6. 4 is the
# power node. 7 is the belt outside that would bring the titanium (always empty; a feed
# holds the titanium itself), 8 takes the plastanium. Any order of updates, any order of
# a compressor's neighbours, both timings.

#= Plant = +t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +tk: B.Tick, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool
#= plant = t, oa, ob, tk, s5, s6, f7, al
#= Parts = parts(t, oa, ob, s5, s6, f7, al)
#= PressA = +a0: Nat, +m0: Nat, +p0: U32, +t0: Nat
#= pressA = a0, m0, p0, t0
#= PressB = +a1: Nat, +m1: Nat, +p1: U32, +t1: Nat
#= pressB = a1, m1, p1, t1
#= In = +r: P.Ride, +low5: U32, +n5: Nat
#= in_ = r, low5, n5
#= Out = +u: P.Ride, +low6: U32, +n6: Nat
#= out_ = u, low6, n6
#= Cells = $PressA, $PressB, $In, $Out, +n7: Nat
#= cell = $pressA, $pressB, $in_, $out_, n7
#= Lists = +rest: +List<Nat>, +done: +List<Nat>, +sold: Nat
#= lists = rest, done, sold
#= Tail = done, rest, sold, False{}, False{}}
#= Now = G.Work{cells($cell), $Tail

def ways_a(+o: Fo.Three) -> +List<B.Way>:
  Fo.three(o, B.Way{1n, Game.East{}}, B.Way{2n, Game.East{}}, B.Way{4n, Game.North{}})

def ways_b(+o: Fo.Three) -> +List<B.Way>:
  Fo.three(o, B.Way{0n, Game.West{}}, B.Way{2n, Game.South{}}, B.Way{3n, Game.South{}})

def by_gate() -> B.Four:
  B.Four{Some{3n}, Some{1n}, Some{0n}, Some{5n}}

def by_sorter() -> B.Four:
  B.Four{None{}, Some{1n}, Some{2n}, Some{6n}}

#= Gate2 = Some{G.Gate{B.Under{}, None{}, by_gate()}}
#= Gate3 = Some{G.Gate{B.Sort{}, Some{0n}, by_sorter()}}
#= Track6 = Some{G.Track{s6, False{}, Game.South{}, Some{8n}, False{}}}
def parts(+t: M.Timing, +oa: Fo.Three, +ob: Fo.Three, +s5: U32, +s6: U32, +f7: Maybe<&2, Nat>, +al: Bool) -> +List<G.Part>:
  [G.Oven{True{}, True{}, C.gain(t), C.full(t), ways_a(oa)}, G.Oven{True{}, True{}, C.gain(t), C.full(t), ways_b(ob)},
    G.Gate{B.Under{}, None{}, by_gate()}, G.Gate{B.Sort{}, Some{0n}, by_sorter()}, G.Fixed{},
    G.Track{s5, False{}, Game.North{}, Some{2n}, False{}}, G.Track{s6, False{}, Game.South{}, Some{8n}, False{}}, G.Track{s6, False{}, Game.North{}, f7, al}, G.Sink{1n}]

# a: titanium. m: plastanium it holds.
def oven(+a: Nat, +m: Nat, +p: U32, +turn: Nat) -> G.Cell:
  G.Craft{P.press(), [a, m], p, turn}

# The gates' bits never change: two sides never take the same item.
#= Bits = G.Flips{False{}, False{}, False{}, False{}}
#= Off = B.Sides{False{}, False{}, False{}, False{}}
def cells($Cells) -> +List<G.Cell>:
  [oven($pressA), oven($pressB), $Bits, $Bits, G.Still{}, R.belt(0n, $in_), R.belt(1n, $out_), G.Belt{G.Empty{}, M.one(), n7}, G.Still{}]

# ---- Gates ----

#= GateOf = +parts0: +List<G.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, +kind: B.Valve, +set: Maybe<&2, Nat>, +near: B.Four, +dir: Game.Rot, +f: B.From, +item: Nat
#= Ask = G.accepts(p, parts0, G.cells_of(w), B.pick4(near,
#= AskP = ), G.part_at(parts0, B.pick4(near,
#= AskC = )), G.cell_at(G.cells_of(w), B.pick4(near,
#= Plan = B.plan(kind, G.straight(kind, set, item), dir, $Ask dir$AskP dir$AskC dir)), dir, B.onward(me, kind, f), item), $Ask B.right(dir)$AskP B.right(dir)$AskC B.right(dir))), B.right(dir), B.onward(me, kind, f), item), $Ask B.left(dir)$AskP B.left(dir)$AskC B.left(dir))), B.left(dir), B.onward(me, kind, f), item), $Off)
#= Onto = G.hand(p, parts0, t, B.target(near,
#= OntoP = ), G.part_at(parts0, B.target(near,
#= OntoC = )), G.cell_at(G.cells_of(G.flip(me,
#= OntoD = , $Off, w)), B.target(near,
#= OntoH = )), B.heading(
#= OntoF = , dir), B.onward(me, kind, f), item, G.flip(me,
#= OntoW = , $Off, w))
# What a gate gets goes on to the side it picked.
def hands_on(+p: Nat, $GateOf, +w: G.Work, +turn: Game.Rot, +e: {$Plan == B.Go{turn, None{}} : B.Pick}) ->
    {G.hand(1n+p, parts0, t, me, Some{G.Gate{kind, set, near}}, Some{$Bits}, dir, f, item, w) ==
      G.hand(p, parts0, t, B.pick4(near, turn), G.part_at(parts0, B.pick4(near, turn)), G.cell_at(G.cells_of(w), B.pick4(near, turn)), turn, B.onward(me, kind, f), item, w) : G.Work}:
  %Equal.sym(B.Pick, $Plan, B.Go{turn, None{}}, e) : {$Onto _$OntoP _$OntoC _$OntoD _$OntoH _$OntoF _$OntoW ==
      G.hand(p, parts0, t, B.pick4(near, turn), G.part_at(parts0, B.pick4(near, turn)), G.cell_at(G.cells_of(w), B.pick4(near, turn)), turn, B.onward(me, kind, f), item, w) : G.Work}
  {==}

# ---- Plastanium onto the belt out ----

# Whether the belt takes one at its start.
def lets_in(r: P.Ride, +c: Bool) -> Bool:
  match r:
    case P.R0{}:
      True{}
    case P.R1{p}:
      c
    case P.R2{p, q}:
      c
    case P.R3{p, q, z}:
      False{}

#= Low = U32.is_le(M.gap(), low6)
#= FromA = B.plain(0n)
#= FromB = B.plain(1n)
#= Via2 = B.onward(Some{2n}, B.Under{},
#= Via3 = B.onward(Some{3n}, B.Sort{}, $Via2 from))
#= Laid = G.Work{cells($pressA, $pressB, $in_, R.more(u, 0), R.low_of(u, low6), 0n, n7), done, M.wake(Nat.is_eq(R.nap_of(u, n6), 60n), 6n, rest), sold, False{}, False{}}
#= Entry = G.accepts(1n, $Parts, cells($cell), Some{6n}, $Track6, Some{R.belt(1n, $out_)}, Game.South{}, from, 1n)

def belt_asked(c: Bool, $Plant, $Cells, +from: B.From, +ec: {$Low == c : Bool}) -> {$Entry == lets_in(u, c) : Bool}:
  match c u:
@@belt_asked

#= Laying = G.hand(1n, $Parts, tk, Some{6n}, $Track6, Some{R.belt(1n, $out_)}, Game.South{}, from, 1n, $Now)
def belt_laid(c: Bool, $Plant, $Cells, $Lists, +from: B.From, +ec: {$Low == c : Bool}, +in: {lets_in(u, c) == True{} : Bool}) -> {$Laying == $Laid : G.Work}:
  match c u:
@@belt_laid

# from is a compressor: B.plain(0n) or B.plain(1n).
def who(b: Bool) -> Nat:
  match b:
    case False{}:
      0n
    case True{}:
      1n

#= Src = B.plain(who(b))
#= Sorter = G.accepts(2n, $Parts, cells($cell), Some{3n}, $Gate3, Some{$Bits}, Game.East{}, $Via2 $Src), 1n)
#= Plan3 = B.plan(B.Sort{}, False{}, Game.East{}, False{}, $Inner, False{}, $Off)
#= Inner = G.accepts(1n, $Parts, cells($cell), Some{6n}, $Track6, Some{R.belt(1n, $out_)}, Game.South{}, B.onward(Some{3n}, B.Sort{}, $Via2 $Src)), 1n)
def sorter_asked(+b: Bool, c: Bool, $Plant, $Cells, +ei: {$Inner == c : Bool}) -> {$Sorter == c : Bool}:
  match c:
    case True{}:
      %Equal.sym(Bool, $Inner, True{}, ei) : {B.going(B.plan(B.Sort{}, False{}, Game.East{}, False{}, _, False{}, $Off)) == True{} : Bool}
      {==}
    case False{}:
      %Equal.sym(Bool, $Inner, False{}, ei) : {B.going(B.plan(B.Sort{}, False{}, Game.East{}, False{}, _, False{}, $Off)) == False{} : Bool}
      {==}

#= Heading = heads(b)
def heads(b: Bool) -> Game.Rot:
  match b:
    case False{}:
      Game.East{}
    case True{}:
      Game.South{}

#= GateAsk = G.accepts(3n, $Parts, cells($cell), Some{2n}, $Gate2, Some{$Bits}, heads(b), $Src, 1n)
#= PlanA = B.plan(B.Under{}, False{}, Game.East{}, _, False{}, False{}, $Off)
#= PlanB = B.plan(B.Under{}, False{}, Game.South{}, False{}, False{}, _, $Off)
#= SorterOf = G.accepts(2n, $Parts, cells($cell), Some{3n}, $Gate3, Some{$Bits}, Game.East{}, $Via2 B.plain(
def gate_asked(b: Bool, c: Bool, $Plant, $Cells, +es: {$Sorter == c : Bool}) -> {$GateAsk == c : Bool}:
  match b c:
    case False{} True{}:
      %Equal.sym(Bool, $SorterOf 0n)), 1n), True{}, es) : {B.going($PlanA) == True{} : Bool}
      {==}
    case False{} False{}:
      %Equal.sym(Bool, $SorterOf 0n)), 1n), False{}, es) : {B.going($PlanA) == False{} : Bool}
      {==}
    case True{} True{}:
      %Equal.sym(Bool, $SorterOf 1n)), 1n), True{}, es) : {B.going($PlanB) == True{} : Bool}
      {==}
    case True{} False{}:
      %Equal.sym(Bool, $SorterOf 1n)), 1n), False{}, es) : {B.going($PlanB) == False{} : Bool}
      {==}

#= Asks = {$GateAsk == lets_in(u, $Low) : Bool}
def asked(+b: Bool, $Plant, $Cells) -> $Asks:
  +c = {$Low : Bool}
  gate_asked(b, lets_in(u, c), $plant, $cell, sorter_asked(b, lets_in(u, c), $plant, $cell, belt_asked(c, $plant, $cell, B.onward(Some{3n}, B.Sort{}, $Via2 $Src)), {==})))

#= GateHand = G.hand(3n, $Parts, tk, Some{2n}, $Gate2, Some{$Bits}, heads(b), $Src, 1n, $Now)
#= SorterHand = G.hand(2n, $Parts, tk, Some{3n}, $Gate3, Some{$Bits}, Game.East{}, $Via2 $Src), 1n, $Now)
def sorter_hands(+b: Bool, $Plant, $Cells, $Lists, +in: {lets_in(u, $Low) == True{} : Bool}) -> {$SorterHand == $Laid : G.Work}:
  +f3 = {B.onward(Some{3n}, B.Sort{}, $Via2 $Src)) : B.From}
  +ei = {Equal.trans(Bool, $Inner, lets_in(u, $Low), True{}, belt_asked($Low, $plant, $cell, f3, {==}), in) : {$Inner == True{} : Bool}}
  Equal.trans(G.Work, $SorterHand, G.hand(1n, $Parts, tk, Some{6n}, $Track6, Some{R.belt(1n, $out_)}, Game.South{}, f3, 1n, $Now), $Laid,
    hands_on(1n, $Parts, tk, Some{3n}, B.Sort{}, Some{0n}, by_sorter(), Game.East{}, $Via2 $Src), 1n, $Now, Game.South{},
      (%Equal.sym(Bool, $Inner, True{}, ei) : {B.plan(B.Sort{}, False{}, Game.East{}, False{}, _, False{}, $Off) == B.Go{Game.South{}, None{}} : B.Pick}
        {==})),
    belt_laid($Low, $plant, $cell, $lists, f3, {==}, in))

def gate_picks(b: Bool, $Plant, $Cells, $Lists, +es: {$Sorter == True{} : Bool}) -> {$GateHand == $SorterHand : G.Work}:
  match b:
    case False{}:
      hands_on(2n, $Parts, tk, Some{2n}, B.Under{}, None{}, by_gate(), Game.East{}, B.plain(0n), 1n, $Now, Game.East{},
        (%Equal.sym(Bool, $SorterOf 0n)), 1n), True{}, es) : {$PlanA == B.Go{Game.East{}, None{}} : B.Pick}
          {==}))
    case True{}:
      hands_on(2n, $Parts, tk, Some{2n}, B.Under{}, None{}, by_gate(), Game.South{}, B.plain(1n), 1n, $Now, Game.East{},
        (%Equal.sym(Bool, $SorterOf 1n)), 1n), True{}, es) : {$PlanB == B.Go{Game.East{}, None{}} : B.Pick}
          {==}))

def gate_hands(+b: Bool, $Plant, $Cells, $Lists, +in: {lets_in(u, $Low) == True{} : Bool}) -> {$GateHand == $Laid : G.Work}:
  +f3 = {B.onward(Some{3n}, B.Sort{}, $Via2 $Src)) : B.From}
  +ei = {Equal.trans(Bool, $Inner, lets_in(u, $Low), True{}, belt_asked($Low, $plant, $cell, f3, {==}), in) : {$Inner == True{} : Bool}}
  Equal.trans(G.Work, $GateHand, $SorterHand, $Laid, gate_picks(b, $plant, $cell, $lists, sorter_asked(b, True{}, $plant, $cell, ei)), sorter_hands(b, $plant, $cell, $lists, in))

# ---- What a compressor hands out ----

def next_turn(o: Fo.Three) -> Nat:
  match o:
    case Fo.H1{Fo.T12{}}:
      2n
    case Fo.H1{Fo.T21{}}:
      3n
    case Fo.H2{Fo.T12{}}:
      1n
    case Fo.H2{Fo.T21{}}:
      1n
    case Fo.H3{Fo.T12{}}:
      3n
    case Fo.H3{Fo.T21{}}:
      2n

def seen(c: Bool, +o: Fo.Three, +dir: Game.Rot) -> Maybe<&2, G.Found>:
  match c:
    case True{}:
      Some{G.Found{A.pred(next_turn(o)), 2n, dir, 1n}}
    case False{}:
      None{}

def sent_if(c: Bool, +o: Fo.Three, +w: G.Work) -> Maybe<&2, G.Sent>:
  match c:
    case True{}:
      Some{G.Sent{next_turn(o), 1n, w}}
    case False{}:
      None{}

#= AskA = G.accepts(3n, $Parts, cells($cell), Some{2n}, $Gate2, Some{$Bits}, Game.East{}, B.plain(0n), 1n)
#= AskB = G.accepts(3n, $Parts, cells($cell), Some{2n}, $Gate2, Some{$Bits}, Game.South{}, B.plain(1n), 1n)
#= SeenA = G.scan(ways_a(oa), turn, $Parts, cells($cell), B.plain(0n), G.only(1n, None{}))
#= SeenB = G.scan(ways_b(ob), turn, $Parts, cells($cell), B.plain(1n), G.only(1n, None{}))
@@scans

def turn_up(o: Fo.Three) -> {1n+A.pred(next_turn(o)) == next_turn(o) : Nat}:
  match o:
    case Fo.H1{Fo.T12{}}:
      {==}
    case Fo.H1{Fo.T21{}}:
      {==}
    case Fo.H2{Fo.T12{}}:
      {==}
    case Fo.H2{Fo.T21{}}:
      {==}
    case Fo.H3{Fo.T12{}}:
      {==}
    case Fo.H3{Fo.T21{}}:
      {==}

def emits(c: Bool, +b: Bool, +o: Fo.Three, $Plant, $Cells, $Lists, +ec: {lets_in(u, $Low) == c : Bool}) ->
    {G.emit(seen(c, o, heads(b)), $Parts, tk, $Src, $Now) == sent_if(c, o, $Laid) : Maybe<&2, G.Sent>}:
  match c:
    case True{}:
      %Equal.sym(G.Work, $GateHand, $Laid, gate_hands(b, $plant, $cell, $lists, ec)) : {Some{G.Sent{1n+A.pred(next_turn(o)), 1n, _}} == Some{G.Sent{next_turn(o), 1n, $Laid}} : Maybe<&2, G.Sent>}
      %Equal.sym(Nat, 1n+A.pred(next_turn(o)), next_turn(o), turn_up(o)) : {Some{G.Sent{_, 1n, $Laid}} == Some{G.Sent{next_turn(o), 1n, $Laid}} : Maybe<&2, G.Sent>}
      {==}
    case False{}:
      {==}

@@titan
@@lays'''
rides=[('P.R0{}','P.R0{}'),('P.R1{+x1}','P.R1{x1}'),('P.R2{+x1, +x2}','P.R2{x1, x2}'),('P.R3{+x1, +x2, +x3}','P.R3{x1, x2, x3}')]
def asked():
    o=[]
    for c in ('True{}','False{}'):
        for p,r in rides:
            o.append(f'    case {c} {p}:')
            if r!='P.R0{}':
                o.append(f'      %Equal.sym(Bool, $Low, {c}, ec) : {{G.taken(G.belt_in(_ && True{{}}, R.load_of(1n, {r}), 1n, 0, low6)) == lets_in({r}, {c}) : Bool}}')
            o.append('      {==}')
    return '\n'.join(o)
def laid():
    o=[]
    for c in ('True{}','False{}'):
        for p,r in rides:
            o.append(f'    case {c} {p}:')
            W='$Now'.replace('$Now',f'G.Work{{cells($pressA, $pressB, $in_, {r}, low6, n6, n7), $Tail')
            L=f'G.Work{{cells($pressA, $pressB, $in_, R.more({r}, 0), R.low_of({r}, low6), 0n, n7), done, rest, sold, False{{}}, False{{}}}}'
            lay=f'G.hand(1n, $Parts, tk, Some{{6n}}, $Track6, Some{{R.belt(1n, {r}, low6, n6)}}, Game.South{{}}, from, 1n, {W})'
            if r=='P.R0{}': o.append('      {==}'); continue
            if c=='False{}' or r[2:4]=='R3':
                o.append(f'      Empty.absurd({{{lay} == {L} : G.Work}}, A.false_true(in))'); continue
            o.append(f'      %Equal.sym(Bool, $Low, {c}, ec) : {{G.stored(G.belt_in(_ && True{{}}, R.load_of(1n, {r}), 1n, 0, low6), False{{}}, Some{{6n}}, {W}) == {L} : G.Work}}')
            o.append('      {==}')
    return '\n'.join(o)
ords=[('H1','T12',(0,1,2)),('H1','T21',(0,2,1)),('H2','T12',(1,0,2)),('H2','T21',(1,2,0)),('H3','T12',(2,0,1)),('H3','T21',(2,1,0))]
def scans():
    o=[]
    for s,(fn,oo,d,ask,src) in {'A':('ways_a','oa','East','$AskA','0n'),'B':('ways_b','ob','South','$AskB','1n')}.items():
        o.append(f'''
def scans{s}(c: Bool, $Plant, $Cells, turn: Nat, +ec: {{$Ask{s} == c : Bool}}) -> {{$Seen{s} == seen(c, {oo}, Game.{d}{{}}) : Maybe<&2, G.Found>}}:
  match c {oo} turn:''')
        for c in ('True{}','False{}'):
            for h,t,pl in ords:
                od=f'Fo.{h}{{Fo.{t}{{}}}}'
                place=pl.index(1)
                for tp,te,tv in (('0n','0n',0),('1n','1n',1),('2n','2n',2),('3n++x','3n+x',3)):
                    o.append(f'    case {c} {od} {tp}:')
                    Pp='parts(t, %s, s5, s6, f7, al)'%(f'{od}, ob' if s=='A' else f'oa, {od}')
                    a=ask.replace('$AskA','G.accepts(3n, PP, cells($cell), Some{2n}, $Gate2, Some{$Bits}, Game.East{}, B.plain(0n), 1n)').replace('$AskB','G.accepts(3n, PP, cells($cell), Some{2n}, $Gate2, Some{$Bits}, Game.South{}, B.plain(1n), 1n)').replace('PP',Pp)
                    f=f'G.found(G.first_taken(_, 1n, w => None{{}}), B.Way{{2n, Game.{d}{{}}}}, {place}n, w => None{{}})'
                    e=f'G.or_early({f}, {fn}({od}), {te}, {Pp}, cells($cell), B.plain({src}), G.only(1n, None{{}}))' if place>=tv else f
                    if place>=tv and c=='False{}':
                        # nobody later, and before turn others: they refuse too
                        pass
                    o.append(f'      %Equal.sym(Bool, {a}, {c}, ec) : {{{e} == seen({c}, {od}, Game.{d}{{}}) : Maybe<&2, G.Found>}}')
                    o.append('      {==}')
    return '\n'.join(o)
def lays():
    o=[]
    for s,(fn,oo,d,b,src) in {'A':('ways_a','oa','East','False{}','0n'),'B':('ways_b','ob','South','True{}','1n')}.items():
        o.append(f'''
# Whoever's turn it is, and whatever the order of its neighbours.
def lays{s}($Plant, $Cells, +turn: Nat, $Lists) -> {{G.unload($Parts, tk, {src}, {fn}({oo}), turn, G.only(1n, None{{}}), $Now) == sent_if(lets_in(u, $Low), {oo}, $Laid) : Maybe<&2, G.Sent>}}:
  %Equal.sym(Maybe<&2, G.Found>, $Seen{s}, seen(lets_in(u, $Low), {oo}, Game.{d}{{}}), scans{s}(lets_in(u, $Low), $plant, $cell, turn, asked({b}, $plant, $cell))) : {{G.emit(_, $Parts, tk, B.plain({src}), $Now) == sent_if(lets_in(u, $Low), {oo}, $Laid) : Maybe<&2, G.Sent>}}
  emits(lets_in(u, $Low), {b}, {oo}, $plant, $cell, $lists, {{==}})''')
    return '\n'.join(o)
TITAN = open(__file__.replace('pair.py', 'titan.part')).read()
print(head.replace('@@titan',TITAN).replace('@@belt_asked',asked()).replace('@@belt_laid',laid()).replace('@@scans',scans()).replace('@@lays',lays()))
