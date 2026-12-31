import Base
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./RandFrame.bend as Fr
import ./RandRefs.bend as F
import ./RandSide.bend as S

# What a part may point at doesn't depend on what goes on around it (Frame.others and so on).

def still(+c: Fr.Frame) -> Fr.Frame:
  Fr.Frame{Fr.side(c), Fr.own(c), Fr.parts(c), Fr.mine(c), Fr.away(c), Fr.outs(c), Nil{}, Nil{}, Nil{}, 0n, False{}, False{}}

def both(-a: Bool, -b: Bool, +x: Bool, +y: Bool, e: {a == x : Bool}, f: {b == y : Bool}) -> {(a && b) == (x && y) : Bool}:
  %Equal.sym(Bool, a, x, e) : {(_ && b) == (x && y) : Bool}
  %Equal.sym(Bool, b, y, f) : {(x && _) == (x && y) : Bool}
  {==}

def freem_still(+c: Fr.Frame, m: Maybe<&2, Nat>) -> {Fr.freem(still(c), m) == Fr.freem(c, m) : Bool}:
  match m:
    case None{}:
      {==}
    case Some{k}:
      {==}

def free4_still(+c: Fr.Frame, f: B.Four) -> {Fr.free4(still(c), f) == Fr.free4(c, f) : Bool}:
  match f:
    case B.Four{+e, +n, +w, +s}:
      both(Fr.freem(still(c), e), Fr.freem(still(c), n) && (Fr.freem(still(c), w) && Fr.freem(still(c), s)), Fr.freem(c, e), Fr.freem(c, n) && (Fr.freem(c, w) && Fr.freem(c, s)), freem_still(c, e),
        both(Fr.freem(still(c), n), Fr.freem(still(c), w) && Fr.freem(still(c), s), Fr.freem(c, n), Fr.freem(c, w) && Fr.freem(c, s), freem_still(c, n),
          both(Fr.freem(still(c), w), Fr.freem(still(c), s), Fr.freem(c, w), Fr.freem(c, s), freem_still(c, w), freem_still(c, s))))

def heard_still(near: +List<B.Way>, +c: Fr.Frame, +i: Nat) -> {Fr.heard(near, still(c), i) == Fr.heard(near, c, i) : Bool}:
  match near:
    case Nil{}:
      {==}
    case Con{B.Way{+to, +dir}, +r}:
      both(Fr.ref(c, to, i), Fr.heard(r, still(c), i), Fr.ref(c, to, i), Fr.heard(r, c, i), {==}, heard_still(r, c, i))

def frees_still(near: +List<B.Way>, +c: Fr.Frame) -> {Fr.frees(near, still(c)) == Fr.frees(near, c) : Bool}:
  match near:
    case Nil{}:
      {==}
    case Con{B.Way{+to, +dir}, +r}:
      both(Fr.free(c, to), Fr.frees(r, still(c)), Fr.free(c, to), Fr.frees(r, c), {==}, frees_still(r, c))

def freew_still(+c: Fr.Frame, w: Maybe<&2, B.Way>) -> {Fr.freew(still(c), w) == Fr.freew(c, w) : Bool}:
  match w:
    case None{}:
      {==}
    case Some{B.Way{k, d}}:
      {==}

def all_still(items: +List<Nat>, +near: +List<B.Way>, +c: Fr.Frame) -> {Fr.all_heard(items, near, still(c)) == Fr.all_heard(items, near, c) : Bool}:
  match items:
    case Nil{}:
      {==}
    case Con{+i, +r}:
      both(Fr.heard(near, still(c), i), Fr.all_heard(r, near, still(c)), Fr.heard(near, c, i), Fr.all_heard(r, near, c), heard_still(near, c, i), all_still(r, near, c))

def spare_still(needs: +List<Nat>, +k: Nat, +near: +List<B.Way>, +c: Fr.Frame) -> {Fr.spare_heard(needs, k, near, still(c)) == Fr.spare_heard(needs, k, near, c) : Bool}:
  match needs:
    case Nil{}:
      {==}
    case Con{0n, +r}:
      both(Fr.heard(near, still(c), k), Fr.spare_heard(r, 1n+k, near, still(c)), Fr.heard(near, c, k), Fr.spare_heard(r, 1n+k, near, c), heard_still(near, c, k), spare_still(r, 1n+k, near, c))
    case Con{1n+n, +r}:
      spare_still(r, 1n+k, near, c)

