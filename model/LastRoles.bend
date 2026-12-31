import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./LastCanon.bend as K
import ./LastLoose.bend as Z
import ./LastPairs.bend as Q
import ./LastSorted.bend as D
import ./Machine.bend as M
import ./Ports.bend as P

# The linked pairs of a print whose phase conveyors all lead to one end. ss: where its linked ones stand; e: where the end stands; eto: the link the
# end stores, which points at none of the linked ones, or it would lead there. Then the pairs are those of the print with nothing stored at the end.

def Yes(b: Bool) -> Data:
  M.Yes(b)

def same_to(a: Maybe<&2, Game.Link>, b: Maybe<&2, Game.Link>) -> Bool:
  match a b:
    case None{} None{}:
      True{}
    case Some{k} Some{j}:
      D.same_spot(k, j)
    case None{} Some{j}:
      False{}
    case Some{k} None{}:
      False{}

def to_true(a: Maybe<&2, Game.Link>, b: Maybe<&2, Game.Link>, +h: Yes(same_to(a, b))) -> {a == b : Maybe<&2, Game.Link>}:
  match a b:
    case None{} None{}:
      {==}
    case Some{+k} Some{+j}:
      Equal.cong(Game.Link, Maybe<&2, Game.Link>, z => Some{z}, k, j, D.spot_true(k, j, h))
    case None{} Some{j}:
      Empty.absurd({None{} == Some{j} : Maybe<&2, Game.Link>}, M.clash(h))
    case Some{k} None{}:
      Empty.absurd({Some{k} == None{} : Maybe<&2, Game.Link>}, M.clash(h))

def is_phase(b: B.Block) -> Bool:
  B.same_span(B.Phase{}, b)

def phase_true(b: B.Block, +h: Yes(is_phase(b))) -> {b == B.Phase{} : B.Block}:
  match b:
    case B.Smelter{}:
      Empty.absurd({B.Smelter{} == B.Phase{} : B.Block}, M.clash(h))
    case B.Node{}:
      Empty.absurd({B.Node{} == B.Phase{} : B.Block}, M.clash(h))
    case B.Conveyor{}:
      Empty.absurd({B.Conveyor{} == B.Phase{} : B.Block}, M.clash(h))
    case B.Titanium{}:
      Empty.absurd({B.Titanium{} == B.Phase{} : B.Block}, M.clash(h))
    case B.Armored{}:
      Empty.absurd({B.Armored{} == B.Phase{} : B.Block}, M.clash(h))
    case B.Plastanium{}:
      Empty.absurd({B.Plastanium{} == B.Phase{} : B.Block}, M.clash(h))
    case B.Junction{}:
      Empty.absurd({B.Junction{} == B.Phase{} : B.Block}, M.clash(h))
    case B.Bridge{}:
      Empty.absurd({B.Bridge{} == B.Phase{} : B.Block}, M.clash(h))
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      Empty.absurd({B.Sorter{} == B.Phase{} : B.Block}, M.clash(h))
    case B.Inverted{}:
      Empty.absurd({B.Inverted{} == B.Phase{} : B.Block}, M.clash(h))
    case B.Router{}:
      Empty.absurd({B.Router{} == B.Phase{} : B.Block}, M.clash(h))
    case B.Distributor{}:
      Empty.absurd({B.Distributor{} == B.Phase{} : B.Block}, M.clash(h))
    case B.Overflow{}:
      Empty.absurd({B.Overflow{} == B.Phase{} : B.Block}, M.clash(h))
    case B.Underflow{}:
      Empty.absurd({B.Underflow{} == B.Phase{} : B.Block}, M.clash(h))
    case B.Unloader{}:
      Empty.absurd({B.Unloader{} == B.Phase{} : B.Block}, M.clash(h))
    case B.Driver{}:
      Empty.absurd({B.Driver{} == B.Phase{} : B.Block}, M.clash(h))
    case B.Void{}:
      Empty.absurd({B.Void{} == B.Phase{} : B.Block}, M.clash(h))

