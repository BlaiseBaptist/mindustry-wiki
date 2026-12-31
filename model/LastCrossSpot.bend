import Base
import ./Arith.bend as A
import ./Chain.bend as C
import ./Game.bend as Game
import ./LastPlace.bend as G
import ./LastRim.bend as D
import ./LastSeat.bend as Se
import ./LastShape.bend as N
import ./Machine.bend as M
import ./Ports.bend as P

# Where the other inlet can be, when something of it stands on or beside the phase conveyor outside a crossed inlet: in the ten
# shapes only at six pairs of tiles, or both at one port.

# ---- Spots outside, as steps from the site's zero ----

def ax(s: Game.Rot, g: C.Gap) -> Nat:
  match s:
    case Game.East{}:
      Nat.add(C.gap(g), 4n)
    case Game.North{}:
      4n
    case Game.West{}:
      Nat.sub(4n, C.gap(g))
    case Game.South{}:
      4n

def ay(s: Game.Rot, g: C.Gap) -> Nat:
  match s:
    case Game.East{}:
      4n
    case Game.North{}:
      Nat.add(C.gap(g), 4n)
    case Game.West{}:
      4n
    case Game.South{}:
      Nat.sub(4n, C.gap(g))

def bx(n: Nat, o: Maybe<&2, Game.Rot>) -> Nat:
  match o:
    case Some{Game.East{}}:
      1n+n
    case Some{Game.West{}}:
      A.pred(n)
    case z:
      n

def by(n: Nat, o: Maybe<&2, Game.Rot>) -> Nat:
  match o:
    case Some{Game.North{}}:
      1n+n
    case Some{Game.South{}}:
      A.pred(n)
    case z:
      n

def spot_is(s: Game.Rot, g: C.Gap, +x: Nat, +y: Nat) -> {C.spot_out(x, y, s, g) == Game.Link{Nat.add(ax(s, g), x), Nat.add(ay(s, g), y)} : Game.Link}:
  match s g:
    case Game.East{} C.G1{}:
      {==}
    case Game.East{} C.G2{}:
      {==}
    case Game.East{} C.G3{}:
      {==}
    case Game.North{} C.G1{}:
      {==}
    case Game.North{} C.G2{}:
      {==}
    case Game.North{} C.G3{}:
      {==}
    case Game.West{} C.G1{}:
      {==}
    case Game.West{} C.G2{}:
      {==}
    case Game.West{} C.G3{}:
      {==}
    case Game.South{} C.G1{}:
      {==}
    case Game.South{} C.G2{}:
      {==}
    case Game.South{} C.G3{}:
      {==}

def step_is(s: Game.Rot, o: Game.Rot, +x: Nat, +y: Nat) -> {C.step_link(C.spot_out(x, y, s, C.G2{}), o) == Game.Link{Nat.add(bx(ax(s, C.G2{}), Some{o}), x), Nat.add(by(ay(s, C.G2{}), Some{o}), y)} : Game.Link}:
  match s o:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      {==}
    case Game.East{} Game.West{}:
      {==}
    case Game.East{} Game.South{}:
      {==}
    case Game.North{} Game.East{}:
      {==}
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      {==}
    case Game.North{} Game.South{}:
      {==}
    case Game.West{} Game.East{}:
      {==}
    case Game.West{} Game.North{}:
      {==}
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      {==}
    case Game.South{} Game.East{}:
      {==}
    case Game.South{} Game.North{}:
      {==}
    case Game.South{} Game.West{}:
      {==}
    case Game.South{} Game.South{}:
      {==}

def link_x(l: Game.Link) -> Nat:
  match l:
    case Game.Link{x, y}:
      x

def link_y(l: Game.Link) -> Nat:
  match l:
    case Game.Link{x, y}:
      y

# ---- Spots of two inlets as cells of the frame ----

def back_eq(+a: Nat, +x: Nat, +lx: Nat, +i: Nat, +ex: {1n+x == Nat.add(lx, i) : Nat}) -> {Nat.add(lx, Nat.add(a, i)) == Nat.add(a, 1n+x) : Nat}:
  %Equal.sym(Nat, 1n+x, Nat.add(lx, i), ex) : {Nat.add(lx, Nat.add(a, i)) == Nat.add(a, _) : Nat}
  A.add_left_comm(lx, a, i)

def up_eq(+a: Nat, +b: Nat, +x: Nat, +x2: Nat, +e: {Nat.add(a, x) == Nat.add(b, x2) : Nat}) -> {Nat.add(a, 1n+x) == Nat.add(b, 1n+x2) : Nat}:
  %Equal.sym(Nat, Nat.add(a, 1n+x), 1n+Nat.add(a, x), A.add_succ(a, x)) : {_ == Nat.add(b, 1n+x2) : Nat}
  %Equal.sym(Nat, Nat.add(b, 1n+x2), 1n+Nat.add(b, x2), A.add_succ(b, x2)) : {1n+Nat.add(a, x) == _ : Nat}
  %e : {1n+Nat.add(a, x) == 1n+_ : Nat}
  {==}

# ---- The table ----

