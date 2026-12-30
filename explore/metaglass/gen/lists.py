# Part 2c of model/FourRuns.bend: counting in the update lists (how often a block is in todo and done).
from linarith import lin, le, nat

def eq_lin(a, b, atoms):
    """A proof of {a == b : Nat} for two sums that agree as linear forms."""
    return 'A.le_antisym(%s, %s, %s, %s)' % (nat(a, atoms), nat(b, atoms), lin(a + ' <= ' + b, [], atoms), lin(b + ' <= ' + a, [], atoms))

NUMS = ['t0', 't1', 't2', 't3', 'tb', 'tl', 'd0', 'd1', 'd2', 'd3', 'db', 'dl', 'z1', 'z2', 'z3']
CLAUSES = ['t0 + d0 <= 1', '1 <= t0 + d0', 't1 + d1 + z1 <= 1', '1 <= t1 + d1 + z1', 't2 + d2 + z2 <= 1', '1 <= t2 + d2 + z2',
           't3 + d3 + z3 <= 1', '1 <= t3 + d3 + z3', 'tb + db <= 0', 'tl + dl + z1 + z2 + z3 <= 7']

def pack(xs):
    return xs[0] if len(xs) == 1 else '(%s, %s)' % (xs[0], pack(xs[1:]))

def both(xs):
    return xs[0] if len(xs) == 1 else 'M.Both(%s, %s)' % (xs[0], both(xs[1:]))

def unpack(src, names, ind):
    out = []; cur = src
    for i, n in enumerate(names[:-1]):
        nxt = names[-1] if i == len(names) - 2 else 'u%d' % i
        out.append('%s(+%s, +%s) = %s' % (ind, n, nxt, cur)); cur = nxt
    return '\n'.join(out)

def sub(clause, m):
    import re
    return re.sub(r'[a-z][a-z0-9]*', lambda g: '(' + m[g.group(0)] + ')' if g.group(0) in m else g.group(0), clause)

def cn_lemma(name, pre, post, extra=()):
    """CnN at pre (a substitution of the fifteen numbers) gives CnN at post. extra: (param text, fact text, proof name)."""
    at = {v: v for v in NUMS}
    def args(m): return ', '.join(nat(m.get(v, v), at) for v in NUMS)
    hyps = [(sub(c, pre), 'c%d' % i) for i, c in enumerate(CLAUSES)] + [(f, p) for _, f, p in extra]
    goals = [lin(sub(c, post), hyps, at) for c in CLAUSES]
    ps = ''.join(', ' + t for t, _, _ in extra)
    return f'''
def {name}({', '.join('+%s: Nat' % v for v in NUMS)}{ps}, +cn: CnN({args(pre)})) -> CnN({args(post)}):
{unpack('cn', ['c%d' % i for i in range(len(CLAUSES))], '  ')}
  {pack(goals)}
'''

