#!/usr/bin/env python3
"""Writes model/LastEnds.bend: whether a bridge or phase conveyor without a link has power makes no difference to a run.
usage: python3 explore/rest/ends/ends.py > model/LastEnds.bend   (from the top of the repository)
Cut down from explore/last/dark/far.py on claude/bend2-last a6f87006; same.py and bend.py are those of explore/rest/blank."""
import re, sys
from pathlib import Path
HERE = Path(__file__).parent; ROOT = HERE.parent.parent.parent
sys.dont_write_bytecode = True; sys.path.insert(0, str(HERE.parent / 'blank'))
import same; same.ROOT = ROOT
from same import Same, bare
from bend import read_def, show
SKIP = 'toggle flip tray_done poured after found or_try ins first_if insert first_taker visit run ran tick step fill fill.go pour'.split()
LAST = 'run'
class Ends(Same):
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
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Game.bend as Game
import ./Last.bend as L
import ./LastCanon.bend as K
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

# Whether a bridge or phase conveyor without a link has power makes no difference to a run: only a linked phase conveyor asks for it.
# So a run in which such an end has power stands for one in which it has none. Written by explore/rest/ends/ends.py.

def lit_if(to: Maybe<&2, B.Way>, powered: Bool) -> Bool:
  match to:
    case None{}:
      True{}
    case Some{w}:
      powered

