# ---- The feed of belt @k ----

# Between the rounds of a feed (tu and dl are picked by the proof).
def FI@k(+q: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: Fd) -> Data:
  match f:
    case Fd{+level, +count, +b, +n, +todo}:
      Sigma<&2, &2, Nat, tu => Sigma<&2, &2, Dl, dl => M.Both(Sch30(c, x, 0n, 0n, tu, b, dl), M.Both(Last29(dl), M.Both(K30(md, u, rho, hold(level, u, h), tu), M.Both(Le(q, tu), M.Both(Nz(b, n), @Cn(todo, done, n))))))>>

# After the feed.
def FO@k(+c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: Fd) -> Data:
  match f:
    case Fd{+level, +count, +b, +n, +todo}:
      Sigma<&2, &2, Nat, tu => Sigma<&2, &2, Dl, dl => M.Both(Sch30(c, x, 0n, 0n, tu, b, dl), M.Both(K30(md, u, rho, hold(level, u, h), tu), M.Both(Le(1n, tu), M.Both(Nz(b, n), @Cn(todo, done, n)))))>>

def rel@k(+q0: Nat, +q1: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, +level: Nat, +count: Nat, +b: Pos, +n: Nat, +todo: +List<Nat>,
  +has: M.Yes(Nat.is_le(1n, level)), +room: M.Yes(can3(True{}, b)), +le: Le(q1, 30n), +fi: FI@k(q0, c, x, md, u, h, rho, done, na, nb, Fd{level, count, b, n, todo})) ->
    FI@k(q1, c, x, md, u, h, rho, done, na, nb, Fd{Nat.sub(level, 1n), 1n+count, pushed(b), 0n, M.wake(Nat.is_eq(n, 60n), @kn, todo)}):
  (+tu, +r0) = fi
  (+dl, +r1) = r0
  (+sch, +r2) = r1
  (+l29, +r3) = r2
  (+kk, +r4) = r3
  (+ql, +r5) = r4
  (+nz, +cn) = r5
  +ad = {add30(c, x, tu, b, dl, sch, l29, room) : M.Both(Sch30(c, x, 0n, 0n, Nat.add(30n, tu), pushed(b), snoc29(dl)), Last29(snoc29(dl)))}
  +ad1 = {T.first(Sch30(c, x, 0n, 0n, Nat.add(30n, tu), pushed(b), snoc29(dl)), Last29(snoc29(dl)), ad) : Sch30(c, x, 0n, 0n, Nat.add(30n, tu), pushed(b), snoc29(dl))}
  +ad2 = {T.second(Sch30(c, x, 0n, 0n, Nat.add(30n, tu), pushed(b), snoc29(dl)), Last29(snoc29(dl)), ad) : Last29(snoc29(dl))}
  +lg = {let_go(level, u, h, has) : M.Both(Le(u, hold(level, u, h)), Le(Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h)))}
  +lg1 = {T.first(Le(u, hold(level, u, h)), Le(Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h)), lg) : Le(u, hold(level, u, h))}
  +lg2 = {T.second(Le(u, hold(level, u, h)), Le(Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h)), lg) : Le(Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h))}
  (Nat.add(30n, tu), (snoc29(dl), (ad1, (ad2,
    (k_more30(md, u, rho, Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h), Nat.add(30n, tu), lg2, k_round30(md, u, rho, hold(level, u, h), tu, kk, lg1)),
      (@lin{{q1 <= 30 + tu ||| q1 <= 30 :: le}}, (nz_pushed(b), cn_push@k(Nat.is_eq(n, 60n), todo, done, n, na, nb, {==}, cn))))))))

