"""Writes rank.src: how an unloader sorts three neighbours, for every stored order.

  python3 explore/graphite/proof/rank.py > explore/graphite/proof/rank.src
"""
ORDERS = ['xyz', 'xzy', 'yxz', 'yzx', 'zxy', 'zyx']
O = []
put = O.append
put('''import Base
import ./Blocks.bend as B
import ./GenBlocks.bend as G

# How an unloader sorts three neighbours, whatever order it kept them in: if one sorts
# before both others it comes first, if one sorts after both it comes last.
# Written by explore/graphite/proof/rank.py and pre.py.

type Order3 is Data:''')
for o in ORDERS:
    put(f'  {o.upper()}{{}}')
put('''
def three(o: Order3, -A: Data, +x: A, +y: A, +z: A) -> +List<A>:
  match o:''')
for o in ORDERS:
    put(f'    case {o.upper()}{{}}:\n      [{", ".join(o)}]')
put('''
def two(b: Bool, -A: Data, +x: A, +y: A) -> +List<A>:
  match b:
    case True{}:
      [y, x]
    case False{}:
      [x, y]

# p, q stand in this order: does q come first? qp: q sorts before p, pq: p before q.
def turned(ahead: Bool, qp: Bool, pq: Bool) -> Bool:
  match ahead:
    case True{}:
      qp
    case False{}:
      Bool.not(pq)
''')
for p, q in ('yz', 'xy'):
    put(f'def {p}{q}_ahead(o: Order3) -> Bool:\n  match o:')
    for o in ORDERS:
        put(f'    case {o.upper()}{{}}:\n      {"True" if o.index(p) < o.index(q) else "False"}{{}}')
    put('')
put('''#= St = B.Stat
#= Ls = +List<B.Stat>
#= T = == True{} : Bool
#= F = == False{} : Bool

def tail_two(b: Bool, +full: Nat, +p: $St, +q: $St) -> {B.ins(b, q, p, Nil{}, u => G.insert(full, q, Nil{})) == two(b, $St, p, q) : $Ls}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def tail_back(b: Bool, +full: Nat, +p: $St, +q: $St) -> {B.ins(b, p, q, Nil{}, u => G.insert(full, p, Nil{})) == two(Bool.not(b), $St, p, q) : $Ls}:
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def head_two(b: Bool, +full: Nat, +p: $St, +q: $St, +z: $St) -> {B.ins(b, q, p, [z], u => G.insert(full, q, [z])) == B.ins(b, q, p, [z], u => G.insert(full, q, [z])) : $Ls}:
  {==}
''')


def before(a, b):
    return f'G.before(full, {a}, {b})'


def law(name, low):
    """low: x sorts before both; else z sorts after both."""
    fixed = {('x', 'y'): 1, ('y', 'x'): 0, ('x', 'z'): 1, ('z', 'x'): 0} if low else {('x', 'z'): 1, ('z', 'x'): 0, ('y', 'z'): 1, ('z', 'y'): 0}
    p, q = ('y', 'z') if low else ('x', 'y')
    hyp = ', '.join(f'+{a}{b}: {{{before(a, b)} {"$T" if v else "$F"}}}' for (a, b), v in fixed.items())
    turn = f'turned({p}{q}_ahead(%s), {before(q, p)}, {before(p, q)})'
    goal = lambda o: (f'x <> two({turn % o}, $St, y, z)' if low else f'List.append(&2, $St, two({turn % o}, $St, x, y), [z])')
    put(f'def {name}(o: Order3, +full: Nat, +x: $St, +y: $St, +z: $St, {hyp}) ->\n    {{G.sort(full, three(o, $St, x, y, z), Nil{{}}) == {goal("o")} : $Ls}}:')
    put('  match o:')
    for o in ORDERS:
        put(f'    case {o.upper()}{{}}:')
        g = goal(o.upper() + '{}')
        a, b, c = o
        steps = []
        # insert b into [a]
        wrap = lambda e: f'G.insert(full, {c}, {e})'
        E = lambda h: f'B.ins({h}, {b}, {a}, Nil{{}}, u => G.insert(full, {b}, Nil{{}}))'
        free = None
        if (b, a) in fixed:
            v = fixed[(b, a)]
            steps.append((f'{b}{a}', v, wrap(E('_')), before(b, a)))
            lists = [[b, a] if v else [a, b]]
            branch = None
        else:
            branch = (b, a)
            lists = None
        if branch is None:
            l = lists[0]
            finish(steps, l, c, fixed, g, p, q, '      ', low)
        else:
            # the unknown comparison comes first: decide it by its own def
            put(f'      {name}_{o}({before(b, a)}, full, x, y, z, {", ".join(f"{m}{n}" for m, n in fixed)})')
            late.append((name, o, a, b, c, fixed, p, q, low))
    put('')


