#!/usr/bin/env python3
# This search assumes that an unloader takes only from smelters, that an inlet up to 11/s is never a bridge end, and that an inlet above 11/s is always a phase conveyor end. Law.works allows all three, so 'none' here does not cover every legal print.
"""Smallest boxes for k running smelters under the corrected port rule, by
exhaustive search over where the smelters, the node and the tiles that move
items ("helpers") stand. Only conditions that every working print must meet
are tested, so "none" is a lower bound; a hit is a footprint, not a print
known to run.

usage: port_search.py K MAX_AREA [first]

Every cell of the box that is not a smelter is a helper, except one cell for
the node (more helpers never hurt these conditions). Three different helpers
on the edge of the box are the coal inlet, the sand inlet and an outlet.

Exactly three helpers (area 4k + 4). They are the three ports, and no bridge
or unloader can pass coal or sand: an unlinked bridge end takes nothing from
outside, so it could only be the outlet, and coal or sand reaching the
outlet leaves the print; an unloader takes nothing from outside, so it could
only be the outlet too. So items move between helpers that touch:
  every smelter touches a helper joined by touching helpers to the coal
  inlet, one joined to the sand inlet, and one joined to the outlet.

More helpers. Each helper is plain, an unloader, a linked bridge tile
("start": bridge or phase conveyor with a link, also the middle of a chain)
or a bridge end.
  start -> the one bridge tile it links, in its row or column, and nothing else
  plain, unloader or end -> plain and start helpers that touch it (a bridge
                  end takes items only from bridges, an unloader from
                  smelters), and the smelters that touch it
  smelter -> unloader that touches it, for coal and sand
Coal and sand must each reach every smelter from their inlet, and every
smelter must touch a plain, unloader or start helper from which silicon
reaches the outlet. No inlet is an unloader. No coal or sand reaches an
outlet that is a bridge end (it would hand it out), and an unloader that is
the outlet carries only silicon. An inlet above 11 items/s (sand from k = 4, coal from k = 8) is a
phase conveyor end fed over a link from outside; any other inlet is fed by a
belt, so it is not a bridge end. Bridge range, power for phase conveyors and
what a tile does with mixed items are not tested, so a hit may still fail.
Mass drivers are left out: a linked pair is 18 tiles.
"""
import itertools
import sys

SIDES = ((1, 0), (0, 1), (-1, 0), (0, -1))


def placements(width, height, k):
    spots = [(x, y) for y in range(height - 1) for x in range(width - 1)]

    def go(start, used, chosen):
        if len(chosen) == k:
            yield list(chosen)
            return
        for i in range(start, len(spots)):
            x, y = spots[i]
            body = ((x, y), (x + 1, y), (x, y + 1), (x + 1, y + 1))
            if any(c in used for c in body):
                continue
            for c in body:
                used[c] = len(chosen)
            chosen.append((x, y))
            yield from go(i + 1, used, chosen)
            chosen.pop()
            for c in body:
                del used[c]

    yield from go(0, {}, [])


def touching(c):
    return [(c[0] + dx, c[1] + dy) for dx, dy in SIDES]


def strict(helpers, owner, ports, k):
    """Three helpers: items move only between helpers that touch."""
    def group(p):
        tiles, todo = {p}, [p]
        while todo:
            for c in touching(todo.pop()):
                if c in helpers and c not in tiles:
                    tiles.add(c)
                    todo.append(c)
        return {owner[c] for t in tiles for c in touching(t) if c in owner}
    if len(ports) == 3 and all(len(group(p)) == k for p in ports):
        return ports[:2], ports[2]
    return None


def moves(kind, helpers):
    """Where a helper hands items on, for every choice of links: a linked
    bridge tile only to the one bridge tile it links, in its row or column;
    any other helper to the plain and linked helpers that touch it."""
    fixed, choices = {}, []
    for u in helpers:
        if kind[u] == 'start':
            targets = [v for v in helpers if v != u and kind[v] in ('start', 'end')
                       and (v[0] == u[0] or v[1] == u[1])]
            choices.append([(u, v) for v in targets])
        else:
            fixed[u] = [v for v in touching(u) if v in helpers and kind[v] in ('plain', 'start')]
    for links in itertools.product(*choices):
        nxt = dict(fixed)
        for u, v in links:
            nxt[u] = [v]
        yield nxt


