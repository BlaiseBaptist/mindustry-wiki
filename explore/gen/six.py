# 6-high pattern: columns of stacked smelter pairs (A rows 1-2, B rows 3-4),
# inlets on rows 0 and 5 facing in; after every two pairs a shared column:
# row 0 outlet (south), row 1 belt south, row 2 node, row 3 empty, row 4 belt north, row 5 outlet (north).
# Usage: python3 six.py k [fast]   (k even; belts in the shared column titanium if fast)
import sys
k = int(sys.argv[1]); fast = len(sys.argv) > 2
pairs = k // 2
cols = []
for p in range(pairs):
    cols.append('pair')
    if p % 2 == 0 and (p != pairs - 1 or pairs % 2 == 1):
        cols.append('gap')
rows = [''] * 6
for c in cols:
    if c == 'pair':
        r = ['vv', 'ss', 'Ss', 'ss', 'Ss', '^^']
    else:
        d, u = ('D', 'u') if fast else ('v', '^')
        r = [u, u, '.', 'N', d, d]
    for i in range(6):
        rows[i] += r[i]
print('\n'.join(rows))
