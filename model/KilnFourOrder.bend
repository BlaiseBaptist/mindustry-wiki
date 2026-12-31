import Base
import ./Arith.bend as A
import ./Machine.bend as M
import ./Timing.bend as T
import ./TwoRuns.bend as Two

# The update order of the 6x4 with four kilns, counted: in a tick each kiln has one turn, a
# belt has one or is asleep and empty, no foreign entry comes up, and the fuel lasts.
# Written by explore/metaglass/four/count.py.


# ---- The update order, counted ----

# What an entry i counts: k below 15, that it is k; 15, that it is none of the print's; 16, one.
def wt(k: Nat, +i: Nat) -> Nat:
  match k:
    case 15n:
      M.ones(Nat.is_lt(14n, i))
    case 16n:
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
def Ord(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +todo: +List<Nat>) -> Data:
  M.Both(Two.Same(Nat.add(total(0n, todo), total(0n, done)), 1n), M.Both(Two.Same(Nat.add(total(1n, todo), total(1n, done)), 1n), M.Both(Two.Same(Nat.add(total(2n, todo), total(2n, done)), 1n), M.Both(Two.Same(Nat.add(total(3n, todo), total(3n, done)), 1n), M.Both(Two.Slot(b4, n4, total(4n, todo), total(4n, done)), M.Both(Two.Slot(b5, n5, total(5n, todo), total(5n, done)), M.Both(Two.Slot(b6, n6, total(6n, todo), total(6n, done)), M.Both(Two.Slot(b7, n7, total(7n, todo), total(7n, done)), M.Both(T.Le(Nat.add(total(15n, todo), total(15n, done)), 0n), M.Both(T.Le(Nat.add(total(16n, todo), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(total(4n, todo), total(4n, done)), Nat.add(Nat.add(total(5n, todo), total(5n, done)), Nat.add(Nat.add(total(6n, todo), total(6n, done)), Nat.add(total(7n, todo), total(7n, done))))))), T.Le(Nat.add(r, Nat.add(total(16n, todo), Nat.add(total(0n, todo), Nat.add(total(1n, todo), Nat.add(total(2n, todo), total(3n, todo)))))), u)))))))))))

def ord_turn0(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 0n <> rs)) -> Ord(1n, u, b4, n4, b5, n5, b6, n6, b7, n7, 0n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  (Two.turn_one(total(0n, rs), total(0n, done), h0), (h1, (h2, (h3, (h4, (h5, (h6, (h7, (h15, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(16n, rs), total(16n, done), total(4n, rs), total(4n, done), total(5n, rs), total(5n, done), total(6n, rs), total(6n, done), total(7n, rs), total(7n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.Plus{T.K{1n}, T.V{1n}}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.K{1n}, T.V{5n}}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==})))))))))))

def ord_turn1(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 1n <> rs)) -> Ord(1n, u, b4, n4, b5, n5, b6, n6, b7, n7, 1n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  (h0, (Two.turn_one(total(1n, rs), total(1n, done), h1), (h2, (h3, (h4, (h5, (h6, (h7, (h15, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(16n, rs), total(16n, done), total(4n, rs), total(4n, done), total(5n, rs), total(5n, done), total(6n, rs), total(6n, done), total(7n, rs), total(7n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.K{1n}, T.V{5n}}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==})))))))))))

def ord_turn2(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 2n <> rs)) -> Ord(1n, u, b4, n4, b5, n5, b6, n6, b7, n7, 2n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  (h0, (h1, (Two.turn_one(total(2n, rs), total(2n, done), h2), (h3, (h4, (h5, (h6, (h7, (h15, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(16n, rs), total(16n, done), total(4n, rs), total(4n, done), total(5n, rs), total(5n, done), total(6n, rs), total(6n, done), total(7n, rs), total(7n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.Plus{T.K{1n}, T.V{3n}}, T.V{4n}}}}}}, T.Plus{T.K{1n}, T.V{5n}}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==})))))))))))

def ord_turn3(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 3n <> rs)) -> Ord(1n, u, b4, n4, b5, n5, b6, n6, b7, n7, 3n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  (h0, (h1, (h2, (Two.turn_one(total(3n, rs), total(3n, done), h3), (h4, (h5, (h6, (h7, (h15, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(16n, rs), total(16n, done), total(4n, rs), total(4n, done), total(5n, rs), total(5n, done), total(6n, rs), total(6n, done), total(7n, rs), total(7n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.Plus{T.K{1n}, T.V{4n}}}}}}}, T.Plus{T.K{1n}, T.V{5n}}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==})))))))))))

def ord_turn4(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +bx: Two.Pos, +nx: Nat, +ok: M.No(Nat.is_eq(nx, 60n)), +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 4n <> rs)) -> Ord(0n, u, bx, nx, b5, n5, b6, n6, b7, n7, 4n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  (h0, (h1, (h2, (h3, (Two.slot_turn(b4, n4, total(4n, rs), total(4n, done), bx, nx, ok, h4), (h5, (h6, (h7, (h15, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.Plus{T.K{1n}, T.V{3n}}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(16n, rs), total(16n, done), total(4n, rs), total(4n, done), total(5n, rs), total(5n, done), total(6n, rs), total(6n, done), total(7n, rs), total(7n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.K{1n}, T.V{5n}}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==})))))))))))

def ord_turn5(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +bx: Two.Pos, +nx: Nat, +ok: M.No(Nat.is_eq(nx, 60n)), +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 5n <> rs)) -> Ord(0n, u, b4, n4, bx, nx, b6, n6, b7, n7, 5n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  (h0, (h1, (h2, (h3, (h4, (Two.slot_turn(b5, n5, total(5n, rs), total(5n, done), bx, nx, ok, h5), (h6, (h7, (h15, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.Plus{T.K{1n}, T.V{5n}}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{4n}}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(16n, rs), total(16n, done), total(4n, rs), total(4n, done), total(5n, rs), total(5n, done), total(6n, rs), total(6n, done), total(7n, rs), total(7n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.K{1n}, T.V{5n}}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==})))))))))))

def ord_turn6(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +bx: Two.Pos, +nx: Nat, +ok: M.No(Nat.is_eq(nx, 60n)), +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 6n <> rs)) -> Ord(0n, u, b4, n4, b5, n5, bx, nx, b7, n7, 6n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  (h0, (h1, (h2, (h3, (h4, (h5, (Two.slot_turn(b6, n6, total(6n, rs), total(6n, done), bx, nx, ok, h6), (h7, (h15, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.Plus{T.K{1n}, T.V{7n}}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{6n}}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(16n, rs), total(16n, done), total(4n, rs), total(4n, done), total(5n, rs), total(5n, done), total(6n, rs), total(6n, done), total(7n, rs), total(7n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.K{1n}, T.V{5n}}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==})))))))))))

def ord_turn7(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +bx: Two.Pos, +nx: Nat, +ok: M.No(Nat.is_eq(nx, 60n)), +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 7n <> rs)) -> Ord(0n, u, b4, n4, b5, n5, b6, n6, bx, nx, 7n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  (h0, (h1, (h2, (h3, (h4, (h5, (h6, (Two.slot_turn(b7, n7, total(7n, rs), total(7n, done), bx, nx, ok, h7), (h15, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.Plus{T.K{1n}, T.V{9n}}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.Plus{T.K{1n}, T.V{8n}}, T.V{9n}}}}}}}], [total(16n, rs), total(16n, done), total(4n, rs), total(4n, done), total(5n, rs), total(5n, done), total(6n, rs), total(6n, done), total(7n, rs), total(7n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.K{1n}, T.V{5n}}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==})))))))))))

def ord_turn8(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 8n <> rs)) -> Ord(0n, u, b4, n4, b5, n5, b6, n6, b7, n7, 8n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  (h0, (h1, (h2, (h3, (h4, (h5, (h6, (h7, (h15, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(16n, rs), total(16n, done), total(4n, rs), total(4n, done), total(5n, rs), total(5n, done), total(6n, rs), total(6n, done), total(7n, rs), total(7n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.K{1n}, T.V{5n}}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==})))))))))))

def ord_turn9(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 9n <> rs)) -> Ord(0n, u, b4, n4, b5, n5, b6, n6, b7, n7, 9n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  (h0, (h1, (h2, (h3, (h4, (h5, (h6, (h7, (h15, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(16n, rs), total(16n, done), total(4n, rs), total(4n, done), total(5n, rs), total(5n, done), total(6n, rs), total(6n, done), total(7n, rs), total(7n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.K{1n}, T.V{5n}}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==})))))))))))

def ord_turn10(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 10n <> rs)) -> Ord(0n, u, b4, n4, b5, n5, b6, n6, b7, n7, 10n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  (h0, (h1, (h2, (h3, (h4, (h5, (h6, (h7, (h15, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(16n, rs), total(16n, done), total(4n, rs), total(4n, done), total(5n, rs), total(5n, done), total(6n, rs), total(6n, done), total(7n, rs), total(7n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.K{1n}, T.V{5n}}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==})))))))))))

def ord_turn11(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 11n <> rs)) -> Ord(0n, u, b4, n4, b5, n5, b6, n6, b7, n7, 11n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  (h0, (h1, (h2, (h3, (h4, (h5, (h6, (h7, (h15, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(16n, rs), total(16n, done), total(4n, rs), total(4n, done), total(5n, rs), total(5n, done), total(6n, rs), total(6n, done), total(7n, rs), total(7n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.K{1n}, T.V{5n}}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==})))))))))))

def ord_turn12(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 12n <> rs)) -> Ord(0n, u, b4, n4, b5, n5, b6, n6, b7, n7, 12n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  (h0, (h1, (h2, (h3, (h4, (h5, (h6, (h7, (h15, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(16n, rs), total(16n, done), total(4n, rs), total(4n, done), total(5n, rs), total(5n, done), total(6n, rs), total(6n, done), total(7n, rs), total(7n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.K{1n}, T.V{5n}}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==})))))))))))

def ord_turn13(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 13n <> rs)) -> Ord(0n, u, b4, n4, b5, n5, b6, n6, b7, n7, 13n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  (h0, (h1, (h2, (h3, (h4, (h5, (h6, (h7, (h15, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(16n, rs), total(16n, done), total(4n, rs), total(4n, done), total(5n, rs), total(5n, done), total(6n, rs), total(6n, done), total(7n, rs), total(7n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.K{1n}, T.V{5n}}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==})))))))))))

def ord_turn14(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 14n <> rs)) -> Ord(0n, u, b4, n4, b5, n5, b6, n6, b7, n7, 14n <> done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  (h0, (h1, (h2, (h3, (h4, (h5, (h6, (h7, (h15, (T.lin(T.Claim{T.Plus{T.V{0n}, T.Plus{T.K{1n}, T.V{1n}}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(16n, rs), total(16n, done), total(4n, rs), total(4n, done), total(5n, rs), total(5n, done), total(6n, rs), total(6n, done), total(7n, rs), total(7n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.K{1n}, T.V{5n}}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==})))))))))))

def swap_0(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(total(0n, rs), total(0n, done)), 1n)) -> Two.Same(Nat.add(total(0n, M.swap(rs)), total(0n, done)), 1n):
  %total_swap(0n, rs) : Two.Same(Nat.add(_, total(0n, done)), 1n)
  h

def swap_1(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(total(1n, rs), total(1n, done)), 1n)) -> Two.Same(Nat.add(total(1n, M.swap(rs)), total(1n, done)), 1n):
  %total_swap(1n, rs) : Two.Same(Nat.add(_, total(1n, done)), 1n)
  h

def swap_2(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(total(2n, rs), total(2n, done)), 1n)) -> Two.Same(Nat.add(total(2n, M.swap(rs)), total(2n, done)), 1n):
  %total_swap(2n, rs) : Two.Same(Nat.add(_, total(2n, done)), 1n)
  h

def swap_3(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(total(3n, rs), total(3n, done)), 1n)) -> Two.Same(Nat.add(total(3n, M.swap(rs)), total(3n, done)), 1n):
  %total_swap(3n, rs) : Two.Same(Nat.add(_, total(3n, done)), 1n)
  h

def swap_4(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b4, n4, total(4n, rs), total(4n, done))) -> Two.Slot(b4, n4, total(4n, M.swap(rs)), total(4n, done)):
  %total_swap(4n, rs) : Two.Slot(b4, n4, _, total(4n, done))
  h

