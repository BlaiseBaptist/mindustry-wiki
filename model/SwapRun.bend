import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Cycle.bend as C
import ./Law.bend as L
import ./Machine.bend as M
import ./Rate.bend as Rate
import ./Service.bend as Service
import ./Swap.bend as Sw
import ./SwapKind.bend as Ki
import ./SwapStep.bend as St
import ./Timing.bend as T

# A running plant and the same with the numbers z and z + 1 changed deliver, take
# and work the same in every tick, so what holds of one for ever holds of the other.

# ---- The smelters' clocks ----

def prog(c: B.Cell) -> U32:
  match c:
    case B.Smelt{a, b, m, p, t}:
      p
    case c:
      0

def tick(yes: Bool, p: U32, xs: +List<U32>) -> +List<U32>:
  match yes:
    case True{}:
      p <> xs
    case False{}:
      xs

def clocks_con(c: B.Cell, +r: +List<B.Cell>) -> {L.clocks(c <> r) == tick(Ki.smelt(c), prog(c), L.clocks(r)) : +List<U32>}:
  match c:
    case B.Belt{a0, a1, a2}:
      {==}
    case B.Smelt{a0, a1, a2, a3, a4}:
      {==}
    case B.Held{a0, a1, a2, a3, a4, a5, a6}:
      {==}
    case B.Lanes{a0, a1, a2, a3, a4}:
      {==}
    case B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}:
      {==}
    case B.Flips{a0, a1, a2, a3}:
      {==}
    case B.Lift{a0, a1, a2}:
      {==}
    case B.Tray{a0, a1, a2, a3, a4, a5}:
      {==}
    case B.Still{}:
      {==}

def each_con(+z: Nat, c: B.Cell, +r: +List<B.Cell>, +e: {L.clocks(St.each_Cell(z, r)) == L.clocks(r) : +List<U32>}) -> {L.clocks(St.e_Cell(z, c) <> St.each_Cell(z, r)) == L.clocks(c <> r) : +List<U32>}:
  match c:
    case B.Belt{a0, a1, a2}:
      e
    case B.Smelt{a0, a1, a2, +a3, a4}:
      Equal.cong(+List<U32>, +List<U32>, t => a3 <> t, L.clocks(St.each_Cell(z, r)), L.clocks(r), e)
    case B.Held{a0, a1, a2, a3, a4, a5, a6}:
      e
    case B.Lanes{a0, a1, a2, a3, a4}:
      e
    case B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}:
      e
    case B.Flips{a0, a1, a2, a3}:
      e
    case B.Lift{a0, a1, a2}:
      e
    case B.Tray{a0, a1, a2, a3, a4, a5}:
      e
    case B.Still{}:
      e

def clocks_each(+z: Nat, cs: +List<B.Cell>) -> {L.clocks(St.each_Cell(z, cs)) == L.clocks(cs) : +List<U32>}:
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      each_con(z, c, r, clocks_each(z, r))

def two_turn(k: Bool, j: Bool, +t: M.Timing, +p: U32, +q: U32, +p2: U32, +q2: U32, +xs: +List<U32>, +ys: +List<U32>) ->
    {T.paced(t, tick(j, q, tick(k, p, xs)), tick(j, q2, tick(k, p2, ys))) == T.paced(t, tick(k, p, tick(j, q, xs)), tick(k, p2, tick(j, q2, ys))) : Nat}:
  match k j:
    case True{} True{}:
      A.add_left_comm(M.ones(U32.is_eq(q2, T.pace(t, q))), M.ones(U32.is_eq(p2, T.pace(t, p))), T.paced(t, xs, ys))
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def one_more(k: Bool, +t: M.Timing, +p: U32, +p2: U32, +xs: +List<U32>, +ys: +List<U32>, +us: +List<U32>, +vs: +List<U32>, +e: {T.paced(t, xs, ys) == T.paced(t, us, vs) : Nat}) ->
    {T.paced(t, tick(k, p, xs), tick(k, p2, ys)) == T.paced(t, tick(k, p, us), tick(k, p2, vs)) : Nat}:
  match k:
    case True{}:
      Equal.cong(Nat, Nat, n => Nat.add(M.ones(U32.is_eq(p2, T.pace(t, p))), n), T.paced(t, xs, ys), T.paced(t, us, vs), e)
    case False{}:
      e

