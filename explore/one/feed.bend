# ---- The feed of belt @k (period @P) ----

# More hold is as good.
def k_more@P(+md: Nat, +u: Nat, +rho: Nat, +a: Nat, +b: Nat, +tu: Nat, +le: Le(a, b), +k: K@P(md, u, rho, a, tu)) -> K@P(md, u, rho, b, tu):
  @lin{{@P*mu + ru <= @P*mb + t ||| @P*mu + ru <= @P*ma + t :: k ||| @P*ma <= @P*mb :: A.mul_le_mul_l(@Pn, Nat.mul(md, a), Nat.mul(md, b), A.mul_le_mul_l(md, a, b, le)) ||| mu := Nat.mul(md, u) ||| ru := Nat.mul(rho, u) ||| ma := Nat.mul(md, a) ||| mb := Nat.mul(md, b) ||| t := Nat.mul(Nat.mul(md, u), tu)}}

# Five items cover more than a tick ever needs.
def k_five@P(+md: Nat, +u: Nat, +rho: Nat, +level: Nat, +h: Nat, +tu: Nat, +five: Le(5n, level), +rho2: Le(rho, Nat.add(md, md))) -> K@P(md, u, rho, hold(level, u, h), tu):
  +lv = {A.le_trans(Nat.add(u, u), Nat.mul(5n, u), hold(level, u, h),
    @lin{{u + u <= u + (u + (u + (u + (u + 0))))}},
    A.le_trans(Nat.mul(5n, u), Nat.mul(level, u), hold(level, u, h), A.mul_le_mul_r(5n, level, u, five), A.le_add_r(Nat.mul(level, u), h))) : Le(Nat.add(u, u), hold(level, u, h))}
  @lin{{@P*mu + ru <= @P*mv + t ||| ru <= m2 :: A.mul_le_mul_r(rho, Nat.add(md, md), u, rho2) ||| m2 <= mu + mu :: A.le_of_eq(Nat.mul(Nat.add(md, md), u), Nat.add(Nat.mul(md, u), Nat.mul(md, u)), A.add_mul(md, md, u)) ||| @P*(mu + mu) <= @P*mv :: A.mul_le_mul_l(@Pn, Nat.add(Nat.mul(md, u), Nat.mul(md, u)), Nat.mul(md, hold(level, u, h)), A.le_trans(Nat.add(Nat.mul(md, u), Nat.mul(md, u)), Nat.mul(md, Nat.add(u, u)), Nat.mul(md, hold(level, u, h)), A.le_of_eq(Nat.add(Nat.mul(md, u), Nat.mul(md, u)), Nat.mul(md, Nat.add(u, u)), Equal.sym(Nat, Nat.mul(md, Nat.add(u, u)), Nat.add(Nat.mul(md, u), Nat.mul(md, u)), A.mul_add(md, u, u))), A.mul_le_mul_l(md, Nat.add(u, u), hold(level, u, h), lv))) ||| mu := Nat.mul(md, u) ||| ru := Nat.mul(rho, u) ||| m2 := Nat.mul(Nat.add(md, md), u) ||| mv := Nat.mul(md, hold(level, u, h)) ||| t := Nat.mul(Nat.mul(md, u), tu)}}

def k_cut@P(c: Bool, +md: Nat, +u: Nat, +rho: Nat, +level: Nat, +h: Nat, +tu: Nat, +k: K@P(md, u, rho, hold(level, u, h), tu), +rho2: Le(rho, Nat.add(md, md))) ->
    K@P(md, u, rho, hold(pk(c, level, 5n), u, h), tu):
  match c:
    case True{}:
      k
    case False{}:
      k_five@P(md, u, rho, 5n, h, tu, {==}, rho2)

# A full inlet owes nothing after the tick.
def own@P(c: Bool, +md: Nat, +gn: Nat, +gp: Nat, +rho: Nat, +level: Nat, +tu: Nat, +came: Bool, +g: Nat, +e: {Nat.is_le(5n, level) == c : Bool},
  +k: K@P(md, 1n+gp, rho, hold(level, 1n+gp, owe(False{}, gn, gp, came, g)), tu), +rho2: Le(rho, Nat.add(md, md))) ->
    K@P(md, 1n+gp, rho, hold(level, 1n+gp, owe(c, gn, gp, came, g)), tu):
  match c:
    case True{}:
      k_five@P(md, 1n+gp, rho, level, 0n, tu, e, rho2)
    case False{}:
      k

