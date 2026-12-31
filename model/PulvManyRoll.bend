import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PulvManyBelt.bend as Mb
import ./PulvManyCook.bend as Co
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# The turn of a belt with items of one kind that ends at something which isn't
# a belt, in any print. Written by explore/pulver/many/proof/pre.py from ManyRoll.src.
#
# e: visits until its entry has room, at most.

def belt(+i: Nat, b: Li.Pos, +low: U32, +nap: Nat) -> G.Cell:
  G.Belt{Li.load(i, b), low, nap}

# A belt with items on it isn't about to fall asleep.
def Napped(b: Li.Pos, +nap: Nat) -> Data:
  match b:
    case Li.P0{}:
      Unit
    case o:
      {nap == 0n : Nat}

# An empty belt that waits for sleep is like new.
def Drowsy(nap: Nat, +low: U32) -> Data:
  match nap:
    case 0n:
      Unit
    case 1n+n:
      {low == M.one() : U32}

def Riding(+rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +nap: Nat, +e: Nat) -> Data:
  M.Both(Napped(b, nap), M.Both(Drowsy(nap, low), Ta.K(rs, b, low, e)))

# The front item is offered: it goes (go), and v is the work after that, or it is refused.
def Asks(go: Bool, +v: G.Work, +x: Maybe<&2, G.Work>) -> Data:
  match go:
    case True{}:
      {x == Some{v} : Maybe<&2, G.Work>}
    case False{}:
      {x == None{} : Maybe<&2, G.Work>}

def Held(stuck: Bool, +b2: Li.Pos) -> Data:
  match stuck:
    case True{}:
      T.Le(1n, Li.count(b2))
    case False{}:
      Unit

# stuck: the front item was refused (then e2 is the longest wait).
def Rolled(+parts: +List<G.Part>, +tk: B.Tick, +ln: B.Lane, +w: G.Work, +v: G.Work, +go: Bool, +rs: +List<Ta.Page>, +sp: U32, +most: Nat, +c: Nat, +i: Nat, +b: Li.Pos, +e: Nat, +r: G.Moved) -> Type:
  &b2:Li.Pos -> &low2:U32 -> &nap2:Nat -> &gone:Bool -> &stuck:Bool -> {r == G.Moved{belt(i, b2, low2, nap2), Co.after(gone, w, v)} : G.Moved} &
    M.Both(Co.may(gone, go), M.Both(Co.may(stuck, Bool.not(go)), M.Both({Nat.add(Li.count(b2), M.ones(gone)) == Li.count(b) : Nat}, M.Both(Held(stuck, b2), Riding(rs, b2, low2, nap2, Co.shut_for(stuck, Nat.sub(e, 1n), most))))))


def slid_low(s: Li.Slid) -> U32:
  match s:
    case Li.Slid{b, low, gone}:
      low

def slid_pos(s: Li.Slid) -> Li.Pos:
  match s:
    case Li.Slid{b, low, gone}:
      b

def slid_is(+i: Nat, s: Li.Slid) -> {Li.cell_of(i, s) == belt(i, slid_pos(s), slid_low(s), 0n) : G.Cell}:
  match s:
    case Li.Slid{b, low, gone}:
      {==}

def slid_known(s: Li.Slid, +rs: +List<Ta.Page>, +e: Nat, k: Ta.Slid_k(s, rs, e)) -> Ta.K(rs, slid_pos(s), slid_low(s), e):
  match s:
    case Li.Slid{b, low, gone}:
      k

def no_nap(b: Li.Pos) -> Napped(b, 0n):
  match b:
    case Li.P0{}:
      Unit{}
    case Li.P1{p}:
      {==}
    case Li.P2{p, q}:
      {==}
    case Li.P3{p, q, r}:
      {==}

def stay_count(b: Li.Pos, +sp: U32) -> {Nat.add(Li.count(slid_pos(Li.stay(b, sp))), 0n) == Li.count(b) : Nat}:
  match b:
    case Li.P0{}:
      {==}
    case Li.P1{p}:
      {==}
    case Li.P2{p, q}:
      {==}
    case Li.P3{p, q, r}:
      {==}

def stay_some(b: Li.Pos, +sp: U32, +n: M.Yes(Li.some(b))) -> T.Le(1n, Li.count(slid_pos(Li.stay(b, sp)))):
  match b:
    case Li.P0{}:
      Empty.absurd(T.Le(1n, 0n), M.clash(n))
    case Li.P1{p}:
      {==}
    case Li.P2{p, q}:
      {==}
    case Li.P3{p, q, r}:
      {==}

def pass_count(b: Li.Pos, +sp: U32, +n: M.Yes(Li.some(b))) -> {Nat.add(Li.count(slid_pos(Li.pass(b, sp))), 1n) == Li.count(b) : Nat}:
  match b:
    case Li.P0{}:
      Empty.absurd({1n == 0n : Nat}, M.clash(n))
    case Li.P1{p}:
      {==}
    case Li.P2{p, q}:
      {==}
    case Li.P3{p, q, r}:
      {==}

