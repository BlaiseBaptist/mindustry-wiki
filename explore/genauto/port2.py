"""Second pass over explore/genphase/autoport.py: an item's worth and what is owed of it, the goal for silicon, the sums'
first argument, coal and sand as the list `held`, and the tests on doors from GenAutoDoor. What needs a thought is left.

  python3 explore/genauto/port2.py DIR/AutoX.bend > model/GenAutoX.bend
"""
import re, subprocess, sys
from pathlib import Path
here = Path(__file__).resolve().parent
files = {p.stem[3:] for p in (here.parent.parent / 'model').glob('GenAuto*.bend')} | set(sys.argv[2:])
src = Path(sys.argv[1])
ren = [f'{m}=Gen{m}' for m in sorted(files | {src.stem}) if m not in ('AutoSums', 'AutoLine')]
s = subprocess.run([sys.executable, str(here.parent / 'genphase' / 'autoport.py'), str(src), *ren], capture_output=True, text=True, check=True).stdout
s = re.sub(r'Pl\.(Drops|Makes|Feeds|Sells|Opens|Mouth|Melts|Test|every|some|some_way|all_ways|beyond|passes|dead|fits|ready|behind|reaches|on_belt|ends|to_of|part_in|make_at)\b', r'D.\1', s)
s = s.replace('D.Melts', 'D.Makes').replace('import ./AutoPlan.bend as Pl\n', 'import ./AutoPlan.bend as Pl\n' if re.search(r'\bPl\.', s.replace('as Pl', '')) else '')
s = re.sub(r'\+coal2: Nat, \+sand2: Nat, \+made2: Nat', '+held2: +List<Nat>', s)
s = re.sub(r'\+coal: Nat, \+sand: Nat, \+made: Nat', '+held: +List<Nat>', s)
s = re.sub(r'  for \+coal: Nat\n  for \+sand: Nat\n  for \+made: Nat\n', '  for +held: +List<Nat>\n', s)
s = re.sub(r'  for \+coal2: Nat\n  for \+sand2: Nat\n  for \+made2: Nat\n', '  for +held2: +List<Nat>\n', s)
s = s.replace('coal2, sand2, made2', 'held2').replace('coal, sand, made', 'held')
s = re.sub(r'(C\.Make\{[^{}]*(?:\{\})?[^{}]*(?:\{\})?[^{}]*?)\bcoal(2?)\b', r'\1held\2', s)
s = s.replace('Sp.Melts', 'Sp.Makes').replace('Sp.is_melt', 'Sp.is_craft').replace('is_melt', 'is_make')
s = re.sub(r'Nat\.mul\(Sp\.r_m\((r|S\.h_r\(e\))\), Sp\.worth\((\w+)\)\)', r'Sp.item_worth(\1)', s)
s = re.sub(r'Sp\.r_owed\((r|S\.h_r\(e\))\)', r'Sp.item_owed(\1, item)', s)
s = re.sub(r'\b(Pl|Rd)\.(Refuses|every_in|some_shut|some_go|or_no_l|or_no_r|under_low|under_none)\b', r'Rf.\2', s)
s = re.sub(r'\bPl\.(is_oven|is_make|is_sink|none_in)\b', r'D.\1', s)
s = re.sub(r'\bPl\.(is_link|is_exit|is_con|is_belt|is_run|link_at|quick_at|by_link)\b', r'Ok.\1', s)
if 'Pl.' not in s.replace('as Pl', ''): s = s.replace('import ./AutoPlan.bend as Pl\n', '')
QS = 'sum|sum_same|sum_up|sum_dn|sum_set|val|Outlet|Outlets|Owes|outlet_as|owes_same|outlets_same|seen|seen_same|seen_val|look|s_same|told_same|drain_val|drain_sum|owes_on|outlets_on'
CS = 'five|ones|five_set|five_fire|others|when_same|sum_more|others_same|ones_more'
out = []
for b in re.split(r'(?m)^(?=def |law |# )', s):
    hall = re.search(r'\be: S\.Hall|\be, v, xs|S\.h_\w+\(e\)', b)
    rule, q = ('S.h_r(e)', 'S.h_q(e)') if hall else ('r', 'qq')
    b = b.replace('M.Silicon{}', f'G.makes_of(Sp.r_mk({rule}))')
    b = re.sub(rf'\bTa\.({QS})\(', rf'Ta.\1({q}, ', b)
    b = re.sub(rf'\bCo\.({CS})\(', rf'Co.\1({q}, ', b)
    b = re.sub(rf'\bOu\.({QS})\(', rf'Ou.\1({q}, ', b)
    out.append(b)
s = ''.join(out)
new = ''.join(f'import ./{f}.bend as {a}\n' for f, a in (('GenAutoRefuse', 'Rf'), ('GenAutoOk', 'Ok'), ('GenAutoDoor', 'D'), ('GenBlocks', 'G'), ('GenAutoCert', 'C')) if re.search(rf'(?<![\w.]){a}\.', s) and f'./{f}.bend' not in s)
print(re.sub(r'(import \./Arith\.bend as A\n)', r'\1' + new, s, count=1), end='')
