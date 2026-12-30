import Base
import ./Arith.bend as A
import ./AutoBoard.bend as Bo
import ./AutoDrop.bend as De
import ./AutoFire.bend as Fi
import ./AutoLand.bend as La
import ./AutoPlan.bend as Pl
import ./AutoSpot.bend as Sp
import ./AutoSums.bend as Su
import ./AutoTally.bend as Ta
import ./Drift.bend as Dr
import ./Machine.bend as M
import ./Timing.bend as T

# What a tick counts over all blocks, for the line of one item: the line itself
# and the other item's line in steps of a craft, the smelters still to work, those
# that worked, and the silicon there is.

type Five is Data:
  Five{here: Nat, other: Nat, yet: Nat, did: Nat, worth: Nat}

def other(item: M.Item) -> M.Item:
  match item:
    case M.Coal{}:
      M.Sand{}
    case M.Sand{}:
      M.Coal{}
    case M.Silicon{}:
      M.Coal{}

def five(+xs: +List<Sp.Spot>, +item: M.Item, +m: Nat) -> Five:
  Five{Ta.sum(xs, Ta.InLine{item, m}), Ta.sum(xs, Ta.InLine{other(item), m}), Ta.sum(xs, Ta.Yet{}), Ta.sum(xs, Ta.Did{}), Ta.sum(xs, Ta.Worth{})}

# As val, for one spot.
def ones(+x: Sp.Spot, +item: M.Item, +m: Nat) -> Five:
  Five{Ta.val(Ta.InLine{item, m}, x), Ta.val(Ta.InLine{other(item), m}, x), Ta.val(Ta.Yet{}, x), Ta.val(Ta.Did{}, x), Ta.val(Ta.Worth{}, x)}

def plus(a: Five, b: Five) -> Five:
  match a b:
    case Five{h, o, y, d, w} Five{h2, o2, y2, d2, w2}:
      Five{Nat.add(h, h2), Nat.add(o, o2), Nat.add(y, y2), Nat.add(d, d2), Nat.add(w, w2)}

def five_is(+h: Nat, +o: Nat, +y: Nat, +d: Nat, +w: Nat, +h2: Nat, +o2: Nat, +y2: Nat, +d2: Nat, +w2: Nat, +a: {h == h2 : Nat}, +b: {o == o2 : Nat}, +c: {y == y2 : Nat}, +e: {d == d2 : Nat}, +f: {w == w2 : Nat}) ->
    {Five{h, o, y, d, w} == Five{h2, o2, y2, d2, w2} : Five}:
  %Equal.sym(Nat, h, h2, a) : {Five{_, o, y, d, w} == Five{h2, o2, y2, d2, w2} : Five}
  %Equal.sym(Nat, o, o2, b) : {Five{h2, _, y, d, w} == Five{h2, o2, y2, d2, w2} : Five}
  %Equal.sym(Nat, y, y2, c) : {Five{h2, o2, _, d, w} == Five{h2, o2, y2, d2, w2} : Five}
  %Equal.sym(Nat, d, d2, e) : {Five{h2, o2, y2, _, w} == Five{h2, o2, y2, d2, w2} : Five}
  %Equal.sym(Nat, w, w2, f) : {Five{h2, o2, y2, d2, _} == Five{h2, o2, y2, d2, w2} : Five}
  {==}

# One spot changes.
law five_set:
  for +xs: +List<Sp.Spot>
  for +j: Nat
  for +x: Sp.Spot
  for +y: Sp.Spot
  for +item: M.Item
  for +m: Nat
  for +e: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}
  {plus(five(List.set(&2, Sp.Spot, xs, j, y), item, m), ones(x, item, m)) == plus(five(xs, item, m), ones(y, item, m)) : Five}

