import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T
import ./TwoRuns.bend as Two

# The update order of the 6x3 with three kilns, counted: in a tick each kiln has one turn, a
# belt has one or is asleep and empty, no foreign entry comes up, and the fuel lasts.
# Written by explore/metaglass/three/count.py.


# ---- The update order, counted ----

# What an entry i counts: k below 14, that it is k; 14, that it is none of the print's; 15, one.
def wt(k: Nat, +i: Nat) -> Nat:
  match k:
    case 14n:
      M.ones(Nat.is_lt(13n, i))
    case 15n:
      1n
    case +k:
      M.ones(Nat.is_eq(i, k))

def total(+k: Nat, xs: +List<Nat>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{+i, rest}:
      Nat.add(wt(k, i), total(k, rest))

def total_rev(+k: Nat, xs: +List<Nat>, +ys: +List<Nat>) -> {total(k, List.reverse.go(&2, Nat, xs, ys)) == Nat.add(total(k, xs), total(k, ys)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+i, +r}:
      Equal.trans(Nat, total(k, List.reverse.go(&2, Nat, r, i <> ys)), Nat.add(total(k, r), Nat.add(wt(k, i), total(k, ys))), Nat.add(Nat.add(wt(k, i), total(k, r)), total(k, ys)), total_rev(k, r, i <> ys),
        Equal.trans(Nat, Nat.add(total(k, r), Nat.add(wt(k, i), total(k, ys))), Nat.add(wt(k, i), Nat.add(total(k, r), total(k, ys))), Nat.add(Nat.add(wt(k, i), total(k, r)), total(k, ys)),
          Two.add_swap(total(k, r), wt(k, i), total(k, ys)), Equal.sym(Nat, Nat.add(Nat.add(wt(k, i), total(k, r)), total(k, ys)), Nat.add(wt(k, i), Nat.add(total(k, r), total(k, ys))), A.add_assoc(wt(k, i), total(k, r), total(k, ys)))))

def total_go(+k: Nat, t: +List<Nat>, +h: Nat, +acc: +List<Nat>) -> {total(k, M.swap.go(t, h, acc)) == Nat.add(wt(k, h), Nat.add(total(k, t), total(k, acc))) : Nat}:
  match t:
    case Nil{}:
      Equal.cong(Nat, Nat, n => Nat.add(wt(k, h), n), total(k, List.reverse(&2, Nat, acc)), total(k, acc), Equal.trans(Nat, total(k, List.reverse(&2, Nat, acc)), Nat.add(total(k, acc), 0n), total(k, acc), total_rev(k, acc, Nil{}), A.add_zero(total(k, acc))))
    case Con{+x, +r}:
      Equal.trans(Nat, total(k, M.swap.go(r, x, h <> acc)), Nat.add(wt(k, x), Nat.add(total(k, r), Nat.add(wt(k, h), total(k, acc)))), Nat.add(wt(k, h), Nat.add(Nat.add(wt(k, x), total(k, r)), total(k, acc))), total_go(k, r, x, h <> acc),
        Equal.trans(Nat, Nat.add(wt(k, x), Nat.add(total(k, r), Nat.add(wt(k, h), total(k, acc)))), Nat.add(Nat.add(wt(k, x), total(k, r)), Nat.add(wt(k, h), total(k, acc))), Nat.add(wt(k, h), Nat.add(Nat.add(wt(k, x), total(k, r)), total(k, acc))),
          Equal.sym(Nat, Nat.add(Nat.add(wt(k, x), total(k, r)), Nat.add(wt(k, h), total(k, acc))), Nat.add(wt(k, x), Nat.add(total(k, r), Nat.add(wt(k, h), total(k, acc)))), A.add_assoc(wt(k, x), total(k, r), Nat.add(wt(k, h), total(k, acc)))),
          Two.add_swap(Nat.add(wt(k, x), total(k, r)), wt(k, h), total(k, acc))))

def total_swap(+k: Nat, xs: +List<Nat>) -> {total(k, xs) == total(k, M.swap(xs)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      Equal.sym(Nat, total(k, M.swap.go(t, h, Nil{})), Nat.add(wt(k, h), total(k, t)), (%A.add_zero(total(k, t)) : {total(k, M.swap.go(t, h, Nil{})) == Nat.add(wt(k, h), _) : Nat}
        total_go(k, t, h, Nil{})))

def total_end(+k: Nat, xs: +List<Nat>, +i: Nat) -> {Nat.add(wt(k, i), total(k, xs)) == total(k, List.append(&2, Nat, xs, [i])) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+h, +t}:
      %total_end(k, t, i) : {Nat.add(wt(k, i), Nat.add(wt(k, h), total(k, t))) == Nat.add(wt(k, h), _) : Nat}
      Two.add_swap(wt(k, i), wt(k, h), total(k, t))

# Every kiln has its turn once in a tick, and a belt too unless it sleeps. r spare visits, u left.
def Ord(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +todo: +List<Nat>) -> Data:
  M.Both(Two.Same(Nat.add(total(0n, todo), total(0n, done)), 1n), M.Both(Two.Same(Nat.add(total(1n, todo), total(1n, done)), 1n), M.Both(Two.Same(Nat.add(total(2n, todo), total(2n, done)), 1n), M.Both(Two.Slot(b3, n3, total(3n, todo), total(3n, done)), M.Both(Two.Slot(b4, n4, total(4n, todo), total(4n, done)), M.Both(Two.Slot(b8, n8, total(8n, todo), total(8n, done)), M.Both(Two.Slot(b9, n9, total(9n, todo), total(9n, done)), M.Both(T.Le(Nat.add(total(14n, todo), total(14n, done)), 0n), M.Both(T.Le(Nat.add(total(15n, todo), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(total(3n, todo), total(3n, done)), Nat.add(Nat.add(total(4n, todo), total(4n, done)), Nat.add(Nat.add(total(8n, todo), total(8n, done)), Nat.add(total(9n, todo), total(9n, done))))))), T.Le(Nat.add(r, Nat.add(total(15n, todo), Nat.add(total(0n, todo), Nat.add(total(1n, todo), total(2n, todo))))), u))))))))))

def ord_turn0(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 0n <> rs)) -> Ord(1n, u, b3, n3, b4, n4, b8, n8, b9, n9, 0n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  (Two.turn_one(total(0n, rs), total(0n, done), h0), (h1, (h2, (h3, (h4, (h8, (h9, (h14, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(15n, rs), total(15n, done), total(3n, rs), total(3n, done), total(4n, rs), total(4n, done), total(8n, rs), total(8n, done), total(9n, rs), total(9n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.K{1n}, T.V{4n}}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==}))))))))))

def ord_turn1(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 1n <> rs)) -> Ord(1n, u, b3, n3, b4, n4, b8, n8, b9, n9, 1n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  (h0, (Two.turn_one(total(1n, rs), total(1n, done), h1), (h2, (h3, (h4, (h8, (h9, (h14, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(15n, rs), total(15n, done), total(3n, rs), total(3n, done), total(4n, rs), total(4n, done), total(8n, rs), total(8n, done), total(9n, rs), total(9n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}}}}, T.Plus{T.K{1n}, T.V{4n}}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==}))))))))))

def ord_turn2(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 2n <> rs)) -> Ord(1n, u, b3, n3, b4, n4, b8, n8, b9, n9, 2n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  (h0, (h1, (Two.turn_one(total(2n, rs), total(2n, done), h2), (h3, (h4, (h8, (h9, (h14, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(15n, rs), total(15n, done), total(3n, rs), total(3n, done), total(4n, rs), total(4n, done), total(8n, rs), total(8n, done), total(9n, rs), total(9n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{3n}}}}}}, T.Plus{T.K{1n}, T.V{4n}}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==}))))))))))

def ord_turn3(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +bx: Two.Pos, +nx: Nat, +ok: M.No(Nat.is_eq(nx, 60n)), +h: Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 3n <> rs)) -> Ord(0n, u, bx, nx, b4, n4, b8, n8, b9, n9, 3n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  (h0, (h1, (h2, (Two.slot_turn(b3, n3, total(3n, rs), total(3n, done), bx, nx, ok, h3), (h4, (h8, (h9, (h14, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{3n}}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(15n, rs), total(15n, done), total(3n, rs), total(3n, done), total(4n, rs), total(4n, done), total(8n, rs), total(8n, done), total(9n, rs), total(9n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.K{1n}, T.V{4n}}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==}))))))))))

def ord_turn4(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +bx: Two.Pos, +nx: Nat, +ok: M.No(Nat.is_eq(nx, 60n)), +h: Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 4n <> rs)) -> Ord(0n, u, b3, n3, bx, nx, b8, n8, b9, n9, 4n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  (h0, (h1, (h2, (h3, (Two.slot_turn(b4, n4, total(4n, rs), total(4n, done), bx, nx, ok, h4), (h8, (h9, (h14, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.Plus{T.K{1n}, T.V{5n}}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{4n}}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(15n, rs), total(15n, done), total(3n, rs), total(3n, done), total(4n, rs), total(4n, done), total(8n, rs), total(8n, done), total(9n, rs), total(9n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.K{1n}, T.V{4n}}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==}))))))))))

def ord_turn5(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 5n <> rs)) -> Ord(0n, u, b3, n3, b4, n4, b8, n8, b9, n9, 5n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  (h0, (h1, (h2, (h3, (h4, (h8, (h9, (h14, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(15n, rs), total(15n, done), total(3n, rs), total(3n, done), total(4n, rs), total(4n, done), total(8n, rs), total(8n, done), total(9n, rs), total(9n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.K{1n}, T.V{4n}}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==}))))))))))

def ord_turn6(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 6n <> rs)) -> Ord(0n, u, b3, n3, b4, n4, b8, n8, b9, n9, 6n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  (h0, (h1, (h2, (h3, (h4, (h8, (h9, (h14, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(15n, rs), total(15n, done), total(3n, rs), total(3n, done), total(4n, rs), total(4n, done), total(8n, rs), total(8n, done), total(9n, rs), total(9n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.K{1n}, T.V{4n}}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==}))))))))))

def ord_turn7(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 7n <> rs)) -> Ord(0n, u, b3, n3, b4, n4, b8, n8, b9, n9, 7n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  (h0, (h1, (h2, (h3, (h4, (h8, (h9, (h14, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(15n, rs), total(15n, done), total(3n, rs), total(3n, done), total(4n, rs), total(4n, done), total(8n, rs), total(8n, done), total(9n, rs), total(9n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.K{1n}, T.V{4n}}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==}))))))))))

def ord_turn8(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +bx: Two.Pos, +nx: Nat, +ok: M.No(Nat.is_eq(nx, 60n)), +h: Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 8n <> rs)) -> Ord(0n, u, b3, n3, b4, n4, bx, nx, b9, n9, 8n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  (h0, (h1, (h2, (h3, (h4, (Two.slot_turn(b8, n8, total(8n, rs), total(8n, done), bx, nx, ok, h8), (h9, (h14, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.Plus{T.K{1n}, T.V{7n}}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{6n}}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(15n, rs), total(15n, done), total(3n, rs), total(3n, done), total(4n, rs), total(4n, done), total(8n, rs), total(8n, done), total(9n, rs), total(9n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.K{1n}, T.V{4n}}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==}))))))))))

