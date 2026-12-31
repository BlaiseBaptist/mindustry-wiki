# Writes model/SurgeClock.bend and model/SurgeBeat.bend from PyraClock.bend and PyraBeat.bend of
# claude/bend2-pyratite 003f435c (argument: a folder with those two): 75 steps of 7158279 in a craft of 2^29.
import os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE + '/..')
import clock as c
G, W = 7158279, 1 << 29
low, lims = W - 1, []
for r in range(74):
    x = low - G + 200
    while not c.capped(x + G, low): x -= 1
    lims.append(x); low = x
top = c.rounded(W - 1 + G)
src = sys.argv[1]; out = f'{HERE}/../../../model/'
rows = ',\n    '.join(', '.join(map(str, lims[i:i + 8])) for i in range(0, len(lims), 8))
s = open(f'{src}/PyraClock.bend').read()
s = re.sub(r'(def lims\(\) -> \+List<U32>:\n  \[).*?\]', lambda m: m.group(1) + rows + ']', s, flags=re.S)
a = s.index('def big_round('); b = s.index('def any_round('); head = s[a:s.index('\n', a) + 1]
chain = ''
for pat, v, e in [('M.rounded.if(s, _)', 1 << 24, '16777216'), ('M.rounded.go(7n, s, 1, _)', 1 << 25, '33554432')] + [(f'M.rounded.go({7 - k}n, s, {2 ** k}, _)', 1 << (k + 25), f'({2 ** (k - 1)} * 67108864 : U32)') for k in range(1, 5)]:
    chain += f'  %Equal.sym(Bool, U32.is_lt(s, {v}), False{{}}, high_no(s, {v}, 1073741824, no, {{==}}, U32.is_lt(s, {v}), {{==}})) : Below({pat}, 1087163648)\n'
s = s[:a] + head + chain + '''  %Equal.sym(Bool, U32.is_lt(s, DOUBLE), True{}, T.lt_of(s, 1087163596, DOUBLE, le, {==})) : Below(M.rounded.go(2n, s, 32, _), 1087163648)
  near64(s, 1087163596, T.small(s, 1087163596, le, {==}), {==}, le, 1087163648, {==})

''' + s[b:]
n0 = s.index('def near64('); n1 = s.index('# s: the sum before')
s = s[:n0] + s[n0:n1].replace('64', '32').replace('7n', '6n').replace('near32', 'near64') + s[n1:]
s = s.replace('T.lt_of((p + 13421773 : U32), (x + 13421773 : U32), 1073741824, qy, sane3(x, s)), ok)', 'T.lt_of((p + 13421773 : U32), 1073741823, DOUBLE, T.lt_down((p + 13421773 : U32), 1073741824, T.lt_of((p + 13421773 : U32), (x + 13421773 : U32), 1073741824, qy, sane3(x, s))), {==}), ok)')
s = s.replace('T.lt_down(s, 1073741824, e), e, {==})', 'T.lt_down(s, 1073741824, e), T.lt_of(s, 1073741823, DOUBLE, T.lt_down(s, 1073741824, e), {==}), {==})')
def nums(t):
    m = {'13421773': G, '1073741824': W, '1073741823': W - 1, '1087163596': W - 1 + G, '1087163648': top, '13421824': top - W, 'DOUBLE': 1 << 30}
    t = re.sub(r'\b(13421773|1073741824|1073741823|1087163596|1087163648|13421824|DOUBLE)\b', lambda k: str(m[k.group(1)]), t)
    t = re.sub(r'\b79n\b', '74n', t); t = re.sub(r'\b79\b', '74', t); t = re.sub(r'\b80\b', '75', t)
    return t.replace('2^-30', '2^-29').replace('pyratite mixer', 'surge smelter').replace("the smelter's 40", "the silicon smelter's 40").replace("mixer's", "smelter's").replace('explore/pyratite/gen_clock.py', 'explore/surge/gen/gen_clock.py').replace('PyraClock', 'SurgeClock').replace("The mixer", "The smelter")
open(out + 'SurgeClock.bend', 'w').write(nums(s))
b = open(f'{src}/PyraBeat.bend').read()
b = re.sub(r'(def marks\(\) -> \+List<U32>:\n  \[).*?\]', lambda m: m.group(1) + ',\n   '.join(', '.join(map(str, range(74 - i, max(-1, 74 - i - 25), -1))) for i in range(0, 75, 25)) + ']', b, flags=re.S)
open(out + 'SurgeBeat.bend', 'w').write(nums(b))
