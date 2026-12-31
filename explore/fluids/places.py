#!/usr/bin/env python3
"""places.py RECIPE N DIR SECONDS THREADS SLACK W,H ...: goes through the places for the machines one by one, each with a time limit, so that no
single place holds up the box. Finds prints where the full search takes too long; its "none" is not complete."""
import itertools, os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
recipe, n, out, seconds, threads, slack = sys.argv[1], int(sys.argv[2]), sys.argv[3], int(sys.argv[4]), int(sys.argv[5]), sys.argv[6]
here = os.path.dirname(os.path.abspath(__file__))
def places(w, h, s=2):
    seen = set()
    def go(start, now):
        if len(now) == n:
            forms = []
            for t in range(8 if w == h else 4):
                v = [(w - s - x if t & 1 else x, h - s - y if t & 2 else y) for x, y in now]
                forms.append(tuple(sorted((y, x) if t & 4 else (x, y) for x, y in v)))
            seen.add(min(forms))
            return
        for c in range(start, w * h):
            x, y = c % w, c // w
            if x + s <= w and y + s <= h and all(abs(u - x) >= s or abs(v - y) >= s for u, v in now):
                go(c + 1, now + [(x, y)])
    go(0, [])
    return sorted(seen)
def one(job):
    w, h, at = job
    env = dict(os.environ, AT=" ".join(f"{x},{y}" for x, y in at), SLACK=slack, THREADS="1", KEEP="60000")
    try:
        r = subprocess.run([here + "/search/target/release/fluids", "box", recipe, str(n), str(w), str(h)], env=env, capture_output=True, text=True, timeout=seconds)
        return at, r.stdout.strip()
    except subprocess.TimeoutExpired:
        return at, "late"
for box in sys.argv[7:]:
    w, h = map(int, box.split(","))
    all_ = places(w, h)
    late, room, hits = 0, 0, []
    with ThreadPoolExecutor(threads) as ex:
        for at, r in ex.map(one, [(w, h, a) for a in all_]):
            late += r == "late"
            room += "1 with room" in r
            if " cost " in r:
                hits.append((int(r.split(" cost ")[1].split()[0]), at, r))
                print("  ", at, r, flush=True)
    print(f"{recipe} {n} {w}x{h} {w*h}: {len(all_)} places, {room} with room and done, {late} late, {len(hits)} with a print, SLACK={slack}", min(hits)[0] if hits else "none", flush=True)
