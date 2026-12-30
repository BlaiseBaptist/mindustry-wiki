#!/usr/bin/env python3
"""Looks for a trail (model/LastSplit.bend) in every candidate of a list. This computes; it proves nothing.

usage: BEND=.../bend trails.py LIST FIRST COUNT OUT [SEED]
Each line of OUT starts with the trail (blocks and lucks) or "none". With a SEED the design is also shuffled,
mirrored or turned, as in cases.py.
"""
import os, re, subprocess, sys
import cases
SEARCH = '''
type Hop is Data:
  Hop{at: Nat, code: Nat}

def pull(ws: +List<B.Way>, c: Nat, acc: +List<B.Way>) -> +List<B.Way>:
  match ws c:
    case Nil{} c:
      Nil{}
    case Con{w, r} 0n:
      w <> List.reverse.go(&2, B.Way, acc, r)
    case Con{w, r} 1n+k:
      pull(r, k, w <> acc)

def turned(p: Maybe<&2, B.Part>, c: Nat) -> Maybe<&2, B.Part>:
  match p:
    case Some{B.Hub{near}}:
      Some{B.Hub{pull(near, c, Nil{})}}
    case Some{B.Span{a, b, to, open, near}}:
      Some{B.Span{a, b, to, open, pull(near, c, Nil{})}}
    case o:
      o

def either(a: Maybe<&2, +List<Hop>>, b: Unit -> Maybe<&2, +List<Hop>>) -> Maybe<&2, +List<Hop>>:
  match a:
    case Some{x}:
      Some{x}
    case None{}:
      b(Unit{})

def put(i: Nat, c: Nat, r: Maybe<&2, +List<Hop>>) -> Maybe<&2, +List<Hop>>:
  match r:
    case Some{x}:
      Some{Hop{i, c} <> x}
    case None{}:
      None{}

def ats(h: +List<Hop>) -> +List<Nat>:
  match h:
    case Nil{}:
      Nil{}
    case Con{Hop{a, c}, r}:
      a <> ats(r)

def guard(b: Bool, r: Unit -> Maybe<&2, +List<Hop>>) -> Maybe<&2, +List<Hop>>:
  match b:
    case True{}:
      r(Unit{})
    case False{}:
      None{}

# mode 0: trail from i; mode 1: tries the pair number k (code * n + end).
def seek(fuel: Nat, k: Nat, +parts: +List<B.Part>, +n: Nat, +i: Nat, +seen: +List<Nat>) -> Maybe<&2, +List<Hop>>:
  match fuel k:
    case 0n k:
      None{}
    case 1n++f 0n:
      None{}
    case 1n++f 1n++m:
      +c = Nat.div(m, n)
      +j = Nat.mod(m, n)
      either(guard(Bool.not(B.has_nat(seen, j)) && S.hands(60n, parts, turned(List.get(&2, B.Part, parts, i), c), i, j), u =>
        put(i, c, either(guard(S.leads([j], 60n, parts), v => Some{[Hop{j, 0n}]}), v => seek(f, Nat.mul(4n, n), parts, n, j, j <> seen)))),
        u => seek(1n+f, m, parts, n, i, seen))

def rows(n: Nat, +i: Nat, +h: +List<Hop>) -> +List<B.Row>:
  match n:
    case 0n:
      Nil{}
    case 1n+m:
      B.Row{code(h, i)} <> rows(m, 1n+i, h)

def code(h: +List<Hop>, +i: Nat) -> +List<Nat>:
  match h:
    case Nil{}:
      Nil{}
    case Con{Hop{a, c}, r}:
      pick(Nat.is_eq(a, i), c, code(r, i))

def pick(b: Bool, c: Nat, r: +List<Nat>) -> +List<Nat>:
  match b:
    case True{}:
      [c]
    case False{}:
      r

def ok(+d: B.Design, +k: Nat, h: Maybe<&2, +List<Hop>>) -> Maybe<&2, +List<Hop>>:
  match h:
    case None{}:
      None{}
    case Some{+x}:
      guard(S.rushed(d, S.Trail{B.Luck{rows(40n, 0n, x), Nil{}}, k, ats(x)}), u => Some{x})

def from(+d: B.Design, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +k: Nat, m: Nat) -> Maybe<&2, +List<Hop>>:
  match m:
    case 0n:
      None{}
    case 1n++j:
      either(guard(S.fed_first(List.get(&2, B.Feed, feeds, k), parts, 39n, j), u =>
        ok(d, k, seek(DEPTH, Nat.mul(4n, List.length(&2, B.Part, parts)), parts, List.length(&2, B.Part, parts), j, [j]))), u => from(d, parts, feeds, k, j))

def trail(+d: B.Design, +m: B.Plant) -> Maybe<&2, +List<Hop>>:
  +n = List.length(&2, B.Part, S.parts_of(m))
  either(from(d, S.parts_of(m), S.feeds_of(m), 0n, n), u => either(from(d, S.parts_of(m), S.feeds_of(m), 1n, n), v => either(from(d, S.parts_of(m), S.feeds_of(m), 2n, n), w => from(d, S.parts_of(m), S.feeds_of(m), 3n, n))))

def all(ds: +List<B.Design>) -> +List<Maybe<&2, +List<Hop>>>:
  match ds:
    case Nil{}:
      Nil{}
    case Con{+d, r}:
      either(tries(d, DEPTHS), u => None{}) <> all(r)
'''