def maker_still(outs: +List<Nat>, +k: G.Maker, +near: +List<B.Way>, +c: Fr.Frame) -> {Fr.maker_shut(outs, k, near, still(c)) == Fr.maker_shut(outs, k, near, c) : Bool}:
  match outs:
    case Nil{}:
      heard_still(near, c, G.makes_of(k))
    case Con{+x, +r}:
      both(Fr.all_heard(x <> r, near, still(c)), Fr.spare_heard(G.needs_of(k), 0n, near, still(c)), Fr.all_heard(x <> r, near, c), Fr.spare_heard(G.needs_of(k), 0n, near, c), all_still(x <> r, near, c), spare_still(G.needs_of(k), 0n, near, c))

def oven_still(r: Maybe<&2, S.Role>, +outs: +List<Nat>, +near: +List<B.Way>, +c: Fr.Frame) -> {Fr.oven_shut(r, outs, near, still(c)) == Fr.oven_shut(r, outs, near, c) : Bool}:
  match r:
    case None{}:
      {==}
    case Some{S.Making{+k}}:
      maker_still(outs, k, near, c)
    case Some{S.Rolling{}}:
      {==}
    case Some{S.Quiet{}}:
      {==}
    case Some{S.Moving{t}}:
      {==}
    case Some{S.Busy{}}:
      {==}

def part_still(p: G.Part, +r: Maybe<&2, S.Role>, +outs: +List<Nat>, +c: Fr.Frame) -> {Fr.shut_part(p, r, outs, still(c)) == Fr.shut_part(p, r, outs, c) : Bool}:
  match p:
    case G.Track{speed, armored, rot, +front, aligned}:
      freem_still(c, front)
    case G.Oven{powered, late, gain, full, +near}:
      oven_still(r, outs, near, c)
    case G.Hub{+near}:
      frees_still(near, c)
    case G.Cross{+near}:
      free4_still(c, near)
    case G.Span{phase, powered, +to, open, +near}:
      both(Fr.freew(still(c), to), Fr.frees(near, still(c)), Fr.freew(c, to), Fr.frees(near, c), freew_still(c, to), frees_still(near, c))
    case G.Gate{kind, set, +near}:
      free4_still(c, near)
    case G.Lifter{set, kinds, grain, unit, full}:
      {==}
    case G.Stack{dock, +front, +near}:
      both(Fr.freem(still(c), front), Fr.frees(near, still(c)), Fr.freem(c, front), Fr.frees(near, c), freem_still(c, front), frees_still(near, c))
    case G.Sink{goal}:
      {==}
    case G.Fixed{}:
      {==}

def or_right(+a: Bool, -b: Bool, +y: Bool, e: {b == y : Bool}) -> {(a || b) == (a || y) : Bool}:
  %Equal.sym(Bool, b, y, e) : {(a || _) == (a || y) : Bool}
  {==}

def shuts_still(ps: +List<G.Part>, +c: Fr.Frame, +i: Nat) -> {Fr.shuts(ps, still(c), i) == Fr.shuts(ps, c, i) : Bool}:
  match ps:
    case Nil{}:
      {==}
    case Con{+p, +r}:
      both(Fr.shut_at(p, still(c), i), Fr.shuts(r, still(c), 1n+i), Fr.shut_at(p, c, i), Fr.shuts(r, c, 1n+i),
        or_right(Bool.not(Fr.in_part(c, i)), Fr.shut_part(p, S.kind_at(Fr.mine(c), i), Fr.outs_at(Fr.outs(c), i), still(c)), Fr.shut_part(p, S.kind_at(Fr.mine(c), i), Fr.outs_at(Fr.outs(c), i), c), part_still(p, S.kind_at(Fr.mine(c), i), Fr.outs_at(Fr.outs(c), i), c)),
        shuts_still(r, c, 1n+i))

def shut_from(+c: Fr.Frame, h: Fr.Shut(still(c))) -> Fr.Shut(c):
  %shuts_still(Fr.parts(c), c, 0n) : F.Yes(_)
  h