def not_or(a: Bool, +b: Bool, +h: M.No(a)) -> M.Yes(Bool.not(a) || b):
  match a:
    case False{}:
      {==}
    case True{}:
      Empty.absurd(M.Yes(b), A.true_false(h))

def or_yes(a: Bool, +b: Bool, +h: M.Yes(b)) -> M.Yes(Bool.not(a) || b):
  match a:
    case False{}:
      {==}
    case True{}:
      h

def held_some(stuck: Bool, +b: Li.Pos, +sp: U32, +n: M.Yes(Li.some(b))) -> Held(stuck, slid_pos(Li.stay(b, sp))):
  match stuck:
    case True{}:
      stay_some(b, sp, n)
    case False{}:
      Unit{}

def stays(+parts: +List<G.Part>, +tk: B.Tick, +ln: B.Lane, +w: G.Work, +v: G.Work, +go: Bool, +rs: +List<Ta.Page>, +sp: U32, +most: Nat, +c: Nat, +i: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +e: Nat, +stuck: Bool, +some: M.Yes(Li.some(b)), +road: Mb.Road(rs, sp, most, c), +k: Ta.K(rs, b, low, e), +can: Co.may(stuck, Bool.not(go)),
  +why: M.Yes(Bool.not(Li.at_end(b, sp)) || Bool.not(Li.is_given(Li.offer(i, parts, tk, ln, w)))), +k2: Ta.Slid_k(Li.stay(b, sp), rs, Co.shut_for(stuck, Nat.sub(e, 1n), most))) -> Rolled(parts, tk, ln, w, v, go, rs, sp, most, c, i, b, e,  G.roll(Li.load(i, b), nap, sp, M.one(), parts, tk, ln, w)):
  +s = {Li.stay(b, sp) : Li.Slid}
  %Equal.sym(G.Moved, G.roll(Li.load(i, b), nap, sp, M.one(), parts, tk, ln, w), G.Moved{Li.cell_of(i, s), w}, Li.roll_stay(b, i, nap, sp, parts, tk, ln, w, some, why)) : Rolled(parts, tk, ln, w, v, go, rs, sp, most, c, i, b, e,  _)
  (slid_pos(s), (slid_low(s), (0n, (False{}, (stuck, (Equal.cong(G.Cell, G.Moved, y => G.Moved{y, w}, Li.cell_of(i, s), belt(i, slid_pos(s), slid_low(s), 0n), slid_is(i, s)),
    (Unit{}, (can, (stay_count(b, sp), (held_some(stuck, b, sp, some), (no_nap(slid_pos(s)), (Unit{}, slid_known(s, rs, Co.shut_for(stuck, Nat.sub(e, 1n), most), k2)))))))))))))

def refused(+x: Maybe<&2, G.Work>, +e: {x == None{} : Maybe<&2, G.Work>}) -> M.Yes(Bool.not(Li.is_given(x))):
  %Equal.sym(Maybe<&2, G.Work>, x, None{}, e) : M.Yes(Bool.not(Li.is_given(_)))
  {==}

def ends(go: Bool, +parts: +List<G.Part>, +tk: B.Tick, +ln: B.Lane, +w: G.Work, +v: G.Work, +rs: +List<Ta.Page>, +sp: U32, +most: Nat, +c: Nat, +i: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +e: Nat, +at: M.Yes(Li.at_end(b, sp)), +some: M.Yes(Li.some(b)), +road: Mb.Road(rs, sp, most, c), +k: Ta.K(rs, b, low, e), +ask: Asks(go, v, Li.offer(i, parts, tk, ln, w))) -> Rolled(parts, tk, ln, w, v, go, rs, sp, most, c, i, b, e,  G.roll(Li.load(i, b), nap, sp, M.one(), parts, tk, ln, w)):
  match go:
    case True{}:
      (+fine, +up) = road
      +s = {Li.pass(b, sp) : Li.Slid}
      %Equal.sym(G.Moved, G.roll(Li.load(i, b), nap, sp, M.one(), parts, tk, ln, w), G.Moved{Li.cell_of(i, s), v}, Li.roll_pass(b, i, nap, sp, parts, tk, ln, w, v, some, Ta.k_two(rs, sp, most, True{}, fine, b, low, e, k), at, ask)) : Rolled(parts, tk, ln, w, v, True{}, rs, sp, most, c, i, b, e, _)
      (slid_pos(s), (slid_low(s), (0n, (True{}, (False{}, (Equal.cong(G.Cell, G.Moved, y => G.Moved{y, v}, Li.cell_of(i, s), belt(i, slid_pos(s), slid_low(s), 0n), slid_is(i, s)),
        ({==}, (Unit{}, (pass_count(b, sp, some), (Unit{}, (no_nap(slid_pos(s)), (Unit{}, slid_known(s, rs, Nat.sub(e, 1n), Ta.k_pass(rs, sp, most, True{}, fine, b, low, e, k, at))))))))))))))
    case False{}:
      (+fine, +up) = road
      stays(parts, tk, ln, w, v, False{}, rs, sp, most, c, i, b, low, nap, e, True{}, some, (fine, up), k, {==}, or_yes(Li.at_end(b, sp), Bool.not(Li.is_given(Li.offer(i, parts, tk, ln, w))), refused(Li.offer(i, parts, tk, ln, w), ask)),
        Ta.k_held(rs, sp, most, True{}, fine, b, low, e, k, {==}))

