import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./LastSlots.bend as T
import ./Machine.bend as M

# The tiles of a print in the order of a list of corners. If each tile has its corner in the list, no two tiles share one, and each corner
# of the list has a tile, then the tiles can be put in the order of the list: a rearrangement in the sense of LastAnyBuild.

def Yes(b: Bool) -> Data:
  M.Yes(b)

def corner(t: B.Tile) -> Game.Link:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      Game.Link{x, y}

def same_spot(a: Game.Link, b: Game.Link) -> Bool:
  match a b:
    case Game.Link{x, y} Game.Link{u, v}:
      Nat.is_eq(x, u) && Nat.is_eq(y, v)

def fit(p: Game.Link, t: B.Tile) -> Bool:
  same_spot(p, corner(t))

# Some place of the list is c.
def among(ps: +List<Game.Link>, +c: Game.Link) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{p, r}:
      same_spot(p, c) || among(r, c)

# No place occurs twice.
def once(ps: +List<Game.Link>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{+p, +r}:
      Bool.not(among(r, p)) && once(r)

def corners(ts: +List<B.Tile>) -> +List<Game.Link>:
  match ts:
    case Nil{}:
      Nil{}
    case Con{t, r}:
      corner(t) <> corners(r)

def all_among(cs: +List<Game.Link>, +ps: +List<Game.Link>) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{c, r}:
      among(ps, c) && all_among(r, ps)

# us: one tile at each place, in the same order.
def aligned(ps: +List<Game.Link>, us: +List<B.Tile>) -> Bool:
  match ps us:
    case Nil{} Nil{}:
      True{}
    case Con{p, r} Con{u, s}:
      fit(p, u) && aligned(r, s)
    case Nil{} Con{u, s}:
      False{}
    case Con{p, r} Nil{}:
      False{}

# ---- Plain facts ----

def not_if(b: Bool, f: @+h:Yes(b) -> Empty) -> Yes(Bool.not(b)):
  match b:
    case True{}:
      Empty.absurd(Yes(False{}), f({==}))
    case False{}:
      {==}

def both_ways(b: Bool, +n: Yes(Bool.not(b)), +y: Yes(b)) -> Empty:
  match b:
    case True{}:
      M.clash(n)
    case False{}:
      M.clash(y)

def or_l(a: Bool, -b: Bool, +h: Yes(a)) -> Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(b), M.clash(h))

def or_r(a: Bool, -b: Bool, +h: Yes(b)) -> Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      h

def or_do(a: Bool, -b: Bool, -Z: Type, +h: Yes(a || b), f: @+y:Yes(a) -> Z, g: @+y:Yes(b) -> Z) -> Z:
  match a:
    case True{}:
      f({==})
    case False{}:
      g(h)

def spot_true(a: Game.Link, b: Game.Link, +h: Yes(same_spot(a, b))) -> {a == b : Game.Link}:
  match a b:
    case Game.Link{+x, +y} Game.Link{+u, +v}:
      %A.eq_of_is_eq(x, u, M.left(Nat.is_eq(x, u), Nat.is_eq(y, v), h)) : {Game.Link{x, y} == Game.Link{_, v} : Game.Link}
      %A.eq_of_is_eq(y, v, M.right(Nat.is_eq(x, u), Nat.is_eq(y, v), h)) : {Game.Link{x, y} == Game.Link{x, _} : Game.Link}
      {==}

def spot_refl(a: Game.Link) -> Yes(same_spot(a, a)):
  match a:
    case Game.Link{+x, +y}:
      M.joined(Nat.is_eq(x, x), Nat.is_eq(y, y), A.is_eq_refl(x), A.is_eq_refl(y))

def spot_back(+a: Game.Link, +b: Game.Link, +h: Yes(same_spot(a, b))) -> Yes(same_spot(b, a)):
  %Equal.sym(Game.Link, a, b, spot_true(a, b, h)) : Yes(same_spot(b, _))
  spot_refl(b)

# ---- ts is w with the tile u put in somewhere ----

