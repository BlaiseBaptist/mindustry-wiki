import Base
import ./Arith.bend as A
import ./Game.bend as Game
import ./LastBoard.bend as B
import ./Machine.bend as M

# What a tree of LastBoard shows, for every board that fits its masks.
#
# A view is one board: one kind for each tile, one port for each open side. If coal and sand can reach
# each of the four smelters in it, silicon can leave each of them, and one tile is idle (a node), then a
# checked tree says that coal or sand can get out (leak), or that the view lies in one of the boxes that
# the tree leaves to the next (check_sound).

type View is Data:
  View{k: B.K, e: B.Port, n: B.Port, w: B.Port, s: B.Port}

# ---- Equal codes, equal kinds ----

def rot_of(n: Nat) -> Game.Rot:
  match n:
    case 0n:
      Game.East{}
    case 1n:
      Game.North{}
    case 2n:
      Game.West{}
    case 3n+m:
      Game.South{}

def decode(c: B.Code) -> B.K:
  match c:
    case B.Code{0n, k, c, s, x}:
      B.Inert{}
    case B.Code{1n, k, c, s, x}:
      B.Hub{}
    case B.Code{2n, k, c, s, x}:
      B.Cross{}
    case B.Code{3n, k, c, s, x}:
      B.Gate{}
    case B.Code{4n, k, c, s, x}:
      B.Tray{}
    case B.Code{5n, k, c, s, x}:
      B.End{}
    case B.Code{6n, k, c, s, x}:
      B.Belt{rot_of(k)}
    case B.Code{7n, k, c, s, x}:
      B.Arm{rot_of(k)}
    case B.Code{8n, k, c, s, x}:
      B.Sort{c, s, x}
    case B.Code{9n, k, c, s, x}:
      B.Unl{c, s, x}
    case B.Code{10n, k, c, s, x}:
      B.Link{k, Game.East{}}
    case B.Code{11n, k, c, s, x}:
      B.Link{k, Game.North{}}
    case B.Code{12n, k, c, s, x}:
      B.Link{k, Game.West{}}
    case B.Code{13n, k, c, s, x}:
      B.Link{k, Game.South{}}
    case B.Code{14n+r, k, c, s, x}:
      B.Load{rot_of(k)}

def decoded(k: B.K) -> {decode(B.code(k)) == k : B.K}:
  match k:
    case B.Inert{}:
      {==}
    case B.Hub{}:
      {==}
    case B.Cross{}:
      {==}
    case B.Gate{}:
      {==}
    case B.Tray{}:
      {==}
    case B.Load{Game.East{}}:
      {==}
    case B.Load{Game.North{}}:
      {==}
    case B.Load{Game.West{}}:
      {==}
    case B.Load{Game.South{}}:
      {==}
    case B.End{}:
      {==}
    case B.Belt{Game.East{}}:
      {==}
    case B.Belt{Game.North{}}:
      {==}
    case B.Belt{Game.West{}}:
      {==}
    case B.Belt{Game.South{}}:
      {==}
    case B.Arm{Game.East{}}:
      {==}
    case B.Arm{Game.North{}}:
      {==}
    case B.Arm{Game.West{}}:
      {==}
    case B.Arm{Game.South{}}:
      {==}
    case B.Sort{c, s, x}:
      {==}
    case B.Unl{c, s, x}:
      {==}
    case B.Link{k, Game.East{}}:
      {==}
    case B.Link{k, Game.North{}}:
      {==}
    case B.Link{k, Game.West{}}:
      {==}
    case B.Link{k, Game.South{}}:
      {==}

def nat_true(a: Nat, b: Nat, h: M.Yes(Nat.is_eq(a, b))) -> {a == b : Nat}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+q:
      Empty.absurd({0n == 1n+q : Nat}, M.clash(h))
    case 1n+p 0n:
      Empty.absurd({1n+p == 0n : Nat}, M.clash(h))
    case 1n++p 1n++q:
      Equal.cong(Nat, Nat, n => 1n+n, p, q, nat_true(p, q, h))

def nat_same(a: Nat) -> M.Yes(Nat.is_eq(a, a)):
  match a:
    case 0n:
      {==}
    case 1n+p:
      nat_same(p)

