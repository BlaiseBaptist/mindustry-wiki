"""Adds a bank's print, its certificate and its law to model/AutoPrints.bend. usage: addbank.py NAME JSON COST COMMENT"""
import sys, os, json
from bank import text
from cert import *
n, f, cost, about = sys.argv[1:5]
t = text(n, json.load(open(f)), int(cost)); ks, rest, k = cert(prints(t)[n])
open(os.path.join(MODEL, 'AutoPrints.bend'), 'a').write(f"\n# {about}\n{t}\ndef ks_{n}() -> +List<Sp.Spot>:\n  [" + ",\n    ".join(ks) + f"]\n\ndef ok_{n}() -> M.Yes(Au.ok({n}(), ks_{n}(), {rest})):\n  {{==}}\n\nlaw auto_{n}:\n  Up.AnyUp({n}(), Tb.rate(Nat.mul(30n, {k}n)))\n\ndef auto_{n}():\n  Au.sound({n}(), ks_{n}(), {rest}, ok_{n}())\n\ndef cost_{n}() -> {{F.cost(Tb.base_of({n}())) == Tb.cost_in({n}()) : Nat}}:\n  {{==}}\n")
