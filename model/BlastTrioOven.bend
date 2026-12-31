import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Machine.bend as M
import ./Timing.bend as T
import ./BlastTrioBelt.bend as Bt
import ./BlastTrioOrder.bend as Od
import ./BlastPairOven.bend as Ov1
import ./BlastTrio.bend as Tr
import ./TwoRuns.bend as Two
import ./BlastClock.bend as K

# A kiln's update in the 6x3 with three mixers: what it uses and makes, and that the metaglass is
# out before the next craft ends, so a mixer never fills up. Mixer A has an outlet belt of its
# own; B and C share a titanium one, B from the side and C from behind.
# Written by explore/blast/three/mixer.py.


# ---- The outlet belt's place in a mixer's list ----

def has0(cs: +List<Nat>) -> Bool:
  match cs:
    case Nil{}:
      False{}
    case Con{0n, r}:
      True{}
    case Con{1n+c, r}:
      has0(r)

def IsSome(x: Maybe<&2, Nat>) -> Data:
  match x:
    case None{}:
      {False{} == True{} : Bool}
    case Some{k}:
      Unit

def seek_here(b: Bool, +k: Nat, +x: Maybe<&2, Nat>, +y: Maybe<&2, Nat>) ->
    Either<&2, &2, IsSome(Tr.pick1(Bool.not(Bool.xor(b, True{})) && True{}, k, x)), IsSome(Tr.pick1(Bool.not(Bool.xor(b, False{})) && True{}, k, y))>:
  match b:
    case True{}:
      Inl{Unit{}}
    case False{}:
      Inr{Unit{}}

def seek_some(cs: +List<Nat>, +k: Nat, +turn: Nat, +h: M.Yes(has0(cs))) -> Either<&2, &2, IsSome(Tr.wseek(cs, k, turn, True{}, True{})), IsSome(Tr.wseek(cs, k, turn, False{}, True{}))>:
  match cs:
    case Nil{}:
      Two.is_clash(Either<&2, &2, {False{} == True{} : Bool}, {False{} == True{} : Bool}>, h)
    case Con{0n, +r}:
      seek_here(Nat.is_le(turn, k), k, Tr.wseek(r, 1n+k, turn, True{}, True{}), Tr.wseek(r, 1n+k, turn, False{}, True{}))
    case Con{1n+c, +r}:
      seek_some(r, 1n+k, turn, h)

def either_some(x: Maybe<&2, Nat>, +y: Maybe<&2, Nat>, +h: Either<&2, &2, IsSome(x), IsSome(y)>) -> IsSome(Tr.either(x, y)):
  match x h:
    case Some{k} h:
      Unit{}
    case None{} Inl{a}:
      Two.is_clash(IsSome(y), a)
    case None{} Inr{a}:
      a

# A mixer finds the belt whenever the belt takes an item.
def Got(can: Bool, x: Maybe<&2, Nat>) -> Data:
  match x:
    case None{}:
      M.No(can)
    case Some{k}:
      M.Yes(can)

def got_yes(x: Maybe<&2, Nat>, h: IsSome(x)) -> Got(True{}, x):
  match x:
    case None{}:
      Two.is_clash({True{} == False{} : Bool}, h)
    case Some{k}:
      {==}

def got(can: Bool, +cs: +List<Nat>, +turn: Nat, +h: M.Yes(has0(cs))) -> Got(can, Tr.wscan(cs, turn, can)):
  match can:
    case True{}:
      got_yes(Tr.wscan(cs, turn, True{}), either_some(Tr.wseek(cs, 0n, turn, True{}, True{}), Tr.wseek(cs, 0n, turn, False{}, True{}), seek_some(cs, 0n, turn, h)))
    case False{}:
      %Equal.sym(Maybe<&2, Nat>, Tr.wscan(cs, turn, False{}), None{}, Tr.wscan_no(cs, turn)) : Got(False{}, _)
      {==}

# ---- A mixer's work ----

# It worked; or the power isn't on, or spore pods or pyratite is out.
def Why(+warm: Bool, +a: Nat, +s: Nat, +w: Nat) -> Data:
  Either<&2, &2, T.Le(1n, w), Either<&2, &2, M.No(warm), Either<&2, &2, T.Le(a, 0n), T.Le(s, 0n)>>>

# r: crafts that ended. w: ticks of work done. o: overtime. p: the progress before. g: the blast compound in the mixer and on its belt.
def Work(+t: M.Timing, +warm: Bool, +a: Nat, +s: Nat, +g: Nat, +c: Nat, +a1: Nat, +s1: Nat, +g1: Nat, +p1: U32, +c1: Nat, +w: Nat, +r: Nat, +p: U32, +o: Nat) -> Data:
  M.Both(K.Clk(t, c1, p1), M.Both(T.Le(w, 2n), M.Both(Two.Same(Nat.add(a1, r), a), M.Both(Two.Same(Nat.add(s1, r), s), M.Both(Two.Same(Nat.add(g, r), g1), M.Both(Two.Same(Nat.add(Nat.add(Nat.mul(80n, r), c), o), Nat.add(w, c1)), M.Both(K.Over_ok(t, o), M.Both(Ov1.Did(t, w, p, p1), Why(warm, a1, s1, w)))))))))

def work_push(+t: M.Timing, +warm: Bool, +a: Nat, +s: Nat, +g: Nat, +c: Nat, +a1: Nat, +s1: Nat, +g1: Nat, +g2: Nat, +p1: U32, +c1: Nat, +w: Nat, +r: Nat, +p: U32, +o: Nat, +e: Two.Same(g1, g2), +h: Work(t, warm, a, s, g, c, a1, s1, g1, p1, c1, w, r, p, o)) -> Work(t, warm, a, s, g, c, a1, s1, g2, p1, c1, w, r, p, o):
  (+e1, +e2) = e
  (+cl, +h1) = h
  (+w2, +h2) = h1
  (+ra, +h3) = h2
  (+rs, +h4) = h3
  (+rg, +h5) = h4
  (cl, (w2, (ra, (rs, ((A.le_trans(Nat.add(g, r), g1, g2, Two.same_l(Nat.add(g, r), g1, rg), e1), A.le_trans(g2, g1, Nat.add(g, r), e2, Two.same_r(Nat.add(g, r), g1, rg))), h5)))))

# In a tick in which the mixers push out what waits, none waits in vain.
def Due(due: Bool, +m1: Nat, +k1: Nat) -> Data:
  match due:
    case True{}:
      Either<&2, &2, T.Le(1n, k1), T.Le(m1, 0n)>
    case False{}:
      Unit

# Such a tick is one with q = 0.
def Zero(due: Bool, +q: Nat) -> Data:
  match due:
    case True{}:
      T.Le(q, 0n)
    case False{}:
      Unit

def one_same(+a: Nat) -> Two.Same(Nat.add(a, 1n), 1n+a):
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{1n}}, T.Plus{T.K{1n}, T.V{0n}}}, [], [a], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{0n}, T.K{1n}}}, [], [a], Unit{}, {==}))

def none_same(+a: Nat) -> Two.Same(Nat.add(a, 0n), a):
  (T.lin(T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.V{0n}}, [], [a], Unit{}, {==}), T.lin(T.Claim{T.V{0n}, T.Plus{T.V{0n}, T.K{0n}}}, [], [a], Unit{}, {==}))

# A tick of work: b says that the craft isn't done.
def Stepped(+t: M.Timing, +c: Nat, +p: U32, b: Bool) -> Data:
  match b:
    case True{}:
      K.On(t, c, p)
    case False{}:
      K.Over(t, c, p)

def stepped(b: Bool, +t: M.Timing, +c: Nat, +p: U32, +cl: K.Clk(t, c, p), +e: {U32.is_lt(K.step_of(t, p), K.full_of(t)) == b : Bool}) -> Stepped(t, c, p, b):
  match b:
    case True{}:
      K.clk_on(t, c, p, cl, e)
    case False{}:
      K.clk_over(t, c, p, cl, e)

def not_ready(warm: Bool, less: Bool, +y: M.Yes(less), +e: M.No(warm && less)) -> M.No(warm):
  match warm less:
    case True{} True{}:
      e
    case True{} False{}:
      Two.is_clash({True{} == False{} : Bool}, y)
    case False{} l:
      {==}

def one_more(+n: Nat, +n1: Nat, +e: {n1 == 1n+n : Nat}) -> Two.Same(n1, 1n+n):
  (A.le_of_eq(n1, 1n+n, e), A.le_of_eq(1n+n, n1, Equal.sym(Nat, n1, 1n+n, e)))

# ---- Mixer A: a belt of its own ----
#
# q: ticks until the mixers next push out what waits, every fifth tick. k: so many of these ticks may pass in vain; each
# push adds 3. tt: the last item is at most so many visits from the end. d: 1 once the belt had its visit in this tick.

# The last item is past the entrance in time.
def Reach_a(+tt: Nat, +d: Nat, +q: Nat, +k: Nat) -> Data:
  Either<&2, &2, T.Le(tt, 0n), T.Le(Nat.add(tt, d), Nat.add(17n, Ov1.far_off(q, k)))>

# What waits is gone before the next craft ends: kk counts the ticks for what waits too, x: ticks that the craft still takes.
def Room_a(+q: Nat, +kk: Nat, +x: Nat) -> Data:
  Either<&2, &2, T.Le(kk, 0n), T.Le(Nat.add(Ov1.far_off(q, kk), 10n), x)>

def room_a_to(+q: Nat, +kk: Nat, +x: Nat, +k1: Nat, +x1: Nat, +lk: T.Le(k1, kk), +lx: T.Le(x, x1), +h: Room_a(q, kk, x)) -> Room_a(q, k1, x1):
  match h:
    case Inl{+a}:
      Inl{A.le_trans(k1, kk, 0n, lk, a)}
    case Inr{+a}:
      Inr{T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{5n, T.V{1n}}}, T.K{10n}}, T.V{2n}}, [T.Claim{T.Times{5n, T.V{1n}}, T.Times{5n, T.V{3n}}}, T.Claim{T.V{4n}, T.V{2n}}, T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{5n, T.V{3n}}}, T.K{10n}}, T.V{4n}}], [q, k1, x1, kk, x], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.Times{5n, T.V{1n}}}, [T.Claim{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [k1, kk], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, [T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [k1, kk], (lk, (lk, (lk, Unit{}))), {==}) : T.Le(Nat.mul(3n, k1), Nat.mul(3n, kk))}, (lk, (lk, Unit{}))), {==}) : T.Le(Nat.mul(5n, k1), Nat.mul(5n, kk))}, (lx, (a, Unit{}))), {==})}

