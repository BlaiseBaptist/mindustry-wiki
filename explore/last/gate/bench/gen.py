import sys
n=int(sys.argv[1])
open(f'b{n}.bend','w').write(f'''import Base

type C is Data:
  S{{a: Nat, b: Nat, p: Nat}}
  T{{x: Bool, k: Nat}}

def upd(c: C) -> C:
  match c:
    case S{{a, b, p}}:
      S{{a, b, 1n+p}}
    case T{{x, k}}:
      T{{Bool.not(x), 1n+k}}

def pickc(b: Bool, x: C, y: C) -> C:
  match b:
    case True{{}}:
      x
    case False{{}}:
      y

def fix(c: C) -> C:
  match c:
    case S{{+a, +b, +p}}:
      pickc(Nat.is_lt(p, 40n), S{{a, b, p}}, S{{a, b, 0n}})
    case T{{+x, +k}}:
      pickc(Nat.is_lt(k, 12n), T{{x, k}}, T{{x, 0n}})

def at(xs: +List<C>, i: Nat) -> +List<C>:
  match xs i:
    case Nil{{}} i:
      Nil{{}}
    case Con{{c, r}} 0n:
      fix(upd(c)) <> r
    case Con{{c, r}} 1n+j:
      c <> at(r, j)

def round(+ks: +List<Nat>, xs: +List<C>) -> +List<C>:
  match ks:
    case Nil{{}}:
      xs
    case Con{{i, r}}:
      round(r, at(xs, i))

def go(n: Nat, +ks: +List<Nat>, xs: +List<C>) -> +List<C>:
  match n:
    case 0n:
      xs
    case 1n+m:
      go(m, ks, round(ks, xs))

def first(xs: +List<C>) -> Nat:
  match xs:
    case Con{{S{{a, b, p}}, r}}:
      p
    case _:
      99n

def start() -> +List<C>:
  [S{{0n,0n,0n}}, T{{True{{}},3n}}, S{{1n,2n,0n}}, T{{True{{}},0n}}, S{{0n,5n,0n}}, T{{True{{}},0n}}, S{{0n,0n,0n}}, T{{False{{}},0n}}, S{{3n,0n,0n}}, T{{True{{}},0n}}]

def test() -> {{first(go({n}n, [3n,1n,4n,0n,5n,9n,2n,6n,8n,7n], start())) == {n%40}n : Nat}}:
  {{==}}
''')
