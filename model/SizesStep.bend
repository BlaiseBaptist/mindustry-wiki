import Base
import ./Arith.bend as A
import ./Game.bend as Game
import ./Place.bend as Pl
import ./PortFacts.bend as PF
import ./Ports.bend as P
import ./SharedSize.bend as S
import ./SizesDraw.bend as D
import ./SizesFlood.bend as Fl
import ./SizesKind.bend as K
import ./SizesScan.bend as Sc
import ./SizesWay.bend as W

# Steps on the board of a drawing: what SizesKind.next holds for a free cell and for a smelter.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def Cells() -> Data:
  +List<S.Cell>

def not_yes(b: Bool, y: {b == False{} : Bool}, z: Yes(b)) -> Empty:
  match b:
    case True{}:
      A.false_true(Equal.sym(Bool, True{}, False{}, y))
    case False{}:
      A.false_true(z)

# ---- Places on a list ----

def has_pt(ps: +List<K.Pt>, +d: Game.Rot, +c: S.Cell) -> Bool:
  match ps:
    case Nil{}:
      False{}
    case Con{K.Pt{e, b}, r}:
      (P.same_rot(e, d) && S.same(b, c)) || has_pt(r, d, c)

def rot_self(d: Game.Rot) -> Yes(P.same_rot(d, d)):
  match d:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def put_more(m: Maybe<&2, Game.Rot>, +b: S.Cell, +r: +List<K.Pt>, +d: Game.Rot, +c: S.Cell, h: Yes(has_pt(r, d, c))) -> Yes(has_pt(K.put(m, b, r), d, c)):
  match m:
    case None{}:
      h
    case Some{+e}:
      PF.or_r(P.same_rot(e, d) && S.same(b, c), has_pt(r, d, c), h)

def put_it(+m: Maybe<&2, Game.Rot>, +c: S.Cell, +r: +List<K.Pt>, +d: Game.Rot, e: {Some{d} == m : Maybe<&2, Game.Rot>}) -> Yes(has_pt(K.put(m, c, r), d, c)):
  %e : Yes(has_pt(K.put(_, c, r), d, c))
  PF.or_l(P.same_rot(d, d) && S.same(c, c), has_pt(r, d, c), Pl.and_i(P.same_rot(d, d), S.same(c, c), rot_self(d), Fl.same_self(c)))

def touched_more(cs: +List<S.Cell>, +a: S.Cell, +n: Nat, +m: Nat, +more: +List<K.Pt>, +d: Game.Rot, +c: S.Cell, +h: Yes(has_pt(more, d, c))) -> Yes(has_pt(K.touched(cs, a, n, m, more), d, c)):
  match cs:
    case Nil{}:
      h
    case Con{+b, +r}:
      put_more(K.touch(a, n, b, m), b, K.touched(r, a, n, m, more), d, c, touched_more(r, a, n, m, more, d, c, h))

def touched_in(cs: +List<S.Cell>, +a: S.Cell, +n: Nat, +m: Nat, +more: +List<K.Pt>, +d: Game.Rot, +c: S.Cell, +e: {Some{d} == K.touch(a, n, c, m) : Maybe<&2, Game.Rot>}, h: Yes(S.has(cs, c))) -> Yes(has_pt(K.touched(cs, a, n, m, more), d, c)):
  match cs:
    case Nil{}:
      Empty.absurd(Yes(has_pt(more, d, c)), A.false_true(h))
    case Con{+b, +r}:
      S.either(S.same(b, c), S.has(r, c), Yes(has_pt(K.put(K.touch(a, n, b, m), b, K.touched(r, a, n, m, more)), d, c)), h,
        y => (%Equal.sym(S.Cell, b, c, S.same_eq(b, c, y)) : Yes(has_pt(K.put(K.touch(a, n, _, m), _, K.touched(r, a, n, m, more)), d, c))
          put_it(K.touch(a, n, c, m), c, K.touched(r, a, n, m, more), d, e)),
        y => put_more(K.touch(a, n, b, m), b, K.touched(r, a, n, m, more), d, c, touched_in(r, a, n, m, more, d, c, e, y)))

