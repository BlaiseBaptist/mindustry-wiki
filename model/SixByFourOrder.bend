import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Order.bend as Or
import ./SixByFourCoal.bend as Co
import ./SixByFourState.bend as S
import ./Timing.bend as T

def left_zero(a: Nat, b: Nat, h: {Nat.add(a, b) == 0n : Nat}) -> {a == 0n : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+c:
      Empty.absurd({1n+c == 0n : Nat}, A.succ_zero(Nat.add(c, b), h))

def was_go(+a: Nat, +b: Nat, +u: Nat, +nod: Nat, +x: {1n+a == u : Nat}, y0: {Nat.add(u, Nat.add(b, nod)) == 1n : Nat}) ->
    M.Both({u == 1n : Nat}, M.Both({a == 0n : Nat}, M.Both({b == 0n : Nat}, {nod == 0n : Nat}))):
  +y = {(%Equal.sym(Nat, 1n+a, u, x) : {Nat.add(_, Nat.add(b, nod)) == 1n : Nat}
    y0) : {1n+Nat.add(a, Nat.add(b, nod)) == 1n : Nat}}
  +z = {A.succ_inj(Nat.add(a, Nat.add(b, nod)), 0n, y) : {Nat.add(a, Nat.add(b, nod)) == 0n : Nat}}
  +a0 = {left_zero(a, Nat.add(b, nod), z) : {a == 0n : Nat}}
  +r = {(%a0 : {Nat.add(_, Nat.add(b, nod)) == 0n : Nat}
    z) : {Nat.add(b, nod) == 0n : Nat}}
  +b0 = {left_zero(b, nod, r) : {b == 0n : Nat}}
  (Equal.trans(Nat, u, 1n+a, 1n, Equal.sym(Nat, 1n+a, u, x), Equal.cong(Nat, Nat, k => 1n+k, a, 0n, a0)), (a0, (b0, (%b0 : {Nat.add(_, nod) == 0n : Nat}
    r))))

# The update list of the 6x4 print: a block is updated, a belt falls asleep or wakes.

# a: how often it is still listed after its visit, b: how often it was updated.
def was_listed(+a: Nat, +b: Nat, +u: Nat, +nod: Nat, h: M.Both({1n+a == u : Nat}, {Nat.add(u, Nat.add(b, nod)) == 1n : Nat})) ->
    M.Both({u == 1n : Nat}, M.Both({a == 0n : Nat}, M.Both({b == 0n : Nat}, {nod == 0n : Nat}))):
  (x, y0) = h
  was_go(a, b, u, nod, x, y0)

def done_go(+a: Nat, +b: Nat, +u: Nat, +nod: Nat, +nod2: Nat, +z: {nod2 == 0n : Nat}, h: M.Both({u == 1n : Nat}, M.Both({a == 0n : Nat}, M.Both({b == 0n : Nat}, {nod == 0n : Nat})))) ->
    M.Both({a == 0n : Nat}, {Nat.add(1n+b, nod2) == 1n : Nat}):
  (p, h1) = h
  (q, h2) = h1
  (r, t) = h2
  (q, (%Equal.sym(Nat, b, 0n, r) : {Nat.add(1n+_, nod2) == 1n : Nat}
    %Equal.sym(Nat, nod2, 0n, z) : {1n+_ == 1n : Nat}
    {==}))

# It was updated and isn't asleep.
def now_done(+a: Nat, +b: Nat, +u: Nat, +nod: Nat, +nod2: Nat, +z: {nod2 == 0n : Nat}, h: M.Both({1n+a == u : Nat}, {Nat.add(u, Nat.add(b, nod)) == 1n : Nat})) ->
    M.Both({a == 0n : Nat}, {Nat.add(1n+b, nod2) == 1n : Nat}):
  done_go(a, b, u, nod, nod2, z, was_listed(a, b, u, nod, h))

def asleep_go(+rest: +List<Nat>, +k: Nat, +b: Nat, +u: Nat, +nod: Nat, +nod2: Nat, +z: {nod2 == 1n : Nat}, h: M.Both({u == 1n : Nat}, M.Both({Or.tally(rest, k) == 0n : Nat}, M.Both({b == 0n : Nat}, {nod == 0n : Nat})))) ->
    M.Both({Or.tally(M.swap(rest), k) == 0n : Nat}, {Nat.add(b, nod2) == 1n : Nat}):
  (p, h1) = h
  (q, h2) = h1
  (r, t) = h2
  (Equal.trans(Nat, Or.tally(M.swap(rest), k), Or.tally(rest, k), 0n, Or.count_swap(rest, k), q), (%Equal.sym(Nat, b, 0n, r) : {Nat.add(_, nod2) == 1n : Nat}
    z))

# It fell asleep, and the last entry of the list took its place.
def now_asleep(+rest: +List<Nat>, +k: Nat, +b: Nat, +u: Nat, +nod: Nat, +nod2: Nat, +z: {nod2 == 1n : Nat}, h: M.Both({1n+Or.tally(rest, k) == u : Nat}, {Nat.add(u, Nat.add(b, nod)) == 1n : Nat})) ->
    M.Both({Or.tally(M.swap(rest), k) == 0n : Nat}, {Nat.add(b, nod2) == 1n : Nat}):
  asleep_go(rest, k, b, u, nod, nod2, z, was_listed(Or.tally(rest, k), b, u, nod, h))

def swapped(+rest: +List<Nat>, +done: +List<Nat>, +k: Nat, +u: Nat, +nod: Nat, h: S.Listed(rest, done, k, u, nod)) -> S.Listed(M.swap(rest), done, k, u, nod):
  (p, q) = h
  (Equal.trans(Nat, Or.tally(M.swap(rest), k), Or.tally(rest, k), u, Or.count_swap(rest, k), p), q)

# Block i wakes, k is another.
def others_wake(+todo: +List<Nat>, +done: +List<Nat>, +i: Nat, +k: Nat, +u: Nat, +nod: Nat, +ne: {Or.one(i, k) == 0n : Nat}, h: S.Listed(todo, done, k, u, nod)) -> S.Listed(M.wake(True{}, i, todo), done, k, u, nod):
  (p, q) = h
  (Equal.trans(Nat, Or.tally(M.wake(True{}, i, todo), k), Nat.add(Or.tally(todo, k), Or.one(i, k)), u, Or.count_wake(todo, i, k),
    (%Equal.sym(Nat, Or.one(i, k), 0n, ne) : {Nat.add(Or.tally(todo, k), _) == u : Nat}
      Equal.trans(Nat, Nat.add(Or.tally(todo, k), 0n), Or.tally(todo, k), u, A.add_zero(Or.tally(todo, k)), p))), q)

def eq_le(+a: Nat, -b: Nat, e: {a == b : Nat}) -> T.Le(a, b):
  %e : T.Le(a, _)
  A.le_refl(a)

def zero(a: Nat, h: T.Le(a, 0n)) -> {a == 0n : Nat}:
  match a:
    case 0n:
      {==}
    case 1n+c:
      Empty.absurd({1n+c == 0n : Nat}, A.false_true(h))

# It slept: then it is not listed and wasn't updated.
def slept(+u: Nat, +b: Nat, +nod: Nat, +z: {nod == 1n : Nat}, +q: {Nat.add(u, Nat.add(b, nod)) == 1n : Nat}) -> M.Both({u == 0n : Nat}, {b == 0n : Nat}):
  +le = {(%z : T.Le(Nat.add(u, Nat.add(b, _)), 1n)
    eq_le(Nat.add(u, Nat.add(b, nod)), 1n, q)) : T.Le(Nat.add(u, Nat.add(b, 1n)), 1n)}
  (zero(u, T.lin(T.Claim{T.V{0n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{1n}}}, T.K{1n}}], [u, b], (le, Unit{}), {==})),
    zero(b, T.lin(T.Claim{T.V{1n}, T.K{0n}}, [T.Claim{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.K{1n}}}, T.K{1n}}], [u, b], (le, Unit{}), {==})))

