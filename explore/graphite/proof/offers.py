"""Writes offers.src: a press of the three-press print offers a graphite to its neighbours.

  python3 explore/graphite/proof/offers.py > explore/graphite/proof/offers.src
"""
print('''#include trio.inc

# A press of the three-press print offers a graphite to its neighbours, whatever their order and
# whoever's turn it is. A and B can only give it to the belt out between them, C to nobody.
# Written by explore/graphite/proof/offers.py and pre.py.

type Nb is Data:
  X3{}
  X4{}
  X5{}
  X6{}

# The neighbours of A, B and C, each list in any order.
def way0(x: Nb) -> B.Way:
  match x:
    case X4{}:
      B.Way{4n, Game.East{}}
    case o:
      B.Way{3n, Game.East{}}

def way1(x: Nb) -> B.Way:
  match x:
    case X3{}:
      B.Way{3n, Game.West{}}
    case X4{}:
      B.Way{4n, Game.West{}}
    case X5{}:
      B.Way{5n, Game.East{}}
    case X6{}:
      B.Way{6n, Game.East{}}

def way2(x: Nb) -> B.Way:
  match x:
    case X6{}:
      B.Way{6n, Game.West{}}
    case o:
      B.Way{5n, Game.West{}}

def is4(x: Nb) -> Bool:
  match x:
    case X4{}:
      True{}
    case o:
      False{}

# The belt out is one of them.
def has4(xs: +List<Nb>) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{x, r}:
      is4(x) || has4(r)

# x takes the graphite if it is the belt and that has room.
def takes(x: Nb, c: Bool) -> Maybe<&2, Nat>:
  match x c:
    case X4{} True{}:
      Some{0n}
    case x c:
      None{}

#= C4 = U32.is_lt(M.side_gap(), low4)
#= Side4 = +low4: U32
''')
OFF = 'G.only(0n, None{})'
for r, l in (('P.R1{x}', 'x: U32'), ('P.R2{x, y}', 'x: U32, y: U32'), ('P.R3{x, y, z}', 'x: U32, y: U32, z: U32')):
    n = r[3]
    print(f"""
def open{n}(c: Bool, {', '.join('+' + q for q in l.split(', '))}, +low: U32) -> {{G.first_taken(G.taken(G.belt_in(c && True{{}}, load_of(0n, {r}), 0n, M.middle(), low)), 0n, w => None{{}}) == takes(X4{{}}, lets_in({r}, c)) : Maybe<&2, Nat>}}:
  match c:
    case True{{}}:
      {{==}}
    case False{{}}:
      {{==}}""")