def lined_in(cs: +List<S.Cell>, +a: S.Cell, +d: Game.Rot, +c: S.Cell, +e: {Some{d} == K.ahead(a, c) : Maybe<&2, Game.Rot>}, h: Yes(S.has(cs, c))) -> Yes(has_pt(K.lined(cs, a), d, c)):
  match cs:
    case Nil{}:
      Empty.absurd(Yes(False{}), A.false_true(h))
    case Con{+b, +r}:
      S.either(S.same(b, c), S.has(r, c), Yes(has_pt(K.put(K.ahead(a, b), b, K.lined(r, a)), d, c)), h,
        y => (%Equal.sym(S.Cell, b, c, S.same_eq(b, c, y)) : Yes(has_pt(K.put(K.ahead(a, _), _, K.lined(r, a)), d, c))
          put_it(K.ahead(a, c), c, K.lined(r, a), d, e)),
        y => put_more(K.ahead(a, b), b, K.lined(r, a), d, c, lined_in(r, a, d, c, e, y)))

# ---- What is kept ----

def keep_has(b: Bool, +c: S.Cell, +l: +List<S.Cell>, +x: S.Cell, h: Yes(S.has(l, x))) -> Yes(S.has(S.keep(b, c, l), x)):
  match b:
    case True{}:
      PF.or_r(S.same(c, x), S.has(l, x), h)
    case False{}:
      h

def keep_it(b: Bool, +c: S.Cell, +l: +List<S.Cell>, h: Yes(b)) -> Yes(S.has(S.keep(b, c, l), c)):
  match b:
    case True{}:
      PF.or_l(S.same(c, c), S.has(l, c), Fl.same_self(c))
    case False{}:
      Empty.absurd(Yes(S.has(l, c)), A.false_true(h))

def fars_has(ps: +List<K.Pt>, +a: K.Role, +rs: +List<K.Row>, +d: Game.Rot, +c: S.Cell, +f: Yes(K.flies(a, d, K.kind_at(rs, c))), h: Yes(has_pt(ps, d, c))) -> Yes(S.has(K.fars(ps, a, rs, Nil{}), c)):
  match ps:
    case Nil{}:
      h
    case Con{K.Pt{+e, +b}, +r}:
      S.either(P.same_rot(e, d) && S.same(b, c), has_pt(r, d, c), Yes(S.has(S.keep(K.flies(a, e, K.kind_at(rs, b)), b, K.fars(r, a, rs, Nil{})), c)), h,
        +y => (%Equal.sym(Game.Rot, e, d, Sc.rot_is(e, d, Pl.and_l(P.same_rot(e, d), S.same(b, c), y))) : Yes(S.has(S.keep(K.flies(a, _, K.kind_at(rs, b)), b, K.fars(r, a, rs, Nil{})), c))
          %Equal.sym(S.Cell, b, c, S.same_eq(b, c, Pl.and_r(P.same_rot(e, d), S.same(b, c), y))) : Yes(S.has(S.keep(K.flies(a, d, K.kind_at(rs, _)), _, K.fars(r, a, rs, Nil{})), c))
          keep_it(K.flies(a, d, K.kind_at(rs, c)), c, K.fars(r, a, rs, Nil{}), f)),
        y => keep_has(K.flies(a, e, K.kind_at(rs, b)), b, K.fars(r, a, rs, Nil{}), c, fars_has(r, a, rs, d, c, f, y)))

def nears_far(ps: +List<K.Pt>, +raw: Bool, +a: K.Role, +rs: +List<K.Row>, +m: +List<S.Cell>, +c: S.Cell, +h: Yes(S.has(m, c))) -> Yes(S.has(K.nears(ps, raw, a, rs, m), c)):
  match ps:
    case Nil{}:
      h
    case Con{K.Pt{+e, +b}, +r}:
      keep_has(K.beside(raw, a, e, K.kind_at(rs, b)), b, K.nears(r, raw, a, rs, m), c, nears_far(r, raw, a, rs, m, c, h))

