"""The two halves of plastanium with its own oil: the proofs of one plastanium compressor
(explore/plast/proof) and of one spore press (explore/fluids/proof), each once more beside
any state of the other half.

  python3 explore/plastoil/join/join.py [NAME...]     writes model/PlastOil*.bend
"""
import os
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(HERE + '/../../..')
PLAST, FLUID = ROOT + '/explore/plast/proof/', ROOT + '/explore/fluids/proof/'
FRAME_A = '+zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, +qz: Q0.St, +cz0: Nat, +cz1: Nat, '
FRAME_B = '+tc: M.Timing, +oc: Fo.Three, +fc: Maybe<&2, Nat>, +ac: Bool, +xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, '


FA = '+qz: Q0.St, +cz0: Nat, +cz1: Nat, '
FB = '+xc: P0.St, +hc0: Nat, +hc1: Nat, +hc2: Nat, '


def framed(s, f, *fns):
    """These functions take the other half's state too."""
    for fn in fns:
        s = re.sub(rf'(def )?(?<![\w.]){fn}\(', lambda m: f'def {fn}({f}' if m[1] else f'{fn}({names(f)}', s)
    return s


def names(f):
    return ', '.join(re.findall(r'\+(\w+): ', f)) + ', '


def expand(text, pre):
    with tempfile.NamedTemporaryFile('w', suffix='.src', delete=False) as f:
        f.write(text)
    try:
        return subprocess.run([sys.executable, pre, f.name], check=True, capture_output=True, text=True).stdout
    finally:
        os.unlink(f.name)


def imports(s, extra, drop):
    """New imports, one of each name, in order."""
    got = dict(re.findall(r'^import \./(\w+)\.bend as (\w+)$', s, re.M))
    for d in drop:
        got.pop(d, None)
    got.update(extra)
    body = re.sub(r'^import .*\n', '', s, flags=re.M)
    return 'import Base\n' + ''.join(f'import ./{m}.bend as {n}\n' for m, n in sorted(got.items()) if re.search(rf'(?<![\w.]){n}\.', body)) + body


def metal(name, note, cut=None, patch=()):
    """A file about the compressor."""
    s = open(PLAST + name + '.src').read()
    if cut:
        s = s[:s.index(cut)]
    s = re.sub(r'^(#= Env\w* = )(\+t: )', lambda m: m[1] + FRAME_A + m[2], s, flags=re.M)
    s = re.sub(r'^(#= env\w* = )(t, )', lambda m: m[1] + names(FRAME_A) + m[2], s, flags=re.M)
    s = re.sub(r'^(#= Drained = .*)$', r'\1', s, flags=re.M)
    s = expand(s, PLAST + 'pre.py')
    s = s.replace('P.parts(t, o, s, f3, al)', 'K.parts(t, zz, o, wz, s, f3, al, fz, az)')
    s = s.replace('P.cells(', 'K.cells(zz, qz, ').replace('P.sides(', 'K.sides(').replace('P.press(', 'K.press(')
    s = s.replace('P.work(', 'P.work(zz, qz, ').replace('P.Good(', 'P.Good(qz, cz0, cz1, ')
    s = re.sub(r'(?<![\w.])P\.(?!(work|Good|Fine)\b)', 'P0.', s)
    s = framed(s, FA, 'Aside', 'side_few', 'most_five')
    s = s.replace('U.Five(', 'V.Five(qz, cz0, cz1, ').replace('U.small', 'V.small')
    s = re.sub(r'U\.five_(\w+)\(', lambda m: 'V.five_' + {'had4': 'had6', 'had5': 'had8', 'slept4': 'slept6'}.get(m[1], m[1]) + '(qz, cz0, cz1, ', s)
    s = re.sub(r'(K\.press\(\), \[[^\[\]]*?), (0n|1n)\]', r'\1, \2, 0n, 0n]', s)
    s = s.replace('Game.North{}', 'Game.South{}')
    s = re.sub(r'(Game\.South\{\}), 4n, ', r'\1, 6n, ', s)
    s = s.replace('B.supply(4n)', 'B.supply(6n)')
    s = re.sub(r'(tk), 4n,', r'\1, 6n,', s)
    s = re.sub(r'(tk), 5n,', r'\1, 8n,', s)
    s = re.sub(r'(new\}), 4n,', r'\1, 6n,', s)
    s = s.replace('4n <>', '6n <>').replace('5n <>', '8n <>').replace('Some{5n}', 'Some{8n}')
    for a, b in patch:
        assert a in s, (name, a)
        s = s.replace(a, b)
    s = re.sub(r'^((# .*\n)*#?\n?)*(?=def |law |#)', '', s, count=0) if False else s
    s = head(s, note, f'explore/plast/proof/{name}.src')
    return imports(s, {'PlastOilMetal': 'P', 'PlastOilCells': 'K', 'PlastOilClock': 'Z', 'PlastOilTurns': 'V', 'PlastOne': 'P0', 'FluidOne': 'Q0', 'FourRuns': 'Fo', 'Blocks': 'B', 'PlastTurns': 'U',
                       'PlastOilMetalCraft': 'Cr', 'PlastOilMetalIn': 'Bi', 'PlastOilMetalOut': 'Ou', 'PlastOilMetalFeed': 'Fd'},
                   ['PlastCraft', 'PlastIn', 'PlastOut', 'PlastFeed'])


