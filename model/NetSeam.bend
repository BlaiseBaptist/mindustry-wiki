import Base
import ./Machine.bend as M
import ./PhaseEnd.bend as En
import ./Stock.bend as St
import ./Timing.bend as T

# The seam between a print with set unloaders and phase ends and the two halves of
# its invariant, coal and sand, for any number of smelters: numbers only, nothing of
# the game's machine. Statements, no proofs. SEAM.md explains it.

# ---- The wiring ----

# An end or an unloader for the ore o, and the numbers of the smelters it serves.
type Rope is Data:
  Rope{o: En.Ore, to: +List<Nat>}

# k: how many smelters. taps: the ends, first the one for coal, then the one for sand.
# arms: the unloaders set to an ore.
type Wire is Data:
  Wire{k: Nat, taps: +List<Rope>, arms: +List<Rope>}

def w_k(w: Wire) -> Nat:
  match w:
    case Wire{k, taps, arms}:
      k

def w_taps(w: Wire) -> +List<Rope>:
  match w:
    case Wire{k, taps, arms}:
      taps

def w_arms(w: Wire) -> +List<Rope>:
  match w:
    case Wire{k, taps, arms}:
      arms

# ---- What is in the print ----

# A smelter: its coal, its sand, and l + 1 steps to the end of its craft (l is 0 to 39).
# v: it was visited in this tick.
type Dish is Data:
  Dish{c: Nat, s: Nat, l: Nat, v: Bool}

# A phase end or the phase conveyor outside that sends to it, with n items.
type Tank is Data:
  Tank{n: Nat, v: Bool}

# An unloader. At its k-th visit from now it can move an item (k is 1 to 6). us: for each
# smelter it serves, how many moves of this unloader ago that one last took part.
type Crane is Data:
  Crane{k: Nat, us: +List<Nat>, v: Bool}

type Nums is Data:
  Nums{ds: +List<Dish>, ends: +List<Tank>, links: +List<Tank>, cranes: +List<Crane>}

def d_c(x: Dish) -> Nat:
  match x:
    case Dish{c, s, l, v}:
      c

def d_s(x: Dish) -> Nat:
  match x:
    case Dish{c, s, l, v}:
      s

def d_l(x: Dish) -> Nat:
  match x:
    case Dish{c, s, l, v}:
      l

def d_v(x: Dish) -> Bool:
  match x:
    case Dish{c, s, l, v}:
      v

def t_n(x: Tank) -> Nat:
  match x:
    case Tank{n, v}:
      n

def t_v(x: Tank) -> Bool:
  match x:
    case Tank{n, v}:
      v

def a_k(x: Crane) -> Nat:
  match x:
    case Crane{k, us, v}:
      k

def a_us(x: Crane) -> +List<Nat>:
  match x:
    case Crane{k, us, v}:
      us

def a_v(x: Crane) -> Bool:
  match x:
    case Crane{k, us, v}:
      v

def n_ds(x: Nums) -> +List<Dish>:
  match x:
    case Nums{ds, ends, links, cranes}:
      ds

def n_ends(x: Nums) -> +List<Tank>:
  match x:
    case Nums{ds, ends, links, cranes}:
      ends

def n_links(x: Nums) -> +List<Tank>:
  match x:
    case Nums{ds, ends, links, cranes}:
      links

def n_cranes(x: Nums) -> +List<Crane>:
  match x:
    case Nums{ds, ends, links, cranes}:
      cranes

# Entry i of a list; for an i past its end something empty.
def dish(ds: +List<Dish>, i: Nat) -> Dish:
  match ds i:
    case Nil{} j:
      Dish{0n, 0n, 0n, False{}}
    case Con{x, r} 0n:
      x
    case Con{x, r} 1n+j:
      dish(r, j)

def tank(ts: +List<Tank>, i: Nat) -> Tank:
  match ts i:
    case Nil{} j:
      Tank{0n, False{}}
    case Con{x, r} 0n:
      x
    case Con{x, r} 1n+j:
      tank(r, j)

def crane(cs: +List<Crane>, i: Nat) -> Crane:
  match cs i:
    case Nil{} j:
      Crane{0n, Nil{}, False{}}
    case Con{x, r} 0n:
      x
    case Con{x, r} 1n+j:
      crane(r, j)