def Here(+t: B.Tile, +l: +List<B.Tile>, +u: B.Tile, +w: +List<B.Tile>) -> Data:
  M.Both({t == u : B.Tile}, {l == w : +List<B.Tile>})

def here_t(+t: B.Tile, +l: +List<B.Tile>, +u: B.Tile, +w: +List<B.Tile>, h: Here(t, l, u, w)) -> {t == u : B.Tile}:
  (a, b) = h
  a

def here_l(+t: B.Tile, +l: +List<B.Tile>, +u: B.Tile, +w: +List<B.Tile>, h: Here(t, l, u, w)) -> {l == w : +List<B.Tile>}:
  (a, b) = h
  b

def Next(+t: B.Tile, +z: B.Tile, R: Data) -> Data:
  M.Both({z == t : B.Tile}, R)

def next_z(+t: B.Tile, +z: B.Tile, -R: Data, h: Next(t, z, R)) -> {z == t : B.Tile}:
  (a, b) = h
  a

def next_r(+t: B.Tile, +z: B.Tile, -R: Data, h: Next(t, z, R)) -> R:
  (a, b) = h
  b

# k: at which place.
def Ins(ts: +List<B.Tile>, +u: B.Tile, k: Nat, w: +List<B.Tile>) -> Data:
  match ts k w:
    case Nil{} k w:
      Empty
    case Con{+t, +l} 0n +w:
      Here(t, l, u, w)
    case Con{+t, l} 1n+k Nil{}:
      Empty
    case Con{+t, l} 1n+k Con{+z, v}:
      Next(t, z, Ins(l, u, k, v))

# Each entry c of ts is u's corner or one of w.
def ins_in(ts: +List<B.Tile>, +u: B.Tile, k: Nat, w: +List<B.Tile>, +i: Ins(ts, u, k, w), +c: Game.Link, +h: Yes(among(corners(ts), c))) -> Yes(same_spot(corner(u), c) || among(corners(w), c)):
  match ts k w i:
    case Nil{} k w +i:
      Empty.absurd(Yes(same_spot(corner(u), c) || among(corners(w), c)), i)
    case Con{+t, +l} 0n +w +e:
      +a = {here_t(t, l, u, w, e) : {t == u : B.Tile}}
      +b = {here_l(t, l, u, w, e) : {l == w : +List<B.Tile>}}
      %a : Yes(same_spot(corner(_), c) || among(corners(w), c))
      %b : Yes(same_spot(corner(t), c) || among(corners(_), c))
      h
    case Con{+t, +l} 1n+k Nil{} +i:
      Empty.absurd(Yes(same_spot(corner(u), c) || among(Nil{}, c)), i)
    case Con{+t, +l} 1n++k Con{+z, +v} +i:
      +q = {next_z(t, z, Ins(l, u, k, v), i) : {z == t : B.Tile}}
      +j = {next_r(t, z, Ins(l, u, k, v), i) : Ins(l, u, k, v)}
      %Equal.sym(B.Tile, z, t, q) : Yes(same_spot(corner(u), c) || (same_spot(corner(_), c) || among(corners(v), c)))
      or_do(same_spot(corner(t), c), among(corners(l), c), Yes(same_spot(corner(u), c) || (same_spot(corner(t), c) || among(corners(v), c))), h,
        +y => or_r(same_spot(corner(u), c), same_spot(corner(t), c) || among(corners(v), c), or_l(same_spot(corner(t), c), among(corners(v), c), y)),
        +y => or_do(same_spot(corner(u), c), among(corners(v), c), Yes(same_spot(corner(u), c) || (same_spot(corner(t), c) || among(corners(v), c))), ins_in(l, u, k, v, j, c, y),
          +z => or_l(same_spot(corner(u), c), same_spot(corner(t), c) || among(corners(v), c), z),
          +z => or_r(same_spot(corner(u), c), same_spot(corner(t), c) || among(corners(v), c), or_r(same_spot(corner(t), c), among(corners(v), c), z))))