def swap_5(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b5, n5, total(5n, rs), total(5n, done))) -> Two.Slot(b5, n5, total(5n, M.swap(rs)), total(5n, done)):
  %total_swap(5n, rs) : Two.Slot(b5, n5, _, total(5n, done))
  h

def swap_6(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b6, n6, total(6n, rs), total(6n, done))) -> Two.Slot(b6, n6, total(6n, M.swap(rs)), total(6n, done)):
  %total_swap(6n, rs) : Two.Slot(b6, n6, _, total(6n, done))
  h

def swap_7(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b7, n7, total(7n, rs), total(7n, done))) -> Two.Slot(b7, n7, total(7n, M.swap(rs)), total(7n, done)):
  %total_swap(7n, rs) : Two.Slot(b7, n7, _, total(7n, done))
  h

def swap_15(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(total(15n, rs), total(15n, done)), 0n)) -> T.Le(Nat.add(total(15n, M.swap(rs)), total(15n, done)), 0n):
  %total_swap(15n, rs) : T.Le(Nat.add(_, total(15n, done)), 0n)
  h

def swap_len(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(total(16n, rs), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(total(4n, rs), total(4n, done)), Nat.add(Nat.add(total(5n, rs), total(5n, done)), Nat.add(Nat.add(total(6n, rs), total(6n, done)), Nat.add(total(7n, rs), total(7n, done)))))))) -> T.Le(Nat.add(total(16n, M.swap(rs)), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(total(4n, M.swap(rs)), total(4n, done)), Nat.add(Nat.add(total(5n, M.swap(rs)), total(5n, done)), Nat.add(Nat.add(total(6n, M.swap(rs)), total(6n, done)), Nat.add(total(7n, M.swap(rs)), total(7n, done))))))):
  %total_swap(16n, rs) : T.Le(Nat.add(_, total(16n, done)), Nat.add(10n, Nat.add(Nat.add(total(4n, M.swap(rs)), total(4n, done)), Nat.add(Nat.add(total(5n, M.swap(rs)), total(5n, done)), Nat.add(Nat.add(total(6n, M.swap(rs)), total(6n, done)), Nat.add(total(7n, M.swap(rs)), total(7n, done)))))))
  %total_swap(4n, rs) : T.Le(Nat.add(total(16n, rs), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(_, total(4n, done)), Nat.add(Nat.add(total(5n, M.swap(rs)), total(5n, done)), Nat.add(Nat.add(total(6n, M.swap(rs)), total(6n, done)), Nat.add(total(7n, M.swap(rs)), total(7n, done)))))))
  %total_swap(5n, rs) : T.Le(Nat.add(total(16n, rs), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(total(4n, rs), total(4n, done)), Nat.add(Nat.add(_, total(5n, done)), Nat.add(Nat.add(total(6n, M.swap(rs)), total(6n, done)), Nat.add(total(7n, M.swap(rs)), total(7n, done)))))))
  %total_swap(6n, rs) : T.Le(Nat.add(total(16n, rs), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(total(4n, rs), total(4n, done)), Nat.add(Nat.add(total(5n, rs), total(5n, done)), Nat.add(Nat.add(_, total(6n, done)), Nat.add(total(7n, M.swap(rs)), total(7n, done)))))))
  %total_swap(7n, rs) : T.Le(Nat.add(total(16n, rs), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(total(4n, rs), total(4n, done)), Nat.add(Nat.add(total(5n, rs), total(5n, done)), Nat.add(Nat.add(total(6n, rs), total(6n, done)), Nat.add(_, total(7n, done)))))))
  h

def swap_left(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(r, Nat.add(total(16n, rs), Nat.add(total(0n, rs), Nat.add(total(1n, rs), Nat.add(total(2n, rs), total(3n, rs)))))), u)) -> T.Le(Nat.add(r, Nat.add(total(16n, M.swap(rs)), Nat.add(total(0n, M.swap(rs)), Nat.add(total(1n, M.swap(rs)), Nat.add(total(2n, M.swap(rs)), total(3n, M.swap(rs))))))), u):
  %total_swap(16n, rs) : T.Le(Nat.add(r, Nat.add(_, Nat.add(total(0n, M.swap(rs)), Nat.add(total(1n, M.swap(rs)), Nat.add(total(2n, M.swap(rs)), total(3n, M.swap(rs))))))), u)
  %total_swap(0n, rs) : T.Le(Nat.add(r, Nat.add(total(16n, rs), Nat.add(_, Nat.add(total(1n, M.swap(rs)), Nat.add(total(2n, M.swap(rs)), total(3n, M.swap(rs))))))), u)
  %total_swap(1n, rs) : T.Le(Nat.add(r, Nat.add(total(16n, rs), Nat.add(total(0n, rs), Nat.add(_, Nat.add(total(2n, M.swap(rs)), total(3n, M.swap(rs))))))), u)
  %total_swap(2n, rs) : T.Le(Nat.add(r, Nat.add(total(16n, rs), Nat.add(total(0n, rs), Nat.add(total(1n, rs), Nat.add(_, total(3n, M.swap(rs))))))), u)
  %total_swap(3n, rs) : T.Le(Nat.add(r, Nat.add(total(16n, rs), Nat.add(total(0n, rs), Nat.add(total(1n, rs), Nat.add(total(2n, rs), _))))), u)
  h

def ord_swap(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(r, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs)) -> Ord(r, u, b4, n4, b5, n5, b6, n6, b7, n7, done, M.swap(rs)):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  (swap_0(r, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, h0), (swap_1(r, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, h1), (swap_2(r, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, h2), (swap_3(r, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, h3), (swap_4(r, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, h4), (swap_5(r, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, h5), (swap_6(r, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, h6), (swap_7(r, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, h7), (swap_15(r, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, h15), (swap_len(r, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, hlen), swap_left(r, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, hleft)))))))))))

def ord_sleep4(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +nx: Nat, +ok: M.Yes(Nat.is_eq(nx, 60n)), +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 4n <> rs)) -> Ord(0n, u, Two.P0{}, nx, b5, n5, b6, n6, b7, n7, done, M.swap(rs)):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  ord_swap(0n, u, Two.P0{}, nx, b5, n5, b6, n6, b7, n7, done, rs, (h0, (h1, (h2, (h3, (Two.slot_sleep(b4, n4, total(4n, rs), total(4n, done), nx, ok, h4), (h5, (h6, (h7, (h15, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(16n, rs), total(16n, done), total(4n, rs), total(4n, done), total(5n, rs), total(5n, done), total(6n, rs), total(6n, done), total(7n, rs), total(7n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.K{1n}, T.V{5n}}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==}))))))))))))

def ord_sleep5(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +nx: Nat, +ok: M.Yes(Nat.is_eq(nx, 60n)), +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 5n <> rs)) -> Ord(0n, u, b4, n4, Two.P0{}, nx, b6, n6, b7, n7, done, M.swap(rs)):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  ord_swap(0n, u, b4, n4, Two.P0{}, nx, b6, n6, b7, n7, done, rs, (h0, (h1, (h2, (h3, (h4, (Two.slot_sleep(b5, n5, total(5n, rs), total(5n, done), nx, ok, h5), (h6, (h7, (h15, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{4n}}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(16n, rs), total(16n, done), total(4n, rs), total(4n, done), total(5n, rs), total(5n, done), total(6n, rs), total(6n, done), total(7n, rs), total(7n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.K{1n}, T.V{5n}}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==}))))))))))))

def ord_sleep6(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +nx: Nat, +ok: M.Yes(Nat.is_eq(nx, 60n)), +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 6n <> rs)) -> Ord(0n, u, b4, n4, b5, n5, Two.P0{}, nx, b7, n7, done, M.swap(rs)):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  ord_swap(0n, u, b4, n4, b5, n5, Two.P0{}, nx, b7, n7, done, rs, (h0, (h1, (h2, (h3, (h4, (h5, (Two.slot_sleep(b6, n6, total(6n, rs), total(6n, done), nx, ok, h6), (h7, (h15, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{6n}}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(16n, rs), total(16n, done), total(4n, rs), total(4n, done), total(5n, rs), total(5n, done), total(6n, rs), total(6n, done), total(7n, rs), total(7n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.K{1n}, T.V{5n}}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==}))))))))))))

def ord_sleep7(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +nx: Nat, +ok: M.Yes(Nat.is_eq(nx, 60n)), +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 7n <> rs)) -> Ord(0n, u, b4, n4, b5, n5, b6, n6, Two.P0{}, nx, done, M.swap(rs)):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  ord_swap(0n, u, b4, n4, b5, n5, b6, n6, Two.P0{}, nx, done, rs, (h0, (h1, (h2, (h3, (h4, (h5, (h6, (Two.slot_sleep(b7, n7, total(7n, rs), total(7n, done), nx, ok, h7), (h15, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.Plus{T.K{1n}, T.V{8n}}, T.V{9n}}}}}}}], [total(16n, rs), total(16n, done), total(4n, rs), total(4n, done), total(5n, rs), total(5n, done), total(6n, rs), total(6n, done), total(7n, rs), total(7n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.K{1n}, T.V{5n}}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==}))))))))))))

def ord_sleep11(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 11n <> rs)) -> Ord(0n, u, b4, n4, b5, n5, b6, n6, b7, n7, done, M.swap(rs)):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  ord_swap(0n, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, (h0, (h1, (h2, (h3, (h4, (h5, (h6, (h7, (h15, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(16n, rs), total(16n, done), total(4n, rs), total(4n, done), total(5n, rs), total(5n, done), total(6n, rs), total(6n, done), total(7n, rs), total(7n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.K{1n}, T.V{5n}}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==}))))))))))))

def ord_sleep12(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 12n <> rs)) -> Ord(0n, u, b4, n4, b5, n5, b6, n6, b7, n7, done, M.swap(rs)):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  ord_swap(0n, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, (h0, (h1, (h2, (h3, (h4, (h5, (h6, (h7, (h15, (T.lin(T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(16n, rs), total(16n, done), total(4n, rs), total(4n, done), total(5n, rs), total(5n, done), total(6n, rs), total(6n, done), total(7n, rs), total(7n, done)], (hlen, Unit{}), {==}), T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.Plus{T.K{1n}, T.V{5n}}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==}))))))))))))