def rope(rs: +List<Rope>, i: Nat) -> Rope:
  match rs i:
    case Nil{} j:
      Rope{En.Coal{}, Nil{}}
    case Con{x, r} 0n:
      x
    case Con{x, r} 1n+j:
      rope(r, j)

def num(ns: +List<Nat>, i: Nat) -> Nat:
  match ns i:
    case Nil{} j:
      0n
    case Con{x, r} 0n:
      x
    case Con{x, r} 1n+j:
      num(r, j)

def r_o(r: Rope) -> En.Ore:
  match r:
    case Rope{o, to}:
      o

def r_to(r: Rope) -> +List<Nat>:
  match r:
    case Rope{o, to}:
      to

# How much of the ore a smelter holds.
def ore(o: En.Ore, x: Dish) -> Nat:
  match o:
    case En.Coal{}:
      d_c(x)
    case En.Sand{}:
      d_s(x)

# What each smelter of a rope holds.
def loads(+o: En.Ore, to: +List<Nat>, +ds: +List<Dish>) -> +List<Nat>:
  match to:
    case Nil{}:
      Nil{}
    case Con{i, r}:
      ore(o, dish(ds, i)) <> loads(o, r, ds)

# One more or one less of the ore.
def fuller(o: En.Ore, x: Dish) -> Dish:
  match o x:
    case En.Coal{} Dish{c, s, l, v}:
      Dish{1n+c, s, l, v}
    case En.Sand{} Dish{c, s, l, v}:
      Dish{c, 1n+s, l, v}

def leaner(o: En.Ore, x: Dish) -> Dish:
  match o x:
    case En.Coal{} Dish{c, s, l, v}:
      Dish{Nat.sub(c, 1n), s, l, v}
    case En.Sand{} Dish{c, s, l, v}:
      Dish{c, Nat.sub(s, 1n), l, v}

def set_dish(+i: Nat, +y: Dish, x: Nums) -> Nums:
  match x:
    case Nums{ds, ends, links, cranes}:
      Nums{List.set(&2, Dish, ds, i, y), ends, links, cranes}

def set_end(+i: Nat, +y: Tank, x: Nums) -> Nums:
  match x:
    case Nums{ds, ends, links, cranes}:
      Nums{ds, List.set(&2, Tank, ends, i, y), links, cranes}

def set_link(+i: Nat, +y: Tank, x: Nums) -> Nums:
  match x:
    case Nums{ds, ends, links, cranes}:
      Nums{ds, ends, List.set(&2, Tank, links, i, y), cranes}

def set_crane(+i: Nat, +y: Crane, x: Nums) -> Nums:
  match x:
    case Nums{ds, ends, links, cranes}:
      Nums{ds, ends, links, List.set(&2, Crane, cranes, i, y)}

# ---- A visit ----

# What an unloader does. Wind: it isn't time. Idle: no one gives while another takes.
# Even: all its smelters hold n. Pass: from the smelter at place g of its rope to the one
# at place t; k: the visits until the next one.
type Haul is Data:
  Wind{}
  Idle{}
  Even{n: Nat}
  Pass{g: Nat, t: Nat, k: Nat}

# Cook: smelter i, that holds c and s then, with l + 1 steps to go; d is 1 if it worked.
# Give: end j gives an item to the smelter at place t of its rope, or to nobody.
# Send: the phase conveyor outside sends one to end j, or doesn't.
# Lift: unloader a. Else: a block that holds neither coal nor sand.
type Ev is Data:
  Cook{i: Nat, c: Nat, s: Nat, l: Nat, d: Nat}
  Give{j: Nat, t: Maybe<&2, Nat>}
  Send{j: Nat, went: Bool}
  Lift{a: Nat, h: Haul}
  Else{}

def fill_at(+o: En.Ore, +i: Nat, +x: Nums) -> Nums:
  set_dish(i, fuller(o, dish(n_ds(x), i)), x)

def take_at(+o: En.Ore, +i: Nat, +x: Nums) -> Nums:
  set_dish(i, leaner(o, dish(n_ds(x), i)), x)

