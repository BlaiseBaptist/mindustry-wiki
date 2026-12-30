f='model/LastRim.bend'; o=open(f).read()
i=o.find("\n# ---- The port on the strip ----"); o=o[:i] if i>=0 else o
o=o.replace("import ./LastHop.bend as J\n","import ./LastPorts.bend as Q\n")
if "def at_no(" not in o:
    o=o.replace('''def rim_cell(''','''# Cell number j is c.
def at_no(cs: +List<G.Cell>, j: Nat, +c: G.Cell) -> Bool:
  match cs j:
    case Nil{} j:
      False{}
    case Con{e, r} 0n:
      G.same_cell(e, c)
    case Con{e, r} 1n+i:
      at_no(r, i, c)

def rim_cell(''')
    o=o.replace('''  G.has_no(js, G.number_of(G.cells_of(g), c)) && ((open''','''  (G.has_no(js, G.number_of(G.cells_of(g), c)) && at_no(G.cells_of(g), G.number_of(G.cells_of(g), c), c)) && ((open''')
rots=["East","North","West","South"]
o=o.rstrip()+'''

# ---- The port on the strip ----

def same_true(a: G.Cell, b: G.Cell, h: G.Yes(G.same_cell(a, b))) -> {a == b : G.Cell}:
  match a b:
    case G.Cell{+i, +j} G.Cell{+u, +v}:
      %C.nat_true(i, u, S.both_l(Nat.is_eq(i, u), Nat.is_eq(j, v), h2(i, u, j, v, h))) : {G.Cell{i, j} == G.Cell{_, v} : G.Cell}
      %C.nat_true(j, v, S.both_r(Nat.is_eq(i, u), Nat.is_eq(j, v), h2(i, u, j, v, h))) : {G.Cell{i, j} == G.Cell{i, _} : G.Cell}
      {==}

def port_at(x: Game.Rot, +c: G.Cell, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +ins: +List<P.Inlet>, +os: +List<P.Outlet>) -> {V.port_in(W.view_at(c, g, lx, ly, ts, n, ins, os), x) == W.port(ins, os, G.sx(lx, c), G.sy(ly, c), G.un(G.turn_of(g), x)) : K.Port}:
  match x:
'''+"".join(f"    case Game.{r}{{}}:\n      {{==}}\n" for r in rots)+'''
def view_rim(cs: +List<G.Cell>, j: Nat, +c: G.Cell, +s: Game.Rot, +q: K.R, +g: G.Frame, +lx: Nat, +ly: Nat, +ts: +List<B.Tile>, +n: Nat, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, h: G.Yes(at_no(cs, j, c)), +a: M.Yes(K.ask_port(q, W.port(ins, os, G.sx(lx, c), G.sy(ly, c), s)))) ->
    M.Yes(V.rim(W.view(cs, g, lx, ly, ts, n, ins, os), j, G.tn(G.turn_of(g), s), q)):
  match cs j:
    case Nil{} +j:
      S.false_yes(M.Yes(False{}), h)
    case Con{+e, r} 0n:
      %Equal.sym(G.Cell, e, c, same_true(e, c, h)) : M.Yes(K.ask_port(q, V.port_in(W.view_at(_, g, lx, ly, ts, n, ins, os), G.tn(G.turn_of(g), s))))
      %Equal.sym(K.Port, V.port_in(W.view_at(c, g, lx, ly, ts, n, ins, os), G.tn(G.turn_of(g), s)), W.port(ins, os, G.sx(lx, c), G.sy(ly, c), G.un(G.turn_of(g), G.tn(G.turn_of(g), s))), port_at(G.tn(G.turn_of(g), s), c, g, lx, ly, ts, n, ins, os)) : M.Yes(K.ask_port(q, _))
      %Equal.sym(Game.Rot, G.un(G.turn_of(g), G.tn(G.turn_of(g), s)), s, I.un_tn(G.turn_of(g), s)) : M.Yes(K.ask_port(q, W.port(ins, os, G.sx(lx, c), G.sy(ly, c), _)))
      a
    case Con{e, r} 1n+i:
      view_rim(r, i, c, s, q, g, lx, ly, ts, n, ins, os, h, a)

# ---- The edge of the box ----

def less_low(lx: Nat, +a: Nat, +b: Nat, h: M.Yes(Nat.is_le(Nat.add(lx, a), Nat.add(lx, b)))) -> M.Yes(Nat.is_le(a, b)):
  match lx:
    case 0n:
      h
    case 1n+k:
      less_low(k, a, b, h)

# The box starts at lx, ly and is w wide and h high.
def box(+lx: Nat, +ly: Nat, +w: Nat, +h: Nat) -> B.Bounds:
  B.Bounds{lx, ly, Nat.add(lx, w), Nat.add(ly, h)}

def less_three(n: Nat) -> Nat:
  match n:
    case 0n:
      0n
    case 1n:
      0n
    case 2n:
      0n
    case 3n+k:
      k

def down(+x: Nat, +y: Nat, e: {4n+x == 3n+y : Nat}) -> {1n+x == y : Nat}:
  Equal.cong(Nat, Nat, less_three, 4n+x, 3n+y, e)

def edge_of(s: Game.Rot, +w: Nat, +h: Nat, +lx: Nat, +ly: Nat, +i: Nat, +j: Nat, +x: Nat, +y: Nat, +ex: {4n+x == Nat.add(3n+lx, i) : Nat}, +ey: {4n+y == Nat.add(3n+ly, j) : Nat}, +o: M.Yes(B.looks_out(box(lx, ly, w, h), x, y, s))) -> G.Yes(edge(w, h, G.Cell{i, j}, s)):
  match s:
    case Game.East{}:
      less_low(lx, w, i, (%down(x, Nat.add(lx, i), ex) : M.Yes(Nat.is_le(Nat.add(lx, w), _))
        o))
    case Game.North{}:
      less_low(ly, h, j, (%down(y, Nat.add(ly, j), ey) : M.Yes(Nat.is_le(Nat.add(ly, h), _))
        o))
    case Game.West{}:
      less_low(lx, i, 1n, (%down(x, Nat.add(lx, i), ex) : M.Yes(Nat.is_le(_, Nat.add(lx, 1n)))
        %A.add_comm(1n, lx) : M.Yes(Nat.is_le(1n+x, _))
        o))
    case Game.South{}:
      less_low(ly, j, 1n, (%down(y, Nat.add(ly, j), ey) : M.Yes(Nat.is_le(_, Nat.add(ly, 1n)))
        %A.add_comm(1n, ly) : M.Yes(Nat.is_le(1n+y, _))
        o))

# ---- A side of a block at the edge ----

# Side s of the block with the tiles js is a free side of one of them, and the port there answers q.
def Rimmed(+v: E.Env, +js: +List<Nat>, +s: Game.Rot, +q: K.R) -> Type:
  &j:Nat -> (G.Yes(G.has_no(js, j)) & ({K.side(E.foot(v), j, G.tn(G.turn_of(E.frame(v)), s)) == K.Rim{} : K.Side} & M.Yes(V.rim(E.view(v), j, G.tn(G.turn_of(E.frame(v)), s), q))))

def not_so(b: Bool, -c: Bool, +t: G.Yes(b), h: G.Yes(Bool.not(b) || c)) -> G.Yes(c):
  match b:
    case True{}:
      h
    case False{}:
      S.false_yes(G.Yes(c), t)

def cell_rim(+v: E.Env, +w: Nat, +h: Nat, +js: +List<Nat>, c: G.Cell, +x: Nat, +y: Nat, +s: Game.Rot, +q: K.R, +ex: {4n+x == G.sx(E.left(v), c) : Nat}, +ey: {4n+y == G.sy(E.low(v), c) : Nat}, +o: M.Yes(B.looks_out(box(E.left(v), E.low(v), w, h), x, y, s)), +a: M.Yes(K.ask_port(q, W.port(E.ins_of(v), E.outs_of(v), 4n+x, 4n+y, s))),
    +r: G.Yes(rim_cell(js, E.frame(v), E.foot(v), w, h, c))) -> Rimmed(v, js, s, q):
  match c:
    case G.Cell{+i, +k}:
      +g = {E.frame(v) : G.Frame}
      +e = {G.Cell{i, k} : G.Cell}
      +j = {G.number_of(G.cells_of(g), e) : Nat}
      +m = {G.has_no(js, j) && at_no(G.cells_of(g), j, e) : Bool}
      +sd = {(open_side(g, E.foot(v), w, h, e, Game.East{}) && open_side(g, E.foot(v), w, h, e, Game.North{})) && (open_side(g, E.foot(v), w, h, e, Game.West{}) && open_side(g, E.foot(v), w, h, e, Game.South{})) : Bool}
      (j, (S.both_l(G.has_no(js, j), at_no(G.cells_of(g), j, e), S.both_l(m, sd, r)),
        (S.side_true(K.side(E.foot(v), j, G.tn(G.turn_of(g), s)), K.Rim{}, not_so(edge(w, h, e, s), G.is_side(K.side(E.foot(v), j, G.tn(G.turn_of(g), s)), K.Rim{}), edge_of(s, w, h, E.left(v), E.low(v), i, k, x, y, ex, ey, o), side_at(g, E.foot(v), w, h, e, s, S.both_r(m, sd, r)))),
          view_rim(G.cells_of(g), j, e, s, q, g, E.left(v), E.low(v), E.site(v), E.own(v), E.ins_of(v), E.outs_of(v), S.both_r(G.has_no(js, j), at_no(G.cells_of(g), j, e), S.both_l(m, sd, r)),
            (%ex : M.Yes(K.ask_port(q, W.port(E.ins_of(v), E.outs_of(v), _, Nat.add(3n+E.low(v), k), s)))
              (%ey : M.Yes(K.ask_port(q, W.port(E.ins_of(v), E.outs_of(v), 4n+x, _, s)))
                a))))))

def up_x(c: G.Cell, +lx: Nat) -> {1n+G.sx(lx, c) == G.sx(lx, next_x(c)) : Nat}:
  match c:
    case G.Cell{+i, j}:
      Equal.sym(Nat, Nat.add(3n+lx, 1n+i), 1n+Nat.add(3n+lx, i), A.add_succ(3n+lx, i))

def up_y(c: G.Cell, +ly: Nat) -> {1n+G.sy(ly, c) == G.sy(ly, next_y(c)) : Nat}:
  match c:
    case G.Cell{i, +j}:
      Equal.sym(Nat, Nat.add(3n+ly, 1n+j), 1n+Nat.add(3n+ly, j), A.add_succ(3n+ly, j))

def low_y(c: G.Cell, +ly: Nat) -> {G.sy(ly, c) == G.sy(ly, next_x(c)) : Nat}:
  match c:
    case G.Cell{i, j}:
      {==}

def low_x(c: G.Cell, +lx: Nat) -> {G.sx(lx, c) == G.sx(lx, next_y(c)) : Nat}:
  match c:
    case G.Cell{i, j}:
      {==}

def four_rim(+v: E.Env, +w: Nat, +h: Nat, +js: +List<Nat>, +c: G.Cell, +x: Nat, +y: Nat, +s: Game.Rot, +q: K.R, dx: {4n+x == G.sx(E.left(v), c) : Nat} | {4n+x == 1n+G.sx(E.left(v), c) : Nat}, dy: {4n+y == G.sy(E.low(v), c) : Nat} | {4n+y == 1n+G.sy(E.low(v), c) : Nat},
    +o: M.Yes(B.looks_out(box(E.left(v), E.low(v), w, h), x, y, s)), +a: M.Yes(K.ask_port(q, W.port(E.ins_of(v), E.outs_of(v), 4n+x, 4n+y, s))), +r: G.Yes(rim_seat(2n, c, js, E.frame(v), E.foot(v), w, h))) -> Rimmed(v, js, s, q):
  +g = {E.frame(v) : G.Frame}
  +f = {E.foot(v) : +List<K.Sides>}
  +lx = {E.left(v) : Nat}
  +ly = {E.low(v) : Nat}
  +r1 = {rim_cell(js, g, f, w, h, c) : Bool}
  +r2 = {rim_cell(js, g, f, w, h, next_x(c)) : Bool}
  +r3 = {rim_cell(js, g, f, w, h, next_y(c)) : Bool}
  +r4 = {rim_cell(js, g, f, w, h, next_x(next_y(c))) : Bool}
  four_pick(v, w, h, js, c, x, y, s, q, dx, dy, o, a, S.both_l(r1, r2, S.both_l(r1 && r2, r3 && r4, r)), S.both_r(r1, r2, S.both_l(r1 && r2, r3 && r4, r)), S.both_l(r3, r4, S.both_r(r1 && r2, r3 && r4, r)), S.both_r(r3, r4, S.both_r(r1 && r2, r3 && r4, r)))
'''
o=o.replace("def same_true(","""def h2(+i: Nat, +u: Nat, +j: Nat, +v: Nat, h: G.Yes(Nat.is_eq(i, u) && Nat.is_eq(j, v))) -> G.Yes(Nat.is_eq(i, u) && Nat.is_eq(j, v)):
  h

def same_true(""").replace("same_true(a: G.Cell, b: G.Cell, h:","same_true(a: G.Cell, b: G.Cell, +h:")
NT="Nat"
def tr(a,b,c,x,y): return f"Equal.trans(Nat, {a}, {b}, {c}, {x}, {y})"
X="4n+x"; Y="4n+y"
sx="G.sx(E.left(v), c)"; sy="G.sy(E.low(v), c)"
nx="next_x(c)"; ny="next_y(c)"; nxy="next_x(next_y(c))"
pick='''def four_pick(+v: E.Env, +w: Nat, +h: Nat, +js: +List<Nat>, +c: G.Cell, +x: Nat, +y: Nat, +s: Game.Rot, +q: K.R, dx: {4n+x == G.sx(E.left(v), c) : Nat} | {4n+x == 1n+G.sx(E.left(v), c) : Nat}, dy: {4n+y == G.sy(E.low(v), c) : Nat} | {4n+y == 1n+G.sy(E.low(v), c) : Nat},
    +o: M.Yes(B.looks_out(box(E.left(v), E.low(v), w, h), x, y, s)), +a: M.Yes(K.ask_port(q, W.port(E.ins_of(v), E.outs_of(v), 4n+x, 4n+y, s))), +r1: G.Yes(rim_cell(js, E.frame(v), E.foot(v), w, h, c)), +r2: G.Yes(rim_cell(js, E.frame(v), E.foot(v), w, h, next_x(c))), +r3: G.Yes(rim_cell(js, E.frame(v), E.foot(v), w, h, next_y(c))), +r4: G.Yes(rim_cell(js, E.frame(v), E.foot(v), w, h, next_x(next_y(c))))) -> Rimmed(v, js, s, q):
  match dx dy:
    case Inl{+ex} Inl{+ey}:
      cell_rim(v, w, h, js, c, x, y, s, q, ex, ey, o, a, r1)
    case Inr{+ex} Inl{+ey}:
      cell_rim(v, w, h, js, next_x(c), x, y, s, q, '''+tr(X,"1n+"+sx,f"G.sx(E.left(v), {nx})","ex","up_x(c, E.left(v))")+", "+tr(Y,sy,f"G.sy(E.low(v), {nx})","ey","low_y(c, E.low(v))")+''', o, a, r2)
    case Inl{+ex} Inr{+ey}:
      cell_rim(v, w, h, js, next_y(c), x, y, s, q, '''+tr(X,sx,f"G.sx(E.left(v), {ny})","ex","low_x(c, E.left(v))")+", "+tr(Y,"1n+"+sy,f"G.sy(E.low(v), {ny})","ey","up_y(c, E.low(v))")+''', o, a, r3)
    case Inr{+ex} Inr{+ey}:
      cell_rim(v, w, h, js, next_x(next_y(c)), x, y, s, q, '''+tr(X,"1n+"+sx,f"G.sx(E.left(v), {nxy})","ex",tr("1n+"+sx,f"1n+G.sx(E.left(v), {ny})",f"G.sx(E.left(v), {nxy})",f"Equal.cong(Nat, Nat, z => 1n+z, {sx}, G.sx(E.left(v), {ny}), low_x(c, E.left(v)))",f"up_x({ny}, E.left(v))"))+", "+tr(Y,"1n+"+sy,f"G.sy(E.low(v), {nxy})","ey",tr("1n+"+sy,f"G.sy(E.low(v), {ny})",f"G.sy(E.low(v), {nxy})","up_y(c, E.low(v))",f"low_y({ny}, E.low(v))"))+''', o, a, r4)

'''
o=o.replace("def four_rim(",pick+"def four_rim(")
open(f,'w').write(o)