def ord_turn9(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +bx: Two.Pos, +nx: Nat, +ok: M.No(Nat.is_eq(nx, 60n)), +h: Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 9n <> rs)) -> Ord(0n, u, b3, n3, b4, n4, b8, n8, bx, nx, 9n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  (h0, (h1, (h2, (h3, (h4, (h8, (Two.slot_turn(b9, n9, total(9n, rs), total(9n, done), bx, nx, ok, h9), (h14, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.Plus{T.K{1n}, T.V{9n}}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.Plus{T.K{1n}, T.V{8n}}, T.V{9n}}}}}}}], [total(15n, rs), total(15n, done), total(3n, rs), total(3n, done), total(4n, rs), total(4n, done), total(8n, rs), total(8n, done), total(9n, rs), total(9n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.K{1n}, T.V{4n}}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==}))))))))))

def ord_turn10(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 10n <> rs)) -> Ord(0n, u, b3, n3, b4, n4, b8, n8, b9, n9, 10n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  (h0, (h1, (h2, (h3, (h4, (h8, (h9, (h14, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(15n, rs), total(15n, done), total(3n, rs), total(3n, done), total(4n, rs), total(4n, done), total(8n, rs), total(8n, done), total(9n, rs), total(9n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.K{1n}, T.V{4n}}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==}))))))))))

def ord_turn11(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 11n <> rs)) -> Ord(0n, u, b3, n3, b4, n4, b8, n8, b9, n9, 11n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  (h0, (h1, (h2, (h3, (h4, (h8, (h9, (h14, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(15n, rs), total(15n, done), total(3n, rs), total(3n, done), total(4n, rs), total(4n, done), total(8n, rs), total(8n, done), total(9n, rs), total(9n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.K{1n}, T.V{4n}}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==}))))))))))

def ord_turn12(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 12n <> rs)) -> Ord(0n, u, b3, n3, b4, n4, b8, n8, b9, n9, 12n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  (h0, (h1, (h2, (h3, (h4, (h8, (h9, (h14, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(15n, rs), total(15n, done), total(3n, rs), total(3n, done), total(4n, rs), total(4n, done), total(8n, rs), total(8n, done), total(9n, rs), total(9n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.K{1n}, T.V{4n}}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==}))))))))))

def ord_turn13(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 13n <> rs)) -> Ord(0n, u, b3, n3, b4, n4, b8, n8, b9, n9, 13n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  (h0, (h1, (h2, (h3, (h4, (h8, (h9, (h14, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(15n, rs), total(15n, done), total(3n, rs), total(3n, done), total(4n, rs), total(4n, done), total(8n, rs), total(8n, done), total(9n, rs), total(9n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.K{1n}, T.V{4n}}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==}))))))))))

def swap_0(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(total(0n, rs), total(0n, done)), 1n)) -> Two.Same(Nat.add(total(0n, M.swap(rs)), total(0n, done)), 1n):
  %total_swap(0n, rs) : Two.Same(Nat.add(_, total(0n, done)), 1n)
  h

def swap_1(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(total(1n, rs), total(1n, done)), 1n)) -> Two.Same(Nat.add(total(1n, M.swap(rs)), total(1n, done)), 1n):
  %total_swap(1n, rs) : Two.Same(Nat.add(_, total(1n, done)), 1n)
  h

def swap_2(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(total(2n, rs), total(2n, done)), 1n)) -> Two.Same(Nat.add(total(2n, M.swap(rs)), total(2n, done)), 1n):
  %total_swap(2n, rs) : Two.Same(Nat.add(_, total(2n, done)), 1n)
  h

def swap_3(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b3, n3, total(3n, rs), total(3n, done))) -> Two.Slot(b3, n3, total(3n, M.swap(rs)), total(3n, done)):
  %total_swap(3n, rs) : Two.Slot(b3, n3, _, total(3n, done))
  h

def swap_4(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b4, n4, total(4n, rs), total(4n, done))) -> Two.Slot(b4, n4, total(4n, M.swap(rs)), total(4n, done)):
  %total_swap(4n, rs) : Two.Slot(b4, n4, _, total(4n, done))
  h

def swap_8(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b8, n8, total(8n, rs), total(8n, done))) -> Two.Slot(b8, n8, total(8n, M.swap(rs)), total(8n, done)):
  %total_swap(8n, rs) : Two.Slot(b8, n8, _, total(8n, done))
  h

def swap_9(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b9, n9, total(9n, rs), total(9n, done))) -> Two.Slot(b9, n9, total(9n, M.swap(rs)), total(9n, done)):
  %total_swap(9n, rs) : Two.Slot(b9, n9, _, total(9n, done))
  h

def swap_14(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(total(14n, rs), total(14n, done)), 0n)) -> T.Le(Nat.add(total(14n, M.swap(rs)), total(14n, done)), 0n):
  %total_swap(14n, rs) : T.Le(Nat.add(_, total(14n, done)), 0n)
  h

def swap_len(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(total(15n, rs), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(total(3n, rs), total(3n, done)), Nat.add(Nat.add(total(4n, rs), total(4n, done)), Nat.add(Nat.add(total(8n, rs), total(8n, done)), Nat.add(total(9n, rs), total(9n, done)))))))) -> T.Le(Nat.add(total(15n, M.swap(rs)), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(total(3n, M.swap(rs)), total(3n, done)), Nat.add(Nat.add(total(4n, M.swap(rs)), total(4n, done)), Nat.add(Nat.add(total(8n, M.swap(rs)), total(8n, done)), Nat.add(total(9n, M.swap(rs)), total(9n, done))))))):
  %total_swap(15n, rs) : T.Le(Nat.add(_, total(15n, done)), Nat.add(10n, Nat.add(Nat.add(total(3n, M.swap(rs)), total(3n, done)), Nat.add(Nat.add(total(4n, M.swap(rs)), total(4n, done)), Nat.add(Nat.add(total(8n, M.swap(rs)), total(8n, done)), Nat.add(total(9n, M.swap(rs)), total(9n, done)))))))
  %total_swap(3n, rs) : T.Le(Nat.add(total(15n, rs), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(_, total(3n, done)), Nat.add(Nat.add(total(4n, M.swap(rs)), total(4n, done)), Nat.add(Nat.add(total(8n, M.swap(rs)), total(8n, done)), Nat.add(total(9n, M.swap(rs)), total(9n, done)))))))
  %total_swap(4n, rs) : T.Le(Nat.add(total(15n, rs), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(total(3n, rs), total(3n, done)), Nat.add(Nat.add(_, total(4n, done)), Nat.add(Nat.add(total(8n, M.swap(rs)), total(8n, done)), Nat.add(total(9n, M.swap(rs)), total(9n, done)))))))
  %total_swap(8n, rs) : T.Le(Nat.add(total(15n, rs), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(total(3n, rs), total(3n, done)), Nat.add(Nat.add(total(4n, rs), total(4n, done)), Nat.add(Nat.add(_, total(8n, done)), Nat.add(total(9n, M.swap(rs)), total(9n, done)))))))
  %total_swap(9n, rs) : T.Le(Nat.add(total(15n, rs), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(total(3n, rs), total(3n, done)), Nat.add(Nat.add(total(4n, rs), total(4n, done)), Nat.add(Nat.add(total(8n, rs), total(8n, done)), Nat.add(_, total(9n, done)))))))
  h

def swap_left(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(r, Nat.add(total(15n, rs), Nat.add(total(0n, rs), Nat.add(total(1n, rs), total(2n, rs))))), u)) -> T.Le(Nat.add(r, Nat.add(total(15n, M.swap(rs)), Nat.add(total(0n, M.swap(rs)), Nat.add(total(1n, M.swap(rs)), total(2n, M.swap(rs)))))), u):
  %total_swap(15n, rs) : T.Le(Nat.add(r, Nat.add(_, Nat.add(total(0n, M.swap(rs)), Nat.add(total(1n, M.swap(rs)), total(2n, M.swap(rs)))))), u)
  %total_swap(0n, rs) : T.Le(Nat.add(r, Nat.add(total(15n, rs), Nat.add(_, Nat.add(total(1n, M.swap(rs)), total(2n, M.swap(rs)))))), u)
  %total_swap(1n, rs) : T.Le(Nat.add(r, Nat.add(total(15n, rs), Nat.add(total(0n, rs), Nat.add(_, total(2n, M.swap(rs)))))), u)
  %total_swap(2n, rs) : T.Le(Nat.add(r, Nat.add(total(15n, rs), Nat.add(total(0n, rs), Nat.add(total(1n, rs), _)))), u)
  h

def ord_swap(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(r, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs)) -> Ord(r, u, b3, n3, b4, n4, b8, n8, b9, n9, done, M.swap(rs)):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  (swap_0(r, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, h0), (swap_1(r, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, h1), (swap_2(r, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, h2), (swap_3(r, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, h3), (swap_4(r, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, h4), (swap_8(r, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, h8), (swap_9(r, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, h9), (swap_14(r, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, h14), (swap_len(r, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, hlen), swap_left(r, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, hleft))))))))))

def ord_sleep3(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +nx: Nat, +ok: M.Yes(Nat.is_eq(nx, 60n)), +h: Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 3n <> rs)) -> Ord(0n, u, Two.P0{}, nx, b4, n4, b8, n8, b9, n9, done, M.swap(rs)):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  ord_swap(0n, u, Two.P0{}, nx, b4, n4, b8, n8, b9, n9, done, rs, (h0, (h1, (h2, (Two.slot_sleep(b3, n3, total(3n, rs), total(3n, done), nx, ok, h3), (h4, (h8, (h9, (h14, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(15n, rs), total(15n, done), total(3n, rs), total(3n, done), total(4n, rs), total(4n, done), total(8n, rs), total(8n, done), total(9n, rs), total(9n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.K{1n}, T.V{4n}}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==})))))))))))

def ord_sleep4(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +nx: Nat, +ok: M.Yes(Nat.is_eq(nx, 60n)), +h: Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 4n <> rs)) -> Ord(0n, u, b3, n3, Two.P0{}, nx, b8, n8, b9, n9, done, M.swap(rs)):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  ord_swap(0n, u, b3, n3, Two.P0{}, nx, b8, n8, b9, n9, done, rs, (h0, (h1, (h2, (h3, (Two.slot_sleep(b4, n4, total(4n, rs), total(4n, done), nx, ok, h4), (h8, (h9, (h14, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{4n}}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(15n, rs), total(15n, done), total(3n, rs), total(3n, done), total(4n, rs), total(4n, done), total(8n, rs), total(8n, done), total(9n, rs), total(9n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.K{1n}, T.V{4n}}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==})))))))))))

def ord_sleep8(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +nx: Nat, +ok: M.Yes(Nat.is_eq(nx, 60n)), +h: Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 8n <> rs)) -> Ord(0n, u, b3, n3, b4, n4, Two.P0{}, nx, b9, n9, done, M.swap(rs)):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  ord_swap(0n, u, b3, n3, b4, n4, Two.P0{}, nx, b9, n9, done, rs, (h0, (h1, (h2, (h3, (h4, (Two.slot_sleep(b8, n8, total(8n, rs), total(8n, done), nx, ok, h8), (h9, (h14, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{6n}}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(15n, rs), total(15n, done), total(3n, rs), total(3n, done), total(4n, rs), total(4n, done), total(8n, rs), total(8n, done), total(9n, rs), total(9n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.K{1n}, T.V{4n}}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==})))))))))))

