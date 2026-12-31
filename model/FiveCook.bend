import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./FiveBoard.bend as P
import ./FiveLanes.bend as Fb
import ./FiveMoves.bend as Fm
import ./FiveState.bend as F
import ./Game.bend as Game
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Oven.bend as Ov
import ./Stock.bend as St
import ./Timing.bend as T

# A smelter's update in the print with five smelters, in numbers: what it used and
# made, how far its craft is, and how many silicon went to its belt. Written by
# explore/three/gen/cook5.py from FourCook.bend of claude/bend2-four.

# One step nearer. The last step of a Float craft can take longer than counted.
def Down(t: M.Timing, +left: Nat, +l: Nat) -> Data:
  match t:
    case M.Nominal{}:
      {left == 1n+l : Nat}
    case M.Float{}:
      St.OneOf({left == 1n+l : Nat}, M.Both({left == 0n : Nat}, {l == 0n : Nat}))

# Why it stands still.
def No(+ready: Bool, +coal: Nat, +sand: Nat) -> Data:
  St.OneOf({ready == False{} : Bool}, St.OneOf(T.Le(coal, 0n), T.Le(sand, 1n)))

def Stays(+ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +q: U32, +d: Nat) -> Data:
  M.Both({d == 0n : Nat}, M.Both({a == coal : Nat}, M.Both({s == sand : Nat}, M.Both({l == left : Nat}, M.Both({sum == made : Nat}, M.Both({q == p : U32}, No(ready, coal, sand)))))))

def Steps(+t: M.Timing, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +q: U32, +d: Nat) -> Data:
  M.Both({d == 1n : Nat}, M.Both({a == coal : Nat}, M.Both({s == sand : Nat}, M.Both(Down(t, left, l), M.Both({sum == made : Nat}, M.Both({q == T.pace(t, p) : U32}, M.Both(T.Le(1n, coal), T.Le(2n, sand))))))))

def Ends(+t: M.Timing, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +q: U32, +d: Nat) -> Data:
  M.Both({d == 1n : Nat}, M.Both({coal == 1n+a : Nat}, M.Both({sand == 2n+s : Nat}, M.Both(M.Both({left == 0n : Nat}, {l == 39n : Nat}), M.Both({sum == 1n+made : Nat}, {q == T.pace(t, p) : U32})))))

# From coal, sand, made, left and p to a, s, l and q. sum: what is made now and what
# went to the belt. d: 1 if it worked.
def Did(+t: M.Timing, +ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, +a: Nat, +s: Nat, +sum: Nat, +l: Nat, +q: U32, +d: Nat) -> Data:
  St.OneOf(Stays(ready, coal, sand, made, left, p, a, s, sum, l, q, d),
    St.OneOf(Steps(t, coal, sand, made, left, p, a, s, sum, l, q, d), Ends(t, coal, sand, made, left, p, a, s, sum, l, q, d)))

def NoRoom(h: Fb.Hand) -> Data:
  match h:
    case Fb.Hand{t, l, b, k, +w, +z, todo, q}:
      Fb.Refused(Fm.src_side(w), Fm.my_lane(w, z))

# On the fifth tick nothing waits in it, or its belt let nothing in.
def Fired(+fire: Bool, +m: Nat, +n: Nat, +h: Fb.Hand) -> Data:
  St.OneOf({fire == False{} : Bool}, St.OneOf({m == 0n : Nat}, St.OneOf(T.Le(1n, n), NoRoom(h))))

# The belt took nothing, or an item went out, or nothing was made.
def Handed(+h: Fb.Hand, +made: Nat, +sum: Nat, +n: Nat) -> Data:
  St.OneOf({sum == made : Nat}, St.OneOf(T.Le(1n, n), NoRoom(h)))

def Baked(+h: Fb.Hand, +t: M.Timing, +ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, r: B.Moved) -> Data:
  match r:
    case B.Moved{B.Smelt{+a, +s, +m, +q, turn}, +w}:
      Sigma<&2, &2, Nat, +l => Sigma<&2, &2, Nat, +d => Sigma<&2, &2, Nat, +n =>
        M.Both(Did(t, ready, coal, sand, made, left, p, a, s, Nat.add(m, n), l, q, d), M.Both(Cr.Craft(t, l, q), M.Both(Handed(h, made, Nat.add(m, n), n), Fb.Gave(h, n, w))))>>>
    case o:
      Empty

