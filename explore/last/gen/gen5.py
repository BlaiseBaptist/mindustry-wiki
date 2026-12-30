exec(open('gen3.py').read().split("\nS='''")[0])
import re
old=open('/opt/old/strips/model/Strips.bend').read()
def cut(a,b): return old[old.index(a):old.index(b)]
s1=cut('def none_sold(','# ---- Full supply is always allowed ----')
s1=s1.replace(cut('def zero_le(','# After a fault at tick k'),'')
s2=cut('# ---- Full supply is always allowed ----','# ---- Leaks refute a design ----')
s2=s2.replace(cut('def or_left(','def offers_most('),'').replace('or_left(','W.or_left(')
s3=cut('# ---- Leaks refute a design ----','# Whether the design faults within k ticks')
s4=cut('# q asks n copies for more than three','def fails(')
s5=cut('def full_kept(','def cut_off(')
s7=cut('def either(','# A design that fails the test for one luck')
s8=cut('def begun(','# leaks, from the start')
s9=old[old.index('def cut_off('):old.index('# ---- In units ----')]
s6=cut('def no_if(','def share_four(')
body=s1+s2+s3+s4+'# What a print that works delivers at full supply, for each luck.\n'+s5
body=body.replace('zero_le(','A.zero_le(').replace('A.A.','A.')
body=re.sub(r'def nothing\(.*?\n\n','',body,flags=re.S)
noth=cut('def nothing(','def still_faulted(')
OPT=['B.Oven{+x0, +x1, +x2, +x3}','B.Hub{+x0}','B.Cross{+x0}','B.Gate{+x0, +x1, +x2}','B.Lifter{+x0, +x1, +x2}','B.Stack{+x0, +x1, +x2}','B.Fixed{}']
SPN='B.Span{+x0, +x1, +x2, +x3, +x4}';TR='B.Track{+x0, +x1, +x2, +x3, +x4}';SK='B.Sink{}'
def oth(skip,goal):
    r='    case None{}:\n      H.no_yes(%s, ok)\n'%goal
    for p in OPT+[x for x in(SPN,TR,SK) if x!=skip]: r+='    case Some{%s}:\n      H.no_yes(%s, ok)\n'%(p,goal)
    return r
CJ=['Bool.not(H.allow(H.main_of(me), M.Silicon{}))','quiet(H.main_of(mo))','B.bit(open, dir)','enters(M.meet(0n, dir, rot), armored, k, speed)','sends_but(parts, ms, 0n, e, parts, ms)','Bool.not(Nat.is_eq(e, o))','H.feeds_in(feeds, parts, ms)','H.holds(parts, ms, H.cells_in(s), 0n, parts, ms)','W.placed(False{}, W.Turn{}, e, begins(s))','W.placed(False{}, W.Room{}, o, begins(s))','Nat.is_le(H.tally(H.order_in(s), parts, ms), 3n)']
def conj(i): return CJ[i] if i==len(CJ)-1 else '%s && (%s)'%(CJ[i],conj(i+1))
steps=''
for i in range(len(CJ)-1):
    src='ok' if i==0 else 'c%d'%i
    steps+='      +c%d = {M.right(%s, %s, %s) : M.Yes(%s)}\n'%(i+1,CJ[i],conj(i+1),src,conj(i+1))
def get(i):
    src='ok' if i==0 else 'c%d'%i
    return src if i==len(CJ)-1 else 'M.left(%s, %s, %s)'%(CJ[i],conj(i+1),src)
