# Writes model/BlastChainOrder.bend: the counts of the update order of the 4x3 (after explore/blast/gen_order.py).
import re, os
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'gen_order.py')).read()
src = src.replace("B = (1, 2, 3); K = (0,) + B; END = 8; TOP = 7", "B = (3, 6, 7, 8, 9); K = (0, 1) + B; END = 15; TOP = 11")
src = src.replace("'1n' if i == 0 else f'v{i}'", "'1n' if i < 2 else f'v{i}'").replace('{"1n" if i == 0 else f"z{i}"}', '{"1n" if i < 2 else f"z{i}"}')
src = src.replace("+e0: {{1n == Nat.add(Tu.one({of(0)}, i), 1n) : Nat}}", "+e0: {{1n == Nat.add(Tu.one({of(0)}, i), 1n) : Nat}}, +e1: {{1n == Nat.add(Tu.one({of(1)}, i), 1n) : Nat}}")
i = src.index('# The mixer hands'); g = src[i:]
g = g.replace('Con{{0n, rest}}', 'Con{{1n, rest}}').replace('Con{{0n, done}}', 'Con{{1n, done}}').replace('+g0: {{u0 == 1n+w0 : Nat}}', '+g1: {{u1 == 1n+w1 : Nat}}').replace('+w0: Nat', '+w1: Nat')
g = g.replace('woke, 3n', 'woke, 9n').replace('w0, u1, u2, Nat.add(u3, M.ones(woke)), v1, v2, Nat.add(v3, M.ones(woke))', 'u0, w1, u3, u6, u7, u8, Nat.add(u9, M.ones(woke)), v3, v6, v7, v8, Nat.add(v9, M.ones(woke))')
g = g.replace('0n <> done', '1n <> done').replace('"w0" if i == 0', '"w1" if i == 1').replace('"g0" if i == 0', '"g1" if i == 1').replace('i != 3', 'i != 9').replace('rest, v3, u3,', 'rest, v9, u9,').replace(', 0n, done, rest', ', 1n, done, rest').replace('room_go(0n,', 'room_go(1n,').replace('woke, 9n, 0n, rest, o', 'woke, 9n, 1n, rest, o')
src = src[:i] + g
src = src.replace('4x2 of BlastOne.bend', '4x3 of BlastChainPlant.bend').replace('explore/blast/gen_order.py.', 'explore/blast/chain/gen_order.py.').replace('model/BlastOrder.bend', 'model/BlastChainOrder.bend').replace("{HERE}/../../model/", "{HERE}/../../../model/")
src = src.replace('# u0, u1, u2, u3: visits to come of the mixer, the spore belt, the pyratite belt and\n# the outlet belt. v1 to v3: the belts in the order.', '# u0, u1: visits to come of the mixers P and B, u3 to u9: of the belts for sand, coal, lead,\n# spore pods and the outlet belt. v3 to v9: the belts in the order.')
exec(src)