# Shorter trails first: one search for each length.
def source(designs):
    parts = []
    s = SEARCH
    a = s.index('def from('); b = s.index('def all('); base = s[:a]; tail = s[a:b]
    # Bend wants definitions before their use.
    i = base.index('def rows('); j = base.index('def code('); k = base.index('def pick('); l = base.index('def ok(')
    base = base[:i] + base[k:l] + base[j:k] + base[i:j] + base[l:]
    for n in range(1, 8):
        t = tail.replace('def from(', f'def from{n}(').replace('from(d', f'from{n}(d').replace('def trail(', f'def trail{n}(').replace('DEPTH', f'{n}n')
        base += t
    call = 'None{}'
    for n in range(7, 0, -1): call = f'either(trail{n}(d, m), u{n} => {call})'
    base += f'def tries(+d: B.Design) -> Maybe<&2, +List<Hop>>:\n  +m = B.compile(S.job_of(d, B.Luck{{Nil{{}}, Nil{{}}}}))\n  {call}\n\n'
    base += s[b:].replace('either(tries(d, DEPTHS), u => None{})', 'tries(d)')
    return cases.HEAD + 'import ../../model/LastSplit.bend as S\n' + base + '\ndef main() -> +List<Maybe<&2, +List<Hop>>>:\n  all([' + ',\n    '.join(designs) + '])\n'

if __name__ == '__main__':
    path, first, count, out = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4]
    seed = sys.argv[5] if len(sys.argv) > 5 else None
    ls = cases.unique(path)[first:first+count]; here = os.path.dirname(os.path.abspath(__file__)); f = f'{here}/trails_{first}.bend'
    open(f,'w').write(source([cases.changed(l, seed) for l in ls])); exe = os.path.abspath(out) + '.exe'
    r = subprocess.run([os.environ['BEND'], f, '-o', exe], capture_output=True, text=True); os.remove(f)
    if not os.path.exists(exe): sys.exit((r.stdout+r.stderr)[-3000:])
    r = subprocess.run([exe], capture_output=True, text=True); os.remove(exe)
    got = re.findall(r'None\{\}|Some\{\[.*?\]\}', r.stdout.replace('\n', ' '))
    if len(got) != len(ls): sys.exit((r.stdout+r.stderr)[-3000:])
    with open(out,'w') as o:
        for g, l in zip(got, ls):
            hs = re.findall(r'Hop\{(\d+)n?, (\d+)n?\}', g)
            o.write((' '.join(f'{a}:{c}' for a,c in hs) or 'none').ljust(40) + ' ' + l)