def ord_first0(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 0n <> rs)) -> T.Le(total(0n, done), 0n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  Two.first_one(total(0n, rs), total(0n, done), h0)

def ord_low0(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(r, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs)) -> T.Le(total(0n, done), 1n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  T.lin(T.Claim{T.V{0n}, T.K{1n}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.K{1n}}], [total(0n, done), total(0n, rs)], (Two.same_l(Nat.add(total(0n, rs), total(0n, done)), 1n, h0), Unit{}), {==})

def ord_first1(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 1n <> rs)) -> T.Le(total(1n, done), 0n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  Two.first_one(total(1n, rs), total(1n, done), h1)

def ord_low1(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(r, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs)) -> T.Le(total(1n, done), 1n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  T.lin(T.Claim{T.V{0n}, T.K{1n}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.K{1n}}], [total(1n, done), total(1n, rs)], (Two.same_l(Nat.add(total(1n, rs), total(1n, done)), 1n, h1), Unit{}), {==})

def ord_first2(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 2n <> rs)) -> T.Le(total(2n, done), 0n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  Two.first_one(total(2n, rs), total(2n, done), h2)

def ord_low2(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(r, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs)) -> T.Le(total(2n, done), 1n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  T.lin(T.Claim{T.V{0n}, T.K{1n}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.K{1n}}], [total(2n, done), total(2n, rs)], (Two.same_l(Nat.add(total(2n, rs), total(2n, done)), 1n, h2), Unit{}), {==})

def ord_first3(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 3n <> rs)) -> T.Le(total(3n, done), 0n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  Two.first_one(total(3n, rs), total(3n, done), h3)

def ord_low3(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(r, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs)) -> T.Le(total(3n, done), 1n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  T.lin(T.Claim{T.V{0n}, T.K{1n}}, [T.Claim{T.Plus{T.V{1n}, T.V{0n}}, T.K{1n}}], [total(3n, done), total(3n, rs)], (Two.same_l(Nat.add(total(3n, rs), total(3n, done)), 1n, h3), Unit{}), {==})

def ord_first4(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 4n <> rs)) -> T.Le(total(4n, done), 0n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  Two.first_turn(b4, n4, total(4n, rs), total(4n, done), h4)

def ord_low4(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(r, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs)) -> T.Le(total(4n, done), 1n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  Two.slot_low(b4, n4, total(4n, rs), total(4n, done), h4)

def ord_first5(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 5n <> rs)) -> T.Le(total(5n, done), 0n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  Two.first_turn(b5, n5, total(5n, rs), total(5n, done), h5)

def ord_low5(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(r, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs)) -> T.Le(total(5n, done), 1n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  Two.slot_low(b5, n5, total(5n, rs), total(5n, done), h5)

def ord_first6(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 6n <> rs)) -> T.Le(total(6n, done), 0n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  Two.first_turn(b6, n6, total(6n, rs), total(6n, done), h6)

def ord_low6(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(r, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs)) -> T.Le(total(6n, done), 1n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  Two.slot_low(b6, n6, total(6n, rs), total(6n, done), h6)

def ord_first7(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(0n, 1n+u, b4, n4, b5, n5, b6, n6, b7, n7, done, 7n <> rs)) -> T.Le(total(7n, done), 0n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  Two.first_turn(b7, n7, total(7n, rs), total(7n, done), h7)

def ord_low7(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(r, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs)) -> T.Le(total(7n, done), 1n):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  Two.slot_low(b7, n7, total(7n, rs), total(7n, done), h7)

def ord_none(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +j: Nat, +h: Ord(0n, u, b4, n4, b5, n5, b6, n6, b7, n7, done, (15n+j) <> rs)) -> Empty:
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  M.clash(h15)

def end4_0(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(0n, 4n), total(0n, rs)), total(0n, done)), 1n)) -> Two.Same(Nat.add(total(0n, List.append(&2, Nat, rs, [4n])), total(0n, done)), 1n):
  %total_end(0n, rs, 4n) : Two.Same(Nat.add(_, total(0n, done)), 1n)
  h

def end4_1(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(1n, 4n), total(1n, rs)), total(1n, done)), 1n)) -> Two.Same(Nat.add(total(1n, List.append(&2, Nat, rs, [4n])), total(1n, done)), 1n):
  %total_end(1n, rs, 4n) : Two.Same(Nat.add(_, total(1n, done)), 1n)
  h

def end4_2(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(2n, 4n), total(2n, rs)), total(2n, done)), 1n)) -> Two.Same(Nat.add(total(2n, List.append(&2, Nat, rs, [4n])), total(2n, done)), 1n):
  %total_end(2n, rs, 4n) : Two.Same(Nat.add(_, total(2n, done)), 1n)
  h

def end4_3(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(3n, 4n), total(3n, rs)), total(3n, done)), 1n)) -> Two.Same(Nat.add(total(3n, List.append(&2, Nat, rs, [4n])), total(3n, done)), 1n):
  %total_end(3n, rs, 4n) : Two.Same(Nat.add(_, total(3n, done)), 1n)
  h

def end4_4(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b4, n4, Nat.add(wt(4n, 4n), total(4n, rs)), total(4n, done))) -> Two.Slot(b4, n4, total(4n, List.append(&2, Nat, rs, [4n])), total(4n, done)):
  %total_end(4n, rs, 4n) : Two.Slot(b4, n4, _, total(4n, done))
  h

def end4_5(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b5, n5, Nat.add(wt(5n, 4n), total(5n, rs)), total(5n, done))) -> Two.Slot(b5, n5, total(5n, List.append(&2, Nat, rs, [4n])), total(5n, done)):
  %total_end(5n, rs, 4n) : Two.Slot(b5, n5, _, total(5n, done))
  h

def end4_6(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b6, n6, Nat.add(wt(6n, 4n), total(6n, rs)), total(6n, done))) -> Two.Slot(b6, n6, total(6n, List.append(&2, Nat, rs, [4n])), total(6n, done)):
  %total_end(6n, rs, 4n) : Two.Slot(b6, n6, _, total(6n, done))
  h

def end4_7(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b7, n7, Nat.add(wt(7n, 4n), total(7n, rs)), total(7n, done))) -> Two.Slot(b7, n7, total(7n, List.append(&2, Nat, rs, [4n])), total(7n, done)):
  %total_end(7n, rs, 4n) : Two.Slot(b7, n7, _, total(7n, done))
  h

def end4_15(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(Nat.add(wt(15n, 4n), total(15n, rs)), total(15n, done)), 0n)) -> T.Le(Nat.add(total(15n, List.append(&2, Nat, rs, [4n])), total(15n, done)), 0n):
  %total_end(15n, rs, 4n) : T.Le(Nat.add(_, total(15n, done)), 0n)
  h

def end4_len(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(Nat.add(wt(16n, 4n), total(16n, rs)), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(4n, 4n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(Nat.add(wt(5n, 4n), total(5n, rs)), total(5n, done)), Nat.add(Nat.add(Nat.add(wt(6n, 4n), total(6n, rs)), total(6n, done)), Nat.add(Nat.add(wt(7n, 4n), total(7n, rs)), total(7n, done)))))))) -> T.Le(Nat.add(total(16n, List.append(&2, Nat, rs, [4n])), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(total(4n, List.append(&2, Nat, rs, [4n])), total(4n, done)), Nat.add(Nat.add(total(5n, List.append(&2, Nat, rs, [4n])), total(5n, done)), Nat.add(Nat.add(total(6n, List.append(&2, Nat, rs, [4n])), total(6n, done)), Nat.add(total(7n, List.append(&2, Nat, rs, [4n])), total(7n, done))))))):
  %total_end(16n, rs, 4n) : T.Le(Nat.add(_, total(16n, done)), Nat.add(10n, Nat.add(Nat.add(total(4n, List.append(&2, Nat, rs, [4n])), total(4n, done)), Nat.add(Nat.add(total(5n, List.append(&2, Nat, rs, [4n])), total(5n, done)), Nat.add(Nat.add(total(6n, List.append(&2, Nat, rs, [4n])), total(6n, done)), Nat.add(total(7n, List.append(&2, Nat, rs, [4n])), total(7n, done)))))))
  %total_end(4n, rs, 4n) : T.Le(Nat.add(Nat.add(wt(16n, 4n), total(16n, rs)), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(_, total(4n, done)), Nat.add(Nat.add(total(5n, List.append(&2, Nat, rs, [4n])), total(5n, done)), Nat.add(Nat.add(total(6n, List.append(&2, Nat, rs, [4n])), total(6n, done)), Nat.add(total(7n, List.append(&2, Nat, rs, [4n])), total(7n, done)))))))
  %total_end(5n, rs, 4n) : T.Le(Nat.add(Nat.add(wt(16n, 4n), total(16n, rs)), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(4n, 4n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(_, total(5n, done)), Nat.add(Nat.add(total(6n, List.append(&2, Nat, rs, [4n])), total(6n, done)), Nat.add(total(7n, List.append(&2, Nat, rs, [4n])), total(7n, done)))))))
  %total_end(6n, rs, 4n) : T.Le(Nat.add(Nat.add(wt(16n, 4n), total(16n, rs)), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(4n, 4n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(Nat.add(wt(5n, 4n), total(5n, rs)), total(5n, done)), Nat.add(Nat.add(_, total(6n, done)), Nat.add(total(7n, List.append(&2, Nat, rs, [4n])), total(7n, done)))))))
  %total_end(7n, rs, 4n) : T.Le(Nat.add(Nat.add(wt(16n, 4n), total(16n, rs)), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(4n, 4n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(Nat.add(wt(5n, 4n), total(5n, rs)), total(5n, done)), Nat.add(Nat.add(Nat.add(wt(6n, 4n), total(6n, rs)), total(6n, done)), Nat.add(_, total(7n, done)))))))
  h

def end4_left(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(r, Nat.add(Nat.add(wt(16n, 4n), total(16n, rs)), Nat.add(Nat.add(wt(0n, 4n), total(0n, rs)), Nat.add(Nat.add(wt(1n, 4n), total(1n, rs)), Nat.add(Nat.add(wt(2n, 4n), total(2n, rs)), Nat.add(wt(3n, 4n), total(3n, rs))))))), u)) -> T.Le(Nat.add(r, Nat.add(total(16n, List.append(&2, Nat, rs, [4n])), Nat.add(total(0n, List.append(&2, Nat, rs, [4n])), Nat.add(total(1n, List.append(&2, Nat, rs, [4n])), Nat.add(total(2n, List.append(&2, Nat, rs, [4n])), total(3n, List.append(&2, Nat, rs, [4n]))))))), u):
  %total_end(16n, rs, 4n) : T.Le(Nat.add(r, Nat.add(_, Nat.add(total(0n, List.append(&2, Nat, rs, [4n])), Nat.add(total(1n, List.append(&2, Nat, rs, [4n])), Nat.add(total(2n, List.append(&2, Nat, rs, [4n])), total(3n, List.append(&2, Nat, rs, [4n]))))))), u)
  %total_end(0n, rs, 4n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(16n, 4n), total(16n, rs)), Nat.add(_, Nat.add(total(1n, List.append(&2, Nat, rs, [4n])), Nat.add(total(2n, List.append(&2, Nat, rs, [4n])), total(3n, List.append(&2, Nat, rs, [4n]))))))), u)
  %total_end(1n, rs, 4n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(16n, 4n), total(16n, rs)), Nat.add(Nat.add(wt(0n, 4n), total(0n, rs)), Nat.add(_, Nat.add(total(2n, List.append(&2, Nat, rs, [4n])), total(3n, List.append(&2, Nat, rs, [4n]))))))), u)
  %total_end(2n, rs, 4n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(16n, 4n), total(16n, rs)), Nat.add(Nat.add(wt(0n, 4n), total(0n, rs)), Nat.add(Nat.add(wt(1n, 4n), total(1n, rs)), Nat.add(_, total(3n, List.append(&2, Nat, rs, [4n]))))))), u)
  %total_end(3n, rs, 4n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(16n, 4n), total(16n, rs)), Nat.add(Nat.add(wt(0n, 4n), total(0n, rs)), Nat.add(Nat.add(wt(1n, 4n), total(1n, rs)), Nat.add(Nat.add(wt(2n, 4n), total(2n, rs)), _))))), u)
  h

def ord_wake4(b: Bool, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +bx: Two.Pos, +e: {Nat.is_eq(n4, 60n) == b : Bool}, +h: Ord(1n, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs)) -> Ord(0n, u, bx, 0n, b5, n5, b6, n6, b7, n7, done, M.wake(b, 4n, rs)):
  match b:
    case True{}:
      (+h0, +r0) = h
      (+h1, +r1) = r0
      (+h2, +r2) = r1
      (+h3, +r3) = r2
      (+h4, +r4) = r3
      (+h5, +r5) = r4
      (+h6, +r6) = r5
      (+h7, +r7) = r6
      (+h15, +r8) = r7
      (+hlen, +hleft) = r8
      (end4_0(0n, u, bx, 0n, b5, n5, b6, n6, b7, n7, done, rs, h0), (end4_1(0n, u, bx, 0n, b5, n5, b6, n6, b7, n7, done, rs, h1), (end4_2(0n, u, bx, 0n, b5, n5, b6, n6, b7, n7, done, rs, h2), (end4_3(0n, u, bx, 0n, b5, n5, b6, n6, b7, n7, done, rs, h3), (end4_4(0n, u, bx, 0n, b5, n5, b6, n6, b7, n7, done, rs, Two.slot_wake(True{}, b4, n4, total(4n, rs), total(4n, done), bx, e, h4)), (end4_5(0n, u, bx, 0n, b5, n5, b6, n6, b7, n7, done, rs, h5), (end4_6(0n, u, bx, 0n, b5, n5, b6, n6, b7, n7, done, rs, h6), (end4_7(0n, u, bx, 0n, b5, n5, b6, n6, b7, n7, done, rs, h7), (end4_15(0n, u, bx, 0n, b5, n5, b6, n6, b7, n7, done, rs, h15), (end4_len(0n, u, bx, 0n, b5, n5, b6, n6, b7, n7, done, rs, T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{2n}}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(16n, rs), total(16n, done), total(4n, rs), total(4n, done), total(5n, rs), total(5n, done), total(6n, rs), total(6n, done), total(7n, rs), total(7n, done)], (hlen, Unit{}), {==})), end4_left(0n, u, bx, 0n, b5, n5, b6, n6, b7, n7, done, rs, T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==}))))))))))))
    case False{}:
      (+h0, +r0) = h
      (+h1, +r1) = r0
      (+h2, +r2) = r1
      (+h3, +r3) = r2
      (+h4, +r4) = r3
      (+h5, +r5) = r4
      (+h6, +r6) = r5
      (+h7, +r7) = r6
      (+h15, +r8) = r7
      (+hlen, +hleft) = r8
      (h0, (h1, (h2, (h3, (Two.slot_wake(False{}, b4, n4, total(4n, rs), total(4n, done), bx, e, h4), (h5, (h6, (h7, (h15, (hlen, T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==})))))))))))