def ord_sleep9(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +nx: Nat, +ok: M.Yes(Nat.is_eq(nx, 60n)), +h: Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 9n <> rs)) -> Ord(0n, u, b3, n3, b4, n4, b8, n8, Two.P0{}, nx, done, M.swap(rs)):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  ord_swap(0n, u, b3, n3, b4, n4, b8, n8, Two.P0{}, nx, done, rs, (h0, (h1, (h2, (h3, (h4, (h8, (Two.slot_sleep(b9, n9, total(9n, rs), total(9n, done), nx, ok, h9), (h14, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.Plus{T.K{1n}, T.V{8n}}, T.V{9n}}}}}}}], [total(15n, rs), total(15n, done), total(3n, rs), total(3n, done), total(4n, rs), total(4n, done), total(8n, rs), total(8n, done), total(9n, rs), total(9n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.K{1n}, T.V{4n}}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==})))))))))))

def ord_sleep10(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 10n <> rs)) -> Ord(0n, u, b3, n3, b4, n4, b8, n8, b9, n9, done, M.swap(rs)):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  ord_swap(0n, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, (h0, (h1, (h2, (h3, (h4, (h8, (h9, (h14, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(15n, rs), total(15n, done), total(3n, rs), total(3n, done), total(4n, rs), total(4n, done), total(8n, rs), total(8n, done), total(9n, rs), total(9n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.K{1n}, T.V{4n}}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==})))))))))))

def ord_sleep11(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 11n <> rs)) -> Ord(0n, u, b3, n3, b4, n4, b8, n8, b9, n9, done, M.swap(rs)):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  ord_swap(0n, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, (h0, (h1, (h2, (h3, (h4, (h8, (h9, (h14, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(15n, rs), total(15n, done), total(3n, rs), total(3n, done), total(4n, rs), total(4n, done), total(8n, rs), total(8n, done), total(9n, rs), total(9n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.Plus{T.K{1n}, T.V{4n}}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==})))))))))))

def ord_first0(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 0n <> rs)) -> T.Le(total(0n, done), 0n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  Two.first_one(total(0n, rs), total(0n, done), h0)

def ord_low0(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(r, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs)) -> T.Le(total(0n, done), 1n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  T.lin(T.Claim{T.V{0n}, T.K{1n}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.K{1n}}], [total(0n, done), total(0n, rs)], (Two.same_l(Nat.add(total(0n, rs), total(0n, done)), 1n, h0), Unit{}), {==})

def ord_first1(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 1n <> rs)) -> T.Le(total(1n, done), 0n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  Two.first_one(total(1n, rs), total(1n, done), h1)

def ord_low1(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(r, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs)) -> T.Le(total(1n, done), 1n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  T.lin(T.Claim{T.V{0n}, T.K{1n}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.K{1n}}], [total(1n, done), total(1n, rs)], (Two.same_l(Nat.add(total(1n, rs), total(1n, done)), 1n, h1), Unit{}), {==})

def ord_first2(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 2n <> rs)) -> T.Le(total(2n, done), 0n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  Two.first_one(total(2n, rs), total(2n, done), h2)

def ord_low2(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(r, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs)) -> T.Le(total(2n, done), 1n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  T.lin(T.Claim{T.V{0n}, T.K{1n}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.K{1n}}], [total(2n, done), total(2n, rs)], (Two.same_l(Nat.add(total(2n, rs), total(2n, done)), 1n, h2), Unit{}), {==})

def ord_first3(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 3n <> rs)) -> T.Le(total(3n, done), 0n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  Two.first_turn(b3, n3, total(3n, rs), total(3n, done), h3)

def ord_low3(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(r, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs)) -> T.Le(total(3n, done), 1n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  Two.slot_low(b3, n3, total(3n, rs), total(3n, done), h3)

def ord_first4(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 4n <> rs)) -> T.Le(total(4n, done), 0n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  Two.first_turn(b4, n4, total(4n, rs), total(4n, done), h4)

def ord_low4(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(r, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs)) -> T.Le(total(4n, done), 1n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  Two.slot_low(b4, n4, total(4n, rs), total(4n, done), h4)

def ord_first8(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 8n <> rs)) -> T.Le(total(8n, done), 0n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  Two.first_turn(b8, n8, total(8n, rs), total(8n, done), h8)

def ord_low8(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(r, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs)) -> T.Le(total(8n, done), 1n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  Two.slot_low(b8, n8, total(8n, rs), total(8n, done), h8)

def ord_first9(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b3, n3, b4, n4, b8, n8, b9, n9, done, 9n <> rs)) -> T.Le(total(9n, done), 0n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  Two.first_turn(b9, n9, total(9n, rs), total(9n, done), h9)

def ord_low9(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(r, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs)) -> T.Le(total(9n, done), 1n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  Two.slot_low(b9, n9, total(9n, rs), total(9n, done), h9)

def ord_none(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +j: Nat, +h: Ord(0n, u, b3, n3, b4, n4, b8, n8, b9, n9, done, (14n+j) <> rs)) -> Empty:
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  M.clash(h14)

def end3_0(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(0n, 3n), total(0n, rs)), total(0n, done)), 1n)) -> Two.Same(Nat.add(total(0n, List.append(&2, Nat, rs, [3n])), total(0n, done)), 1n):
  %total_end(0n, rs, 3n) : Two.Same(Nat.add(_, total(0n, done)), 1n)
  h

def end3_1(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(1n, 3n), total(1n, rs)), total(1n, done)), 1n)) -> Two.Same(Nat.add(total(1n, List.append(&2, Nat, rs, [3n])), total(1n, done)), 1n):
  %total_end(1n, rs, 3n) : Two.Same(Nat.add(_, total(1n, done)), 1n)
  h

def end3_2(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(2n, 3n), total(2n, rs)), total(2n, done)), 1n)) -> Two.Same(Nat.add(total(2n, List.append(&2, Nat, rs, [3n])), total(2n, done)), 1n):
  %total_end(2n, rs, 3n) : Two.Same(Nat.add(_, total(2n, done)), 1n)
  h

def end3_3(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b3, n3, Nat.add(wt(3n, 3n), total(3n, rs)), total(3n, done))) -> Two.Slot(b3, n3, total(3n, List.append(&2, Nat, rs, [3n])), total(3n, done)):
  %total_end(3n, rs, 3n) : Two.Slot(b3, n3, _, total(3n, done))
  h

def end3_4(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b4, n4, Nat.add(wt(4n, 3n), total(4n, rs)), total(4n, done))) -> Two.Slot(b4, n4, total(4n, List.append(&2, Nat, rs, [3n])), total(4n, done)):
  %total_end(4n, rs, 3n) : Two.Slot(b4, n4, _, total(4n, done))
  h

def end3_8(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b8, n8, Nat.add(wt(8n, 3n), total(8n, rs)), total(8n, done))) -> Two.Slot(b8, n8, total(8n, List.append(&2, Nat, rs, [3n])), total(8n, done)):
  %total_end(8n, rs, 3n) : Two.Slot(b8, n8, _, total(8n, done))
  h

def end3_9(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b9, n9, Nat.add(wt(9n, 3n), total(9n, rs)), total(9n, done))) -> Two.Slot(b9, n9, total(9n, List.append(&2, Nat, rs, [3n])), total(9n, done)):
  %total_end(9n, rs, 3n) : Two.Slot(b9, n9, _, total(9n, done))
  h

def end3_14(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(Nat.add(wt(14n, 3n), total(14n, rs)), total(14n, done)), 0n)) -> T.Le(Nat.add(total(14n, List.append(&2, Nat, rs, [3n])), total(14n, done)), 0n):
  %total_end(14n, rs, 3n) : T.Le(Nat.add(_, total(14n, done)), 0n)
  h

def end3_len(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(Nat.add(wt(15n, 3n), total(15n, rs)), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(3n, 3n), total(3n, rs)), total(3n, done)), Nat.add(Nat.add(Nat.add(wt(4n, 3n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(Nat.add(wt(8n, 3n), total(8n, rs)), total(8n, done)), Nat.add(Nat.add(wt(9n, 3n), total(9n, rs)), total(9n, done)))))))) -> T.Le(Nat.add(total(15n, List.append(&2, Nat, rs, [3n])), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(total(3n, List.append(&2, Nat, rs, [3n])), total(3n, done)), Nat.add(Nat.add(total(4n, List.append(&2, Nat, rs, [3n])), total(4n, done)), Nat.add(Nat.add(total(8n, List.append(&2, Nat, rs, [3n])), total(8n, done)), Nat.add(total(9n, List.append(&2, Nat, rs, [3n])), total(9n, done))))))):
  %total_end(15n, rs, 3n) : T.Le(Nat.add(_, total(15n, done)), Nat.add(10n, Nat.add(Nat.add(total(3n, List.append(&2, Nat, rs, [3n])), total(3n, done)), Nat.add(Nat.add(total(4n, List.append(&2, Nat, rs, [3n])), total(4n, done)), Nat.add(Nat.add(total(8n, List.append(&2, Nat, rs, [3n])), total(8n, done)), Nat.add(total(9n, List.append(&2, Nat, rs, [3n])), total(9n, done)))))))
  %total_end(3n, rs, 3n) : T.Le(Nat.add(Nat.add(wt(15n, 3n), total(15n, rs)), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(_, total(3n, done)), Nat.add(Nat.add(total(4n, List.append(&2, Nat, rs, [3n])), total(4n, done)), Nat.add(Nat.add(total(8n, List.append(&2, Nat, rs, [3n])), total(8n, done)), Nat.add(total(9n, List.append(&2, Nat, rs, [3n])), total(9n, done)))))))
  %total_end(4n, rs, 3n) : T.Le(Nat.add(Nat.add(wt(15n, 3n), total(15n, rs)), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(3n, 3n), total(3n, rs)), total(3n, done)), Nat.add(Nat.add(_, total(4n, done)), Nat.add(Nat.add(total(8n, List.append(&2, Nat, rs, [3n])), total(8n, done)), Nat.add(total(9n, List.append(&2, Nat, rs, [3n])), total(9n, done)))))))
  %total_end(8n, rs, 3n) : T.Le(Nat.add(Nat.add(wt(15n, 3n), total(15n, rs)), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(3n, 3n), total(3n, rs)), total(3n, done)), Nat.add(Nat.add(Nat.add(wt(4n, 3n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(_, total(8n, done)), Nat.add(total(9n, List.append(&2, Nat, rs, [3n])), total(9n, done)))))))
  %total_end(9n, rs, 3n) : T.Le(Nat.add(Nat.add(wt(15n, 3n), total(15n, rs)), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(3n, 3n), total(3n, rs)), total(3n, done)), Nat.add(Nat.add(Nat.add(wt(4n, 3n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(Nat.add(wt(8n, 3n), total(8n, rs)), total(8n, done)), Nat.add(_, total(9n, done)))))))
  h