def ins_out.go(+t: B.Tile, +l: +List<B.Tile>, +c: Game.Link, a: Bool, b: Bool, +k: Yes(a || (same_spot(corner(t), c) || b)), f: @+y:Yes(a || b) -> Yes(among(corners(l), c))) ->
    Yes(same_spot(corner(t), c) || among(corners(l), c)):
  match a b:
    case True{} b:
      or_r(same_spot(corner(t), c), among(corners(l), c), f({==}))
    case False{} True{}:
      or_r(same_spot(corner(t), c), among(corners(l), c), f({==}))
    case False{} False{}:
      or_do(same_spot(corner(t), c), False{}, Yes(same_spot(corner(t), c) || among(corners(l), c)), k, +y => or_l(same_spot(corner(t), c), among(corners(l), c), y),
        +y => Empty.absurd(Yes(same_spot(corner(t), c) || among(corners(l), c)), M.clash(y)))

# And back.
def ins_out(ts: +List<B.Tile>, +u: B.Tile, k: Nat, w: +List<B.Tile>, +i: Ins(ts, u, k, w), +c: Game.Link, +h: Yes(same_spot(corner(u), c) || among(corners(w), c))) -> Yes(among(corners(ts), c)):
  match ts k w i:
    case Nil{} k w +i:
      Empty.absurd(Yes(False{}), i)
    case Con{+t, +l} 0n +w +e:
      +a = {here_t(t, l, u, w, e) : {t == u : B.Tile}}
      +b = {here_l(t, l, u, w, e) : {l == w : +List<B.Tile>}}
      %Equal.sym(B.Tile, t, u, a) : Yes(same_spot(corner(_), c) || among(corners(l), c))
      %Equal.sym(+List<B.Tile>, l, w, b) : Yes(same_spot(corner(u), c) || among(corners(_), c))
      h
    case Con{+t, +l} 1n+k Nil{} +i:
      Empty.absurd(Yes(same_spot(corner(t), c) || among(corners(l), c)), i)
    case Con{+t, +l} 1n++k Con{+z, +v} +i:
      +q = {next_z(t, z, Ins(l, u, k, v), i) : {z == t : B.Tile}}
      +j = {next_r(t, z, Ins(l, u, k, v), i) : Ins(l, u, k, v)}
      +kk = {(%q : Yes(same_spot(corner(u), c) || (same_spot(corner(_), c) || among(corners(v), c)))
        h) : Yes(same_spot(corner(u), c) || (same_spot(corner(t), c) || among(corners(v), c)))}
      ins_out.go(t, l, c, same_spot(corner(u), c), among(corners(v), c), kk, +y => ins_out(l, u, k, v, j, c, y))

def ins_all(ts: +List<B.Tile>, +u: B.Tile, k: Nat, w: +List<B.Tile>, +i: Ins(ts, u, k, w), +ps: +List<Game.Link>, +h: Yes(all_among(corners(ts), ps))) -> Yes(all_among(corners(w), ps)):
  match ts k w i:
    case Nil{} k w +i:
      Empty.absurd(Yes(all_among(corners(w), ps)), i)
    case Con{+t, +l} 0n +w +e:
      +a = {here_t(t, l, u, w, e) : {t == u : B.Tile}}
      +b = {here_l(t, l, u, w, e) : {l == w : +List<B.Tile>}}
      %b : Yes(all_among(corners(_), ps))
      M.right(among(ps, corner(t)), all_among(corners(l), ps), h)
    case Con{+t, +l} 1n+k Nil{} +i:
      Empty.absurd(Yes(all_among(Nil{}, ps)), i)
    case Con{+t, +l} 1n++k Con{+z, +v} +i:
      +q = {next_z(t, z, Ins(l, u, k, v), i) : {z == t : B.Tile}}
      +j = {next_r(t, z, Ins(l, u, k, v), i) : Ins(l, u, k, v)}
      %Equal.sym(B.Tile, z, t, q) : Yes((among(ps, corner(_)) && all_among(corners(v), ps)))
      M.joined(among(ps, corner(t)), all_among(corners(v), ps), M.left(among(ps, corner(t)), all_among(corners(l), ps), h), ins_all(l, u, k, v, j, ps, M.right(among(ps, corner(t)), all_among(corners(l), ps), h)))