# Between the rounds of a feed (tu and dl are picked by the proof).
def FI@P(+q: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: Fd) -> Data:
  match f:
    case Fd{+level, +count, +b, +n, +todo}:
      Sigma<&2, &2, Nat, tu => Sigma<&2, &2, Dl, dl => M.Both(Sch@P(c, x, 0n, 0n, tu, b, dl), M.Both(Last29(dl), M.Both(K@P(md, u, rho, hold(level, u, h), tu), M.Both(Le(q, tu), M.Both(Nz(b, n), @Cn(todo, done, n))))))>>

# After the feed.
def FO@P(+c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: Fd) -> Data:
  match f:
    case Fd{+level, +count, +b, +n, +todo}:
      Sigma<&2, &2, Nat, tu => Sigma<&2, &2, Dl, dl => M.Both(Sch@P(c, x, 0n, 0n, tu, b, dl), M.Both(K@P(md, u, rho, hold(level, u, h), tu), M.Both(Le(1n, tu), M.Both(Nz(b, n), @Cn(todo, done, n)))))>>

def rel@P(+q0: Nat, +q1: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, +level: Nat, +count: Nat, +b: Pos, +n: Nat, +todo: +List<Nat>,
  +has: M.Yes(Nat.is_le(1n, level)), +room: M.Yes(can3(True{}, b)), +le: Le(q1, @Pn), +fi: FI@P(q0, c, x, md, u, h, rho, done, na, nb, Fd{level, count, b, n, todo})) ->
    FI@P(q1, c, x, md, u, h, rho, done, na, nb, Fd{Nat.sub(level, 1n), 1n+count, pushed(b), 0n, M.wake(Nat.is_eq(n, 60n), @kn, todo)}):
  (+tu, +r0) = fi
  (+dl, +r1) = r0
  (+sch, +r2) = r1
  (+l29, +r3) = r2
  (+kk, +r4) = r3
  (+ql, +r5) = r4
  (+nz, +cn) = r5
  +ad = {add@P(c, x, tu, b, dl, sch, l29, room) : M.Both(Sch@P(c, x, 0n, 0n, Nat.add(@Pn, tu), pushed(b), snoc29(dl)), Last29(snoc29(dl)))}
  +ad1 = {T.first(Sch@P(c, x, 0n, 0n, Nat.add(@Pn, tu), pushed(b), snoc29(dl)), Last29(snoc29(dl)), ad) : Sch@P(c, x, 0n, 0n, Nat.add(@Pn, tu), pushed(b), snoc29(dl))}
  +ad2 = {T.second(Sch@P(c, x, 0n, 0n, Nat.add(@Pn, tu), pushed(b), snoc29(dl)), Last29(snoc29(dl)), ad) : Last29(snoc29(dl))}
  +lg = {let_go(level, u, h, has) : M.Both(Le(u, hold(level, u, h)), Le(Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h)))}
  +lg1 = {T.first(Le(u, hold(level, u, h)), Le(Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h)), lg) : Le(u, hold(level, u, h))}
  +lg2 = {T.second(Le(u, hold(level, u, h)), Le(Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h)), lg) : Le(Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h))}
  (Nat.add(@Pn, tu), (snoc29(dl), (ad1, (ad2,
    (k_more@P(md, u, rho, Nat.sub(hold(level, u, h), u), hold(Nat.sub(level, 1n), u, h), Nat.add(@Pn, tu), lg2, k_round@P(md, u, rho, hold(level, u, h), tu, kk, lg1)),
      (@lin{{q1 <= @P + tu ||| q1 <= @P :: le}}, (nz_pushed(b), cn_push@k(Nat.is_eq(n, 60n), todo, done, n, na, nb, {==}, cn))))))))