# The link leads to none of these places.
def aims(+ss: +List<Game.Link>, to: Maybe<&2, Game.Link>) -> Bool:
  match to:
    case None{}:
      True{}
    case Some{k}:
      Bool.not(D.among(ss, k))

# What a block may be. to2: the link in the clean copy.
def role(+ss: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, t: B.Tile, +to2: Maybe<&2, Game.Link>) -> Bool:
  match t:
    case B.Tile{+b, +x, +y, r, i, +to, ls}:
      Bool.not(K.bridges(b)) || (is_phase(b) && ((D.among(ss, Game.Link{x, y}) && same_to(to, to2)) || (D.same_spot(e, Game.Link{x, y}) && (same_to(to, eto) && same_to(None{}, to2)))))

def roles(+ss: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, ts: +List<B.Tile>, tos: +List<Maybe<&2, Game.Link>>) -> Bool:
  match ts tos:
    case Nil{} tos:
      True{}
    case Con{t, r} Nil{}:
      role(ss, e, eto, t, None{}) && roles(ss, e, eto, r, Nil{})
    case Con{t, r} Con{o, s}:
      role(ss, e, eto, t, o) && roles(ss, e, eto, r, s)

def relink(t: B.Tile, to2: Maybe<&2, Game.Link>) -> B.Tile:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      B.Tile{b, x, y, r, i, to2, Nil{}}

def relinks(ts: +List<B.Tile>, tos: +List<Maybe<&2, Game.Link>>) -> +List<B.Tile>:
  match ts tos:
    case Nil{} tos:
      Nil{}
    case Con{t, r} Nil{}:
      relink(t, None{}) <> relinks(r, Nil{})
    case Con{t, r} Con{o, s}:
      relink(t, o) <> relinks(r, s)

def cut_relink(t: B.Tile, to2: Maybe<&2, Game.Link>) -> {Z.cut(t) == Z.cut(relink(t, to2)) : B.Tile}:
  match t:
    case B.Tile{b, x, y, r, i, to, ls}:
      {==}

def cuts_relink(ts: +List<B.Tile>, tos: +List<Maybe<&2, Game.Link>>) -> {Z.cuts(ts) == Z.cuts(relinks(ts, tos)) : +List<B.Tile>}:
  match ts tos:
    case Nil{} tos:
      {==}
    case Con{+t, +r} Nil{}:
      %cut_relink(t, None{}) : {Z.cuts(t <> r) == _ <> Z.cuts(relinks(r, Nil{})) : +List<B.Tile>}
      %cuts_relink(r, Nil{}) : {Z.cuts(t <> r) == Z.cut(t) <> _ : +List<B.Tile>}
      {==}
    case Con{+t, +r} Con{+o, +s}:
      %cut_relink(t, o) : {Z.cuts(t <> r) == _ <> Z.cuts(relinks(r, s)) : +List<B.Tile>}
      %cuts_relink(r, s) : {Z.cuts(t <> r) == Z.cut(t) <> _ : +List<B.Tile>}
      {==}

# ---- A linked phase conveyor sees the same bridges point at it ----

def among_spot(+ss: +List<Game.Link>, +k: Game.Link, +c: Game.Link, +p: Yes(D.same_spot(k, c)), +m: Yes(D.among(ss, c))) -> Yes(D.among(ss, k)):
  %Equal.sym(Game.Link, k, c, D.spot_true(k, c, p)) : Yes(D.among(ss, _))
  m