def both_true(a: Bool, b: Bool, h: M.Yes(B.both(a, b))) -> {a == b : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case False{} False{}:
      {==}
    case True{} False{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(h))
    case False{} True{}:
      Empty.absurd({False{} == True{} : Bool}, M.clash(h))

def rot_true(d: Game.Rot, e: Game.Rot, h: M.Yes(B.rot(d, e))) -> {d == e : Game.Rot}:
  match d e:
    case Game.East{} Game.East{}:
      {==}
    case Game.North{} Game.North{}:
      {==}
    case Game.West{} Game.West{}:
      {==}
    case Game.South{} Game.South{}:
      {==}
    case Game.East{} Game.North{}:
      Empty.absurd({Game.East{} == Game.North{} : Game.Rot}, M.clash(h))
    case Game.East{} Game.West{}:
      Empty.absurd({Game.East{} == Game.West{} : Game.Rot}, M.clash(h))
    case Game.East{} Game.South{}:
      Empty.absurd({Game.East{} == Game.South{} : Game.Rot}, M.clash(h))
    case Game.North{} Game.East{}:
      Empty.absurd({Game.North{} == Game.East{} : Game.Rot}, M.clash(h))
    case Game.North{} Game.West{}:
      Empty.absurd({Game.North{} == Game.West{} : Game.Rot}, M.clash(h))
    case Game.North{} Game.South{}:
      Empty.absurd({Game.North{} == Game.South{} : Game.Rot}, M.clash(h))
    case Game.West{} Game.East{}:
      Empty.absurd({Game.West{} == Game.East{} : Game.Rot}, M.clash(h))
    case Game.West{} Game.North{}:
      Empty.absurd({Game.West{} == Game.North{} : Game.Rot}, M.clash(h))
    case Game.West{} Game.South{}:
      Empty.absurd({Game.West{} == Game.South{} : Game.Rot}, M.clash(h))
    case Game.South{} Game.East{}:
      Empty.absurd({Game.South{} == Game.East{} : Game.Rot}, M.clash(h))
    case Game.South{} Game.North{}:
      Empty.absurd({Game.South{} == Game.North{} : Game.Rot}, M.clash(h))
    case Game.South{} Game.West{}:
      Empty.absurd({Game.South{} == Game.West{} : Game.Rot}, M.clash(h))

def rot_same(d: Game.Rot) -> M.Yes(B.rot(d, d)):
  match d:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def code_true(a: B.Code, b: B.Code, +h: M.Yes(B.same_code(a, b))) -> {a == b : B.Code}:
  match a b:
    case B.Code{+t, +k, +c, +s, +x} B.Code{+u, +l, +d, +r, +y}:
      +p = M.right(Nat.is_eq(t, u), Nat.is_eq(k, l) && (B.both(c, d) && (B.both(s, r) && B.both(x, y))), h)
      +q = M.right(Nat.is_eq(k, l), B.both(c, d) && (B.both(s, r) && B.both(x, y)), p)
      +o = M.right(B.both(c, d), B.both(s, r) && B.both(x, y), q)
      %nat_true(t, u, M.left(Nat.is_eq(t, u), Nat.is_eq(k, l) && (B.both(c, d) && (B.both(s, r) && B.both(x, y))), h)) : {B.Code{t, k, c, s, x} == B.Code{_, l, d, r, y} : B.Code}
      %nat_true(k, l, M.left(Nat.is_eq(k, l), B.both(c, d) && (B.both(s, r) && B.both(x, y)), p)) : {B.Code{t, k, c, s, x} == B.Code{t, _, d, r, y} : B.Code}
      %both_true(c, d, M.left(B.both(c, d), B.both(s, r) && B.both(x, y), q)) : {B.Code{t, k, c, s, x} == B.Code{t, k, _, r, y} : B.Code}
      %both_true(s, r, M.left(B.both(s, r), B.both(x, y), o)) : {B.Code{t, k, c, s, x} == B.Code{t, k, c, _, y} : B.Code}
      %both_true(x, y, M.right(B.both(s, r), B.both(x, y), o)) : {B.Code{t, k, c, s, x} == B.Code{t, k, c, s, _} : B.Code}
      {==}

def kind_true(+a: B.K, +b: B.K, h: M.Yes(B.same_code(B.code(a), B.code(b)))) -> {a == b : B.K}:
  Equal.trans(B.K, a, decode(B.code(a)), b, Equal.sym(B.K, decode(B.code(a)), a, decoded(a)),
    Equal.trans(B.K, decode(B.code(a)), decode(B.code(b)), b, Equal.cong(B.Code, B.K, c => decode(c), B.code(a), B.code(b), code_true(B.code(a), B.code(b), h)), decoded(b)))

# ---- A list that has a kind answers for it ----

def or_do(a: Bool, -b: Bool, -Z: Type, h: M.Yes(a || b), f: M.Yes(a) -> Z, g: M.Yes(b) -> Z) -> Z:
  match a:
    case True{}:
      f({==})
    case False{}:
      g(h)

def or_l(a: Bool, -b: Bool, h: M.Yes(a)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(b), M.clash(h))

def or_r(a: Bool, -b: Bool, h: M.Yes(b)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      h

def not_both(-b: Bool, x: M.Yes(b), y: M.Yes(Bool.not(b))) -> Empty:
  M.clash((%x : M.Yes(Bool.not(_))
    y))

def any_has(ks: +List<B.K>, +k: B.K, +q: B.Q, h: M.Yes(B.has(ks, k)), +a: M.Yes(B.ask(q, k))) -> M.Yes(B.any(q, ks)):
  match ks:
    case Nil{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case Con{+x, +r}:
      or_do(B.same_code(B.code(x), B.code(k)), B.has(r, k), M.Yes(B.ask(q, x) || B.any(q, r)), h,
        e => or_l(B.ask(q, x), B.any(q, r), (%Equal.sym(B.K, x, k, kind_true(x, k, e)) : M.Yes(B.ask(q, _))
          a)),
        e => or_r(B.ask(q, x), B.any(q, r), any_has(r, k, q, e, a)))

def all_has(ks: +List<B.K>, +k: B.K, +q: B.Q, h: M.Yes(B.has(ks, k)), +a: M.Yes(B.all(q, ks))) -> M.Yes(B.ask(q, k)):
  match ks:
    case Nil{}:
      Empty.absurd(M.Yes(B.ask(q, k)), M.clash(h))
    case Con{+x, +r}:
      or_do(B.same_code(B.code(x), B.code(k)), B.has(r, k), M.Yes(B.ask(q, k)), h,
        e => (%kind_true(x, k, e) : M.Yes(B.ask(q, _))
          M.left(B.ask(q, x), B.all(q, r), a)),
        e => all_has(r, k, q, e, M.right(B.ask(q, x), B.all(q, r), a)))

def port_true(a: B.Port, b: B.Port, h: M.Yes(Nat.is_eq(B.port_code(a), B.port_code(b)))) -> {a == b : B.Port}:
  match a b:
    case B.Shut{} B.Shut{}:
      {==}
    case B.Way{} B.Way{}:
      {==}
    case B.In{B.Coal{}} B.In{B.Coal{}}:
      {==}
    case B.In{B.Sand{}} B.In{B.Sand{}}:
      {==}
    case B.In{B.Sil{}} B.In{B.Sil{}}:
      {==}
    case B.Shut{} B.Way{}:
      Empty.absurd({B.Shut{} == B.Way{} : B.Port}, M.clash(h))
    case B.Shut{} B.In{B.Coal{}}:
      Empty.absurd({B.Shut{} == B.In{B.Coal{}} : B.Port}, M.clash(h))
    case B.Shut{} B.In{B.Sand{}}:
      Empty.absurd({B.Shut{} == B.In{B.Sand{}} : B.Port}, M.clash(h))
    case B.Shut{} B.In{B.Sil{}}:
      Empty.absurd({B.Shut{} == B.In{B.Sil{}} : B.Port}, M.clash(h))
    case B.Way{} B.Shut{}:
      Empty.absurd({B.Way{} == B.Shut{} : B.Port}, M.clash(h))
    case B.Way{} B.In{B.Coal{}}:
      Empty.absurd({B.Way{} == B.In{B.Coal{}} : B.Port}, M.clash(h))
    case B.Way{} B.In{B.Sand{}}:
      Empty.absurd({B.Way{} == B.In{B.Sand{}} : B.Port}, M.clash(h))
    case B.Way{} B.In{B.Sil{}}:
      Empty.absurd({B.Way{} == B.In{B.Sil{}} : B.Port}, M.clash(h))
    case B.In{B.Coal{}} B.Shut{}:
      Empty.absurd({B.In{B.Coal{}} == B.Shut{} : B.Port}, M.clash(h))
    case B.In{B.Coal{}} B.Way{}:
      Empty.absurd({B.In{B.Coal{}} == B.Way{} : B.Port}, M.clash(h))
    case B.In{B.Coal{}} B.In{B.Sand{}}:
      Empty.absurd({B.In{B.Coal{}} == B.In{B.Sand{}} : B.Port}, M.clash(h))
    case B.In{B.Coal{}} B.In{B.Sil{}}:
      Empty.absurd({B.In{B.Coal{}} == B.In{B.Sil{}} : B.Port}, M.clash(h))
    case B.In{B.Sand{}} B.Shut{}:
      Empty.absurd({B.In{B.Sand{}} == B.Shut{} : B.Port}, M.clash(h))
    case B.In{B.Sand{}} B.Way{}:
      Empty.absurd({B.In{B.Sand{}} == B.Way{} : B.Port}, M.clash(h))
    case B.In{B.Sand{}} B.In{B.Coal{}}:
      Empty.absurd({B.In{B.Sand{}} == B.In{B.Coal{}} : B.Port}, M.clash(h))
    case B.In{B.Sand{}} B.In{B.Sil{}}:
      Empty.absurd({B.In{B.Sand{}} == B.In{B.Sil{}} : B.Port}, M.clash(h))
    case B.In{B.Sil{}} B.Shut{}:
      Empty.absurd({B.In{B.Sil{}} == B.Shut{} : B.Port}, M.clash(h))
    case B.In{B.Sil{}} B.Way{}:
      Empty.absurd({B.In{B.Sil{}} == B.Way{} : B.Port}, M.clash(h))
    case B.In{B.Sil{}} B.In{B.Coal{}}:
      Empty.absurd({B.In{B.Sil{}} == B.In{B.Coal{}} : B.Port}, M.clash(h))
    case B.In{B.Sil{}} B.In{B.Sand{}}:
      Empty.absurd({B.In{B.Sil{}} == B.In{B.Sand{}} : B.Port}, M.clash(h))

def any_port_has(ps: +List<B.Port>, +p: B.Port, +q: B.R, h: M.Yes(B.has_port(ps, p)), +a: M.Yes(B.ask_port(q, p))) -> M.Yes(B.any_port(q, ps)):
  match ps:
    case Nil{}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case Con{+x, +r}:
      or_do(Nat.is_eq(B.port_code(x), B.port_code(p)), B.has_port(r, p), M.Yes(B.ask_port(q, x) || B.any_port(q, r)), h,
        e => or_l(B.ask_port(q, x), B.any_port(q, r), (%Equal.sym(B.Port, x, p, port_true(x, p, e)) : M.Yes(B.ask_port(q, _))
          a)),
        e => or_r(B.ask_port(q, x), B.any_port(q, r), any_port_has(r, p, q, e, a)))

def all_port_has(ps: +List<B.Port>, +p: B.Port, +q: B.R, h: M.Yes(B.has_port(ps, p)), +a: M.Yes(B.all_port(q, ps))) -> M.Yes(B.ask_port(q, p)):
  match ps:
    case Nil{}:
      Empty.absurd(M.Yes(B.ask_port(q, p)), M.clash(h))
    case Con{+x, +r}:
      or_do(Nat.is_eq(B.port_code(x), B.port_code(p)), B.has_port(r, p), M.Yes(B.ask_port(q, p)), h,
        e => (%port_true(x, p, e) : M.Yes(B.ask_port(q, _))
          M.left(B.ask_port(q, x), B.all_port(q, r), a)),
        e => all_port_has(r, p, q, e, M.right(B.ask_port(q, x), B.all_port(q, r), a)))

# ---- A view fits the masks ----

def Fits(vs: +List<View>, ms: +List<B.Mask>) -> Data:
  match vs ms:
    case Nil{} Nil{}:
      Unit
    case Con{View{k, e, n, w, s}, r} Con{B.Mask{ks, a, b, c, d}, q}:
      M.Both(M.Yes(B.has(ks, k)), M.Both(M.Yes(B.has_port(a, e)), M.Both(M.Yes(B.has_port(b, n)), M.Both(M.Yes(B.has_port(c, w)), M.Both(M.Yes(B.has_port(d, s)), Fits(r, q))))))
    case _ _:
      Empty

# Tile j of the view answers yes.
def tile(vs: +List<View>, j: Nat, +q: B.Q) -> Bool:
  match vs j:
    case Nil{} j:
      False{}
    case Con{View{k, e, n, w, s}, r} 0n:
      B.ask(q, k)
    case Con{v, r} 1n+i:
      tile(r, i, q)

def port_in(v: View, x: Game.Rot) -> B.Port:
  match v x:
    case View{k, e, n, w, s} Game.East{}:
      e
    case View{k, e, n, w, s} Game.North{}:
      n
    case View{k, e, n, w, s} Game.West{}:
      w
    case View{k, e, n, w, s} Game.South{}:
      s

def rim(vs: +List<View>, j: Nat, x: Game.Rot, +q: B.R) -> Bool:
  match vs j:
    case Nil{} j:
      False{}
    case Con{v, r} 0n:
      B.ask_port(q, port_in(v, x))
    case Con{v, r} 1n+i:
      rim(r, i, x, q)

def any_at(vs: +List<View>, ms: +List<B.Mask>, j: Nat, +q: B.Q, fit: Fits(vs, ms), a: M.Yes(tile(vs, j, q))) -> M.Yes(B.any(q, B.kinds(ms, j))):
  match vs ms j:
    case Nil{} Nil{} j:
      a
    case Nil{} Con{B.Mask{ks, e, n, w, s}, r} j:
      Empty.absurd(M.Yes(B.any(q, B.kinds(B.Mask{ks, e, n, w, s} <> r, j))), fit)
    case Con{View{k, e, n, w, s}, r} Nil{} j:
      Empty.absurd(M.Yes(B.any(q, B.kinds(Nil{}, j))), fit)
    case Con{View{+k, e, n, w, s}, r} Con{B.Mask{+ks, x, y, z, u}, t} 0n:
      (h, rest) = fit
      any_has(ks, k, q, h, a)
    case Con{View{k, e, n, w, s}, r} Con{B.Mask{ks, x, y, z, u}, t} 1n+i:
      (h, (h1, (h2, (h3, (h4, more))))) = fit
      any_at(r, t, i, q, more, a)

def any_port_here(v: View, m: B.Mask, x: Game.Rot, +q: B.R, fit: Fits([v], [m]), a: M.Yes(B.ask_port(q, port_in(v, x)))) -> M.Yes(B.any_port(q, B.port_of(m, x))):
  match v m x:
    case View{k, +p, n, w, s} B.Mask{ks, +ps, b, c, d} Game.East{}:
      (h, (h1, more)) = fit
      any_port_has(ps, p, q, h1, a)
    case View{k, e, +p, w, s} B.Mask{ks, b, +ps, c, d} Game.North{}:
      (h, (h1, (h2, more))) = fit
      any_port_has(ps, p, q, h2, a)
    case View{k, e, n, +p, s} B.Mask{ks, b, c, +ps, d} Game.West{}:
      (h, (h1, (h2, (h3, more)))) = fit
      any_port_has(ps, p, q, h3, a)
    case View{k, e, n, w, +p} B.Mask{ks, b, c, d, +ps} Game.South{}:
      (h, (h1, (h2, (h3, (h4, more))))) = fit
      any_port_has(ps, p, q, h4, a)

def fits_head(v: View, r: +List<View>, m: B.Mask, t: +List<B.Mask>, fit: Fits(v <> r, m <> t)) -> Fits([v], [m]):
  match v m:
    case View{k, e, n, w, s} B.Mask{ks, a, b, c, d}:
      (h, (h1, (h2, (h3, (h4, more))))) = fit
      (h, (h1, (h2, (h3, (h4, Unit{})))))

def fits_tail(v: View, r: +List<View>, m: B.Mask, t: +List<B.Mask>, fit: Fits(v <> r, m <> t)) -> Fits(r, t):
  match v m:
    case View{k, e, n, w, s} B.Mask{ks, a, b, c, d}:
      (h, (h1, (h2, (h3, (h4, more))))) = fit
      more

def lost(v: View, -r: +List<View>, -A: Type, fit: Fits(v <> r, Nil{})) -> A:
  match v:
    case View{k, e, n, w, s}:
      Empty.absurd(A, fit)

def lost_mask(m: B.Mask, -t: +List<B.Mask>, -A: Type, fit: Fits(Nil{}, m <> t)) -> A:
  match m:
    case B.Mask{k, e, n, w, s}:
      Empty.absurd(A, fit)

def any_port_at(vs: +List<View>, ms: +List<B.Mask>, j: Nat, +x: Game.Rot, +q: B.R, +fit: Fits(vs, ms), a: M.Yes(rim(vs, j, x, q))) -> M.Yes(B.any_port(q, B.ports(ms, j, x))):
  match vs ms j:
    case Nil{} Nil{} j:
      a
    case Nil{} Con{m, t} j:
      lost_mask(m, t, M.Yes(B.any_port(q, B.ports(m <> t, j, x))), fit)
    case Con{v, r} Nil{} j:
      lost(v, r, M.Yes(B.any_port(q, B.ports(Nil{}, j, x))), fit)
    case Con{+v, +r} Con{+m, +t} 0n:
      any_port_here(v, m, x, q, fits_head(v, r, m, t, fit), a)
    case Con{+v, +r} Con{+m, +t} 1n+i:
      any_port_at(r, t, i, x, q, fits_tail(v, r, m, t, fit), a)

# ---- Stops ----

def stop_same(a: B.Stop) -> M.Yes(B.same(a, a)):
  match a:
    case B.At{+j, +d, +n}:
      M.joined(Nat.is_eq(j, j), B.rot(d, d) && Nat.is_eq(n, n), nat_same(j), M.joined(B.rot(d, d), Nat.is_eq(n, n), rot_same(d), nat_same(n)))
    case B.Oven{q}:
      nat_same(q)

def stop_true(a: B.Stop, b: B.Stop, +h: M.Yes(B.same(a, b))) -> {a == b : B.Stop}:
  match a b:
    case B.At{+i, +d, +n} B.At{+j, +e, +m}:
      +p = M.right(Nat.is_eq(i, j), B.rot(d, e) && Nat.is_eq(n, m), h)
      %nat_true(i, j, M.left(Nat.is_eq(i, j), B.rot(d, e) && Nat.is_eq(n, m), h)) : {B.At{i, d, n} == B.At{_, e, m} : B.Stop}
      %rot_true(d, e, M.left(B.rot(d, e), Nat.is_eq(n, m), p)) : {B.At{i, d, n} == B.At{i, _, m} : B.Stop}
      %nat_true(n, m, M.right(B.rot(d, e), Nat.is_eq(n, m), p)) : {B.At{i, d, n} == B.At{i, d, _} : B.Stop}
      {==}
    case B.Oven{+p} B.Oven{+q}:
      %nat_true(p, q, h) : {B.Oven{p} == B.Oven{_} : B.Stop}
      {==}
    case B.At{i, d, n} B.Oven{q}:
      Empty.absurd({B.At{i, d, n} == B.Oven{q} : B.Stop}, M.clash(h))
    case B.Oven{q} B.At{i, d, n}:
      Empty.absurd({B.Oven{q} == B.At{i, d, n} : B.Stop}, M.clash(h))

def east_true(d: Game.Rot, n: Nat, h: M.Yes(B.east(d, n))) -> M.Both({d == Game.East{} : Game.Rot}, {n == 0n : Nat}):
  match d n:
    case Game.East{} 0n:
      ({==}, {==})
    case Game.East{} 1n+m:
      Empty.absurd(M.Both({Game.East{} == Game.East{} : Game.Rot}, {1n+m == 0n : Nat}), M.clash(h))
    case Game.North{} m:
      Empty.absurd(M.Both({Game.North{} == Game.East{} : Game.Rot}, {m == 0n : Nat}), M.clash(h))
    case Game.West{} m:
      Empty.absurd(M.Both({Game.West{} == Game.East{} : Game.Rot}, {m == 0n : Nat}), M.clash(h))
    case Game.South{} m:
      Empty.absurd(M.Both({Game.South{} == Game.East{} : Game.Rot}, {m == 0n : Nat}), M.clash(h))

def none_below(m: Nat, h: M.Yes(Nat.is_lt(m, 0n))) -> Empty:
  match m:
    case 0n:
      M.clash(h)
    case 1n+k:
      M.clash(h)

def zero_low(n: Nat, h: M.Yes(B.zero(n))) -> M.Yes(Nat.is_lt(n, 3n)):
  match n:
    case 0n:
      {==}
    case 1n+m:
      Empty.absurd(M.Yes(Nat.is_lt(1n+m, 3n)), M.clash(h))

def east_low(d: Game.Rot, n: Nat, h: M.Yes(B.east(d, n))) -> M.Yes(Nat.is_lt(n, 3n)):
  match d n:
    case d 0n:
      {==}
    case Game.East{} 1n+m:
      Empty.absurd(M.Yes(Nat.is_lt(1n+m, 3n)), M.clash(h))
    case Game.North{} 1n+m:
      Empty.absurd(M.Yes(Nat.is_lt(1n+m, 3n)), M.clash(h))
    case Game.West{} 1n+m:
      Empty.absurd(M.Yes(Nat.is_lt(1n+m, 3n)), M.clash(h))
    case Game.South{} 1n+m:
      Empty.absurd(M.Yes(Nat.is_lt(1n+m, 3n)), M.clash(h))

# An item is held behind at most two gates.
def low(k: B.K, +d: Game.Rot, +n: Nat, h: M.Yes(B.stands(k, d, n))) -> M.Yes(Nat.is_lt(n, 3n)):
  match k:
    case B.Gate{}:
      h
    case B.Sort{c, s, x}:
      h
    case B.Cross{}:
      zero_low(n, h)
    case B.Inert{}:
      east_low(d, n, h)
    case B.Hub{}:
      east_low(d, n, h)
    case B.Tray{}:
      east_low(d, n, h)
    case B.Load{r}:
      east_low(d, n, h)
    case B.End{}:
      east_low(d, n, h)
    case B.Belt{r}:
      east_low(d, n, h)
    case B.Arm{r}:
      east_low(d, n, h)
    case B.Unl{c, s, x}:
      east_low(d, n, h)
    case B.Link{t, r}:
      east_low(d, n, h)

def tile_low(vs: +List<View>, j: Nat, +i: B.Item, +d: Game.Rot, +n: Nat, +x: Game.Rot, h: M.Yes(tile(vs, j, B.Give{i, d, n, x}))) -> M.Yes(Nat.is_lt(n, 3n)):
  match vs j:
    case Nil{} j:
      Empty.absurd(M.Yes(Nat.is_lt(n, 3n)), M.clash(h))
    case Con{View{+k, e, m, w, s}, r} 0n:
      low(k, d, n, M.right(B.gives(k, i, d, x), B.stands(k, d, n), h))
    case Con{v, r} 1n+l:
      tile_low(r, l, i, d, n, x, h)

# The three stops at which a tile may hold what it took in direction b after n gates.
def Three(b: Game.Rot, n: Nat, e: Game.Rot, m: Nat) -> Type:
  M.Yes(B.rot(b, e) && Nat.is_eq(1n+n, m)) | (M.Yes(B.rot(b, e) && B.zero(m)) | M.Yes(B.east(e, m)))

def three(k: B.K, +b: Game.Rot, +n: Nat, +e: Game.Rot, +m: Nat, +h: M.Yes(B.holds(k, b, n, e, m))) -> Three(b, n, e, m):
  match k:
    case B.Gate{}:
      Inl{M.joined(B.rot(b, e), Nat.is_eq(1n+n, m), M.left(B.rot(b, e), Nat.is_lt(n, 2n) && Nat.is_eq(1n+n, m), h), M.right(Nat.is_lt(n, 2n), Nat.is_eq(1n+n, m), M.right(B.rot(b, e), Nat.is_lt(n, 2n) && Nat.is_eq(1n+n, m), h)))}
    case B.Sort{c, s, x}:
      Inl{M.joined(B.rot(b, e), Nat.is_eq(1n+n, m), M.left(B.rot(b, e), Nat.is_lt(n, 2n) && Nat.is_eq(1n+n, m), h), M.right(Nat.is_lt(n, 2n), Nat.is_eq(1n+n, m), M.right(B.rot(b, e), Nat.is_lt(n, 2n) && Nat.is_eq(1n+n, m), h)))}
    case B.Cross{}:
      Inr{Inl{h}}
    case B.Inert{}:
      Inr{Inr{h}}
    case B.Hub{}:
      Inr{Inr{h}}
    case B.Tray{}:
      Inr{Inr{h}}
    case B.Load{r}:
      Inr{Inr{h}}
    case B.End{}:
      Inr{Inr{h}}
    case B.Belt{r}:
      Inr{Inr{h}}
    case B.Arm{r}:
      Inr{Inr{h}}
    case B.Unl{c, s, x}:
      Inr{Inr{h}}
    case B.Link{t, r}:
      Inr{Inr{h}}

def tile_three(vs: +List<View>, j: Nat, +b: Game.Rot, +n: Nat, +e: Game.Rot, +m: Nat, h: M.Yes(tile(vs, j, B.Take{b, n, e, m}))) -> Three(b, n, e, m):
  match vs j:
    case Nil{} j:
      Empty.absurd(Three(b, n, e, m), M.clash(h))
    case Con{View{+k, u, v, w, s}, r} 0n:
      three(k, b, n, e, m, M.right(B.takes(k, b, True{}, False{}), B.holds(k, b, n, e, m), h))
    case Con{v, r} 1n+l:
      tile_three(r, l, b, n, e, m, h)

# ---- What the lists of next stops hold ----

def put_here(yes: Bool, +s: B.Stop, -rest: +List<B.Stop>, e: M.Yes(yes)) -> M.Yes(B.mem(B.put(yes, s, rest), s)):
  match yes:
    case True{}:
      or_l(B.same(s, s), B.mem(rest, s), stop_same(s))
    case False{}:
      Empty.absurd(M.Yes(B.mem(rest, s)), M.clash(e))

def put_skip(yes: Bool, +s: B.Stop, -rest: +List<B.Stop>, +t: B.Stop, e: M.Yes(B.mem(rest, t))) -> M.Yes(B.mem(B.put(yes, s, rest), t)):
  match yes:
    case True{}:
      or_r(B.same(s, t), B.mem(rest, t), e)
    case False{}:
      e

def one_skip(+ks: +List<B.K>, +a: Nat, +i: B.Item, +n: Nat, +e: Game.Rot, +d: Game.Rot, -rest: +List<B.Stop>, +t: B.Stop, h: M.Yes(B.mem(rest, t))) -> M.Yes(B.mem(B.one(ks, a, i, n, e, d, rest), t)):
  put_skip(B.any(B.Give{i, d, n, e}, ks), B.At{a, d, n}, rest, t, h)

def one_here(+ks: +List<B.K>, +a: Nat, +i: B.Item, +n: Nat, +e: Game.Rot, +d: Game.Rot, -rest: +List<B.Stop>, h: M.Yes(B.any(B.Give{i, d, n, e}, ks))) -> M.Yes(B.mem(B.one(ks, a, i, n, e, d, rest), B.At{a, d, n})):
  put_here(B.any(B.Give{i, d, n, e}, ks), B.At{a, d, n}, rest, h)

def four_at(+ks: +List<B.K>, +a: Nat, +i: B.Item, +n: Nat, +e: Game.Rot, -rest: +List<B.Stop>, d: Game.Rot, h: M.Yes(B.any(B.Give{i, d, n, e}, ks))) -> M.Yes(B.mem(B.four(ks, a, i, n, e, rest), B.At{a, d, n})):
  match d:
    case Game.East{}:
      one_here(ks, a, i, n, e, Game.East{}, B.one(ks, a, i, n, e, Game.North{}, B.one(ks, a, i, n, e, Game.West{}, B.one(ks, a, i, n, e, Game.South{}, rest))), h)
    case Game.North{}:
      one_skip(ks, a, i, n, e, Game.East{}, B.one(ks, a, i, n, e, Game.North{}, B.one(ks, a, i, n, e, Game.West{}, B.one(ks, a, i, n, e, Game.South{}, rest))), B.At{a, Game.North{}, n}, one_here(ks, a, i, n, e, Game.North{}, B.one(ks, a, i, n, e, Game.West{}, B.one(ks, a, i, n, e, Game.South{}, rest)), h))
    case Game.West{}:
      one_skip(ks, a, i, n, e, Game.East{}, B.one(ks, a, i, n, e, Game.North{}, B.one(ks, a, i, n, e, Game.West{}, B.one(ks, a, i, n, e, Game.South{}, rest))), B.At{a, Game.West{}, n}, one_skip(ks, a, i, n, e, Game.North{}, B.one(ks, a, i, n, e, Game.West{}, B.one(ks, a, i, n, e, Game.South{}, rest)), B.At{a, Game.West{}, n}, one_here(ks, a, i, n, e, Game.West{}, B.one(ks, a, i, n, e, Game.South{}, rest), h)))
    case Game.South{}:
      one_skip(ks, a, i, n, e, Game.East{}, B.one(ks, a, i, n, e, Game.North{}, B.one(ks, a, i, n, e, Game.West{}, B.one(ks, a, i, n, e, Game.South{}, rest))), B.At{a, Game.South{}, n}, one_skip(ks, a, i, n, e, Game.North{}, B.one(ks, a, i, n, e, Game.West{}, B.one(ks, a, i, n, e, Game.South{}, rest)), B.At{a, Game.South{}, n}, one_skip(ks, a, i, n, e, Game.West{}, B.one(ks, a, i, n, e, Game.South{}, rest), B.At{a, Game.South{}, n}, one_here(ks, a, i, n, e, Game.South{}, rest, h))))

def four_skip(+ks: +List<B.K>, +a: Nat, +i: B.Item, +n: Nat, +e: Game.Rot, -rest: +List<B.Stop>, +t: B.Stop, h: M.Yes(B.mem(rest, t))) -> M.Yes(B.mem(B.four(ks, a, i, n, e, rest), t)):
  one_skip(ks, a, i, n, e, Game.East{}, B.one(ks, a, i, n, e, Game.North{}, B.one(ks, a, i, n, e, Game.West{}, B.one(ks, a, i, n, e, Game.South{}, rest))), t, one_skip(ks, a, i, n, e, Game.North{}, B.one(ks, a, i, n, e, Game.West{}, B.one(ks, a, i, n, e, Game.South{}, rest)), t, one_skip(ks, a, i, n, e, Game.West{}, B.one(ks, a, i, n, e, Game.South{}, rest), t, one_skip(ks, a, i, n, e, Game.South{}, rest, t, h))))

def four_if_at(yes: Bool, +ks: +List<B.K>, +a: Nat, +i: B.Item, +n: Nat, +e: Game.Rot, -rest: +List<B.Stop>, d: Game.Rot, y: M.Yes(yes), h: M.Yes(B.any(B.Give{i, d, n, e}, ks))) -> M.Yes(B.mem(B.four_if(yes, ks, a, i, n, e, rest), B.At{a, d, n})):
  match yes:
    case True{}:
      four_at(ks, a, i, n, e, rest, d, h)
    case False{}:
      Empty.absurd(M.Yes(B.mem(rest, B.At{a, d, n})), M.clash(y))

def four_if_skip(yes: Bool, +ks: +List<B.K>, +a: Nat, +i: B.Item, +n: Nat, +e: Game.Rot, -rest: +List<B.Stop>, +t: B.Stop, h: M.Yes(B.mem(rest, t))) -> M.Yes(B.mem(B.four_if(yes, ks, a, i, n, e, rest), t)):
  match yes:
    case True{}:
      four_skip(ks, a, i, n, e, rest, t, h)
    case False{}:
      h

def behind_skip(s: B.Side, +ms: +List<B.Mask>, +i: B.Item, +j: Nat, +d: Game.Rot, +n: Nat, +b: Game.Rot, -rest: +List<B.Stop>, +t: B.Stop, h: M.Yes(B.mem(rest, t))) -> M.Yes(B.mem(B.behind(s, ms, i, j, d, n, b, rest), t)):
  match s:
    case B.Rim{}:
      h
    case B.Fire{+q}:
      put_skip(B.east(d, n) && B.any(B.Lets{i}, B.kinds(ms, j)), B.Oven{q}, rest, t, h)
    case B.By{+a}:
      four_if_skip(B.any(B.Take{b, 0n, d, n}, B.kinds(ms, j)), B.kinds(ms, a), a, i, 0n, b, B.four_if(B.any(B.Take{b, 1n, d, n}, B.kinds(ms, j)), B.kinds(ms, a), a, i, 1n, b, B.four_if(B.any(B.Take{b, 2n, d, n}, B.kinds(ms, j)), B.kinds(ms, a), a, i, 2n, b, B.put(B.zero(n) && B.any(B.Trays{}, B.kinds(ms, a)), B.At{a, Game.East{}, 0n}, rest))), t, four_if_skip(B.any(B.Take{b, 1n, d, n}, B.kinds(ms, j)), B.kinds(ms, a), a, i, 1n, b, B.four_if(B.any(B.Take{b, 2n, d, n}, B.kinds(ms, j)), B.kinds(ms, a), a, i, 2n, b, B.put(B.zero(n) && B.any(B.Trays{}, B.kinds(ms, a)), B.At{a, Game.East{}, 0n}, rest)), t, four_if_skip(B.any(B.Take{b, 2n, d, n}, B.kinds(ms, j)), B.kinds(ms, a), a, i, 2n, b, B.put(B.zero(n) && B.any(B.Trays{}, B.kinds(ms, a)), B.At{a, Game.East{}, 0n}, rest), t, put_skip(B.zero(n) && B.any(B.Trays{}, B.kinds(ms, a)), B.At{a, Game.East{}, 0n}, rest, t, h))))

def behind_near(+ms: +List<B.Mask>, +i: B.Item, +j: Nat, +d: Game.Rot, +n: Nat, +b: Game.Rot, -rest: +List<B.Stop>, +a: Nat, +e: Game.Rot, m: Nat, l: M.Yes(Nat.is_lt(m, 3n)), y: M.Yes(B.any(B.Take{b, m, d, n}, B.kinds(ms, j))), h: M.Yes(B.any(B.Give{i, e, m, b}, B.kinds(ms, a)))) -> M.Yes(B.mem(B.behind(B.By{a}, ms, i, j, d, n, b, rest), B.At{a, e, m})):
  match m:
    case 0n:
      four_if_at(B.any(B.Take{b, 0n, d, n}, B.kinds(ms, j)), B.kinds(ms, a), a, i, 0n, b, B.four_if(B.any(B.Take{b, 1n, d, n}, B.kinds(ms, j)), B.kinds(ms, a), a, i, 1n, b, B.four_if(B.any(B.Take{b, 2n, d, n}, B.kinds(ms, j)), B.kinds(ms, a), a, i, 2n, b, B.put(B.zero(n) && B.any(B.Trays{}, B.kinds(ms, a)), B.At{a, Game.East{}, 0n}, rest))), e, y, h)
    case 1n:
      four_if_skip(B.any(B.Take{b, 0n, d, n}, B.kinds(ms, j)), B.kinds(ms, a), a, i, 0n, b, B.four_if(B.any(B.Take{b, 1n, d, n}, B.kinds(ms, j)), B.kinds(ms, a), a, i, 1n, b, B.four_if(B.any(B.Take{b, 2n, d, n}, B.kinds(ms, j)), B.kinds(ms, a), a, i, 2n, b, B.put(B.zero(n) && B.any(B.Trays{}, B.kinds(ms, a)), B.At{a, Game.East{}, 0n}, rest))), B.At{a, e, 1n}, four_if_at(B.any(B.Take{b, 1n, d, n}, B.kinds(ms, j)), B.kinds(ms, a), a, i, 1n, b, B.four_if(B.any(B.Take{b, 2n, d, n}, B.kinds(ms, j)), B.kinds(ms, a), a, i, 2n, b, B.put(B.zero(n) && B.any(B.Trays{}, B.kinds(ms, a)), B.At{a, Game.East{}, 0n}, rest)), e, y, h))
    case 2n:
      four_if_skip(B.any(B.Take{b, 0n, d, n}, B.kinds(ms, j)), B.kinds(ms, a), a, i, 0n, b, B.four_if(B.any(B.Take{b, 1n, d, n}, B.kinds(ms, j)), B.kinds(ms, a), a, i, 1n, b, B.four_if(B.any(B.Take{b, 2n, d, n}, B.kinds(ms, j)), B.kinds(ms, a), a, i, 2n, b, B.put(B.zero(n) && B.any(B.Trays{}, B.kinds(ms, a)), B.At{a, Game.East{}, 0n}, rest))), B.At{a, e, 2n}, four_if_skip(B.any(B.Take{b, 1n, d, n}, B.kinds(ms, j)), B.kinds(ms, a), a, i, 1n, b, B.four_if(B.any(B.Take{b, 2n, d, n}, B.kinds(ms, j)), B.kinds(ms, a), a, i, 2n, b, B.put(B.zero(n) && B.any(B.Trays{}, B.kinds(ms, a)), B.At{a, Game.East{}, 0n}, rest)), B.At{a, e, 2n}, four_if_at(B.any(B.Take{b, 2n, d, n}, B.kinds(ms, j)), B.kinds(ms, a), a, i, 2n, b, B.put(B.zero(n) && B.any(B.Trays{}, B.kinds(ms, a)), B.At{a, Game.East{}, 0n}, rest), e, y, h)))
    case 3n+m:
      Empty.absurd(M.Yes(B.mem(B.behind(B.By{a}, ms, i, j, d, n, b, rest), B.At{a, e, 3n+m})), none_below(m, l))

def behind_tray(+ms: +List<B.Mask>, +i: B.Item, +j: Nat, +d: Game.Rot, +n: Nat, +b: Game.Rot, -rest: +List<B.Stop>, +a: Nat, x: M.Yes(B.zero(n)), y: M.Yes(B.any(B.Trays{}, B.kinds(ms, a)))) -> M.Yes(B.mem(B.behind(B.By{a}, ms, i, j, d, n, b, rest), B.At{a, Game.East{}, 0n})):
  four_if_skip(B.any(B.Take{b, 0n, d, n}, B.kinds(ms, j)), B.kinds(ms, a), a, i, 0n, b, B.four_if(B.any(B.Take{b, 1n, d, n}, B.kinds(ms, j)), B.kinds(ms, a), a, i, 1n, b, B.four_if(B.any(B.Take{b, 2n, d, n}, B.kinds(ms, j)), B.kinds(ms, a), a, i, 2n, b, B.put(B.zero(n) && B.any(B.Trays{}, B.kinds(ms, a)), B.At{a, Game.East{}, 0n}, rest))), B.At{a, Game.East{}, 0n}, four_if_skip(B.any(B.Take{b, 1n, d, n}, B.kinds(ms, j)), B.kinds(ms, a), a, i, 1n, b, B.four_if(B.any(B.Take{b, 2n, d, n}, B.kinds(ms, j)), B.kinds(ms, a), a, i, 2n, b, B.put(B.zero(n) && B.any(B.Trays{}, B.kinds(ms, a)), B.At{a, Game.East{}, 0n}, rest)), B.At{a, Game.East{}, 0n}, four_if_skip(B.any(B.Take{b, 2n, d, n}, B.kinds(ms, j)), B.kinds(ms, a), a, i, 2n, b, B.put(B.zero(n) && B.any(B.Trays{}, B.kinds(ms, a)), B.At{a, Game.East{}, 0n}, rest), B.At{a, Game.East{}, 0n}, put_here(B.zero(n) && B.any(B.Trays{}, B.kinds(ms, a)), B.At{a, Game.East{}, 0n}, rest, M.joined(B.zero(n), B.any(B.Trays{}, B.kinds(ms, a)), x, y)))))

def behind_oven(+ms: +List<B.Mask>, +i: B.Item, +j: Nat, +d: Game.Rot, +n: Nat, +b: Game.Rot, -rest: +List<B.Stop>, +q: Nat, x: M.Yes(B.east(d, n)), y: M.Yes(B.any(B.Lets{i}, B.kinds(ms, j)))) -> M.Yes(B.mem(B.behind(B.Fire{q}, ms, i, j, d, n, b, rest), B.Oven{q})):
  put_here(B.east(d, n) && B.any(B.Lets{i}, B.kinds(ms, j)), B.Oven{q}, rest, M.joined(B.east(d, n), B.any(B.Lets{i}, B.kinds(ms, j)), x, y))

# Through side x of a tile, whatever the other sides add.
def before_side(+f: +List<B.Sides>, +ms: +List<B.Mask>, +i: B.Item, +j: Nat, +d: Game.Rot, +n: Nat, x: Game.Rot, +t: B.Stop, h: @-r:+List<B.Stop> -> M.Yes(B.mem(B.behind(B.side(f, j, x), ms, i, j, d, n, B.back(x), r), t))) -> M.Yes(B.mem(B.before(f, ms, i, B.At{j, d, n}), t)):
  match x:
    case Game.East{}:
      h(B.behind(B.side(f, j, Game.North{}), ms, i, j, d, n, Game.South{}, B.behind(B.side(f, j, Game.West{}), ms, i, j, d, n, Game.East{}, B.behind(B.side(f, j, Game.South{}), ms, i, j, d, n, Game.North{}, B.linkers_if(B.east(d, n) && B.any(B.Spans{}, B.kinds(ms, j)), ms, j, Nil{})))))
    case Game.North{}:
      behind_skip(B.side(f, j, Game.East{}), ms, i, j, d, n, Game.West{}, B.behind(B.side(f, j, Game.North{}), ms, i, j, d, n, Game.South{}, B.behind(B.side(f, j, Game.West{}), ms, i, j, d, n, Game.East{}, B.behind(B.side(f, j, Game.South{}), ms, i, j, d, n, Game.North{}, B.linkers_if(B.east(d, n) && B.any(B.Spans{}, B.kinds(ms, j)), ms, j, Nil{})))), t, h(B.behind(B.side(f, j, Game.West{}), ms, i, j, d, n, Game.East{}, B.behind(B.side(f, j, Game.South{}), ms, i, j, d, n, Game.North{}, B.linkers_if(B.east(d, n) && B.any(B.Spans{}, B.kinds(ms, j)), ms, j, Nil{})))))
    case Game.West{}:
      behind_skip(B.side(f, j, Game.East{}), ms, i, j, d, n, Game.West{}, B.behind(B.side(f, j, Game.North{}), ms, i, j, d, n, Game.South{}, B.behind(B.side(f, j, Game.West{}), ms, i, j, d, n, Game.East{}, B.behind(B.side(f, j, Game.South{}), ms, i, j, d, n, Game.North{}, B.linkers_if(B.east(d, n) && B.any(B.Spans{}, B.kinds(ms, j)), ms, j, Nil{})))), t, behind_skip(B.side(f, j, Game.North{}), ms, i, j, d, n, Game.South{}, B.behind(B.side(f, j, Game.West{}), ms, i, j, d, n, Game.East{}, B.behind(B.side(f, j, Game.South{}), ms, i, j, d, n, Game.North{}, B.linkers_if(B.east(d, n) && B.any(B.Spans{}, B.kinds(ms, j)), ms, j, Nil{}))), t, h(B.behind(B.side(f, j, Game.South{}), ms, i, j, d, n, Game.North{}, B.linkers_if(B.east(d, n) && B.any(B.Spans{}, B.kinds(ms, j)), ms, j, Nil{})))))
    case Game.South{}:
      behind_skip(B.side(f, j, Game.East{}), ms, i, j, d, n, Game.West{}, B.behind(B.side(f, j, Game.North{}), ms, i, j, d, n, Game.South{}, B.behind(B.side(f, j, Game.West{}), ms, i, j, d, n, Game.East{}, B.behind(B.side(f, j, Game.South{}), ms, i, j, d, n, Game.North{}, B.linkers_if(B.east(d, n) && B.any(B.Spans{}, B.kinds(ms, j)), ms, j, Nil{})))), t, behind_skip(B.side(f, j, Game.North{}), ms, i, j, d, n, Game.South{}, B.behind(B.side(f, j, Game.West{}), ms, i, j, d, n, Game.East{}, B.behind(B.side(f, j, Game.South{}), ms, i, j, d, n, Game.North{}, B.linkers_if(B.east(d, n) && B.any(B.Spans{}, B.kinds(ms, j)), ms, j, Nil{}))), t, behind_skip(B.side(f, j, Game.West{}), ms, i, j, d, n, Game.East{}, B.behind(B.side(f, j, Game.South{}), ms, i, j, d, n, Game.North{}, B.linkers_if(B.east(d, n) && B.any(B.Spans{}, B.kinds(ms, j)), ms, j, Nil{})), t, h(B.linkers_if(B.east(d, n) && B.any(B.Spans{}, B.kinds(ms, j)), ms, j, Nil{})))))

def before_link(+f: +List<B.Sides>, +ms: +List<B.Mask>, +i: B.Item, +j: Nat, +d: Game.Rot, +n: Nat, +t: B.Stop, h: M.Yes(B.mem(B.linkers_if(B.east(d, n) && B.any(B.Spans{}, B.kinds(ms, j)), ms, j, Nil{}), t))) -> M.Yes(B.mem(B.before(f, ms, i, B.At{j, d, n}), t)):
  behind_skip(B.side(f, j, Game.East{}), ms, i, j, d, n, Game.West{}, B.behind(B.side(f, j, Game.North{}), ms, i, j, d, n, Game.South{}, B.behind(B.side(f, j, Game.West{}), ms, i, j, d, n, Game.East{}, B.behind(B.side(f, j, Game.South{}), ms, i, j, d, n, Game.North{}, B.linkers_if(B.east(d, n) && B.any(B.Spans{}, B.kinds(ms, j)), ms, j, Nil{})))), t, behind_skip(B.side(f, j, Game.North{}), ms, i, j, d, n, Game.South{}, B.behind(B.side(f, j, Game.West{}), ms, i, j, d, n, Game.East{}, B.behind(B.side(f, j, Game.South{}), ms, i, j, d, n, Game.North{}, B.linkers_if(B.east(d, n) && B.any(B.Spans{}, B.kinds(ms, j)), ms, j, Nil{}))), t, behind_skip(B.side(f, j, Game.West{}), ms, i, j, d, n, Game.East{}, B.behind(B.side(f, j, Game.South{}), ms, i, j, d, n, Game.North{}, B.linkers_if(B.east(d, n) && B.any(B.Spans{}, B.kinds(ms, j)), ms, j, Nil{})), t, behind_skip(B.side(f, j, Game.South{}), ms, i, j, d, n, Game.North{}, B.linkers_if(B.east(d, n) && B.any(B.Spans{}, B.kinds(ms, j)), ms, j, Nil{}), t, h))))

# ---- Links and smelters, looked for in the list of all tiles ----

def shifted(+k: Nat, +a: Nat, -xs: +List<B.Stop>, d: Game.Rot, n: Nat, h: M.Yes(B.mem(xs, B.At{Nat.add(k, 1n+a), d, n}))) -> M.Yes(B.mem(xs, B.At{1n+Nat.add(k, a), d, n})):
  %A.add_succ(k, a) : M.Yes(B.mem(xs, B.At{_, d, n}))
  h

def linkers_at(ms: +List<B.Mask>, +a: Nat, +j: Nat, +rest: +List<B.Stop>, k: Nat, h: M.Yes(B.any(B.To{j}, B.kinds(ms, k)))) -> M.Yes(B.mem(B.linkers(ms, a, j, rest), B.At{Nat.add(k, a), Game.East{}, 0n})):
  match ms k:
    case Nil{} k:
      Empty.absurd(M.Yes(B.mem(rest, B.At{Nat.add(k, a), Game.East{}, 0n})), M.clash(h))
    case Con{B.Mask{+ks, e, n, w, s}, +r} 0n:
      put_here(B.any(B.To{j}, ks), B.At{a, Game.East{}, 0n}, B.linkers(r, 1n+a, j, rest), h)
    case Con{B.Mask{+ks, e, n, w, s}, +r} 1n++m:
      put_skip(B.any(B.To{j}, ks), B.At{a, Game.East{}, 0n}, B.linkers(r, 1n+a, j, rest), B.At{1n+Nat.add(m, a), Game.East{}, 0n},
        shifted(m, a, B.linkers(r, 1n+a, j, rest), Game.East{}, 0n, linkers_at(r, 1n+a, j, rest, m, h)))

def linkers_if_at(yes: Bool, +ms: +List<B.Mask>, +j: Nat, +rest: +List<B.Stop>, +k: Nat, y: M.Yes(yes), h: M.Yes(B.any(B.To{j}, B.kinds(ms, k)))) -> M.Yes(B.mem(B.linkers_if(yes, ms, j, rest), B.At{k, Game.East{}, 0n})):
  match yes:
    case True{}:
      %A.add_zero(k) : M.Yes(B.mem(B.linkers(ms, 0n, j, rest), B.At{_, Game.East{}, 0n}))
      linkers_at(ms, 0n, j, rest, k, h)
    case False{}:
      Empty.absurd(M.Yes(B.mem(rest, B.At{k, Game.East{}, 0n})), M.clash(y))

# Tile k may be any that has a mask.
def linked_at(ms: +List<B.Mask>, +a: Nat, +ks: +List<B.K>, +rest: +List<B.Stop>, k: Nat, +q: B.Q, in: M.Yes(B.any(q, B.kinds(ms, k))), h: M.Yes(B.any(B.To{Nat.add(k, a)}, ks))) -> M.Yes(B.mem(B.linked(ms, a, ks, rest), B.At{Nat.add(k, a), Game.East{}, 0n})):
  match ms k:
    case Nil{} k:
      Empty.absurd(M.Yes(B.mem(rest, B.At{Nat.add(k, a), Game.East{}, 0n})), M.clash(in))
    case Con{B.Mask{us, e, n, w, s}, +r} 0n:
      put_here(B.any(B.To{a}, ks), B.At{a, Game.East{}, 0n}, B.linked(r, 1n+a, ks, rest), h)
    case Con{B.Mask{us, e, n, w, s}, +r} 1n++m:
      put_skip(B.any(B.To{a}, ks), B.At{a, Game.East{}, 0n}, B.linked(r, 1n+a, ks, rest), B.At{1n+Nat.add(m, a), Game.East{}, 0n},
        shifted(m, a, B.linked(r, 1n+a, ks, rest), Game.East{}, 0n, linked_at(r, 1n+a, ks, rest, m, q, in, (%Equal.sym(Nat, Nat.add(m, 1n+a), 1n+Nat.add(m, a), A.add_succ(m, a)) : M.Yes(B.any(B.To{_}, ks))
          h))))

def linked_if_at(yes: Bool, +ms: +List<B.Mask>, +ks: +List<B.K>, +rest: +List<B.Stop>, +k: Nat, +q: B.Q, y: M.Yes(yes), in: M.Yes(B.any(q, B.kinds(ms, k))), h: M.Yes(B.any(B.To{k}, ks))) -> M.Yes(B.mem(B.linked_if(yes, ms, ks, rest), B.At{k, Game.East{}, 0n})):
  match yes:
    case True{}:
      %A.add_zero(k) : M.Yes(B.mem(B.linked(ms, 0n, ks, rest), B.At{_, Game.East{}, 0n}))
      linked_at(ms, 0n, ks, rest, k, q, in, (%Equal.sym(Nat, Nat.add(k, 0n), k, A.add_zero(k)) : M.Yes(B.any(B.To{_}, ks))
        h))
    case False{}:
      Empty.absurd(M.Yes(B.mem(rest, B.At{k, Game.East{}, 0n})), M.clash(y))

def fire_true(s: B.Side, +q: Nat, h: {s == B.Fire{q} : B.Side}) -> M.Yes(B.is_fire(s, q)):
  %Equal.sym(B.Side, s, B.Fire{q}, h) : M.Yes(B.is_fire(_, q))
  nat_same(q)

def feeder_at(yes: Bool, +ks: +List<B.K>, +a: Nat, +i: B.Item, +e: Game.Rot, +rest: +List<B.Stop>, +d: Game.Rot, n: Nat, l: M.Yes(Nat.is_lt(n, 3n)), y: M.Yes(yes), h: M.Yes(B.any(B.Give{i, d, n, e}, ks))) -> M.Yes(B.mem(B.feeder(yes, ks, a, i, e, rest), B.At{a, d, n})):
  match yes n:
    case True{} 0n:
      four_at(ks, a, i, 0n, e, B.four(ks, a, i, 1n, e, B.four(ks, a, i, 2n, e, rest)), d, h)
    case True{} 1n:
      four_skip(ks, a, i, 0n, e, B.four(ks, a, i, 1n, e, B.four(ks, a, i, 2n, e, rest)), B.At{a, d, 1n}, four_at(ks, a, i, 1n, e, B.four(ks, a, i, 2n, e, rest), d, h))
    case True{} 2n:
      four_skip(ks, a, i, 0n, e, B.four(ks, a, i, 1n, e, B.four(ks, a, i, 2n, e, rest)), B.At{a, d, 2n}, four_skip(ks, a, i, 1n, e, B.four(ks, a, i, 2n, e, rest), B.At{a, d, 2n}, four_at(ks, a, i, 2n, e, rest, d, h)))
    case True{} 3n+m:
      Empty.absurd(M.Yes(B.mem(B.feeder(True{}, ks, a, i, e, rest), B.At{a, d, 3n+m})), none_below(m, l))
    case False{} n:
      Empty.absurd(M.Yes(B.mem(rest, B.At{a, d, n})), M.clash(y))

def feeder_skip(yes: Bool, +ks: +List<B.K>, +a: Nat, +i: B.Item, +e: Game.Rot, +rest: +List<B.Stop>, +t: B.Stop, h: M.Yes(B.mem(rest, t))) -> M.Yes(B.mem(B.feeder(yes, ks, a, i, e, rest), t)):
  match yes:
    case True{}:
      four_skip(ks, a, i, 0n, e, B.four(ks, a, i, 1n, e, B.four(ks, a, i, 2n, e, rest)), t, four_skip(ks, a, i, 1n, e, B.four(ks, a, i, 2n, e, rest), t, four_skip(ks, a, i, 2n, e, rest, t, h)))
    case False{}:
      h

def into_skip(+ks: +List<B.K>, +a: Nat, +b: Game.Rot, +n: Nat, +rest: +List<B.Stop>, +t: B.Stop, h: M.Yes(B.mem(rest, t))) -> M.Yes(B.mem(B.into(ks, a, b, n, rest), t)):
  put_skip(B.any(B.Take{b, n, b, 1n+n}, ks), B.At{a, b, 1n+n}, B.put(B.any(B.Take{b, n, b, 0n}, ks), B.At{a, b, 0n}, B.put(B.any(B.Take{b, n, Game.East{}, 0n}, ks), B.At{a, Game.East{}, 0n}, rest)), t, put_skip(B.any(B.Take{b, n, b, 0n}, ks), B.At{a, b, 0n}, B.put(B.any(B.Take{b, n, Game.East{}, 0n}, ks), B.At{a, Game.East{}, 0n}, rest), t, put_skip(B.any(B.Take{b, n, Game.East{}, 0n}, ks), B.At{a, Game.East{}, 0n}, rest, t, h)))

def zero_true(m: Nat, h: M.Yes(B.zero(m))) -> {0n == m : Nat}:
  match m:
    case 0n:
      {==}
    case 1n+k:
      Empty.absurd({0n == 1n+k : Nat}, M.clash(h))

def into_go(+ks: +List<B.K>, +a: Nat, +b: Game.Rot, +n: Nat, +rest: +List<B.Stop>, +c: Game.Rot, +l: Nat, +e: Game.Rot, +m: Nat, +x: {c == e : Game.Rot}, +y: {l == m : Nat}, h: M.Yes(B.any(B.Take{b, n, e, m}, ks)), f: M.Yes(B.any(B.Take{b, n, c, l}, ks)) -> M.Yes(B.mem(B.into(ks, a, b, n, rest), B.At{a, c, l}))) -> M.Yes(B.mem(B.into(ks, a, b, n, rest), B.At{a, e, m})):
  %x : M.Yes(B.mem(B.into(ks, a, b, n, rest), B.At{a, _, m}))
  %y : M.Yes(B.mem(B.into(ks, a, b, n, rest), B.At{a, c, _}))
  f((%Equal.sym(Nat, l, m, y) : M.Yes(B.any(B.Take{b, n, c, _}, ks))
    (%Equal.sym(Game.Rot, c, e, x) : M.Yes(B.any(B.Take{b, n, _, m}, ks))
      h)))

def east_dir(e: Game.Rot, m: Nat, h: M.Yes(B.east(e, m))) -> {Game.East{} == e : Game.Rot}:
  match e m:
    case Game.East{} m:
      {==}
    case Game.North{} m:
      Empty.absurd({Game.East{} == Game.North{} : Game.Rot}, M.clash(h))
    case Game.West{} m:
      Empty.absurd({Game.East{} == Game.West{} : Game.Rot}, M.clash(h))
    case Game.South{} m:
      Empty.absurd({Game.East{} == Game.South{} : Game.Rot}, M.clash(h))

def east_zero(e: Game.Rot, m: Nat, h: M.Yes(B.east(e, m))) -> {0n == m : Nat}:
  match e m:
    case e 0n:
      {==}
    case Game.East{} 1n+k:
      Empty.absurd({0n == 1n+k : Nat}, M.clash(h))
    case Game.North{} 1n+k:
      Empty.absurd({0n == 1n+k : Nat}, M.clash(h))
    case Game.West{} 1n+k:
      Empty.absurd({0n == 1n+k : Nat}, M.clash(h))
    case Game.South{} 1n+k:
      Empty.absurd({0n == 1n+k : Nat}, M.clash(h))

def into_at(+ks: +List<B.K>, +a: Nat, +b: Game.Rot, +n: Nat, +rest: +List<B.Stop>, +e: Game.Rot, +m: Nat, t: Three(b, n, e, m), h: M.Yes(B.any(B.Take{b, n, e, m}, ks))) -> M.Yes(B.mem(B.into(ks, a, b, n, rest), B.At{a, e, m})):
  match t:
    case Inl{+t}:
      into_go(ks, a, b, n, rest, b, 1n+n, e, m, rot_true(b, e, M.left(B.rot(b, e), Nat.is_eq(1n+n, m), t)), nat_true(1n+n, m, M.right(B.rot(b, e), Nat.is_eq(1n+n, m), t)), h,
        g => put_here(B.any(B.Take{b, n, b, 1n+n}, ks), B.At{a, b, 1n+n}, B.put(B.any(B.Take{b, n, b, 0n}, ks), B.At{a, b, 0n}, B.put(B.any(B.Take{b, n, Game.East{}, 0n}, ks), B.At{a, Game.East{}, 0n}, rest)), g))
    case Inr{Inl{+t}}:
      into_go(ks, a, b, n, rest, b, 0n, e, m, rot_true(b, e, M.left(B.rot(b, e), B.zero(m), t)), zero_true(m, M.right(B.rot(b, e), B.zero(m), t)), h,
        g => put_skip(B.any(B.Take{b, n, b, 1n+n}, ks), B.At{a, b, 1n+n}, B.put(B.any(B.Take{b, n, b, 0n}, ks), B.At{a, b, 0n}, B.put(B.any(B.Take{b, n, Game.East{}, 0n}, ks), B.At{a, Game.East{}, 0n}, rest)), B.At{a, b, 0n}, put_here(B.any(B.Take{b, n, b, 0n}, ks), B.At{a, b, 0n}, B.put(B.any(B.Take{b, n, Game.East{}, 0n}, ks), B.At{a, Game.East{}, 0n}, rest), g)))
    case Inr{Inr{+t}}:
      into_go(ks, a, b, n, rest, Game.East{}, 0n, e, m, east_dir(e, m, t), east_zero(e, m, t), h,
        g => put_skip(B.any(B.Take{b, n, b, 1n+n}, ks), B.At{a, b, 1n+n}, B.put(B.any(B.Take{b, n, b, 0n}, ks), B.At{a, b, 0n}, B.put(B.any(B.Take{b, n, Game.East{}, 0n}, ks), B.At{a, Game.East{}, 0n}, rest)), B.At{a, Game.East{}, 0n}, put_skip(B.any(B.Take{b, n, b, 0n}, ks), B.At{a, b, 0n}, B.put(B.any(B.Take{b, n, Game.East{}, 0n}, ks), B.At{a, Game.East{}, 0n}, rest), B.At{a, Game.East{}, 0n},
          put_here(B.any(B.Take{b, n, Game.East{}, 0n}, ks), B.At{a, Game.East{}, 0n}, rest, g))))

def into_if_at(yes: Bool, +ks: +List<B.K>, +a: Nat, +b: Game.Rot, +n: Nat, +rest: +List<B.Stop>, +e: Game.Rot, +m: Nat, y: M.Yes(yes), t: Three(b, n, e, m), h: M.Yes(B.any(B.Take{b, n, e, m}, ks))) -> M.Yes(B.mem(B.into_if(yes, ks, a, b, n, rest), B.At{a, e, m})):
  match yes:
    case True{}:
      into_at(ks, a, b, n, rest, e, m, t, h)
    case False{}:
      Empty.absurd(M.Yes(B.mem(rest, B.At{a, e, m})), M.clash(y))

def into_if_skip(yes: Bool, +ks: +List<B.K>, +a: Nat, +b: Game.Rot, +n: Nat, +rest: +List<B.Stop>, +t: B.Stop, h: M.Yes(B.mem(rest, t))) -> M.Yes(B.mem(B.into_if(yes, ks, a, b, n, rest), t)):
  match yes:
    case True{}:
      into_skip(ks, a, b, n, rest, t, h)
    case False{}:
      h

def rim_fire(-q: Nat, e: {B.Rim{} == B.Fire{q} : B.Side}) -> Empty:
  M.clash((%Equal.sym(B.Side, B.Rim{}, B.Fire{q}, e) : M.Yes(B.some_fire(_))
    {==}))

def feeders_at(f: +List<B.Sides>, +ms: +List<B.Mask>, +a: Nat, +i: B.Item, +q: Nat, k: Nat, x: Game.Rot, +c: Nat, +t: B.Stop, +e: {c == Nat.add(k, a) : Nat}, s: {B.side(f, k, x) == B.Fire{q} : B.Side}, h: @+y:Bool -> @+r:+List<B.Stop> -> M.Yes(y) -> M.Yes(B.mem(B.feeder(y, B.kinds(ms, c), c, i, x, r), t))) -> M.Yes(B.mem(B.feeders(f, ms, a, i, q), t)):
  match f k x:
    case Nil{} k x:
      Empty.absurd(M.Yes(B.mem(Nil{}, t)), rim_fire(q, s))
    case Con{B.Sides{+e1, +n1, +w1, +s1}, +r} 0n Game.East{}:
      %e : M.Yes(B.mem(B.feeders(B.Sides{e1, n1, w1, s1} <> r, ms, _, i, q), t))
      h(B.is_fire(e1, q), B.feeder(B.is_fire(n1, q), B.kinds(ms, c), c, i, Game.North{}, B.feeder(B.is_fire(w1, q), B.kinds(ms, c), c, i, Game.West{}, B.feeder(B.is_fire(s1, q), B.kinds(ms, c), c, i, Game.South{}, B.feeders(r, ms, 1n+c, i, q)))), fire_true(e1, q, s))
    case Con{B.Sides{+e1, +n1, +w1, +s1}, +r} 0n Game.North{}:
      %e : M.Yes(B.mem(B.feeders(B.Sides{e1, n1, w1, s1} <> r, ms, _, i, q), t))
      feeder_skip(B.is_fire(e1, q), B.kinds(ms, c), c, i, Game.East{}, B.feeder(B.is_fire(n1, q), B.kinds(ms, c), c, i, Game.North{}, B.feeder(B.is_fire(w1, q), B.kinds(ms, c), c, i, Game.West{}, B.feeder(B.is_fire(s1, q), B.kinds(ms, c), c, i, Game.South{}, B.feeders(r, ms, 1n+c, i, q)))), t, h(B.is_fire(n1, q), B.feeder(B.is_fire(w1, q), B.kinds(ms, c), c, i, Game.West{}, B.feeder(B.is_fire(s1, q), B.kinds(ms, c), c, i, Game.South{}, B.feeders(r, ms, 1n+c, i, q))), fire_true(n1, q, s)))
    case Con{B.Sides{+e1, +n1, +w1, +s1}, +r} 0n Game.West{}:
      %e : M.Yes(B.mem(B.feeders(B.Sides{e1, n1, w1, s1} <> r, ms, _, i, q), t))
      feeder_skip(B.is_fire(e1, q), B.kinds(ms, c), c, i, Game.East{}, B.feeder(B.is_fire(n1, q), B.kinds(ms, c), c, i, Game.North{}, B.feeder(B.is_fire(w1, q), B.kinds(ms, c), c, i, Game.West{}, B.feeder(B.is_fire(s1, q), B.kinds(ms, c), c, i, Game.South{}, B.feeders(r, ms, 1n+c, i, q)))), t, feeder_skip(B.is_fire(n1, q), B.kinds(ms, c), c, i, Game.North{}, B.feeder(B.is_fire(w1, q), B.kinds(ms, c), c, i, Game.West{}, B.feeder(B.is_fire(s1, q), B.kinds(ms, c), c, i, Game.South{}, B.feeders(r, ms, 1n+c, i, q))), t, h(B.is_fire(w1, q), B.feeder(B.is_fire(s1, q), B.kinds(ms, c), c, i, Game.South{}, B.feeders(r, ms, 1n+c, i, q)), fire_true(w1, q, s))))
    case Con{B.Sides{+e1, +n1, +w1, +s1}, +r} 0n Game.South{}:
      %e : M.Yes(B.mem(B.feeders(B.Sides{e1, n1, w1, s1} <> r, ms, _, i, q), t))
      feeder_skip(B.is_fire(e1, q), B.kinds(ms, c), c, i, Game.East{}, B.feeder(B.is_fire(n1, q), B.kinds(ms, c), c, i, Game.North{}, B.feeder(B.is_fire(w1, q), B.kinds(ms, c), c, i, Game.West{}, B.feeder(B.is_fire(s1, q), B.kinds(ms, c), c, i, Game.South{}, B.feeders(r, ms, 1n+c, i, q)))), t, feeder_skip(B.is_fire(n1, q), B.kinds(ms, c), c, i, Game.North{}, B.feeder(B.is_fire(w1, q), B.kinds(ms, c), c, i, Game.West{}, B.feeder(B.is_fire(s1, q), B.kinds(ms, c), c, i, Game.South{}, B.feeders(r, ms, 1n+c, i, q))), t, feeder_skip(B.is_fire(w1, q), B.kinds(ms, c), c, i, Game.West{}, B.feeder(B.is_fire(s1, q), B.kinds(ms, c), c, i, Game.South{}, B.feeders(r, ms, 1n+c, i, q)), t, h(B.is_fire(s1, q), B.feeders(r, ms, 1n+c, i, q), fire_true(s1, q, s)))))
    case Con{B.Sides{+e1, +n1, +w1, +s1}, +r} 1n++m x:
      feeder_skip(B.is_fire(e1, q), B.kinds(ms, a), a, i, Game.East{}, B.feeder(B.is_fire(n1, q), B.kinds(ms, a), a, i, Game.North{}, B.feeder(B.is_fire(w1, q), B.kinds(ms, a), a, i, Game.West{}, B.feeder(B.is_fire(s1, q), B.kinds(ms, a), a, i, Game.South{}, B.feeders(r, ms, 1n+a, i, q)))), t, feeder_skip(B.is_fire(n1, q), B.kinds(ms, a), a, i, Game.North{}, B.feeder(B.is_fire(w1, q), B.kinds(ms, a), a, i, Game.West{}, B.feeder(B.is_fire(s1, q), B.kinds(ms, a), a, i, Game.South{}, B.feeders(r, ms, 1n+a, i, q))), t, feeder_skip(B.is_fire(w1, q), B.kinds(ms, a), a, i, Game.West{}, B.feeder(B.is_fire(s1, q), B.kinds(ms, a), a, i, Game.South{}, B.feeders(r, ms, 1n+a, i, q)), t, feeder_skip(B.is_fire(s1, q), B.kinds(ms, a), a, i, Game.South{}, B.feeders(r, ms, 1n+a, i, q), t, feeders_at(r, ms, 1n+a, i, q, m, x, c, t, Equal.trans(Nat, c, 1n+Nat.add(m, a), Nat.add(m, 1n+a), e, Equal.sym(Nat, Nat.add(m, 1n+a), 1n+Nat.add(m, a), A.add_succ(m, a))), s, h)))))

def taker_skip(yes: Bool, +ks: +List<B.K>, +a: Nat, +b: Game.Rot, +rest: +List<B.Stop>, +t: B.Stop, h: M.Yes(B.mem(rest, t))) -> M.Yes(B.mem(B.taker(yes, ks, a, b, rest), t)):
  match yes:
    case True{}:
      into_skip(ks, a, b, 0n, B.put(B.any(B.Lets{B.Sil{}}, ks), B.At{a, Game.East{}, 0n}, rest), t, put_skip(B.any(B.Lets{B.Sil{}}, ks), B.At{a, Game.East{}, 0n}, rest, t, h))
    case False{}:
      h

def taker_into(yes: Bool, +ks: +List<B.K>, +a: Nat, +b: Game.Rot, +rest: +List<B.Stop>, +e: Game.Rot, +m: Nat, y: M.Yes(yes), t: Three(b, 0n, e, m), h: M.Yes(B.any(B.Take{b, 0n, e, m}, ks))) -> M.Yes(B.mem(B.taker(yes, ks, a, b, rest), B.At{a, e, m})):
  match yes:
    case True{}:
      into_at(ks, a, b, 0n, B.put(B.any(B.Lets{B.Sil{}}, ks), B.At{a, Game.East{}, 0n}, rest), e, m, t, h)
    case False{}:
      Empty.absurd(M.Yes(B.mem(rest, B.At{a, e, m})), M.clash(y))

def taker_lets(yes: Bool, +ks: +List<B.K>, +a: Nat, +b: Game.Rot, +rest: +List<B.Stop>, y: M.Yes(yes), h: M.Yes(B.any(B.Lets{B.Sil{}}, ks))) -> M.Yes(B.mem(B.taker(yes, ks, a, b, rest), B.At{a, Game.East{}, 0n})):
  match yes:
    case True{}:
      into_skip(ks, a, b, 0n, B.put(B.any(B.Lets{B.Sil{}}, ks), B.At{a, Game.East{}, 0n}, rest), B.At{a, Game.East{}, 0n}, put_here(B.any(B.Lets{B.Sil{}}, ks), B.At{a, Game.East{}, 0n}, rest, h))
    case False{}:
      Empty.absurd(M.Yes(B.mem(rest, B.At{a, Game.East{}, 0n})), M.clash(y))

def takers_at(f: +List<B.Sides>, +ms: +List<B.Mask>, +a: Nat, +q: Nat, k: Nat, x: Game.Rot, +c: Nat, +t: B.Stop, +e: {c == Nat.add(k, a) : Nat}, s: {B.side(f, k, x) == B.Fire{q} : B.Side}, h: @+y:Bool -> @+r:+List<B.Stop> -> M.Yes(y) -> M.Yes(B.mem(B.taker(y, B.kinds(ms, c), c, B.back(x), r), t))) -> M.Yes(B.mem(B.takers(f, ms, a, q), t)):
  match f k x:
    case Nil{} k x:
      Empty.absurd(M.Yes(B.mem(Nil{}, t)), rim_fire(q, s))
    case Con{B.Sides{+e1, +n1, +w1, +s1}, +r} 0n Game.East{}:
      %e : M.Yes(B.mem(B.takers(B.Sides{e1, n1, w1, s1} <> r, ms, _, q), t))
      h(B.is_fire(e1, q), B.taker(B.is_fire(n1, q), B.kinds(ms, c), c, Game.South{}, B.taker(B.is_fire(w1, q), B.kinds(ms, c), c, Game.East{}, B.taker(B.is_fire(s1, q), B.kinds(ms, c), c, Game.North{}, B.takers(r, ms, 1n+c, q)))), fire_true(e1, q, s))
    case Con{B.Sides{+e1, +n1, +w1, +s1}, +r} 0n Game.North{}:
      %e : M.Yes(B.mem(B.takers(B.Sides{e1, n1, w1, s1} <> r, ms, _, q), t))
      taker_skip(B.is_fire(e1, q), B.kinds(ms, c), c, Game.West{}, B.taker(B.is_fire(n1, q), B.kinds(ms, c), c, Game.South{}, B.taker(B.is_fire(w1, q), B.kinds(ms, c), c, Game.East{}, B.taker(B.is_fire(s1, q), B.kinds(ms, c), c, Game.North{}, B.takers(r, ms, 1n+c, q)))), t, h(B.is_fire(n1, q), B.taker(B.is_fire(w1, q), B.kinds(ms, c), c, Game.East{}, B.taker(B.is_fire(s1, q), B.kinds(ms, c), c, Game.North{}, B.takers(r, ms, 1n+c, q))), fire_true(n1, q, s)))
    case Con{B.Sides{+e1, +n1, +w1, +s1}, +r} 0n Game.West{}:
      %e : M.Yes(B.mem(B.takers(B.Sides{e1, n1, w1, s1} <> r, ms, _, q), t))
      taker_skip(B.is_fire(e1, q), B.kinds(ms, c), c, Game.West{}, B.taker(B.is_fire(n1, q), B.kinds(ms, c), c, Game.South{}, B.taker(B.is_fire(w1, q), B.kinds(ms, c), c, Game.East{}, B.taker(B.is_fire(s1, q), B.kinds(ms, c), c, Game.North{}, B.takers(r, ms, 1n+c, q)))), t, taker_skip(B.is_fire(n1, q), B.kinds(ms, c), c, Game.South{}, B.taker(B.is_fire(w1, q), B.kinds(ms, c), c, Game.East{}, B.taker(B.is_fire(s1, q), B.kinds(ms, c), c, Game.North{}, B.takers(r, ms, 1n+c, q))), t, h(B.is_fire(w1, q), B.taker(B.is_fire(s1, q), B.kinds(ms, c), c, Game.North{}, B.takers(r, ms, 1n+c, q)), fire_true(w1, q, s))))
    case Con{B.Sides{+e1, +n1, +w1, +s1}, +r} 0n Game.South{}:
      %e : M.Yes(B.mem(B.takers(B.Sides{e1, n1, w1, s1} <> r, ms, _, q), t))
      taker_skip(B.is_fire(e1, q), B.kinds(ms, c), c, Game.West{}, B.taker(B.is_fire(n1, q), B.kinds(ms, c), c, Game.South{}, B.taker(B.is_fire(w1, q), B.kinds(ms, c), c, Game.East{}, B.taker(B.is_fire(s1, q), B.kinds(ms, c), c, Game.North{}, B.takers(r, ms, 1n+c, q)))), t, taker_skip(B.is_fire(n1, q), B.kinds(ms, c), c, Game.South{}, B.taker(B.is_fire(w1, q), B.kinds(ms, c), c, Game.East{}, B.taker(B.is_fire(s1, q), B.kinds(ms, c), c, Game.North{}, B.takers(r, ms, 1n+c, q))), t, taker_skip(B.is_fire(w1, q), B.kinds(ms, c), c, Game.East{}, B.taker(B.is_fire(s1, q), B.kinds(ms, c), c, Game.North{}, B.takers(r, ms, 1n+c, q)), t, h(B.is_fire(s1, q), B.takers(r, ms, 1n+c, q), fire_true(s1, q, s)))))
    case Con{B.Sides{+e1, +n1, +w1, +s1}, +r} 1n++m x:
      taker_skip(B.is_fire(e1, q), B.kinds(ms, a), a, Game.West{}, B.taker(B.is_fire(n1, q), B.kinds(ms, a), a, Game.South{}, B.taker(B.is_fire(w1, q), B.kinds(ms, a), a, Game.East{}, B.taker(B.is_fire(s1, q), B.kinds(ms, a), a, Game.North{}, B.takers(r, ms, 1n+a, q)))), t, taker_skip(B.is_fire(n1, q), B.kinds(ms, a), a, Game.South{}, B.taker(B.is_fire(w1, q), B.kinds(ms, a), a, Game.East{}, B.taker(B.is_fire(s1, q), B.kinds(ms, a), a, Game.North{}, B.takers(r, ms, 1n+a, q))), t, taker_skip(B.is_fire(w1, q), B.kinds(ms, a), a, Game.East{}, B.taker(B.is_fire(s1, q), B.kinds(ms, a), a, Game.North{}, B.takers(r, ms, 1n+a, q)), t, taker_skip(B.is_fire(s1, q), B.kinds(ms, a), a, Game.North{}, B.takers(r, ms, 1n+a, q), t, takers_at(r, ms, 1n+a, q, m, x, c, t, Equal.trans(Nat, c, 1n+Nat.add(m, a), Nat.add(m, 1n+a), e, Equal.sym(Nat, Nat.add(m, 1n+a), 1n+Nat.add(m, a), A.add_succ(m, a))), s, h)))))

def strew_skip(+yes: Bool, +a: Nat, +rest: +List<B.Stop>, +t: B.Stop, h: M.Yes(B.mem(rest, t))) -> M.Yes(B.mem(B.strew(yes, a, rest), t)):
  put_skip(yes, B.At{a, Game.East{}, 0n}, B.put(yes, B.At{a, Game.North{}, 0n}, B.put(yes, B.At{a, Game.West{}, 0n}, B.put(yes, B.At{a, Game.South{}, 0n}, rest))), t, put_skip(yes, B.At{a, Game.North{}, 0n}, B.put(yes, B.At{a, Game.West{}, 0n}, B.put(yes, B.At{a, Game.South{}, 0n}, rest)), t, put_skip(yes, B.At{a, Game.West{}, 0n}, B.put(yes, B.At{a, Game.South{}, 0n}, rest), t, put_skip(yes, B.At{a, Game.South{}, 0n}, rest, t, h))))

def strew_here(+yes: Bool, +a: Nat, +rest: +List<B.Stop>, e: Game.Rot, +h: M.Yes(yes)) -> M.Yes(B.mem(B.strew(yes, a, rest), B.At{a, e, 0n})):
  match e:
    case Game.East{}:
      put_here(yes, B.At{a, Game.East{}, 0n}, B.put(yes, B.At{a, Game.North{}, 0n}, B.put(yes, B.At{a, Game.West{}, 0n}, B.put(yes, B.At{a, Game.South{}, 0n}, rest))), h)
    case Game.North{}:
      put_skip(yes, B.At{a, Game.East{}, 0n}, B.put(yes, B.At{a, Game.North{}, 0n}, B.put(yes, B.At{a, Game.West{}, 0n}, B.put(yes, B.At{a, Game.South{}, 0n}, rest))), B.At{a, Game.North{}, 0n}, put_here(yes, B.At{a, Game.North{}, 0n}, B.put(yes, B.At{a, Game.West{}, 0n}, B.put(yes, B.At{a, Game.South{}, 0n}, rest)), h))
    case Game.West{}:
      put_skip(yes, B.At{a, Game.East{}, 0n}, B.put(yes, B.At{a, Game.North{}, 0n}, B.put(yes, B.At{a, Game.West{}, 0n}, B.put(yes, B.At{a, Game.South{}, 0n}, rest))), B.At{a, Game.West{}, 0n}, put_skip(yes, B.At{a, Game.North{}, 0n}, B.put(yes, B.At{a, Game.West{}, 0n}, B.put(yes, B.At{a, Game.South{}, 0n}, rest)), B.At{a, Game.West{}, 0n}, put_here(yes, B.At{a, Game.West{}, 0n}, B.put(yes, B.At{a, Game.South{}, 0n}, rest), h)))
    case Game.South{}:
      put_skip(yes, B.At{a, Game.East{}, 0n}, B.put(yes, B.At{a, Game.North{}, 0n}, B.put(yes, B.At{a, Game.West{}, 0n}, B.put(yes, B.At{a, Game.South{}, 0n}, rest))), B.At{a, Game.South{}, 0n}, put_skip(yes, B.At{a, Game.North{}, 0n}, B.put(yes, B.At{a, Game.West{}, 0n}, B.put(yes, B.At{a, Game.South{}, 0n}, rest)), B.At{a, Game.South{}, 0n}, put_skip(yes, B.At{a, Game.West{}, 0n}, B.put(yes, B.At{a, Game.South{}, 0n}, rest), B.At{a, Game.South{}, 0n}, put_here(yes, B.At{a, Game.South{}, 0n}, rest, h))))

def beyond_skip(s: B.Side, +ms: +List<B.Mask>, +j: Nat, +d: Game.Rot, +n: Nat, +b: Game.Rot, +rest: +List<B.Stop>, +t: B.Stop, h: M.Yes(B.mem(rest, t))) -> M.Yes(B.mem(B.beyond(s, ms, j, d, n, b, rest), t)):
  match s:
    case B.Rim{}:
      h
    case B.Fire{+q}:
      put_skip(B.east(d, n) && B.any(B.Packs{}, B.kinds(ms, j)), B.Oven{q}, rest, t, h)
    case B.By{+a}:
      into_if_skip(B.any(B.Give{B.Sil{}, d, n, b}, B.kinds(ms, j)), B.kinds(ms, a), a, b, n, B.strew(B.east(d, n) && B.any(B.Trays{}, B.kinds(ms, j)), a, rest), t, strew_skip(B.east(d, n) && B.any(B.Trays{}, B.kinds(ms, j)), a, rest, t, h))

def beyond_near(+ms: +List<B.Mask>, +j: Nat, +d: Game.Rot, +n: Nat, +b: Game.Rot, +rest: +List<B.Stop>, +a: Nat, +e: Game.Rot, +m: Nat, y: M.Yes(B.any(B.Give{B.Sil{}, d, n, b}, B.kinds(ms, j))), t: Three(b, n, e, m), h: M.Yes(B.any(B.Take{b, n, e, m}, B.kinds(ms, a)))) -> M.Yes(B.mem(B.beyond(B.By{a}, ms, j, d, n, b, rest), B.At{a, e, m})):
  into_if_at(B.any(B.Give{B.Sil{}, d, n, b}, B.kinds(ms, j)), B.kinds(ms, a), a, b, n, B.strew(B.east(d, n) && B.any(B.Trays{}, B.kinds(ms, j)), a, rest), e, m, y, t, h)

def beyond_tray(+ms: +List<B.Mask>, +j: Nat, +d: Game.Rot, +n: Nat, +b: Game.Rot, +rest: +List<B.Stop>, +a: Nat, +e: Game.Rot, x: M.Yes(B.east(d, n)), y: M.Yes(B.any(B.Trays{}, B.kinds(ms, j)))) -> M.Yes(B.mem(B.beyond(B.By{a}, ms, j, d, n, b, rest), B.At{a, e, 0n})):
  into_if_skip(B.any(B.Give{B.Sil{}, d, n, b}, B.kinds(ms, j)), B.kinds(ms, a), a, b, n, B.strew(B.east(d, n) && B.any(B.Trays{}, B.kinds(ms, j)), a, rest), B.At{a, e, 0n}, strew_here(B.east(d, n) && B.any(B.Trays{}, B.kinds(ms, j)), a, rest, e, M.joined(B.east(d, n), B.any(B.Trays{}, B.kinds(ms, j)), x, y)))

def beyond_oven(+ms: +List<B.Mask>, +j: Nat, +d: Game.Rot, +n: Nat, +b: Game.Rot, +rest: +List<B.Stop>, +q: Nat, x: M.Yes(B.east(d, n)), y: M.Yes(B.any(B.Packs{}, B.kinds(ms, j)))) -> M.Yes(B.mem(B.beyond(B.Fire{q}, ms, j, d, n, b, rest), B.Oven{q})):
  put_here(B.east(d, n) && B.any(B.Packs{}, B.kinds(ms, j)), B.Oven{q}, rest, M.joined(B.east(d, n), B.any(B.Packs{}, B.kinds(ms, j)), x, y))

def after_side(+f: +List<B.Sides>, +ms: +List<B.Mask>, +j: Nat, +d: Game.Rot, +n: Nat, x: Game.Rot, +t: B.Stop, h: @+r:+List<B.Stop> -> M.Yes(B.mem(B.beyond(B.side(f, j, x), ms, j, d, n, x, r), t))) -> M.Yes(B.mem(B.after(f, ms, B.At{j, d, n}), t)):
  match x:
    case Game.East{}:
      h(B.beyond(B.side(f, j, Game.North{}), ms, j, d, n, Game.North{}, B.beyond(B.side(f, j, Game.West{}), ms, j, d, n, Game.West{}, B.beyond(B.side(f, j, Game.South{}), ms, j, d, n, Game.South{}, B.linked_if(B.east(d, n), ms, B.kinds(ms, j), Nil{})))))
    case Game.North{}:
      beyond_skip(B.side(f, j, Game.East{}), ms, j, d, n, Game.East{}, B.beyond(B.side(f, j, Game.North{}), ms, j, d, n, Game.North{}, B.beyond(B.side(f, j, Game.West{}), ms, j, d, n, Game.West{}, B.beyond(B.side(f, j, Game.South{}), ms, j, d, n, Game.South{}, B.linked_if(B.east(d, n), ms, B.kinds(ms, j), Nil{})))), t, h(B.beyond(B.side(f, j, Game.West{}), ms, j, d, n, Game.West{}, B.beyond(B.side(f, j, Game.South{}), ms, j, d, n, Game.South{}, B.linked_if(B.east(d, n), ms, B.kinds(ms, j), Nil{})))))
    case Game.West{}:
      beyond_skip(B.side(f, j, Game.East{}), ms, j, d, n, Game.East{}, B.beyond(B.side(f, j, Game.North{}), ms, j, d, n, Game.North{}, B.beyond(B.side(f, j, Game.West{}), ms, j, d, n, Game.West{}, B.beyond(B.side(f, j, Game.South{}), ms, j, d, n, Game.South{}, B.linked_if(B.east(d, n), ms, B.kinds(ms, j), Nil{})))), t, beyond_skip(B.side(f, j, Game.North{}), ms, j, d, n, Game.North{}, B.beyond(B.side(f, j, Game.West{}), ms, j, d, n, Game.West{}, B.beyond(B.side(f, j, Game.South{}), ms, j, d, n, Game.South{}, B.linked_if(B.east(d, n), ms, B.kinds(ms, j), Nil{}))), t, h(B.beyond(B.side(f, j, Game.South{}), ms, j, d, n, Game.South{}, B.linked_if(B.east(d, n), ms, B.kinds(ms, j), Nil{})))))
    case Game.South{}:
      beyond_skip(B.side(f, j, Game.East{}), ms, j, d, n, Game.East{}, B.beyond(B.side(f, j, Game.North{}), ms, j, d, n, Game.North{}, B.beyond(B.side(f, j, Game.West{}), ms, j, d, n, Game.West{}, B.beyond(B.side(f, j, Game.South{}), ms, j, d, n, Game.South{}, B.linked_if(B.east(d, n), ms, B.kinds(ms, j), Nil{})))), t, beyond_skip(B.side(f, j, Game.North{}), ms, j, d, n, Game.North{}, B.beyond(B.side(f, j, Game.West{}), ms, j, d, n, Game.West{}, B.beyond(B.side(f, j, Game.South{}), ms, j, d, n, Game.South{}, B.linked_if(B.east(d, n), ms, B.kinds(ms, j), Nil{}))), t, beyond_skip(B.side(f, j, Game.West{}), ms, j, d, n, Game.West{}, B.beyond(B.side(f, j, Game.South{}), ms, j, d, n, Game.South{}, B.linked_if(B.east(d, n), ms, B.kinds(ms, j), Nil{})), t, h(B.linked_if(B.east(d, n), ms, B.kinds(ms, j), Nil{})))))

def after_link(+f: +List<B.Sides>, +ms: +List<B.Mask>, +j: Nat, +d: Game.Rot, +n: Nat, +t: B.Stop, h: M.Yes(B.mem(B.linked_if(B.east(d, n), ms, B.kinds(ms, j), Nil{}), t))) -> M.Yes(B.mem(B.after(f, ms, B.At{j, d, n}), t)):
  beyond_skip(B.side(f, j, Game.East{}), ms, j, d, n, Game.East{}, B.beyond(B.side(f, j, Game.North{}), ms, j, d, n, Game.North{}, B.beyond(B.side(f, j, Game.West{}), ms, j, d, n, Game.West{}, B.beyond(B.side(f, j, Game.South{}), ms, j, d, n, Game.South{}, B.linked_if(B.east(d, n), ms, B.kinds(ms, j), Nil{})))), t, beyond_skip(B.side(f, j, Game.North{}), ms, j, d, n, Game.North{}, B.beyond(B.side(f, j, Game.West{}), ms, j, d, n, Game.West{}, B.beyond(B.side(f, j, Game.South{}), ms, j, d, n, Game.South{}, B.linked_if(B.east(d, n), ms, B.kinds(ms, j), Nil{}))), t, beyond_skip(B.side(f, j, Game.West{}), ms, j, d, n, Game.West{}, B.beyond(B.side(f, j, Game.South{}), ms, j, d, n, Game.South{}, B.linked_if(B.east(d, n), ms, B.kinds(ms, j), Nil{})), t, beyond_skip(B.side(f, j, Game.South{}), ms, j, d, n, Game.South{}, B.linked_if(B.east(d, n), ms, B.kinds(ms, j), Nil{}), t, h))))

# ---- Walks through a view ----

# An item goes from the stop (j, d, n) over side back(y) to the stop (k, e, m), which has it from side y.
def Near(+f: +List<B.Sides>, +vs: +List<View>, +i: B.Item, +j: Nat, +d: Game.Rot, +n: Nat, +k: Nat, +e: Game.Rot, +m: Nat) -> Type:
  &y:Game.Rot -> ({B.side(f, k, y) == B.By{j} : B.Side} & ({B.side(f, j, B.back(y)) == B.By{k} : B.Side} & (M.Yes(tile(vs, j, B.Give{i, d, n, B.back(y)})) & M.Yes(tile(vs, k, B.Take{B.back(y), n, e, m})))))

# A plastanium conveyor gives its stack to a block at its side.
def Slide(+f: +List<B.Sides>, +vs: +List<View>, +j: Nat, +d: Game.Rot, +n: Nat, +k: Nat, +e: Game.Rot, +m: Nat) -> Type:
  &y:Game.Rot -> ({B.side(f, k, y) == B.By{j} : B.Side} & ({B.side(f, j, B.back(y)) == B.By{k} : B.Side} & (M.Yes(B.east(d, n)) & (M.Yes(B.zero(m)) & M.Yes(tile(vs, j, B.Trays{}))))))

def Jump(+vs: +List<View>, +j: Nat, +d: Game.Rot, +n: Nat, +k: Nat, +e: Game.Rot, +m: Nat) -> Type:
  M.Yes(B.east(d, n)) & (M.Yes(B.east(e, m)) & (M.Yes(tile(vs, j, B.To{k})) & M.Yes(tile(vs, k, B.Spans{}))))

def Hop(+f: +List<B.Sides>, +vs: +List<View>, +i: B.Item, +j: Nat, +d: Game.Rot, +n: Nat, +k: Nat, +e: Game.Rot, +m: Nat) -> Type:
  Near(f, vs, i, j, d, n, k, e, m) | (Slide(f, vs, j, d, n, k, e, m) | Jump(vs, j, d, n, k, e, m))

# Into smelter q.
def Drop(+f: +List<B.Sides>, +vs: +List<View>, +i: B.Item, +j: Nat, +d: Game.Rot, +n: Nat, +q: Nat) -> Type:
  &x:Game.Rot -> ({B.side(f, j, x) == B.Fire{q} : B.Side} & M.Yes(tile(vs, j, B.Give{i, d, n, x})))

# An unloader draws it out of smelter q.
def Drawn(+f: +List<B.Sides>, +vs: +List<View>, +i: B.Item, +q: Nat, +j: Nat, +d: Game.Rot, +n: Nat) -> Type:
  &x:Game.Rot -> ({B.side(f, j, x) == B.Fire{q} : B.Side} & (M.Yes(B.east(d, n)) & M.Yes(tile(vs, j, B.Lets{i}))))

# Smelter q hands its silicon to a tile.
def Taken(+f: +List<B.Sides>, +vs: +List<View>, +q: Nat, +j: Nat, +d: Game.Rot, +n: Nat) -> Type:
  &x:Game.Rot -> ({B.side(f, j, x) == B.Fire{q} : B.Side} & M.Yes(tile(vs, j, B.Take{B.back(x), 0n, d, n})))

# A plastanium conveyor that does not load gives its stack to smelter q.
def Push(+f: +List<B.Sides>, +vs: +List<View>, +j: Nat, +d: Game.Rot, +n: Nat, +q: Nat) -> Type:
  &x:Game.Rot -> ({B.side(f, j, x) == B.Fire{q} : B.Side} & (M.Yes(B.east(d, n)) & M.Yes(tile(vs, j, B.Packs{}))))

# Coal or sand comes to `to` from `from`.
def Came(+f: +List<B.Sides>, +vs: +List<View>, +i: B.Item, to: B.Stop, from: B.Stop) -> Type:
  match to from:
    case B.At{+k, +e, +m} B.At{+j, +d, +n}:
      Hop(f, vs, i, j, d, n, k, e, m)
    case B.At{+k, +e, +m} B.Oven{+q}:
      Drawn(f, vs, i, q, k, e, m)
    case B.Oven{+q} B.At{+j, +d, +n}:
      Drop(f, vs, i, j, d, n, q)
    case B.Oven{p} B.Oven{q}:
      Empty

# Silicon goes from `from` to `to`.
def Goes(+f: +List<B.Sides>, +vs: +List<View>, from: B.Stop, to: B.Stop) -> Type:
  match from to:
    case B.At{+j, +d, +n} B.At{+k, +e, +m}:
      Hop(f, vs, B.Sil{}, j, d, n, k, e, m)
    case B.Oven{+q} B.At{+k, +e, +m}:
      Drawn(f, vs, B.Sil{}, q, k, e, m) | Taken(f, vs, q, k, e, m)
    case B.At{+j, +d, +n} B.Oven{+q}:
      Push(f, vs, j, d, n, q)
    case B.Oven{p} B.Oven{q}:
      Empty

def Next(i: B.Item, +f: +List<B.Sides>, +vs: +List<View>, +a: B.Stop, +b: B.Stop) -> Type:
  match i:
    case B.Coal{}:
      Came(f, vs, B.Coal{}, a, b)
    case B.Sand{}:
      Came(f, vs, B.Sand{}, a, b)
    case B.Sil{}:
      Goes(f, vs, a, b)

# An inlet hands the item to this stop.
def Lets_in(+f: +List<B.Sides>, +vs: +List<View>, +i: B.Item, a: B.Stop) -> Type:
  match a:
    case B.At{+j, +d, +n}:
      &x:Game.Rot -> ({B.side(f, j, x) == B.Rim{} : B.Side} & (M.Yes(rim(vs, j, x, B.Of{i})) & M.Yes(tile(vs, j, B.Enter{B.back(x), d, n}))))
    case B.Oven{q}:
      Empty

def Lets_out(+f: +List<B.Sides>, +vs: +List<View>, a: B.Stop) -> Type:
  match a:
    case B.At{+j, +d, +n}:
      &x:Game.Rot -> ({B.side(f, j, x) == B.Rim{} : B.Side} & (M.Yes(rim(vs, j, x, B.Outs{})) & M.Yes(tile(vs, j, B.Give{B.Sil{}, d, n, x}))))
    case B.Oven{q}:
      Empty

def Ends(i: B.Item, +f: +List<B.Sides>, +vs: +List<View>, +a: B.Stop) -> Type:
  match i:
    case B.Coal{}:
      Lets_in(f, vs, B.Coal{}, a)
    case B.Sand{}:
      Lets_in(f, vs, B.Sand{}, a)
    case B.Sil{}:
      Lets_out(f, vs, a)

# The stops xs after a, as Chain.trailed reads them: coal and sand backwards, silicon forwards.
def Walk(xs: +List<B.Stop>, +a: B.Stop, +i: B.Item, +f: +List<B.Sides>, +vs: +List<View>) -> Type:
  match xs:
    case Nil{}:
      Ends(i, f, vs, a)
    case Con{+b, r}:
      Next(i, f, vs, a, b) & Walk(r, b, i, f, vs)

# ---- The lists of next stops miss none ----

def zero_of(m: Nat, h: M.Yes(B.zero(m))) -> {0n == m : Nat}:
  match m:
    case 0n:
      {==}
    case 1n+k:
      Empty.absurd({0n == 1n+k : Nat}, M.clash(h))

def came_hop(+f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +i: B.Item, +j: Nat, +d: Game.Rot, +n: Nat, +k: Nat, +e: Game.Rot, +m: Nat, h: Hop(f, vs, i, j, d, n, k, e, m)) -> M.Yes(B.mem(B.before(f, ms, i, B.At{k, e, m}), B.At{j, d, n})):
  match h:
    case Inl{(+y, (+s, (r, (+g, t))))}:
      before_side(f, ms, i, k, e, m, y, B.At{j, d, n}, rest => (%Equal.sym(B.Side, B.side(f, k, y), B.By{j}, s) : M.Yes(B.mem(B.behind(_, ms, i, k, e, m, B.back(y), rest), B.At{j, d, n}))
        behind_near(ms, i, k, e, m, B.back(y), rest, j, d, n, tile_low(vs, j, i, d, n, B.back(y), g), any_at(vs, ms, k, B.Take{B.back(y), n, e, m}, fit, t), any_at(vs, ms, j, B.Give{i, d, n, B.back(y)}, fit, g))))
    case Inr{Inl{(+y, (+s, (r, (+u, (+v, t)))))}}:
      %east_dir(d, n, u) : M.Yes(B.mem(B.before(f, ms, i, B.At{k, e, m}), B.At{j, _, n}))
      %east_zero(d, n, u) : M.Yes(B.mem(B.before(f, ms, i, B.At{k, e, m}), B.At{j, Game.East{}, _}))
      before_side(f, ms, i, k, e, m, y, B.At{j, Game.East{}, 0n}, rest => (%Equal.sym(B.Side, B.side(f, k, y), B.By{j}, s) : M.Yes(B.mem(B.behind(_, ms, i, k, e, m, B.back(y), rest), B.At{j, Game.East{}, 0n}))
        behind_tray(ms, i, k, e, m, B.back(y), rest, j, v, any_at(vs, ms, j, B.Trays{}, fit, t))))
    case Inr{Inr{(+u, (+v, (+t, p)))}}:
      %east_dir(d, n, u) : M.Yes(B.mem(B.before(f, ms, i, B.At{k, e, m}), B.At{j, _, n}))
      %east_zero(d, n, u) : M.Yes(B.mem(B.before(f, ms, i, B.At{k, e, m}), B.At{j, Game.East{}, _}))
      before_link(f, ms, i, k, e, m, B.At{j, Game.East{}, 0n}, linkers_if_at(B.east(e, m) && B.any(B.Spans{}, B.kinds(ms, k)), ms, k, Nil{}, j,
        M.joined(B.east(e, m), B.any(B.Spans{}, B.kinds(ms, k)), v, any_at(vs, ms, k, B.Spans{}, fit, p)), any_at(vs, ms, j, B.To{k}, fit, t)))

def goes_hop(+f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +j: Nat, +d: Game.Rot, +n: Nat, +k: Nat, +e: Game.Rot, +m: Nat, h: Hop(f, vs, B.Sil{}, j, d, n, k, e, m)) -> M.Yes(B.mem(B.after(f, ms, B.At{j, d, n}), B.At{k, e, m})):
  match h:
    case Inl{(+y, (s, (+r, (+g, t))))}:
      +t = {t : M.Yes(tile(vs, k, B.Take{B.back(y), n, e, m}))}
      after_side(f, ms, j, d, n, B.back(y), B.At{k, e, m}, rest => (%Equal.sym(B.Side, B.side(f, j, B.back(y)), B.By{k}, r) : M.Yes(B.mem(B.beyond(_, ms, j, d, n, B.back(y), rest), B.At{k, e, m}))
        beyond_near(ms, j, d, n, B.back(y), rest, k, e, m, any_at(vs, ms, j, B.Give{B.Sil{}, d, n, B.back(y)}, fit, g), tile_three(vs, k, B.back(y), n, e, m, t), any_at(vs, ms, k, B.Take{B.back(y), n, e, m}, fit, t))))
    case Inr{Inl{(+y, (s, (+r, (+u, (+v, t)))))}}:
      %zero_of(m, v) : M.Yes(B.mem(B.after(f, ms, B.At{j, d, n}), B.At{k, e, _}))
      after_side(f, ms, j, d, n, B.back(y), B.At{k, e, 0n}, rest => (%Equal.sym(B.Side, B.side(f, j, B.back(y)), B.By{k}, r) : M.Yes(B.mem(B.beyond(_, ms, j, d, n, B.back(y), rest), B.At{k, e, 0n}))
        beyond_tray(ms, j, d, n, B.back(y), rest, k, e, u, any_at(vs, ms, j, B.Trays{}, fit, t))))
    case Inr{Inr{(+u, (+v, (+t, p)))}}:
      %east_dir(e, m, v) : M.Yes(B.mem(B.after(f, ms, B.At{j, d, n}), B.At{k, _, m}))
      %east_zero(e, m, v) : M.Yes(B.mem(B.after(f, ms, B.At{j, d, n}), B.At{k, Game.East{}, _}))
      after_link(f, ms, j, d, n, B.At{k, Game.East{}, 0n}, linked_if_at(B.east(d, n), ms, B.kinds(ms, j), Nil{}, k, B.Spans{}, u, any_at(vs, ms, k, B.Spans{}, fit, p), any_at(vs, ms, j, B.To{k}, fit, t)))

def base(+k: Nat) -> {k == Nat.add(k, 0n) : Nat}:
  Equal.sym(Nat, Nat.add(k, 0n), k, A.add_zero(k))

def came(+f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +i: B.Item, a: B.Stop, b: B.Stop, h: Came(f, vs, i, a, b)) -> M.Yes(B.mem(B.before(f, ms, i, a), b)):
  match a b:
    case B.At{+k, +e, +m} B.At{+j, +d, +n}:
      came_hop(f, ms, vs, fit, i, j, d, n, k, e, m, h)
    case B.At{+k, +e, +m} B.Oven{+q}:
      (+x, (+s, (+u, t))) = h
      before_side(f, ms, i, k, e, m, x, B.Oven{q}, rest => (%Equal.sym(B.Side, B.side(f, k, x), B.Fire{q}, s) : M.Yes(B.mem(B.behind(_, ms, i, k, e, m, B.back(x), rest), B.Oven{q}))
        behind_oven(ms, i, k, e, m, B.back(x), rest, q, u, any_at(vs, ms, k, B.Lets{i}, fit, t))))
    case B.Oven{+q} B.At{+j, +d, +n}:
      (+x, (+s, g)) = h
      +g = {g : M.Yes(tile(vs, j, B.Give{i, d, n, x}))}
      feeders_at(f, ms, 0n, i, q, j, x, j, B.At{j, d, n}, base(j), s, y => rest => p => feeder_at(y, B.kinds(ms, j), j, i, x, rest, d, n, tile_low(vs, j, i, d, n, x, g), p, any_at(vs, ms, j, B.Give{i, d, n, x}, fit, g)))
    case B.Oven{+p} B.Oven{+q}:
      Empty.absurd(M.Yes(B.mem(B.before(f, ms, i, B.Oven{p}), B.Oven{q})), h)

def goes_out(+f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +q: Nat, +k: Nat, +e: Game.Rot, +m: Nat, h: Drawn(f, vs, B.Sil{}, q, k, e, m) | Taken(f, vs, q, k, e, m)) -> M.Yes(B.mem(B.after(f, ms, B.Oven{q}), B.At{k, e, m})):
  match h:
    case Inl{(+x, (+s, (+u, t)))}:
      %east_dir(e, m, u) : M.Yes(B.mem(B.after(f, ms, B.Oven{q}), B.At{k, _, m}))
      %east_zero(e, m, u) : M.Yes(B.mem(B.after(f, ms, B.Oven{q}), B.At{k, Game.East{}, _}))
      takers_at(f, ms, 0n, q, k, x, k, B.At{k, Game.East{}, 0n}, base(k), s, y => rest => p => taker_lets(y, B.kinds(ms, k), k, B.back(x), rest, p, any_at(vs, ms, k, B.Lets{B.Sil{}}, fit, t)))
    case Inr{(+x, (+s, t))}:
      +t = {t : M.Yes(tile(vs, k, B.Take{B.back(x), 0n, e, m}))}
      takers_at(f, ms, 0n, q, k, x, k, B.At{k, e, m}, base(k), s, y => rest => p => taker_into(y, B.kinds(ms, k), k, B.back(x), rest, e, m, p, tile_three(vs, k, B.back(x), 0n, e, m, t), any_at(vs, ms, k, B.Take{B.back(x), 0n, e, m}, fit, t)))

def goes(+f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), a: B.Stop, b: B.Stop, h: Goes(f, vs, a, b)) -> M.Yes(B.mem(B.after(f, ms, a), b)):
  match a b:
    case B.At{+j, +d, +n} B.At{+k, +e, +m}:
      goes_hop(f, ms, vs, fit, j, d, n, k, e, m, h)
    case B.Oven{+q} B.At{+k, +e, +m}:
      goes_out(f, ms, vs, fit, q, k, e, m, h)
    case B.At{+j, +d, +n} B.Oven{+q}:
      (+x, (+e, (+u, t))) = h
      after_side(f, ms, j, d, n, x, B.Oven{q}, rest => (%Equal.sym(B.Side, B.side(f, j, x), B.Fire{q}, e) : M.Yes(B.mem(B.beyond(_, ms, j, d, n, x, rest), B.Oven{q}))
        beyond_oven(ms, j, d, n, x, rest, q, u, any_at(vs, ms, j, B.Packs{}, fit, t))))
    case B.Oven{+p} B.Oven{+q}:
      Empty.absurd(M.Yes(B.mem(B.after(f, ms, B.Oven{p}), B.Oven{q})), h)

# ---- The ends of walks ----

def inlet_at(s: B.Side, +ms: +List<B.Mask>, +i: B.Item, +j: Nat, +d: Game.Rot, +n: Nat, +x: Game.Rot, e: {s == B.Rim{} : B.Side}, a: M.Yes(B.any_port(B.Of{i}, B.ports(ms, j, x))), b: M.Yes(B.any(B.Enter{B.back(x), d, n}, B.kinds(ms, j)))) -> M.Yes(B.inlet(s, ms, i, j, d, n, x)):
  %Equal.sym(B.Side, s, B.Rim{}, e) : M.Yes(B.inlet(_, ms, i, j, d, n, x))
  M.joined(B.any_port(B.Of{i}, B.ports(ms, j, x)), B.any(B.Enter{B.back(x), d, n}, B.kinds(ms, j)), a, b)

def outlet_at(s: B.Side, +ms: +List<B.Mask>, +j: Nat, +d: Game.Rot, +n: Nat, +x: Game.Rot, e: {s == B.Rim{} : B.Side}, a: M.Yes(B.any_port(B.Outs{}, B.ports(ms, j, x))), b: M.Yes(B.any(B.Give{B.Sil{}, d, n, x}, B.kinds(ms, j)))) -> M.Yes(B.outlet(s, ms, j, d, n, x)):
  %Equal.sym(B.Side, s, B.Rim{}, e) : M.Yes(B.outlet(_, ms, j, d, n, x))
  M.joined(B.any_port(B.Outs{}, B.ports(ms, j, x)), B.any(B.Give{B.Sil{}, d, n, x}, B.kinds(ms, j)), a, b)

def enters_side(+f: +List<B.Sides>, +ms: +List<B.Mask>, +i: B.Item, +j: Nat, +d: Game.Rot, +n: Nat, x: Game.Rot, h: M.Yes(B.inlet(B.side(f, j, x), ms, i, j, d, n, x))) -> M.Yes(B.inlet(B.side(f, j, Game.East{}), ms, i, j, d, n, Game.East{}) || (B.inlet(B.side(f, j, Game.North{}), ms, i, j, d, n, Game.North{}) || (B.inlet(B.side(f, j, Game.West{}), ms, i, j, d, n, Game.West{}) || B.inlet(B.side(f, j, Game.South{}), ms, i, j, d, n, Game.South{})))):
  match x:
    case Game.East{}:
      or_l(B.inlet(B.side(f, j, Game.East{}), ms, i, j, d, n, Game.East{}), B.inlet(B.side(f, j, Game.North{}), ms, i, j, d, n, Game.North{}) || (B.inlet(B.side(f, j, Game.West{}), ms, i, j, d, n, Game.West{}) || B.inlet(B.side(f, j, Game.South{}), ms, i, j, d, n, Game.South{})), h)
    case Game.North{}:
      or_r(B.inlet(B.side(f, j, Game.East{}), ms, i, j, d, n, Game.East{}), B.inlet(B.side(f, j, Game.North{}), ms, i, j, d, n, Game.North{}) || (B.inlet(B.side(f, j, Game.West{}), ms, i, j, d, n, Game.West{}) || B.inlet(B.side(f, j, Game.South{}), ms, i, j, d, n, Game.South{})), or_l(B.inlet(B.side(f, j, Game.North{}), ms, i, j, d, n, Game.North{}), B.inlet(B.side(f, j, Game.West{}), ms, i, j, d, n, Game.West{}) || B.inlet(B.side(f, j, Game.South{}), ms, i, j, d, n, Game.South{}), h))
    case Game.West{}:
      or_r(B.inlet(B.side(f, j, Game.East{}), ms, i, j, d, n, Game.East{}), B.inlet(B.side(f, j, Game.North{}), ms, i, j, d, n, Game.North{}) || (B.inlet(B.side(f, j, Game.West{}), ms, i, j, d, n, Game.West{}) || B.inlet(B.side(f, j, Game.South{}), ms, i, j, d, n, Game.South{})), or_r(B.inlet(B.side(f, j, Game.North{}), ms, i, j, d, n, Game.North{}), B.inlet(B.side(f, j, Game.West{}), ms, i, j, d, n, Game.West{}) || B.inlet(B.side(f, j, Game.South{}), ms, i, j, d, n, Game.South{}), or_l(B.inlet(B.side(f, j, Game.West{}), ms, i, j, d, n, Game.West{}), B.inlet(B.side(f, j, Game.South{}), ms, i, j, d, n, Game.South{}), h)))
    case Game.South{}:
      or_r(B.inlet(B.side(f, j, Game.East{}), ms, i, j, d, n, Game.East{}), B.inlet(B.side(f, j, Game.North{}), ms, i, j, d, n, Game.North{}) || (B.inlet(B.side(f, j, Game.West{}), ms, i, j, d, n, Game.West{}) || B.inlet(B.side(f, j, Game.South{}), ms, i, j, d, n, Game.South{})), or_r(B.inlet(B.side(f, j, Game.North{}), ms, i, j, d, n, Game.North{}), B.inlet(B.side(f, j, Game.West{}), ms, i, j, d, n, Game.West{}) || B.inlet(B.side(f, j, Game.South{}), ms, i, j, d, n, Game.South{}), or_r(B.inlet(B.side(f, j, Game.West{}), ms, i, j, d, n, Game.West{}), B.inlet(B.side(f, j, Game.South{}), ms, i, j, d, n, Game.South{}), h)))

def leaves_side(+f: +List<B.Sides>, +ms: +List<B.Mask>, +j: Nat, +d: Game.Rot, +n: Nat, x: Game.Rot, h: M.Yes(B.outlet(B.side(f, j, x), ms, j, d, n, x))) -> M.Yes(B.outlet(B.side(f, j, Game.East{}), ms, j, d, n, Game.East{}) || (B.outlet(B.side(f, j, Game.North{}), ms, j, d, n, Game.North{}) || (B.outlet(B.side(f, j, Game.West{}), ms, j, d, n, Game.West{}) || B.outlet(B.side(f, j, Game.South{}), ms, j, d, n, Game.South{})))):
  match x:
    case Game.East{}:
      or_l(B.outlet(B.side(f, j, Game.East{}), ms, j, d, n, Game.East{}), B.outlet(B.side(f, j, Game.North{}), ms, j, d, n, Game.North{}) || (B.outlet(B.side(f, j, Game.West{}), ms, j, d, n, Game.West{}) || B.outlet(B.side(f, j, Game.South{}), ms, j, d, n, Game.South{})), h)
    case Game.North{}:
      or_r(B.outlet(B.side(f, j, Game.East{}), ms, j, d, n, Game.East{}), B.outlet(B.side(f, j, Game.North{}), ms, j, d, n, Game.North{}) || (B.outlet(B.side(f, j, Game.West{}), ms, j, d, n, Game.West{}) || B.outlet(B.side(f, j, Game.South{}), ms, j, d, n, Game.South{})), or_l(B.outlet(B.side(f, j, Game.North{}), ms, j, d, n, Game.North{}), B.outlet(B.side(f, j, Game.West{}), ms, j, d, n, Game.West{}) || B.outlet(B.side(f, j, Game.South{}), ms, j, d, n, Game.South{}), h))
    case Game.West{}:
      or_r(B.outlet(B.side(f, j, Game.East{}), ms, j, d, n, Game.East{}), B.outlet(B.side(f, j, Game.North{}), ms, j, d, n, Game.North{}) || (B.outlet(B.side(f, j, Game.West{}), ms, j, d, n, Game.West{}) || B.outlet(B.side(f, j, Game.South{}), ms, j, d, n, Game.South{})), or_r(B.outlet(B.side(f, j, Game.North{}), ms, j, d, n, Game.North{}), B.outlet(B.side(f, j, Game.West{}), ms, j, d, n, Game.West{}) || B.outlet(B.side(f, j, Game.South{}), ms, j, d, n, Game.South{}), or_l(B.outlet(B.side(f, j, Game.West{}), ms, j, d, n, Game.West{}), B.outlet(B.side(f, j, Game.South{}), ms, j, d, n, Game.South{}), h)))
    case Game.South{}:
      or_r(B.outlet(B.side(f, j, Game.East{}), ms, j, d, n, Game.East{}), B.outlet(B.side(f, j, Game.North{}), ms, j, d, n, Game.North{}) || (B.outlet(B.side(f, j, Game.West{}), ms, j, d, n, Game.West{}) || B.outlet(B.side(f, j, Game.South{}), ms, j, d, n, Game.South{})), or_r(B.outlet(B.side(f, j, Game.North{}), ms, j, d, n, Game.North{}), B.outlet(B.side(f, j, Game.West{}), ms, j, d, n, Game.West{}) || B.outlet(B.side(f, j, Game.South{}), ms, j, d, n, Game.South{}), or_r(B.outlet(B.side(f, j, Game.West{}), ms, j, d, n, Game.West{}), B.outlet(B.side(f, j, Game.South{}), ms, j, d, n, Game.South{}), h)))

def lets_in(+f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +i: B.Item, a: B.Stop, h: Lets_in(f, vs, i, a)) -> M.Yes(B.enters(f, ms, i, a)):
  match a:
    case B.At{+j, +d, +n}:
      (+x, (s, (p, t))) = h
      enters_side(f, ms, i, j, d, n, x, inlet_at(B.side(f, j, x), ms, i, j, d, n, x, s, any_port_at(vs, ms, j, x, B.Of{i}, fit, p), any_at(vs, ms, j, B.Enter{B.back(x), d, n}, fit, t)))
    case B.Oven{q}:
      Empty.absurd(M.Yes(B.enters(f, ms, i, B.Oven{q})), h)

def lets_out(+f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), a: B.Stop, h: Lets_out(f, vs, a)) -> M.Yes(B.leaves(f, ms, a)):
  match a:
    case B.At{+j, +d, +n}:
      (+x, (s, (p, t))) = h
      leaves_side(f, ms, j, d, n, x, outlet_at(B.side(f, j, x), ms, j, d, n, x, s, any_port_at(vs, ms, j, x, B.Outs{}, fit, p), any_at(vs, ms, j, B.Give{B.Sil{}, d, n, x}, fit, t)))
    case B.Oven{q}:
      Empty.absurd(M.Yes(B.leaves(f, ms, B.Oven{q})), h)

def ends_at(i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +a: B.Stop, h: Ends(i, f, vs, a)) -> M.Yes(B.ends(i, f, ms, a)):
  match i:
    case B.Coal{}:
      lets_in(f, ms, vs, fit, B.Coal{}, a, h)
    case B.Sand{}:
      lets_in(f, ms, vs, fit, B.Sand{}, a, h)
    case B.Sil{}:
      lets_out(f, ms, vs, fit, a, h)

def next_at(i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +a: B.Stop, +b: B.Stop, h: Next(i, f, vs, a, b)) -> M.Yes(B.mem(B.nexts(i, f, ms, a), b)):
  match i:
    case B.Coal{}:
      came(f, ms, vs, fit, B.Coal{}, a, b, h)
    case B.Sand{}:
      came(f, ms, vs, fit, B.Sand{}, a, b, h)
    case B.Sil{}:
      goes(f, ms, vs, fit, a, b, h)

# ---- The search is closed ----

def todo_of(w: B.Front) -> +List<B.Stop>:
  match w:
    case B.Front{todo, seen}:
      todo

# What the search has seen when it stops.
def final(fuel: Nat, w: B.Front, +i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>) -> +List<B.Stop>:
  match fuel w:
    case 0n B.Front{todo, seen}:
      seen
    case 1n+n B.Front{Nil{}, seen}:
      seen
    case 1n+n B.Front{Con{+t, r}, seen}:
      final(n, B.push(B.nexts(i, f, ms, t), B.Front{r, seen}), i, f, ms)

def Done(+i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>, +seen: +List<B.Stop>, +s: B.Stop) -> Type:
  M.Yes(Bool.not(B.ends(i, f, ms, s))) & (@+t:B.Stop -> M.Yes(B.mem(B.nexts(i, f, ms, s), t)) -> M.Yes(B.mem(seen, t)))

def if_seen(old: Bool, +x: B.Stop, w: B.Front, +s: B.Stop, h: M.Yes(B.mem(B.seen_of(w), s))) -> M.Yes(B.mem(B.seen_of(B.push_if(old, x, w)), s)):
  match old w:
    case True{} B.Front{todo, seen}:
      h
    case False{} B.Front{todo, seen}:
      or_r(B.same(x, s), B.mem(seen, s), h)

def if_todo(old: Bool, +x: B.Stop, w: B.Front, +s: B.Stop, h: M.Yes(B.mem(todo_of(w), s))) -> M.Yes(B.mem(todo_of(B.push_if(old, x, w)), s)):
  match old w:
    case True{} B.Front{todo, seen}:
      h
    case False{} B.Front{todo, seen}:
      or_r(B.same(x, s), B.mem(todo, s), h)

def push_seen(xs: +List<B.Stop>, +w: B.Front, +s: B.Stop, h: M.Yes(B.mem(B.seen_of(w), s))) -> M.Yes(B.mem(B.seen_of(B.push(xs, w)), s)):
  match xs:
    case Nil{}:
      h
    case Con{+x, r}:
      push_seen(r, B.push_if(B.mem(B.seen_of(w), x), x, w), s, if_seen(B.mem(B.seen_of(w), x), x, w, s, h))

def push_todo(xs: +List<B.Stop>, +w: B.Front, +s: B.Stop, h: M.Yes(B.mem(todo_of(w), s))) -> M.Yes(B.mem(todo_of(B.push(xs, w)), s)):
  match xs:
    case Nil{}:
      h
    case Con{+x, r}:
      push_todo(r, B.push_if(B.mem(B.seen_of(w), x), x, w), s, if_todo(B.mem(B.seen_of(w), x), x, w, s, h))

def if_new(old: Bool, +x: B.Stop, w: B.Front, h: {B.mem(B.seen_of(w), x) == old : Bool}) -> M.Yes(B.mem(B.seen_of(B.push_if(old, x, w)), x)):
  match old w:
    case True{} B.Front{todo, seen}:
      h
    case False{} B.Front{todo, seen}:
      or_l(B.same(x, x), B.mem(seen, x), stop_same(x))

def push_new(xs: +List<B.Stop>, +w: B.Front, +s: B.Stop, h: M.Yes(B.mem(xs, s))) -> M.Yes(B.mem(B.seen_of(B.push(xs, w)), s)):
  match xs:
    case Nil{}:
      Empty.absurd(M.Yes(B.mem(B.seen_of(w), s)), M.clash(h))
    case Con{+x, +r}:
      or_do(B.same(x, s), B.mem(r, s), M.Yes(B.mem(B.seen_of(B.push(r, B.push_if(B.mem(B.seen_of(w), x), x, w))), s)), h,
        e => (%stop_true(x, s, e) : M.Yes(B.mem(B.seen_of(B.push(r, B.push_if(B.mem(B.seen_of(w), x), x, w))), _))
          push_seen(r, B.push_if(B.mem(B.seen_of(w), x), x, w), x, if_new(B.mem(B.seen_of(w), x), x, w, {==}))),
        e => push_new(r, B.push_if(B.mem(B.seen_of(w), x), x, w), s, e))

def if_split(old: Bool, +x: B.Stop, w: B.Front, +s: B.Stop, h: M.Yes(B.mem(B.seen_of(B.push_if(old, x, w)), s))) -> M.Yes(B.mem(todo_of(B.push_if(old, x, w)), s)) | M.Yes(B.mem(B.seen_of(w), s)):
  match old w:
    case True{} B.Front{todo, seen}:
      Inr{h}
    case False{} B.Front{todo, seen}:
      or_do(B.same(x, s), B.mem(seen, s), M.Yes(B.same(x, s) || B.mem(todo, s)) | M.Yes(B.mem(seen, s)), h, e => Inl{or_l(B.same(x, s), B.mem(todo, s), e)}, e => Inr{e})

def split_or(-A: Type, -B0: Type, -C0: Type, h: A | B0, f: A -> C0, g: B0 -> C0) -> C0:
  match h:
    case Inl{a}:
      f(a)
    case Inr{b}:
      g(b)

# Whatever is new in the seen ones waits its turn.
def push_split(xs: +List<B.Stop>, +w: B.Front, +s: B.Stop, h: M.Yes(B.mem(B.seen_of(B.push(xs, w)), s))) -> M.Yes(B.mem(todo_of(B.push(xs, w)), s)) | M.Yes(B.mem(B.seen_of(w), s)):
  match xs:
    case Nil{}:
      Inr{h}
    case Con{+x, +r}:
      +v = B.push_if(B.mem(B.seen_of(w), x), x, w)
      split_or(M.Yes(B.mem(todo_of(B.push(r, v)), s)), M.Yes(B.mem(B.seen_of(v), s)), M.Yes(B.mem(todo_of(B.push(r, v)), s)) | M.Yes(B.mem(B.seen_of(w), s)), push_split(r, v, s, h),
        a => Inl{a},
        a => split_or(M.Yes(B.mem(todo_of(v), s)), M.Yes(B.mem(B.seen_of(w), s)), M.Yes(B.mem(todo_of(B.push(r, v)), s)) | M.Yes(B.mem(B.seen_of(w), s)), if_split(B.mem(B.seen_of(w), x), x, w, s, a),
          b => Inl{push_todo(r, v, s, b)}, b => Inr{b}))

def Kept(+i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>, +w: B.Front) -> Type:
  @+s:B.Stop -> M.Yes(B.mem(B.seen_of(w), s)) -> M.Yes(B.mem(todo_of(w), s)) | Done(i, f, ms, B.seen_of(w), s)

def done_more(+i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>, +xs: +List<B.Stop>, +w: B.Front, +s: B.Stop, h: Done(i, f, ms, B.seen_of(w), s)) -> Done(i, f, ms, B.seen_of(B.push(xs, w)), s):
  (a, b) = h
  (a, +t => m => push_seen(xs, w, t, b(t, m)))

def kept_next(+i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>, +t: B.Stop, +r: +List<B.Stop>, +seen: +List<B.Stop>, +no: M.Yes(Bool.not(B.ends(i, f, ms, t))), k: Kept(i, f, ms, B.Front{t <> r, seen})) -> Kept(i, f, ms, B.push(B.nexts(i, f, ms, t), B.Front{r, seen})):
  +xs = B.nexts(i, f, ms, t)
  +w = {B.Front{r, seen} : B.Front}
  +s => h => split_or(M.Yes(B.mem(todo_of(B.push(xs, w)), s)), M.Yes(B.mem(seen, s)), M.Yes(B.mem(todo_of(B.push(xs, w)), s)) | Done(i, f, ms, B.seen_of(B.push(xs, w)), s), push_split(xs, w, s, h),
    a => Inl{a},
    a => split_or(M.Yes(B.same(t, s) || B.mem(r, s)), Done(i, f, ms, seen, s), M.Yes(B.mem(todo_of(B.push(xs, w)), s)) | Done(i, f, ms, B.seen_of(B.push(xs, w)), s), k(s, a),
      b => or_do(B.same(t, s), B.mem(r, s), M.Yes(B.mem(todo_of(B.push(xs, w)), s)) | Done(i, f, ms, B.seen_of(B.push(xs, w)), s), b,
        e => Inr{(%stop_true(t, s, e) : Done(i, f, ms, B.seen_of(B.push(xs, w)), _)
          (no, +u => m => push_new(xs, w, u, m)))},
        e => Inl{push_todo(xs, w, s, e)}),
      b => Inr{done_more(i, f, ms, xs, w, s, b)}))

def closed(fuel: Nat, w: B.Front, +i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>, +e: M.Yes(B.shut(fuel, w, i, f, ms)), k: Kept(i, f, ms, w), +s: B.Stop, h: M.Yes(B.mem(final(fuel, w, i, f, ms), s))) -> Done(i, f, ms, final(fuel, w, i, f, ms), s):
  match fuel w:
    case 0n B.Front{todo, seen}:
      Empty.absurd(Done(i, f, ms, seen, s), M.clash(e))
    case 1n+n B.Front{Nil{}, +seen}:
      split_or(M.Yes(False{}), Done(i, f, ms, seen, s), Done(i, f, ms, seen, s), k(s, h), a => Empty.absurd(Done(i, f, ms, seen, s), M.clash(a)), a => a)
    case 1n++n B.Front{Con{+t, +r}, +seen}:
      +w1 = B.push(B.nexts(i, f, ms, t), B.Front{r, seen})
      closed(n, w1, i, f, ms, M.right(Bool.not(B.ends(i, f, ms, t)), B.shut(n, w1, i, f, ms), e), kept_next(i, f, ms, t, r, seen, M.left(Bool.not(B.ends(i, f, ms, t)), B.shut(n, w1, i, f, ms), e), k), s, h)

def final_keeps(fuel: Nat, w: B.Front, +i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>, +s: B.Stop, h: M.Yes(B.mem(B.seen_of(w), s))) -> M.Yes(B.mem(final(fuel, w, i, f, ms), s)):
  match fuel w:
    case 0n B.Front{todo, seen}:
      h
    case 1n+n B.Front{Nil{}, seen}:
      h
    case 1n+n B.Front{Con{+t, +r}, +seen}:
      final_keeps(n, B.push(B.nexts(i, f, ms, t), B.Front{r, seen}), i, f, ms, s, push_seen(B.nexts(i, f, ms, t), B.Front{r, seen}, s, h))

def done_next(+i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>, +seen: +List<B.Stop>, +s: B.Stop, +t: B.Stop, d: Done(i, f, ms, seen, s), h: M.Yes(B.mem(B.nexts(i, f, ms, s), t))) -> M.Yes(B.mem(seen, t)):
  (a, b) = d
  b(t, h)

def done_no(+i: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>, +seen: +List<B.Stop>, +s: B.Stop, d: Done(i, f, ms, seen, s)) -> M.Yes(Bool.not(B.ends(i, f, ms, s))):
  (a, b) = d
  a

# No walk of item i leads from smelter q to an end.
def no_walk(xs: +List<B.Stop>, +a: B.Stop, +i: B.Item, +q: Nat, +f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +e: M.Yes(B.shut_from(i, q, f, ms)), +h: M.Yes(B.mem(final(80n, B.Front{[B.Oven{q}], [B.Oven{q}]}, i, f, ms), a)), w: Walk(xs, a, i, f, vs)) -> Empty:
  match xs:
    case Nil{}:
      not_both(B.ends(i, f, ms, a), ends_at(i, f, ms, vs, fit, a, w), done_no(i, f, ms, final(80n, B.Front{[B.Oven{q}], [B.Oven{q}]}, i, f, ms), a, closed(80n, B.Front{[B.Oven{q}], [B.Oven{q}]}, i, f, ms, e, +s => m => Inl{m}, a, h)))
    case Con{+b, +r}:
      (step, rest) = w
      no_walk(r, b, i, q, f, ms, vs, fit, e, done_next(i, f, ms, final(80n, B.Front{[B.Oven{q}], [B.Oven{q}]}, i, f, ms), a, b, closed(80n, B.Front{[B.Oven{q}], [B.Oven{q}]}, i, f, ms, e, +s => m => Inl{m}, a, h), next_at(i, f, ms, vs, fit, a, b, step)), rest)

# ---- A walk that every choice allows is one of the view ----

# The masks that leave only the view itself.
def single(vs: +List<View>) -> +List<B.Mask>:
  match vs:
    case Nil{}:
      Nil{}
    case Con{View{k, e, n, w, s}, r}:
      B.Mask{[k], [e], [n], [w], [s]} <> single(r)

def all_here(+q: B.Q, +k: B.K, h: M.Yes(B.ask(q, k))) -> M.Yes(B.all(q, [k])):
  M.joined(B.ask(q, k), True{}, h, {==})

def all_at(vs: +List<View>, ms: +List<B.Mask>, j: Nat, +q: B.Q, +fit: Fits(vs, ms), a: M.Yes(B.all(q, B.kinds(ms, j)))) -> M.Yes(B.all(q, B.kinds(single(vs), j))):
  match vs ms j:
    case Nil{} Nil{} j:
      a
    case Nil{} Con{m, t} j:
      lost_mask(m, t, M.Yes(B.all(q, B.kinds(Nil{}, j))), fit)
    case Con{View{k, e, n, w, s}, r} Nil{} j:
      Empty.absurd(M.Yes(B.all(q, B.kinds(single(View{k, e, n, w, s} <> r), j))), fit)
    case Con{View{+k, e, n, w, s}, r} Con{B.Mask{+ks, x, y, z, u}, t} 0n:
      (h, rest) = fit
      all_here(q, k, all_has(ks, k, q, h, a))
    case Con{View{k, e, n, w, s}, r} Con{B.Mask{ks, x, y, z, u}, t} 1n+i:
      (h, (h1, (h2, (h3, (h4, more))))) = fit
      all_at(r, t, i, q, more, a)

def all_port_one(+q: B.R, +p: B.Port, h: M.Yes(B.ask_port(q, p))) -> M.Yes(B.all_port(q, [p])):
  M.joined(B.ask_port(q, p), True{}, h, {==})

def all_port_here(v: View, m: B.Mask, x: Game.Rot, +q: B.R, fit: Fits([v], [m]), a: M.Yes(B.all_port(q, B.port_of(m, x)))) -> M.Yes(B.all_port(q, B.ports(single([v]), 0n, x))):
  match v m x:
    case View{k, +p, n, w, s} B.Mask{ks, +ps, b, c, d} Game.East{}:
      (h, (h1, more)) = fit
      all_port_one(q, p, all_port_has(ps, p, q, h1, a))
    case View{k, e, +p, w, s} B.Mask{ks, b, +ps, c, d} Game.North{}:
      (h, (h1, (h2, more))) = fit
      all_port_one(q, p, all_port_has(ps, p, q, h2, a))
    case View{k, e, n, +p, s} B.Mask{ks, b, c, +ps, d} Game.West{}:
      (h, (h1, (h2, (h3, more)))) = fit
      all_port_one(q, p, all_port_has(ps, p, q, h3, a))
    case View{k, e, n, w, +p} B.Mask{ks, b, c, d, +ps} Game.South{}:
      (h, (h1, (h2, (h3, (h4, more))))) = fit
      all_port_one(q, p, all_port_has(ps, p, q, h4, a))

def single_head(v: View, -r: +List<View>, +q: B.R, -x: Game.Rot, h: M.Yes(B.all_port(q, B.ports(single([v]), 0n, x)))) -> M.Yes(B.all_port(q, B.ports(single(v <> r), 0n, x))):
  match v:
    case View{k, e, n, w, s}:
      h

def single_tail(v: View, -r: +List<View>, +q: B.R, -i: Nat, -x: Game.Rot, h: M.Yes(B.all_port(q, B.ports(single(r), i, x)))) -> M.Yes(B.all_port(q, B.ports(single(v <> r), 1n+i, x))):
  match v:
    case View{k, e, n, w, s}:
      h

def all_port_at(vs: +List<View>, ms: +List<B.Mask>, j: Nat, +x: Game.Rot, +q: B.R, +fit: Fits(vs, ms), a: M.Yes(B.all_port(q, B.ports(ms, j, x)))) -> M.Yes(B.all_port(q, B.ports(single(vs), j, x))):
  match vs ms j:
    case Nil{} Nil{} j:
      a
    case Nil{} Con{m, t} j:
      lost_mask(m, t, M.Yes(B.all_port(q, B.ports(Nil{}, j, x))), fit)
    case Con{+v, r} Nil{} j:
      lost(v, r, M.Yes(B.all_port(q, B.ports(single(v <> r), j, x))), fit)
    case Con{+v, +r} Con{+m, +t} 0n:
      single_head(v, r, q, x, all_port_here(v, m, x, q, fits_head(v, r, m, t, fit), a))
    case Con{+v, +r} Con{+m, +t} 1n++i:
      single_tail(v, r, q, i, x, all_port_at(r, t, i, x, q, fits_tail(v, r, m, t, fit), a))

def not_more(a: Bool, b: Bool, f: M.Yes(a) -> M.Yes(b), h: M.Yes(Bool.not(b))) -> M.Yes(Bool.not(a)):
  match a b:
    case False{} b:
      {==}
    case True{} True{}:
      h
    case True{} False{}:
      f({==})

def one_any(+ks: +List<B.K>, +k: B.K, +q: B.Q, +h: M.Yes(B.has(ks, k)), a: M.Yes(B.any(q, [k]))) -> M.Yes(B.any(q, ks)):
  or_do(B.ask(q, k), False{}, M.Yes(B.any(q, ks)), a, e => any_has(ks, k, q, h, e), e => Empty.absurd(M.Yes(B.any(q, ks)), M.clash(e)))

def none_at(vs: +List<View>, ms: +List<B.Mask>, +j: Nat, +b: Game.Rot, fit: Fits(vs, ms), +a: M.Yes(B.none_from(ms, j, b))) -> M.Yes(B.none_from(single(vs), j, b)):
  match vs ms:
    case Nil{} Nil{}:
      a
    case Nil{} Con{B.Mask{ks, x, y, z, u}, t}:
      {==}
    case Con{View{k, e, n, w, s}, r} Nil{}:
      Empty.absurd(M.Yes(B.none_from(single(View{k, e, n, w, s} <> r), j, b)), fit)
    case Con{View{+k, e, n, w, s}, +r} Con{B.Mask{+ks, x, y, z, u}, +t}:
      (+h, (h1, (h2, (h3, (h4, more))))) = fit
      M.joined(Bool.not(B.any(B.From{j, b}, [k])), B.none_from(single(r), j, b),
        not_more(B.any(B.From{j, b}, [k]), B.any(B.From{j, b}, ks), e => one_any(ks, k, B.From{j, b}, h, e), M.left(Bool.not(B.any(B.From{j, b}, ks)), B.none_from(t, j, b), a)),
        none_at(r, t, j, b, more, M.right(Bool.not(B.any(B.From{j, b}, ks)), B.none_from(t, j, b), a)))

def clear_at(+vs: +List<View>, +ms: +List<B.Mask>, +j: Nat, +x: Game.Rot, +fit: Fits(vs, ms), a: M.Yes(B.clear(ms, j, x))) -> M.Yes(B.clear(single(vs), j, x)):
  or_do(B.all(B.Bound{}, B.kinds(ms, j)), B.none_from(ms, j, B.back(x)), M.Yes(B.clear(single(vs), j, x)), a,
    e => or_l(B.all(B.Bound{}, B.kinds(single(vs), j)), B.none_from(single(vs), j, B.back(x)), all_at(vs, ms, j, B.Bound{}, fit, e)),
    e => or_r(B.all(B.Bound{}, B.kinds(single(vs), j)), B.none_from(single(vs), j, B.back(x)), none_at(vs, ms, j, B.back(x), fit, e)))

def and_map(+a: Bool, -b: Bool, -c: Bool, -d: Bool, +h: M.Yes(a && b), f: M.Yes(a) -> M.Yes(c), g: M.Yes(b) -> M.Yes(d)) -> M.Yes(c && d):
  M.joined(c, d, f(M.left(a, b, h)), g(M.right(a, b, h)))

def or_map(a: Bool, -b: Bool, +c: Bool, -d: Bool, h: M.Yes(a || b), f: M.Yes(a) -> M.Yes(c), g: M.Yes(b) -> M.Yes(d)) -> M.Yes(c || d):
  or_do(a, b, M.Yes(c || d), h, e => or_l(c, d, f(e)), e => or_r(c, d, g(e)))

def hop_side_at(+f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +i: B.Item, +j: Nat, +d: Game.Rot, +n: Nat, +k: Nat, +e2: Game.Rot, +m: Nat, +x: Game.Rot, h: M.Yes(B.hop_side(f, ms, i, j, d, n, k, e2, m, x))) -> M.Yes(B.hop_side(f, single(vs), i, j, d, n, k, e2, m, x)):
  and_map((B.is_by(B.side(f, j, x), k) && B.all(B.Give{i, d, n, x}, B.kinds(ms, j))), (B.clear(ms, j, x) && (B.all(B.Sure{x, n, False{}, e2, m}, B.kinds(ms, k)) || (B.all(B.Belts{}, B.kinds(ms, j)) && B.all(B.Sure{x, n, True{}, e2, m}, B.kinds(ms, k))))), (B.is_by(B.side(f, j, x), k) && B.all(B.Give{i, d, n, x}, B.kinds(single(vs), j))), (B.clear(single(vs), j, x) && (B.all(B.Sure{x, n, False{}, e2, m}, B.kinds(single(vs), k)) || (B.all(B.Belts{}, B.kinds(single(vs), j)) && B.all(B.Sure{x, n, True{}, e2, m}, B.kinds(single(vs), k))))), h, e => and_map(B.is_by(B.side(f, j, x), k), B.all(B.Give{i, d, n, x}, B.kinds(ms, j)), B.is_by(B.side(f, j, x), k), B.all(B.Give{i, d, n, x}, B.kinds(single(vs), j)), e, e => e, e => all_at(vs, ms, j, B.Give{i, d, n, x}, fit, e)), e => and_map(B.clear(ms, j, x), (B.all(B.Sure{x, n, False{}, e2, m}, B.kinds(ms, k)) || (B.all(B.Belts{}, B.kinds(ms, j)) && B.all(B.Sure{x, n, True{}, e2, m}, B.kinds(ms, k)))), B.clear(single(vs), j, x), (B.all(B.Sure{x, n, False{}, e2, m}, B.kinds(single(vs), k)) || (B.all(B.Belts{}, B.kinds(single(vs), j)) && B.all(B.Sure{x, n, True{}, e2, m}, B.kinds(single(vs), k)))), e, e => clear_at(vs, ms, j, x, fit, e), e => or_map(B.all(B.Sure{x, n, False{}, e2, m}, B.kinds(ms, k)), (B.all(B.Belts{}, B.kinds(ms, j)) && B.all(B.Sure{x, n, True{}, e2, m}, B.kinds(ms, k))), B.all(B.Sure{x, n, False{}, e2, m}, B.kinds(single(vs), k)), (B.all(B.Belts{}, B.kinds(single(vs), j)) && B.all(B.Sure{x, n, True{}, e2, m}, B.kinds(single(vs), k))), e, e => all_at(vs, ms, k, B.Sure{x, n, False{}, e2, m}, fit, e), e => and_map(B.all(B.Belts{}, B.kinds(ms, j)), B.all(B.Sure{x, n, True{}, e2, m}, B.kinds(ms, k)), B.all(B.Belts{}, B.kinds(single(vs), j)), B.all(B.Sure{x, n, True{}, e2, m}, B.kinds(single(vs), k)), e, e => all_at(vs, ms, j, B.Belts{}, fit, e), e => all_at(vs, ms, k, B.Sure{x, n, True{}, e2, m}, fit, e)))))

def out_side_at(+f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +i: B.Item, +j: Nat, +d: Game.Rot, +n: Nat, +x: Game.Rot, h: M.Yes(B.out_side(f, ms, i, j, d, n, x))) -> M.Yes(B.out_side(f, single(vs), i, j, d, n, x)):
  and_map((B.is_rim(B.side(f, j, x)) && B.all_port(B.Outs{}, B.ports(ms, j, x))), (B.all(B.Give{i, d, n, x}, B.kinds(ms, j)) && B.clear(ms, j, x)), (B.is_rim(B.side(f, j, x)) && B.all_port(B.Outs{}, B.ports(single(vs), j, x))), (B.all(B.Give{i, d, n, x}, B.kinds(single(vs), j)) && B.clear(single(vs), j, x)), h, e => and_map(B.is_rim(B.side(f, j, x)), B.all_port(B.Outs{}, B.ports(ms, j, x)), B.is_rim(B.side(f, j, x)), B.all_port(B.Outs{}, B.ports(single(vs), j, x)), e, e => e, e => all_port_at(vs, ms, j, x, B.Outs{}, fit, e)), e => and_map(B.all(B.Give{i, d, n, x}, B.kinds(ms, j)), B.clear(ms, j, x), B.all(B.Give{i, d, n, x}, B.kinds(single(vs), j)), B.clear(single(vs), j, x), e, e => all_at(vs, ms, j, B.Give{i, d, n, x}, fit, e), e => clear_at(vs, ms, j, x, fit, e)))

def in_side_at(+f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +i: B.Item, +j: Nat, +d: Game.Rot, +n: Nat, +x: Game.Rot, h: M.Yes(B.in_side(f, ms, i, j, d, n, x))) -> M.Yes(B.in_side(f, single(vs), i, j, d, n, x)):
  and_map(B.is_rim(B.side(f, j, x)), (B.all_port(B.Of{i}, B.ports(ms, j, x)) && B.all(B.Enter{B.back(x), d, n}, B.kinds(ms, j))), B.is_rim(B.side(f, j, x)), (B.all_port(B.Of{i}, B.ports(single(vs), j, x)) && B.all(B.Enter{B.back(x), d, n}, B.kinds(single(vs), j))), h, e => e, e => and_map(B.all_port(B.Of{i}, B.ports(ms, j, x)), B.all(B.Enter{B.back(x), d, n}, B.kinds(ms, j)), B.all_port(B.Of{i}, B.ports(single(vs), j, x)), B.all(B.Enter{B.back(x), d, n}, B.kinds(single(vs), j)), e, e => all_port_at(vs, ms, j, x, B.Of{i}, fit, e), e => all_at(vs, ms, j, B.Enter{B.back(x), d, n}, fit, e)))

def hop_at(+f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +i: B.Item, a: B.Stop, b: B.Stop, h: M.Yes(B.hop(f, ms, i, a, b))) -> M.Yes(B.hop(f, single(vs), i, a, b)):
  match a b:
    case B.At{+j, +d, +n} B.At{+k, +e2, +m}:
      or_map((B.hop_side(f, ms, i, j, d, n, k, e2, m, Game.East{}) || (B.hop_side(f, ms, i, j, d, n, k, e2, m, Game.North{}) || (B.hop_side(f, ms, i, j, d, n, k, e2, m, Game.West{}) || B.hop_side(f, ms, i, j, d, n, k, e2, m, Game.South{})))), (B.east(e2, m) && B.all(B.To{k}, B.kinds(ms, j))), (B.hop_side(f, single(vs), i, j, d, n, k, e2, m, Game.East{}) || (B.hop_side(f, single(vs), i, j, d, n, k, e2, m, Game.North{}) || (B.hop_side(f, single(vs), i, j, d, n, k, e2, m, Game.West{}) || B.hop_side(f, single(vs), i, j, d, n, k, e2, m, Game.South{})))), (B.east(e2, m) && B.all(B.To{k}, B.kinds(single(vs), j))), h, e => or_map(B.hop_side(f, ms, i, j, d, n, k, e2, m, Game.East{}), (B.hop_side(f, ms, i, j, d, n, k, e2, m, Game.North{}) || (B.hop_side(f, ms, i, j, d, n, k, e2, m, Game.West{}) || B.hop_side(f, ms, i, j, d, n, k, e2, m, Game.South{}))), B.hop_side(f, single(vs), i, j, d, n, k, e2, m, Game.East{}), (B.hop_side(f, single(vs), i, j, d, n, k, e2, m, Game.North{}) || (B.hop_side(f, single(vs), i, j, d, n, k, e2, m, Game.West{}) || B.hop_side(f, single(vs), i, j, d, n, k, e2, m, Game.South{}))), e, e => hop_side_at(f, ms, vs, fit, i, j, d, n, k, e2, m, Game.East{}, e), e => or_map(B.hop_side(f, ms, i, j, d, n, k, e2, m, Game.North{}), (B.hop_side(f, ms, i, j, d, n, k, e2, m, Game.West{}) || B.hop_side(f, ms, i, j, d, n, k, e2, m, Game.South{})), B.hop_side(f, single(vs), i, j, d, n, k, e2, m, Game.North{}), (B.hop_side(f, single(vs), i, j, d, n, k, e2, m, Game.West{}) || B.hop_side(f, single(vs), i, j, d, n, k, e2, m, Game.South{})), e, e => hop_side_at(f, ms, vs, fit, i, j, d, n, k, e2, m, Game.North{}, e), e => or_map(B.hop_side(f, ms, i, j, d, n, k, e2, m, Game.West{}), B.hop_side(f, ms, i, j, d, n, k, e2, m, Game.South{}), B.hop_side(f, single(vs), i, j, d, n, k, e2, m, Game.West{}), B.hop_side(f, single(vs), i, j, d, n, k, e2, m, Game.South{}), e, e => hop_side_at(f, ms, vs, fit, i, j, d, n, k, e2, m, Game.West{}, e), e => hop_side_at(f, ms, vs, fit, i, j, d, n, k, e2, m, Game.South{}, e)))), e => and_map(B.east(e2, m), B.all(B.To{k}, B.kinds(ms, j)), B.east(e2, m), B.all(B.To{k}, B.kinds(single(vs), j)), e, e => e, e => all_at(vs, ms, j, B.To{k}, fit, e)))
    case B.At{j, d, n} B.Oven{q}:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case B.Oven{q} b:
      Empty.absurd(M.Yes(B.hop(f, single(vs), i, B.Oven{q}, b)), M.clash(h))

def goes_out_at(+f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +i: B.Item, a: B.Stop, h: M.Yes(B.goes_out(f, ms, i, a))) -> M.Yes(B.goes_out(f, single(vs), i, a)):
  match a:
    case B.At{+j, +d, +n}:
      or_map(B.out_side(f, ms, i, j, d, n, Game.East{}), (B.out_side(f, ms, i, j, d, n, Game.North{}) || (B.out_side(f, ms, i, j, d, n, Game.West{}) || B.out_side(f, ms, i, j, d, n, Game.South{}))), B.out_side(f, single(vs), i, j, d, n, Game.East{}), (B.out_side(f, single(vs), i, j, d, n, Game.North{}) || (B.out_side(f, single(vs), i, j, d, n, Game.West{}) || B.out_side(f, single(vs), i, j, d, n, Game.South{}))), h, e => out_side_at(f, ms, vs, fit, i, j, d, n, Game.East{}, e), e => or_map(B.out_side(f, ms, i, j, d, n, Game.North{}), (B.out_side(f, ms, i, j, d, n, Game.West{}) || B.out_side(f, ms, i, j, d, n, Game.South{})), B.out_side(f, single(vs), i, j, d, n, Game.North{}), (B.out_side(f, single(vs), i, j, d, n, Game.West{}) || B.out_side(f, single(vs), i, j, d, n, Game.South{})), e, e => out_side_at(f, ms, vs, fit, i, j, d, n, Game.North{}, e), e => or_map(B.out_side(f, ms, i, j, d, n, Game.West{}), B.out_side(f, ms, i, j, d, n, Game.South{}), B.out_side(f, single(vs), i, j, d, n, Game.West{}), B.out_side(f, single(vs), i, j, d, n, Game.South{}), e, e => out_side_at(f, ms, vs, fit, i, j, d, n, Game.West{}, e), e => out_side_at(f, ms, vs, fit, i, j, d, n, Game.South{}, e))))
    case B.Oven{q}:
      Empty.absurd(M.Yes(False{}), M.clash(h))

def comes_in_at(+f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +i: B.Item, a: B.Stop, h: M.Yes(B.comes_in(f, ms, i, a))) -> M.Yes(B.comes_in(f, single(vs), i, a)):
  match a:
    case B.At{+j, +d, +n}:
      or_map(B.in_side(f, ms, i, j, d, n, Game.East{}), (B.in_side(f, ms, i, j, d, n, Game.North{}) || (B.in_side(f, ms, i, j, d, n, Game.West{}) || B.in_side(f, ms, i, j, d, n, Game.South{}))), B.in_side(f, single(vs), i, j, d, n, Game.East{}), (B.in_side(f, single(vs), i, j, d, n, Game.North{}) || (B.in_side(f, single(vs), i, j, d, n, Game.West{}) || B.in_side(f, single(vs), i, j, d, n, Game.South{}))), h, e => in_side_at(f, ms, vs, fit, i, j, d, n, Game.East{}, e), e => or_map(B.in_side(f, ms, i, j, d, n, Game.North{}), (B.in_side(f, ms, i, j, d, n, Game.West{}) || B.in_side(f, ms, i, j, d, n, Game.South{})), B.in_side(f, single(vs), i, j, d, n, Game.North{}), (B.in_side(f, single(vs), i, j, d, n, Game.West{}) || B.in_side(f, single(vs), i, j, d, n, Game.South{})), e, e => in_side_at(f, ms, vs, fit, i, j, d, n, Game.North{}, e), e => or_map(B.in_side(f, ms, i, j, d, n, Game.West{}), B.in_side(f, ms, i, j, d, n, Game.South{}), B.in_side(f, single(vs), i, j, d, n, Game.West{}), B.in_side(f, single(vs), i, j, d, n, Game.South{}), e, e => in_side_at(f, ms, vs, fit, i, j, d, n, Game.West{}, e), e => in_side_at(f, ms, vs, fit, i, j, d, n, Game.South{}, e))))
    case B.Oven{q}:
      Empty.absurd(M.Yes(False{}), M.clash(h))

def along_at(xs: +List<B.Stop>, +a: B.Stop, +f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +i: B.Item, +h: M.Yes(B.along(xs, a, f, ms, i))) -> M.Yes(B.along(xs, a, f, single(vs), i)):
  match xs:
    case Nil{}:
      goes_out_at(f, ms, vs, fit, i, a, h)
    case Con{+b, +r}:
      M.joined(B.hop(f, single(vs), i, a, b), B.along(r, b, f, single(vs), i), hop_at(f, ms, vs, fit, i, a, b, M.left(B.hop(f, ms, i, a, b), B.along(r, b, f, ms, i), h)),
        along_at(r, b, f, ms, vs, fit, i, M.right(B.hop(f, ms, i, a, b), B.along(r, b, f, ms, i), h)))

def mild_at(xs: +List<B.Stop>, +f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), h: M.Yes(B.mild(xs, ms))) -> M.Yes(B.mild(xs, single(vs))):
  match xs:
    case Nil{}:
      h
    case Con{B.At{+j, d, n}, +r}:
      and_map(B.all(B.Milds{}, B.kinds(ms, j)), B.mild(r, ms), B.all(B.Milds{}, B.kinds(single(vs), j)), B.mild(r, single(vs)), h, e => all_at(vs, ms, j, B.Milds{}, fit, e), e => mild_at(r, f, ms, vs, fit, e))
    case Con{B.Oven{q}, r}:
      Empty.absurd(M.Yes(False{}), M.clash(h))