# (1+x) = lx+i and (1+x2) = lx+i2.
def cells_eq(+a: Nat, +b: Nat, +x: Nat, +x2: Nat, +lx: Nat, +i: Nat, +i2: Nat, +e: {Nat.add(a, x) == Nat.add(b, x2) : Nat}, +ex: {1n+x == Nat.add(lx, i) : Nat}, +ex2: {1n+x2 == Nat.add(lx, i2) : Nat}) -> {Nat.add(a, i) == Nat.add(b, i2) : Nat}:
  A.add_cancel_l(lx, Nat.add(a, i), Nat.add(b, i2), Equal.trans(Nat, Nat.add(lx, Nat.add(a, i)), Nat.add(a, 1n+x), Nat.add(lx, Nat.add(b, i2)), back_eq(a, x, lx, i, ex),
    Equal.trans(Nat, Nat.add(a, 1n+x), Nat.add(b, 1n+x2), Nat.add(lx, Nat.add(b, i2)), up_eq(a, b, x, x2, e), Equal.sym(Nat, Nat.add(lx, Nat.add(b, i2)), Nat.add(b, 1n+x2), back_eq(b, x2, lx, i2, ex2)))))

def meets(o: Maybe<&2, Game.Rot>, +s: Game.Rot, +i: Nat, +j: Nat, +g: C.Gap, +r: Game.Rot, +i2: Nat, +j2: Nat) -> Bool:
  +p = o
  Nat.is_eq(Nat.add(bx(ax(s, C.G2{}), p), i), Nat.add(ax(r, g), i2)) && Nat.is_eq(Nat.add(by(ay(s, C.G2{}), p), j), Nat.add(ay(r, g), j2))

type Six is Data:
  A45{}
  A54{}
  B24{}
  B42{}
  B35{}
  B53{}

def first(k: Six) -> Nat:
  match k:
    case A45{}:
      4n
    case A54{}:
      5n
    case B24{}:
      2n
    case B42{}:
      4n
    case B35{}:
      3n
    case B53{}:
      5n

def other(k: Six) -> Nat:
  match k:
    case A45{}:
      5n
    case A54{}:
      4n
    case B24{}:
      4n
    case B42{}:
      2n
    case B35{}:
      5n
    case B53{}:
      3n

def side(k: Six) -> Game.Rot:
  match k:
    case A45{}:
      Game.East{}
    case A54{}:
      Game.East{}
    case B24{}:
      Game.South{}
    case B42{}:
      Game.South{}
    case B35{}:
      Game.North{}
    case B53{}:
      Game.North{}

def is_a(t: N.Ten) -> Bool:
  match t:
    case N.ASwap{}:
      True{}
    case N.ASpin{}:
      True{}
    case N.ASame{}:
      True{}
    case N.AFlip{}:
      True{}
    case z:
      False{}

def is_b(t: N.Ten) -> Bool:
  match t:
    case N.BSwap{}:
      True{}
    case N.BSpin{}:
      True{}
    case N.BSame{}:
      True{}
    case N.BFlip{}:
      True{}
    case z:
      False{}

# Whether the shape has the strip of the pair.
def fits(k: Six, t: N.Ten) -> Bool:
  match k:
    case A45{}:
      is_a(t)
    case A54{}:
      is_a(t)
    case z:
      is_b(t)

def one_no(js: +List<Nat>, +n: Nat) -> Bool:
  match js:
    case Con{j, Nil{}}:
      Nat.is_eq(j, n)
    case z:
      False{}

def is_pair(+k: Six, +t: N.Ten, +js: +List<Nat>, +ks: +List<Nat>, +s: Game.Rot, +r: Game.Rot) -> Bool:
  fits(k, t) && (one_no(js, first(k)) && (one_no(ks, other(k)) && (P.same_rot(s, side(k)) && P.same_rot(r, side(k)))))

def is_six(+t: N.Ten, +js: +List<Nat>, +ks: +List<Nat>, +s: Game.Rot, +r: Game.Rot) -> Bool:
  is_pair(A45{}, t, js, ks, s, r) || (is_pair(A54{}, t, js, ks, s, r) || (is_pair(B24{}, t, js, ks, s, r) || (is_pair(B42{}, t, js, ks, s, r) || (is_pair(B35{}, t, js, ks, s, r) || is_pair(B53{}, t, js, ks, s, r)))))

def Six_at(+t: N.Ten, +js: +List<Nat>, +ks: +List<Nat>, +s: Game.Rot, +r: Game.Rot) -> Type:
  &k:Six -> M.Yes(is_pair(k, t, js, ks, s, r))

def six_of(+t: N.Ten, +js: +List<Nat>, +ks: +List<Nat>, +s: Game.Rot, +r: Game.Rot, +h: M.Yes(is_six(t, js, ks, s, r))) -> Six_at(t, js, ks, s, r):
  +a = is_pair(A45{}, t, js, ks, s, r)
  +b = is_pair(A54{}, t, js, ks, s, r)
  +c = is_pair(B24{}, t, js, ks, s, r)
  +d = is_pair(B42{}, t, js, ks, s, r)
  +e = is_pair(B35{}, t, js, ks, s, r)
  +f = is_pair(B53{}, t, js, ks, s, r)
  C.or_do(a, b || (c || (d || (e || f))), Six_at(t, js, ks, s, r), h, +z => (A45{}, z), +h1 => C.or_do(b, c || (d || (e || f)), Six_at(t, js, ks, s, r), h1, +z => (A54{}, z), +h2 => C.or_do(c, d || (e || f), Six_at(t, js, ks, s, r), h2, +z => (B24{}, z), +h3 =>
    C.or_do(d, e || f, Six_at(t, js, ks, s, r), h3, +z => (B42{}, z), +h4 => C.or_do(e, f, Six_at(t, js, ks, s, r), h4, +z => (B35{}, z), +z => (B53{}, z))))))