# No other tile has u's corner, and none of the others share one.
def ins_none(ts: +List<B.Tile>, +u: B.Tile, k: Nat, w: +List<B.Tile>, +i: Ins(ts, u, k, w), +h: Yes(once(corners(ts)))) -> Yes(Bool.not(among(corners(w), corner(u)))):
  match ts k w i:
    case Nil{} k +w +i:
      Empty.absurd(Yes(Bool.not(among(corners(w), corner(u)))), i)
    case Con{+t, +l} 0n +w +e:
      %here_t(t, l, u, w, e) : Yes(Bool.not(among(corners(w), corner(_))))
      %here_l(t, l, u, w, e) : Yes(Bool.not(among(corners(_), corner(t))))
      M.left(Bool.not(among(corners(l), corner(t))), once(corners(l)), h)
    case Con{+t, +l} 1n+k Nil{} +i:
      Empty.absurd(Yes(True{}), i)
    case Con{+t, +l} 1n++k Con{+z, +v} +i:
      +q = {next_z(t, z, Ins(l, u, k, v), i) : {z == t : B.Tile}}
      +j = {next_r(t, z, Ins(l, u, k, v), i) : Ins(l, u, k, v)}
      +a = {M.left(Bool.not(among(corners(l), corner(t))), once(corners(l)), h) : Yes(Bool.not(among(corners(l), corner(t))))}
      +b = {ins_none(l, u, k, v, j, M.right(Bool.not(among(corners(l), corner(t))), once(corners(l)), h)) : Yes(Bool.not(among(corners(v), corner(u))))}
      %Equal.sym(B.Tile, z, t, q) : Yes(Bool.not(same_spot(corner(_), corner(u)) || among(corners(v), corner(u))))
      not_if(same_spot(corner(t), corner(u)) || among(corners(v), corner(u)), +y => or_do(same_spot(corner(t), corner(u)), among(corners(v), corner(u)), Empty, y,
        +y => both_ways(among(corners(l), corner(t)), a, ins_out(l, u, k, v, j, corner(t), or_l(same_spot(corner(u), corner(t)), among(corners(v), corner(t)), spot_back(corner(t), corner(u), y)))),
        +y => both_ways(among(corners(v), corner(u)), b, y)))

def ins_once(ts: +List<B.Tile>, +u: B.Tile, k: Nat, w: +List<B.Tile>, +i: Ins(ts, u, k, w), +h: Yes(once(corners(ts)))) -> Yes(once(corners(w))):
  match ts k w i:
    case Nil{} k +w +i:
      Empty.absurd(Yes(once(corners(w))), i)
    case Con{+t, +l} 0n +w +e:
      %here_l(t, l, u, w, e) : Yes(once(corners(_)))
      M.right(Bool.not(among(corners(l), corner(t))), once(corners(l)), h)
    case Con{+t, +l} 1n+k Nil{} +i:
      {==}
    case Con{+t, +l} 1n++k Con{+z, +v} +i:
      +q = {next_z(t, z, Ins(l, u, k, v), i) : {z == t : B.Tile}}
      +j = {next_r(t, z, Ins(l, u, k, v), i) : Ins(l, u, k, v)}
      +a = {M.left(Bool.not(among(corners(l), corner(t))), once(corners(l)), h) : Yes(Bool.not(among(corners(l), corner(t))))}
      %Equal.sym(B.Tile, z, t, q) : Yes(Bool.not(among(corners(v), corner(_))) && once(corners(v)))
      M.joined(Bool.not(among(corners(v), corner(t))), once(corners(v)),
        not_if(among(corners(v), corner(t)), +y => both_ways(among(corners(l), corner(t)), a, ins_out(l, u, k, v, j, corner(t), or_r(same_spot(corner(u), corner(t)), among(corners(v), corner(t)), y)))),
        ins_once(l, u, k, v, j, M.right(Bool.not(among(corners(l), corner(t))), once(corners(l)), h)))

