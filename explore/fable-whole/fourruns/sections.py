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

# ---- outlet belt 3, the empty belts 5 and 6, the sink and the node ----
LANE3 = 'B.Lane{3n, Some{7n}, Game.East{}}'
SIL = 'M.Silicon{}'
W3 = 'done, todo, lost'
WP3 = '+done: +List<Nat>, +todo: +List<Nat>, +lost: Bool'
emit(f'''
# ---- The outlet belt, in short: every item that reaches its end is sold ----

def e1(end: Bool, x: Nat, +p: U32) -> Out:
  match end:
    case False{{}}:
      Out{{x, P1{{p}}, p}}
    case True{{}}:
      Out{{1n+x, P0{{}}, M.one()}}

def ev1(x: Nat, +p: U32) -> Out:
  e1(U32.is_le(M.one(), p), x, p)

def e2(end: Bool, x: Nat, +p: U32, +q: U32) -> Out:
  match end:
    case False{{}}:
      stay2(x, p, M.follow(q, p, speed(), M.one()))
    case True{{}}:
      ev1(1n+x, M.lead(q, speed(), M.one()))

def ev2(x: Nat, +p: U32, +q: U32) -> Out:
  e2(U32.is_le(M.one(), p), x, p, q)

def e3(end: Bool, x: Nat, +p: U32, +q: U32, +r: U32) -> Out:
  match end:
    case False{{}}:
      stay3q(x, p, M.follow(q, p, speed(), M.one()), r)
    case True{{}}:
      ev2(1n+x, M.lead(q, speed(), M.one()), r)

def ev3(x: Nat, +p: U32, +q: U32, +r: U32) -> Out:
  e3(U32.is_le(M.one(), p), x, p, q, r)

def moved3(o: Out, {zp()}, {WP3}) -> B.Moved:
  match o:
    case Out{{x, b, lo}}:
      B.Moved{{B.Belt{{load({SIL}, b), lo, 0n}}, {W(sold='x')}}}

def put3(o: Out, {zp(skip=('b3', 'lo3', 'n3'))}, {WP3}) -> St:
  match o:
    case Out{{x, b, lo}}:
      St{{{Z(b3='b', lo3='lo', n3='0n')}, 3n <> done, todo, x, lost}}

def settled3(o: Out, {zp()}, {WP3}) ->
    {{B.settle(3n, moved3(o, {za()}, {W3})) == wk(put3(o, {za_skip(('b3', 'lo3', 'n3'))}, {W3})) : B.Work}}:
  match o:
    case Out{{x, b, lo}}:
      {{==}}

def one3.at(end: Bool, {zp()}, {ENV}, +p: U32, {WP}) ->
    {{B.one.go(B.exits(end, {PARTS}, t, {LANE3}, {SIL}, {W()}), {SIL}, p, {W()}) ==
     moved3(e1(end, sold, p), {za()}, {W3}) : B.Moved}}:
  match end:
    case False{{}}:
      {{==}}
    case True{{}}:
      {{==}}

def move1_3({zp()}, {ENV}, +p: U32, {WP}) ->
    {{B.move1({SIL}, p, {PARTS}, t, {LANE3}, {W()}) == moved3(ev1(sold, p), {za()}, {W3}) : B.Moved}}:
  one3.at(U32.is_le(M.one(), p), {za()}, {ENVA}, p, {WA})

def two3.at(end: Bool, {zp()}, {ENV}, +p: U32, +q: U32, {WP}) ->
    {{B.two.go(B.exits(end, {PARTS}, t, {LANE3}, {SIL}, {W()}), {SIL}, p, {SIL}, q, speed(), M.one(), {PARTS}, t, {LANE3}, {W()}) ==
     moved3(e2(end, sold, p, q), {za()}, {W3}) : B.Moved}}:
  match end:
    case False{{}}:
      {{==}}
    case True{{}}:
      move1_3({za()}, {ENVA}, M.lead(q, speed(), M.one()), done, todo, 1n+sold, lost)

def move2_3({zp()}, {ENV}, +p: U32, +q: U32, {WP}) ->
    {{B.move2({SIL}, p, {SIL}, q, speed(), M.one(), {PARTS}, t, {LANE3}, {W()}) == moved3(ev2(sold, p, q), {za()}, {W3}) : B.Moved}}:
  two3.at(U32.is_le(M.one(), p), {za()}, {ENVA}, p, q, {WA})

def three3.at(end: Bool, {zp()}, {ENV}, +p: U32, +q: U32, +r: U32, {WP}) ->
    {{B.three.go(B.exits(end, {PARTS}, t, {LANE3}, {SIL}, {W()}), {SIL}, p, {SIL}, q, {SIL}, r, speed(), M.one(), {PARTS}, t, {LANE3}, {W()}) ==
     moved3(e3(end, sold, p, q, r), {za()}, {W3}) : B.Moved}}:
  match end:
    case False{{}}:
      {{==}}
    case True{{}}:
      move2_3({za()}, {ENVA}, M.lead(q, speed(), M.one()), r, done, todo, 1n+sold, lost)

def move3_3({zp()}, {ENV}, +p: U32, +q: U32, +r: U32, {WP}) ->
    {{B.move3({SIL}, p, {SIL}, q, {SIL}, r, speed(), M.one(), {PARTS}, t, {LANE3}, {W()}) == moved3(ev3(sold, p, q, r), {za()}, {W3}) : B.Moved}}:
  three3.at(U32.is_le(M.one(), p), {za()}, {ENVA}, p, q, r, {WA})

def vis3(z: Z, {WP}) -> St:
  match z:
    case Z{{{zpat()}}}:
      match b3:
        case P0{{}}:
          rest(Nat.is_eq(nap(n3), 60n), {Z(b3='P0{}', lo3='M.one()', n3='nap(n3)')}, 3n, {WA})
        case P1{{+p}}:
          put3(ev1(sold, M.lead(p, speed(), M.one())), {za_skip(('b3', 'lo3', 'n3'))}, {W3})
        case P2{{+p, +q}}:
          put3(ev2(sold, M.lead(p, speed(), M.one()), q), {za_skip(('b3', 'lo3', 'n3'))}, {W3})
        case P3{{+p, +q, +r}}:
          put3(ev3(sold, M.lead(p, speed(), M.one()), q, r), {za_skip(('b3', 'lo3', 'n3'))}, {W3})

def idle3(gone: Bool, +d: Nat, {zp(skip=('b3',))}, {WP}) ->
    {{B.requeue(gone, B.Belt{{M.Empty{{}}, M.one(), d}}, 3n, {W(Z(b3='P0{}'))}) ==
     wk(rest(gone, {Z(b3='P0{}', lo3='M.one()', n3='d')}, 3n, {WA})) : B.Work}}:
  match gone:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def visit3(b3: Pos, {zp(skip=('b3',))}, {ENV}, {WP}) ->
    {{B.visit(Some{{B.Belt{{load({SIL}, b3), lo3, n3}}}}, Some{{belt(Some{{7n}})}}, {PARTS}, t, 3n, {W()}) ==
     wk(vis3({Z()}, {WA})) : B.Work}}:
  match b3:
    case P0{{}}:
      idle3(Nat.is_eq(nap(n3), 60n), nap(n3), {za_skip(('b3',))}, {WA})
    case P1{{+p}}:
      %Equal.sym(B.Moved, B.move1({SIL}, M.lead(p, speed(), M.one()), {PARTS}, t, {LANE3}, {W(Z(b3='P1{p}'))}),
        moved3(ev1(sold, M.lead(p, speed(), M.one())), {za(b3='P1{p}')}, {W3}),
        move1_3({za(b3='P1{p}')}, {ENVA}, M.lead(p, speed(), M.one()), {WA})) :
        {{B.settle(3n, _) == wk(put3(ev1(sold, M.lead(p, speed(), M.one())), {za_skip(('b3', 'lo3', 'n3'))}, {W3})) : B.Work}}
      settled3(ev1(sold, M.lead(p, speed(), M.one())), {za(b3='P1{p}')}, {W3})
    case P2{{+p, +q}}:
      %Equal.sym(B.Moved, B.move2({SIL}, M.lead(p, speed(), M.one()), {SIL}, q, speed(), M.one(), {PARTS}, t, {LANE3}, {W(Z(b3='P2{p, q}'))}),
        moved3(ev2(sold, M.lead(p, speed(), M.one()), q), {za(b3='P2{p, q}')}, {W3}),
        move2_3({za(b3='P2{p, q}')}, {ENVA}, M.lead(p, speed(), M.one()), q, {WA})) :
        {{B.settle(3n, _) == wk(put3(ev2(sold, M.lead(p, speed(), M.one()), q), {za_skip(('b3', 'lo3', 'n3'))}, {W3})) : B.Work}}
      settled3(ev2(sold, M.lead(p, speed(), M.one()), q), {za(b3='P2{p, q}')}, {W3})
    case P3{{+p, +q, +r}}:
      %Equal.sym(B.Moved, B.move3({SIL}, M.lead(p, speed(), M.one()), {SIL}, q, {SIL}, r, speed(), M.one(), {PARTS}, t, {LANE3}, {W(Z(b3='P3{p, q, r}'))}),
        moved3(ev3(sold, M.lead(p, speed(), M.one()), q, r), {za(b3='P3{p, q, r}')}, {W3}),
        move3_3({za(b3='P3{p, q, r}')}, {ENVA}, M.lead(p, speed(), M.one()), q, r, {WA})) :
        {{B.settle(3n, _) == wk(put3(ev3(sold, M.lead(p, speed(), M.one()), q, r), {za_skip(('b3', 'lo3', 'n3'))}, {W3})) : B.Work}}
      settled3(ev3(sold, M.lead(p, speed(), M.one()), q, r), {za(b3='P3{p, q, r}')}, {W3})

# ---- The two empty belts, the node and the sink ----

def vis5(z: Z, {WP}) -> St:
  match z:
    case Z{{{zpat()}}}:
      rest(Nat.is_eq(nap(n5), 60n), {Z(n5='nap(n5)')}, 5n, {WA})

def vis6(z: Z, {WP}) -> St:
  match z:
    case Z{{{zpat()}}}:
      rest(Nat.is_eq(nap(n6), 60n), {Z(n6='nap(n6)')}, 6n, {WA})

def idle5(gone: Bool, +d: Nat, {zp()}, {WP}) ->
    {{B.requeue(gone, B.Belt{{M.Empty{{}}, M.one(), d}}, 5n, {W()}) == wk(rest(gone, {Z(n5='d')}, 5n, {WA})) : B.Work}}:
  match gone:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def idle6(gone: Bool, +d: Nat, {zp()}, {WP}) ->
    {{B.requeue(gone, B.Belt{{M.Empty{{}}, M.one(), d}}, 6n, {W()}) == wk(rest(gone, {Z(n6='d')}, 6n, {WA})) : B.Work}}:
  match gone:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def visit5({zp()}, {ENV}, {WP}) ->
    {{B.visit(Some{{B.Belt{{M.Empty{{}}, M.one(), n5}}}}, Some{{belt(Some{{1n}})}}, {PARTS}, t, 5n, {W()}) == wk(vis5({Z()}, {WA})) : B.Work}}:
  idle5(Nat.is_eq(nap(n5), 60n), nap(n5), {za()}, {WA})

def visit6({zp()}, {ENV}, {WP}) ->
    {{B.visit(Some{{B.Belt{{M.Empty{{}}, M.one(), n6}}}}, Some{{belt(Some{{2n}})}}, {PARTS}, t, 6n, {W()}) == wk(vis6({Z()}, {WA})) : B.Work}}:
  idle6(Nat.is_eq(nap(n6), 60n), nap(n6), {za()}, {WA})

def visit4({zp()}, {ENV}, {WP}) ->
    {{B.visit(Some{{B.Still{{}}}}, Some{{B.Fixed{{}}}}, {PARTS}, t, 4n, {W()}) == wk(St{{{Z()}, 4n <> done, todo, sold, lost}}) : B.Work}}:
  {{==}}

def visit7({zp()}, {ENV}, {WP}) ->
    {{B.visit(Some{{B.Still{{}}}}, Some{{B.Sink{{}}}}, {PARTS}, t, 7n, {W()}) == wk(St{{{Z()}, 7n <> done, todo, sold, lost}}) : B.Work}}:
  {{==}}

# An index past the last block: the update loop is lost.
def visit8(+i: Nat, {zp()}, {ENV}, {WP}) ->
    {{B.visit(None{{}}, None{{}}, {PARTS}, t, (8n+i), {W()}) == wk(St{{{Z()}, (8n+i) <> done, todo, sold, True{{}}}}) : B.Work}}:
  {{==}}
''')

