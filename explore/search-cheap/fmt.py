#!/usr/bin/env python3
"""fmt.py FILE...: one tile a line."""
import json, sys
for f in sys.argv[1:]:
    p = json.load(open(f))
    t = ",\n    ".join(json.dumps(x, separators=(",", ":")) for x in p.pop("tiles"))
    rest = ",\n  ".join(json.dumps(k) + ": " + json.dumps(v) for k, v in p.items() if k != "name")
    open(f, "w").write('{\n  "name": %s,\n  "tiles": [\n    %s\n  ],\n  %s\n}\n' % (json.dumps(p["name"]), t, rest))