def con2(+a: B.Cell, +b: B.Cell, +r: +List<B.Cell>) -> {L.clocks(a <> b <> r) == tick(Ki.smelt(a), prog(a), tick(Ki.smelt(b), prog(b), L.clocks(r))) : +List<U32>}:
  Equal.trans(+List<U32>, L.clocks(a <> b <> r), tick(Ki.smelt(a), prog(a), L.clocks(b <> r)), tick(Ki.smelt(a), prog(a), tick(Ki.smelt(b), prog(b), L.clocks(r))),
    clocks_con(a, b <> r), Equal.cong(+List<U32>, +List<U32>, t => tick(Ki.smelt(a), prog(a), t), L.clocks(b <> r), tick(Ki.smelt(b), prog(b), L.clocks(r)), clocks_con(b, r)))

def kind_eq(k: Bool, +c: B.Cell, h: M.Yes(Ki.same(k, Ki.smelt(c)))) -> {Ki.smelt(c) == k : Bool}:
  Equal.sym(Bool, k, Ki.smelt(c), Ki.same_true(k, Ki.smelt(c), h))

law pair_turn:
  for +k: Bool
  for +j: Bool
  for +t: M.Timing
  for +a: B.Cell
  for +b: B.Cell
  for +c: B.Cell
  for +d: B.Cell
  for +r: +List<B.Cell>
  for +s: +List<B.Cell>
  for +ea: {Ki.smelt(a) == k : Bool}
  for +eb: {Ki.smelt(b) == j : Bool}
  for +ec: {Ki.smelt(c) == k : Bool}
  for +ed: {Ki.smelt(d) == j : Bool}
  {T.paced(t, L.clocks(b <> a <> r), L.clocks(d <> c <> s)) == T.paced(t, L.clocks(a <> b <> r), L.clocks(c <> d <> s)) : Nat}

def pair_turn(k, j, t, a, b, c, d, r, s, ea, eb, ec, ed):
  +x = L.clocks(r)
  +y = L.clocks(s)
  %Equal.sym(+List<U32>, L.clocks(b <> a <> r), tick(Ki.smelt(b), prog(b), tick(Ki.smelt(a), prog(a), x)), con2(b, a, r)) : {T.paced(t, _, L.clocks(d <> c <> s)) == T.paced(t, L.clocks(a <> b <> r), L.clocks(c <> d <> s)) : Nat}
  %Equal.sym(+List<U32>, L.clocks(d <> c <> s), tick(Ki.smelt(d), prog(d), tick(Ki.smelt(c), prog(c), y)), con2(d, c, s)) : {T.paced(t, tick(Ki.smelt(b), prog(b), tick(Ki.smelt(a), prog(a), x)), _) == T.paced(t, L.clocks(a <> b <> r), L.clocks(c <> d <> s)) : Nat}
  %Equal.sym(+List<U32>, L.clocks(a <> b <> r), tick(Ki.smelt(a), prog(a), tick(Ki.smelt(b), prog(b), x)), con2(a, b, r)) :
    {T.paced(t, tick(Ki.smelt(b), prog(b), tick(Ki.smelt(a), prog(a), x)), tick(Ki.smelt(d), prog(d), tick(Ki.smelt(c), prog(c), y))) == T.paced(t, _, L.clocks(c <> d <> s)) : Nat}
  %Equal.sym(+List<U32>, L.clocks(c <> d <> s), tick(Ki.smelt(c), prog(c), tick(Ki.smelt(d), prog(d), y)), con2(c, d, s)) :
    {T.paced(t, tick(Ki.smelt(b), prog(b), tick(Ki.smelt(a), prog(a), x)), tick(Ki.smelt(d), prog(d), tick(Ki.smelt(c), prog(c), y))) == T.paced(t, tick(Ki.smelt(a), prog(a), tick(Ki.smelt(b), prog(b), x)), _) : Nat}
  %Equal.sym(Bool, Ki.smelt(a), k, ea) :
    {T.paced(t, tick(Ki.smelt(b), prog(b), tick(_, prog(a), x)), tick(Ki.smelt(d), prog(d), tick(Ki.smelt(c), prog(c), y))) == T.paced(t, tick(_, prog(a), tick(Ki.smelt(b), prog(b), x)), tick(Ki.smelt(c), prog(c), tick(Ki.smelt(d), prog(d), y))) : Nat}
  %Equal.sym(Bool, Ki.smelt(b), j, eb) :
    {T.paced(t, tick(_, prog(b), tick(k, prog(a), x)), tick(Ki.smelt(d), prog(d), tick(Ki.smelt(c), prog(c), y))) == T.paced(t, tick(k, prog(a), tick(_, prog(b), x)), tick(Ki.smelt(c), prog(c), tick(Ki.smelt(d), prog(d), y))) : Nat}
  %Equal.sym(Bool, Ki.smelt(c), k, ec) :
    {T.paced(t, tick(j, prog(b), tick(k, prog(a), x)), tick(Ki.smelt(d), prog(d), tick(_, prog(c), y))) == T.paced(t, tick(k, prog(a), tick(j, prog(b), x)), tick(_, prog(c), tick(Ki.smelt(d), prog(d), y))) : Nat}
  %Equal.sym(Bool, Ki.smelt(d), j, ed) :
    {T.paced(t, tick(j, prog(b), tick(k, prog(a), x)), tick(_, prog(d), tick(k, prog(c), y))) == T.paced(t, tick(k, prog(a), tick(j, prog(b), x)), tick(k, prog(c), tick(_, prog(d), y))) : Nat}
  two_turn(k, j, t, prog(a), prog(b), prog(c), prog(d), x, y)