def Cooks(+h: Fb.Hand, +t: M.Timing, +ready: Bool, +fire: Bool, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, r: B.Moved) -> Data:
  match r:
    case B.Moved{B.Smelt{+a, +s, +m, +q, turn}, +w}:
      Sigma<&2, &2, Nat, +l => Sigma<&2, &2, Nat, +d => Sigma<&2, &2, Nat, +n =>
        M.Both(Did(t, ready, coal, sand, made, left, p, a, s, Nat.add(m, n), l, q, d), M.Both(Cr.Craft(t, l, q), M.Both(Fired(fire, m, n, h), M.Both(Handed(h, made, Nat.add(m, n), n), Fb.Gave(h, n, w)))))>>>
    case o:
      Empty

# ---- The belt took nothing ----

def same_strip(+w: Fm.Src, +q: Fb.Gear, +s0: F.Strip, +s: F.Strip, +woke: Bool, h: Fb.Filled(q, w, 0n, s0, s, woke)) -> {s == s0 : F.Strip}:
  M.fst({s == s0 : F.Strip}, {woke == False{} : Bool}, h)

def stuck_go(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +w: Fm.Src, +z: F.Z, +todo: +List<Nat>, +q: Fb.Gear, +r: B.Work, g: Fb.GaveAt(b, w, z, todo, q, 0n, r),
  +no: Ov.Stuck(Ov.Oven{P.parts(t, l), k, Fm.src_at(w), P.near(l, Fm.src_at(w), Fm.src_base(w))}, r)) -> Fb.Refused(Fm.src_side(w), Fm.my_lane(w, z)):
  (wl, (+s, (+woke, (+g1, (+e, f))))) = g
  +no1 = {(%e : Mo.Nobody(P.near(l, Fm.src_at(w), Fm.src_base(w)), P.parts(t, l), B.cells_of(_), B.plain(Fm.src_at(w)), M.Silicon{})
    no) : Mo.Nobody(P.near(l, Fm.src_at(w), Fm.src_base(w)), P.parts(t, l), F.cells(b, Fb.put_on(w, s, g1, z)), B.plain(Fm.src_at(w)), M.Silicon{})}
  +x = {Fm.belt_full(w, t, l, b, Fb.put_on(w, s, g1, z), no1) : Fb.Refused(Fm.src_side(w), Fm.my_lane(w, Fb.put_on(w, s, g1, z)))}
  %same_strip(w, q, Fm.my_lane(w, z), s, woke, f) : Fb.Refused(Fm.src_side(w), _)
  %Fb.lane_put(w, s, g1, z) : Fb.Refused(Fm.src_side(w), _)
  x

def stuck_says(h: Fb.Hand, n: Nat, +r: B.Work, +g: Fb.Gave(h, n, r), +no: Ov.Stuck(Fb.oven_of(h), r)) -> St.OneOf(T.Le(1n, n), NoRoom(h)):
  match h n:
    case Fb.Hand{+t, +l, +b, +k, +w, +z, +todo, +q} 0n:
      Inr{stuck_go(t, l, b, k, w, z, todo, q, r, g, no)}
    case Fb.Hand{+t, +l, +b, +k, +w, +z, +todo, +q} 1n++m:
      Inl{A.zero_le(m)}

# ---- The craft ----

def down_of(t: M.Timing, r: Nat, +e: Cr.Exact(t, r)) -> Down(t, r, A.pred(r)):
  match t r:
    case M.Float{} 0n:
      Inr{({==}, {==})}
    case M.Float{} 1n+m:
      Inl{{==}}
    case M.Nominal{} 0n:
      Empty.absurd({0n == 1n+0n : Nat}, A.false_true(e))
    case M.Nominal{} 1n+m:
      {==}

def step_pair(+t: M.Timing, +ready: Bool, +c: Nat, +z: Nat, +made: Nat, +left: Nat, +p: U32, +q: U32, x: Cr.On(t, left, p, q)) ->
    M.Both(Did(t, ready, 1n+c, 2n+z, made, left, p, 1n+c, 2n+z, made, A.pred(left), q, 1n), Cr.Craft(t, A.pred(left), q)):
  (c1, (e, f)) = x
  (Inr{Inl{({==}, ({==}, ({==}, (down_of(t, left, f), ({==}, (e, (A.zero_le(c), A.zero_le(z))))))))}}, c1)