def text():
    at = dict(oh='M.ones(f(h))', ox='M.ones(f(x))', cr='cf(~f, r)', ca='cf(~f, acc)', ct='cf(~f, t)', cy='cf(~f, ys)')
    t = '''
# ---- Counting in the update lists ----

def at0(x: Nat) -> Bool:
  Nat.is_eq(0n, x)

def at1(x: Nat) -> Bool:
  Nat.is_eq(1n, x)

def at2(x: Nat) -> Bool:
  Nat.is_eq(2n, x)

def at3(x: Nat) -> Bool:
  Nat.is_eq(3n, x)

def big(x: Nat) -> Bool:
  Nat.is_le(8n, x)

def any(x: Nat) -> Bool:
  True{}

# How many entries of xs pass f.
def cf(~f: Nat -> Bool, xs: +List<Nat>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{x, r}:
      Nat.add(M.ones(f(x)), cf(~f, r))

def cf_app(~f: Nat -> Bool, xs: +List<Nat>, +ys: +List<Nat>) -> {cf(~f, List.append(&2, Nat, xs, ys)) == Nat.add(cf(~f, xs), cf(~f, ys)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      %Equal.sym(Nat, cf(~f, List.append(&2, Nat, r, ys)), Nat.add(cf(~f, r), cf(~f, ys)), cf_app(~f, r, ys)) :
        {Nat.add(M.ones(f(x)), _) == Nat.add(Nat.add(M.ones(f(x)), cf(~f, r)), cf(~f, ys)) : Nat}
      ''' + eq_lin('ox + (cr + cy)', '(ox + cr) + cy', at) + '''

def cf_rev(~f: Nat -> Bool, xs: +List<Nat>, +acc: +List<Nat>) -> {cf(~f, List.reverse.go(&2, Nat, xs, acc)) == Nat.add(cf(~f, xs), cf(~f, acc)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      %Equal.sym(Nat, cf(~f, List.reverse.go(&2, Nat, r, x <> acc)), Nat.add(cf(~f, r), Nat.add(M.ones(f(x)), cf(~f, acc))), cf_rev(~f, r, x <> acc)) :
        {_ == Nat.add(Nat.add(M.ones(f(x)), cf(~f, r)), cf(~f, acc)) : Nat}
      ''' + eq_lin('cr + (ox + ca)', '(ox + cr) + ca', at) + '''

def cf_swapgo(~f: Nat -> Bool, t: +List<Nat>, +h: Nat, +acc: +List<Nat>) -> {cf(~f, M.swap.go(t, h, acc)) == Nat.add(Nat.add(M.ones(f(h)), cf(~f, t)), cf(~f, acc)) : Nat}:
  match t:
    case Nil{}:
      %Equal.sym(Nat, cf(~f, List.reverse.go(&2, Nat, acc, Nil{})), Nat.add(cf(~f, acc), 0n), cf_rev(~f, acc, Nil{})) :
        {Nat.add(M.ones(f(h)), _) == Nat.add(Nat.add(M.ones(f(h)), 0n), cf(~f, acc)) : Nat}
      ''' + eq_lin('oh + (ca + 0)', '(oh + 0) + ca', at) + '''
    case Con{+x, +r}:
      %Equal.sym(Nat, cf(~f, M.swap.go(r, x, h <> acc)), Nat.add(Nat.add(M.ones(f(x)), cf(~f, r)), Nat.add(M.ones(f(h)), cf(~f, acc))), cf_swapgo(~f, r, x, h <> acc)) :
        {_ == Nat.add(Nat.add(M.ones(f(h)), Nat.add(M.ones(f(x)), cf(~f, r))), cf(~f, acc)) : Nat}
      ''' + eq_lin('(ox + cr) + (oh + ca)', '(oh + (ox + cr)) + ca', at) + '''

def cf_swap(~f: Nat -> Bool, todo: +List<Nat>) -> {cf(~f, M.swap(todo)) == cf(~f, todo) : Nat}:
  match todo:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      %Equal.sym(Nat, cf(~f, M.swap.go(t, h, Nil{})), Nat.add(Nat.add(M.ones(f(h)), cf(~f, t)), 0n), cf_swapgo(~f, t, h, Nil{})) :
        {_ == Nat.add(M.ones(f(h)), cf(~f, t)) : Nat}
      ''' + eq_lin('(oh + ct) + 0', 'oh + ct', at) + '''

def big8(j: Nat) -> M.Yes(Nat.is_le(8n, 8n+j)):
  match j:
    case 0n:
      {==}
    case 1n+k:
      {==}

# 1 for a belt that sleeps.
def zz(+n: Nat) -> Nat:
  M.ones(Nat.is_eq(n, 60n))

# t..: counts in todo, d..: in done, of the smelter, the three belts, ids past 7, and all; z: the sleeping belts.
# The smelter is listed once, a belt once unless it sleeps, and the lists stay short.
def CnN(''' + ', '.join('+%s: Nat' % v for v in NUMS) + ''') -> Data:
  ''' + both([le(c) for c in CLAUSES]) + '''

def Cn(+todo: +List<Nat>, +done: +List<Nat>, +n1: Nat, +n2: Nat, +n3: Nat) -> Data:
  CnN(cf(~at0, todo), cf(~at1, todo), cf(~at2, todo), cf(~at3, todo), cf(~big, todo), cf(~any, todo),
    cf(~at0, done), cf(~at1, done), cf(~at2, done), cf(~at3, done), cf(~big, done), cf(~any, done), zz(n1), zz(n2), zz(n3))
'''
    t += cn_lemma('cn_pop0', {'t0': '1 + t0', 'tl': '1 + tl'}, {'d0': '1 + d0', 'dl': '1 + dl'})
    t += cn_lemma('cn_move', {'tl': '1 + tl'}, {'dl': '1 + dl'})
    t += cn_lemma('cn_drop', {'tl': '1 + tl'}, {})
    t += cn_lemma('cn_flip', {v: '0' for v in NUMS[:6]}, {**{NUMS[i]: NUMS[i + 6] for i in range(6)}, **{NUMS[i + 6]: '0' for i in range(6)}})
    for k in '123':
        t += cn_lemma('cn_stay' + k, {'t' + k: '1 + t' + k, 'tl': '1 + tl'}, {'d' + k: '1 + d' + k, 'dl': '1 + dl', 'z' + k: '0'})
        t += cn_lemma('cn_gone' + k, {'t' + k: '1 + t' + k, 'tl': '1 + tl'}, {'z' + k: '1'})
        t += cn_lemma('cn_wake' + k, {}, {**{v: v + ' + 0' for v in NUMS[:6]}, 't' + k: 't%s + 1' % k, 'tl': 'tl + 1', 'z' + k: '0'}, [('+h: Le(1n, z%s)' % k, '1 <= z' + k, 'h')])
    return t

if __name__ == '__main__':
    import sys
    open(sys.argv[1], 'w').write('import Base\nimport ./Arith.bend as A\nimport ./Machine.bend as M\nimport ./Timing.bend as T\n\ndef Le(a: Nat, b: Nat) -> Data:\n  {Nat.is_le(a, b) == True{} : Bool}\n' + text())