def nears_has(ps: +List<K.Pt>, +raw: Bool, +a: K.Role, +rs: +List<K.Row>, +m: +List<S.Cell>, +d: Game.Rot, +c: S.Cell, +f: Yes(K.beside(raw, a, d, K.kind_at(rs, c))), h: Yes(has_pt(ps, d, c))) -> Yes(S.has(K.nears(ps, raw, a, rs, m), c)):
  match ps:
    case Nil{}:
      Empty.absurd(Yes(S.has(m, c)), A.false_true(h))
    case Con{K.Pt{+e, +b}, +r}:
      S.either(P.same_rot(e, d) && S.same(b, c), has_pt(r, d, c), Yes(S.has(S.keep(K.beside(raw, a, e, K.kind_at(rs, b)), b, K.nears(r, raw, a, rs, m)), c)), h,
        +y => (%Equal.sym(Game.Rot, e, d, Sc.rot_is(e, d, Pl.and_l(P.same_rot(e, d), S.same(b, c), y))) : Yes(S.has(S.keep(K.beside(raw, a, _, K.kind_at(rs, b)), b, K.nears(r, raw, a, rs, m)), c))
          %Equal.sym(S.Cell, b, c, S.same_eq(b, c, Pl.and_r(P.same_rot(e, d), S.same(b, c), y))) : Yes(S.has(S.keep(K.beside(raw, a, d, K.kind_at(rs, _)), _, K.nears(r, raw, a, rs, m)), c))
          keep_it(K.beside(raw, a, d, K.kind_at(rs, c)), c, K.nears(r, raw, a, rs, m), f)),
        y => keep_has(K.beside(raw, a, e, K.kind_at(rs, b)), b, K.nears(r, raw, a, rs, m), c, nears_has(r, raw, a, rs, m, d, c, f, y)))

# ---- The rows of a board ----

def near_free(+fs: +List<S.Cell>, +ss: +List<S.Cell>, +u: S.Cell) -> +List<K.Pt>:
  K.touched(fs, u, 1n, 1n, K.touched(ss, u, 1n, 2n, Nil{}))

def pick_false(b: Bool, -k: K.Role, -f: Unit -> K.Role, e: {b == False{} : Bool}) -> {K.pick(b, k, f) == f(Unit{}) : K.Role}:
  match b:
    case True{}:
      Empty.absurd({k == f(Unit{}) : K.Role}, A.false_true(Equal.sym(Bool, True{}, False{}, e)))
    case False{}:
      {==}

def pick_true(b: Bool, -k: K.Role, -f: Unit -> K.Role, e: Yes(b)) -> {K.pick(b, k, f) == k : K.Role}:
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({f(Unit{}) == k : K.Role}, A.false_true(e))

def list_false(b: Bool, -f: Unit -> +List<S.Cell>, -g: Unit -> +List<S.Cell>, e: {b == False{} : Bool}) -> {K.either_list(b, f, g) == g(Unit{}) : +List<S.Cell>}:
  match b:
    case True{}:
      Empty.absurd({f(Unit{}) == g(Unit{}) : +List<S.Cell>}, A.false_true(Equal.sym(Bool, True{}, False{}, e)))
    case False{}:
      {==}

def list_true(b: Bool, -f: Unit -> +List<S.Cell>, -g: Unit -> +List<S.Cell>, e: Yes(b)) -> {K.either_list(b, f, g) == f(Unit{}) : +List<S.Cell>}:
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({g(Unit{}) == f(Unit{}) : +List<S.Cell>}, A.false_true(e))

def off_l(a: Bool, -b: Bool, e: {(a || b) == False{} : Bool}) -> {a == False{} : Bool}:
  match a:
    case True{}:
      e
    case False{}:
      {==}

def off_r(a: Bool, -b: Bool, e: {(a || b) == False{} : Bool}) -> {b == False{} : Bool}:
  match a:
    case True{}:
      Empty.absurd({b == False{} : Bool}, A.false_true(Equal.sym(Bool, True{}, False{}, e)))
    case False{}:
      e