def con_same(+k: Bool, +t: M.Timing, +a: B.Cell, +c: B.Cell, +r: +List<B.Cell>, +s: +List<B.Cell>, +u: +List<B.Cell>, +v: +List<B.Cell>, +ea: {Ki.smelt(a) == k : Bool}, +ec: {Ki.smelt(c) == k : Bool},
  +e: {T.paced(t, L.clocks(r), L.clocks(s)) == T.paced(t, L.clocks(u), L.clocks(v)) : Nat}) -> {T.paced(t, L.clocks(a <> r), L.clocks(c <> s)) == T.paced(t, L.clocks(a <> u), L.clocks(c <> v)) : Nat}:
  %Equal.sym(+List<U32>, L.clocks(a <> r), tick(Ki.smelt(a), prog(a), L.clocks(r)), clocks_con(a, r)) : {T.paced(t, _, L.clocks(c <> s)) == T.paced(t, L.clocks(a <> u), L.clocks(c <> v)) : Nat}
  %Equal.sym(+List<U32>, L.clocks(a <> u), tick(Ki.smelt(a), prog(a), L.clocks(u)), clocks_con(a, u)) : {T.paced(t, tick(Ki.smelt(a), prog(a), L.clocks(r)), L.clocks(c <> s)) == T.paced(t, _, L.clocks(c <> v)) : Nat}
  %Equal.sym(+List<U32>, L.clocks(c <> s), tick(Ki.smelt(c), prog(c), L.clocks(s)), clocks_con(c, s)) : {T.paced(t, tick(Ki.smelt(a), prog(a), L.clocks(r)), _) == T.paced(t, tick(Ki.smelt(a), prog(a), L.clocks(u)), L.clocks(c <> v)) : Nat}
  %Equal.sym(+List<U32>, L.clocks(c <> v), tick(Ki.smelt(c), prog(c), L.clocks(v)), clocks_con(c, v)) : {T.paced(t, tick(Ki.smelt(a), prog(a), L.clocks(r)), tick(Ki.smelt(c), prog(c), L.clocks(s))) == T.paced(t, tick(Ki.smelt(a), prog(a), L.clocks(u)), _) : Nat}
  %Equal.sym(Bool, Ki.smelt(a), k, ea) : {T.paced(t, tick(_, prog(a), L.clocks(r)), tick(Ki.smelt(c), prog(c), L.clocks(s))) == T.paced(t, tick(_, prog(a), L.clocks(u)), tick(Ki.smelt(c), prog(c), L.clocks(v))) : Nat}
  %Equal.sym(Bool, Ki.smelt(c), k, ec) : {T.paced(t, tick(k, prog(a), L.clocks(r)), tick(_, prog(c), L.clocks(s))) == T.paced(t, tick(k, prog(a), L.clocks(u)), tick(_, prog(c), L.clocks(v))) : Nat}
  one_more(k, t, prog(a), prog(c), L.clocks(r), L.clocks(s), L.clocks(u), L.clocks(v), e)

