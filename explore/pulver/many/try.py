#!/usr/bin/env python3
"""try.py K FROM TO [OUTDIR]: boxes of FROM to TO tiles for K pulverizers, smallest first; the packings of pack.py, cheapest first, through
explore/sim2 (../../sim2, built) until one stands. Prints a line for each box and stops at the first area with a print.
LIMIT: seconds for each solve (60). TRIES: failed packings of a box before it is given up (40)."""
import os, subprocess, sys, tempfile
from pack import pack, cost_of, dump, draw, images

SIM = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../sim2/target/release/sim2")
def sim(*a):
    try: return subprocess.run([SIM, *map(str, a)], capture_output=True, text=True, timeout=240)
    except subprocess.TimeoutExpired: return subprocess.CompletedProcess(a, 1, "timeout", "")
def stands(path, want):
    """None if it passes, else what broke it. Quick; test.sh does more."""
    for tiles in ("placed", "reversed", "7"):
        for t in ("float", "nominal"):
            r = sim("orders", "--timing", t, "--tiles", tiles, "--count", 12, "--limit", 12, "--seconds", 60 if want < 11 else 400, path)
            if "no failure" not in r.stdout + r.stderr and not good(r.stdout): return f"orders {t} {tiles}: {(r.stdout + r.stderr).strip()[-160:]}"
    for part in (1, .6, .3):
        r = sim("adversary", "--count", 2, "--stages", 1, "--ask", want * part, path)
        if not good(r.stdout): return f"adversary at {part}: {(r.stdout + r.stderr).strip()[-160:]}"
    r = sim("lumps", "--count", 5, path)
    if not good(r.stdout): return f"lumps: {(r.stdout + r.stderr).strip()[-160:]}"
def good(s):
    import re
    return bool(re.search(r"no failure found|always back at full speed|ok: \d+, first|full speed for ever: \d+, first", s)) and "short" not in s and "FAIL" not in s

if __name__ == "__main__":
    K, A, B = map(int, sys.argv[1:4]); out = sys.argv[4] if len(sys.argv) > 4 else tempfile.mkdtemp()
    limit, tries = float(os.environ.get("LIMIT", 60)), int(os.environ.get("TRIES", 40))
    for area in range(A, B + 1):
        hit = False
        for h in range(1, area + 1):
            if area % h or area // h < h: continue
            w, ban, n = area // h, [], 0
            while True:
                st, fix, g = pack(K, w, h, limit, ban)
                if not fix: print(f"{K}\t{w}x{h}\t{area}\t{st}\tafter {n} failed", flush=True); break
                p = os.path.join(out, f"k{K}-{w}x{h}.json"); open(p, "w").write(dump(fix))
                why = stands(p, 1.5 * K)
                if why and "gate" in dump(fix):
                    # the other gate behaves otherwise when it is blocked
                    for x in fix["tiles"]:
                        if x["block"] == "underflow-gate": x["block"] = "overflow-gate"
                    open(p, "w").write(dump(fix)); why = stands(p, 1.5 * K) and why
                if why is None:
                    hit = True; print(f"{K}\t{w}x{h}\t{area}\tstands, cost {cost_of(fix)} ({st.lower()}) after {n} failed\n{draw(fix)}", flush=True); break
                if os.environ.get("LOUD"): print(f"# {cost_of(fix)} {why}\n{draw(fix)}", flush=True)
                os.remove(p); ban += images(g, w, h); n += 1
                if n >= tries: print(f"{K}\t{w}x{h}\t{area}\tgiven up after {n} failed; last: {why}", flush=True); break
        if hit: break