def round@k(ok: Bool, +q: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, +level: Nat, +count: Nat, +b: Pos, +n: Nat, +todo: +List<Nat>,
  +e: {Nat.is_le(1n, level) && can3(True{}, b) == ok : Bool}, +le: Le(q, 30n), +fi: FI@k(q, c, x, md, u, h, rho, done, na, nb, Fd{level, count, b, n, todo})) -> FI@k(q, c, x, md, u, h, rho, done, na, nb, mfed(ok, @kn, level, 1n, count, b, n, todo)):
  match ok:
    case True{}:
      rel@k(q, q, c, x, md, u, h, rho, done, na, nb, level, count, b, n, todo, M.left(Nat.is_le(1n, level), can3(True{}, b), e), M.right(Nat.is_le(1n, level), can3(True{}, b), e), le, fi)
    case False{}:
      fi

def go@k(rounds: Nat, +q: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: Fd, +le: Le(q, 30n), +fi: FI@k(q, c, x, md, u, h, rho, done, na, nb, f)) -> FI@k(q, c, x, md, u, h, rho, done, na, nb, mfill.go(rounds, @kn, True{}, 1n, f)):
  match rounds:
    case 0n:
      fi
    case 1n+p:
      match f:
        case Fd{+level, +count, +b, +n, +todo}:
          go@k(p, q, c, x, md, u, h, rho, done, na, nb, mfed(Nat.is_le(1n, level) && can3(True{}, b), @kn, level, 1n, count, b, n, todo), le, round@k(Nat.is_le(1n, level) && can3(True{}, b), q, c, x, md, u, h, rho, done, na, nb, level, count, b, n, todo, {==}, le, fi))

# The first round: either an item goes in, or there is none at hand.
def first@k(ok: Bool, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, +level: Nat, +count: Nat, +b: Pos, +n: Nat, +todo: +List<Nat>,
  +e: {Nat.is_le(1n, level) && can3(True{}, b) == ok : Bool}, +free: M.Yes(can3(True{}, b)), +low: Low(level, u, h), +md1: Le(1n, md), +fi: FI@k(0n, c, x, md, u, h, rho, done, na, nb, Fd{level, count, b, n, todo})) -> FI@k(1n, c, x, md, u, h, rho, done, na, nb, mfed(ok, @kn, level, 1n, count, b, n, todo)):
  match ok:
    case True{}:
      rel@k(0n, 1n, c, x, md, u, h, rho, done, na, nb, level, count, b, n, todo, M.left(Nat.is_le(1n, level), can3(True{}, b), e), M.right(Nat.is_le(1n, level), can3(True{}, b), e), {==}, fi)
    case False{}:
      (+tu, +r0) = fi
      (+dl, +r1) = r0
      (+sch, +r2) = r1
      (+l29, +r3) = r2
      (+kk, +r4) = r3
      (+ql, +r5) = r4
      (+nz, +cn) = r5
      (tu, (dl, (sch, (l29, (kk, (k_wait30(level, md, u, h, rho, tu, and_no(Nat.is_le(1n, level), can3(True{}, b), e, free), low, kk, md1), (nz, cn)))))))

def fi_fo@k(+c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: Fd, +fi: FI@k(1n, c, x, md, u, h, rho, done, na, nb, f)) -> FO@k(c, x, md, u, h, rho, done, na, nb, f):
  match f:
    case Fd{+level, +count, +b, +n, +todo}:
      (+tu, +r0) = fi
      (+dl, +r1) = r0
      (+sch, +r2) = r1
      (+l29, +r3) = r2
      (+kk, +r4) = r3
      (+ql, +r5) = r4
      (+nz, +cn) = r5
      (tu, (dl, (sch, (kk, (ql, (nz, cn))))))