def paced_two(+k: Bool, q: +List<Bool>, +c: B.Cell, r: +List<B.Cell>, +d: B.Cell, s: +List<B.Cell>, +t: M.Timing, +h: M.Yes(Ki.fitsL_Cell(k <> q, c <> r)), +g: M.Yes(Ki.fitsL_Cell(k <> q, d <> s))) ->
    {T.paced(t, L.clocks(Sw.at(0n, B.Cell, c <> r)), L.clocks(Sw.at(0n, B.Cell, d <> s))) == T.paced(t, L.clocks(c <> r), L.clocks(d <> s)) : Nat}:
  match q r s:
    case Nil{} Nil{} Nil{}:
      {==}
    case Nil{} Nil{} Con{+b, +v}:
      Empty.absurd({T.paced(t, L.clocks([c]), L.clocks(b <> d <> v)) == T.paced(t, L.clocks([c]), L.clocks(d <> b <> v)) : Nat}, M.clash(M.right(Ki.same(k, Ki.smelt(d)), False{}, g)))
    case Nil{} Con{+a, +u} +s:
      Empty.absurd({T.paced(t, L.clocks(a <> c <> u), L.clocks(Sw.at(0n, B.Cell, d <> s))) == T.paced(t, L.clocks(c <> a <> u), L.clocks(d <> s)) : Nat}, M.clash(M.right(Ki.same(k, Ki.smelt(c)), False{}, h)))
    case Con{+j, +q} Nil{} +s:
      Empty.absurd({T.paced(t, L.clocks([c]), L.clocks(Sw.at(0n, B.Cell, d <> s))) == T.paced(t, L.clocks([c]), L.clocks(d <> s)) : Nat}, M.clash(M.right(Ki.same(k, Ki.smelt(c)), False{}, h)))
    case Con{+j, +q} Con{+a, +u} Nil{}:
      Empty.absurd({T.paced(t, L.clocks(a <> c <> u), L.clocks([d])) == T.paced(t, L.clocks(c <> a <> u), L.clocks([d])) : Nat}, M.clash(M.right(Ki.same(k, Ki.smelt(d)), False{}, g)))
    case Con{+j, +q} Con{+a, +u} Con{+b, +v}:
      +h2 = {M.right(Ki.same(k, Ki.smelt(c)), Ki.fitsL_Cell(j <> q, a <> u), h) : M.Yes(Ki.fitsL_Cell(j <> q, a <> u))}
      +g2 = {M.right(Ki.same(k, Ki.smelt(d)), Ki.fitsL_Cell(j <> q, b <> v), g) : M.Yes(Ki.fitsL_Cell(j <> q, b <> v))}
      pair_turn(k, j, t, c, a, d, b, u, v, kind_eq(k, c, M.left(Ki.same(k, Ki.smelt(c)), Ki.fitsL_Cell(j <> q, a <> u), h)), kind_eq(j, a, M.left(Ki.same(j, Ki.smelt(a)), Ki.fitsL_Cell(q, u), h2)),
        kind_eq(k, d, M.left(Ki.same(k, Ki.smelt(d)), Ki.fitsL_Cell(j <> q, b <> v), g)), kind_eq(j, b, M.left(Ki.same(j, Ki.smelt(b)), Ki.fitsL_Cell(q, v), g2)))