def one_both(js: +List<Nat>, +ks: +List<Nat>) -> Bool:
  match js:
    case Con{+j, Nil{}}:
      one_no(ks, j)
    case z:
      False{}

# Two ports that meet are one port, or one of the six pairs.
def said(+t: N.Ten, +i: Nat, +j: Nat, +js: +List<Nat>, +s: Game.Rot, +i2: Nat, +j2: Nat, +ks: +List<Nat>, +r: Game.Rot) -> Bool:
  (one_both(js, ks) && P.same_rot(s, r)) || is_six(t, js, ks, G.tn(G.turn_of(N.frame(t)), s), G.tn(G.turn_of(N.frame(t)), r))

def imp(a: Bool, b: Bool) -> Bool:
  match a:
    case True{}:
      b
    case False{}:
      True{}

def get(a: Bool, -b: Bool, +h: M.Yes(imp(a, b)), +y: M.Yes(a)) -> M.Yes(b):
  match a:
    case True{}:
      h
    case False{}:
      Empty.absurd(M.Yes(b), M.clash(y))

def five(+f: Bool, +s: Game.Rot, +i: Nat, +j: Nat, +g: C.Gap, +r: Game.Rot, +i2: Nat, +j2: Nat) -> Bool:
  imp(meets(None{}, s, i, j, g, r, i2, j2), f) && (imp(meets(Some{Game.East{}}, s, i, j, g, r, i2, j2), f) && (imp(meets(Some{Game.North{}}, s, i, j, g, r, i2, j2), f) && (imp(meets(Some{Game.West{}}, s, i, j, g, r, i2, j2), f) && imp(meets(Some{Game.South{}}, s, i, j, g, r, i2, j2), f))))

def five_at(o: Maybe<&2, Game.Rot>, +f: Bool, +s: Game.Rot, +i: Nat, +j: Nat, +g: C.Gap, +r: Game.Rot, +i2: Nat, +j2: Nat, +h: M.Yes(five(f, s, i, j, g, r, i2, j2)), +y: M.Yes(meets(o, s, i, j, g, r, i2, j2))) -> M.Yes(f):
  match o:
    case None{}:
      get(meets(None{}, s, i, j, g, r, i2, j2), f, M.left(imp(meets(None{}, s, i, j, g, r, i2, j2), f), imp(meets(Some{Game.East{}}, s, i, j, g, r, i2, j2), f) && (imp(meets(Some{Game.North{}}, s, i, j, g, r, i2, j2), f) && (imp(meets(Some{Game.West{}}, s, i, j, g, r, i2, j2), f) && imp(meets(Some{Game.South{}}, s, i, j, g, r, i2, j2), f))), h), y)
    case Some{Game.East{}}:
      get(meets(Some{Game.East{}}, s, i, j, g, r, i2, j2), f, M.left(imp(meets(Some{Game.East{}}, s, i, j, g, r, i2, j2), f), imp(meets(Some{Game.North{}}, s, i, j, g, r, i2, j2), f) && (imp(meets(Some{Game.West{}}, s, i, j, g, r, i2, j2), f) && imp(meets(Some{Game.South{}}, s, i, j, g, r, i2, j2), f)), M.right(imp(meets(None{}, s, i, j, g, r, i2, j2), f), imp(meets(Some{Game.East{}}, s, i, j, g, r, i2, j2), f) && (imp(meets(Some{Game.North{}}, s, i, j, g, r, i2, j2), f) && (imp(meets(Some{Game.West{}}, s, i, j, g, r, i2, j2), f) && imp(meets(Some{Game.South{}}, s, i, j, g, r, i2, j2), f))), h)), y)
    case Some{Game.North{}}:
      get(meets(Some{Game.North{}}, s, i, j, g, r, i2, j2), f, M.left(imp(meets(Some{Game.North{}}, s, i, j, g, r, i2, j2), f), imp(meets(Some{Game.West{}}, s, i, j, g, r, i2, j2), f) && imp(meets(Some{Game.South{}}, s, i, j, g, r, i2, j2), f), M.right(imp(meets(Some{Game.East{}}, s, i, j, g, r, i2, j2), f), imp(meets(Some{Game.North{}}, s, i, j, g, r, i2, j2), f) && (imp(meets(Some{Game.West{}}, s, i, j, g, r, i2, j2), f) && imp(meets(Some{Game.South{}}, s, i, j, g, r, i2, j2), f)), M.right(imp(meets(None{}, s, i, j, g, r, i2, j2), f), imp(meets(Some{Game.East{}}, s, i, j, g, r, i2, j2), f) && (imp(meets(Some{Game.North{}}, s, i, j, g, r, i2, j2), f) && (imp(meets(Some{Game.West{}}, s, i, j, g, r, i2, j2), f) && imp(meets(Some{Game.South{}}, s, i, j, g, r, i2, j2), f))), h))), y)
    case Some{Game.West{}}:
      get(meets(Some{Game.West{}}, s, i, j, g, r, i2, j2), f, M.left(imp(meets(Some{Game.West{}}, s, i, j, g, r, i2, j2), f), imp(meets(Some{Game.South{}}, s, i, j, g, r, i2, j2), f), M.right(imp(meets(Some{Game.North{}}, s, i, j, g, r, i2, j2), f), imp(meets(Some{Game.West{}}, s, i, j, g, r, i2, j2), f) && imp(meets(Some{Game.South{}}, s, i, j, g, r, i2, j2), f), M.right(imp(meets(Some{Game.East{}}, s, i, j, g, r, i2, j2), f), imp(meets(Some{Game.North{}}, s, i, j, g, r, i2, j2), f) && (imp(meets(Some{Game.West{}}, s, i, j, g, r, i2, j2), f) && imp(meets(Some{Game.South{}}, s, i, j, g, r, i2, j2), f)), M.right(imp(meets(None{}, s, i, j, g, r, i2, j2), f), imp(meets(Some{Game.East{}}, s, i, j, g, r, i2, j2), f) && (imp(meets(Some{Game.North{}}, s, i, j, g, r, i2, j2), f) && (imp(meets(Some{Game.West{}}, s, i, j, g, r, i2, j2), f) && imp(meets(Some{Game.South{}}, s, i, j, g, r, i2, j2), f))), h)))), y)
    case Some{Game.South{}}:
      get(meets(Some{Game.South{}}, s, i, j, g, r, i2, j2), f, M.right(imp(meets(Some{Game.West{}}, s, i, j, g, r, i2, j2), f), imp(meets(Some{Game.South{}}, s, i, j, g, r, i2, j2), f), M.right(imp(meets(Some{Game.North{}}, s, i, j, g, r, i2, j2), f), imp(meets(Some{Game.West{}}, s, i, j, g, r, i2, j2), f) && imp(meets(Some{Game.South{}}, s, i, j, g, r, i2, j2), f), M.right(imp(meets(Some{Game.East{}}, s, i, j, g, r, i2, j2), f), imp(meets(Some{Game.North{}}, s, i, j, g, r, i2, j2), f) && (imp(meets(Some{Game.West{}}, s, i, j, g, r, i2, j2), f) && imp(meets(Some{Game.South{}}, s, i, j, g, r, i2, j2), f)), M.right(imp(meets(None{}, s, i, j, g, r, i2, j2), f), imp(meets(Some{Game.East{}}, s, i, j, g, r, i2, j2), f) && (imp(meets(Some{Game.North{}}, s, i, j, g, r, i2, j2), f) && (imp(meets(Some{Game.West{}}, s, i, j, g, r, i2, j2), f) && imp(meets(Some{Game.South{}}, s, i, j, g, r, i2, j2), f))), h)))), y)

