# Writes model/SwapRule.bend: SwapLaw.tile_swap and SwapOutlet.outlet_swap for the official law. What is written out
# is in rule_head.bend and rule_tail.bend; the outlets' part is made from the text of SwapOuter and SwapOutlet.
# Run from the top of the repository.
import re
def defs(path):
    t = open(path).read()
    return {m[1]: m[0].rstrip() for m in re.finditer(r'^def (\w+)\(.*?(?=^\S)', t + '\nend\n', re.M | re.S)}
outer, outlet = defs('model/SwapOuter.bend'), defs('model/SwapOutlet.bend')
OU = 'built void_spot extra_spot void_site extra_site void_fine extra_fine void_places sound sound_at lows base free may_fit may_part may_at back_of'.split()
OT = 'two extras voids apt sound_of tiles leads nodes after new_site placed_out all_low second first site_is back'.split()
def turn(t, names, mod):
    t = re.sub(r'(?<![\w.])(' + '|'.join(names) + r')\(', mod + r'.\1(', t)
    t = t.replace('+n: Nat,', '+n: Nat, +gs: +List<Rate.Rate>,', 1).replace('q, n,', 'q, n, gs,')
    t = re.sub(r'(Ou\.)?keeps_on\(', 'stays_on(', t)
    for a, b in (('La.kept_e(', 'Su.stay_e('), ('La.kept(', 'Su.stay('), ('kept_site(', 'stay_site('), ('void_kept(', 'void_stay('), ('Ou.pass_kept(', 'pass_stay('), ('pass_kept(', 'pass_stay('), ('kept_out(', 'stay_out(')):
        t = t.replace(a, b)
    return t
parts = [turn(outer[n], OU, 'Ou') for n in ('kept_site', 'void_kept', 'pass_kept')] + [turn(outlet['kept_out'], OT, 'Out')]
here = 'explore/final46/'
open('model/SwapRule.bend', 'w').write(open(here + 'rule_head.bend').read().rstrip() + '\n\n' + '\n\n'.join(parts) + '\n\n' + open(here + 'rule_tail.bend').read().strip() + '\n')
