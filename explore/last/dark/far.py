#!/usr/bin/env python3
"""Writes model/LastFar.bend: where a linked phase conveyor without power leads to makes no difference to a run.
usage: python3 explore/last/dark/far.py > model/LastFar.bend   (from the top of the repository)
same.py, bend.py and chunks.py are explore/rest/blank's on claude/bend2-rest 4d163bb5, unchanged; the class below is cut down from its make.py."""
import re, sys
from pathlib import Path
HERE = Path(__file__).parent; ROOT = HERE.parent.parent.parent
sys.dont_write_bytecode = True; sys.path.insert(0, str(HERE))
import same; same.ROOT = ROOT
from same import Same, bare
from bend import read_def, show
SKIP = 'toggle flip tray_done poured after found or_try ins first_if insert first_taker visit run ran tick step fill fill.go pour'.split()
LAST = 'run'
class Far(Same):
    def __init__(self):
        plan = dict(alias_old='B', alias_new='B', imports_types={'Game': 'model/Game.bend', 'M': 'model/Machine.bend', 'P': 'model/Ports.bend', 'Rate': 'model/Rate.bend', 'B': 'model/Blocks.bend'},
                    old='model/Blocks.bend', new='model/Blocks.bend', last='step', types={}, adapt={}, cons={}, also_changed={}, external=('e_Part',))
        Same.__init__(self, plan); self.bad = {'B.Part'}
    def tainted(self, t): return any(x in self.bad for x in re.findall(r'[A-Za-z][\w.]*', t))
    def new_type(self, t): return t
    def run(self, given):
        items, on, cut = [], False, False
        for c in self.items:
            if c.name == 'plain': on = True
            if c.name == 'is_belt': cut = True
            if c.name == 'after': cut = False
            if on and not cut: items.append(c)
        for c in self.items:
            name, ps, res, b = read_def(c.text); q = 'B.' + name
            self.defs[q] = ([(p, self.fix_type(t)) for p, t in ps], self.fix_type(res)); self.bodies[q] = b
        for c in items:
            q = 'B.' + c.name; ps, res = self.defs[q]
            if any(self.tainted(t) for _, t in ps) or self.tainted(res): self.changed.add(q)
        failed = []
        for t in ['Maybe<&2, B.Part>', 'List<B.Part>']: self.need(t)
        for c in items:
            q = 'B.' + c.name
            if q not in self.changed or c.name in SKIP: continue
            if c.name in given: self.out.append(given[c.name].strip('\n')); continue
            if '=>' in c.text or any('->' in t for _, t in self.defs[q][0]): failed.append(c.name + ' (function)'); continue
            self.bodies[q] = self.qualify_body(self.bodies[q])
            try: self.law(q)
            except (NotImplementedError, KeyError) as e: failed.append(f'{c.name} ({e!r})')
            sys.stderr.write(c.name+' ')
        sys.stderr.write('\nby hand: ' + ', '.join(failed) + '\n')
        return '\n\n'.join(self.out) + '\n'