def gaps(+f: Bool, +s: Game.Rot, +i: Nat, +j: Nat, +r: Game.Rot, +i2: Nat, +j2: Nat) -> Bool:
  five(f, s, i, j, C.G1{}, r, i2, j2) && (five(f, s, i, j, C.G2{}, r, i2, j2) && five(f, s, i, j, C.G3{}, r, i2, j2))

def gaps_at(g: C.Gap, +f: Bool, +s: Game.Rot, +i: Nat, +j: Nat, +r: Game.Rot, +i2: Nat, +j2: Nat, +h: M.Yes(gaps(f, s, i, j, r, i2, j2))) -> M.Yes(five(f, s, i, j, g, r, i2, j2)):
  match g:
    case C.G1{}:
      M.left(five(f, s, i, j, C.G1{}, r, i2, j2), five(f, s, i, j, C.G2{}, r, i2, j2) && five(f, s, i, j, C.G3{}, r, i2, j2), h)
    case C.G2{}:
      M.left(five(f, s, i, j, C.G2{}, r, i2, j2), five(f, s, i, j, C.G3{}, r, i2, j2), M.right(five(f, s, i, j, C.G1{}, r, i2, j2), five(f, s, i, j, C.G2{}, r, i2, j2) && five(f, s, i, j, C.G3{}, r, i2, j2), h))
    case C.G3{}:
      M.right(five(f, s, i, j, C.G2{}, r, i2, j2), five(f, s, i, j, C.G3{}, r, i2, j2), M.right(five(f, s, i, j, C.G1{}, r, i2, j2), five(f, s, i, j, C.G2{}, r, i2, j2) && five(f, s, i, j, C.G3{}, r, i2, j2), h))

def turns(+t: N.Ten, +w: Nat, +h: Nat, +i: Nat, +j: Nat, +js: +List<Nat>, +s: Game.Rot, +i2: Nat, +j2: Nat, +ks: +List<Nat>) -> Bool:
  imp(D.edge(w, h, G.Cell{i2, j2}, Game.East{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.East{}), s, i, j, Game.East{}, i2, j2)) && (imp(D.edge(w, h, G.Cell{i2, j2}, Game.North{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.North{}), s, i, j, Game.North{}, i2, j2)) && (imp(D.edge(w, h, G.Cell{i2, j2}, Game.West{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.West{}), s, i, j, Game.West{}, i2, j2)) && imp(D.edge(w, h, G.Cell{i2, j2}, Game.South{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.South{}), s, i, j, Game.South{}, i2, j2))))