def kind_free_go(b: Bool, +c: S.Cell, +u: S.Cell, +ts: +List<K.Pick>, +o: K.Role, +e: {S.same(c, u) == b : Bool}, h: Yes(b) | {o == K.role_in(ts, u) : K.Role}) -> {K.pick(b, K.role_in(ts, c), z => o) == K.role_in(ts, u) : K.Role}:
  match b h:
    case True{} h:
      Equal.cong(S.Cell, K.Role, z => K.role_in(ts, z), c, u, S.same_eq(c, u, e))
    case False{} Inl{y}:
      Empty.absurd({o == K.role_in(ts, u) : K.Role}, A.false_true(y))
    case False{} Inr{y}:
      y

def kind_free(cs: +List<S.Cell>, +fs: +List<S.Cell>, +ss: +List<S.Cell>, +w: Nat, +h: Nat, +more: +List<K.Row>, +ts: +List<K.Pick>, +u: S.Cell, m: Yes(S.has(cs, u))) -> {K.kind_at(K.paint(K.tiles(cs, fs, ss, w, h, more), ts), u) == K.role_in(ts, u) : K.Role}:
  match cs:
    case Nil{}:
      Empty.absurd({K.kind_at(K.paint(more, ts), u) == K.role_in(ts, u) : K.Role}, A.false_true(m))
    case Con{+c, +r}:
      kind_free_go(S.same(c, u), c, u, ts, K.kind_at(K.paint(K.tiles(r, fs, ss, w, h, more), ts), u), {==}, S.either(S.same(c, u), S.has(r, u), Yes(S.same(c, u)) | {K.kind_at(K.paint(K.tiles(r, fs, ss, w, h, more), ts), u) == K.role_in(ts, u) : K.Role}, m,
        y => Inl{y}, y => Inr{kind_free(r, fs, ss, w, h, more, ts, u, y)}))

def kind_more(cs: +List<S.Cell>, +fs: +List<S.Cell>, +ss: +List<S.Cell>, +w: Nat, +h: Nat, +more: +List<K.Row>, +ts: +List<K.Pick>, +u: S.Cell, +m: {S.has(cs, u) == False{} : Bool}) -> {K.kind_at(K.paint(K.tiles(cs, fs, ss, w, h, more), ts), u) == K.kind_at(K.paint(more, ts), u) : K.Role}:
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      +o = {K.kind_at(K.paint(K.tiles(r, fs, ss, w, h, more), ts), u) : K.Role}
      Equal.trans(K.Role, K.pick(S.same(c, u), K.role_in(ts, c), z => o), o, K.kind_at(K.paint(more, ts), u), pick_false(S.same(c, u), K.role_in(ts, c), z => o, off_l(S.same(c, u), S.has(r, u), m)), kind_more(r, fs, ss, w, h, more, ts, u, off_r(S.same(c, u), S.has(r, u), m)))

def pick_or(b: Bool, -o: K.Role, h: Yes(b) | {o == K.Oven{} : K.Role}) -> {K.pick(b, K.Oven{}, z => o) == K.Oven{} : K.Role}:
  match b h:
    case True{} h:
      {==}
    case False{} Inl{y}:
      Empty.absurd({o == K.Oven{} : K.Role}, A.false_true(y))
    case False{} Inr{y}:
      y

def kind_oven(qs: +List<S.Cell>, +fs: +List<S.Cell>, +ts: +List<K.Pick>, +s: S.Cell, m: Yes(S.has(qs, s))) -> {K.kind_at(K.paint(K.ovens(qs, fs), ts), s) == K.Oven{} : K.Role}:
  match qs:
    case Nil{}:
      Empty.absurd({K.Idle{} == K.Oven{} : K.Role}, A.false_true(m))
    case Con{+c, +r}:
      pick_or(S.same(c, s), K.kind_at(K.paint(K.ovens(r, fs), ts), s), S.either(S.same(c, s), S.has(r, s), Yes(S.same(c, s)) | {K.kind_at(K.paint(K.ovens(r, fs), ts), s) == K.Oven{} : K.Role}, m, y => Inl{y}, y => Inr{kind_oven(r, fs, ts, s, y)}))