def end3_left(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(r, Nat.add(Nat.add(wt(15n, 3n), total(15n, rs)), Nat.add(Nat.add(wt(0n, 3n), total(0n, rs)), Nat.add(Nat.add(wt(1n, 3n), total(1n, rs)), Nat.add(wt(2n, 3n), total(2n, rs)))))), u)) -> T.Le(Nat.add(r, Nat.add(total(15n, List.append(&2, Nat, rs, [3n])), Nat.add(total(0n, List.append(&2, Nat, rs, [3n])), Nat.add(total(1n, List.append(&2, Nat, rs, [3n])), total(2n, List.append(&2, Nat, rs, [3n])))))), u):
  %total_end(15n, rs, 3n) : T.Le(Nat.add(r, Nat.add(_, Nat.add(total(0n, List.append(&2, Nat, rs, [3n])), Nat.add(total(1n, List.append(&2, Nat, rs, [3n])), total(2n, List.append(&2, Nat, rs, [3n])))))), u)
  %total_end(0n, rs, 3n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(15n, 3n), total(15n, rs)), Nat.add(_, Nat.add(total(1n, List.append(&2, Nat, rs, [3n])), total(2n, List.append(&2, Nat, rs, [3n])))))), u)
  %total_end(1n, rs, 3n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(15n, 3n), total(15n, rs)), Nat.add(Nat.add(wt(0n, 3n), total(0n, rs)), Nat.add(_, total(2n, List.append(&2, Nat, rs, [3n])))))), u)
  %total_end(2n, rs, 3n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(15n, 3n), total(15n, rs)), Nat.add(Nat.add(wt(0n, 3n), total(0n, rs)), Nat.add(Nat.add(wt(1n, 3n), total(1n, rs)), _)))), u)
  h

def ord_wake3(b: Bool, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +bx: Two.Pos, +e: {Nat.is_eq(n3, 60n) == b : Bool}, +h: Ord(1n, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs)) -> Ord(0n, u, bx, 0n, b4, n4, b8, n8, b9, n9, done, M.wake(b, 3n, rs)):
  match b:
    case True{}:
      (+h0, +r0) = h
      (+h1, +r1) = r0
      (+h2, +r2) = r1
      (+h3, +r3) = r2
      (+h4, +r4) = r3
      (+h8, +r5) = r4
      (+h9, +r6) = r5
      (+h14, +r7) = r6
      (+hlen, +hleft) = r7
      (end3_0(0n, u, bx, 0n, b4, n4, b8, n8, b9, n9, done, rs, h0), (end3_1(0n, u, bx, 0n, b4, n4, b8, n8, b9, n9, done, rs, h1), (end3_2(0n, u, bx, 0n, b4, n4, b8, n8, b9, n9, done, rs, h2), (end3_3(0n, u, bx, 0n, b4, n4, b8, n8, b9, n9, done, rs, Two.slot_wake(True{}, b3, n3, total(3n, rs), total(3n, done), bx, e, h3)), (end3_4(0n, u, bx, 0n, b4, n4, b8, n8, b9, n9, done, rs, h4), (end3_8(0n, u, bx, 0n, b4, n4, b8, n8, b9, n9, done, rs, h8), (end3_9(0n, u, bx, 0n, b4, n4, b8, n8, b9, n9, done, rs, h9), (end3_14(0n, u, bx, 0n, b4, n4, b8, n8, b9, n9, done, rs, h14), (end3_len(0n, u, bx, 0n, b4, n4, b8, n8, b9, n9, done, rs, T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(15n, rs), total(15n, done), total(3n, rs), total(3n, done), total(4n, rs), total(4n, done), total(8n, rs), total(8n, done), total(9n, rs), total(9n, done)], (hlen, Unit{}), {==})), end3_left(0n, u, bx, 0n, b4, n4, b8, n8, b9, n9, done, rs, T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==})))))))))))
    case False{}:
      (+h0, +r0) = h
      (+h1, +r1) = r0
      (+h2, +r2) = r1
      (+h3, +r3) = r2
      (+h4, +r4) = r3
      (+h8, +r5) = r4
      (+h9, +r6) = r5
      (+h14, +r7) = r6
      (+hlen, +hleft) = r7
      (h0, (h1, (h2, (Two.slot_wake(False{}, b3, n3, total(3n, rs), total(3n, done), bx, e, h3), (h4, (h8, (h9, (h14, (hlen, T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==}))))))))))

def end4_0(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(0n, 4n), total(0n, rs)), total(0n, done)), 1n)) -> Two.Same(Nat.add(total(0n, List.append(&2, Nat, rs, [4n])), total(0n, done)), 1n):
  %total_end(0n, rs, 4n) : Two.Same(Nat.add(_, total(0n, done)), 1n)
  h

def end4_1(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(1n, 4n), total(1n, rs)), total(1n, done)), 1n)) -> Two.Same(Nat.add(total(1n, List.append(&2, Nat, rs, [4n])), total(1n, done)), 1n):
  %total_end(1n, rs, 4n) : Two.Same(Nat.add(_, total(1n, done)), 1n)
  h

def end4_2(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(2n, 4n), total(2n, rs)), total(2n, done)), 1n)) -> Two.Same(Nat.add(total(2n, List.append(&2, Nat, rs, [4n])), total(2n, done)), 1n):
  %total_end(2n, rs, 4n) : Two.Same(Nat.add(_, total(2n, done)), 1n)
  h

def end4_3(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b3, n3, Nat.add(wt(3n, 4n), total(3n, rs)), total(3n, done))) -> Two.Slot(b3, n3, total(3n, List.append(&2, Nat, rs, [4n])), total(3n, done)):
  %total_end(3n, rs, 4n) : Two.Slot(b3, n3, _, total(3n, done))
  h

def end4_4(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b4, n4, Nat.add(wt(4n, 4n), total(4n, rs)), total(4n, done))) -> Two.Slot(b4, n4, total(4n, List.append(&2, Nat, rs, [4n])), total(4n, done)):
  %total_end(4n, rs, 4n) : Two.Slot(b4, n4, _, total(4n, done))
  h

def end4_8(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b8, n8, Nat.add(wt(8n, 4n), total(8n, rs)), total(8n, done))) -> Two.Slot(b8, n8, total(8n, List.append(&2, Nat, rs, [4n])), total(8n, done)):
  %total_end(8n, rs, 4n) : Two.Slot(b8, n8, _, total(8n, done))
  h

def end4_9(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b9, n9, Nat.add(wt(9n, 4n), total(9n, rs)), total(9n, done))) -> Two.Slot(b9, n9, total(9n, List.append(&2, Nat, rs, [4n])), total(9n, done)):
  %total_end(9n, rs, 4n) : Two.Slot(b9, n9, _, total(9n, done))
  h

def end4_14(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(Nat.add(wt(14n, 4n), total(14n, rs)), total(14n, done)), 0n)) -> T.Le(Nat.add(total(14n, List.append(&2, Nat, rs, [4n])), total(14n, done)), 0n):
  %total_end(14n, rs, 4n) : T.Le(Nat.add(_, total(14n, done)), 0n)
  h

def end4_len(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(Nat.add(wt(15n, 4n), total(15n, rs)), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(3n, 4n), total(3n, rs)), total(3n, done)), Nat.add(Nat.add(Nat.add(wt(4n, 4n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(Nat.add(wt(8n, 4n), total(8n, rs)), total(8n, done)), Nat.add(Nat.add(wt(9n, 4n), total(9n, rs)), total(9n, done)))))))) -> T.Le(Nat.add(total(15n, List.append(&2, Nat, rs, [4n])), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(total(3n, List.append(&2, Nat, rs, [4n])), total(3n, done)), Nat.add(Nat.add(total(4n, List.append(&2, Nat, rs, [4n])), total(4n, done)), Nat.add(Nat.add(total(8n, List.append(&2, Nat, rs, [4n])), total(8n, done)), Nat.add(total(9n, List.append(&2, Nat, rs, [4n])), total(9n, done))))))):
  %total_end(15n, rs, 4n) : T.Le(Nat.add(_, total(15n, done)), Nat.add(10n, Nat.add(Nat.add(total(3n, List.append(&2, Nat, rs, [4n])), total(3n, done)), Nat.add(Nat.add(total(4n, List.append(&2, Nat, rs, [4n])), total(4n, done)), Nat.add(Nat.add(total(8n, List.append(&2, Nat, rs, [4n])), total(8n, done)), Nat.add(total(9n, List.append(&2, Nat, rs, [4n])), total(9n, done)))))))
  %total_end(3n, rs, 4n) : T.Le(Nat.add(Nat.add(wt(15n, 4n), total(15n, rs)), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(_, total(3n, done)), Nat.add(Nat.add(total(4n, List.append(&2, Nat, rs, [4n])), total(4n, done)), Nat.add(Nat.add(total(8n, List.append(&2, Nat, rs, [4n])), total(8n, done)), Nat.add(total(9n, List.append(&2, Nat, rs, [4n])), total(9n, done)))))))
  %total_end(4n, rs, 4n) : T.Le(Nat.add(Nat.add(wt(15n, 4n), total(15n, rs)), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(3n, 4n), total(3n, rs)), total(3n, done)), Nat.add(Nat.add(_, total(4n, done)), Nat.add(Nat.add(total(8n, List.append(&2, Nat, rs, [4n])), total(8n, done)), Nat.add(total(9n, List.append(&2, Nat, rs, [4n])), total(9n, done)))))))
  %total_end(8n, rs, 4n) : T.Le(Nat.add(Nat.add(wt(15n, 4n), total(15n, rs)), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(3n, 4n), total(3n, rs)), total(3n, done)), Nat.add(Nat.add(Nat.add(wt(4n, 4n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(_, total(8n, done)), Nat.add(total(9n, List.append(&2, Nat, rs, [4n])), total(9n, done)))))))
  %total_end(9n, rs, 4n) : T.Le(Nat.add(Nat.add(wt(15n, 4n), total(15n, rs)), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(3n, 4n), total(3n, rs)), total(3n, done)), Nat.add(Nat.add(Nat.add(wt(4n, 4n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(Nat.add(wt(8n, 4n), total(8n, rs)), total(8n, done)), Nat.add(_, total(9n, done)))))))
  h

def end4_left(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(r, Nat.add(Nat.add(wt(15n, 4n), total(15n, rs)), Nat.add(Nat.add(wt(0n, 4n), total(0n, rs)), Nat.add(Nat.add(wt(1n, 4n), total(1n, rs)), Nat.add(wt(2n, 4n), total(2n, rs)))))), u)) -> T.Le(Nat.add(r, Nat.add(total(15n, List.append(&2, Nat, rs, [4n])), Nat.add(total(0n, List.append(&2, Nat, rs, [4n])), Nat.add(total(1n, List.append(&2, Nat, rs, [4n])), total(2n, List.append(&2, Nat, rs, [4n])))))), u):
  %total_end(15n, rs, 4n) : T.Le(Nat.add(r, Nat.add(_, Nat.add(total(0n, List.append(&2, Nat, rs, [4n])), Nat.add(total(1n, List.append(&2, Nat, rs, [4n])), total(2n, List.append(&2, Nat, rs, [4n])))))), u)
  %total_end(0n, rs, 4n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(15n, 4n), total(15n, rs)), Nat.add(_, Nat.add(total(1n, List.append(&2, Nat, rs, [4n])), total(2n, List.append(&2, Nat, rs, [4n])))))), u)
  %total_end(1n, rs, 4n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(15n, 4n), total(15n, rs)), Nat.add(Nat.add(wt(0n, 4n), total(0n, rs)), Nat.add(_, total(2n, List.append(&2, Nat, rs, [4n])))))), u)
  %total_end(2n, rs, 4n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(15n, 4n), total(15n, rs)), Nat.add(Nat.add(wt(0n, 4n), total(0n, rs)), Nat.add(Nat.add(wt(1n, 4n), total(1n, rs)), _)))), u)
  h