def no_aim(+ss: +List<Game.Link>, to: Maybe<&2, Game.Link>, +x: Nat, +y: Nat, +m: Yes(D.among(ss, Game.Link{x, y})), +a: Yes(aims(ss, to))) -> {B.points_at(to, x, y) == False{} : Bool}:
  match to:
    case None{}:
      {==}
    case Some{Game.Link{+u, +v}}:
      K.no_true(D.same_spot(Game.Link{u, v}, Game.Link{x, y}), D.not_if(D.same_spot(Game.Link{u, v}, Game.Link{x, y}),
        +p => D.both_ways(D.among(ss, Game.Link{u, v}), a, among_spot(ss, Game.Link{u, v}, Game.Link{x, y}, p, m))))

def Bit(+b: B.Block, +x: Nat, +y: Nat, +t: B.Tile, +to2: Maybe<&2, Game.Link>) -> Data:
  {Q.apart_by(b, x, y, t) == Q.apart_by(b, x, y, relink(t, to2)) : Bool}

def bit_plain(+c: B.Block, +x: Nat, +y: Nat, +b: B.Block, +u: Nat, +v: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +to2: Maybe<&2, Game.Link>, +h: Yes(Bool.not(K.bridges(b)))) -> Bit(c, x, y, B.Tile{b, u, v, r, i, to, ls}, to2):
  +n = {Q.span_bare(c, b, h) : {B.same_span(c, b) == False{} : Bool}}
  Equal.trans(Bool, B.same_span(c, b) && B.points_at(to, x, y), False{}, B.same_span(c, b) && B.points_at(to2, x, y),
    Equal.cong(Bool, Bool, z => z && B.points_at(to, x, y), B.same_span(c, b), False{}, n),
    Equal.sym(Bool, B.same_span(c, b) && B.points_at(to2, x, y), False{}, Equal.cong(Bool, Bool, z => z && B.points_at(to2, x, y), B.same_span(c, b), False{}, n)))

def bit_of(+ss: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, t: B.Tile, +to2: Maybe<&2, Game.Link>, +x: Nat, +y: Nat, +m: Yes(D.among(ss, Game.Link{x, y})), +a: Yes(aims(ss, eto)), +h: Yes(role(ss, e, eto, t, to2))) -> Bit(B.Phase{}, x, y, t, to2):
  match t:
    case B.Tile{+b, +u, +v, +r, +i, +to, +ls}:
      +c = {Game.Link{u, v} : Game.Link}
      +s = {D.among(ss, c) && same_to(to, to2) : Bool}
      +f = {D.same_spot(e, c) && (same_to(to, eto) && same_to(None{}, to2)) : Bool}
      +sp = {B.same_span(B.Phase{}, b) : Bool}
      D.or_do(Bool.not(K.bridges(b)), is_phase(b) && (s || f), Bit(B.Phase{}, x, y, B.Tile{b, u, v, r, i, to, ls}, to2), h,
        +n => bit_plain(B.Phase{}, x, y, b, u, v, r, i, to, ls, to2, n),
        +w => D.or_do(s, f, Bit(B.Phase{}, x, y, B.Tile{b, u, v, r, i, to, ls}, to2), M.right(is_phase(b), s || f, w),
          +k => Equal.cong(Maybe<&2, Game.Link>, Bool, z => sp && B.points_at(z, x, y), to, to2, to_true(to, to2, M.right(D.among(ss, c), same_to(to, to2), k))),
          +k => Equal.cong(Bool, Bool, z => sp && z, B.points_at(to, x, y), B.points_at(to2, x, y),
            Equal.trans(Bool, B.points_at(to, x, y), False{}, B.points_at(to2, x, y),
              Equal.trans(Bool, B.points_at(to, x, y), B.points_at(eto, x, y), False{}, Equal.cong(Maybe<&2, Game.Link>, Bool, z => B.points_at(z, x, y), to, eto, to_true(to, eto, M.left(same_to(to, eto), same_to(None{}, to2), M.right(D.same_spot(e, c), same_to(to, eto) && same_to(None{}, to2), k)))),
                no_aim(ss, eto, x, y, m, a)),
              Equal.cong(Maybe<&2, Game.Link>, Bool, z => B.points_at(z, x, y), None{}, to2, to_true(None{}, to2, M.right(same_to(to, eto), same_to(None{}, to2), M.right(D.same_spot(e, c), same_to(to, eto) && same_to(None{}, to2), k))))))))