# ---- the smelter ----
PK = 'parts(g, fu, near)'
ENVK = '+ks: +List<Which>, +g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick'
ENVKA = 'ks, g, fu, near, t'
P0_ = 'B.plain(0n)'
SO = 'B.silicon_only()'
ACC3 = f'B.accepts(3n, {PK}, cells({Z()}), Some{{3n}}, Some{{belt(Some{{7n}})}}, Some{{B.Belt{{load({SIL}, b3), lo3, n3}}}}, Game.East{{}}, {P0_}, {SIL})'
NOW = 'Bool.not(Bool.xor(Nat.is_le(turn, k), late))'
OPEN = 'U32.is_le(M.gap(), lo3)'
def Wpush(b3='b3'):
    return W(Z(b3='pushed(%s)' % b3, n3='0n'), todo='M.wake(Nat.is_eq(n3, 60n), 3n, todo)')
OLD = '+a0: Nat, +s0: Nat, +m0: Nat, +pr0: U32, +tn0: Nat'
OLDA = 'a0, s0, m0, pr0, tn0'
OTH = '+b1: Pos, +lo1: U32, +n1: Nat, +b2: Pos, +lo2: U32, +n2: Nat, +lo3: U32, +n5: Nat, +n6: Nat'
OTHA = 'b1, lo1, n1, b2, lo2, n2, lo3, n5, n6'
Z0 = Z(a='a0', s='s0', m='m0', pr='pr0', tn='tn0')
def W0(todo='todo', b3='b3', n3='n3'):
    return W(Z(a='a0', s='s0', m='m0', pr='pr0', tn='tn0', b3=b3, n3=n3), todo=todo)