def cap@k(+c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: Fd, +rho2: Le(rho, Nat.add(md, md)), +fo: FO@k(c, x, md, u, h, rho, done, na, nb, f)) -> FO@k(c, x, md, u, h, rho, done, na, nb, mcap(1n, f)):
  match f:
    case Fd{+level, +count, +b, +n, +todo}:
      (+tu, +r0) = fo
      (+dl, +r1) = r0
      (+sch, +r2) = r1
      (+kk, +r3) = r2
      (+ql, +r4) = r3
      (+nz, +cn) = r4
      +k2 = {(%Equal.sym(Nat, Nat.min(level, 5n), pk(Nat.is_le(level, 5n), level, 5n), min_eq(level, 5n)) : K30(md, u, rho, hold(_, u, h), tu);
        k_cut30(Nat.is_le(level, 5n), md, u, rho, level, h, tu, kk, rho2)) : K30(md, u, rho, hold(Nat.min(level, 5n), u, h), tu)}
      (tu, (dl, (sch, (k2, (ql, (nz, cn))))))

# An open entrance with room: the items go in.
def feed_open@k(+c: Nat, +x: Nat, +tu: Nat, +b: Pos, +dl: Dl, +lo: U32, +n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +na: Nat, +nb: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +level: Nat, +opn: T.Below(M.gap(), lo),
  +sch: Sch30(c, x, 0n, 0n, tu, b, dl), +lof: LoF(b, dl, lo), +kk: K30(md, u, rho, hold(level, u, h), tu), +nz: Nz(b, n), +cn: @Cn(todo, done, n),
  +low: Low(level, u, h), +md1: Le(1n, md), +rho2: Le(rho, Nat.add(md, md)), +free: M.Yes(can3(True{}, b))) ->
    FO@k(c, x, md, u, h, rho, done, na, nb, mcap(1n, mfill.go(5n, @kn, True{}, 1n, mfed(Nat.is_le(1n, level) && can3(True{}, b), @kn, level, 1n, 0n, b, n, todo)))):
  +rp = {repick30(c, x, tu, b, dl, lo, sch, lof, opn) : M.Both(Sch30(c, x, 0n, 0n, tu, b, cut(dl)), Last29(cut(dl)))}
  +rp1 = {T.first(Sch30(c, x, 0n, 0n, tu, b, cut(dl)), Last29(cut(dl)), rp) : Sch30(c, x, 0n, 0n, tu, b, cut(dl))}
  +rp2 = {T.second(Sch30(c, x, 0n, 0n, tu, b, cut(dl)), Last29(cut(dl)), rp) : Last29(cut(dl))}
  cap@k(c, x, md, u, h, rho, done, na, nb, mfill.go(5n, @kn, True{}, 1n, mfed(Nat.is_le(1n, level) && can3(True{}, b), @kn, level, 1n, 0n, b, n, todo)), rho2,
    fi_fo@k(c, x, md, u, h, rho, done, na, nb, mfill.go(5n, @kn, True{}, 1n, mfed(Nat.is_le(1n, level) && can3(True{}, b), @kn, level, 1n, 0n, b, n, todo)),
      go@k(5n, 1n, c, x, md, u, h, rho, done, na, nb, mfed(Nat.is_le(1n, level) && can3(True{}, b), @kn, level, 1n, 0n, b, n, todo), {==},
        first@k(Nat.is_le(1n, level) && can3(True{}, b), c, x, md, u, h, rho, done, na, nb, level, 0n, b, n, todo, {==}, free, low, md1,
          (tu, (cut(dl), (rp1, (rp2, (kk, (A.zero_le(tu), (nz, cn))))))))))) 