# The smelters of cs that made a full step to ds, in the other order of the file.
def paced_at(z: Nat, ks: +List<Bool>, cs: +List<B.Cell>, ds: +List<B.Cell>, +t: M.Timing, +h: M.Yes(Ki.fitsL_Cell(ks, cs)), +g: M.Yes(Ki.fitsL_Cell(ks, ds))) ->
    {T.paced(t, L.clocks(Sw.at(z, B.Cell, cs)), L.clocks(Sw.at(z, B.Cell, ds))) == T.paced(t, L.clocks(cs), L.clocks(ds)) : Nat}:
  match z ks cs ds:
    case 0n Nil{} Nil{} Nil{}:
      {==}
    case 1n+z Nil{} Nil{} Nil{}:
      {==}
    case +z Nil{} Nil{} Con{+d, +s}:
      Empty.absurd({T.paced(t, L.clocks(Sw.at(z, B.Cell, Nil{})), L.clocks(Sw.at(z, B.Cell, d <> s))) == T.paced(t, Nil{}, L.clocks(d <> s)) : Nat}, M.clash(g))
    case +z Nil{} Con{+c, +r} +ds:
      Empty.absurd({T.paced(t, L.clocks(Sw.at(z, B.Cell, c <> r)), L.clocks(Sw.at(z, B.Cell, ds))) == T.paced(t, L.clocks(c <> r), L.clocks(ds)) : Nat}, M.clash(h))
    case +z Con{+k, +q} Nil{} +ds:
      Empty.absurd({T.paced(t, L.clocks(Sw.at(z, B.Cell, Nil{})), L.clocks(Sw.at(z, B.Cell, ds))) == T.paced(t, Nil{}, L.clocks(ds)) : Nat}, M.clash(h))
    case +z Con{+k, +q} Con{+c, +r} Nil{}:
      Empty.absurd({T.paced(t, L.clocks(Sw.at(z, B.Cell, c <> r)), L.clocks(Sw.at(z, B.Cell, Nil{}))) == T.paced(t, L.clocks(c <> r), Nil{}) : Nat}, M.clash(g))
    case 1n++z Con{+k, +q} Con{+c, +r} Con{+d, +s}:
      con_same(k, t, c, d, Sw.at(z, B.Cell, r), Sw.at(z, B.Cell, s), r, s, kind_eq(k, c, M.left(Ki.same(k, Ki.smelt(c)), Ki.fitsL_Cell(q, r), h)), kind_eq(k, d, M.left(Ki.same(k, Ki.smelt(d)), Ki.fitsL_Cell(q, s), g)),
        paced_at(z, q, r, s, t, M.right(Ki.same(k, Ki.smelt(c)), Ki.fitsL_Cell(q, r), h), M.right(Ki.same(k, Ki.smelt(d)), Ki.fitsL_Cell(q, s), g)))
    case 0n Con{+k, +q} Con{+c, +r} Con{+d, +s}:
      paced_two(k, q, c, r, d, s, t, h, g)

def smelt_e(+z: Nat, c: B.Cell) -> {Ki.smelt(c) == Ki.smelt(St.e_Cell(z, c)) : Bool}:
  match c:
    case B.Belt{a0, a1, a2}:
      {==}
    case B.Smelt{a0, a1, a2, a3, a4}:
      {==}
    case B.Held{a0, a1, a2, a3, a4, a5, a6}:
      {==}
    case B.Lanes{a0, a1, a2, a3, a4}:
      {==}
    case B.Stock{a0, a1, a2, a3, a4, a5, a6, a7}:
      {==}
    case B.Flips{a0, a1, a2, a3}:
      {==}
    case B.Lift{a0, a1, a2}:
      {==}
    case B.Tray{a0, a1, a2, a3, a4, a5}:
      {==}
    case B.Still{}:
      {==}

def each_kinds(+z: Nat, ks: +List<Bool>, cs: +List<B.Cell>, h: M.Yes(Ki.fitsL_Cell(ks, cs))) -> M.Yes(Ki.fitsL_Cell(ks, St.each_Cell(z, cs))):
  match ks cs:
    case Nil{} Nil{}:
      h
    case Nil{} Con{+c, +r}:
      Empty.absurd(M.Yes(Ki.fitsL_Cell(Nil{}, St.each_Cell(z, c <> r))), M.clash(h))
    case Con{k, r} Nil{}:
      h
    case Con{+k, +q} Con{+c, +r}:
      +g = {h : M.Yes(Ki.same(k, Ki.smelt(c)) && Ki.fitsL_Cell(q, r))}
      M.joined(Ki.same(k, Ki.smelt(St.e_Cell(z, c))), Ki.fitsL_Cell(q, St.each_Cell(z, r)),
        (%smelt_e(z, c) : M.Yes(Ki.same(k, _)); M.left(Ki.same(k, Ki.smelt(c)), Ki.fitsL_Cell(q, r), g)), each_kinds(z, q, r, M.right(Ki.same(k, Ki.smelt(c)), Ki.fitsL_Cell(q, r), g)))