def turns_at(r: Game.Rot, +t: N.Ten, +w: Nat, +h: Nat, +i: Nat, +j: Nat, +js: +List<Nat>, +s: Game.Rot, +i2: Nat, +j2: Nat, +ks: +List<Nat>, +y: M.Yes(turns(t, w, h, i, j, js, s, i2, j2, ks))) -> M.Yes(imp(D.edge(w, h, G.Cell{i2, j2}, r), gaps(said(t, i, j, js, s, i2, j2, ks, r), s, i, j, r, i2, j2))):
  match r:
    case Game.East{}:
      M.left(imp(D.edge(w, h, G.Cell{i2, j2}, Game.East{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.East{}), s, i, j, Game.East{}, i2, j2)), imp(D.edge(w, h, G.Cell{i2, j2}, Game.North{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.North{}), s, i, j, Game.North{}, i2, j2)) && (imp(D.edge(w, h, G.Cell{i2, j2}, Game.West{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.West{}), s, i, j, Game.West{}, i2, j2)) && imp(D.edge(w, h, G.Cell{i2, j2}, Game.South{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.South{}), s, i, j, Game.South{}, i2, j2))), y)
    case Game.North{}:
      M.left(imp(D.edge(w, h, G.Cell{i2, j2}, Game.North{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.North{}), s, i, j, Game.North{}, i2, j2)), imp(D.edge(w, h, G.Cell{i2, j2}, Game.West{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.West{}), s, i, j, Game.West{}, i2, j2)) && imp(D.edge(w, h, G.Cell{i2, j2}, Game.South{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.South{}), s, i, j, Game.South{}, i2, j2)), M.right(imp(D.edge(w, h, G.Cell{i2, j2}, Game.East{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.East{}), s, i, j, Game.East{}, i2, j2)), imp(D.edge(w, h, G.Cell{i2, j2}, Game.North{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.North{}), s, i, j, Game.North{}, i2, j2)) && (imp(D.edge(w, h, G.Cell{i2, j2}, Game.West{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.West{}), s, i, j, Game.West{}, i2, j2)) && imp(D.edge(w, h, G.Cell{i2, j2}, Game.South{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.South{}), s, i, j, Game.South{}, i2, j2))), y))
    case Game.West{}:
      M.left(imp(D.edge(w, h, G.Cell{i2, j2}, Game.West{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.West{}), s, i, j, Game.West{}, i2, j2)), imp(D.edge(w, h, G.Cell{i2, j2}, Game.South{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.South{}), s, i, j, Game.South{}, i2, j2)), M.right(imp(D.edge(w, h, G.Cell{i2, j2}, Game.North{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.North{}), s, i, j, Game.North{}, i2, j2)), imp(D.edge(w, h, G.Cell{i2, j2}, Game.West{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.West{}), s, i, j, Game.West{}, i2, j2)) && imp(D.edge(w, h, G.Cell{i2, j2}, Game.South{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.South{}), s, i, j, Game.South{}, i2, j2)), M.right(imp(D.edge(w, h, G.Cell{i2, j2}, Game.East{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.East{}), s, i, j, Game.East{}, i2, j2)), imp(D.edge(w, h, G.Cell{i2, j2}, Game.North{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.North{}), s, i, j, Game.North{}, i2, j2)) && (imp(D.edge(w, h, G.Cell{i2, j2}, Game.West{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.West{}), s, i, j, Game.West{}, i2, j2)) && imp(D.edge(w, h, G.Cell{i2, j2}, Game.South{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.South{}), s, i, j, Game.South{}, i2, j2))), y)))
    case Game.South{}:
      M.right(imp(D.edge(w, h, G.Cell{i2, j2}, Game.West{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.West{}), s, i, j, Game.West{}, i2, j2)), imp(D.edge(w, h, G.Cell{i2, j2}, Game.South{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.South{}), s, i, j, Game.South{}, i2, j2)), M.right(imp(D.edge(w, h, G.Cell{i2, j2}, Game.North{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.North{}), s, i, j, Game.North{}, i2, j2)), imp(D.edge(w, h, G.Cell{i2, j2}, Game.West{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.West{}), s, i, j, Game.West{}, i2, j2)) && imp(D.edge(w, h, G.Cell{i2, j2}, Game.South{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.South{}), s, i, j, Game.South{}, i2, j2)), M.right(imp(D.edge(w, h, G.Cell{i2, j2}, Game.East{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.East{}), s, i, j, Game.East{}, i2, j2)), imp(D.edge(w, h, G.Cell{i2, j2}, Game.North{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.North{}), s, i, j, Game.North{}, i2, j2)) && (imp(D.edge(w, h, G.Cell{i2, j2}, Game.West{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.West{}), s, i, j, Game.West{}, i2, j2)) && imp(D.edge(w, h, G.Cell{i2, j2}, Game.South{}), gaps(said(t, i, j, js, s, i2, j2, ks, Game.South{}), s, i, j, Game.South{}, i2, j2))), y)))