def end5_0(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(0n, 5n), total(0n, rs)), total(0n, done)), 1n)) -> Two.Same(Nat.add(total(0n, List.append(&2, Nat, rs, [5n])), total(0n, done)), 1n):
  %total_end(0n, rs, 5n) : Two.Same(Nat.add(_, total(0n, done)), 1n)
  h

def end5_1(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(1n, 5n), total(1n, rs)), total(1n, done)), 1n)) -> Two.Same(Nat.add(total(1n, List.append(&2, Nat, rs, [5n])), total(1n, done)), 1n):
  %total_end(1n, rs, 5n) : Two.Same(Nat.add(_, total(1n, done)), 1n)
  h

def end5_2(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(2n, 5n), total(2n, rs)), total(2n, done)), 1n)) -> Two.Same(Nat.add(total(2n, List.append(&2, Nat, rs, [5n])), total(2n, done)), 1n):
  %total_end(2n, rs, 5n) : Two.Same(Nat.add(_, total(2n, done)), 1n)
  h

def end5_3(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(3n, 5n), total(3n, rs)), total(3n, done)), 1n)) -> Two.Same(Nat.add(total(3n, List.append(&2, Nat, rs, [5n])), total(3n, done)), 1n):
  %total_end(3n, rs, 5n) : Two.Same(Nat.add(_, total(3n, done)), 1n)
  h

def end5_4(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b4, n4, Nat.add(wt(4n, 5n), total(4n, rs)), total(4n, done))) -> Two.Slot(b4, n4, total(4n, List.append(&2, Nat, rs, [5n])), total(4n, done)):
  %total_end(4n, rs, 5n) : Two.Slot(b4, n4, _, total(4n, done))
  h

def end5_5(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b5, n5, Nat.add(wt(5n, 5n), total(5n, rs)), total(5n, done))) -> Two.Slot(b5, n5, total(5n, List.append(&2, Nat, rs, [5n])), total(5n, done)):
  %total_end(5n, rs, 5n) : Two.Slot(b5, n5, _, total(5n, done))
  h

def end5_6(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b6, n6, Nat.add(wt(6n, 5n), total(6n, rs)), total(6n, done))) -> Two.Slot(b6, n6, total(6n, List.append(&2, Nat, rs, [5n])), total(6n, done)):
  %total_end(6n, rs, 5n) : Two.Slot(b6, n6, _, total(6n, done))
  h

def end5_7(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b7, n7, Nat.add(wt(7n, 5n), total(7n, rs)), total(7n, done))) -> Two.Slot(b7, n7, total(7n, List.append(&2, Nat, rs, [5n])), total(7n, done)):
  %total_end(7n, rs, 5n) : Two.Slot(b7, n7, _, total(7n, done))
  h

def end5_15(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(Nat.add(wt(15n, 5n), total(15n, rs)), total(15n, done)), 0n)) -> T.Le(Nat.add(total(15n, List.append(&2, Nat, rs, [5n])), total(15n, done)), 0n):
  %total_end(15n, rs, 5n) : T.Le(Nat.add(_, total(15n, done)), 0n)
  h

def end5_len(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(Nat.add(wt(16n, 5n), total(16n, rs)), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(4n, 5n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(Nat.add(wt(5n, 5n), total(5n, rs)), total(5n, done)), Nat.add(Nat.add(Nat.add(wt(6n, 5n), total(6n, rs)), total(6n, done)), Nat.add(Nat.add(wt(7n, 5n), total(7n, rs)), total(7n, done)))))))) -> T.Le(Nat.add(total(16n, List.append(&2, Nat, rs, [5n])), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(total(4n, List.append(&2, Nat, rs, [5n])), total(4n, done)), Nat.add(Nat.add(total(5n, List.append(&2, Nat, rs, [5n])), total(5n, done)), Nat.add(Nat.add(total(6n, List.append(&2, Nat, rs, [5n])), total(6n, done)), Nat.add(total(7n, List.append(&2, Nat, rs, [5n])), total(7n, done))))))):
  %total_end(16n, rs, 5n) : T.Le(Nat.add(_, total(16n, done)), Nat.add(10n, Nat.add(Nat.add(total(4n, List.append(&2, Nat, rs, [5n])), total(4n, done)), Nat.add(Nat.add(total(5n, List.append(&2, Nat, rs, [5n])), total(5n, done)), Nat.add(Nat.add(total(6n, List.append(&2, Nat, rs, [5n])), total(6n, done)), Nat.add(total(7n, List.append(&2, Nat, rs, [5n])), total(7n, done)))))))
  %total_end(4n, rs, 5n) : T.Le(Nat.add(Nat.add(wt(16n, 5n), total(16n, rs)), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(_, total(4n, done)), Nat.add(Nat.add(total(5n, List.append(&2, Nat, rs, [5n])), total(5n, done)), Nat.add(Nat.add(total(6n, List.append(&2, Nat, rs, [5n])), total(6n, done)), Nat.add(total(7n, List.append(&2, Nat, rs, [5n])), total(7n, done)))))))
  %total_end(5n, rs, 5n) : T.Le(Nat.add(Nat.add(wt(16n, 5n), total(16n, rs)), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(4n, 5n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(_, total(5n, done)), Nat.add(Nat.add(total(6n, List.append(&2, Nat, rs, [5n])), total(6n, done)), Nat.add(total(7n, List.append(&2, Nat, rs, [5n])), total(7n, done)))))))
  %total_end(6n, rs, 5n) : T.Le(Nat.add(Nat.add(wt(16n, 5n), total(16n, rs)), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(4n, 5n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(Nat.add(wt(5n, 5n), total(5n, rs)), total(5n, done)), Nat.add(Nat.add(_, total(6n, done)), Nat.add(total(7n, List.append(&2, Nat, rs, [5n])), total(7n, done)))))))
  %total_end(7n, rs, 5n) : T.Le(Nat.add(Nat.add(wt(16n, 5n), total(16n, rs)), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(4n, 5n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(Nat.add(wt(5n, 5n), total(5n, rs)), total(5n, done)), Nat.add(Nat.add(Nat.add(wt(6n, 5n), total(6n, rs)), total(6n, done)), Nat.add(_, total(7n, done)))))))
  h

def end5_left(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(r, Nat.add(Nat.add(wt(16n, 5n), total(16n, rs)), Nat.add(Nat.add(wt(0n, 5n), total(0n, rs)), Nat.add(Nat.add(wt(1n, 5n), total(1n, rs)), Nat.add(Nat.add(wt(2n, 5n), total(2n, rs)), Nat.add(wt(3n, 5n), total(3n, rs))))))), u)) -> T.Le(Nat.add(r, Nat.add(total(16n, List.append(&2, Nat, rs, [5n])), Nat.add(total(0n, List.append(&2, Nat, rs, [5n])), Nat.add(total(1n, List.append(&2, Nat, rs, [5n])), Nat.add(total(2n, List.append(&2, Nat, rs, [5n])), total(3n, List.append(&2, Nat, rs, [5n]))))))), u):
  %total_end(16n, rs, 5n) : T.Le(Nat.add(r, Nat.add(_, Nat.add(total(0n, List.append(&2, Nat, rs, [5n])), Nat.add(total(1n, List.append(&2, Nat, rs, [5n])), Nat.add(total(2n, List.append(&2, Nat, rs, [5n])), total(3n, List.append(&2, Nat, rs, [5n]))))))), u)
  %total_end(0n, rs, 5n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(16n, 5n), total(16n, rs)), Nat.add(_, Nat.add(total(1n, List.append(&2, Nat, rs, [5n])), Nat.add(total(2n, List.append(&2, Nat, rs, [5n])), total(3n, List.append(&2, Nat, rs, [5n]))))))), u)
  %total_end(1n, rs, 5n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(16n, 5n), total(16n, rs)), Nat.add(Nat.add(wt(0n, 5n), total(0n, rs)), Nat.add(_, Nat.add(total(2n, List.append(&2, Nat, rs, [5n])), total(3n, List.append(&2, Nat, rs, [5n]))))))), u)
  %total_end(2n, rs, 5n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(16n, 5n), total(16n, rs)), Nat.add(Nat.add(wt(0n, 5n), total(0n, rs)), Nat.add(Nat.add(wt(1n, 5n), total(1n, rs)), Nat.add(_, total(3n, List.append(&2, Nat, rs, [5n]))))))), u)
  %total_end(3n, rs, 5n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(16n, 5n), total(16n, rs)), Nat.add(Nat.add(wt(0n, 5n), total(0n, rs)), Nat.add(Nat.add(wt(1n, 5n), total(1n, rs)), Nat.add(Nat.add(wt(2n, 5n), total(2n, rs)), _))))), u)
  h

def ord_wake5(b: Bool, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +bx: Two.Pos, +e: {Nat.is_eq(n5, 60n) == b : Bool}, +h: Ord(1n, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs)) -> Ord(0n, u, b4, n4, bx, 0n, b6, n6, b7, n7, done, M.wake(b, 5n, rs)):
  match b:
    case True{}:
      (+h0, +r0) = h
      (+h1, +r1) = r0
      (+h2, +r2) = r1
      (+h3, +r3) = r2
      (+h4, +r4) = r3
      (+h5, +r5) = r4
      (+h6, +r6) = r5
      (+h7, +r7) = r6
      (+h15, +r8) = r7
      (+hlen, +hleft) = r8
      (end5_0(0n, u, b4, n4, bx, 0n, b6, n6, b7, n7, done, rs, h0), (end5_1(0n, u, b4, n4, bx, 0n, b6, n6, b7, n7, done, rs, h1), (end5_2(0n, u, b4, n4, bx, 0n, b6, n6, b7, n7, done, rs, h2), (end5_3(0n, u, b4, n4, bx, 0n, b6, n6, b7, n7, done, rs, h3), (end5_4(0n, u, b4, n4, bx, 0n, b6, n6, b7, n7, done, rs, h4), (end5_5(0n, u, b4, n4, bx, 0n, b6, n6, b7, n7, done, rs, Two.slot_wake(True{}, b5, n5, total(5n, rs), total(5n, done), bx, e, h5)), (end5_6(0n, u, b4, n4, bx, 0n, b6, n6, b7, n7, done, rs, h6), (end5_7(0n, u, b4, n4, bx, 0n, b6, n6, b7, n7, done, rs, h7), (end5_15(0n, u, b4, n4, bx, 0n, b6, n6, b7, n7, done, rs, h15), (end5_len(0n, u, b4, n4, bx, 0n, b6, n6, b7, n7, done, rs, T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{4n}}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(16n, rs), total(16n, done), total(4n, rs), total(4n, done), total(5n, rs), total(5n, done), total(6n, rs), total(6n, done), total(7n, rs), total(7n, done)], (hlen, Unit{}), {==})), end5_left(0n, u, b4, n4, bx, 0n, b6, n6, b7, n7, done, rs, T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==}))))))))))))
    case False{}:
      (+h0, +r0) = h
      (+h1, +r1) = r0
      (+h2, +r2) = r1
      (+h3, +r3) = r2
      (+h4, +r4) = r3
      (+h5, +r5) = r4
      (+h6, +r6) = r5
      (+h7, +r7) = r6
      (+h15, +r8) = r7
      (+hlen, +hleft) = r8
      (h0, (h1, (h2, (h3, (h4, (Two.slot_wake(False{}, b5, n5, total(5n, rs), total(5n, done), bx, e, h5), (h6, (h7, (h15, (hlen, T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==})))))))))))