def gave(+j: Nat, t: Maybe<&2, Nat>, +p: Rope, +x: Nums) -> Nums:
  match t:
    case None{}:
      set_end(j, Tank{t_n(tank(n_ends(x), j)), True{}}, x)
    case Some{+t}:
      fill_at(r_o(p), num(r_to(p), t), set_end(j, Tank{Nat.sub(t_n(tank(n_ends(x), j)), 1n), True{}}, x))

def sent(+j: Nat, went: Bool, +x: Nums) -> Nums:
  match went:
    case False{}:
      set_link(j, Tank{t_n(tank(n_links(x), j)), True{}}, x)
    case True{}:
      set_end(j, Tank{1n+t_n(tank(n_ends(x), j)), t_v(tank(n_ends(x), j))}, set_link(j, Tank{Nat.sub(t_n(tank(n_links(x), j)), 1n), True{}}, x))

# One move ago for the two that took part, one more for the others.
def older(us: +List<Nat>) -> +List<Nat>:
  match us:
    case Nil{}:
      Nil{}
    case Con{u, r}:
      (1n+u) <> older(r)

def moved(us: +List<Nat>, +g: Nat, +t: Nat) -> +List<Nat>:
  List.set(&2, Nat, List.set(&2, Nat, older(us), g, 0n), t, 0n)

def hauled(+a: Nat, h: Haul, +p: Rope, +x: Nums) -> Nums:
  match h:
    case Wind{}:
      set_crane(a, Crane{Nat.sub(a_k(crane(n_cranes(x), a)), 1n), a_us(crane(n_cranes(x), a)), True{}}, x)
    case Idle{}:
      set_crane(a, Crane{1n, a_us(crane(n_cranes(x), a)), True{}}, x)
    case Even{n}:
      set_crane(a, Crane{1n, a_us(crane(n_cranes(x), a)), True{}}, x)
    case Pass{+g, +t, +k}:
      take_at(r_o(p), num(r_to(p), g), fill_at(r_o(p), num(r_to(p), t), set_crane(a, Crane{k, moved(a_us(crane(n_cranes(x), a)), g, t), True{}}, x)))

def after(+w: Wire, ev: Ev, +x: Nums) -> Nums:
  match ev:
    case Cook{+i, +c, +s, +l, +d}:
      set_dish(i, Dish{c, s, l, True{}}, x)
    case Give{+j, t}:
      gave(j, t, rope(w_taps(w), j), x)
    case Send{+j, went}:
      sent(j, went, x)
    case Lift{+a, h}:
      hauled(a, h, rope(w_arms(w), a), x)
    case Else{}:
      x

# ---- What is known of a visit ----

# The ticks: in the first one, Cold, there is no power yet; then the phase conveyors
# outside wait (Rest) and send (Go) in turn.
type Beat is Data:
  Cold{}
  Rest{}
  Go{}

def is_go(b: Beat) -> Bool:
  match b:
    case Go{}:
      True{}
    case o:
      False{}

def next(b: Beat) -> Beat:
  match b:
    case Cold{}:
      Rest{}
    case Rest{}:
      Go{}
    case Go{}:
      Rest{}

# x: the smelter before. It stands still only without power, without coal, or with less
# than two sand. (The last step of a craft can take one visit longer, in one of the two timings.)
def Cooks(+b: Beat, x: Dish, +c: Nat, +s: Nat, +l: Nat, +d: Nat) -> Data:
  match x:
    case Dish{+c0, +s0, +l0, v}:
      St.OneOf(M.Both({d == 0n : Nat}, M.Both({c == c0 : Nat}, M.Both({s == s0 : Nat}, M.Both({l == l0 : Nat}, St.OneOf({b == Cold{} : Beat}, St.OneOf(T.Le(c0, 0n), T.Le(s0, 1n))))))),
        St.OneOf(M.Both({d == 1n : Nat}, M.Both({c == c0 : Nat}, M.Both({s == s0 : Nat}, M.Both(St.OneOf({l0 == 1n+l : Nat}, M.Both({l0 == 0n : Nat}, {l == 0n : Nat})), M.Both(T.Le(1n, c0), T.Le(2n, s0)))))),
          M.Both({d == 1n : Nat}, M.Both({c0 == 1n+c : Nat}, M.Both({s0 == 2n+s : Nat}, M.Both({l0 == 0n : Nat}, {l == 39n : Nat}))))))

