import Base
import ./Machine.bend as M

# Two neighbours of a list change places, and so do their numbers.
# What is at place k of xs is at place no(z, k) of at(z, xs), if xs has places z and z + 1.

def no(z: Nat, k: Nat) -> Nat:
  match z k:
    case 0n 0n:
      1n
    case 0n 1n:
      0n
    case 0n 2n+k:
      2n+k
    case 1n+z 0n:
      0n
    case 1n+z 1n+k:
      1n+no(z, k)

def at(z: Nat, -A: Data, xs: +List<A>) -> +List<A>:
  match z xs:
    case 0n Con{a, Con{b, r}}:
      b <> a <> r
    case 0n xs:
      xs
    case 1n+z Nil{}:
      Nil{}
    case 1n+z Con{a, r}:
      a <> at(z, A, r)

# xs has places z and z + 1.
def fits(z: Nat, -A: Data, xs: +List<A>) -> Bool:
  match z xs:
    case 0n Con{a, Con{b, r}}:
      True{}
    case 0n xs:
      False{}
    case 1n+z Nil{}:
      False{}
    case 1n+z Con{a, r}:
      fits(z, A, r)

def no_no(z: Nat, k: Nat) -> {no(z, no(z, k)) == k : Nat}:
  match z k:
    case 0n 0n:
      {==}
    case 0n 1n:
      {==}
    case 0n 2n+k:
      {==}
    case 1n+z 0n:
      {==}
    case 1n++z 1n++k:
      Equal.cong(Nat, Nat, n => 1n+n, no(z, no(z, k)), k, no_no(z, k))

def eq_no(z: Nat, a: Nat, b: Nat) -> {Nat.is_eq(no(z, a), no(z, b)) == Nat.is_eq(a, b) : Bool}:
  match z a b:
    case 0n 0n 0n:
      {==}
    case 0n 0n 1n:
      {==}
    case 0n 0n 2n+b:
      {==}
    case 0n 1n 0n:
      {==}
    case 0n 1n 1n:
      {==}
    case 0n 1n 2n+b:
      {==}
    case 0n 2n+a 0n:
      {==}
    case 0n 2n+a 1n:
      {==}
    case 0n 2n+a 2n+b:
      {==}
    case 1n+z 0n 0n:
      {==}
    case 1n+z 0n 1n+b:
      {==}
    case 1n+z 1n+a 0n:
      {==}
    case 1n+z 1n+a 1n+b:
      eq_no(z, a, b)

def get_at(z: Nat, -A: Data, xs: +List<A>, k: Nat, +h: M.Yes(fits(z, A, xs))) -> {List.get(&2, A, at(z, A, xs), no(z, k)) == List.get(&2, A, xs, k) : Maybe<&2, A>}:
  match z xs k:
    case 0n Nil{} k:
      Empty.absurd({List.get(&2, A, Nil{}, no(0n, k)) == List.get(&2, A, Nil{}, k) : Maybe<&2, A>}, M.clash(h))
    case 0n Con{+a, Nil{}} k:
      Empty.absurd({List.get(&2, A, [a], no(0n, k)) == List.get(&2, A, [a], k) : Maybe<&2, A>}, M.clash(h))
    case 0n Con{a, Con{b, r}} 0n:
      {==}
    case 0n Con{a, Con{b, r}} 1n:
      {==}
    case 0n Con{a, Con{b, r}} 2n+k:
      {==}
    case 1n+z Nil{} k:
      Empty.absurd({List.get(&2, A, Nil{}, no(1n+z, k)) == List.get(&2, A, Nil{}, k) : Maybe<&2, A>}, M.clash(h))
    case 1n+z Con{a, r} 0n:
      {==}
    case 1n+z Con{a, r} 1n+k:
      get_at(z, A, r, k, h)