late = []


def lst(l):
    return '[' + ', '.join(l) + ']' if l else 'Nil{}'


def finish(steps, l, c, fixed, g, p, q, ind, low):
    """Insert c into l, whose comparisons are known but for p with q."""
    pre = ''
    for (h, v, m, w) in steps:
        put(f'{ind}%Equal.sym(Bool, {w}, {"True" if v else "False"}{{}}, {h}) : {{{m} == {g} : $Ls}}')
    done = []
    rest = list(l)
    while rest:
        e = rest[0]
        shape = lambda h: ' <> '.join(done + [f'B.ins({h}, {c}, {e}, {lst(rest[1:])}, u => G.insert(full, {c}, {lst(rest[1:])}))'])
        if (c, e) in fixed:
            v = fixed[(c, e)]
            put(f'{ind}%Equal.sym(Bool, {before(c, e)}, {"True" if v else "False"}{{}}, {c}{e}) : {{{shape("_")} == {g} : $Ls}}')
            if v:
                put(f'{ind}{{==}}')
                return
            done.append(e)
            rest.pop(0)
        else:
            # the last comparison left
            fn, args = ('tail_two', (p, q)) if c == q else ('tail_back', (p, q))
            tail = rest[1:]
            if not tail:
                term = f'{fn}({before(c, e)}, full, {args[0]}, {args[1]})'
                put(f'{ind}' + (f'Equal.cong($Ls, $Ls, w => {" <> ".join(done)} <> w, B.ins({before(c, e)}, {c}, {e}, Nil{{}}, u => G.insert(full, {c}, Nil{{}})), two({"" if c == q else "Bool.not("}{before(c, e)}{"" if c == q else ")"}, $St, {p}, {q}), {term})' if done else term))
            else:
                put(f'{ind}push_{"two" if c == q else "back"}({before(c, e)}, full, {p}, {q}, {tail[0]}, {c}{tail[0]})')
            return
    put(f'{ind}{{==}}')


mark = len(O)
law('low_first', True)
law('high_last', False)
extra = []
main, O[mark:] = O[mark:], []
# c goes into [e, z] where z sorts after c
put('''def push_two(b: Bool, +full: Nat, +p: $St, +q: $St, +z: $St, +h: {G.before(full, q, z) $T}) -> {B.ins(b, q, p, [z], u => G.insert(full, q, [z])) == List.append(&2, $St, two(b, $St, p, q), [z]) : $Ls}:
  match b:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Bool, G.before(full, q, z), True{}, h) : {p <> B.ins(_, q, z, Nil{}, u => G.insert(full, q, Nil{})) == [p, q, z] : $Ls}
      {==}

def push_back(b: Bool, +full: Nat, +p: $St, +q: $St, +z: $St, +h: {G.before(full, p, z) $T}) -> {B.ins(b, p, q, [z], u => G.insert(full, p, [z])) == List.append(&2, $St, two(Bool.not(b), $St, p, q), [z]) : $Ls}:
  match b:
    case True{}:
      {==}
    case False{}:
      %Equal.sym(Bool, G.before(full, p, z), True{}, h) : {q <> B.ins(_, p, z, Nil{}, u => G.insert(full, p, Nil{})) == [q, p, z] : $Ls}
      {==}
''')
for (name, o, a, b, c, fixed, p, q, low) in late:
    hyp = ', '.join(f'+{m}{n}: {{{before(m, n)} {"$T" if v else "$F"}}}' for (m, n), v in fixed.items())
    t = 'w' if b == q else 'Bool.not(w)'
    goal = lambda w: (f'x <> two({t.replace("w", w)}, $St, y, z)' if low else f'List.append(&2, $St, two({t.replace("w", w)}, $St, x, y), [z])')
    put(f'def {name}_{o}(w: Bool, +full: Nat, +x: $St, +y: $St, +z: $St, {hyp}) ->\n    {{G.insert(full, {c}, B.ins(w, {b}, {a}, Nil{{}}, u => G.insert(full, {b}, Nil{{}}))) == {goal("w")} : $Ls}}:')
    put('  match w:')
    for v in ('True', 'False'):
        put(f'    case {v}{{}}:')
        finish([], [b, a] if v == 'True' else [a, b], c, fixed, goal(v + '{}'), p, q, '      ', low)
    put('')
O.extend(main)
text = '\n'.join(O)
i = text.index('def head_two')
j = text.index('def push_two')
print(text[:i] + text[j:])