def leak_at(xs: +List<B.Stop>, +f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +i: B.Item, h: M.Yes(B.leak(xs, f, ms, i))) -> M.Yes(B.leak(xs, f, single(vs), i)):
  match xs:
    case Nil{}:
      h
    case Con{+a, +r}:
      and_map(B.raw(i), ((B.comes_in(f, ms, i, a) && B.along(r, a, f, ms, i)) && B.mild(a <> r, ms)), B.raw(i), ((B.comes_in(f, single(vs), i, a) && B.along(r, a, f, single(vs), i)) && B.mild(a <> r, single(vs))), h, e => e, e => and_map((B.comes_in(f, ms, i, a) && B.along(r, a, f, ms, i)), B.mild(a <> r, ms), (B.comes_in(f, single(vs), i, a) && B.along(r, a, f, single(vs), i)), B.mild(a <> r, single(vs)), e, e => and_map(B.comes_in(f, ms, i, a), B.along(r, a, f, ms, i), B.comes_in(f, single(vs), i, a), B.along(r, a, f, single(vs), i), e, e => comes_in_at(f, ms, vs, fit, i, a, e), e => along_at(r, a, f, ms, vs, fit, i, e)), e => mild_at(a <> r, f, ms, vs, fit, e)))

# ---- Cuts and boxes ----

