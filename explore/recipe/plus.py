"""Adds the + marks that Bend asks for in the parts: runs the check until another kind of error is left.

  python3 explore/recipe/plus.py PARTS WRITE-COMMAND FILE
"""
import re
import subprocess
import sys

parts, write, target = sys.argv[1:]
seen = None
while True:
    subprocess.run(write, shell=True, check=True)
    out = subprocess.run(['bend', target, '--check-only'], capture_output=True, text=True)
    text = out.stdout + out.stderr
    m = re.search(r'observed : (\w+) \(consumed more than once\)', text)
    loc = re.search(r'^\s*(\d+)>\| (.*)\n(.*\^)', text, re.M)
    where = re.search(r'Location: ([\w.]+)', text)
    if not m or not loc or (m[1], loc[0]) == seen:
        print(text[:3000])
        break
    seen = (m[1], loc[0])
    src = open(parts).read()
    start = re.search(r'^def ' + re.escape(where[1]) + r'\(', src, re.M)
    if not start:
        print(text[:3000])
        break
    i = src.index(loc[2], start.start())
    j = i + loc[3].index('^') - loc[0].split('\n')[0].index(loc[2])
    if not src[j:].startswith(m[1]):
        print('?', text[:3000])
        break
    open(parts, 'w').write(src[:j] + '+' + src[j:])
    print('+', where[1], m[1])