def pairs(+t: N.Ten, +w: Nat, +h: Nat, +i: Nat, +j: Nat, +js: +List<Nat>, +i2: Nat, +j2: Nat, +ks: +List<Nat>) -> Bool:
  imp(D.edge(w, h, G.Cell{i, j}, Game.East{}), turns(t, w, h, i, j, js, Game.East{}, i2, j2, ks)) && (imp(D.edge(w, h, G.Cell{i, j}, Game.North{}), turns(t, w, h, i, j, js, Game.North{}, i2, j2, ks)) && (imp(D.edge(w, h, G.Cell{i, j}, Game.West{}), turns(t, w, h, i, j, js, Game.West{}, i2, j2, ks)) && imp(D.edge(w, h, G.Cell{i, j}, Game.South{}), turns(t, w, h, i, j, js, Game.South{}, i2, j2, ks))))

def pairs_at(s: Game.Rot, +t: N.Ten, +w: Nat, +h: Nat, +i: Nat, +j: Nat, +js: +List<Nat>, +i2: Nat, +j2: Nat, +ks: +List<Nat>, +y: M.Yes(pairs(t, w, h, i, j, js, i2, j2, ks))) -> M.Yes(imp(D.edge(w, h, G.Cell{i, j}, s), turns(t, w, h, i, j, js, s, i2, j2, ks))):
  match s:
    case Game.East{}:
      M.left(imp(D.edge(w, h, G.Cell{i, j}, Game.East{}), turns(t, w, h, i, j, js, Game.East{}, i2, j2, ks)), imp(D.edge(w, h, G.Cell{i, j}, Game.North{}), turns(t, w, h, i, j, js, Game.North{}, i2, j2, ks)) && (imp(D.edge(w, h, G.Cell{i, j}, Game.West{}), turns(t, w, h, i, j, js, Game.West{}, i2, j2, ks)) && imp(D.edge(w, h, G.Cell{i, j}, Game.South{}), turns(t, w, h, i, j, js, Game.South{}, i2, j2, ks))), y)
    case Game.North{}:
      M.left(imp(D.edge(w, h, G.Cell{i, j}, Game.North{}), turns(t, w, h, i, j, js, Game.North{}, i2, j2, ks)), imp(D.edge(w, h, G.Cell{i, j}, Game.West{}), turns(t, w, h, i, j, js, Game.West{}, i2, j2, ks)) && imp(D.edge(w, h, G.Cell{i, j}, Game.South{}), turns(t, w, h, i, j, js, Game.South{}, i2, j2, ks)), M.right(imp(D.edge(w, h, G.Cell{i, j}, Game.East{}), turns(t, w, h, i, j, js, Game.East{}, i2, j2, ks)), imp(D.edge(w, h, G.Cell{i, j}, Game.North{}), turns(t, w, h, i, j, js, Game.North{}, i2, j2, ks)) && (imp(D.edge(w, h, G.Cell{i, j}, Game.West{}), turns(t, w, h, i, j, js, Game.West{}, i2, j2, ks)) && imp(D.edge(w, h, G.Cell{i, j}, Game.South{}), turns(t, w, h, i, j, js, Game.South{}, i2, j2, ks))), y))
    case Game.West{}:
      M.left(imp(D.edge(w, h, G.Cell{i, j}, Game.West{}), turns(t, w, h, i, j, js, Game.West{}, i2, j2, ks)), imp(D.edge(w, h, G.Cell{i, j}, Game.South{}), turns(t, w, h, i, j, js, Game.South{}, i2, j2, ks)), M.right(imp(D.edge(w, h, G.Cell{i, j}, Game.North{}), turns(t, w, h, i, j, js, Game.North{}, i2, j2, ks)), imp(D.edge(w, h, G.Cell{i, j}, Game.West{}), turns(t, w, h, i, j, js, Game.West{}, i2, j2, ks)) && imp(D.edge(w, h, G.Cell{i, j}, Game.South{}), turns(t, w, h, i, j, js, Game.South{}, i2, j2, ks)), M.right(imp(D.edge(w, h, G.Cell{i, j}, Game.East{}), turns(t, w, h, i, j, js, Game.East{}, i2, j2, ks)), imp(D.edge(w, h, G.Cell{i, j}, Game.North{}), turns(t, w, h, i, j, js, Game.North{}, i2, j2, ks)) && (imp(D.edge(w, h, G.Cell{i, j}, Game.West{}), turns(t, w, h, i, j, js, Game.West{}, i2, j2, ks)) && imp(D.edge(w, h, G.Cell{i, j}, Game.South{}), turns(t, w, h, i, j, js, Game.South{}, i2, j2, ks))), y)))
    case Game.South{}:
      M.right(imp(D.edge(w, h, G.Cell{i, j}, Game.West{}), turns(t, w, h, i, j, js, Game.West{}, i2, j2, ks)), imp(D.edge(w, h, G.Cell{i, j}, Game.South{}), turns(t, w, h, i, j, js, Game.South{}, i2, j2, ks)), M.right(imp(D.edge(w, h, G.Cell{i, j}, Game.North{}), turns(t, w, h, i, j, js, Game.North{}, i2, j2, ks)), imp(D.edge(w, h, G.Cell{i, j}, Game.West{}), turns(t, w, h, i, j, js, Game.West{}, i2, j2, ks)) && imp(D.edge(w, h, G.Cell{i, j}, Game.South{}), turns(t, w, h, i, j, js, Game.South{}, i2, j2, ks)), M.right(imp(D.edge(w, h, G.Cell{i, j}, Game.East{}), turns(t, w, h, i, j, js, Game.East{}, i2, j2, ks)), imp(D.edge(w, h, G.Cell{i, j}, Game.North{}), turns(t, w, h, i, j, js, Game.North{}, i2, j2, ks)) && (imp(D.edge(w, h, G.Cell{i, j}, Game.West{}), turns(t, w, h, i, j, js, Game.West{}, i2, j2, ks)) && imp(D.edge(w, h, G.Cell{i, j}, Game.South{}), turns(t, w, h, i, j, js, Game.South{}, i2, j2, ks))), y)))