CLAIM='C.sustained(~B.Live, ~B.step, ~B.silicon, Rate.num(r), Nat.mul(Rate.den(r), n), B.Live{B.Plant{parts, feeds}, s})'
CTX='+parts: +List<B.Part>, +feeds: +List<B.Feed>, +s: B.State, +ms: +List<H.Mark>, +e: Nat, +k: Nat'
CU='parts, feeds, s, ms, e, k'
RN='+r: Rate.Rate, +n: Nat, +want: M.Yes(Nat.is_lt(0n, Rate.num(r)))'
G3='M.Yes(H.ample(r, n, 3n))'
S='''
# ---- The rate of a print with such a bridge end ----

'''+body+'''
# H.slope at the one time it looks at.
def slope_one(b: Bool, +a: Nat, +c: Nat, +k: Nat, +e: {Nat.is_le(a, c) == b : Bool}, +at: T.Le(Nat.mul(a, 1n+k), Nat.add(Nat.mul(c, 1n+k), k))) -> M.Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      +t = {1n+k : Nat}
      +more = {A.mul_le_mul(1n+c, a, t, t, A.le_of_covers(1n+c, a, Service.above(a, c, e)), A.le_refl(t)) : T.Le(Nat.add(t, Nat.mul(c, t)), Nat.mul(a, t))}
      H.no_yes(M.Yes(False{}), (%A.lt_irrefl(k) : M.Yes(_)
        A.lt_of_succ_le(k, k, T.lin(T.Claim{T.Plus{T.K{1n}, T.V{0n}}, T.V{0n}}, [T.Claim{T.Plus{T.Plus{T.K{1n}, T.V{0n}}, T.V{1n}}, T.V{2n}}, T.Claim{T.V{2n}, T.Plus{T.V{1n}, T.V{0n}}}],
          [k, Nat.mul(c, t), Nat.mul(a, t)], (more, (at, Unit{})), {==}))))

# Either the machine faults at some time, and keeps no rate, or its smelters make what they can.
def by_then(b: Bool, DD, +feeds: +List<B.Feed>, +s: B.State, +fd: M.Yes(H.feeds_in(feeds, parts, ms)), +h: M.Yes(H.holds(parts, ms, H.cells_in(s), 0n, parts, ms)),
  +pe: M.Yes(W.placed(False{}, W.Turn{}, e, begins(s))), +po: M.Yes(W.placed(False{}, W.Room{}, o, begins(s))), RN, +c: Nat, +mk: Nat, +el: {H.tally(H.order_in(s), parts, ms) == mk : Nat}, +big: Nat,
  +ebig: {big == Nat.add(Nat.mul(Nat.mul(Rate.den(r), n), H.weight(parts, ms, H.cells_in(s), None{})), Nat.mul(40n, c)) : Nat},
  +eb: {faulted(C.run(~B.Live, ~B.step, Nat.add(1n+big, 1n+k), B.Live{B.Plant{parts, feeds}, s})) == b : Bool},
  all: @t:Nat -> I.covers(Nat.mul(Rate.num(r), t), Nat.add(Nat.mul(Nat.mul(Rate.den(r), n), C.made(~B.Live, ~B.step, ~B.silicon, t, B.Live{B.Plant{parts, feeds}, s})), c))) -> M.Yes(H.ample(r, n, mk)):
  match b:
    case True{}:
      Empty.absurd(M.Yes(H.ample(r, n, mk)), fault_stops(B.Live{B.Plant{parts, feeds}, s}, r, n, Nat.add(1n+big, 1n+k), want, eb, (c, all)))
    case False{}:
      +x = {B.Live{B.Plant{parts, feeds}, s} : B.Live}
      +dn = Nat.mul(Rate.den(r), n)
      +t = {1n+big : Nat}
      +w = H.weight(parts, ms, H.cells_in(s), None{})
      +j = C.made(~B.Live, ~B.step, ~B.silicon, t, x)
      slope_one(H.ample(r, n, mk), Nat.mul(Rate.num(r), 40n), Nat.mul(dn, mk), big, {==},
        (%Equal.sym(Nat, big, Nat.add(Nat.mul(dn, w), Nat.mul(40n, c)), ebig) : T.Le(Nat.mul(Nat.mul(Rate.num(r), 40n), t), Nat.add(Nat.mul(Nat.mul(dn, mk), t), _))
        H.rate_at(Rate.num(r), dn, t, j, c, w, mk, T.as_le(Nat.mul(Rate.num(r), t), Nat.add(Nat.mul(dn, j), c), all(t)),
          paid_good(t, UU, feeds, fd, mk, s, h, pe, po, (%el : T.Le(H.tally(H.order_in(s), parts, ms), _)
            A.le_refl(H.tally(H.order_in(s), parts, ms))), eb))))

# A print with such a bridge end sells what its other smelters make at most.
def end_ample(DD, +feeds: +List<B.Feed>, +s: B.State, +fd: M.Yes(H.feeds_in(feeds, parts, ms)), +h: M.Yes(H.holds(parts, ms, H.cells_in(s), 0n, parts, ms)),
  +pe: M.Yes(W.placed(False{}, W.Turn{}, e, begins(s))), +po: M.Yes(W.placed(False{}, W.Room{}, o, begins(s))), RN, claim: CLAIM) -> M.Yes(H.ample(r, n, H.tally(H.order_in(s), parts, ms))):
  (+c, all) = claim
  +big = Nat.add(Nat.mul(Nat.mul(Rate.den(r), n), H.weight(parts, ms, H.cells_in(s), None{})), Nat.mul(40n, c))
  by_then(faulted(C.run(~B.Live, ~B.step, Nat.add(1n+big, 1n+k), B.Live{B.Plant{parts, feeds}, s})), UU, feeds, s, fd, h, pe, po, r, n, want, c, H.tally(H.order_in(s), parts, ms), {==}, big, {==}, {==}, all)

# ---- The test ----
# e: a bridge end without a link. ms: what each block may hold if e hands on nothing. The first
# neighbour of e is a belt that is unmarked and leads outside, and three smelters at most get both
# coal and sand and are rid of their silicon.

def goes_out(pv: Maybe<&2, B.Part>, a: Maybe<&2, H.Mark>, b: Maybe<&2, H.Mark>, CTX, +o: Nat, +dir: Game.Rot, +open: B.Sides, +speed: U32, +armored: Bool, +rot: Game.Rot) -> Bool:
  match pv a b:
    case Some{B.Sink{}} Some{+me} Some{+mo}:
      CONJ
    case _ _ _:
      False{}

def first_belt(p: Maybe<&2, B.Part>, CTX, +o: Nat, +dir: Game.Rot, +open: B.Sides) -> Bool:
  match p:
    case Some{B.Track{+speed, +armored, +rot, front, aligned}}:
      match front aligned:
        case Some{+v} False{}:
          goes_out(List.get(&2, B.Part, parts, v), List.get(&2, H.Mark, ms, e), List.get(&2, H.Mark, ms, o), CU, o, dir, open, speed, armored, rot)
        case _ _:
          False{}
    case q:
      False{}

def loose_end(p: Maybe<&2, B.Part>, CTX) -> Bool:
  match p:
    case Some{B.Span{phase, powered, to, +open, near}}:
      match to near:
        case None{} Con{B.Way{+o, +dir}, more}:
          first_belt(List.get(&2, B.Part, parts, o), CU, o, dir, open)
        case _ _:
          False{}
    case q:
      False{}

def goes_law(pv: Maybe<&2, B.Part>, a: Maybe<&2, H.Mark>, b: Maybe<&2, H.Mark>, CTX, +o: Nat, +v: Nat, +dir: Game.Rot, +open: B.Sides, +speed: U32, +armored: Bool, +rot: Game.Rot, +phase: Bool, +powered: Bool, +more: +List<B.Way>,
  +ee: {List.get(&2, B.Part, parts, e) == Some{PART} : Maybe<&2, B.Part>}, +eo: {List.get(&2, B.Part, parts, o) == Some{TRK} : Maybe<&2, B.Part>}, +ev: {List.get(&2, B.Part, parts, v) == pv : Maybe<&2, B.Part>},
  +ke: {List.get(&2, H.Mark, ms, e) == a : Maybe<&2, H.Mark>}, +ko: {List.get(&2, H.Mark, ms, o) == b : Maybe<&2, H.Mark>},
  +ok: M.Yes(goes_out(pv, a, b, CU, o, dir, open, speed, armored, rot)), RN, claim: CLAIM) -> GOAL:
  match pv a b:
    case Some{B.Sink{}} Some{+me} Some{+mo}:
STEPS      more_ample(r, n, H.tally(H.order_in(s), parts, ms), 3n, FEW,
        end_ample(parts, ms, e, o, v, k, speed, armored, rot, dir, phase, powered, open, more, me, mo, ee, eo, ev, ke, ko, not_yes(H.allow(H.main_of(me), M.Silicon{}), GSI), GQO, GOP, GEN, GSB, not_yes(Nat.is_eq(e, o), GNE),
          feeds, s, GFD, GHO, GPE, GPO, r, n, want, claim))
GOESCASES
def not_yes(b: Bool, +e: M.Yes(Bool.not(b))) -> {b == False{} : Bool}:
  match b:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(e))
    case False{}:
      {==}

def belt_law(p: Maybe<&2, B.Part>, CTX, +o: Nat, +dir: Game.Rot, +open: B.Sides, +phase: Bool, +powered: Bool, +more: +List<B.Way>,
  +ee: {List.get(&2, B.Part, parts, e) == Some{PART} : Maybe<&2, B.Part>}, +eo: {List.get(&2, B.Part, parts, o) == p : Maybe<&2, B.Part>}, +ok: M.Yes(first_belt(p, CU, o, dir, open)), RN, claim: CLAIM) -> GOAL:
  match p:
    case Some{B.Track{+speed, +armored, +rot, +front, +aligned}}:
      match front aligned:
        case Some{+v} False{}:
          goes_law(List.get(&2, B.Part, parts, v), List.get(&2, H.Mark, ms, e), List.get(&2, H.Mark, ms, o), CU, o, v, dir, open, speed, armored, rot, phase, powered, more, ee, eo, {==}, {==}, {==}, ok, r, n, want, claim)
        case Some{+v} True{}:
          H.no_yes(GOAL, ok)
        case None{} False{}:
          H.no_yes(GOAL, ok)
        case None{} True{}:
          H.no_yes(GOAL, ok)
BELTCASES
def end_law(p: Maybe<&2, B.Part>, CTX, +ee: {List.get(&2, B.Part, parts, e) == p : Maybe<&2, B.Part>}, +ok: M.Yes(loose_end(p, CU)), RN, claim: CLAIM) -> GOAL:
  match p:
    case Some{B.Span{+phase, +powered, +to, +open, +near}}:
      match to near:
        case None{} Con{B.Way{+o, +dir}, +more}:
          belt_law(List.get(&2, B.Part, parts, o), CU, o, dir, open, phase, powered, more, ee, {==}, ok, r, n, want, claim)
        case None{} Nil{}:
          H.no_yes(GOAL, ok)
        case Some{+l} Con{+w, +more}:
          H.no_yes(GOAL, ok)
        case Some{+l} Nil{}:
          H.no_yes(GOAL, ok)
ENDCASES
# The end e without neighbours, so that the marks are those of what comes past it.
def muted(p: B.Part) -> B.Part:
  match p:
    case B.Span{phase, powered, to, open, near}:
      B.Span{phase, powered, to, open, Nil{}}
    case o:
      o

def mute(ps: +List<B.Part>, e: Nat) -> +List<B.Part>:
  match ps e:
    case Nil{} e:
      Nil{}
    case Con{p, r} 0n:
      muted(p) <> r
    case Con{p, r} 1n+i:
      p <> mute(r, i)

def leaks(x: B.Live, +e: Nat, +k: Nat) -> Bool:
  match x:
    case B.Live{B.Plant{+parts, +feeds}, +s}:
      loose_end(List.get(&2, B.Part, parts, e), parts, feeds, s, H.marks_of(mute(parts, e), feeds, H.cells_in(s)), e, k)

def leaks_ample(x: B.Live, +e: Nat, +k: Nat, +ok: M.Yes(leaks(x, e, k)), RN, claim: C.sustained(~B.Live, ~B.step, ~B.silicon, Rate.num(r), Nat.mul(Rate.den(r), n), x)) -> GOAL:
  match x:
    case B.Live{B.Plant{+parts, +feeds}, +s}:
      end_law(List.get(&2, B.Part, parts, e), parts, feeds, s, H.marks_of(mute(parts, e), feeds, H.cells_in(s)), e, k, {==}, ok, r, n, want, claim)

# ---- Any design ----

# Block e starts with its neighbour number j; the others with their first.
def first_at(e: Nat, +j: Nat) -> +List<B.Row>:
  match e:
    case 0n:
      [B.Row{[j]}]
    case 1n+i:
      B.Row{Nil{}} <> first_at(i, j)

def luck_at(+e: Nat, +j: Nat) -> B.Luck:
  B.Luck{first_at(e, j), Nil{}}

# At full supply the end e lets its first item out by its neighbour j, 60 ticks later at most.
def leaky(+d: B.Design, +e: Nat, +j: Nat) -> Bool:
  leaks(B.init(B.Job{filled(d), M.Nominal{}, luck_at(e, j)}), e, 60n)

def leaky_fails(+q: Rate.Request, +d: B.Design, +n: Nat, +four: Needs_four(q, n), +e: Nat, +j: Nat, +ok: M.Yes(leaky(d, e, j)), w: L.works(q, d, n)) -> Empty:
  +r = Rate.per_tick(T.wanted_of(q))
  +x = B.init(B.Job{filled(d), M.Nominal{}, luck_at(e, j)})
  not_both(H.ample(r, n, 3n), leaks_ample(x, e, 60n, ok, r, n, H.wanted_tick(T.wanted_of(q), needs_wanted(q, n, four)),
    Service.one_delivers(~B.Live, ~B.step, ~B.silicon, r, x, n, full_kept(q, d, n, luck_at(e, j), w))), four)

def leaky_by(js: Nat, +d: B.Design, +e: Nat) -> Bool:
  match js:
    case 0n:
      False{}
    case 1n++j:
      leaky(d, e, j) || leaky_by(j, d, e)

def leaky_in(es: Nat, +d: B.Design) -> Bool:
  match es:
    case 0n:
      False{}
    case 1n++e:
      leaky_by(4n, d, e) || leaky_in(e, d)

# ---- Longer ways out, by a test run ----
# The laws above need no run. Where the raw item takes a longer way, one run that ends in a fault does.

def is_sink(p: Maybe<&2, B.Part>) -> Bool:
  match p:
    case Some{B.Sink{}}:
      True{}
    case o:
      False{}

def this_or(yes: Bool, a: +List<Nat>, b: +List<Nat>) -> +List<Nat>:
  match yes:
    case True{}:
      a
    case False{}:
      b

# The number of the first neighbour that is the outside.
def out_of(ws: +List<B.Way>, +parts: +List<B.Part>, +i: Nat) -> +List<Nat>:
  match ws:
    case Nil{}:
      Nil{}
    case Con{B.Way{to, dir}, r}:
      this_or(is_sink(List.get(&2, B.Part, parts, to)), [i], out_of(r, parts, 1n+i))

def ways_of(p: B.Part) -> +List<B.Way>:
  match p:
    case B.Hub{near}:
      near
    case B.Span{phase, powered, to, open, near}:
      near
    case o:
      Nil{}

def out_rows(ps: +List<B.Part>, +parts: +List<B.Part>) -> +List<B.Row>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{p, r}:
      B.Row{out_of(ways_of(p), parts, 0n)} <> out_rows(r, parts)

def parts_in(m: B.Plant) -> +List<B.Part>:
  match m:
    case B.Plant{parts, feeds}:
      parts

# Routers and bridge ends serve the outside first.
def out_first(+d: B.Design) -> B.Luck:
  +ps = parts_in(B.compile(B.Job{filled(d), M.Nominal{}, B.Luck{Nil{}, Nil{}}}))
  B.Luck{out_rows(ps, ps), Nil{}}

# Everything starts with its neighbour number j.
def same_rows(n: Nat, +j: Nat) -> +List<B.Row>:
  match n:
    case 0n:
      Nil{}
    case 1n+m:
      B.Row{[j]} <> same_rows(m, j)

def spills(+d: B.Design, +l: B.Luck) -> Bool:
  faulted(C.run(~B.Live, ~B.step, 1024n, B.init(B.Job{filled(d), M.Nominal{}, l})))

def spills_by(js: Nat, +d: B.Design) -> Bool:
  match js:
    case 0n:
      spills(d, out_first(d))
    case 1n++j:
      spills(d, B.Luck{same_rows(List.length(&2, B.Tile, B.tiles_of(d)), j), Nil{}}) || spills_by(j, d)

def spills_fails(+q: Rate.Request, +d: B.Design, +n: Nat, +four: Needs_four(q, n), +l: B.Luck, +y: M.Yes(spills(d, l)), w: L.works(q, d, n)) -> Empty:
  fault_ends(B.init(B.Job{filled(d), M.Nominal{}, l}), Rate.per_tick(T.wanted_of(q)), n, 1024n, H.wanted_tick(T.wanted_of(q), needs_wanted(q, n, four)), y, full_kept(q, d, n, l, w))

def spilt_fails(js: Nat, +q: Rate.Request, +d: B.Design, +n: Nat, +four: Needs_four(q, n), +ok: M.Yes(spills_by(js, d)), w: L.works(q, d, n)) -> Empty:
  match js:
    case 0n:
      spills_fails(q, d, n, four, out_first(d), ok, w)
    case 1n++j:
      +l = {B.Luck{same_rows(List.length(&2, B.Tile, B.tiles_of(d)), j), Nil{}} : B.Luck}
      either(spills(d, l), spills_by(j, d), L.works(q, d, n), w, ok, +y => v => spills_fails(q, d, n, four, l, y, v), +y => v => spilt_fails(j, q, d, n, four, y, v))

# The quick test, and the whole one: the quick test or a test run ends in a fault. Both look at nothing but the design.
def quick(+d: B.Design) -> Bool:
  starved(d) || leaky_in(List.length(&2, B.Tile, B.tiles_of(d)), d)

def refuted(+d: B.Design) -> Bool:
  quick(d) || spills_by(4n, d)

'''+s7+'''def by_fails(js: Nat, +q: Rate.Request, +d: B.Design, +n: Nat, +four: Needs_four(q, n), +e: Nat, +ok: M.Yes(leaky_by(js, d, e)), w: L.works(q, d, n)) -> Empty:
  match js:
    case 0n:
      M.clash(ok)
    case 1n++j:
      either(leaky(d, e, j), leaky_by(j, d, e), L.works(q, d, n), w, ok, +y => v => leaky_fails(q, d, n, four, e, j, y, v), +y => v => by_fails(j, q, d, n, four, e, y, v))

def in_fails(es: Nat, +q: Rate.Request, +d: B.Design, +n: Nat, +four: Needs_four(q, n), +ok: M.Yes(leaky_in(es, d)), w: L.works(q, d, n)) -> Empty:
  match es:
    case 0n:
      M.clash(ok)
    case 1n++e:
      either(leaky_by(4n, d, e), leaky_in(e, d), L.works(q, d, n), w, ok, +y => v => by_fails(4n, q, d, n, four, e, y, v), +y => v => in_fails(e, q, d, n, four, y, v))

# A design that fails the quick test serves no request that needs four smelters a copy.
def quick_fails(+q: Rate.Request, +d: B.Design, +n: Nat, +four: Needs_four(q, n), +ok: M.Yes(quick(d)), w: L.works(q, d, n)) -> Empty:
  +m = List.length(&2, B.Tile, B.tiles_of(d))
  either(starved(d), leaky_in(m, d), L.works(q, d, n), w, ok, +y => v => starved_fails(q, d, n, four, y, v), +y => v => in_fails(m, q, d, n, four, y, v))

# Nor does one that fails the whole test.
def refuted_fails(+q: Rate.Request, +d: B.Design, +n: Nat, +four: Needs_four(q, n), +ok: M.Yes(refuted(d)), w: L.works(q, d, n)) -> Empty:
  either(quick(d), spills_by(4n, d), L.works(q, d, n), w, ok, +y => v => quick_fails(q, d, n, four, y, v), +y => v => spilt_fails(4n, q, d, n, four, y, v))

# ---- In stages ----
# The kernel can't compile a design and test it in one step. These laws take the compiled design x, its marks ms and
# the states of a run written out. a: at full supply d is full. b: full compiles to x.

'''+s8+s9+'''# A loose end e at the outlet, k ticks allowed. ms may be any marks that fit.
def end_off(+q: Rate.Request, +d: B.Design, +n: Nat, +four: Needs_four(q, n), +l: B.Luck, +full: B.Design, +parts: +List<B.Part>, +feeds: +List<B.Feed>, +s: B.State, +ms: +List<H.Mark>, +e: Nat, +k: Nat,
    a: {filled(d) == full : B.Design}, b: {B.init(B.Job{full, M.Nominal{}, l}) == B.Live{B.Plant{parts, feeds}, s} : B.Live}, +ok: M.Yes(loose_end(List.get(&2, B.Part, parts, e), parts, feeds, s, ms, e, k)), w: L.works(q, d, n)) -> Empty:
  +r = Rate.per_tick(T.wanted_of(q))
  not_both(H.ample(r, n, 3n), end_law(List.get(&2, B.Part, parts, e), parts, feeds, s, ms, e, k, {==}, ok, r, n, H.wanted_tick(T.wanted_of(q), needs_wanted(q, n, four)),
    Service.one_delivers(~B.Live, ~B.step, ~B.silicon, r, B.Live{B.Plant{parts, feeds}, s}, n,
      (%b : Service.delivers(~B.Live, ~B.step, ~B.silicon, r, _, n)
       %a : Service.delivers(~B.Live, ~B.step, ~B.silicon, r, B.init(B.Job{_, M.Nominal{}, l}), n)
       full_kept(q, d, n, l, w)))), four)

# A fault k ticks from x.
def run_off(+q: Rate.Request, +d: B.Design, +n: Nat, +four: Needs_four(q, n), +l: B.Luck, +full: B.Design, +x: B.Live, +k: Nat,
    a: {filled(d) == full : B.Design}, b: {B.init(B.Job{full, M.Nominal{}, l}) == x : B.Live}, +f: M.Yes(faulted(C.run(~B.Live, ~B.step, k, x))), w: L.works(q, d, n)) -> Empty:
  fault_ends(x, Rate.per_tick(T.wanted_of(q)), n, k, H.wanted_tick(T.wanted_of(q), needs_wanted(q, n, four)), f,
    (%b : Service.delivers(~B.Live, ~B.step, ~B.silicon, Rate.per_tick(T.wanted_of(q)), _, n)
     %a : Service.delivers(~B.Live, ~B.step, ~B.silicon, Rate.per_tick(T.wanted_of(q)), B.init(B.Job{_, M.Nominal{}, l}), n)
     full_kept(q, d, n, l, w)))

# ---- In units ----
# Thirty units of 0.05 silicon a second (Final.units) are one smelter, so a share of 91 needs four.

def both_double(+pp: Nat, +kk: Nat) -> {Nat.mul(Nat.mul(Nat.mul(90n, kk), pp), 2n) == Nat.mul(Nat.mul(Nat.mul(60n, pp), kk), 3n) : Nat}:
  +z = Nat.mul(pp, kk)
  %Equal.sym(Nat, Nat.mul(Nat.mul(90n, kk), pp), Nat.mul(90n, Nat.mul(kk, pp)), A.mul_assoc(90n, kk, pp)) : {Nat.mul(_, 2n) == Nat.mul(Nat.mul(Nat.mul(60n, pp), kk), 3n) : Nat}
  %A.mul_comm(pp, kk) : {Nat.mul(Nat.mul(90n, _), 2n) == Nat.mul(Nat.mul(Nat.mul(60n, pp), kk), 3n) : Nat}
  %Equal.sym(Nat, Nat.mul(Nat.mul(60n, pp), kk), Nat.mul(60n, z), A.mul_assoc(60n, pp, kk)) : {Nat.mul(Nat.mul(90n, z), 2n) == Nat.mul(_, 3n) : Nat}
  %A.mul_comm(2n, Nat.mul(90n, z)) : {_ == Nat.mul(Nat.mul(60n, z), 3n) : Nat}
  %A.mul_comm(3n, Nat.mul(60n, z)) : {Nat.mul(2n, Nat.mul(90n, z)) == _ : Nat}
  Equal.trans(Nat, Nat.mul(2n, Nat.mul(90n, z)), Nat.mul(180n, z), Nat.mul(3n, Nat.mul(60n, z)),
    Equal.sym(Nat, Nat.mul(180n, z), Nat.mul(2n, Nat.mul(90n, z)), A.mul_assoc(2n, 90n, z)), A.mul_assoc(3n, 60n, z))

def three_do(+a: Nat, +p: Nat, +c: Rate.Rate, +s: Rate.Rate, +k: Nat, +e: M.Yes(H.ample(Rate.per_tick(Rate.Rate{1n+a, p}), 1n+k, 3n))) ->
    M.Yes(Nat.is_le(F.units(M.split(F.ask(a, p, c, s), Nat.sub(1n+k, 1n))), 90n)):
  +top = Nat.mul(Nat.mul(90n, 1n+k), 1n+p)
  %Equal.sym(Nat, F.units(M.split(F.ask(a, p, c, s), Nat.sub(1n+k, 1n))), F.ceil(F.units(F.ask(a, p, c, s)), k), F.share_units(a, p, c, s, k)) : M.Yes(Nat.is_le(_, 90n))
  F.ceil_least(F.units(F.ask(a, p, c, s)), k, 90n, F.ceil_least(Nat.mul(1n+a, 20n), p, Nat.mul(90n, 1n+k),
    Rate.le_mul_cancel(Nat.mul(1n+a, 20n), top, 1n,
      (%Equal.sym(Nat, Nat.mul(Nat.mul(1n+a, 20n), 2n), Nat.mul(1n+a, 40n), A.mul_assoc(1n+a, 20n, 2n)) : M.Yes(Nat.is_le(_, Nat.mul(top, 2n)))
       %Equal.sym(Nat, Nat.mul(top, 2n), Nat.mul(Nat.mul(Nat.mul(60n, 1n+p), 1n+k), 3n), both_double(1n+p, 1n+k)) : M.Yes(Nat.is_le(Nat.mul(1n+a, 40n), _))
       e))))

'''+s6+'''def share_four(+q: Rate.Request, +n: Nat, +want: H.Wanted(q), +pos: M.Yes(Nat.is_lt(0n, n)), +u: M.Yes(Nat.is_le(91n, F.units(M.split(q, Nat.sub(n, 1n)))))) -> Needs_four(q, n):
  match q n:
    case Rate.Request{Rate.Rate{0n, +p}, +c, +s} +n:
      Empty.absurd(Needs_four(Rate.Request{Rate.Rate{0n, p}, c, s}, n), M.clash(want))
    case Rate.Request{Rate.Rate{1n++a, +p}, +c, +s} 0n:
      Empty.absurd(Needs_four(F.ask(a, p, c, s), 0n), M.clash(pos))
    case Rate.Request{Rate.Rate{1n++a, +p}, +c, +s} 1n++k:
      no_if(H.ample(Rate.per_tick(Rate.Rate{1n+a, p}), 1n+k, 3n), +e =>
        M.clash(A.le_trans(91n, F.units(M.split(F.ask(a, p, c, s), Nat.sub(1n+k, 1n))), 90n, u, three_do(a, p, c, s, k, e))))

# ---- What is left ----

# Every smelter of d is needed: one less cannot make the share of one of n copies (as Flow.All_needed).
def All_needed(+q: Rate.Request, +d: B.Design, +n: Nat) -> Data:
  M.Yes(Nat.is_le(1n+Nat.mul(30n, A.pred(S.smelters_of(d))), F.units(M.split(q, Nat.sub(n, 1n)))))

# None of the ten drawings with four smelters in 11x2 and 2x11 works if all four are needed (as Flow.Last).
def Last() -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> M.Yes(Nat.is_lt(0n, n)) -> All_needed(q, d, n) -> L.works(q, d, n) -> M.Yes(S.listed(S.left_22(), S.drawing_of(d))) -> Empty

# The same for the designs the test lets through.
def Rest() -> Type:
  @q:Rate.Request -> @d:B.Design -> @n:Nat -> Y.Wants(q) -> M.Yes(Nat.is_lt(0n, n)) -> All_needed(q, d, n) -> L.works(q, d, n) -> M.Yes(S.listed(S.left_22(), S.drawing_of(d))) -> {refuted(d) == False{} : Bool} -> Empty

# ---- A listed drawing has four smelters ----

def same_all(a: +List<S.Cell>, b: +List<S.Cell>, +e: M.Yes(S.same_cells(a, b))) -> {a == b : +List<S.Cell>}:
  match a b:
    case Nil{} Nil{}:
      {==}
    case Nil{} Con{+c, +r}:
      Empty.absurd({Nil{} == c <> r : +List<S.Cell>}, M.clash(e))
    case Con{+c, +r} Nil{}:
      Empty.absurd({c <> r == Nil{} : +List<S.Cell>}, M.clash(e))
    case Con{+c, +r} Con{+d, +s}:
      %S.same_eq(c, d, M.left(S.same(c, d), S.same_cells(r, s), e)) : {c <> r == _ <> s : +List<S.Cell>}
      Equal.cong(+List<S.Cell>, +List<S.Cell>, z => c <> z, r, s, same_all(r, s, M.right(S.same(c, d), S.same_cells(r, s), e)))

def once(cs: +List<S.Cell>) -> Bool:
  match cs:
    case Nil{}:
      True{}
    case Con{+c, +r}:
      Bool.not(S.has(r, c)) && once(r)

def four_cells(+cs: +List<S.Cell>) -> Bool:
  Nat.is_le(4n, S.len(cs)) && once(cs)

def all_four(ds: +List<S.Drawing>) -> Bool:
  match ds:
    case Nil{}:
      True{}
    case Con{S.Drawing{+cs}, r}:
      four_cells(cs) && all_four(r)

def listed_go(b: Bool, +cs: +List<S.Cell>, +r: +List<S.Drawing>, +ss: +List<S.Cell>, +a: M.Yes(four_cells(cs) && all_four(r)), +h: {S.same_cells(cs, ss) == b : Bool}, +e: M.Yes(b || S.listed(r, ss)),
    f: M.Yes(all_four(r)) -> M.Yes(S.listed(r, ss)) -> M.Yes(four_cells(ss))) -> M.Yes(four_cells(ss)):
  match b:
    case True{}:
      %same_all(cs, ss, h) : M.Yes(four_cells(_))
      M.left(four_cells(cs), all_four(r), a)
    case False{}:
      f(M.right(four_cells(cs), all_four(r), a), e)

def listed_four(ds: +List<S.Drawing>, +ss: +List<S.Cell>, +a: M.Yes(all_four(ds)), +e: M.Yes(S.listed(ds, ss))) -> M.Yes(four_cells(ss)):
  match ds:
    case Nil{}:
      H.no_yes(M.Yes(four_cells(ss)), e)
    case Con{S.Drawing{+cs}, +r}:
      listed_go(S.same_cells(cs, ss), cs, r, ss, a, {==}, e, x => y => listed_four(r, ss, x, y))

# A smelter has one corner.
def one_corner(t: B.Tile, +p: Nat, +q: Nat, c: S.Cell, d: S.Cell, +y: M.Yes(S.corner(t, p, q, c)), +z: M.Yes(S.corner(t, p, q, d))) -> M.Yes(S.same(c, d)):
  match t c d:
    case B.Tile{+b, +x, +w, +rr, +s, +o, +ls} S.Cell{+i, +j} S.Cell{+u, +v}:
      +y2 = {M.right(PF.smelts(b), Nat.is_eq(x, Nat.add(p, i)) && Nat.is_eq(w, Nat.add(q, j)), y) : M.Yes(Nat.is_eq(x, Nat.add(p, i)) && Nat.is_eq(w, Nat.add(q, j)))}
      +z2 = {M.right(PF.smelts(b), Nat.is_eq(x, Nat.add(p, u)) && Nat.is_eq(w, Nat.add(q, v)), z) : M.Yes(Nat.is_eq(x, Nat.add(p, u)) && Nat.is_eq(w, Nat.add(q, v)))}
      Pl.and_i(Nat.is_eq(i, u), Nat.is_eq(j, v),
        joined(x, p, i, u, M.left(Nat.is_eq(x, Nat.add(p, i)), Nat.is_eq(w, Nat.add(q, j)), y2), M.left(Nat.is_eq(x, Nat.add(p, u)), Nat.is_eq(w, Nat.add(q, v)), z2)),
        joined(w, q, j, v, M.right(Nat.is_eq(x, Nat.add(p, i)), Nat.is_eq(w, Nat.add(q, j)), y2), M.right(Nat.is_eq(x, Nat.add(p, u)), Nat.is_eq(w, Nat.add(q, v)), z2)))

def joined(+x: Nat, +p: Nat, +i: Nat, +u: Nat, +y: M.Yes(Nat.is_eq(x, Nat.add(p, i))), +z: M.Yes(Nat.is_eq(x, Nat.add(p, u)))) -> M.Yes(Nat.is_eq(i, u)):
  A.is_eq_of_eq(i, u, A.add_cancel_l(p, i, u, Equal.trans(Nat, Nat.add(p, i), x, Nat.add(p, u), Equal.sym(Nat, x, Nat.add(p, i), A.eq_of_is_eq(x, Nat.add(p, i), y)), A.eq_of_is_eq(x, Nat.add(p, u), z))))

# Cells other than the corner c of t are no corners of t.
def none_else(cs: +List<S.Cell>, +t: B.Tile, +p: Nat, +q: Nat, +c: S.Cell, +y: M.Yes(S.corner(t, p, q, c)), +n: M.Yes(Bool.not(S.has(cs, c)))) -> M.Yes(Nat.is_le(S.cnt1(cs, t, p, q), 0n)):
  match cs:
    case Nil{}:
      {==}
    case Con{+d, +r}:
      else_go(S.corner(t, p, q, d), t, p, q, c, d, r, {==}, y, n, m => none_else(r, t, p, q, c, y, m))

def not_or_r(a: Bool, +b: Bool, +e: M.Yes(Bool.not(a || b))) -> M.Yes(Bool.not(b)):
  match a:
    case True{}:
      H.no_yes(M.Yes(Bool.not(b)), e)
    case False{}:
      e

def not_or_l(a: Bool, +b: Bool, +e: M.Yes(Bool.not(a || b))) -> {a == False{} : Bool}:
  match a:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(e))
    case False{}:
      {==}

def else_go(b: Bool, +t: B.Tile, +p: Nat, +q: Nat, +c: S.Cell, +d: S.Cell, +r: +List<S.Cell>, +h: {S.corner(t, p, q, d) == b : Bool}, +y: M.Yes(S.corner(t, p, q, c)), +n: M.Yes(Bool.not(S.same(d, c) || S.has(r, c))),
    f: M.Yes(Bool.not(S.has(r, c))) -> M.Yes(Nat.is_le(S.cnt1(r, t, p, q), 0n))) -> M.Yes(Nat.is_le(Nat.add(PF.bit(b), S.cnt1(r, t, p, q)), 0n)):
  match b:
    case True{}:
      Empty.absurd(M.Yes(Nat.is_le(1n+S.cnt1(r, t, p, q), 0n)), M.clash(Equal.trans(Bool, False{}, S.same(d, c), True{}, Equal.sym(Bool, S.same(d, c), False{}, not_or_l(S.same(d, c), S.has(r, c), n)), one_corner(t, p, q, d, c, h, y))))
    case False{}:
      f(not_or_r(S.same(d, c), S.has(r, c), n))

def is_oven(t: B.Tile, +p: Nat, +q: Nat, c: S.Cell, +y: M.Yes(S.corner(t, p, q, c))) -> M.Yes(PF.sm(t)):
  match t c:
    case B.Tile{+b, +x, +w, +rr, +s, +o, +ls} S.Cell{+i, +j}:
      M.left(PF.smelts(b), Nat.is_eq(x, Nat.add(p, i)) && Nat.is_eq(w, Nat.add(q, j)), y)

def cnt1_go(b: Bool, +t: B.Tile, +p: Nat, +q: Nat, +c: S.Cell, +r: +List<S.Cell>, +h: {S.corner(t, p, q, c) == b : Bool}, +n: M.Yes(Bool.not(S.has(r, c)) && once(r)),
    f: M.Yes(once(r)) -> M.Yes(Nat.is_le(S.cnt1(r, t, p, q), PF.bit(PF.sm(t))))) -> M.Yes(Nat.is_le(Nat.add(PF.bit(b), S.cnt1(r, t, p, q)), PF.bit(PF.sm(t)))):
  match b:
    case True{}:
      A.le_trans(1n+S.cnt1(r, t, p, q), 1n, PF.bit(PF.sm(t)), none_else(r, t, p, q, c, h, M.left(Bool.not(S.has(r, c)), once(r), n)), PF.bit_i(PF.sm(t), is_oven(t, p, q, c, h)))
    case False{}:
      f(M.right(Bool.not(S.has(r, c)), once(r), n))

def cnt1_most(cs: +List<S.Cell>, +t: B.Tile, +p: Nat, +q: Nat, +n: M.Yes(once(cs))) -> M.Yes(Nat.is_le(S.cnt1(cs, t, p, q), PF.bit(PF.sm(t)))):
  match cs:
    case Nil{}:
      A.zero_le(PF.bit(PF.sm(t)))
    case Con{+c, +r}:
      cnt1_go(S.corner(t, p, q, c), t, p, q, c, r, {==}, n, m => cnt1_most(r, t, p, q, m))

def bit_or(a: Bool, b: Bool) -> M.Yes(Nat.is_le(PF.bit(a || b), Nat.add(PF.bit(a), PF.bit(b)))):
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def cnt_split(cs: +List<S.Cell>, +t: B.Tile, +r: +List<B.Tile>, +p: Nat, +q: Nat) -> M.Yes(Nat.is_le(S.cnt(cs, t <> r, p, q), Nat.add(S.cnt1(cs, t, p, q), S.cnt(cs, r, p, q)))):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +rest}:
      +x = {S.corner(t, p, q, c) : Bool}
      +z = {S.corner_at(r, p, q, c) : Bool}
      %Pl.swap4(PF.bit(x), PF.bit(z), S.cnt1(rest, t, p, q), S.cnt(rest, r, p, q)) : M.Yes(Nat.is_le(S.cnt(c <> rest, t <> r, p, q), _))
      A.add_le_add(PF.bit(x || z), Nat.add(PF.bit(x), PF.bit(z)), S.cnt(rest, t <> r, p, q), Nat.add(S.cnt1(rest, t, p, q), S.cnt(rest, r, p, q)), bit_or(x, z), cnt_split(rest, t, r, p, q))

def cnt_none(cs: +List<S.Cell>, +p: Nat, +q: Nat) -> M.Yes(Nat.is_le(S.cnt(cs, Nil{}, p, q), 0n)):
  match cs:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      cnt_none(r, p, q)

# As many smelters as corners.
def cnt_most(us: +List<B.Tile>, +cs: +List<S.Cell>, +p: Nat, +q: Nat, +n: M.Yes(once(cs))) -> M.Yes(Nat.is_le(S.cnt(cs, us, p, q), PF.smelter_count(us))):
  match us:
    case Nil{}:
      cnt_none(cs, p, q)
    case Con{+t, +r}:
      A.le_trans(S.cnt(cs, t <> r, p, q), Nat.add(S.cnt1(cs, t, p, q), S.cnt(cs, r, p, q)), Nat.add(PF.bit(PF.sm(t)), PF.smelter_count(r)), cnt_split(cs, t, r, p, q),
        A.add_le_add(S.cnt1(cs, t, p, q), PF.bit(PF.sm(t)), S.cnt(cs, r, p, q), PF.smelter_count(r), cnt1_most(cs, t, p, q, n), cnt_most(r, cs, p, q, n)))

def every_cnt(ss: +List<S.Cell>, +us: +List<B.Tile>, +p: Nat, +q: Nat, +e: M.Yes(S.every(ss, us, p, q))) -> M.Yes(Nat.is_le(S.len(ss), S.cnt(ss, us, p, q))):
  match ss:
    case Nil{}:
      {==}
    case Con{+c, +r}:
      A.add_le_add(1n, PF.bit(S.corner_at(us, p, q, c)), S.len(r), S.cnt(r, us, p, q), PF.bit_i(S.corner_at(us, p, q, c), M.left(S.corner_at(us, p, q, c), S.every(r, us, p, q), e)),
        every_cnt(r, us, p, q, M.right(S.corner_at(us, p, q, c), S.every(r, us, p, q), e)))

def four_stand(d: B.Design, +e: M.Yes(S.listed(S.left_22(), S.drawing_of(d)))) -> M.Yes(Nat.is_le(4n, S.smelters_of(d))):
  match d:
    case B.Design{B.Layout{+w, +h, +ts}, +ins, +os, +grid}:
      +ss = S.drawing(ts)
      +f = {listed_four(S.left_22(), ss, {==}, e) : M.Yes(four_cells(ss))}
      %Equal.sym(Nat, B.smelters(ts), PF.smelter_count(ts), PF.smelters_are(ts)) : M.Yes(Nat.is_le(4n, _))
      %S.count_shift(ts) : M.Yes(Nat.is_le(4n, _))
      A.le_trans(4n, S.len(ss), PF.smelter_count(B.shift(ts)), M.left(Nat.is_le(4n, S.len(ss)), once(ss), f),
        A.le_trans(S.len(ss), S.cnt(ss, B.shift(ts), S.base_x(ts), S.base_y(ts)), PF.smelter_count(B.shift(ts)),
          every_cnt(ss, B.shift(ts), S.base_x(ts), S.base_y(ts), S.drawn(ts)),
          cnt_most(B.shift(ts), ss, S.base_x(ts), S.base_y(ts), M.right(Nat.is_le(4n, S.len(ss)), once(ss), f))))

# ---- The result ----

def same_want(q: Rate.Request, w: Y.Wants(q)) -> H.Wanted(q):
  match q:
    case Rate.Request{a, c, s}:
      w

def more_units(n: Nat, +u: Nat, +four: M.Yes(Nat.is_le(4n, n)), +e: M.Yes(Nat.is_le(1n+Nat.mul(30n, A.pred(n)), u))) -> M.Yes(Nat.is_le(91n, u)):
  match n:
    case 0n:
      H.no_yes(M.Yes(Nat.is_le(91n, u)), four)
    case 1n++m:
      A.le_trans(91n, 1n+Nat.mul(30n, m), u, A.mul_le_mul_l(30n, 3n, m, four), e)

# A listed drawing whose smelters are all needed asks more than three smelters a copy.
def needs_four(+q: Rate.Request, +d: B.Design, +n: Nat, +want: H.Wanted(q), +pos: M.Yes(Nat.is_lt(0n, n)), +all: All_needed(q, d, n), +e: M.Yes(S.listed(S.left_22(), S.drawing_of(d)))) -> Needs_four(q, n):
  share_four(q, n, want, pos, more_units(S.smelters_of(d), F.units(M.split(q, Nat.sub(n, 1n))), four_stand(d, e), all))

# Last, for every design that fails the test: any blocks, tile order, inlet rates and place on the map.
def last_refuted(+q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pos: M.Yes(Nat.is_lt(0n, n)), +all: All_needed(q, d, n), w: L.works(q, d, n), +e: M.Yes(S.listed(S.left_22(), S.drawing_of(d))), +ok: M.Yes(refuted(d))) -> Empty:
  refuted_fails(q, d, n, needs_four(q, d, n, same_want(q, want), pos, all, e), ok, w)

def last_go(b: Bool, +q: Rate.Request, +d: B.Design, +n: Nat, +want: Y.Wants(q), +pos: M.Yes(Nat.is_lt(0n, n)), +all: All_needed(q, d, n), w: L.works(q, d, n), +e: M.Yes(S.listed(S.left_22(), S.drawing_of(d))), +h: {refuted(d) == b : Bool}, rest: Rest()) -> Empty:
  match b:
    case True{}:
      last_refuted(q, d, n, want, pos, all, w, e, h)
    case False{}:
      rest(q, d, n, want, pos, all, w, e, h)

# So Last is left only for designs that pass the test.
def last_from(rest: Rest()) -> Last():
  +q => +d => +n => +want => +pos => +all => w => +e => last_go(refuted(d), q, d, n, want, pos, all, w, e, {==}, rest)
'''
gc='    case Some{B.Sink{}} Some{+x} None{}:\n      H.no_yes(GOAL, ok)\n    case Some{B.Sink{}} None{} +y:\n      H.no_yes(GOAL, ok)\n'
for p in ['None{}']+['Some{%s}'%x for x in OPT+[SPN,TR]]:
    gc+='    case %s +y +z:\n      H.no_yes(GOAL, ok)\n'%p