def feedt@k(open: Bool, +c: Nat, +x: Nat, +tu: Nat, +b: Pos, +dl: Dl, +lo: U32, +n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +na: Nat, +nb: Nat, +md: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat, +rc: Nat, +kd: Nat, +level: Nat,
  +eo: {U32.is_le(M.gap(), lo) == open : Bool},
  +sch: Sch30(c, x, 0n, 0n, tu, b, dl), +lof: LoF(b, dl, lo), +kt: K30(md, 1n+gp, Nat.add(rc, kd), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu), +nz: Nz(b, n), +cn: @Cn(todo, done, n),
  +low: Low(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), +md1: Le(1n, md), +rho2: Le(Nat.add(rc, kd), Nat.add(md, md))) ->
    FO@k(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, mfill(@kn, open, M.ones(came), 1n, level, b, n, todo)):
  match open:
    case False{}:
      %Equal.sym(Fd, mfill.go(6n, @kn, False{}, 1n, Fd{Nat.add(M.ones(came), level), 0n, b, n, todo}), Fd{Nat.add(M.ones(came), level), 0n, b, n, todo}, go_shut(6n, @kn, False{}, 1n, Nat.add(M.ones(came), level), 0n, b, n, todo, {==})) : FO@k(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, mcap(1n, _))
      cap@k(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, Fd{Nat.add(M.ones(came), level), 0n, b, n, todo}, rho2, (one_up(tu), (dl, (shut30(tu, c, x, b, dl, lo, sch, lof, eo), (k_up30(md, 1n+gp, Nat.add(rc, kd), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu, kt), (one_up_pos(tu), (nz, cn)))))))
    case True{}:
      match b:
        case P0{}:
          feed_open@k(c, x, tu, P0{}, dl, lo, n, todo, done, na, nb, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), Nat.add(M.ones(came), level), eo, sch, lof, kt, nz, cn, low, md1, rho2, {==})
        case P1{+p}:
          feed_open@k(c, x, tu, P1{p}, dl, lo, n, todo, done, na, nb, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), Nat.add(M.ones(came), level), eo, sch, lof, kt, nz, cn, low, md1, rho2, {==})
        case P2{+p, +q}:
          feed_open@k(c, x, tu, P2{p, q}, dl, lo, n, todo, done, na, nb, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), Nat.add(M.ones(came), level), eo, sch, lof, kt, nz, cn, low, md1, rho2, {==})
        case P3{+p, +q, +r}:
          %Equal.sym(Fd, mfill.go(6n, @kn, True{}, 1n, Fd{Nat.add(M.ones(came), level), 0n, P3{p, q, r}, n, todo}), Fd{Nat.add(M.ones(came), level), 0n, P3{p, q, r}, n, todo}, go_shut(6n, @kn, True{}, 1n, Nat.add(M.ones(came), level), 0n, P3{p, q, r}, n, todo, {==})) : FO@k(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, mcap(1n, _))
          cap@k(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, Fd{Nat.add(M.ones(came), level), 0n, P3{p, q, r}, n, todo}, rho2, (one_up(tu), (dl, (full30(tu, c, x, p, q, r, dl, sch), (k_up30(md, 1n+gp, Nat.add(rc, kd), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu, kt), (one_up_pos(tu), (nz, cn)))))))

# The feed of belt @k with an item or none: the schedule holds after it, with the demand of this tick added to the clock.
def feed@k(open: Bool, +c: Nat, +x: Nat, +tu: Nat, +b: Pos, +dl: Dl, +lo: U32, +n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +na: Nat, +nb: Nat, +md: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat, +rc: Nat, +kd: Nat, +level: Nat,
  +eo: {U32.is_le(M.gap(), lo) == open : Bool},
  +sch: Sch30(c, x, 0n, 0n, tu, b, dl), +lof: LoF(b, dl, lo), +kk: K30(md, 1n+gp, rc, hold(level, 1n+gp, g), tu), +nz: Nz(b, n), +cn: @Cn(todo, done, n),
  +sup: Le(Nat.mul(kd, 1n+gp), Nat.mul(30n, Nat.mul(md, gn))), +low: Low(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), +md1: Le(1n, md), +rho2: Le(Nat.add(rc, kd), Nat.add(md, md))) ->
    FO@k(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, mfill(@kn, open, M.ones(came), 1n, level, b, n, todo)):
  feedt@k(open, c, x, tu, b, dl, lo, n, todo, done, na, nb, md, gn, gp, came, g, rc, kd, level, eo, sch, lof, k_tick30(md, gn, gp, came, g, rc, kd, level, tu, kk, sup), nz, cn, low, md1, rho2)