def woken_go(+todo: +List<Nat>, +done: +List<Nat>, +i: Nat, +u: Nat, +one: {Or.one(i, i) == 1n : Nat}, +p: {Or.tally(todo, i) == u : Nat}, s: M.Both({u == 0n : Nat}, {Or.tally(done, i) == 0n : Nat})) -> S.Listed(M.wake(True{}, i, todo), done, i, 1n, 0n):
  (x, y) = s
  (Equal.trans(Nat, Or.tally(M.wake(True{}, i, todo), i), Nat.add(Or.tally(todo, i), Or.one(i, i)), 1n, Or.count_wake(todo, i, i),
    (%Equal.sym(Nat, Or.tally(todo, i), 0n, Equal.trans(Nat, Or.tally(todo, i), u, 0n, p, x)) : {Nat.add(_, Or.one(i, i)) == 1n : Nat}
      one)), (%Equal.sym(Nat, Or.tally(done, i), 0n, y) : {1n+Nat.add(_, 0n) == 1n : Nat}
    {==}))

# The belt itself wakes and will be updated.
def woken(+todo: +List<Nat>, +done: +List<Nat>, +i: Nat, +u: Nat, +nod: Nat, +one: {Or.one(i, i) == 1n : Nat}, +z: {nod == 1n : Nat}, h: S.Listed(todo, done, i, u, nod)) -> S.Listed(M.wake(True{}, i, todo), done, i, 1n, 0n):
  (p, q) = h
  woken_go(todo, done, i, u, one, p, slept(u, Or.tally(done, i), nod, z, q))

def one_go(+a: Nat, +b: Nat, +u: Nat, +nod: Nat, h: M.Both({u == 1n : Nat}, M.Both({a == 0n : Nat}, M.Both({b == 0n : Nat}, {nod == 0n : Nat})))) -> M.Both({u == 1n : Nat}, {nod == 0n : Nat}):
  (p, h1) = h
  (q, h2) = h1
  (r, t) = h2
  (p, t)

def was_one(+a: Nat, +b: Nat, +u: Nat, +nod: Nat, h: M.Both({1n+a == u : Nat}, {Nat.add(u, Nat.add(b, nod)) == 1n : Nat})) -> M.Both({u == 1n : Nat}, {nod == 0n : Nat}):
  one_go(a, b, u, nod, was_listed(a, b, u, nod, h))

def visit_0(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, h: S.Ord(1n+n, Con{0n, rest}, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> S.Ord(n, rest, Con{0n, done}, 0n, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  (now_done(Or.tally(rest, 0n), Or.tally(done, 0n), ua, 0n, 0n, {==}, k0), (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (M.snd({S.known(0n) == True{} : Bool}, Or.All(~S.known, rest), kt), (({==}, kd), (T.lin(T.Claim{T.Plus{T.V{5n}, T.Plus{T.K{1n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kl, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{5n}}}}, T.Plus{T.K{1n}, T.V{7n}}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kf, Unit{}), {==})))))))))))))