def alike_of(+ss: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, ts: +List<B.Tile>, tos: +List<Maybe<&2, Game.Link>>, +tl: +List<B.Tile>, +x: Nat, +y: Nat, +m: Yes(D.among(ss, Game.Link{x, y})), +a: Yes(aims(ss, eto)), +h: Yes(roles(ss, e, eto, ts, tos))) ->
    Q.Alike(Z.cat(ts, tl), Z.cat(relinks(ts, tos), tl), B.Phase{}, x, y):
  match ts tos:
    case Nil{} tos:
      Q.alike_self(tl, B.Phase{}, x, y)
    case Con{+t, +r} Nil{}:
      (cut_relink(t, None{}), (bit_of(ss, e, eto, t, None{}, x, y, m, a, M.left(role(ss, e, eto, t, None{}), roles(ss, e, eto, r, Nil{}), h)),
        alike_of(ss, e, eto, r, Nil{}, tl, x, y, m, a, M.right(role(ss, e, eto, t, None{}), roles(ss, e, eto, r, Nil{}), h))))
    case Con{+t, +r} Con{+o, +s}:
      (cut_relink(t, o), (bit_of(ss, e, eto, t, o, x, y, m, a, M.left(role(ss, e, eto, t, o), roles(ss, e, eto, r, s), h)),
        alike_of(ss, e, eto, r, s, tl, x, y, m, a, M.right(role(ss, e, eto, t, o), roles(ss, e, eto, r, s), h))))

# ---- The end's own link meets nothing ----

def not_plain(+c: B.Block, +b: B.Block, +z: Bool, +h: Yes(Bool.not(K.bridges(b)))) -> Yes(Bool.not(B.same_span(c, b) && z)):
  %Equal.sym(Bool, B.same_span(c, b), False{}, Q.span_bare(c, b, h)) : Yes(Bool.not(_ && z))
  {==}

def back_spot(+u: Nat, +v: Nat, +tx: Nat, +ty: Nat, +p: Yes(Nat.is_eq(u, tx) && Nat.is_eq(v, ty))) -> Yes(D.same_spot(Game.Link{tx, ty}, Game.Link{u, v})):
  D.spot_back(Game.Link{u, v}, Game.Link{tx, ty}, p)

# Not both here and not pointed at.
def not_three(a: Bool, x: Bool, y: Bool, z: Bool, f: @+p:Yes(x && y) -> Yes(z)) -> Yes(Bool.not(a && (x && (y && Bool.not(z))))):
  match a x y z:
    case False{} x y z:
      {==}
    case True{} False{} y z:
      {==}
    case True{} True{} False{} z:
      {==}
    case True{} True{} True{} True{}:
      {==}
    case True{} True{} True{} False{}:
      f({==})

