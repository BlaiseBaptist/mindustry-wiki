# Writes model/BlastChainSteps.bend: what each visit does to the 4x3 of BlastChainPlant.bend.
from names import *
s = '''import Base
import ./Arith.bend as A
import ./BlastChainPlant.bend as Pl
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenRecipes.bend as Rs
import ./Machine.bend as M
import ./PyraBeat.bend as Be
import ./PyraLine.bend as Li
import ./PyraOne.bend as On
import ./PyraOut.bend as Ou
import ./PyraSteps.bend as Ps
import ./Timing.bend as T

# What each visit does to the 4x3 of BlastChainPlant.bend, in the short form of its state.
# Written by explore/blast/chain/gen_steps.py.

# ---- A search that finds nothing ----

def None_of(+parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, w: B.Way) -> Data:
  {G.wants(parts, cells, f, o, w) == None{} : Maybe<&2, Nat>}

def Nones(+parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, ws: +List<B.Way>) -> Data:
  match ws:
    case Nil{}:
      Unit
    case Con{w, r}:
      M.Both(None_of(parts, cells, f, o, w), Nones(parts, cells, f, o, r))

def None_may(+parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, w: Maybe<&2, B.Way>) -> Data:
  match w:
    case None{}:
      Unit
    case Some{x}:
      None_of(parts, cells, f, o, x)

@def W5 = +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer
@def A5 = parts, cells, f, o
def nones_nth(@W5, ws: +List<B.Way>, n: Nat, +a: Nones(@A5, ws)) -> None_may(@A5, B.nth(ws, n)):
  match ws n:
    case Nil{} n:
      Unit{}
    case Con{+h, Nil{}} n:
      M.fst(None_of(@A5, h), Unit, a)
    case Con{+h, Con{+x, +r}} 0n:
      M.fst(None_of(@A5, h), Nones(@A5, Con{x, r}), a)
    case Con{+h, Con{+x, +r}} 1n++p:
      nones_nth(@A5, Con{x, r}, p, M.snd(None_of(@A5, h), Nones(@A5, Con{x, r}), a))

def nones_drop(@W5, ws: +List<B.Way>, n: Nat, +a: Nones(@A5, ws)) -> Nones(@A5, B.drop(ws, n)):
  match ws n:
    case Nil{} n:
      Unit{}
    case Con{+h, Nil{}} n:
      Unit{}
    case Con{+h, Con{+x, +r}} 0n:
      M.snd(None_of(@A5, h), Nones(@A5, Con{x, r}), a)
    case Con{+h, Con{+x, +r}} 1n++p:
      (M.fst(None_of(@A5, h), Nones(@A5, Con{x, r}), a), nones_drop(@A5, Con{x, r}, p, M.snd(None_of(@A5, h), Nones(@A5, Con{x, r}), a)))

def nones_cons(@W5, w: Maybe<&2, B.Way>, +ws: +List<B.Way>, +a: None_may(@A5, w), +b: Nones(@A5, ws)) -> Nones(@A5, B.cons_way(w, ws)):
  match w:
    case None{}:
      b
    case Some{+x}:
      (a, b)

def nones_order(@W5, codes: +List<Nat>, +ws: +List<B.Way>, +a: Nones(@A5, ws)) -> Nones(@A5, B.permute(codes, ws)):
  match codes:
    case Nil{}:
      a
    case Con{+c, +cs}:
      nones_cons(@A5, B.nth(ws, c), B.permute(cs, B.drop(ws, c)), nones_nth(@A5, ws, c, a), nones_order(@A5, cs, B.drop(ws, c), nones_drop(@A5, ws, c, a)))

def due_none(now: Bool, @W5, +w: B.Way, +h: None_of(@A5, w)) -> {G.due(now, parts, cells, f, o, w) == None{} : Maybe<&2, Nat>}:
  match now:
    case True{}:
      h
    case False{}:
      {==}

def seek_none(ws: +List<B.Way>, @W5, +k: Nat, +turn: Nat, +late: Bool, +a: Nones(@A5, ws)) -> {G.seek(ws, k, turn, late, parts, cells, f, o) == None{} : Maybe<&2, G.Found>}:
  match ws:
    case Nil{}:
      {==}
    case Con{+w, +r}:
      %Equal.sym(Maybe<&2, Nat>, G.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts, cells, f, o, w), None{}, due_none(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), @A5, w, M.fst(None_of(@A5, w), Nones(@A5, r), a))) :
        {G.found(_, w, k, u => G.seek(r, 1n+k, turn, late, parts, cells, f, o)) == None{} : Maybe<&2, G.Found>}
      seek_none(r, @A5, 1n+k, turn, late, M.snd(None_of(@A5, w), Nones(@A5, r), a))

# If no neighbour takes the item the search finds none, in every order.
def scan_none(@W5, +codes: +List<Nat>, +ws: +List<B.Way>, +turn: Nat, +a: Nones(@A5, ws)) -> {G.scan(B.permute(codes, ws), turn, parts, cells, f, o) == None{} : Maybe<&2, G.Found>}:
  +b = {nones_order(@A5, codes, ws, a) : Nones(@A5, B.permute(codes, ws))}
  %Equal.sym(Maybe<&2, G.Found>, G.seek(B.permute(codes, ws), 0n, turn, True{}, parts, cells, f, o), None{}, seek_none(B.permute(codes, ws), @A5, 0n, turn, True{}, b)) :
    {G.or_early(_, B.permute(codes, ws), turn, parts, cells, f, o) == None{} : Maybe<&2, G.Found>}
  seek_none(B.permute(codes, ws), @A5, 0n, turn, False{}, b)

# ---- The machine ----

def sides_p() -> +List<B.Way>:
  [B.Way{1n, Game.East{}}, B.Way{2n, Game.North{}}, B.Way{3n, Game.North{}}]

def sides_b() -> +List<B.Way>:
  [B.Way{0n, Game.West{}}, B.Way{4n, Game.North{}}, B.Way{5n, Game.North{}}]

# np, nb: the neighbours of P and B in the order of the luck.
def parts(+tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>) -> +List<G.Part>:
  Pl.parts(late, Be.gain(tm), Be.full(tm), B.permute(np, sides_p()), B.permute(nb, sides_b()))

@def ENV = +tm: M.Timing, +late: Bool, +np: +List<Nat>, +nb: +List<Nat>, +t: B.Tick
@def EA = tm, late, np, nb, t
@def P = parts(tm, late, np, nb)

def visit(@ENV, +i: Nat, +w: G.Work) -> G.Work:
  G.visit(List.get(&2, G.Cell, G.cells_of(w), i), List.get(&2, G.Part, @P, i), @P, t, i, w)

'''
MIXA = args(MIX); LD, LA = LISTS, args(LISTS)
RD = '+a2: Nat, +s2: Nat, +c2: Nat, +d2: Nat, +sold2: Nat'
for k, (i, it, fr, rot, h) in BLOCK.items():
    oth = ', '.join(f'+{q}: On.Bt' for q in BELTS if q != k); F, EM, N = 'On.Bt{b, low, nap}', 'On.Bt{Li.P0{}, low, nap}', 'On.Bt{Li.P0{}, M.one(), 1n+nap}'
    n2 = dict(a='a2', s='s2', c='c2', d='d2', sold='sold2')
    roll = f'G.roll(Li.load({it}n, b), nap, {SPEED[k]}, M.one(), @P, t, On.lane({i}n, {fr}n, Game.{rot}{{}}), {work(**{k: F})})'
    mv = f'G.Moved{{Li.cell_of({it}n, v), {work(**{k: F}, **n2)}}}'; r1 = work(**{k: 'Ps.bt(v)', 'done': f'{i}n <> done'}, **n2)
    s += f'''# ---- Block {i} ----

# A visit whose roll is known.
def rolls_{k}(@ENV, {MIX}, {oth}, {XS}, {LD}, +b: Li.Pos, +low: U32, +nap: Nat, +v: Li.Slid, {RD}, +h: {{{roll} == {mv} : G.Moved}}) ->
    {{visit(@EA, {i}n, {work(**{k: F})}) == {r1} : G.Work}}:
  %Equal.sym(G.Moved, {roll}, {mv}, h) : {{G.settle({i}n, _) == {r1} : G.Work}}
  Ps.bt_rest({i}n, v, {cells(**{k: F}, a='a2', s='s2', c='c2', d='d2')}, done, todo, sold2, {it}n)

'''
    for nm, tf, fn, res in (('idle', 'False', 'quiet', work(**{k: N, 'done': f'{i}n <> done'})), ('sleep', 'True', 'gone', work(**{k: N, 'todo': 'M.swap(todo)'}))):
        s += f'''def {nm}_{k}(@ENV, {MIX}, {oth}, {XS}, {LD}, +low: U32, +nap: Nat, +h: {{Nat.is_lt(nap, 60n) == True{{}} : Bool}}, +g: {{Nat.is_eq(1n+nap, 60n) == {tf}{{}} : Bool}}) ->
    {{visit(@EA, {i}n, {work(**{k: EM})}) == {res} : G.Work}}:
  %Equal.sym(Bool, Nat.is_lt(nap, 60n), True{{}}, h) : {{G.settle({i}n, G.Moved{{G.Belt{{G.Empty{{}}, M.one(), M.doze(_, nap)}}, {work(**{k: EM})}}}) == {res} : G.Work}}
  Ps.{fn}({i}n, G.Belt{{G.Empty{{}}, M.one(), 1n+nap}}, {cells(**{k: EM})}, done, todo, sold, g)

'''
ALL = f'{BT}, {XS}, {LD}'
s += '# ---- The supply\'s belts: always empty ----\n\n'
for x, i in BACK.items():
    for nm, tf, fn, kw in (('idle', 'False', 'quiet', {'done': f'{i}n <> done'}), ('sleep', 'True', 'gone', {'todo': 'M.swap(todo)'})):
        s += f'''def {nm}_{x}(@ENV, {MIX}, {ALL}, +g: {{Nat.is_eq(Ps.tire({x}), 60n) == {tf}{{}} : Bool}}) -> {{visit(@EA, {i}n, {work()}) == {work(**{x: f'Ps.tire({x})'}, **kw)} : G.Work}}:
  Ps.{fn}({i}n, On.bare(Ps.tire({x})), {cells()}, done, todo, sold, g)

'''
s += '# ---- Blocks without an update ----\n\n'
for i in (2, 4, 5, 14):
    s += f'''def still_{i}(@ENV, {MIX}, {ALL}) -> {{visit(@EA, {i}n, {work()}) == {work(done=f'{i}n <> done')} : G.Work}}:
  {{==}}

'''
# ---- The mixers ----
KP, KB = 'Rs.pyratite_mixer_in_blast_from_coal()', 'Rs.blast_mixer_in_blast_from_coal()'
NP, NB = 'B.permute(np, sides_p())', 'B.permute(nb, sides_b())'
HP, HB = '[a, s, c, 0n, 0n, y]', '[0n, 0n, 0n, d, 0n, e]'
af = lambda X: f'Be.after(tm, p{X})'; FU = 'Be.full(tm)'
cook = lambda X, w, r=None: (f'G.cook({r or ("ready_p(late, t, y, a, s, c)" if X == "P" else "ready_b(late, t, d, e)")}, ' + (f'{KP}, {HP}, pP, tP' if X == 'P' else f'{KB}, {HB}, pB, tB') + f', Be.gain(tm), {FU}, @P, t, ' + (f'0n, {NP}' if X == 'P' else f'1n, {NB}') + f', {w})')
heat = lambda X, w, r: (f'G.heat({r}, ' + (f'{KP}, {HP}, {af("P")}, {FU}, tP' if X == 'P' else f'{KB}, {HB}, {af("B")}, {FU}, tB') + ', @P, t, ' + (f'0n, {NP}' if X == 'P' else f'1n, {NB}') + f', {w})')
def mp(**k): return 'Pl.mix_p(Pl.Mp{' + ', '.join(k.get(n, n) for n, _ in MP) + '})'
def mb(**k): return 'Pl.mix_b(Pl.Mb{' + ', '.join(k.get(n, n) for n, _ in MB) + '})'
ONW = lambda X: f'M.lower({af(X)}, Be.whole())'; PO = lambda X: f'M.lower(({af(X)} - {FU} : U32), Be.whole())'
P2D = '+a2: Nat, +s2: Nat, +c2: Nat, +y2: Nat, +p2: U32, +t2: Nat'; P2 = dict(a='a2', s='s2', c='c2', y='y2', pP='p2', tP='t2')
P3D = '+y3: Nat, +t3: Nat, +e3: Nat'; P3 = {**P2, 'y': 'y3', 'tP': 't3'}
OP, OB = 'B.plain(0n), G.only(5n, None{})', 'B.plain(1n), G.only(4n, None{})'
s += f'''# ---- P gives pyratite to B ----

def ready_p(+late: Bool, +t: B.Tick, +y: Nat, +a: Nat, +s: Nat, +c: Nat) -> Bool:
  ((Bool.not(late) || B.warm_of(t)) && Nat.is_lt(y, 10n)) && (Nat.is_le(2n, a) && (Nat.is_le(2n, s) && (Nat.is_le(1n, c) && (True{{}} && (True{{}} && (Nat.is_le(0n, y) && True{{}}))))))

def ready_b(+late: Bool, +t: B.Tick, +d: Nat, +e: Nat) -> Bool:
  ((Bool.not(late) || B.warm_of(t)) && True{{}}) && (True{{}} && (True{{}} && (True{{}} && (Nat.is_le(1n, d) && (True{{}} && (Nat.is_le(1n, e) && True{{}}))))))

'''
SL = {'S': 'On.Bt{sb, sl, sn}', 'L': 'On.Bt{lb, ll, ln}'}
BTX = BT.replace('+S: On.Bt', '+sb: Li.Pos, +sl: U32, +sn: Nat').replace('+L: On.Bt', '+lb: Li.Pos, +ll: U32, +ln: Nat')
SCP = lambda k={}: f'G.scan({NP}, turn, @P, {cells(**k)}, {OP})'
BTm = BT.replace('+S:', 'S:').replace('+L:', 'L:'); BTV = args(BT)
BTXA = args(BTX)
gde = 'G.guard(_, G.Craft{' + KB + ', [0n, 0n, 0n, d, 0n, 1n+e], pB, tB})'
s += f'''def asks_yes(@ENV, {MIX}, {BTX}, {XS}, +h: {{Nat.is_lt(e, 10n) == True{{}} : Bool}}) -> Ou.Every(@P, {cells(**SL)}, {OP}, 1n, Game.East{{}}, 5n, sides_p()):
  (({{==}}, (%Equal.sym(Bool, Nat.is_lt(e, 10n), True{{}}, h) : {{G.first_taken(G.taken({gde}), 5n, u => None{{}}) == Some{{5n}} : Maybe<&2, Nat>}}; {{==}})), ({{==}}, ({{==}}, Unit{{}})))

def asks_no(@ENV, {MIX}, {BTX}, {XS}, +h: {{Nat.is_lt(e, 10n) == False{{}} : Bool}}) -> Nones(@P, {cells(**SL)}, {OP}, sides_p()):
  ((%Equal.sym(Bool, Nat.is_lt(e, 10n), False{{}}, h) : {{G.first_taken(G.taken({gde}), 5n, u => None{{}}) == None{{}} : Maybe<&2, Nat>}}; {{==}}), ({{==}}, ({{==}}, Unit{{}})))
'''
# ---- P: first the craft, then the dump ----
P_, B_ = 'Pl.Mp', 'Pl.Mb'
MV = lambda c, w: f'G.Moved{{{c}, {w}}}'
ENVA = 'tm, late, np, nb, t'; MA = args(MIX)
VIS = lambda i, w: f'visit({ENVA}, {i}n, {w})'
E2 = dict(e='e2'); E3 = dict(e='e3')
DUMP = lambda r: f'G.dump(B.fire_of(t), @P, t, 0n, {NP}, {r})'
W = work()
s += f'''
def asks_yes_all(@ENV, {MIX}, {BTm}, {XS}, +h: {{Nat.is_lt(e, 10n) == True{{}} : Bool}}) -> Ou.Every(@P, {cells()}, {OP}, 1n, Game.East{{}}, 5n, sides_p()):
  match S L:
    case On.Bt{{+sb, +sl, +sn}} On.Bt{{+lb, +ll, +ln}}:
      asks_yes(@EA, {MA}, {BTXA}, {args(XS)}, h)

def asks_no_all(@ENV, {MIX}, {BTm}, {XS}, +h: {{Nat.is_lt(e, 10n) == False{{}} : Bool}}) -> Nones(@P, {cells()}, {OP}, sides_p()):
  match S L:
    case On.Bt{{+sb, +sl, +sn}} On.Bt{{+lb, +ll, +ln}}:
      asks_no(@EA, {MA}, {BTXA}, {args(XS)}, h)

# B takes one more pyratite if it holds less than 10.
def in_b(@ENV, {MIX}, {ALL}, +i: Nat, +h: {{Nat.is_lt(e, 10n) == True{{}} : Bool}}) ->
    {{G.emit(Some{{G.Found{{i, 1n, Game.East{{}}, 5n}}}}, @P, t, B.plain(0n), {W}) == Some{{G.Sent{{1n+i, 5n, {work(e='1n+e')}}}}} : Maybe<&2, G.Sent>}}:
  %Equal.sym(Bool, Nat.is_lt(e, 10n), True{{}}, h) :
    {{Some{{G.Sent{{1n+i, 5n, G.stored({gde}, False{{}}, Some{{1n}}, {W})}}}} == Some{{G.Sent{{1n+i, 5n, {work(e='1n+e')}}}}} : Maybe<&2, G.Sent>}}
  {{==}}

# The visit from its two halves.
def visit_p(@ENV, {MIX}, {ALL}, {P2D}, +e2: Nat, {P3D},
  +h: {{{cook('P', W)} == {MV(mp(**P2), work(e='e2'))} : G.Moved}},
  +g: {{{DUMP(MV(mp(**P2), work(e='e2')))} == {MV(mp(**P3), work(e='e3'))} : G.Moved}}) ->
    {{{VIS(0, W)} == {work(**P3, e='e3', done='0n <> done')} : G.Work}}:
  %Equal.sym(G.Moved, {cook('P', W)}, {MV(mp(**P2), work(e='e2'))}, h) : {{G.settle(0n, {DUMP('_')}) == {work(**P3, e='e3', done='0n <> done')} : G.Work}}
  %Equal.sym(G.Moved, {DUMP(MV(mp(**P2), work(e='e2')))}, {MV(mp(**P3), work(e='e3'))}, g) : {{G.settle(0n, _) == {work(**P3, e='e3', done='0n <> done')} : G.Work}}
  {{==}}

'''
RP = '{ready_p(late, t, y, a, s, c) == %s{} : Bool}'; RB = '{ready_b(late, t, d, e) == %s{} : Bool}'
UN = lambda X, v: f'{{U32.is_lt({af(X)}, {FU}) == {v}{{}} : Bool}}'
def rdy(X, v, tgt):  # rewrite cook by readiness
    r = 'ready_p(late, t, y, a, s, c)' if X == 'P' else 'ready_b(late, t, d, e)'
    return f'%Equal.sym(Bool, {r}, {v}{{}}, r) : {{{cook(X, W0, "_")} == {tgt} : G.Moved}}'