# A craft ends.
def room_a_new(+q: Nat, +kk: Nat, +x: Nat, +k1: Nat, +q4: T.Le(q, 4n), +one_: T.Le(x, 0n), +up: T.Le(k1, 3n+kk), +h: Room_a(q, kk, x)) -> Room_a(q, k1, 80n):
  match h:
    case Inl{+a}:
      Inr{T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{5n, T.V{1n}}}, T.K{10n}}, T.K{80n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{3n, T.V{1n}}}, T.Times{2n, T.V{2n}}}, T.K{13n}}, T.Claim{T.V{1n}, T.Plus{T.K{3n}, T.V{2n}}}, T.Claim{T.V{1n}, T.Plus{T.K{3n}, T.V{2n}}}], [q, k1, kk], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{3n, T.V{1n}}}, T.Times{2n, T.V{2n}}}, T.K{13n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{4n, T.V{2n}}}, T.K{7n}}, T.Claim{T.V{1n}, T.Plus{T.K{3n}, T.V{2n}}}, T.Claim{T.V{1n}, T.Plus{T.K{3n}, T.V{2n}}}], [q, k1, kk], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{4n, T.V{2n}}}, T.K{7n}}, [T.Claim{T.Plus{T.V{0n}, T.Times{4n, T.V{2n}}}, T.K{4n}}, T.Claim{T.V{2n}, T.K{0n}}, T.Claim{T.V{1n}, T.Plus{T.K{3n}, T.V{2n}}}], [q, k1, kk], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{4n, T.V{1n}}}, T.K{4n}}, [T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.V{1n}}}, T.K{4n}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [q, kk], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.V{1n}}}, T.K{4n}}, [T.Claim{T.V{0n}, T.K{4n}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [q, kk], (q4, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(q, Nat.mul(2n, kk)), 4n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(q, Nat.mul(4n, kk)), 4n)}, (a, (up, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(q, k1), Nat.mul(4n, kk)), 7n)}, (up, (up, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(q, Nat.mul(3n, k1)), Nat.mul(2n, kk)), 13n)}, (up, (up, Unit{}))), {==})}
    case Inr{+a}:
      Two.is_clash(Room_a(q, k1, 80n), T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.V{2n}}}, T.K{10n}}, T.V{0n}}], [x, q, kk], (one_, (a, Unit{})), {==}))

def few_of(mi: Nat, +h: T.Le(Nat.mul(10n, mi), 80n)) -> M.Yes(Nat.is_lt(mi, 10n)):
  match mi:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n+(+v):
      Two.is_clash(M.Yes(Nat.is_lt(9n+v, 10n)), T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.Times{10n, T.Plus{T.K{9n}, T.V{0n}}}, T.K{80n}}], [v], (h, Unit{}), {==}))

def few_a(+q: Nat, +k: Nat, +mi: Nat, +x: Nat, +x30: T.Le(x, 80n), +h: Room_a(q, Nat.add(k, Nat.mul(3n, mi)), x)) -> M.Yes(Nat.is_lt(mi, 10n)):
  match h:
    case Inl{+a}:
      A.lt_of_succ_le(mi, 10n, T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.K{10n}}, [T.Claim{T.Plus{T.V{1n}, T.Times{3n, T.V{0n}}}, T.K{0n}}], [mi, k], (a, Unit{}), {==}))
    case Inr{+a}:
      few_of(mi, T.lin(T.Claim{T.Times{10n, T.V{0n}}, T.K{80n}}, [T.Claim{T.V{1n}, T.K{80n}}, T.Claim{T.Plus{T.Plus{T.V{2n}, T.Times{5n, T.Plus{T.V{3n}, T.Times{3n, T.V{0n}}}}}, T.K{10n}}, T.V{1n}}], [mi, x, q, k], (x30, (a, Unit{})), {==}))

# An item more on the belt. n: the items on it before.
def Pushed_a(+q: Nat, +k: Nat, +d: Nat, +n: Nat, +b1: Two.Pos, +lo: U32) -> Data:
  Sigma<&2, &2, Nat, +t1 => M.Both(Two.Far_o(t1, b1, lo), M.Both(Reach_a(t1, d, q, 3n+k), Two.Same(Two.size(b1), 1n+n)))>

def reach_a_on(+t1: Nat, +tt: Nat, +d: Nat, +q: Nat, +k: Nat, +hd: T.Le(d, 1n), +up: Either<&2, &2, T.Le(t1, 29n), T.Le(t1, 12n+tt)>, +r: Reach_a(tt, d, q, k)) -> T.Le(Nat.add(t1, d), Nat.add(17n, Ov1.far_off(q, 3n+k))):
  match up r:
    case Inl{+a} r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{17n}, T.Plus{T.V{2n}, T.Times{5n, T.Plus{T.K{3n}, T.V{3n}}}}}}, [T.Claim{T.V{0n}, T.K{29n}}, T.Claim{T.V{1n}, T.K{1n}}], [t1, d, q, k], (a, (hd, Unit{})), {==})
    case Inr{+a} Inl{+z}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{17n}, T.Plus{T.V{2n}, T.Times{5n, T.Plus{T.K{3n}, T.V{3n}}}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.V{4n}}}, T.Claim{T.V{4n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{1n}}], [t1, d, q, k, tt], (a, (z, (hd, Unit{}))), {==})
    case Inr{+a} Inr{+z}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{17n}, T.Plus{T.V{2n}, T.Times{5n, T.Plus{T.K{3n}, T.V{3n}}}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{12n}, T.V{4n}}}, T.Claim{T.Plus{T.V{4n}, T.V{1n}}, T.Plus{T.K{17n}, T.Plus{T.V{2n}, T.Times{5n, T.V{3n}}}}}], [t1, d, q, k, tt], (a, (z, Unit{})), {==})

def push_a.of(+q: Nat, +k: Nat, +d: Nat, +n: Nat, +b1: Two.Pos, +lo: U32, +tt: Nat, +hd: T.Le(d, 1n), +r: Reach_a(tt, d, q, k), +nw: Two.Newest_o(tt, n, b1, lo)) -> Pushed_a(q, k, d, n, b1, lo):
  (+t1, +n1) = nw
  (+hb, +n2) = n1
  (+far, +n3) = n2
  (+more, +n4) = n3
  (+up, +sz) = n4
  (t1, (hb, (Inr{reach_a_on(t1, tt, d, q, k, hd, up, r)}, one_more(n, Two.size(b1), sz))))

def push_a(+open: Bool, +b: Two.Pos, +y: U32, +ty: T.Below(y, M.one()), +tt: Nat, +lo: U32, +c: M.Yes(Two.can(open, b)), +q: Nat, +k: Nat, +d: Nat, +hd: T.Le(d, 1n), +h: Two.Far_o(tt, b, lo), +r: Reach_a(tt, d, q, k)) -> Pushed_a(q, k, d, Two.size(b), Two.pushed(b, y), lo):
  push_a.of(q, k, d, Two.size(b), Two.pushed(b, y), lo, tt, hd, r, Two.newest_o(open, b, y, ty, tt, lo, c, h))

# After a mixer's update: a, s, mi, c, b, no, todo were its spore pods, pyratite, blast compound and ticks to go, and its belt and the order.
def Baked_a(+t: M.Timing, +warm: Bool, +due: Bool, +q: Nat, +k: Nat, +d: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, v: Tr.Kv) -> Data:
  match v:
    case Tr.Kv{+a1, +s1, Tr.Kl{+m1, +p1, tn}, Tr.Bl{+b1, +lo1, +no1}, +todo1}:
      Sigma<&2, &2, Nat, +k1 => Sigma<&2, &2, Nat, +t1 => Sigma<&2, &2, Nat, +c1 => Sigma<&2, &2, Nat, +w => Sigma<&2, &2, Nat, +r => Sigma<&2, &2, Nat, +o =>
        M.Both(Work(t, warm, a, s, Nat.add(mi, Two.size(b)), c, a1, s1, Nat.add(m1, Two.size(b1)), p1, c1, w, r, p, o), M.Both(Two.Far_o(t1, b1, lo1), M.Both(Reach_a(t1, d, q, k1),
          M.Both(Room_a(q, Nat.add(k1, Nat.mul(3n, m1)), Nat.add(c1, 1n)), M.Both(T.Le(k, k1), M.Both(Due(due, m1, k1), Od.Woken(3n, b, no, todo, b1, no1, todo1)))))))>>>>>>

def crafted_a_in(+t: M.Timing, +warm: Bool, +q: Nat, +k: Nat, +d: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +p1: U32, +i: Nat, +b1: Two.Pos, +cl: K.Clk(t, 79n, p1), +c1: T.Le(c, 0n), +fl: K.Full(t, p, p1), +q4: T.Le(q, 4n), +room: Room_a(q, Nat.add(k, Nat.mul(3n, mi)), c), +ps: Pushed_a(q, k, d, Two.size(b), b1, lo)) ->
    Baked_a(t, warm, False{}, q, k, d, 1n+a, 1n+s, mi, c, p, b, no, todo, Tr.Kv{a, s, Tr.Kl{mi, p1, 1n+i}, Tr.Bl{b1, lo, 0n}, M.wake(Nat.is_eq(no, 60n), 3n, todo)}):
  (+t1, +j1) = ps
  (+far, +j2) = j1
  (+reach, +sz) = j2
  (+s1, +s2) = sz
  (3n+k, (t1, (79n, (1n, (1n, (0n, ((cl, ({==}, (one_same(a), (one_same(s), ((T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.Plus{T.V{0n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [mi, Two.size(b), Two.size(b1)], (s2, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.K{1n}}}, [T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}], [mi, Two.size(b1), Two.size(b)], (s1, Unit{}), {==})), (Ov1.craft_same(c, c1), (K.over_none(t), (Inr{({==}, fl)}, Inl{{==}})))))))),
    (far, (reach, (room_a_new(q, Nat.add(k, Nat.mul(3n, mi)), c, Nat.add(3n+k, Nat.mul(3n, mi)), q4, c1, A.le_refl(3n+Nat.add(k, Nat.mul(3n, mi))), room), (A.le_add_l(3n, k), (Unit{}, Inr{({==}, {==})}))))))))))))