def end6_0(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(0n, 6n), total(0n, rs)), total(0n, done)), 1n)) -> Two.Same(Nat.add(total(0n, List.append(&2, Nat, rs, [6n])), total(0n, done)), 1n):
  %total_end(0n, rs, 6n) : Two.Same(Nat.add(_, total(0n, done)), 1n)
  h

def end6_1(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(1n, 6n), total(1n, rs)), total(1n, done)), 1n)) -> Two.Same(Nat.add(total(1n, List.append(&2, Nat, rs, [6n])), total(1n, done)), 1n):
  %total_end(1n, rs, 6n) : Two.Same(Nat.add(_, total(1n, done)), 1n)
  h

def end6_2(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(2n, 6n), total(2n, rs)), total(2n, done)), 1n)) -> Two.Same(Nat.add(total(2n, List.append(&2, Nat, rs, [6n])), total(2n, done)), 1n):
  %total_end(2n, rs, 6n) : Two.Same(Nat.add(_, total(2n, done)), 1n)
  h

def end6_3(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(3n, 6n), total(3n, rs)), total(3n, done)), 1n)) -> Two.Same(Nat.add(total(3n, List.append(&2, Nat, rs, [6n])), total(3n, done)), 1n):
  %total_end(3n, rs, 6n) : Two.Same(Nat.add(_, total(3n, done)), 1n)
  h

def end6_4(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b4, n4, Nat.add(wt(4n, 6n), total(4n, rs)), total(4n, done))) -> Two.Slot(b4, n4, total(4n, List.append(&2, Nat, rs, [6n])), total(4n, done)):
  %total_end(4n, rs, 6n) : Two.Slot(b4, n4, _, total(4n, done))
  h

def end6_5(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b5, n5, Nat.add(wt(5n, 6n), total(5n, rs)), total(5n, done))) -> Two.Slot(b5, n5, total(5n, List.append(&2, Nat, rs, [6n])), total(5n, done)):
  %total_end(5n, rs, 6n) : Two.Slot(b5, n5, _, total(5n, done))
  h

def end6_6(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b6, n6, Nat.add(wt(6n, 6n), total(6n, rs)), total(6n, done))) -> Two.Slot(b6, n6, total(6n, List.append(&2, Nat, rs, [6n])), total(6n, done)):
  %total_end(6n, rs, 6n) : Two.Slot(b6, n6, _, total(6n, done))
  h

def end6_7(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b7, n7, Nat.add(wt(7n, 6n), total(7n, rs)), total(7n, done))) -> Two.Slot(b7, n7, total(7n, List.append(&2, Nat, rs, [6n])), total(7n, done)):
  %total_end(7n, rs, 6n) : Two.Slot(b7, n7, _, total(7n, done))
  h

def end6_15(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(Nat.add(wt(15n, 6n), total(15n, rs)), total(15n, done)), 0n)) -> T.Le(Nat.add(total(15n, List.append(&2, Nat, rs, [6n])), total(15n, done)), 0n):
  %total_end(15n, rs, 6n) : T.Le(Nat.add(_, total(15n, done)), 0n)
  h

def end6_len(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(Nat.add(wt(16n, 6n), total(16n, rs)), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(4n, 6n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(Nat.add(wt(5n, 6n), total(5n, rs)), total(5n, done)), Nat.add(Nat.add(Nat.add(wt(6n, 6n), total(6n, rs)), total(6n, done)), Nat.add(Nat.add(wt(7n, 6n), total(7n, rs)), total(7n, done)))))))) -> T.Le(Nat.add(total(16n, List.append(&2, Nat, rs, [6n])), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(total(4n, List.append(&2, Nat, rs, [6n])), total(4n, done)), Nat.add(Nat.add(total(5n, List.append(&2, Nat, rs, [6n])), total(5n, done)), Nat.add(Nat.add(total(6n, List.append(&2, Nat, rs, [6n])), total(6n, done)), Nat.add(total(7n, List.append(&2, Nat, rs, [6n])), total(7n, done))))))):
  %total_end(16n, rs, 6n) : T.Le(Nat.add(_, total(16n, done)), Nat.add(10n, Nat.add(Nat.add(total(4n, List.append(&2, Nat, rs, [6n])), total(4n, done)), Nat.add(Nat.add(total(5n, List.append(&2, Nat, rs, [6n])), total(5n, done)), Nat.add(Nat.add(total(6n, List.append(&2, Nat, rs, [6n])), total(6n, done)), Nat.add(total(7n, List.append(&2, Nat, rs, [6n])), total(7n, done)))))))
  %total_end(4n, rs, 6n) : T.Le(Nat.add(Nat.add(wt(16n, 6n), total(16n, rs)), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(_, total(4n, done)), Nat.add(Nat.add(total(5n, List.append(&2, Nat, rs, [6n])), total(5n, done)), Nat.add(Nat.add(total(6n, List.append(&2, Nat, rs, [6n])), total(6n, done)), Nat.add(total(7n, List.append(&2, Nat, rs, [6n])), total(7n, done)))))))
  %total_end(5n, rs, 6n) : T.Le(Nat.add(Nat.add(wt(16n, 6n), total(16n, rs)), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(4n, 6n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(_, total(5n, done)), Nat.add(Nat.add(total(6n, List.append(&2, Nat, rs, [6n])), total(6n, done)), Nat.add(total(7n, List.append(&2, Nat, rs, [6n])), total(7n, done)))))))
  %total_end(6n, rs, 6n) : T.Le(Nat.add(Nat.add(wt(16n, 6n), total(16n, rs)), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(4n, 6n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(Nat.add(wt(5n, 6n), total(5n, rs)), total(5n, done)), Nat.add(Nat.add(_, total(6n, done)), Nat.add(total(7n, List.append(&2, Nat, rs, [6n])), total(7n, done)))))))
  %total_end(7n, rs, 6n) : T.Le(Nat.add(Nat.add(wt(16n, 6n), total(16n, rs)), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(4n, 6n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(Nat.add(wt(5n, 6n), total(5n, rs)), total(5n, done)), Nat.add(Nat.add(Nat.add(wt(6n, 6n), total(6n, rs)), total(6n, done)), Nat.add(_, total(7n, done)))))))
  h

def end6_left(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(r, Nat.add(Nat.add(wt(16n, 6n), total(16n, rs)), Nat.add(Nat.add(wt(0n, 6n), total(0n, rs)), Nat.add(Nat.add(wt(1n, 6n), total(1n, rs)), Nat.add(Nat.add(wt(2n, 6n), total(2n, rs)), Nat.add(wt(3n, 6n), total(3n, rs))))))), u)) -> T.Le(Nat.add(r, Nat.add(total(16n, List.append(&2, Nat, rs, [6n])), Nat.add(total(0n, List.append(&2, Nat, rs, [6n])), Nat.add(total(1n, List.append(&2, Nat, rs, [6n])), Nat.add(total(2n, List.append(&2, Nat, rs, [6n])), total(3n, List.append(&2, Nat, rs, [6n]))))))), u):
  %total_end(16n, rs, 6n) : T.Le(Nat.add(r, Nat.add(_, Nat.add(total(0n, List.append(&2, Nat, rs, [6n])), Nat.add(total(1n, List.append(&2, Nat, rs, [6n])), Nat.add(total(2n, List.append(&2, Nat, rs, [6n])), total(3n, List.append(&2, Nat, rs, [6n]))))))), u)
  %total_end(0n, rs, 6n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(16n, 6n), total(16n, rs)), Nat.add(_, Nat.add(total(1n, List.append(&2, Nat, rs, [6n])), Nat.add(total(2n, List.append(&2, Nat, rs, [6n])), total(3n, List.append(&2, Nat, rs, [6n]))))))), u)
  %total_end(1n, rs, 6n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(16n, 6n), total(16n, rs)), Nat.add(Nat.add(wt(0n, 6n), total(0n, rs)), Nat.add(_, Nat.add(total(2n, List.append(&2, Nat, rs, [6n])), total(3n, List.append(&2, Nat, rs, [6n]))))))), u)
  %total_end(2n, rs, 6n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(16n, 6n), total(16n, rs)), Nat.add(Nat.add(wt(0n, 6n), total(0n, rs)), Nat.add(Nat.add(wt(1n, 6n), total(1n, rs)), Nat.add(_, total(3n, List.append(&2, Nat, rs, [6n]))))))), u)
  %total_end(3n, rs, 6n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(16n, 6n), total(16n, rs)), Nat.add(Nat.add(wt(0n, 6n), total(0n, rs)), Nat.add(Nat.add(wt(1n, 6n), total(1n, rs)), Nat.add(Nat.add(wt(2n, 6n), total(2n, rs)), _))))), u)
  h

def ord_wake6(b: Bool, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +bx: Two.Pos, +e: {Nat.is_eq(n6, 60n) == b : Bool}, +h: Ord(1n, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs)) -> Ord(0n, u, b4, n4, b5, n5, bx, 0n, b7, n7, done, M.wake(b, 6n, rs)):
  match b:
    case True{}:
      (+h0, +r0) = h
      (+h1, +r1) = r0
      (+h2, +r2) = r1
      (+h3, +r3) = r2
      (+h4, +r4) = r3
      (+h5, +r5) = r4
      (+h6, +r6) = r5
      (+h7, +r7) = r6
      (+h15, +r8) = r7
      (+hlen, +hleft) = r8
      (end6_0(0n, u, b4, n4, b5, n5, bx, 0n, b7, n7, done, rs, h0), (end6_1(0n, u, b4, n4, b5, n5, bx, 0n, b7, n7, done, rs, h1), (end6_2(0n, u, b4, n4, b5, n5, bx, 0n, b7, n7, done, rs, h2), (end6_3(0n, u, b4, n4, b5, n5, bx, 0n, b7, n7, done, rs, h3), (end6_4(0n, u, b4, n4, b5, n5, bx, 0n, b7, n7, done, rs, h4), (end6_5(0n, u, b4, n4, b5, n5, bx, 0n, b7, n7, done, rs, h5), (end6_6(0n, u, b4, n4, b5, n5, bx, 0n, b7, n7, done, rs, Two.slot_wake(True{}, b6, n6, total(6n, rs), total(6n, done), bx, e, h6)), (end6_7(0n, u, b4, n4, b5, n5, bx, 0n, b7, n7, done, rs, h7), (end6_15(0n, u, b4, n4, b5, n5, bx, 0n, b7, n7, done, rs, h15), (end6_len(0n, u, b4, n4, b5, n5, bx, 0n, b7, n7, done, rs, T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.Plus{T.K{1n}, T.V{6n}}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(16n, rs), total(16n, done), total(4n, rs), total(4n, done), total(5n, rs), total(5n, done), total(6n, rs), total(6n, done), total(7n, rs), total(7n, done)], (hlen, Unit{}), {==})), end6_left(0n, u, b4, n4, b5, n5, bx, 0n, b7, n7, done, rs, T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==}))))))))))))
    case False{}:
      (+h0, +r0) = h
      (+h1, +r1) = r0
      (+h2, +r2) = r1
      (+h3, +r3) = r2
      (+h4, +r4) = r3
      (+h5, +r5) = r4
      (+h6, +r6) = r5
      (+h7, +r7) = r6
      (+h15, +r8) = r7
      (+hlen, +hleft) = r8
      (h0, (h1, (h2, (h3, (h4, (h5, (Two.slot_wake(False{}, b6, n6, total(6n, rs), total(6n, done), bx, e, h6), (h7, (h15, (hlen, T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==})))))))))))

def end7_0(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(0n, 7n), total(0n, rs)), total(0n, done)), 1n)) -> Two.Same(Nat.add(total(0n, List.append(&2, Nat, rs, [7n])), total(0n, done)), 1n):
  %total_end(0n, rs, 7n) : Two.Same(Nat.add(_, total(0n, done)), 1n)
  h

def end7_1(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(1n, 7n), total(1n, rs)), total(1n, done)), 1n)) -> Two.Same(Nat.add(total(1n, List.append(&2, Nat, rs, [7n])), total(1n, done)), 1n):
  %total_end(1n, rs, 7n) : Two.Same(Nat.add(_, total(1n, done)), 1n)
  h