def both_same(a: Bool) -> M.Yes(B.both(a, a)):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def no_xor(a: Bool) -> M.Yes(Bool.not(Bool.xor(a, a))):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def code_same(c: B.Code) -> M.Yes(B.same_code(c, c)):
  match c:
    case B.Code{+t, +k, +c, +s, +x}:
      M.joined(Nat.is_eq(t, t), Nat.is_eq(k, k) && (B.both(c, c) && (B.both(s, s) && B.both(x, x))), nat_same(t), M.joined(Nat.is_eq(k, k), B.both(c, c) && (B.both(s, s) && B.both(x, x)), nat_same(k),
        M.joined(B.both(c, c), B.both(s, s) && B.both(x, x), both_same(c), M.joined(B.both(s, s), B.both(x, x), both_same(s), both_same(x)))))

def part_has(yes: Bool, +k: B.K, -r: +List<B.K>, h: M.Yes(yes)) -> M.Yes(B.has(B.part_if(yes, k, r), k)):
  match yes:
    case True{}:
      or_l(B.same_code(B.code(k), B.code(k)), B.has(r, k), code_same(B.code(k)))
    case False{}:
      Empty.absurd(M.Yes(B.has(r, k)), M.clash(h))

def part_keeps(yes: Bool, +y: B.K, -r: +List<B.K>, +k: B.K, h: M.Yes(B.has(r, k))) -> M.Yes(B.has(B.part_if(yes, y, r), k)):
  match yes:
    case True{}:
      or_r(B.same_code(B.code(y), B.code(k)), B.has(r, k), h)
    case False{}:
      h

