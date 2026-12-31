"""Prints explore/fluids/proof/podsize.src from the parts of size.src that name the recipe.

  python3 explore/fluids/proof/podsize.py > explore/fluids/proof/podsize.src
"""
import os, re
here = os.path.dirname(os.path.abspath(__file__))
s = open(os.path.join(here, 'size.src')).read()


def part(a, b):
    i = s.index(a)
    return s[i:s.index(b, i)]


def fit(t):
    return (t.replace('C.Brew', 'C.Goal').replace('Md.recipe', 'C.recipe').replace('O.size(z)', '2n').replace('fine_of(', 'fine_of(')
            .replace('pick_fine(', 'Fz.pick_fine(').replace('Fine(', 'Fz.Fine('))


fine = 'def fine_of(z: C.Goal, k: G.Maker, h: Yes(L.one_of(G.makers_of(C.recipe(z)), k))) -> Fz.Fine(k, 2n):\n  match z k:\n'
for z, (n, c, t, g) in {'Coal': (16, 90, 30, 17895698), 'Spores': (18, 60, 100, 5368709)}.items():
    fine += f'''    case C.{z}{{}} G.Maker{{a0, +a1, a2, +a3, a4, a5, a6, a7, a8, a9, a10, a11}}:
      Fz.pick_fine(Nat.is_eq(a0, {n}n), Nat.is_eq(a1, 2n), Nat.is_eq(a2, {c}n), a3, Nat.is_eq(a4, {t}n) && (U32.is_eq(a5, {g}) && (U32.is_eq(a6, 536870912) && (Nat.is_eq(a7, 10n) && (Nat.is_eq(a8, 3n) && (L.same_nats(a9, [0n]) && (Nat.is_eq(a10, 0n) && Nat.is_eq(a11, 1n))))))), h)
'''
print(open(os.path.join(here, 'podsize.top')).read() + fine + '\n' + fit(part('def sides(', '# The box is at least')) + open(os.path.join(here, 'podsize.end')).read(), end='')
