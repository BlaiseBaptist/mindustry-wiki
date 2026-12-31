import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./PulvManyBelt.bend as Mb
import ./PulvManyCook.bend as Co
import ./PulvManyRoll.bend as Ro
import ./PyraLine.bend as Li
import ./PyraTable.bend as Ta
import ./Timing.bend as T

# How long the first item of a belt takes to its end, for the belt that brings the scrap.
# Written by explore/pulver/proof/pre.py from triFront.src, after PulvManyRoll and
# PulvManyBelt of claude/bend2-pulver2.
#
# e: visits until the first item is offered to the block in front, at most: 13 for the
# whole belt, and also 13 while the belt is empty.

# An item at p is at the end by the e-th visit from now.
def reach(e: Nat, +p: U32, +sp: U32) -> Bool:
  match e:
    case 0n:
      False{}
    case 1n+i:
      U32.is_le(M.one(), M.lead(p, sp, M.one())) || reach(i, M.lead(p, sp, M.one()), sp)

def first(b: Li.Pos, +e: Nat, +sp: U32) -> Bool:
  match b:
    case Li.P0{}:
      Nat.is_eq(e, 13n)
    case Li.P1{p}:
      reach(e, p, sp)
    case Li.P2{p, q}:
      reach(e, p, sp)
    case Li.P3{p, q, r}:
      reach(e, p, sp)

# ---- What is checked of each state in the list ----

def leads(r: Ta.Row, +sp: U32) -> Bool:
  match r:
    case Ta.Row{+b, low, n, x, y, z}:
      first(b, 13n, sp) && Ta.imp(Li.at_end(b, sp) && Li.some(b), first(Ro.slid_pos(Li.stay(b, sp)), 1n, sp))

def all_lead(xs: +List<Ta.Row>, +sp: U32) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{r, t}:
      leads(r, sp) && all_lead(t, sp)

def page_leads(p: Ta.Page, +sp: U32) -> Bool:
  match p:
    case Ta.Page{rows}:
      all_lead(rows, sp)

def book_leads(ps: +List<Ta.Page>, +sp: U32) -> Bool:
  match ps:
    case Nil{}:
      True{}
    case Con{p, t}:
      page_leads(p, sp) && book_leads(t, sp)

def in_leads(r: Maybe<&2, Ta.Row>, +sp: U32) -> Bool:
  match r:
    case None{}:
      True{}
    case Some{x}:
      leads(x, sp)

def get_lead(xs: +List<Ta.Row>, i: Nat, +sp: U32, +ok: M.Yes(all_lead(xs, sp))) -> M.Yes(in_leads(List.get(&2, Ta.Row, xs, i), sp)):
  match xs i:
    case Nil{} i:
      {==}
    case Con{+r, +t} 0n:
      M.left(leads(r, sp), all_lead(t, sp), ok)
    case Con{+r, +t} 1n+j:
      get_lead(t, j, sp, M.right(leads(r, sp), all_lead(t, sp), ok))

def page_lead(p: Ta.Page, +j: Nat, +sp: U32, +ok: M.Yes(page_leads(p, sp))) -> M.Yes(in_leads(Ta.row_on(Some{p}, j), sp)):
  match p:
    case Ta.Page{+rows}:
      get_lead(rows, j, sp, ok)

def book_lead(ps: +List<Ta.Page>, u: Nat, +v: Nat, +sp: U32, +ok: M.Yes(book_leads(ps, sp))) -> M.Yes(in_leads(Ta.row_on(List.get(&2, Ta.Page, ps, u), v), sp)):
  match ps u:
    case Nil{} u:
      {==}
    case Con{+p, +t} 0n:
      page_lead(p, v, sp, M.left(page_leads(p, sp), book_leads(t, sp), ok))
    case Con{+p, +t} 1n+w:
      book_lead(t, w, v, sp, M.right(page_leads(p, sp), book_leads(t, sp), ok))

def look_lead(i: Ta.Ix, +rs: +List<Ta.Page>, +sp: U32, +ok: M.Yes(book_leads(rs, sp))) -> M.Yes(in_leads(Ta.look(rs, i), sp)):
  match i:
    case Ta.Ix{+u, +v}:
      book_lead(rs, u, v, sp, ok)

