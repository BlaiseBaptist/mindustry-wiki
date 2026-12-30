import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Handover.bend as H
import ./LeakDay.bend as D
import ./Machine.bend as M
import ./Rate.bend as Rate
import ./Service.bend as Service
import ./Timing.bend as T

# A print that faults once delivers no request of more than nothing.
# From Strips.bend of claude/bend-strips d46f484, which needs an older Final.bend.

def stays(p: B.Pour, clock: Nat, m: B.Plant) -> M.Yes(D.faulted(B.after(m, B.close(p, clock, True{})))):
  match p:
    case B.Pour{levels, coal, sand, B.Work{cells, done, todo, sold, wrong, lost}}:
      {==}

def nothing(p: B.Pour, clock: Nat) -> {M.silicon_in(B.report_of(B.close(p, clock, True{}))) == 0n : Nat}:
  match p:
    case B.Pour{levels, coal, sand, B.Work{cells, done, todo, sold, wrong, lost}}:
      {==}

def still_faulted(x: B.Live, +e: M.Yes(D.faulted(x))) -> M.Yes(D.faulted(B.step(x))):
  match x:
    case B.Live{B.Plant{+parts, +feeds}, B.State{+cells, +order, +levels, +clock, +warm, +fault}}:
      +now = B.later(clock)
      +t = B.tick_of(now, warm)
      +p = B.ran(parts, t, B.pour(feeds, parts, t, levels, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))
      %Equal.sym(Bool, fault, True{}, e) : M.Yes(D.faulted(B.after(B.Plant{parts, feeds}, B.close(p, now, _))))
      stays(p, now, B.Plant{parts, feeds})

def none_sold(x: B.Live, +e: M.Yes(D.faulted(x))) -> {B.silicon(x) == 0n : Nat}:
  match x:
    case B.Live{B.Plant{+parts, +feeds}, B.State{+cells, +order, +levels, +clock, +warm, +fault}}:
      +now = B.later(clock)
      +t = B.tick_of(now, warm)
      +p = B.ran(parts, t, B.pour(feeds, parts, t, levels, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))
      %Equal.sym(Bool, fault, True{}, e) : {M.silicon_in(B.report_of(B.close(p, now, _))) == 0n : Nat}
      nothing(p, now)

def dead(t: Nat, +x: B.Live, +e: M.Yes(D.faulted(x))) -> {C.made(~B.Live, ~B.step, ~B.silicon, t, x) == 0n : Nat}:
  match t:
    case 0n:
      {==}
    case 1n++p:
      %Equal.sym(Nat, B.silicon(x), 0n, none_sold(x, e)) : {Nat.add(_, C.made(~B.Live, ~B.step, ~B.silicon, p, B.step(x))) == 0n : Nat}
      dead(p, B.step(x), still_faulted(x, e))

def zero_le(n: Nat) -> T.Le(0n, n):
  match n:
    case 0n:
      {==}
    case 1n+p:
      {==}

# After a fault at tick k, no horizon has more than the first k ticks made.
def capped(k: Nat, t: Nat, +x: B.Live, +e: M.Yes(D.faulted(C.run(~B.Live, ~B.step, k, x)))) ->
    T.Le(C.made(~B.Live, ~B.step, ~B.silicon, t, x), C.made(~B.Live, ~B.step, ~B.silicon, k, x)):
  match k t:
    case 0n +t:
      %Equal.sym(Nat, C.made(~B.Live, ~B.step, ~B.silicon, t, x), 0n, dead(t, x, e)) : T.Le(_, 0n)
      {==}
    case 1n++j 0n:
      zero_le(C.made(~B.Live, ~B.step, ~B.silicon, 1n+j, x))
    case 1n++j 1n++u:
      A.add_le_add_l(B.silicon(x), C.made(~B.Live, ~B.step, ~B.silicon, u, B.step(x)), C.made(~B.Live, ~B.step, ~B.silicon, j, B.step(x)), capped(j, u, B.step(x), e))

def not_zero(n: Nat, a: M.Yes(Nat.is_lt(0n, n)), b: M.Yes(Nat.is_le(n, 0n))) -> Empty:
  match n:
    case 0n:
      M.clash(a)
    case 1n+p:
      M.clash(b)

# No rate above 0 is kept up by a machine that faults at some tick k.
def fault_stops(+x: B.Live, +r: Rate.Rate, +n: Nat, +k: Nat, +want: M.Yes(Nat.is_lt(0n, Rate.num(r))), +e: M.Yes(D.faulted(C.run(~B.Live, ~B.step, k, x))),
    claim: C.sustained(~B.Live, ~B.step, ~B.silicon, Rate.num(r), Nat.mul(Rate.den(r), n), x)) -> Empty:
  (+c, all) = claim
  +dn = Nat.mul(Rate.den(r), n)
  +top = Nat.add(Nat.mul(dn, C.made(~B.Live, ~B.step, ~B.silicon, k, x)), c)
  not_zero(Rate.num(r), want, H.slope(Nat.is_le(Rate.num(r), 0n), Rate.num(r), 0n, top, {==},
    +t => A.le_trans(Nat.mul(Rate.num(r), t), Nat.add(Nat.mul(dn, C.made(~B.Live, ~B.step, ~B.silicon, t, x)), c), top,
      T.as_le(Nat.mul(Rate.num(r), t), Nat.add(Nat.mul(dn, C.made(~B.Live, ~B.step, ~B.silicon, t, x)), c), all(t)),
      A.add_le_add_r(Nat.mul(dn, C.made(~B.Live, ~B.step, ~B.silicon, t, x)), Nat.mul(dn, C.made(~B.Live, ~B.step, ~B.silicon, k, x)), c,
        A.mul_le_mul_l(dn, C.made(~B.Live, ~B.step, ~B.silicon, t, x), C.made(~B.Live, ~B.step, ~B.silicon, k, x), capped(k, t, x, e))))))

def fault_ends(+x: B.Live, +r: Rate.Rate, +n: Nat, +k: Nat, +want: M.Yes(Nat.is_lt(0n, Rate.num(r))), +e: M.Yes(D.faulted(C.run(~B.Live, ~B.step, k, x))),
    d: Service.delivers(~B.Live, ~B.step, ~B.silicon, r, x, n)) -> Empty:
  fault_stops(x, r, n, k, want, e, Service.one_delivers(~B.Live, ~B.step, ~B.silicon, r, x, n, d))