def end7_2(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(2n, 7n), total(2n, rs)), total(2n, done)), 1n)) -> Two.Same(Nat.add(total(2n, List.append(&2, Nat, rs, [7n])), total(2n, done)), 1n):
  %total_end(2n, rs, 7n) : Two.Same(Nat.add(_, total(2n, done)), 1n)
  h

def end7_3(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(wt(3n, 7n), total(3n, rs)), total(3n, done)), 1n)) -> Two.Same(Nat.add(total(3n, List.append(&2, Nat, rs, [7n])), total(3n, done)), 1n):
  %total_end(3n, rs, 7n) : Two.Same(Nat.add(_, total(3n, done)), 1n)
  h

def end7_4(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b4, n4, Nat.add(wt(4n, 7n), total(4n, rs)), total(4n, done))) -> Two.Slot(b4, n4, total(4n, List.append(&2, Nat, rs, [7n])), total(4n, done)):
  %total_end(4n, rs, 7n) : Two.Slot(b4, n4, _, total(4n, done))
  h

def end7_5(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b5, n5, Nat.add(wt(5n, 7n), total(5n, rs)), total(5n, done))) -> Two.Slot(b5, n5, total(5n, List.append(&2, Nat, rs, [7n])), total(5n, done)):
  %total_end(5n, rs, 7n) : Two.Slot(b5, n5, _, total(5n, done))
  h

def end7_6(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b6, n6, Nat.add(wt(6n, 7n), total(6n, rs)), total(6n, done))) -> Two.Slot(b6, n6, total(6n, List.append(&2, Nat, rs, [7n])), total(6n, done)):
  %total_end(6n, rs, 7n) : Two.Slot(b6, n6, _, total(6n, done))
  h

def end7_7(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b7, n7, Nat.add(wt(7n, 7n), total(7n, rs)), total(7n, done))) -> Two.Slot(b7, n7, total(7n, List.append(&2, Nat, rs, [7n])), total(7n, done)):
  %total_end(7n, rs, 7n) : Two.Slot(b7, n7, _, total(7n, done))
  h

def end7_15(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(Nat.add(wt(15n, 7n), total(15n, rs)), total(15n, done)), 0n)) -> T.Le(Nat.add(total(15n, List.append(&2, Nat, rs, [7n])), total(15n, done)), 0n):
  %total_end(15n, rs, 7n) : T.Le(Nat.add(_, total(15n, done)), 0n)
  h

def end7_len(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(Nat.add(wt(16n, 7n), total(16n, rs)), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(4n, 7n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(Nat.add(wt(5n, 7n), total(5n, rs)), total(5n, done)), Nat.add(Nat.add(Nat.add(wt(6n, 7n), total(6n, rs)), total(6n, done)), Nat.add(Nat.add(wt(7n, 7n), total(7n, rs)), total(7n, done)))))))) -> T.Le(Nat.add(total(16n, List.append(&2, Nat, rs, [7n])), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(total(4n, List.append(&2, Nat, rs, [7n])), total(4n, done)), Nat.add(Nat.add(total(5n, List.append(&2, Nat, rs, [7n])), total(5n, done)), Nat.add(Nat.add(total(6n, List.append(&2, Nat, rs, [7n])), total(6n, done)), Nat.add(total(7n, List.append(&2, Nat, rs, [7n])), total(7n, done))))))):
  %total_end(16n, rs, 7n) : T.Le(Nat.add(_, total(16n, done)), Nat.add(10n, Nat.add(Nat.add(total(4n, List.append(&2, Nat, rs, [7n])), total(4n, done)), Nat.add(Nat.add(total(5n, List.append(&2, Nat, rs, [7n])), total(5n, done)), Nat.add(Nat.add(total(6n, List.append(&2, Nat, rs, [7n])), total(6n, done)), Nat.add(total(7n, List.append(&2, Nat, rs, [7n])), total(7n, done)))))))
  %total_end(4n, rs, 7n) : T.Le(Nat.add(Nat.add(wt(16n, 7n), total(16n, rs)), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(_, total(4n, done)), Nat.add(Nat.add(total(5n, List.append(&2, Nat, rs, [7n])), total(5n, done)), Nat.add(Nat.add(total(6n, List.append(&2, Nat, rs, [7n])), total(6n, done)), Nat.add(total(7n, List.append(&2, Nat, rs, [7n])), total(7n, done)))))))
  %total_end(5n, rs, 7n) : T.Le(Nat.add(Nat.add(wt(16n, 7n), total(16n, rs)), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(4n, 7n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(_, total(5n, done)), Nat.add(Nat.add(total(6n, List.append(&2, Nat, rs, [7n])), total(6n, done)), Nat.add(total(7n, List.append(&2, Nat, rs, [7n])), total(7n, done)))))))
  %total_end(6n, rs, 7n) : T.Le(Nat.add(Nat.add(wt(16n, 7n), total(16n, rs)), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(4n, 7n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(Nat.add(wt(5n, 7n), total(5n, rs)), total(5n, done)), Nat.add(Nat.add(_, total(6n, done)), Nat.add(total(7n, List.append(&2, Nat, rs, [7n])), total(7n, done)))))))
  %total_end(7n, rs, 7n) : T.Le(Nat.add(Nat.add(wt(16n, 7n), total(16n, rs)), total(16n, done)), Nat.add(10n, Nat.add(Nat.add(Nat.add(wt(4n, 7n), total(4n, rs)), total(4n, done)), Nat.add(Nat.add(Nat.add(wt(5n, 7n), total(5n, rs)), total(5n, done)), Nat.add(Nat.add(Nat.add(wt(6n, 7n), total(6n, rs)), total(6n, done)), Nat.add(_, total(7n, done)))))))
  h

def end7_left(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(r, Nat.add(Nat.add(wt(16n, 7n), total(16n, rs)), Nat.add(Nat.add(wt(0n, 7n), total(0n, rs)), Nat.add(Nat.add(wt(1n, 7n), total(1n, rs)), Nat.add(Nat.add(wt(2n, 7n), total(2n, rs)), Nat.add(wt(3n, 7n), total(3n, rs))))))), u)) -> T.Le(Nat.add(r, Nat.add(total(16n, List.append(&2, Nat, rs, [7n])), Nat.add(total(0n, List.append(&2, Nat, rs, [7n])), Nat.add(total(1n, List.append(&2, Nat, rs, [7n])), Nat.add(total(2n, List.append(&2, Nat, rs, [7n])), total(3n, List.append(&2, Nat, rs, [7n]))))))), u):
  %total_end(16n, rs, 7n) : T.Le(Nat.add(r, Nat.add(_, Nat.add(total(0n, List.append(&2, Nat, rs, [7n])), Nat.add(total(1n, List.append(&2, Nat, rs, [7n])), Nat.add(total(2n, List.append(&2, Nat, rs, [7n])), total(3n, List.append(&2, Nat, rs, [7n]))))))), u)
  %total_end(0n, rs, 7n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(16n, 7n), total(16n, rs)), Nat.add(_, Nat.add(total(1n, List.append(&2, Nat, rs, [7n])), Nat.add(total(2n, List.append(&2, Nat, rs, [7n])), total(3n, List.append(&2, Nat, rs, [7n]))))))), u)
  %total_end(1n, rs, 7n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(16n, 7n), total(16n, rs)), Nat.add(Nat.add(wt(0n, 7n), total(0n, rs)), Nat.add(_, Nat.add(total(2n, List.append(&2, Nat, rs, [7n])), total(3n, List.append(&2, Nat, rs, [7n]))))))), u)
  %total_end(2n, rs, 7n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(16n, 7n), total(16n, rs)), Nat.add(Nat.add(wt(0n, 7n), total(0n, rs)), Nat.add(Nat.add(wt(1n, 7n), total(1n, rs)), Nat.add(_, total(3n, List.append(&2, Nat, rs, [7n]))))))), u)
  %total_end(3n, rs, 7n) : T.Le(Nat.add(r, Nat.add(Nat.add(wt(16n, 7n), total(16n, rs)), Nat.add(Nat.add(wt(0n, 7n), total(0n, rs)), Nat.add(Nat.add(wt(1n, 7n), total(1n, rs)), Nat.add(Nat.add(wt(2n, 7n), total(2n, rs)), _))))), u)
  h

def ord_wake7(b: Bool, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +bx: Two.Pos, +e: {Nat.is_eq(n7, 60n) == b : Bool}, +h: Ord(1n, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs)) -> Ord(0n, u, b4, n4, b5, n5, b6, n6, bx, 0n, done, M.wake(b, 7n, rs)):
  match b:
    case True{}:
      (+h0, +r0) = h
      (+h1, +r1) = r0
      (+h2, +r2) = r1
      (+h3, +r3) = r2
      (+h4, +r4) = r3
      (+h5, +r5) = r4
      (+h6, +r6) = r5
      (+h7, +r7) = r6
      (+h15, +r8) = r7
      (+hlen, +hleft) = r8
      (end7_0(0n, u, b4, n4, b5, n5, b6, n6, bx, 0n, done, rs, h0), (end7_1(0n, u, b4, n4, b5, n5, b6, n6, bx, 0n, done, rs, h1), (end7_2(0n, u, b4, n4, b5, n5, b6, n6, bx, 0n, done, rs, h2), (end7_3(0n, u, b4, n4, b5, n5, b6, n6, bx, 0n, done, rs, h3), (end7_4(0n, u, b4, n4, b5, n5, b6, n6, bx, 0n, done, rs, h4), (end7_5(0n, u, b4, n4, b5, n5, b6, n6, bx, 0n, done, rs, h5), (end7_6(0n, u, b4, n4, b5, n5, b6, n6, bx, 0n, done, rs, h6), (end7_7(0n, u, b4, n4, b5, n5, b6, n6, bx, 0n, done, rs, Two.slot_wake(True{}, b7, n7, total(7n, rs), total(7n, done), bx, e, h7)), (end7_15(0n, u, b4, n4, b5, n5, b6, n6, bx, 0n, done, rs, h15), (end7_len(0n, u, b4, n4, b5, n5, b6, n6, bx, 0n, done, rs, T.lin(T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.Plus{T.K{1n}, T.V{8n}}, T.V{9n}}}}}}}, [T.Claim{T.Plus{T.V{0n}, T.V{1n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{2n}, T.V{3n}}, T.Plus{T.Plus{T.V{4n}, T.V{5n}}, T.Plus{T.Plus{T.V{6n}, T.V{7n}}, T.Plus{T.V{8n}, T.V{9n}}}}}}}], [total(16n, rs), total(16n, done), total(4n, rs), total(4n, done), total(5n, rs), total(5n, done), total(6n, rs), total(6n, done), total(7n, rs), total(7n, done)], (hlen, Unit{}), {==})), end7_left(0n, u, b4, n4, b5, n5, b6, n6, bx, 0n, done, rs, T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==}))))))))))))
    case False{}:
      (+h0, +r0) = h
      (+h1, +r1) = r0
      (+h2, +r2) = r1
      (+h3, +r3) = r2
      (+h4, +r4) = r3
      (+h5, +r5) = r4
      (+h6, +r6) = r5
      (+h7, +r7) = r6
      (+h15, +r8) = r7
      (+hlen, +hleft) = r8
      (h0, (h1, (h2, (h3, (h4, (h5, (h6, (Two.slot_wake(False{}, b7, n7, total(7n, rs), total(7n, done), bx, e, h7), (h15, (hlen, T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==})))))))))))

