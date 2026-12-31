#!/usr/bin/env python3
"""Writes a Bend file that brings the runs of a file by runs.py into the form of LastPlan and LastPlanned: each design as a plan, and what LastPlanned.planned_fails asks of it.

usage: plans.py FRAME NAME OUT LINE...   (NAME: the file of runs.py with the same lines, of FRAME, or of 3 - FRAME for the frames 2 and 3: a quarter turn
takes frame 0 to frame 3 and 1 to 2, with the same tile order, so LastTurned makes those of the runs of 0 and 1)
"""
import re, sys
from runs import *
HEAD2 = HEAD.replace('import ./LastFast.bend as F\n', '').replace('import ./Cycle.bend as C\n', '') + 'import ./Last.bend as Last\nimport ./LastPlan.bend as Y\nimport ./LastPlanned.bend as V\nimport ./LastSet.bend as S\nimport ./Law.bend as L\nimport ./{0}.bend as R\n'
TURN = 'import ./LastTurn.bend as T\nimport ./LastTurned.bend as U\n'

def plan_laws(d, live_used, asked, src=None):
    nm, order, dv, lv, qv = (d[k] for k in ('nm', 'order', 'dv', 'lv', 'qv'))
    val = {'w': 'w', 'h': 'h', 'gr': 'Nil{}', 'os': f'Y.on_drop({len(order)}n, on)'}
    for v, _ in dv + lv:
        if v in val: continue
        k, j = v[0], v[1:]
        val[v] = {'r': f'Y.turn(Y.drop({j}n, ts))', 'i': f'Y.store(Y.drop({j}n, ts))', 't': 'None{}', 'l': 'Nil{}', 'o': f'Y.on_of(Y.on_drop({j}n, on))'}[k]
    a = lambda vs: ', '.join(val[v] for v, _ in vs)
    fl = [v for v in qv if v[0] != 'qt']; turn = {v: 'False{}' if v[0] == 'w' else ('W.lo' if v[0] == 'e' else 'W.hi') + f'({val["r" + v[1:]]})' for v, _ in fl}
    val.update(turn); body = inside(d['text']); tiles = split(inside(body[0])[2][1:-1]); slots = []
    for t in tiles:
        b, x, y, r, i, to, l = inside(t); slots.append(f'Y.Slot{{{b}, {x}, {y}, {"None{}" if re.fullmatch(r"i[0-9]+", i) else "Some{" + i + "}"}, {"None{}" if re.fullmatch(r"t[0-9]+", to) else to}}}')
    o = f'def {nm}_plan() -> +List<Y.Slot>:\n  [' + ', '.join(slots) + f']\n\ndef {nm}_ins() -> +List<P.Inlet>:\n  {body[1]}\n\ndef {nm}_outs() -> +List<P.Outlet>:\n  {body[2]}\n\n'
    al = f'{nm}_plan(), {nm}_ins(), {nm}_outs()'; D = f'R.{nm}({a(dv)})'; lit = f'R.{nm}_lit({a(lv)})'; pl = f'R.{nm}_plant({a(live_used)})'; st = f'R.{nm}_start({a(fl)})'
    rest = [v for v in fl if v[0] not in dict(asked)]
    if src:
        sl = [v for v in src['qv'] if v[0] != 'qt']; val.update({v: 'False{}' if v[0] == 'e' else ('W.lo' if v[0] == 'n' else 'W.hi') + f'(Y.turn(Y.drop({v[1:]}n, ts)))' for v, _ in sl}); rest = [v for v in sl if v[0] not in dict(asked)]
        x0 = f'B.Live{{{pl}, R.{nm}_start({a(sl)})}}'; pt = f'T.e_Plant({pl})'; st = f'T.e_State(R.{nm}_start({a(sl)}))'
        o += f'def {nm}_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> W.Soaks(K.fresh(Y.copy({al}, w, h, ts), Y.lit({nm}_plan(), on), Y.luck())):\n'
        o += f'  +l = {{{LUCK} : B.Luck}}\n  +s = {{B.site(Y.copy({al}, w, h, ts)) : B.Site}}\n  +on2 = {{Y.lit({nm}_plan(), on) : +List<Bool>}}\n'
        o += f'  %Equal.sym(B.Plant, K.wired(s, on2, l), {pt}, {{==}}) : W.Soaks(B.Live{{_, B.start(s, l, False{{}})}})\n'
        o += f'  %Equal.sym(B.State, B.start(s, l, False{{}}), {st}, Equal.trans(B.State, B.start(s, l, False{{}}), W.begin(s, W.site_bits(s), l), {st}, W.begin_is(s, l), {{==}})) : W.Soaks(B.Live{{{pt}, _}})\n'
        o += f'  U.soaks_turned({x0}, {{==}}, R.{nm}_runs({", ".join(x for x in [a(live_used), a(rest), a(asked)] if x)}))\n\n'
    else:
        o += f'def {nm}_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> W.Soaks(K.fresh(Y.copy({al}, w, h, ts), Y.lit({nm}_plan(), on), Y.luck())):\n'
        o += f'  +d = {{{D} : B.Design}}\n  +l = {{{LUCK} : B.Luck}}\n  +s = {{B.site(d) : B.Site}}\n'
        o += f'  %Equal.sym(B.Plant, K.wired(s, {lit}, l), {pl}, R.{nm}_wired({a(dv + lv)})) : W.Soaks(B.Live{{_, B.start(s, l, False{{}})}})\n'
        o += f'  %Equal.sym(B.State, B.start(s, l, False{{}}), {st}, Equal.trans(B.State, B.start(s, l, False{{}}), W.begin(s, W.site_bits(s), l), {st}, W.begin_is(s, l), R.{nm}_begins({a(dv)}))) : W.Soaks(B.Live{{{pl}, _}})\n'
        o += f'  R.{nm}_runs({", ".join(x for x in [a(live_used), a(rest), a(asked)] if x)})\n\n'
    o += f'def {nm}_calm(+w: Nat, +h: Nat, +ts: +List<B.Tile>) -> M.Yes(S.calm(Y.copy({al}, w, h, ts))):\n  {{==}}\n\n'
    o += f'def {nm}_full(+ts: +List<B.Tile>, +vs: +List<P.Inlet>) -> {{L.refit(Y.own({nm}_ins(), vs), Last.tops(Y.own({nm}_ins(), vs), Y.clean({nm}_plan(), ts))) == {nm}_ins() : +List<P.Inlet>}}:\n  {{==}}\n\n'
    o += f'def {nm}_can() -> M.Yes(V.can({nm}_plan())):\n  {{==}}\n\n'
    return o

if __name__ == '__main__':
    f = int(sys.argv[1]); name = sys.argv[2]; ls = open(f'{here}/designs.txt').read().splitlines(); rows = [[l.rstrip('\n').split(';') for l in open(f'{here}/plan{k}.txt')] for k in range(4)]; plan = rows[f]
    src = open(f'model/{name}.bend').read(); o = HEAD2.replace('{0}', name) + (TURN if f > 1 else '') + f'\n# The designs of {name} as plans, with what LastPlanned.planned_fails asks of them{", in frame %d" % f if f > 1 else ""}. Written by explore/last/built/plans.py.\n\n'
    for i in map(int, sys.argv[4:]):
        d = shape(i, f, ls, plan); g = 3 - f if f > 1 else f; e = shape(i, g, ls, rows[g]) if f > 1 else None; used = [(v, '') for v in re.findall(r'\+(\w+): ', re.search(rf'def d{i}_parts\((.*?)\) -> ', src)[1])]
        o += f'# {ls[i]}\n' + plan_laws(d, used, asked_of(e or d, rows[g][i]), e)
    open(sys.argv[3], 'w').write(o)