def set_at(z: Nat, -A: Data, xs: +List<A>, k: Nat, +v: A, +h: M.Yes(fits(z, A, xs))) ->
    {List.set(&2, A, at(z, A, xs), no(z, k), v) == at(z, A, List.set(&2, A, xs, k, v)) : +List<A>}:
  match z xs k:
    case 0n Nil{} +k:
      Empty.absurd({List.set(&2, A, Nil{}, no(0n, k), v) == at(0n, A, List.set(&2, A, Nil{}, k, v)) : +List<A>}, M.clash(h))
    case 0n Con{+a, Nil{}} +k:
      Empty.absurd({List.set(&2, A, [a], no(0n, k), v) == at(0n, A, List.set(&2, A, [a], k, v)) : +List<A>}, M.clash(h))
    case 0n Con{a, Con{b, r}} 0n:
      {==}
    case 0n Con{a, Con{b, r}} 1n:
      {==}
    case 0n Con{a, Con{b, r}} 2n+k:
      {==}
    case 1n++z Nil{} +k:
      Empty.absurd({List.set(&2, A, Nil{}, no(1n+z, k), v) == at(1n+z, A, List.set(&2, A, Nil{}, k, v)) : +List<A>}, M.clash(h))
    case 1n+z Con{a, r} 0n:
      {==}
    case 1n++z Con{+a, +r} 1n++k:
      Equal.cong(+List<A>, +List<A>, t => a <> t, List.set(&2, A, at(z, A, r), no(z, k), v), at(z, A, List.set(&2, A, r, k, v)), set_at(z, A, r, k, v, h))

def set_fits(z: Nat, -A: Data, xs: +List<A>, k: Nat, +v: A, +h: M.Yes(fits(z, A, xs))) -> M.Yes(fits(z, A, List.set(&2, A, xs, k, v))):
  match z xs k:
    case 0n Nil{} +k:
      Empty.absurd(M.Yes(fits(0n, A, List.set(&2, A, Nil{}, k, v))), M.clash(h))
    case 0n Con{+a, Nil{}} +k:
      Empty.absurd(M.Yes(fits(0n, A, List.set(&2, A, [a], k, v))), M.clash(h))
    case 0n Con{a, Con{b, r}} 0n:
      {==}
    case 0n Con{a, Con{b, r}} 1n:
      {==}
    case 0n Con{a, Con{b, r}} 2n+k:
      {==}
    case 1n++z Nil{} +k:
      Empty.absurd(M.Yes(fits(1n+z, A, List.set(&2, A, Nil{}, k, v))), M.clash(h))
    case 1n+z Con{a, r} 0n:
      h
    case 1n+z Con{a, r} 1n+k:
      set_fits(z, A, r, k, v, h)

def len_at(z: Nat, -A: Data, xs: +List<A>) -> {List.length(&2, A, at(z, A, xs)) == List.length(&2, A, xs) : Nat}:
  match z xs:
    case 0n Nil{}:
      {==}
    case 0n Con{a, Nil{}}:
      {==}
    case 0n Con{a, Con{b, r}}:
      {==}
    case 1n+z Nil{}:
      {==}
    case 1n++z Con{a, +r}:
      Equal.cong(Nat, Nat, n => 1n+n, List.length(&2, A, at(z, A, r)), List.length(&2, A, r), len_at(z, A, r))

def at_at(z: Nat, -A: Data, xs: +List<A>) -> {at(z, A, at(z, A, xs)) == xs : +List<A>}:
  match z xs:
    case 0n Nil{}:
      {==}
    case 0n Con{a, Nil{}}:
      {==}
    case 0n Con{a, Con{b, r}}:
      {==}
    case 1n+z Nil{}:
      {==}
    case 1n++z Con{+a, +r}:
      Equal.cong(+List<A>, +List<A>, t => a <> t, at(z, A, at(z, A, r)), r, at_at(z, A, r))

def fits_at(z: Nat, -A: Data, xs: +List<A>) -> {fits(z, A, at(z, A, xs)) == fits(z, A, xs) : Bool}:
  match z xs:
    case 0n Nil{}:
      {==}
    case 0n Con{a, Nil{}}:
      {==}
    case 0n Con{a, Con{b, r}}:
      {==}
    case 1n+z Nil{}:
      {==}
    case 1n+z Con{a, r}:
      fits_at(z, A, r)

# ---- Lists of numbers ----

def nos(+z: Nat, ks: +List<Nat>) -> +List<Nat>:
  match ks:
    case Nil{}:
      Nil{}
    case Con{k, r}:
      no(z, k) <> nos(z, r)
