import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./BlockPlace.bend as BP
import ./Chain.bend as C
import ./Game.bend as Game
import ./LastBoard.bend as K
import ./LastCanon.bend as KK
import ./LastCarry.bend as CA
import ./LastCheck.bend as V
import ./LastFromCells.bend as FC
import ./LastFromPhase.bend as FP
import ./LastFromPlaces.bend as H
import ./LastFromTail.bend as TL
import ./LastFromTiles.bend as FT
import ./LastFromView.bend as F
import ./LastLoose.bend as Z
import ./LastPairs.bend as Q
import ./LastPlace.bend as G
import ./LastPlan.bend as Y
import ./LastPlanned.bend as PL
import ./LastRoles.bend as RO
import ./LastSorted.bend as D
import ./LastStand.bend as T
import ./LastStep.bend as E
import ./LastStride.bend as SD
import ./LastView.bend as W
import ./LastWritten.bend as WR
import ./Machine.bend as M
import ./Ports.bend as P

# From the view of a print to its written-out plan, part 6: each tile is its slot.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# ---- The table for a list of kinds ----

# jl links to ml over a long way, ml to m2 or m2 is ml; ie: the end; ii: the node.
def in3(+j: Nat, +a: Nat, +b: Nat, +c: Nat) -> Bool:
  Nat.is_eq(j, a) || (Nat.is_eq(j, b) || Nat.is_eq(j, c))

def is_end(k: K.K) -> Bool:
  match k:
    case K.End{}:
      True{}
    case o:
      False{}

def is_inert(k: K.K) -> Bool:
  match k:
    case K.Inert{}:
      True{}
    case o:
      False{}

def near(k: K.K) -> Bool:
  match k:
    case K.Link{m, d}:
      Nat.is_lt(m, 6n)
    case o:
      True{}

def good_k(+k: K.K, +j: Nat, +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat) -> Bool:
  F.known(k) && (near(k) && ((Bool.not(K.is_span(k)) || in3(j, jl, ml, m2)) && ((Bool.not(is_end(k)) || Nat.is_eq(j, ie)) && (Bool.not(is_inert(k)) || Nat.is_eq(j, ii)))))