def supplied(inlet, kind, nxt, owner, body, out=None):
    """Smelters an ingredient reaches from the inlet (unloaders carry it on).
    With `out`, the answer is empty if the ingredient would leave there: a
    bridge end hands out all it holds, and an unloader that is the outlet is
    set to silicon, so it carries no ingredient."""
    tiles, smelters, todo = {inlet}, set(), [inlet]
    while todo:
        cur = todo.pop()
        if isinstance(cur, int):
            new = [h for c in body[cur] for h in touching(c)
                   if h in kind and kind[h] == 'unloader' and h != out]
        else:
            new = list(nxt[cur])
            if kind[cur] != 'start':
                for c in touching(cur):
                    if c in owner and owner[c] not in smelters:
                        smelters.add(owner[c])
                        todo.append(owner[c])
        for h in new:
            if h not in tiles:
                tiles.add(h)
                todo.append(h)
    if out in tiles and kind[out] in ('end', 'unloader'):
        return set()
    return smelters


def drained(out, kind, nxt, owner):
    """Smelters whose silicon can reach the outlet tile."""
    back = {u: [] for u in kind}
    for u, vs in nxt.items():
        for v in vs:
            back[v].append(u)
    tiles, todo = {out}, [out]
    while todo:
        for u in back[todo.pop()]:
            if u not in tiles:
                tiles.add(u)
                todo.append(u)
    return {owner[c] for t in tiles if kind[t] != 'end' for c in touching(t) if c in owner}


def exists(width, height, k):
    cells = [(x, y) for y in range(height) for x in range(width)]
    edge = lambda c: c[0] in (0, width - 1) or c[1] in (0, height - 1)
    everyone = set(range(k))
    for combo in placements(width, height, k):
        owner, body = {}, []
        for n, (x, y) in enumerate(combo):
            body.append(((x, y), (x + 1, y), (x, y + 1), (x + 1, y + 1)))
            for c in body[n]:
                owner[c] = n
        free = [c for c in cells if c not in owner]
        for node in free:
            helpers = [c for c in free if c != node]
            ports = [h for h in helpers if edge(h)]
            if len(helpers) == 3:
                hit = strict(set(helpers), owner, ports, k)
                if hit:
                    return combo, node, hit[0], hit[1], None
                continue
            for kinds in itertools.product(('plain', 'unloader', 'start', 'end'), repeat=len(helpers)):
                if ('start' in kinds) != ('end' in kinds):
                    continue
                kind = dict(zip(helpers, kinds))
                for nxt in moves(kind, helpers):
                    # an inlet above 11/s is a phase conveyor end, any other inlet is not an end
                    sands = [p for p in ports if kind[p] != 'unloader' and (kind[p] == 'end') == (3 * k > 11)
                             and supplied(p, kind, nxt, owner, body) == everyone]
                    if not sands:
                        continue
                    coals = [p for p in ports if kind[p] != 'unloader' and (kind[p] == 'end') == (3 * k > 22)
                             and supplied(p, kind, nxt, owner, body) == everyone]
                    for out in ports:
                        if kind[out] != 'start' and drained(out, kind, nxt, owner) == everyone:
                            for sand in sands:
                                if sand == out or supplied(sand, kind, nxt, owner, body, out) != everyone:
                                    continue
                                for coal in coals:
                                    if len({sand, coal, out}) == 3 and \
                                            supplied(coal, kind, nxt, owner, body, out) == everyone:
                                        return combo, node, [coal, sand], out, (kind, nxt)
    return None


if __name__ == '__main__':
    k, limit = int(sys.argv[1]), int(sys.argv[2])
    first = len(sys.argv) > 3
    for area in range(4 * k + 4, limit + 1):
        found = False
        for h in range(2, area + 1):
            if area % h == 0 and area // h >= h:
                w = area // h
                hit = exists(w, h, k)
                found = found or hit is not None
                print(f'k={k} {w}x{h}={area}:', 'none' if hit is None else
                      f'smelters {hit[0]} node {hit[1]} inlets {hit[2]} outlet {hit[3]} kinds {hit[4]}', flush=True)
        if found and first:
            break