def crafted_a(x: Maybe<&2, Nat>, +t: M.Timing, +warm: Bool, +q: Nat, +k: Nat, +d: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +tt: Nat, +lo: U32, +open: Bool, +y: U32, +ty: T.Below(y, M.one()), +p1: U32, +tn: Nat, +cl: K.Clk(t, 79n, p1), +c1: T.Le(c, 0n), +fl: K.Full(t, p, p1), +hd: T.Le(d, 1n), +q4: T.Le(q, 4n), +far: Two.Far_o(tt, b, lo), +reach: Reach_a(tt, d, q, k), +room: Room_a(q, Nat.add(k, Nat.mul(3n, mi)), c), +ch: Got(Two.can(open, b), x)) ->
    Baked_a(t, warm, False{}, q, k, d, 1n+a, 1n+s, mi, c, p, b, no, todo, Tr.mcraft(x, a, s, mi, p1, tn, Tr.Bl{b, lo, no}, todo, y, 3n)):
  match x:
    case None{}:
      (k, (tt, (79n, (1n, (1n, (0n, ((cl, ({==}, (one_same(a), (one_same(s), ((T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}}, [], [mi, Two.size(b)], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}}, [], [mi, Two.size(b)], Unit{}, {==})), (Ov1.craft_same(c, c1), (K.over_none(t), (Inr{({==}, fl)}, Inl{{==}})))))))),
        (far, (reach, (room_a_new(q, Nat.add(k, Nat.mul(3n, mi)), c, Nat.add(k, Nat.mul(3n, 1n+mi)), q4, c1, T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{3n, T.Plus{T.K{1n}, T.V{1n}}}}, T.Plus{T.K{3n}, T.Plus{T.V{0n}, T.Times{3n, T.V{1n}}}}}, [], [k, mi], Unit{}, {==}), room), (A.le_refl(k), (Unit{}, Inl{({==}, ({==}, {==}))}))))))))))))
    case Some{+i}:
      crafted_a_in(t, warm, q, k, d, a, s, mi, c, p, b, no, todo, lo, p1, i, Two.pushed(b, y), cl, c1, fl, q4, room, push_a(open, b, y, ty, tt, lo, ch, q, k, d, hd, far, reach))

# No craft ends.
def same_a(+t: M.Timing, +warm: Bool, +q: Nat, +k: Nat, +d: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +tt: Nat, +lo: U32, +p1: U32, +tn: Nat, +c1: Nat, +w: Nat, +o: Nat, +cl: K.Clk(t, c1, p1), +w2: T.Le(w, 2n), +cw: Two.Same(Nat.add(c, o), Nat.add(w, c1)), +ot: K.Over_ok(t, o), +dd: Ov1.Did(t, w, p, p1), +less: T.Le(c, Nat.add(c1, 1n)), +hd: T.Le(d, 1n), +q4: T.Le(q, 4n), +far: Two.Far_o(tt, b, lo), +reach: Reach_a(tt, d, q, k), +room: Room_a(q, Nat.add(k, Nat.mul(3n, mi)), c), +why: Why(warm, a, s, w)) ->
    Baked_a(t, warm, False{}, q, k, d, a, s, mi, c, p, b, no, todo, Tr.Kv{a, s, Tr.Kl{mi, p1, tn}, Tr.Bl{b, lo, no}, todo}):
  (k, (tt, (c1, (w, (0n, (o, ((cl, (w2, (none_same(a), (none_same(s), (none_same(Nat.add(mi, Two.size(b))), (cw, (ot, (dd, why)))))))),
    (far, (reach, (room_a_to(q, Nat.add(k, Nat.mul(3n, mi)), c, Nat.add(k, Nat.mul(3n, mi)), Nat.add(c1, 1n), A.le_refl(Nat.add(k, Nat.mul(3n, mi))), less, room), (A.le_refl(k), (Unit{}, Inl{({==}, ({==}, {==}))}))))))))))))

def pred_a(c: Nat) -> T.Le(c, Nat.add(A.pred(c), 1n)):
  match c:
    case 0n:
      {==}
    case 1n+(+c):
      T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{0n}, T.K{1n}}}, [], [c], Unit{}, {==})

def heat_a(b1: Bool, +t: M.Timing, +warm: Bool, +q: Nat, +k: Nat, +d: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +tt: Nat, +lo: U32, +tn: Nat, +cs: +List<Nat>, +y: U32, +ty: T.Below(y, M.one()), +h0: M.Yes(has0(cs)), +st: Stepped(t, c, p, b1), +hd: T.Le(d, 1n), +q4: T.Le(q, 4n), +far: Two.Far_o(tt, b, lo), +reach: Reach_a(tt, d, q, k), +room: Room_a(q, Nat.add(k, Nat.mul(3n, mi)), c)) ->
    Baked_a(t, warm, False{}, q, k, d, 1n+a, 1n+s, mi, c, p, b, no, todo, Tr.mheat(b1, a, s, mi, K.step_of(t, p), K.full_of(t), tn, cs, False{}, Tr.Bl{b, lo, no}, todo, y, 3n)):
  match b1:
    case True{}:
      (+cl, +s1) = st
      (+ot, +fl) = s1
      same_a(t, warm, q, k, d, 1n+a, 1n+s, mi, c, p, b, no, todo, tt, lo, K.cap(K.step_of(t, p)), tn, A.pred(c), 1n, K.late(c), cl, {==}, Ov1.pred_same(c), ot, Inr{({==}, fl)}, pred_a(c), hd, q4, far, reach, room, Inl{{==}})
    case False{}:
      (+cl, +s1) = st
      (+c1, +fl) = s1
      crafted_a(Tr.offer(cs, tn, False{}, Tr.Bl{b, lo, no}), t, warm, q, k, d, a, s, mi, c, p, b, no, todo, tt, lo, Tr.open_at(False{}, lo), y, ty, K.cap((K.step_of(t, p) - K.full_of(t) : U32)), tn, cl, c1, fl, hd, q4, far, reach, room, got(Two.can(Tr.open_at(False{}, lo), b), cs, tn, h0))

def cook_a(r: Bool, a: Nat, s: Nat, +t: M.Timing, +warm: Bool, +q: Nat, +k: Nat, +d: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +tt: Nat, +lo: U32, +tn: Nat, +cs: +List<Nat>, +y: U32, +ty: T.Below(y, M.one()), +h0: M.Yes(has0(cs)),
  +cl: K.Clk(t, c, p), +e: {(warm && Nat.is_lt(mi, 10n)) == r : Bool}, +m10: M.Yes(Nat.is_lt(mi, 10n)), +hd: T.Le(d, 1n), +q4: T.Le(q, 4n), +far: Two.Far_o(tt, b, lo), +reach: Reach_a(tt, d, q, k), +room: Room_a(q, Nat.add(k, Nat.mul(3n, mi)), c)) ->
    Baked_a(t, warm, False{}, q, k, d, a, s, mi, c, p, b, no, todo, Tr.mcook(r, a, s, Tr.Kl{mi, p, tn}, K.gain_of(t), K.full_of(t), cs, False{}, Tr.Bl{b, lo, no}, todo, y, 3n)):
  match r a s:
    case True{} 1n+(+a) 1n+(+s):
      heat_a(U32.is_lt(K.step_of(t, p), K.full_of(t)), t, warm, q, k, d, a, s, mi, c, p, b, no, todo, tt, lo, tn, cs, y, ty, h0, stepped(U32.is_lt(K.step_of(t, p), K.full_of(t)), t, c, p, cl, {==}), hd, q4, far, reach, room)
    case True{} 0n +s:
      same_a(t, warm, q, k, d, 0n, s, mi, c, p, b, no, todo, tt, lo, p, tn, c, 0n, 0n, cl, {==}, Ov1.rest_same(c), K.over_none(t), Inl{({==}, {==})}, A.le_add_r(c, 1n), hd, q4, far, reach, room, Inr{Inr{Inl{{==}}}})
    case True{} 1n+(+a) 0n:
      same_a(t, warm, q, k, d, 1n+a, 0n, mi, c, p, b, no, todo, tt, lo, p, tn, c, 0n, 0n, cl, {==}, Ov1.rest_same(c), K.over_none(t), Inl{({==}, {==})}, A.le_add_r(c, 1n), hd, q4, far, reach, room, Inr{Inr{Inr{{==}}}})
    case False{} +a +s:
      same_a(t, warm, q, k, d, a, s, mi, c, p, b, no, todo, tt, lo, p, tn, c, 0n, 0n, cl, {==}, Ov1.rest_same(c), K.over_none(t), Inl{({==}, {==})}, A.le_add_r(c, 1n), hd, q4, far, reach, room, Inr{Inl{not_ready(warm, Nat.is_lt(mi, 10n), m10, e)}})

# The belt is shut: the last item is far, so a tick or more may pass in vain.
def due_a(+tt: Nat, +d: Nat, +q: Nat, +k: Nat, +q0: T.Le(q, 0n), +far: T.Le(18n, tt), +r: Reach_a(tt, d, q, k)) -> T.Le(1n, k):
  match r:
    case Inl{+z}:
      Two.is_clash(T.Le(1n, k), A.le_trans(18n, tt, 0n, far, z))
    case Inr{+z}:
      Ov1.due_shut.of(k, T.lin(T.Claim{T.K{1n}, T.Times{5n, T.V{0n}}}, [T.Claim{T.K{18n}, T.V{1n}}, T.Claim{T.V{2n}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.V{3n}}, T.Plus{T.K{17n}, T.Plus{T.V{2n}, T.Times{5n, T.V{0n}}}}}], [k, tt, q, d], (far, (q0, (z, Unit{}))), {==}))