print("""
#= U4 = $PlantT, $PressA, $PressB, $PressC, +b: Bool, +low4: U32, +n4: Nat, +b2: Bool, $Lifts, $Ends
#= u4 = $plantT, $pressA, $pressB, $pressC, b, low4, n4, b2, $lifts, $ends
#= AllP = $PlantT, $All3
#= allp = $plantT, $all3
#= Lets = lets_in(u, $C4)
#= Lists3 = +tk: B.Tick, $Lists, +sold: Nat
#= lists3 = tk, rest, done, sold
def there(m: Maybe<&2, G.Found>) -> Bool:
  match m:
    case Some{x}:
      True{}
    case None{}:
      False{}

def no_found(+x: G.Found, e: {None{} == Some{x} : Maybe<&2, G.Found>}) -> Empty:
  M.clash((%e : {False{} == there(_) : Bool}; {==}))

def takes_none(x: Nb, +c: Bool, +not4: {is4(x) == False{} : Bool}) -> {takes(x, c) == None{} : Maybe<&2, Nat>}:
  match x:
    case X4{}:
      Empty.absurd({takes(X4{}, c) == None{} : Maybe<&2, Nat>}, A.true_false(not4))
    case X3{}:
      {==}
    case X5{}:
      {==}
    case X6{}:
      {==}

def shut(x: Nb) -> {takes(x, False{}) == None{} : Maybe<&2, Nat>}:
  match x:
    case X3{}:
      {==}
    case X4{}:
      {==}
    case X5{}:
      {==}
    case X6{}:
      {==}

# Nobody, or the belt.
def Seen(+dir: Game.Rot, +r: Maybe<&2, G.Found>) -> Type:
  {r == None{} : Maybe<&2, G.Found>} | (&j:Nat -> {r == Some{G.Found{j, 4n, dir, 0n}} : Maybe<&2, G.Found>})
""")
for i, dr in ((0, 'East'), (1, 'West'), (2, 'East')):
    D = f'Game.{dr}{{}}'
    WANT = f'G.wants($Pt, $Cs, B.plain({i}n), {OFF}, way{i}(x))'
    print(f'# ---- Press {"ABC"[i]} ----\n')
    # what each neighbour says
    if i < 2:
        print(f"""def belt_wants{i}(u: P.Ride, $U4) -> {{G.wants($Pt, $Cs, B.plain({i}n), {OFF}, way{i}(X4{{}})) == takes(X4{{}}, $Lets) : Maybe<&2, Nat>}}:
  match u:
    case P.R0{{}}:
      {{==}}
    case P.R1{{+x}}:
      open1($C4, x, low4)
    case P.R2{{+x, +y}}:
      open2($C4, x, y, low4)
    case P.R3{{+x, +y, +z}}:
      open3($C4, x, y, z, low4)

def wants{i}(x: Nb, $AllP) -> {{{WANT} == takes(x, $Lets) : Maybe<&2, Nat>}}:
  match x:
    case X4{{}}:
      belt_wants{i}(u, $u4)
    case X3{{}}:
      {{==}}
    case X5{{}}:
      {{==}}
    case X6{{}}:
      {{==}}
""")
    else:
        print(f"""def wants{i}(x: Nb, $AllP) -> {{{WANT} == None{{}} : Maybe<&2, Nat>}}:
  match x:
    case X4{{}}:
      {{==}}
    case X3{{}}:
      {{==}}
    case X5{{}}:
      {{==}}
    case X6{{}}:
      {{==}}
""")
    MAP = f'ways{i}('
    print(f"""def ways{i}(xs: +List<Nb>) -> +List<B.Way>:
  match xs:
    case Nil{{}}:
      Nil{{}}
    case Con{{x, r}}:
      way{i}(x) <> ways{i}(r)
""")
    SEEK = lambda xs, k, late: f'G.seek(ways{i}({xs}), {k}, turn, {late}, $Pt, $Cs, B.plain({i}n), {OFF})'
    HEAD = lambda now, late, x='x': f'G.found(G.due({now}, $Pt, $Cs, B.plain({i}n), {OFF}, way{i}({x})), way{i}({x}), k, w => {SEEK("rest", "1n+k", late)})'
    HOLE = lambda late: f'G.found(_, way{i}(x), k, w => {SEEK("rest", "1n+k", late)})'
    MF = 'Maybe<&2, G.Found>'
    shutc = '' if i == 2 else ', +ec: {$Lets == False{} : Bool}'
    ecv = '' if i == 2 else ', ec'
    if i == 2:
        no = f'wants{i}(x, $allp)'
    else:
        no = f'Equal.trans(Maybe<&2, Nat>, {WANT}, takes(x, $Lets), None{{}}, wants{i}(x, $allp), (%Equal.sym(Bool, $Lets, False{{}}, ec) : {{takes(x, _) == None{{}} : Maybe<&2, Nat>}}; shut(x)))'
    print(f"""# With no room on the belt, nobody.
def none_now{i}(now: Bool, +x: Nb, +rest: +List<Nb>, +k: Nat, +turn: Nat, +late: Bool, $AllP{shutc}, +more: {{{SEEK('rest', '1n+k', 'late')} == None{{}} : {MF}}}) -> {{{HEAD('now', 'late')} == None{{}} : {MF}}}:
  match now:
    case False{{}}:
      more
    case True{{}}:
      %Equal.sym(Maybe<&2, Nat>, {WANT}, None{{}}, {no}) : {{{HOLE('late')} == None{{}} : {MF}}}
      more

def none{i}(xs: +List<Nb>, +k: Nat, +turn: Nat, +late: Bool, $AllP{shutc}) -> {{{SEEK('xs', 'k', 'late')} == None{{}} : {MF}}}:
  match xs:
    case Nil{{}}:
      {{==}}
    case Con{{+x, +rest}}:
      none_now{i}(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), x, rest, k, turn, late, $allp{ecv}, none{i}(rest, 1n+k, turn, late, $allp{ecv}))

def refused{i}($AllP, +xs: +List<Nb>, +turn: Nat, $Lists3{shutc}) -> {{G.unload($Pt, tk, {i}n, ways{i}(xs), turn, {OFF}, $W3) == None{{}} : Maybe<&2, G.Sent>}}:
  %Equal.sym({MF}, {SEEK('xs', '0n', 'True{}')}, None{{}}, none{i}(xs, 0n, turn, True{{}}, $allp{ecv})) :
    {{G.emit(G.or_early(_, ways{i}(xs), turn, $Pt, $Cs, B.plain({i}n), {OFF}), $Pt, tk, B.plain({i}n), $W3) == None{{}} : Maybe<&2, G.Sent>}}
  %Equal.sym({MF}, {SEEK('xs', '0n', 'False{}')}, None{{}}, none{i}(xs, 0n, turn, False{{}}, $allp{ecv})) :
    {{G.emit(_, $Pt, tk, B.plain({i}n), $W3) == None{{}} : Maybe<&2, G.Sent>}}
  {{==}}
""")
    if i == 2: continue
    yes = f'Equal.trans(Maybe<&2, Nat>, G.wants($Pt, $Cs, B.plain({i}n), {OFF}, way{i}(X4{{}})), takes(X4{{}}, $Lets), Some{{0n}}, wants{i}(X4{{}}, $allp), (%Equal.sym(Bool, $Lets, True{{}}, ec) : {{takes(X4{{}}, _) == Some{{0n}} : Maybe<&2, Nat>}}; {{==}}))'
    yes4 = f'G.wants($Pt, $Cs, B.plain({i}n), {OFF}, way{i}(X4{{}}))'
    H4 = lambda late: f'G.found(_, way{i}(X4{{}}), k, w => {SEEK("rest", "1n+k", late)})'
    skip = lambda x: f'Equal.trans(Maybe<&2, Nat>, G.wants($Pt, $Cs, B.plain({i}n), {OFF}, way{i}({x})), takes({x}, $Lets), None{{}}, wants{i}({x}, $allp), takes_none({x}, $Lets, {{==}}))'
    print(f"""# With room, the belt or nobody, each time round.
def some_now{i}(now: Bool, x: Nb, +rest: +List<Nb>, +k: Nat, +turn: Nat, +late: Bool, $AllP, +ec: {{$Lets == True{{}} : Bool}}, more: Seen({D}, {SEEK('rest', '1n+k', 'late')})) -> Seen({D}, {HEAD('now', 'late')}):
  match now x:
    case False{{}} +x:
      more
    case True{{}} X4{{}}:
      %Equal.sym(Maybe<&2, Nat>, {yes4}, Some{{0n}}, {yes}) : Seen({D}, {H4('late')})
      Inr{{(k, {{==}})}}""")
    for x in ('X3{}', 'X5{}', 'X6{}'):
        print(f"""    case True{{}} {x}:
      %Equal.sym(Maybe<&2, Nat>, G.wants($Pt, $Cs, B.plain({i}n), {OFF}, way{i}({x})), None{{}}, {skip(x)}) : Seen({D}, G.found(_, way{i}({x}), k, w => {SEEK("rest", "1n+k", "late")}))
      more""")
    E_ = lambda late: SEEK('xs', 'k', late)
    print(f"""
def some{i}(xs: +List<Nb>, +k: Nat, +turn: Nat, +late: Bool, $AllP, +ec: {{$Lets == True{{}} : Bool}}) -> Seen({D}, {E_('late')}):
  match xs:
    case Nil{{}}:
      Inl{{{{==}}}}
    case Con{{+x, +rest}}:
      some_now{i}(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), x, rest, k, turn, late, $allp, ec, some{i}(rest, 1n+k, turn, late, $allp, ec))

#= Is{i} = Some{{G.Found{{j, 4n, {D}, 0n}}}} : {MF}
# In one of the two rounds it is found.
def Either{i}(+a: {MF}, +c: {MF}) -> Type:
  (&j:Nat -> {{a == $Is{i}}}) | (&j:Nat -> {{c == $Is{i}}})

def either_now{i}(at: Bool, x: Nb, +rest: +List<Nb>, +k: Nat, +turn: Nat, $AllP, +ec: {{$Lets == True{{}} : Bool}}, +has: {{is4(x) || has4(rest) == True{{}} : Bool}}, later: @+h:{{has4(rest) == True{{}} : Bool}} -> Either{i}({SEEK('rest', '1n+k', 'True{}')}, {SEEK('rest', '1n+k', 'False{}')})) ->
    Either{i}({HEAD('Bool.not(Bool.xor(at, True{}))', 'True{}')}, {HEAD('Bool.not(Bool.xor(at, False{}))', 'False{}')}):
  match at x:
    case True{{}} X4{{}}:
      %Equal.sym(Maybe<&2, Nat>, {yes4}, Some{{0n}}, {yes}) : Either{i}({H4('True{}')}, {SEEK('rest', '1n+k', 'False{}')})
      Inl{{(k, {{==}})}}
    case False{{}} X4{{}}:
      %Equal.sym(Maybe<&2, Nat>, {yes4}, Some{{0n}}, {yes}) : Either{i}({SEEK('rest', '1n+k', 'True{}')}, {H4('False{}')})
      Inr{{(k, {{==}})}}""")
    for x in ('X3{}', 'X5{}', 'X6{}'):
        h = f'G.found(_, way{i}({x}), k, w => {{}})'
        for at in (1, 0):
            A_ = f'G.found(_, way{i}({x}), k, w => {SEEK("rest", "1n+k", "True{}")})' if at else SEEK('rest', '1n+k', 'True{}')
            B_ = SEEK('rest', '1n+k', 'False{}') if at else f'G.found(_, way{i}({x}), k, w => {SEEK("rest", "1n+k", "False{}")})'
            print(f"""    case {'True' if at else 'False'}{{}} {x}:
      %Equal.sym(Maybe<&2, Nat>, G.wants($Pt, $Cs, B.plain({i}n), {OFF}, way{i}({x})), None{{}}, {skip(x)}) : Either{i}({A_}, {B_})
      later(has)""")
    print(f"""
def either{i}(xs: +List<Nb>, +k: Nat, +turn: Nat, $AllP, +ec: {{$Lets == True{{}} : Bool}}, +has: {{has4(xs) == True{{}} : Bool}}) -> Either{i}({E_('True{}')}, {E_('False{}')}):
  match xs:
    case Nil{{}}:
      Empty.absurd(Either{i}(None{{}}, None{{}}), M.clash(has))
    case Con{{+x, +rest}}:
      either_now{i}(Nat.is_le(turn, k), x, rest, k, turn, $allp, ec, has, +h => either{i}(rest, 1n+k, turn, $allp, ec, h))

#= Early{i} = {SEEK('xs', '0n', 'False{}')}
#= Late{i} = {SEEK('xs', '0n', 'True{}')}
#= Found{i} = &j:Nat -> {{G.or_early(_, ways{i}(xs), turn, $Pt, $Cs, B.plain({i}n), {OFF}) == $Is{i}}}
def found_by{i}(+xs: +List<Nb>, +turn: Nat, $AllP, late: Seen({D}, $Late{i}), both: Either{i}($Late{i}, $Early{i})) -> &j:Nat -> {{G.scan(ways{i}(xs), turn, $Pt, $Cs, B.plain({i}n), {OFF}) == $Is{i}}}:
  match late both:
    case Inr{{q}} both:
      (+j, its) = q
      %Equal.sym({MF}, $Late{i}, Some{{G.Found{{j, 4n, {D}, 0n}}}}, its) : $Found{i}
      (j, {{==}})
    case Inl{{none}} Inr{{q}}:
      %Equal.sym({MF}, $Late{i}, None{{}}, none) : $Found{i}
      q
    case Inl{{none}} Inl{{q}}:
      (+j, its) = q
      Empty.absurd($Found{i}, no_found(G.Found{{j, 4n, {D}, 0n}}, Equal.trans({MF}, None{{}}, $Late{i}, Some{{G.Found{{j, 4n, {D}, 0n}}}}, Equal.sym({MF}, $Late{i}, None{{}}, none), its)))
""".replace(f'Empty.absurd($Found{i}, ', f'Empty.absurd(&j:Nat -> {{G.scan(ways{i}(xs), turn, $Pt, $Cs, B.plain({i}n), {OFF}) == $Is{i}}}, '))
    LAID = 'G.Work{cells3($pressA, $pressB, $pressC, b, more(u, M.middle()), low_of(u, low4), 0n, b2, $lifts, $ends), done, M.wake(Nat.is_eq(nap_of(u, n4), 60n), 4n, rest), sold, False{}, False{}}'
    HD = f'G.hand(3n, $Pt, tk, Some{{4n}}, G.part_at($Pt, Some{{4n}}), G.cell_at($Cs, Some{{4n}}), {D}, B.plain({i}n), 0n, $W3)'
    print(f"#= Laid4 = {LAID}")
    for n, vs, ld in (('1', 'x', 'One{0n, x}'), ('2', 'x, y', 'Two{0n, x, 0n, y}')):
        r = f'P.R{n}{{{vs}}}'
        print(f"""def lies{i}_{n}(c: Bool, $PlantT, $PressA, $PressB, $PressC, +b: Bool, +low4: U32, +n4: Nat, +b2: Bool, $Lifts, $Ends, $Lists3, {', '.join('+' + v + ': U32' for v in vs.split(', '))}, +yes: {{c == True{{}} : Bool}}) ->
    {{G.stored(G.belt_in(c && True{{}}, G.{ld}, 0n, M.middle(), low4), False{{}}, Some{{4n}}, {''}G.Work{{cells3($pressA, $pressB, $pressC, b, {r}, low4, n4, b2, $lifts, $ends), done, rest, sold, False{{}}, False{{}}}}) == G.Work{{cells3($pressA, $pressB, $pressC, b, more({r}, M.middle()), low4, 0n, b2, $lifts, $ends), done, rest, sold, False{{}}, False{{}}}} : G.Work}}:
  match c:
    case True{{}}:
      {{==}}
    case False{{}}:
      Empty.absurd({{G.stored(G.belt_in(False{{}}, G.{ld}, 0n, M.middle(), low4), False{{}}, Some{{4n}}, G.Work{{cells3($pressA, $pressB, $pressC, b, {r}, low4, n4, b2, $lifts, $ends), done, rest, sold, False{{}}, False{{}}}}) == G.Work{{cells3($pressA, $pressB, $pressC, b, more({r}, M.middle()), low4, 0n, b2, $lifts, $ends), done, rest, sold, False{{}}, False{{}}}} : G.Work}}, M.clash(yes))
""")
    print(f"""def lies{i}(u: P.Ride, $U4, $Lists3, +ec: {{$Lets == True{{}} : Bool}}) -> {{{HD} == $Laid4 : G.Work}}:
  match u:
    case P.R0{{}}:
      {{==}}
    case P.R1{{+x}}:
      lies{i}_1($C4, $u4, $lists3, x, ec)
    case P.R2{{+x, +y}}:
      lies{i}_2($C4, $u4, $lists3, x, y, ec)
    case P.R3{{+x, +y, +z}}:
      Empty.absurd({{{HD.replace('$W3', 'G.Work{cells3($pressA, $pressB, $pressC, b, P.R3{x, y, z}, low4, n4, b2, $lifts, $ends), done, rest, sold, False{}, False{}}').replace('$Cs', 'cells3($pressA, $pressB, $pressC, b, P.R3{x, y, z}, low4, n4, b2, $lifts, $ends)')} == {LAID.replace('u,', 'P.R3{x, y, z},')} : G.Work}}, M.clash(ec))

def laid_at{i}($AllP, +xs: +List<Nb>, +turn: Nat, $Lists3, +ec: {{$Lets == True{{}} : Bool}}, got: &j:Nat -> {{G.scan(ways{i}(xs), turn, $Pt, $Cs, B.plain({i}n), {OFF}) == $Is{i}}}) ->
    &j:Nat -> {{G.unload($Pt, tk, {i}n, ways{i}(xs), turn, {OFF}, $W3) == Some{{G.Sent{{1n+j, 0n, $Laid4}}}} : Maybe<&2, G.Sent>}}:
  (+j, its) = got
  (j, (%Equal.sym({MF}, G.scan(ways{i}(xs), turn, $Pt, $Cs, B.plain({i}n), {OFF}), Some{{G.Found{{j, 4n, {D}, 0n}}}}, its) : {{G.emit(_, $Pt, tk, B.plain({i}n), $W3) == Some{{G.Sent{{1n+j, 0n, $Laid4}}}} : Maybe<&2, G.Sent>}}
    %lies{i}(u, $u4, $lists3, ec) : {{Some{{G.Sent{{1n+j, 0n, {HD}}}}} == Some{{G.Sent{{1n+j, 0n, _}}}} : Maybe<&2, G.Sent>}}
    {{==}}))

# IT LIES ON THE BELT.
def laid{i}($AllP, +xs: +List<Nb>, +turn: Nat, $Lists3, +ec: {{$Lets == True{{}} : Bool}}, +has: {{has4(xs) == True{{}} : Bool}}) ->
    &j:Nat -> {{G.unload($Pt, tk, {i}n, ways{i}(xs), turn, {OFF}, $W3) == Some{{G.Sent{{1n+j, 0n, $Laid4}}}} : Maybe<&2, G.Sent>}}:
  laid_at{i}($allp, xs, turn, $lists3, ec, found_by{i}(xs, turn, $allp, some{i}(xs, 0n, turn, True{{}}, $allp, ec), either{i}(xs, 0n, turn, $allp, ec, has)))
""")
