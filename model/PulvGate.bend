import Base
import ./Blocks.bend as B
import ./FourRuns.bend as Fo
import ./Game.bend as Game

# A sorter or gate with a neighbour on each side finds the same four, whatever
# order the game lists them in. For any print. Written by explore/pulver/proof/pre.py from gate.src.

def way(to: Nat, d: Game.Rot) -> B.Way:
  B.Way{to, d}


def case_w(k: Fo.Three, +w: Nat, +e: Nat, +n: Nat, +s: Nat) -> {B.four(way(w, Game.West{}) <> Fo.three(k, way(e, Game.East{}), way(n, Game.North{}), way(s, Game.South{}))) == B.Four{Some{e}, Some{n}, Some{w}, Some{s}} : B.Four}:
  match k:
    case Fo.H1{o}:
      match o:
        case Fo.T12{}:
          {==}
        case Fo.T21{}:
          {==}
    case Fo.H2{o}:
      match o:
        case Fo.T12{}:
          {==}
        case Fo.T21{}:
          {==}
    case Fo.H3{o}:
      match o:
        case Fo.T12{}:
          {==}
        case Fo.T21{}:
          {==}

def first_w(+cs: +List<Nat>, +w: Nat, +e: Nat, +n: Nat, +s: Nat, p: &k:Fo.Three -> {B.permute(cs, [way(e, Game.East{}), way(n, Game.North{}), way(s, Game.South{})]) == Fo.three(k, way(e, Game.East{}), way(n, Game.North{}), way(s, Game.South{})) : +List<B.Way>}) ->
    {B.four(way(w, Game.West{}) <> B.permute(cs, [way(e, Game.East{}), way(n, Game.North{}), way(s, Game.South{})])) == B.Four{Some{e}, Some{n}, Some{w}, Some{s}} : B.Four}:
  (+k, q) = p
  %Equal.sym(+List<B.Way>, B.permute(cs, [way(e, Game.East{}), way(n, Game.North{}), way(s, Game.South{})]), Fo.three(k, way(e, Game.East{}), way(n, Game.North{}), way(s, Game.South{})), q) : {B.four(way(w, Game.West{}) <> _) == B.Four{Some{e}, Some{n}, Some{w}, Some{s}} : B.Four}
  case_w(k, w, e, n, s)

def case_e(k: Fo.Three, +w: Nat, +e: Nat, +n: Nat, +s: Nat) -> {B.four(way(e, Game.East{}) <> Fo.three(k, way(w, Game.West{}), way(n, Game.North{}), way(s, Game.South{}))) == B.Four{Some{e}, Some{n}, Some{w}, Some{s}} : B.Four}:
  match k:
    case Fo.H1{o}:
      match o:
        case Fo.T12{}:
          {==}
        case Fo.T21{}:
          {==}
    case Fo.H2{o}:
      match o:
        case Fo.T12{}:
          {==}
        case Fo.T21{}:
          {==}
    case Fo.H3{o}:
      match o:
        case Fo.T12{}:
          {==}
        case Fo.T21{}:
          {==}

def first_e(+cs: +List<Nat>, +w: Nat, +e: Nat, +n: Nat, +s: Nat, p: &k:Fo.Three -> {B.permute(cs, [way(w, Game.West{}), way(n, Game.North{}), way(s, Game.South{})]) == Fo.three(k, way(w, Game.West{}), way(n, Game.North{}), way(s, Game.South{})) : +List<B.Way>}) ->
    {B.four(way(e, Game.East{}) <> B.permute(cs, [way(w, Game.West{}), way(n, Game.North{}), way(s, Game.South{})])) == B.Four{Some{e}, Some{n}, Some{w}, Some{s}} : B.Four}:
  (+k, q) = p
  %Equal.sym(+List<B.Way>, B.permute(cs, [way(w, Game.West{}), way(n, Game.North{}), way(s, Game.South{})]), Fo.three(k, way(w, Game.West{}), way(n, Game.North{}), way(s, Game.South{})), q) : {B.four(way(e, Game.East{}) <> _) == B.Four{Some{e}, Some{n}, Some{w}, Some{s}} : B.Four}
  case_e(k, w, e, n, s)

def case_n(k: Fo.Three, +w: Nat, +e: Nat, +n: Nat, +s: Nat) -> {B.four(way(n, Game.North{}) <> Fo.three(k, way(w, Game.West{}), way(e, Game.East{}), way(s, Game.South{}))) == B.Four{Some{e}, Some{n}, Some{w}, Some{s}} : B.Four}:
  match k:
    case Fo.H1{o}:
      match o:
        case Fo.T12{}:
          {==}
        case Fo.T21{}:
          {==}
    case Fo.H2{o}:
      match o:
        case Fo.T12{}:
          {==}
        case Fo.T21{}:
          {==}
    case Fo.H3{o}:
      match o:
        case Fo.T12{}:
          {==}
        case Fo.T21{}:
          {==}