def ord_calm(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Ord(1n, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs)) -> Ord(0n, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  (h0, (h1, (h2, (h3, (h4, (h5, (h6, (h7, (h15, (hlen, T.lin(T.Claim{T.Plus{T.K{0n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}, [T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.V{5n}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs), u], (hleft, Unit{}), {==})))))))))))

# What a kiln's update did to its outlet belt k in the order: nothing, or an item came and a sleeping belt woke.
def Woken(+k: Nat, +b: Two.Pos, +no: Nat, +todo: +List<Nat>, +b1: Two.Pos, +no1: Nat, +todo1: +List<Nat>) -> Data:
  Either<&2, &2, M.Both({b1 == b : Two.Pos}, M.Both({no1 == no : Nat}, {todo1 == todo : +List<Nat>})), M.Both({no1 == 0n : Nat}, {todo1 == M.wake(Nat.is_eq(no, 60n), k, todo) : +List<Nat>})>

def ord_woken4(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +bx: Two.Pos, +nx: Nat, +rx: +List<Nat>, +w: Woken(4n, b4, n4, rs, bx, nx, rx), +h: Ord(1n, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs)) -> Ord(0n, u, bx, nx, b5, n5, b6, n6, b7, n7, done, rx):
  match w:
    case Inl{(+e1, (+e2, +e3))}:
      %Equal.sym(Two.Pos, bx, b4, e1) : Ord(0n, u, _, nx, b5, n5, b6, n6, b7, n7, done, rx)
      %Equal.sym(Nat, nx, n4, e2) : Ord(0n, u, b4, _, b5, n5, b6, n6, b7, n7, done, rx)
      %Equal.sym(+List<Nat>, rx, rs, e3) : Ord(0n, u, b4, n4, b5, n5, b6, n6, b7, n7, done, _)
      ord_calm(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, h)
    case Inr{(+e1, +e2)}:
      %Equal.sym(Nat, nx, 0n, e1) : Ord(0n, u, bx, _, b5, n5, b6, n6, b7, n7, done, rx)
      %Equal.sym(+List<Nat>, rx, M.wake(Nat.is_eq(n4, 60n), 4n, rs), e2) : Ord(0n, u, bx, 0n, b5, n5, b6, n6, b7, n7, done, _)
      ord_wake4(Nat.is_eq(n4, 60n), u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, bx, {==}, h)

def ord_woken5(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +bx: Two.Pos, +nx: Nat, +rx: +List<Nat>, +w: Woken(5n, b5, n5, rs, bx, nx, rx), +h: Ord(1n, u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs)) -> Ord(0n, u, b4, n4, bx, nx, b6, n6, b7, n7, done, rx):
  match w:
    case Inl{(+e1, (+e2, +e3))}:
      %Equal.sym(Two.Pos, bx, b5, e1) : Ord(0n, u, b4, n4, _, nx, b6, n6, b7, n7, done, rx)
      %Equal.sym(Nat, nx, n5, e2) : Ord(0n, u, b4, n4, b5, _, b6, n6, b7, n7, done, rx)
      %Equal.sym(+List<Nat>, rx, rs, e3) : Ord(0n, u, b4, n4, b5, n5, b6, n6, b7, n7, done, _)
      ord_calm(u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, h)
    case Inr{(+e1, +e2)}:
      %Equal.sym(Nat, nx, 0n, e1) : Ord(0n, u, b4, n4, bx, _, b6, n6, b7, n7, done, rx)
      %Equal.sym(+List<Nat>, rx, M.wake(Nat.is_eq(n5, 60n), 5n, rs), e2) : Ord(0n, u, b4, n4, bx, 0n, b6, n6, b7, n7, done, _)
      ord_wake5(Nat.is_eq(n5, 60n), u, b4, n4, b5, n5, b6, n6, b7, n7, done, rs, bx, {==}, h)

def rev_0(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(total(0n, done), 0n), 0n), 1n)) -> Two.Same(Nat.add(total(0n, List.reverse.go(&2, Nat, done, Nil{})), 0n), 1n):
  %Equal.sym(Nat, total(0n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(0n, done), 0n), total_rev(0n, done, Nil{})) : Two.Same(Nat.add(_, 0n), 1n)
  h

def rev_1(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(total(1n, done), 0n), 0n), 1n)) -> Two.Same(Nat.add(total(1n, List.reverse.go(&2, Nat, done, Nil{})), 0n), 1n):
  %Equal.sym(Nat, total(1n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(1n, done), 0n), total_rev(1n, done, Nil{})) : Two.Same(Nat.add(_, 0n), 1n)
  h

def rev_2(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(total(2n, done), 0n), 0n), 1n)) -> Two.Same(Nat.add(total(2n, List.reverse.go(&2, Nat, done, Nil{})), 0n), 1n):
  %Equal.sym(Nat, total(2n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(2n, done), 0n), total_rev(2n, done, Nil{})) : Two.Same(Nat.add(_, 0n), 1n)
  h

def rev_3(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Same(Nat.add(Nat.add(total(3n, done), 0n), 0n), 1n)) -> Two.Same(Nat.add(total(3n, List.reverse.go(&2, Nat, done, Nil{})), 0n), 1n):
  %Equal.sym(Nat, total(3n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(3n, done), 0n), total_rev(3n, done, Nil{})) : Two.Same(Nat.add(_, 0n), 1n)
  h

def rev_4(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b4, n4, Nat.add(total(4n, done), 0n), 0n)) -> Two.Slot(b4, n4, total(4n, List.reverse.go(&2, Nat, done, Nil{})), 0n):
  %Equal.sym(Nat, total(4n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(4n, done), 0n), total_rev(4n, done, Nil{})) : Two.Slot(b4, n4, _, 0n)
  h

def rev_5(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b5, n5, Nat.add(total(5n, done), 0n), 0n)) -> Two.Slot(b5, n5, total(5n, List.reverse.go(&2, Nat, done, Nil{})), 0n):
  %Equal.sym(Nat, total(5n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(5n, done), 0n), total_rev(5n, done, Nil{})) : Two.Slot(b5, n5, _, 0n)
  h

def rev_6(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b6, n6, Nat.add(total(6n, done), 0n), 0n)) -> Two.Slot(b6, n6, total(6n, List.reverse.go(&2, Nat, done, Nil{})), 0n):
  %Equal.sym(Nat, total(6n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(6n, done), 0n), total_rev(6n, done, Nil{})) : Two.Slot(b6, n6, _, 0n)
  h

def rev_7(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: Two.Slot(b7, n7, Nat.add(total(7n, done), 0n), 0n)) -> Two.Slot(b7, n7, total(7n, List.reverse.go(&2, Nat, done, Nil{})), 0n):
  %Equal.sym(Nat, total(7n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(7n, done), 0n), total_rev(7n, done, Nil{})) : Two.Slot(b7, n7, _, 0n)
  h

def rev_15(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(Nat.add(total(15n, done), 0n), 0n), 0n)) -> T.Le(Nat.add(total(15n, List.reverse.go(&2, Nat, done, Nil{})), 0n), 0n):
  %Equal.sym(Nat, total(15n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(15n, done), 0n), total_rev(15n, done, Nil{})) : T.Le(Nat.add(_, 0n), 0n)
  h

def rev_len(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(Nat.add(total(16n, done), 0n), 0n), Nat.add(10n, Nat.add(Nat.add(Nat.add(total(4n, done), 0n), 0n), Nat.add(Nat.add(Nat.add(total(5n, done), 0n), 0n), Nat.add(Nat.add(Nat.add(total(6n, done), 0n), 0n), Nat.add(Nat.add(total(7n, done), 0n), 0n))))))) -> T.Le(Nat.add(total(16n, List.reverse.go(&2, Nat, done, Nil{})), 0n), Nat.add(10n, Nat.add(Nat.add(total(4n, List.reverse.go(&2, Nat, done, Nil{})), 0n), Nat.add(Nat.add(total(5n, List.reverse.go(&2, Nat, done, Nil{})), 0n), Nat.add(Nat.add(total(6n, List.reverse.go(&2, Nat, done, Nil{})), 0n), Nat.add(total(7n, List.reverse.go(&2, Nat, done, Nil{})), 0n)))))):
  %Equal.sym(Nat, total(16n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(16n, done), 0n), total_rev(16n, done, Nil{})) : T.Le(Nat.add(_, 0n), Nat.add(10n, Nat.add(Nat.add(total(4n, List.reverse.go(&2, Nat, done, Nil{})), 0n), Nat.add(Nat.add(total(5n, List.reverse.go(&2, Nat, done, Nil{})), 0n), Nat.add(Nat.add(total(6n, List.reverse.go(&2, Nat, done, Nil{})), 0n), Nat.add(total(7n, List.reverse.go(&2, Nat, done, Nil{})), 0n))))))
  %Equal.sym(Nat, total(4n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(4n, done), 0n), total_rev(4n, done, Nil{})) : T.Le(Nat.add(Nat.add(total(16n, done), 0n), 0n), Nat.add(10n, Nat.add(Nat.add(_, 0n), Nat.add(Nat.add(total(5n, List.reverse.go(&2, Nat, done, Nil{})), 0n), Nat.add(Nat.add(total(6n, List.reverse.go(&2, Nat, done, Nil{})), 0n), Nat.add(total(7n, List.reverse.go(&2, Nat, done, Nil{})), 0n))))))
  %Equal.sym(Nat, total(5n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(5n, done), 0n), total_rev(5n, done, Nil{})) : T.Le(Nat.add(Nat.add(total(16n, done), 0n), 0n), Nat.add(10n, Nat.add(Nat.add(Nat.add(total(4n, done), 0n), 0n), Nat.add(Nat.add(_, 0n), Nat.add(Nat.add(total(6n, List.reverse.go(&2, Nat, done, Nil{})), 0n), Nat.add(total(7n, List.reverse.go(&2, Nat, done, Nil{})), 0n))))))
  %Equal.sym(Nat, total(6n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(6n, done), 0n), total_rev(6n, done, Nil{})) : T.Le(Nat.add(Nat.add(total(16n, done), 0n), 0n), Nat.add(10n, Nat.add(Nat.add(Nat.add(total(4n, done), 0n), 0n), Nat.add(Nat.add(Nat.add(total(5n, done), 0n), 0n), Nat.add(Nat.add(_, 0n), Nat.add(total(7n, List.reverse.go(&2, Nat, done, Nil{})), 0n))))))
  %Equal.sym(Nat, total(7n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(7n, done), 0n), total_rev(7n, done, Nil{})) : T.Le(Nat.add(Nat.add(total(16n, done), 0n), 0n), Nat.add(10n, Nat.add(Nat.add(Nat.add(total(4n, done), 0n), 0n), Nat.add(Nat.add(Nat.add(total(5n, done), 0n), 0n), Nat.add(Nat.add(Nat.add(total(6n, done), 0n), 0n), Nat.add(_, 0n))))))
  h

def rev_left(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +rs: +List<Nat>, +h: T.Le(Nat.add(r, Nat.add(Nat.add(total(16n, done), 0n), Nat.add(Nat.add(total(0n, done), 0n), Nat.add(Nat.add(total(1n, done), 0n), Nat.add(Nat.add(total(2n, done), 0n), Nat.add(total(3n, done), 0n)))))), u)) -> T.Le(Nat.add(r, Nat.add(total(16n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(0n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(1n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(2n, List.reverse.go(&2, Nat, done, Nil{})), total(3n, List.reverse.go(&2, Nat, done, Nil{}))))))), u):
  %Equal.sym(Nat, total(16n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(16n, done), 0n), total_rev(16n, done, Nil{})) : T.Le(Nat.add(r, Nat.add(_, Nat.add(total(0n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(1n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(2n, List.reverse.go(&2, Nat, done, Nil{})), total(3n, List.reverse.go(&2, Nat, done, Nil{}))))))), u)
  %Equal.sym(Nat, total(0n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(0n, done), 0n), total_rev(0n, done, Nil{})) : T.Le(Nat.add(r, Nat.add(Nat.add(total(16n, done), 0n), Nat.add(_, Nat.add(total(1n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(2n, List.reverse.go(&2, Nat, done, Nil{})), total(3n, List.reverse.go(&2, Nat, done, Nil{}))))))), u)
  %Equal.sym(Nat, total(1n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(1n, done), 0n), total_rev(1n, done, Nil{})) : T.Le(Nat.add(r, Nat.add(Nat.add(total(16n, done), 0n), Nat.add(Nat.add(total(0n, done), 0n), Nat.add(_, Nat.add(total(2n, List.reverse.go(&2, Nat, done, Nil{})), total(3n, List.reverse.go(&2, Nat, done, Nil{}))))))), u)
  %Equal.sym(Nat, total(2n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(2n, done), 0n), total_rev(2n, done, Nil{})) : T.Le(Nat.add(r, Nat.add(Nat.add(total(16n, done), 0n), Nat.add(Nat.add(total(0n, done), 0n), Nat.add(Nat.add(total(1n, done), 0n), Nat.add(_, total(3n, List.reverse.go(&2, Nat, done, Nil{}))))))), u)
  %Equal.sym(Nat, total(3n, List.reverse.go(&2, Nat, done, Nil{})), Nat.add(total(3n, done), 0n), total_rev(3n, done, Nil{})) : T.Le(Nat.add(r, Nat.add(Nat.add(total(16n, done), 0n), Nat.add(Nat.add(total(0n, done), 0n), Nat.add(Nat.add(total(1n, done), 0n), Nat.add(Nat.add(total(2n, done), 0n), _))))), u)
  h