def ord_wake4(b: Bool, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +bx: Two.Pos, +e: {Nat.is_eq(n4, 60n) == b : Bool}, +h: Ord(1n, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs)) -> Ord(0n, u, b3, n3, bx, 0n, b8, n8, b9, n9, done, M.wake(b, 4n, rs)):
  match b:
    case True{}:
      (+h0, +r0) = h
      (+h1, +r1) = r0
      (+h2, +r2) = r1
      (+h3, +r3) = r2
      (+h4, +r4) = r3
      (+h8, +r5) = r4
      (+h9, +r6) = r5
      (+h14, +r7) = r6
      (+hlen, +hleft) = r7
      (end4_0(0n, u, b3, n3, bx, 0n, b8, n8, b9, n9, done, rs, h0), (end4_1(0n, u, b3, n3, bx, 0n, b8, n8, b9, n9, done, rs, h1), (end4_2(0n, u, b3, n3, bx, 0n, b8, n8, b9, n9, done, rs, h2), (end4_3(0n, u, b3, n3, bx, 0n, b8, n8, b9, n9, done, rs, h3), (end4_4(0n, u, b3, n3, bx, 0n, b8, n8, b9, n9, done, rs, Two.slot_wake(True{}, b4, n4, total(4n, rs), total(4n, done), bx, e, h4)), (end4_8(0n, u, b3, n3, bx, 0n, b8, n8, b9, n9, done, rs, h8), (end4_9(0n, u, b3, n3, bx, 0n, b8, n8, b9, n9, done, rs, h9), (end4_14(0n, u, b3, n3, bx, 0n, b8, n8, b9, n9, done, rs, h14), (end4_len(0n, u, b3, n3, bx, 0n, b8, n8, b9, n9, done, rs, T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{4n}}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(15n, rs), total(15n, done), total(3n, rs), total(3n, done), total(4n, rs), total(4n, done), total(8n, rs), total(8n, done), total(9n, rs), total(9n, done)], (hlen, Unit{}), {==})), end4_left(0n, u, b3, n3, bx, 0n, b8, n8, b9, n9, done, rs, T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==})))))))))))
    case False{}:
      (+h0, +r0) = h
      (+h1, +r1) = r0
      (+h2, +r2) = r1
      (+h3, +r3) = r2
      (+h4, +r4) = r3
      (+h8, +r5) = r4
      (+h9, +r6) = r5
      (+h14, +r7) = r6
      (+hlen, +hleft) = r7
      (h0, (h1, (h2, (h3, (Two.slot_wake(False{}, b4, n4, total(4n, rs), total(4n, done), bx, e, h4), (h8, (h9, (h14, (hlen, T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==}))))))))))

def end8_0(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(0n, 8n), total(0n, rs)), total(0n, done)), 1n)) -> Two.Same(Nat.add(total(0n, List.append(&2, Nat, rs, [8n])), total(0n, done)), 1n):
  %total_end(0n, rs, 8n) : Two.Same(Nat.add(_, total(0n, done)), 1n)
  h

def end8_1(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(1n, 8n), total(1n, rs)), total(1n, done)), 1n)) -> Two.Same(Nat.add(total(1n, List.append(&2, Nat, rs, [8n])), total(1n, done)), 1n):
  %total_end(1n, rs, 8n) : Two.Same(Nat.add(_, total(1n, done)), 1n)
  h

def end8_2(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(2n, 8n), total(2n, rs)), total(2n, done)), 1n)) -> Two.Same(Nat.add(total(2n, List.append(&2, Nat, rs, [8n])), total(2n, done)), 1n):
  %total_end(2n, rs, 8n) : Two.Same(Nat.add(_, total(2n, done)), 1n)
  h

def end8_3(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b3, n3, Nat.add(wt(3n, 8n), total(3n, rs)), total(3n, done))) -> Two.Slot(b3, n3, total(3n, List.append(&2, Nat, rs, [8n])), total(3n, done)):
  %total_end(3n, rs, 8n) : Two.Slot(b3, n3, _, total(3n, done))
  h

def end8_4(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b4, n4, Nat.add(wt(4n, 8n), total(4n, rs)), total(4n, done))) -> Two.Slot(b4, n4, total(4n, List.append(&2, Nat, rs, [8n])), total(4n, done)):
  %total_end(4n, rs, 8n) : Two.Slot(b4, n4, _, total(4n, done))
  h

def end8_8(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b8, n8, Nat.add(wt(8n, 8n), total(8n, rs)), total(8n, done))) -> Two.Slot(b8, n8, total(8n, List.append(&2, Nat, rs, [8n])), total(8n, done)):
  %total_end(8n, rs, 8n) : Two.Slot(b8, n8, _, total(8n, done))
  h

def end8_9(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b9, n9, Nat.add(wt(9n, 8n), total(9n, rs)), total(9n, done))) -> Two.Slot(b9, n9, total(9n, List.append(&2, Nat, rs, [8n])), total(9n, done)):
  %total_end(9n, rs, 8n) : Two.Slot(b9, n9, _, total(9n, done))
  h

def end8_14(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(Nat.add(wt(14n, 8n), total(14n, rs)), total(14n, done)), 0n)) -> T.Le(Nat.add(total(14n, List.append(&2, Nat, rs, [8n])), total(14n, done)), 0n):
  %total_end(14n, rs, 8n) : T.Le(Nat.add(_, total(14n, done)), 0n)
  h

def end8_len(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(Nat.add(wt(15n, 8n), total(15n, rs)), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(3n, 8n), total(3n, rs)), total(3n, done)), Nat.add(Nat.add(Nat.add(wt(4n, 8n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(Nat.add(wt(8n, 8n), total(8n, rs)), total(8n, done)), Nat.add(Nat.add(wt(9n, 8n), total(9n, rs)), total(9n, done)))))))) -> T.Le(Nat.add(total(15n, List.append(&2, Nat, rs, [8n])), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(total(3n, List.append(&2, Nat, rs, [8n])), total(3n, done)), Nat.add(Nat.add(total(4n, List.append(&2, Nat, rs, [8n])), total(4n, done)), Nat.add(Nat.add(total(8n, List.append(&2, Nat, rs, [8n])), total(8n, done)), Nat.add(total(9n, List.append(&2, Nat, rs, [8n])), total(9n, done))))))):
  %total_end(15n, rs, 8n) : T.Le(Nat.add(_, total(15n, done)), Nat.add(10n, Nat.add(Nat.add(total(3n, List.append(&2, Nat, rs, [8n])), total(3n, done)), Nat.add(Nat.add(total(4n, List.append(&2, Nat, rs, [8n])), total(4n, done)), Nat.add(Nat.add(total(8n, List.append(&2, Nat, rs, [8n])), total(8n, done)), Nat.add(total(9n, List.append(&2, Nat, rs, [8n])), total(9n, done)))))))
  %total_end(3n, rs, 8n) : T.Le(Nat.add(Nat.add(wt(15n, 8n), total(15n, rs)), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(_, total(3n, done)), Nat.add(Nat.add(total(4n, List.append(&2, Nat, rs, [8n])), total(4n, done)), Nat.add(Nat.add(total(8n, List.append(&2, Nat, rs, [8n])), total(8n, done)), Nat.add(total(9n, List.append(&2, Nat, rs, [8n])), total(9n, done)))))))
  %total_end(4n, rs, 8n) : T.Le(Nat.add(Nat.add(wt(15n, 8n), total(15n, rs)), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(3n, 8n), total(3n, rs)), total(3n, done)), Nat.add(Nat.add(_, total(4n, done)), Nat.add(Nat.add(total(8n, List.append(&2, Nat, rs, [8n])), total(8n, done)), Nat.add(total(9n, List.append(&2, Nat, rs, [8n])), total(9n, done)))))))
  %total_end(8n, rs, 8n) : T.Le(Nat.add(Nat.add(wt(15n, 8n), total(15n, rs)), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(3n, 8n), total(3n, rs)), total(3n, done)), Nat.add(Nat.add(Nat.add(wt(4n, 8n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(_, total(8n, done)), Nat.add(total(9n, List.append(&2, Nat, rs, [8n])), total(9n, done)))))))
  %total_end(9n, rs, 8n) : T.Le(Nat.add(Nat.add(wt(15n, 8n), total(15n, rs)), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(3n, 8n), total(3n, rs)), total(3n, done)), Nat.add(Nat.add(Nat.add(wt(4n, 8n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(Nat.add(wt(8n, 8n), total(8n, rs)), total(8n, done)), Nat.add(_, total(9n, done)))))))
  h

def end8_left(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(r, Nat.add(Nat.add(wt(15n, 8n), total(15n, rs)), Nat.add(Nat.add(wt(0n, 8n), total(0n, rs)), Nat.add(Nat.add(wt(1n, 8n), total(1n, rs)), Nat.add(wt(2n, 8n), total(2n, rs)))))), u)) -> T.Le(Nat.add(r, Nat.add(total(15n, List.append(&2, Nat, rs, [8n])), Nat.add(total(0n, List.append(&2, Nat, rs, [8n])), Nat.add(total(1n, List.append(&2, Nat, rs, [8n])), total(2n, List.append(&2, Nat, rs, [8n])))))), u):
  %total_end(15n, rs, 8n) : T.Le(Nat.add(r, Nat.add(_, Nat.add(total(0n, List.append(&2, Nat, rs, [8n])), Nat.add(total(1n, List.append(&2, Nat, rs, [8n])), total(2n, List.append(&2, Nat, rs, [8n])))))), u)
  %total_end(0n, rs, 8n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(15n, 8n), total(15n, rs)), Nat.add(_, Nat.add(total(1n, List.append(&2, Nat, rs, [8n])), total(2n, List.append(&2, Nat, rs, [8n])))))), u)
  %total_end(1n, rs, 8n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(15n, 8n), total(15n, rs)), Nat.add(Nat.add(wt(0n, 8n), total(0n, rs)), Nat.add(_, total(2n, List.append(&2, Nat, rs, [8n])))))), u)
  %total_end(2n, rs, 8n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(15n, 8n), total(15n, rs)), Nat.add(Nat.add(wt(0n, 8n), total(0n, rs)), Nat.add(Nat.add(wt(1n, 8n), total(1n, rs)), _)))), u)
  h

