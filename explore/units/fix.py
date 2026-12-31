#!/usr/bin/env python3
"""Adds the + that Bend asks for ("consumed more than once") to explore/units/bend/NAME.txt until another message comes."""
import re, subprocess, sys, pathlib
root = pathlib.Path(__file__).resolve().parents[2]; n = sys.argv[1]; src = root / f'explore/units/bend/{n}.txt'
for _ in range(25):
    subprocess.run([sys.executable, root / 'explore/units/lin.py', n], check=True)
    r = subprocess.run(['bend', f'model/{n}.bend', '--check-only'], cwd=root, capture_output=True, text=True); t = r.stdout + r.stderr
    m = re.search(r'expected : (\w+)\n- observed : \1 \(consumed more than once\)\n.*?Location: (\S+)', t, re.S)
    if not m: print('\n'.join(l[:500] for l in t.split('\n') if ':' not in l[:9] or len(sys.argv) > 2)); break
    v, f = m.groups(); s = src.read_text(); a = s.index(f'def {f}('); b = s.find('\ndef ', a + 5); b = len(s) if b < 0 else b
    s2 = s[:a] + re.sub(r'(?<![\w+.])' + v + r'(?=[,:})])', '+' + v, s[a:b], count=1) + s[b:]
    if s2 == s: print(t[-900:]); break
    src.write_text(s2); print('+', v, 'in', f)