# The tiles of the frame as seats of one tile.
def numbered(cs: +List<G.Cell>, +n: Nat) -> +List<G.Seat>:
  match cs:
    case Nil{}:
      Nil{}
    case Con{c, r}:
      G.Seat{1n, c, [n]} <> numbered(r, 1n+n)

def in_list(cs: +List<G.Cell>, +n: Nat, j: Nat, +c: G.Cell, +h: M.Yes(D.at_no(cs, j, c))) -> Se.SeatIn(numbered(cs, n), G.Seat{1n, c, [Nat.add(n, j)]}):
  match cs j:
    case Nil{} j:
      Empty.absurd(Empty, M.clash(h))
    case Con{+e, +r} 0n:
      Inl{(%Equal.sym(Nat, Nat.add(n, 0n), n, A.add_zero(n)) : {G.Seat{1n, e, [n]} == G.Seat{1n, c, [_]} : G.Seat}
        (%D.same_true(e, c, h) : {G.Seat{1n, e, [n]} == G.Seat{1n, _, [n]} : G.Seat}
          {==}))}
    case Con{+e, +r} 1n++k:
      Inr{(%Equal.sym(Nat, Nat.add(n, 1n+k), 1n+Nat.add(n, k), A.add_succ(n, k)) : Se.SeatIn(numbered(r, 1n+n), G.Seat{1n, c, [_]})
        in_list(r, 1n+n, k, c, h))}

# Every pair of seats of one tile.
def with_all(ps: +List<G.Seat>, +t: N.Ten, +w: Nat, +h: Nat, +i: Nat, +j: Nat, +js: +List<Nat>) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{G.Seat{+n, G.Cell{+i2, +j2}, +ks}, +rest}:
      imp(Nat.is_eq(n, 1n), pairs(t, w, h, i, j, js, i2, j2, ks)) && with_all(rest, t, w, h, i, j, js)

def all_all(ps: +List<G.Seat>, +qs: +List<G.Seat>, +t: N.Ten, +w: Nat, +h: Nat) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{G.Seat{+n, G.Cell{+i, +j}, +js}, +rest}:
      imp(Nat.is_eq(n, 1n), with_all(qs, t, w, h, i, j, js)) && all_all(rest, qs, t, w, h)

def seen(+t: N.Ten) -> Bool:
  all_all(numbered(G.cells_of(N.frame(t)), 0n), numbered(G.cells_of(N.frame(t)), 0n), t, 1n+N.wide(t), 1n+N.high(t))

def seen_ok(t: N.Ten) -> M.Yes(seen(t)):
  match t:
    case N.ASwap{}:
      {==}
    case N.BSwap{}:
      {==}
    case N.CSwap{}:
      {==}
    case N.BSpin{}:
      {==}
    case N.ASpin{}:
      {==}
    case N.ASame{}:
      {==}
    case N.BSame{}:
      {==}
    case N.CSame{}:
      {==}
    case N.BFlip{}:
      {==}
    case N.AFlip{}:
      {==}

def with_of(q: G.Seat, +t: N.Ten, +w: Nat, +h: Nat, +i: Nat, +j: Nat, +js: +List<Nat>) -> Bool:
  match q:
    case G.Seat{n, G.Cell{+u, +v}, +ls}:
      imp(Nat.is_eq(n, 1n), pairs(t, w, h, i, j, js, u, v, ls))

def with_one(+q: G.Seat, +t: N.Ten, +w: Nat, +h: Nat, +i: Nat, +j: Nat, +js: +List<Nat>, +i2: Nat, +j2: Nat, +ks: +List<Nat>, +y: M.Yes(with_of(q, t, w, h, i, j, js)), +e: {q == G.Seat{1n, G.Cell{i2, j2}, ks} : G.Seat}) -> M.Yes(pairs(t, w, h, i, j, js, i2, j2, ks)):
  (%e : M.Yes(with_of(_, t, w, h, i, j, js))
    y)