def round@P(ok: Bool, +q: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, +level: Nat, +count: Nat, +b: Pos, +n: Nat, +todo: +List<Nat>,
  +e: {Nat.is_le(1n, level) && can3(True{}, b) == ok : Bool}, +le: Le(q, @Pn), +fi: FI@P(q, c, x, md, u, h, rho, done, na, nb, Fd{level, count, b, n, todo})) -> FI@P(q, c, x, md, u, h, rho, done, na, nb, mfed(ok, @kn, level, 1n, count, b, n, todo)):
  match ok:
    case True{}:
      rel@P(q, q, c, x, md, u, h, rho, done, na, nb, level, count, b, n, todo, M.left(Nat.is_le(1n, level), can3(True{}, b), e), M.right(Nat.is_le(1n, level), can3(True{}, b), e), le, fi)
    case False{}:
      fi

def go@P(rounds: Nat, +q: Nat, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: Fd, +le: Le(q, @Pn), +fi: FI@P(q, c, x, md, u, h, rho, done, na, nb, f)) -> FI@P(q, c, x, md, u, h, rho, done, na, nb, mfill.go(rounds, @kn, True{}, 1n, f)):
  match rounds:
    case 0n:
      fi
    case 1n+p:
      match f:
        case Fd{+level, +count, +b, +n, +todo}:
          go@P(p, q, c, x, md, u, h, rho, done, na, nb, mfed(Nat.is_le(1n, level) && can3(True{}, b), @kn, level, 1n, count, b, n, todo), le, round@P(Nat.is_le(1n, level) && can3(True{}, b), q, c, x, md, u, h, rho, done, na, nb, level, count, b, n, todo, {==}, le, fi))

# With no item at hand the next one is not due yet.
def k_wait@P(level: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +tu: Nat, +none: M.No(Nat.is_le(1n, level)), +low: Low(level, u, h), +k: K@P(md, u, rho, hold(level, u, h), tu), +md1: Le(1n, md)) -> Le(1n, tu):
  match level:
    case 0n:
      k_pos@P(md, u, rho, h, tu, k, low, md1)
    case 1n+(+l):
      Empty.absurd(Le(1n, tu), yes_no(Nat.is_le(1n, 1n+l), A.zero_le(l), none))

# The first round: either an item goes in, or there is none at hand.
def first@P(ok: Bool, +c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, +level: Nat, +count: Nat, +b: Pos, +n: Nat, +todo: +List<Nat>,
  +e: {Nat.is_le(1n, level) && can3(True{}, b) == ok : Bool}, +free: M.Yes(can3(True{}, b)), +low: Low(level, u, h), +md1: Le(1n, md), +fi: FI@P(0n, c, x, md, u, h, rho, done, na, nb, Fd{level, count, b, n, todo})) -> FI@P(1n, c, x, md, u, h, rho, done, na, nb, mfed(ok, @kn, level, 1n, count, b, n, todo)):
  match ok:
    case True{}:
      rel@P(0n, 1n, c, x, md, u, h, rho, done, na, nb, level, count, b, n, todo, M.left(Nat.is_le(1n, level), can3(True{}, b), e), M.right(Nat.is_le(1n, level), can3(True{}, b), e), {==}, fi)
    case False{}:
      (+tu, +r0) = fi
      (+dl, +r1) = r0
      (+sch, +r2) = r1
      (+l29, +r3) = r2
      (+kk, +r4) = r3
      (+ql, +r5) = r4
      (+nz, +cn) = r5
      (tu, (dl, (sch, (l29, (kk, (k_wait@P(level, md, u, h, rho, tu, and_no(Nat.is_le(1n, level), can3(True{}, b), e, free), low, kk, md1), (nz, cn)))))))

def fi_fo@P(+c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: Fd, +fi: FI@P(1n, c, x, md, u, h, rho, done, na, nb, f)) -> FO@P(c, x, md, u, h, rho, done, na, nb, f):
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

def cap@P(+c: Nat, +x: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +done: +List<Nat>, +na: Nat, +nb: Nat, f: Fd, +rho2: Le(rho, Nat.add(md, md)), +fo: FO@P(c, x, md, u, h, rho, done, na, nb, f)) -> FO@P(c, x, md, u, h, rho, done, na, nb, mcap(1n, f)):
  match f:
    case Fd{+level, +count, +b, +n, +todo}:
      (+tu, +r0) = fo
      (+dl, +r1) = r0
      (+sch, +r2) = r1
      (+kk, +r3) = r2
      (+ql, +r4) = r3
      (+nz, +cn) = r4
      +k2 = {(%Equal.sym(Nat, Nat.min(level, 5n), pk(Nat.is_le(level, 5n), level, 5n), min_eq(level, 5n)) : K@P(md, u, rho, hold(_, u, h), tu);
        k_cut@P(Nat.is_le(level, 5n), md, u, rho, level, h, tu, kk, rho2)) : K@P(md, u, rho, hold(Nat.min(level, 5n), u, h), tu)}
      (tu, (dl, (sch, (k2, (ql, (nz, cn))))))