def parted(ks: +List<B.K>, +k: B.K, +q: B.Q, h: M.Yes(B.has(ks, k))) -> M.Yes(B.has(B.part(ks, q, B.ask(q, k)), k)):
  match ks:
    case Nil{}:
      h
    case Con{+y, +r}:
      or_do(B.same_code(B.code(y), B.code(k)), B.has(r, k), M.Yes(B.has(B.part(y <> r, q, B.ask(q, k)), k)), h,
        e => (%Equal.sym(B.K, y, k, kind_true(y, k, e)) : M.Yes(B.has(B.part(_ <> r, q, B.ask(q, k)), k))
          part_has(Bool.not(Bool.xor(B.ask(q, k), B.ask(q, k))), k, B.part(r, q, B.ask(q, k)), no_xor(B.ask(q, k)))),
        e => part_keeps(Bool.not(Bool.xor(B.ask(q, y), B.ask(q, k))), y, B.part(r, q, B.ask(q, k)), k, parted(r, k, q, e)))

def slit_has(yes: Bool, +p: B.Port, -r: +List<B.Port>, h: M.Yes(yes)) -> M.Yes(B.has_port(B.slit_if(yes, p, r), p)):
  match yes:
    case True{}:
      or_l(Nat.is_eq(B.port_code(p), B.port_code(p)), B.has_port(r, p), nat_same(B.port_code(p)))
    case False{}:
      Empty.absurd(M.Yes(B.has_port(r, p)), M.clash(h))

