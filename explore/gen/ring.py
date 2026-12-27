# Writes a 128x128 "pinwheel ring" of edge bands as rows for `banks check`.
# Band (local u along the edge, v inward): v=0 inlets facing in (2 per smelter),
# v=1..2 smelters, v=3 a titanium line running to a gap column, which carries the
# silicon back out to an outlet at v=0; v=4 holds the power nodes.
# Usage: python3 ring.py [size] [group] > file
import sys
N = int(sys.argv[1]) if len(sys.argv) > 1 else 128
G = int(sys.argv[2]) if len(sys.argv) > 2 else 7   # smelters per gap
L = N - 5
grid = [['.'] * N for _ in range(N)]
CH = {'conv': '>^<v', 'ti': 'rulD'}

def band():
    """local tiles: (kind, u, v, dir) ; smelters as ('S', u, v)."""
    t = []
    u = 0
    while u + 3 <= L:
        n = min(G, (L - u - 1) // 2)
        for i in range(n):
            x = u + 2 * i
            t.append(('S', x, 1, 0))
            t.append(('conv', x, 0, 1)); t.append(('conv', x + 1, 0, 1))
            t.append(('ti', x, 3, 0)); t.append(('ti', x + 1, 3, 0))
        gx = u + 2 * n
        for v in range(4):
            t.append(('ti', gx, v, 3))
        u = gx + 1
    for x in range(2, L, 5):
        t.append(('N', x, 4, 0))
    return t

def place(rot):
    for kind, u, v, d in band():
        if rot == 0: x, y = u, v
        elif rot == 1: x, y = N - 1 - v, u
        elif rot == 2: x, y = N - 1 - u, N - 1 - v
        else: x, y = v, N - 1 - u
        if kind == 'S':
            # footprint corner (u..u+1, v..v+1) maps to a 2x2 whose lower left is:
            xs = {0: x, 1: x - 1, 2: x - 1, 3: x}[rot]
            ys = {0: y, 1: y, 2: y - 1, 3: y - 1}[rot]
            for dy in range(2):
                for dx in range(2):
                    grid[ys + dy][xs + dx] = 's'
            grid[ys][xs] = 'S'
        elif kind == 'N':
            grid[y][x] = 'N'
        else:
            grid[y][x] = CH[kind][(d + rot) % 4]

for r in range(4):
    place(r)
print('\n'.join(''.join(row) for row in reversed(grid)))