HEAD = '''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./LastSorted.bend as D
import ./LastStay.bend as Y
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# Where a linked phase conveyor without power leads to makes no difference to a run: it hands nothing on. So a print in which such a link has
# no power is as good as one in which the link leads nowhere, and Handover's certificate says what the smelters there still get.
# Written by explore/last/dark/far.py.

def Yes(b: Bool) -> Data:
  M.Yes(b)

# ---- The link led astray ----

def dark_at(phase: Bool, powered: Bool, to: Maybe<&2, B.Way>) -> Bool:
  match phase powered to:
    case True{} False{} Some{w}:
      True{}
    case _ _ _:
      False{}

# No print has that many blocks.
def far_to(phase: Bool, powered: Bool, to: Maybe<&2, B.Way>) -> Maybe<&2, B.Way>:
  match phase powered to:
    case True{} False{} Some{B.Way{k, d}}:
      Some{B.Way{1000n, d}}
    case a b c:
      c

def e_Part(x: B.Part) -> B.Part:
  match x:
    case B.Span{+phase, +powered, to, open, near}:
      B.Span{phase, powered, far_to(phase, powered, to), open, near}
    case o:
      o

def ahead_same(phase: Bool, powered: Bool, to: Maybe<&2, B.Way>, +dir: Game.Rot) -> {B.not_ahead(far_to(phase, powered, to), dir) == B.not_ahead(to, dir) : Bool}:
  match phase powered to:
    case True{} True{} +to:
      {==}
    case True{} False{} None{}:
      {==}
    case True{} False{} Some{B.Way{k, d}}:
      {==}
    case False{} +p +to:
      {==}

'''
SEEK = '''def found_at(item: Maybe<&2, M.Item>, way: B.Way, +k: Nat, +old: Maybe<&2, B.Found>, +new: Maybe<&2, B.Found>, +e: {new == old : Maybe<&2, B.Found>}) ->
    {B.found(item, way, k, u => new) == B.found(item, way, k, u => old) : Maybe<&2, B.Found>}:
  match item:
    case None{}:
      e
    case Some{i}:
      match way:
        case B.Way{to, dir}:
          {==}

def same_seek(ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer) ->
    {B.seek(ways, k, turn, late, eL_Part(parts), cells, f, o) == B.seek(ways, k, turn, late, parts, cells, f, o) : Maybe<&2, B.Found>}:
  match ways:
    case Nil{}:
      {==}
    case Con{+way, +rest}:
      +b = {Bool.not(Bool.xor(Nat.is_le(turn, k), late)) : Bool}
      +more = {B.seek(rest, 1n+k, turn, late, eL_Part(parts), cells, f, o) : Maybe<&2, B.Found>}
      +old = {B.seek(rest, 1n+k, turn, late, parts, cells, f, o) : Maybe<&2, B.Found>}
      %Equal.sym(Maybe<&2, M.Item>, B.due(b, eL_Part(parts), cells, f, o, way), B.due(b, parts, cells, f, o, way), same_due(b, parts, cells, f, o, way)) :
        {B.found(_, way, k, u => more) == B.found(B.due(b, parts, cells, f, o, way), way, k, u => old) : Maybe<&2, B.Found>}
      found_at(B.due(b, parts, cells, f, o, way), way, k, old, more, same_seek(rest, 1n+k, turn, late, parts, cells, f, o))
'''
P0, P1 = 'ps, eL_Part(parts), cells, me', 'ps, parts, cells, me'; X, YY = 'B.after_item(last)', 'B.after_item(B.after_item(last))'; TM = 'Maybe<&2, B.Chosen>'
CHOOSE = f'''def same_choose(set: Maybe<&2, M.Item>, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat) ->
    {{B.choose(set, last, {P0}) == B.choose(set, last, {P1}) : {TM}}}:
  match set:
    case Some{{+i}}:
      same_try({P1}, i)
    case None{{}}:
      +end = {{B.choose(None{{}}, last, {P1}) : {TM}}}
      %Equal.sym({TM}, B.try({P0}, {X}), B.try({P1}, {X}), same_try({P1}, {X})) : {{B.or_try(_, u => B.or_try(B.try({P0}, {YY}), v => B.try({P0}, last))) == end : {TM}}}
      %Equal.sym({TM}, B.try({P0}, {YY}), B.try({P1}, {YY}), same_try({P1}, {YY})) : {{B.or_try(B.try({P1}, {X}), u => B.or_try(_, v => B.try({P0}, last))) == end : {TM}}}
      %Equal.sym({TM}, B.try({P0}, last), B.try({P1}, last), same_try({P1}, last)) : {{B.or_try(B.try({P1}, {X}), u => B.or_try(B.try({P1}, {YY}), v => _)) == end : {TM}}}
      {{==}}
'''
POUR = '''def tray_done_at(done: Bool, +p: Nat, +last: Maybe<&2, M.Item>, +c: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +k: Nat, +v: B.Work,
  h: {B.pour_out(p, last, c, k, eL_Part(parts), t, i, near, v) == B.pour_out(p, last, c, k, parts, t, i, near, v) : B.Moved}) ->
    {B.tray_done(done, k, v, n => w => B.pour_out(p, last, c, n, eL_Part(parts), t, i, near, w)) == B.tray_done(done, k, v, n => w => B.pour_out(p, last, c, n, parts, t, i, near, w)) : B.Moved}:
  match done:
    case True{}:
      {==}
    case False{}:
      h

def poured_at(out: Maybe<&2, B.Sent>, +p: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +w: B.Work, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>,
  h: @+k:Nat -> @+v:B.Work -> {B.pour_out(p, last, Nat.sub(count, 1n), k, eL_Part(parts), t, i, near, v) == B.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v) : B.Moved}) ->
    {B.poured(out, last, count, turn, w, n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, eL_Part(parts), t, i, near, x)) ==
      B.poured(out, last, count, turn, w, n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, parts, t, i, near, x)) : B.Moved}:
  match out:
    case None{}:
      {==}
    case Some{B.Sent{+k, item, +v}}:
      tray_done_at(Nat.is_eq(count, 1n), p, last, Nat.sub(count, 1n), parts, t, i, near, k, v, h(k, v))

def same_pour_out(fuel: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +near: +List<B.Way>, +w: B.Work) ->
    {B.pour_out(fuel, last, count, turn, eL_Part(parts), t, i, near, w) == B.pour_out(fuel, last, count, turn, parts, t, i, near, w) : B.Moved}:
  match fuel:
    case 0n:
      {==}
    case 1n++p:
      +old = {B.unload(parts, t, i, near, turn, B.tray_offer(last), w) : Maybe<&2, B.Sent>}
      %Equal.sym(Maybe<&2, B.Sent>, B.unload(eL_Part(parts), t, i, near, turn, B.tray_offer(last), w), old, same_unload(parts, t, i, near, turn, B.tray_offer(last), w)) :
        {B.poured(_, last, count, turn, w, n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, eL_Part(parts), t, i, near, x)) == B.poured(old, last, count, turn, w, n => x => B.pour_out(p, last, Nat.sub(count, 1n), n, parts, t, i, near, x)) : B.Moved}
      poured_at(old, p, last, count, turn, w, parts, t, i, near, +k => +v => same_pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v))
'''
ARGS = '+open: B.Sides, +near: +List<B.Way>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work'
U = 'open, near, sand, coal, silicon, take, turn, buffer'
SPAN = f'''# Nothing happens: its count stays at 0.
def dark_span(+k: Nat, +d: Game.Rot, {ARGS}, +h: Yes(Nat.is_eq(count, 0n))) ->
    {{B.span(Some{{B.Way{{k, d}}}}, True{{}}, False{{}}, {U}, count, had, parts, t, me, w) == B.Moved{{B.Stock{{sand, coal, silicon, take, turn, Nil{{}}, 0n, True{{}}}}, w}} : B.Moved}}:
  match t:
    case B.Tick{{+fire, +beat, +tock, True{{}}}}:
      %Equal.sym(Nat, count, 0n, A.eq_of_is_eq(count, 0n, h)) : {{B.span(Some{{B.Way{{k, d}}}}, True{{}}, False{{}}, {U}, _, had, parts, B.Tick{{fire, beat, tock, True{{}}}}, me, w) == B.Moved{{B.Stock{{sand, coal, silicon, take, turn, Nil{{}}, 0n, True{{}}}}, w}} : B.Moved}}
      {{==}}
    case B.Tick{{+fire, +beat, +tock, False{{}}}}:
      %Equal.sym(Nat, count, 0n, A.eq_of_is_eq(count, 0n, h)) : {{B.span(Some{{B.Way{{k, d}}}}, True{{}}, False{{}}, {U}, _, had, parts, B.Tick{{fire, beat, tock, False{{}}}}, me, w) == B.Moved{{B.Stock{{sand, coal, silicon, take, turn, Nil{{}}, 0n, True{{}}}}, w}} : B.Moved}}
      {{==}}

def lit_span(+to: Maybe<&2, B.Way>, phase: Bool, +powered: Bool, {ARGS}) ->
    {{B.span(to, phase, powered, {U}, count, had, eL_Part(parts), t, me, w) == B.span(to, phase, powered, {U}, count, had, parts, t, me, w) : B.Moved}}:
  match to phase:
    case None{{}} +phase:
      same_hand_out(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w)
    case Some{{B.Way{{+k, +d}}}} True{{}}:
      +n = {{Nat.add(count, M.ones(B.warm_of(t) && (powered && had))) : Nat}}
      same_phase_go(Nat.is_le(2n, n), n, take, sand, coal, silicon, turn, parts, t, me, k, d, w)
    case Some{{B.Way{{+k, +d}}}} False{{}}:
      same_bridge(B.room_take(Nat.is_lt(B.qlen(buffer), 14n), take, sand, coal, silicon), B.older(buffer, 74n), turn, parts, t, me, k, d, w)

def same_span_at(phase: Bool, powered: Bool, to: Maybe<&2, B.Way>, {ARGS}, +h: Yes(Bool.not(dark_at(phase, powered, to)) || Nat.is_eq(count, 0n))) ->
    {{B.span(far_to(phase, powered, to), phase, powered, {U}, count, had, eL_Part(parts), t, me, w) == B.span(to, phase, powered, {U}, count, had, parts, t, me, w) : B.Moved}}:
  match phase powered to:
    case True{{}} True{{}} +to:
      lit_span(to, True{{}}, True{{}}, {U}, count, had, parts, t, me, w)
    case True{{}} False{{}} None{{}}:
      lit_span(None{{}}, True{{}}, False{{}}, {U}, count, had, parts, t, me, w)
    case True{{}} False{{}} Some{{B.Way{{+k, +d}}}}:
      +end = {{B.Moved{{B.Stock{{sand, coal, silicon, take, turn, Nil{{}}, 0n, True{{}}}}, w}} : B.Moved}}
      Equal.trans(B.Moved, B.span(Some{{B.Way{{1000n, d}}}}, True{{}}, False{{}}, {U}, count, had, eL_Part(parts), t, me, w), end, B.span(Some{{B.Way{{k, d}}}}, True{{}}, False{{}}, {U}, count, had, parts, t, me, w),
        dark_span(1000n, d, {U}, count, had, eL_Part(parts), t, me, w, h), Equal.sym(B.Moved, B.span(Some{{B.Way{{k, d}}}}, True{{}}, False{{}}, {U}, count, had, parts, t, me, w), end, dark_span(k, d, {U}, count, had, parts, t, me, w, h)))
    case False{{}} +pw +to:
      lit_span(to, False{{}}, pw, {U}, count, had, parts, t, me, w)

def same_span(+to: Maybe<&2, B.Way>, +phase: Bool, +powered: Bool, {ARGS}, +h: Yes(Bool.not(dark_at(phase, powered, to)) || Nat.is_eq(count, 0n))) ->
    {{B.span(far_to(phase, powered, to), phase, powered, {U}, count, had, eL_Part(parts), t, me, w) == B.span(to, phase, powered, {U}, count, had, parts, t, me, w) : B.Moved}}:
  same_span_at(phase, powered, to, {U}, count, had, parts, t, me, w, h)

# ---- What stays true: the count of such a block is 0 ----

def dark(p: B.Part) -> Bool:
  match p:
    case B.Span{{phase, powered, to, open, near}}:
      dark_at(phase, powered, to)
    case o:
      False{{}}

def fits(part: Maybe<&2, B.Part>, c: Maybe<&2, B.Cell>) -> Bool:
  match part:
    case None{{}}:
      True{{}}
    case Some{{p}}:
      Bool.not(dark(p)) || Y.eye(Y.Turn{{}}, c)
'''
END = '''def same_visit(cell: Maybe<&2, B.Cell>, +part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +h: Yes(fits(part, cell))) ->
    {B.visit(cell, eM_Part(part), eL_Part(parts), t, i, w) == B.visit(cell, part, parts, t, i, w) : B.Work}:
  match cell w:
    case None{} B.Work{cells, done, todo, sold, wrong, lost}:
      {==}
    case Some{+c} +w:
      %Equal.sym(B.Moved, B.update(eM_Part(part), c, eL_Part(parts), t, i, w), B.update(part, c, parts, t, i, w), same_update(part, c, parts, t, i, w, h)) : {B.settle(i, _) == B.settle(i, B.update(part, c, parts, t, i, w)) : B.Work}
      {==}

def dark_own(phase: Bool, powered: Bool, to: Maybe<&2, B.Way>, +open: B.Sides, +near: +List<B.Way>, c: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +dk: Yes(dark_at(phase, powered, to)),
  +ec: {List.get(&2, B.Cell, B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}, +h: Yes(Y.eye(Y.Turn{}, Some{c}))) ->
    Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.settle(i, B.update(Some{B.Span{phase, powered, to, open, near}}, c, parts, t, i, w))), i))):
  match phase powered to c:
@DARK
    case True{} False{} Some{B.Way{+k, +d}} B.Stock{+sand, +coal, +silicon, +take, +turn, +buffer, +count, +had}:
      +me = {B.Stock{sand, coal, silicon, take, turn, buffer, count, had} : B.Cell}
      +new = {B.Stock{sand, coal, silicon, take, turn, Nil{}, 0n, True{}} : B.Cell}
      %Equal.sym(B.Moved, B.span(Some{B.Way{k, d}}, True{}, False{}, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, i, w), B.Moved{new, w}, dark_span(k, d, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, i, w, h)) :
        Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.settle(i, _)), i)))
      put_own(w, i, new, (%Equal.sym(Maybe<&2, B.Cell>, List.get(&2, B.Cell, B.cells_of(w), i), Some{me}, ec) : Yes(Y.eye(Y.Turn{}, _))
        h), {==})
    case True{} True{} +to +c:
      Empty.absurd(Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.settle(i, B.update(Some{B.Span{True{}, True{}, to, open, near}}, c, parts, t, i, w))), i))), M.clash(dk))
    case True{} False{} None{} +c:
      Empty.absurd(Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.settle(i, B.update(Some{B.Span{True{}, False{}, None{}, open, near}}, c, parts, t, i, w))), i))), M.clash(dk))
    case False{} +pw +to +c:
      Empty.absurd(Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.settle(i, B.update(Some{B.Span{False{}, pw, to, open, near}}, c, parts, t, i, w))), i))), M.clash(dk))

def own_dark(p: B.Part, c: Maybe<&2, B.Cell>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +dk: Yes(dark(p)), +ec: {List.get(&2, B.Cell, B.cells_of(w), i) == c : Maybe<&2, B.Cell>}, +h: Yes(Y.eye(Y.Turn{}, c))) ->
    Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.visit(c, Some{p}, parts, t, i, w)), i))):
  match p c:
    case +p None{}:
      Empty.absurd(Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.visit(None{}, Some{p}, parts, t, i, w)), i))), M.clash(h))
    case B.Span{+phase, +powered, +to, +open, +near} Some{+c}:
      dark_own(phase, powered, to, open, near, c, parts, t, i, w, dk, ec, h)
@NOT

# Block j after the update of block i.
def at_visit(same: Bool, +i: Nat, +j: Nat, +p: B.Part, +parts: +List<B.Part>, +t: B.Tick, +w: B.Work, +e: {Nat.is_eq(i, j) == same : Bool}, +ep: {List.get(&2, B.Part, parts, j) == Some{p} : Maybe<&2, B.Part>}, +dk: Yes(dark(p)),
  +h: Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(w), j)))) -> Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.visit(List.get(&2, B.Cell, B.cells_of(w), i), List.get(&2, B.Part, parts, i), parts, t, i, w)), j))):
  match same:
    case True{}:
      %Equal.sym(Nat, i, j, A.eq_of_is_eq(i, j, e)) : Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.visit(List.get(&2, B.Cell, B.cells_of(w), _), List.get(&2, B.Part, parts, _), parts, t, _, w)), j)))
      %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, parts, j), Some{p}, ep) : Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.visit(List.get(&2, B.Cell, B.cells_of(w), j), _, parts, t, j, w)), j)))
      own_dark(p, List.get(&2, B.Cell, B.cells_of(w), j), parts, t, j, w, dk, {==}, h)
    case False{}:
      +c = {List.get(&2, B.Cell, B.cells_of(w), i) : Maybe<&2, B.Cell>}
      +q = {List.get(&2, B.Part, parts, i) : Maybe<&2, B.Part>}
      +v = {B.visit(c, q, parts, t, i, w) : B.Work}
      Y.placed_eye(v, True{}, Y.Turn{}, j, Y.visit_seen(c, q, parts, t, i, w, Y.Place{True{}}, Y.Turn{}, j, e, eye_placed(w, j, h)))

# ---- All blocks from number k on ----

def skip(n: Nat, xs: +List<B.Part>) -> +List<B.Part>:
  match n xs:
    case 0n xs:
      xs
    case 1n+k Nil{}:
      Nil{}
    case 1n+k Con{x, r}:
      skip(k, r)

def skip_get(k: Nat, xs: +List<B.Part>, +p: B.Part, +r: +List<B.Part>, +e: {skip(k, xs) == p <> r : +List<B.Part>}) -> {List.get(&2, B.Part, xs, k) == Some{p} : Maybe<&2, B.Part>}:
  match k xs:
    case 0n Nil{}:
      Empty.absurd({List.get(&2, B.Part, Nil{}, 0n) == Some{p} : Maybe<&2, B.Part>}, no_nil(p, r, e))
    case 0n Con{+x, +s}:
      %Equal.sym(+List<B.Part>, x <> s, p <> r, e) : {List.get(&2, B.Part, _, 0n) == Some{p} : Maybe<&2, B.Part>}
      {==}
    case 1n+k Nil{}:
      Empty.absurd({List.get(&2, B.Part, Nil{}, 1n+k) == Some{p} : Maybe<&2, B.Part>}, no_nil(p, r, e))
    case 1n+k Con{+x, +s}:
      skip_get(k, s, p, r, e)

def rest_of(xs: +List<B.Part>) -> +List<B.Part>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      r

def skip_more(k: Nat, xs: +List<B.Part>) -> {skip(1n+k, xs) == rest_of(skip(k, xs)) : +List<B.Part>}:
  match k xs:
    case 0n Nil{}:
      {==}
    case 0n Con{x, r}:
      {==}
    case 1n+k Nil{}:
      {==}
    case 1n+k Con{x, r}:
      skip_more(k, r)

def all(ps: +List<B.Part>, +k: Nat, +cells: +List<B.Cell>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, r}:
      fits(Some{p}, List.get(&2, B.Cell, cells, k)) && all(r, 1n+k, cells)

def shift(k: Nat, +j: Nat) -> {Nat.add(k, 1n+j) == 1n+Nat.add(k, j) : Nat}:
  match k:
    case 0n:
      {==}
    case 1n+i:
      Equal.cong(Nat, Nat, z => 1n+z, Nat.add(i, 1n+j), 1n+Nat.add(i, j), shift(i, j))

def none_at(j: Nat, +k: Nat, +cells: +List<B.Cell>) -> Yes(fits(List.get(&2, B.Part, Nil{}, j), List.get(&2, B.Cell, cells, Nat.add(k, j)))):
  match j:
    case 0n:
      {==}
    case 1n+i:
      {==}

def all_at(ps: +List<B.Part>, +k: Nat, +cells: +List<B.Cell>, j: Nat, +h: Yes(all(ps, k, cells))) -> Yes(fits(List.get(&2, B.Part, ps, j), List.get(&2, B.Cell, cells, Nat.add(j, k)))):
  match ps j:
    case Nil{} 0n:
      {==}
    case Nil{} 1n+j:
      {==}
    case Con{+p, +r} 0n:
      M.left(fits(Some{p}, List.get(&2, B.Cell, cells, k)), all(r, 1n+k, cells), h)
    case Con{+p, +r} 1n++j:
      %shift(j, k) : Yes(fits(List.get(&2, B.Part, r, j), List.get(&2, B.Cell, cells, _)))
      all_at(r, 1n+k, cells, j, M.right(fits(Some{p}, List.get(&2, B.Cell, cells, k)), all(r, 1n+k, cells), h))

def all_here(+parts: +List<B.Part>, +cells: +List<B.Cell>, +j: Nat, +h: Yes(all(parts, 0n, cells))) -> Yes(fits(List.get(&2, B.Part, parts, j), List.get(&2, B.Cell, cells, j))):
  %A.add_zero(j) : Yes(fits(List.get(&2, B.Part, parts, j), List.get(&2, B.Cell, cells, _)))
  all_at(parts, 0n, cells, j, h)

def fits_after(+p: B.Part, +c: Maybe<&2, B.Cell>, +d: Maybe<&2, B.Cell>, b: Bool, +eb: {dark(p) == b : Bool}, +h: Yes(fits(Some{p}, c)), next: @+dk:Yes(dark(p)) -> @+h:Yes(Y.eye(Y.Turn{}, c)) -> Yes(Y.eye(Y.Turn{}, d))) -> Yes(fits(Some{p}, d)):
  match b:
    case True{}:
      D.or_r(Bool.not(dark(p)), Y.eye(Y.Turn{}, d), next(eb, (%eb : Yes(Bool.not(_) || Y.eye(Y.Turn{}, c))
        h)))
    case False{}:
      %Equal.sym(Bool, dark(p), False{}, eb) : Yes(Bool.not(_) || Y.eye(Y.Turn{}, d))
      {==}

def all_visit(ps: +List<B.Part>, +k: Nat, +i: Nat, +parts: +List<B.Part>, +t: B.Tick, +w: B.Work, +e: {skip(k, parts) == ps : +List<B.Part>}, +h: Yes(all(ps, k, B.cells_of(w)))) ->
    Yes(all(ps, k, B.cells_of(B.visit(List.get(&2, B.Cell, B.cells_of(w), i), List.get(&2, B.Part, parts, i), parts, t, i, w)))):
  match ps:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      +a = {B.cells_of(w) : +List<B.Cell>}
      +b = {B.cells_of(B.visit(List.get(&2, B.Cell, a, i), List.get(&2, B.Part, parts, i), parts, t, i, w)) : +List<B.Cell>}
      +f = {fits(Some{p}, List.get(&2, B.Cell, a, k)) : Bool}
      M.joined(fits(Some{p}, List.get(&2, B.Cell, b, k)), all(r, 1n+k, b),
        fits_after(p, List.get(&2, B.Cell, a, k), List.get(&2, B.Cell, b, k), dark(p), {==}, M.left(f, all(r, 1n+k, a), h), +dk => +y => at_visit(Nat.is_eq(i, k), i, k, p, parts, t, w, {==}, skip_get(k, parts, p, r, e), dk, y)),
        all_visit(r, 1n+k, i, parts, t, w, Equal.trans(+List<B.Part>, skip(1n+k, parts), rest_of(skip(k, parts)), r, skip_more(k, parts), Equal.cong(+List<B.Part>, +List<B.Part>, z => rest_of(z), skip(k, parts), p <> r, e)), M.right(f, all(r, 1n+k, a), h)))

# ---- The updates of a tick ----

def same_run(fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, w: B.Work, +h: Yes(all(parts, 0n, B.cells_of(w)))) -> {B.run(fuel, eL_Part(parts), t, w) == B.run(fuel, parts, t, w) : B.Work}:
  match fuel w:
    case 0n B.Work{cells, done, Nil{}, sold, wrong, lost}:
      {==}
    case 0n B.Work{cells, done, Con{i, r}, sold, wrong, lost}:
      {==}
    case 1n+f B.Work{cells, done, Nil{}, sold, wrong, lost}:
      {==}
    case 1n++f B.Work{+cells, +done, Con{+i, +r}, +sold, +wrong, +lost}:
      +c = {List.get(&2, B.Cell, cells, i) : Maybe<&2, B.Cell>}
      +p = {List.get(&2, B.Part, parts, i) : Maybe<&2, B.Part>}
      +v = {B.Work{cells, done, r, sold, wrong, lost} : B.Work}
      +end = {B.run(f, parts, t, B.visit(c, p, parts, t, i, v)) : B.Work}
      %Equal.sym(Maybe<&2, B.Part>, List.get(&2, B.Part, eL_Part(parts), i), eM_Part(p), get_Part(parts, i)) : {B.run(f, eL_Part(parts), t, B.visit(c, _, eL_Part(parts), t, i, v)) == end : B.Work}
      %Equal.sym(B.Work, B.visit(c, eM_Part(p), eL_Part(parts), t, i, v), B.visit(c, p, parts, t, i, v), same_visit(c, p, parts, t, i, v, all_here(parts, cells, i, h))) : {B.run(f, eL_Part(parts), t, _) == end : B.Work}
      same_run(f, parts, t, B.visit(c, p, parts, t, i, v), all_visit(parts, 0n, i, parts, t, v, {==}, h))

def run_all(fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, w: B.Work, +h: Yes(all(parts, 0n, B.cells_of(w)))) -> Yes(all(parts, 0n, B.cells_of(B.run(fuel, parts, t, w)))):
  match fuel w:
    case 0n B.Work{cells, done, Nil{}, sold, wrong, lost}:
      h
    case 0n B.Work{cells, done, Con{i, r}, sold, wrong, lost}:
      h
    case 1n+f B.Work{cells, done, Nil{}, sold, wrong, lost}:
      h
    case 1n++f B.Work{+cells, +done, Con{+i, +r}, +sold, +wrong, +lost}:
      +v = {B.Work{cells, done, r, sold, wrong, lost} : B.Work}
      run_all(f, parts, t, B.visit(List.get(&2, B.Cell, cells, i), List.get(&2, B.Part, parts, i), parts, t, i, v), all_visit(parts, 0n, i, parts, t, v, {==}, h))
'''
FEED = '''# ---- The inlets ----

def same_fill.go(n: Nat, +parts: +List<B.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: M.Item, f: B.Fill) ->
    {B.fill.go(n, eL_Part(parts), t, entry, dir, back, unit, item, f) == B.fill.go(n, parts, t, entry, dir, back, unit, item, f) : B.Fill}:
  match n f:
    case 0n f:
      {==}
    case 1n++p B.Fill{+level, +count, +w}:
      +a = {B.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w) : Maybe<&2, B.Work>}
      %Equal.sym(Maybe<&2, B.Work>, B.ripe_give(Nat.is_le(unit, level), eL_Part(parts), t, entry, dir, B.supply(back), item, w), a, same_ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w)) :
        {B.fill.go(p, eL_Part(parts), t, entry, dir, back, unit, item, B.fed(_, level, unit, count, w)) == B.fill.go(p, parts, t, entry, dir, back, unit, item, B.fed(a, level, unit, count, w)) : B.Fill}
      same_fill.go(p, parts, t, entry, dir, back, unit, item, B.fed(a, level, unit, count, w))

def same_fill(f: B.Feed, +parts: +List<B.Part>, +t: B.Tick, +level: Nat, +w: B.Work) -> {B.fill(f, eL_Part(parts), t, level, w) == B.fill(f, parts, t, level, w) : B.Fill}:
  match f:
    case B.Feed{+entry, +dir, +back, +item, +rate}:
      +x = {B.Fill{Nat.add(Rate.num(rate), level), 0n, w} : B.Fill}
      Equal.cong(B.Fill, B.Fill, z => B.capped(Rate.den(rate), z), B.fill.go(6n, eL_Part(parts), t, entry, dir, back, Rate.den(rate), item, x), B.fill.go(6n, parts, t, entry, dir, back, Rate.den(rate), item, x),
        same_fill.go(6n, parts, t, entry, dir, back, Rate.den(rate), item, x))

def same_pour(feeds: +List<B.Feed>, +parts: +List<B.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour) -> {B.pour(feeds, eL_Part(parts), t, levels, acc) == B.pour(feeds, parts, t, levels, acc) : B.Pour}:
  match feeds:
    case Nil{}:
      {==}
    case Con{+f, +r}:
      +a = {B.fill(f, parts, t, P.head0(levels), B.work_of(acc)) : B.Fill}
      %Equal.sym(B.Fill, B.fill(f, eL_Part(parts), t, P.head0(levels), B.work_of(acc)), a, same_fill(f, parts, t, P.head0(levels), B.work_of(acc))) :
        {B.pour(r, eL_Part(parts), t, P.tail0(levels), B.absorb(_, acc, B.item_of(f))) == B.pour(r, parts, t, P.tail0(levels), B.absorb(a, acc, B.item_of(f))) : B.Pour}
      same_pour(r, parts, t, P.tail0(levels), B.absorb(a, acc, B.item_of(f)))

# What is seen in block j stays while the inlets give.
def Sees(+j: Nat, +w: B.Work) -> Data:
  Yes(Y.seen(Y.Place{True{}}, Y.Turn{}, j, w))

def fill_work(f: B.Fill) -> B.Work:
  match f:
    case B.Fill{level, count, w}:
      w

def ripe_seen(b: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +j: Nat, +h: Sees(j, w)) -> Y.Maybe_seen(B.ripe_give(b, parts, t, to, dir, f, item, w), Y.Place{True{}}, Y.Turn{}, j):
  match b:
    case True{}:
      Y.give_seen(parts, t, to, dir, f, item, w, Y.Place{True{}}, Y.Turn{}, j, h)
    case False{}:
      Unit{}

def fed_seen(got: Maybe<&2, B.Work>, +level: Nat, +unit: Nat, +count: Nat, +w: B.Work, +j: Nat, +h: Sees(j, w), g: Y.Maybe_seen(got, Y.Place{True{}}, Y.Turn{}, j)) -> Sees(j, fill_work(B.fed(got, level, unit, count, w))):
  match got:
    case None{}:
      h
    case Some{v}:
      g

def go_seen(n: Nat, +parts: +List<B.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat, +item: M.Item, f: B.Fill, +j: Nat, +h: Sees(j, fill_work(f))) ->
    Sees(j, fill_work(B.fill.go(n, parts, t, entry, dir, back, unit, item, f))):
  match n f:
    case 0n f:
      h
    case 1n++p B.Fill{+level, +count, +w}:
      +a = {B.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w) : Maybe<&2, B.Work>}
      go_seen(p, parts, t, entry, dir, back, unit, item, B.fed(a, level, unit, count, w), j, fed_seen(a, level, unit, count, w, j, h, ripe_seen(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w, j, h)))

def capped_seen(+unit: Nat, f: B.Fill, +j: Nat, h: Sees(j, fill_work(f))) -> Sees(j, fill_work(B.capped(unit, f))):
  match f:
    case B.Fill{level, count, w}:
      h

def fill_seen(f: B.Feed, +parts: +List<B.Part>, +t: B.Tick, +level: Nat, +w: B.Work, +j: Nat, +h: Sees(j, w)) -> Sees(j, fill_work(B.fill(f, parts, t, level, w))):
  match f:
    case B.Feed{+entry, +dir, +back, +item, +rate}:
      +x = {B.Fill{Nat.add(Rate.num(rate), level), 0n, w} : B.Fill}
      capped_seen(Rate.den(rate), B.fill.go(6n, parts, t, entry, dir, back, Rate.den(rate), item, x), j, go_seen(6n, parts, t, entry, dir, back, Rate.den(rate), item, x, j, h))

def absorb_seen(f: B.Fill, acc: B.Pour, it: M.Item, +j: Nat, h: Sees(j, fill_work(f))) -> Sees(j, B.work_of(B.absorb(f, acc, it))):
  match f acc it:
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Coal{}:
      h
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Sand{}:
      h
    case B.Fill{level, count, w} B.Pour{levels, coal, sand, old} M.Silicon{}:
      h

def pour_seen(feeds: +List<B.Feed>, +parts: +List<B.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour, +j: Nat, +h: Sees(j, B.work_of(acc))) -> Sees(j, B.work_of(B.pour(feeds, parts, t, levels, acc))):
  match feeds:
    case Nil{}:
      h
    case Con{+f, +r}:
      +a = {B.fill(f, parts, t, P.head0(levels), B.work_of(acc)) : B.Fill}
      pour_seen(r, parts, t, P.tail0(levels), B.absorb(a, acc, B.item_of(f)), j, absorb_seen(a, acc, B.item_of(f), j, fill_seen(f, parts, t, P.head0(levels), B.work_of(acc), j, h)))

def all_pour(ps: +List<B.Part>, +k: Nat, +feeds: +List<B.Feed>, +parts: +List<B.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour, +h: Yes(all(ps, k, B.cells_of(B.work_of(acc))))) ->
    Yes(all(ps, k, B.cells_of(B.work_of(B.pour(feeds, parts, t, levels, acc))))):
  match ps:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      +v = {B.work_of(acc) : B.Work}
      +u = {B.work_of(B.pour(feeds, parts, t, levels, acc)) : B.Work}
      +f = {fits(Some{p}, List.get(&2, B.Cell, B.cells_of(v), k)) : Bool}
      M.joined(fits(Some{p}, List.get(&2, B.Cell, B.cells_of(u), k)), all(r, 1n+k, B.cells_of(u)),
        fits_after(p, List.get(&2, B.Cell, B.cells_of(v), k), List.get(&2, B.Cell, B.cells_of(u), k), dark(p), {==}, M.left(f, all(r, 1n+k, B.cells_of(v)), h), +dk => +y => Y.placed_eye(u, True{}, Y.Turn{}, k, pour_seen(feeds, parts, t, levels, acc, k, eye_placed(v, k, y)))),
        all_pour(r, 1n+k, feeds, parts, t, levels, acc, M.right(f, all(r, 1n+k, B.cells_of(v)), h)))

# ---- A tick, and a run ----

def len_Part(xs: +List<B.Part>) -> {List.length(&2, B.Part, eL_Part(xs)) == List.length(&2, B.Part, xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{x, +r}:
      Equal.cong(Nat, Nat, z => 1n+z, List.length(&2, B.Part, eL_Part(r)), List.length(&2, B.Part, r), len_Part(r))

def same_ran(+parts: +List<B.Part>, +t: B.Tick, p: B.Pour, +h: Yes(all(parts, 0n, B.cells_of(B.work_of(p))))) -> {B.ran(eL_Part(parts), t, p) == B.ran(parts, t, p) : B.Pour}:
  match p:
    case B.Pour{+levels, +coal, +sand, +w}:
      +n = {List.length(&2, B.Part, parts) : Nat}
      %Equal.sym(Nat, List.length(&2, B.Part, eL_Part(parts)), n, len_Part(parts)) : {B.Pour{levels, coal, sand, B.run(Nat.mul(4n, _), eL_Part(parts), t, w)} == B.Pour{levels, coal, sand, B.run(Nat.mul(4n, n), parts, t, w)} : B.Pour}
      Equal.cong(B.Work, B.Pour, z => B.Pour{levels, coal, sand, z}, B.run(Nat.mul(4n, n), eL_Part(parts), t, w), B.run(Nat.mul(4n, n), parts, t, w), same_run(Nat.mul(4n, n), parts, t, w, h))

def ran_all(+parts: +List<B.Part>, +t: B.Tick, p: B.Pour, +h: Yes(all(parts, 0n, B.cells_of(B.work_of(p))))) -> Yes(all(parts, 0n, B.cells_of(B.work_of(B.ran(parts, t, p))))):
  match p:
    case B.Pour{+levels, +coal, +sand, +w}:
      run_all(Nat.mul(4n, List.length(&2, B.Part, parts)), parts, t, w, h)

def cells_after(a: B.After) -> +List<B.Cell>:
  match a:
    case B.After{B.State{cells, order, levels, clock, warm, fault}, r}:
      cells

def closed_cells(p: B.Pour, +now: Nat, +fault: Bool) -> {cells_after(B.close(p, now, fault)) == B.cells_of(B.work_of(p)) : +List<B.Cell>}:
  match p:
    case B.Pour{levels, coal, sand, B.Work{cells, done, todo, sold, wrong, lost}}:
      {==}

def calm_live(x: B.Live) -> Bool:
  match x:
    case B.Live{B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault}}:
      all(parts, 0n, cells)

def e_Live(x: B.Live) -> B.Live:
  match x:
    case B.Live{B.Plant{parts, feeds}, s}:
      B.Live{B.Plant{eL_Part(parts), feeds}, s}

def same_tick(+parts: +List<B.Part>, +feeds: +List<B.Feed>, s: B.State, +h: Yes(calm_live(B.Live{B.Plant{parts, feeds}, s}))) -> {B.tick(B.Plant{eL_Part(parts), feeds}, s) == B.tick(B.Plant{parts, feeds}, s) : B.After}:
  match s:
    case B.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +t = {B.tick_of(B.later(clock), warm) : B.Tick}
      +acc = {B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}} : B.Pour}
      +p = {B.pour(feeds, parts, t, levels, acc) : B.Pour}
      +end = {B.close(B.ran(parts, t, p), B.later(clock), fault) : B.After}
      %Equal.sym(B.Pour, B.pour(feeds, eL_Part(parts), t, levels, acc), p, same_pour(feeds, parts, t, levels, acc)) : {B.close(B.ran(eL_Part(parts), t, _), B.later(clock), fault) == end : B.After}
      %Equal.sym(B.Pour, B.ran(eL_Part(parts), t, p), B.ran(parts, t, p), same_ran(parts, t, p, all_pour(parts, 0n, feeds, parts, t, levels, acc, h))) : {B.close(_, B.later(clock), fault) == end : B.After}
      {==}

def tick_all(+parts: +List<B.Part>, +feeds: +List<B.Feed>, s: B.State, +h: Yes(calm_live(B.Live{B.Plant{parts, feeds}, s}))) -> Yes(all(parts, 0n, cells_after(B.tick(B.Plant{parts, feeds}, s)))):
  match s:
    case B.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +t = {B.tick_of(B.later(clock), warm) : B.Tick}
      +acc = {B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}} : B.Pour}
      +p = {B.ran(parts, t, B.pour(feeds, parts, t, levels, acc)) : B.Pour}
      %Equal.sym(+List<B.Cell>, cells_after(B.close(p, B.later(clock), fault)), B.cells_of(B.work_of(p)), closed_cells(p, B.later(clock), fault)) : Yes(all(parts, 0n, _))
      ran_all(parts, t, B.pour(feeds, parts, t, levels, acc), all_pour(parts, 0n, feeds, parts, t, levels, acc, h))

def after_same(+parts: +List<B.Part>, +feeds: +List<B.Feed>, a: B.After) -> {B.after(B.Plant{eL_Part(parts), feeds}, a) == e_Live(B.after(B.Plant{parts, feeds}, a)) : B.Live}:
  match a:
    case B.After{s, r}:
      {==}

def after_all(+parts: +List<B.Part>, +feeds: +List<B.Feed>, a: B.After, h: Yes(all(parts, 0n, cells_after(a)))) -> Yes(calm_live(B.after(B.Plant{parts, feeds}, a))):
  match a:
    case B.After{B.State{cells, order, levels, clock, warm, fault}, r}:
      h

def same_step(x: B.Live, +h: Yes(calm_live(x))) -> {B.step(e_Live(x)) == e_Live(B.step(x)) : B.Live}:
  match x:
    case B.Live{B.Plant{+parts, +feeds}, +s}:
      %Equal.sym(B.After, B.tick(B.Plant{eL_Part(parts), feeds}, s), B.tick(B.Plant{parts, feeds}, s), same_tick(parts, feeds, s, h)) : {B.after(B.Plant{eL_Part(parts), feeds}, _) == e_Live(B.after(B.Plant{parts, feeds}, B.tick(B.Plant{parts, feeds}, s))) : B.Live}
      after_same(parts, feeds, B.tick(B.Plant{parts, feeds}, s))

def step_all(x: B.Live, +h: Yes(calm_live(x))) -> Yes(calm_live(B.step(x))):
  match x:
    case B.Live{B.Plant{+parts, +feeds}, +s}:
      after_all(parts, feeds, B.tick(B.Plant{parts, feeds}, s), tick_all(parts, feeds, s, h))

def same_silicon(x: B.Live, +h: Yes(calm_live(x))) -> {B.silicon(e_Live(x)) == B.silicon(x) : Nat}:
  match x:
    case B.Live{B.Plant{+parts, +feeds}, +s}:
      Equal.cong(B.After, Nat, z => M.silicon_in(@REPORT), B.tick(B.Plant{eL_Part(parts), feeds}, s), B.tick(B.Plant{parts, feeds}, s), same_tick(parts, feeds, s, h))

# The same silicon, for ever.
def same_made(n: Nat, +x: B.Live, +h: Yes(calm_live(x))) -> {C.made(~B.Live, ~B.step, ~B.silicon, n, e_Live(x)) == C.made(~B.Live, ~B.step, ~B.silicon, n, x) : Nat}:
  match n:
    case 0n:
      {==}
    case 1n++p:
      +end = {Nat.add(B.silicon(x), C.made(~B.Live, ~B.step, ~B.silicon, p, B.step(x))) : Nat}
      %Equal.sym(Nat, B.silicon(e_Live(x)), B.silicon(x), same_silicon(x, h)) : {Nat.add(_, C.made(~B.Live, ~B.step, ~B.silicon, p, B.step(e_Live(x)))) == end : Nat}
      %Equal.sym(B.Live, B.step(e_Live(x)), e_Live(B.step(x)), same_step(x, h)) : {Nat.add(B.silicon(x), C.made(~B.Live, ~B.step, ~B.silicon, p, _)) == end : Nat}
      Equal.cong(Nat, Nat, z => Nat.add(B.silicon(x), z), C.made(~B.Live, ~B.step, ~B.silicon, p, e_Live(B.step(x))), C.made(~B.Live, ~B.step, ~B.silicon, p, B.step(x)), same_made(p, B.step(x), step_all(x, h)))
'''

