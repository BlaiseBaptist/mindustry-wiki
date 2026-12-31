# The hand changes of GenAutoPhase after autoport.py, and what the later files about phase conveyors need too (general).
import re, sys
MK = 'Sp.r_mk(S.h_r(e))'
TALLY = 'val|sum|sum_set|sum_same|Owes|outlet_as|Outlets|Outlet|outlets_same|owes_same|sum_more|seen|told'

def blocks(s): return re.split(r'(?m)^(?=def |law |# |type )', s)

def general(s, own=()):
    """own: laws of the file itself that count spots and know no print; they get a first argument +qq."""
    out = []
    names = set(own)
    for b in blocks(s):
        m = re.match(r'(def|law) (\w+)', b)
        e = '+e: S.Hall' in b or re.search(r'\be, ', b.split('\n')[0]) is not None
        mk = MK if e else 'Sp.r_mk(r)'
        qq = 'qq' if (m and m[2] in names) else 'S.h_q(e)'
        b = re.sub(r'\bSp\.ore\(item\)', f'Sp.ore({mk}, item)', b)
        b = re.sub(r'\bSp\.stock_cell\(item', f'Sp.stock_cell({mk}, item', b)
        b = re.sub(rf'\bTa\.({TALLY})\((?!qq|S\.h_q)', rf'Ta.\1({qq}, ', b)
        if names: b = re.sub(rf'(?<!def )(?<!law )(?<![\w.])({"|".join(names)})\(', rf'\1({qq}, ', b)
        if m and m[2] in names:
            if m[1] == 'law': b = re.sub(r'(law \w+:\n)', r'\1  for +qq: Ta.Of\n', b)
            elif re.match(r'def \w+\([^)]*\):', b): b = re.sub(r'(def \w+\()', r'\1qq, ', b, count=1)
            else: b = re.sub(r'(def \w+\()', r'\1+qq: Ta.Of, ', b, count=1)
        out.append(b)
    s = ''.join(out)
    # an item that a maker needs: a landing no longer asks for it
    solid = 'Co.solid(' in s
    s = s.replace('  for +so: M.Yes(Co.solid(item))\n', '').replace('+so: M.Yes(Co.solid(item)), ', '').replace(', +so: M.Yes(Co.solid(item))', '')
    if solid: s = re.sub(r'\bso,(\s)', lambda m: '' if m[1] == ' ' else '\n', s)
    if solid: s = re.sub(r', so\)', ')', s)
    # the end knows the side its link comes in from
    s = s.replace('froms', 'side')
    s = re.sub(r'\+from: Nat(?!, \+side)', '+from: Nat, +side: Game.Rot', s).replace('  for +from: Nat, +side: Game.Rot\n', '  for +from: Nat\n  for +side: Game.Rot\n')
    s = re.sub(r'\bh, from(?!, side)', 'h, from, side', s)
    s = s.replace('Sp.exit_part(p)', 'Sp.exit_part(side, p)').replace('En.open3()', 'En.open_but(side)').replace('Ta.when(', 'C.when(')
    return s

def imports(s, more=''):
    more = ''.join(l + '\n' for l in more.splitlines() if l + '\n' not in s)
    s = s.replace('import ./GenAutoSpot.bend as Sp\n', 'import ./GenAutoSpot.bend as Sp\n' + more, 1)
    body = re.sub(r'(?m)^import .*\n', '', s)
    for m in re.findall(r'(?m)^import \./\w+\.bend as (\w+)\n', s):
        if not re.search(rf'(?<![\w.]){m}\.', body): s = re.sub(rf'(?m)^import \./\w+\.bend as {m}\n', '', s)
    return s

def main():
    p = 'model/GenAutoPhase.bend'; s = open(p).read()
    i = s.index('# ---- The cell ----'); j = s.index('# ---- The print with one more ----')
    s = s[:i] + '''# The laws about one block alone are in GenPhaseDoor.

def as_stock(+c: G.Cell, +d: G.Cell, +e: {c == d : G.Cell}, +h: {G.cell_asleep(d) == False{} : Bool}) -> {G.cell_asleep(c) == False{} : Bool}:
  %Equal.sym(G.Cell, c, d, e) : {G.cell_asleep(_) == False{} : Bool}
  h

''' + s[j:]
    s = general(s, ('mute', 'mute_two', 'owes_phase', 'outlets_phase', 'sum_two'))
    for n in ('span_of', 'door_asks', 'span_lands', 'stock_wakes'): s = re.sub(rf'(?<![\w.]){n}\(', f'Dn.{n}(', s)
    s = re.sub(r'(Dn\.(?:door_asks|span_lands))\(item', rf'\1(Sp.ore({MK}, item)', s)
    s = re.sub(r'own_(cell|stock)\((?:[^()]|\((?:[^()]|\([^()]*\))*\))*\)', '{==}', s)
    s = s.replace('T.Le(Nat.add(h, Nat.mul(k, Sp.r_owed(r))), Nat.mul(5n, Nat.mul(Sp.r_m(r), Sp.worth(item))))', 'T.Le(Nat.add(h, Nat.mul(k, Sp.item_owed(r, item))), Nat.mul(5n, Sp.item_worth(r)))')
    # what the outlets count of them
    k = s.index('def mute('); l = s.index('def shut_s(')
    b = s[k:l].replace('+qq: Ta.Of, k: Ta.Sel', 'qq: Ta.Of, k: Ta.Sel').replace('  match k x:', '  match qq k x:')
    b = re.sub(r'(?m)^    case ', '    case Ta.Of{+mk, +short} ', b)
    h, t = b.split('  match qq k x:', 1)
    s = s[:k] + h + '  match qq k x:' + t.replace('(qq, ', '(Ta.Of{mk, short}, ') + s[l:]
    open(p, 'w').write(imports(s, 'import ./GenPhaseDoor.bend as Dn\n'))

if __name__ == '__main__': main()