def row_lead(r: Maybe<&2, Ta.Row>, +b: Li.Pos, +low: U32, +sp: U32, +f: M.Yes(in_leads(r, sp)), +h: M.Yes(Ta.is_row(r, b, low))) -> M.Yes(first(b, 13n, sp) && Ta.imp(Li.at_end(b, sp) && Li.some(b), first(Ro.slid_pos(Li.stay(b, sp)), 1n, sp))):
  match r:
    case None{}:
      Empty.absurd(M.Yes(first(b, 13n, sp) && Ta.imp(Li.at_end(b, sp) && Li.some(b), first(Ro.slid_pos(Li.stay(b, sp)), 1n, sp))), M.clash(h))
    case Some{Ta.Row{+pos, +l, +n, +x, +y, +z}}:
      %Ta.same_eq(pos, b, M.right(U32.is_eq(l, low), Ta.same(pos, b), h)) : M.Yes(first(_, 13n, sp) && Ta.imp(Li.at_end(_, sp) && Li.some(_), first(Ro.slid_pos(Li.stay(_, sp)), 1n, sp)))
      f

def k_lead(+rs: +List<Ta.Page>, +sp: U32, +ok: M.Yes(book_leads(rs, sp)), +b: Li.Pos, +low: U32, +w: Nat, k: Ta.K(rs, b, low, w)) -> M.Yes(first(b, 13n, sp) && Ta.imp(Li.at_end(b, sp) && Li.some(b), first(Ro.slid_pos(Li.stay(b, sp)), 1n, sp))):
  (+i, p) = k
  (+a, e) = p
  row_lead(Ta.look(rs, i), b, low, sp, look_lead(i, rs, sp, ok), a)

def anew(+rs: +List<Ta.Page>, +sp: U32, +ok: M.Yes(book_leads(rs, sp)), +b: Li.Pos, +low: U32, +w: Nat, k: Ta.K(rs, b, low, w)) -> M.Yes(first(b, 13n, sp)):
  M.left(first(b, 13n, sp), Ta.imp(Li.at_end(b, sp) && Li.some(b), first(Ro.slid_pos(Li.stay(b, sp)), 1n, sp)), k_lead(rs, sp, ok, b, low, w, k))

def waits_there(+rs: +List<Ta.Page>, +sp: U32, +ok: M.Yes(book_leads(rs, sp)), +b: Li.Pos, +low: U32, +w: Nat, +at: M.Yes(Li.at_end(b, sp)), +some: M.Yes(Li.some(b)), k: Ta.K(rs, b, low, w)) -> M.Yes(first(Ro.slid_pos(Li.stay(b, sp)), 1n, sp)):
  Ta.use(Li.at_end(b, sp) && Li.some(b), first(Ro.slid_pos(Li.stay(b, sp)), 1n, sp), M.right(first(b, 13n, sp), Ta.imp(Li.at_end(b, sp) && Li.some(b), first(Ro.slid_pos(Li.stay(b, sp)), 1n, sp)), k_lead(rs, sp, ok, b, low, w, k)), Ta.both(Li.at_end(b, sp), Li.some(b), at, some))

# ---- A visit ----

# The entry of an empty belt is free.
def Idle(b: Li.Pos, +low: U32) -> Data:
  match b:
    case Li.P0{}:
      {low == M.one() : U32}
    case o:
      Unit

def idle_pass(b: Li.Pos, +sp: U32, +some: M.Yes(Li.some(b))) -> Idle(Ro.slid_pos(Li.pass(b, sp)), Ro.slid_low(Li.pass(b, sp))):
  match b:
    case Li.P0{}:
      Empty.absurd(Idle(Ro.slid_pos(Li.pass(Li.P0{}, sp)), Ro.slid_low(Li.pass(Li.P0{}, sp))), M.clash(some))
    case Li.P1{p}:
      {==}
    case Li.P2{p, q}:
      Unit{}
    case Li.P3{p, q, r}:
      Unit{}