def miss_of(+ss: +List<Game.Link>, +ex: Nat, +ey: Nat, +tx: Nat, +ty: Nat, t: B.Tile, +to2: Maybe<&2, Game.Link>, +a: Yes(aims(ss, Some{Game.Link{tx, ty}})), +h: Yes(role(ss, Game.Link{ex, ey}, Some{Game.Link{tx, ty}}, t, to2))) ->
    Yes(Q.misses(B.Phase{}, ex, ey, tx, ty, t)):
  match t:
    case B.Tile{+b, +u, +v, r, i, +to, ls}:
      +e = {Game.Link{ex, ey} : Game.Link}
      +eto = {Some{Game.Link{tx, ty}} : Maybe<&2, Game.Link>}
      +c = {Game.Link{u, v} : Game.Link}
      +s = {D.among(ss, c) && same_to(to, to2) : Bool}
      +f = {D.same_spot(e, c) && (same_to(to, eto) && same_to(None{}, to2)) : Bool}
      +g = {Bool.not(B.same_span(B.Phase{}, b) && (Nat.is_eq(u, tx) && (Nat.is_eq(v, ty) && Bool.not(B.points_at(to, ex, ey))))) : Bool}
      D.or_do(Bool.not(K.bridges(b)), is_phase(b) && (s || f), Yes(g), h,
        +n => not_plain(B.Phase{}, b, Nat.is_eq(u, tx) && (Nat.is_eq(v, ty) && Bool.not(B.points_at(to, ex, ey))), n),
        +w => D.or_do(s, f, Yes(g), M.right(is_phase(b), s || f, w),
          +k => not_three(B.same_span(B.Phase{}, b), Nat.is_eq(u, tx), Nat.is_eq(v, ty), B.points_at(to, ex, ey),
            +p => Empty.absurd(Yes(B.points_at(to, ex, ey)), D.both_ways(D.among(ss, Game.Link{tx, ty}), a, among_spot(ss, Game.Link{tx, ty}, c, back_spot(u, v, tx, ty, p), M.left(D.among(ss, c), same_to(to, to2), k))))),
          +k => not_three(B.same_span(B.Phase{}, b), Nat.is_eq(u, tx), Nat.is_eq(v, ty), B.points_at(to, ex, ey),
            +p => {%Equal.sym(Maybe<&2, Game.Link>, to, eto, to_true(to, eto, M.left(same_to(to, eto), same_to(None{}, to2), M.right(D.same_spot(e, c), same_to(to, eto) && same_to(None{}, to2), k)))) : Yes(B.points_at(_, ex, ey))
              %Equal.sym(Game.Link, e, c, D.spot_true(e, c, M.left(D.same_spot(e, c), same_to(to, eto) && same_to(None{}, to2), k))) : Yes(D.same_spot(Game.Link{tx, ty}, _))
              back_spot(u, v, tx, ty, p) : Yes(B.points_at(to, ex, ey))})))

def all_miss_of(+ss: +List<Game.Link>, +ex: Nat, +ey: Nat, +tx: Nat, +ty: Nat, ts: +List<B.Tile>, tos: +List<Maybe<&2, Game.Link>>, +tl: +List<B.Tile>, +a: Yes(aims(ss, Some{Game.Link{tx, ty}})), +n: Yes(Q.bare(tl)),
    +h: Yes(roles(ss, Game.Link{ex, ey}, Some{Game.Link{tx, ty}}, ts, tos))) -> Yes(Q.all_miss(B.Phase{}, ex, ey, tx, ty, Z.cat(ts, tl))):
  match ts tos:
    case Nil{} tos:
      Q.miss_bare(B.Phase{}, ex, ey, tx, ty, tl, n)
    case Con{+t, +r} Nil{}:
      +q = {role(ss, Game.Link{ex, ey}, Some{Game.Link{tx, ty}}, t, None{}) : Bool}
      +w = {roles(ss, Game.Link{ex, ey}, Some{Game.Link{tx, ty}}, r, Nil{}) : Bool}
      M.joined(Q.misses(B.Phase{}, ex, ey, tx, ty, t), Q.all_miss(B.Phase{}, ex, ey, tx, ty, Z.cat(r, tl)), miss_of(ss, ex, ey, tx, ty, t, None{}, a, M.left(q, w, h)), all_miss_of(ss, ex, ey, tx, ty, r, Nil{}, tl, a, n, M.right(q, w, h)))
    case Con{+t, +r} Con{+o, +s}:
      +q = {role(ss, Game.Link{ex, ey}, Some{Game.Link{tx, ty}}, t, o) : Bool}
      +w = {roles(ss, Game.Link{ex, ey}, Some{Game.Link{tx, ty}}, r, s) : Bool}
      M.joined(Q.misses(B.Phase{}, ex, ey, tx, ty, t), Q.all_miss(B.Phase{}, ex, ey, tx, ty, Z.cat(r, tl)), miss_of(ss, ex, ey, tx, ty, t, o, a, M.left(q, w, h)), all_miss_of(ss, ex, ey, tx, ty, r, s, tl, a, n, M.right(q, w, h)))