def ord_wake8(b: Bool, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +bx: Two.Pos, +e: {Nat.is_eq(n8, 60n) == b : Bool}, +h: Ord(1n, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs)) -> Ord(0n, u, b3, n3, b4, n4, bx, 0n, b9, n9, done, M.wake(b, 8n, rs)):
  match b:
    case True{}:
      (+h0, +r0) = h
      (+h1, +r1) = r0
      (+h2, +r2) = r1
      (+h3, +r3) = r2
      (+h4, +r4) = r3
      (+h8, +r5) = r4
      (+h9, +r6) = r5
      (+h14, +r7) = r6
      (+hlen, +hleft) = r7
      (end8_0(0n, u, b3, n3, b4, n4, bx, 0n, b9, n9, done, rs, h0), (end8_1(0n, u, b3, n3, b4, n4, bx, 0n, b9, n9, done, rs, h1), (end8_2(0n, u, b3, n3, b4, n4, bx, 0n, b9, n9, done, rs, h2), (end8_3(0n, u, b3, n3, b4, n4, bx, 0n, b9, n9, done, rs, h3), (end8_4(0n, u, b3, n3, b4, n4, bx, 0n, b9, n9, done, rs, h4), (end8_8(0n, u, b3, n3, b4, n4, bx, 0n, b9, n9, done, rs, Two.slot_wake(True{}, b8, n8, total(8n, rs), total(8n, done), bx, e, h8)), (end8_9(0n, u, b3, n3, b4, n4, bx, 0n, b9, n9, done, rs, h9), (end8_14(0n, u, b3, n3, b4, n4, bx, 0n, b9, n9, done, rs, h14), (end8_len(0n, u, b3, n3, b4, n4, bx, 0n, b9, n9, done, rs, T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{6n}}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(15n, rs), total(15n, done), total(3n, rs), total(3n, done), total(4n, rs), total(4n, done), total(8n, rs), total(8n, done), total(9n, rs), total(9n, done)], (hlen, Unit{}), {==})), end8_left(0n, u, b3, n3, b4, n4, bx, 0n, b9, n9, done, rs, T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==})))))))))))
    case False{}:
      (+h0, +r0) = h
      (+h1, +r1) = r0
      (+h2, +r2) = r1
      (+h3, +r3) = r2
      (+h4, +r4) = r3
      (+h8, +r5) = r4
      (+h9, +r6) = r5
      (+h14, +r7) = r6
      (+hlen, +hleft) = r7
      (h0, (h1, (h2, (h3, (h4, (Two.slot_wake(False{}, b8, n8, total(8n, rs), total(8n, done), bx, e, h8), (h9, (h14, (hlen, T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==}))))))))))

def end9_0(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(0n, 9n), total(0n, rs)), total(0n, done)), 1n)) -> Two.Same(Nat.add(total(0n, List.append(&2, Nat, rs, [9n])), total(0n, done)), 1n):
  %total_end(0n, rs, 9n) : Two.Same(Nat.add(_, total(0n, done)), 1n)
  h

def end9_1(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(1n, 9n), total(1n, rs)), total(1n, done)), 1n)) -> Two.Same(Nat.add(total(1n, List.append(&2, Nat, rs, [9n])), total(1n, done)), 1n):
  %total_end(1n, rs, 9n) : Two.Same(Nat.add(_, total(1n, done)), 1n)
  h

def end9_2(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(2n, 9n), total(2n, rs)), total(2n, done)), 1n)) -> Two.Same(Nat.add(total(2n, List.append(&2, Nat, rs, [9n])), total(2n, done)), 1n):
  %total_end(2n, rs, 9n) : Two.Same(Nat.add(_, total(2n, done)), 1n)
  h

def end9_3(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b3, n3, Nat.add(wt(3n, 9n), total(3n, rs)), total(3n, done))) -> Two.Slot(b3, n3, total(3n, List.append(&2, Nat, rs, [9n])), total(3n, done)):
  %total_end(3n, rs, 9n) : Two.Slot(b3, n3, _, total(3n, done))
  h

def end9_4(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b4, n4, Nat.add(wt(4n, 9n), total(4n, rs)), total(4n, done))) -> Two.Slot(b4, n4, total(4n, List.append(&2, Nat, rs, [9n])), total(4n, done)):
  %total_end(4n, rs, 9n) : Two.Slot(b4, n4, _, total(4n, done))
  h

def end9_8(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b8, n8, Nat.add(wt(8n, 9n), total(8n, rs)), total(8n, done))) -> Two.Slot(b8, n8, total(8n, List.append(&2, Nat, rs, [9n])), total(8n, done)):
  %total_end(8n, rs, 9n) : Two.Slot(b8, n8, _, total(8n, done))
  h

def end9_9(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b9, n9, Nat.add(wt(9n, 9n), total(9n, rs)), total(9n, done))) -> Two.Slot(b9, n9, total(9n, List.append(&2, Nat, rs, [9n])), total(9n, done)):
  %total_end(9n, rs, 9n) : Two.Slot(b9, n9, _, total(9n, done))
  h

def end9_14(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(Nat.add(wt(14n, 9n), total(14n, rs)), total(14n, done)), 0n)) -> T.Le(Nat.add(total(14n, List.append(&2, Nat, rs, [9n])), total(14n, done)), 0n):
  %total_end(14n, rs, 9n) : T.Le(Nat.add(_, total(14n, done)), 0n)
  h

def end9_len(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(Nat.add(wt(15n, 9n), total(15n, rs)), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(3n, 9n), total(3n, rs)), total(3n, done)), Nat.add(Nat.add(Nat.add(wt(4n, 9n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(Nat.add(wt(8n, 9n), total(8n, rs)), total(8n, done)), Nat.add(Nat.add(wt(9n, 9n), total(9n, rs)), total(9n, done)))))))) -> T.Le(Nat.add(total(15n, List.append(&2, Nat, rs, [9n])), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(total(3n, List.append(&2, Nat, rs, [9n])), total(3n, done)), Nat.add(Nat.add(total(4n, List.append(&2, Nat, rs, [9n])), total(4n, done)), Nat.add(Nat.add(total(8n, List.append(&2, Nat, rs, [9n])), total(8n, done)), Nat.add(total(9n, List.append(&2, Nat, rs, [9n])), total(9n, done))))))):
  %total_end(15n, rs, 9n) : T.Le(Nat.add(_, total(15n, done)), Nat.add(10n, Nat.add(Nat.add(total(3n, List.append(&2, Nat, rs, [9n])), total(3n, done)), Nat.add(Nat.add(total(4n, List.append(&2, Nat, rs, [9n])), total(4n, done)), Nat.add(Nat.add(total(8n, List.append(&2, Nat, rs, [9n])), total(8n, done)), Nat.add(total(9n, List.append(&2, Nat, rs, [9n])), total(9n, done)))))))
  %total_end(3n, rs, 9n) : T.Le(Nat.add(Nat.add(wt(15n, 9n), total(15n, rs)), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(_, total(3n, done)), Nat.add(Nat.add(total(4n, List.append(&2, Nat, rs, [9n])), total(4n, done)), Nat.add(Nat.add(total(8n, List.append(&2, Nat, rs, [9n])), total(8n, done)), Nat.add(total(9n, List.append(&2, Nat, rs, [9n])), total(9n, done)))))))
  %total_end(4n, rs, 9n) : T.Le(Nat.add(Nat.add(wt(15n, 9n), total(15n, rs)), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(3n, 9n), total(3n, rs)), total(3n, done)), Nat.add(Nat.add(_, total(4n, done)), Nat.add(Nat.add(total(8n, List.append(&2, Nat, rs, [9n])), total(8n, done)), Nat.add(total(9n, List.append(&2, Nat, rs, [9n])), total(9n, done)))))))
  %total_end(8n, rs, 9n) : T.Le(Nat.add(Nat.add(wt(15n, 9n), total(15n, rs)), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(3n, 9n), total(3n, rs)), total(3n, done)), Nat.add(Nat.add(Nat.add(wt(4n, 9n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(_, total(8n, done)), Nat.add(total(9n, List.append(&2, Nat, rs, [9n])), total(9n, done)))))))
  %total_end(9n, rs, 9n) : T.Le(Nat.add(Nat.add(wt(15n, 9n), total(15n, rs)), total(15n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(3n, 9n), total(3n, rs)), total(3n, done)), Nat.add(Nat.add(Nat.add(wt(4n, 9n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(Nat.add(wt(8n, 9n), total(8n, rs)), total(8n, done)), Nat.add(_, total(9n, done)))))))
  h

def end9_left(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(r, Nat.add(Nat.add(wt(15n, 9n), total(15n, rs)), Nat.add(Nat.add(wt(0n, 9n), total(0n, rs)), Nat.add(Nat.add(wt(1n, 9n), total(1n, rs)), Nat.add(wt(2n, 9n), total(2n, rs)))))), u)) -> T.Le(Nat.add(r, Nat.add(total(15n, List.append(&2, Nat, rs, [9n])), Nat.add(total(0n, List.append(&2, Nat, rs, [9n])), Nat.add(total(1n, List.append(&2, Nat, rs, [9n])), total(2n, List.append(&2, Nat, rs, [9n])))))), u):
  %total_end(15n, rs, 9n) : T.Le(Nat.add(r, Nat.add(_, Nat.add(total(0n, List.append(&2, Nat, rs, [9n])), Nat.add(total(1n, List.append(&2, Nat, rs, [9n])), total(2n, List.append(&2, Nat, rs, [9n])))))), u)
  %total_end(0n, rs, 9n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(15n, 9n), total(15n, rs)), Nat.add(_, Nat.add(total(1n, List.append(&2, Nat, rs, [9n])), total(2n, List.append(&2, Nat, rs, [9n])))))), u)
  %total_end(1n, rs, 9n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(15n, 9n), total(15n, rs)), Nat.add(Nat.add(wt(0n, 9n), total(0n, rs)), Nat.add(_, total(2n, List.append(&2, Nat, rs, [9n])))))), u)
  %total_end(2n, rs, 9n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(15n, 9n), total(15n, rs)), Nat.add(Nat.add(wt(0n, 9n), total(0n, rs)), Nat.add(Nat.add(wt(1n, 9n), total(1n, rs)), _)))), u)
  h

def ord_wake9(b: Bool, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +bx: Two.Pos, +e: {Nat.is_eq(n9, 60n) == b : Bool}, +h: Ord(1n, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs)) -> Ord(0n, u, b3, n3, b4, n4, b8, n8, bx, 0n, done, M.wake(b, 9n, rs)):
  match b:
    case True{}:
      (+h0, +r0) = h
      (+h1, +r1) = r0
      (+h2, +r2) = r1
      (+h3, +r3) = r2
      (+h4, +r4) = r3
      (+h8, +r5) = r4
      (+h9, +r6) = r5
      (+h14, +r7) = r6
      (+hlen, +hleft) = r7
      (end9_0(0n, u, b3, n3, b4, n4, b8, n8, bx, 0n, done, rs, h0), (end9_1(0n, u, b3, n3, b4, n4, b8, n8, bx, 0n, done, rs, h1), (end9_2(0n, u, b3, n3, b4, n4, b8, n8, bx, 0n, done, rs, h2), (end9_3(0n, u, b3, n3, b4, n4, b8, n8, bx, 0n, done, rs, h3), (end9_4(0n, u, b3, n3, b4, n4, b8, n8, bx, 0n, done, rs, h4), (end9_8(0n, u, b3, n3, b4, n4, b8, n8, bx, 0n, done, rs, h8), (end9_9(0n, u, b3, n3, b4, n4, b8, n8, bx, 0n, done, rs, Two.slot_wake(True{}, b9, n9, total(9n, rs), total(9n, done), bx, e, h9)), (end9_14(0n, u, b3, n3, b4, n4, b8, n8, bx, 0n, done, rs, h14), (end9_len(0n, u, b3, n3, b4, n4, b8, n8, bx, 0n, done, rs, T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.Plus{T.K{1n}, T.V{8n}}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(15n, rs), total(15n, done), total(3n, rs), total(3n, done), total(4n, rs), total(4n, done), total(8n, rs), total(8n, done), total(9n, rs), total(9n, done)], (hlen, Unit{}), {==})), end9_left(0n, u, b3, n3, b4, n4, b8, n8, bx, 0n, done, rs, T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==})))))))))))
    case False{}:
      (+h0, +r0) = h
      (+h1, +r1) = r0
      (+h2, +r2) = r1
      (+h3, +r3) = r2
      (+h4, +r4) = r3
      (+h8, +r5) = r4
      (+h9, +r6) = r5
      (+h14, +r7) = r6
      (+hlen, +hleft) = r7
      (h0, (h1, (h2, (h3, (h4, (h8, (Two.slot_wake(False{}, b9, n9, total(9n, rs), total(9n, done), bx, e, h9), (h14, (hlen, T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==}))))))))))

