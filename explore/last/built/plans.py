#!/usr/bin/env python3
"""Writes a Bend file that brings the runs of a file by runs.py into the form of LastPlan and LastPlanned: each design as a plan, and what LastPlanned.planned_fails asks of it.

usage: plans.py FRAME NAME OUT LINE...   (NAME: the file of runs.py with the same lines, of FRAME, or of 3 - FRAME for the frames 2 and 3: a quarter turn
takes frame 0 to frame 3 and 1 to 2, with the same tile order, so LastTurned makes those of the runs of 0 and 1)
"""
import itertools, re, sys
from runs import *
HEAD2 = HEAD.replace('import ./LastFast.bend as F\n', '').replace('import ./Cycle.bend as C\n', '') + 'import ./Last.bend as Last\nimport ./Handover.bend as H\nimport ./LastAnyBuild.bend as X\nimport ./LastBuiltTo.bend as BT\nimport ./LastLamps.bend as J\nimport ./LastMixed.bend as O\nimport ./LastPowered.bend as Q\nimport ./LastPlan.bend as Y\nimport ./LastPlanned.bend as V\nimport ./LastSet.bend as S\nimport ./Law.bend as L\nimport ./{0}.bend as R\n'
TURN = 'import ./LastTurn.bend as T\nimport ./LastTurned.bend as U\n'

BIT = {'0': 'False{}', '1': 'True{}'}
def marks_of(line):
    kinds = lambda c: 'H.Kinds{' + ', '.join(BIT[x] for x in c) + '}'
    leaves = ['Q.Leaf{[' + ', '.join('H.Mark{' + ', '.join(kinds(c) for c in r.split(',')) + '}' for r in x.strip(';').split(';')) + ']}' for x in line.split('|')] if line else []
    full = ['Q.Leaf{Nil{}}'] + leaves; assert len(full) in (1, 2, 4), len(full)
    while len(full) > 1: full = [f'Q.Fork{{{full[k]}, {full[k+1]}}}' for k in range(0, len(full), 2)]
    return full[0]

def plan_laws(d, live_used, asked, marks, src=None):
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
    n = len(order); al2 = f'{nm}_plan(), {nm}_ins(), {nm}_outs()'; ends = [j for j, t in enumerate(tiles) if inside(t)[0] in ('B.Phase{}', 'B.Bridge{}') and not inside(t)[5].startswith('Some')]
    claim = lambda on: f'M.Yes(Q.each(J.links({nm}_plan()), {nm}_marks(), Nil{{}}, {nm}_plan(), Y.copy({al2}, w, h, ts), {on}))'
    o += f'def {nm}_marks() -> Q.Marks:\n  {marks_of(marks)}\n\n'
    o += f'def {nm}_dim(+w: Nat, +h: Nat, +ts: +List<B.Tile>, ' + ', '.join(('' if j in ends else '+') + f'o{j}: Bool' for j in range(n)) + f', +r: +List<Bool>) -> {claim(" <> ".join(f"o{j}" for j in range(n)) + " <> r")}:\n'
    if ends: o += '  match ' + ' '.join(f'o{j}' for j in ends) + ':\n' + ''.join('    case ' + ' '.join(BIT[x] for x in c) + ':\n      {==}\n' for c in itertools.product('10', repeat=len(ends))) + '\n'
    else: o += '  {==}\n\n'
    o += f'def {nm}_dims(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>) -> {claim(f"J.opened({nm}_plan(), on)")}:\n  {nm}_dim(w, h, ts, ' + ', '.join(f'Y.on_of(Y.on_drop({j}n, on))' for j in range(n)) + f', Y.on_drop({n}n, on))\n\n'
    ins = split(body[1][1:-1]); assert len(ins) == 2, ins
    o += f'''def {nm}_never(+q: Rate.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: BT.Blocks({nm}_plan(), ts, lx, ly, e, eto), +i: M.Yes(O.either({nm}_a(), {nm}_b(), ins, lx, ly)), +o: BT.Outs({nm}_outs(), os, lx, ly), x: X.Built(q, B.Design{{B.Layout{{w, h, ts}}, ins, os, gr}}, n)) -> Empty:
  BT.built_fails(q, n, {nm}_plan(), {nm}_a(), {nm}_b(), {nm}_outs(), w, h, ts, ins, os, lx, ly, gr, e, eto, four, {nm}_go, {nm}_calm, {nm}_full, {{==}}, bl, i, o, {nm}_marks(), {nm}_dims, {{==}}, x)

'''
    o = o.replace(f'def {nm}_ins() -> +List<P.Inlet>:\n  {body[1]}\n', f'def {nm}_a() -> P.Inlet:\n  {ins[0].strip()}\n\ndef {nm}_b() -> P.Inlet:\n  {ins[1].strip()}\n\ndef {nm}_ins() -> +List<P.Inlet>:\n  O.two({nm}_a(), {nm}_b())\n')
    return o

if __name__ == '__main__':
    f = int(sys.argv[1]); name = sys.argv[2]; ls = open(f'{here}/designs.txt').read().splitlines(); mk = open(f'{here}/marks{f}.txt').read().split('\n'); rows = [[l.rstrip('\n').split(';') for l in open(f'{here}/plan{k}.txt')] for k in range(4)]; plan = rows[f]
    src = open(f'model/{name}.bend').read(); o = HEAD2.replace('{0}', name) + (TURN + f'import ./{name.replace("Two", "End")}.bend as E\n' if f > 1 else '') + f'\n# The designs of {name} as plans, with what LastPlanned.planned_fails asks of them{", in frame %d" % f if f > 1 else ""}. Written by explore/last/built/plans.py.\n\n'
    for i in map(int, sys.argv[4:]):
        d = shape(i, f, ls, plan); g = 3 - f if f > 1 else f; e = shape(i, g, ls, rows[g]) if f > 1 else None; used = [(v, '') for v in re.findall(r'\+(\w+): ', re.search(rf'def d{i}_parts\((.*?)\) -> ', src)[1])]
        o += f'# {ls[i]}\n' + plan_laws(d, used, asked_of(e or d, rows[g][i]), mk[i], e)
    open(sys.argv[3], 'w').write(o)