def Wpush0():
    return W(Z(a='a0', s='s0', m='m0', pr='pr0', tn='tn0', b3='pushed(b3)', n3='0n'), todo='M.wake(Nat.is_eq(n3, 60n), 3n, todo)')
E3 = '+e: {%s == open : Bool}' % OPEN

emit(f'''
# ---- The smelter's neighbours ----

# The smelter touches the coal belt, the sand belt, the outlet belt and the node.
type Which is Data:
  N1{{}}
  N2{{}}
  N3{{}}
  N4{{}}

def wayk(k: Which) -> B.Way:
  match k:
    case N1{{}}:
      way(1n, Game.West{{}})
    case N2{{}}:
      way(2n, Game.West{{}})
    case N3{{}}:
      way(3n, Game.East{{}})
    case N4{{}}:
      way(4n, Game.East{{}})

def ways(ks: +List<Which>) -> +List<B.Way>:
  match ks:
    case Nil{{}}:
      Nil{{}}
    case Con{{k, r}}:
      wayk(k) <> ways(r)

# The outlet belt takes a silicon from the smelter when its entrance is open
# and it holds fewer than three items.
def can3(open: Bool, b3: Pos) -> Bool:
  match open:
    case False{{}}:
      False{{}}
    case True{{}}:
      match b3:
        case P0{{}}:
          True{{}}
        case P1{{p}}:
          True{{}}
        case P2{{p, q}}:
          True{{}}
        case P3{{p, q, r}}:
          False{{}}

def pushed(b: Pos) -> Pos:
  match b:
    case P0{{}}:
      P1{{0}}
    case P1{{p}}:
      P2{{p, 0}}
    case P2{{p, q}}:
      P3{{p, q, 0}}
    case P3{{p, q, r}}:
      P3{{p, q, r}}

def mpick(h: Bool, k: Nat, later: Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match h:
    case True{{}}:
      Some{{k}}
    case False{{}}:
      later

# Where the search of the neighbours finds the outlet belt: its place in the list.
def mseek(ks: +List<Which>, +k: Nat, +turn: Nat, +late: Bool, +ok: Bool) -> Maybe<&2, Nat>:
  match ks:
    case Nil{{}}:
      None{{}}
    case Con{{N1{{}}, r}}:
      mseek(r, 1n+k, turn, late, ok)
    case Con{{N2{{}}, r}}:
      mseek(r, 1n+k, turn, late, ok)
    case Con{{N3{{}}, r}}:
      mpick({NOW} && ok, k, mseek(r, 1n+k, turn, late, ok))
    case Con{{N4{{}}, r}}:
      mseek(r, 1n+k, turn, late, ok)

def mor(x: Maybe<&2, Nat>, y: Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match x:
    case Some{{k}}:
      Some{{k}}
    case None{{}}:
      y

def mscan(+ks: +List<Which>, +turn: Nat, +ok: Bool) -> Maybe<&2, Nat>:
  mor(mseek(ks, 0n, turn, True{{}}, ok), mseek(ks, 0n, turn, False{{}}, ok))

def sought(x: Maybe<&2, Nat>) -> Maybe<&2, B.Found>:
  match x:
    case None{{}}:
      None{{}}
    case Some{{k}}:
      Some{{B.Found{{k, 3n, Game.East{{}}, {SIL}}}}}

def wanted(h: Bool) -> Maybe<&2, M.Item>:
  match h:
    case True{{}}:
      Some{{{SIL}}}
    case False{{}}:
      None{{}}

def can_open(b3: Pos, +lo3: U32) -> {{B.taken(B.belt_in(True{{}}, load({SIL}, b3), {SIL}, 0, lo3)) == can3(True{{}}, b3) : Bool}}:
  match b3:
    case P0{{}}:
      {{==}}
    case P1{{p}}:
      {{==}}
    case P2{{p, q}}:
      {{==}}
    case P3{{p, q, r}}:
      {{==}}

def acc3(open: Bool, {zp()}, {E3}, +g: U32, +fu: U32, +near: +List<B.Way>) -> {{{ACC3} == can3(open, b3) : Bool}}:
  match open:
    case True{{}}:
      %Equal.sym(Bool, {OPEN}, True{{}}, e) : {{B.taken(B.belt_in(_ && True{{}}, load({SIL}, b3), {SIL}, 0, lo3)) == can3(True{{}}, b3) : Bool}}
      can_open(b3, lo3)
    case False{{}}:
      %Equal.sym(Bool, {OPEN}, False{{}}, e) : {{B.taken(B.belt_in(_ && True{{}}, load({SIL}, b3), {SIL}, 0, lo3)) == False{{}} : Bool}}
      {{==}}
''')
for k in ['N1', 'N2', 'N4']:
    emit(f'''
def due_{k}(now: Bool, {zp()}, +g: U32, +fu: U32, +near: +List<B.Way>) ->
    {{B.due(now, {PK}, cells({Z()}), {P0_}, {SO}, wayk({k}{{}})) == None{{}} : Maybe<&2, M.Item>}}:
  match now:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}
''')
def seek_side(k):
    return f'''      %Equal.sym(Maybe<&2, M.Item>, B.due({NOW}, {PK}, cells({Z()}), {P0_}, {SO}, wayk({k}{{}})), None{{}},
        due_{k}({NOW}, {za()}, g, fu, near)) :
        {{B.found(_, wayk({k}{{}}), k, u => B.seek(ways(r), 1n+k, turn, late, {PK}, cells({Z()}), {P0_}, {SO})) ==
         sought(mseek(r, 1n+k, turn, late, ok)) : Maybe<&2, B.Found>}}
      seek_eq(r, 1n+k, turn, late, ok, {za()}, g, fu, near, e3)'''