def pods(name, note, cut=None, patch=()):
    """A file about the press."""
    s = open(FLUID + name + '.src').read()
    if cut:
        s = s[:s.index(cut)]
    s = re.sub(r'^(#= Env\w* = )(\+z: )', lambda m: m[1] + FRAME_B + m[2], s, flags=re.M)
    s = re.sub(r'^(#= (?:env\w*|hot) = )(z, )', lambda m: m[1] + names(FRAME_B) + m[2], s, flags=re.M)
    s = expand(s, FLUID + 'pre.py')
    s = s.replace('P.parts(z, ws, s, f3, al)', 'K.parts(tc, z, oc, ws, s, fc, ac, f3, al)')
    s = s.replace('P.cells(', 'K.cellz(xc, ').replace('P.maker(', 'K.maker(').replace('P.belt1(', 'K.pods(')
    s = s.replace('P.work(', 'P.work(xc, ').replace('P.Good(', 'P.Good(xc, hc0, hc1, hc2, ')
    s = re.sub(r'(?<![\w.])P\.(?!(work|Good|Fine|Owes|owes|seen|seen_as|Did)\b)', 'Q0.', s)
    s = framed(s, FB, 'Aside', 'side_few', 'few_f0')
    s = s.replace('U.Three(', 'V.Three(xc, hc0, hc1, hc2, ')
    s = re.sub(r'U\.three_(\w+)\(', r'V.three_\1(xc, hc0, hc1, hc2, ', s).replace('U.turn_most(', 'V.turn_most(')
    s = re.sub(r'\[([^\[\],]+), 0n\]', r'[0n, 0n, \1, 0n]', s)
    s = s.replace('0n, False{}, False{}}', 'K.sold_of(xc), False{}, False{}}')
    s = s.replace('Game.East{}', 'Game.South{}').replace('18790482', 's')
    for a, b in (('B.Lane{1n, Some{0n}, Game.South{}}, 0n,', 'B.Lane{5n, Some{4n}, Game.South{}}, 2n,'), ('B.Lane{1n, Some{0n}, Game.South{}}', 'B.Lane{5n, Some{4n}, Game.South{}}'), ('G.Track{s, False{}, Game.South{}, Some{0n}', 'G.Track{s, False{}, Game.South{}, Some{4n}'),
                 ('Some{1n}, Game.South{}, 3n, 1n, 0n,', 'Some{5n}, Game.South{}, 7n, 1n, 2n,'), ('Some{1n}, Game.South{}, B.supply(3n), 0n,', 'Some{5n}, Game.South{}, B.supply(7n), 2n,'),
                 ('60n), Some{1n}, G.Work', '60n), Some{5n}, G.Work'), ('}, 0n, 0, low)', '}, 2n, 0, low)'), ('), 0n, 0, low)', '), 2n, 0, low)'),
                 ('turn_most(0n,', 'turn_most(4n,'), ('G.settle(1n,', 'G.settle(5n,'), ('G.settle(0n,', 'G.settle(4n,'), ('w}, 0n, ', 'w}, 4n, '), ('True{}}, 0n, ', 'True{}}, 4n, '), ('w}, 1n, ', 'w}, 5n, '), ('w}, 3n, ', 'w}, 7n, '),
                 ('new}, 1n, ', 'new}, 5n, '), ('new}, 3n, ', 'new}, 7n, '), ('1n <>', '5n <>'), ('0n <>', '4n <>'), ('3n <>', '7n <>'),
                 ('60n), 1n, todo)', '60n), 5n, todo)'), ('todo), 1n)', 'todo), 5n)'), ('G.move1(0n,', 'G.move1(2n,'), ('G.move2(0n,', 'G.move2(2n,'), ('G.move3(0n,', 'G.move3(2n,')):
        s = s.replace(a, b)
    s = re.sub(r'(G\.load_|G\.)(One|Two|Three)\{([^{}]*)\}', lambda m: f'{m[1]}{m[2]}{{{m[3].replace("0n", "2n")}}}', s)
    s = re.sub(r'(?<!\[0n), 0n, (x|y|b)(?=, )', r', 2n, \1', s)
    for a, b in patch:
        assert a in s, (name, a)
        s = s.replace(a, b)
    s = head(s, note, f'explore/fluids/proof/{name}.src')
    return imports(s, {'PlastOilPods': 'P', 'PlastOilCells': 'K', 'PlastOilClock': 'C', 'PlastOilTurns': 'V', 'PlastOne': 'P0', 'FluidOne': 'Q0', 'FourRuns': 'Fo', 'Blocks': 'B', 'PlastTurns': 'U',
                       'PlastOilPodsCraft': 'Cr', 'PlastOilPodsIn': 'Bi'},
                   ['FluidClock', 'FluidTurns', 'FluidCraft', 'FluidIn', 'FluidFeed'])