def paced_e(+z: Nat, +ks: +List<Bool>, +cs: +List<B.Cell>, +ds: +List<B.Cell>, +t: M.Timing, +h: M.Yes(Ki.fitsL_Cell(ks, cs)), +g: M.Yes(Ki.fitsL_Cell(ks, ds))) ->
    {T.paced(t, L.clocks(St.eL_Cell(z, cs)), L.clocks(St.eL_Cell(z, ds))) == T.paced(t, L.clocks(cs), L.clocks(ds)) : Nat}:
  %clocks_each(z, cs) : {T.paced(t, L.clocks(St.eL_Cell(z, cs)), L.clocks(St.eL_Cell(z, ds))) == T.paced(t, _, L.clocks(ds)) : Nat}
  %clocks_each(z, ds) : {T.paced(t, L.clocks(St.eL_Cell(z, cs)), L.clocks(St.eL_Cell(z, ds))) == T.paced(t, L.clocks(St.each_Cell(z, cs)), _) : Nat}
  paced_at(z, ks, St.each_Cell(z, cs), St.each_Cell(z, ds), t, each_kinds(z, ks, cs, h), each_kinds(z, ks, ds, g))

# ---- One tick's outputs ----

def report_e(+z: Nat, r: B.After) -> {B.report_of(St.e_After(z, r)) == B.report_of(r) : M.Report}:
  match r:
    case B.After{s, report}:
      {==}

def report_same(+z: Nat, x: B.Live, +h: M.Yes(St.fits_Live(z, x))) -> {B.report(St.e_Live(z, x)) == B.report(x) : M.Report}:
  match x:
    case B.Live{+m, +s}:
      %Equal.sym(B.After, B.tick(St.e_Plant(z, m), St.e_State(z, s)), St.e_After(z, B.tick(m, s)), St.same_tick(z, m, s, M.left(St.fits_Plant(z, m), St.fits_State(z, s), h), M.right(St.fits_Plant(z, m), St.fits_State(z, s), h))) :
        {B.report_of(_) == B.report_of(B.tick(m, s)) : M.Report}
      report_e(z, B.tick(m, s))

def silicon_same(+z: Nat, +x: B.Live, +h: M.Yes(St.fits_Live(z, x))) -> {B.silicon(St.e_Live(z, x)) == B.silicon(x) : Nat}:
  Equal.cong(M.Report, Nat, r => M.silicon_in(r), B.report(St.e_Live(z, x)), B.report(x), report_same(z, x, h))

def coal_same(+z: Nat, +x: B.Live, +h: M.Yes(St.fits_Live(z, x))) -> {B.coal(St.e_Live(z, x)) == B.coal(x) : Nat}:
  Equal.cong(M.Report, Nat, r => M.coal_in(r), B.report(St.e_Live(z, x)), B.report(x), report_same(z, x, h))

def sand_same(+z: Nat, +x: B.Live, +h: M.Yes(St.fits_Live(z, x))) -> {B.sand(St.e_Live(z, x)) == B.sand(x) : Nat}:
  Equal.cong(M.Report, Nat, r => M.sand_in(r), B.report(St.e_Live(z, x)), B.report(x), report_same(z, x, h))

def between_e(+z: Nat, +ks: +List<Bool>, +m: B.Plant, s: B.State, r: B.After, +h: M.Yes(Ki.fits_State(ks, s)), +g: M.Yes(Ki.fits_After(ks, r))) ->
    {T.between(M.Float{}, L.dial(St.e_Live(z, B.Live{m, s})), L.dial(St.e_Live(z, B.after(m, r)))) == T.between(M.Float{}, L.dial(B.Live{m, s}), L.dial(B.after(m, r))) : Nat}:
  match s r:
    case B.State{+cs, o1, l1, c1, w1, f1} B.After{B.State{+ds, o2, l2, c2, w2, +f2}, report}:
      Equal.cong(Nat, Nat, n => M.deliver(f2, n), T.paced(M.Float{}, L.clocks(St.eL_Cell(z, cs)), L.clocks(St.eL_Cell(z, ds))), T.paced(M.Float{}, L.clocks(cs), L.clocks(ds)), paced_e(z, ks, cs, ds, M.Float{}, h, g))

def cells_in(s: B.State) -> +List<B.Cell>:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      cells