def five_set(xs, j, x, y, item, m, e):
  +ys = {List.set(&2, Sp.Spot, xs, j, y) : +List<Sp.Spot>}
  five_is(Nat.add(Ta.sum(ys, Ta.InLine{item, m}), Ta.val(Ta.InLine{item, m}, x)), Nat.add(Ta.sum(ys, Ta.InLine{other(item), m}), Ta.val(Ta.InLine{other(item), m}, x)), Nat.add(Ta.sum(ys, Ta.Yet{}), Ta.val(Ta.Yet{}, x)), Nat.add(Ta.sum(ys, Ta.Did{}), Ta.val(Ta.Did{}, x)), Nat.add(Ta.sum(ys, Ta.Worth{}), Ta.val(Ta.Worth{}, x)),
    Nat.add(Ta.sum(xs, Ta.InLine{item, m}), Ta.val(Ta.InLine{item, m}, y)), Nat.add(Ta.sum(xs, Ta.InLine{other(item), m}), Ta.val(Ta.InLine{other(item), m}, y)), Nat.add(Ta.sum(xs, Ta.Yet{}), Ta.val(Ta.Yet{}, y)), Nat.add(Ta.sum(xs, Ta.Did{}), Ta.val(Ta.Did{}, y)), Nat.add(Ta.sum(xs, Ta.Worth{}), Ta.val(Ta.Worth{}, y)),
    Ta.sum_set(xs, j, Ta.InLine{item, m}, x, y, e), Ta.sum_set(xs, j, Ta.InLine{other(item), m}, x, y, e), Ta.sum_set(xs, j, Ta.Yet{}, x, y, e), Ta.sum_set(xs, j, Ta.Did{}, x, y, e), Ta.sum_set(xs, j, Ta.Worth{}, x, y, e))

# ---- If the spot itself counts for n more ----

def here_of(a: Five) -> Nat:
  match a:
    case Five{h, o, y, d, w}:
      h

def more_here(+n: Nat, a: Five) -> Five:
  match a:
    case Five{h, o, y, d, w}:
      Five{Nat.add(h, n), o, y, d, w}

def more_worth(+n: Nat, a: Five) -> Five:
  match a:
    case Five{h, o, y, d, w}:
      Five{h, o, y, d, Nat.add(w, n)}

def sum_more(+xs: +List<Sp.Spot>, +j: Nat, +k: Ta.Sel, +x: Sp.Spot, +y: Sp.Spot, +n: Nat, +e: {List.get(&2, Sp.Spot, xs, j) == Some{x} : Maybe<&2, Sp.Spot>}, +v: {Ta.val(k, y) == Nat.add(n, Ta.val(k, x)) : Nat}) ->
    {Ta.sum(List.set(&2, Sp.Spot, xs, j, y), k) == Nat.add(Ta.sum(xs, k), n) : Nat}:
  Ta.drop_same(Ta.sum(List.set(&2, Sp.Spot, xs, j, y), k), Nat.add(Ta.sum(xs, k), n), Ta.val(k, x),
    Equal.trans(Nat, Nat.add(Ta.sum(List.set(&2, Sp.Spot, xs, j, y), k), Ta.val(k, x)), Nat.add(Ta.sum(xs, k), Ta.val(k, y)), Nat.add(Nat.add(Ta.sum(xs, k), n), Ta.val(k, x)), Ta.sum_set(xs, j, k, x, y, e),
      (%Equal.sym(Nat, Ta.val(k, y), Nat.add(n, Ta.val(k, x)), v) : {Nat.add(Ta.sum(xs, k), _) == Nat.add(Nat.add(Ta.sum(xs, k), n), Ta.val(k, x)) : Nat}
        Equal.sym(Nat, Nat.add(Nat.add(Ta.sum(xs, k), n), Ta.val(k, x)), Nat.add(Ta.sum(xs, k), Nat.add(n, Ta.val(k, x))), A.add_assoc(Ta.sum(xs, k), n, Ta.val(k, x))))))

# ---- Coal or sand in a smelter ----

# m: how fine credit is counted.
def held_more(+m: Nat, +w: Nat, +n: Nat, +r: Nat) -> {Nat.mul(m, Nat.add(Nat.mul(w, 1n+n), r)) == Nat.add(Nat.mul(m, w), Nat.mul(m, Nat.add(Nat.mul(w, n), r))) : Nat}:
  %Equal.sym(Nat, Nat.mul(w, 1n+n), Nat.add(w, Nat.mul(w, n)), A.mul_succ(w, n)) : {Nat.mul(m, Nat.add(_, r)) == Nat.add(Nat.mul(m, w), Nat.mul(m, Nat.add(Nat.mul(w, n), r))) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.add(w, Nat.mul(w, n)), r), Nat.add(w, Nat.add(Nat.mul(w, n), r)), A.add_assoc(w, Nat.mul(w, n), r)) : {Nat.mul(m, _) == Nat.add(Nat.mul(m, w), Nat.mul(m, Nat.add(Nat.mul(w, n), r))) : Nat}
  A.mul_add(m, w, Nat.add(Nat.mul(w, n), r))

def solid(item: M.Item) -> Bool:
  match item:
    case M.Silicon{}:
      False{}
    case M.Coal{}:
      True{}
    case M.Sand{}:
      True{}