# The places after u, a free cell.
def next_free_go(b: Bool, +c: S.Cell, +u: S.Cell, +raw: Bool, +ts: +List<K.Pick>, +fs: +List<S.Cell>, +ss: +List<S.Cell>, +rs: +List<K.Row>, +o: +List<S.Cell>, +e: {S.same(c, u) == b : Bool}, h: Yes(b) | {o == K.from_row(raw, K.role_in(ts, u), near_free(fs, ss, u), K.lined(fs, u), rs, Nil{}) : +List<S.Cell>}) ->
    {K.either_list(b, z => K.from_row(raw, K.role_in(ts, c), near_free(fs, ss, c), K.lined(fs, c), rs, Nil{}), z => o) == K.from_row(raw, K.role_in(ts, u), near_free(fs, ss, u), K.lined(fs, u), rs, Nil{}) : +List<S.Cell>}:
  match b h:
    case True{} h:
      Equal.cong(S.Cell, +List<S.Cell>, z => K.from_row(raw, K.role_in(ts, z), near_free(fs, ss, z), K.lined(fs, z), rs, Nil{}), c, u, S.same_eq(c, u, e))
    case False{} Inl{y}:
      Empty.absurd({o == K.from_row(raw, K.role_in(ts, u), near_free(fs, ss, u), K.lined(fs, u), rs, Nil{}) : +List<S.Cell>}, A.false_true(y))
    case False{} Inr{y}:
      y

def next_free(cs: +List<S.Cell>, +fs: +List<S.Cell>, +ss: +List<S.Cell>, +w: Nat, +h: Nat, +more: +List<K.Row>, +ts: +List<K.Pick>, +raw: Bool, +rs: +List<K.Row>, +u: S.Cell, m: Yes(S.has(cs, u))) ->
    {K.next(K.paint(K.tiles(cs, fs, ss, w, h, more), ts), raw, rs, u, Nil{}) == K.from_row(raw, K.role_in(ts, u), near_free(fs, ss, u), K.lined(fs, u), rs, Nil{}) : +List<S.Cell>}:
  match cs:
    case Nil{}:
      Empty.absurd({K.next(K.paint(more, ts), raw, rs, u, Nil{}) == K.from_row(raw, K.role_in(ts, u), near_free(fs, ss, u), K.lined(fs, u), rs, Nil{}) : +List<S.Cell>}, A.false_true(m))
    case Con{+c, +r}:
      +o = {K.next(K.paint(K.tiles(r, fs, ss, w, h, more), ts), raw, rs, u, Nil{}) : +List<S.Cell>}
      next_free_go(S.same(c, u), c, u, raw, ts, fs, ss, rs, o, {==}, S.either(S.same(c, u), S.has(r, u), Yes(S.same(c, u)) | {o == K.from_row(raw, K.role_in(ts, u), near_free(fs, ss, u), K.lined(fs, u), rs, Nil{}) : +List<S.Cell>}, m,
        y => Inl{y}, y => Inr{next_free(r, fs, ss, w, h, more, ts, raw, rs, u, y)}))