def k_tick@P(+md: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat, +rc: Nat, +kd: Nat, +level: Nat, +tu: Nat, +kk: K@P(md, 1n+gp, rc, hold(level, 1n+gp, g), tu), +sup: Le(Nat.mul(kd, 1n+gp), Nat.mul(@Pn, Nat.mul(md, gn)))) ->
    K@P(md, 1n+gp, Nat.add(rc, kd), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu):
  k_more@P(md, 1n+gp, Nat.add(rc, kd), Nat.add(gn, hold(level, 1n+gp, g)), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu, grows(came, level, gn, gp, g),
    k_supply@P(md, 1n+gp, rc, kd, gn, hold(level, 1n+gp, g), tu, kk, sup))

# An open entrance with room: the items go in.
def feed_open@P(+c: Nat, +x: Nat, +tu: Nat, +b: Pos, +dl: Dl, +lo: U32, +n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +na: Nat, +nb: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +level: Nat, +opn: T.Below(M.gap(), lo),
  +sch: Sch@P(c, x, 0n, 0n, tu, b, dl), +lof: LoF(b, dl, lo), +kk: K@P(md, u, rho, hold(level, u, h), tu), +nz: Nz(b, n), +cn: @Cn(todo, done, n),
  +low: Low(level, u, h), +md1: Le(1n, md), +rho2: Le(rho, Nat.add(md, md)), +free: M.Yes(can3(True{}, b))) ->
    FO@P(c, x, md, u, h, rho, done, na, nb, mcap(1n, mfill.go(5n, @kn, True{}, 1n, mfed(Nat.is_le(1n, level) && can3(True{}, b), @kn, level, 1n, 0n, b, n, todo)))):
  +rp = {repick@P(c, x, tu, b, dl, lo, sch, lof, opn) : M.Both(Sch@P(c, x, 0n, 0n, tu, b, cut(dl)), Last29(cut(dl)))}
  +rp1 = {T.first(Sch@P(c, x, 0n, 0n, tu, b, cut(dl)), Last29(cut(dl)), rp) : Sch@P(c, x, 0n, 0n, tu, b, cut(dl))}
  +rp2 = {T.second(Sch@P(c, x, 0n, 0n, tu, b, cut(dl)), Last29(cut(dl)), rp) : Last29(cut(dl))}
  cap@P(c, x, md, u, h, rho, done, na, nb, mfill.go(5n, @kn, True{}, 1n, mfed(Nat.is_le(1n, level) && can3(True{}, b), @kn, level, 1n, 0n, b, n, todo)), rho2,
    fi_fo@P(c, x, md, u, h, rho, done, na, nb, mfill.go(5n, @kn, True{}, 1n, mfed(Nat.is_le(1n, level) && can3(True{}, b), @kn, level, 1n, 0n, b, n, todo)),
      go@P(5n, 1n, c, x, md, u, h, rho, done, na, nb, mfed(Nat.is_le(1n, level) && can3(True{}, b), @kn, level, 1n, 0n, b, n, todo), {==},
        first@P(Nat.is_le(1n, level) && can3(True{}, b), c, x, md, u, h, rho, done, na, nb, level, 0n, b, n, todo, {==}, free, low, md1,
          (tu, (cut(dl), (rp1, (rp2, (kk, (A.zero_le(tu), (nz, cn))))))))))) 