def ord_calm(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(1n, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs)) -> Ord(0n, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  (h0, (h1, (h2, (h3, (h4, (h8, (h9, (h14, (hlen, T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.V{4n}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs), u], (hleft, Unit{}), {==}))))))))))

# What a kiln's update did to its outlet belt k in the order: nothing, or an item came and a sleeping belt woke.
def Woken(+k: Nat, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +b1: Two.Pos, +no1: Nat, +todo1: +List<Nat>) -> Data:
  Either<&2, &2, M.Both({b1 == b : Two.Pos}, M.Both({no1 == no : Nat}, {todo1 == todo : +List<Nat>})), M.Both({no1 == 0n : Nat}, {todo1 == M.wake(Nat.is_eq(no, 60n), k, todo) : +List<Nat>})>

def ord_woken3(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +bx: Two.Pos, +nx: Nat, +rx: +List<Nat>, +w: Woken(3n, b3, n3, rs, bx, nx, rx), +h: Ord(1n, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs)) -> Ord(0n, u, bx, nx, b4, n4, b8, n8, b9, n9, done, rx):
  match w:
    case Inl{(+e1, (+e2, +e3))}:
      %Equal.sym(Two.Pos, bx, b3, e1) : Ord(0n, u, _, nx, b4, n4, b8, n8, b9, n9, done, rx)
      %Equal.sym(Nat, nx, n3, e2) : Ord(0n, u, b3, _, b4, n4, b8, n8, b9, n9, done, rx)
      %Equal.sym(+List<Nat>, rx, rs, e3) : Ord(0n, u, b3, n3, b4, n4, b8, n8, b9, n9, done, _)
      ord_calm(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, h)
    case Inr{(+e1, +e2)}:
      %Equal.sym(Nat, nx, 0n, e1) : Ord(0n, u, bx, _, b4, n4, b8, n8, b9, n9, done, rx)
      %Equal.sym(+List<Nat>, rx, M.wake(Nat.is_eq(n3, 60n), 3n, rs), e2) : Ord(0n, u, bx, 0n, b4, n4, b8, n8, b9, n9, done, _)
      ord_wake3(Nat.is_eq(n3, 60n), u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, bx, {==}, h)

def ord_woken4(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +bx: Two.Pos, +nx: Nat, +rx: +List<Nat>, +w: Woken(4n, b4, n4, rs, bx, nx, rx), +h: Ord(1n, u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs)) -> Ord(0n, u, b3, n3, bx, nx, b8, n8, b9, n9, done, rx):
  match w:
    case Inl{(+e1, (+e2, +e3))}:
      %Equal.sym(Two.Pos, bx, b4, e1) : Ord(0n, u, b3, n3, _, nx, b8, n8, b9, n9, done, rx)
      %Equal.sym(Nat, nx, n4, e2) : Ord(0n, u, b3, n3, b4, _, b8, n8, b9, n9, done, rx)
      %Equal.sym(+List<Nat>, rx, rs, e3) : Ord(0n, u, b3, n3, b4, n4, b8, n8, b9, n9, done, _)
      ord_calm(u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, h)
    case Inr{(+e1, +e2)}:
      %Equal.sym(Nat, nx, 0n, e1) : Ord(0n, u, b3, n3, bx, _, b8, n8, b9, n9, done, rx)
      %Equal.sym(+List<Nat>, rx, M.wake(Nat.is_eq(n4, 60n), 4n, rs), e2) : Ord(0n, u, b3, n3, bx, 0n, b8, n8, b9, n9, done, _)
      ord_wake4(Nat.is_eq(n4, 60n), u, b3, n3, b4, n4, b8, n8, b9, n9, done, rs, bx, {==}, h)

def rev_0(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(total(0n, done), 0n), 0n), 1n)) -> Two.Same(Nat.add(total(0n, List.reverse.go(&2, Nat, done, Nil{})), 0n), 1n):
  %Equal.sym(Nat, total(0n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(0n, done), 0n), total_rev(0n, done, Nil{})) : Two.Same(Nat.add(_, 0n), 1n)
  h

def rev_1(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(total(1n, done), 0n), 0n), 1n)) -> Two.Same(Nat.add(total(1n, List.reverse.go(&2, Nat, done, Nil{})), 0n), 1n):
  %Equal.sym(Nat, total(1n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(1n, done), 0n), total_rev(1n, done, Nil{})) : Two.Same(Nat.add(_, 0n), 1n)
  h

def rev_2(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(total(2n, done), 0n), 0n), 1n)) -> Two.Same(Nat.add(total(2n, List.reverse.go(&2, Nat, done, Nil{})), 0n), 1n):
  %Equal.sym(Nat, total(2n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(2n, done), 0n), total_rev(2n, done, Nil{})) : Two.Same(Nat.add(_, 0n), 1n)
  h

def rev_3(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b3, n3, Nat.add(total(3n, done), 0n), 0n)) -> Two.Slot(b3, n3, total(3n, List.reverse.go(&2, Nat, done, Nil{})), 0n):
  %Equal.sym(Nat, total(3n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(3n, done), 0n), total_rev(3n, done, Nil{})) : Two.Slot(b3, n3, _, 0n)
  h

def rev_4(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b4, n4, Nat.add(total(4n, done), 0n), 0n)) -> Two.Slot(b4, n4, total(4n, List.reverse.go(&2, Nat, done, Nil{})), 0n):
  %Equal.sym(Nat, total(4n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(4n, done), 0n), total_rev(4n, done, Nil{})) : Two.Slot(b4, n4, _, 0n)
  h

def rev_8(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b8, n8, Nat.add(total(8n, done), 0n), 0n)) -> Two.Slot(b8, n8, total(8n, List.reverse.go(&2, Nat, done, Nil{})), 0n):
  %Equal.sym(Nat, total(8n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(8n, done), 0n), total_rev(8n, done, Nil{})) : Two.Slot(b8, n8, _, 0n)
  h

def rev_9(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b9, n9, Nat.add(total(9n, done), 0n), 0n)) -> Two.Slot(b9, n9, total(9n, List.reverse.go(&2, Nat, done, Nil{})), 0n):
  %Equal.sym(Nat, total(9n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(9n, done), 0n), total_rev(9n, done, Nil{})) : Two.Slot(b9, n9, _, 0n)
  h

def rev_14(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(Nat.add(total(14n, done), 0n), 0n), 0n)) -> T.Le(Nat.add(total(14n, List.reverse.go(&2, Nat, done, Nil{})), 0n), 0n):
  %Equal.sym(Nat, total(14n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(14n, done), 0n), total_rev(14n, done, Nil{})) : T.Le(Nat.add(_, 0n), 0n)
  h

def rev_len(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(Nat.add(total(15n, done), 0n), 0n), Nat.add(10n, Nat.add(Nat.add(Nat.add(total(3n, done), 0n), 0n), Nat.add(Nat.add(Nat.add(total(4n, done), 0n), 0n), Nat.add(Nat.add(Nat.add(total(8n, done), 0n), 0n), Nat.add(Nat.add(total(9n, done), 0n), 0n))))))) -> T.Le(Nat.add(total(15n, List.reverse.go(&2, Nat, done, Nil{})), 0n), Nat.add(10n, Nat.add(Nat.add(total(3n, List.reverse.go(&2, Nat, done, Nil{})), 0n), Nat.add(Nat.add(total(4n, List.reverse.go(&2, Nat, done, Nil{})), 0n), Nat.add(Nat.add(total(8n, List.reverse.go(&2, Nat, done, Nil{})), 0n), Nat.add(total(9n, List.reverse.go(&2, Nat, done, Nil{})), 0n)))))):
  %Equal.sym(Nat, total(15n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(15n, done), 0n), total_rev(15n, done, Nil{})) : T.Le(Nat.add(_, 0n), Nat.add(10n, Nat.add(Nat.add(total(3n, List.reverse.go(&2, Nat, done, Nil{})), 0n), Nat.add(Nat.add(total(4n, List.reverse.go(&2, Nat, done, Nil{})), 0n), Nat.add(Nat.add(total(8n, List.reverse.go(&2, Nat, done, Nil{})), 0n), Nat.add(total(9n, List.reverse.go(&2, Nat, done, Nil{})), 0n))))))
  %Equal.sym(Nat, total(3n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(3n, done), 0n), total_rev(3n, done, Nil{})) : T.Le(Nat.add(Nat.add(total(15n, done), 0n), 0n), Nat.add(10n, Nat.add(Nat.add(_, 0n), Nat.add(Nat.add(total(4n, List.reverse.go(&2, Nat, done, Nil{})), 0n), Nat.add(Nat.add(total(8n, List.reverse.go(&2, Nat, done, Nil{})), 0n), Nat.add(total(9n, List.reverse.go(&2, Nat, done, Nil{})), 0n))))))
  %Equal.sym(Nat, total(4n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(4n, done), 0n), total_rev(4n, done, Nil{})) : T.Le(Nat.add(Nat.add(total(15n, done), 0n), 0n), Nat.add(10n, Nat.add(Nat.add(Nat.add(total(3n, done), 0n), 0n), Nat.add(Nat.add(_, 0n), Nat.add(Nat.add(total(8n, List.reverse.go(&2, Nat, done, Nil{})), 0n), Nat.add(total(9n, List.reverse.go(&2, Nat, done, Nil{})), 0n))))))
  %Equal.sym(Nat, total(8n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(8n, done), 0n), total_rev(8n, done, Nil{})) : T.Le(Nat.add(Nat.add(total(15n, done), 0n), 0n), Nat.add(10n, Nat.add(Nat.add(Nat.add(total(3n, done), 0n), 0n), Nat.add(Nat.add(Nat.add(total(4n, done), 0n), 0n), Nat.add(Nat.add(_, 0n), Nat.add(total(9n, List.reverse.go(&2, Nat, done, Nil{})), 0n))))))
  %Equal.sym(Nat, total(9n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(9n, done), 0n), total_rev(9n, done, Nil{})) : T.Le(Nat.add(Nat.add(total(15n, done), 0n), 0n), Nat.add(10n, Nat.add(Nat.add(Nat.add(total(3n, done), 0n), 0n), Nat.add(Nat.add(Nat.add(total(4n, done), 0n), 0n), Nat.add(Nat.add(Nat.add(total(8n, done), 0n), 0n), Nat.add(_, 0n))))))
  h