def due_0(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, h: S.Ord(1n+n, Con{0n, rest}, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> M.Both({ua == 1n : Nat}, {0n == 0n : Nat}):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  was_one(Or.tally(rest, 0n), Or.tally(done, 0n), ua, 0n, k0)

def visit_3(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, h: S.Ord(1n+n, Con{3n, rest}, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> S.Ord(n, rest, Con{3n, done}, ua, 0n, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  (k0, (now_done(Or.tally(rest, 3n), Or.tally(done, 3n), u3, 0n, 0n, {==}, k3), (k7, (k8, (k2, (k11, (k1, (k6, (k9, (M.snd({S.known(3n) == True{} : Bool}, Or.All(~S.known, rest), kt), (({==}, kd), (T.lin(T.Claim{T.Plus{T.V{5n}, T.Plus{T.K{1n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kl, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{5n}}}}, T.Plus{T.K{1n}, T.V{7n}}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kf, Unit{}), {==})))))))))))))

def due_3(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, h: S.Ord(1n+n, Con{3n, rest}, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> M.Both({u3 == 1n : Nat}, {0n == 0n : Nat}):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  was_one(Or.tally(rest, 3n), Or.tally(done, 3n), u3, 0n, k3)

def visit_7(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, h: S.Ord(1n+n, Con{7n, rest}, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> S.Ord(n, rest, Con{7n, done}, ua, u3, 0n, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  (k0, (k3, (now_done(Or.tally(rest, 7n), Or.tally(done, 7n), uc, 0n, 0n, {==}, k7), (k8, (k2, (k11, (k1, (k6, (k9, (M.snd({S.known(7n) == True{} : Bool}, Or.All(~S.known, rest), kt), (({==}, kd), (T.lin(T.Claim{T.Plus{T.V{5n}, T.Plus{T.K{1n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kl, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{5n}}}}, T.Plus{T.K{1n}, T.V{7n}}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kf, Unit{}), {==})))))))))))))

def due_7(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, h: S.Ord(1n+n, Con{7n, rest}, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> M.Both({uc == 1n : Nat}, {0n == 0n : Nat}):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  was_one(Or.tally(rest, 7n), Or.tally(done, 7n), uc, 0n, k7)

def visit_8(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, h: S.Ord(1n+n, Con{8n, rest}, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> S.Ord(n, rest, Con{8n, done}, ua, u3, uc, 0n, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  (k0, (k3, (k7, (now_done(Or.tally(rest, 8n), Or.tally(done, 8n), ue, 0n, 0n, {==}, k8), (k2, (k11, (k1, (k6, (k9, (M.snd({S.known(8n) == True{} : Bool}, Or.All(~S.known, rest), kt), (({==}, kd), (T.lin(T.Claim{T.Plus{T.V{5n}, T.Plus{T.K{1n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kl, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{5n}}}}, T.Plus{T.K{1n}, T.V{7n}}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kf, Unit{}), {==})))))))))))))

def due_8(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, h: S.Ord(1n+n, Con{8n, rest}, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> M.Both({ue == 1n : Nat}, {0n == 0n : Nat}):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  was_one(Or.tally(rest, 8n), Or.tally(done, 8n), ue, 0n, k8)

def visit_2(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, h: S.Ord(1n+n, Con{2n, rest}, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> S.Ord(n, rest, Con{2n, done}, ua, u3, uc, ue, 0n, u11, z1, z6, z9, n1, n6, n9, n12, n13):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  (k0, (k3, (k7, (k8, (now_done(Or.tally(rest, 2n), Or.tally(done, 2n), u2, 0n, 0n, {==}, k2), (k11, (k1, (k6, (k9, (M.snd({S.known(2n) == True{} : Bool}, Or.All(~S.known, rest), kt), (({==}, kd), (T.lin(T.Claim{T.Plus{T.V{5n}, T.Plus{T.K{1n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kl, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{5n}}}}, T.Plus{T.K{1n}, T.V{7n}}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kf, Unit{}), {==})))))))))))))

def due_2(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, h: S.Ord(1n+n, Con{2n, rest}, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> M.Both({u2 == 1n : Nat}, {0n == 0n : Nat}):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  was_one(Or.tally(rest, 2n), Or.tally(done, 2n), u2, 0n, k2)

def visit_11(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, h: S.Ord(1n+n, Con{11n, rest}, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> S.Ord(n, rest, Con{11n, done}, ua, u3, uc, ue, u2, 0n, z1, z6, z9, n1, n6, n9, n12, n13):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  (k0, (k3, (k7, (k8, (k2, (now_done(Or.tally(rest, 11n), Or.tally(done, 11n), u11, 0n, 0n, {==}, k11), (k1, (k6, (k9, (M.snd({S.known(11n) == True{} : Bool}, Or.All(~S.known, rest), kt), (({==}, kd), (T.lin(T.Claim{T.Plus{T.V{5n}, T.Plus{T.K{1n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kl, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{5n}}}}, T.Plus{T.K{1n}, T.V{7n}}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kf, Unit{}), {==})))))))))))))

def due_11(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, h: S.Ord(1n+n, Con{11n, rest}, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> M.Both({u11 == 1n : Nat}, {0n == 0n : Nat}):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  was_one(Or.tally(rest, 11n), Or.tally(done, 11n), u11, 0n, k11)

def visit_1(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, +nap: Nat, +up: {S.nods(nap) == 0n : Nat}, h: S.Ord(1n+n, Con{1n, rest}, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> S.Ord(n, rest, Con{1n, done}, ua, u3, uc, ue, u2, u11, 0n, z6, z9, nap, n6, n9, n12, n13):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  (k0, (k3, (k7, (k8, (k2, (k11, (now_done(Or.tally(rest, 1n), Or.tally(done, 1n), z1, S.nods(n1), S.nods(nap), up, k1), (k6, (k9, (M.snd({S.known(1n) == True{} : Bool}, Or.All(~S.known, rest), kt), (({==}, kd), ((%Equal.sym(Nat, S.nods(nap), 0n, up) : T.Le(Nat.add(M.len(rest), Nat.add(1n+M.len(done), Nat.add(_, Nat.add(S.nods(n6), Nat.add(S.nods(n9), Nat.add(S.nods(n12), S.nods(n13))))))), 13n)
      T.lin(T.Claim{T.Plus{T.V{5n}, T.Plus{T.K{1n}, T.Plus{T.V{6n}, T.Plus{T.K{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kl, Unit{}), {==})), (%Equal.sym(Nat, S.nods(nap), 0n, up) : T.Le(Nat.add(Nat.add(_, Nat.add(S.nods(n6), Nat.add(S.nods(n9), Nat.add(S.nods(n12), S.nods(n13))))), Nat.mul(2n, M.len(rest))), n)
      T.lin(T.Claim{T.Plus{T.Plus{T.K{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{5n}}}}, T.Plus{T.K{1n}, T.V{7n}}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kf, Unit{}), {==}))))))))))))))

def due_1(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, h: S.Ord(1n+n, Con{1n, rest}, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> M.Both({z1 == 1n : Nat}, {S.nods(n1) == 0n : Nat}):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  was_one(Or.tally(rest, 1n), Or.tally(done, 1n), z1, S.nods(n1), k1)

def visit_6(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, +nap: Nat, +up: {S.nods(nap) == 0n : Nat}, h: S.Ord(1n+n, Con{6n, rest}, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> S.Ord(n, rest, Con{6n, done}, ua, u3, uc, ue, u2, u11, z1, 0n, z9, n1, nap, n9, n12, n13):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (now_done(Or.tally(rest, 6n), Or.tally(done, 6n), z6, S.nods(n6), S.nods(nap), up, k6), (k9, (M.snd({S.known(6n) == True{} : Bool}, Or.All(~S.known, rest), kt), (({==}, kd), ((%Equal.sym(Nat, S.nods(nap), 0n, up) : T.Le(Nat.add(M.len(rest), Nat.add(1n+M.len(done), Nat.add(S.nods(n1), Nat.add(_, Nat.add(S.nods(n9), Nat.add(S.nods(n12), S.nods(n13))))))), 13n)
      T.lin(T.Claim{T.Plus{T.V{5n}, T.Plus{T.K{1n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kl, Unit{}), {==})), (%Equal.sym(Nat, S.nods(nap), 0n, up) : T.Le(Nat.add(Nat.add(S.nods(n1), Nat.add(_, Nat.add(S.nods(n9), Nat.add(S.nods(n12), S.nods(n13))))), Nat.mul(2n, M.len(rest))), n)
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{5n}}}}, T.Plus{T.K{1n}, T.V{7n}}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kf, Unit{}), {==}))))))))))))))

def due_6(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, h: S.Ord(1n+n, Con{6n, rest}, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> M.Both({z6 == 1n : Nat}, {S.nods(n6) == 0n : Nat}):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  was_one(Or.tally(rest, 6n), Or.tally(done, 6n), z6, S.nods(n6), k6)

def visit_9(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, +nap: Nat, +up: {S.nods(nap) == 0n : Nat}, h: S.Ord(1n+n, Con{9n, rest}, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> S.Ord(n, rest, Con{9n, done}, ua, u3, uc, ue, u2, u11, z1, z6, 0n, n1, n6, nap, n12, n13):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (now_done(Or.tally(rest, 9n), Or.tally(done, 9n), z9, S.nods(n9), S.nods(nap), up, k9), (M.snd({S.known(9n) == True{} : Bool}, Or.All(~S.known, rest), kt), (({==}, kd), ((%Equal.sym(Nat, S.nods(nap), 0n, up) : T.Le(Nat.add(M.len(rest), Nat.add(1n+M.len(done), Nat.add(S.nods(n1), Nat.add(S.nods(n6), Nat.add(_, Nat.add(S.nods(n12), S.nods(n13))))))), 13n)
      T.lin(T.Claim{T.Plus{T.V{5n}, T.Plus{T.K{1n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{0n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kl, Unit{}), {==})), (%Equal.sym(Nat, S.nods(nap), 0n, up) : T.Le(Nat.add(Nat.add(S.nods(n1), Nat.add(S.nods(n6), Nat.add(_, Nat.add(S.nods(n12), S.nods(n13))))), Nat.mul(2n, M.len(rest))), n)
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{0n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{5n}}}}, T.Plus{T.K{1n}, T.V{7n}}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kf, Unit{}), {==}))))))))))))))

def due_9(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, h: S.Ord(1n+n, Con{9n, rest}, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> M.Both({z9 == 1n : Nat}, {S.nods(n9) == 0n : Nat}):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  was_one(Or.tally(rest, 9n), Or.tally(done, 9n), z9, S.nods(n9), k9)

def visit_12(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, +nap: Nat, +up: {S.nods(nap) == 0n : Nat}, h: S.Ord(1n+n, Con{12n, rest}, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> S.Ord(n, rest, Con{12n, done}, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, nap, n13):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (M.snd({S.known(12n) == True{} : Bool}, Or.All(~S.known, rest), kt), (({==}, kd), ((%Equal.sym(Nat, S.nods(nap), 0n, up) : T.Le(Nat.add(M.len(rest), Nat.add(1n+M.len(done), Nat.add(S.nods(n1), Nat.add(S.nods(n6), Nat.add(S.nods(n9), Nat.add(_, S.nods(n13))))))), 13n)
      T.lin(T.Claim{T.Plus{T.V{5n}, T.Plus{T.K{1n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.K{0n}, T.V{4n}}}}}}}}, T.K{13n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kl, Unit{}), {==})), (%Equal.sym(Nat, S.nods(nap), 0n, up) : T.Le(Nat.add(Nat.add(S.nods(n1), Nat.add(S.nods(n6), Nat.add(S.nods(n9), Nat.add(_, S.nods(n13))))), Nat.mul(2n, M.len(rest))), n)
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.K{0n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{5n}}}}, T.Plus{T.K{1n}, T.V{7n}}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kf, Unit{}), {==}))))))))))))))

def visit_13(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, +nap: Nat, +up: {S.nods(nap) == 0n : Nat}, h: S.Ord(1n+n, Con{13n, rest}, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> S.Ord(n, rest, Con{13n, done}, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, nap):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (M.snd({S.known(13n) == True{} : Bool}, Or.All(~S.known, rest), kt), (({==}, kd), ((%Equal.sym(Nat, S.nods(nap), 0n, up) : T.Le(Nat.add(M.len(rest), Nat.add(1n+M.len(done), Nat.add(S.nods(n1), Nat.add(S.nods(n6), Nat.add(S.nods(n9), Nat.add(S.nods(n12), _)))))), 13n)
      T.lin(T.Claim{T.Plus{T.V{5n}, T.Plus{T.K{1n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.K{0n}}}}}}}}, T.K{13n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kl, Unit{}), {==})), (%Equal.sym(Nat, S.nods(nap), 0n, up) : T.Le(Nat.add(Nat.add(S.nods(n1), Nat.add(S.nods(n6), Nat.add(S.nods(n9), Nat.add(S.nods(n12), _)))), Nat.mul(2n, M.len(rest))), n)
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.K{0n}}}}}, T.Times{2n, T.V{5n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{5n}}}}, T.Plus{T.K{1n}, T.V{7n}}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kf, Unit{}), {==}))))))))))))))