def Fulls(ns: +List<Nat>) -> Data:
  match ns:
    case Nil{}:
      Unit
    case Con{+n, r}:
      M.Both({n == 10n : Nat}, Fulls(r))

def Gives(t: Maybe<&2, Nat>, +n: Nat, +ns: +List<Nat>) -> Data:
  match t:
    case None{}:
      St.OneOf({n == 0n : Nat}, Fulls(ns))
    case Some{+t}:
      M.Both(T.Le(1n+t, M.len(ns)), M.Both(T.Le(1n, n), T.Le(1n+num(ns, t), 10n)))

def Sends(went: Bool, +b: Beat, +link: Nat, +end: Nat) -> Data:
  match went:
    case True{}:
      M.Both({b == Go{} : Beat}, M.Both(T.Le(1n, link), T.Le(1n+end, 10n)))
    case False{}:
      St.OneOf({is_go(b) == False{} : Bool}, St.OneOf({link == 0n : Nat}, T.Le(10n, end)))

# Of two smelters that hold n1 and n2 and last took part u1 and u2 moves ago the first is
# served first: it holds less, or as much and waits no shorter.
def Fore(+n1: Nat, +u1: Nat, +n2: Nat, +u2: Nat) -> Data:
  St.OneOf(T.Le(1n+n1, n2), M.Both({n1 == n2 : Nat}, T.Le(u2, u1)))

# Nobody that could take one is served before the one with n and u.
def Emptiest(+n: Nat, +u: Nat, ns: +List<Nat>, us: +List<Nat>) -> Data:
  match ns us:
    case Con{+m, r} Con{+v, q}:
      M.Both(St.OneOf(T.Le(10n, m), Fore(n, u, m, v)), Emptiest(n, u, r, q))
    case _ _:
      Unit

# Nobody that could give one is served after the one with n and u.
def Fullest(+n: Nat, +u: Nat, ns: +List<Nat>, us: +List<Nat>) -> Data:
  match ns us:
    case Con{+m, r} Con{+v, q}:
      M.Both(St.OneOf({m == 0n : Nat}, Fore(m, v, n, u)), Fullest(n, u, r, q))
    case _ _:
      Unit

def Same(+n: Nat, ns: +List<Nat>) -> Data:
  match ns:
    case Nil{}:
      Unit
    case Con{+m, r}:
      M.Both({m == n : Nat}, Same(n, r))

# The one at a place with n items can't give to any of the others.
def Still(+i: Nat, +n: Nat, ns: +List<Nat>, +j: Nat) -> Data:
  match ns:
    case Nil{}:
      Unit
    case Con{+m, r}:
      M.Both(St.OneOf({i == j : Nat}, St.OneOf({n == 0n : Nat}, T.Le(10n, m))), Still(i, n, r, 1n+j))

def Stills(ns: +List<Nat>, +i: Nat, +all: +List<Nat>) -> Data:
  match ns:
    case Nil{}:
      Unit
    case Con{+n, r}:
      M.Both(Still(i, n, all, 0n), Stills(r, 1n+i, all))

# k, us: of the unloader before; ns: what its smelters hold.
def Hauls(h: Haul, +k: Nat, +us: +List<Nat>, +ns: +List<Nat>) -> Data:
  match h:
    case Wind{}:
      T.Le(2n, k)
    case Idle{}:
      M.Both({k == 1n : Nat}, Stills(ns, 0n, ns))
    case Even{+n}:
      M.Both({k == 1n : Nat}, M.Both(T.Le(1n, n), M.Both(T.Le(n, 9n), Same(n, ns))))
    case Pass{+g, +t, +k2}:
      M.Both({k == 1n : Nat}, M.Both(M.Both(T.Le(5n, k2), T.Le(k2, 6n)), M.Both(M.Both(T.Le(1n+g, M.len(ns)), T.Le(1n+t, M.len(ns))),
        M.Both(M.Both(T.Le(1n, num(ns, g)), T.Le(1n+num(ns, t), 10n)), M.Both(M.No(Nat.is_eq(g, t)),
          M.Both(Emptiest(num(ns, t), num(us, t), ns, us), Fullest(num(ns, g), num(us, g), ns, us)))))))