def first_n(+cs: +List<Nat>, +w: Nat, +e: Nat, +n: Nat, +s: Nat, p: &k:Fo.Three -> {B.permute(cs, [way(w, Game.West{}), way(e, Game.East{}), way(s, Game.South{})]) == Fo.three(k, way(w, Game.West{}), way(e, Game.East{}), way(s, Game.South{})) : +List<B.Way>}) ->
    {B.four(way(n, Game.North{}) <> B.permute(cs, [way(w, Game.West{}), way(e, Game.East{}), way(s, Game.South{})])) == B.Four{Some{e}, Some{n}, Some{w}, Some{s}} : B.Four}:
  (+k, q) = p
  %Equal.sym(+List<B.Way>, B.permute(cs, [way(w, Game.West{}), way(e, Game.East{}), way(s, Game.South{})]), Fo.three(k, way(w, Game.West{}), way(e, Game.East{}), way(s, Game.South{})), q) : {B.four(way(n, Game.North{}) <> _) == B.Four{Some{e}, Some{n}, Some{w}, Some{s}} : B.Four}
  case_n(k, w, e, n, s)

def case_s(k: Fo.Three, +w: Nat, +e: Nat, +n: Nat, +s: Nat) -> {B.four(way(s, Game.South{}) <> Fo.three(k, way(w, Game.West{}), way(e, Game.East{}), way(n, Game.North{}))) == B.Four{Some{e}, Some{n}, Some{w}, Some{s}} : B.Four}:
  match k:
    case Fo.H1{o}:
      match o:
        case Fo.T12{}:
          {==}
        case Fo.T21{}:
          {==}
    case Fo.H2{o}:
      match o:
        case Fo.T12{}:
          {==}
        case Fo.T21{}:
          {==}
    case Fo.H3{o}:
      match o:
        case Fo.T12{}:
          {==}
        case Fo.T21{}:
          {==}

def first_s(+cs: +List<Nat>, +w: Nat, +e: Nat, +n: Nat, +s: Nat, p: &k:Fo.Three -> {B.permute(cs, [way(w, Game.West{}), way(e, Game.East{}), way(n, Game.North{})]) == Fo.three(k, way(w, Game.West{}), way(e, Game.East{}), way(n, Game.North{})) : +List<B.Way>}) ->
    {B.four(way(s, Game.South{}) <> B.permute(cs, [way(w, Game.West{}), way(e, Game.East{}), way(n, Game.North{})])) == B.Four{Some{e}, Some{n}, Some{w}, Some{s}} : B.Four}:
  (+k, q) = p
  %Equal.sym(+List<B.Way>, B.permute(cs, [way(w, Game.West{}), way(e, Game.East{}), way(n, Game.North{})]), Fo.three(k, way(w, Game.West{}), way(e, Game.East{}), way(n, Game.North{})), q) : {B.four(way(s, Game.South{}) <> _) == B.Four{Some{e}, Some{n}, Some{w}, Some{s}} : B.Four}
  case_s(k, w, e, n, s)

# The neighbours in the order west, east, north, south, or in any other.
law gate_four:
  for cs: +List<Nat>
  for +w: Nat
  for +e: Nat
  for +n: Nat
  for +s: Nat
  {B.four(B.permute(cs, [way(w, Game.West{}), way(e, Game.East{}), way(n, Game.North{}), way(s, Game.South{})])) == B.Four{Some{e}, Some{n}, Some{w}, Some{s}} : B.Four}

def gate_four(cs, w, e, n, s):
  match cs:
    case Nil{}:
      {==}
    case Con{0n, +r}:
      first_w(r, w, e, n, s, Fo.permute_three(r, way(e, Game.East{}), way(n, Game.North{}), way(s, Game.South{})))
    case Con{1n, +r}:
      first_e(r, w, e, n, s, Fo.permute_three(r, way(w, Game.West{}), way(n, Game.North{}), way(s, Game.South{})))
    case Con{2n, +r}:
      first_n(r, w, e, n, s, Fo.permute_three(r, way(w, Game.West{}), way(e, Game.East{}), way(s, Game.South{})))
    case Con{3n+j, +r}:
      first_s(r, w, e, n, s, Fo.permute_three(r, way(w, Game.West{}), way(e, Game.East{}), way(n, Game.North{})))