def idle_stay(b: Li.Pos, +sp: U32, +some: M.Yes(Li.some(b))) -> Idle(Ro.slid_pos(Li.stay(b, sp)), Ro.slid_low(Li.stay(b, sp))):
  match b:
    case Li.P0{}:
      Empty.absurd(Idle(Ro.slid_pos(Li.stay(Li.P0{}, sp)), Ro.slid_low(Li.stay(Li.P0{}, sp))), M.clash(some))
    case Li.P1{p}:
      Unit{}
    case Li.P2{p, q}:
      Unit{}
    case Li.P3{p, q, r}:
      Unit{}

def idle_push(b: Li.Pos, +low: U32) -> Idle(Li.push(b), low):
  match b:
    case Li.P0{}:
      Unit{}
    case Li.P1{p}:
      Unit{}
    case Li.P2{p, q}:
      Unit{}
    case Li.P3{p, q, r}:
      Unit{}

# What is known of the belt.
def Known(+rs: +List<Ta.Page>, +sp: U32, +b: Li.Pos, +low: U32, +nap: Nat, +e: Nat) -> Data:
  M.Both(Ro.Riding(rs, b, low, nap, 15n), M.Both(M.Yes(first(b, e, sp)), Idle(b, low)))

def Slides(b: Li.Pos, +e: Nat, +e2: Nat) -> Data:
  match b:
    case Li.P0{}:
      {e2 == e : Nat}
    case o:
      M.Both({e == 1n+e2 : Nat}, T.Le(1n, e2))

# The first item left, or it was refused, or it came closer.
def Goes(gone: Bool, stuck: Bool, +b: Li.Pos, +e: Nat, +e2: Nat) -> Data:
  match gone stuck:
    case True{} stuck:
      {e2 == 13n : Nat}
    case False{} True{}:
      {e2 == 1n : Nat}
    case False{} False{}:
      Slides(b, e, e2)

# Only an empty belt gets closer to sleep, and nothing leaves it or is refused there.
def Rests(b: Li.Pos, +gone: Bool, +stuck: Bool, +nap: Nat) -> Data:
  match b:
    case Li.P0{}:
      M.Both(M.No(gone), M.No(stuck))
    case o:
      {nap == 0n : Nat}

def rests(b: Li.Pos, +gone: Bool, +stuck: Bool, +some: M.Yes(Li.some(b))) -> Rests(b, gone, stuck, 0n):
  match b:
    case Li.P0{}:
      Empty.absurd(Rests(Li.P0{}, gone, stuck, 0n), M.clash(some))
    case Li.P1{p}:
      {==}
    case Li.P2{p, q}:
      {==}
    case Li.P3{p, q, r}:
      {==}

def Rolled(+parts: +List<G.Part>, +tk: B.Tick, +ln: B.Lane, +w: G.Work, +v: G.Work, +go: Bool, +rs: +List<Ta.Page>, +sp: U32, +i: Nat, +b: Li.Pos, +e: Nat, +r: G.Moved) -> Type:
  &b2:Li.Pos -> &low2:U32 -> &nap2:Nat -> &gone:Bool -> &stuck:Bool -> &e2:Nat -> {r == G.Moved{Ro.belt(i, b2, low2, nap2), Co.after(gone, w, v)} : G.Moved} &
    M.Both(Co.may(gone, go), M.Both(Co.may(stuck, Bool.not(go)), M.Both({Nat.add(Li.count(b2), M.ones(gone)) == Li.count(b) : Nat}, M.Both(M.Both(Rests(b, gone, stuck, nap2), Goes(gone, stuck, b, e, e2)), Known(rs, sp, b2, low2, nap2, e2)))))


def least(+rs: +List<Ta.Page>, s: Li.Slid, +w: Nat, +h: T.Le(w, 15n), k: Ta.Slid_k(s, rs, w)) -> Ta.K(rs, Ro.slid_pos(s), Ro.slid_low(s), 15n):
  match s:
    case Li.Slid{+b, +low, gone}:
      Ta.k_more(rs, b, low, w, 15n, k, h)

