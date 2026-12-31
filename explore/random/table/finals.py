"""Writes model/RandSortedOne0.bend to RandSortedOne3.bend and RandSortedAny0.bend to RandSortedAny3.bend: the laws for the sorted 4x2, for
each goal, from model/RandMixedOne.bend and model/RandMixedAny.bend."""
s = open('model/RandMixedOne.bend').read()
ITEM = ['copper', 'lead', 'graphite', 'titanium']
for g in range(4):
    t = s
    for k in ('F1', 'F2', 'N1', 'N2'):
        t = t.replace(f'./RandMixed{k}.bend', f'./RandSorted{g}{k}.bend')
    def swap(a, b):
        global t
        assert a in t, a
        t = t.replace(a, b)
    swap('''# The mixed print for one separator meets the law of RandLaw: for every arrival (it has only
# slag), every sequence of draws, every neighbour order and both timings it works at full speed
# and all it draws comes out.''', f'''# The sorted print for one separator, set to {ITEM[g]} (item {g}), meets the law of RandLaw: for every
# arrival (it has only slag), every sequence of draws, every neighbour order and both timings it
# works at full speed, all it draws comes out, and {ITEM[g]} only by its own outlet.
# Written by explore/random/table/finals.py.''')
    swap('O.mixed()', f'O.sorted({g}n)')
    swap('O.mixed_start(t, o)', f'O.sorted_start(t, o, {g}n)')
    swap('O.mixed_start(t, p)', f'O.sorted_start(t, p, {g}n)')
    swap('O.mixed_started(t, l)', f'O.sorted_started(t, {g}n, l)')
    swap('[L.Any{}]', f'[L.Only{{{g}n}}, L.Rest{{{g}n}}]')
    swap('O.ask(None{})', f'O.ask(Some{{{g}n}})')
    swap('mixed_one', 'sorted_one')
    swap('for the mixed print', 'for the sorted print')
    open(f'model/RandSortedOne{g}.bend', 'w').write(t)

s = open('model/RandMixedAny.bend').read()
for g in range(4):
    t = s
    swap('import ./RandMixedOne.bend as One', f'import ./RandSortedOne{g}.bend as One')
    swap('# The mixed 4x2 for every request: n copies of it serve every request that n separators can\n# meet at all, if there is slag for them.',
         f'# The 4x2 sorted for {ITEM[g]} (item {g}), for every request: n copies of it serve every request that\n# n separators can meet at all, if there is slag for them.\n# Written by explore/random/table/finals.py.')
    swap('O.mixed()', f'O.sorted({g}n)')
    swap('None{}', f'Some{{{g}n}}')
    swap('mixed_any', 'sorted_any')
    swap('mixed_best_any', 'sorted_best_any')
    swap('OUTLETS MIXED', f'{ITEM[g].upper()} ON ITS OWN')
    open(f'model/RandSortedAny{g}.bend', 'w').write(t)