CELL = {'Belt': 3, 'Smelt': 5, 'Held': 7, 'Lanes': 5, 'Flips': 4, 'Lift': 3, 'Tray': 6, 'Still': 0}
PART = {'Track': 5, 'Oven': 4, 'Hub': 1, 'Cross': 1, 'Gate': 3, 'Lifter': 3, 'Stack': 3, 'Fixed': 0, 'Sink': 0}
con = lambda c, n: f'B.{c}{{{", ".join(f"+z{i}" for i in range(n))}}}'
bare_con = lambda c, n: con(c, n).replace('+', '')
def finish(t):
    dk = lambda c, n: f'''    case True{{}} False{{}} Some{{B.Way{{+k, +d}}}} {con(c, n)}:
      Empty.absurd(Yes(Y.eye(Y.Turn{{}}, List.get(&2, B.Cell, B.cells_of(B.settle(i, B.update(Some{{B.Span{{True{{}}, False{{}}, Some{{B.Way{{k, d}}}}, open, near}}}}, {bare_con(c, n)}, parts, t, i, w))), i))), M.clash(h))'''
    nt = lambda c, n: f'''    case {con(c, n)} Some{{+c}}:
      Empty.absurd(Yes(Y.eye(Y.Turn{{}}, List.get(&2, B.Cell, B.cells_of(B.visit(Some{{c}}, Some{{{bare_con(c, n)}}}, parts, t, i, w)), i))), M.clash(dk))'''
    return t.replace('@DARK', '\n'.join(dk(*x) for x in CELL.items())).replace('@NOT', '\n'.join(nt(*x) for x in PART.items())).replace('@REPORT', 'B.report_of(z)')