def next_more(cs: +List<S.Cell>, +fs: +List<S.Cell>, +ss: +List<S.Cell>, +w: Nat, +h: Nat, +more: +List<K.Row>, +ts: +List<K.Pick>, +raw: Bool, +rs: +List<K.Row>, +u: S.Cell, +m: {S.has(cs, u) == False{} : Bool}) ->
    {K.next(K.paint(K.tiles(cs, fs, ss, w, h, more), ts), raw, rs, u, Nil{}) == K.next(K.paint(more, ts), raw, rs, u, Nil{}) : +List<S.Cell>}:
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      +o = {K.next(K.paint(K.tiles(r, fs, ss, w, h, more), ts), raw, rs, u, Nil{}) : +List<S.Cell>}
      +f = {K.from_row(raw, K.role_in(ts, c), near_free(fs, ss, c), K.lined(fs, c), rs, Nil{}) : +List<S.Cell>}
      Equal.trans(+List<S.Cell>, K.either_list(S.same(c, u), z => f, z => o), o, K.next(K.paint(more, ts), raw, rs, u, Nil{}), list_false(S.same(c, u), z => f, z => o, off_l(S.same(c, u), S.has(r, u), m)),
        next_more(r, fs, ss, w, h, more, ts, raw, rs, u, off_r(S.same(c, u), S.has(r, u), m)))

def oven_row(+raw: Bool, +fs: +List<S.Cell>, +rs: +List<K.Row>, +s: S.Cell) -> +List<S.Cell>:
  K.from_row(raw, K.Oven{}, K.touched(fs, s, 2n, 1n, Nil{}), Nil{}, rs, Nil{})

def next_oven_go(b: Bool, +c: S.Cell, +s: S.Cell, +raw: Bool, +fs: +List<S.Cell>, +rs: +List<K.Row>, +o: +List<S.Cell>, +e: {S.same(c, s) == b : Bool}, h: Yes(b) | {o == oven_row(raw, fs, rs, s) : +List<S.Cell>}) -> {K.either_list(b, z => oven_row(raw, fs, rs, c), z => o) == oven_row(raw, fs, rs, s) : +List<S.Cell>}:
  match b h:
    case True{} h:
      Equal.cong(S.Cell, +List<S.Cell>, z => oven_row(raw, fs, rs, z), c, s, S.same_eq(c, s, e))
    case False{} Inl{y}:
      Empty.absurd({o == oven_row(raw, fs, rs, s) : +List<S.Cell>}, A.false_true(y))
    case False{} Inr{y}:
      y

def next_oven(qs: +List<S.Cell>, +fs: +List<S.Cell>, +ts: +List<K.Pick>, +raw: Bool, +rs: +List<K.Row>, +s: S.Cell, m: Yes(S.has(qs, s))) -> {K.next(K.paint(K.ovens(qs, fs), ts), raw, rs, s, Nil{}) == oven_row(raw, fs, rs, s) : +List<S.Cell>}:
  match qs:
    case Nil{}:
      Empty.absurd({Nil{} == oven_row(raw, fs, rs, s) : +List<S.Cell>}, A.false_true(m))
    case Con{+c, +r}:
      +o = {K.next(K.paint(K.ovens(r, fs), ts), raw, rs, s, Nil{}) : +List<S.Cell>}
      next_oven_go(S.same(c, s), c, s, raw, fs, rs, o, {==}, S.either(S.same(c, s), S.has(r, s), Yes(S.same(c, s)) | {o == oven_row(raw, fs, rs, s) : +List<S.Cell>}, m, y => Inl{y}, y => Inr{next_oven(r, fs, ts, raw, rs, s, y)}))

# ---- Steps on the board ----

def free(+w: Nat, +h: Nat, +ss: +List<S.Cell>) -> +List<S.Cell>:
  K.unused(S.cells(w, h), ss)

def rows(+w: Nat, +h: Nat, +ss: +List<S.Cell>, +ts: +List<K.Pick>) -> +List<K.Row>:
  K.paint(K.board(w, h, ss), ts)

def to(+w: Nat, +h: Nat, +ss: +List<S.Cell>, +ts: +List<K.Pick>, +raw: Bool, +a: S.Cell, +b: S.Cell) -> Bool:
  S.has(K.next(rows(w, h, ss, ts), raw, rows(w, h, ss, ts), a, Nil{}), b)

def role_free(+w: Nat, +h: Nat, +ss: +List<S.Cell>, +ts: +List<K.Pick>, +u: S.Cell, m: Yes(S.has(free(w, h, ss), u))) -> {K.kind_at(rows(w, h, ss, ts), u) == K.role_in(ts, u) : K.Role}:
  kind_free(free(w, h, ss), free(w, h, ss), ss, w, h, K.ovens(ss, free(w, h, ss)), ts, u, m)

