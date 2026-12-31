#!/usr/bin/env python3
"""Brings the runs of a file by runs_gen.py into the form of LastBuiltBy: a plan for each tile order, and which plan for which start bits.

usage: built_by.py GROUP OUT     (reads model/LastRunsGROUP.bend)
"""
import itertools, os, re, subprocess, sys
BIT = {'0': 'False{}', '1': 'True{}'}
def split(s):
    out, d, cur = [], 0, ''
    for c in s:
        if c in '([{': d += 1
        if c in ')]}': d -= 1
        if c == ',' and d == 0: out.append(cur.strip()); cur = ''
        else: cur += c
    return out + ([cur.strip()] if cur.strip() else [])
HEAD = ''.join(f'import {x}\n' for x in ['Base'] + [f'./{a}.bend as {b}' for a, b in [('Blocks', 'B'), ('Game', 'Game'), ('LastBuiltBy', 'BB'), ('LastCanon', 'Canon'), ('LastEnds', 'Ends'), ('LastOpen', 'Open'), ('LastPlan', 'W'), ('LastPlanned', 'V'), ('LastMixed', 'O'), ('LastPowered', 'H'), ('LastLamps', 'J'), ('Handover', 'HO'), ('Last', 'Last'), ('LastAnyBuild', 'AB'), ('LastBuiltTo', 'BT'), ('LastRuns%s', 'R'), ('LastTurns', 'Q'), ('LastWet', 'X'), ('Machine', 'M'), ('Ports', 'P'), ('Rate', 'Rate')]])

MARKS = """import Base
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Handover.bend as H
import ./LastCanon.bend as K
import ./LastFar.bend as F
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as Rate

def bt(b: Bool) -> String:
  match b:
    case True{}:
      "1"
    case False{}:
      "0"

def kd(k: H.Kinds) -> String:
  match k:
    case H.Kinds{a, b, c, d}:
      String.append(bt(a), String.append(bt(b), String.append(bt(c), bt(d))))

def mks(ms: +List<H.Mark>) -> String:
  match ms:
    case Nil{}:
      "|"
    case Con{H.Mark{a, b, c, d}, r}:
      String.append(kd(a), String.append(",", String.append(kd(b), String.append(",", String.append(kd(c), String.append(",", String.append(kd(d), String.append(";", mks(r)))))))))

"""
def marks(g, prints):
    """For each plan and each choice of the links without power what can come to each block (last's explore/last/built/marks.py): Handover.marks, compiled."""
    o = MARKS; keys = list(prints)
    for i, key in enumerate(keys):
        sl, ins, outs, _ = prints[key]; lk = [j for j, s in enumerate(sl) if s[4] != 'None{}']; out = []
        d = 'B.Design{B.Layout{11n, 11n, [' + ', '.join('B.Tile{%s, %s, %s, Game.East{}, %s, %s, Nil{}}' % (b, x, y, st[5:-1] if st.startswith('Some{') else 'None{}', to) for b, x, y, st, to in sl) + ']}, [' + ', '.join(ins) + '], ' + outs + ', Nil{}}'
        for c in itertools.product((1, 0), repeat=len(lk)):
            if all(c): continue
            on = '[' + ', '.join('False{}' if j in lk and not c[lk.index(j)] else 'True{}' for j in range(len(sl))) + ']'
            out.append(f'mks(H.marks(F.e_Live(K.fresh({d}, {on}, B.Luck{{Nil{{}}, Nil{{}}}}))))')
        o += f'def p{i}() -> String:\n  ' + ''.join(f'String.append({x}, ' for x in out) + '"/"' + ')' * len(out) + '\n\n'
    o += 'def main() -> String:\n  ' + ''.join(f'String.append(p{i}(), ' for i in range(len(keys))) + '""' + ')' * len(keys) + '\n'
    t = f'model/zz_marks{g}.bend'; open(t, 'w').write(o); p = subprocess.run([os.environ.get('BEND', 'bend'), t], capture_output=True, text=True); os.remove(t)
    r = p.stdout.strip().strip('"').split('/'); assert len(r) == len(keys) + 1, (p.stdout[:300], p.stderr[:900]); kinds = lambda c: 'HO.Kinds{' + ', '.join(BIT[x] for x in c) + '}'; res = {}
    for key, line in zip(keys, r):
        full = ['H.Leaf{Nil{}}'] + ['H.Leaf{[' + ', '.join('HO.Mark{' + ', '.join(kinds(c) for c in m.split(',')) + '}' for m in x.strip().strip(';').split(';')) + ']}' for x in line.strip().strip('|').split('|') if x.strip()]; assert len(full) in (1, 2, 4), len(full)
        while len(full) > 1: full = [f'H.Fork{{{full[k]}, {full[k + 1]}}}' for k in range(0, len(full), 2)]
        res[key] = full[0]
    return res