def stays(+parts: +List<G.Part>, +tk: B.Tick, +ln: B.Lane, +w: G.Work, +v: G.Work, +go: Bool, +rs: +List<Ta.Page>, +sp: U32, +i: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +e: Nat, +stuck: Bool, +e2: Nat, +some: M.Yes(Li.some(b)), +can: Co.may(stuck, Bool.not(go)),
  +why: M.Yes(Bool.not(Li.at_end(b, sp)) || Bool.not(Li.is_given(Li.offer(i, parts, tk, ln, w)))), +goes: Goes(False{}, stuck, b, e, e2), +k2: Ta.K(rs, Ro.slid_pos(Li.stay(b, sp)), Ro.slid_low(Li.stay(b, sp)), 15n), +f2: M.Yes(first(Ro.slid_pos(Li.stay(b, sp)), e2, sp))) -> Rolled(parts, tk, ln, w, v, go, rs, sp, i, b, e,  G.roll(Li.load(i, b), nap, sp, M.one(), parts, tk, ln, w)):
  +s = {Li.stay(b, sp) : Li.Slid}
  %Equal.sym(G.Moved, G.roll(Li.load(i, b), nap, sp, M.one(), parts, tk, ln, w), G.Moved{Li.cell_of(i, s), w}, Li.roll_stay(b, i, nap, sp, parts, tk, ln, w, some, why)) : Rolled(parts, tk, ln, w, v, go, rs, sp, i, b, e,  _)
  (Ro.slid_pos(s), (Ro.slid_low(s), (0n, (False{}, (stuck, (e2, (Equal.cong(G.Cell, G.Moved, y => G.Moved{y, w}, Li.cell_of(i, s), Ro.belt(i, Ro.slid_pos(s), Ro.slid_low(s), 0n), Ro.slid_is(i, s)),
    (Unit{}, (can, (Ro.stay_count(b, sp), ((rests(b, False{}, stuck, some), goes), ((Ro.no_nap(Ro.slid_pos(s)), (Unit{}, k2)), (f2, idle_stay(b, sp, some))))))))))))))

def ends(go: Bool, +parts: +List<G.Part>, +tk: B.Tick, +ln: B.Lane, +w: G.Work, +v: G.Work, +rs: +List<Ta.Page>, +sp: U32, +i: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +e: Nat, +at: M.Yes(Li.at_end(b, sp)), +some: M.Yes(Li.some(b)), +road: Mb.Road(rs, sp, 15n, 5n), +ok: M.Yes(book_leads(rs, sp)), +k: Ta.K(rs, b, low, 15n), +f: M.Yes(first(b, e, sp)), +ask: Ro.Asks(go, v, Li.offer(i, parts, tk, ln, w))) -> Rolled(parts, tk, ln, w, v, go, rs, sp, i, b, e,  G.roll(Li.load(i, b), nap, sp, M.one(), parts, tk, ln, w)):
  match go:
    case True{}:
      (+fine, up) = road
      +s = {Li.pass(b, sp) : Li.Slid}
      +k2 = {least(rs, s, 14n, {==}, Ta.k_pass(rs, sp, 15n, True{}, fine, b, low, 15n, k, at)) : Ta.K(rs, Ro.slid_pos(s), Ro.slid_low(s), 15n)}
      %Equal.sym(G.Moved, G.roll(Li.load(i, b), nap, sp, M.one(), parts, tk, ln, w), G.Moved{Li.cell_of(i, s), v}, Li.roll_pass(b, i, nap, sp, parts, tk, ln, w, v, some, Ta.k_two(rs, sp, 15n, True{}, fine, b, low, 15n, k), at, ask)) : Rolled(parts, tk, ln, w, v, True{}, rs, sp, i, b, e, _)
      (Ro.slid_pos(s), (Ro.slid_low(s), (0n, (True{}, (False{}, (13n, (Equal.cong(G.Cell, G.Moved, y => G.Moved{y, v}, Li.cell_of(i, s), Ro.belt(i, Ro.slid_pos(s), Ro.slid_low(s), 0n), Ro.slid_is(i, s)),
        ({==}, (Unit{}, (Ro.pass_count(b, sp, some), ((rests(b, True{}, False{}, some), {==}), ((Ro.no_nap(Ro.slid_pos(s)), (Unit{}, k2)), (anew(rs, sp, ok, Ro.slid_pos(s), Ro.slid_low(s), 15n, k2), idle_pass(b, sp, some))))))))))))))
    case False{}:
      (+fine, up) = road
      stays(parts, tk, ln, w, v, False{}, rs, sp, i, b, low, nap, e, True{}, 1n, some, {==}, Ro.or_yes(Li.at_end(b, sp), Bool.not(Li.is_given(Li.offer(i, parts, tk, ln, w))), Ro.refused(Li.offer(i, parts, tk, ln, w), ask)), {==},
        least(rs, Li.stay(b, sp), 15n, {==}, Ta.k_held(rs, sp, 15n, True{}, fine, b, low, 15n, k, {==})), waits_there(rs, sp, ok, b, low, 15n, at, some, k))