def slit_keeps(yes: Bool, +y: B.Port, -r: +List<B.Port>, +p: B.Port, h: M.Yes(B.has_port(r, p))) -> M.Yes(B.has_port(B.slit_if(yes, y, r), p)):
  match yes:
    case True{}:
      or_r(Nat.is_eq(B.port_code(y), B.port_code(p)), B.has_port(r, p), h)
    case False{}:
      h

def slitted(ps: +List<B.Port>, +p: B.Port, +q: B.R, h: M.Yes(B.has_port(ps, p))) -> M.Yes(B.has_port(B.slit(ps, q, B.ask_port(q, p)), p)):
  match ps:
    case Nil{}:
      h
    case Con{+y, +r}:
      or_do(Nat.is_eq(B.port_code(y), B.port_code(p)), B.has_port(r, p), M.Yes(B.has_port(B.slit(y <> r, q, B.ask_port(q, p)), p)), h,
        e => (%Equal.sym(B.Port, y, p, port_true(y, p, e)) : M.Yes(B.has_port(B.slit(_ <> r, q, B.ask_port(q, p)), p))
          slit_has(Bool.not(Bool.xor(B.ask_port(q, p), B.ask_port(q, p))), p, B.slit(r, q, B.ask_port(q, p)), no_xor(B.ask_port(q, p)))),
        e => slit_keeps(Bool.not(Bool.xor(B.ask_port(q, y), B.ask_port(q, p))), y, B.slit(r, q, B.ask_port(q, p)), p, slitted(r, p, q, e)))

def cut_fits(vs: +List<View>, ms: +List<B.Mask>, j: Nat, +q: B.Q, +fit: Fits(vs, ms)) -> Fits(vs, B.cut(ms, j, q, tile(vs, j, q))):
  match vs ms j:
    case Nil{} Nil{} j:
      Unit{}
    case Nil{} Con{m, t} j:
      lost_mask(m, t, Fits(Nil{}, B.cut(m <> t, j, q, False{})), fit)
    case Con{+v, +r} Nil{} j:
      lost(v, r, Fits(v <> r, B.cut(Nil{}, j, q, tile(v <> r, j, q))), fit)
    case Con{View{+k, e, n, w, s}, r} Con{B.Mask{+ks, x, y, z, u}, t} 0n:
      (h, rest) = fit
      (parted(ks, k, q, h), rest)
    case Con{View{k, e, n, w, s}, r} Con{B.Mask{ks, x, y, z, u}, t} 1n+i:
      (h, (h1, (h2, (h3, (h4, more))))) = fit
      (h, (h1, (h2, (h3, (h4, cut_fits(r, t, i, q, more))))))

def slit_fits(v: View, m: B.Mask, x: Game.Rot, +q: B.R, -r: +List<View>, -t: +List<B.Mask>, fit: Fits(v <> r, m <> t)) -> Fits(v <> r, B.slit_at(m, x, q, B.ask_port(q, port_in(v, x))) <> t):
  match v m x:
    case View{k, +p, n, w, s} B.Mask{ks, +ps, b, c, d} Game.East{}:
      (h, (h1, more)) = fit
      (h, (slitted(ps, p, q, h1), more))
    case View{k, e, +p, w, s} B.Mask{ks, b, +ps, c, d} Game.North{}:
      (h, (h1, (h2, more))) = fit
      (h, (h1, (slitted(ps, p, q, h2), more)))
    case View{k, e, n, +p, s} B.Mask{ks, b, c, +ps, d} Game.West{}:
      (h, (h1, (h2, (h3, more)))) = fit
      (h, (h1, (h2, (slitted(ps, p, q, h3), more))))
    case View{k, e, n, w, +p} B.Mask{ks, b, c, d, +ps} Game.South{}:
      (h, (h1, (h2, (h3, (h4, more))))) = fit
      (h, (h1, (h2, (h3, (slitted(ps, p, q, h4), more)))))

def fits_con(v: View, m: B.Mask, -r: +List<View>, -t: +List<B.Mask>, -u: +List<B.Mask>, fit: Fits(v <> r, m <> t), more: Fits(r, u)) -> Fits(v <> r, m <> u):
  match v m:
    case View{k, e, n, w, s} B.Mask{ks, a, b, c, d}:
      (h, (h1, (h2, (h3, (h4, old))))) = fit
      (h, (h1, (h2, (h3, (h4, more)))))

def gap_fits(vs: +List<View>, ms: +List<B.Mask>, j: Nat, +x: Game.Rot, +q: B.R, +fit: Fits(vs, ms)) -> Fits(vs, B.gap(ms, j, x, q, rim(vs, j, x, q))):
  match vs ms j:
    case Nil{} Nil{} j:
      Unit{}
    case Nil{} Con{m, t} j:
      lost_mask(m, t, Fits(Nil{}, B.gap(m <> t, j, x, q, False{})), fit)
    case Con{+v, +r} Nil{} j:
      lost(v, r, Fits(v <> r, B.gap(Nil{}, j, x, q, rim(v <> r, j, x, q))), fit)
    case Con{+v, r} Con{+m, t} 0n:
      slit_fits(v, m, x, q, r, t, fit)
    case Con{+v, +r} Con{+m, +t} 1n++i:
      fits_con(v, m, r, t, B.gap(t, i, x, q, rim(r, i, x, q)), fit, gap_fits(r, t, i, x, q, fits_tail(v, r, m, t, fit)))

def sub_has(ks: +List<B.K>, +ls: +List<B.K>, +k: B.K, +s: M.Yes(B.sub(ks, ls)), h: M.Yes(B.has(ks, k))) -> M.Yes(B.has(ls, k)):
  match ks:
    case Nil{}:
      Empty.absurd(M.Yes(B.has(ls, k)), M.clash(h))
    case Con{+x, +r}:
      or_do(B.same_code(B.code(x), B.code(k)), B.has(r, k), M.Yes(B.has(ls, k)), h,
        e => (%kind_true(x, k, e) : M.Yes(B.has(ls, _))
          M.left(B.has(ls, x), B.sub(r, ls), s)),
        e => sub_has(r, ls, k, M.right(B.has(ls, x), B.sub(r, ls), s), e))

def sub_port_has(ps: +List<B.Port>, +qs: +List<B.Port>, +p: B.Port, +s: M.Yes(B.sub_port(ps, qs)), h: M.Yes(B.has_port(ps, p))) -> M.Yes(B.has_port(qs, p)):
  match ps:
    case Nil{}:
      Empty.absurd(M.Yes(B.has_port(qs, p)), M.clash(h))
    case Con{+x, +r}:
      or_do(Nat.is_eq(B.port_code(x), B.port_code(p)), B.has_port(r, p), M.Yes(B.has_port(qs, p)), h,
        e => (%port_true(x, p, e) : M.Yes(B.has_port(qs, _))
          M.left(B.has_port(qs, x), B.sub_port(r, qs), s)),
        e => sub_port_has(r, qs, p, M.right(B.has_port(qs, x), B.sub_port(r, qs), s), e))

def within_fits(vs: +List<View>, ms: +List<B.Mask>, ns: +List<B.Mask>, +w: M.Yes(B.within(ms, ns)), +fit: Fits(vs, ms)) -> Fits(vs, ns):
  match vs ms ns:
    case Nil{} Nil{} Nil{}:
      Unit{}
    case Nil{} Con{m, t} ns:
      lost_mask(m, t, Fits(Nil{}, ns), fit)
    case Con{+v, +r} Nil{} ns:
      lost(v, r, Fits(v <> r, ns), fit)
    case Nil{} Nil{} Con{B.Mask{k, a, b, c, d}, t}:
      M.clash(w)
    case Con{View{k, e, n, w1, s}, r} Con{B.Mask{ks, a, b, c, d}, t} Nil{}:
      M.clash(w)
    case Con{View{+k, +e, +n, +o, +s}, +r} Con{B.Mask{+ks, +a, +b, +c, +d}, +t} Con{B.Mask{+ls, +f, +m, +v, +u}, +q}:
      (h, (h1, (h2, (h3, (h4, more))))) = fit
      +z5 = B.within(t, q)
      +z4 = B.sub_port(d, u) && z5
      +z3 = B.sub_port(c, v) && z4
      +z2 = B.sub_port(b, m) && z3
      +z1 = B.sub_port(a, f) && z2
      +w1 = M.right(B.sub(ks, ls), z1, w)
      +w2 = M.right(B.sub_port(a, f), z2, w1)
      +w3 = M.right(B.sub_port(b, m), z3, w2)
      +w4 = M.right(B.sub_port(c, v), z4, w3)
      (sub_has(ks, ls, k, M.left(B.sub(ks, ls), z1, w), h), (sub_port_has(a, f, e, M.left(B.sub_port(a, f), z2, w1), h1), (sub_port_has(b, m, n, M.left(B.sub_port(b, m), z3, w2), h2),
        (sub_port_has(c, v, o, M.left(B.sub_port(c, v), z4, w3), h3), (sub_port_has(d, u, s, M.left(B.sub_port(d, u), z5, w4), h4), within_fits(r, t, q, M.right(B.sub_port(d, u), z5, w4), more))))))

def meld_tail(v: View, w: View, -r: +List<View>, m: B.Mask, n: B.Mask, -a: +List<B.Mask>, u: B.Mask, x: B.Mask, b: +List<B.Mask>, p: Fits(v <> w <> r, m <> n <> a), q: Fits(v <> w <> r, u <> x <> b)) -> Fits(v <> w <> r, m <> n <> b):
  match v w m n u x:
    case View{k1, e1, n1, w1, s1} View{k2, e2, n2, w2, s2} B.Mask{ks, a1, b1, c1, d1} B.Mask{ls, a2, b2, c2, d2} B.Mask{us, a3, b3, c3, d3} B.Mask{xs, a4, b4, c4, d4}:
      (h, (h1, (h2, (h3, (h4, (g, (g1, (g2, (g3, (g4, old)))))))))) = p
      (i, (i1, (i2, (i3, (i4, (j, (j1, (j2, (j3, (j4, more)))))))))) = q
      (h, (h1, (h2, (h3, (h4, (g, (g1, (g2, (g3, (g4, more))))))))))

# Tiles 0 and 1 from one box, the others from the other.
def meld_fits(vs: +List<View>, a: +List<B.Mask>, b: +List<B.Mask>, +p: Fits(vs, a), +q: Fits(vs, b)) -> Fits(vs, B.meld(a, b)):
  match vs a b:
    case vs Nil{} b:
      q
    case vs Con{m, Nil{}} b:
      q
    case vs Con{m, Con{n, r}} Nil{}:
      q
    case vs Con{m, Con{n, r}} Con{u, Nil{}}:
      q
    case Nil{} Con{+m, Con{+n, +r}} Con{+u, Con{+x, +s}}:
      lost_mask(m, n <> r, Fits(Nil{}, m <> n <> s), p)
    case Con{+v, Nil{}} Con{+m, Con{+n, +r}} Con{+u, Con{+x, +s}}:
      lost_mask(n, r, Fits([v], m <> n <> s), fits_tail(v, Nil{}, m, n <> r, p))
    case Con{v, Con{w, r1}} Con{m, Con{n, r}} Con{u, Con{x, s}}:
      meld_tail(v, w, r1, m, n, r, u, x, s, p, q)

# ---- What a checked tree says ----

# ---- The other leaves hold for the view too ----

def any_down(vs: +List<View>, ms: +List<B.Mask>, j: Nat, +q: B.Q, +fit: Fits(vs, ms), a: M.Yes(B.any(q, B.kinds(single(vs), j)))) -> M.Yes(B.any(q, B.kinds(ms, j))):
  match vs ms j:
    case Nil{} ms j:
      Empty.absurd(M.Yes(B.any(q, B.kinds(ms, j))), M.clash(a))
    case Con{View{k, e, n, w, s}, r} Nil{} j:
      Empty.absurd(M.Yes(B.any(q, B.kinds(Nil{}, j))), fit)
    case Con{View{+k, e, n, w, s}, r} Con{B.Mask{+ks, x, y, z, u}, t} 0n:
      (h, rest) = fit
      one_any(ks, k, q, h, a)
    case Con{View{k, e, n, w, s}, r} Con{B.Mask{ks, x, y, z, u}, t} 1n+i:
      (h, (h1, (h2, (h3, (h4, more))))) = fit
      any_down(r, t, i, q, more, a)

def met_down(s: B.Side, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +r: Game.Rot, h: M.Yes(B.met(s, single(vs), r))) -> M.Yes(B.met(s, ms, r)):
  match s:
    case B.Rim{}:
      h
    case B.Fire{q}:
      h
    case B.By{+k}:
      any_down(vs, ms, k, B.Meets{B.back(r)}, fit, h)

def led_down(+f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +j: Nat, +r: Game.Rot, h: M.Yes(B.led_by(f, single(vs), j, r))) -> M.Yes(B.led_by(f, ms, j, r)):
  and_map(B.any(B.Faces{r}, B.kinds(single(vs), j)), B.met(B.side(f, j, r), single(vs), r), B.any(B.Faces{r}, B.kinds(ms, j)), B.met(B.side(f, j, r), ms, r), h, e => any_down(vs, ms, j, B.Faces{r}, fit, e), e => met_down(B.side(f, j, r), ms, vs, fit, r, e))

def lone_at(+f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +j: Nat, h: M.Yes(B.lone(f, ms, j))) -> M.Yes(B.lone(f, single(vs), j)):
  and_map(Nat.is_lt(j, 6n), (B.all(B.Loads{}, B.kinds(ms, j)) && Bool.not((B.led_by(f, ms, j, Game.East{}) || (B.led_by(f, ms, j, Game.North{}) || (B.led_by(f, ms, j, Game.West{}) || B.led_by(f, ms, j, Game.South{})))))), Nat.is_lt(j, 6n), (B.all(B.Loads{}, B.kinds(single(vs), j)) && Bool.not((B.led_by(f, single(vs), j, Game.East{}) || (B.led_by(f, single(vs), j, Game.North{}) || (B.led_by(f, single(vs), j, Game.West{}) || B.led_by(f, single(vs), j, Game.South{})))))), h, e => e, e => and_map(B.all(B.Loads{}, B.kinds(ms, j)), Bool.not((B.led_by(f, ms, j, Game.East{}) || (B.led_by(f, ms, j, Game.North{}) || (B.led_by(f, ms, j, Game.West{}) || B.led_by(f, ms, j, Game.South{}))))), B.all(B.Loads{}, B.kinds(single(vs), j)), Bool.not((B.led_by(f, single(vs), j, Game.East{}) || (B.led_by(f, single(vs), j, Game.North{}) || (B.led_by(f, single(vs), j, Game.West{}) || B.led_by(f, single(vs), j, Game.South{}))))), e, e => all_at(vs, ms, j, B.Loads{}, fit, e), e => not_more((B.led_by(f, single(vs), j, Game.East{}) || (B.led_by(f, single(vs), j, Game.North{}) || (B.led_by(f, single(vs), j, Game.West{}) || B.led_by(f, single(vs), j, Game.South{})))), (B.led_by(f, ms, j, Game.East{}) || (B.led_by(f, ms, j, Game.North{}) || (B.led_by(f, ms, j, Game.West{}) || B.led_by(f, ms, j, Game.South{})))), e => or_map(B.led_by(f, single(vs), j, Game.East{}), (B.led_by(f, single(vs), j, Game.North{}) || (B.led_by(f, single(vs), j, Game.West{}) || B.led_by(f, single(vs), j, Game.South{}))), B.led_by(f, ms, j, Game.East{}), (B.led_by(f, ms, j, Game.North{}) || (B.led_by(f, ms, j, Game.West{}) || B.led_by(f, ms, j, Game.South{}))), e, e => led_down(f, ms, vs, fit, j, Game.East{}, e), e => or_map(B.led_by(f, single(vs), j, Game.North{}), (B.led_by(f, single(vs), j, Game.West{}) || B.led_by(f, single(vs), j, Game.South{})), B.led_by(f, ms, j, Game.North{}), (B.led_by(f, ms, j, Game.West{}) || B.led_by(f, ms, j, Game.South{})), e, e => led_down(f, ms, vs, fit, j, Game.North{}, e), e => or_map(B.led_by(f, single(vs), j, Game.West{}), B.led_by(f, single(vs), j, Game.South{}), B.led_by(f, ms, j, Game.West{}), B.led_by(f, ms, j, Game.South{}), e, e => led_down(f, ms, vs, fit, j, Game.West{}, e), e => led_down(f, ms, vs, fit, j, Game.South{}, e)))), e)))

def bit_down(a: Bool, b: Bool, f: M.Yes(a) -> M.Yes(b)) -> M.Yes(Nat.is_le(B.bit(a), B.bit(b))):
  match a b:
    case False{} False{}:
      {==}
    case False{} True{}:
      {==}
    case True{} True{}:
      {==}
    case True{} False{}:
      f({==})

def drains_down(f: +List<B.Sides>, ms: +List<B.Mask>, vs: +List<View>, +fit: Fits(vs, ms), +q: Nat) -> M.Yes(Nat.is_le(B.drains(f, single(vs), q), B.drains(f, ms, q))):
  match f ms vs:
    case Nil{} ms vs:
      {==}
    case Con{+s, +r} +ms Nil{}:
      A.zero_le(B.drains(s <> r, ms, q))
    case Con{s, r} Nil{} Con{v, u}:
      lost(v, u, M.Yes(Nat.is_le(B.drains(s <> r, single(v <> u), q), 0n)), fit)
    case Con{+s, +r} Con{B.Mask{+ks, a, b, c, d}, +t} Con{View{+k, e, n, w, o}, +u}:
      (+h, (h1, (h2, (h3, (h4, more))))) = fit
      A.add_le_add(B.bit(B.by_fire(s, q) && B.any(B.Unls{}, [k])), B.bit(B.by_fire(s, q) && B.any(B.Unls{}, ks)), B.drains(r, single(u), q), B.drains(r, t, q),
        bit_down(B.by_fire(s, q) && B.any(B.Unls{}, [k]), B.by_fire(s, q) && B.any(B.Unls{}, ks), z => and_map(B.by_fire(s, q), B.any(B.Unls{}, [k]), B.by_fire(s, q), B.any(B.Unls{}, ks), z, y => y, y => one_any(ks, k, B.Unls{}, h, y))), drains_down(r, t, u, more, q))

def tap_calm_at(s: B.Side, +f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), h: M.Yes(B.tap_calm(s, f, ms))) -> M.Yes(B.tap_calm(s, f, single(vs))):
  match s:
    case B.Rim{}:
      h
    case B.By{+k}:
      not_more(B.any(B.Trays{}, B.kinds(single(vs), k)), B.any(B.Trays{}, B.kinds(ms, k)), e => any_down(vs, ms, k, B.Trays{}, fit, e), h)
    case B.Fire{+q}:
      A.le_trans(B.drains(f, single(vs), q), B.drains(f, ms, q), 3n, drains_down(f, ms, vs, fit, q), h)

def tap_out_at(+f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +j: Nat, +x: Game.Rot, h: M.Yes(B.tap_out(f, ms, j, x))) -> M.Yes(B.tap_out(f, single(vs), j, x)):
  and_map(B.is_rim(B.side(f, j, x)), B.all_port(B.Outs{}, B.ports(ms, j, x)), B.is_rim(B.side(f, j, x)), B.all_port(B.Outs{}, B.ports(single(vs), j, x)), h, e => e, e => all_port_at(vs, ms, j, x, B.Outs{}, fit, e))

def tapped_at(+f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +j: Nat, h: M.Yes(B.tapped(f, ms, j))) -> M.Yes(B.tapped(f, single(vs), j)):
  and_map(B.all(B.Frees{}, B.kinds(ms, j)), (((B.tap_out(f, ms, j, Game.East{}) || (B.tap_out(f, ms, j, Game.North{}) || (B.tap_out(f, ms, j, Game.West{}) || B.tap_out(f, ms, j, Game.South{})))) && (B.some_fire(B.side(f, j, Game.East{})) || (B.some_fire(B.side(f, j, Game.North{})) || (B.some_fire(B.side(f, j, Game.West{})) || B.some_fire(B.side(f, j, Game.South{})))))) && ((B.calm(f, ms, j, Game.East{}) && B.calm(f, ms, j, Game.North{})) && (B.calm(f, ms, j, Game.West{}) && B.calm(f, ms, j, Game.South{})))), B.all(B.Frees{}, B.kinds(single(vs), j)), (((B.tap_out(f, single(vs), j, Game.East{}) || (B.tap_out(f, single(vs), j, Game.North{}) || (B.tap_out(f, single(vs), j, Game.West{}) || B.tap_out(f, single(vs), j, Game.South{})))) && (B.some_fire(B.side(f, j, Game.East{})) || (B.some_fire(B.side(f, j, Game.North{})) || (B.some_fire(B.side(f, j, Game.West{})) || B.some_fire(B.side(f, j, Game.South{})))))) && ((B.calm(f, single(vs), j, Game.East{}) && B.calm(f, single(vs), j, Game.North{})) && (B.calm(f, single(vs), j, Game.West{}) && B.calm(f, single(vs), j, Game.South{})))), h, e => all_at(vs, ms, j, B.Frees{}, fit, e), e => and_map(((B.tap_out(f, ms, j, Game.East{}) || (B.tap_out(f, ms, j, Game.North{}) || (B.tap_out(f, ms, j, Game.West{}) || B.tap_out(f, ms, j, Game.South{})))) && (B.some_fire(B.side(f, j, Game.East{})) || (B.some_fire(B.side(f, j, Game.North{})) || (B.some_fire(B.side(f, j, Game.West{})) || B.some_fire(B.side(f, j, Game.South{})))))), ((B.calm(f, ms, j, Game.East{}) && B.calm(f, ms, j, Game.North{})) && (B.calm(f, ms, j, Game.West{}) && B.calm(f, ms, j, Game.South{}))), ((B.tap_out(f, single(vs), j, Game.East{}) || (B.tap_out(f, single(vs), j, Game.North{}) || (B.tap_out(f, single(vs), j, Game.West{}) || B.tap_out(f, single(vs), j, Game.South{})))) && (B.some_fire(B.side(f, j, Game.East{})) || (B.some_fire(B.side(f, j, Game.North{})) || (B.some_fire(B.side(f, j, Game.West{})) || B.some_fire(B.side(f, j, Game.South{})))))), ((B.calm(f, single(vs), j, Game.East{}) && B.calm(f, single(vs), j, Game.North{})) && (B.calm(f, single(vs), j, Game.West{}) && B.calm(f, single(vs), j, Game.South{}))), e, e => and_map((B.tap_out(f, ms, j, Game.East{}) || (B.tap_out(f, ms, j, Game.North{}) || (B.tap_out(f, ms, j, Game.West{}) || B.tap_out(f, ms, j, Game.South{})))), (B.some_fire(B.side(f, j, Game.East{})) || (B.some_fire(B.side(f, j, Game.North{})) || (B.some_fire(B.side(f, j, Game.West{})) || B.some_fire(B.side(f, j, Game.South{}))))), (B.tap_out(f, single(vs), j, Game.East{}) || (B.tap_out(f, single(vs), j, Game.North{}) || (B.tap_out(f, single(vs), j, Game.West{}) || B.tap_out(f, single(vs), j, Game.South{})))), (B.some_fire(B.side(f, j, Game.East{})) || (B.some_fire(B.side(f, j, Game.North{})) || (B.some_fire(B.side(f, j, Game.West{})) || B.some_fire(B.side(f, j, Game.South{}))))), e, e => or_map(B.tap_out(f, ms, j, Game.East{}), (B.tap_out(f, ms, j, Game.North{}) || (B.tap_out(f, ms, j, Game.West{}) || B.tap_out(f, ms, j, Game.South{}))), B.tap_out(f, single(vs), j, Game.East{}), (B.tap_out(f, single(vs), j, Game.North{}) || (B.tap_out(f, single(vs), j, Game.West{}) || B.tap_out(f, single(vs), j, Game.South{}))), e, e => tap_out_at(f, ms, vs, fit, j, Game.East{}, e), e => or_map(B.tap_out(f, ms, j, Game.North{}), (B.tap_out(f, ms, j, Game.West{}) || B.tap_out(f, ms, j, Game.South{})), B.tap_out(f, single(vs), j, Game.North{}), (B.tap_out(f, single(vs), j, Game.West{}) || B.tap_out(f, single(vs), j, Game.South{})), e, e => tap_out_at(f, ms, vs, fit, j, Game.North{}, e), e => or_map(B.tap_out(f, ms, j, Game.West{}), B.tap_out(f, ms, j, Game.South{}), B.tap_out(f, single(vs), j, Game.West{}), B.tap_out(f, single(vs), j, Game.South{}), e, e => tap_out_at(f, ms, vs, fit, j, Game.West{}, e), e => tap_out_at(f, ms, vs, fit, j, Game.South{}, e)))), e => or_map(B.some_fire(B.side(f, j, Game.East{})), (B.some_fire(B.side(f, j, Game.North{})) || (B.some_fire(B.side(f, j, Game.West{})) || B.some_fire(B.side(f, j, Game.South{})))), B.some_fire(B.side(f, j, Game.East{})), (B.some_fire(B.side(f, j, Game.North{})) || (B.some_fire(B.side(f, j, Game.West{})) || B.some_fire(B.side(f, j, Game.South{})))), e, e => e, e => or_map(B.some_fire(B.side(f, j, Game.North{})), (B.some_fire(B.side(f, j, Game.West{})) || B.some_fire(B.side(f, j, Game.South{}))), B.some_fire(B.side(f, j, Game.North{})), (B.some_fire(B.side(f, j, Game.West{})) || B.some_fire(B.side(f, j, Game.South{}))), e, e => e, e => or_map(B.some_fire(B.side(f, j, Game.West{})), B.some_fire(B.side(f, j, Game.South{})), B.some_fire(B.side(f, j, Game.West{})), B.some_fire(B.side(f, j, Game.South{})), e, e => e, e => e)))), e => and_map((B.calm(f, ms, j, Game.East{}) && B.calm(f, ms, j, Game.North{})), (B.calm(f, ms, j, Game.West{}) && B.calm(f, ms, j, Game.South{})), (B.calm(f, single(vs), j, Game.East{}) && B.calm(f, single(vs), j, Game.North{})), (B.calm(f, single(vs), j, Game.West{}) && B.calm(f, single(vs), j, Game.South{})), e, e => and_map(B.calm(f, ms, j, Game.East{}), B.calm(f, ms, j, Game.North{}), B.calm(f, single(vs), j, Game.East{}), B.calm(f, single(vs), j, Game.North{}), e, e => tap_calm_at(B.side(f, j, Game.East{}), f, ms, vs, fit, e), e => tap_calm_at(B.side(f, j, Game.North{}), f, ms, vs, fit, e)), e => and_map(B.calm(f, ms, j, Game.West{}), B.calm(f, ms, j, Game.South{}), B.calm(f, single(vs), j, Game.West{}), B.calm(f, single(vs), j, Game.South{}), e, e => tap_calm_at(B.side(f, j, Game.West{}), f, ms, vs, fit, e), e => tap_calm_at(B.side(f, j, Game.South{}), f, ms, vs, fit, e)))))

