import Base
import ../../Generate.bend as G
import ../../Probe.bend as Probe
import ../../model/Arith.bend as A
import ../../model/Scores.bend as S

def both(-P: Type, -R: Type, p: G.decide(P), r: G.decide(R)) -> G.decide(P & R):
  match p:
    case Inl{x}:
      match r:
        case Inl{y}:
          Inl{(x, y)}
        case Inr{no}:
          Inr{z => no(Pair.snd(P, R, z))}
    case Inr{no}:
      Inr{z => no(Pair.fst(P, R, z))}

# n copies of width w supply t together; a copy costs its width plus height.
def Supply(t: Nat, n: Nat, +w: Nat, h: Nat, c0: Nat) -> Type:
  {Nat.mul(n, w) == t : Nat} & {Nat.add(w, h) == c0 : Nat}

def supply(+t: Nat, +n: Nat, +w: Nat, +h: Nat, +c0: Nat) -> G.decide(Supply(t, n, w, h, c0)):
  both({Nat.mul(n, w) == t : Nat}, {Nat.add(w, h) == c0 : Nat},
    A.dec_eq(Nat.mul(n, w), t), A.dec_eq(Nat.add(w, h), c0))

def Six(n: Nat, w: Nat, h: Nat, c0: Nat) -> Type:
  Supply(6n, n, w, h, c0)

def six(n: Nat, w: Nat, h: Nat, c0: Nat) -> G.decide(Six(n, w, h, c0)):
  supply(6n, n, w, h, c0)

def Seven(n: Nat, w: Nat, h: Nat, c0: Nat) -> Type:
  Supply(7n, n, w, h, c0)

def seven(n: Nat, w: Nat, h: Nat, c0: Nat) -> G.decide(Seven(n, w, h, c0)):
  supply(7n, n, w, h, c0)

# Six again, but any copy count except two.
def Other(+n: Nat, w: Nat, h: Nat, c0: Nat) -> Type:
  {Nat.is_eq(n, 2n) == False{} : Bool} & Six(n, w, h, c0)

def is_false(b: Bool) -> G.decide({b == False{} : Bool}):
  match b:
    case False{}:
      Inl{{==}}
    case True{}:
      Inr{e => A.true_false(e)}

def other(+n: Nat, w: Nat, h: Nat, c0: Nat) -> G.decide(Other(n, w, h, c0)):
  both({Nat.is_eq(n, 2n) == False{} : Bool}, Six(n, w, h, c0),
    is_false(Nat.is_eq(n, 2n)), six(n, w, h, c0))

def NotTwo(n: Nat, w: Nat, h: Nat, c0: Nat) -> Type:
  Other(n, w, h, c0)

def not_two(n: Nat, w: Nat, h: Nat, c0: Nat) -> G.decide(NotTwo(n, w, h, c0)):
  other(n, w, h, c0)

def Pairs(n: Nat, w: Nat, h: Nat, c0: Nat) -> Type:
  {n == 2n : Nat}

def pairs(n: Nat, w: Nat, h: Nat, c0: Nat) -> G.decide(Pairs(n, w, h, c0)):
  A.dec_eq(n, 2n)

def view(-Q: Nat -> Nat -> Nat -> Nat -> Type, -a: Nat, -c: Nat,
  d: G.decide(S.Score(Q, a, c))) -> List<&2, Nat>:
  match d:
    case Inl{(n, (w, (h, (c0, rest))))}:
      [n, w, h, c0]
    case Inr{no}:
      []

def two_copies() -> {view(Six, 12n, 10n, S.decide(~Six, ~six, 12n, 10n)) ==
    [2n, 3n, 2n, 5n] : List<&2, Nat>}:
  {==}

def only_two_copies() -> {view(NotTwo, 12n, 10n, S.decide(~NotTwo, ~not_two, 12n, 10n)) ==
    [] : List<&2, Nat>}:
  {==}

def refuted() -> {view(Six, 12n, 9n, S.decide(~Six, ~six, 12n, 9n)) == [] : List<&2, Nat>}:
  {==}

def no_area() -> {view(Six, 0n, 0n, S.decide(~Six, ~six, 0n, 0n)) == [] : List<&2, Nat>}:
  {==}

def prime() -> {view(Seven, 7n, 8n, S.decide(~Seven, ~seven, 7n, 8n)) ==
    [1n, 7n, 1n, 8n] : List<&2, Nat>}:
  {==}

def prime_refuted() -> {view(Six, 7n, 8n, S.decide(~Six, ~six, 7n, 8n)) == [] : List<&2, Nat>}:
  {==}

def free() -> {view(Pairs, 6n, 0n, S.decide(~Pairs, ~pairs, 6n, 0n)) ==
    [2n, 1n, 3n, 0n] : List<&2, Nat>}:
  {==}

# An odd area has no two-copy split.
def odd() -> {view(Pairs, 7n, 0n, S.decide(~Pairs, ~pairs, 7n, 0n)) == [] : List<&2, Nat>}:
  {==}

# The decision has the shape Generate.row asks for.
def query(a: Nat, c: Nat) -> G.decide(S.Score(Six, a, c)):
  S.decide(~Six, ~six, a, c)

def zero_area(-c: Nat, s: S.Score(Six, 0n, c)) -> Empty:
  (+n, (+w, (+h, (c0, (+pos, (solid, (area, rest))))))) = s
  A.lt_not_le(0n, n, pos, Pair.fst({Nat.is_le(n, 0n) == True{} : Bool},
    {Nat.is_le(w, 0n) == True{} : Bool} & {Nat.is_le(h, 0n) == True{} : Bool},
    S.bounds(0n, n, w, h, pos, solid, area)))

def row_zero() -> G.outcome(c => S.Score(Six, 0n, Probe.index(c, 0n))):
  G.row(~Unit, ~(r => a => c => S.Score(Six, a, c)), ~(r => query), Unit{}, 0n, 0n, 0n, c => s => zero_area(Probe.index(c, 1n), s))