def hot(X, v, tgt): return f'%Equal.sym(Bool, U32.is_lt({af(X)}, {FU}), {v}{{}}, u) : {{{heat(X, W0, "_")} == {tgt} : G.Moved}}'
W0 = W
PAID = dict(a='Nat.sub(a, 2n)', s='Nat.sub(s, 2n)', c='Nat.sub(c, 1n)', pP=PO('P'))
paidL = '[Nat.sub(a, 2n), Nat.sub(s, 2n), Nat.sub(c, 1n), 0n, 0n, Nat.sub(y, 0n)]'
SC = f'G.scan({NP}, tP, @P, {cells()}, {OP})'
FOUND = 'Some{G.Found{k, 1n, Game.East{}, 5n}}'
crafted = lambda g: f'G.crafted({g}, {KP}, {paidL}, {PO("P")}, tP, {W})'
T1 = MV(mp(), W); T2 = MV(mp(pP=ONW('P')), W); T3 = MV(mp(**PAID, tP='1n+k'), work(e='1n+e')); T4 = MV(mp(**PAID, y='1n+y'), W)
G3, G4 = T3, T4
T3u, T4u = MV(mp(**PAID, y='_', tP='1n+k'), work(e='1n+e')), MV(mp(**PAID, y='1n+_'), W)
T3, T4 = T3u.replace('_, M.low', 'Nat.sub(y, 0n), M.low'), T4u.replace('1n+_', '1n+Nat.sub(y, 0n)')
s += '''def less_none(y: Nat) -> {Nat.sub(y, 0n) == y : Nat}:
  match y:
    case 0n:
      {==}
    case 1n+q:
      {==}

'''
s += f'''def cook_rest(@ENV, {MIX}, {ALL}, +r: {RP % 'False'}) -> {{{cook('P', W)} == {T1} : G.Moved}}:
  {rdy('P', 'False', T1)}
  {{==}}

def cook_on(@ENV, {MIX}, {ALL}, +r: {RP % 'True'}, +u: {UN('P', 'True')}) -> {{{cook('P', W)} == {T2} : G.Moved}}:
  {rdy('P', 'True', T2)}
  {hot('P', 'True', T2)}
  {{==}}

def cook_gives.at(@ENV, {MIX}, {ALL}, +r: {RP % 'True'}, +u: {UN('P', 'False')}, +h: {{Nat.is_lt(e, 10n) == True{{}} : Bool}}, f: Ou.Finds({SC}, 1n, Game.East{{}}, 5n)) ->
    Sigma<&2, &2, Nat, k => {{{cook('P', W)} == {G3} : G.Moved}}>:
  (+k, +q) = f
  (k, (
  %less_none(y) : {{{cook('P', W)} == {T3u} : G.Moved}};
  {rdy('P', 'True', T3)};
  {hot('P', 'False', T3)};
  %Equal.sym(Maybe<&2, G.Found>, {SC}, {FOUND}, q) : {{{crafted(f'G.emit(_, @P, t, B.plain(0n), {W})')} == {T3} : G.Moved}};
  %Equal.sym(Maybe<&2, G.Sent>, G.emit({FOUND}, @P, t, B.plain(0n), {W}), Some{{G.Sent{{1n+k, 5n, {work(e='1n+e')}}}}}, in_b(@EA, {MA}, {BTV}, {args(XS)}, {LA}, k, h)) : {{{crafted('_')} == {T3} : G.Moved}};
  {{==}}))

# A craft ends and B takes the pyratite, in every order of the neighbours.
def cook_gives(@ENV, {MIX}, {ALL}, +r: {RP % 'True'}, +u: {UN('P', 'False')}, +h: {{Nat.is_lt(e, 10n) == True{{}} : Bool}}) ->
    Sigma<&2, &2, Nat, k => {{{cook('P', W)} == {G3} : G.Moved}}>:
  cook_gives.at(@EA, {MA}, {BTV}, {args(XS)}, {LA}, r, u, h, Ou.scan_finds(np, sides_p(), tP, @P, {cells()}, {OP}, 1n, Game.East{{}}, 5n, asks_yes_all(@EA, {MA}, {BTV}, {args(XS)}, h), {{==}}))

# A craft ends and B is full: the pyratite waits in P.
def cook_keeps(@ENV, {MIX}, {ALL}, +r: {RP % 'True'}, +u: {UN('P', 'False')}, +h: {{Nat.is_lt(e, 10n) == False{{}} : Bool}}) -> {{{cook('P', W)} == {G4} : G.Moved}}:
  %less_none(y) : {{{cook('P', W)} == {T4u} : G.Moved}}
  {rdy('P', 'True', T4)}
  {hot('P', 'False', T4)}
  %Equal.sym(Maybe<&2, G.Found>, {SC}, None{{}}, scan_none(@P, {cells()}, {OP}, np, sides_p(), tP, asks_no_all(@EA, {MA}, {BTV}, {args(XS)}, h))) : {{{crafted(f'G.emit(_, @P, t, B.plain(0n), {W})')} == {T4} : G.Moved}}
  {{==}}

'''
# the dump: M2 = what cook left, w = work with e
M2D = P2D; w2 = work(); m2 = mp(**P2); SC2 = SC.replace('tP, @P', 't2, @P')
FD = lambda f, m: f'G.dump({f}, @P, t, 0n, {NP}, {MV(m, w2)})'
my = lambda y, **k: mp(**{**P2, 'y': y, **k})
KK = f'{KP}, [a2, s2, c2, 0n, 0n, 1n+y2], p2, t2, {w2}'
D3 = MV(my('y2', tP='1n+k'), work(e='1n+e'))
D3u = MV(my('_', tP='1n+k'), work(e='1n+e')); D3s = MV(my('Nat.sub(y2, 0n)', tP='1n+k'), work(e='1n+e'))
CMN = f'@ENV, {MIX}, {ALL}, {P2D}'; CMA = f'@EA, {MA}, {BTV}, {args(XS)}, {LA}, {args(P2D)}'
s += f'''# Every fifth tick P offers what waits in it.
def dump_calm({CMN}, +f: {{B.fire_of(t) == False{{}} : Bool}}) -> {{{FD('B.fire_of(t)', m2)} == {MV(m2, w2)} : G.Moved}}:
  %Equal.sym(Bool, B.fire_of(t), False{{}}, f) : {{{FD('_', m2)} == {MV(m2, w2)} : G.Moved}}
  {{==}}

def dump_empty.at(f: Bool, {CMN}) -> {{{FD('f', my('0n'))} == {MV(my('0n'), w2)} : G.Moved}}:
  match f:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def dump_empty({CMN}) -> {{{FD('B.fire_of(t)', my('0n'))} == {MV(my('0n'), w2)} : G.Moved}}:
  dump_empty.at(B.fire_of(t), {CMA})

def dump_gives.at({CMN}, +f: {{B.fire_of(t) == True{{}} : Bool}}, +h: {{Nat.is_lt(e, 10n) == True{{}} : Bool}}, g: Ou.Finds({SC2}, 1n, Game.East{{}}, 5n)) ->
    Sigma<&2, &2, Nat, k => {{{FD('B.fire_of(t)', my('1n+y2'))} == {D3} : G.Moved}}>:
  (+k, +q) = g
  (k, (
  %less_none(y2) : {{{FD('B.fire_of(t)', my('1n+y2'))} == {D3u} : G.Moved}};
  %Equal.sym(Bool, B.fire_of(t), True{{}}, f) : {{{FD('_', my('1n+y2'))} == {D3s} : G.Moved}};
  %Equal.sym(Maybe<&2, G.Found>, {SC2}, {FOUND}, q) : {{G.dumped(G.emit(_, @P, t, B.plain(0n), {w2}), {KK}) == {D3s} : G.Moved}};
  %Equal.sym(Maybe<&2, G.Sent>, G.emit({FOUND}, @P, t, B.plain(0n), {W}), Some{{G.Sent{{1n+k, 5n, {work(e='1n+e')}}}}}, in_b(@EA, {MA}, {BTV}, {args(XS)}, {LA}, k, h)) : {{G.dumped(_, {KK}) == {D3s} : G.Moved}};
  {{==}}))

def dump_gives({CMN}, +f: {{B.fire_of(t) == True{{}} : Bool}}, +h: {{Nat.is_lt(e, 10n) == True{{}} : Bool}}) ->
    Sigma<&2, &2, Nat, k => {{{FD('B.fire_of(t)', my('1n+y2'))} == {D3} : G.Moved}}>:
  dump_gives.at({CMA}, f, h, Ou.scan_finds(np, sides_p(), t2, @P, {cells()}, {OP}, 1n, Game.East{{}}, 5n, asks_yes_all(@EA, {MA}, {BTV}, {args(XS)}, h), {{==}}))

def dump_keeps({CMN}, +f: {{B.fire_of(t) == True{{}} : Bool}}, +h: {{Nat.is_lt(e, 10n) == False{{}} : Bool}}) -> {{{FD('B.fire_of(t)', my('1n+y2'))} == {MV(my('1n+y2'), w2)} : G.Moved}}:
  %Equal.sym(Bool, B.fire_of(t), True{{}}, f) : {{{FD('_', my('1n+y2'))} == {MV(my('1n+y2'), w2)} : G.Moved}}
  %Equal.sym(Maybe<&2, G.Found>, {SC2}, None{{}}, scan_none(@P, {cells()}, {OP}, np, sides_p(), t2, asks_no_all(@EA, {MA}, {BTV}, {args(XS)}, h))) : {{G.dumped(G.emit(_, @P, t, B.plain(0n), {w2}), {KK}) == {MV(my('1n+y2'), w2)} : G.Moved}}
  {{==}}

'''
# ---- B ----
M4 = dict(d='d2', e='e2', pB='p2', tB='t2'); BD = '+d2: Nat, +e2: Nat, +p2: U32, +t2: Nat'
O2 = {'O': 'O2', 'todo': 'todo2'}
DB = lambda f, r: f'G.dump({f}, @P, t, 1n, {NB}, {r})'
s += f'''# ---- B gives blast compound to the outlet belt ----

def dump_none(fire: Bool, @ENV, {BD}, +w: G.Work) -> {{{DB('fire', MV(mb(**M4), 'w'))} == {MV(mb(**M4), 'w')} : G.Moved}}:
  match fire:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def mixed_b(@ENV, {MIX}, {ALL}, {BD}, +O2: On.Bt, +todo2: +List<Nat>, +h: {{{cook('B', W)} == {MV(mb(**M4), work(**O2))} : G.Moved}}) -> {{{VIS(1, W)} == {work(**M4, **O2, done='1n <> done')} : G.Work}}:
  %Equal.sym(G.Moved, {cook('B', W)}, {MV(mb(**M4), work(**O2))}, h) : {{G.settle(1n, {DB('B.fire_of(t)', '_')}) == {work(**M4, **O2, done='1n <> done')} : G.Work}}
  %Equal.sym(G.Moved, {DB('B.fire_of(t)', MV(mb(**M4), work(**O2)))}, {MV(mb(**M4), work(**O2))}, dump_none(B.fire_of(t), @EA, d2, e2, p2, t2, {work(**O2)})) : {{G.settle(1n, _) == {work(**M4, **O2, done='1n <> done')} : G.Work}}
  {{==}}

'''
AB = f'@EA, {MA}, {BTV}, {args(XS)}, {LA}'
U1 = MV(mb(), W); U2 = MV(mb(pB=ONW('B')), W)
s += f'''def rest_b(@ENV, {MIX}, {ALL}, +r: {RB % 'False'}) -> {{{VIS(1, W)} == {work(done='1n <> done')} : G.Work}}:
  mixed_b({AB}, d, e, pB, tB, O, todo, ({rdy('B', 'False', U1)}; {{==}}))

def on_b(@ENV, {MIX}, {ALL}, +r: {RB % 'True'}, +u: {UN('B', 'True')}) -> {{{VIS(1, W)} == {work(pB=ONW('B'), done='1n <> done')} : G.Work}}:
  mixed_b({AB}, d, e, {ONW('B')}, tB, O, todo, ({rdy('B', 'True', U2)}; {hot('B', 'True', U2)}; {{==}}))

'''
EMP = 'On.Bt{Li.P0{}, M.one(), on}'; ONE = 'On.Bt{Li.P1{0}, M.one(), 0n}'; WK = 'M.wake(Nat.is_eq(on, 60n), 9n, todo)'
SL = {'S': 'S', 'K': 'K', 'L': 'L'}
W0 = work(O=EMP)
OX = lambda t: t.replace('+O: On.Bt', '+on: Nat')
OA = lambda t: args(OX(BT))
KX = OX(BT).replace('+D: On.Bt', '+db: Li.Pos, +dl: U32, +dn: Nat'); KD = {'D': 'On.Bt{db, dl, dn}', 'O': EMP}
SCB = f'G.scan({NB}, tB, @P, {cells(O=EMP)}, {OB})'
PB = dict(d='Nat.sub(d, 1n)', e='Nat.sub(e, 1n)', pB=PO('B'), tB='1n+k')
V3 = MV(mb(**PB), work(O=ONE, todo=WK)); FINB = work(**PB, O=ONE, done='1n <> done', todo=WK)
ENDB = f'Sigma<&2, &2, Nat, k => {{{VIS(1, W0)} == {FINB} : G.Work}}>'
CO = f'{MIX}, {OX(BT)}, {XS}, {LD}'; COA = f'{MA}, {args(OX(BT))}, {args(XS)}, {LA}'
s += f'''def asks_b(@ENV, {MIX}, {KX}, {XS}) -> Ou.Every(@P, {cells(**KD)}, {OB}, 4n, Game.North{{}}, 4n, sides_b()):
  ({{==}}, (({{==}}, {{==}}), ({{==}}, Unit{{}})))

def asks_b_all(@ENV, {MIX}, {OX(BT).replace('+D:', 'D:')}, {XS}) -> Ou.Every(@P, {cells(O=EMP)}, {OB}, 4n, Game.North{{}}, 4n, sides_b()):
  match D:
    case On.Bt{{+db, +dl, +dn}}:
      asks_b(@EA, {MA}, {args(KX)}, {args(XS)})

def over_b.at(@ENV, {CO}, +r: {RB % 'True'}, +u: {UN('B', 'False')}, f: Ou.Finds({SCB}, 4n, Game.North{{}}, 4n)) -> {ENDB}:
  (+k, +q) = f
  (k, mixed_b(@EA, {MA}, {args(BT).replace(' O', ' '+EMP)}, {args(XS)}, {LA}, {PB['d']}, {PB['e']}, {PB['pB']}, 1n+k, {ONE}, {WK}, (
  {rdy('B', 'True', V3)};
  {hot('B', 'False', V3)};
  %Equal.sym(Maybe<&2, G.Found>, {SCB}, Some{{G.Found{{k, 4n, Game.North{{}}, 4n}}}}, q) : {{G.crafted(G.emit(_, @P, t, B.plain(1n), {W0}), {KB}, [0n, 0n, 0n, Nat.sub(d, 1n), 0n, Nat.sub(e, 1n)], {PO('B')}, tB, {W0}) == {V3} : G.Moved}};
  {{==}})))

# A craft ends: the item goes through the sorter onto the outlet belt, in every order of the neighbours.
def over_b(@ENV, {CO}, +r: {RB % 'True'}, +u: {UN('B', 'False')}) -> {ENDB}:
  over_b.at(@EA, {COA}, r, u, Ou.scan_finds(nb, sides_b(), tB, @P, {cells(O=EMP)}, {OB}, 4n, Game.North{{}}, 4n, asks_b_all(@EA, {MA}, {args(OX(BT))}, {args(XS)}), {{==}}))
'''
write('BlastChainSteps', s)