def dark_at(js: +List<Nat>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), h: M.Yes(B.dark(js, ms))) -> M.Yes(B.dark(js, single(vs))):
  match js:
    case Nil{}:
      h
    case Con{+j, +r}:
      and_map(Bool.not(B.any(B.Dead{}, B.kinds(ms, j))), B.dark(r, ms), Bool.not(B.any(B.Dead{}, B.kinds(single(vs), j))), B.dark(r, single(vs)), h, e => not_more(B.any(B.Dead{}, B.kinds(single(vs), j)), B.any(B.Dead{}, B.kinds(ms, j)), y => any_down(vs, ms, j, B.Dead{}, fit, y), e), e => dark_at(r, ms, vs, fit, e))

# ---- One inlet for coal and one for sand ----

def ins(v: View, +i: B.Item, t: Nat) -> Nat:
  match v:
    case View{k, e, n, w, s}:
      Nat.add(B.bit(B.ask_port(B.Of{i}, e)), Nat.add(B.bit(B.ask_port(B.Of{i}, n)), Nat.add(B.bit(B.ask_port(B.Of{i}, w)), Nat.add(B.bit(B.ask_port(B.Of{i}, s)), t))))

# How many sides of the tiles have an inlet for i.
def inlets(vs: +List<View>, +i: B.Item) -> Nat:
  match vs:
    case Nil{}:
      0n
    case Con{v, r}:
      ins(v, i, inlets(r, i))

def pick4(x: Game.Rot, e: Bool, n: Bool, w: Bool, s: Bool) -> Bool:
  match x:
    case Game.East{}:
      e
    case Game.North{}:
      n
    case Game.West{}:
      w
    case Game.South{}:
      s

def Four(e: Bool, n: Bool, w: Bool, s: Bool, a: Bool, b: Bool, c: Bool, d: Bool) -> Data:
  M.Both({e == a : Bool}, M.Both({n == b : Bool}, M.Both({w == c : Bool}, {s == d : Bool})))