# ---- Each block's way ----

# pf, pu: the two sites.
def WayOf(+pf: +List<B.Tile>, +pu: +List<B.Tile>, +t: B.Tile, +to2: Maybe<&2, Game.Link>) -> Data:
  {B.link_way(pf, t) == B.link_way(pu, relink(t, to2)) : Maybe<&2, B.Way>}

def way_start(+pf: +List<B.Tile>, +pu: +List<B.Tile>, +b: B.Block, +x: Nat, +y: Nat, +r: Game.Rot, +i: Maybe<&2, M.Item>, to: Maybe<&2, Game.Link>, +ls: +List<Game.Link>, +k: Q.Alike(pf, pu, b, x, y)) -> WayOf(pf, pu, B.Tile{b, x, y, r, i, to, ls}, to):
  match to:
    case None{}:
      {==}
    case Some{+j}:
      Q.link_same(pf, pu, b, x, y, r, i, r, i, j, ls, Nil{}, k)

def Pf(+ts: +List<B.Tile>, +tl: +List<B.Tile>) -> +List<B.Tile>:
  Z.cat(ts, tl)

def Pu(+ts: +List<B.Tile>, +tos: +List<Maybe<&2, Game.Link>>, +tl: +List<B.Tile>) -> +List<B.Tile>:
  Z.cat(relinks(ts, tos), tl)

def way_end(+ss: +List<Game.Link>, +x: Nat, +y: Nat, eto: Maybe<&2, Game.Link>, +ts: +List<B.Tile>, +tos: +List<Maybe<&2, Game.Link>>, +tl: +List<B.Tile>, +r: Game.Rot, +i: Maybe<&2, M.Item>, +ls: +List<Game.Link>, +a: Yes(aims(ss, eto)), +n: Yes(Q.bare(tl)), +h: Yes(roles(ss, Game.Link{x, y}, eto, ts, tos))) ->
    {B.link_way(Pf(ts, tl), B.Tile{B.Phase{}, x, y, r, i, eto, ls}) == None{} : Maybe<&2, B.Way>}:
  match eto:
    case None{}:
      {==}
    case Some{Game.Link{+tx, +ty}}:
      Q.link_miss(Pf(ts, tl), B.Phase{}, x, y, r, i, tx, ty, ls, all_miss_of(ss, x, y, tx, ty, ts, tos, tl, a, n, h))