# It wasn't visited before in this tick, and does what is said.
def Visit(+w: Wire, +b: Beat, ev: Ev, +x: Nums) -> Data:
  match ev:
    case Cook{+i, +c, +s, +l, +d}:
      M.Both(T.Le(1n+i, w_k(w)), M.Both(M.No(d_v(dish(n_ds(x), i))), Cooks(b, dish(n_ds(x), i), c, s, l, d)))
    case Give{+j, +t}:
      M.Both(T.Le(1n+j, 2n), M.Both(M.No(t_v(tank(n_ends(x), j))), Gives(t, t_n(tank(n_ends(x), j)), loads(r_o(rope(w_taps(w), j)), r_to(rope(w_taps(w), j)), n_ds(x)))))
    case Send{+j, +went}:
      M.Both(T.Le(1n+j, 2n), M.Both(M.No(t_v(tank(n_links(x), j))), Sends(went, b, t_n(tank(n_links(x), j)), t_n(tank(n_ends(x), j)))))
    case Lift{+a, +h}:
      M.Both(T.Le(1n+a, List.length(&2, Rope, w_arms(w))), M.Both(M.No(a_v(crane(n_cranes(x), a))),
        Hauls(h, a_k(crane(n_cranes(x), a)), a_us(crane(n_cranes(x), a)), loads(r_o(rope(w_arms(w), a)), r_to(rope(w_arms(w), a)), n_ds(x)))))
    case Else{}:
      Unit

# ---- A moment, with the books ----

# m: the parts of one smelter-tick, owed: the parts asked for in a tick, at most k m.
# lag: the parts of work the smelters are behind. gc, gs: the work, in parts, that the coal and
# the sand stand for that are due but not in the print yet, what waits at the inlets
# included; a coal is worth 40 m, a sand 20 m.
type Moment is Data:
  Moment{b: Beat, m: Nat, owed: Nat, x: Nums, lag: Nat, gc: Nat, gs: Nat}

def m_b(x: Moment) -> Beat:
  match x:
    case Moment{b, m, owed, x, lag, gc, gs}:
      b

def m_m(x: Moment) -> Nat:
  match x:
    case Moment{b, m, owed, x, lag, gc, gs}:
      m

def m_owed(x: Moment) -> Nat:
  match x:
    case Moment{b, m, owed, x, lag, gc, gs}:
      owed

def m_x(x: Moment) -> Nums:
  match x:
    case Moment{b, m, owed, x, lag, gc, gs}:
      x

def m_lag(x: Moment) -> Nat:
  match x:
    case Moment{b, m, owed, x, lag, gc, gs}:
      lag

# 1 if a smelter works in this visit, else 0.
def works(ev: Ev) -> Nat:
  match ev:
    case Cook{i, c, s, l, d}:
      d
    case o:
      0n

def visited(+w: Wire, +ev: Ev, x: Moment) -> Moment:
  match x:
    case Moment{+b, +m, +owed, +x, +lag, +gc, +gs}:
      Moment{b, m, owed, after(w, ev, x), Nat.sub(lag, Nat.mul(m, works(ev))), gc, gs}

# ---- What is true of the numbers in every run ----

def Dishes(k: Nat, ds: +List<Dish>) -> Data:
  match k ds:
    case 0n Nil{}:
      Unit
    case 1n+j Con{Dish{+c, +s, +l, v}, r}:
      M.Both(M.Both(T.Le(c, 10n), M.Both(T.Le(s, 10n), T.Le(l, 39n))), Dishes(j, r))
    case _ _:
      Empty

def Tanks(rs: +List<Rope>, ts: +List<Tank>) -> Data:
  match rs ts:
    case Nil{} Nil{}:
      Unit
    case Con{p, r} Con{Tank{+n, v}, q}:
      M.Both(T.Le(n, 10n), Tanks(r, q))
    case _ _:
      Empty

def Cranes(rs: +List<Rope>, cs: +List<Crane>) -> Data:
  match rs cs:
    case Nil{} Nil{}:
      Unit
    case Con{Rope{o, +to}, r} Con{Crane{+k, +us, v}, q}:
      M.Both(M.Both(M.Both(T.Le(1n, k), T.Le(k, 6n)), {M.len(us) == M.len(to) : Nat}), Cranes(r, q))
    case _ _:
      Empty

