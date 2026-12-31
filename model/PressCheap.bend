import Base
import ./AnySupply.bend as S0
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FloorFine.bend as FF
import ./FloorFlood.bend as Fl
import ./FloorNeed.bend as N
import ./FloorRoom.bend as R
import ./FloorSite.bend as S
import ./FloorTouch.bend as Tc
import ./Game.bend as Game
import ./GenBest.bend as X
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./GenUp.bend as U
import ./KilnSize.bend as Z
import ./Machine.bend as M
import ./Ports.bend as P
import ./PressAim.bend as Am
import ./PressDear.bend as Dr
import ./PressLone.bend as Lo
import ./PressSize.bend as Sz
import ./Rate.bend as Rate
import ./Timing.bend as T

# A print that makes graphite costs 107 or more: for less there is one press and at most one
# conveyor, and there no press works. Written by explore/graphite/proof/cheap.py and pre.py.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}



def press_is(+k: G.Maker, +h: Yes(L.one_of([Rs.graphite_press()], k))) -> {k == Rs.graphite_press() : G.Maker}:
  S.maker_sound(k, Rs.graphite_press(), Z.or_out(L.same_maker(k, Rs.graphite_press()), h))


# ---- What a print that costs little holds ----

def nothing(ts: +List<G.Tile>, +kn: Yes(L.all_known(ts, Rs.graphite())), +md: Yes(G.all_modelled(ts)), +le: T.Le(X.cost_sum(ts), 0n)) -> {Nil{} == ts : +List<G.Tile>}:
  match ts:
    case Nil{}:
      {==}
    case Con{G.Tile{G.Factory{+k}, +x, +y, +rot, +item, +to, +links}, +r}:
      +e = {press_is(k, R.and_l(L.one_of([Rs.graphite_press()], k), L.set_ok(item, Rs.graphite()), R.and_l(L.one_of([Rs.graphite_press()], k) && L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn))) : {k == Rs.graphite_press() : G.Maker}}
      Empty.absurd({Nil{} == G.Tile{G.Factory{k}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash((%e : T.Le(Nat.add(G.maker_cost(_), X.cost_sum(r)), 0n); le)))
    case Con{G.Tile{G.Node{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd({Nil{} == G.Tile{G.Node{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Large{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd({Nil{} == G.Tile{G.Large{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Conveyor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd({Nil{} == G.Tile{G.Conveyor{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Titanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd({Nil{} == G.Tile{G.Titanium{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Armored{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd({Nil{} == G.Tile{G.Armored{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Plastanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd({Nil{} == G.Tile{G.Plastanium{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Junction{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd({Nil{} == G.Tile{G.Junction{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Bridge{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd({Nil{} == G.Tile{G.Bridge{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Phase{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd({Nil{} == G.Tile{G.Phase{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Sorter{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd({Nil{} == G.Tile{G.Sorter{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Inverted{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd({Nil{} == G.Tile{G.Inverted{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Router{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd({Nil{} == G.Tile{G.Router{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Distributor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd({Nil{} == G.Tile{G.Distributor{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Overflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd({Nil{} == G.Tile{G.Overflow{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Underflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd({Nil{} == G.Tile{G.Underflow{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Unloader{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd({Nil{} == G.Tile{G.Unloader{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Driver{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd({Nil{} == G.Tile{G.Driver{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Void{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd({Nil{} == G.Tile{G.Void{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(md))

type Belt is Data:
  NoBelt{}
  OneBelt{u: Nat, v: Nat, rot: Game.Rot, qs: Maybe<&2, Nat>, qt: Maybe<&2, Game.Link>, ql: +List<Game.Link>}

def belt_tiles(k: Belt) -> +List<G.Tile>:
  match k:
    case NoBelt{}:
      Nil{}
    case OneBelt{u, v, rot, qs, qt, ql}:
      [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]

# For one coin: nothing, or one conveyor.
def light(ts: +List<G.Tile>, +kn: Yes(L.all_known(ts, Rs.graphite())), +md: Yes(G.all_modelled(ts)), +le: T.Le(X.cost_sum(ts), 1n)) -> &k:Belt -> {belt_tiles(k) == ts : +List<G.Tile>}:
  match ts:
    case Nil{}:
      (NoBelt{}, {==})
    case Con{G.Tile{G.Factory{+k}, +x, +y, +rot, +item, +to, +links}, +r}:
      +e = {press_is(k, R.and_l(L.one_of([Rs.graphite_press()], k), L.set_ok(item, Rs.graphite()), R.and_l(L.one_of([Rs.graphite_press()], k) && L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn))) : {k == Rs.graphite_press() : G.Maker}}
      Empty.absurd(&k2:Belt -> {belt_tiles(k2) == G.Tile{G.Factory{k}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash((%e : T.Le(Nat.add(G.maker_cost(_), X.cost_sum(r)), 1n); le)))
    case Con{G.Tile{G.Node{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&k:Belt -> {belt_tiles(k) == G.Tile{G.Node{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Large{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&k:Belt -> {belt_tiles(k) == G.Tile{G.Large{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Conveyor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      (OneBelt{x, y, rot, item, to, links}, Equal.cong(+List<G.Tile>, +List<G.Tile>, z => G.Tile{G.Conveyor{}, x, y, rot, item, to, links} <> z, Nil{}, r, nothing(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), md, le)))
    case Con{G.Tile{G.Titanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&k:Belt -> {belt_tiles(k) == G.Tile{G.Titanium{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Armored{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&k:Belt -> {belt_tiles(k) == G.Tile{G.Armored{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Plastanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&k:Belt -> {belt_tiles(k) == G.Tile{G.Plastanium{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Junction{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&k:Belt -> {belt_tiles(k) == G.Tile{G.Junction{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Bridge{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&k:Belt -> {belt_tiles(k) == G.Tile{G.Bridge{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Phase{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&k:Belt -> {belt_tiles(k) == G.Tile{G.Phase{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Sorter{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&k:Belt -> {belt_tiles(k) == G.Tile{G.Sorter{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Inverted{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&k:Belt -> {belt_tiles(k) == G.Tile{G.Inverted{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Router{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&k:Belt -> {belt_tiles(k) == G.Tile{G.Router{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Distributor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&k:Belt -> {belt_tiles(k) == G.Tile{G.Distributor{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Overflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&k:Belt -> {belt_tiles(k) == G.Tile{G.Overflow{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Underflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&k:Belt -> {belt_tiles(k) == G.Tile{G.Underflow{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Unloader{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&k:Belt -> {belt_tiles(k) == G.Tile{G.Unloader{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Driver{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&k:Belt -> {belt_tiles(k) == G.Tile{G.Driver{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Void{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&k:Belt -> {belt_tiles(k) == G.Tile{G.Void{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(md))

# A print with a press costs 105 at least.
def heavy(ts: +List<G.Tile>, +kn: Yes(L.all_known(ts, Rs.graphite())), +some: Yes(Nat.is_lt(0n, L.makers(ts)))) -> T.Le(105n, X.cost_sum(ts)):
  match ts:
    case Nil{}:
      Empty.absurd(T.Le(105n, 0n), M.clash(some))
    case Con{G.Tile{G.Factory{+k}, +x, +y, +rot, +item, +to, +links}, +r}:
      +e = {press_is(k, R.and_l(L.one_of([Rs.graphite_press()], k), L.set_ok(item, Rs.graphite()), R.and_l(L.one_of([Rs.graphite_press()], k) && L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn))) : {k == Rs.graphite_press() : G.Maker}}
      %Equal.sym(G.Maker, k, Rs.graphite_press(), e) : T.Le(105n, Nat.add(G.maker_cost(_), X.cost_sum(r)))
      A.zero_le(X.cost_sum(r))
    case Con{G.Tile{G.Node{}, +x, +y, +rot, +item, +to, +links}, +r}:
      A.le_trans(105n, X.cost_sum(r), Nat.add(8n, X.cost_sum(r)), heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), A.le_add_l(8n, X.cost_sum(r)))
    case Con{G.Tile{G.Large{}, +x, +y, +rot, +item, +to, +links}, +r}:
      A.le_trans(105n, X.cost_sum(r), Nat.add(18n, X.cost_sum(r)), heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), A.le_add_l(18n, X.cost_sum(r)))
    case Con{G.Tile{G.Conveyor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      A.le_trans(105n, X.cost_sum(r), Nat.add(1n, X.cost_sum(r)), heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), A.le_add_l(1n, X.cost_sum(r)))
    case Con{G.Tile{G.Titanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      A.le_trans(105n, X.cost_sum(r), Nat.add(3n, X.cost_sum(r)), heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), A.le_add_l(3n, X.cost_sum(r)))
    case Con{G.Tile{G.Armored{}, +x, +y, +rot, +item, +to, +links}, +r}:
      A.le_trans(105n, X.cost_sum(r), Nat.add(3n, X.cost_sum(r)), heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), A.le_add_l(3n, X.cost_sum(r)))
    case Con{G.Tile{G.Plastanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      A.le_trans(105n, X.cost_sum(r), Nat.add(3n, X.cost_sum(r)), heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), A.le_add_l(3n, X.cost_sum(r)))
    case Con{G.Tile{G.Junction{}, +x, +y, +rot, +item, +to, +links}, +r}:
      A.le_trans(105n, X.cost_sum(r), Nat.add(3n, X.cost_sum(r)), heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), A.le_add_l(3n, X.cost_sum(r)))
    case Con{G.Tile{G.Bridge{}, +x, +y, +rot, +item, +to, +links}, +r}:
      A.le_trans(105n, X.cost_sum(r), Nat.add(12n, X.cost_sum(r)), heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), A.le_add_l(12n, X.cost_sum(r)))
    case Con{G.Tile{G.Phase{}, +x, +y, +rot, +item, +to, +links}, +r}:
      A.le_trans(105n, X.cost_sum(r), Nat.add(32n, X.cost_sum(r)), heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), A.le_add_l(32n, X.cost_sum(r)))
    case Con{G.Tile{G.Sorter{}, +x, +y, +rot, +item, +to, +links}, +r}:
      A.le_trans(105n, X.cost_sum(r), Nat.add(4n, X.cost_sum(r)), heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), A.le_add_l(4n, X.cost_sum(r)))
    case Con{G.Tile{G.Inverted{}, +x, +y, +rot, +item, +to, +links}, +r}:
      A.le_trans(105n, X.cost_sum(r), Nat.add(4n, X.cost_sum(r)), heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), A.le_add_l(4n, X.cost_sum(r)))
    case Con{G.Tile{G.Router{}, +x, +y, +rot, +item, +to, +links}, +r}:
      A.le_trans(105n, X.cost_sum(r), Nat.add(3n, X.cost_sum(r)), heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), A.le_add_l(3n, X.cost_sum(r)))
    case Con{G.Tile{G.Distributor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      A.le_trans(105n, X.cost_sum(r), Nat.add(8n, X.cost_sum(r)), heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), A.le_add_l(8n, X.cost_sum(r)))
    case Con{G.Tile{G.Overflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      A.le_trans(105n, X.cost_sum(r), Nat.add(6n, X.cost_sum(r)), heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), A.le_add_l(6n, X.cost_sum(r)))
    case Con{G.Tile{G.Underflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      A.le_trans(105n, X.cost_sum(r), Nat.add(6n, X.cost_sum(r)), heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), A.le_add_l(6n, X.cost_sum(r)))
    case Con{G.Tile{G.Unloader{}, +x, +y, +rot, +item, +to, +links}, +r}:
      A.le_trans(105n, X.cost_sum(r), Nat.add(55n, X.cost_sum(r)), heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), A.le_add_l(55n, X.cost_sum(r)))
    case Con{G.Tile{G.Driver{}, +x, +y, +rot, +item, +to, +links}, +r}:
      A.le_trans(105n, X.cost_sum(r), Nat.add(375n, X.cost_sum(r)), heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), A.le_add_l(375n, X.cost_sum(r)))
    case Con{G.Tile{G.Void{}, +x, +y, +rot, +item, +to, +links}, +r}:
      heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some)

type Press is Data:
  OnePress{a: Nat, b: Nat, pr: Game.Rot, ps: Maybe<&2, Nat>, pt: Maybe<&2, Game.Link>, pl: +List<Game.Link>}

def press_tile(p: Press) -> G.Tile:
  match p:
    case OnePress{a, b, pr, ps, pt, pl}:
      G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}

# For 105, with a press: only that press.
def alone(ts: +List<G.Tile>, +kn: Yes(L.all_known(ts, Rs.graphite())), +md: Yes(G.all_modelled(ts)), +some: Yes(Nat.is_lt(0n, L.makers(ts))), +le: T.Le(X.cost_sum(ts), 105n)) -> &p:Press -> {[press_tile(p)] == ts : +List<G.Tile>}:
  match ts:
    case Nil{}:
      Empty.absurd(&p:Press -> {[press_tile(p)] == Nil{} : +List<G.Tile>}, M.clash(some))
    case Con{G.Tile{G.Factory{+k}, +x, +y, +rot, +item, +to, +links}, +r}:
      +e = {press_is(k, R.and_l(L.one_of([Rs.graphite_press()], k), L.set_ok(item, Rs.graphite()), R.and_l(L.one_of([Rs.graphite_press()], k) && L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn))) : {k == Rs.graphite_press() : G.Maker}}
      (OnePress{x, y, rot, item, to, links}, (%Equal.sym(G.Maker, k, Rs.graphite_press(), e) : {[press_tile(OnePress{x, y, rot, item, to, links})] == G.Tile{G.Factory{_}, x, y, rot, item, to, links} <> r : +List<G.Tile>}
        Equal.cong(+List<G.Tile>, +List<G.Tile>, z => press_tile(OnePress{x, y, rot, item, to, links}) <> z, Nil{}, r, nothing(r, R.and_r(L.one_of([Rs.graphite_press()], k) && L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), md, (%e : T.Le(Nat.add(G.maker_cost(_), X.cost_sum(r)), 105n); le)))))
    case Con{G.Tile{G.Node{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&p:Press -> {[press_tile(p)] == G.Tile{G.Node{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 97n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Large{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&p:Press -> {[press_tile(p)] == G.Tile{G.Large{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 87n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Conveyor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&p:Press -> {[press_tile(p)] == G.Tile{G.Conveyor{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 104n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Titanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&p:Press -> {[press_tile(p)] == G.Tile{G.Titanium{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 102n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Armored{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&p:Press -> {[press_tile(p)] == G.Tile{G.Armored{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 102n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Plastanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&p:Press -> {[press_tile(p)] == G.Tile{G.Plastanium{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 102n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Junction{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&p:Press -> {[press_tile(p)] == G.Tile{G.Junction{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 102n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Bridge{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&p:Press -> {[press_tile(p)] == G.Tile{G.Bridge{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 93n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Phase{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&p:Press -> {[press_tile(p)] == G.Tile{G.Phase{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 73n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Sorter{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&p:Press -> {[press_tile(p)] == G.Tile{G.Sorter{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 101n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Inverted{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&p:Press -> {[press_tile(p)] == G.Tile{G.Inverted{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 101n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Router{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&p:Press -> {[press_tile(p)] == G.Tile{G.Router{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 102n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Distributor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&p:Press -> {[press_tile(p)] == G.Tile{G.Distributor{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 97n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Overflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&p:Press -> {[press_tile(p)] == G.Tile{G.Overflow{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 99n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Underflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&p:Press -> {[press_tile(p)] == G.Tile{G.Underflow{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 99n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Unloader{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&p:Press -> {[press_tile(p)] == G.Tile{G.Unloader{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 50n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Driver{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&p:Press -> {[press_tile(p)] == G.Tile{G.Driver{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Void{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&p:Press -> {[press_tile(p)] == G.Tile{G.Void{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(md))

type Few is Data:
  Bare{p: Press}
  First{p: Press, k: Belt}
  Last{k: Belt, p: Press}

def few_tiles(f: Few) -> +List<G.Tile>:
  match f:
    case Bare{p}:
      [press_tile(p)]
    case First{p, k}:
      press_tile(p) <> belt_tiles(k)
    case Last{k, p}:
      List.append(&2, G.Tile, belt_tiles(k), [press_tile(p)])

def with_belt(+x: Nat, +y: Nat, +rot: Game.Rot, +item: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +links: +List<Game.Link>, +r: +List<G.Tile>, got: &k:Belt -> {belt_tiles(k) == r : +List<G.Tile>}) ->
    &f:Few -> {few_tiles(f) == press_tile(OnePress{x, y, rot, item, to, links}) <> r : +List<G.Tile>}:
  (+k, e) = got
  (First{OnePress{x, y, rot, item, to, links}, k}, Equal.cong(+List<G.Tile>, +List<G.Tile>, z => press_tile(OnePress{x, y, rot, item, to, links}) <> z, belt_tiles(k), r, e))

def with_press(+x: Nat, +y: Nat, +rot: Game.Rot, +item: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +links: +List<Game.Link>, +r: +List<G.Tile>, got: &p:Press -> {[press_tile(p)] == r : +List<G.Tile>}) ->
    &f:Few -> {few_tiles(f) == G.Tile{G.Conveyor{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}:
  (+p, e) = got
  (Last{OneBelt{x, y, rot, item, to, links}, p}, Equal.cong(+List<G.Tile>, +List<G.Tile>, z => G.Tile{G.Conveyor{}, x, y, rot, item, to, links} <> z, [press_tile(p)], r, e))

# For 106, with a press: that press and at most one conveyor.
def few(ts: +List<G.Tile>, +kn: Yes(L.all_known(ts, Rs.graphite())), +md: Yes(G.all_modelled(ts)), +some: Yes(Nat.is_lt(0n, L.makers(ts))), +le: T.Le(X.cost_sum(ts), 106n)) -> &f:Few -> {few_tiles(f) == ts : +List<G.Tile>}:
  match ts:
    case Nil{}:
      Empty.absurd(&f:Few -> {few_tiles(f) == Nil{} : +List<G.Tile>}, M.clash(some))
    case Con{G.Tile{G.Factory{+k}, +x, +y, +rot, +item, +to, +links}, +r}:
      +e = {press_is(k, R.and_l(L.one_of([Rs.graphite_press()], k), L.set_ok(item, Rs.graphite()), R.and_l(L.one_of([Rs.graphite_press()], k) && L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn))) : {k == Rs.graphite_press() : G.Maker}}
      %Equal.sym(G.Maker, k, Rs.graphite_press(), e) : &f:Few -> {few_tiles(f) == G.Tile{G.Factory{_}, x, y, rot, item, to, links} <> r : +List<G.Tile>}
      with_belt(x, y, rot, item, to, links, r, light(r, R.and_r(L.one_of([Rs.graphite_press()], k) && L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), md, (%e : T.Le(Nat.add(G.maker_cost(_), X.cost_sum(r)), 106n); le)))
    case Con{G.Tile{G.Node{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&f:Few -> {few_tiles(f) == G.Tile{G.Node{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 98n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Large{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&f:Few -> {few_tiles(f) == G.Tile{G.Large{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 88n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Conveyor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      with_press(x, y, rot, item, to, links, r, alone(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), md, some, le))
    case Con{G.Tile{G.Titanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&f:Few -> {few_tiles(f) == G.Tile{G.Titanium{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 103n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Armored{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&f:Few -> {few_tiles(f) == G.Tile{G.Armored{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 103n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Plastanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&f:Few -> {few_tiles(f) == G.Tile{G.Plastanium{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 103n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Junction{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&f:Few -> {few_tiles(f) == G.Tile{G.Junction{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 103n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Bridge{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&f:Few -> {few_tiles(f) == G.Tile{G.Bridge{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 94n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Phase{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&f:Few -> {few_tiles(f) == G.Tile{G.Phase{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 74n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Sorter{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&f:Few -> {few_tiles(f) == G.Tile{G.Sorter{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 102n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Inverted{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&f:Few -> {few_tiles(f) == G.Tile{G.Inverted{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 102n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Router{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&f:Few -> {few_tiles(f) == G.Tile{G.Router{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 103n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Distributor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&f:Few -> {few_tiles(f) == G.Tile{G.Distributor{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 98n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Overflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&f:Few -> {few_tiles(f) == G.Tile{G.Overflow{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 100n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Underflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&f:Few -> {few_tiles(f) == G.Tile{G.Underflow{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 100n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Unloader{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&f:Few -> {few_tiles(f) == G.Tile{G.Unloader{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(A.le_trans(105n, X.cost_sum(r), 51n, heavy(r, R.and_r(L.set_ok(item, Rs.graphite()), L.all_known(r, Rs.graphite()), kn), some), le)))
    case Con{G.Tile{G.Driver{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&f:Few -> {few_tiles(f) == G.Tile{G.Driver{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(le))
    case Con{G.Tile{G.Void{}, +x, +y, +rot, +item, +to, +links}, +r}:
      Empty.absurd(&f:Few -> {few_tiles(f) == G.Tile{G.Void{}, x, y, rot, item, to, links} <> r : +List<G.Tile>}, M.clash(md))

# ---- None of these makes graphite ----

# What is known of a print that works.
def Known(+ts: +List<G.Tile>, +wide: Nat, +high: Nat, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>) -> Data:
  M.Both(M.Both(Yes(G.apart(G.shift(ts))), Yes(B.some_outlet(outs))), M.Both(M.Both(Yes(L.inlets_ok(ins, Rs.graphite(), ts, L.bounds(ts))), Yes(L.outlets_ok(outs, ts, L.bounds(ts)))), M.Both(Z.Source(ins, ts, L.bounds(ts), 1n), Yes(Nat.is_lt(0n, Am.handed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}))))))

def no_source(+t: G.Tile, +ins: +List<G.Inlet>, +bd: B.Bounds, +no: M.No(Z.isa(2n, t)), s: Z.Source(ins, [t], bd, 1n)) -> Empty:
  (+x, a1) = s
  (+y, a2) = a1
  (+f, a3) = a2
  (h, c) = a3
  (+at, out) = c
  M.clash((%no : Yes((_ && G.covers(t, x, y)) || False{}); at))

def none_handed(+n: Nat, +z: {n == 0n : Nat}, +h: Yes(Nat.is_lt(0n, n))) -> Empty:
  M.clash((%z : Yes(Nat.is_lt(0n, _)); h))

def bare_no(+a: Nat, +b: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +wide: Nat, +high: Nat, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, kn: Known([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], wide, high, ins, outs, grid)) -> Empty:
  (k1, more) = kn
  (k2, k3) = more
  (s, hand) = k3
  no_source(G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, ins, L.bounds([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]), {==}, s)

def first_no(+a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +wide: Nat, +high: Nat, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +kn: Known([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], wide, high, ins, outs, grid)) -> Empty:
  +k1 = {T.first(M.Both(Yes(G.apart(G.shift([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]))), Yes(B.some_outlet(outs))), M.Both(M.Both(Yes(L.inlets_ok(ins, Rs.graphite(), [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], L.bounds([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]))), Yes(L.outlets_ok(outs, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], L.bounds([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}])))), M.Both(Z.Source(ins, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], L.bounds([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]), 1n), Yes(Nat.is_lt(0n, Am.handed(G.Design{G.Layout{wide, high, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]}, ins, outs, grid}))))), kn) : M.Both(Yes(G.apart(G.shift([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]))), Yes(B.some_outlet(outs)))}
  +more = {T.second(M.Both(Yes(G.apart(G.shift([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]))), Yes(B.some_outlet(outs))), M.Both(M.Both(Yes(L.inlets_ok(ins, Rs.graphite(), [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], L.bounds([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]))), Yes(L.outlets_ok(outs, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], L.bounds([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}])))), M.Both(Z.Source(ins, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], L.bounds([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]), 1n), Yes(Nat.is_lt(0n, Am.handed(G.Design{G.Layout{wide, high, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]}, ins, outs, grid}))))), kn) : M.Both(M.Both(Yes(L.inlets_ok(ins, Rs.graphite(), [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], L.bounds([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]))), Yes(L.outlets_ok(outs, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], L.bounds([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}])))), M.Both(Z.Source(ins, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], L.bounds([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]), 1n), Yes(Nat.is_lt(0n, Am.handed(G.Design{G.Layout{wide, high, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]}, ins, outs, grid})))))}
  +k2 = {T.first(M.Both(Yes(L.inlets_ok(ins, Rs.graphite(), [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], L.bounds([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]))), Yes(L.outlets_ok(outs, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], L.bounds([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}])))), M.Both(Z.Source(ins, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], L.bounds([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]), 1n), Yes(Nat.is_lt(0n, Am.handed(G.Design{G.Layout{wide, high, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]}, ins, outs, grid})))), more) : M.Both(Yes(L.inlets_ok(ins, Rs.graphite(), [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], L.bounds([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]))), Yes(L.outlets_ok(outs, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], L.bounds([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]))))}
  none_handed(Am.handed(G.Design{G.Layout{wide, high, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]}, ins, outs, grid}), Dr.idle0(wide, high, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, ins, outs, grid, T.first(Yes(G.apart(G.shift([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]))), Yes(B.some_outlet(outs)), k1), T.second(Yes(G.apart(G.shift([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]))), Yes(B.some_outlet(outs)), k1), T.first(Yes(L.inlets_ok(ins, Rs.graphite(), [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], L.bounds([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]))), Yes(L.outlets_ok(outs, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], L.bounds([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]))), k2), T.second(Yes(L.inlets_ok(ins, Rs.graphite(), [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], L.bounds([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]))), Yes(L.outlets_ok(outs, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], L.bounds([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]))), k2)),
    T.second(Z.Source(ins, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], L.bounds([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]), 1n), Yes(Nat.is_lt(0n, Am.handed(G.Design{G.Layout{wide, high, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]}, ins, outs, grid}))), T.second(M.Both(Yes(L.inlets_ok(ins, Rs.graphite(), [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], L.bounds([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]))), Yes(L.outlets_ok(outs, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], L.bounds([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}])))), M.Both(Z.Source(ins, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}], L.bounds([G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]), 1n), Yes(Nat.is_lt(0n, Am.handed(G.Design{G.Layout{wide, high, [G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}, G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}]}, ins, outs, grid})))), more)))

def last_no(+a: Nat, +b: Nat, +u: Nat, +v: Nat, +pr: Game.Rot, +ps: Maybe<&2, Nat>, +pt: Maybe<&2, Game.Link>, +pl: +List<Game.Link>, +rot: Game.Rot, +qs: Maybe<&2, Nat>, +qt: Maybe<&2, Game.Link>, +ql: +List<Game.Link>, +wide: Nat, +high: Nat, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +kn: Known([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], wide, high, ins, outs, grid)) -> Empty:
  +k1 = {T.first(M.Both(Yes(G.apart(G.shift([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]))), Yes(B.some_outlet(outs))), M.Both(M.Both(Yes(L.inlets_ok(ins, Rs.graphite(), [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], L.bounds([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]))), Yes(L.outlets_ok(outs, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], L.bounds([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}])))), M.Both(Z.Source(ins, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], L.bounds([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]), 1n), Yes(Nat.is_lt(0n, Am.handed(G.Design{G.Layout{wide, high, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]}, ins, outs, grid}))))), kn) : M.Both(Yes(G.apart(G.shift([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]))), Yes(B.some_outlet(outs)))}
  +more = {T.second(M.Both(Yes(G.apart(G.shift([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]))), Yes(B.some_outlet(outs))), M.Both(M.Both(Yes(L.inlets_ok(ins, Rs.graphite(), [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], L.bounds([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]))), Yes(L.outlets_ok(outs, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], L.bounds([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}])))), M.Both(Z.Source(ins, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], L.bounds([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]), 1n), Yes(Nat.is_lt(0n, Am.handed(G.Design{G.Layout{wide, high, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]}, ins, outs, grid}))))), kn) : M.Both(M.Both(Yes(L.inlets_ok(ins, Rs.graphite(), [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], L.bounds([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]))), Yes(L.outlets_ok(outs, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], L.bounds([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}])))), M.Both(Z.Source(ins, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], L.bounds([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]), 1n), Yes(Nat.is_lt(0n, Am.handed(G.Design{G.Layout{wide, high, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]}, ins, outs, grid})))))}
  +k2 = {T.first(M.Both(Yes(L.inlets_ok(ins, Rs.graphite(), [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], L.bounds([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]))), Yes(L.outlets_ok(outs, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], L.bounds([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}])))), M.Both(Z.Source(ins, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], L.bounds([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]), 1n), Yes(Nat.is_lt(0n, Am.handed(G.Design{G.Layout{wide, high, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]}, ins, outs, grid})))), more) : M.Both(Yes(L.inlets_ok(ins, Rs.graphite(), [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], L.bounds([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]))), Yes(L.outlets_ok(outs, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], L.bounds([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]))))}
  none_handed(Am.handed(G.Design{G.Layout{wide, high, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]}, ins, outs, grid}), Dr.idle1(wide, high, a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, ins, outs, grid, T.first(Yes(G.apart(G.shift([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]))), Yes(B.some_outlet(outs)), k1), T.second(Yes(G.apart(G.shift([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]))), Yes(B.some_outlet(outs)), k1), T.first(Yes(L.inlets_ok(ins, Rs.graphite(), [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], L.bounds([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]))), Yes(L.outlets_ok(outs, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], L.bounds([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]))), k2), T.second(Yes(L.inlets_ok(ins, Rs.graphite(), [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], L.bounds([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]))), Yes(L.outlets_ok(outs, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], L.bounds([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]))), k2)),
    T.second(Z.Source(ins, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], L.bounds([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]), 1n), Yes(Nat.is_lt(0n, Am.handed(G.Design{G.Layout{wide, high, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]}, ins, outs, grid}))), T.second(M.Both(Yes(L.inlets_ok(ins, Rs.graphite(), [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], L.bounds([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]))), Yes(L.outlets_ok(outs, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], L.bounds([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}])))), M.Both(Z.Source(ins, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}], L.bounds([G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]), 1n), Yes(Nat.is_lt(0n, Am.handed(G.Design{G.Layout{wide, high, [G.Tile{G.Conveyor{}, u, v, rot, qs, qt, ql}, G.Tile{G.Factory{Rs.graphite_press()}, a, b, pr, ps, pt, pl}]}, ins, outs, grid})))), more)))

def none_works(f: Few, +wide: Nat, +high: Nat, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, kn: Known(few_tiles(f), wide, high, ins, outs, grid)) -> Empty:
  match f:
    case Bare{OnePress{+a, +b, +pr, +ps, +pt, +pl}}:
      bare_no(a, b, pr, ps, pt, pl, wide, high, ins, outs, grid, kn)
    case First{OnePress{+a, +b, +pr, +ps, +pt, +pl}, NoBelt{}}:
      bare_no(a, b, pr, ps, pt, pl, wide, high, ins, outs, grid, kn)
    case First{OnePress{+a, +b, +pr, +ps, +pt, +pl}, OneBelt{+u, +v, +rot, +qs, +qt, +ql}}:
      first_no(a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, wide, high, ins, outs, grid, kn)
    case Last{NoBelt{}, OnePress{+a, +b, +pr, +ps, +pt, +pl}}:
      bare_no(a, b, pr, ps, pt, pl, wide, high, ins, outs, grid, kn)
    case Last{OneBelt{+u, +v, +rot, +qs, +qt, +ql}, OnePress{+a, +b, +pr, +ps, +pt, +pl}}:
      last_no(a, b, u, v, pr, ps, pt, pl, rot, qs, qt, ql, wide, high, ins, outs, grid, kn)

def picked(+ts: +List<G.Tile>, +wide: Nat, +high: Nat, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, got: &f:Few -> {few_tiles(f) == ts : +List<G.Tile>}, kn: Known(ts, wide, high, ins, outs, grid)) -> Empty:
  (+f, e) = got
  none_works(f, wide, high, ins, outs, grid, (%Equal.sym(+List<G.Tile>, few_tiles(f), ts, e) : Known(_, wide, high, ins, outs, grid); kn))

# ---- The law ----

# One kind of machine, as the floor files name it: graphite, one a craft, 90 ticks.
def kind() -> FF.Orb:
  FF.Orb{0n, 1n, 90n, 1073741824}

def positive_num(w: Rate.Rate, u: Nat, +want: U.positive(w), h: Fl.Fits(Rate.per_tick(w), 1n, kind(), u)) -> Yes(Nat.is_lt(0n, u)):
  match w u:
    case Rate.Rate{0n, p} u:
      Empty.absurd(Yes(Nat.is_lt(0n, u)), M.clash(want))
    case Rate.Rate{1n+n, +p} 0n:
      Empty.absurd(Yes(Nat.is_lt(0n, 0n)), M.clash((%A.mul_zero(Rate.den(Rate.per_tick(Rate.Rate{1n+n, p}))) : T.Le(Nat.mul(1n+n, 90n), _); h)))
    case Rate.Rate{1n+n, +p} 1n+v:
      {==}

def some_handed(+w: Rate.Rate, +bs: +List<Rate.Rate>, +d: G.Design, +want: U.positive(w), +kn: Yes(L.all_known(G.tiles_of(d), Rs.graphite())), h: L.works(L.Request{Rs.graphite(), w, bs}, d, 1n)) -> Yes(Nat.is_lt(0n, Am.handed(d))):
  +l = {B.Luck{Nil{}, Nil{}} : B.Luck}
  +u = {N.busy_of(L.start(G.Job{Rs.graphite(), d, M.Nominal{}, l}), 0n) : Nat}
  A.lt_le_trans(0n, u, Am.handed(d), positive_num(w, u, want, Fl.enough(L.Request{Rs.graphite(), w, bs}, d, 1n, l, 0n, kind(), {==}, {==}, {==}, h)), Am.busy_handed(Rs.graphite(), d, M.Nominal{}, l, {==}, kn))

def shared(w: Rate.Rate, h: U.positive(w)) -> Yes(Nat.is_lt(0n, Rate.num(M.share(w, 0n)))):
  match w:
    case Rate.Rate{n, p}:
      h

def legal_of(-A0: Data, -B0: Type, z: A0 & B0) -> A0:
  (a, b) = z
  a

def cheap_no(+w: Rate.Rate, +bs: +List<Rate.Rate>, +ts: +List<G.Tile>, +wide: Nat, +high: Nat, +ins: +List<G.Inlet>, +outs: +List<P.Outlet>, +grid: +List<Game.Link>, +want: U.positive(w), +h: Yes(L.legal(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, L.split(L.Request{Rs.graphite(), w, bs}, 0n))), +hand: Yes(Nat.is_lt(0n, Am.handed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}))), +le: T.Le(X.cost_sum(ts), 106n)) -> Empty:
  +d1 = {G.Design{G.Layout{wide, high, ts}, ins, outs, grid} : G.Design}
  +w1 = {M.share(w, 0n) : Rate.Rate}
  +b1 = {L.shares(bs, 0n) : +List<Rate.Rate>}
  +q = {L.Request{Rs.graphite(), w1, b1} : L.Request}
  +b = {L.bounds(ts) : B.Bounds}
  +front = {Z.left(L.all_known(ts, Rs.graphite()) && G.placed(d1), L.ports_ok(d1, q) && L.supplied_ok(2n, 0n, ins, q), h) : Yes(L.all_known(ts, Rs.graphite()) && G.placed(d1))}
  +rest = {Z.right(L.all_known(ts, Rs.graphite()) && G.placed(d1), L.ports_ok(d1, q) && L.supplied_ok(2n, 0n, ins, q), h) : Yes(L.ports_ok(d1, q) && L.supplied_ok(2n, 0n, ins, q))}
  +pl = {Z.right(L.all_known(ts, Rs.graphite()), G.placed(d1), front) : Yes(G.placed(d1))}
  +md = {Z.left(G.all_modelled(ts), G.apart(G.places_of(G.site(d1))), pl) : Yes(G.all_modelled(ts))}
  +sup = {Z.right(L.ports_ok(d1, q), L.supplied_ok(2n, 0n, ins, q), rest) : Yes(L.supplied_ok(2n, 0n, ins, q))}
  +G5 = {P.distinct(grid) && L.all_nodes(grid, ts) : Bool}
  +G4 = {(B.some_link(grid) || Bool.not(L.needs_power(ts))) && G5 : Bool}
  +G3 = {L.outlets_ok(outs, ts, b) && G4 : Bool}
  +G2 = {L.inlets_ok(ins, Rs.graphite(), ts, b) && G3 : Bool}
  +G1 = {B.some_outlet(outs) && G2 : Bool}
  +G0 = {Nat.is_lt(0n, L.makers(ts)) && G1 : Bool}
  +p0 = {Z.right(B.box_ok(b), G0, Z.left(L.ports_ok(d1, q), L.supplied_ok(2n, 0n, ins, q), rest)) : Yes(G0)}
  +p1 = {Z.right(Nat.is_lt(0n, L.makers(ts)), G1, p0) : Yes(G1)}
  +p2 = {Z.right(B.some_outlet(outs), G2, p1) : Yes(G2)}
  +p3 = {Z.right(L.inlets_ok(ins, Rs.graphite(), ts, b), G3, p2) : Yes(G3)}
  +one = {L.within(ins, 1n, S0.nth_rate(b1, 1n)) && L.enough(ins, 1n, L.use(q, 1n)) : Bool}
  +oi = {Z.left(L.inlets_ok(ins, Rs.graphite(), ts, b), G3, p2) : Yes(L.inlets_ok(ins, Rs.graphite(), ts, b))}
  picked(ts, wide, high, ins, outs, grid, few(ts, Z.left(L.all_known(ts, Rs.graphite()), G.placed(d1), front), md, Z.left(Nat.is_lt(0n, L.makers(ts)), G1, p0), le),
    ((Z.apart_print(ts, ins, outs, grid, Z.right(G.all_modelled(ts), G.apart(G.places_of(G.site(d1))), pl)), Z.left(B.some_outlet(outs), G2, p1)),
      ((oi, Z.left(L.outlets_ok(outs, ts, b), G4, p3)), (Z.supply(ins, ts, q, 1n, oi, Sz.twice_used(w1, shared(w, want)), Z.left(one, True{}, sup)), hand))))

def known_of(+w: Rate.Rate, +bs: +List<Rate.Rate>, d: G.Design, +h: Yes(L.legal(d, L.split(L.Request{Rs.graphite(), w, bs}, 0n)))) -> Yes(L.all_known(G.tiles_of(d), Rs.graphite())):
  match d:
    case G.Design{G.Layout{+wide, +high, +ts}, +ins, +outs, +grid}:
      +q = {L.split(L.Request{Rs.graphite(), w, bs}, 0n) : L.Request}
      Z.left(L.all_known(ts, Rs.graphite()), G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), Z.left(L.all_known(ts, Rs.graphite()) && G.placed(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}), L.ports_ok(G.Design{G.Layout{wide, high, ts}, ins, outs, grid}, q) && L.supplied_ok(2n, 0n, ins, q), h))

def ended(b: Bool, +n: Nat, e: {Nat.is_le(107n, n) == b : Bool}, f: T.Le(n, 106n) -> Empty) -> Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(False{}), f(A.succ_le_of_lt(n, 107n, A.lt_of_le_false(107n, n, e))))

def dear_go(+w: Rate.Rate, +bs: +List<Rate.Rate>, +want: U.positive(w), d: G.Design, +lg: Yes(L.legal(d, L.split(L.Request{Rs.graphite(), w, bs}, 0n))), +hand: Yes(Nat.is_lt(0n, Am.handed(d)))) -> Yes(Nat.is_le(107n, X.cost(d))):
  match d:
    case G.Design{G.Layout{+wide, +high, +ts}, +ins, +outs, +grid}:
      ended(Nat.is_le(107n, X.cost_sum(ts)), X.cost_sum(ts), {==}, le => cheap_no(w, bs, ts, wide, high, ins, outs, grid, want, lg, hand, le))

# NO PRINT THAT MAKES GRAPHITE COSTS LESS THAN 107. d: a design that keeps any request
# for graphite above zero in one copy, whatever its size.
law dearest:
  for +w: Rate.Rate
  for +bs: +List<Rate.Rate>
  for +want: U.positive(w)
  for +d: G.Design
  for h: L.works(L.Request{Rs.graphite(), w, bs}, d, 1n)
  Yes(Nat.is_le(107n, X.cost(d)))

def dearest(w, bs, want, d, h):
  (+lg, keeps) = h
  dear_go(w, bs, want, d, lg, some_handed(w, bs, d, want, known_of(w, bs, d, lg), (lg, keeps)))