def end_pair(+t: M.Timing, +ready: Bool, +c: Nat, +z: Nat, +made: Nat, +left: Nat, +p: U32, +q: U32, x: Cr.Ended(t, left, p, q)) ->
    M.Both(Did(t, ready, 1n+c, 2n+z, made, left, p, c, z, 1n+made, 39n, q, 1n), Cr.Craft(t, 39n, q)):
  (e, (c1, f)) = x
  (Inr{Inr{({==}, ({==}, ({==}, ((e, {==}), ({==}, f)))))}}, c1)

def bake(+h: Fb.Hand, +t: M.Timing, +ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +w: B.Work, +sum: Nat, +l: Nat, +d: Nat, +n: Nat,
  +e: {sum == Nat.add(m, n) : Nat}, +ha: Handed(h, made, sum, n), x: M.Both(Did(t, ready, coal, sand, made, left, p, a, s, sum, l, q, d), Cr.Craft(t, l, q)), +g: Fb.Gave(h, n, w)) ->
    Baked(h, t, ready, coal, sand, made, left, p, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  (u, c) = x
  (l, (d, (n, ((%e : Did(t, ready, coal, sand, made, left, p, a, s, _, l, q, d)
    u), (c, ((%e : Handed(h, made, _, n)
      ha), g))))))

def Works(+h: Fb.Hand, +coal: Nat, +sand: Nat, +made: Nat, +p: U32, +gain: U32, +full: U32, +a: Nat, +s: Nat, +m: Nat, +q: U32, +w: B.Work) -> Type:
  Ov.Works(~Fb.Hand, ~h => n => w => Fb.Gave(h, n, w), ~h => Fb.oven_of(h), h, coal, sand, made, p, gain, full, a, s, m, q, w)

def plus_one(+m: Nat, +made: Nat, +e: {m == made : Nat}) -> {1n+made == Nat.add(m, 1n) : Nat}:
  %Equal.sym(Nat, m, made, e) : {1n+made == Nat.add(_, 1n) : Nat}
  A.add_comm(1n, made)

def plus_none(+m: Nat, +x: Nat, +e: {m == x : Nat}) -> {x == Nat.add(m, 0n) : Nat}:
  %e : {_ == Nat.add(m, 0n) : Nat}
  Equal.sym(Nat, Nat.add(m, 0n), m, A.add_zero(m))

def kept_go(+h: Fb.Hand, +t: M.Timing, +ready: Bool, +c: Nat, +z: Nat, +made: Nat, +left: Nat, +p: U32, +m: Nat, +q: U32, +turn: Nat, +w: B.Work,
  +x: M.Both(Did(t, ready, 1n+c, 2n+z, made, left, p, c, z, 1n+made, 39n, q, 1n), Cr.Craft(t, 39n, q)),
  k: ({m == made : Nat} & Fb.Gave(h, 1n, w)) | ({m == 1n+made : Nat} & (Fb.Gave(h, 0n, w) & Ov.Stuck(Fb.oven_of(h), w)))) -> Baked(h, t, ready, 1n+c, 2n+z, made, left, p, B.Moved{B.Smelt{c, z, m, q, turn}, w}):
  match k:
    case Inl{y}:
      (+e, g) = y
      bake(h, t, ready, 1n+c, 2n+z, made, left, p, c, z, m, q, turn, w, 1n+made, 39n, 1n, 1n, plus_one(m, made, e), Inr{Inl{{==}}}, x, g)
    case Inr{y}:
      (+e, y1) = y
      (+g, no) = y1
      bake(h, t, ready, 1n+c, 2n+z, made, left, p, c, z, m, q, turn, w, 1n+made, 39n, 1n, 0n, plus_none(m, 1n+made, e), Inr{stuck_says(h, 0n, w, g, no)}, x, g)

def works_go(+h: Fb.Hand, +t: M.Timing, +ready: Bool, coal: Nat, sand: Nat, +made: Nat, +left: Nat, +p: U32, +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +w: B.Work, +cr: Cr.Craft(t, left, p),
  x: Works(h, coal, sand, made, p, Cr.gain(t), Cr.full(t), a, s, m, q, w)) -> Baked(h, t, ready, coal, sand, made, left, p, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  match coal sand x:
    case 0n +z x:
      Empty.absurd(Baked(h, t, ready, 0n, z, made, left, p, B.Moved{B.Smelt{a, s, m, q, turn}, w}), x)
    case 1n++c 0n x:
      Empty.absurd(Baked(h, t, ready, 1n+c, 0n, made, left, p, B.Moved{B.Smelt{a, s, m, q, turn}, w}), x)
    case 1n++c 1n x:
      Empty.absurd(Baked(h, t, ready, 1n+c, 1n, made, left, p, B.Moved{B.Smelt{a, s, m, q, turn}, w}), x)
    case 1n++c 2n++z Inl{y}:
      (+en, (+ea, (+es, (+em, (+eq, g))))) = y
      %Equal.sym(Nat, a, 1n+c, ea) : Baked(h, t, ready, 1n+c, 2n+z, made, left, p, B.Moved{B.Smelt{_, s, m, q, turn}, w})
      %Equal.sym(Nat, s, 2n+z, es) : Baked(h, t, ready, 1n+c, 2n+z, made, left, p, B.Moved{B.Smelt{1n+c, _, m, q, turn}, w})
      %Equal.sym(U32, q, M.within(M.rounded((p + Cr.gain(t) : U32))), eq) : Baked(h, t, ready, 1n+c, 2n+z, made, left, p, B.Moved{B.Smelt{1n+c, 2n+z, m, _, turn}, w})
      bake(h, t, ready, 1n+c, 2n+z, made, left, p, 1n+c, 2n+z, m, M.within(M.rounded((p + Cr.gain(t) : U32))), turn, w, made, A.pred(left), 1n, 0n, plus_none(m, made, em), Inl{{==}},
        step_pair(t, ready, c, z, made, left, p, M.within(M.rounded((p + Cr.gain(t) : U32))), Cr.craft_on(t, left, p, cr, en)), g)
    case 1n++c 2n++z Inr{y}:
      (+en, (+ea, (+es, (+eq, k)))) = y
      %Equal.sym(Nat, a, c, ea) : Baked(h, t, ready, 1n+c, 2n+z, made, left, p, B.Moved{B.Smelt{_, s, m, q, turn}, w})
      %Equal.sym(Nat, s, z, es) : Baked(h, t, ready, 1n+c, 2n+z, made, left, p, B.Moved{B.Smelt{c, _, m, q, turn}, w})
      %Equal.sym(U32, q, M.within((M.rounded((p + Cr.gain(t) : U32)) - Cr.full(t) : U32)), eq) : Baked(h, t, ready, 1n+c, 2n+z, made, left, p, B.Moved{B.Smelt{c, z, m, _, turn}, w})
      kept_go(h, t, ready, c, z, made, left, p, m, M.within((M.rounded((p + Cr.gain(t) : U32)) - Cr.full(t) : U32)), turn, w,
        end_pair(t, ready, c, z, made, left, p, M.within((M.rounded((p + Cr.gain(t) : U32)) - Cr.full(t) : U32)), Cr.craft_over(t, left, p, cr, en)), k)

def no_of(+ready: Bool, +coal: Nat, +sand: Nat, x: Ov.Lacks(ready, coal, sand)) -> No(ready, coal, sand):
  match x:
    case Inl{h}:
      Inl{h}
    case Inr{Inl{h}}:
      Inr{Inl{h}}
    case Inr{Inr{h}}:
      Inr{Inr{h}}

def Cooked(+h: Fb.Hand, +t: M.Timing, +ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +p: U32, +r: B.Moved) -> Type:
  Ov.Cooked(~Fb.Hand, ~h => n => w => Fb.Gave(h, n, w), ~h => Fb.oven_of(h), h, ready, coal, sand, made, p, Cr.gain(t), Cr.full(t), r)

def baked_go(+h: Fb.Hand, +t: M.Timing, +ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, +a: Nat, +s: Nat, +m: Nat, +q: U32, +turn: Nat, +w: B.Work, +cr: Cr.Craft(t, left, p),
  x: Cooked(h, t, ready, coal, sand, made, p, B.Moved{B.Smelt{a, s, m, q, turn}, w})) -> Baked(h, t, ready, coal, sand, made, left, p, B.Moved{B.Smelt{a, s, m, q, turn}, w}):
  match x:
    case Inl{y}:
      (lk, (+ea, (+es, (+em, (+eq, g))))) = y
      bake(h, t, ready, coal, sand, made, left, p, a, s, m, q, turn, w, m, left, 0n, 0n, plus_none(m, m, {==}), Inl{em},
        (Inl{({==}, (ea, (es, ({==}, (em, (eq, no_of(ready, coal, sand, lk)))))))}, (%Equal.sym(U32, q, p, eq) : Cr.Craft(t, left, _)
          cr)), g)
    case Inr{y}:
      works_go(h, t, ready, coal, sand, made, left, p, a, s, m, q, turn, w, cr, y)

def baked(+h: Fb.Hand, +t: M.Timing, +ready: Bool, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, r: B.Moved, +cr: Cr.Craft(t, left, p), x: Cooked(h, t, ready, coal, sand, made, p, r)) ->
    Baked(h, t, ready, coal, sand, made, left, p, r):
  match r:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w}:
      baked_go(h, t, ready, coal, sand, made, left, p, a, s, m, q, turn, w, cr, x)
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w}:
      Empty.absurd(Baked(h, t, ready, coal, sand, made, left, p, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w}), x)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w}:
      Empty.absurd(Baked(h, t, ready, coal, sand, made, left, p, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w}), x)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w}:
      Empty.absurd(Baked(h, t, ready, coal, sand, made, left, p, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w}), x)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w}:
      Empty.absurd(Baked(h, t, ready, coal, sand, made, left, p, B.Moved{B.Flips{q0, q1, q2, q3}, w}), x)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w}:
      Empty.absurd(Baked(h, t, ready, coal, sand, made, left, p, B.Moved{B.Lift{q0, q1, q2}, w}), x)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w}:
      Empty.absurd(Baked(h, t, ready, coal, sand, made, left, p, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w}), x)
    case B.Moved{B.Still{}, +w}:
      Empty.absurd(Baked(h, t, ready, coal, sand, made, left, p, B.Moved{B.Still{}, w}), x)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w}:
      Empty.absurd(Baked(h, t, ready, coal, sand, made, left, p, B.Moved{B.Belt{q0, q1, q2}, w}), x)