# Not there yet: one visit less.
def closer.at(i: Nat, +c: Bool, +x: U32, +sp: U32, +no: {c == False{} : Bool}, +h: M.Yes(c || reach(i, x, sp))) -> M.Both(T.Le(1n, i), M.Yes(reach(i, x, sp))):
  match i:
    case 0n:
      Empty.absurd(M.Both(T.Le(1n, 0n), M.Yes(False{})), M.clash((%no : M.Yes(_ || False{}); h)))
    case 1n++j:
      (A.zero_le(j), (%no : M.Yes(_ || reach(1n+j, x, sp)); h))

def Closer(+e: Nat, +b: Li.Pos, +sp: U32) -> Type:
  &e2:Nat -> M.Both(Slides(b, e, e2), M.Yes(first(Ro.slid_pos(Li.stay(b, sp)), e2, sp)))

def nearer1(+i: Nat, +p: U32, +sp: U32, h: M.Both(T.Le(1n, i), M.Yes(reach(i, M.lead(p, sp, M.one()), sp)))) -> Closer(1n+i, Li.P1{p}, sp):
  (a, c) = h
  (i, (({==}, a), c))

def nearer2(+i: Nat, +p: U32, +q: U32, +sp: U32, h: M.Both(T.Le(1n, i), M.Yes(reach(i, M.lead(p, sp, M.one()), sp)))) -> Closer(1n+i, Li.P2{p, q}, sp):
  (a, c) = h
  (i, (({==}, a), c))

def nearer3(+i: Nat, +p: U32, +q: U32, +r: U32, +sp: U32, h: M.Both(T.Le(1n, i), M.Yes(reach(i, M.lead(p, sp, M.one()), sp)))) -> Closer(1n+i, Li.P3{p, q, r}, sp):
  (a, c) = h
  (i, (({==}, a), c))

def closer(e: Nat, b: Li.Pos, +sp: U32, +some: M.Yes(Li.some(b)), +no: M.No(Li.at_end(b, sp)), +f: M.Yes(first(b, e, sp))) -> Closer(e, b, sp):
  match e b:
    case +e Li.P0{}:
      Empty.absurd(Closer(e, Li.P0{}, sp), M.clash(some))
    case 0n Li.P1{+p}:
      Empty.absurd(Closer(0n, Li.P1{p}, sp), M.clash(f))
    case 0n Li.P2{+p, +q}:
      Empty.absurd(Closer(0n, Li.P2{p, q}, sp), M.clash(f))
    case 0n Li.P3{+p, +q, +r}:
      Empty.absurd(Closer(0n, Li.P3{p, q, r}, sp), M.clash(f))
    case 1n++i Li.P1{+p}:
      nearer1(i, p, sp, closer.at(i, U32.is_le(M.one(), M.lead(p, sp, M.one())), M.lead(p, sp, M.one()), sp, no, f))
    case 1n++i Li.P2{+p, +q}:
      nearer2(i, p, q, sp, closer.at(i, U32.is_le(M.one(), M.lead(p, sp, M.one())), M.lead(p, sp, M.one()), sp, no, f))
    case 1n++i Li.P3{+p, +q, +r}:
      nearer3(i, p, q, r, sp, closer.at(i, U32.is_le(M.one(), M.lead(p, sp, M.one())), M.lead(p, sp, M.one()), sp, no, f))