def head(s, note, where):
    """Another opening comment: the first one after the imports."""
    i = s.index('\n\n') + 2
    j = i
    while s[j] in '#\n' and not s.startswith('# ----', j):
        j = s.index('\n', j) + 1
    note = '# ' + note.strip().replace('\n', '\n# ')
    return s[:i] + f'{note}\n# Written by explore/plastoil/join/join.py from {where}.\n\n' + s[j:]


def plain(name):
    return expand(open(f'{HERE}/{name}.src').read(), FLUID + 'pre.py')


def goes(s):
    """Where the plastanium goes also turns on the press's state."""
    return s


# The order of the compressor's neighbours decides, and the press refuses plastanium.
ST = 'Q0.St{za, zp, zt, zr, zl, zn1, zn3}'
CRAFT = [('def goes_out(', 'def goes_out(+zz: Z.Brew, +wz: +List<B.Way>, +fz: Maybe<&2, Nat>, +az: Bool, qz: Q0.St, ')]


def craft():
    s = metal('craft', 'The plastanium compressor\'s turn, beside the spore press.', patch=CRAFT)
    i = s.index('def goes_out(')
    j = s.index('# ---- Small sums')
    t = s[i:j].replace('match o turn r:', 'match qz o turn r:')
    t = re.sub(r'^    case (.*):$', rf'    case {ST} \1:', t, flags=re.M)
    s = s[:i] + t + s[j:]
    return re.sub(r'(?<!def )goes_out\(', 'goes_out(zz, wz, fz, az, qz, ', s)


FILES = {
    'Cells': lambda: plain('cells'), 'Metal': lambda: plain('metal'), 'Pods': lambda: plain('pods'),
    'MetalCraft': craft,
    'MetalIn': lambda: metal('in', 'The turn of the belt with titanium, beside the spore press.'),
    'MetalOut': lambda: metal('out', 'The turns of the belt out, of what takes the plastanium and of the belt outside\nwith titanium, beside the spore press.'),
    'MetalFeed': lambda: metal('feed', 'The feed with titanium, beside the spore press.'),
    'MetalTurns': lambda: metal('loop', 'The turns of the compressor and of its belt, from the state as a whole.', cut='# ---- All of them ----'),
    'PodsCraft': lambda: pods('craft', 'The spore press\'s turn, beside the compressor.', patch=[('- C.full(z) : U32)), C.full(z)))', '- C.full(z) : U32)), C.whole(z)))'), ('maker_ends(z, ws,', f'maker_ends({names(FRAME_B)}z, ws,')]),
    'PodsIn': lambda: pods('in', 'The turn of the belt with pods, beside the compressor.'),
    'PodsFeed': lambda: pods('feed', 'The feed with pods, beside the compressor.'),
    'PodsTurns': lambda: pods('loop', 'The turns of the press, of its belt and of the belt outside with pods, from the\nstate as a whole.', cut='# ---- All of them ----',
                               patch=[('(h0, more) = x\n  V.turn_most(4n, todo, done, 0n, f0, h0)', '(h0, (h1, (h2, (h6, (h8, (h4, more)))))) = x\n  V.turn_most(4n, todo, done, 0n, f0, h4)'), ('maker_turn(w, a, z,', f'maker_turn(w, a, {names(FRAME_B)}z,')]),
}
if __name__ == '__main__':
    for n in sys.argv[1:] or FILES:
        open(f'{ROOT}/model/PlastOil{n}.bend', 'w').write(FILES[n]())
