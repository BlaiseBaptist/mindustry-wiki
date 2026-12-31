"""Writes model/GenEveryWet.bend and GenEveryPour.bend: GenEvery.best_of_all for prints with a liquid, from GenEvery.bend."""
import re
from pathlib import Path

ROOT = Path(__file__).parent.parent.parent
TEXT = (ROOT / 'model/GenEvery.bend').read_text()
HEAD = TEXT[TEXT.index('def plan('):TEXT.index('# ---- A legal print covers a tile ----')]
TAIL = TEXT[TEXT.index('# ---- The best of all ----'):]

COVERS = '''# ---- Such a print covers a tile ----

def foot_pos(k: W.Pipe) -> Yes(Nat.is_lt(0n, G.size(W.foot_block(k)))):
  match k:
FEET
# Pipes only make the box bigger.
def piped(ps: +List<W.Pipes>, +b: B.Bounds, h: Yes(Nat.is_lt(0n, F.area_of(b)))) -> Yes(Nat.is_lt(0n, F.area_of(W.around_all(ps, b)))):
  match ps:
    case Nil{}:
      h
    case Con{W.Laid{+k, +x, +y, rot, to}, +r}:
      E.widened(W.around_all(r, b), x, y, G.size(W.foot_block(k)), foot_pos(k))

'''
WET = '''def covers(+q: W.Order, w: W.Wet, +k: Nat, +t: Solid(q), +ok: Yes(L.legal(W.dry_of(w), L.split(W.request_of(q), k)))) -> Yes(Nat.is_lt(0n, X.area(w))):
  match w:
    case W.Wet{+d, +ps, ss}:
      piped(ps, L.bounds(G.tiles_of(d)), E.covers(W.request_of(q), d, k, t, ok))

'''
POUR = '''def some_maker(d: G.Design, +q: L.Request, h: Yes(X.ports_ok(d, q))) -> Yes(Nat.is_lt(0n, L.makers(G.tiles_of(d)))):
  match d:
    case G.Design{G.Layout{w, hh, +tiles}, +ins, +outs, +grid}:
      +b = {L.bounds(tiles) : B.Bounds}
      +more = {Bool.not(B.some_outlet(outs)) &&
        (L.inlets_ok(ins, L.recipe_of(q), tiles, b) && (L.outlets_ok(outs, tiles, b) &&
        ((B.some_link(grid) || Bool.not(L.needs_power(tiles))) && (P.distinct(grid) && L.all_nodes(grid, tiles))))) : Bool}
      M.left(Nat.is_lt(0n, L.makers(tiles)), more, M.right(B.box_ok(b), Nat.is_lt(0n, L.makers(tiles)) && more, h))

def dry_covers(+q: L.Request, +d: G.Design, +k: Nat, +t: E.Solid(L.recipe_of(q)), +ok: Yes(X.legal(d, L.split(q, k)))) -> Yes(Nat.is_lt(0n, F.area_of(L.bounds(G.tiles_of(d))))):
  +s = {L.split(q, k) : L.Request}
  +r = {L.recipe_of(s) : G.Recipe}
  +known = {L.all_known(G.tiles_of(d), r) : Bool}
  +ports = {X.ports_ok(d, s) : Bool}
  +sup = {L.supplied_ok(G.kinds_of(r), 0n, L.inlets(d), s) : Bool}
  E.boxed(G.tiles_of(d), r, (%Equal.sym(G.Recipe, r, L.recipe_of(q), E.split_recipe(q, k)) : E.Solid(_); t),
    M.left(known, G.placed(d), M.left(known && G.placed(d), ports && sup, ok)),
    some_maker(d, s, M.left(ports, sup, M.right(known && G.placed(d), ports && sup, ok))))

def covers(+q: W.Order, w: X.Well, +k: Nat, +t: Solid(q), +ok: Yes(X.legal(X.dry_of(w), L.split(W.request_of(q), k)))) -> Yes(Nat.is_lt(0n, X.area(w))):
  match w:
    case X.Well{W.Wet{+d, +ps, ss}, dr}:
      piped(ps, L.bounds(G.tiles_of(d)), dry_covers(W.request_of(q), d, k, t, ok))

'''


def write(name, file, design, works, extra, about):
    pipes = re.search(r'type Pipe is Data:\n((?:  .*\n)+)', (ROOT / 'model/GenLiquids.bend').read_text()).group(1)
    feet = ''.join(f'    case W.{p}{{}}:\n      {{==}}\n' for p in re.findall(r'^  (\w+)\{\}', pipes, re.M))
    def own(s):
        s = s.replace('L.Request', 'W.Order').replace('G.Design', design).replace('L.works(', works + '(').replace('Best.', 'X.')
        s = s.replace('Solid(L.recipe_of(q))', 'Solid(q)')
        s = s.replace('(+ok, keeps) Inl', '(+pl, (+ok, keeps)) Inl').replace('(+ok, keeps) Inr', '(+pl, (+ok, keeps)) Inr')
        return s.replace('(+ok, keeps) = w', '(+pl, vv) = w\n  (+ok, keeps) = vv').replace('le, (ok, keeps))', 'le, (pl, (ok, keeps)))').replace('pn, (ok, keeps), covers', 'pn, (pl, (ok, keeps)), covers')
    text = f'''import Base
import ../Objective.bend as Obj
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Final.bend as F
import ./GenBlocks.bend as G
import ./GenEvery.bend as E
import ./GenLaw.bend as L
import ./GenLiquids.bend as W
import ./{file}.bend as X
import ./Machine.bend as M
import ./Ports.bend as P

# GenEvery.best_of_all for {about}
# Written by explore/recipe/every.py.

def Yes(b: Bool) -> Data:
  {{b == True{{}} : Bool}}

def Solid(+q: W.Order) -> Data:
  E.Solid(L.recipe_of(W.request_of(q)))

'''
    (ROOT / f'model/{name}.bend').write_text(text + own(HEAD) + COVERS.replace('FEET', feet) + extra + own(TAIL).rstrip() + '\n')


write('GenEveryWet', 'GenWet', 'W.Wet', 'W.works', WET, 'prints that drink a liquid.')
write('GenEveryPour', 'GenPour', 'X.Well', 'X.works', POUR, 'recipes whose goal is a liquid.')
