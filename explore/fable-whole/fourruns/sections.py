emit('''
def parts(g: U32, fu: U32, near: +List<B.Way>) -> +List<B.Part>:
  [B.Oven{True{}, g, fu, near}, belt(Some{0n}), belt(Some{0n}), belt(Some{7n}), B.Fixed{}, belt(Some{1n}), belt(Some{2n}),
   B.Sink{}]

# ---- The state, in short ----

# The items of a belt carry one item kind, so their positions say all.
type Pos is Data:
  P0{}
  P1{p: U32}
  P2{p: U32, q: U32}
  P3{p: U32, q: U32, r: U32}

def load(+i: M.Item, b: Pos) -> M.Load:
  match b:
    case P0{}:
      M.Empty{}
    case P1{p}:
      M.One{i, p}
    case P2{p, q}:
      M.Two{i, p, i, q}
    case P3{p, q, r}:
      M.Three{i, p, i, q, i, r}

# a, s, m: coal, sand and silicon in the smelter; pr its progress; tn where its
# next search of the neighbours starts. b, lo, n: items, lowest position and
# idle ticks of the coal belt (1), the sand belt (2) and the outlet belt (3).
# n5, n6: idle ticks of the two empty belts the supply stands on.
type Z is Data:
  Z{a: Nat, s: Nat, m: Nat, pr: U32, tn: Nat, b1: Pos, lo1: U32, n1: Nat, b2: Pos, lo2: U32, n2: Nat,
    b3: Pos, lo3: U32, n3: Nat, n5: Nat, n6: Nat}

def cells(z: Z) -> +List<B.Cell>:
  match z:
    case Z{a, s, m, pr, tn, b1, lo1, n1, b2, lo2, n2, b3, lo3, n3, n5, n6}:
      [B.Smelt{a, s, m, pr, tn}, B.Belt{load(M.Coal{}, b1), lo1, n1}, B.Belt{load(M.Sand{}, b2), lo2, n2},
       B.Belt{load(M.Silicon{}, b3), lo3, n3}, B.Still{}, B.Belt{M.Empty{}, M.one(), n5},
       B.Belt{M.Empty{}, M.one(), n6}, B.Still{}]

# The work of a tick: no wrong item has left.
def work(z: Z, done: +List<Nat>, todo: +List<Nat>, sold: Nat, lost: Bool) -> B.Work:
  B.Work{cells(z), done, todo, sold, False{}, lost}

type St is Data:
  St{z: Z, done: +List<Nat>, todo: +List<Nat>, sold: Nat, lost: Bool}

def wk(x: St) -> B.Work:
  match x:
    case St{z, done, todo, sold, lost}:
      work(z, done, todo, sold, lost)

def gave(ok: Bool, w: B.Work) -> Maybe<&2, B.Work>:
  match ok:
    case True{}:
      Some{w}
    case False{}:
      None{}

def speed() -> U32:
  18790482

# ---- An inlet belt, in short ----

# The smelter's stock of the belt's item, the belt's items and its lowest position.
type Out is Data:
  Out{x: Nat, b: Pos, lo: U32}

def m1(end: Bool, room: Bool, x: Nat, +p: U32) -> Out:
  match end:
    case False{}:
      Out{x, P1{p}, p}
    case True{}:
      match room:
        case True{}:
          Out{1n+x, P0{}, M.one()}
        case False{}:
          Out{x, P1{p}, p}

def mv1(+x: Nat, +p: U32) -> Out:
  m1(U32.is_le(M.one(), p), Nat.is_lt(x, 10n), x, p)

def stay2(x: Nat, +p: U32, +q: U32) -> Out:
  Out{x, P2{p, q}, M.lower(p, q)}

def m2(end: Bool, room: Bool, x: Nat, +p: U32, +q: U32) -> Out:
  match end:
    case False{}:
      stay2(x, p, M.follow(q, p, speed(), M.one()))
    case True{}:
      match room:
        case True{}:
          mv1(1n+x, M.lead(q, speed(), M.one()))
        case False{}:
          stay2(x, p, M.follow(q, p, speed(), M.one()))

def mv2(+x: Nat, +p: U32, +q: U32) -> Out:
  m2(U32.is_le(M.one(), p), Nat.is_lt(x, 10n), x, p, q)

def stay3(x: Nat, +p: U32, +q: U32, +r: U32) -> Out:
  Out{x, P3{p, q, r}, M.lower(M.lower(p, q), r)}

def stay3q(x: Nat, +p: U32, +q: U32, +r: U32) -> Out:
  stay3(x, p, q, M.follow(r, q, speed(), M.one()))

def m3(end: Bool, room: Bool, x: Nat, +p: U32, +q: U32, +r: U32) -> Out:
  match end:
    case False{}:
      stay3q(x, p, M.follow(q, p, speed(), M.one()), r)
    case True{}:
      match room:
        case True{}:
          mv2(1n+x, M.lead(q, speed(), M.one()), r)
        case False{}:
          stay3q(x, p, M.follow(q, p, speed(), M.one()), r)

def mv3(+x: Nat, +p: U32, +q: U32, +r: U32) -> Out:
  m3(U32.is_le(M.one(), p), Nat.is_lt(x, 10n), x, p, q, r)

# The order after a belt's update: a belt that fell asleep leaves it.
def rest(gone: Bool, z: Z, k: Nat, done: +List<Nat>, todo: +List<Nat>, sold: Nat, lost: Bool) -> St:
  match gone:
    case True{}:
      St{z, done, M.swap(todo), sold, lost}
    case False{}:
      St{z, k <> done, todo, sold, lost}

def nap(+n: Nat) -> Nat:
  M.doze(Nat.is_lt(n, 60n), n)

def out_x(o: Out) -> Nat:
  match o:
    case Out{x, b, lo}:
      x

def out_b(o: Out) -> Pos:
  match o:
    case Out{x, b, lo}:
      b

def out_lo(o: Out) -> U32:
  match o:
    case Out{x, b, lo}:
      lo
''')