def Shape(+w: Wire, x: Nums) -> Data:
  match x:
    case Nums{+ds, +ends, +links, +cranes}:
      M.Both(Dishes(w_k(w), ds), M.Both(Tanks(w_taps(w), ends), M.Both(Tanks(w_taps(w), links), Cranes(w_arms(w), cranes))))

def Par(+w: Wire, x: Moment) -> Data:
  match x:
    case Moment{b, +m, +owed, +x, lag, gc, gs}:
      M.Both(T.Le(1n, m), M.Both(T.Le(owed, Nat.mul(w_k(w), m)), Shape(w, x)))

# ---- The next tick ----

# kc, ks: the coal and the sand that came in. hc, hs: what gc and gs become.
type Feed is Data:
  Feed{kc: Nat, ks: Nat, hc: Nat, hs: Nat}

# q: what one item is worth, k came in, full: the inlet takes no more. Either what is due came in,
# but for less than one item or because it is full; or it is full, and what is due stays at five items.
def Came(+g: Nat, +owed: Nat, +q: Nat, +k: Nat, +h: Nat, -Full: Data) -> Data:
  M.Both(T.Le(h, Nat.mul(5n, q)),
    St.OneOf(M.Both(T.Le(Nat.add(g, owed), Nat.add(h, Nat.mul(k, q))), M.Both(St.OneOf({h == 0n : Nat}, T.Le(Nat.add(h, Nat.mul(k, q)), Nat.add(g, owed))), St.OneOf(T.Le(1n+h, q), Full))),
      M.Both({h == Nat.mul(5n, q) : Nat}, M.Both(T.Le(1n+Nat.add(Nat.mul(5n, q), Nat.mul(k, q)), Nat.add(g, owed)), Full))))

# n: in the phase conveyor outside. It takes items up to ten.
def Kept(+k: Nat, +n: Nat) -> Data:
  St.OneOf({k == 0n : Nat}, T.Le(Nat.add(k, n), 10n))

def Fed(+m: Nat, +owed: Nat, +nc: Nat, +ns: Nat, +gc: Nat, +gs: Nat, h: Feed) -> Data:
  match h:
    case Feed{+kc, +ks, +hc, +hs}:
      M.Both(M.Both(Kept(kc, nc), Kept(ks, ns)), M.Both(Came(gc, owed, Nat.mul(m, 40n), kc, hc, T.Le(10n, Nat.add(kc, nc))), Came(gs, owed, Nat.mul(m, 20n), ks, hs, T.Le(10n, Nat.add(ks, ns)))))

# Nobody is visited yet.
def dishes_new(ds: +List<Dish>) -> +List<Dish>:
  match ds:
    case Nil{}:
      Nil{}
    case Con{Dish{c, s, l, v}, r}:
      Dish{c, s, l, False{}} <> dishes_new(r)

def tanks_new(ts: +List<Tank>) -> +List<Tank>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{Tank{n, v}, r}:
      Tank{n, False{}} <> tanks_new(r)

def cranes_new(cs: +List<Crane>) -> +List<Crane>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{Crane{k, us, v}, r}:
      Crane{k, us, False{}} <> cranes_new(r)

def more(+k: Nat, t: Tank) -> Tank:
  match t:
    case Tank{n, v}:
      Tank{Nat.add(k, n), v}

# The two phase conveyors outside get kc coal and ks sand.
def filled(+kc: Nat, +ks: Nat, ts: +List<Tank>) -> +List<Tank>:
  match ts:
    case Con{a, Con{b, r}}:
      more(kc, a) <> more(ks, b) <> r
    case o:
      o

def begun(+kc: Nat, +ks: Nat, x: Nums) -> Nums:
  match x:
    case Nums{ds, ends, links, cranes}:
      Nums{dishes_new(ds), tanks_new(ends), filled(kc, ks, tanks_new(links)), cranes_new(cranes)}

def turned(x: Moment, h: Feed) -> Moment:
  match x h:
    case Moment{b, m, +owed, x, lag, gc, gs} Feed{kc, ks, hc, hs}:
      Moment{next(b), m, owed, begun(kc, ks, x), Nat.add(lag, owed), hc, hs}

def dishes_done(ds: +List<Dish>) -> Bool:
  match ds:
    case Nil{}:
      True{}
    case Con{Dish{c, s, l, v}, r}:
      v && dishes_done(r)