# The next tick starts from the order that the last one left.
def ord_over(+u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +done: +List<Nat>, +h: Ord(0n, u, b4, n4, b5, n5, b6, n6, b7, n7, done, Nil{})) -> Ord(1n, 60n, b4, n4, b5, n5, b6, n6, b7, n7, Nil{}, List.reverse.go(&2, Nat, done, Nil{})):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  +fourteen = {T.lin(T.Claim{T.V{0n}, T.K{14n}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{12n}}}, T.Claim{T.Plus{T.K{0n}, T.V{1n}}, T.K{1n}}, T.Claim{T.Plus{T.K{0n}, T.V{2n}}, T.K{1n}}], [total(16n, done), total(6n, done), total(7n, done)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{12n}}}, [T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.K{0n}, T.V{3n}}, T.Plus{T.Plus{T.K{0n}, T.V{4n}}, T.Plus{T.Plus{T.K{0n}, T.V{1n}}, T.Plus{T.K{0n}, T.V{2n}}}}}}}, T.Claim{T.Plus{T.K{0n}, T.V{3n}}, T.K{1n}}, T.Claim{T.Plus{T.K{0n}, T.V{4n}}, T.K{1n}}], [total(16n, done), total(6n, done), total(7n, done), total(4n, done), total(5n, done)], (hlen, (Two.slot_most(b4, n4, 0n, total(4n, done), h4), (Two.slot_most(b5, n5, 0n, total(5n, done), h5), Unit{}))), {==}) : T.Le(total(16n, done), Nat.add(Nat.add(total(6n, done), total(7n, done)), 12n))}, (Two.slot_most(b6, n6, 0n, total(6n, done), h6), (Two.slot_most(b7, n7, 0n, total(7n, done), h7), Unit{}))), {==}) : T.Le(total(16n, done), 14n)}
  (rev_0(1n, 60n, b4, n4, b5, n5, b6, n6, b7, n7, done, Nil{}, Two.turn_over(total(0n, done), h0)), (rev_1(1n, 60n, b4, n4, b5, n5, b6, n6, b7, n7, done, Nil{}, Two.turn_over(total(1n, done), h1)), (rev_2(1n, 60n, b4, n4, b5, n5, b6, n6, b7, n7, done, Nil{}, Two.turn_over(total(2n, done), h2)), (rev_3(1n, 60n, b4, n4, b5, n5, b6, n6, b7, n7, done, Nil{}, Two.turn_over(total(3n, done), h3)), (rev_4(1n, 60n, b4, n4, b5, n5, b6, n6, b7, n7, done, Nil{}, Two.slot_over(b4, n4, total(4n, done), h4)), (rev_5(1n, 60n, b4, n4, b5, n5, b6, n6, b7, n7, done, Nil{}, Two.slot_over(b5, n5, total(5n, done), h5)), (rev_6(1n, 60n, b4, n4, b5, n5, b6, n6, b7, n7, done, Nil{}, Two.slot_over(b6, n6, total(6n, done), h6)), (rev_7(1n, 60n, b4, n4, b5, n5, b6, n6, b7, n7, done, Nil{}, Two.slot_over(b7, n7, total(7n, done), h7)), (rev_15(1n, 60n, b4, n4, b5, n5, b6, n6, b7, n7, done, Nil{}, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.K{0n}}, T.K{0n}}, [T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.K{0n}}], [total(15n, done)], (h15, Unit{}), {==})), (rev_len(1n, 60n, b4, n4, b5, n5, b6, n6, b7, n7, done, Nil{}, T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.K{0n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.K{0n}}, T.Plus{T.Plus{T.Plus{T.V{2n}, T.K{0n}}, T.K{0n}}, T.Plus{T.Plus{T.Plus{T.V{3n}, T.K{0n}}, T.K{0n}}, T.Plus{T.Plus{T.V{4n}, T.K{0n}}, T.K{0n}}}}}}}, [T.Claim{T.Plus{T.K{0n}, T.V{0n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.K{0n}, T.V{1n}}, T.Plus{T.Plus{T.K{0n}, T.V{2n}}, T.Plus{T.Plus{T.K{0n}, T.V{3n}}, T.Plus{T.K{0n}, T.V{4n}}}}}}}], [total(16n, done), total(4n, done), total(5n, done), total(6n, done), total(7n, done)], (hlen, Unit{}), {==})), rev_left(1n, 60n, b4, n4, b5, n5, b6, n6, b7, n7, done, Nil{}, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.Plus{T.Plus{T.V{2n}, T.K{0n}}, T.Plus{T.Plus{T.V{3n}, T.K{0n}}, T.Plus{T.V{4n}, T.K{0n}}}}}}}, T.K{60n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{16n}}, T.Claim{T.Plus{T.K{0n}, T.V{3n}}, T.K{1n}}, T.Claim{T.Plus{T.K{0n}, T.V{4n}}, T.K{1n}}], [total(16n, done), total(0n, done), total(1n, done), total(2n, done), total(3n, done)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{16n}}, [T.Claim{T.V{0n}, T.K{14n}}, T.Claim{T.Plus{T.K{0n}, T.V{1n}}, T.K{1n}}, T.Claim{T.Plus{T.K{0n}, T.V{2n}}, T.K{1n}}], [total(16n, done), total(0n, done), total(1n, done)], (fourteen, (Two.same_l(Nat.add(0n, total(0n, done)), 1n, h0), (Two.same_l(Nat.add(0n, total(1n, done)), 1n, h1), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(total(16n, done), total(0n, done)), total(1n, done)), 16n)}, (Two.same_l(Nat.add(0n, total(2n, done)), 1n, h2), (Two.same_l(Nat.add(0n, total(3n, done)), 1n, h3), Unit{}))), {==}))))))))))))

# At a tick's start nobody had a turn: at most fourteen entries wait, and the fuel is ample.
def ord_full(+r: Nat, +u: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +b7: Two.Pos, +n7: Nat, +rs: +List<Nat>, +h: Ord(r, u, b4, n4, b5, n5, b6, n6, b7, n7, Nil{}, rs)) -> Ord(1n, 60n, b4, n4, b5, n5, b6, n6, b7, n7, Nil{}, rs):
  (+h0, +r0) = h
  (+h1, +r1) = r0
  (+h2, +r2) = r1
  (+h3, +r3) = r2
  (+h4, +r4) = r3
  (+h5, +r5) = r4
  (+h6, +r6) = r5
  (+h7, +r7) = r6
  (+h15, +r8) = r7
  (+hlen, +hleft) = r8
  +fourteen = {T.lin(T.Claim{T.V{0n}, T.K{14n}}, [T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{12n}}}, T.Claim{T.Plus{T.V{1n}, T.K{0n}}, T.K{1n}}, T.Claim{T.Plus{T.V{2n}, T.K{0n}}, T.K{1n}}], [total(16n, rs), total(6n, rs), total(7n, rs)], ({T.lin(T.Claim{T.V{0n}, T.Plus{T.Plus{T.V{1n}, T.V{2n}}, T.K{12n}}}, [T.Claim{T.Plus{T.V{0n}, T.K{0n}}, T.Plus{T.K{10n}, T.Plus{T.Plus{T.V{3n}, T.K{0n}}, T.Plus{T.Plus{T.V{4n}, T.K{0n}}, T.Plus{T.Plus{T.V{1n}, T.K{0n}}, T.Plus{T.V{2n}, T.K{0n}}}}}}}, T.Claim{T.Plus{T.V{3n}, T.K{0n}}, T.K{1n}}, T.Claim{T.Plus{T.V{4n}, T.K{0n}}, T.K{1n}}], [total(16n, rs), total(6n, rs), total(7n, rs), total(4n, rs), total(5n, rs)], (hlen, (Two.slot_most(b4, n4, total(4n, rs), 0n, h4), (Two.slot_most(b5, n5, total(5n, rs), 0n, h5), Unit{}))), {==}) : T.Le(total(16n, rs), Nat.add(Nat.add(total(6n, rs), total(7n, rs)), 12n))}, (Two.slot_most(b6, n6, total(6n, rs), 0n, h6), (Two.slot_most(b7, n7, total(7n, rs), 0n, h7), Unit{}))), {==}) : T.Le(total(16n, rs), 14n)}
  (h0, (h1, (h2, (h3, (h4, (h5, (h6, (h7, (h15, (hlen, T.lin(T.Claim{T.Plus{T.K{1n}, T.Plus{T.V{0n}, T.Plus{T.V{1n}, T.Plus{T.V{2n}, T.Plus{T.V{3n}, T.V{4n}}}}}}, T.K{60n}}, [T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{16n}}, T.Claim{T.Plus{T.V{3n}, T.K{0n}}, T.K{1n}}, T.Claim{T.Plus{T.V{4n}, T.K{0n}}, T.K{1n}}], [total(16n, rs), total(0n, rs), total(1n, rs), total(2n, rs), total(3n, rs)], ({T.lin(T.Claim{T.Plus{T.Plus{T.V{0n}, T.V{1n}}, T.V{2n}}, T.K{16n}}, [T.Claim{T.V{0n}, T.K{14n}}, T.Claim{T.Plus{T.V{1n}, T.K{0n}}, T.K{1n}}, T.Claim{T.Plus{T.V{2n}, T.K{0n}}, T.K{1n}}], [total(16n, rs), total(0n, rs), total(1n, rs)], (fourteen, (Two.same_l(Nat.add(total(0n, rs), 0n), 1n, h0), (Two.same_l(Nat.add(total(1n, rs), 0n), 1n, h1), Unit{}))), {==}) : T.Le(Nat.add(Nat.add(total(16n, rs), total(0n, rs)), total(1n, rs)), 16n)}, (Two.same_l(Nat.add(total(2n, rs), 0n), 1n, h2), (Two.same_l(Nat.add(total(3n, rs), 0n), 1n, h3), Unit{}))), {==})))))))))))

# A feed puts an item on belt 6 or 7.

def ord_in6(+b6: Two.Pos, +n6: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b7: Two.Pos, +n7: Nat, +rs: +List<Nat>, +bx: Two.Pos, +h: Ord(1n, 60n, b4, n4, b5, n5, b6, n6, b7, n7, Nil{}, rs)) -> Ord(1n, 60n, b4, n4, b5, n5, bx, 0n, b7, n7, Nil{}, M.wake(Nat.is_eq(n6, 60n), 6n, rs)):
  ord_full(0n, 60n, b4, n4, b5, n5, bx, 0n, b7, n7, M.wake(Nat.is_eq(n6, 60n), 6n, rs), ord_wake6(Nat.is_eq(n6, 60n), 60n, b4, n4, b5, n5, b6, n6, b7, n7, Nil{}, rs, bx, {==}, h))

def ord_in7(+b7: Two.Pos, +n7: Nat, +b4: Two.Pos, +n4: Nat, +b5: Two.Pos, +n5: Nat, +b6: Two.Pos, +n6: Nat, +rs: +List<Nat>, +bx: Two.Pos, +h: Ord(1n, 60n, b4, n4, b5, n5, b6, n6, b7, n7, Nil{}, rs)) -> Ord(1n, 60n, b4, n4, b5, n5, b6, n6, bx, 0n, Nil{}, M.wake(Nat.is_eq(n7, 60n), 7n, rs)):
  ord_full(0n, 60n, b4, n4, b5, n5, b6, n6, bx, 0n, M.wake(Nat.is_eq(n7, 60n), 7n, rs), ord_wake7(Nat.is_eq(n7, 60n), 60n, b4, n4, b5, n5, b6, n6, b7, n7, Nil{}, rs, bx, {==}, h))