emit(f'''
def first3_w(ok: Bool) -> {{B.first3(False{{}}, False{{}}, ok) == wanted(ok) : Maybe<&2, M.Item>}}:
  match ok:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def due_N3(now: Bool, +ok: Bool, {zp()}, +g: U32, +fu: U32, +near: +List<B.Way>, +e3: {{{ACC3} == ok : Bool}}) ->
    {{B.due(now, {PK}, cells({Z()}), {P0_}, {SO}, wayk(N3{{}})) == wanted(now && ok) : Maybe<&2, M.Item>}}:
  match now:
    case True{{}}:
      %Equal.sym(Bool, {ACC3}, ok, e3) : {{B.first3(False{{}}, False{{}}, _) == wanted(ok) : Maybe<&2, M.Item>}}
      first3_w(ok)
    case False{{}}:
      {{==}}

def found_w(h: Bool, +k: Nat, rest: Unit -> Maybe<&2, B.Found>, later: Maybe<&2, Nat>,
  e: {{rest(Unit{{}}) == sought(later) : Maybe<&2, B.Found>}}) ->
    {{B.found(wanted(h), wayk(N3{{}}), k, rest) == sought(mpick(h, k, later)) : Maybe<&2, B.Found>}}:
  match h:
    case True{{}}:
      {{==}}
    case False{{}}:
      e

# The search finds the outlet belt or nothing, whatever the order of the neighbours.
def seek_eq(ks: +List<Which>, +k: Nat, +turn: Nat, +late: Bool, +ok: Bool, {zp()}, +g: U32, +fu: U32, +near: +List<B.Way>,
  +e3: {{{ACC3} == ok : Bool}}) ->
    {{B.seek(ways(ks), k, turn, late, {PK}, cells({Z()}), {P0_}, {SO}) == sought(mseek(ks, k, turn, late, ok)) : Maybe<&2, B.Found>}}:
  match ks:
    case Nil{{}}:
      {{==}}
    case Con{{N1{{}}, +r}}:
{seek_side('N1')}
    case Con{{N2{{}}, +r}}:
{seek_side('N2')}
    case Con{{N3{{}}, +r}}:
      %Equal.sym(Maybe<&2, M.Item>, B.due({NOW}, {PK}, cells({Z()}), {P0_}, {SO}, wayk(N3{{}})), wanted({NOW} && ok),
        due_N3({NOW}, ok, {za()}, g, fu, near, e3)) :
        {{B.found(_, wayk(N3{{}}), k, u => B.seek(ways(r), 1n+k, turn, late, {PK}, cells({Z()}), {P0_}, {SO})) ==
         sought(mpick({NOW} && ok, k, mseek(r, 1n+k, turn, late, ok))) : Maybe<&2, B.Found>}}
      found_w({NOW} && ok, k, u => B.seek(ways(r), 1n+k, turn, late, {PK}, cells({Z()}), {P0_}, {SO}),
        mseek(r, 1n+k, turn, late, ok), seek_eq(r, 1n+k, turn, late, ok, {za()}, g, fu, near, e3))
    case Con{{N4{{}}, +r}}:
{seek_side('N4')}

def or_eq(x: Maybe<&2, Nat>, +ks: +List<Which>, +turn: Nat, +ok: Bool, {zp()}, +g: U32, +fu: U32, +near: +List<B.Way>,
  +e3: {{{ACC3} == ok : Bool}}) ->
    {{B.or_early(sought(x), ways(ks), turn, {PK}, cells({Z()}), {P0_}, {SO}) ==
     sought(mor(x, mseek(ks, 0n, turn, False{{}}, ok))) : Maybe<&2, B.Found>}}:
  match x:
    case Some{{k}}:
      {{==}}
    case None{{}}:
      seek_eq(ks, 0n, turn, False{{}}, ok, {za()}, g, fu, near, e3)

def scan_eq(+ks: +List<Which>, +turn: Nat, +ok: Bool, {zp()}, +g: U32, +fu: U32, +near: +List<B.Way>,
  +e3: {{{ACC3} == ok : Bool}}) ->
    {{B.scan(ways(ks), turn, {PK}, cells({Z()}), {P0_}, {SO}) == sought(mscan(ks, turn, ok)) : Maybe<&2, B.Found>}}:
  %Equal.sym(Maybe<&2, B.Found>, B.seek(ways(ks), 0n, turn, True{{}}, {PK}, cells({Z()}), {P0_}, {SO}),
    sought(mseek(ks, 0n, turn, True{{}}, ok)), seek_eq(ks, 0n, turn, True{{}}, ok, {za()}, g, fu, near, e3)) :
    {{B.or_early(_, ways(ks), turn, {PK}, cells({Z()}), {P0_}, {SO}) == sought(mscan(ks, turn, ok)) : Maybe<&2, B.Found>}}
  or_eq(mseek(ks, 0n, turn, True{{}}, ok), ks, turn, ok, {za()}, g, fu, near, e3)
''')