def none4(e: Bool, n: Bool, w: Bool, s: Bool, -t: Nat, h: M.Yes(Nat.is_le(Nat.add(B.bit(e), Nat.add(B.bit(n), Nat.add(B.bit(w), Nat.add(B.bit(s), t)))), 0n))) -> M.Both(Four(e, n, w, s, False{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))):
  match e n w s:
    case False{} False{} False{} False{}:
      (({==}, ({==}, ({==}, {==}))), h)
    case False{} False{} False{} True{}:
      Empty.absurd(M.Both(Four(False{}, False{}, False{}, True{}, False{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case False{} False{} True{} False{}:
      Empty.absurd(M.Both(Four(False{}, False{}, True{}, False{}, False{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case False{} False{} True{} True{}:
      Empty.absurd(M.Both(Four(False{}, False{}, True{}, True{}, False{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case False{} True{} False{} False{}:
      Empty.absurd(M.Both(Four(False{}, True{}, False{}, False{}, False{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case False{} True{} False{} True{}:
      Empty.absurd(M.Both(Four(False{}, True{}, False{}, True{}, False{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case False{} True{} True{} False{}:
      Empty.absurd(M.Both(Four(False{}, True{}, True{}, False{}, False{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case False{} True{} True{} True{}:
      Empty.absurd(M.Both(Four(False{}, True{}, True{}, True{}, False{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case True{} False{} False{} False{}:
      Empty.absurd(M.Both(Four(True{}, False{}, False{}, False{}, False{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case True{} False{} False{} True{}:
      Empty.absurd(M.Both(Four(True{}, False{}, False{}, True{}, False{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case True{} False{} True{} False{}:
      Empty.absurd(M.Both(Four(True{}, False{}, True{}, False{}, False{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case True{} False{} True{} True{}:
      Empty.absurd(M.Both(Four(True{}, False{}, True{}, True{}, False{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case True{} True{} False{} False{}:
      Empty.absurd(M.Both(Four(True{}, True{}, False{}, False{}, False{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case True{} True{} False{} True{}:
      Empty.absurd(M.Both(Four(True{}, True{}, False{}, True{}, False{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case True{} True{} True{} False{}:
      Empty.absurd(M.Both(Four(True{}, True{}, True{}, False{}, False{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case True{} True{} True{} True{}:
      Empty.absurd(M.Both(Four(True{}, True{}, True{}, True{}, False{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))

def one4(x: Game.Rot, e: Bool, n: Bool, w: Bool, s: Bool, -t: Nat, y: M.Yes(pick4(x, e, n, w, s)), h: M.Yes(Nat.is_le(Nat.add(B.bit(e), Nat.add(B.bit(n), Nat.add(B.bit(w), Nat.add(B.bit(s), t)))), 1n))) ->
    M.Both(Four(e, n, w, s, B.rot(x, Game.East{}), B.rot(x, Game.North{}), B.rot(x, Game.West{}), B.rot(x, Game.South{})), M.Yes(Nat.is_le(t, 0n))):
  match x e n w s:
    case Game.East{} False{} False{} False{} False{}:
      Empty.absurd(M.Both(Four(False{}, False{}, False{}, False{}, True{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.East{} False{} False{} False{} True{}:
      Empty.absurd(M.Both(Four(False{}, False{}, False{}, True{}, True{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.East{} False{} False{} True{} False{}:
      Empty.absurd(M.Both(Four(False{}, False{}, True{}, False{}, True{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.East{} False{} False{} True{} True{}:
      Empty.absurd(M.Both(Four(False{}, False{}, True{}, True{}, True{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.East{} False{} True{} False{} False{}:
      Empty.absurd(M.Both(Four(False{}, True{}, False{}, False{}, True{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.East{} False{} True{} False{} True{}:
      Empty.absurd(M.Both(Four(False{}, True{}, False{}, True{}, True{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.East{} False{} True{} True{} False{}:
      Empty.absurd(M.Both(Four(False{}, True{}, True{}, False{}, True{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.East{} False{} True{} True{} True{}:
      Empty.absurd(M.Both(Four(False{}, True{}, True{}, True{}, True{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.East{} True{} False{} False{} False{}:
      (({==}, ({==}, ({==}, {==}))), h)
    case Game.East{} True{} False{} False{} True{}:
      Empty.absurd(M.Both(Four(True{}, False{}, False{}, True{}, True{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case Game.East{} True{} False{} True{} False{}:
      Empty.absurd(M.Both(Four(True{}, False{}, True{}, False{}, True{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case Game.East{} True{} False{} True{} True{}:
      Empty.absurd(M.Both(Four(True{}, False{}, True{}, True{}, True{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case Game.East{} True{} True{} False{} False{}:
      Empty.absurd(M.Both(Four(True{}, True{}, False{}, False{}, True{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case Game.East{} True{} True{} False{} True{}:
      Empty.absurd(M.Both(Four(True{}, True{}, False{}, True{}, True{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case Game.East{} True{} True{} True{} False{}:
      Empty.absurd(M.Both(Four(True{}, True{}, True{}, False{}, True{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case Game.East{} True{} True{} True{} True{}:
      Empty.absurd(M.Both(Four(True{}, True{}, True{}, True{}, True{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case Game.North{} False{} False{} False{} False{}:
      Empty.absurd(M.Both(Four(False{}, False{}, False{}, False{}, False{}, True{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.North{} False{} False{} False{} True{}:
      Empty.absurd(M.Both(Four(False{}, False{}, False{}, True{}, False{}, True{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.North{} False{} False{} True{} False{}:
      Empty.absurd(M.Both(Four(False{}, False{}, True{}, False{}, False{}, True{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.North{} False{} False{} True{} True{}:
      Empty.absurd(M.Both(Four(False{}, False{}, True{}, True{}, False{}, True{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.North{} False{} True{} False{} False{}:
      (({==}, ({==}, ({==}, {==}))), h)
    case Game.North{} False{} True{} False{} True{}:
      Empty.absurd(M.Both(Four(False{}, True{}, False{}, True{}, False{}, True{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case Game.North{} False{} True{} True{} False{}:
      Empty.absurd(M.Both(Four(False{}, True{}, True{}, False{}, False{}, True{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case Game.North{} False{} True{} True{} True{}:
      Empty.absurd(M.Both(Four(False{}, True{}, True{}, True{}, False{}, True{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case Game.North{} True{} False{} False{} False{}:
      Empty.absurd(M.Both(Four(True{}, False{}, False{}, False{}, False{}, True{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.North{} True{} False{} False{} True{}:
      Empty.absurd(M.Both(Four(True{}, False{}, False{}, True{}, False{}, True{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.North{} True{} False{} True{} False{}:
      Empty.absurd(M.Both(Four(True{}, False{}, True{}, False{}, False{}, True{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.North{} True{} False{} True{} True{}:
      Empty.absurd(M.Both(Four(True{}, False{}, True{}, True{}, False{}, True{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.North{} True{} True{} False{} False{}:
      Empty.absurd(M.Both(Four(True{}, True{}, False{}, False{}, False{}, True{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case Game.North{} True{} True{} False{} True{}:
      Empty.absurd(M.Both(Four(True{}, True{}, False{}, True{}, False{}, True{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case Game.North{} True{} True{} True{} False{}:
      Empty.absurd(M.Both(Four(True{}, True{}, True{}, False{}, False{}, True{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case Game.North{} True{} True{} True{} True{}:
      Empty.absurd(M.Both(Four(True{}, True{}, True{}, True{}, False{}, True{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case Game.West{} False{} False{} False{} False{}:
      Empty.absurd(M.Both(Four(False{}, False{}, False{}, False{}, False{}, False{}, True{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.West{} False{} False{} False{} True{}:
      Empty.absurd(M.Both(Four(False{}, False{}, False{}, True{}, False{}, False{}, True{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.West{} False{} False{} True{} False{}:
      (({==}, ({==}, ({==}, {==}))), h)
    case Game.West{} False{} False{} True{} True{}:
      Empty.absurd(M.Both(Four(False{}, False{}, True{}, True{}, False{}, False{}, True{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case Game.West{} False{} True{} False{} False{}:
      Empty.absurd(M.Both(Four(False{}, True{}, False{}, False{}, False{}, False{}, True{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.West{} False{} True{} False{} True{}:
      Empty.absurd(M.Both(Four(False{}, True{}, False{}, True{}, False{}, False{}, True{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.West{} False{} True{} True{} False{}:
      Empty.absurd(M.Both(Four(False{}, True{}, True{}, False{}, False{}, False{}, True{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case Game.West{} False{} True{} True{} True{}:
      Empty.absurd(M.Both(Four(False{}, True{}, True{}, True{}, False{}, False{}, True{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case Game.West{} True{} False{} False{} False{}:
      Empty.absurd(M.Both(Four(True{}, False{}, False{}, False{}, False{}, False{}, True{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.West{} True{} False{} False{} True{}:
      Empty.absurd(M.Both(Four(True{}, False{}, False{}, True{}, False{}, False{}, True{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.West{} True{} False{} True{} False{}:
      Empty.absurd(M.Both(Four(True{}, False{}, True{}, False{}, False{}, False{}, True{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case Game.West{} True{} False{} True{} True{}:
      Empty.absurd(M.Both(Four(True{}, False{}, True{}, True{}, False{}, False{}, True{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case Game.West{} True{} True{} False{} False{}:
      Empty.absurd(M.Both(Four(True{}, True{}, False{}, False{}, False{}, False{}, True{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.West{} True{} True{} False{} True{}:
      Empty.absurd(M.Both(Four(True{}, True{}, False{}, True{}, False{}, False{}, True{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.West{} True{} True{} True{} False{}:
      Empty.absurd(M.Both(Four(True{}, True{}, True{}, False{}, False{}, False{}, True{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case Game.West{} True{} True{} True{} True{}:
      Empty.absurd(M.Both(Four(True{}, True{}, True{}, True{}, False{}, False{}, True{}, False{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case Game.South{} False{} False{} False{} False{}:
      Empty.absurd(M.Both(Four(False{}, False{}, False{}, False{}, False{}, False{}, False{}, True{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.South{} False{} False{} False{} True{}:
      (({==}, ({==}, ({==}, {==}))), h)
    case Game.South{} False{} False{} True{} False{}:
      Empty.absurd(M.Both(Four(False{}, False{}, True{}, False{}, False{}, False{}, False{}, True{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.South{} False{} False{} True{} True{}:
      Empty.absurd(M.Both(Four(False{}, False{}, True{}, True{}, False{}, False{}, False{}, True{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case Game.South{} False{} True{} False{} False{}:
      Empty.absurd(M.Both(Four(False{}, True{}, False{}, False{}, False{}, False{}, False{}, True{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.South{} False{} True{} False{} True{}:
      Empty.absurd(M.Both(Four(False{}, True{}, False{}, True{}, False{}, False{}, False{}, True{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case Game.South{} False{} True{} True{} False{}:
      Empty.absurd(M.Both(Four(False{}, True{}, True{}, False{}, False{}, False{}, False{}, True{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.South{} False{} True{} True{} True{}:
      Empty.absurd(M.Both(Four(False{}, True{}, True{}, True{}, False{}, False{}, False{}, True{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case Game.South{} True{} False{} False{} False{}:
      Empty.absurd(M.Both(Four(True{}, False{}, False{}, False{}, False{}, False{}, False{}, True{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.South{} True{} False{} False{} True{}:
      Empty.absurd(M.Both(Four(True{}, False{}, False{}, True{}, False{}, False{}, False{}, True{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case Game.South{} True{} False{} True{} False{}:
      Empty.absurd(M.Both(Four(True{}, False{}, True{}, False{}, False{}, False{}, False{}, True{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.South{} True{} False{} True{} True{}:
      Empty.absurd(M.Both(Four(True{}, False{}, True{}, True{}, False{}, False{}, False{}, True{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case Game.South{} True{} True{} False{} False{}:
      Empty.absurd(M.Both(Four(True{}, True{}, False{}, False{}, False{}, False{}, False{}, True{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.South{} True{} True{} False{} True{}:
      Empty.absurd(M.Both(Four(True{}, True{}, False{}, True{}, False{}, False{}, False{}, True{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))
    case Game.South{} True{} True{} True{} False{}:
      Empty.absurd(M.Both(Four(True{}, True{}, True{}, False{}, False{}, False{}, False{}, True{}), M.Yes(Nat.is_le(t, 0n))), M.clash(y))
    case Game.South{} True{} True{} True{} True{}:
      Empty.absurd(M.Both(Four(True{}, True{}, True{}, True{}, False{}, False{}, False{}, True{}), M.Yes(Nat.is_le(t, 0n))), M.clash(h))

def slit_by(b: Bool, +ps: +List<B.Port>, +p: B.Port, +i: B.Item, e: {B.ask_port(B.Of{i}, p) == b : Bool}, h: M.Yes(B.has_port(ps, p))) -> M.Yes(B.has_port(B.slit(ps, B.Of{i}, b), p)):
  %e : M.Yes(B.has_port(B.slit(ps, B.Of{i}, _), p))
  slitted(ps, p, B.Of{i}, h)

def Fourth(v: View, +i: B.Item, a: Bool, b: Bool, c: Bool, d: Bool) -> Data:
  match v:
    case View{k, e, n, w, s}:
      Four(B.ask_port(B.Of{i}, e), B.ask_port(B.Of{i}, n), B.ask_port(B.Of{i}, w), B.ask_port(B.Of{i}, s), a, b, c, d)

def picks(v: View, x: Game.Rot, +i: B.Item) -> Bool:
  match v:
    case View{k, e, n, w, s}:
      pick4(x, B.ask_port(B.Of{i}, e), B.ask_port(B.Of{i}, n), B.ask_port(B.Of{i}, w), B.ask_port(B.Of{i}, s))

def slits(v: View, m: B.Mask, +i: B.Item, a: Bool, b: Bool, c: Bool, d: Bool, -r: +List<View>, -t: +List<B.Mask>, -u: +List<B.Mask>, fit: Fits(v <> r, m <> t), h: Fourth(v, i, a, b, c, d), more: Fits(r, u)) -> Fits(v <> r, B.slit4(m, i, a, b, c, d) <> u):
  match v m:
    case View{k, +e, +n, +w, +s} B.Mask{ks, +p, +q, +x, +y}:
      (g, (g1, (g2, (g3, (g4, old))))) = fit
      (h1, (h2, (h3, h4))) = h
      (g, (slit_by(a, p, e, i, h1, g1), (slit_by(b, q, n, i, h2, g2), (slit_by(c, x, w, i, h3, g3), (slit_by(d, y, s, i, h4, g4), more)))))

def clean_4(v: View, +i: B.Item, -t: Nat, h: M.Yes(Nat.is_le(ins(v, i, t), 0n))) -> M.Both(Fourth(v, i, False{}, False{}, False{}, False{}), M.Yes(Nat.is_le(t, 0n))):
  match v:
    case View{k, e, n, w, s}:
      none4(B.ask_port(B.Of{i}, e), B.ask_port(B.Of{i}, n), B.ask_port(B.Of{i}, w), B.ask_port(B.Of{i}, s), t, h)

def fst(-A: Data, -B: Data, h: M.Both(A, B)) -> A:
  match h:
    case (a, b):
      a

def snd(-A: Data, -B: Data, h: M.Both(A, B)) -> B:
  match h:
    case (a, b):
      b

def cleans_fit(vs: +List<View>, ms: +List<B.Mask>, +i: B.Item, +fit: Fits(vs, ms), +h: M.Yes(Nat.is_le(inlets(vs, i), 0n))) -> Fits(vs, B.cleans(ms, i)):
  match vs ms:
    case Nil{} Nil{}:
      Unit{}
    case Nil{} Con{m, t}:
      lost_mask(m, t, Fits(Nil{}, B.cleans(m <> t, i)), fit)
    case Con{+v, +r} Nil{}:
      lost(v, r, Fits(v <> r, Nil{}), fit)
    case Con{+v, +r} Con{+m, +t}:
      slits(v, m, i, False{}, False{}, False{}, False{}, r, t, B.cleans(t, i), fit, fst(Fourth(v, i, False{}, False{}, False{}, False{}), M.Yes(Nat.is_le(inlets(r, i), 0n)), clean_4(v, i, inlets(r, i), h)), cleans_fit(r, t, i, fits_tail(v, r, m, t, fit), snd(Fourth(v, i, False{}, False{}, False{}, False{}), M.Yes(Nat.is_le(inlets(r, i), 0n)), clean_4(v, i, inlets(r, i), h))))

def picked(v: View, x: Game.Rot, +i: B.Item, h: M.Yes(B.ask_port(B.Of{i}, port_in(v, x)))) -> M.Yes(picks(v, x, i)):
  match v x:
    case View{k, e, n, w, s} Game.East{}:
      h
    case View{k, e, n, w, s} Game.North{}:
      h
    case View{k, e, n, w, s} Game.West{}:
      h
    case View{k, e, n, w, s} Game.South{}:
      h

def only_4(v: View, +x: Game.Rot, +i: B.Item, -t: Nat, y: M.Yes(picks(v, x, i)), h: M.Yes(Nat.is_le(ins(v, i, t), 1n))) -> M.Both(Fourth(v, i, B.rot(x, Game.East{}), B.rot(x, Game.North{}), B.rot(x, Game.West{}), B.rot(x, Game.South{})), M.Yes(Nat.is_le(t, 0n))):
  match v:
    case View{k, e, n, w, s}:
      one4(x, B.ask_port(B.Of{i}, e), B.ask_port(B.Of{i}, n), B.ask_port(B.Of{i}, w), B.ask_port(B.Of{i}, s), t, y, h)

# The rest has one, so this tile has none.
def head_none(a: Nat, +t: Nat, one: M.Yes(Nat.is_le(1n, t)), h: M.Yes(Nat.is_le(Nat.add(a, t), 1n))) -> M.Yes(Nat.is_le(a, 0n)):
  match a:
    case 0n:
      {==}
    case 1n+(+k):
      Empty.absurd(M.Yes(Nat.is_le(1n+k, 0n)), A.false_true(A.le_trans(2n, 1n+Nat.add(k, t), 1n, A.le_trans(1n, t, Nat.add(k, t), one, A.le_add_l(k, t)), h)))

def bits_add(e: Bool, n: Bool, w: Bool, s: Bool, -t: Nat) -> {Nat.add(B.bit(e), Nat.add(B.bit(n), Nat.add(B.bit(w), Nat.add(B.bit(s), t)))) == Nat.add(Nat.add(B.bit(e), Nat.add(B.bit(n), Nat.add(B.bit(w), Nat.add(B.bit(s), 0n)))), t) : Nat}:
  match e n w s:
    case False{} False{} False{} False{}:
      {==}
    case False{} False{} False{} True{}:
      {==}
    case False{} False{} True{} False{}:
      {==}
    case False{} False{} True{} True{}:
      {==}
    case False{} True{} False{} False{}:
      {==}
    case False{} True{} False{} True{}:
      {==}
    case False{} True{} True{} False{}:
      {==}
    case False{} True{} True{} True{}:
      {==}
    case True{} False{} False{} False{}:
      {==}
    case True{} False{} False{} True{}:
      {==}
    case True{} False{} True{} False{}:
      {==}
    case True{} False{} True{} True{}:
      {==}
    case True{} True{} False{} False{}:
      {==}
    case True{} True{} False{} True{}:
      {==}
    case True{} True{} True{} False{}:
      {==}
    case True{} True{} True{} True{}:
      {==}

def bits_one(x: Game.Rot, e: Bool, n: Bool, w: Bool, s: Bool, +t: Nat, y: M.Yes(pick4(x, e, n, w, s))) -> M.Yes(Nat.is_le(1n, Nat.add(B.bit(e), Nat.add(B.bit(n), Nat.add(B.bit(w), Nat.add(B.bit(s), t)))))):
  match x e n w s:
    case Game.East{} False{} False{} False{} False{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, t)), M.clash(y))
    case Game.East{} False{} False{} False{} True{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 1n+t)), M.clash(y))
    case Game.East{} False{} False{} True{} False{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 1n+t)), M.clash(y))
    case Game.East{} False{} False{} True{} True{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 2n+t)), M.clash(y))
    case Game.East{} False{} True{} False{} False{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 1n+t)), M.clash(y))
    case Game.East{} False{} True{} False{} True{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 2n+t)), M.clash(y))
    case Game.East{} False{} True{} True{} False{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 2n+t)), M.clash(y))
    case Game.East{} False{} True{} True{} True{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 3n+t)), M.clash(y))
    case Game.East{} True{} False{} False{} False{}:
      A.zero_le(t)
    case Game.East{} True{} False{} False{} True{}:
      A.zero_le(1n+t)
    case Game.East{} True{} False{} True{} False{}:
      A.zero_le(1n+t)
    case Game.East{} True{} False{} True{} True{}:
      A.zero_le(2n+t)
    case Game.East{} True{} True{} False{} False{}:
      A.zero_le(1n+t)
    case Game.East{} True{} True{} False{} True{}:
      A.zero_le(2n+t)
    case Game.East{} True{} True{} True{} False{}:
      A.zero_le(2n+t)
    case Game.East{} True{} True{} True{} True{}:
      A.zero_le(3n+t)
    case Game.North{} False{} False{} False{} False{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, t)), M.clash(y))
    case Game.North{} False{} False{} False{} True{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 1n+t)), M.clash(y))
    case Game.North{} False{} False{} True{} False{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 1n+t)), M.clash(y))
    case Game.North{} False{} False{} True{} True{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 2n+t)), M.clash(y))
    case Game.North{} False{} True{} False{} False{}:
      A.zero_le(t)
    case Game.North{} False{} True{} False{} True{}:
      A.zero_le(1n+t)
    case Game.North{} False{} True{} True{} False{}:
      A.zero_le(1n+t)
    case Game.North{} False{} True{} True{} True{}:
      A.zero_le(2n+t)
    case Game.North{} True{} False{} False{} False{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 1n+t)), M.clash(y))
    case Game.North{} True{} False{} False{} True{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 2n+t)), M.clash(y))
    case Game.North{} True{} False{} True{} False{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 2n+t)), M.clash(y))
    case Game.North{} True{} False{} True{} True{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 3n+t)), M.clash(y))
    case Game.North{} True{} True{} False{} False{}:
      A.zero_le(1n+t)
    case Game.North{} True{} True{} False{} True{}:
      A.zero_le(2n+t)
    case Game.North{} True{} True{} True{} False{}:
      A.zero_le(2n+t)
    case Game.North{} True{} True{} True{} True{}:
      A.zero_le(3n+t)
    case Game.West{} False{} False{} False{} False{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, t)), M.clash(y))
    case Game.West{} False{} False{} False{} True{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 1n+t)), M.clash(y))
    case Game.West{} False{} False{} True{} False{}:
      A.zero_le(t)
    case Game.West{} False{} False{} True{} True{}:
      A.zero_le(1n+t)
    case Game.West{} False{} True{} False{} False{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 1n+t)), M.clash(y))
    case Game.West{} False{} True{} False{} True{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 2n+t)), M.clash(y))
    case Game.West{} False{} True{} True{} False{}:
      A.zero_le(1n+t)
    case Game.West{} False{} True{} True{} True{}:
      A.zero_le(2n+t)
    case Game.West{} True{} False{} False{} False{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 1n+t)), M.clash(y))
    case Game.West{} True{} False{} False{} True{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 2n+t)), M.clash(y))
    case Game.West{} True{} False{} True{} False{}:
      A.zero_le(1n+t)
    case Game.West{} True{} False{} True{} True{}:
      A.zero_le(2n+t)
    case Game.West{} True{} True{} False{} False{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 2n+t)), M.clash(y))
    case Game.West{} True{} True{} False{} True{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 3n+t)), M.clash(y))
    case Game.West{} True{} True{} True{} False{}:
      A.zero_le(2n+t)
    case Game.West{} True{} True{} True{} True{}:
      A.zero_le(3n+t)
    case Game.South{} False{} False{} False{} False{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, t)), M.clash(y))
    case Game.South{} False{} False{} False{} True{}:
      A.zero_le(t)
    case Game.South{} False{} False{} True{} False{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 1n+t)), M.clash(y))
    case Game.South{} False{} False{} True{} True{}:
      A.zero_le(1n+t)
    case Game.South{} False{} True{} False{} False{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 1n+t)), M.clash(y))
    case Game.South{} False{} True{} False{} True{}:
      A.zero_le(1n+t)
    case Game.South{} False{} True{} True{} False{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 2n+t)), M.clash(y))
    case Game.South{} False{} True{} True{} True{}:
      A.zero_le(2n+t)
    case Game.South{} True{} False{} False{} False{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 1n+t)), M.clash(y))
    case Game.South{} True{} False{} False{} True{}:
      A.zero_le(1n+t)
    case Game.South{} True{} False{} True{} False{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 2n+t)), M.clash(y))
    case Game.South{} True{} False{} True{} True{}:
      A.zero_le(2n+t)
    case Game.South{} True{} True{} False{} False{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 2n+t)), M.clash(y))
    case Game.South{} True{} True{} False{} True{}:
      A.zero_le(2n+t)
    case Game.South{} True{} True{} True{} False{}:
      Empty.absurd(M.Yes(Nat.is_le(1n, 3n+t)), M.clash(y))
    case Game.South{} True{} True{} True{} True{}:
      A.zero_le(3n+t)

def ins_add(v: View, +i: B.Item, +t: Nat) -> {ins(v, i, t) == Nat.add(ins(v, i, 0n), t) : Nat}:
  match v:
    case View{k, +e, +n, +w, +s}:
      bits_add(B.ask_port(B.Of{i}, e), B.ask_port(B.Of{i}, n), B.ask_port(B.Of{i}, w), B.ask_port(B.Of{i}, s), t)

def bit_in(v: View, +x: Game.Rot, +i: B.Item, +t: Nat, h: M.Yes(B.ask_port(B.Of{i}, port_in(v, x)))) -> M.Yes(Nat.is_le(1n, ins(v, i, t))):
  match v:
    case View{k, +e, +n, +w, +s}:
      bits_one(x, B.ask_port(B.Of{i}, e), B.ask_port(B.Of{i}, n), B.ask_port(B.Of{i}, w), B.ask_port(B.Of{i}, s), t, picked(View{k, e, n, w, s}, x, i, h))

def some_in(vs: +List<View>, j: Nat, +x: Game.Rot, +i: B.Item, h: M.Yes(rim(vs, j, x, B.Of{i}))) -> M.Yes(Nat.is_le(1n, inlets(vs, i))):
  match vs j:
    case Nil{} j:
      Empty.absurd(M.Yes(False{}), M.clash(h))
    case Con{+v, +r} 0n:
      bit_in(v, x, i, inlets(r, i), h)
    case Con{+v, +r} 1n+k:
      %Equal.sym(Nat, ins(v, i, inlets(r, i)), Nat.add(ins(v, i, 0n), inlets(r, i)), ins_add(v, i, inlets(r, i))) : M.Yes(Nat.is_le(1n, _))
      A.le_trans(1n, inlets(r, i), Nat.add(ins(v, i, 0n), inlets(r, i)), some_in(r, k, x, i, h), A.le_add_l(ins(v, i, 0n), inlets(r, i)))

def rest_one(+v: View, +i: B.Item, +t: Nat, h: M.Yes(Nat.is_le(ins(v, i, t), 1n))) -> M.Yes(Nat.is_le(Nat.add(ins(v, i, 0n), t), 1n)):
  %ins_add(v, i, t) : M.Yes(Nat.is_le(_, 1n))
  h

def sole_fits(vs: +List<View>, ms: +List<B.Mask>, j: Nat, +x: Game.Rot, +i: B.Item, +fit: Fits(vs, ms), +y: M.Yes(rim(vs, j, x, B.Of{i})), +h: M.Yes(Nat.is_le(inlets(vs, i), 1n))) -> Fits(vs, B.sole(ms, j, x, i)):
  match vs ms j:
    case Nil{} Nil{} j:
      Unit{}
    case Nil{} Con{m, t} j:
      lost_mask(m, t, Fits(Nil{}, B.sole(m <> t, j, x, i)), fit)
    case Con{+v, +r} Nil{} j:
      lost(v, r, Fits(v <> r, B.sole(Nil{}, j, x, i)), fit)
    case Con{+v, +r} Con{+m, +t} 0n:
      slits(v, m, i, B.rot(x, Game.East{}), B.rot(x, Game.North{}), B.rot(x, Game.West{}), B.rot(x, Game.South{}), r, t, B.cleans(t, i), fit, fst(Fourth(v, i, B.rot(x, Game.East{}), B.rot(x, Game.North{}), B.rot(x, Game.West{}), B.rot(x, Game.South{})), M.Yes(Nat.is_le(inlets(r, i), 0n)), only_4(v, x, i, inlets(r, i), picked(v, x, i, y), h)), cleans_fit(r, t, i, fits_tail(v, r, m, t, fit), snd(Fourth(v, i, B.rot(x, Game.East{}), B.rot(x, Game.North{}), B.rot(x, Game.West{}), B.rot(x, Game.South{})), M.Yes(Nat.is_le(inlets(r, i), 0n)), only_4(v, x, i, inlets(r, i), picked(v, x, i, y), h))))
    case Con{+v, +r} Con{+m, +t} 1n++k:
      +u = rest_one(v, i, inlets(r, i), h)
      slits(v, m, i, False{}, False{}, False{}, False{}, r, t, B.sole(t, k, x, i), fit, fst(Fourth(v, i, False{}, False{}, False{}, False{}), M.Yes(Nat.is_le(0n, 0n)), clean_4(v, i, 0n, head_none(ins(v, i, 0n), inlets(r, i), some_in(r, k, x, i, y), u))), sole_fits(r, t, k, x, i, fits_tail(v, r, m, t, fit), y, A.le_trans(inlets(r, i), Nat.add(ins(v, i, 0n), inlets(r, i)), 1n, A.le_add_l(ins(v, i, 0n), inlets(r, i)), u)))

# ---- What is known of a view ----

# None of the first n tiles taps or loads towards nothing.
def tame(+f: +List<B.Sides>, +ms: +List<B.Mask>, n: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++k:
      (Bool.not(B.tapped(f, ms, k)) && Bool.not(B.lone(f, ms, k))) && tame(f, ms, k)

def bright(+ls: +List<+List<Nat>>, +ms: +List<B.Mask>, n: Nat) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++k:
      Bool.not(B.dark(B.lamps(ls, k), ms)) && bright(ls, ms, k)

def some(vs: +List<View>) -> Bool:
  match vs:
    case Nil{}:
      False{}
    case Con{v, r}:
      True{}

# ls: for each smelter, the tiles from which a node lights it.
def good(+f: +List<B.Sides>, +ls: +List<+List<Nat>>, +vs: +List<View>) -> Bool:
  some(vs) && ((tame(f, single(vs), 6n) && bright(ls, single(vs), 4n)) && (Nat.is_le(inlets(vs, B.Coal{}), 1n) && Nat.is_le(inlets(vs, B.Sand{}), 1n)))

def below(j: Nat, k: Nat, h: M.Yes(Nat.is_lt(j, 1n+k))) -> M.Yes(Nat.is_eq(j, k)) | M.Yes(Nat.is_lt(j, k)):
  match j k:
    case 0n 0n:
      Inl{{==}}
    case 0n 1n+k:
      Inr{{==}}
    case 1n+j 0n:
      Empty.absurd(M.Yes(False{}) | M.Yes(False{}), none_below(j, h))
    case 1n+j 1n+k:
      below(j, k, h)

def or_near(+j: Nat, +k: Nat, -P: @z:Nat -> Type, h: M.Yes(Nat.is_eq(j, k)) | M.Yes(Nat.is_lt(j, k)), a: P(k), f: M.Yes(Nat.is_lt(j, k)) -> P(j)) -> P(j):
  match h:
    case Inl{e}:
      %Equal.sym(Nat, j, k, nat_true(j, k, e)) : P(_)
      a
    case Inr{l}:
      f(l)

def tame_at(n: Nat, +j: Nat, +f: +List<B.Sides>, +ms: +List<B.Mask>, h: M.Yes(Nat.is_lt(j, n)), +a: M.Yes(tame(f, ms, n))) -> M.Yes(Bool.not(B.tapped(f, ms, j)) && Bool.not(B.lone(f, ms, j))):
  match n:
    case 0n:
      Empty.absurd(M.Yes(Bool.not(B.tapped(f, ms, j)) && Bool.not(B.lone(f, ms, j))), none_below(j, h))
    case 1n++k:
      or_near(j, k, z => M.Yes((Bool.not(B.tapped(f, ms, z)) && Bool.not(B.lone(f, ms, z)))), below(j, k, h), M.left((Bool.not(B.tapped(f, ms, k)) && Bool.not(B.lone(f, ms, k))), tame(f, ms, k), a), l => tame_at(k, j, f, ms, l, M.right((Bool.not(B.tapped(f, ms, k)) && Bool.not(B.lone(f, ms, k))), tame(f, ms, k), a)))

def bright_at(n: Nat, +q: Nat, +ls: +List<+List<Nat>>, +ms: +List<B.Mask>, h: M.Yes(Nat.is_lt(q, n)), +a: M.Yes(bright(ls, ms, n))) -> M.Yes(Bool.not(B.dark(B.lamps(ls, q), ms))):
  match n:
    case 0n:
      Empty.absurd(M.Yes(Bool.not(B.dark(B.lamps(ls, q), ms))), none_below(q, h))
    case 1n++k:
      or_near(q, k, z => M.Yes(Bool.not(B.dark(B.lamps(ls, z), ms))), below(q, k, h), M.left(Bool.not(B.dark(B.lamps(ls, k), ms)), bright(ls, ms, k), a), l => bright_at(k, q, ls, ms, l, M.right(Bool.not(B.dark(B.lamps(ls, k), ms)), bright(ls, ms, k), a)))

def good_some(+f: +List<B.Sides>, +ls: +List<+List<Nat>>, +vs: +List<View>, h: M.Yes(good(f, ls, vs))) -> M.Yes(some(vs)):
  M.left(some(vs), (tame(f, single(vs), 6n) && bright(ls, single(vs), 4n)) && (Nat.is_le(inlets(vs, B.Coal{}), 1n) && Nat.is_le(inlets(vs, B.Sand{}), 1n)), h)

def good_two(+f: +List<B.Sides>, +ls: +List<+List<Nat>>, +vs: +List<View>, h: M.Yes(good(f, ls, vs))) -> M.Yes(tame(f, single(vs), 6n) && bright(ls, single(vs), 4n)):
  M.left(tame(f, single(vs), 6n) && bright(ls, single(vs), 4n), Nat.is_le(inlets(vs, B.Coal{}), 1n) && Nat.is_le(inlets(vs, B.Sand{}), 1n), M.right(some(vs), (tame(f, single(vs), 6n) && bright(ls, single(vs), 4n)) && (Nat.is_le(inlets(vs, B.Coal{}), 1n) && Nat.is_le(inlets(vs, B.Sand{}), 1n)), h))

def good_ends(+f: +List<B.Sides>, +ls: +List<+List<Nat>>, +vs: +List<View>, h: M.Yes(good(f, ls, vs))) -> M.Yes(Nat.is_le(inlets(vs, B.Coal{}), 1n) && Nat.is_le(inlets(vs, B.Sand{}), 1n)):
  M.right(tame(f, single(vs), 6n) && bright(ls, single(vs), 4n), Nat.is_le(inlets(vs, B.Coal{}), 1n) && Nat.is_le(inlets(vs, B.Sand{}), 1n), M.right(some(vs), (tame(f, single(vs), 6n) && bright(ls, single(vs), 4n)) && (Nat.is_le(inlets(vs, B.Coal{}), 1n) && Nat.is_le(inlets(vs, B.Sand{}), 1n)), h))

def good_one(i: B.Item, +f: +List<B.Sides>, +ls: +List<+List<Nat>>, +vs: +List<View>, w: M.Yes(B.raw(i)), h: M.Yes(good(f, ls, vs))) -> M.Yes(Nat.is_le(inlets(vs, i), 1n)):
  match i:
    case B.Coal{}:
      M.left(Nat.is_le(inlets(vs, B.Coal{}), 1n), Nat.is_le(inlets(vs, B.Sand{}), 1n), good_ends(f, ls, vs, h))
    case B.Sand{}:
      M.right(Nat.is_le(inlets(vs, B.Coal{}), 1n), Nat.is_le(inlets(vs, B.Sand{}), 1n), good_ends(f, ls, vs, h))
    case B.Sil{}:
      Empty.absurd(M.Yes(Nat.is_le(inlets(vs, B.Sil{}), 1n)), M.clash(w))

def no_tap(+f: +List<B.Sides>, +ls: +List<+List<Nat>>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +j: Nat, +h: M.Yes(Nat.is_lt(j, 6n) && B.tapped(f, ms, j)), +g: M.Yes(good(f, ls, vs))) -> Empty:
  not_both(B.tapped(f, single(vs), j), tapped_at(f, ms, vs, fit, j, M.right(Nat.is_lt(j, 6n), B.tapped(f, ms, j), h)), M.left(Bool.not(B.tapped(f, single(vs), j)), Bool.not(B.lone(f, single(vs), j)),
    tame_at(6n, j, f, single(vs), M.left(Nat.is_lt(j, 6n), B.tapped(f, ms, j), h), M.left(tame(f, single(vs), 6n), bright(ls, single(vs), 4n), good_two(f, ls, vs, g)))))

def lone_low(+f: +List<B.Sides>, +ms: +List<B.Mask>, +j: Nat, h: M.Yes(B.lone(f, ms, j))) -> M.Yes(Nat.is_lt(j, 6n)):
  M.left(Nat.is_lt(j, 6n), B.all(B.Loads{}, B.kinds(ms, j)) && Bool.not(B.led_by(f, ms, j, Game.East{}) || (B.led_by(f, ms, j, Game.North{}) || (B.led_by(f, ms, j, Game.West{}) || B.led_by(f, ms, j, Game.South{})))), h)

def no_lone(+f: +List<B.Sides>, +ls: +List<+List<Nat>>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +j: Nat, +h: M.Yes(B.lone(f, ms, j)), +g: M.Yes(good(f, ls, vs))) -> Empty:
  not_both(B.lone(f, single(vs), j), lone_at(f, ms, vs, fit, j, h), M.right(Bool.not(B.tapped(f, single(vs), j)), Bool.not(B.lone(f, single(vs), j)),
    tame_at(6n, j, f, single(vs), lone_low(f, ms, j, h), M.left(tame(f, single(vs), 6n), bright(ls, single(vs), 4n), good_two(f, ls, vs, g)))))

def no_dark(+f: +List<B.Sides>, +ls: +List<+List<Nat>>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +q: Nat, +h: M.Yes(Nat.is_lt(q, 4n) && B.dark(B.lamps(ls, q), ms)), +g: M.Yes(good(f, ls, vs))) -> Empty:
  not_both(B.dark(B.lamps(ls, q), single(vs)), dark_at(B.lamps(ls, q), ms, vs, fit, M.right(Nat.is_lt(q, 4n), B.dark(B.lamps(ls, q), ms), h)),
    bright_at(4n, q, ls, single(vs), M.left(Nat.is_lt(q, 4n), B.dark(B.lamps(ls, q), ms), h), M.right(tame(f, single(vs), 6n), bright(ls, single(vs), 4n), good_two(f, ls, vs, g))))

# Smelter q is served with item i, or gets rid of it if it is silicon.
def Served(+f: +List<B.Sides>, +vs: +List<View>, +i: B.Item, +q: Nat) -> Type:
  &xs:+List<B.Stop> -> Walk(xs, B.Oven{q}, i, f, vs)

def Works(+f: +List<B.Sides>, +vs: +List<View>) -> Type:
  @+i:B.Item -> @+q:Nat -> M.Yes(Nat.is_lt(q, 4n)) -> Served(f, vs, i, q)

# Coal or sand goes from an inlet to an outlet: over the stops xs, each step sure, and only over belts, routers, gates,
# sorters with no item set (or none of the three), linked bridges and bridges without a link.
def Leaky(+f: +List<B.Sides>, +vs: +List<View>) -> Type:
  &i:B.Item -> (&xs:+List<B.Stop> -> M.Yes(B.leak(xs, f, single(vs), i)))

def Boxed(+vs: +List<View>, +bs: +List<+List<B.Mask>>) -> Type:
  &n:Nat -> Fits(vs, B.box(bs, n))

def split_with(-X: Type, -Y: Type, -Z: Type, -R: Type, h: X | Y, r: R, f: X -> R -> Z, g: Y -> R -> Z) -> Z:
  match h:
    case Inl{a}:
      f(a, r)
    case Inr{b}:
      g(b, r)

def two_ways(-P: @b:Bool -> Type, b: Bool, h: P(b)) -> P(True{}) | P(False{}):
  match b:
    case True{}:
      Inl{h}
    case False{}:
      Inr{h}

def unserved(+f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<View>, +fit: Fits(vs, ms), +i: B.Item, +q: Nat, e: M.Yes(B.shut_from(i, q, f, ms)), h: Served(f, vs, i, q)) -> Empty:
  (xs, w) = h
  no_walk(xs, B.Oven{q}, i, q, f, ms, vs, fit, e, final_keeps(80n, B.Front{[B.Oven{q}], [B.Oven{q}]}, i, f, ms, B.Oven{q}, or_l(B.same(B.Oven{q}, B.Oven{q}), False{}, stop_same(B.Oven{q}))), w)

def sole_or(b: Bool, +vs: +List<View>, +ms: +List<B.Mask>, +j: Nat, +x: Game.Rot, +i: B.Item, +fit: Fits(vs, ms), +e: {rim(vs, j, x, B.Of{i}) == b : Bool}, +one: M.Yes(Nat.is_le(inlets(vs, i), 1n)), g: Fits(vs, B.gap(ms, j, x, B.Of{i}, b))) -> Fits(vs, B.sole(ms, j, x, i)) | Fits(vs, B.gap(ms, j, x, B.Of{i}, False{})):
  match b:
    case True{}:
      Inl{sole_fits(vs, ms, j, x, i, fit, e, one)}
    case False{}:
      Inr{g}

def check_sound(t: B.Tree, +f: +List<B.Sides>, +ls: +List<+List<Nat>>, +ms: +List<B.Mask>, +bs: +List<+List<B.Mask>>, +vs: +List<View>, +fit: Fits(vs, ms), +e: M.Yes(B.check(t, f, ls, ms, bs)), works: Works(f, vs), +node: M.Yes(good(f, ls, vs))) -> Leaky(f, vs) | Boxed(vs, bs):
  match t:
    case B.Leak{+i, +xs}:
      Inl{(i, (xs, leak_at(xs, f, ms, vs, fit, i, e)))}
    case B.Starve{+i, +q}:
      Empty.absurd(Leaky(f, vs) | Boxed(vs, bs), unserved(f, ms, vs, fit, i, q, M.right(Nat.is_lt(q, 4n), B.shut_from(i, q, f, ms), e), works(i, q, M.left(Nat.is_lt(q, 4n), B.shut_from(i, q, f, ms), e))))
    case B.Tap{+j}:
      Empty.absurd(Leaky(f, vs) | Boxed(vs, bs), no_tap(f, ls, ms, vs, fit, j, e, node))
    case B.Lone{+j}:
      Empty.absurd(Leaky(f, vs) | Boxed(vs, bs), no_lone(f, ls, ms, vs, fit, j, e, node))
    case B.Dark{+q}:
      Empty.absurd(Leaky(f, vs) | Boxed(vs, bs), no_dark(f, ls, ms, vs, fit, q, e, node))
    case B.Rest{+n}:
      Inr{(n, within_fits(vs, ms, B.box(bs, n), e, fit))}
    case B.Cut{+j, +q, +a, +b}:
      split_with(Fits(vs, B.cut(ms, j, q, True{})), Fits(vs, B.cut(ms, j, q, False{})), Leaky(f, vs) | Boxed(vs, bs), Works(f, vs), two_ways(z => Fits(vs, B.cut(ms, j, q, z)), tile(vs, j, q), cut_fits(vs, ms, j, q, fit)), works,
        g => r => check_sound(a, f, ls, B.cut(ms, j, q, True{}), bs, vs, g, M.left(B.check(a, f, ls, B.cut(ms, j, q, True{}), bs), B.check(b, f, ls, B.cut(ms, j, q, False{}), bs), e), r, node),
        g => r => check_sound(b, f, ls, B.cut(ms, j, q, False{}), bs, vs, g, M.right(B.check(a, f, ls, B.cut(ms, j, q, True{}), bs), B.check(b, f, ls, B.cut(ms, j, q, False{}), bs), e), r, node))
    case B.Gap{+j, +x, +q, +a, +b}:
      split_with(Fits(vs, B.gap(ms, j, x, q, True{})), Fits(vs, B.gap(ms, j, x, q, False{})), Leaky(f, vs) | Boxed(vs, bs), Works(f, vs), two_ways(z => Fits(vs, B.gap(ms, j, x, q, z)), rim(vs, j, x, q), gap_fits(vs, ms, j, x, q, fit)), works,
        g => r => check_sound(a, f, ls, B.gap(ms, j, x, q, True{}), bs, vs, g, M.left(B.check(a, f, ls, B.gap(ms, j, x, q, True{}), bs), B.check(b, f, ls, B.gap(ms, j, x, q, False{}), bs), e), r, node),
        g => r => check_sound(b, f, ls, B.gap(ms, j, x, q, False{}), bs, vs, g, M.right(B.check(a, f, ls, B.gap(ms, j, x, q, True{}), bs), B.check(b, f, ls, B.gap(ms, j, x, q, False{}), bs), e), r, node))
    case B.Sole{+j, +x, +i, +a, +b}:
      split_with(Fits(vs, B.sole(ms, j, x, i)), Fits(vs, B.gap(ms, j, x, B.Of{i}, False{})), Leaky(f, vs) | Boxed(vs, bs), Works(f, vs), sole_or(rim(vs, j, x, B.Of{i}), vs, ms, j, x, i, fit, {==}, good_one(i, f, ls, vs, M.left(B.raw(i), B.check(a, f, ls, B.sole(ms, j, x, i), bs) && B.check(b, f, ls, B.gap(ms, j, x, B.Of{i}, False{}), bs), e), node), gap_fits(vs, ms, j, x, B.Of{i}, fit)), works,
        g => r => check_sound(a, f, ls, B.sole(ms, j, x, i), bs, vs, g, M.left(B.check(a, f, ls, B.sole(ms, j, x, i), bs), B.check(b, f, ls, B.gap(ms, j, x, B.Of{i}, False{}), bs), M.right(B.raw(i), B.check(a, f, ls, B.sole(ms, j, x, i), bs) && B.check(b, f, ls, B.gap(ms, j, x, B.Of{i}, False{}), bs), e)), r, node),
        g => r => check_sound(b, f, ls, B.gap(ms, j, x, B.Of{i}, False{}), bs, vs, g, M.right(B.check(a, f, ls, B.sole(ms, j, x, i), bs), B.check(b, f, ls, B.gap(ms, j, x, B.Of{i}, False{}), bs), M.right(B.raw(i), B.check(a, f, ls, B.sole(ms, j, x, i), bs) && B.check(b, f, ls, B.gap(ms, j, x, B.Of{i}, False{}), bs), e)), r, node))

# ---- Three rounds of trees ----

def no_box(vs: +List<View>, -A: Type, node: M.Yes(some(vs)), fit: Fits(vs, Nil{})) -> A:
  match vs:
    case Nil{}:
      Empty.absurd(A, M.clash(node))
    case Con{v, r}:
      lost(v, r, A, fit)

def leaks(+f: +List<B.Sides>, +ls: +List<+List<Nat>>, +vs: +List<View>, +node: M.Yes(good(f, ls, vs)), h: Leaky(f, vs) | Boxed(vs, Nil{})) -> Leaky(f, vs):
  match h:
    case Inl{a}:
      a
    case Inr{(+n, fit)}:
      no_box(vs, Leaky(f, vs), good_some(f, ls, vs, node), fit)

def row_sound(ts: +List<B.Tree>, +f: +List<B.Sides>, +ls: +List<+List<Nat>>, +a: +List<B.Mask>, bs: +List<+List<B.Mask>>, n: Nat, +vs: +List<View>, +fa: Fits(vs, a), +fb: Fits(vs, B.box(bs, n)), +e: M.Yes(B.row(ts, f, ls, a, bs)), works: Works(f, vs), +node: M.Yes(good(f, ls, vs))) -> Leaky(f, vs):
  match ts bs n:
    case ts Nil{} n:
      no_box(vs, Leaky(f, vs), good_some(f, ls, vs, node), fb)
    case Nil{} Con{b, q} n:
      Empty.absurd(Leaky(f, vs), M.clash(e))
    case Con{+t, +r} Con{+b, +q} 0n:
      leaks(f, ls, vs, node, check_sound(t, f, ls, B.meld(a, b), Nil{}, vs, meld_fits(vs, a, b, fa, fb), M.left(B.check(t, f, ls, B.meld(a, b), Nil{}), B.row(r, f, ls, a, q), e), works, node))
    case Con{+t, +r} Con{+b, +q} 1n+m:
      row_sound(r, f, ls, a, q, m, vs, fa, fb, M.right(B.check(t, f, ls, B.meld(a, b), Nil{}), B.row(r, f, ls, a, q), e), works, node)

def rows_sound(tss: +List<+List<B.Tree>>, +f: +List<B.Sides>, +ls: +List<+List<Nat>>, as: +List<+List<B.Mask>>, +bs: +List<+List<B.Mask>>, m: Nat, +n: Nat, +vs: +List<View>, +fa: Fits(vs, B.box(as, m)), +fb: Fits(vs, B.box(bs, n)), +e: M.Yes(B.rows(tss, f, ls, as, bs)), works: Works(f, vs), +node: M.Yes(good(f, ls, vs))) -> Leaky(f, vs):
  match tss as m:
    case tss Nil{} m:
      no_box(vs, Leaky(f, vs), good_some(f, ls, vs, node), fa)
    case Nil{} Con{a, q} m:
      Empty.absurd(Leaky(f, vs), M.clash(e))
    case Con{+ts, +r} Con{+a, +q} 0n:
      row_sound(ts, f, ls, a, bs, n, vs, fa, fb, M.left(B.row(ts, f, ls, a, bs), B.rows(r, f, ls, q, bs), e), works, node)
    case Con{+ts, +r} Con{+a, +q} 1n+k:
      rows_sound(r, f, ls, q, bs, k, n, vs, fa, fb, M.right(B.row(ts, f, ls, a, bs), B.rows(r, f, ls, q, bs), e), works, node)

def last_round(+f: +List<B.Sides>, +ls: +List<+List<Nat>>, +as: +List<+List<B.Mask>>, +bs: +List<+List<B.Mask>>, +tss: +List<+List<B.Tree>>, +vs: +List<View>, +e: M.Yes(B.rows(tss, f, ls, as, bs)), +node: M.Yes(good(f, ls, vs)), works: Works(f, vs), x: Boxed(vs, as), y: Leaky(f, vs) | Boxed(vs, bs)) -> Leaky(f, vs):
  match x y:
    case x Inl{a}:
      a
    case (+m, fa) Inr{(+n, fb)}:
      rows_sound(tss, f, ls, as, bs, m, n, vs, fa, fb, e, works, node)

def next_round(+f: +List<B.Sides>, +ls: +List<+List<Nat>>, +as: +List<+List<B.Mask>>, +bs: +List<+List<B.Mask>>, +tss: +List<+List<B.Tree>>, +vs: +List<View>, +e: M.Yes(B.rows(tss, f, ls, as, bs)), +node: M.Yes(good(f, ls, vs)), works: Works(f, vs), x: Leaky(f, vs) | Boxed(vs, as), y: Leaky(f, vs) | Boxed(vs, bs)) -> Leaky(f, vs):
  match x:
    case Inl{a}:
      a
    case Inr{b}:
      last_round(f, ls, as, bs, tss, vs, e, node, works, b, y)

# A view that serves all four smelters, with a node in reach of each, no tap, no loading conveyor that faces nothing and one
# inlet each for coal and sand, lets coal or sand out. (Its walks are used in three rounds.)
def three_sound(+f: +List<B.Sides>, +ls: +List<+List<Nat>>, +full: +List<B.Mask>, +one: B.Tree, +as: +List<+List<B.Mask>>, +two: B.Tree, +bs: +List<+List<B.Mask>>, +tss: +List<+List<B.Tree>>, +a: M.Yes(B.check(one, f, ls, full, as)), +b: M.Yes(B.check(two, f, ls, full, bs)), +c: M.Yes(B.rows(tss, f, ls, as, bs)),
    +vs: +List<View>, +fit: Fits(vs, full), +node: M.Yes(good(f, ls, vs)), w1: Works(f, vs), w2: Works(f, vs), w3: Works(f, vs)) -> Leaky(f, vs):
  next_round(f, ls, as, bs, tss, vs, c, node, w3, check_sound(one, f, ls, full, as, vs, fit, a, w1, node), check_sound(two, f, ls, full, bs, vs, fit, b, w2, node))

# ---- A large tree in parts (for the printed files) ----

def cut_ok(+j: Nat, +q: B.Q, +a: B.Tree, +b: B.Tree, +f: +List<B.Sides>, +ls: +List<+List<Nat>>, +ms: +List<B.Mask>, +bs: +List<+List<B.Mask>>, +x: +List<B.Mask>, +y: +List<B.Mask>, ex: {x == B.cut(ms, j, q, True{}) : +List<B.Mask>}, ey: {y == B.cut(ms, j, q, False{}) : +List<B.Mask>},
    ha: M.Yes(B.check(a, f, ls, x, bs)), hb: M.Yes(B.check(b, f, ls, y, bs))) -> M.Yes(B.check(B.Cut{j, q, a, b}, f, ls, ms, bs)):
  M.joined(B.check(a, f, ls, B.cut(ms, j, q, True{}), bs), B.check(b, f, ls, B.cut(ms, j, q, False{}), bs), (%ex : M.Yes(B.check(a, f, ls, _, bs))
    ha), (%ey : M.Yes(B.check(b, f, ls, _, bs))
    hb))

def gap_ok(+j: Nat, +r: Game.Rot, +q: B.R, +a: B.Tree, +b: B.Tree, +f: +List<B.Sides>, +ls: +List<+List<Nat>>, +ms: +List<B.Mask>, +bs: +List<+List<B.Mask>>, +x: +List<B.Mask>, +y: +List<B.Mask>, ex: {x == B.gap(ms, j, r, q, True{}) : +List<B.Mask>}, ey: {y == B.gap(ms, j, r, q, False{}) : +List<B.Mask>},
    ha: M.Yes(B.check(a, f, ls, x, bs)), hb: M.Yes(B.check(b, f, ls, y, bs))) -> M.Yes(B.check(B.Gap{j, r, q, a, b}, f, ls, ms, bs)):
  M.joined(B.check(a, f, ls, B.gap(ms, j, r, q, True{}), bs), B.check(b, f, ls, B.gap(ms, j, r, q, False{}), bs), (%ex : M.Yes(B.check(a, f, ls, _, bs))
    ha), (%ey : M.Yes(B.check(b, f, ls, _, bs))
    hb))

def sole_ok(+j: Nat, +r: Game.Rot, +i: B.Item, +a: B.Tree, +b: B.Tree, +f: +List<B.Sides>, +ls: +List<+List<Nat>>, +ms: +List<B.Mask>, +bs: +List<+List<B.Mask>>, +x: +List<B.Mask>, +y: +List<B.Mask>, w: M.Yes(B.raw(i)), ex: {x == B.sole(ms, j, r, i) : +List<B.Mask>}, ey: {y == B.gap(ms, j, r, B.Of{i}, False{}) : +List<B.Mask>},
    ha: M.Yes(B.check(a, f, ls, x, bs)), hb: M.Yes(B.check(b, f, ls, y, bs))) -> M.Yes(B.check(B.Sole{j, r, i, a, b}, f, ls, ms, bs)):
  +c1 = {B.check(a, f, ls, B.sole(ms, j, r, i), bs) : Bool}
  +c2 = {B.check(b, f, ls, B.gap(ms, j, r, B.Of{i}, False{}), bs) : Bool}
  M.joined(B.raw(i), c1 && c2, w, M.joined(c1, c2, (%ex : M.Yes(B.check(a, f, ls, _, bs))
    ha), (%ey : M.Yes(B.check(b, f, ls, _, bs))
    hb)))

def row_ok(+t: B.Tree, +ts: +List<B.Tree>, +f: +List<B.Sides>, +ls: +List<+List<Nat>>, +a: +List<B.Mask>, +b: +List<B.Mask>, +bs: +List<+List<B.Mask>>, +x: +List<B.Mask>, e: {x == B.meld(a, b) : +List<B.Mask>}, h: M.Yes(B.check(t, f, ls, x, Nil{})), r: M.Yes(B.row(ts, f, ls, a, bs))) -> M.Yes(B.row(t <> ts, f, ls, a, b <> bs)):
  M.joined(B.check(t, f, ls, B.meld(a, b), Nil{}), B.row(ts, f, ls, a, bs), (%e : M.Yes(B.check(t, f, ls, _, Nil{}))
    h), r)

def rows_ok(+ts: +List<B.Tree>, +tss: +List<+List<B.Tree>>, +f: +List<B.Sides>, +ls: +List<+List<Nat>>, +a: +List<B.Mask>, +as: +List<+List<B.Mask>>, +bs: +List<+List<B.Mask>>, h: M.Yes(B.row(ts, f, ls, a, bs)), r: M.Yes(B.rows(tss, f, ls, as, bs))) -> M.Yes(B.rows(ts <> tss, f, ls, a <> as, bs)):
  M.joined(B.row(ts, f, ls, a, bs), B.rows(tss, f, ls, as, bs), h, r)