def moves(+parts: +List<G.Part>, +tk: B.Tick, +ln: B.Lane, +w: G.Work, +v: G.Work, +go: Bool, +rs: +List<Ta.Page>, +sp: U32, +i: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +e: Nat, +at: M.No(Li.at_end(b, sp)), +some: M.Yes(Li.some(b)), +road: Mb.Road(rs, sp, 15n, 5n), +ok: M.Yes(book_leads(rs, sp)), +k: Ta.K(rs, b, low, 15n), +f: M.Yes(first(b, e, sp)), cl: Closer(e, b, sp)) -> Rolled(parts, tk, ln, w, v, go, rs, sp, i, b, e,  G.roll(Li.load(i, b), nap, sp, M.one(), parts, tk, ln, w)):
  (+e2, c) = cl
  (+sl, +f2) = c
  stays(parts, tk, ln, w, v, go, rs, sp, i, b, low, nap, e, False{}, e2, some, Unit{}, Ro.not_or(Li.at_end(b, sp), Bool.not(Li.is_given(Li.offer(i, parts, tk, ln, w))), at), sl,
    least(rs, Li.stay(b, sp), 14n, {==}, Ta.k_on(rs, sp, 15n, True{}, T.first(M.Yes(Ta.pages_fine(rs, rs, sp, 15n, True{})), M.Yes(Mb.all_rise(rs, rs, 5n)), road), b, low, 15n, k, at)), f2)

def rolls(end: Bool, +parts: +List<G.Part>, +tk: B.Tick, +ln: B.Lane, +w: G.Work, +v: G.Work, +go: Bool, +rs: +List<Ta.Page>, +sp: U32, +i: Nat, +b: Li.Pos, +low: U32, +nap: Nat, +e: Nat, +at: {Li.at_end(b, sp) == end : Bool}, +some: M.Yes(Li.some(b)), +road: Mb.Road(rs, sp, 15n, 5n), +ok: M.Yes(book_leads(rs, sp)), +k: Ta.K(rs, b, low, 15n), +f: M.Yes(first(b, e, sp)), +ask: Ro.Asks(go, v, Li.offer(i, parts, tk, ln, w))) -> Rolled(parts, tk, ln, w, v, go, rs, sp, i, b, e,  G.roll(Li.load(i, b), nap, sp, M.one(), parts, tk, ln, w)):
  match end:
    case True{}:
      ends(go, parts, tk, ln, w, v, rs, sp, i, b, low, nap, e, at, some, road, ok, k, f, ask)
    case False{}:
      moves(parts, tk, ln, w, v, go, rs, sp, i, b, low, nap, e, at, some, road, ok, k, f, closer(e, b, sp, some, at, f))

law front_turn:
  for b: Li.Pos
  for +parts: +List<G.Part>
  for +tk: B.Tick
  for +ln: B.Lane
  for +w: G.Work
  for +v: G.Work
  for +go: Bool
  for +rs: +List<Ta.Page>
  for +sp: U32
  for +i: Nat
  for +low: U32
  for +nap: Nat
  for +e: Nat
  for +road: Mb.Road(rs, sp, 15n, 5n)
  for +ok: M.Yes(book_leads(rs, sp))
  for +clear: Ro.Clear(rs)
  for +k: Known(rs, sp, b, low, nap, e)
  for +ask: Ro.Asks(go, v, Li.offer(i, parts, tk, ln, w))
  Rolled(parts, tk, ln, w, v, go, rs, sp, i, b, e,  G.roll(Li.load(i, b), nap, sp, M.one(), parts, tk, ln, w))