# ---- The fifth tick ----

def Timed(+h: Fb.Hand, +fire: Bool, +a: Nat, +s: Nat, +m: Nat, +q: U32, +n: Nat, +r: B.Moved) -> Type:
  Ov.Timed(~Fb.Hand, ~h => n => w => Fb.Gave(h, n, w), ~h => Fb.oven_of(h), h, fire, a, s, m, q, n, r)

def Offers(+h: Fb.Hand, fire: Bool, made: Nat, +n: Nat, +m: Nat, +w: B.Work) -> Type:
  Ov.Offers(~Fb.Hand, ~h => n => w => Fb.Gave(h, n, w), ~h => Fb.oven_of(h), h, fire, made, n, m, w)

# m waited and n had gone; now mm wait and nn have gone.
def Paid(+h: Fb.Hand, +fire: Bool, +m: Nat, +n: Nat, +mm: Nat, +w: B.Work) -> Data:
  Sigma<&2, &2, Nat, +nn => M.Both(M.Both({Nat.add(m, n) == Nat.add(mm, nn) : Nat}, T.Le(n, nn)), M.Both(Fired(fire, mm, nn, h), Fb.Gave(h, nn, w)))>

def calm_fired(+fire: Bool, +mm: Nat, +n: Nat, +r: Fb.Hand, f: St.OneOf({fire == False{} : Bool}, {mm == 0n : Nat})) -> Fired(fire, mm, n, r):
  match f:
    case Inl{x}:
      Inl{x}
    case Inr{x}:
      Inr{Inl{x}}

