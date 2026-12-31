p='/tmp/gen/visit.py'
s=open(p).read()
s=s.replace("def line_yet(","""def swap_eq(+g: Nat, +g2: Nat, +a: Nat, +b: Nat, +e: {{Nat.add(b, g) == Nat.add(a, g2) : Nat}}) -> {{Nat.add(g, b) == Nat.add(g2, a) : Nat}}:
  Equal.trans(Nat, Nat.add(g, b), Nat.add(b, g), Nat.add(g2, a), A.add_comm(g, b), Equal.trans(Nat, Nat.add(b, g), Nat.add(a, g2), Nat.add(g2, a), e, A.add_comm(a, g2)))

def line_yet(""",1)
i=s.index("def add_keep("); j=s.index("def swap_eq("); s=s[:i]+s[j:]
s=s.replace("cap, lo, {f('c_here')}, credit","cap, lo, swap_eq(g, g2, {S1[it]('xs')}, {S1[it]('zs')}, {f('c_here')}), credit")
open(p,'w').write(s)