law five_fire:
  for +xs: +List<Sp.Spot>
  for +j: Nat
  for item: M.Item
  for +m: Nat
  for +fresh: Bool
  for +did: Bool
  for +out: Nat
  for +g: Nat
  for +coal: Nat
  for +sand: Nat
  for +made: Nat
  for +steps: Nat
  for +rest: Nat
  for +s: M.Yes(solid(item))
  for +e: {List.get(&2, Sp.Spot, xs, j) == Some{Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest}} : Maybe<&2, Sp.Spot>}
  {five(List.set(&2, Sp.Spot, xs, j, Fi.more(item, fresh, did, out, g, coal, sand, made, steps, rest)), item, m) == more_here(Nat.mul(m, Sp.worth(item)), five(xs, item, m)) : Five}

def five_fire(xs, j, item, m, fresh, did, out, g, coal, sand, made, steps, rest, s, e):
  match item:
    case M.Silicon{}:
      Empty.absurd({five(List.set(&2, Sp.Spot, xs, j, Fi.more(M.Silicon{}, fresh, did, out, g, coal, sand, made, steps, rest)), M.Silicon{}, m) == more_here(Nat.mul(m, Sp.worth(M.Silicon{})), five(xs, M.Silicon{}, m)) : Five}, M.clash(s))
    case M.Coal{}:
      +x = {Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest} : Sp.Spot}
      +y = {Fi.more(M.Coal{}, fresh, did, out, g, coal, sand, made, steps, rest) : Sp.Spot}
      +ys = {List.set(&2, Sp.Spot, xs, j, y) : +List<Sp.Spot>}
      five_is(Ta.sum(ys, Ta.InLine{M.Coal{}, m}), Ta.sum(ys, Ta.InLine{M.Sand{}, m}), Ta.sum(ys, Ta.Yet{}), Ta.sum(ys, Ta.Did{}), Ta.sum(ys, Ta.Worth{}),
        Nat.add(Ta.sum(xs, Ta.InLine{M.Coal{}, m}), Nat.mul(m, Sp.worth(M.Coal{}))), Ta.sum(xs, Ta.InLine{M.Sand{}, m}), Ta.sum(xs, Ta.Yet{}), Ta.sum(xs, Ta.Did{}), Ta.sum(xs, Ta.Worth{}),
        sum_more(xs, j, Ta.InLine{M.Coal{}, m}, x, y, Nat.mul(m, Sp.worth(M.Coal{})), e, held_more(m, Sp.worth(M.Coal{}), coal, 1n+rest)), Ta.sum_same(xs, j, Ta.InLine{M.Sand{}, m}, x, y, e, {==}), Ta.sum_same(xs, j, Ta.Yet{}, x, y, e, {==}), Ta.sum_same(xs, j, Ta.Did{}, x, y, e, {==}), Ta.sum_same(xs, j, Ta.Worth{}, x, y, e, {==}))
    case M.Sand{}:
      +x = {Sp.Melt{fresh, did, out, g, coal, sand, made, steps, rest} : Sp.Spot}
      +y = {Fi.more(M.Sand{}, fresh, did, out, g, coal, sand, made, steps, rest) : Sp.Spot}
      +ys = {List.set(&2, Sp.Spot, xs, j, y) : +List<Sp.Spot>}
      five_is(Ta.sum(ys, Ta.InLine{M.Sand{}, m}), Ta.sum(ys, Ta.InLine{M.Coal{}, m}), Ta.sum(ys, Ta.Yet{}), Ta.sum(ys, Ta.Did{}), Ta.sum(ys, Ta.Worth{}),
        Nat.add(Ta.sum(xs, Ta.InLine{M.Sand{}, m}), Nat.mul(m, Sp.worth(M.Sand{}))), Ta.sum(xs, Ta.InLine{M.Coal{}, m}), Ta.sum(xs, Ta.Yet{}), Ta.sum(xs, Ta.Did{}), Ta.sum(xs, Ta.Worth{}),
        sum_more(xs, j, Ta.InLine{M.Sand{}, m}, x, y, Nat.mul(m, Sp.worth(M.Sand{})), e, held_more(m, Sp.worth(M.Sand{}), sand, 1n+rest)), Ta.sum_same(xs, j, Ta.InLine{M.Coal{}, m}, x, y, e, {==}), Ta.sum_same(xs, j, Ta.Yet{}, x, y, e, {==}), Ta.sum_same(xs, j, Ta.Did{}, x, y, e, {==}), Ta.sum_same(xs, j, Ta.Worth{}, x, y, e, {==}))