def role_oven(+w: Nat, +h: Nat, +ss: +List<S.Cell>, +ts: +List<K.Pick>, +s: S.Cell, +n: {S.has(free(w, h, ss), s) == False{} : Bool}, m: Yes(S.has(ss, s))) -> {K.kind_at(rows(w, h, ss, ts), s) == K.Oven{} : K.Role}:
  +fs = {free(w, h, ss) : +List<S.Cell>}
  Equal.trans(K.Role, K.kind_at(rows(w, h, ss, ts), s), K.kind_at(K.paint(K.ovens(ss, fs), ts), s), K.Oven{}, kind_more(fs, fs, ss, w, h, K.ovens(ss, fs), ts, s, n), kind_oven(ss, fs, ts, s, m))

# From a free cell to a free cell beside it.
def free_free(+w: Nat, +h: Nat, +ss: +List<S.Cell>, +ts: +List<K.Pick>, +raw: Bool, +u: S.Cell, +v: S.Cell, +d: Game.Rot, +mu: Yes(S.has(free(w, h, ss), u)), +mv: Yes(S.has(free(w, h, ss), v)), +e: {Some{d} == K.touch(u, 1n, v, 1n) : Maybe<&2, Game.Rot>}, b: Yes(K.beside(raw, K.role_in(ts, u), d, K.role_in(ts, v)))) -> Yes(to(w, h, ss, ts, raw, u, v)):
  +fs = {free(w, h, ss) : +List<S.Cell>}
  +rs = {rows(w, h, ss, ts) : +List<K.Row>}
  %Equal.sym(+List<S.Cell>, K.next(rs, raw, rs, u, Nil{}), K.from_row(raw, K.role_in(ts, u), near_free(fs, ss, u), K.lined(fs, u), rs, Nil{}), next_free(fs, fs, ss, w, h, K.ovens(ss, fs), ts, raw, rs, u, mu)) : Yes(S.has(_, v))
  nears_has(near_free(fs, ss, u), raw, K.role_in(ts, u), rs, K.fars(K.lined(fs, u), K.role_in(ts, u), rs, Nil{}), d, v, (%Equal.sym(K.Role, K.kind_at(rs, v), K.role_in(ts, v), role_free(w, h, ss, ts, v, mv)) : Yes(K.beside(raw, K.role_in(ts, u), d, _)) b),
    touched_in(fs, u, 1n, 1n, K.touched(ss, u, 1n, 2n, Nil{}), d, v, e, mv))

# Along a link.
def free_far(+w: Nat, +h: Nat, +ss: +List<S.Cell>, +ts: +List<K.Pick>, +raw: Bool, +u: S.Cell, +v: S.Cell, +d: Game.Rot, +mu: Yes(S.has(free(w, h, ss), u)), +mv: Yes(S.has(free(w, h, ss), v)), +e: {Some{d} == K.ahead(u, v) : Maybe<&2, Game.Rot>}, b: Yes(K.flies(K.role_in(ts, u), d, K.role_in(ts, v)))) -> Yes(to(w, h, ss, ts, raw, u, v)):
  +fs = {free(w, h, ss) : +List<S.Cell>}
  +rs = {rows(w, h, ss, ts) : +List<K.Row>}
  %Equal.sym(+List<S.Cell>, K.next(rs, raw, rs, u, Nil{}), K.from_row(raw, K.role_in(ts, u), near_free(fs, ss, u), K.lined(fs, u), rs, Nil{}), next_free(fs, fs, ss, w, h, K.ovens(ss, fs), ts, raw, rs, u, mu)) : Yes(S.has(_, v))
  nears_far(near_free(fs, ss, u), raw, K.role_in(ts, u), rs, K.fars(K.lined(fs, u), K.role_in(ts, u), rs, Nil{}), v,
    fars_has(K.lined(fs, u), K.role_in(ts, u), rs, d, v, (%Equal.sym(K.Role, K.kind_at(rs, v), K.role_in(ts, v), role_free(w, h, ss, ts, v, mv)) : Yes(K.flies(K.role_in(ts, u), d, _)) b), lined_in(fs, u, d, v, e, mv)))