def tanks_done(ts: +List<Tank>) -> Bool:
  match ts:
    case Nil{}:
      True{}
    case Con{Tank{n, v}, r}:
      v && tanks_done(r)

def cranes_done(cs: +List<Crane>) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{Crane{k, us, v}, r}:
      v && cranes_done(r)

def Done(x: Nums) -> Data:
  match x:
    case Nums{ds, ends, links, cranes}:
      M.Both(M.Both(M.Yes(dishes_done(ds)), M.Yes(tanks_done(ends))), M.Both(M.Yes(tanks_done(links)), M.Yes(cranes_done(cranes))))

# Everyone was visited, and it is fed.
def Turn(x: Moment, +h: Feed) -> Data:
  match x:
    case Moment{b, +m, +owed, +x, lag, +gc, +gs}:
      M.Both(Done(x), Fed(m, owed, t_n(tank(n_links(x), 0n)), t_n(tank(n_links(x), 1n)), gc, gs, h))

# ---- The start ----

def dishes_0(k: Nat) -> +List<Dish>:
  match k:
    case 0n:
      Nil{}
    case 1n+j:
      Dish{0n, 0n, 39n, False{}} <> dishes_0(j)

def tanks_0(rs: +List<Rope>) -> +List<Tank>:
  match rs:
    case Nil{}:
      Nil{}
    case Con{p, r}:
      Tank{0n, False{}} <> tanks_0(r)

# uss: whom each unloader served last is luck.
def cranes_0(uss: +List<+List<Nat>>) -> +List<Crane>:
  match uss:
    case Nil{}:
      Nil{}
    case Con{us, r}:
      Crane{6n, us, False{}} <> cranes_0(r)

def new(+w: Wire, uss: +List<+List<Nat>>) -> Nums:
  Nums{dishes_0(w_k(w)), tanks_0(w_taps(w)), tanks_0(w_taps(w)), cranes_0(uss)}

# The first tick. The lag starts at 39 k ticks: so what is lost when it is cut off at 0 never has to be counted.
def first(+w: Wire, +m: Nat, +owed: Nat, +uss: +List<+List<Nat>>, h: Feed) -> Moment:
  match h:
    case Feed{kc, ks, hc, hs}:
      Moment{Cold{}, m, owed, begun(kc, ks, new(w, uss)), Nat.add(Nat.mul(Nat.mul(39n, w_k(w)), m), owed), hc, hs}

# ---- What each half shows ----

# I: what a half keeps. Fine: what the coal half promises the sand half about a visit.

def Starts(~I: Moment -> Data, +w: Wire) -> Type:
  @+m:Nat -> @+owed:Nat -> @+uss:+List<+List<Nat>> -> @+h:Feed -> @+p:Par(w, first(w, m, owed, uss, h)) -> @+fed:Fed(m, owed, 0n, 0n, 0n, 0n, h) -> I(first(w, m, owed, uss, h))

def CoalVisits(~Coal: Moment -> Data, ~Sand: Moment -> Data, ~Fine: Ev -> Moment -> Data, +w: Wire) -> Type:
  @+x:Moment -> @+ev:Ev -> @+p:Par(w, x) -> @+c:Coal(x) -> @+s:Sand(x) -> @+v:Visit(w, m_b(x), ev, m_x(x)) -> M.Both(Coal(visited(w, ev, x)), Fine(ev, x))

def SandVisits(~Sand: Moment -> Data, ~Fine: Ev -> Moment -> Data, +w: Wire) -> Type:
  @+x:Moment -> @+ev:Ev -> @+p:Par(w, x) -> @+s:Sand(x) -> @+v:Visit(w, m_b(x), ev, m_x(x)) -> @+g:Fine(ev, x) -> Sand(visited(w, ev, x))

def Turns(~I: Moment -> Data, +w: Wire) -> Type:
  @+x:Moment -> @+h:Feed -> @+p:Par(w, x) -> @+i:I(x) -> @+t:Turn(x, h) -> I(turned(x, h))

# At most lim ticks behind, the 39 k of the start included.
def Bounds(~Sand: Moment -> Data, +w: Wire, +lim: Nat) -> Type:
  @+x:Moment -> @+p:Par(w, x) -> @+s:Sand(x) -> T.Le(m_lag(x), Nat.mul(lim, m_m(x)))