def e_Part(x: B.Part) -> B.Part:
  match x:
    case B.Span{phase, powered, +to, open, near}:
      B.Span{phase, lit_if(to, powered), to, open, near}
    case o:
      o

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
SPAN = f'''def lit_span(+to: Maybe<&2, B.Way>, phase: Bool, +powered: Bool, {ARGS}) ->
    {{B.span(to, phase, powered, {U}, count, had, eL_Part(parts), t, me, w) == B.span(to, phase, powered, {U}, count, had, parts, t, me, w) : B.Moved}}:
  match to phase:
    case None{{}} +phase:
      same_hand_out(sand, coal, silicon, take, turn, buffer, count, parts, t, me, open, near, w)
    case Some{{B.Way{{+k, +d}}}} True{{}}:
      +n = {{Nat.add(count, M.ones(B.warm_of(t) && (powered && had))) : Nat}}
      same_phase_go(Nat.is_le(2n, n), n, take, sand, coal, silicon, turn, parts, t, me, k, d, w)
    case Some{{B.Way{{+k, +d}}}} False{{}}:
      same_bridge(B.room_take(Nat.is_lt(B.qlen(buffer), 14n), take, sand, coal, silicon), B.older(buffer, 74n), turn, parts, t, me, k, d, w)

def same_span(to: Maybe<&2, B.Way>, +phase: Bool, +powered: Bool, {ARGS}) ->
    {{B.span(to, phase, lit_if(to, powered), {U}, count, had, eL_Part(parts), t, me, w) == B.span(to, phase, powered, {U}, count, had, parts, t, me, w) : B.Moved}}:
  match to:
    case None{{}}:
      lit_span(None{{}}, phase, powered, {U}, count, had, parts, t, me, w)
    case Some{{+w2}}:
      lit_span(Some{{w2}}, phase, powered, {U}, count, had, parts, t, me, w)
'''
END = '''def same_visit(cell: Maybe<&2, B.Cell>, +part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work) ->
    {B.visit(cell, eM_Part(part), eL_Part(parts), t, i, w) == B.visit(cell, part, parts, t, i, w) : B.Work}:
  match cell w:
    case None{} B.Work{cells, done, todo, sold, wrong, lost}:
      {==}
    case Some{+c} +w:
      %Equal.sym(B.Moved, B.update(eM_Part(part), c, eL_Part(parts), t, i, w), B.update(part, c, parts, t, i, w), same_update(part, c, parts, t, i, w)) : {B.settle(i, _) == B.settle(i, B.update(part, c, parts, t, i, w)) : B.Work}
      {==}

def same_run(fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, w: B.Work) -> {B.run(fuel, eL_Part(parts), t, w) == B.run(fuel, parts, t, w) : B.Work}:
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
      %Equal.sym(B.Work, B.visit(c, eM_Part(p), eL_Part(parts), t, i, v), B.visit(c, p, parts, t, i, v), same_visit(c, p, parts, t, i, v)) : {B.run(f, eL_Part(parts), t, _) == end : B.Work}
      same_run(f, parts, t, B.visit(c, p, parts, t, i, v))

# ---- The inlets ----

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

# ---- A tick, and a run ----

def len_Part(xs: +List<B.Part>) -> {List.length(&2, B.Part, eL_Part(xs)) == List.length(&2, B.Part, xs) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{x, +r}:
      Equal.cong(Nat, Nat, z => 1n+z, List.length(&2, B.Part, eL_Part(r)), List.length(&2, B.Part, r), len_Part(r))

def same_ran(+parts: +List<B.Part>, +t: B.Tick, p: B.Pour) -> {B.ran(eL_Part(parts), t, p) == B.ran(parts, t, p) : B.Pour}:
  match p:
    case B.Pour{+levels, +coal, +sand, +w}:
      +n = {List.length(&2, B.Part, parts) : Nat}
      %Equal.sym(Nat, List.length(&2, B.Part, eL_Part(parts)), n, len_Part(parts)) : {B.Pour{levels, coal, sand, B.run(Nat.mul(4n, _), eL_Part(parts), t, w)} == B.Pour{levels, coal, sand, B.run(Nat.mul(4n, n), parts, t, w)} : B.Pour}
      Equal.cong(B.Work, B.Pour, z => B.Pour{levels, coal, sand, z}, B.run(Nat.mul(4n, n), eL_Part(parts), t, w), B.run(Nat.mul(4n, n), parts, t, w), same_run(Nat.mul(4n, n), parts, t, w))

def e_Live(x: B.Live) -> B.Live:
  match x:
    case B.Live{B.Plant{parts, feeds}, s}:
      B.Live{B.Plant{eL_Part(parts), feeds}, s}

def same_tick(+parts: +List<B.Part>, +feeds: +List<B.Feed>, s: B.State) -> {B.tick(B.Plant{eL_Part(parts), feeds}, s) == B.tick(B.Plant{parts, feeds}, s) : B.After}:
  match s:
    case B.State{+cells, +order, +levels, +clock, +warm, +fault}:
      +t = {B.tick_of(B.later(clock), warm) : B.Tick}
      +acc = {B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}} : B.Pour}
      +p = {B.pour(feeds, parts, t, levels, acc) : B.Pour}
      +end = {B.close(B.ran(parts, t, p), B.later(clock), fault) : B.After}
      %Equal.sym(B.Pour, B.pour(feeds, eL_Part(parts), t, levels, acc), p, same_pour(feeds, parts, t, levels, acc)) : {B.close(B.ran(eL_Part(parts), t, _), B.later(clock), fault) == end : B.After}
      %Equal.sym(B.Pour, B.ran(eL_Part(parts), t, p), B.ran(parts, t, p), same_ran(parts, t, p)) : {B.close(_, B.later(clock), fault) == end : B.After}
      {==}

def after_same(+parts: +List<B.Part>, +feeds: +List<B.Feed>, a: B.After) -> {B.after(B.Plant{eL_Part(parts), feeds}, a) == e_Live(B.after(B.Plant{parts, feeds}, a)) : B.Live}:
  match a:
    case B.After{s, r}:
      {==}

def same_step(x: B.Live) -> {B.step(e_Live(x)) == e_Live(B.step(x)) : B.Live}:
  match x:
    case B.Live{B.Plant{+parts, +feeds}, +s}:
      %Equal.sym(B.After, B.tick(B.Plant{eL_Part(parts), feeds}, s), B.tick(B.Plant{parts, feeds}, s), same_tick(parts, feeds, s)) : {B.after(B.Plant{eL_Part(parts), feeds}, _) == e_Live(B.after(B.Plant{parts, feeds}, B.tick(B.Plant{parts, feeds}, s))) : B.Live}
      after_same(parts, feeds, B.tick(B.Plant{parts, feeds}, s))

def same_k(k: Nat, +x: B.Live) -> {C.run(~B.Live, ~B.step, k, e_Live(x)) == e_Live(C.run(~B.Live, ~B.step, k, x)) : B.Live}:
  match k:
    case 0n:
      {==}
    case 1n++p:
      %Equal.sym(B.Live, B.step(e_Live(x)), e_Live(B.step(x)), same_step(x)) : {C.run(~B.Live, ~B.step, p, _) == e_Live(C.run(~B.Live, ~B.step, p, B.step(x))) : B.Live}
      same_k(p, B.step(x))

def same_fault(x: B.Live) -> {K.faulted(e_Live(x)) == K.faulted(x) : Bool}:
  match x:
    case B.Live{B.Plant{parts, feeds}, B.State{cells, order, levels, clock, warm, fault}}:
      {==}

def two_faults(x: B.Live) -> {K.faulted(x) == L.faulted(x) : Bool}:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      {==}

def fault_k(+k: Nat, +x: B.Live) -> {K.faulted(C.run(~B.Live, ~B.step, k, e_Live(x))) == K.faulted(C.run(~B.Live, ~B.step, k, x)) : Bool}:
  %Equal.sym(B.Live, C.run(~B.Live, ~B.step, k, e_Live(x)), e_Live(C.run(~B.Live, ~B.step, k, x)), same_k(k, x)) : {K.faulted(_) == K.faulted(C.run(~B.Live, ~B.step, k, x)) : Bool}
  same_fault(C.run(~B.Live, ~B.step, k, x))

# Two starts that differ in no more than that: if one leaks within k ticks, so does the other.
law ends_same:
  for +k: Nat
  for +x: B.Live
  for +y: B.Live
  for +e: {e_Live(x) == e_Live(y) : B.Live}
  for +h: M.Yes(K.faulted(C.run(~B.Live, ~B.step, k, y)))
  M.Yes(L.faulted(C.run(~B.Live, ~B.step, k, x)))

def ends_same(k, x, y, e, h):
  %two_faults(C.run(~B.Live, ~B.step, k, x)) : M.Yes(_)
  %fault_k(k, x) : M.Yes(_)
  %Equal.sym(B.Live, e_Live(x), e_Live(y), e) : M.Yes(K.faulted(C.run(~B.Live, ~B.step, k, _)))
  %Equal.sym(Bool, K.faulted(C.run(~B.Live, ~B.step, k, e_Live(y))), K.faulted(C.run(~B.Live, ~B.step, k, y)), fault_k(k, y)) : M.Yes(_)
  h
'''

def patched(t):  # accepts and hand give the block itself on (as in last's far.py)
    line = lambda l: re.sub(r'(%Equal\.sym\(Maybe<&2, B\.Cell>, B\.take\()Some\{(B\.Span\{.*?\})\}', r'\1Some{e_Part(\2)}', l, count=1) if 'B.take(Some{B.Span{' in l else l
    return '\n'.join(map(line, t.split('\n')))

if __name__ == '__main__':
    sys.setrecursionlimit(20000)
    sys.stdout.write(HEAD + patched(Ends().run({'seek': SEEK, 'choose': CHOOSE, 'pour_out': POUR, 'span': SPAN})).rstrip('\n') + '\n\n' + END)