def paid_some(+h: Fb.Hand, +k: Nat, +n: Nat, +mm: Nat, +w: B.Work,
  x: ({mm == k : Nat} & Fb.Gave(h, 1n+n, w)) | ({mm == 1n+k : Nat} & (Fb.Gave(h, n, w) & Ov.Stuck(Fb.oven_of(h), w)))) -> Paid(h, True{}, 1n+k, n, mm, w):
  match x:
    case Inl{y}:
      (+e, g) = y
      (1n+n, (((%Equal.sym(Nat, mm, k, e) : {Nat.add(1n+k, n) == Nat.add(_, 1n+n) : Nat}
        Equal.sym(Nat, Nat.add(k, 1n+n), 1n+Nat.add(k, n), A.add_succ(k, n))), A.le_succ(n)), (Inr{Inr{Inl{A.zero_le(n)}}}, g)))
    case Inr{y}:
      (+e, y1) = y
      (+g, no) = y1
      (n, (((%Equal.sym(Nat, mm, 1n+k, e) : {Nat.add(1n+k, n) == Nat.add(_, n) : Nat}
        {==}), A.le_refl(n)), (Inr{Inr{stuck_says(h, n, w, g, no)}}, g)))

def calm(+h: Fb.Hand, +m: Nat, +n: Nat, +mm: Nat, +w: B.Work, +fire: Bool, +e: {mm == m : Nat}, +f: St.OneOf({fire == False{} : Bool}, {mm == 0n : Nat}), +g: Fb.Gave(h, n, w)) -> Paid(h, fire, m, n, mm, w):
  (n, (((%e : {Nat.add(_, n) == Nat.add(mm, n) : Nat}
    {==}), A.le_refl(n)), (calm_fired(fire, mm, n, h, f), g)))