def visit_14(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, h: S.Ord(1n+n, Con{14n, rest}, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> S.Ord(n, rest, Con{14n, done}, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (M.snd({S.known(14n) == True{} : Bool}, Or.All(~S.known, rest), kt), (({==}, kd), (T.lin(T.Claim{T.Plus{T.V{5n}, T.Plus{T.K{1n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kl, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{5n}}}}, T.Plus{T.K{1n}, T.V{7n}}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kf, Unit{}), {==})))))))))))))

def visit_15(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, h: S.Ord(1n+n, Con{15n, rest}, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> S.Ord(n, rest, Con{15n, done}, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (M.snd({S.known(15n) == True{} : Bool}, Or.All(~S.known, rest), kt), (({==}, kd), (T.lin(T.Claim{T.Plus{T.V{5n}, T.Plus{T.K{1n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kl, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{5n}}}}, T.Plus{T.K{1n}, T.V{7n}}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kf, Unit{}), {==})))))))))))))

def sleep_1(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, +nap: Nat, +dn: {S.nods(nap) == 1n : Nat}, h: S.Ord(1n+n, Con{1n, rest}, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> S.Ord(n, M.swap(rest), done, ua, u3, uc, ue, u2, u11, 0n, z6, z9, nap, n6, n9, n12, n13):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  (swapped(rest, done, 0n, ua, 0n, k0), (swapped(rest, done, 3n, u3, 0n, k3), (swapped(rest, done, 7n, uc, 0n, k7), (swapped(rest, done, 8n, ue, 0n, k8), (swapped(rest, done, 2n, u2, 0n, k2), (swapped(rest, done, 11n, u11, 0n, k11), (now_asleep(rest, 1n, Or.tally(done, 1n), z1, S.nods(n1), S.nods(nap), dn, k1), (swapped(rest, done, 6n, z6, S.nods(n6), k6), (swapped(rest, done, 9n, z9, S.nods(n9), k9), (Or.all_swap(~S.known, rest, M.snd({S.known(1n) == True{} : Bool}, Or.All(~S.known, rest), kt)), (kd, ((%Equal.sym(Nat, M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)) : T.Le(Nat.add(_, Nat.add(M.len(done), Nat.add(S.nods(nap), Nat.add(S.nods(n6), Nat.add(S.nods(n9), Nat.add(S.nods(n12), S.nods(n13))))))), 13n)
      %Equal.sym(Nat, S.nods(nap), 1n, dn) : T.Le(Nat.add(M.len(rest), Nat.add(M.len(done), Nat.add(_, Nat.add(S.nods(n6), Nat.add(S.nods(n9), Nat.add(S.nods(n12), S.nods(n13))))))), 13n)
      T.lin(T.Claim{T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}, T.K{13n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kl, Unit{}), {==})), (%Equal.sym(Nat, M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)) : T.Le(Nat.add(Nat.add(S.nods(nap), Nat.add(S.nods(n6), Nat.add(S.nods(n9), Nat.add(S.nods(n12), S.nods(n13))))), Nat.mul(2n, _)), n)
      %Equal.sym(Nat, S.nods(nap), 1n, dn) : T.Le(Nat.add(Nat.add(_, Nat.add(S.nods(n6), Nat.add(S.nods(n9), Nat.add(S.nods(n12), S.nods(n13))))), Nat.mul(2n, M.len(rest))), n)
      T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{5n}}}}, T.Plus{T.K{1n}, T.V{7n}}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kf, Unit{}), {==}))))))))))))))