SMALL = '''# ---- Looking at one block ----

def no_nil(+p: B.Part, +r: +List<B.Part>, +e: {Nil{} == p <> r : +List<B.Part>}) -> Empty:
  M.clash(Equal.cong(+List<B.Part>, Bool, z => is_con(z), Nil{}, p <> r, e))

def eye_placed(w: B.Work, +j: Nat, +h: Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(w), j)))) -> Yes(Y.seen(Y.Place{True{}}, Y.Turn{}, j, w)):
  match w:
    case B.Work{+cells, done, todo, sold, wrong, lost}:
      M.joined(Y.eye(Y.Turn{}, List.get(&2, B.Cell, cells, j)), True{}, h, {==})

def put_own(w: B.Work, +i: Nat, +c: B.Cell, +h: Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(w), i))), +n: Yes(Y.eye(Y.Turn{}, Some{c}) && Bool.not(B.cell_asleep(c)))) ->
    Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.requeue(B.cell_asleep(c), c, i, w)), i))):
  own_at(B.cell_asleep(c), w, i, c, h, M.left(Y.eye(Y.Turn{}, Some{c}), Bool.not(B.cell_asleep(c)), n))
'''
OWN = '''def is_con(xs: +List<B.Part>) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{p, r}:
      True{}

def imp_any(a: Bool, -b: Bool, h: Yes(b)) -> Yes(H.imp(a, b)):
  match a:
    case True{}:
      h
    case False{}:
      {==}

def own_at(gone: Bool, w: B.Work, +i: Nat, +c: B.Cell, +h: Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(w), i))), +n: Yes(Y.eye(Y.Turn{}, Some{c}))) ->
    Yes(Y.eye(Y.Turn{}, List.get(&2, B.Cell, B.cells_of(B.requeue(gone, c, i, w)), i))):
  match gone w:
    case True{} B.Work{+cells, done, todo, sold, wrong, lost}:
      Y.set_eye(cells, i, c, i, Y.Turn{}, h, imp_any(Nat.is_eq(i, i), Y.eye(Y.Turn{}, Some{c}), n))
    case False{} B.Work{+cells, done, todo, sold, wrong, lost}:
      Y.set_eye(cells, i, c, i, Y.Turn{}, h, imp_any(Nat.is_eq(i, i), Y.eye(Y.Turn{}, Some{c}), n))
'''
def patched(t):
    # an item taken in
    m = re.search(r'(?ms)^def same_take\(.*?(?=^def )', t); a = m[0]; j = a.index('case B.Span{'); v = re.match(r'case B.Span\{\+(\w+), \+(\w+), \+(\w+), ', a[j:]).groups(); k = a.index('case B.Stock{', j); st = re.match(r'case B.Stock\{(.*?)\}', a[k:])[1].replace('+', '').split(', ')
    e = a.index('{==}', k); sd, co, si, tk, tu, bu, cn, hd = st
    body = lambda x: f'B.guard(Nat.is_lt(Nat.add({sd}, Nat.add({co}, {si})), 10n) && (B.link_of(f) || {x}), B.stock_add(item, {", ".join(st)}))'
    new = f'%Equal.sym(Bool, B.not_ahead(far_to({v[0]}, {v[1]}, {v[2]}), dir), B.not_ahead({v[2]}, dir), ahead_same({", ".join(v)}, dir)) :\n                    {{{body("_")} == {body(f"B.not_ahead({v[2]}, dir)")} : Maybe<&2, B.Cell>}}\n                  {{==}}'
    t = t.replace(a, a[:e] + new + a[e+4:])
    # accepts and hand give the block itself on
    def line(l):
        return re.sub(r'(%Equal\.sym\(Maybe<&2, B\.Cell>, B\.take\()Some\{(B\.Span\{.*?\})\}', r'\1Some{e_Part(\2)}', l, count=1) if 'B.take(Some{B.Span{' in l else l
    t = '\n'.join(map(line, t.split('\n')))
    # the update asks for a count of 0
    t = t.replace('+i: Nat, +w: B.Work) -> {B.update(eM_Part(part)', '+i: Nat, +w: B.Work, +h: Yes(fits(part, Some{c}))) -> {B.update(eM_Part(part)')
    m = re.search(r'(?ms)^def same_update\(.*?(?=^def |\Z)', t); a = m[0]; b = re.sub(r'(same_span\(.*, parts, t, i, w)\)', r'\1, h)', a); assert a != b
    return t.replace(a, b)

if __name__ == '__main__':
    sys.setrecursionlimit(20000)
    t = patched(Far().run({'seek': SEEK, 'choose': CHOOSE, 'pour_out': POUR, 'span': SPAN}))
    sys.stdout.write(HEAD.replace('import ./LastSorted', 'import ./Handover.bend as H\nimport ./LastSorted') + t.rstrip('\n') + '\n\n' + OWN + '\n' + SMALL + '\n' + finish(END) + '\n' + finish(FEED))