emit(f'''
# ---- The smelter, in short ----

def and_false(b: Bool) -> {{b && False{{}} == False{{}} : Bool}}:
  match b:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def mseek_no(ks: +List<Which>, +k: Nat, +turn: Nat, +late: Bool) -> {{mseek(ks, k, turn, late, False{{}}) == None{{}} : Maybe<&2, Nat>}}:
  match ks:
    case Nil{{}}:
      {{==}}
    case Con{{N1{{}}, r}}:
      mseek_no(r, 1n+k, turn, late)
    case Con{{N2{{}}, r}}:
      mseek_no(r, 1n+k, turn, late)
    case Con{{N3{{}}, +r}}:
      %Equal.sym(Bool, {NOW} && False{{}}, False{{}}, and_false({NOW})) :
        {{mpick(_, k, mseek(r, 1n+k, turn, late, False{{}})) == None{{}} : Maybe<&2, Nat>}}
      mseek_no(r, 1n+k, turn, late)
    case Con{{N4{{}}, r}}:
      mseek_no(r, 1n+k, turn, late)

def mscan_no(+ks: +List<Which>, +turn: Nat) -> {{mscan(ks, turn, False{{}}) == None{{}} : Maybe<&2, Nat>}}:
  %Equal.sym(Maybe<&2, Nat>, mseek(ks, 0n, turn, True{{}}, False{{}}), None{{}}, mseek_no(ks, 0n, turn, True{{}})) :
    {{mor(_, mseek(ks, 0n, turn, False{{}}, False{{}})) == None{{}} : Maybe<&2, Nat>}}
  mseek_no(ks, 0n, turn, False{{}})

def sentz(x: Maybe<&2, Nat>, w: B.Work) -> Maybe<&2, B.Sent>:
  match x:
    case None{{}}:
      None{{}}
    case Some{{k}}:
      Some{{B.Sent{{1n+k, {SIL}, w}}}}

''')