def sleep_6(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, +nap: Nat, +dn: {S.nods(nap) == 1n : Nat}, h: S.Ord(1n+n, Con{6n, rest}, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> S.Ord(n, M.swap(rest), done, ua, u3, uc, ue, u2, u11, z1, 0n, z9, n1, nap, n9, n12, n13):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  (swapped(rest, done, 0n, ua, 0n, k0), (swapped(rest, done, 3n, u3, 0n, k3), (swapped(rest, done, 7n, uc, 0n, k7), (swapped(rest, done, 8n, ue, 0n, k8), (swapped(rest, done, 2n, u2, 0n, k2), (swapped(rest, done, 11n, u11, 0n, k11), (swapped(rest, done, 1n, z1, S.nods(n1), k1), (now_asleep(rest, 6n, Or.tally(done, 6n), z6, S.nods(n6), S.nods(nap), dn, k6), (swapped(rest, done, 9n, z9, S.nods(n9), k9), (Or.all_swap(~S.known, rest, M.snd({S.known(6n) == True{} : Bool}, Or.All(~S.known, rest), kt)), (kd, ((%Equal.sym(Nat, M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)) : T.Le(Nat.add(_, Nat.add(M.len(done), Nat.add(S.nods(n1), Nat.add(S.nods(nap), Nat.add(S.nods(n9), Nat.add(S.nods(n12), S.nods(n13))))))), 13n)
      %Equal.sym(Nat, S.nods(nap), 1n, dn) : T.Le(Nat.add(M.len(rest), Nat.add(M.len(done), Nat.add(S.nods(n1), Nat.add(_, Nat.add(S.nods(n9), Nat.add(S.nods(n12), S.nods(n13))))))), 13n)
      T.lin(T.Claim{T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}, T.K{13n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kl, Unit{}), {==})), (%Equal.sym(Nat, M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)) : T.Le(Nat.add(Nat.add(S.nods(n1), Nat.add(S.nods(nap), Nat.add(S.nods(n9), Nat.add(S.nods(n12), S.nods(n13))))), Nat.mul(2n, _)), n)
      %Equal.sym(Nat, S.nods(nap), 1n, dn) : T.Le(Nat.add(Nat.add(S.nods(n1), Nat.add(_, Nat.add(S.nods(n9), Nat.add(S.nods(n12), S.nods(n13))))), Nat.mul(2n, M.len(rest))), n)
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{5n}}}}, T.Plus{T.K{1n}, T.V{7n}}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kf, Unit{}), {==}))))))))))))))