def group(g, dims=True):
    src = open(f'model/LastRuns{g}.bend').read(); prints = {}; runs = {}
    for m in re.finditer(r'(?m)^def (f\d)(k\d+)([a-z])_print\(.*\n  B\.Design\{(.*)\}$', src):
        lay, ins, outs, grid = split(m[4]); tiles = split(split(lay[len('B.Layout{'):-1])[2][1:-1]); slots = []
        for t in tiles:
            f = split(t[t.index('(') + 1:-1])
            if t.startswith('Open.tile'): slots.append((f[0], f[1], f[2], 'None{}', 'None{}'))
            elif t.startswith('Open.phase'): slots.append(('B.Phase{}', f[0], f[1], 'None{}', f[2]))
            elif t.startswith('Open.picks'): slots.append((f[0], f[1], f[2], 'Some{' + f[3] + '}', 'None{}'))
            else: raise SystemExit('tile ' + t)
        prints[m[1], m[2], m[3]] = (slots, split(ins[1:-1]), outs, grid)
    for m in re.finditer(r'(?m)^law (f\d)(k\d+)([a-z])_(\d+)_sure:\n((?:  .*\n)*)', src):
        hy = [(int(j), b == 'True') for j, b in re.findall(r'for \+h(\d+): .* == (True|False)\{\}', m[5])]; k = re.search(r'~B\.step, (.*?), Canon\.fresh', m[5])[1]
        on = re.search(r'\), (\w+)_on\(o\), B\.Luck', m[5])[1]
        runs.setdefault((m[1], m[2]), []).append((m[3], m[4], hy, k, on))
    mk = marks(g, prints) if dims else {}
    o = HEAD % g + f'\n# The runs of LastRuns{g} as LastBuiltBy.built_by takes them: for each print a plan for each tile order, and the order for each choice of the turn bits\n# with which its gates and sorters start. Written by explore/rest/orders/built_by.py.\n'
    for (f, k), rs in runs.items():
        nm = f + k; turn = f in ('f2', 'f3'); letters = sorted({r[0] for r in rs}); base = prints[f, k, letters[0]]
        o += f'\n# ==== {nm} ====\n'
        for a in letters:
            sl = prints[f, k, a][0]
            o += f'\ndef {nm}{a}_plan() -> +List<W.Slot>:\n  [' + ', '.join('W.Slot{%s, %s, %s, %s, %s}' % s for s in sl) + ']\n'
        a0, b0 = base[1]
        o += f'\ndef {nm}_a() -> P.Inlet:\n  {a0}\n\ndef {nm}_b() -> P.Inlet:\n  {b0}\n'
        o += f'\ndef {nm}_outs() -> +List<P.Outlet>:\n  {base[2]}\n\ndef {nm}_two() -> +List<P.Inlet>:\n  O.two({nm}_a(), {nm}_b())\n'
        for a in letters if dims else []:
            sl = prints[f, k, a][0]; n = len(sl); q = nm + a; ends = [j for j, s in enumerate(sl) if s[0] in ('B.Phase{}', 'B.Bridge{}') and s[4] == 'None{}']
            claim = lambda on: f'M.Yes(H.each(J.links({q}_plan()), {q}_marks(), Nil{{}}, {q}_plan(), W.copy({q}_plan(), {nm}_two(), {nm}_outs(), w, h, ts), {on}))'
            o += f'\ndef {q}_marks() -> H.Marks:\n  {mk[f, k, a]}\n\ndef {q}_dim(+w: Nat, +h: Nat, +ts: +List<B.Tile>, ' + ', '.join(('' if j in ends else '+') + f'o{j}: Bool' for j in range(n)) + f', +r: +List<Bool>) -> {claim(" <> ".join(f"o{j}" for j in range(n)) + " <> r")}:\n'
            o += '  match ' + ' '.join(f'o{j}' for j in ends) + ':\n' + ''.join('    case ' + ' '.join(BIT[x] for x in c) + ':\n      {==}\n' for c in itertools.product('10', repeat=len(ends))) if ends else '  {==}\n'
            o += f'\ndef {q}_dims() -> BB.Dims({q}_plan(), {nm}_two(), {nm}_outs()):\n  ({q}_marks(), +w => +h => +ts => +on => {q}_dim(w, h, ts, ' + ', '.join(f'W.on_of(W.on_drop({j}n, on))' for j in range(n)) + f', W.on_drop({n}n, on)))\n'
        shown = {}
        for a, bits, hy, ticks, on in rs:
            sl = prints[f, k, a][0]; n = len(sl); at = tuple((sl[j][1], sl[j][2]) for j, _ in hy)
            ks = [(x, y, b) for (x, y), (_, b) in zip(at, hy)]; shown[tuple(sorted(ks))] = (a, bits, hy, ticks, on)
        cs = sorted({(x, y) for key in shown for x, y, _ in key}); assert len(shown) == 2 ** len(cs) and all(len(key) == len(cs) for key in shown), (nm, len(shown), cs)
        def tree(i, known):
            if i == len(cs):
                ks = '[' + ', '.join('Q.Bit{Game.Link{%s, %s}, %s{}}' % (x, y, b) for x, y, b in reversed(known)) + ']'
                return f'BB.OrderAs{{{nm}{shown[tuple(sorted(known))][0]}_plan()}}', leaf(ks, known)
            x, y = cs[i]; l, r = tree(i + 1, known + [(x, y, False)]), tree(i + 1, known + [(x, y, True)])
            return f'BB.OrderBy{{Game.Link{{{x}, {y}}}, {l[0]}, {r[0]}}}', f'({l[1]}, {r[1]})'
        parts = []
        def leaf(ks, known):
            a, bits, hy, ticks, on = shown[tuple(sorted(known))]; n = len(prints[f, k, a][0]); q = f'{nm}{a}_{bits}'; al = f'{nm}{a}_plan()'
            es = ', '.join(f'Open.Rest{{W.turn(W.drop({j}n, ts)), W.store(W.drop({j}n, ts)), None{{}}, Nil{{}}}}' for j in range(n))
            sl = prints[f, k, a][0]; needs = [s[0] == 'B.Smelter{}' or s[4] != 'None{}' for s in sl]
            os = '[' + ', '.join('True{}' if j < n and needs[j] else f'W.on_of(W.on_drop({j}n, on))' for j in range(18)) + ']'
            H = 'OpenT' if turn else 'Open'; order = [(sl[j][1], sl[j][2]) for j, _ in hy]
            # turns(plan, ks, f, ts) computes to the tests of the gates in the order of the plan, each inside the tests of the list ks
            pos = {j: (i, len(known) - 1 - known.index((sl[j][1], sl[j][2], b))) for i, (j, b) in enumerate(hy)}
            t = f'def {q}_go(+w: Nat, +h: Nat, +ts: +List<B.Tile>, +on: +List<Bool>, +b: M.Yes(Q.turns({al}, {ks}, {turn}{{}}, ts))) -> X.Faults(Canon.fresh(W.copy({al}, {nm}_two(), {nm}_outs(), w, h, ts), W.lit({al}, on), W.luck())):\n'
            t += f'  +l = {{B.Luck{{Nil{{}}, Nil{{}}}} : B.Luck}}\n  +x = {{Canon.fresh(R.{nm}{a}_print(w, h, {es}), R.{on}_on({os}), l) : B.Live}}\n'
            t += f'  +y = {{Canon.fresh(W.copy({al}, {nm}_two(), {nm}_outs(), w, h, ts), W.lit({al}, on), W.luck()) : B.Live}}\n'
            t += f'  ({ticks}, Ends.ends_same({ticks}, y, x, {{==}}, R.{q}_sure(w, h, {es}, {os}, ' + ', '.join(f'Q.asked({al}, {j}n, {ks}, {pos[j][1]}n, {turn}{{}}, ts, {{==}}, b)' for j, _ in hy) + ')))\n'
            parts.append(t)
            d = f'({nm}{a}_dims(), ' if dims else '('
            return f'({q}_go, (w => h => ts => {{==}}, (ts => vs => {{==}}, {d}({{==}}, ({{==}}, {{==}}))))))'
        tr, pf = tree(0, [])
        o += '\n' + '\n'.join(parts) + f'\ndef {nm}_tree() -> BB.Tree:\n  {tr}\n\ndef {nm}_shown() -> BB.Shown({nm}_tree(), Nil{{}}, {turn}{{}}, {nm}{letters[0]}_plan(), {nm}_two(), {nm}_outs()):\n  {pf}\n'
        o += f'''
def {nm}_never(+q: Rate.Request, +n: Nat, +w: Nat, +h: Nat, +ts: +List<B.Tile>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +lx: Nat, +ly: Nat, +gr: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +four: Last.Needs_four(q, n),
    +bl: BT.Blocks({nm}{letters[0]}_plan(), ts, lx, ly, e, eto), +i: M.Yes(O.either({nm}_a(), {nm}_b(), ins, lx, ly)), +o: BT.Outs({nm}_outs(), os, lx, ly), x: AB.Built(q, B.Design{{B.Layout{{w, h, ts}}, ins, os, gr}}, n)) -> Empty:
  BB.built_by(q, n, {nm}_tree(), {nm}{letters[0]}_plan(), {turn}{{}}, {nm}_a(), {nm}_b(), {nm}_outs(), w, h, ts, ins, os, lx, ly, gr, e, eto, four, {nm}_shown(), bl, i, o, x)
'''
    return o
if __name__ == '__main__': open(sys.argv[2], 'w').write(group(sys.argv[1]))