def unload_no(open_, b3c):
    "the proof for a belt that refuses: open False, or three items"
    zc = Z(b3=b3c) if b3c else Z()
    zac = za(b3=b3c) if b3c else za()
    wc = W(zc)
    b3v = b3c or 'b3'
    wp = W(Z(b3='pushed(%s)' % b3v, n3='0n'), todo='M.wake(Nat.is_eq(n3, 60n), 3n, todo)')
    return f'''%Equal.sym(Maybe<&2, B.Found>, B.scan(ways(ks), turn, {PK}, cells({zc}), {P0_}, {SO}), sought(mscan(ks, turn, False{{}})),
        scan_eq(ks, turn, False{{}}, {zac}, g, fu, near, acc3({open_}, {zac}, e, g, fu, near))) :
        {{B.emit(_, {PK}, t, {P0_}, {wc}) == sentz(mscan(ks, turn, False{{}}), {wp}) : Maybe<&2, B.Sent>}}
      %Equal.sym(Maybe<&2, Nat>, mscan(ks, turn, False{{}}), None{{}}, mscan_no(ks, turn)) :
        {{B.emit(sought(_), {PK}, t, {P0_}, {wc}) == sentz(mscan(ks, turn, False{{}}), {wp}) : Maybe<&2, B.Sent>}}
      %Equal.sym(Maybe<&2, Nat>, mscan(ks, turn, False{{}}), None{{}}, mscan_no(ks, turn)) :
        {{None{{}} == sentz(_, {wp}) : Maybe<&2, B.Sent>}}
      {{==}}'''

def unload_ok(b3c):
    zc = Z(b3=b3c); zac = za(b3=b3c); wc = W(zc)
    wp = W(Z(b3='pushed(%s)' % b3c, n3='0n'), todo='M.wake(Nat.is_eq(n3, 60n), 3n, todo)')
    return f'''%Equal.sym(Maybe<&2, B.Found>, B.scan(ways(ks), turn, {PK}, cells({zc}), {P0_}, {SO}), sought(mscan(ks, turn, True{{}})),
            scan_eq(ks, turn, True{{}}, {zac}, g, fu, near, acc3(True{{}}, {zac}, e, g, fu, near))) :
            {{B.emit(_, {PK}, t, {P0_}, {wc}) == sentz(mscan(ks, turn, True{{}}), {wp}) : Maybe<&2, B.Sent>}}
          emit_ok_{b3c[:2]}(mscan(ks, turn, True{{}}), {za_skip(('b3',))}, e, {b3c[3:-1] + ', ' if len(b3c) > 4 else ''}g, fu, near, t, {WA})'''

for (nm, b3c, extra) in [('P0', 'P0{}', ''), ('P1', 'P1{p}', '+p: U32, '), ('P2', 'P2{p, q}', '+p: U32, +q: U32, ')]:
    zc = Z(b3=b3c); wc = W(zc)
    wp = W(Z(b3='pushed(%s)' % b3c, n3='0n'), todo='M.wake(Nat.is_eq(n3, 60n), 3n, todo)')
    emit(f'''
def emit_ok_{nm}(x: Maybe<&2, Nat>, {zp(skip=('b3',))}, +e: {{{OPEN} == True{{}} : Bool}}, {extra}+g: U32, +fu: U32, +near: +List<B.Way>, +t: B.Tick, {WP}) ->
    {{B.emit(sought(x), {PK}, t, {P0_}, {wc}) == sentz(x, {wp}) : Maybe<&2, B.Sent>}}:
  match x:
    case None{{}}:
      {{==}}
    case Some{{k}}:
      %Equal.sym(Bool, {OPEN}, True{{}}, e) :
        {{Some{{B.Sent{{1n+k, {SIL}, B.stored(B.belt_in(_ && True{{}}, load({SIL}, {b3c}), {SIL}, 0, lo3), Nat.is_eq(n3, 60n), Some{{3n}}, {wc})}}}} ==
         Some{{B.Sent{{1n+k, {SIL}, {wp}}}}} : Maybe<&2, B.Sent>}}
      {{==}}
''')

emit(f'''
# The smelter offers a silicon: the outlet belt takes it or nobody does.
def unload_eq(open: Bool, +b3: Pos, {zp(skip=('b3',))}, {E3}, +ks: +List<Which>, +turn: Nat, {ENV}, {WP}) ->
    {{B.unload({PK}, t, 0n, ways(ks), turn, {SO}, {W()}) == sentz(mscan(ks, turn, can3(open, b3)), {Wpush()}) : Maybe<&2, B.Sent>}}:
  match open:
    case False{{}}:
      {unload_no('False{}', None)}
    case True{{}}:
      match b3:
        case P0{{}}:
          {unload_ok('P0{}')}
        case P1{{+p}}:
          {unload_ok('P1{p}')}
        case P2{{+p, +q}}:
          {unload_ok('P2{p, q}')}
        case P3{{+p, +q, +r}}:
          {unload_no('True{}', 'P3{p, q, r}').replace(chr(10) + '      ', chr(10) + '          ')}
''')