def front_turn(b, parts, tk, ln, w, v, go, rs, sp, i, low, nap, e, road, ok, clear, k, ask):
  match b:
    case Li.P0{}:
      (+at, +z) = clear
      (r, (+f, il)) = k
      (Li.P0{}, (M.one(), (M.doze(Nat.is_lt(nap, 60n), nap), (False{}, (False{}, (e, ({==}, (Unit{}, (Unit{}, ({==}, ((({==}, {==}), {==}), ((Unit{}, (Ro.drowsy_one(Nat.is_lt(nap, 60n), nap), Ro.empty_known(rs, at, z, 15n))), (f, {==})))))))))))))
    case Li.P1{+p}:
      ((n, (n2, +kk)), (+f, il)) = k
      rolls(Li.at_end(Li.P1{p}, sp), parts, tk, ln, w, v, go, rs, sp, i, Li.P1{p}, low, nap, e, {==}, {==}, road, ok, kk, f, ask)
    case Li.P2{+p, +q}:
      ((n, (n2, +kk)), (+f, il)) = k
      rolls(Li.at_end(Li.P2{p, q}, sp), parts, tk, ln, w, v, go, rs, sp, i, Li.P2{p, q}, low, nap, e, {==}, {==}, road, ok, kk, f, ask)
    case Li.P3{+p, +q, +r}:
      ((n, (n2, +kk)), (+f, il)) = k
      rolls(Li.at_end(Li.P3{p, q, r}, sp), parts, tk, ln, w, v, go, rs, sp, i, Li.P3{p, q, r}, low, nap, e, {==}, {==}, road, ok, kk, f, ask)

# ---- A scrap gets on ----

def push_first(b: Li.Pos, +e: Nat, +sp: U32, +low: U32, +yes: M.Yes(Li.takes(b, low)), +new: M.Yes(first(Li.push(b), 13n, sp)), +f: M.Yes(first(b, e, sp))) -> M.Yes(first(Li.push(b), e, sp)):
  match b:
    case Li.P0{}:
      %Equal.sym(Nat, e, 13n, A.eq_of_is_eq(e, 13n, f)) : M.Yes(reach(_, 0, sp))
      new
    case Li.P1{p}:
      f
    case Li.P2{p, q}:
      f
    case Li.P3{p, q, r}:
      f

def known(+rs: +List<Ta.Page>, +b: Li.Pos, +low: U32, +nap: Nat, r: Ro.Riding(rs, b, low, nap, 15n)) -> Ta.K(rs, b, low, 15n):
  (n, (n2, k)) = r
  k

def pushed(+rs: +List<Ta.Page>, +sp: U32, +b: Li.Pos, +low: U32, +nap: Nat, k2: Ta.K(rs, Li.push(b), low, 15n)) -> Ro.Riding(rs, Li.push(b), low, 0n, 15n):
  (Ro.no_nap(Li.push(b)), (Unit{}, k2))

def push_k(+rs: +List<Ta.Page>, +sp: U32, +b: Li.Pos, +low: U32, +nap: Nat, +road: Mb.Road(rs, sp, 15n, 5n), +ok: M.Yes(book_leads(rs, sp)), +yes: M.Yes(Li.takes(b, low)), r: Ro.Riding(rs, b, low, nap, 15n)) -> Ta.K(rs, Li.push(b), low, 15n):
  Ta.k_push(rs, sp, 15n, True{}, T.first(M.Yes(Ta.pages_fine(rs, rs, sp, 15n, True{})), M.Yes(Mb.all_rise(rs, rs, 5n)), road), b, low, 15n, known(rs, b, low, nap, r), Mb.and_true(Li.takes(b, low), yes))

def push_known(+rs: +List<Ta.Page>, +sp: U32, +b: Li.Pos, +low: U32, +nap: Nat, +e: Nat, +road: Mb.Road(rs, sp, 15n, 5n), +ok: M.Yes(book_leads(rs, sp)), +yes: M.Yes(Li.takes(b, low)), k: Known(rs, sp, b, low, nap, e)) -> Known(rs, sp, Li.push(b), low, 0n, e):
  (+r, (+f, il)) = k
  (pushed(rs, sp, b, low, nap, push_k(rs, sp, b, low, nap, road, ok, yes, r)), (push_first(b, e, sp, low, yes, anew(rs, sp, ok, Li.push(b), low, 15n, push_k(rs, sp, b, low, nap, road, ok, yes, r)), f), idle_push(b, low)))