# ---- Taking the tile at the first place ----

# None of the corners is p, so p isn't needed for them.
def drop_place(cs: +List<Game.Link>, +p: Game.Link, +r: +List<Game.Link>, +no: Yes(Bool.not(among(cs, p))), +h: Yes(all_among(cs, p <> r))) -> Yes(all_among(cs, r)):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +s}:
      M.joined(among(r, c), all_among(s, r),
        or_do(same_spot(p, c), among(r, c), Yes(among(r, c)), M.left(same_spot(p, c) || among(r, c), all_among(s, p <> r), h),
          +y => Empty.absurd(Yes(among(r, c)), both_ways(same_spot(c, p) || among(s, p), no, or_l(same_spot(c, p), among(s, p), spot_back(p, c, y)))), +y => y),
        drop_place(s, p, r, not_if(among(s, p), +y => both_ways(same_spot(c, p) || among(s, p), no, or_r(same_spot(c, p), among(s, p), y))), M.right(same_spot(p, c) || among(r, c), all_among(s, p <> r), h)))

# The places other than u's still have their tiles.
def keep_places(qs: +List<Game.Link>, +ts: +List<B.Tile>, +u: B.Tile, +k: Nat, +w: +List<B.Tile>, +i: Ins(ts, u, k, w), +no: Yes(Bool.not(among(qs, corner(u)))), +h: Yes(all_among(qs, corners(ts)))) -> Yes(all_among(qs, corners(w))):
  match qs:
    case Nil{}:
      {==}
    case Con{+c, +s}:
      M.joined(among(corners(w), c), all_among(s, corners(w)),
        or_do(same_spot(corner(u), c), among(corners(w), c), Yes(among(corners(w), c)), ins_in(ts, u, k, w, i, c, M.left(among(corners(ts), c), all_among(s, corners(ts)), h)),
          +y => Empty.absurd(Yes(among(corners(w), c)), both_ways(same_spot(c, corner(u)) || among(s, corner(u)), no, or_l(same_spot(c, corner(u)), among(s, corner(u)), spot_back(corner(u), c, y)))), +y => y),
        keep_places(s, ts, u, k, w, i, not_if(among(s, corner(u)), +y => both_ways(same_spot(c, corner(u)) || among(s, corner(u)), no, or_r(same_spot(c, corner(u)), among(s, corner(u)), y))),
          M.right(among(corners(ts), c), all_among(s, corners(ts)), h)))

def taken(+p: Game.Link, +ts: +List<B.Tile>) -> Maybe<&2, T.Pull<B.Tile>>:
  T.take(~B.Tile, ~Game.Link, ~fit, p, ts)

def Gone(+m: Maybe<&2, T.Pull<B.Tile>>, +ts: +List<B.Tile>) -> Type:
  &u:B.Tile -> &w:+List<B.Tile> -> &k:Nat -> M.Both({m == Some{T.Pull{u, w}} : Maybe<&2, T.Pull<B.Tile>>}, Ins(ts, u, k, w))

def gone_more(+m: Maybe<&2, T.Pull<B.Tile>>, +t: B.Tile, +l: +List<B.Tile>, g: Gone(m, l)) -> Gone(T.pulled(~B.Tile, t, m), t <> l):
  (+u, x) = g
  (+w, y) = x
  (+k, z) = y
  (+e, +i) = z
  (u, (t <> w, (1n+k, (Equal.cong(Maybe<&2, T.Pull<B.Tile>>, Maybe<&2, T.Pull<B.Tile>>, a => T.pulled(~B.Tile, t, a), m, Some{T.Pull{u, w}}, e), ({==}, i)))))