def way_of(+ss: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +ts: +List<B.Tile>, +tos: +List<Maybe<&2, Game.Link>>, +tl: +List<B.Tile>, t: B.Tile, +to2: Maybe<&2, Game.Link>, +a: Yes(aims(ss, eto)), +n: Yes(Q.bare(tl)), +h: Yes(roles(ss, e, eto, ts, tos)), +q: Yes(role(ss, e, eto, t, to2))) ->
    WayOf(Pf(ts, tl), Pu(ts, tos, tl), t, to2):
  match t:
    case B.Tile{+b, +u, +v, +r, +i, +to, +ls}:
      +c = {Game.Link{u, v} : Game.Link}
      +s = {D.among(ss, c) && same_to(to, to2) : Bool}
      +f = {D.same_spot(e, c) && (same_to(to, eto) && same_to(None{}, to2)) : Bool}
      +pf = {Pf(ts, tl) : +List<B.Tile>}
      +pu = {Pu(ts, tos, tl) : +List<B.Tile>}
      +me = {B.Tile{b, u, v, r, i, to, ls} : B.Tile}
      D.or_do(Bool.not(K.bridges(b)), is_phase(b) && (s || f), WayOf(pf, pu, me, to2), q,
        +w => Equal.trans(Maybe<&2, B.Way>, B.link_way(pf, me), None{}, B.link_way(pu, relink(me, to2)), K.link_none(pf, me, K.no_true(K.bridges(b), w)),
          Equal.sym(Maybe<&2, B.Way>, B.link_way(pu, relink(me, to2)), None{}, K.link_none(pu, relink(me, to2), K.no_true(K.bridges(b), w)))),
        +w => {%Equal.sym(B.Block, b, B.Phase{}, phase_true(b, M.left(is_phase(b), s || f, w))) : WayOf(pf, pu, B.Tile{_, u, v, r, i, to, ls}, to2)
          D.or_do(s, f, WayOf(pf, pu, B.Tile{B.Phase{}, u, v, r, i, to, ls}, to2), M.right(is_phase(b), s || f, w),
            +k => {%to_true(to, to2, M.right(D.among(ss, c), same_to(to, to2), k)) : WayOf(pf, pu, B.Tile{B.Phase{}, u, v, r, i, to, ls}, _)
              way_start(pf, pu, B.Phase{}, u, v, r, i, to, ls, alike_of(ss, e, eto, ts, tos, tl, u, v, M.left(D.among(ss, c), same_to(to, to2), k), a, h)) : WayOf(pf, pu, B.Tile{B.Phase{}, u, v, r, i, to, ls}, to2)},
            +k => {%to_true(None{}, to2, M.right(same_to(to, eto), same_to(None{}, to2), M.right(D.same_spot(e, c), same_to(to, eto) && same_to(None{}, to2), k))) : WayOf(pf, pu, B.Tile{B.Phase{}, u, v, r, i, to, ls}, _)
              %Equal.sym(Maybe<&2, Game.Link>, to, eto, to_true(to, eto, M.left(same_to(to, eto), same_to(None{}, to2), M.right(D.same_spot(e, c), same_to(to, eto) && same_to(None{}, to2), k)))) : WayOf(pf, pu, B.Tile{B.Phase{}, u, v, r, i, _, ls}, None{})
              way_end(ss, u, v, eto, ts, tos, tl, r, i, ls, a, n,
                {%D.spot_true(e, c, M.left(D.same_spot(e, c), same_to(to, eto) && same_to(None{}, to2), k)) : Yes(roles(ss, _, eto, ts, tos))
                  h : Yes(roles(ss, c, eto, ts, tos))}) : WayOf(pf, pu, B.Tile{B.Phase{}, u, v, r, i, to, ls}, to2)}) : WayOf(pf, pu, me, to2)})

# us, uos: the tiles that are left of ts, tos.
def ways_of(us: +List<B.Tile>, uos: +List<Maybe<&2, Game.Link>>, +ss: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +ts: +List<B.Tile>, +tos: +List<Maybe<&2, Game.Link>>, +tl: +List<B.Tile>, +a: Yes(aims(ss, eto)), +n: Yes(Q.bare(tl)), +h: Yes(roles(ss, e, eto, ts, tos)), +q: Yes(roles(ss, e, eto, us, uos))) ->
    {Z.ways(us, Pf(ts, tl)) == Z.ways(relinks(us, uos), Pu(ts, tos, tl)) : +List<Maybe<&2, B.Way>>}:
  match us uos:
    case Nil{} uos:
      {==}
    case Con{+t, +r} Nil{}:
      +j = {role(ss, e, eto, t, None{}) : Bool}
      +w = {roles(ss, e, eto, r, Nil{}) : Bool}
      %way_of(ss, e, eto, ts, tos, tl, t, None{}, a, n, h, M.left(j, w, q)) : {Z.ways(t <> r, Pf(ts, tl)) == _ <> Z.ways(relinks(r, Nil{}), Pu(ts, tos, tl)) : +List<Maybe<&2, B.Way>>}
      %ways_of(r, Nil{}, ss, e, eto, ts, tos, tl, a, n, h, M.right(j, w, q)) : {Z.ways(t <> r, Pf(ts, tl)) == B.link_way(Pf(ts, tl), t) <> _ : +List<Maybe<&2, B.Way>>}
      {==}
    case Con{+t, +r} Con{+o, +s}:
      +j = {role(ss, e, eto, t, o) : Bool}
      +w = {roles(ss, e, eto, r, s) : Bool}
      %way_of(ss, e, eto, ts, tos, tl, t, o, a, n, h, M.left(j, w, q)) : {Z.ways(t <> r, Pf(ts, tl)) == _ <> Z.ways(relinks(r, s), Pu(ts, tos, tl)) : +List<Maybe<&2, B.Way>>}
      %ways_of(r, s, ss, e, eto, ts, tos, tl, a, n, h, M.right(j, w, q)) : {Z.ways(t <> r, Pf(ts, tl)) == B.link_way(Pf(ts, tl), t) <> _ : +List<Maybe<&2, B.Way>>}
      {==}