def eq_60(+n: Nat, +b: Bool, +e: {n == 0n : Nat}) -> {Nat.is_eq(n, 60n) == False{} : Bool}:
  %Equal.sym(Nat, n, 0n, e) : {Nat.is_eq(_, 60n) == False{} : Bool}
  {==}

# A second item in the same update: the belt is awake already if the first one came.
def woken_on(+to: Nat, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +b1: Two.Pos, +no1: Nat, +todo1: +List<Nat>, +b2: Two.Pos, +w: Od.Woken(to, b, no, todo, b1, no1, todo1)) -> Od.Woken(to, b, no, todo, b2, 0n, M.wake(Nat.is_eq(no1, 60n), to, todo1)):
  match w:
    case Inl{(+e0, (+e1, +e2))}:
      %Equal.sym(Nat, no1, no, e1) : Od.Woken(to, b, no, todo, b2, 0n, M.wake(Nat.is_eq(_, 60n), to, todo1))
      %Equal.sym(+List<Nat>, todo1, todo, e2) : Od.Woken(to, b, no, todo, b2, 0n, M.wake(Nat.is_eq(no, 60n), to, _))
      Inr{({==}, {==})}
    case Inr{(+e1, +e2)}:
      %Equal.sym(Bool, Nat.is_eq(no1, 60n), False{}, eq_60(no1, False{}, e1)) : Od.Woken(to, b, no, todo, b2, 0n, M.wake(_, to, todo1))
      Inr{({==}, e2)}

def dump_a_in(+t: M.Timing, +warm: Bool, +q: Nat, +k: Nat, +d: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +a1: Nat, +s1: Nat, +j: Nat, +p1: U32, +i: Nat, +b1: Two.Pos, +no1: Nat, +todo1: +List<Nat>, +b2: Two.Pos, +k1: Nat, +c1: Nat, +w: Nat, +r: Nat, +o: Nat,
  +wk: Work(t, warm, a, s, Nat.add(mi, Two.size(b)), c, a1, s1, Nat.add(1n+j, Two.size(b1)), p1, c1, w, r, p, o), +room: Room_a(q, Nat.add(k1, Nat.mul(3n, 1n+j)), Nat.add(c1, 1n)), +more: T.Le(k, k1), +wok: Od.Woken(3n, b, no, todo, b1, no1, todo1), +ps: Pushed_a(q, k1, d, Two.size(b1), b2, lo)) ->
    Baked_a(t, warm, True{}, q, k, d, a, s, mi, c, p, b, no, todo, Tr.Kv{a1, s1, Tr.Kl{j, p1, 1n+i}, Tr.Bl{b2, lo, 0n}, M.wake(Nat.is_eq(no1, 60n), 3n, todo1)}):
  (+t2, +j1) = ps
  (+far, +j2) = j1
  (+reach, +sz) = j2
  (+z1, +z2) = sz
  (3n+k1, (t2, (c1, (w, (r, (o, (work_push(t, warm, a, s, Nat.add(mi, Two.size(b)), c, a1, s1, Nat.add(1n+j, Two.size(b1)), Nat.add(j, Two.size(b2)), p1, c1, w, r, p, o,
        (T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.V{0n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [j, Two.size(b1), Two.size(b2)], (z2, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}}, [T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}], [j, Two.size(b2), Two.size(b1)], (z1, Unit{}), {==})), wk),
      (far, (reach, (room_a_to(q, Nat.add(k1, Nat.mul(3n, 1n+j)), Nat.add(c1, 1n), Nat.add(3n+k1, Nat.mul(3n, j)), Nat.add(c1, 1n), T.lin(T.Claim{T.Plus{T.Plus{T.K{3n}, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Plus{T.V{0n}, T.Times{3n, T.Plus{T.K{1n}, T.V{1n}}}}}, [], [k1, j], Unit{}, {==}), A.le_refl(Nat.add(c1, 1n)), room),
        (A.le_trans(k, k1, 3n+k1, more, A.le_add_l(3n, k1)), (Inl{A.zero_le(2n+k1)}, woken_on(3n, b, no, todo, b1, no1, todo1, b2, wok)))))))))))))

def dump_a_at(x: Maybe<&2, Nat>, +t: M.Timing, +warm: Bool, +q: Nat, +k: Nat, +d: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +y: U32, +ty: T.Below(y, M.one()), +a1: Nat, +s1: Nat, +j: Nat, +p1: U32, +tn: Nat, +b1: Two.Pos, +no1: Nat, +todo1: +List<Nat>, +k1: Nat, +t1: Nat, +c1: Nat, +w: Nat, +r: Nat, +o: Nat,
  +hd: T.Le(d, 1n), +q0: T.Le(q, 0n), +ch: Got(Two.can(Tr.open_at(False{}, lo), b1), x), +wk: Work(t, warm, a, s, Nat.add(mi, Two.size(b)), c, a1, s1, Nat.add(1n+j, Two.size(b1)), p1, c1, w, r, p, o), +far: Two.Far_o(t1, b1, lo), +reach: Reach_a(t1, d, q, k1), +room: Room_a(q, Nat.add(k1, Nat.mul(3n, 1n+j)), Nat.add(c1, 1n)), +more: T.Le(k, k1), +wok: Od.Woken(3n, b, no, todo, b1, no1, todo1)) ->
    Baked_a(t, warm, True{}, q, k, d, a, s, mi, c, p, b, no, todo, Tr.mcraft(x, a1, s1, j, p1, tn, Tr.Bl{b1, lo, no1}, todo1, y, 3n)):
  match x:
    case None{}:
      (k1, (t1, (c1, (w, (r, (o, (wk, (far, (reach, (room, (more, (Inl{due_a(t1, d, q, k1, q0, Two.shut_far_o(U32.is_le(M.gap(), lo), b1, t1, lo, ch, {==}, far), reach)}, wok))))))))))))
    case Some{+i}:
      dump_a_in(t, warm, q, k, d, a, s, mi, c, p, b, no, todo, lo, a1, s1, j, p1, i, b1, no1, todo1, Two.pushed(b1, y), k1, c1, w, r, o, wk, room, more, wok, push_a(Tr.open_at(False{}, lo), b1, y, ty, t1, lo, ch, q, k1, d, hd, far, reach))

def dump_a(due: Bool, v: Tr.Kv, +t: M.Timing, +warm: Bool, +q: Nat, +k: Nat, +d: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +cs: +List<Nat>, +y: U32, +ty: T.Below(y, M.one()), +h0: M.Yes(has0(cs)), +hd: T.Le(d, 1n), +q0: Zero(due, q), +h: Baked_a(t, warm, False{}, q, k, d, a, s, mi, c, p, b, no, todo, v)) ->
    Baked_a(t, warm, due, q, k, d, a, s, mi, c, p, b, no, todo, Tr.mdump(due, v, cs, False{}, y, 3n)):
  match due v:
    case True{} Tr.Kv{+a1, +s1, Tr.Kl{0n, +p1, +tn}, Tr.Bl{+b1, +lo1, +no1}, +todo1}:
      (+k1, +h1) = h
      (+t1, +h2) = h1
      (+c1, +h3) = h2
      (+w, +h4) = h3
      (+r, +h5a) = h4
      (+o, +h5) = h5a
      (+wk, +h6) = h5
      (+far, +h7) = h6
      (+reach, +h8) = h7
      (+room, +h9) = h8
      (+more, +i1) = h9
      (+un, +wok) = i1
      (k1, (t1, (c1, (w, (r, (o, (wk, (far, (reach, (room, (more, (Inr{{==}}, wok))))))))))))
    case True{} Tr.Kv{+a1, +s1, Tr.Kl{1n+(+j), +p1, +tn}, Tr.Bl{+b1, +lo1, +no1}, +todo1}:
      (+k1, +h1) = h
      (+t1, +h2) = h1
      (+c1, +h3) = h2
      (+w, +h4) = h3
      (+r, +h5a) = h4
      (+o, +h5) = h5a
      (+wk, +h6) = h5
      (+far, +h7) = h6
      (+reach, +h8) = h7
      (+room, +h9) = h8
      (+more, +i1) = h9
      (+un, +wok) = i1
      dump_a_at(Tr.offer(cs, tn, False{}, Tr.Bl{b1, lo1, no1}), t, warm, q, k, d, a, s, mi, c, p, b, no, todo, lo1, y, ty, a1, s1, j, p1, tn, b1, no1, todo1, k1, t1, c1, w, r, o, hd, q0, got(Two.can(Tr.open_at(False{}, lo1), b1), cs, tn, h0), wk, far, reach, room, more, wok)
    case False{} v:
      h

# A mixer's whole update.
def kiln_a(+tk: B.Tick, +t: M.Timing, +q: Nat, +k: Nat, +d: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +tt: Nat, +lo: U32, +tn: Nat, +cs: +List<Nat>, +y: U32, +ty: T.Below(y, M.one()), +h0: M.Yes(has0(cs)),
  +cl: K.Clk(t, c, p), +q0: Zero(B.fire_of(tk), q), +hd: T.Le(d, 1n), +q4: T.Le(q, 4n), +far: Two.Far_o(tt, b, lo), +reach: Reach_a(tt, d, q, k), +room: Room_a(q, Nat.add(k, Nat.mul(3n, mi)), c)) ->
    Baked_a(t, B.warm_of(tk), B.fire_of(tk), q, k, d, a, s, mi, c, p, b, no, todo, Tr.mkiln(tk, a, s, Tr.Kl{mi, p, tn}, K.gain_of(t), K.full_of(t), cs, False{}, Tr.Bl{b, lo, no}, todo, y, 3n)):
  dump_a(B.fire_of(tk), Tr.mcook(Tr.ready(tk, mi), a, s, Tr.Kl{mi, p, tn}, K.gain_of(t), K.full_of(t), cs, False{}, Tr.Bl{b, lo, no}, todo, y, 3n), t, B.warm_of(tk), q, k, d, a, s, mi, c, p, b, no, todo, cs, y, ty, h0, hd, q0,
    cook_a(Tr.ready(tk, mi), a, s, t, B.warm_of(tk), q, k, d, mi, c, p, b, no, todo, tt, lo, tn, cs, y, ty, h0, cl, {==},
      few_a(q, k, mi, c, A.le_trans(c, 79n, 80n, K.clk_le(t, c, p, cl), {==}), room), hd, q4, far, reach, room))