# From a free cell into a smelter.
def free_oven(+w: Nat, +h: Nat, +ss: +List<S.Cell>, +ts: +List<K.Pick>, +raw: Bool, +u: S.Cell, +s: S.Cell, +d: Game.Rot, +mu: Yes(S.has(free(w, h, ss), u)), +n: {S.has(free(w, h, ss), s) == False{} : Bool}, +ms: Yes(S.has(ss, s)), +e: {Some{d} == K.touch(u, 1n, s, 2n) : Maybe<&2, Game.Rot>}, b: Yes(K.beside(raw, K.role_in(ts, u), d, K.Oven{}))) -> Yes(to(w, h, ss, ts, raw, u, s)):
  +fs = {free(w, h, ss) : +List<S.Cell>}
  +rs = {rows(w, h, ss, ts) : +List<K.Row>}
  %Equal.sym(+List<S.Cell>, K.next(rs, raw, rs, u, Nil{}), K.from_row(raw, K.role_in(ts, u), near_free(fs, ss, u), K.lined(fs, u), rs, Nil{}), next_free(fs, fs, ss, w, h, K.ovens(ss, fs), ts, raw, rs, u, mu)) : Yes(S.has(_, s))
  nears_has(near_free(fs, ss, u), raw, K.role_in(ts, u), rs, K.fars(K.lined(fs, u), K.role_in(ts, u), rs, Nil{}), d, s, (%Equal.sym(K.Role, K.kind_at(rs, s), K.Oven{}, role_oven(w, h, ss, ts, s, n, ms)) : Yes(K.beside(raw, K.role_in(ts, u), d, _)) b),
    touched_more(fs, u, 1n, 1n, K.touched(ss, u, 1n, 2n, Nil{}), d, s, touched_in(ss, u, 1n, 2n, Nil{}, d, s, e, ms)))

# Out of a smelter.
def oven_free(+w: Nat, +h: Nat, +ss: +List<S.Cell>, +ts: +List<K.Pick>, +raw: Bool, +s: S.Cell, +v: S.Cell, +d: Game.Rot, +n: {S.has(free(w, h, ss), s) == False{} : Bool}, +ms: Yes(S.has(ss, s)), +mv: Yes(S.has(free(w, h, ss), v)), +e: {Some{d} == K.touch(s, 2n, v, 1n) : Maybe<&2, Game.Rot>}, b: Yes(K.beside(raw, K.Oven{}, d, K.role_in(ts, v)))) -> Yes(to(w, h, ss, ts, raw, s, v)):
  +fs = {free(w, h, ss) : +List<S.Cell>}
  +rs = {rows(w, h, ss, ts) : +List<K.Row>}
  %Equal.sym(+List<S.Cell>, K.next(rs, raw, rs, s, Nil{}), oven_row(raw, fs, rs, s), Equal.trans(+List<S.Cell>, K.next(rs, raw, rs, s, Nil{}), K.next(K.paint(K.ovens(ss, fs), ts), raw, rs, s, Nil{}), oven_row(raw, fs, rs, s), next_more(fs, fs, ss, w, h, K.ovens(ss, fs), ts, raw, rs, s, n), next_oven(ss, fs, ts, raw, rs, s, ms))) : Yes(S.has(_, v))
  nears_has(K.touched(fs, s, 2n, 1n, Nil{}), raw, K.Oven{}, rs, Nil{}, d, v, (%Equal.sym(K.Role, K.kind_at(rs, v), K.role_in(ts, v), role_free(w, h, ss, ts, v, mv)) : Yes(K.beside(raw, K.Oven{}, d, _)) b), touched_in(fs, s, 2n, 1n, Nil{}, d, v, e, mv))