def paid(+h: Fb.Hand, fire: Bool, m: Nat, +n: Nat, +mm: Nat, +w: B.Work, x: Offers(h, fire, m, n, mm, w)) -> Paid(h, fire, m, n, mm, w):
  match fire m x:
    case False{} +m y:
      (+e, g) = y
      calm(h, m, n, mm, w, False{}, e, Inl{{==}}, g)
    case True{} 0n y:
      (+e, g) = y
      calm(h, 0n, n, mm, w, True{}, e, Inr{e}, g)
    case True{} 1n++k y:
      paid_some(h, k, n, mm, w, y)

def handed_on(+h: Fb.Hand, +made: Nat, +sum: Nat, +n: Nat, +nn: Nat, +le: T.Le(n, nn), x: Handed(h, made, sum, n)) -> Handed(h, made, sum, nn):
  match x:
    case Inl{e}:
      Inl{e}
    case Inr{Inl{e}}:
      Inr{Inl{A.le_trans(1n, n, nn, e, le)}}
    case Inr{Inr{e}}:
      Inr{Inr{e}}

def cooks_put(+h: Fb.Hand, +t: M.Timing, +ready: Bool, +fire: Bool, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, +a: Nat, +s: Nat, +m: Nat, +q: U32, +l: Nat, +d: Nat, +n: Nat, +mm: Nat, +turn: Nat, +w: B.Work,
  +u: Did(t, ready, coal, sand, made, left, p, a, s, Nat.add(m, n), l, q, d), +c: Cr.Craft(t, l, q), +ha: Handed(h, made, Nat.add(m, n), n), x: Paid(h, fire, m, n, mm, w)) ->
    Cooks(h, t, ready, fire, coal, sand, made, left, p, B.Moved{B.Smelt{a, s, mm, q, turn}, w}):
  (+nn, (+el, (f, g))) = x
  +e = {M.fst({Nat.add(m, n) == Nat.add(mm, nn) : Nat}, T.Le(n, nn), el) : {Nat.add(m, n) == Nat.add(mm, nn) : Nat}}
  +le = {M.snd({Nat.add(m, n) == Nat.add(mm, nn) : Nat}, T.Le(n, nn), el) : T.Le(n, nn)}
  (l, (d, (nn, ((%e : Did(t, ready, coal, sand, made, left, p, a, s, _, l, q, d)
    u), (c, (f, ((%e : Handed(h, made, _, nn)
      handed_on(h, made, Nat.add(m, n), n, nn, le, ha)), g)))))))

def timed_go(+h: Fb.Hand, +t: M.Timing, +ready: Bool, +fire: Bool, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, +a: Nat, +s: Nat, +m: Nat, +q: U32, +l: Nat, +d: Nat, +n: Nat, r: B.Moved,
  +u: Did(t, ready, coal, sand, made, left, p, a, s, Nat.add(m, n), l, q, d), +c: Cr.Craft(t, l, q), +ha: Handed(h, made, Nat.add(m, n), n), x: Timed(h, fire, a, s, m, q, n, r)) -> Cooks(h, t, ready, fire, coal, sand, made, left, p, r):
  match r:
    case B.Moved{B.Smelt{+aa, +ss, +mm, +qq, +turn}, +w}:
      (+ea, (+es, (+eq, f))) = x
      %Equal.sym(Nat, aa, a, ea) : Cooks(h, t, ready, fire, coal, sand, made, left, p, B.Moved{B.Smelt{_, ss, mm, qq, turn}, w})
      %Equal.sym(Nat, ss, s, es) : Cooks(h, t, ready, fire, coal, sand, made, left, p, B.Moved{B.Smelt{a, _, mm, qq, turn}, w})
      %Equal.sym(U32, qq, q, eq) : Cooks(h, t, ready, fire, coal, sand, made, left, p, B.Moved{B.Smelt{a, s, mm, _, turn}, w})
      cooks_put(h, t, ready, fire, coal, sand, made, left, p, a, s, m, q, l, d, n, mm, turn, w, u, c, ha, paid(h, fire, m, n, mm, w, f))
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w}:
      Empty.absurd(Cooks(h, t, ready, fire, coal, sand, made, left, p, B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w}), x)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w}:
      Empty.absurd(Cooks(h, t, ready, fire, coal, sand, made, left, p, B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w}), x)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w}:
      Empty.absurd(Cooks(h, t, ready, fire, coal, sand, made, left, p, B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w}), x)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w}:
      Empty.absurd(Cooks(h, t, ready, fire, coal, sand, made, left, p, B.Moved{B.Flips{q0, q1, q2, q3}, w}), x)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w}:
      Empty.absurd(Cooks(h, t, ready, fire, coal, sand, made, left, p, B.Moved{B.Lift{q0, q1, q2}, w}), x)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w}:
      Empty.absurd(Cooks(h, t, ready, fire, coal, sand, made, left, p, B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w}), x)
    case B.Moved{B.Still{}, +w}:
      Empty.absurd(Cooks(h, t, ready, fire, coal, sand, made, left, p, B.Moved{B.Still{}, w}), x)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w}:
      Empty.absurd(Cooks(h, t, ready, fire, coal, sand, made, left, p, B.Moved{B.Belt{q0, q1, q2}, w}), x)