OVF = 'a, s, m, pr, tn, b3, n3, todo'
MS = 'mscan(ks, tn, can3(open, b3))'
emit(f'''
# What the smelter's update changes: its own cell, the outlet belt's items and
# idle ticks, and the update order (a sleeping outlet belt is woken).
type Ov is Data:
  Ov{{a: Nat, s: Nat, m: Nat, pr: U32, tn: Nat, b3: Pos, n3: Nat, todo: +List<Nat>}}

# The silicon goes to the outlet belt (found at place k) or into the buffer.
def mcrafted(x: Maybe<&2, Nat>, a: Nat, s: Nat, m: Nat, pr: U32, tn: Nat, b3: Pos, +n3: Nat, todo: +List<Nat>) -> Ov:
  match x:
    case Some{{k}}:
      Ov{{a, s, m, pr, 1n+k, pushed(b3), 0n, M.wake(Nat.is_eq(n3, 60n), 3n, todo)}}
    case None{{}}:
      Ov{{a, s, 1n+m, pr, tn, b3, n3, todo}}

def mheat(unfinished: Bool, c: Nat, s2: Nat, m: Nat, +p: U32, fu: U32, +tn: Nat, +ks: +List<Which>, open: Bool, +b3: Pos,
  +n3: Nat, todo: +List<Nat>) -> Ov:
  match unfinished:
    case True{{}}:
      Ov{{1n+c, 2n+s2, m, M.within(p), tn, b3, n3, todo}}
    case False{{}}:
      mcrafted(mscan(ks, tn, can3(open, b3)), c, s2, m, M.within((p - fu : U32)), tn, b3, n3, todo)

def mcook(ready: Bool, a: Nat, s: Nat, m: Nat, +pr: U32, +tn: Nat, +g: U32, +fu: U32, +ks: +List<Which>, open: Bool, +b3: Pos,
  +n3: Nat, todo: +List<Nat>) -> Ov:
  match ready a s:
    case True{{}} 1n+c 2n+s2:
      mheat(U32.is_lt(M.rounded((pr + g : U32)), fu), c, s2, m, M.rounded((pr + g : U32)), fu, tn, ks, open, b3, n3, todo)
    case _ c s2:
      Ov{{c, s2, m, pr, tn, b3, n3, todo}}

def mdump(fire: Bool, o: Ov, +ks: +List<Which>, open: Bool) -> Ov:
  match fire:
    case False{{}}:
      o
    case True{{}}:
      match o:
        case Ov{{a, s, 0n, pr, tn, b3, n3, todo}}:
          Ov{{a, s, 0n, pr, tn, b3, n3, todo}}
        case Ov{{a, s, 1n+made, pr, +tn, +b3, +n3, todo}}:
          mcrafted(mscan(ks, tn, can3(open, b3)), a, s, made, pr, tn, b3, n3, todo)

# The smelter after its update, before it is put back: the work still holds its old cell.
def moved0(o: Ov, {OLD}, {OTH}, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> B.Moved:
  match o:
    case Ov{{{OVF}}}:
      B.Moved{{B.Smelt{{a, s, m, pr, tn}}, {W0()}}}

def put0(o: Ov, {OTH}, +done: +List<Nat>, +sold: Nat, +lost: Bool) -> St:
  match o:
    case Ov{{{OVF}}}:
      St{{{Z()}, 0n <> done, todo, sold, lost}}

def settled0(o: Ov, {OLD}, {OTH}, +done: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {{B.settle(0n, moved0(o, {OLDA}, {OTHA}, done, sold, lost)) == wk(put0(o, {OTHA}, done, sold, lost)) : B.Work}}:
  match o:
    case Ov{{{OVF}}}:
      {{==}}

def crafted_eq(x: Maybe<&2, Nat>, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, {OLD}, {OTH}, +b3: Pos, +n3: Nat, {WP}) ->
    {{B.crafted(sentz(x, {Wpush0()}), a, s, m, pr, tn, {W0()}) ==
     moved0(mcrafted(x, {OVF}), {OLDA}, {OTHA}, done, sold, lost) : B.Moved}}:
  match x:
    case Some{{k}}:
      {{==}}
    case None{{}}:
      {{==}}

def dumped_eq(x: Maybe<&2, Nat>, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, {OLD}, {OTH}, +b3: Pos, +n3: Nat, {WP}) ->
    {{B.dumped(sentz(x, {Wpush0()}), a, s, m, pr, tn, {W0()}) ==
     moved0(mcrafted(x, {OVF}), {OLDA}, {OTHA}, done, sold, lost) : B.Moved}}:
  match x:
    case Some{{k}}:
      {{==}}
    case None{{}}:
      {{==}}

def heat_eq(unfinished: Bool, +c: Nat, +s2: Nat, +m: Nat, +p: U32, +tn: Nat, {OLD}, {OTH}, +b3: Pos, +n3: Nat, +open: Bool, {E3},
  {ENVK}, {WP}) ->
    {{B.heat(unfinished, c, s2, m, p, fu, tn, {PK}, t, 0n, ways(ks), {W0()}) ==
     moved0(mheat(unfinished, c, s2, m, p, fu, tn, ks, open, b3, n3, todo), {OLDA}, {OTHA}, done, sold, lost) : B.Moved}}:
  match unfinished:
    case True{{}}:
      {{==}}
    case False{{}}:
      %Equal.sym(Maybe<&2, B.Sent>, B.unload({PK}, t, 0n, ways(ks), tn, {SO}, {W0()}), sentz({MS}, {Wpush0()}),
        unload_eq(open, b3, {za_skip(('b3',), a='a0', s='s0', m='m0', pr='pr0', tn='tn0')}, e, ks, tn, g, fu, near, t, {WA})) :
        {{B.crafted(_, c, s2, m, M.within((p - fu : U32)), tn, {W0()}) ==
         moved0(mheat(False{{}}, c, s2, m, p, fu, tn, ks, open, b3, n3, todo), {OLDA}, {OTHA}, done, sold, lost) : B.Moved}}
      crafted_eq({MS}, c, s2, m, M.within((p - fu : U32)), tn, {OLDA}, {OTHA}, b3, n3, {WA})

def cook_eq(ready: Bool, +a: Nat, +s: Nat, +m: Nat, +pr: U32, +tn: Nat, {OTH}, +b3: Pos, +n3: Nat, +open: Bool, {E3},
  {ENVK}, {WP}) ->
    {{B.cook(ready, a, s, m, pr, tn, g, fu, {PK}, t, 0n, ways(ks), {W()}) ==
     moved0(mcook(ready, a, s, m, pr, tn, g, fu, ks, open, b3, n3, todo), a, s, m, pr, tn, {OTHA}, done, sold, lost) : B.Moved}}:
  match ready:
    case False{{}}:
      {{==}}
    case True{{}}:
      match a:
        case 0n:
          {{==}}
        case 1n+(+c):
          match s:
            case 0n:
              {{==}}
            case 1n:
              {{==}}
            case 2n+(+s2):
              heat_eq(U32.is_lt(M.rounded((pr + g : U32)), fu), c, s2, m, M.rounded((pr + g : U32)), tn, 1n+c, 2n+s2, m, pr, tn,
                {OTHA}, b3, n3, open, e, {ENVKA}, {WA})

def dump_eq(fire: Bool, o: Ov, {OLD}, {OTH}, +open: Bool, {E3}, {ENVK}, +done: +List<Nat>, +sold: Nat, +lost: Bool) ->
    {{B.dump(fire, {PK}, t, 0n, ways(ks), moved0(o, {OLDA}, {OTHA}, done, sold, lost)) ==
     moved0(mdump(fire, o, ks, open), {OLDA}, {OTHA}, done, sold, lost) : B.Moved}}:
  match fire:
    case False{{}}:
      {{==}}
    case True{{}}:
      match o:
        case Ov{{+a, +s, 0n, +pr, +tn, +b3, +n3, +todo}}:
          {{==}}
        case Ov{{+a, +s, 1n+made, +pr, +tn, +b3, +n3, +todo}}:
          %Equal.sym(Maybe<&2, B.Sent>, B.unload({PK}, t, 0n, ways(ks), tn, {SO}, {W0()}), sentz({MS}, {Wpush0()}),
            unload_eq(open, b3, {za_skip(('b3',), a='a0', s='s0', m='m0', pr='pr0', tn='tn0')}, e, ks, tn, g, fu, near, t, {WA})) :
            {{B.dumped(_, a, s, made, pr, tn, {W0()}) ==
             moved0(mcrafted({MS}, a, s, made, pr, tn, b3, n3, todo), {OLDA}, {OTHA}, done, sold, lost) : B.Moved}}
          dumped_eq({MS}, a, s, made, pr, tn, {OLDA}, {OTHA}, b3, n3, {WA})

def ready(+t: B.Tick, m: Nat) -> Bool:
  B.warm_of(t) && Nat.is_lt(m, 10n)

# The smelter's update, in short.
def vis0(z: Z, +ks: +List<Which>, +g: U32, +fu: U32, +t: B.Tick, {WP}) -> St:
  match z:
    case Z{{{zpat()}}}:
      put0(mdump(B.fire_of(t), mcook(ready(t, m), a, s, m, pr, tn, g, fu, ks, {OPEN}, b3, n3, todo), ks, {OPEN}),
        {OTHA}, done, sold, lost)

def visit0({zp()}, +ks: +List<Which>, +g: U32, +fu: U32, +t: B.Tick, {WP}) ->
    {{B.visit(Some{{B.Smelt{{a, s, m, pr, tn}}}}, Some{{B.Oven{{True{{}}, g, fu, ways(ks)}}}}, parts(g, fu, ways(ks)), t, 0n, {W()}) ==
     wk(vis0({Z()}, ks, g, fu, t, {WA})) : B.Work}}:
  %Equal.sym(B.Moved, B.cook(ready(t, m), a, s, m, pr, tn, g, fu, parts(g, fu, ways(ks)), t, 0n, ways(ks), {W()}),
    moved0(mcook(ready(t, m), a, s, m, pr, tn, g, fu, ks, {OPEN}, b3, n3, todo), a, s, m, pr, tn, {OTHA}, done, sold, lost),
    cook_eq(ready(t, m), a, s, m, pr, tn, {OTHA}, b3, n3, {OPEN}, {{==}}, ks, g, fu, ways(ks), t, {WA})) :
    {{B.settle(0n, B.dump(B.fire_of(t), parts(g, fu, ways(ks)), t, 0n, ways(ks), _)) == wk(vis0({Z()}, ks, g, fu, t, {WA})) : B.Work}}
  %Equal.sym(B.Moved, B.dump(B.fire_of(t), parts(g, fu, ways(ks)), t, 0n, ways(ks),
      moved0(mcook(ready(t, m), a, s, m, pr, tn, g, fu, ks, {OPEN}, b3, n3, todo), a, s, m, pr, tn, {OTHA}, done, sold, lost)),
    moved0(mdump(B.fire_of(t), mcook(ready(t, m), a, s, m, pr, tn, g, fu, ks, {OPEN}, b3, n3, todo), ks, {OPEN}), a, s, m, pr, tn, {OTHA}, done, sold, lost),
    dump_eq(B.fire_of(t), mcook(ready(t, m), a, s, m, pr, tn, g, fu, ks, {OPEN}, b3, n3, todo), a, s, m, pr, tn, {OTHA}, {OPEN}, {{==}},
      ks, g, fu, ways(ks), t, done, sold, lost)) :
    {{B.settle(0n, _) == wk(vis0({Z()}, ks, g, fu, t, {WA})) : B.Work}}
  settled0(mdump(B.fire_of(t), mcook(ready(t, m), a, s, m, pr, tn, g, fu, ks, {OPEN}, b3, n3, todo), ks, {OPEN}), a, s, m, pr, tn,
    {OTHA}, done, sold, lost)
''')