# ---- inlet belts 1 (coal) and 2 (sand) ----
for (K, ITEM, X, NAME) in [('1', 'M.Coal{}', 'a', 'coal'), ('2', 'M.Sand{}', 's', 'sand')]:
    B_, LO, N = 'b' + K, 'lo' + K, 'n' + K
    LANE = 'B.Lane{%sn, Some{0n}, Game.East{}}' % K
    smelt_plus = 'B.Smelt{%s}' % ', '.join({'a': '1n+a', 's': '1n+s'}[f] if f == X else f for f in ['a', 's', 'm', 'pr', 'tn'])
    Zp = Z(**{X: '1n+' + X})
    FROM = 'B.From{%sn, True{}, False{}, False{}, False{}, False{}}' % K
    emit(f'''
# A {NAME} offered to the smelter goes in while it holds fewer than 10.
def give_{NAME}.at(room: Bool, {zp()}, +e: {{Nat.is_lt({X}, 10n) == room : Bool}},
  {ENV}, +f: B.From, {WP}) ->
    {{B.give({PARTS}, t, Some{{0n}}, Game.East{{}}, f, {ITEM}, {W()}) ==
     gave(room, {W(Zp)}) : Maybe<&2, B.Work>}}:
  match room:
    case True{{}}:
      %Equal.sym(Bool, Nat.is_lt({X}, 10n), True{{}}, e) :
        {{B.sent(B.taken(B.guard(_, {smelt_plus})), {PARTS}, t, Some{{0n}}, Game.East{{}}, f, {ITEM}, {W()}) ==
         Some{{{W(Zp)}}} : Maybe<&2, B.Work>}}
      %Equal.sym(Bool, Nat.is_lt({X}, 10n), True{{}}, e) :
        {{Some{{B.stored(B.guard(_, {smelt_plus}), False{{}}, Some{{0n}}, {W()})}} ==
         Some{{{W(Zp)}}} : Maybe<&2, B.Work>}}
      {{==}}
    case False{{}}:
      %Equal.sym(Bool, Nat.is_lt({X}, 10n), False{{}}, e) :
        {{B.sent(B.taken(B.guard(_, {smelt_plus})), {PARTS}, t, Some{{0n}}, Game.East{{}}, f, {ITEM}, {W()}) ==
         None{{}} : Maybe<&2, B.Work>}}
      {{==}}

def give_{NAME}({zp()}, {ENV}, +f: B.From, {WP}) ->
    {{B.give({PARTS}, t, Some{{0n}}, Game.East{{}}, f, {ITEM}, {W()}) ==
     gave(Nat.is_lt({X}, 10n), {W(Zp)}) : Maybe<&2, B.Work>}}:
  give_{NAME}.at(Nat.is_lt({X}, 10n), {za()}, {{==}}, {ENVA}, f, {WA})

# Belt {K} after its update, before it is put back: the work still holds its old cell.
def moved{K}(o: Out, {zp(skip=(X,))}, {WP}) -> B.Moved:
  match o:
    case Out{{x, b, lo}}:
      B.Moved{{B.Belt{{load({ITEM}, b), lo, 0n}}, {W(Z(**{X: 'x'}))}}}

def put{K}(o: Out, {zp(skip=(X, B_, LO, N))}, {WP}) -> St:
  match o:
    case Out{{x, b, lo}}:
      St{{{Z(**{X: 'x', B_: 'b', LO: 'lo', N: '0n'})}, {K}n <> done, todo, sold, lost}}

def settled{K}(o: Out, {zp(skip=(X,))}, {WP}) ->
    {{B.settle({K}n, moved{K}(o, {za_skip((X,))}, {WA})) == wk(put{K}(o, {za_skip((X, B_, LO, N))}, {WA})) : B.Work}}:
  match o:
    case Out{{x, b, lo}}:
      {{==}}

def one{K}.at(end: Bool, room: Bool, {zp()}, +e: {{Nat.is_lt({X}, 10n) == room : Bool}}, {ENV}, +p: U32, {WP}) ->
    {{B.one.go(B.exits(end, {PARTS}, t, {LANE}, {ITEM}, {W()}), {ITEM}, p, {W()}) ==
     moved{K}(m1(end, room, {X}, p), {za_skip((X,))}, {WA}) : B.Moved}}:
  match end:
    case False{{}}:
      {{==}}
    case True{{}}:
      match room:
        case True{{}}:
          %Equal.sym(Maybe<&2, B.Work>, B.give({PARTS}, t, Some{{0n}}, Game.East{{}}, {FROM}, {ITEM}, {W()}), gave(True{{}}, {W(Zp)}),
            give_{NAME}.at(True{{}}, {za()}, e, {ENVA}, {FROM}, {WA})) :
            {{B.one.go(_, {ITEM}, p, {W()}) == moved{K}(m1(True{{}}, True{{}}, {X}, p), {za_skip((X,))}, {WA}) : B.Moved}}
          {{==}}
        case False{{}}:
          %Equal.sym(Maybe<&2, B.Work>, B.give({PARTS}, t, Some{{0n}}, Game.East{{}}, {FROM}, {ITEM}, {W()}), gave(False{{}}, {W(Zp)}),
            give_{NAME}.at(False{{}}, {za()}, e, {ENVA}, {FROM}, {WA})) :
            {{B.one.go(_, {ITEM}, p, {W()}) == moved{K}(m1(True{{}}, False{{}}, {X}, p), {za_skip((X,))}, {WA}) : B.Moved}}
          {{==}}

def move1_{K}({zp()}, {ENV}, +p: U32, {WP}) ->
    {{B.move1({ITEM}, p, {PARTS}, t, {LANE}, {W()}) == moved{K}(mv1({X}, p), {za_skip((X,))}, {WA}) : B.Moved}}:
  one{K}.at(U32.is_le(M.one(), p), Nat.is_lt({X}, 10n), {za()}, {{==}}, {ENVA}, p, {WA})

def two{K}.at(end: Bool, room: Bool, {zp()}, +e: {{Nat.is_lt({X}, 10n) == room : Bool}}, {ENV}, +p: U32, +q: U32, {WP}) ->
    {{B.two.go(B.exits(end, {PARTS}, t, {LANE}, {ITEM}, {W()}), {ITEM}, p, {ITEM}, q, speed(), M.one(), {PARTS}, t, {LANE}, {W()}) ==
     moved{K}(m2(end, room, {X}, p, q), {za_skip((X,))}, {WA}) : B.Moved}}:
  match end:
    case False{{}}:
      {{==}}
    case True{{}}:
      match room:
        case True{{}}:
          %Equal.sym(Maybe<&2, B.Work>, B.give({PARTS}, t, Some{{0n}}, Game.East{{}}, {FROM}, {ITEM}, {W()}), gave(True{{}}, {W(Zp)}),
            give_{NAME}.at(True{{}}, {za()}, e, {ENVA}, {FROM}, {WA})) :
            {{B.two.go(_, {ITEM}, p, {ITEM}, q, speed(), M.one(), {PARTS}, t, {LANE}, {W()}) ==
             moved{K}(m2(True{{}}, True{{}}, {X}, p, q), {za_skip((X,))}, {WA}) : B.Moved}}
          move1_{K}({za(**{X: '1n+' + X})}, {ENVA}, M.lead(q, speed(), M.one()), {WA})
        case False{{}}:
          %Equal.sym(Maybe<&2, B.Work>, B.give({PARTS}, t, Some{{0n}}, Game.East{{}}, {FROM}, {ITEM}, {W()}), gave(False{{}}, {W(Zp)}),
            give_{NAME}.at(False{{}}, {za()}, e, {ENVA}, {FROM}, {WA})) :
            {{B.two.go(_, {ITEM}, p, {ITEM}, q, speed(), M.one(), {PARTS}, t, {LANE}, {W()}) ==
             moved{K}(m2(True{{}}, False{{}}, {X}, p, q), {za_skip((X,))}, {WA}) : B.Moved}}
          {{==}}

def move2_{K}({zp()}, {ENV}, +p: U32, +q: U32, {WP}) ->
    {{B.move2({ITEM}, p, {ITEM}, q, speed(), M.one(), {PARTS}, t, {LANE}, {W()}) == moved{K}(mv2({X}, p, q), {za_skip((X,))}, {WA}) : B.Moved}}:
  two{K}.at(U32.is_le(M.one(), p), Nat.is_lt({X}, 10n), {za()}, {{==}}, {ENVA}, p, q, {WA})

def three{K}.at(end: Bool, room: Bool, {zp()}, +e: {{Nat.is_lt({X}, 10n) == room : Bool}}, {ENV}, +p: U32, +q: U32, +r: U32, {WP}) ->
    {{B.three.go(B.exits(end, {PARTS}, t, {LANE}, {ITEM}, {W()}), {ITEM}, p, {ITEM}, q, {ITEM}, r, speed(), M.one(), {PARTS}, t, {LANE}, {W()}) ==
     moved{K}(m3(end, room, {X}, p, q, r), {za_skip((X,))}, {WA}) : B.Moved}}:
  match end:
    case False{{}}:
      {{==}}
    case True{{}}:
      match room:
        case True{{}}:
          %Equal.sym(Maybe<&2, B.Work>, B.give({PARTS}, t, Some{{0n}}, Game.East{{}}, {FROM}, {ITEM}, {W()}), gave(True{{}}, {W(Zp)}),
            give_{NAME}.at(True{{}}, {za()}, e, {ENVA}, {FROM}, {WA})) :
            {{B.three.go(_, {ITEM}, p, {ITEM}, q, {ITEM}, r, speed(), M.one(), {PARTS}, t, {LANE}, {W()}) ==
             moved{K}(m3(True{{}}, True{{}}, {X}, p, q, r), {za_skip((X,))}, {WA}) : B.Moved}}
          move2_{K}({za(**{X: '1n+' + X})}, {ENVA}, M.lead(q, speed(), M.one()), r, {WA})
        case False{{}}:
          %Equal.sym(Maybe<&2, B.Work>, B.give({PARTS}, t, Some{{0n}}, Game.East{{}}, {FROM}, {ITEM}, {W()}), gave(False{{}}, {W(Zp)}),
            give_{NAME}.at(False{{}}, {za()}, e, {ENVA}, {FROM}, {WA})) :
            {{B.three.go(_, {ITEM}, p, {ITEM}, q, {ITEM}, r, speed(), M.one(), {PARTS}, t, {LANE}, {W()}) ==
             moved{K}(m3(True{{}}, False{{}}, {X}, p, q, r), {za_skip((X,))}, {WA}) : B.Moved}}
          {{==}}

def move3_{K}({zp()}, {ENV}, +p: U32, +q: U32, +r: U32, {WP}) ->
    {{B.move3({ITEM}, p, {ITEM}, q, {ITEM}, r, speed(), M.one(), {PARTS}, t, {LANE}, {W()}) == moved{K}(mv3({X}, p, q, r), {za_skip((X,))}, {WA}) : B.Moved}}:
  three{K}.at(U32.is_le(M.one(), p), Nat.is_lt({X}, 10n), {za()}, {{==}}, {ENVA}, p, q, r, {WA})

# The update of belt {K}, in short.
def vis{K}(z: Z, {WP}) -> St:
  match z:
    case Z{{{zpat()}}}:
      match {B_}:
        case P0{{}}:
          rest(Nat.is_eq(nap({N}), 60n), {Z(**{B_: 'P0{}', LO: 'M.one()', N: 'nap(' + N + ')'})}, {K}n, {WA})
        case P1{{+p}}:
          put{K}(mv1({X}, M.lead(p, speed(), M.one())), {za_skip((X, B_, LO, N))}, {WA})
        case P2{{+p, +q}}:
          put{K}(mv2({X}, M.lead(p, speed(), M.one()), q), {za_skip((X, B_, LO, N))}, {WA})
        case P3{{+p, +q, +r}}:
          put{K}(mv3({X}, M.lead(p, speed(), M.one()), q, r), {za_skip((X, B_, LO, N))}, {WA})

def idle{K}(gone: Bool, +d: Nat, {zp(skip=(B_,))}, {WP}) ->
    {{B.requeue(gone, B.Belt{{M.Empty{{}}, M.one(), d}}, {K}n, {W(Z(**{B_: 'P0{}'}))}) ==
     wk(rest(gone, {Z(**{B_: 'P0{}', LO: 'M.one()', N: 'd'})}, {K}n, {WA})) : B.Work}}:
  match gone:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def visit{K}({B_}: Pos, {zp(skip=(B_,))}, {ENV}, {WP}) ->
    {{B.visit(Some{{B.Belt{{load({ITEM}, {B_}), {LO}, {N}}}}}, Some{{belt(Some{{0n}})}}, {PARTS}, t, {K}n, {W()}) ==
     wk(vis{K}({Z()}, {WA})) : B.Work}}:
  match {B_}:
    case P0{{}}:
      idle{K}(Nat.is_eq(nap({N}), 60n), nap({N}), {za_skip((B_,))}, {WA})
    case P1{{+p}}:
      %Equal.sym(B.Moved, B.move1({ITEM}, M.lead(p, speed(), M.one()), {PARTS}, t, {LANE}, {W(Z(**{B_: 'P1{p}'}))}),
        moved{K}(mv1({X}, M.lead(p, speed(), M.one())), {za_skip((X,), **{B_: 'P1{p}'})}, {WA}),
        move1_{K}({za(**{B_: 'P1{p}'})}, {ENVA}, M.lead(p, speed(), M.one()), {WA})) :
        {{B.settle({K}n, _) == wk(put{K}(mv1({X}, M.lead(p, speed(), M.one())), {za_skip((X, B_, LO, N))}, {WA})) : B.Work}}
      settled{K}(mv1({X}, M.lead(p, speed(), M.one())), {za_skip((X,), **{B_: 'P1{p}'})}, {WA})
    case P2{{+p, +q}}:
      %Equal.sym(B.Moved, B.move2({ITEM}, M.lead(p, speed(), M.one()), {ITEM}, q, speed(), M.one(), {PARTS}, t, {LANE}, {W(Z(**{B_: 'P2{p, q}'}))}),
        moved{K}(mv2({X}, M.lead(p, speed(), M.one()), q), {za_skip((X,), **{B_: 'P2{p, q}'})}, {WA}),
        move2_{K}({za(**{B_: 'P2{p, q}'})}, {ENVA}, M.lead(p, speed(), M.one()), q, {WA})) :
        {{B.settle({K}n, _) == wk(put{K}(mv2({X}, M.lead(p, speed(), M.one()), q), {za_skip((X, B_, LO, N))}, {WA})) : B.Work}}
      settled{K}(mv2({X}, M.lead(p, speed(), M.one()), q), {za_skip((X,), **{B_: 'P2{p, q}'})}, {WA})
    case P3{{+p, +q, +r}}:
      %Equal.sym(B.Moved, B.move3({ITEM}, M.lead(p, speed(), M.one()), {ITEM}, q, {ITEM}, r, speed(), M.one(), {PARTS}, t, {LANE}, {W(Z(**{B_: 'P3{p, q, r}'}))}),
        moved{K}(mv3({X}, M.lead(p, speed(), M.one()), q, r), {za_skip((X,), **{B_: 'P3{p, q, r}'})}, {WA}),
        move3_{K}({za(**{B_: 'P3{p, q, r}'})}, {ENVA}, M.lead(p, speed(), M.one()), q, r, {WA})) :
        {{B.settle({K}n, _) == wk(put{K}(mv3({X}, M.lead(p, speed(), M.one()), q, r), {za_skip((X, B_, LO, N))}, {WA})) : B.Work}}
      settled{K}(mv3({X}, M.lead(p, speed(), M.one()), q, r), {za_skip((X,), **{B_: 'P3{p, q, r}'})}, {WA})
''')