def dumps(+h: Fb.Hand, +t: M.Timing, +ready: Bool, +fire: Bool, +coal: Nat, +sand: Nat, +made: Nat, +left: Nat, +p: U32, r: B.Moved, x: Baked(h, t, ready, coal, sand, made, left, p, r)) ->
    Cooks(h, t, ready, fire, coal, sand, made, left, p, B.dump(fire, Ov.parts_of(Fb.oven_of(h)), Ov.tick_of(Fb.oven_of(h)), Ov.me_of(Fb.oven_of(h)), Ov.near_of(Fb.oven_of(h)), r)):
  match r:
    case B.Moved{B.Smelt{+a, +s, +m, +q, +turn}, +w}:
      (+l, (+d, (+n, (+u, (+c, (+ha, g)))))) = x
      timed_go(h, t, ready, fire, coal, sand, made, left, p, a, s, m, q, l, d, n, B.dump(fire, Ov.parts_of(Fb.oven_of(h)), Ov.tick_of(Fb.oven_of(h)), Ov.me_of(Fb.oven_of(h)), Ov.near_of(Fb.oven_of(h)), B.Moved{B.Smelt{a, s, m, q, turn}, w}), u, c, ha,
        Ov.dump_is(~Fb.Hand, ~h => n => w => Fb.Gave(h, n, w), ~h => Fb.oven_of(h), ~+h => +n => +w => +g => Fb.gave_valves(h, n, w, g), ~+h => +n => +w => +v => +g => x => Fb.gave_pass(h, n, w, v, g, x), h, fire, a, s, m, q, turn, n, w, g))
    case B.Moved{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}, +w}:
      Empty.absurd(Cooks(h, t, ready, fire, coal, sand, made, left, p, B.dump(fire, Ov.parts_of(Fb.oven_of(h)), Ov.tick_of(Fb.oven_of(h)), Ov.me_of(Fb.oven_of(h)), Ov.near_of(Fb.oven_of(h)), B.Moved{B.Held{q0, q1, q2, q3, q4, q5, q6}, w})), x)
    case B.Moved{B.Lanes{+q0, +q1, +q2, +q3, +q4}, +w}:
      Empty.absurd(Cooks(h, t, ready, fire, coal, sand, made, left, p, B.dump(fire, Ov.parts_of(Fb.oven_of(h)), Ov.tick_of(Fb.oven_of(h)), Ov.me_of(Fb.oven_of(h)), Ov.near_of(Fb.oven_of(h)), B.Moved{B.Lanes{q0, q1, q2, q3, q4}, w})), x)
    case B.Moved{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}, +w}:
      Empty.absurd(Cooks(h, t, ready, fire, coal, sand, made, left, p, B.dump(fire, Ov.parts_of(Fb.oven_of(h)), Ov.tick_of(Fb.oven_of(h)), Ov.me_of(Fb.oven_of(h)), Ov.near_of(Fb.oven_of(h)), B.Moved{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w})), x)
    case B.Moved{B.Flips{+q0, +q1, +q2, +q3}, +w}:
      Empty.absurd(Cooks(h, t, ready, fire, coal, sand, made, left, p, B.dump(fire, Ov.parts_of(Fb.oven_of(h)), Ov.tick_of(Fb.oven_of(h)), Ov.me_of(Fb.oven_of(h)), Ov.near_of(Fb.oven_of(h)), B.Moved{B.Flips{q0, q1, q2, q3}, w})), x)
    case B.Moved{B.Lift{+q0, +q1, +q2}, +w}:
      Empty.absurd(Cooks(h, t, ready, fire, coal, sand, made, left, p, B.dump(fire, Ov.parts_of(Fb.oven_of(h)), Ov.tick_of(Fb.oven_of(h)), Ov.me_of(Fb.oven_of(h)), Ov.near_of(Fb.oven_of(h)), B.Moved{B.Lift{q0, q1, q2}, w})), x)
    case B.Moved{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}, +w}:
      Empty.absurd(Cooks(h, t, ready, fire, coal, sand, made, left, p, B.dump(fire, Ov.parts_of(Fb.oven_of(h)), Ov.tick_of(Fb.oven_of(h)), Ov.me_of(Fb.oven_of(h)), Ov.near_of(Fb.oven_of(h)), B.Moved{B.Tray{q0, q1, q2, q3, q4, q5}, w})), x)
    case B.Moved{B.Still{}, +w}:
      Empty.absurd(Cooks(h, t, ready, fire, coal, sand, made, left, p, B.dump(fire, Ov.parts_of(Fb.oven_of(h)), Ov.tick_of(Fb.oven_of(h)), Ov.me_of(Fb.oven_of(h)), Ov.near_of(Fb.oven_of(h)), B.Moved{B.Still{}, w})), x)
    case B.Moved{B.Belt{+q0, +q1, +q2}, +w}:
      Empty.absurd(Cooks(h, t, ready, fire, coal, sand, made, left, p, B.dump(fire, Ov.parts_of(Fb.oven_of(h)), Ov.tick_of(Fb.oven_of(h)), Ov.me_of(Fb.oven_of(h)), Ov.near_of(Fb.oven_of(h)), B.Moved{B.Belt{q0, q1, q2}, w})), x)