def rolls(end: Bool, +parts: +List<G.Part>, +tk: B.Tick, +ln: B.Lane, +w: G.Work, +v: G.Work, +go: Bool, +rs: +List<Ta.Page>, +sp: U32, +most: Nat, +c: Nat, +i: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +e: Nat, +at: {Li.at_end(b, sp) == end : Bool}, +some: M.Yes(Li.some(b)), +road: Mb.Road(rs, sp, most, c), +k: Ta.K(rs, b, low, e), +ask: Asks(go, v, Li.offer(i, parts, tk, ln, w))) -> Rolled(parts, tk, ln, w, v, go, rs, sp, most, c, i, b, e,  G.roll(Li.load(i, b), nap, sp, M.one(), parts, tk, ln, w)):
  match end:
    case True{}:
      ends(go, parts, tk, ln, w, v, rs, sp, most, c, i, b, low, nap, e, at, some, road, k, ask)
    case False{}:
      (+fine, +up) = road
      stays(parts, tk, ln, w, v, go, rs, sp, most, c, i, b, low, nap, e, False{}, some, (fine, up), k, Unit{}, not_or(Li.at_end(b, sp), Bool.not(Li.is_given(Li.offer(i, parts, tk, ln, w))), at), Ta.k_on(rs, sp, most, True{}, fine, b, low, e, k, at))

# An empty belt: only its clock goes on.
def empty_known(+rs: +List<Ta.Page>, +ok: M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), +z: {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat}, +e: Nat) -> Ta.K(rs, Li.P0{}, M.one(), e):
  (Ta.Ix{0n, 0n}, (ok, (%Equal.sym(Nat, Ta.wait(rs, Ta.Ix{0n, 0n}), 0n, z) : T.Le(_, e); A.zero_le(e))))

def Clear(+rs: +List<Ta.Page>) -> Data:
  M.Both(M.Yes(Ta.at(rs, Ta.Ix{0n, 0n}, Li.P0{}, M.one())), {Ta.wait(rs, Ta.Ix{0n, 0n}) == 0n : Nat})

def drowsy_one(tired: Bool, nap: Nat) -> Drowsy(M.doze(tired, nap), M.one()):
  match tired nap:
    case True{} n:
      {==}
    case False{} 0n:
      Unit{}
    case False{} 1n+n:
      {==}

law belt_turn:
  for b: Li.Pos
  for +parts: +List<G.Part>
  for +tk: B.Tick
  for +ln: B.Lane
  for +w: G.Work
  for +v: G.Work
  for +go: Bool
  for +rs: +List<Ta.Page>
  for +sp: U32
  for +most: Nat
  for +c: Nat
  for +i: Nat
  for +low: U32
  for +nap: Nat
  for +e: Nat
  for +road: Mb.Road(rs, sp, most, c)
  for +clear: Clear(rs)
  for +k: Riding(rs, b, low, nap, e)
  for +ask: Asks(go, v, Li.offer(i, parts, tk, ln, w))
  Rolled(parts, tk, ln, w, v, go, rs, sp, most, c, i, b, e,  G.roll(Li.load(i, b), nap, sp, M.one(), parts, tk, ln, w))

def belt_turn(b, parts, tk, ln, w, v, go, rs, sp, most, c, i, low, nap, e, road, clear, k, ask):
  match b:
    case Li.P0{}:
      (+ok, +z) = clear
      (Li.P0{}, (M.one(), (M.doze(Nat.is_lt(nap, 60n), nap), (False{}, (False{}, ({==}, (Unit{}, (Unit{}, ({==}, (Unit{}, (Unit{}, (drowsy_one(Nat.is_lt(nap, 60n), nap), empty_known(rs, ok, z, Nat.sub(e, 1n))))))))))))))
    case Li.P1{+p}:
      (n, (n2, +kk)) = k
      rolls(Li.at_end(Li.P1{p}, sp), parts, tk, ln, w, v, go, rs, sp, most, c, i, Li.P1{p}, low, nap, e, {==}, {==}, road, kk, ask)
    case Li.P2{+p, +q}:
      (n, (n2, +kk)) = k
      rolls(Li.at_end(Li.P2{p, q}, sp), parts, tk, ln, w, v, go, rs, sp, most, c, i, Li.P2{p, q}, low, nap, e, {==}, {==}, road, kk, ask)
    case Li.P3{+p, +q, +r}:
      (n, (n2, +kk)) = k
      rolls(Li.at_end(Li.P3{p, q, r}, sp), parts, tk, ln, w, v, go, rs, sp, most, c, i, Li.P3{p, q, r}, low, nap, e, {==}, {==}, road, kk, ask)