def good_m(m: Maybe<&2, K.K>, +j: Nat, +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{+k}:
      good_k(k, j, jl, ml, m2, ie, ii)

def pos(c: G.Cell) -> Bool:
  match c:
    case G.Cell{i, j}:
      Nat.is_lt(0n, i) && Nat.is_lt(0n, j)

def pos_m(m: Maybe<&2, G.Cell>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{c}:
      pos(c)

def good_j(+cs: +List<G.Cell>, +ks: +List<K.K>, +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +j: Nat) -> Bool:
  good_m(List.get(&2, K.K, ks, j), j, jl, ml, m2, ie, ii) && pos_m(List.get(&2, G.Cell, cs, j))

def klen(ks: +List<K.K>) -> Nat:
  match ks:
    case Nil{}:
      0n
    case Con{k, r}:
      1n+klen(r)

def six(+ks: +List<K.K>) -> Bool:
  Nat.is_eq(klen(ks), 6n)

def link_to(m: Maybe<&2, K.K>, +t: Nat) -> Bool:
  match m:
    case Some{K.Link{u, d}}:
      Nat.is_eq(u, t)
    case o:
      False{}

def far(a: Maybe<&2, G.Cell>, b: Maybe<&2, G.Cell>) -> Bool:
  match a b:
    case Some{c} Some{d}:
      Bool.not(FP.cell_dist(c, d))
    case None{} b:
      False{}
    case Some{c} None{}:
      False{}

def some_cell(m: Maybe<&2, G.Cell>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{c}:
      True{}

def chain(+cs: +List<G.Cell>, +ks: +List<K.K>, +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat) -> Bool:
  (link_to(List.get(&2, K.K, ks, jl), ml) && far(List.get(&2, G.Cell, cs, jl), List.get(&2, G.Cell, cs, ml))) && (Nat.is_eq(m2, ml) || (link_to(List.get(&2, K.K, ks, ml), m2) && some_cell(List.get(&2, G.Cell, cs, m2))))

def table(+cs: +List<G.Cell>, +ks: +List<K.K>, +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat) -> Bool:
  (six(ks) && chain(cs, ks, jl, ml, m2, ie, ii)) && (good_j(cs, ks, jl, ml, m2, ie, ii, 0n) && (good_j(cs, ks, jl, ml, m2, ie, ii, 1n) && (good_j(cs, ks, jl, ml, m2, ie, ii, 2n) && (good_j(cs, ks, jl, ml, m2, ie, ii, 3n) && (good_j(cs, ks, jl, ml, m2, ie, ii, 4n) && good_j(cs, ks, jl, ml, m2, ie, ii, 5n))))))

def past(ks: +List<K.K>, n: Nat, +j: Nat, +k: K.K, +s: Yes(Nat.is_eq(klen(ks), n)), +e: FT.KAt(ks, Nat.add(n, j), k)) -> Empty:
  match ks n:
    case Nil{} +n:
      FT.no_kind(k, e)
    case Con{a, r} 0n:
      M.clash(s)
    case Con{a, +r} 1n+m:
      past(r, m, j, k, s, e)

def six_short(+ks: +List<K.K>, +j: Nat, +k: K.K, +s: Yes(six(ks)), +e: FT.KAt(ks, 6n+j, k)) -> Empty:
  past(ks, 6n, j, k, s, e)

def six_pick(+cs: +List<G.Cell>, +ks: +List<K.K>, +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, j: Nat, +k: K.K, +s: Yes(six(ks)), +e: FT.KAt(ks, j, k), +h0: Yes(good_j(cs, ks, jl, ml, m2, ie, ii, 0n)), +h1: Yes(good_j(cs, ks, jl, ml, m2, ie, ii, 1n)), +h2: Yes(good_j(cs, ks, jl, ml, m2, ie, ii, 2n)), +h3: Yes(good_j(cs, ks, jl, ml, m2, ie, ii, 3n)), +h4: Yes(good_j(cs, ks, jl, ml, m2, ie, ii, 4n)), +h5: Yes(good_j(cs, ks, jl, ml, m2, ie, ii, 5n))) -> Yes(good_j(cs, ks, jl, ml, m2, ie, ii, j)):
  match j:
    case 0n:
      h0
    case 1n:
      h1
    case 2n:
      h2
    case 3n:
      h3
    case 4n:
      h4
    case 5n:
      h5
    case 6n++i:
      Empty.absurd(Yes(good_j(cs, ks, jl, ml, m2, ie, ii, 6n+i)), six_short(ks, i, k, s, e))

def six_at(+cs: +List<G.Cell>, +ks: +List<K.K>, +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, j: Nat, +k: K.K, +s: Yes(six(ks)), +e: FT.KAt(ks, j, k),
    +t: Yes(good_j(cs, ks, jl, ml, m2, ie, ii, 0n) && (good_j(cs, ks, jl, ml, m2, ie, ii, 1n) && (good_j(cs, ks, jl, ml, m2, ie, ii, 2n) && (good_j(cs, ks, jl, ml, m2, ie, ii, 3n) && (good_j(cs, ks, jl, ml, m2, ie, ii, 4n) && good_j(cs, ks, jl, ml, m2, ie, ii, 5n))))))) -> Yes(good_j(cs, ks, jl, ml, m2, ie, ii, j)):
  +g0 = {good_j(cs, ks, jl, ml, m2, ie, ii, 0n) : Bool}
  +g1 = {good_j(cs, ks, jl, ml, m2, ie, ii, 1n) : Bool}
  +g2 = {good_j(cs, ks, jl, ml, m2, ie, ii, 2n) : Bool}
  +g3 = {good_j(cs, ks, jl, ml, m2, ie, ii, 3n) : Bool}
  +g4 = {good_j(cs, ks, jl, ml, m2, ie, ii, 4n) : Bool}
  +g5 = {good_j(cs, ks, jl, ml, m2, ie, ii, 5n) : Bool}
  +t1 = {M.right(g0, g1 && (g2 && (g3 && (g4 && g5))), t) : Yes(g1 && (g2 && (g3 && (g4 && g5))))}
  +t2 = {M.right(g1, g2 && (g3 && (g4 && g5)), t1) : Yes(g2 && (g3 && (g4 && g5)))}
  +t3 = {M.right(g2, g3 && (g4 && g5), t2) : Yes(g3 && (g4 && g5))}
  +t4 = {M.right(g3, g4 && g5, t3) : Yes(g4 && g5)}
  six_pick(cs, ks, jl, ml, m2, ie, ii, j, k, s, e, M.left(g0, g1 && (g2 && (g3 && (g4 && g5))), t), M.left(g1, g2 && (g3 && (g4 && g5)), t1), M.left(g2, g3 && (g4 && g5), t2), M.left(g3, g4 && g5, t3), M.left(g4, g5, t4), M.right(g4, g5, t4))

# What the table says of the cell j.
def Good(+cs: +List<G.Cell>, +ks: +List<K.K>, +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +j: Nat, +k: K.K, +c: G.Cell) -> Data:
  M.Both(Yes(F.known(k)), M.Both(Yes(near(k)), M.Both(Yes(Bool.not(K.is_span(k)) || in3(j, jl, ml, m2)), M.Both(Yes(Bool.not(is_end(k)) || Nat.is_eq(j, ie)), M.Both(Yes(Bool.not(is_inert(k)) || Nat.is_eq(j, ii)), Yes(pos(c)))))))

def good(+cs: +List<G.Cell>, +ks: +List<K.K>, +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +j: Nat, +k: K.K, +c: G.Cell, +t: Yes(table(cs, ks, jl, ml, m2, ie, ii)), +ek: FT.KAt(ks, j, k), +ec: H.CAt(cs, j, c)) -> Good(cs, ks, jl, ml, m2, ie, ii, j, k, c):
  +r = {good_j(cs, ks, jl, ml, m2, ie, ii, 0n) && (good_j(cs, ks, jl, ml, m2, ie, ii, 1n) && (good_j(cs, ks, jl, ml, m2, ie, ii, 2n) && (good_j(cs, ks, jl, ml, m2, ie, ii, 3n) && (good_j(cs, ks, jl, ml, m2, ie, ii, 4n) && good_j(cs, ks, jl, ml, m2, ie, ii, 5n))))) : Bool}
  +gj = {six_at(cs, ks, jl, ml, m2, ie, ii, j, k, M.left(six(ks), chain(cs, ks, jl, ml, m2, ie, ii), M.left(six(ks) && chain(cs, ks, jl, ml, m2, ie, ii), r, t)), ek, M.right(six(ks) && chain(cs, ks, jl, ml, m2, ie, ii), r, t)) : Yes(good_j(cs, ks, jl, ml, m2, ie, ii, j))}
  +a = {F.known(k) : Bool}
  +b = {near(k) : Bool}
  +d = {Bool.not(K.is_span(k)) || in3(j, jl, ml, m2) : Bool}
  +f = {Bool.not(is_end(k)) || Nat.is_eq(j, ie) : Bool}
  +g = {Bool.not(is_inert(k)) || Nat.is_eq(j, ii) : Bool}
  +gm = {good_m(List.get(&2, K.K, ks, j), j, jl, ml, m2, ie, ii) : Bool}
  +h = {(%ek : Yes(good_m(_, j, jl, ml, m2, ie, ii))
    M.left(gm, pos_m(List.get(&2, G.Cell, cs, j)), gj)) : Yes(a && (b && (d && (f && g))))}
  +h1 = {M.right(a, b && (d && (f && g)), h) : Yes(b && (d && (f && g)))}
  +h2 = {M.right(b, d && (f && g), h1) : Yes(d && (f && g))}
  +h3 = {M.right(d, f && g, h2) : Yes(f && g)}
  (M.left(a, b && (d && (f && g)), h), (M.left(b, d && (f && g), h1), (M.left(d, f && g, h2), (M.left(f, g, h3), (M.right(f, g, h3), (%ec : Yes(pos_m(_))
    M.right(gm, pos_m(List.get(&2, G.Cell, cs, j)), gj)))))))

def gd_known(+cs: +List<G.Cell>, +ks: +List<K.K>, +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +j: Nat, +k: K.K, +c: G.Cell, h: Good(cs, ks, jl, ml, m2, ie, ii, j, k, c)) -> Yes(F.known(k)):
  (a1, h1) = h
  a1

def gd_near(+cs: +List<G.Cell>, +ks: +List<K.K>, +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +j: Nat, +k: K.K, +c: G.Cell, h: Good(cs, ks, jl, ml, m2, ie, ii, j, k, c)) -> Yes(near(k)):
  (a1, h1) = h
  (a2, h2) = h1
  a2

def gd_span(+cs: +List<G.Cell>, +ks: +List<K.K>, +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +j: Nat, +k: K.K, +c: G.Cell, h: Good(cs, ks, jl, ml, m2, ie, ii, j, k, c)) -> Yes(Bool.not(K.is_span(k)) || in3(j, jl, ml, m2)):
  (a1, h1) = h
  (a2, h2) = h1
  (a3, h3) = h2
  a3

def gd_end(+cs: +List<G.Cell>, +ks: +List<K.K>, +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +j: Nat, +k: K.K, +c: G.Cell, h: Good(cs, ks, jl, ml, m2, ie, ii, j, k, c)) -> Yes(Bool.not(is_end(k)) || Nat.is_eq(j, ie)):
  (a1, h1) = h
  (a2, h2) = h1
  (a3, h3) = h2
  (a4, h4) = h3
  a4

def gd_inert(+cs: +List<G.Cell>, +ks: +List<K.K>, +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +j: Nat, +k: K.K, +c: G.Cell, h: Good(cs, ks, jl, ml, m2, ie, ii, j, k, c)) -> Yes(Bool.not(is_inert(k)) || Nat.is_eq(j, ii)):
  (a1, h1) = h
  (a2, h2) = h1
  (a3, h3) = h2
  (a4, h4) = h3
  (a5, a6) = h4
  a5

def gd_pos(+cs: +List<G.Cell>, +ks: +List<K.K>, +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +j: Nat, +k: K.K, +c: G.Cell, h: Good(cs, ks, jl, ml, m2, ie, ii, j, k, c)) -> Yes(pos(c)):
  (a1, h1) = h
  (a2, h2) = h1
  (a3, h3) = h2
  (a4, h4) = h3
  (a5, a6) = h4
  a6

# ---- All linked ones are phase conveyors ----

def ph_no(+v: E.Env, m: Maybe<&2, G.Cell>) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{+c}:
      FP.phase_at(FC.seen_at(v, c))

def PhN(+v: E.Env, +j: Nat) -> Data:
  Yes(ph_no(v, List.get(&2, G.Cell, FT.cells(v), j)))

def LinkIs(+mk: Maybe<&2, K.K>, +m: Nat) -> Data:
  Sigma<&2, &2, Game.Rot, d => {mk == Some{K.Link{m, d}} : Maybe<&2, K.K>}>

def link_is(mk: Maybe<&2, K.K>, +m: Nat, +l: Yes(link_to(mk, m))) -> LinkIs(mk, m):
  match mk:
    case None{}:
      Empty.absurd(LinkIs(None{}, m), M.clash(l))
    case Some{K.Link{+u, +d}}:
      (d, (%C.nat_true(u, m, l) : {Some{K.Link{u, d}} == Some{K.Link{_, d}} : Maybe<&2, K.K>}
        {==}))
    case Some{K.Inert{}}:
      Empty.absurd(LinkIs(Some{K.Inert{}}, m), M.clash(l))
    case Some{K.Hub{}}:
      Empty.absurd(LinkIs(Some{K.Hub{}}, m), M.clash(l))
    case Some{K.Gate{}}:
      Empty.absurd(LinkIs(Some{K.Gate{}}, m), M.clash(l))
    case Some{K.End{}}:
      Empty.absurd(LinkIs(Some{K.End{}}, m), M.clash(l))
    case Some{K.Cross{}}:
      Empty.absurd(LinkIs(Some{K.Cross{}}, m), M.clash(l))
    case Some{K.Tray{}}:
      Empty.absurd(LinkIs(Some{K.Tray{}}, m), M.clash(l))
    case Some{K.Load{+r}}:
      Empty.absurd(LinkIs(Some{K.Load{r}}, m), M.clash(l))
    case Some{K.Belt{+r}}:
      Empty.absurd(LinkIs(Some{K.Belt{r}}, m), M.clash(l))
    case Some{K.Arm{+r}}:
      Empty.absurd(LinkIs(Some{K.Arm{r}}, m), M.clash(l))
    case Some{K.Unl{+a, +b, +c}}:
      Empty.absurd(LinkIs(Some{K.Unl{a, b, c}}, m), M.clash(l))
    case Some{K.Sort{+a, +b, +c}}:
      Empty.absurd(LinkIs(Some{K.Sort{a, b, c}}, m), M.clash(l))

def phs_go(+v: E.Env, +ks: +List<K.K>, +n: FT.Known(v, ks), +dr: FC.Dry(v), +j: Nat, +m: Nat, +lm: Yes(Nat.is_lt(m, 6n)), +mk: Maybe<&2, K.K>, a: Maybe<&2, G.Cell>, b: Maybe<&2, G.Cell>, +ek: {List.get(&2, K.K, ks, j) == mk : Maybe<&2, K.K>}, +ea: {List.get(&2, G.Cell, FT.cells(v), j) == a : Maybe<&2, G.Cell>},
    +eb: {List.get(&2, G.Cell, FT.cells(v), m) == b : Maybe<&2, G.Cell>}, l: LinkIs(mk, m), +fr: Yes(far(a, b))) -> M.Both(Yes(ph_no(v, a)), Yes(ph_no(v, b))):
  match a b:
    case Some{+c} Some{+c2}:
      (+d, e2) = l
      +ek2 = {Equal.trans(Maybe<&2, K.K>, List.get(&2, K.K, ks, j), mk, Some{K.Link{m, d}}, ek, e2) : FT.KAt(ks, j, K.Link{m, d})}
      FP.long_ph(v, c, c2, fr, FP.joined(v, ks, n, dr, j, c, ea, m, d, ek2, lm, c2, eb))
    case None{} +b:
      Empty.absurd(M.Both(Yes(ph_no(v, None{})), Yes(ph_no(v, b))), M.clash(fr))
    case Some{+c} None{}:
      Empty.absurd(M.Both(Yes(ph_no(v, Some{c})), Yes(ph_no(v, None{}))), M.clash(fr))

def nxt_go(+v: E.Env, +ks: +List<K.K>, +n: FT.Known(v, ks), +dr: FC.Dry(v), +j: Nat, +m: Nat, +lm: Yes(Nat.is_lt(m, 6n)), +mk: Maybe<&2, K.K>, a: Maybe<&2, G.Cell>, b: Maybe<&2, G.Cell>, +ek: {List.get(&2, K.K, ks, j) == mk : Maybe<&2, K.K>}, +ea: {List.get(&2, G.Cell, FT.cells(v), j) == a : Maybe<&2, G.Cell>},
    +eb: {List.get(&2, G.Cell, FT.cells(v), m) == b : Maybe<&2, G.Cell>}, l: LinkIs(mk, m), +sb: Yes(some_cell(b)), +p: Yes(ph_no(v, a))) -> Yes(ph_no(v, b)):
  match a b:
    case Some{+c} Some{+c2}:
      (+d, e2) = l
      +ek2 = {Equal.trans(Maybe<&2, K.K>, List.get(&2, K.K, ks, j), mk, Some{K.Link{m, d}}, ek, e2) : FT.KAt(ks, j, K.Link{m, d})}
      FP.next_ph(v, c, c2, p, FP.joined(v, ks, n, dr, j, c, ea, m, d, ek2, lm, c2, eb))
    case None{} +b:
      Empty.absurd(Yes(ph_no(v, b)), M.clash(p))
    case Some{+c} None{}:
      Empty.absurd(Yes(ph_no(v, None{})), M.clash(sb))

# The table holds for the drawing of v.
def Tab(+v: E.Env, +ks: +List<K.K>, +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat) -> Data:
  M.Both(Yes(table(FT.cells(v), ks, jl, ml, m2, ie, ii)), M.Both(Yes(Nat.is_lt(ml, 6n)), Yes(Nat.is_lt(m2, 6n))))

def Three(+v: E.Env, +a: Nat, +b: Nat, +c: Nat) -> Data:
  M.Both(PhN(v, a), M.Both(PhN(v, b), PhN(v, c)))

def three_ph(+v: E.Env, +ks: +List<K.K>, +n: FT.Known(v, ks), +dr: FC.Dry(v), +jl: Nat, +ml: Nat, +m2: Nat, +ie: Nat, +ii: Nat, +t: Tab(v, ks, jl, ml, m2, ie, ii)) -> Three(v, jl, ml, m2):
  +cs = {FT.cells(v) : +List<G.Cell>}
  +a = {table(cs, ks, jl, ml, m2, ie, ii) : Bool}
  +b = {Nat.is_lt(ml, 6n) : Bool}
  +c = {Nat.is_lt(m2, 6n) : Bool}
  +ta = {M.fst(Yes(a), M.Both(Yes(b), Yes(c)), t) : Yes(a)}
  +tbc = {M.snd(Yes(a), M.Both(Yes(b), Yes(c)), t) : M.Both(Yes(b), Yes(c))}
  +r = {good_j(cs, ks, jl, ml, m2, ie, ii, 0n) && (good_j(cs, ks, jl, ml, m2, ie, ii, 1n) && (good_j(cs, ks, jl, ml, m2, ie, ii, 2n) && (good_j(cs, ks, jl, ml, m2, ie, ii, 3n) && (good_j(cs, ks, jl, ml, m2, ie, ii, 4n) && good_j(cs, ks, jl, ml, m2, ie, ii, 5n))))) : Bool}
  +ch = {M.right(six(ks), chain(cs, ks, jl, ml, m2, ie, ii), M.left(six(ks) && chain(cs, ks, jl, ml, m2, ie, ii), r, ta)) : Yes(chain(cs, ks, jl, ml, m2, ie, ii))}
  +l1 = {link_to(List.get(&2, K.K, ks, jl), ml) : Bool}
  +f1 = {far(List.get(&2, G.Cell, cs, jl), List.get(&2, G.Cell, cs, ml)) : Bool}
  +l2 = {link_to(List.get(&2, K.K, ks, ml), m2) : Bool}
  +s2 = {some_cell(List.get(&2, G.Cell, cs, m2)) : Bool}
  +x = {M.left(l1 && f1, Nat.is_eq(m2, ml) || (l2 && s2), ch) : Yes(l1 && f1)}
  +y = {M.right(l1 && f1, Nat.is_eq(m2, ml) || (l2 && s2), ch) : Yes(Nat.is_eq(m2, ml) || (l2 && s2))}
  +p = {phs_go(v, ks, n, dr, jl, ml, M.fst(Yes(b), Yes(c), tbc), List.get(&2, K.K, ks, jl), List.get(&2, G.Cell, cs, jl), List.get(&2, G.Cell, cs, ml), {==}, {==}, {==}, link_is(List.get(&2, K.K, ks, jl), ml, M.left(l1, f1, x)), M.right(l1, f1, x)) : M.Both(PhN(v, jl), PhN(v, ml))}
  +pm = {M.snd(PhN(v, jl), PhN(v, ml), p) : PhN(v, ml)}
  (M.fst(PhN(v, jl), PhN(v, ml), p), (pm, C.or_do(Nat.is_eq(m2, ml), l2 && s2, PhN(v, m2), y, +z => (%Equal.sym(Nat, m2, ml, C.nat_true(m2, ml, z)) : PhN(v, _)
    pm), +z => nxt_go(v, ks, n, dr, ml, m2, M.snd(Yes(b), Yes(c), tbc), List.get(&2, K.K, ks, ml), List.get(&2, G.Cell, cs, ml), List.get(&2, G.Cell, cs, m2), {==}, {==}, {==}, link_is(List.get(&2, K.K, ks, ml), m2, M.left(l2, s2, z)), M.right(l2, s2, z), pm))))

def three_in(+v: E.Env, +j: Nat, +a: Nat, +b: Nat, +c: Nat, +t: Three(v, a, b, c), +h: Yes(in3(j, a, b, c))) -> PhN(v, j):
  +t2 = {M.snd(PhN(v, a), M.Both(PhN(v, b), PhN(v, c)), t) : M.Both(PhN(v, b), PhN(v, c))}
  C.or_do(Nat.is_eq(j, a), Nat.is_eq(j, b) || Nat.is_eq(j, c), PhN(v, j), h, +z => (%Equal.sym(Nat, j, a, C.nat_true(j, a, z)) : PhN(v, _)
    M.fst(PhN(v, a), M.Both(PhN(v, b), PhN(v, c)), t)), +w => C.or_do(Nat.is_eq(j, b), Nat.is_eq(j, c), PhN(v, j), w, +z => (%Equal.sym(Nat, j, b, C.nat_true(j, b, z)) : PhN(v, _)
    M.fst(PhN(v, b), PhN(v, c), t2)), +z => (%Equal.sym(Nat, j, c, C.nat_true(j, c, z)) : PhN(v, _)
    M.snd(PhN(v, b), PhN(v, c), t2))))

# The tile on cell j is a phase conveyor if it is a bridge.
def phase_fine(s: Bool, +b: B.Block, +k: K.K, +es: {K.is_span(k) == s : Bool}, f: @+z:Yes(s) -> Yes(RO.is_phase(b))) -> Yes(F.phase_ok(k, b)):
  match s:
    case True{}:
      %Equal.sym(Bool, K.is_span(k), True{}, es) : Yes(Bool.not(_) || (Bool.not(KK.bridges(b)) || RO.is_phase(b)))
      C.or_r(Bool.not(KK.bridges(b)), RO.is_phase(b), f({==}))
    case False{}:
      %Equal.sym(Bool, K.is_span(k), False{}, es) : Yes(Bool.not(_) || (Bool.not(KK.bridges(b)) || RO.is_phase(b)))
      {==}

def not_or(s: Bool, -b: Bool, +y: Yes(s), +h: Yes(Bool.not(s) || b)) -> Yes(b):
  match s:
    case True{}:
      h
    case False{}:
      Empty.absurd(Yes(b), M.clash(y))

def ph_cell(+v: E.Env, +j: Nat, +c: G.Cell, +e: H.CAt(FT.cells(v), j, c), +h: PhN(v, j)) -> FP.Ph(v, c):
  (%e : Yes(ph_no(v, _))
    h)