# ---- Mixers B and C: one belt for both ----
#
# q: ticks until the mixers next push out what waits, every fifth tick. k: so many of these ticks may pass in vain; each
# push adds 2. tt: the last item is at most so many visits from the end. d: 1 once the belt had its visit in this tick.

# The last item is past the entrance in time.
def Reach_b(+tt: Nat, +d: Nat, +q: Nat, +k: Nat) -> Data:
  Either<&2, &2, T.Le(tt, 0n), T.Le(Nat.add(tt, d), Nat.add(3n, Ov1.far_off(q, k)))>

# What waits is gone before both of the next crafts end. x, yy: ticks that the two crafts still take.
def Room_b(+q: Nat, +kk: Nat, +x: Nat, +yy: Nat) -> Data:
  Either<&2, &2, T.Le(kk, 0n), Either<&2, &2, T.Le(Nat.add(Ov1.far_off(q, kk), 15n), x), Either<&2, &2, T.Le(Nat.add(Ov1.far_off(q, kk), 15n), yy), M.Both(T.Le(Nat.add(Ov1.far_off(q, kk), 5n), x), T.Le(Nat.add(Ov1.far_off(q, kk), 5n), yy))>>>

def fore(+q: Nat, +kk: Nat, +k1: Nat, +n: Nat, +x: Nat, +x1: Nat, +lk: T.Le(k1, kk), +lx: T.Le(x, x1), +a: T.Le(Nat.add(Ov1.far_off(q, kk), n), x)) -> T.Le(Nat.add(Ov1.far_off(q, k1), n), x1):
  T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{5n, T.V{1n}}}, T.V{2n}}, T.V{3n}}, [T.Claim{T.Times{5n, T.V{1n}}, T.Times{5n, T.V{4n}}}, T.Claim{T.V{5n}, T.V{3n}}, T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{5n, T.V{4n}}}, T.V{2n}}, T.V{5n}}], [q, k1, n, x1, kk, x], ({T.lin(T.Claim{T.Times{5n, T.V{0n}}, T.Times{5n, T.V{1n}}}, [T.Claim{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [k1, kk], ({T.lin(T.Claim{T.Times{3n, T.V{0n}}, T.Times{3n, T.V{1n}}}, [T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}, T.Claim{T.V{0n}, T.V{1n}}], [k1, kk], (lk, (lk, (lk, Unit{}))), {==}) : T.Le(Nat.mul(3n, k1), Nat.mul(3n, kk))}, (lk, (lk, Unit{}))), {==}) : T.Le(Nat.mul(5n, k1), Nat.mul(5n, kk))}, (lx, (a, Unit{}))), {==})

def room_b_to(+q: Nat, +kk: Nat, +x: Nat, +yy: Nat, +k1: Nat, +x1: Nat, +y1: Nat, +lk: T.Le(k1, kk), +lx: T.Le(x, x1), +ly: T.Le(yy, y1), +h: Room_b(q, kk, x, yy)) -> Room_b(q, k1, x1, y1):
  match h:
    case Inl{+a}:
      Inl{A.le_trans(k1, kk, 0n, lk, a)}
    case Inr{Inl{+a}}:
      Inr{Inl{fore(q, kk, k1, 15n, x, x1, lk, lx, a)}}
    case Inr{Inr{Inl{+a}}}:
      Inr{Inr{Inl{fore(q, kk, k1, 15n, yy, y1, lk, ly, a)}}}
    case Inr{Inr{Inr{(+a, +b)}}}:
      Inr{Inr{Inr{(fore(q, kk, k1, 5n, x, x1, lk, lx, a), fore(q, kk, k1, 5n, yy, y1, lk, ly, b))}}}

def room_b_swap(+q: Nat, +kk: Nat, +x: Nat, +yy: Nat, +h: Room_b(q, kk, x, yy)) -> Room_b(q, kk, yy, x):
  match h:
    case Inl{a}:
      Inl{a}
    case Inr{Inl{a}}:
      Inr{Inr{Inl{a}}}
    case Inr{Inr{Inl{a}}}:
      Inr{Inl{a}}
    case Inr{Inr{Inr{(a, b)}}}:
      Inr{Inr{Inr{(b, a)}}}

# A craft ends.
def room_b_new(+q: Nat, +kk: Nat, +x: Nat, +yy: Nat, +k1: Nat, +q4: T.Le(q, 4n), +y30: T.Le(yy, 80n), +one_: T.Le(x, 0n), +up: T.Le(k1, 2n+kk), +h: Room_b(q, kk, x, yy)) -> Room_b(q, k1, 80n, yy):
  match h:
    case Inl{+a}:
      Inr{Inl{T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{5n, T.V{1n}}}, T.K{15n}}, T.K{80n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{3n, T.V{1n}}}, T.Times{2n, T.V{2n}}}, T.K{10n}}, T.Claim{T.V{1n}, T.Plus{T.K{2n}, T.V{2n}}}, T.Claim{T.V{1n}, T.Plus{T.K{2n}, T.V{2n}}}], [q, k1, kk], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{3n, T.V{1n}}}, T.Times{2n, T.V{2n}}}, T.K{10n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{4n, T.V{2n}}}, T.K{6n}}, T.Claim{T.V{1n}, T.Plus{T.K{2n}, T.V{2n}}}, T.Claim{T.V{1n}, T.Plus{T.K{2n}, T.V{2n}}}], [q, k1, kk], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{4n, T.V{2n}}}, T.K{6n}}, [T.Claim{T.Plus{T.V{0n}, T.Times{4n, T.V{2n}}}, T.K{4n}}, T.Claim{T.V{2n}, T.K{0n}}, T.Claim{T.V{1n}, T.Plus{T.K{2n}, T.V{2n}}}], [q, k1, kk], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{4n, T.V{1n}}}, T.K{4n}}, [T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.V{1n}}}, T.K{4n}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [q, kk], ({T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.V{1n}}}, T.K{4n}}, [T.Claim{T.V{0n}, T.K{4n}}, T.Claim{T.V{1n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{0n}}], [q, kk], (q4, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(q, Nat.mul(2n, kk)), 4n)}, (a, (a, Unit{}))), {==}) : T.Le(Nat.add(q, Nat.mul(4n, kk)), 4n)}, (a, (up, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(q, k1), Nat.mul(4n, kk)), 6n)}, (up, (up, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(q, Nat.mul(3n, k1)), Nat.mul(2n, kk)), 10n)}, (up, (up, Unit{}))), {==})}}
    case Inr{Inl{+a}}:
      Two.is_clash(Room_b(q, k1, 80n, yy), T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.V{2n}}}, T.K{15n}}, T.V{0n}}], [x, q, kk], (one_, (a, Unit{})), {==}))
    case Inr{Inr{Inl{+a}}}:
      Inr{Inr{Inr{(T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{5n, T.V{1n}}}, T.K{5n}}, T.K{80n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{3n, T.V{1n}}}, T.Times{2n, T.V{2n}}}, T.K{71n}}, T.Claim{T.V{1n}, T.Plus{T.K{2n}, T.V{2n}}}, T.Claim{T.V{1n}, T.Plus{T.K{2n}, T.V{2n}}}], [q, k1, kk], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{3n, T.V{1n}}}, T.Times{2n, T.V{2n}}}, T.K{71n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{4n, T.V{2n}}}, T.K{67n}}, T.Claim{T.V{1n}, T.Plus{T.K{2n}, T.V{2n}}}, T.Claim{T.V{1n}, T.Plus{T.K{2n}, T.V{2n}}}], [q, k1, kk], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.Times{4n, T.V{2n}}}, T.K{67n}}, [T.Claim{T.V{3n}, T.K{80n}}, T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{5n, T.V{2n}}}, T.K{15n}}, T.V{3n}}, T.Claim{T.V{1n}, T.Plus{T.K{2n}, T.V{2n}}}], [q, k1, kk, yy], (y30, (a, (up, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(q, k1), Nat.mul(4n, kk)), 67n)}, (up, (up, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(q, Nat.mul(3n, k1)), Nat.mul(2n, kk)), 71n)}, (up, (up, Unit{}))), {==}),
        T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{5n, T.V{1n}}}, T.K{5n}}, T.V{2n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Times{4n, T.V{1n}}}, T.V{3n}}, T.K{7n}}, T.V{2n}}, T.Claim{T.V{1n}, T.Plus{T.K{2n}, T.V{3n}}}], [q, k1, yy, kk], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Times{4n, T.V{1n}}}, T.V{2n}}, T.K{7n}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Times{3n, T.V{2n}}}, T.K{11n}}, T.V{3n}}, T.Claim{T.V{1n}, T.Plus{T.K{2n}, T.V{2n}}}, T.Claim{T.V{1n}, T.Plus{T.K{2n}, T.V{2n}}}], [q, k1, kk, yy], ({T.lin(T.Claim{T.Plus{T.Plus{T.Plus{T.V{0n}, T.Times{2n, T.V{1n}}}, T.Times{3n, T.V{2n}}}, T.K{11n}}, T.V{3n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Times{5n, T.V{2n}}}, T.K{15n}}, T.V{3n}}, T.Claim{T.V{1n}, T.Plus{T.K{2n}, T.V{2n}}}, T.Claim{T.V{1n}, T.Plus{T.K{2n}, T.V{2n}}}], [q, k1, kk, yy], (a, (up, (up, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(q, Nat.mul(2n, k1)), Nat.mul(3n, kk)), 11n), yy)}, (up, (up, Unit{}))), {==}) : T.Le(Nat.add(Nat.add(Nat.add(q, Nat.mul(4n, k1)), kk), 7n), yy)}, (up, Unit{})), {==}))}}}
    case Inr{Inr{Inr{(+a, +b)}}}:
      Two.is_clash(Room_b(q, k1, 80n, yy), T.lin(T.Claim{T.K{1n}, T.K{0n}}, [T.Claim{T.V{0n}, T.K{0n}}, T.Claim{T.Plus{T.Plus{T.V{1n}, T.Times{5n, T.V{2n}}}, T.K{5n}}, T.V{0n}}], [x, q, kk], (one_, (a, Unit{})), {==}))

