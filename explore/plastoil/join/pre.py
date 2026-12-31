"""As explore/fluids/proof/pre.py, with "#include FILE" (beside the source), and a word may get
a new text further down: from there on that one counts, also inside earlier words.

  python3 explore/plastoil/join/pre.py explore/plastoil/join/loop.src > model/PlastOilLoop.bend
"""
import os
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
src = open(sys.argv[1]).read()
src = re.sub(r'^#include (\S+)\n', lambda m: open(f'{HERE}/{m[1]}').read(), src, flags=re.M)
words, out = {}, []
for line in src.split('\n'):
    m = re.match(r'#= (\w+) = (.*)$', line)
    if m:
        words[m[1]] = m[2]
        continue
    while re.search(r'\$\w', line):
        line = re.sub(r'\$(\w+)', lambda m: words[m[1]], line)
    out.append(line)
with tempfile.NamedTemporaryFile('w', suffix='.src', delete=False) as f:
    f.write('\n'.join(out))
try:
    sys.stdout.write(subprocess.run([sys.executable, HERE + '/../../fluids/proof/pre.py', f.name], check=True, capture_output=True, text=True).stdout)
finally:
    os.unlink(f.name)
