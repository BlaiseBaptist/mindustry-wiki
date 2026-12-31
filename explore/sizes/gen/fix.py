p='/home/user/mindustry-wiki/model/SizesFlood.bend';s=open(p).read()
i=s.index('def some_is(');j=s.index('def some_or(');k=s.index('def every_next(')
s=s[:i]+s[j:k]+s[i:j]+s[k:]
s+='''
def grown_new(+raw: Bool, +rs: +List<K.Row>, +seen: +List<S.Cell>, +c: S.Cell, +r: +List<S.Cell>, +cs: +List<S.Cell>, +h: Held(raw, rs, c <> seen, K.next(rs, raw, rs, c, r), cs)) -> Held(raw, rs, seen, c <> r, cs):
  +n = {K.next(rs, raw, rs, c, r) : +List<S.Cell>}
  +z = {kept(cs, raw, rs, cs, Nil{}) : Bool}
  +a = {Pl.and_l(S.has(cs, c) && K.every_in(seen, cs), K.every_in(n, cs) && z, h) : Yes(S.has(cs, c) && K.every_in(seen, cs))}
  +b = {Pl.and_r(S.has(cs, c) && K.every_in(seen, cs), K.every_in(n, cs) && z, h) : Yes(K.every_in(n, cs) && z)}
  Pl.and_i(K.every_in(seen, cs), (S.has(cs, c) && K.every_in(r, cs)) && z, Pl.and_r(S.has(cs, c), K.every_in(seen, cs), a),
    Pl.and_i(S.has(cs, c) && K.every_in(r, cs), z, Pl.and_i(S.has(cs, c), K.every_in(r, cs), Pl.and_l(S.has(cs, c), K.every_in(seen, cs), a), every_next(r, raw, rs, c, r, cs, Pl.and_l(K.every_in(n, cs), z, b), every_self(r))),
      Pl.and_r(K.every_in(n, cs), z, b)))

def grown_old(+raw: Bool, +rs: +List<K.Row>, +seen: +List<S.Cell>, +c: S.Cell, +r: +List<S.Cell>, +cs: +List<S.Cell>, +i: Yes(S.has(seen, c)), +h: Held(raw, rs, seen, r, cs)) -> Held(raw, rs, seen, c <> r, cs):
  +z = {kept(cs, raw, rs, cs, Nil{}) : Bool}
  +a = {Pl.and_l(K.every_in(seen, cs), K.every_in(r, cs) && z, h) : Yes(K.every_in(seen, cs))}
  +b = {Pl.and_r(K.every_in(seen, cs), K.every_in(r, cs) && z, h) : Yes(K.every_in(r, cs) && z)}
  Pl.and_i(K.every_in(seen, cs), (S.has(cs, c) && K.every_in(r, cs)) && z, a,
    Pl.and_i(S.has(cs, c) && K.every_in(r, cs), z, Pl.and_i(S.has(cs, c), K.every_in(r, cs), every_get(seen, cs, c, a, i), Pl.and_l(K.every_in(r, cs), z, b)), Pl.and_r(K.every_in(r, cs), z, b)))

def grown_on(b: Bool, +raw: Bool, +rs: +List<K.Row>, +seen: +List<S.Cell>, +c: S.Cell, +r: +List<S.Cell>, +cs: +List<S.Cell>, -x: Unit -> Maybe<&2, +List<S.Cell>>, -y: Unit -> Maybe<&2, +List<S.Cell>>, +q: {S.has(seen, c) == b : Bool},
    e: {K.grow_on(b, x, y) == Some{cs} : Maybe<&2, +List<S.Cell>>}, fx: {x(Unit{}) == Some{cs} : Maybe<&2, +List<S.Cell>>} -> Held(raw, rs, seen, r, cs),
    fy: {y(Unit{}) == Some{cs} : Maybe<&2, +List<S.Cell>>} -> Held(raw, rs, c <> seen, K.next(rs, raw, rs, c, r), cs)) -> Held(raw, rs, seen, c <> r, cs):
  match b:
    case True{}:
      grown_old(raw, rs, seen, c, r, cs, q, fx(e))
    case False{}:
      grown_new(raw, rs, seen, c, r, cs, fy(e))

def none_not(-r: Type, -x: +List<S.Cell>, e: {None{} == Some{x} : Maybe<&2, +List<S.Cell>>}) -> r:
  Empty.absurd(r, A.false_true(Equal.cong(Maybe<&2, +List<S.Cell>>, Bool, z => is_some(z), None{}, Some{x}, e)))

def grown(fuel: Nat, todo: +List<S.Cell>, +raw: Bool, +rs: +List<K.Row>, +seen: +List<S.Cell>, +cs: +List<S.Cell>, +k: Yes(kept(seen, raw, rs, seen, todo)), e: {K.grow(fuel, todo, raw, rs, seen) == Some{cs} : Maybe<&2, +List<S.Cell>>}) -> Held(raw, rs, seen, todo, cs):
  match fuel todo:
    case 0n Nil{}:
      grown_end(raw, rs, seen, cs, k, some_is(+List<S.Cell>, seen, cs, e))
    case 1n+f Nil{}:
      grown_end(raw, rs, seen, cs, k, some_is(+List<S.Cell>, seen, cs, e))
    case 0n Con{c, r}:
      none_not(Held(raw, rs, seen, c <> r, cs), cs, e)
    case 1n++f Con{+c, +r}:
      grown_on(S.has(seen, c), raw, rs, seen, c, r, cs, u => K.grow(f, r, raw, rs, seen), u => K.grow(f, K.next(rs, raw, rs, c, r), raw, rs, c <> seen), {==}, e,
        z => grown(f, r, raw, rs, seen, cs, old_kept(seen, raw, rs, seen, c, r, A.assume(), k), z),
        z => grown(f, K.next(rs, raw, rs, c, r), raw, rs, c <> seen, cs, Pl.and_i(known(K.next(rs, raw, rs, c, Nil{}), c <> seen, K.next(rs, raw, rs, c, r)), kept(seen, raw, rs, c <> seen, K.next(rs, raw, rs, c, r)),
          self_known(K.next(rs, raw, rs, c, Nil{}), raw, rs, seen, c, r, every_self(K.next(rs, raw, rs, c, Nil{}))), new_kept(seen, raw, rs, seen, c, r, k)), z))
'''
# old_kept needs that c was seen: hand it on
s=s.replace("fx: {x(Unit{}) == Some{cs} : Maybe<&2, +List<S.Cell>>} -> Held(raw, rs, seen, r, cs),","fx: Yes(S.has(seen, c)) -> {x(Unit{}) == Some{cs} : Maybe<&2, +List<S.Cell>>} -> Held(raw, rs, seen, r, cs),").replace("grown_old(raw, rs, seen, c, r, cs, q, fx(e))","grown_old(raw, rs, seen, c, r, cs, q, fx(q, e))").replace("        z => grown(f, r, raw, rs, seen, cs, old_kept(seen, raw, rs, seen, c, r, A.assume(), k), z),","        +i => z => grown(f, r, raw, rs, seen, cs, old_kept(seen, raw, rs, seen, c, r, i, k), z),")
s=s.replace('def none_not(','''def is_some(m: Maybe<&2, +List<S.Cell>>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{x}:
      True{}

def every_nil(bs: +List<S.Cell>, +raw: Bool, +rs: +List<K.Row>) -> Unit:
  Unit{}

def grown_end(+raw: Bool, +rs: +List<K.Row>, +seen: +List<S.Cell>, +cs: +List<S.Cell>, +k: Yes(kept(seen, raw, rs, seen, Nil{})), e: {seen == cs : +List<S.Cell>}) -> Held(raw, rs, seen, Nil{}, cs):
  %e : Held(raw, rs, seen, Nil{}, _)
  Pl.and_i(K.every_in(seen, seen), True{} && kept(seen, raw, rs, seen, Nil{}), every_self(seen), k)

def none_not(''',1)
i=s.index('def every_nil');j=s.index('def grown_end');s=s[:i]+s[j:]
open(p,'w').write(s)