def with_at(ps: +List<G.Seat>, +t: N.Ten, +w: Nat, +h: Nat, +i: Nat, +j: Nat, +js: +List<Nat>, +i2: Nat, +j2: Nat, +ks: +List<Nat>, +y: M.Yes(with_all(ps, t, w, h, i, j, js)), m: Se.SeatIn(ps, G.Seat{1n, G.Cell{i2, j2}, ks})) -> M.Yes(pairs(t, w, h, i, j, js, i2, j2, ks)):
  match ps m:
    case Nil{} m:
      Empty.absurd(M.Yes(pairs(t, w, h, i, j, js, i2, j2, ks)), m)
    case Con{G.Seat{+n, G.Cell{+u, +v}, +ls}, +rest} Inl{e}:
      with_one(G.Seat{n, G.Cell{u, v}, ls}, t, w, h, i, j, js, i2, j2, ks, M.left(imp(Nat.is_eq(n, 1n), pairs(t, w, h, i, j, js, u, v, ls)), with_all(rest, t, w, h, i, j, js), y), e)
    case Con{G.Seat{+n, G.Cell{+u, +v}, +ls}, +rest} Inr{r}:
      with_at(rest, t, w, h, i, j, js, i2, j2, ks, M.right(imp(Nat.is_eq(n, 1n), pairs(t, w, h, i, j, js, u, v, ls)), with_all(rest, t, w, h, i, j, js), y), r)

def all_of(q: G.Seat, +qs: +List<G.Seat>, +t: N.Ten, +w: Nat, +h: Nat) -> Bool:
  match q:
    case G.Seat{n, G.Cell{+i, +j}, +js}:
      imp(Nat.is_eq(n, 1n), with_all(qs, t, w, h, i, j, js))

def all_one(+q: G.Seat, +qs: +List<G.Seat>, +t: N.Ten, +w: Nat, +h: Nat, +i: Nat, +j: Nat, +js: +List<Nat>, +y: M.Yes(all_of(q, qs, t, w, h)), +e: {q == G.Seat{1n, G.Cell{i, j}, js} : G.Seat}) -> M.Yes(with_all(qs, t, w, h, i, j, js)):
  (%e : M.Yes(all_of(_, qs, t, w, h))
    y)

def all_at(ps: +List<G.Seat>, +qs: +List<G.Seat>, +t: N.Ten, +w: Nat, +h: Nat, +i: Nat, +j: Nat, +js: +List<Nat>, +y: M.Yes(all_all(ps, qs, t, w, h)), m: Se.SeatIn(ps, G.Seat{1n, G.Cell{i, j}, js})) -> M.Yes(with_all(qs, t, w, h, i, j, js)):
  match ps m:
    case Nil{} m:
      Empty.absurd(M.Yes(with_all(qs, t, w, h, i, j, js)), m)
    case Con{G.Seat{+n, G.Cell{+u, +v}, +ls}, +rest} Inl{e}:
      all_one(G.Seat{n, G.Cell{u, v}, ls}, qs, t, w, h, i, j, js, M.left(imp(Nat.is_eq(n, 1n), with_all(qs, t, w, h, u, v, ls)), all_all(rest, qs, t, w, h), y), e)
    case Con{G.Seat{+n, G.Cell{+u, +v}, +ls}, +rest} Inr{r}:
      all_at(rest, qs, t, w, h, i, j, js, M.right(imp(Nat.is_eq(n, 1n), with_all(qs, t, w, h, u, v, ls)), all_all(rest, qs, t, w, h), y), r)

# Two ports on the edge of the shape whose spots outside meet.
def meet_said(+t: N.Ten, +i: Nat, +j: Nat, +js: +List<Nat>, +s: Game.Rot, +i2: Nat, +j2: Nat, +ks: +List<Nat>, +r: Game.Rot, +g: C.Gap, +o: Maybe<&2, Game.Rot>, mp: Se.SeatIn(numbered(G.cells_of(N.frame(t)), 0n), G.Seat{1n, G.Cell{i, j}, js}), mq: Se.SeatIn(numbered(G.cells_of(N.frame(t)), 0n), G.Seat{1n, G.Cell{i2, j2}, ks}),
    +es: M.Yes(D.edge(1n+N.wide(t), 1n+N.high(t), G.Cell{i, j}, s)), +er: M.Yes(D.edge(1n+N.wide(t), 1n+N.high(t), G.Cell{i2, j2}, r)), +y: M.Yes(meets(o, s, i, j, g, r, i2, j2))) -> M.Yes(said(t, i, j, js, s, i2, j2, ks, r)):
  +w = {1n+N.wide(t) : Nat}
  +h = {1n+N.high(t) : Nat}
  +a = {with_at(numbered(G.cells_of(N.frame(t)), 0n), t, w, h, i, j, js, i2, j2, ks, all_at(numbered(G.cells_of(N.frame(t)), 0n), numbered(G.cells_of(N.frame(t)), 0n), t, w, h, i, j, js, seen_ok(t), mp), mq) : M.Yes(pairs(t, w, h, i, j, js, i2, j2, ks))}
  +b = {get(D.edge(w, h, G.Cell{i, j}, s), turns(t, w, h, i, j, js, s, i2, j2, ks), pairs_at(s, t, w, h, i, j, js, i2, j2, ks, a), es) : M.Yes(turns(t, w, h, i, j, js, s, i2, j2, ks))}
  +f = {said(t, i, j, js, s, i2, j2, ks, r) : Bool}
  +c = {get(D.edge(w, h, G.Cell{i2, j2}, r), gaps(f, s, i, j, r, i2, j2), turns_at(r, t, w, h, i, j, js, s, i2, j2, ks, b), er) : M.Yes(gaps(f, s, i, j, r, i2, j2))}
  five_at(o, f, s, i, j, g, r, i2, j2, gaps_at(g, f, s, i, j, r, i2, j2, c), y)