# All pairs of the two sites.
def all_ways(+ss: +List<Game.Link>, +e: Game.Link, +eto: Maybe<&2, Game.Link>, +ts: +List<B.Tile>, +tos: +List<Maybe<&2, Game.Link>>, +tl: +List<B.Tile>, +a: Yes(aims(ss, eto)), +n: Yes(Q.bare(tl)), +h: Yes(roles(ss, e, eto, ts, tos))) ->
    {Z.ways(Pf(ts, tl), Pf(ts, tl)) == Z.ways(Pu(ts, tos, tl), Pu(ts, tos, tl)) : +List<Maybe<&2, B.Way>>}:
  +pf = {Pf(ts, tl) : +List<B.Tile>}
  +pu = {Pu(ts, tos, tl) : +List<B.Tile>}
  +us = {relinks(ts, tos) : +List<B.Tile>}
  Equal.trans(+List<Maybe<&2, B.Way>>, Z.ways(pf, pf), List.append(&2, Maybe<&2, B.Way>, Z.ways(ts, pf), Z.ways(tl, pf)), Z.ways(pu, pu), Q.ways_cat(ts, tl, pf),
    Equal.trans(+List<Maybe<&2, B.Way>>, List.append(&2, Maybe<&2, B.Way>, Z.ways(ts, pf), Z.ways(tl, pf)), List.append(&2, Maybe<&2, B.Way>, Z.ways(us, pu), Z.ways(tl, pu)), Z.ways(pu, pu),
      Equal.trans(+List<Maybe<&2, B.Way>>, List.append(&2, Maybe<&2, B.Way>, Z.ways(ts, pf), Z.ways(tl, pf)), List.append(&2, Maybe<&2, B.Way>, Z.ways(us, pu), Z.ways(tl, pf)), List.append(&2, Maybe<&2, B.Way>, Z.ways(us, pu), Z.ways(tl, pu)),
        Equal.cong(+List<Maybe<&2, B.Way>>, +List<Maybe<&2, B.Way>>, z => List.append(&2, Maybe<&2, B.Way>, z, Z.ways(tl, pf)), Z.ways(ts, pf), Z.ways(us, pu), ways_of(ts, tos, ss, e, eto, ts, tos, tl, a, n, h, h)),
        Equal.cong(+List<Maybe<&2, B.Way>>, +List<Maybe<&2, B.Way>>, z => List.append(&2, Maybe<&2, B.Way>, Z.ways(us, pu), z), Z.ways(tl, pf), Z.ways(tl, pu), Q.ways_bare(tl, pf, pu, n))),
      Equal.sym(+List<Maybe<&2, B.Way>>, Z.ways(pu, pu), List.append(&2, Maybe<&2, B.Way>, Z.ways(us, pu), Z.ways(tl, pu)), Q.ways_cat(us, tl, pu))))