def few_b.of(+q: Nat, +k: Nat, +mi: Nat, +my: Nat, +x: Nat, +x30: T.Le(x, 80n), +a: T.Le(Nat.add(Ov1.far_off(q, Nat.add(k, Nat.mul(2n, Nat.add(mi, my)))), 5n), x)) -> M.Yes(Nat.is_lt(mi, 10n)):
  few_of(mi, T.lin(T.Claim{T.Times{10n, T.V{0n}}, T.K{80n}}, [T.Claim{T.V{1n}, T.K{80n}}, T.Claim{T.Plus{T.Plus{T.V{2n}, T.Times{5n, T.Plus{T.V{3n}, T.Times{2n, T.Plus{T.V{0n}, T.V{4n}}}}}}, T.K{5n}}, T.V{1n}}], [mi, x, q, k, my], (x30, (a, Unit{})), {==}))

def few_b(+q: Nat, +k: Nat, +mi: Nat, +my: Nat, +x: Nat, +yy: Nat, +x30: T.Le(x, 80n), +y30: T.Le(yy, 80n), +h: Room_b(q, Nat.add(k, Nat.mul(2n, Nat.add(mi, my))), x, yy)) -> M.Yes(Nat.is_lt(mi, 10n)):
  match h:
    case Inl{+a}:
      A.lt_of_succ_le(mi, 10n, T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.K{10n}}, [T.Claim{T.Plus{T.V{1n}, T.Times{2n, T.Plus{T.V{0n}, T.V{2n}}}}, T.K{0n}}], [mi, k, my], (a, Unit{}), {==}))
    case Inr{Inl{+a}}:
      few_b.of(q, k, mi, my, x, x30, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{5n}}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.K{15n}}, T.V{1n}}], [Ov1.far_off(q, Nat.add(k, Nat.mul(2n, Nat.add(mi, my)))), x], (a, Unit{}), {==}))
    case Inr{Inr{Inl{+a}}}:
      few_b.of(q, k, mi, my, yy, y30, T.lin(T.Claim{T.Plus{T.V{0n}, T.K{5n}}, T.V{1n}}, [T.Claim{T.Plus{T.V{0n}, T.K{15n}}, T.V{1n}}], [Ov1.far_off(q, Nat.add(k, Nat.mul(2n, Nat.add(mi, my)))), yy], (a, Unit{}), {==}))
    case Inr{Inr{Inr{(+a, +b)}}}:
      few_b.of(q, k, mi, my, x, x30, a)

# An item more on the belt. n: the items on it before.
def Pushed_b(+q: Nat, +k: Nat, +d: Nat, +n: Nat, +b1: Two.Pos, +lo: U32) -> Data:
  Sigma<&2, &2, Nat, +t1 => M.Both(Bt.Far_s(t1, b1, lo), M.Both(Reach_b(t1, d, q, 2n+k), Two.Same(Two.size(b1), 1n+n)))>

def reach_b_on(+t1: Nat, +tt: Nat, +d: Nat, +q: Nat, +k: Nat, +hd: T.Le(d, 1n), +up: Either<&2, &2, T.Le(t1, 12n), T.Le(t1, 5n+tt)>, +r: Reach_b(tt, d, q, k)) -> T.Le(Nat.add(t1, d), Nat.add(3n, Ov1.far_off(q, 2n+k))):
  match up r:
    case Inl{+a} r:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{3n}, T.Plus{T.V{2n}, T.Times{5n, T.Plus{T.K{2n}, T.V{3n}}}}}}, [T.Claim{T.V{0n}, T.K{12n}}, T.Claim{T.V{1n}, T.K{1n}}], [t1, d, q, k], (a, (hd, Unit{})), {==})
    case Inr{+a} Inl{+z}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{3n}, T.Plus{T.V{2n}, T.Times{5n, T.Plus{T.K{2n}, T.V{3n}}}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{5n}, T.V{4n}}}, T.Claim{T.V{4n}, T.K{0n}}, T.Claim{T.V{1n}, T.K{1n}}], [t1, d, q, k, tt], (a, (z, (hd, Unit{}))), {==})
    case Inr{+a} Inr{+z}:
      T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{3n}, T.Plus{T.V{2n}, T.Times{5n, T.Plus{T.K{2n}, T.V{3n}}}}}}, [T.Claim{T.V{0n}, T.Plus{T.K{5n}, T.V{4n}}}, T.Claim{T.Plus{T.V{4n}, T.V{1n}}, T.Plus{T.K{3n}, T.Plus{T.V{2n}, T.Times{5n, T.V{3n}}}}}], [t1, d, q, k, tt], (a, (z, Unit{})), {==})

def push_b.of(+q: Nat, +k: Nat, +d: Nat, +n: Nat, +b1: Two.Pos, +lo: U32, +tt: Nat, +hd: T.Le(d, 1n), +r: Reach_b(tt, d, q, k), +nw: Bt.Newest_s(tt, n, b1, lo)) -> Pushed_b(q, k, d, n, b1, lo):
  (+t1, +n1) = nw
  (+hb, +n2) = n1
  (+far, +n3) = n2
  (+more, +n4) = n3
  (+up, +sz) = n4
  (t1, (hb, (Inr{reach_b_on(t1, tt, d, q, k, hd, up, r)}, one_more(n, Two.size(b1), sz))))

def push_b(+open: Bool, +b: Two.Pos, +y: U32, +ty: T.Below(y, M.one()), +tt: Nat, +lo: U32, +c: M.Yes(Two.can(open, b)), +q: Nat, +k: Nat, +d: Nat, +hd: T.Le(d, 1n), +h: Bt.Far_s(tt, b, lo), +r: Reach_b(tt, d, q, k)) -> Pushed_b(q, k, d, Two.size(b), Two.pushed(b, y), lo):
  push_b.of(q, k, d, Two.size(b), Two.pushed(b, y), lo, tt, hd, r, Bt.newest_s(open, b, y, ty, tt, lo, c, h))

# After a mixer's update: a, s, mi, c, b, no, todo were its spore pods, pyratite, blast compound and ticks to go, and its belt and the order.
def Baked_b(+t: M.Timing, +warm: Bool, +due: Bool, +q: Nat, +k: Nat, +d: Nat, +my: Nat, +yy: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, v: Tr.Kv) -> Data:
  match v:
    case Tr.Kv{+a1, +s1, Tr.Kl{+m1, +p1, tn}, Tr.Bl{+b1, +lo1, +no1}, +todo1}:
      Sigma<&2, &2, Nat, +k1 => Sigma<&2, &2, Nat, +t1 => Sigma<&2, &2, Nat, +c1 => Sigma<&2, &2, Nat, +w => Sigma<&2, &2, Nat, +r => Sigma<&2, &2, Nat, +o =>
        M.Both(Work(t, warm, a, s, Nat.add(mi, Two.size(b)), c, a1, s1, Nat.add(m1, Two.size(b1)), p1, c1, w, r, p, o), M.Both(Bt.Far_s(t1, b1, lo1), M.Both(Reach_b(t1, d, q, k1),
          M.Both(Room_b(q, Nat.add(k1, Nat.mul(2n, Nat.add(m1, my))), Nat.add(c1, 1n), yy), M.Both(T.Le(k, k1), M.Both(Due(due, m1, k1), Od.Woken(4n, b, no, todo, b1, no1, todo1)))))))>>>>>>

def crafted_b_in(+t: M.Timing, +warm: Bool, +q: Nat, +k: Nat, +d: Nat, +my: Nat, +yy: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +p1: U32, +i: Nat, +b1: Two.Pos, +cl: K.Clk(t, 79n, p1), +c1: T.Le(c, 0n), +fl: K.Full(t, p, p1), +q4: T.Le(q, 4n), +y30: T.Le(yy, 80n), +room: Room_b(q, Nat.add(k, Nat.mul(2n, Nat.add(mi, my))), c, yy), +ps: Pushed_b(q, k, d, Two.size(b), b1, lo)) ->
    Baked_b(t, warm, False{}, q, k, d, my, yy, 1n+a, 1n+s, mi, c, p, b, no, todo, Tr.Kv{a, s, Tr.Kl{mi, p1, 1n+i}, Tr.Bl{b1, lo, 0n}, M.wake(Nat.is_eq(no, 60n), 4n, todo)}):
  (+t1, +j1) = ps
  (+far, +j2) = j1
  (+reach, +sz) = j2
  (+s1, +s2) = sz
  (2n+k, (t1, (79n, (1n, (1n, (0n, ((cl, ({==}, (one_same(a), (one_same(s), ((T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.Plus{T.V{0n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [mi, Two.size(b), Two.size(b1)], (s2, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.V{0n}, T.V{2n}}, T.K{1n}}}, [T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}], [mi, Two.size(b1), Two.size(b)], (s1, Unit{}), {==})), (Ov1.craft_same(c, c1), (K.over_none(t), (Inr{({==}, fl)}, Inl{{==}})))))))),
    (far, (reach, (room_b_new(q, Nat.add(k, Nat.mul(2n, Nat.add(mi, my))), c, yy, Nat.add(2n+k, Nat.mul(2n, Nat.add(mi, my))), q4, y30, c1, A.le_refl(2n+Nat.add(k, Nat.mul(2n, Nat.add(mi, my)))), room), (A.le_add_l(2n, k), (Unit{}, Inr{({==}, {==})}))))))))))))