def rev_left(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(r, Nat.add(Nat.add(total(15n, done), 0n), Nat.add(Nat.add(total(0n, done), 0n), Nat.add(Nat.add(total(1n, done), 0n), Nat.add(total(2n, done), 0n))))), u)) -> T.Le(Nat.add(r, Nat.add(total(15n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(0n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(1n, List.reverse.go(&2, Nat, done, Nil{})), total(2n, List.reverse.go(&2, Nat, done, Nil{})))))), u):
  %Equal.sym(Nat, total(15n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(15n, done), 0n), total_rev(15n, done, Nil{})) : T.Le(Nat.add(r, Nat.add(_, Nat.add(total(0n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(1n, List.reverse.go(&2, Nat, done, Nil{})), total(2n, List.reverse.go(&2, Nat, done, Nil{})))))), u)
  %Equal.sym(Nat, total(0n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(0n, done), 0n), total_rev(0n, done, Nil{})) : T.Le(Nat.add(r, Nat.add(Nat.add(total(15n, done), 0n), Nat.add(_, Nat.add(total(1n, List.reverse.go(&2, Nat, done, Nil{})), total(2n, List.reverse.go(&2, Nat, done, Nil{})))))), u)
  %Equal.sym(Nat, total(1n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(1n, done), 0n), total_rev(1n, done, Nil{})) : T.Le(Nat.add(r, Nat.add(Nat.add(total(15n, done), 0n), Nat.add(Nat.add(total(0n, done), 0n), Nat.add(_, total(2n, List.reverse.go(&2, Nat, done, Nil{})))))), u)
  %Equal.sym(Nat, total(2n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(2n, done), 0n), total_rev(2n, done, Nil{})) : T.Le(Nat.add(r, Nat.add(Nat.add(total(15n, done), 0n), Nat.add(Nat.add(total(0n, done), 0n), Nat.add(Nat.add(total(1n, done), 0n), _)))), u)
  h

# The next tick starts from the order that the last one left.
def ord_over(+u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +done: +List<Nat>, +h: Ord(0n, u, b3, n3, b4, n4, b8, n8, b9, n9, done, Nil{})) -> Ord(1n, 56n, b3, n3, b4, n4, b8, n8, b9, n9, Nil{}, List.reverse.go(&2, Nat, done, Nil{})):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  +fourteen = {T.lin(T.Claim{T.V{0n}, T.K{14n}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{12n}}}, T.Claim{T.Plus{T.K{0n}, T.V{1n}}, T.K{1n}}, T.Claim{T.Plus{T.K{0n}, T.V{2n}}, T.K{1n}}], [total(15n, done), total(8n, done), total(9n, done)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{12n}}}, [T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.K{0n}, T.V{3n}}, T.Plus{T.Plus{T.K{0n}, T.V{4n}}, T.Plus{T.Plus{T.K{0n}, T.V{1n}}, T.Plus{T.K{0n}, T.V{2n}}}}}}}, T.Claim{T.Plus{T.K{0n}, T.V{3n}}, T.K{1n}}, T.Claim{T.Plus{T.K{0n}, T.V{4n}}, T.K{1n}}], [total(15n, done), total(8n, done), total(9n, done), total(3n, done), total(4n, done)], (hlen, (Two.slot_most(b3, n3, 0n, total(3n, done), h3), (Two.slot_most(b4, n4, 0n, total(4n, done), h4), Unit{}))), {==}) : T.Le(total(15n, done), Nat.add(Nat.add(total(8n, done), total(9n, done)), 12n))}, (Two.slot_most(b8, n8, 0n, total(8n, done), h8), (Two.slot_most(b9, n9, 0n, total(9n, done), h9), Unit{}))), {==}) : T.Le(total(15n, done), 14n)}
  (rev_0(1n, 56n, b3, n3, b4, n4, b8, n8, b9, n9, done, Nil{}, Two.turn_over(total(0n, done), h0)), (rev_1(1n, 56n, b3, n3, b4, n4, b8, n8, b9, n9, done, Nil{}, Two.turn_over(total(1n, done), h1)), (rev_2(1n, 56n, b3, n3, b4, n4, b8, n8, b9, n9, done, Nil{}, Two.turn_over(total(2n, done), h2)), (rev_3(1n, 56n, b3, n3, b4, n4, b8, n8, b9, n9, done, Nil{}, Two.slot_over(b3, n3, total(3n, done), h3)), (rev_4(1n, 56n, b3, n3, b4, n4, b8, n8, b9, n9, done, Nil{}, Two.slot_over(b4, n4, total(4n, done), h4)), (rev_8(1n, 56n, b3, n3, b4, n4, b8, n8, b9, n9, done, Nil{}, Two.slot_over(b8, n8, total(8n, done), h8)), (rev_9(1n, 56n, b3, n3, b4, n4, b8, n8, b9, n9, done, Nil{}, Two.slot_over(b9, n9, total(9n, done), h9)), (rev_14(1n, 56n, b3, n3, b4, n4, b8, n8, b9, n9, done, Nil{}, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.K{0n}}, T.K{0n}}, [T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.K{0n}}], [total(14n, done)], (h14, Unit{}), {==})), (rev_len(1n, 56n, b3, n3, b4, n4, b8, n8, b9, n9, done, Nil{}, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.K{0n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.K{0n}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.K{0n}}, T.K{0n}}, T.Plus{T.Plus{T.Plus{T.V{3n}, T.K{0n}}, T.K{0n}}, T.Plus{T.Plus{T.V{4n}, T.K{0n}}, T.K{0n}}}}}}}, [T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.K{0n}, T.V{1n}}, T.Plus{T.Plus{T.K{0n}, T.V{2n}}, T.Plus{T.Plus{T.K{0n}, T.V{3n}}, T.Plus{T.K{0n}, T.V{4n}}}}}}}], [total(15n, done), total(3n, done), total(4n, done), total(8n, done), total(9n, done)], (hlen, Unit{}), {==})), rev_left(1n, 56n, b3, n3, b4, n4, b8, n8, b9, n9, done, Nil{}, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.Plus{T.Plus{T.V{2n}, T.K{0n}}, T.Plus{T.V{3n}, T.K{0n}}}}}}, T.K{56n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{16n}}, T.Claim{T.Plus{T.K{0n}, T.V{3n}}, T.K{1n}}], [total(15n, done), total(0n, done), total(1n, done), total(2n, done)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{16n}}, [T.Claim{T.V{0n}, T.K{14n}}, T.Claim{T.Plus{T.K{0n}, T.V{1n}}, T.K{1n}}, T.Claim{T.Plus{T.K{0n}, T.V{2n}}, T.K{1n}}], [total(15n, done), total(0n, done), total(1n, done)], (fourteen, (Two.same_l(Nat.add(0n, total(0n, done)), 1n, h0), (Two.same_l(Nat.add(0n, total(1n, done)), 1n, h1), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(total(15n, done), total(0n, done)), total(1n, done)), 16n)}, (Two.same_l(Nat.add(0n, total(2n, done)), 1n, h2), Unit{})), {==})))))))))))

# At a tick's start nobody had a turn: at most fourteen entries wait, and the fuel is ample.
def ord_full(+r: Nat, +u: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +b9: Two.Pos, +n9: Nat, +rs: +List<Nat>, +h: Ord(r, u, b3, n3, b4, n4, b8, n8, b9, n9, Nil{}, rs)) -> Ord(1n, 56n, b3, n3, b4, n4, b8, n8, b9, n9, Nil{}, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h8, +r5) = r4
  (+h9, +r6) = r5
  (+h14, +r7) = r6
  (+hlen, +hleft) = r7
  +fourteen = {T.lin(T.Claim{T.V{0n}, T.K{14n}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{12n}}}, T.Claim{T.Plus{T.V{1n}, T.K{0n}}, T.K{1n}}, T.Claim{T.Plus{T.V{2n}, T.K{0n}}, T.K{1n}}], [total(15n, rs), total(8n, rs), total(9n, rs)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{12n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{3n}, T.K{0n}}, T.Plus{T.Plus{T.V{4n}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.Plus{T.V{2n}, T.K{0n}}}}}}}, T.Claim{T.Plus{T.V{3n}, T.K{0n}}, T.K{1n}}, T.Claim{T.Plus{T.V{4n}, T.K{0n}}, T.K{1n}}], [total(15n, rs), total(8n, rs), total(9n, rs), total(3n, rs), total(4n, rs)], (hlen, (Two.slot_most(b3, n3, total(3n, rs), 0n, h3), (Two.slot_most(b4, n4, total(4n, rs), 0n, h4), Unit{}))), {==}) : T.Le(total(15n, rs), Nat.add(Nat.add(total(8n, rs), total(9n, rs)), 12n))}, (Two.slot_most(b8, n8, total(8n, rs), 0n, h8), (Two.slot_most(b9, n9, total(9n, rs), 0n, h9), Unit{}))), {==}) : T.Le(total(15n, rs), 14n)}
  (h0, (h1, (h2, (h3, (h4, (h8, (h9, (h14, (hlen, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.V{3n}}}}}, T.K{56n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{16n}}, T.Claim{T.Plus{T.V{3n}, T.K{0n}}, T.K{1n}}], [total(15n, rs), total(0n, rs), total(1n, rs), total(2n, rs)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{16n}}, [T.Claim{T.V{0n}, T.K{14n}}, T.Claim{T.Plus{T.V{1n}, T.K{0n}}, T.K{1n}}, T.Claim{T.Plus{T.V{2n}, T.K{0n}}, T.K{1n}}], [total(15n, rs), total(0n, rs), total(1n, rs)], (fourteen, (Two.same_l(Nat.add(total(0n, rs), 0n), 1n, h0), (Two.same_l(Nat.add(total(1n, rs), 0n), 1n, h1), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(total(15n, rs), total(0n, rs)), total(1n, rs)), 16n)}, (Two.same_l(Nat.add(total(2n, rs), 0n), 1n, h2), Unit{})), {==}))))))))))

# A feed puts an item on belt 8 or 9.

def ord_in8(+b8: Two.Pos, +n8: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b9: Two.Pos, +n9: Nat, +rs: +List<Nat>, +bx: Two.Pos, +h: Ord(1n, 56n, b3, n3, b4, n4, b8, n8, b9, n9, Nil{}, rs)) -> Ord(1n, 56n, b3, n3, b4, n4, bx, 0n, b9, n9, Nil{}, M.wake(Nat.is_eq(n8, 60n), 8n, rs)):
  ord_full(0n, 56n, b3, n3, b4, n4, bx, 0n, b9, n9, M.wake(Nat.is_eq(n8, 60n), 8n, rs), ord_wake8(Nat.is_eq(n8, 60n), 56n, b3, n3, b4, n4, b8, n8, b9, n9, Nil{}, rs, bx, {==}, h))

def ord_in9(+b9: Two.Pos, +n9: Nat, +b3: Two.Pos, +n3: Nat, +b4: Two.Pos, +n4: Nat, +b8: Two.Pos, +n8: Nat, +rs: +List<Nat>, +bx: Two.Pos, +h: Ord(1n, 56n, b3, n3, b4, n4, b8, n8, b9, n9, Nil{}, rs)) -> Ord(1n, 56n, b3, n3, b4, n4, b8, n8, bx, 0n, Nil{}, M.wake(Nat.is_eq(n9, 60n), 9n, rs)):
  ord_full(0n, 56n, b3, n3, b4, n4, b8, n8, bx, 0n, M.wake(Nat.is_eq(n9, 60n), 9n, rs), ord_wake9(Nat.is_eq(n9, 60n), 56n, b3, n3, b4, n4, b8, n8, b9, n9, Nil{}, rs, bx, {==}, h))
