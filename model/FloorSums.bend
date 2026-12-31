import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Rate.bend as Rate

# Sums compared by counting. A sum is a tree over places of a list of numbers.
# If A and Y together hold no number more often than B and X do, and X <= Y,
# then A <= B: `by`. The counting is a computation ({==}).

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

type Sum is Data:
  O{}
  V{i: Nat}
  P{a: Sum, b: Sum}

def at(xs: +List<Nat>, i: Nat) -> Nat:
  match xs i:
    case Nil{} i:
      0n
    case Con{x, r} 0n:
      x
    case Con{x, r} 1n+p:
      at(r, p)

def value(s: Sum, +xs: +List<Nat>) -> Nat:
  match s:
    case O{}:
      0n
    case V{i}:
      at(xs, i)
    case P{a, b}:
      Nat.add(value(a, xs), value(b, xs))

# How often each place occurs, as a list of n numbers.
def bump(cs: +List<Nat>, i: Nat) -> +List<Nat>:
  match cs i:
    case Nil{} 0n:
      Con{1n, Nil{}}
    case Nil{} 1n+p:
      0n <> bump(Nil{}, p)
    case Con{c, r} 0n:
      Con{1n+c, r}
    case Con{c, r} 1n+p:
      c <> bump(r, p)

def count(s: Sum, acc: +List<Nat>) -> +List<Nat>:
  match s:
    case O{}:
      acc
    case V{i}:
      bump(acc, i)
    case P{a, b}:
      count(a, count(b, acc))

def dot(cs: +List<Nat>, xs: +List<Nat>) -> Nat:
  match cs xs:
    case Nil{} xs:
      0n
    case Con{c, r} Nil{}:
      0n
    case Con{c, r} Con{x, s}:
      Nat.add(Nat.mul(c, x), dot(r, s))

def under(cs: +List<Nat>, ds: +List<Nat>) -> Bool:
  match cs ds:
    case Nil{} ds:
      True{}
    case Con{c, r} Nil{}:
      Nat.is_eq(c, 0n) && under(r, Nil{})
    case Con{c, r} Con{d, s}:
      Nat.is_le(c, d) && under(r, s)

def zero_dot(cs: +List<Nat>, xs: +List<Nat>, +y: Yes(under(cs, Nil{}))) -> {dot(cs, xs) == 0n : Nat}:
  match cs xs:
    case Nil{} xs:
      {==}
    case Con{c, r} Nil{}:
      {==}
    case Con{0n, +r} Con{x, +s}:
      zero_dot(r, s, y)
    case Con{1n+c, r} Con{x, s}:
      Empty.absurd({dot(Con{1n+c, r}, x <> s) == 0n : Nat}, M.clash(y))

def dot_le(cs: +List<Nat>, ds: +List<Nat>, xs: +List<Nat>, +y: Yes(under(cs, ds))) -> Yes(Nat.is_le(dot(cs, xs), dot(ds, xs))):
  match cs ds xs:
    case Nil{} +ds +xs:
      A.zero_le(dot(ds, xs))
    case Con{+c, +r} Nil{} +xs:
      A.le_of_eq(dot(c <> r, xs), 0n, zero_dot(c <> r, xs, y))
    case Con{c, r} Con{d, s} Nil{}:
      {==}
    case Con{+c, +r} Con{+d, +s} Con{+x, +t}:
      A.add_le_add(Nat.mul(c, x), Nat.mul(d, x), dot(r, t), dot(s, t), A.mul_le_mul_r(c, d, x, M.left(Nat.is_le(c, d), under(r, s), y)), dot_le(r, s, t, M.right(Nat.is_le(c, d), under(r, s), y)))

def swap(+a: Nat, +b: Nat, +c: Nat) -> {Nat.add(a, Nat.add(b, c)) == Nat.add(b, Nat.add(a, c)) : Nat}:
  %A.add_assoc(a, b, c) : {_ == Nat.add(b, Nat.add(a, c)) : Nat}
  %A.add_assoc(b, a, c) : {Nat.add(Nat.add(a, b), c) == _ : Nat}
  Equal.cong(Nat, Nat, z => Nat.add(z, c), Nat.add(a, b), Nat.add(b, a), A.add_comm(a, b))

def bump_nil(i: Nat, xs: +List<Nat>) -> {dot(bump(Nil{}, i), xs) == at(xs, i) : Nat}:
  match i xs:
    case 0n Nil{}:
      {==}
    case 0n Con{+x, s}:
      Equal.trans(Nat, Nat.add(Nat.add(x, 0n), 0n), Nat.add(x, 0n), x, A.add_zero(Nat.add(x, 0n)), A.add_zero(x))
    case 1n+p Nil{}:
      {==}
    case 1n+p Con{x, s}:
      bump_nil(p, s)