def crafted_b(x: Maybe<&2, Nat>, +t: M.Timing, +warm: Bool, +q: Nat, +k: Nat, +d: Nat, +my: Nat, +yy: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +tt: Nat, +lo: U32, +open: Bool, +y: U32, +ty: T.Below(y, M.one()), +p1: U32, +tn: Nat, +cl: K.Clk(t, 79n, p1), +c1: T.Le(c, 0n), +fl: K.Full(t, p, p1), +hd: T.Le(d, 1n), +q4: T.Le(q, 4n), +y30: T.Le(yy, 80n), +far: Bt.Far_s(tt, b, lo), +reach: Reach_b(tt, d, q, k), +room: Room_b(q, Nat.add(k, Nat.mul(2n, Nat.add(mi, my))), c, yy), +ch: Got(Two.can(open, b), x)) ->
    Baked_b(t, warm, False{}, q, k, d, my, yy, 1n+a, 1n+s, mi, c, p, b, no, todo, Tr.mcraft(x, a, s, mi, p1, tn, Tr.Bl{b, lo, no}, todo, y, 4n)):
  match x:
    case None{}:
      (k, (tt, (79n, (1n, (1n, (0n, ((cl, ({==}, (one_same(a), (one_same(s), ((T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}}, [], [mi, Two.size(b)], Unit{}, {==}), T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.K{1n}}}, [], [mi, Two.size(b)], Unit{}, {==})), (Ov1.craft_same(c, c1), (K.over_none(t), (Inr{({==}, fl)}, Inl{{==}})))))))),
        (far, (reach, (room_b_new(q, Nat.add(k, Nat.mul(2n, Nat.add(mi, my))), c, yy, Nat.add(k, Nat.mul(2n, Nat.add(1n+mi, my))), q4, y30, c1, T.lin(T.Claim{T.Plus{T.V{0n}, T.Times{2n, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}}, T.Plus{T.K{2n}, T.Plus{T.V{0n}, T.Times{2n, T.Plus{T.V{1n}, T.V{2n}}}}}}, [], [k, mi, my], Unit{}, {==}), room), (A.le_refl(k), (Unit{}, Inl{({==}, ({==}, {==}))}))))))))))))
    case Some{+i}:
      crafted_b_in(t, warm, q, k, d, my, yy, a, s, mi, c, p, b, no, todo, lo, p1, i, Two.pushed(b, y), cl, c1, fl, q4, y30, room, push_b(open, b, y, ty, tt, lo, ch, q, k, d, hd, far, reach))

# No craft ends.
def same_b(+t: M.Timing, +warm: Bool, +q: Nat, +k: Nat, +d: Nat, +my: Nat, +yy: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +tt: Nat, +lo: U32, +p1: U32, +tn: Nat, +c1: Nat, +w: Nat, +o: Nat, +cl: K.Clk(t, c1, p1), +w2: T.Le(w, 2n), +cw: Two.Same(Nat.add(c, o), Nat.add(w, c1)), +ot: K.Over_ok(t, o), +dd: Ov1.Did(t, w, p, p1), +less: T.Le(c, Nat.add(c1, 1n)), +hd: T.Le(d, 1n), +q4: T.Le(q, 4n), +y30: T.Le(yy, 80n), +far: Bt.Far_s(tt, b, lo), +reach: Reach_b(tt, d, q, k), +room: Room_b(q, Nat.add(k, Nat.mul(2n, Nat.add(mi, my))), c, yy), +why: Why(warm, a, s, w)) ->
    Baked_b(t, warm, False{}, q, k, d, my, yy, a, s, mi, c, p, b, no, todo, Tr.Kv{a, s, Tr.Kl{mi, p1, tn}, Tr.Bl{b, lo, no}, todo}):
  (k, (tt, (c1, (w, (0n, (o, ((cl, (w2, (none_same(a), (none_same(s), (none_same(Nat.add(mi, Two.size(b))), (cw, (ot, (dd, why)))))))),
    (far, (reach, (room_b_to(q, Nat.add(k, Nat.mul(2n, Nat.add(mi, my))), c, yy, Nat.add(k, Nat.mul(2n, Nat.add(mi, my))), Nat.add(c1, 1n), yy, A.le_refl(Nat.add(k, Nat.mul(2n, Nat.add(mi, my)))), less, A.le_refl(yy), room), (A.le_refl(k), (Unit{}, Inl{({==}, ({==}, {==}))}))))))))))))

def pred_b(c: Nat) -> T.Le(c, Nat.add(A.pred(c), 1n)):
  match c:
    case 0n:
      {==}
    case 1n+(+c):
      T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{0n}, T.K{1n}}}, [], [c], Unit{}, {==})

def heat_b(b1: Bool, +t: M.Timing, +warm: Bool, +q: Nat, +k: Nat, +d: Nat, +my: Nat, +yy: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +tt: Nat, +lo: U32, +tn: Nat, +cs: +List<Nat>, +side: Bool, +y: U32, +ty: T.Below(y, M.one()), +h0: M.Yes(has0(cs)), +st: Stepped(t, c, p, b1), +hd: T.Le(d, 1n), +q4: T.Le(q, 4n), +y30: T.Le(yy, 80n), +far: Bt.Far_s(tt, b, lo), +reach: Reach_b(tt, d, q, k), +room: Room_b(q, Nat.add(k, Nat.mul(2n, Nat.add(mi, my))), c, yy)) ->
    Baked_b(t, warm, False{}, q, k, d, my, yy, 1n+a, 1n+s, mi, c, p, b, no, todo, Tr.mheat(b1, a, s, mi, K.step_of(t, p), K.full_of(t), tn, cs, side, Tr.Bl{b, lo, no}, todo, y, 4n)):
  match b1:
    case True{}:
      (+cl, +s1) = st
      (+ot, +fl) = s1
      same_b(t, warm, q, k, d, my, yy, 1n+a, 1n+s, mi, c, p, b, no, todo, tt, lo, K.cap(K.step_of(t, p)), tn, A.pred(c), 1n, K.late(c), cl, {==}, Ov1.pred_same(c), ot, Inr{({==}, fl)}, pred_b(c), hd, q4, y30, far, reach, room, Inl{{==}})
    case False{}:
      (+cl, +s1) = st
      (+c1, +fl) = s1
      crafted_b(Tr.offer(cs, tn, side, Tr.Bl{b, lo, no}), t, warm, q, k, d, my, yy, a, s, mi, c, p, b, no, todo, tt, lo, Tr.open_at(side, lo), y, ty, K.cap((K.step_of(t, p) - K.full_of(t) : U32)), tn, cl, c1, fl, hd, q4, y30, far, reach, room, got(Two.can(Tr.open_at(side, lo), b), cs, tn, h0))

def cook_b(r: Bool, a: Nat, s: Nat, +t: M.Timing, +warm: Bool, +q: Nat, +k: Nat, +d: Nat, +my: Nat, +yy: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +tt: Nat, +lo: U32, +tn: Nat, +cs: +List<Nat>, +side: Bool, +y: U32, +ty: T.Below(y, M.one()), +h0: M.Yes(has0(cs)),
  +cl: K.Clk(t, c, p), +e: {(warm && Nat.is_lt(mi, 10n)) == r : Bool}, +m10: M.Yes(Nat.is_lt(mi, 10n)), +hd: T.Le(d, 1n), +q4: T.Le(q, 4n), +y30: T.Le(yy, 80n), +far: Bt.Far_s(tt, b, lo), +reach: Reach_b(tt, d, q, k), +room: Room_b(q, Nat.add(k, Nat.mul(2n, Nat.add(mi, my))), c, yy)) ->
    Baked_b(t, warm, False{}, q, k, d, my, yy, a, s, mi, c, p, b, no, todo, Tr.mcook(r, a, s, Tr.Kl{mi, p, tn}, K.gain_of(t), K.full_of(t), cs, side, Tr.Bl{b, lo, no}, todo, y, 4n)):
  match r a s:
    case True{} 1n+(+a) 1n+(+s):
      heat_b(U32.is_lt(K.step_of(t, p), K.full_of(t)), t, warm, q, k, d, my, yy, a, s, mi, c, p, b, no, todo, tt, lo, tn, cs, side, y, ty, h0, stepped(U32.is_lt(K.step_of(t, p), K.full_of(t)), t, c, p, cl, {==}), hd, q4, y30, far, reach, room)
    case True{} 0n +s:
      same_b(t, warm, q, k, d, my, yy, 0n, s, mi, c, p, b, no, todo, tt, lo, p, tn, c, 0n, 0n, cl, {==}, Ov1.rest_same(c), K.over_none(t), Inl{({==}, {==})}, A.le_add_r(c, 1n), hd, q4, y30, far, reach, room, Inr{Inr{Inl{{==}}}})
    case True{} 1n+(+a) 0n:
      same_b(t, warm, q, k, d, my, yy, 1n+a, 0n, mi, c, p, b, no, todo, tt, lo, p, tn, c, 0n, 0n, cl, {==}, Ov1.rest_same(c), K.over_none(t), Inl{({==}, {==})}, A.le_add_r(c, 1n), hd, q4, y30, far, reach, room, Inr{Inr{Inr{{==}}}})
    case False{} +a +s:
      same_b(t, warm, q, k, d, my, yy, a, s, mi, c, p, b, no, todo, tt, lo, p, tn, c, 0n, 0n, cl, {==}, Ov1.rest_same(c), K.over_none(t), Inl{({==}, {==})}, A.le_add_r(c, 1n), hd, q4, y30, far, reach, room, Inr{Inl{not_ready(warm, Nat.is_lt(mi, 10n), m10, e)}})

# The belt is shut: the last item is far, so a tick or more may pass in vain.
def due_b(+tt: Nat, +d: Nat, +q: Nat, +k: Nat, +q0: T.Le(q, 0n), +far: T.Le(4n, tt), +r: Reach_b(tt, d, q, k)) -> T.Le(1n, k):
  match r:
    case Inl{+z}:
      Two.is_clash(T.Le(1n, k), A.le_trans(4n, tt, 0n, far, z))
    case Inr{+z}:
      Ov1.due_shut.of(k, T.lin(T.Claim{T.K{1n}, T.Times{5n, T.V{0n}}}, [T.Claim{T.K{4n}, T.V{1n}}, T.Claim{T.V{2n}, T.K{0n}}, T.Claim{T.Plus{T.V{1n}, T.V{3n}}, T.Plus{T.K{3n}, T.Plus{T.V{2n}, T.Times{5n, T.V{0n}}}}}], [k, tt, q, d], (far, (q0, (z, Unit{}))), {==}))