def kinds_in(s: B.State) -> M.Yes(Ki.fits_State(Ki.kinds(cells_in(s)), s)):
  match s:
    case B.State{+cells, order, levels, clock, warm, fault}:
      Ki.kinds_self(cells)

def labour(x: B.Live) -> Nat:
  T.work_on(~B.Live, ~B.step, ~L.dial, x)

def work_same(+z: Nat, x: B.Live, +h: M.Yes(St.fits_Live(z, x))) -> {T.work_on(~B.Live, ~B.step, ~L.dial, St.e_Live(z, x)) == T.work_on(~B.Live, ~B.step, ~L.dial, x) : Nat}:
  match x:
    case B.Live{+m, +s}:
      +ks = Ki.kinds(cells_in(s))
      %Equal.sym(B.Live, B.step(St.e_Live(z, B.Live{m, s})), St.e_Live(z, B.step(B.Live{m, s})), St.same_step(z, B.Live{m, s}, h)) :
        {T.between(M.Float{}, L.dial(St.e_Live(z, B.Live{m, s})), L.dial(_)) == T.between(M.Float{}, L.dial(B.Live{m, s}), L.dial(B.after(m, B.tick(m, s)))) : Nat}
      between_e(z, ks, m, s, B.tick(m, s), kinds_in(s), Ki.keep_tick(ks, m, s, kinds_in(s)))

# ---- For ever ----

def made_same(~out: B.Live -> Nat, ~same: @+z:Nat -> @+x:B.Live -> @+h:M.Yes(St.fits_Live(z, x)) -> {out(St.e_Live(z, x)) == out(x) : Nat}, t: Nat, +z: Nat, +x: B.Live, +h: M.Yes(St.fits_Live(z, x))) ->
    {C.made(~B.Live, ~B.step, ~out, t, St.e_Live(z, x)) == C.made(~B.Live, ~B.step, ~out, t, x) : Nat}:
  match t:
    case 0n:
      {==}
    case 1n++p:
      %Equal.sym(B.Live, B.step(St.e_Live(z, x)), St.e_Live(z, B.step(x)), St.same_step(z, x, h)) :
        {Nat.add(out(St.e_Live(z, x)), C.made(~B.Live, ~B.step, ~out, p, _)) == Nat.add(out(x), C.made(~B.Live, ~B.step, ~out, p, B.step(x))) : Nat}
      %Equal.sym(Nat, out(St.e_Live(z, x)), out(x), same(z, x, h)) : {Nat.add(_, C.made(~B.Live, ~B.step, ~out, p, St.e_Live(z, B.step(x)))) == Nat.add(out(x), C.made(~B.Live, ~B.step, ~out, p, B.step(x))) : Nat}
      Equal.cong(Nat, Nat, n => Nat.add(out(x), n), C.made(~B.Live, ~B.step, ~out, p, St.e_Live(z, B.step(x))), C.made(~B.Live, ~B.step, ~out, p, B.step(x)), made_same(~out, ~same, p, z, B.step(x), St.keep_step(z, x, h)))

def fleet_same(~out: B.Live -> Nat, ~same: @+z:Nat -> @+x:B.Live -> @+h:M.Yes(St.fits_Live(z, x)) -> {out(St.e_Live(z, x)) == out(x) : Nat}, +t: Nat, +n: Nat, +z: Nat, +x: B.Live, +h: M.Yes(St.fits_Live(z, x))) ->
    {Service.fleet_made(~B.Live, ~B.step, ~out, t, Service.copies(B.Live, n, St.e_Live(z, x))) == Service.fleet_made(~B.Live, ~B.step, ~out, t, Service.copies(B.Live, n, x)) : Nat}:
  %Equal.sym(Nat, Service.fleet_made(~B.Live, ~B.step, ~out, t, Service.copies(B.Live, n, St.e_Live(z, x))), Nat.mul(n, C.made(~B.Live, ~B.step, ~out, t, St.e_Live(z, x))), Service.copies_made(~B.Live, ~B.step, ~out, t, n, St.e_Live(z, x))) :
    {_ == Service.fleet_made(~B.Live, ~B.step, ~out, t, Service.copies(B.Live, n, x)) : Nat}
  %Equal.sym(Nat, Service.fleet_made(~B.Live, ~B.step, ~out, t, Service.copies(B.Live, n, x)), Nat.mul(n, C.made(~B.Live, ~B.step, ~out, t, x)), Service.copies_made(~B.Live, ~B.step, ~out, t, n, x)) :
    {Nat.mul(n, C.made(~B.Live, ~B.step, ~out, t, St.e_Live(z, x))) == _ : Nat}
  Equal.cong(Nat, Nat, k => Nat.mul(n, k), C.made(~B.Live, ~B.step, ~out, t, St.e_Live(z, x)), C.made(~B.Live, ~B.step, ~out, t, x), made_same(~out, ~same, t, z, x, h))

