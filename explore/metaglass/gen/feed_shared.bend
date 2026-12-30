# ---- The backlog of an inlet ----

# More hold is as good.
def k_more30(+md: Nat, +u: Nat, +rho: Nat, +a: Nat, +b: Nat, +tu: Nat, +le: Le(a, b), +k: K30(md, u, rho, a, tu)) -> K30(md, u, rho, b, tu):
  @lin{{30*mu + ru <= 30*mb + t ||| 30*mu + ru <= 30*ma + t :: k ||| 30*ma <= 30*mb :: A.mul_le_mul_l(30n, Nat.mul(md, a), Nat.mul(md, b), A.mul_le_mul_l(md, a, b, le)) ||| mu := Nat.mul(md, u) ||| ru := Nat.mul(rho, u) ||| ma := Nat.mul(md, a) ||| mb := Nat.mul(md, b) ||| t := Nat.mul(Nat.mul(md, u), tu)}}

# Five items cover more than a tick ever needs.
def k_five30(+md: Nat, +u: Nat, +rho: Nat, +level: Nat, +h: Nat, +tu: Nat, +five: Le(5n, level), +rho2: Le(rho, Nat.add(md, md))) -> K30(md, u, rho, hold(level, u, h), tu):
  +lv = {A.le_trans(Nat.add(u, u), Nat.mul(5n, u), hold(level, u, h),
    @lin{{u + u <= u + (u + (u + (u + (u + 0))))}},
    A.le_trans(Nat.mul(5n, u), Nat.mul(level, u), hold(level, u, h), A.mul_le_mul_r(5n, level, u, five), A.le_add_r(Nat.mul(level, u), h))) : Le(Nat.add(u, u), hold(level, u, h))}
  @lin{{30*mu + ru <= 30*mv + t ||| ru <= m2 :: A.mul_le_mul_r(rho, Nat.add(md, md), u, rho2) ||| m2 <= mu + mu :: A.le_of_eq(Nat.mul(Nat.add(md, md), u), Nat.add(Nat.mul(md, u), Nat.mul(md, u)), A.add_mul(md, md, u)) ||| 30*(mu + mu) <= 30*mv :: A.mul_le_mul_l(30n, Nat.add(Nat.mul(md, u), Nat.mul(md, u)), Nat.mul(md, hold(level, u, h)), A.le_trans(Nat.add(Nat.mul(md, u), Nat.mul(md, u)), Nat.mul(md, Nat.add(u, u)), Nat.mul(md, hold(level, u, h)), A.le_of_eq(Nat.add(Nat.mul(md, u), Nat.mul(md, u)), Nat.mul(md, Nat.add(u, u)), Equal.sym(Nat, Nat.mul(md, Nat.add(u, u)), Nat.add(Nat.mul(md, u), Nat.mul(md, u)), A.mul_add(md, u, u))), A.mul_le_mul_l(md, Nat.add(u, u), hold(level, u, h), lv))) ||| mu := Nat.mul(md, u) ||| ru := Nat.mul(rho, u) ||| m2 := Nat.mul(Nat.add(md, md), u) ||| mv := Nat.mul(md, hold(level, u, h)) ||| t := Nat.mul(Nat.mul(md, u), tu)}}

def k_cut30(c: Bool, +md: Nat, +u: Nat, +rho: Nat, +level: Nat, +h: Nat, +tu: Nat, +k: K30(md, u, rho, hold(level, u, h), tu), +rho2: Le(rho, Nat.add(md, md))) ->
    K30(md, u, rho, hold(pk(c, level, 5n), u, h), tu):
  match c:
    case True{}:
      k
    case False{}:
      k_five30(md, u, rho, 5n, h, tu, {==}, rho2)

# A full inlet owes nothing after the tick.
def own30(c: Bool, +md: Nat, +gn: Nat, +gp: Nat, +rho: Nat, +level: Nat, +tu: Nat, +came: Bool, +g: Nat, +e: {Nat.is_le(5n, level) == c : Bool},
  +k: K30(md, 1n+gp, rho, hold(level, 1n+gp, owe(False{}, gn, gp, came, g)), tu), +rho2: Le(rho, Nat.add(md, md))) ->
    K30(md, 1n+gp, rho, hold(level, 1n+gp, owe(c, gn, gp, came, g)), tu):
  match c:
    case True{}:
      k_five30(md, 1n+gp, rho, level, 0n, tu, e, rho2)
    case False{}:
      k

# With no item at hand the next one is not due yet.
def k_wait30(level: Nat, +md: Nat, +u: Nat, +h: Nat, +rho: Nat, +tu: Nat, +none: M.No(Nat.is_le(1n, level)), +low: Low(level, u, h), +k: K30(md, u, rho, hold(level, u, h), tu), +md1: Le(1n, md)) -> Le(1n, tu):
  match level:
    case 0n:
      k_pos30(md, u, rho, h, tu, k, low, md1)
    case 1n+(+l):
      Empty.absurd(Le(1n, tu), yes_no(Nat.is_le(1n, 1n+l), A.zero_le(l), none))

def k_tick30(+md: Nat, +gn: Nat, +gp: Nat, +came: Bool, +g: Nat, +rc: Nat, +kd: Nat, +level: Nat, +tu: Nat, +kk: K30(md, 1n+gp, rc, hold(level, 1n+gp, g), tu), +sup: Le(Nat.mul(kd, 1n+gp), Nat.mul(30n, Nat.mul(md, gn)))) ->
    K30(md, 1n+gp, Nat.add(rc, kd), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu):
  k_more30(md, 1n+gp, Nat.add(rc, kd), Nat.add(gn, hold(level, 1n+gp, g)), hold(Nat.add(M.ones(came), level), 1n+gp, owe(False{}, gn, gp, came, g)), tu, grows(came, level, gn, gp, g),
    k_supply30(md, 1n+gp, rc, kd, gn, hold(level, 1n+gp, g), tu, kk, sup))