def bump_dot(cs: +List<Nat>, i: Nat, xs: +List<Nat>) -> {dot(bump(cs, i), xs) == Nat.add(at(xs, i), dot(cs, xs)) : Nat}:
  match cs i xs:
    case Nil{} +i +xs:
      %Equal.sym(Nat, Nat.add(at(xs, i), 0n), at(xs, i), A.add_zero(at(xs, i))) : {dot(bump(Nil{}, i), xs) == _ : Nat}
      bump_nil(i, xs)
    case Con{c, r} 0n Nil{}:
      {==}
    case Con{+c, +r} 0n Con{+x, +s}:
      A.add_assoc(x, Nat.mul(c, x), dot(r, s))
    case Con{c, r} 1n+p Nil{}:
      {==}
    case Con{+c, +r} 1n++p Con{+x, +s}:
      %swap(Nat.mul(c, x), at(s, p), dot(r, s)) : {Nat.add(Nat.mul(c, x), dot(bump(r, p), s)) == _ : Nat}
      Equal.cong(Nat, Nat, z => Nat.add(Nat.mul(c, x), z), dot(bump(r, p), s), Nat.add(at(s, p), dot(r, s)), bump_dot(r, p, s))

def count_dot(s: Sum, +acc: +List<Nat>, +xs: +List<Nat>) -> {dot(count(s, acc), xs) == Nat.add(value(s, xs), dot(acc, xs)) : Nat}:
  match s:
    case O{}:
      {==}
    case V{+i}:
      bump_dot(acc, i, xs)
    case P{+a, +b}:
      Equal.trans(Nat, dot(count(a, count(b, acc)), xs), Nat.add(value(a, xs), dot(count(b, acc), xs)), Nat.add(Nat.add(value(a, xs), value(b, xs)), dot(acc, xs)),
        count_dot(a, count(b, acc), xs),
        Equal.trans(Nat, Nat.add(value(a, xs), dot(count(b, acc), xs)), Nat.add(value(a, xs), Nat.add(value(b, xs), dot(acc, xs))), Nat.add(Nat.add(value(a, xs), value(b, xs)), dot(acc, xs)),
          Equal.cong(Nat, Nat, z => Nat.add(value(a, xs), z), dot(count(b, acc), xs), Nat.add(value(b, xs), dot(acc, xs)), count_dot(b, acc, xs)),
          Equal.sym(Nat, Nat.add(Nat.add(value(a, xs), value(b, xs)), dot(acc, xs)), Nat.add(value(a, xs), Nat.add(value(b, xs), dot(acc, xs))), A.add_assoc(value(a, xs), value(b, xs), dot(acc, xs)))))

def counted(+s: Sum, +xs: +List<Nat>) -> {dot(count(s, Nil{}), xs) == value(s, xs) : Nat}:
  Equal.trans(Nat, dot(count(s, Nil{}), xs), Nat.add(value(s, xs), 0n), value(s, xs), count_dot(s, Nil{}, xs), A.add_zero(value(s, xs)))

# Plain: no number occurs more often in a than in b.
def plain(+xs: +List<Nat>, +a: Sum, +b: Sum, +c: Yes(under(count(a, Nil{}), count(b, Nil{})))) -> Yes(Nat.is_le(value(a, xs), value(b, xs))):
  %counted(a, xs) : Yes(Nat.is_le(_, value(b, xs)))
  %counted(b, xs) : Yes(Nat.is_le(dot(count(a, Nil{}), xs), _))
  dot_le(count(a, Nil{}), count(b, Nil{}), xs, c)

def by(+xs: +List<Nat>, +a: Sum, +b: Sum, +x: Sum, +y: Sum, +c: Yes(under(count(P{y, a}, Nil{}), count(P{x, b}, Nil{}))), +h: Yes(Nat.is_le(value(x, xs), value(y, xs)))) -> Yes(Nat.is_le(value(a, xs), value(b, xs))):
  Rate.le_add_cancel(value(y, xs), value(a, xs), value(b, xs),
    A.le_trans(Nat.add(value(y, xs), value(a, xs)), Nat.add(value(x, xs), value(b, xs)), Nat.add(value(y, xs), value(b, xs)),
      plain(xs, P{y, a}, P{x, b}, c), A.add_le_add_r(value(x, xs), value(y, xs), value(b, xs), h)))