def sleep_9(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, +nap: Nat, +dn: {S.nods(nap) == 1n : Nat}, h: S.Ord(1n+n, Con{9n, rest}, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> S.Ord(n, M.swap(rest), done, ua, u3, uc, ue, u2, u11, z1, z6, 0n, n1, n6, nap, n12, n13):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  (swapped(rest, done, 0n, ua, 0n, k0), (swapped(rest, done, 3n, u3, 0n, k3), (swapped(rest, done, 7n, uc, 0n, k7), (swapped(rest, done, 8n, ue, 0n, k8), (swapped(rest, done, 2n, u2, 0n, k2), (swapped(rest, done, 11n, u11, 0n, k11), (swapped(rest, done, 1n, z1, S.nods(n1), k1), (swapped(rest, done, 6n, z6, S.nods(n6), k6), (now_asleep(rest, 9n, Or.tally(done, 9n), z9, S.nods(n9), S.nods(nap), dn, k9), (Or.all_swap(~S.known, rest, M.snd({S.known(9n) == True{} : Bool}, Or.All(~S.known, rest), kt)), (kd, ((%Equal.sym(Nat, M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)) : T.Le(Nat.add(_, Nat.add(M.len(done), Nat.add(S.nods(n1), Nat.add(S.nods(n6), Nat.add(S.nods(nap), Nat.add(S.nods(n12), S.nods(n13))))))), 13n)
      %Equal.sym(Nat, S.nods(nap), 1n, dn) : T.Le(Nat.add(M.len(rest), Nat.add(M.len(done), Nat.add(S.nods(n1), Nat.add(S.nods(n6), Nat.add(_, Nat.add(S.nods(n12), S.nods(n13))))))), 13n)
      T.lin(T.Claim{T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}, T.K{13n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kl, Unit{}), {==})), (%Equal.sym(Nat, M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)) : T.Le(Nat.add(Nat.add(S.nods(n1), Nat.add(S.nods(n6), Nat.add(S.nods(nap), Nat.add(S.nods(n12), S.nods(n13))))), Nat.mul(2n, _)), n)
      %Equal.sym(Nat, S.nods(nap), 1n, dn) : T.Le(Nat.add(Nat.add(S.nods(n1), Nat.add(S.nods(n6), Nat.add(_, Nat.add(S.nods(n12), S.nods(n13))))), Nat.mul(2n, M.len(rest))), n)
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{5n}}}}, T.Plus{T.K{1n}, T.V{7n}}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kf, Unit{}), {==}))))))))))))))

def sleep_12(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, +nap: Nat, +dn: {S.nods(nap) == 1n : Nat}, h: S.Ord(1n+n, Con{12n, rest}, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> S.Ord(n, M.swap(rest), done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, nap, n13):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  (swapped(rest, done, 0n, ua, 0n, k0), (swapped(rest, done, 3n, u3, 0n, k3), (swapped(rest, done, 7n, uc, 0n, k7), (swapped(rest, done, 8n, ue, 0n, k8), (swapped(rest, done, 2n, u2, 0n, k2), (swapped(rest, done, 11n, u11, 0n, k11), (swapped(rest, done, 1n, z1, S.nods(n1), k1), (swapped(rest, done, 6n, z6, S.nods(n6), k6), (swapped(rest, done, 9n, z9, S.nods(n9), k9), (Or.all_swap(~S.known, rest, M.snd({S.known(12n) == True{} : Bool}, Or.All(~S.known, rest), kt)), (kd, ((%Equal.sym(Nat, M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)) : T.Le(Nat.add(_, Nat.add(M.len(done), Nat.add(S.nods(n1), Nat.add(S.nods(n6), Nat.add(S.nods(n9), Nat.add(S.nods(nap), S.nods(n13))))))), 13n)
      %Equal.sym(Nat, S.nods(nap), 1n, dn) : T.Le(Nat.add(M.len(rest), Nat.add(M.len(done), Nat.add(S.nods(n1), Nat.add(S.nods(n6), Nat.add(S.nods(n9), Nat.add(_, S.nods(n13))))))), 13n)
      T.lin(T.Claim{T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{4n}}}}}}}, T.K{13n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kl, Unit{}), {==})), (%Equal.sym(Nat, M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)) : T.Le(Nat.add(Nat.add(S.nods(n1), Nat.add(S.nods(n6), Nat.add(S.nods(n9), Nat.add(S.nods(nap), S.nods(n13))))), Nat.mul(2n, _)), n)
      %Equal.sym(Nat, S.nods(nap), 1n, dn) : T.Le(Nat.add(Nat.add(S.nods(n1), Nat.add(S.nods(n6), Nat.add(S.nods(n9), Nat.add(_, S.nods(n13))))), Nat.mul(2n, M.len(rest))), n)
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{5n}}}}, T.Plus{T.K{1n}, T.V{7n}}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kf, Unit{}), {==}))))))))))))))

