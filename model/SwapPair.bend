import Base
import ./LastAnyBuild.bend as Lb
import ./Machine.bend as M
import ./Ports.bend as P
import ./SwapAny.bend as An

# A list that LastAnyBuild.inlets_mixed takes for a mix of two inlets is one of two: as they
# were, or the other way round (two_orders). Copied from SwapBuilt.bend, which needs the runs of
# the big prints as well.

def Orders(+a: P.Inlet, +b: P.Inlet, +us: +List<P.Inlet>) -> Type:
  {us == [a, b] : +List<P.Inlet>} | {us == [b, a] : +List<P.Inlet>}

def last_nil(+b: P.Inlet, t: +List<P.Inlet>, h: M.Yes(Lb.empty(~P.Inlet, t))) -> {b <> t == [b] : +List<P.Inlet>}:
  match t:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      Empty.absurd({b <> x <> r == [b] : +List<P.Inlet>}, M.clash(h))

def last_no(m: Maybe<&2, +List<P.Inlet>>, +b: P.Inlet, +c: P.Inlet, +t: +List<P.Inlet>, h: M.Yes(Lb.then(~P.Inlet, Lb.put(~P.Inlet, c, m), v => Lb.empty(~P.Inlet, v)))) -> {c <> t == [b] : +List<P.Inlet>}:
  match m:
    case None{}:
      Empty.absurd({c <> t == [b] : +List<P.Inlet>}, M.clash(h))
    case Some{w}:
      Empty.absurd({c <> t == [b] : +List<P.Inlet>}, M.clash(h))

def last_go(same: Bool, +b: P.Inlet, +c: P.Inlet, +t: +List<P.Inlet>, +e: {Lb.inlet_is(b, c) == same : Bool}, h: M.Yes(Lb.then(~P.Inlet, Lb.here(~P.Inlet, same, c, t, _ => Lb.without(~P.Inlet, ~Lb.inlet_is, b, t)), v => Lb.empty(~P.Inlet, v)))) -> {c <> t == [b] : +List<P.Inlet>}:
  match same:
    case True{}:
      %An.inlet_true(b, c, e) : {_ <> t == [b] : +List<P.Inlet>}
      last_nil(b, t, h)
    case False{}:
      last_no(Lb.without(~P.Inlet, ~Lb.inlet_is, b, t), b, c, t, h)

# r is just b.
def last_is(+b: P.Inlet, r: +List<P.Inlet>, h: M.Yes(Lb.mixed(~P.Inlet, ~Lb.inlet_is, [b], r))) -> {r == [b] : +List<P.Inlet>}:
  match r:
    case Nil{}:
      Empty.absurd({Nil{} == [b] : +List<P.Inlet>}, M.clash(h))
    case Con{+c, +t}:
      last_go(Lb.inlet_is(b, c), b, c, t, {==}, h)

def second_in(+a: P.Inlet, l: +List<P.Inlet>) -> +List<P.Inlet>:
  match l:
    case Nil{}:
      [a]
    case Con{x, r}:
      x <> a <> r

def tail_none(l: +List<P.Inlet>) -> Bool:
  match l:
    case Con{x, Con{y, r}}:
      False{}
    case o:
      True{}

def second_no(m: Maybe<&2, +List<P.Inlet>>, +a: P.Inlet, +b: P.Inlet, +u: P.Inlet, +c: P.Inlet, +t: +List<P.Inlet>, h: M.Yes(Lb.then(~P.Inlet, Lb.put(~P.Inlet, u, Lb.put(~P.Inlet, c, m)), v => Lb.mixed(~P.Inlet, ~Lb.inlet_is, [b], v)))) -> {u <> c <> t == [b, a] : +List<P.Inlet>}:
  match m:
    case None{}:
      Empty.absurd({u <> c <> t == [b, a] : +List<P.Inlet>}, M.clash(h))
    case Some{+w}:
      Empty.absurd({u <> c <> t == [b, a] : +List<P.Inlet>}, M.clash(Equal.cong(+List<P.Inlet>, Bool, l => tail_none(l), u <> c <> w, [b], last_is(b, u <> c <> w, h))))

def second_go(same: Bool, +a: P.Inlet, +b: P.Inlet, +u: P.Inlet, +c: P.Inlet, +t: +List<P.Inlet>, +e: {Lb.inlet_is(a, c) == same : Bool},
  h: M.Yes(Lb.then(~P.Inlet, Lb.put(~P.Inlet, u, Lb.here(~P.Inlet, same, c, t, _ => Lb.without(~P.Inlet, ~Lb.inlet_is, a, t))), v => Lb.mixed(~P.Inlet, ~Lb.inlet_is, [b], v)))) -> {u <> c <> t == [b, a] : +List<P.Inlet>}:
  match same:
    case True{}:
      %An.inlet_true(a, c, e) : {u <> _ <> t == [b, a] : +List<P.Inlet>}
      Equal.cong(+List<P.Inlet>, +List<P.Inlet>, l => second_in(a, l), u <> t, [b], last_is(b, u <> t, h))
    case False{}:
      second_no(Lb.without(~P.Inlet, ~Lb.inlet_is, a, t), a, b, u, c, t, h)

def two_second(r: +List<P.Inlet>, +a: P.Inlet, +b: P.Inlet, +u: P.Inlet, h: M.Yes(Lb.then(~P.Inlet, Lb.put(~P.Inlet, u, Lb.without(~P.Inlet, ~Lb.inlet_is, a, r)), v => Lb.mixed(~P.Inlet, ~Lb.inlet_is, [b], v)))) -> Orders(a, b, u <> r):
  match r:
    case Nil{}:
      Empty.absurd(Orders(a, b, [u]), M.clash(h))
    case Con{+c, +t}:
      Inr{second_go(Lb.inlet_is(a, c), a, b, u, c, t, {==}, h)}

def two_first(same: Bool, +a: P.Inlet, +b: P.Inlet, +u: P.Inlet, +r: +List<P.Inlet>, +e: {Lb.inlet_is(a, u) == same : Bool},
  h: M.Yes(Lb.then(~P.Inlet, Lb.here(~P.Inlet, same, u, r, _ => Lb.without(~P.Inlet, ~Lb.inlet_is, a, r)), v => Lb.mixed(~P.Inlet, ~Lb.inlet_is, [b], v)))) -> Orders(a, b, u <> r):
  match same:
    case True{}:
      Inl{(%An.inlet_true(a, u, e) : {_ <> r == [a, b] : +List<P.Inlet>}; Equal.cong(+List<P.Inlet>, +List<P.Inlet>, t => a <> t, r, [b], last_is(b, r, h)))}
    case False{}:
      two_second(r, a, b, u, h)

# Two entries have two orders.
def two_orders(+a: P.Inlet, +b: P.Inlet, us: +List<P.Inlet>, +h: M.Yes(Lb.inlets_mixed([a, b], us))) -> {us == [a, b] : +List<P.Inlet>} | {us == [b, a] : +List<P.Inlet>}:
  match us:
    case Nil{}:
      Empty.absurd({Nil{} == [a, b] : +List<P.Inlet>} | {Nil{} == [b, a] : +List<P.Inlet>}, M.clash(h))
    case Con{+u, +r}:
      two_first(Lb.inlet_is(a, u), a, b, u, r, {==}, h)
