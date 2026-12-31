"""Prints explore/fluids/proof/duotick.src: python3 explore/fluids/proof/duotick.py > explore/fluids/proof/duotick.src"""
HEAD = '''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FluidClock.bend as C
import ./FluidCraft.bend as Cr
import ./FluidDuo.bend as Du
import ./FluidDuoSums.bend as S
import ./FluidOne.bend as P
import ./FluidTick.bend as Tk
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./Rate.bend as R
import ./Timing.bend as T

# A whole tick of the two makers of FluidDuo.
# Written by explore/fluids/proof/pre.py from duotick.src, which duotick.py writes.

def went_less(t: Bool, +left: Nat, +new: Nat, +e: {t == False{} : Bool}, h: C.Went(t, left, new)) -> T.Le(1n+new, left):
  match t:
    case False{}:
      A.le_of_eq(1n+new, left, h)
    case True{}:
      Empty.absurd(T.Le(1n+new, left), A.true_false(e))

def ends_some(t: Bool, +left: Nat, +e: {t == False{} : Bool}, h: T.Le(1n, C.Ends(t, left))) -> T.Le(1n, left):
  match t:
    case False{}:
      h
    case True{}:
      Empty.absurd(T.Le(1n, left), A.true_false(e))

def over_seen(+z: C.Brew, +p: U32, +low: T.Under(p, C.full(z)), +e: {U32.is_lt(C.stepped(z, p), C.full(z)) == False{} : Bool}) -> T.Le(1n, P.seen(z, p, C.cut(z, (C.stepped(z, p) - C.full(z) : U32)))):
  %Equal.sym(Bool, P.seen_as(C.by_tick(z), z, p, C.cut(z, (C.stepped(z, p) - C.full(z) : U32))), True{}, Cr.seen_over(C.by_tick(z), z, p, low, e)) : T.Le(1n, M.ones(_))
  {==}

def less_one(+left: Nat, +c: Nat, +o: T.Le(1n, left)) -> T.Le(1n+c, Nat.add(left, Nat.mul(1n, c))):
  @lin{1 + c <= left + 1c | 1 <= left : o}

def same_left(+left: Nat, +new: Nat, +c: Nat, +o: T.Le(1n+new, left)) -> T.Le(1n+new, Nat.add(left, Nat.mul(0n, c))):
  %Equal.sym(Nat, Nat.add(left, 0n), left, A.add_zero(left)) : T.Le(1n+new, _)
  o

# What a maker's turn does to its items a and its craft (left, p); s crafts are done.
def Did(+z: C.Brew, +a: Nat, +left: Nat, +p: U32, +a2: Nat, +left2: Nat, +p2: U32, +s: Nat) -> Data:
  M.Both({Nat.add(s, a2) == a : Nat}, M.Both(C.Wound(z, left2, p2), M.Both(T.Le(left2, C.span(z)), T.Le(s, P.seen(z, p, p2)))))

def Step(+z: C.Brew, +w: Bool, +a: Nat, +left: Nat, +p: U32, +a2: Nat, +left2: Nat, +p2: U32, +s: Nat) -> Type:
  Did(z, a, left, p, a2, left2, p2, s) & S.Used(w, C.span(z), a, left, left2, s)

def items(+z: C.Brew, +a: Nat, +left: Nat, +p: U32, +a2: Nat, +left2: Nat, +p2: U32, +s: Nat, h: Did(z, a, left, p, a2, left2, p2, s)) -> {Nat.add(s, a2) == a : Nat}:
  (x, more) = h
  x

def winds(+z: C.Brew, +a: Nat, +left: Nat, +p: U32, +a2: Nat, +left2: Nat, +p2: U32, +s: Nat, h: Did(z, a, left, p, a2, left2, p2, s)) -> C.Wound(z, left2, p2):
  (x, (y, more)) = h
  y

def short(+z: C.Brew, +a: Nat, +left: Nat, +p: U32, +a2: Nat, +left2: Nat, +p2: U32, +s: Nat, h: Did(z, a, left, p, a2, left2, p2, s)) -> T.Le(left2, C.span(z)):
  (x, (y, (o, more))) = h
  o

def counted(+z: C.Brew, +a: Nat, +left: Nat, +p: U32, +a2: Nat, +left2: Nat, +p2: U32, +s: Nat, h: Did(z, a, left, p, a2, left2, p2, s)) -> T.Le(s, P.seen(z, p, p2)):
  (x, (y, (o, more))) = h
  more

#= Way = +z: C.Brew, +ws: +List<B.Way>, +vs: +List<B.Way>, +fi: Bool, +be: Bool, +tt: Bool
#= Say = z, ws, vs, fi, be, tt
'''
def maker(i):
    # my / other
    me, nr = ('ws', 'vs')[i], str(i)
    def W(a, p, d='done'):
        return f'Du.work(z, a, {a}, p, {p}, c, n5, {d}, todo)' if i else f'Du.work(z, {a}, b, {p}, q, c, n5, {d}, todo)'
    oth = '+a: Nat, +p: U32' if i else '+b: Nat, +q: U32'
    otv = 'a, p' if i else 'b, q'
    x, y = ('b', 'q') if i else ('a', 'p')
    st = f'+c: G.Cell, +n5: Nat, +done: +List<Nat>, +todo: +List<Nat>, {oth}'
    sv = f'c, n5, done, todo, {otv}'
    PT = 'Du.parts(z, ws, vs)'
    def ended(w, r):
        return f'G.settle({i}n, G.dump(fi, {PT}, B.Tick{{fi, be, tt, {w}}}, {i}n, {me}, {r}))'
    def craft(a, p): return f'G.Craft{{P.maker(z), [{a}, 0n], {p}, 0n}}'
    def visit(w, a, p): return f'G.visit(Some{{{craft(a, p)}}}, Some{{G.Oven{{True{{}}, True{{}}, C.gain(z), C.full(z), {me}}}}}, {PT}, B.Tick{{fi, be, tt, {w}}}, {i}n, {W(a, p)})'
    n = f'{i}'
    s = f'''
# ---- Maker {i} ----

def dump_same{n}(f: Bool, $Way, +w: Bool, +e: Nat, +y: U32, +j: G.Work) -> {{G.dump(f, {PT}, B.Tick{{fi, be, tt, w}}, {i}n, {me}, G.Moved{{{craft('e','y')}, j}}) == G.Moved{{{craft('e','y')}, j}} : G.Moved}}:
  match f:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}

def set{n}($Way, +w: Bool, {st}, +e0: Nat, +y0: U32, +e: Nat, +y: U32) -> {{{ended('w', f"G.Moved{{{craft('e','y')}, {W('e0','y0')}}}")} == {W('e','y',f'{i}n <> done')} : G.Work}}:
  %Equal.sym(G.Moved, G.dump(fi, {PT}, B.Tick{{fi, be, tt, w}}, {i}n, {me}, G.Moved{{{craft('e','y')}, {W('e0','y0')}}}), G.Moved{{{craft('e','y')}, {W('e0','y0')}}}, dump_same{n}(fi, $Say, w, e, y, {W('e0','y0')})) : {{G.settle({i}n, _) == {W('e','y',f'{i}n <> done')} : G.Work}}
  {{==}}

# j: what the turn comes to.
def Turned{n}($Way, +w: Bool, {st}, +e: Nat, +left: Nat, +y: U32, +j: G.Work) -> Type:
  &e2:Nat -> &left2:Nat -> &y2:U32 -> &s:Nat -> {{j == {W('e2','y2',f'{i}n <> done')} : G.Work}} & Step(z, w, e, left, y, e2, left2, y2, s)

def heats{n}(c0: Bool, $Way, {st}, +m: Nat, +left: Nat, +y: U32, +ec: {{U32.is_lt(C.stepped(z, y), C.full(z)) == c0 : Bool}}, +nt: {{C.by_tick(z) == False{{}} : Bool}}, +wound: C.Wound(z, left, y), +most: T.Le(left, C.span(z))) ->
    Turned{n}($Say, True{{}}, {sv}, 1n+m, left, y, {ended('True{}', f"G.heat(c0, P.maker(z), [1n+m, 0n], C.stepped(z, y), C.full(z), 0n, {PT}, B.Tick{{fi, be, tt, True{{}}}}, {i}n, {me}, {W('1n+m','y')})")}):
  match c0:
    case True{{}}:
      goes{n}($Say, {sv}, m, left, y, nt, most, C.wound_on(z, left, y, wound, ec))
    case False{{}}:
      %Equal.sym(Nat, Nat.sub(m, 0n), m, Cr.sub_zero(m)) : Turned{n}($Say, True{{}}, {sv}, 1n+m, left, y, {ended('True{}', f"G.Moved{{G.Craft{{P.maker(z), [_, 0n], C.cut(z, (C.stepped(z, y) - C.full(z) : U32)), 0n}}, {W('1n+m','y')}}}")})
      over{n}($Say, {sv}, m, left, y, ec, nt, C.low_of(z, left, y, wound), C.wound_over(z, left, y, wound, ec))
'''
    goes = f'''
def goes{n}($Way, {st}, +m: Nat, +left: Nat, +y: U32, +nt: {{C.by_tick(z) == False{{}} : Bool}}, +most: T.Le(left, C.span(z)), next: M.Both(C.Went(C.by_tick(z), left, A.pred(left)), C.Wound(z, A.pred(left), C.cut(z, C.stepped(z, y))))) ->
    Turned{n}($Say, True{{}}, {sv}, 1n+m, left, y, {ended('True{}', f"G.Moved{{{craft('1n+m','C.cut(z, C.stepped(z, y))')}, {W('1n+m','y')}}}")}):
  (went, wound2) = next
  +less = {{went_less(C.by_tick(z), left, A.pred(left), nt, went) : T.Le(1n+A.pred(left), left)}}
  (1n+m, (A.pred(left), (C.cut(z, C.stepped(z, y)), (0n, (set{n}($Say, True{{}}, {sv}, 1n+m, y, 1n+m, C.cut(z, C.stepped(z, y))),
    (({{==}}, (wound2, (A.le_trans(A.pred(left), left, C.span(z), A.le_trans(A.pred(left), 1n+A.pred(left), left, A.le_succ(A.pred(left)), less), most), A.zero_le(P.seen(z, y, C.cut(z, C.stepped(z, y))))))), Inl{{same_left(left, A.pred(left), C.span(z), less)}}))))))

def over{n}($Way, {st}, +m: Nat, +left: Nat, +y: U32, +ec: {{U32.is_lt(C.stepped(z, y), C.full(z)) == False{{}} : Bool}}, +nt: {{C.by_tick(z) == False{{}} : Bool}}, +low: T.Under(y, C.full(z)), end: M.Both(M.Both(T.Le(left, C.Ends(C.by_tick(z), left)), T.Le(1n, C.Ends(C.by_tick(z), left))), C.Wound(z, C.span(z), C.cut(z, (C.stepped(z, y) - C.full(z) : U32))))) ->
    Turned{n}($Say, True{{}}, {sv}, 1n+m, left, y, {ended('True{}', f"G.Moved{{{craft('m','C.cut(z, (C.stepped(z, y) - C.full(z) : U32))')}, {W('1n+m','y')}}}")}):
  ((all, some), wound2) = end
  (m, (C.span(z), (C.cut(z, (C.stepped(z, y) - C.full(z) : U32)), (1n, (set{n}($Say, True{{}}, {sv}, 1n+m, y, m, C.cut(z, (C.stepped(z, y) - C.full(z) : U32))),
    (({{==}}, (wound2, (A.le_refl(C.span(z)), over_seen(z, y, low, ec)))), Inl{{less_one(left, C.span(z), ends_some(C.by_tick(z), left, nt, some))}}))))))
'''
    k = s.index(f'\ndef heats{n}(')
    s = s[:k] + goes + s[k:]
    s += f'''
def cooks{n}(c0: Bool, $Way, {st}, +ec: {{c0 == True{{}} : Bool}}, +m: Nat, +left: Nat, +y: U32, +nt: {{C.by_tick(z) == False{{}} : Bool}}, +wound: C.Wound(z, left, y), +most: T.Le(left, C.span(z))) ->
    Turned{n}($Say, True{{}}, {sv}, 1n+m, left, y, {ended('True{}', f"G.cook(c0, P.maker(z), [1n+m, 0n], y, 0n, C.gain(z), C.full(z), {PT}, B.Tick{{fi, be, tt, True{{}}}}, {i}n, {me}, {W('1n+m','y')})")}):
  match c0:
    case True{{}}:
      heats{n}(U32.is_lt(C.stepped(z, y), C.full(z)), $Say, {sv}, m, left, y, {{==}}, nt, wound, most)
    case False{{}}:
      Empty.absurd(Turned{n}($Say, True{{}}, {sv}, 1n+m, left, y, {ended('True{}', f"G.cook(False{{}}, P.maker(z), [1n+m, 0n], y, 0n, C.gain(z), C.full(z), {PT}, B.Tick{{fi, be, tt, True{{}}}}, {i}n, {me}, {W('1n+m','y')})")}), A.false_true(ec))

def rests{n}($Way, +w: Bool, {st}, +e: Nat, +left: Nat, +y: U32, +wound: C.Wound(z, left, y), +most: T.Le(left, C.span(z)), idle: {{e == 0n : Nat}} | {{w == False{{}} : Bool}}) ->
    Turned{n}($Say, w, {sv}, e, left, y, {ended('w', f"G.Moved{{{craft('e','y')}, {W('e','y')}}}")}):
  (e, (left, (y, (0n, (set{n}($Say, w, {sv}, e, y, e, y), (({{==}}, (wound, (most, A.zero_le(P.seen(z, y, y))))), Inr{{idle}}))))))

def turn{n}(w: Bool, e: Nat, $Way, {st}, +left: Nat, +y: U32, +nt: {{C.by_tick(z) == False{{}} : Bool}}, +wound: C.Wound(z, left, y), +most: T.Le(left, C.span(z))) ->
    Turned{n}($Say, w, {sv}, e, left, y, {visit('w','e','y')}):
  match w e:
    case False{{}} +e:
      rests{n}($Say, False{{}}, {sv}, e, left, y, wound, most, Inr{{{{==}}}})
    case True{{}} 0n:
      rests{n}($Say, True{{}}, {sv}, 0n, left, y, wound, most, Inl{{{{==}}}})
    case True{{}} 1n++m:
      cooks{n}((Nat.is_le(1n, 1n+m) && True{{}}), $Say, {sv}, Cr.one_there(m), m, left, y, nt, wound, most)
'''
    return s

print(HEAD + maker(0) + maker(1), end='')