S=S.replace('GOESCASES\n',gc).replace('BELTCASES\n',oth(TR,'GOAL')).replace('ENDCASES\n',oth(SPN,'GOAL'))
S=S.replace('STEPS',steps).replace('CONJ',conj(0)).replace('FEW',get(10))
for i,nme in enumerate(['GSI','GQO','GOP','GEN','GSB','GNE','GFD','GHO','GPE','GPO']): S=S.replace(nme,get(i))
S=S.replace('CLAIM',CLAIM).replace('GOAL',G3).replace(' RN,',' '+RN+',').replace('CTX',CTX).replace('CU,',CU+',').replace('CU)',CU+')')
S=S.replace('(DD,','('+D+',').replace(' DD,',' '+D+',').replace('UU',U).replace('TRK',TRK).replace('PART',PART)
open('last5.bend','w').write(S)
t=open('last1.bend').read()
add='import ./Final.bend as F\nimport ../Inventory.bend as I\nimport ./SharedSize.bend as S\nimport ./Yield.bend as Y\nimport ./PortFacts.bend as PF\nimport ./Place.bend as Pl\n'
if 'as Y' not in t:
    t=t.replace('import ./Timing.bend as T\n','import ./Timing.bend as T\n'+add); open('last1.bend','w').write(t)