# A whole update of the smelter.
law cooks_is:
  for +h: Fb.Hand
  for +t: M.Timing
  for +ready: Bool
  for +fire: Bool
  for +coal: Nat
  for +sand: Nat
  for +made: Nat
  for +left: Nat
  for +p: U32
  for +turn: Nat
  for +w: B.Work
  for +cr: Cr.Craft(t, left, p)
  for +g: Fb.Gave(h, 0n, w)
  Cooks(h, t, ready, fire, coal, sand, made, left, p, B.dump(fire, Ov.parts_of(Fb.oven_of(h)), Ov.tick_of(Fb.oven_of(h)), Ov.me_of(Fb.oven_of(h)), Ov.near_of(Fb.oven_of(h)),
    B.cook(ready, coal, sand, made, p, turn, Cr.gain(t), Cr.full(t), Ov.parts_of(Fb.oven_of(h)), Ov.tick_of(Fb.oven_of(h)), Ov.me_of(Fb.oven_of(h)), Ov.near_of(Fb.oven_of(h)), w)))

def cooks_is(h, t, ready, fire, coal, sand, made, left, p, turn, w, cr, g):
  dumps(h, t, ready, fire, coal, sand, made, left, p, B.cook(ready, coal, sand, made, p, turn, Cr.gain(t), Cr.full(t), Ov.parts_of(Fb.oven_of(h)), Ov.tick_of(Fb.oven_of(h)), Ov.me_of(Fb.oven_of(h)), Ov.near_of(Fb.oven_of(h)), w),
    baked(h, t, ready, coal, sand, made, left, p, B.cook(ready, coal, sand, made, p, turn, Cr.gain(t), Cr.full(t), Ov.parts_of(Fb.oven_of(h)), Ov.tick_of(Fb.oven_of(h)), Ov.me_of(Fb.oven_of(h)), Ov.near_of(Fb.oven_of(h)), w), cr,
      Ov.cook_is(~Fb.Hand, ~h => n => w => Fb.Gave(h, n, w), ~h => Fb.oven_of(h), ~+h => +n => +w => +g => Fb.gave_valves(h, n, w, g), ~+h => +n => +w => +v => +g => x => Fb.gave_pass(h, n, w, v, g, x), h, ready, coal, sand, made, p, Cr.gain(t), Cr.full(t), turn, w, g)))