def sleep_13(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, +nap: Nat, +dn: {S.nods(nap) == 1n : Nat}, h: S.Ord(1n+n, Con{13n, rest}, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> S.Ord(n, M.swap(rest), done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, nap):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  (swapped(rest, done, 0n, ua, 0n, k0), (swapped(rest, done, 3n, u3, 0n, k3), (swapped(rest, done, 7n, uc, 0n, k7), (swapped(rest, done, 8n, ue, 0n, k8), (swapped(rest, done, 2n, u2, 0n, k2), (swapped(rest, done, 11n, u11, 0n, k11), (swapped(rest, done, 1n, z1, S.nods(n1), k1), (swapped(rest, done, 6n, z6, S.nods(n6), k6), (swapped(rest, done, 9n, z9, S.nods(n9), k9), (Or.all_swap(~S.known, rest, M.snd({S.known(13n) == True{} : Bool}, Or.All(~S.known, rest), kt)), (kd, ((%Equal.sym(Nat, M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)) : T.Le(Nat.add(_, Nat.add(M.len(done), Nat.add(S.nods(n1), Nat.add(S.nods(n6), Nat.add(S.nods(n9), Nat.add(S.nods(n12), S.nods(nap))))))), 13n)
      %Equal.sym(Nat, S.nods(nap), 1n, dn) : T.Le(Nat.add(M.len(rest), Nat.add(M.len(done), Nat.add(S.nods(n1), Nat.add(S.nods(n6), Nat.add(S.nods(n9), Nat.add(S.nods(n12), _)))))), 13n)
      T.lin(T.Claim{T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.K{1n}}}}}}}, T.K{13n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kl, Unit{}), {==})), (%Equal.sym(Nat, M.len(M.swap(rest)), M.len(rest), M.swapped_len(rest)) : T.Le(Nat.add(Nat.add(S.nods(n1), Nat.add(S.nods(n6), Nat.add(S.nods(n9), Nat.add(S.nods(n12), S.nods(nap))))), Nat.mul(2n, _)), n)
      %Equal.sym(Nat, S.nods(nap), 1n, dn) : T.Le(Nat.add(Nat.add(S.nods(n1), Nat.add(S.nods(n6), Nat.add(S.nods(n9), Nat.add(S.nods(n12), _)))), Nat.mul(2n, M.len(rest))), n)
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.K{1n}}}}}, T.Times{2n, T.V{5n}}}, T.V{7n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{5n}}}}, T.Plus{T.K{1n}, T.V{7n}}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], (kf, Unit{}), {==}))))))))))))))

def wake_1(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, +dn: {S.nods(n1) == 1n : Nat}, h: S.Ord(n, rest, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> S.Ord(1n+n, M.wake(True{}, 1n, rest), done, ua, u3, uc, ue, u2, u11, 1n, z6, z9, 0n, n6, n9, n12, n13):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  (others_wake(rest, done, 1n, 0n, ua, 0n, {==}, k0), (others_wake(rest, done, 1n, 3n, u3, 0n, {==}, k3), (others_wake(rest, done, 1n, 7n, uc, 0n, {==}, k7), (others_wake(rest, done, 1n, 8n, ue, 0n, {==}, k8), (others_wake(rest, done, 1n, 2n, u2, 0n, {==}, k2), (others_wake(rest, done, 1n, 11n, u11, 0n, {==}, k11), (woken(rest, done, 1n, z1, S.nods(n1), {==}, dn, k1), (others_wake(rest, done, 1n, 6n, z6, S.nods(n6), {==}, k6), (others_wake(rest, done, 1n, 9n, z9, S.nods(n9), {==}, k9), (Or.all_wake(~S.known, rest, 1n, kt, {==}), (kd, ((%Equal.sym(Nat, M.len(M.wake(True{}, 1n, rest)), 1n+M.len(rest), Or.len_wake(rest, 1n)) : T.Le(Nat.add(_, Nat.add(M.len(done), Nat.add(S.nods(0n), Nat.add(S.nods(n6), Nat.add(S.nods(n9), Nat.add(S.nods(n12), S.nods(n13))))))), 13n)
      T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.K{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}, [T.Claim{T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}, T.K{13n}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], ((%dn : T.Le(Nat.add(M.len(rest), Nat.add(M.len(done), Nat.add(_, Nat.add(S.nods(n6), Nat.add(S.nods(n9), Nat.add(S.nods(n12), S.nods(n13))))))), 13n)
        kl), Unit{}), {==})), (%Equal.sym(Nat, M.len(M.wake(True{}, 1n, rest)), 1n+M.len(rest), Or.len_wake(rest, 1n)) : T.Le(Nat.add(Nat.add(S.nods(0n), Nat.add(S.nods(n6), Nat.add(S.nods(n9), Nat.add(S.nods(n12), S.nods(n13))))), Nat.mul(2n, _)), 1n+n)
      T.lin(T.Claim{T.Plus{T.Plus{T.K{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{5n}}}}, T.Plus{T.K{1n}, T.V{7n}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{7n}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], ((%dn : T.Le(Nat.add(Nat.add(_, Nat.add(S.nods(n6), Nat.add(S.nods(n9), Nat.add(S.nods(n12), S.nods(n13))))), Nat.mul(2n, M.len(rest))), n)
        kf), Unit{}), {==}))))))))))))))

def wake_6(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, +dn: {S.nods(n6) == 1n : Nat}, h: S.Ord(n, rest, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> S.Ord(1n+n, M.wake(True{}, 6n, rest), done, ua, u3, uc, ue, u2, u11, z1, 1n, z9, n1, 0n, n9, n12, n13):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  (others_wake(rest, done, 6n, 0n, ua, 0n, {==}, k0), (others_wake(rest, done, 6n, 3n, u3, 0n, {==}, k3), (others_wake(rest, done, 6n, 7n, uc, 0n, {==}, k7), (others_wake(rest, done, 6n, 8n, ue, 0n, {==}, k8), (others_wake(rest, done, 6n, 2n, u2, 0n, {==}, k2), (others_wake(rest, done, 6n, 11n, u11, 0n, {==}, k11), (others_wake(rest, done, 6n, 1n, z1, S.nods(n1), {==}, k1), (woken(rest, done, 6n, z6, S.nods(n6), {==}, dn, k6), (others_wake(rest, done, 6n, 9n, z9, S.nods(n9), {==}, k9), (Or.all_wake(~S.known, rest, 6n, kt, {==}), (kd, ((%Equal.sym(Nat, M.len(M.wake(True{}, 6n, rest)), 1n+M.len(rest), Or.len_wake(rest, 6n)) : T.Le(Nat.add(_, Nat.add(M.len(done), Nat.add(S.nods(n1), Nat.add(S.nods(0n), Nat.add(S.nods(n9), Nat.add(S.nods(n12), S.nods(n13))))))), 13n)
      T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}, [T.Claim{T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}, T.K{13n}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], ((%dn : T.Le(Nat.add(M.len(rest), Nat.add(M.len(done), Nat.add(S.nods(n1), Nat.add(_, Nat.add(S.nods(n9), Nat.add(S.nods(n12), S.nods(n13))))))), 13n)
        kl), Unit{}), {==})), (%Equal.sym(Nat, M.len(M.wake(True{}, 6n, rest)), 1n+M.len(rest), Or.len_wake(rest, 6n)) : T.Le(Nat.add(Nat.add(S.nods(n1), Nat.add(S.nods(0n), Nat.add(S.nods(n9), Nat.add(S.nods(n12), S.nods(n13))))), Nat.mul(2n, _)), 1n+n)
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.K{0n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{5n}}}}, T.Plus{T.K{1n}, T.V{7n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{7n}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], ((%dn : T.Le(Nat.add(Nat.add(S.nods(n1), Nat.add(_, Nat.add(S.nods(n9), Nat.add(S.nods(n12), S.nods(n13))))), Nat.mul(2n, M.len(rest))), n)
        kf), Unit{}), {==}))))))))))))))