def shut_b.if(c: Bool, +side: Bool, +b: Two.Pos, +tt: Nat, +lo: U32, +e: {Nat.is_le(tt, 3n) == c : Bool}, +no: M.No(Two.can(Tr.open_at(side, lo), b)), +h: Bt.Far_s(tt, b, lo)) -> T.Le(4n, tt):
  match c:
    case True{}:
      Two.is_clash(T.Le(4n, tt), Equal.trans(Bool, False{}, Two.can(Tr.open_at(side, lo), b), True{}, Equal.sym(Bool, Two.can(Tr.open_at(side, lo), b), False{}, no), Bt.free_ok(side, b, tt, lo, e, h)))
    case False{}:
      A.succ_le_of_lt(3n, tt, A.lt_of_le_false(tt, 3n, e))

def dump_b_in(+t: M.Timing, +warm: Bool, +q: Nat, +k: Nat, +d: Nat, +my: Nat, +yy: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +a1: Nat, +s1: Nat, +j: Nat, +p1: U32, +i: Nat, +b1: Two.Pos, +no1: Nat, +todo1: +List<Nat>, +b2: Two.Pos, +k1: Nat, +c1: Nat, +w: Nat, +r: Nat, +o: Nat,
  +wk: Work(t, warm, a, s, Nat.add(mi, Two.size(b)), c, a1, s1, Nat.add(1n+j, Two.size(b1)), p1, c1, w, r, p, o), +room: Room_b(q, Nat.add(k1, Nat.mul(2n, Nat.add(1n+j, my))), Nat.add(c1, 1n), yy), +more: T.Le(k, k1), +wok: Od.Woken(4n, b, no, todo, b1, no1, todo1), +ps: Pushed_b(q, k1, d, Two.size(b1), b2, lo)) ->
    Baked_b(t, warm, True{}, q, k, d, my, yy, a, s, mi, c, p, b, no, todo, Tr.Kv{a1, s1, Tr.Kl{j, p1, 1n+i}, Tr.Bl{b2, lo, 0n}, M.wake(Nat.is_eq(no1, 60n), 4n, todo1)}):
  (+t2, +j1) = ps
  (+far, +j2) = j1
  (+reach, +sz) = j2
  (+z1, +z2) = sz
  (2n+k1, (t2, (c1, (w, (r, (o, (work_push(t, warm, a, s, Nat.add(mi, Two.size(b)), c, a1, s1, Nat.add(1n+j, Two.size(b1)), Nat.add(j, Two.size(b2)), p1, c1, w, r, p, o,
        (T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.V{0n}, T.V{2n}}}, [T.Claim{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}], [j, Two.size(b1), Two.size(b2)], (z2, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{2n}}}, [T.Claim{T.V{1n}, T.Plus{T.K{1n}, T.V{2n}}}], [j, Two.size(b2), Two.size(b1)], (z1, Unit{}), {==})), wk),
      (far, (reach, (room_b_to(q, Nat.add(k1, Nat.mul(2n, Nat.add(1n+j, my))), Nat.add(c1, 1n), yy, Nat.add(2n+k1, Nat.mul(2n, Nat.add(j, my))), Nat.add(c1, 1n), yy, T.lin(T.Claim{T.Plus{T.Plus{T.K{2n}, T.V{0n}}, T.Times{2n, T.Plus{T.V{1n}, T.V{2n}}}}, T.Plus{T.V{0n}, T.Times{2n, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.V{2n}}}}}, [], [k1, j, my], Unit{}, {==}), A.le_refl(Nat.add(c1, 1n)), A.le_refl(yy), room),
        (A.le_trans(k, k1, 2n+k1, more, A.le_add_l(2n, k1)), (Inl{A.zero_le(1n+k1)}, woken_on(4n, b, no, todo, b1, no1, todo1, b2, wok)))))))))))))

def dump_b_at(x: Maybe<&2, Nat>, +t: M.Timing, +warm: Bool, +q: Nat, +k: Nat, +d: Nat, +my: Nat, +yy: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +lo: U32, +side: Bool, +y: U32, +ty: T.Below(y, M.one()), +a1: Nat, +s1: Nat, +j: Nat, +p1: U32, +tn: Nat, +b1: Two.Pos, +no1: Nat, +todo1: +List<Nat>, +k1: Nat, +t1: Nat, +c1: Nat, +w: Nat, +r: Nat, +o: Nat,
  +hd: T.Le(d, 1n), +q0: T.Le(q, 0n), +ch: Got(Two.can(Tr.open_at(side, lo), b1), x), +wk: Work(t, warm, a, s, Nat.add(mi, Two.size(b)), c, a1, s1, Nat.add(1n+j, Two.size(b1)), p1, c1, w, r, p, o), +far: Bt.Far_s(t1, b1, lo), +reach: Reach_b(t1, d, q, k1), +room: Room_b(q, Nat.add(k1, Nat.mul(2n, Nat.add(1n+j, my))), Nat.add(c1, 1n), yy), +more: T.Le(k, k1), +wok: Od.Woken(4n, b, no, todo, b1, no1, todo1)) ->
    Baked_b(t, warm, True{}, q, k, d, my, yy, a, s, mi, c, p, b, no, todo, Tr.mcraft(x, a1, s1, j, p1, tn, Tr.Bl{b1, lo, no1}, todo1, y, 4n)):
  match x:
    case None{}:
      (k1, (t1, (c1, (w, (r, (o, (wk, (far, (reach, (room, (more, (Inl{due_b(t1, d, q, k1, q0, shut_b.if(Nat.is_le(t1, 3n), side, b1, t1, lo, {==}, ch, far), reach)}, wok))))))))))))
    case Some{+i}:
      dump_b_in(t, warm, q, k, d, my, yy, a, s, mi, c, p, b, no, todo, lo, a1, s1, j, p1, i, b1, no1, todo1, Two.pushed(b1, y), k1, c1, w, r, o, wk, room, more, wok, push_b(Tr.open_at(side, lo), b1, y, ty, t1, lo, ch, q, k1, d, hd, far, reach))

def dump_b(due: Bool, v: Tr.Kv, +t: M.Timing, +warm: Bool, +q: Nat, +k: Nat, +d: Nat, +my: Nat, +yy: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +cs: +List<Nat>, +side: Bool, +y: U32, +ty: T.Below(y, M.one()), +h0: M.Yes(has0(cs)), +hd: T.Le(d, 1n), +q0: Zero(due, q), +h: Baked_b(t, warm, False{}, q, k, d, my, yy, a, s, mi, c, p, b, no, todo, v)) ->
    Baked_b(t, warm, due, q, k, d, my, yy, a, s, mi, c, p, b, no, todo, Tr.mdump(due, v, cs, side, y, 4n)):
  match due v:
    case True{} Tr.Kv{+a1, +s1, Tr.Kl{0n, +p1, +tn}, Tr.Bl{+b1, +lo1, +no1}, +todo1}:
      (+k1, +h1) = h
      (+t1, +h2) = h1
      (+c1, +h3) = h2
      (+w, +h4) = h3
      (+r, +h5a) = h4
      (+o, +h5) = h5a
      (+wk, +h6) = h5
      (+far, +h7) = h6
      (+reach, +h8) = h7
      (+room, +h9) = h8
      (+more, +i1) = h9
      (+un, +wok) = i1
      (k1, (t1, (c1, (w, (r, (o, (wk, (far, (reach, (room, (more, (Inr{{==}}, wok))))))))))))
    case True{} Tr.Kv{+a1, +s1, Tr.Kl{1n+(+j), +p1, +tn}, Tr.Bl{+b1, +lo1, +no1}, +todo1}:
      (+k1, +h1) = h
      (+t1, +h2) = h1
      (+c1, +h3) = h2
      (+w, +h4) = h3
      (+r, +h5a) = h4
      (+o, +h5) = h5a
      (+wk, +h6) = h5
      (+far, +h7) = h6
      (+reach, +h8) = h7
      (+room, +h9) = h8
      (+more, +i1) = h9
      (+un, +wok) = i1
      dump_b_at(Tr.offer(cs, tn, side, Tr.Bl{b1, lo1, no1}), t, warm, q, k, d, my, yy, a, s, mi, c, p, b, no, todo, lo1, side, y, ty, a1, s1, j, p1, tn, b1, no1, todo1, k1, t1, c1, w, r, o, hd, q0, got(Two.can(Tr.open_at(side, lo1), b1), cs, tn, h0), wk, far, reach, room, more, wok)
    case False{} v:
      h

# A mixer's whole update.
def kiln_b(+tk: B.Tick, +t: M.Timing, +q: Nat, +k: Nat, +d: Nat, +my: Nat, +yy: Nat, +a: Nat, +s: Nat, +mi: Nat, +c: Nat, +p: U32, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +tt: Nat, +lo: U32, +tn: Nat, +cs: +List<Nat>, +side: Bool, +y: U32, +ty: T.Below(y, M.one()), +h0: M.Yes(has0(cs)),
  +cl: K.Clk(t, c, p), +q0: Zero(B.fire_of(tk), q), +hd: T.Le(d, 1n), +q4: T.Le(q, 4n), +y30: T.Le(yy, 80n), +far: Bt.Far_s(tt, b, lo), +reach: Reach_b(tt, d, q, k), +room: Room_b(q, Nat.add(k, Nat.mul(2n, Nat.add(mi, my))), c, yy)) ->
    Baked_b(t, B.warm_of(tk), B.fire_of(tk), q, k, d, my, yy, a, s, mi, c, p, b, no, todo, Tr.mkiln(tk, a, s, Tr.Kl{mi, p, tn}, K.gain_of(t), K.full_of(t), cs, side, Tr.Bl{b, lo, no}, todo, y, 4n)):
  dump_b(B.fire_of(tk), Tr.mcook(Tr.ready(tk, mi), a, s, Tr.Kl{mi, p, tn}, K.gain_of(t), K.full_of(t), cs, side, Tr.Bl{b, lo, no}, todo, y, 4n), t, B.warm_of(tk), q, k, d, my, yy, a, s, mi, c, p, b, no, todo, cs, side, y, ty, h0, hd, q0,
    cook_b(Tr.ready(tk, mi), a, s, t, B.warm_of(tk), q, k, d, my, yy, mi, c, p, b, no, todo, tt, lo, tn, cs, side, y, ty, h0, cl, {==},
      few_b(q, k, mi, my, c, yy, A.le_trans(c, 79n, 80n, K.clk_le(t, c, p, cl), {==}), y30, room), hd, q4, y30, far, reach, room))