def feedt@P(open: Bool, +c: Nat, +x: Nat, +tu: Nat, +b: Pos, +dl: Dl, +lo: U32, +n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +na: Nat, +nb: Nat, +md: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat, +rc: Nat, +kd: Nat, +level: Nat,
  +eo: {U32.is_le(M.gap(), lo) == open : Bool},
  +sch: Sch@P(c, x, 0n, 0n, tu, b, dl), +lof: LoF(b, dl, lo), +kt: K@P(md, 1n+gp, Nat.add(rc, kd), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu), +nz: Nz(b, n), +cn: @Cn(todo, done, n),
  +low: Low(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), +md1: Le(1n, md), +rho2: Le(Nat.add(rc, kd), Nat.add(md, md))) ->
    FO@P(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, mfill(@kn, open, M.ones(came), 1n, level, b, n, todo)):
  match open:
    case False{}:
      %Equal.sym(Fd, mfill.go(6n, @kn, False{}, 1n, Fd{Nat.add(M.ones(came), level), 0n, b, n, todo}), Fd{Nat.add(M.ones(came), level), 0n, b, n, todo}, go_shut(6n, @kn, False{}, 1n, Nat.add(M.ones(came), level), 0n, b, n, todo, {==})) : FO@P(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, mcap(1n, _))
      cap@P(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, Fd{Nat.add(M.ones(came), level), 0n, b, n, todo}, rho2, (one_up(tu), (dl, (shut@P(tu, c, x, b, dl, lo, sch, lof, eo), (k_up@P(md, 1n+gp, Nat.add(rc, kd), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu, kt), (one_up_pos(tu), (nz, cn)))))))
    case True{}:
      match b:
        case P0{}:
          feed_open@P(c, x, tu, P0{}, dl, lo, n, todo, done, na, nb, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), Nat.add(M.ones(came), level), eo, sch, lof, kt, nz, cn, low, md1, rho2, {==})
        case P1{+p}:
          feed_open@P(c, x, tu, P1{p}, dl, lo, n, todo, done, na, nb, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), Nat.add(M.ones(came), level), eo, sch, lof, kt, nz, cn, low, md1, rho2, {==})
        case P2{+p, +q}:
          feed_open@P(c, x, tu, P2{p, q}, dl, lo, n, todo, done, na, nb, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), Nat.add(M.ones(came), level), eo, sch, lof, kt, nz, cn, low, md1, rho2, {==})
        case P3{+p, +q, +r}:
          %Equal.sym(Fd, mfill.go(6n, @kn, True{}, 1n, Fd{Nat.add(M.ones(came), level), 0n, P3{p, q, r}, n, todo}), Fd{Nat.add(M.ones(came), level), 0n, P3{p, q, r}, n, todo}, go_shut(6n, @kn, True{}, 1n, Nat.add(M.ones(came), level), 0n, P3{p, q, r}, n, todo, {==})) : FO@P(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, mcap(1n, _))
          cap@P(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, Fd{Nat.add(M.ones(came), level), 0n, P3{p, q, r}, n, todo}, rho2, (one_up(tu), (dl, (full@P(tu, c, x, p, q, r, dl, sch), (k_up@P(md, 1n+gp, Nat.add(rc, kd), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu, kt), (one_up_pos(tu), (nz, cn)))))))

# The feed of belt @k with an item or none: the schedule holds after it, with the demand of this tick added to the clock.
def feed@P(open: Bool, +c: Nat, +x: Nat, +tu: Nat, +b: Pos, +dl: Dl, +lo: U32, +n: Nat, +todo: +List<Nat>, +done: +List<Nat>, +na: Nat, +nb: Nat, +md: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat, +rc: Nat, +kd: Nat, +level: Nat,
  +eo: {U32.is_le(M.gap(), lo) == open : Bool},
  +sch: Sch@P(c, x, 0n, 0n, tu, b, dl), +lof: LoF(b, dl, lo), +kk: K@P(md, 1n+gp, rc, hold(level, 1n+gp, g), tu), +nz: Nz(b, n), +cn: @Cn(todo, done, n),
  +sup: Le(Nat.mul(kd, 1n+gp), Nat.mul(@Pn, Nat.mul(md, gn))), +low: Low(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), +md1: Le(1n, md), +rho2: Le(Nat.add(rc, kd), Nat.add(md, md))) ->
    FO@P(c, x, md, 1n+gp, owe(False{}, gn, gp, came, g), Nat.add(rc, kd), done, na, nb, mfill(@kn, open, M.ones(came), 1n, level, b, n, todo)):
  feedt@P(open, c, x, tu, b, dl, lo, n, todo, done, na, nb, md, gn, gp, came, g, rc, kd, level, eo, sch, lof, k_tick@P(md, gn, gp, came, g, rc, kd, level, tu, kk, sup), nz, cn, low, md1, rho2)