def delivers_same(~out: B.Live -> Nat, ~same: @+z:Nat -> @+x:B.Live -> @+h:M.Yes(St.fits_Live(z, x)) -> {out(St.e_Live(z, x)) == out(x) : Nat}, +r: Rate.Rate, +n: Nat, +z: Nat, +x: B.Live, +h: M.Yes(St.fits_Live(z, x)),
  w: Service.delivers(~B.Live, ~B.step, ~out, r, x, n)) -> Service.delivers(~B.Live, ~B.step, ~out, r, St.e_Live(z, x), n):
  (+c, all) = w
  (c, +t => (%Equal.sym(Nat, Service.fleet_made(~B.Live, ~B.step, ~out, t, Service.copies(B.Live, n, St.e_Live(z, x))), Service.fleet_made(~B.Live, ~B.step, ~out, t, Service.copies(B.Live, n, x)), fleet_same(~out, ~same, t, n, z, x, h)) :
    I.covers(Nat.mul(Rate.num(r), t), Nat.add(Nat.mul(Rate.den(r), _), c)); all(t)))

def draws_same(~out: B.Live -> Nat, ~same: @+z:Nat -> @+x:B.Live -> @+h:M.Yes(St.fits_Live(z, x)) -> {out(St.e_Live(z, x)) == out(x) : Nat}, +r: Rate.Rate, +n: Nat, +z: Nat, +x: B.Live, +h: M.Yes(St.fits_Live(z, x)),
  w: Service.draws(~B.Live, ~B.step, ~out, r, x, n)) -> Service.draws(~B.Live, ~B.step, ~out, r, St.e_Live(z, x), n):
  (+c, all) = w
  (c, +t => (%Equal.sym(Nat, Service.fleet_made(~B.Live, ~B.step, ~out, t, Service.copies(B.Live, n, St.e_Live(z, x))), Service.fleet_made(~B.Live, ~B.step, ~out, t, Service.copies(B.Live, n, x)), fleet_same(~out, ~same, t, n, z, x, h)) :
    I.covers(Nat.mul(Rate.den(r), _), Nat.add(Nat.mul(Rate.num(r), t), c)); all(t)))

def serves_same(+z: Nat, +x: B.Live, q: Rate.Request, +n: Nat, +h: M.Yes(St.fits_Live(z, x)), w: L.serves(x, q, n)) -> L.serves(St.e_Live(z, x), q, n):
  match q:
    case Rate.Request{+wanted, +coal, +sand}:
      (a, r) = w
      (b, c) = r
      (delivers_same(~B.silicon, ~silicon_same, Rate.per_tick(wanted), n, z, x, h, a),
        (draws_same(~B.coal, ~coal_same, Rate.per_tick(coal), n, z, x, h, b), draws_same(~B.sand, ~sand_same, Rate.per_tick(sand), n, z, x, h, c)))

def busy_same(+z: Nat, +x: B.Live, +q: Rate.Request, +n: Nat, +h: M.Yes(St.fits_Live(z, x)), w: L.busy(x, q, n)) -> L.busy(St.e_Live(z, x), q, n):
  delivers_same(~(x => T.work_on(~B.Live, ~B.step, ~L.dial, x)), ~(+z => +x => +h => work_same(z, x, h)), Rate.per_tick(T.labour(T.wanted_of(q))), n, z, x, h, w)

def silicon_ever(+z: Nat, +x: B.Live, +q: Rate.Request, +n: Nat, +h: M.Yes(St.fits_Live(z, x)), w: L.delivers(x, q, n)) -> L.delivers(St.e_Live(z, x), q, n):
  delivers_same(~B.silicon, ~silicon_same, Rate.per_tick(T.wanted_of(q)), n, z, x, h, w)
