"""Shows where expected and observed part. chk.sh's output on stdin."""
import re, sys
s = sys.stdin.read(); m = re.search(r'expected : (.*)\n- observed : (.*)', s)
p = re.search(r'Location:.*\n.*', s); print(p.group(0)[:300] if p else s[:1500])
if m:
    a, b = m.groups(); i = next((i for i in range(min(len(a), len(b))) if a[i] != b[i]), 0)
    print(len(a), len(b), i); print(a[max(0, i - 150):i + 500]); print('-----'); print(b[max(0, i - 150):i + 500])
