# Writes model/WeaverPairOut.bend: the phase fabric of the two weavers goes to the belt behind the gate, if that takes it.
import re, runpy
g = runpy.run_path('explore/phase/gen_pair.py')
W, BT, REST, D0, ENV, m0, m1, BTA = (g[k] for k in ('W','BT','REST','D0','ENV','m0','m1','BTA'))
def q(s):
    for n in ('Mx{','cells(','work(','parts(','near(','sides_a()','sides_b()'): s = re.sub(r'(?<![\w.])' + re.escape(n), 'Pa.' + n, s)
    return s
P = q(g['P']); w = q(W()); CE = q(f'cells({m0}, {m1}, {BTA}, x, y)')
O2 = 'On.Bt{Li.push(vb), vbw, 0n}'
bt2 = BTA.replace('On.Bt{vb, vbw, vbn}', O2)
w2 = q(f'work({m0}, {m1}, {bt2}, x, y, done, M.wake(Nat.is_eq(vbn, 60n), 8n, todo), sold)')
ALL = f'{ENV}, {D0}, {BT}, {REST}'
def names(d): return ', '.join(x.split(':')[0].strip().lstrip('+') for x in re.split(r', (?=\+)', d))
ALLA = names(ALL)
OF = 'G.only(2n, None{})'
BIN = 'G.belt_in(U32.is_le(M.gap(), vbw) && True{}, Li.load(2n, vb), 2n, 0, vbw)'
IN = 'G.Belt{Li.load(2n, Li.push(vb)), vbw, 0n}'
out = g['IMP'].replace('import ./PyraOut', 'import ./WeaverPair.bend as Pa\nimport ./PyraOut') + '''
# What the weavers of the 4x3 of WeaverPair.bend do with their phase fabric: it goes through
# the gate to the belt outside if that takes it, else nowhere, in every order of the
# neighbours. Written by explore/phase/gen_pairout.py.

# Nothing is found if whatever is found is block 98 and is block 99.
def nowhere(x: Maybe<&2, G.Found>, +dir: Game.Rot, +item: Nat, +a: Ou.Fine(x, 98n, dir, item), +b: Ou.Fine(x, 99n, dir, item)) -> {x == None{} : Maybe<&2, G.Found>}:
  match x:
    case None{}:
      {==}
    case Some{G.Found{+k, +t, +d, +i}}:
      (+h, r) = a
      (+g, s) = b
      Empty.absurd({Some{G.Found{k, t, d, i}} == None{} : Maybe<&2, G.Found>}, M.clash((%Equal.trans(Nat, 98n, t, 99n, Equal.sym(Nat, t, 98n, h), g) : {Nat.is_eq(98n, _) == True{} : Bool}; {==})))

def neither(+x: Maybe<&2, G.Found>, +ws: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +h: {x == None{} : Maybe<&2, G.Found>}, +g: {G.seek(ws, 0n, turn, False{}, parts, cells, f, o) == None{} : Maybe<&2, G.Found>}) ->
    {G.or_early(x, ws, turn, parts, cells, f, o) == None{} : Maybe<&2, G.Found>}:
  %Equal.sym(Maybe<&2, G.Found>, x, None{}, h) : {G.or_early(_, ws, turn, parts, cells, f, o) == None{} : Maybe<&2, G.Found>}
  g

def scan_none(+codes: +List<Nat>, +ws: +List<B.Way>, +turn: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +f: B.From, +o: G.Offer, +dir: Game.Rot, +item: Nat,
  +a: Ou.Every(parts, cells, f, o, 98n, dir, item, ws), +b: Ou.Every(parts, cells, f, o, 99n, dir, item, ws)) -> {G.scan(B.permute(codes, ws), turn, parts, cells, f, o) == None{} : Maybe<&2, G.Found>}:
  +va = {Ou.every_order(parts, cells, f, o, 98n, dir, item, codes, ws, a) : Ou.Every(parts, cells, f, o, 98n, dir, item, B.permute(codes, ws))}
  +vb = {Ou.every_order(parts, cells, f, o, 99n, dir, item, codes, ws, b) : Ou.Every(parts, cells, f, o, 99n, dir, item, B.permute(codes, ws))}
  neither(G.seek(B.permute(codes, ws), 0n, turn, True{}, parts, cells, f, o), B.permute(codes, ws), turn, parts, cells, f, o,
    nowhere(G.seek(B.permute(codes, ws), 0n, turn, True{}, parts, cells, f, o), dir, item, Ou.seek_fine(B.permute(codes, ws), 0n, turn, True{}, parts, cells, f, o, 98n, dir, item, va), Ou.seek_fine(B.permute(codes, ws), 0n, turn, True{}, parts, cells, f, o, 99n, dir, item, vb)),
    nowhere(G.seek(B.permute(codes, ws), 0n, turn, False{}, parts, cells, f, o), dir, item, Ou.seek_fine(B.permute(codes, ws), 0n, turn, False{}, parts, cells, f, o, 98n, dir, item, va), Ou.seek_fine(B.permute(codes, ws), 0n, turn, False{}, parts, cells, f, o, 99n, dir, item, vb)))

def belt_open(+b: Li.Pos, +low: U32, +c: Bool, +e: {Li.takes(b, low) == c : Bool}) -> {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low) == Li.taken_or(c, G.Belt{Li.load(2n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}:
  %e : {G.belt_in(U32.is_le(M.gap(), low) && True{}, Li.load(2n, b), 2n, 0, low) == Li.taken_or(_, G.Belt{Li.load(2n, Li.push(b)), low, 0n}) : Maybe<&2, G.Cell>}
  Li.enter(b, 2n, low)

def found_or(c: Bool) -> Maybe<&2, Nat>:
  match c:
    case True{}:
      Some{2n}
    case False{}:
      None{}

def Gone(+w: G.Work, +v: G.Work, c: Bool, +got: Maybe<&2, G.Sent>) -> Data:
  match c:
    case True{}:
      Sigma<&2, &2, Nat, j => {got == Some{G.Sent{j, 2n, v}} : Maybe<&2, G.Sent>}>
    case False{}:
      {got == None{} : Maybe<&2, G.Sent>}

'''
for i, L, codes, dr in ((0, 'a', 'ca', 'South'), (1, 'b', 'cb', 'East')):
    me = f'B.plain({i}n)'
    FL = 'B.Sides{False{}, False{}, False{}, False{}}'
    plan = lambda t: (f'B.plan(B.Over{{}}, False{{}}, Game.South{{}}, {t}, False{{}}, False{{}}, {FL})' if i == 0 else f'B.plan(B.Over{{}}, False{{}}, Game.East{{}}, False{{}}, {t}, False{{}}, {FL})')
    go = 'B.Go{Game.South{}, None{}}'
    near4 = 'Pa.four(Some{5n}, Some{0n}, Some{1n}, Some{8n})'
    HAND = f'G.hand(3n, {P}, t, Some{{2n}}, List.get(&2, G.Part, {P}, 2n), List.get(&2, G.Cell, {CE}, 2n), Game.{dr}{{}}, {me}, 2n, {w})'
    PASS = f'Ga.pass({P}, t, 2n, B.Over{{}}, {near4}, {FL}, Game.{dr}{{}}, {me}, 2n, {w}, PK)'
    SC = f'G.scan({q(f"near({codes}, sides_{L}())")}, tu, {P}, {CE}, {me}, {OF})'
    ev = lambda to, k: 'Ou.Every(%s, %s, %s, %s, %sn, Game.%s{}, 2n, Pa.sides_%s())' % (P, CE, me, OF, to, dr, L)
    K = f'+c: Bool, +e: {{Li.takes(vb, vbw) == c : Bool}}'
    out += f'''# ---- Mixer {L.upper()} ----

# The gate takes it if the belt behind does.
def gate_{L}(c: Bool, {ALL}, +e: {{Li.takes(vb, vbw) == c : Bool}}) -> {{G.wants({P}, {CE}, {me}, {OF}, B.Way{{2n, Game.{dr}{{}}}}) == found_or(c) : Maybe<&2, Nat>}}:
  match c:
    case True{{}}:
      %Equal.sym(Maybe<&2, G.Cell>, {BIN}, Some{{{IN}}}, belt_open(vb, vbw, True{{}}, e)) : {{G.first_taken(B.going({plan('G.taken(_)')}), 2n, u => None{{}}) == Some{{2n}} : Maybe<&2, Nat>}}
      {{==}}
    case False{{}}:
      %Equal.sym(Maybe<&2, G.Cell>, {BIN}, None{{}}, belt_open(vb, vbw, False{{}}, e)) : {{G.first_taken(B.going({plan('G.taken(_)')}), 2n, u => None{{}}) == None{{}} : Maybe<&2, Nat>}}
      {{==}}

def hand_{L}({ALL}, +e: {{Li.takes(vb, vbw) == True{{}} : Bool}}) -> {{{HAND} == {w2} : G.Work}}:
  %Equal.sym(Maybe<&2, G.Cell>, {BIN}, Some{{{IN}}}, belt_open(vb, vbw, True{{}}, e)) : {{{PASS.replace('PK', plan('G.taken(_)'))} == {w2} : G.Work}}
  %Equal.sym(Maybe<&2, G.Cell>, {BIN}, Some{{{IN}}}, belt_open(vb, vbw, True{{}}, e)) : {{G.stored(_, Nat.is_eq(vbn, 60n), Some{{8n}}, {w}) == {w2} : G.Work}}
  {{==}}

'''
    e98 = lambda to: ('({==}, (G2, ({==}, ({==}, Unit{}))))' if i == 0 else '({==}, (G2, ({==}, ({==}, Unit{}))))')
    out += f'''def gives_{L}.at(+j: Nat, +tu: Nat, {ALL}, +e: {{Li.takes(vb, vbw) == True{{}} : Bool}}, +h: {{{SC} == Some{{G.Found{{j, 2n, Game.{dr}{{}}, 2n}}}} : Maybe<&2, G.Found>}}) -> {{G.emit({SC}, {P}, t, {me}, {w}) == Some{{G.Sent{{1n+j, 2n, {w2}}}}} : Maybe<&2, G.Sent>}}:
  %Equal.sym(Maybe<&2, G.Found>, {SC}, Some{{G.Found{{j, 2n, Game.{dr}{{}}, 2n}}}}, h) : {{G.emit(_, {P}, t, {me}, {w}) == Some{{G.Sent{{1n+j, 2n, {w2}}}}} : Maybe<&2, G.Sent>}}
  Equal.cong(G.Work, Maybe<&2, G.Sent>, v => Some{{G.Sent{{1n+j, 2n, v}}}}, {HAND}, {w2}, hand_{L}({ALLA}, e))

def gives_{L}.go(+tu: Nat, {ALL}, +e: {{Li.takes(vb, vbw) == True{{}} : Bool}}, f: Ou.Finds({SC}, 2n, Game.{dr}{{}}, 2n)) -> Gone({w}, {w2}, True{{}}, G.emit({SC}, {P}, t, {me}, {w})):
  (+j, +h) = f
  (1n+j, gives_{L}.at(j, tu, {ALLA}, e, h))

# What the weaver's offer does.
def gives_{L}(c: Bool, +tu: Nat, {ALL}, +e: {{Li.takes(vb, vbw) == c : Bool}}) -> Gone({w}, {w2}, c, G.emit({SC}, {P}, t, {me}, {w})):
  match c:
    case True{{}}:
      +g = {{gate_{L}(True{{}}, {ALLA}, e) : {{G.wants({P}, {CE}, {me}, {OF}, B.Way{{2n, Game.{dr}{{}}}}) == Some{{2n}} : Maybe<&2, Nat>}}}}
      gives_{L}.go(tu, {ALLA}, e, Ou.scan_finds({codes}, Pa.sides_{L}(), tu, {P}, {CE}, {me}, {OF}, 2n, Game.{dr}{{}}, 2n, ({{==}}, (({{==}}, g), ({{==}}, ({{==}}, Unit{{}})))), {{==}}))
    case False{{}}:
      +g = {{gate_{L}(False{{}}, {ALLA}, e) : {{G.wants({P}, {CE}, {me}, {OF}, B.Way{{2n, Game.{dr}{{}}}}) == None{{}} : Maybe<&2, Nat>}}}}
      %Equal.sym(Maybe<&2, G.Found>, {SC}, None{{}}, scan_none({codes}, Pa.sides_{L}(), tu, {P}, {CE}, {me}, {OF}, Game.{dr}{{}}, 2n, ({{==}}, (g, ({{==}}, ({{==}}, Unit{{}})))), ({{==}}, (g, ({{==}}, ({{==}}, Unit{{}})))))) : {{G.emit(_, {P}, t, {me}, {w}) == None{{}} : Maybe<&2, G.Sent>}}
      {{==}}

'''
open('model/WeaverPairOut.bend', 'w').write(out)