def wake_9(+n: Nat, +rest: +List<Nat>, +done: +List<Nat>, +ua: Nat, +u3: Nat, +uc: Nat, +ue: Nat, +u2: Nat, +u11: Nat, +z1: Nat, +z6: Nat, +z9: Nat, +n1: Nat, +n6: Nat, +n9: Nat, +n12: Nat, +n13: Nat, +dn: {S.nods(n9) == 1n : Nat}, h: S.Ord(n, rest, done, ua, u3, uc, ue, u2, u11, z1, z6, z9, n1, n6, n9, n12, n13)) -> S.Ord(1n+n, M.wake(True{}, 9n, rest), done, ua, u3, uc, ue, u2, u11, z1, z6, 1n, n1, n6, 0n, n12, n13):
  (k0, (k3, (k7, (k8, (k2, (k11, (k1, (k6, (k9, (kt, (kd, (kl, kf)))))))))))) = h
  (others_wake(rest, done, 9n, 0n, ua, 0n, {==}, k0), (others_wake(rest, done, 9n, 3n, u3, 0n, {==}, k3), (others_wake(rest, done, 9n, 7n, uc, 0n, {==}, k7), (others_wake(rest, done, 9n, 8n, ue, 0n, {==}, k8), (others_wake(rest, done, 9n, 2n, u2, 0n, {==}, k2), (others_wake(rest, done, 9n, 11n, u11, 0n, {==}, k11), (others_wake(rest, done, 9n, 1n, z1, S.nods(n1), {==}, k1), (others_wake(rest, done, 9n, 6n, z6, S.nods(n6), {==}, k6), (woken(rest, done, 9n, z9, S.nods(n9), {==}, dn, k9), (Or.all_wake(~S.known, rest, 9n, kt, {==}), (kd, ((%Equal.sym(Nat, M.len(M.wake(True{}, 9n, rest)), 1n+M.len(rest), Or.len_wake(rest, 9n)) : T.Le(Nat.add(_, Nat.add(M.len(done), Nat.add(S.nods(n1), Nat.add(S.nods(n6), Nat.add(S.nods(0n), Nat.add(S.nods(n12), S.nods(n13))))))), 13n)
      T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{0n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}}, T.K{13n}}, [T.Claim{T.Plus{T.V{5n}, T.Plus{T.V{6n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.Plus{T.V{3n}, T.V{4n}}}}}}}, T.K{13n}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], ((%dn : T.Le(Nat.add(M.len(rest), Nat.add(M.len(done), Nat.add(S.nods(n1), Nat.add(S.nods(n6), Nat.add(_, Nat.add(S.nods(n12), S.nods(n13))))))), 13n)
        kl), Unit{}), {==})), (%Equal.sym(Nat, M.len(M.wake(True{}, 9n, rest)), 1n+M.len(rest), Or.len_wake(rest, 9n)) : T.Le(Nat.add(Nat.add(S.nods(n1), Nat.add(S.nods(n6), Nat.add(S.nods(0n), Nat.add(S.nods(n12), S.nods(n13))))), Nat.mul(2n, _)), 1n+n)
      T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{0n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.Plus{T.K{1n}, T.V{5n}}}}, T.Plus{T.K{1n}, T.V{7n}}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.K{1n}, T.Plus{T.V{3n}, T.V{4n}}}}}, T.Times{2n, T.V{5n}}}, T.V{7n}}], [S.nods(n1), S.nods(n6), S.nods(n9), S.nods(n12), S.nods(n13), M.len(rest), M.len(done), n], ((%dn : T.Le(Nat.add(Nat.add(S.nods(n1), Nat.add(S.nods(n6), Nat.add(_, Nat.add(S.nods(n12), S.nods(n13))))), Nat.mul(2n, M.len(rest))), n)
        kf), Unit{}), {==}))))))))))))))