def gone_if(b: Bool, +p: Game.Link, +t: B.Tile, +l: +List<B.Tile>, +h: Yes(b || among(corners(l), p)), more: @+y:Yes(among(corners(l), p)) -> Gone(taken(p, l), l)) -> Gone(T.take.if(~B.Tile, b, t, l, _ => taken(p, l)), t <> l):
  match b:
    case True{}:
      (t, (l, (0n, ({==}, ({==}, {==})))))
    case False{}:
      gone_more(taken(p, l), t, l, more(h))

def flip_or(+a: Game.Link, +p: Game.Link, -b: Bool, +h: Yes(same_spot(a, p) || b)) -> Yes(same_spot(p, a) || b):
  or_do(same_spot(a, p), b, Yes(same_spot(p, a) || b), h, +y => or_l(same_spot(p, a), b, spot_back(a, p, y)), +y => or_r(same_spot(p, a), b, y))

def gone(ts: +List<B.Tile>, +p: Game.Link, +h: Yes(among(corners(ts), p))) -> Gone(taken(p, ts), ts):
  match ts:
    case Nil{}:
      Empty.absurd(Gone(None{}, Nil{}), M.clash(h))
    case Con{+t, +l}:
      gone_if(fit(p, t), p, t, l, flip_or(corner(t), p, among(corners(l), p), h), +y => gone(l, p, y))

# ---- The law ----

# us: the tiles ts, one at each place of ps, in that order.
def Sorted(~eq: B.Tile -> B.Tile -> Bool, +ps: +List<Game.Link>, +ts: +List<B.Tile>) -> Type:
  &us:+List<B.Tile> -> M.Both(Yes(T.mixed(~B.Tile, ~eq, ts, us)), Yes(aligned(ps, us)))

def sorted_with(~eq: B.Tile -> B.Tile -> Bool, ~same: @+a:B.Tile -> @+b:B.Tile -> @+h:Yes(eq(a, b)) -> {a == b : B.Tile}, ~refl: @+a:B.Tile -> Yes(eq(a, a)), +p: Game.Link, +r: +List<Game.Link>, +ts: +List<B.Tile>, +u: B.Tile, +w: +List<B.Tile>,
    +e: {taken(p, ts) == Some{T.Pull{u, w}} : Maybe<&2, T.Pull<B.Tile>>}, x: Sorted(~eq, r, w)) -> Sorted(~eq, p <> r, ts):
  (+us, y) = x
  (+a, +b) = y
  (u <> us, (T.mix_in(~B.Tile, ~Game.Link, ~eq, ~fit, ~same, ~refl, p, ts, u, w, us, e, a), M.joined(fit(p, u), aligned(r, us), T.took_fits(~B.Tile, ~Game.Link, ~fit, p, ts, u, w, e), b)))

# Every tile's corner is in ps; no two tiles have the same; every place of ps has a tile.
def Meets(+ps: +List<Game.Link>, +ts: +List<B.Tile>) -> Data:
  Yes(once(ps) && (once(corners(ts)) && (all_among(corners(ts), ps) && all_among(ps, corners(ts)))))

def meets_less(+p: Game.Link, +r: +List<Game.Link>, +ts: +List<B.Tile>, +u: B.Tile, +w: +List<B.Tile>, +k: Nat, +i: Ins(ts, u, k, w), +f: Yes(fit(p, u)), +m: Meets(p <> r, ts)) -> Meets(r, w):
  +a1 = {Bool.not(among(r, p)) : Bool}
  +a2 = {once(r) : Bool}
  +a3 = {once(corners(ts)) : Bool}
  +a4 = {all_among(corners(ts), p <> r) : Bool}
  +a5 = {among(corners(ts), p) : Bool}
  +a6 = {all_among(r, corners(ts)) : Bool}
  +h1 = {M.left(a1 && a2, a3 && (a4 && (a5 && a6)), m) : Yes(a1 && a2)}
  +h2 = {M.right(a1 && a2, a3 && (a4 && (a5 && a6)), m) : Yes(a3 && (a4 && (a5 && a6)))}
  +h3 = {M.right(a3, a4 && (a5 && a6), h2) : Yes(a4 && (a5 && a6))}
  +o = {M.left(a3, a4 && (a5 && a6), h2) : Yes(a3)}
  +q = {spot_true(p, corner(u), f) : {p == corner(u) : Game.Link}}
  M.joined(once(r), once(corners(w)) && (all_among(corners(w), r) && all_among(r, corners(w))), M.right(a1, a2, h1),
    M.joined(once(corners(w)), all_among(corners(w), r) && all_among(r, corners(w)), ins_once(ts, u, k, w, i, o),
      M.joined(all_among(corners(w), r), all_among(r, corners(w)),
        drop_place(corners(w), p, r, {%Equal.sym(Game.Link, p, corner(u), q) : Yes(Bool.not(among(corners(w), _)))
          ins_none(ts, u, k, w, i, o) : Yes(Bool.not(among(corners(w), p)))}, ins_all(ts, u, k, w, i, p <> r, M.left(a4, a5 && a6, h3))),
        keep_places(r, ts, u, k, w, i, {%q : Yes(Bool.not(among(r, _)))
          M.left(a1, a2, h1) : Yes(Bool.not(among(r, corner(u))))}, M.right(a5, a6, M.right(a4, a5 && a6, h3))))))

def meets_first(+p: Game.Link, +r: +List<Game.Link>, +ts: +List<B.Tile>, +m: Meets(p <> r, ts)) -> Yes(among(corners(ts), p)):
  +a = {once(p <> r) : Bool}
  +b = {once(corners(ts)) : Bool}
  +c = {all_among(corners(ts), p <> r) : Bool}
  +d = {all_among(p <> r, corners(ts)) : Bool}
  M.left(among(corners(ts), p), all_among(r, corners(ts)), M.right(c, d, M.right(b, c && d, M.right(a, b && (c && d), m))))

def sort_none(~eq: B.Tile -> B.Tile -> Bool, ts: +List<B.Tile>, +m: Meets(Nil{}, ts)) -> Sorted(~eq, Nil{}, ts):
  match ts:
    case Nil{}:
      (Nil{}, ({==}, {==}))
    case Con{+t, +l}:
      Empty.absurd(Sorted(~eq, Nil{}, t <> l), M.clash(M.right(once(corners(t <> l)), False{}, m)))

def sort_go(~eq: B.Tile -> B.Tile -> Bool, ~same: @+a:B.Tile -> @+b:B.Tile -> @+h:Yes(eq(a, b)) -> {a == b : B.Tile}, ~refl: @+a:B.Tile -> Yes(eq(a, a)), +p: Game.Link, +r: +List<Game.Link>, +ts: +List<B.Tile>, +m: Meets(p <> r, ts), g: Gone(taken(p, ts), ts),
    more: @+w:+List<B.Tile> -> @+n:Meets(r, w) -> Sorted(~eq, r, w)) -> Sorted(~eq, p <> r, ts):
  (+u, x) = g
  (+w, y) = x
  (+k, z) = y
  (+e, +i) = z
  sorted_with(~eq, ~same, ~refl, p, r, ts, u, w, e, more(w, meets_less(p, r, ts, u, w, k, i, T.took_fits(~B.Tile, ~Game.Link, ~fit, p, ts, u, w, e), m)))

def sort(~eq: B.Tile -> B.Tile -> Bool, ~same: @+a:B.Tile -> @+b:B.Tile -> @+h:Yes(eq(a, b)) -> {a == b : B.Tile}, ~refl: @+a:B.Tile -> Yes(eq(a, a)), ps: +List<Game.Link>, +ts: +List<B.Tile>, +m: Meets(ps, ts)) -> Sorted(~eq, ps, ts):
  match ps:
    case Nil{}:
      sort_none(~eq, ts, m)
    case Con{+p, +r}:
      sort_go(~eq, ~same, ~refl, p, r, ts, m, gone(ts, p, meets_first(p, r, ts, m)), +w => +n => sort(~eq, ~same, ~refl, r, w, n))
