import Base
import ../Inventory.bend as I
import ./Game.bend as Game
import ./Machine.bend as M
import ./Repeat.bend as Rep
import ./Arith.bend as A
import ./Rate.bend as Rate
import ./Ports.bend as P
import ./Service.bend as Service
import ./Blocks.bend as B
import ./Timing.bend as T
import ./Law.bend as L

# The machine of all blocks never outgrows a fixed room, and never runs out of fuel.
#
# Every number and list of a state is bounded, and a tick keeps the bounds (step_ok), whether or
# not the design can be placed. So every run repeats (job_cycle), and it is decided for every design
# and every job, with no third answer, whether it delivers a request (decide, decide_job).

# ---- Sums, compared by their coefficients ----

type Lin is Data:
  K{c: Nat}
  V{i: Nat}
  P{a: Lin, b: Lin}
  T{c: Nat, a: Lin}

def at(env: +List<Nat>, i: Nat) -> Nat:
  match env i:
    case Nil{} i:
      0n
    case Con{x, r} 0n:
      x
    case Con{x, r} 1n+j:
      at(r, j)

def val(e: Lin, +env: +List<Nat>) -> Nat:
  match e:
    case K{c}:
      c
    case V{i}:
      at(env, i)
    case P{a, b}:
      Nat.add(val(a, env), val(b, env))
    case T{c, a}:
      Nat.mul(c, val(a, env))

def unit(i: Nat) -> +List<Nat>:
  match i:
    case 0n:
      [1n]
    case 1n+j:
      0n <> unit(j)

def vadd(v: +List<Nat>, w: +List<Nat>) -> +List<Nat>:
  match v w:
    case Nil{} w:
      w
    case Con{a, r} Nil{}:
      a <> r
    case Con{a, r} Con{b, s}:
      Nat.add(a, b) <> vadd(r, s)

def vscale(v: +List<Nat>, +c: Nat) -> +List<Nat>:
  match v:
    case Nil{}:
      Nil{}
    case Con{+a, r}:
      Nat.mul(c, a) <> vscale(r, c)

def cf(e: Lin) -> +List<Nat>:
  match e:
    case K{c}:
      [c]
    case V{i}:
      0n <> unit(i)
    case P{a, b}:
      vadd(cf(a), cf(b))
    case T{c, a}:
      vscale(cf(a), c)

def dot(v: +List<Nat>, env: +List<Nat>) -> Nat:
  match v env:
    case Nil{} env:
      0n
    case Con{a, r} Nil{}:
      0n
    case Con{a, r} Con{+x, s}:
      Nat.add(Nat.mul(a, x), dot(r, s))

def all_zero(v: +List<Nat>) -> Bool:
  match v:
    case Nil{}:
      True{}
    case Con{a, r}:
      Nat.is_eq(a, 0n) && all_zero(r)

def leq(v: +List<Nat>, w: +List<Nat>) -> Bool:
  match v w:
    case Nil{} w:
      True{}
    case Con{a, r} Nil{}:
      Nat.is_eq(a, 0n) && all_zero(r)
    case Con{a, r} Con{b, s}:
      Nat.is_le(a, b) && leq(r, s)

def dot_unit(i: Nat, env: +List<Nat>) -> {at(env, i) == dot(unit(i), env) : Nat}:
  match i env:
    case 0n Nil{}:
      {==}
    case 0n Con{+x, r}:
      %A.add_zero(x) : {_ == Nat.add(Nat.add(x, 0n), 0n) : Nat}
      %A.add_zero(Nat.add(x, 0n)) : {_ == Nat.add(Nat.add(x, 0n), 0n) : Nat}
      {==}
    case 1n+j Nil{}:
      {==}
    case 1n+j Con{x, r}:
      dot_unit(j, r)

def swap4(+a: Nat, +b: Nat, +c: Nat, +d: Nat) ->
    {Nat.add(Nat.add(a, b), Nat.add(c, d)) == Nat.add(Nat.add(a, c), Nat.add(b, d)) : Nat}:
  %Equal.sym(Nat, Nat.add(Nat.add(a, b), Nat.add(c, d)), Nat.add(a, Nat.add(b, Nat.add(c, d))),
    A.add_assoc(a, b, Nat.add(c, d))) : {_ == Nat.add(Nat.add(a, c), Nat.add(b, d)) : Nat}
  %Equal.sym(Nat, Nat.add(Nat.add(a, c), Nat.add(b, d)), Nat.add(a, Nat.add(c, Nat.add(b, d))),
    A.add_assoc(a, c, Nat.add(b, d))) : {Nat.add(a, Nat.add(b, Nat.add(c, d))) == _ : Nat}
  Equal.cong(Nat, Nat, x => Nat.add(a, x), Nat.add(b, Nat.add(c, d)), Nat.add(c, Nat.add(b, d)),
    A.add_left_comm(b, c, d))

def dot_add(v: +List<Nat>, w: +List<Nat>, +env: +List<Nat>) ->
    {Nat.add(dot(v, env), dot(w, env)) == dot(vadd(v, w), env) : Nat}:
  match v w env:
    case Nil{} w env:
      {==}
    case Con{+a, +r} Nil{} env:
      A.add_zero(dot(a <> r, env))
    case Con{a, r} Con{b, s} Nil{}:
      {==}
    case Con{+a, +r} Con{+b, +s} Con{+x, +t}:
      %Equal.sym(Nat, Nat.mul(Nat.add(a, b), x), Nat.add(Nat.mul(a, x), Nat.mul(b, x)), A.add_mul(a, b, x)) :
        {Nat.add(Nat.add(Nat.mul(a, x), dot(r, t)), Nat.add(Nat.mul(b, x), dot(s, t))) ==
          Nat.add(_, dot(vadd(r, s), t)) : Nat}
      %dot_add(r, s, t) :
        {Nat.add(Nat.add(Nat.mul(a, x), dot(r, t)), Nat.add(Nat.mul(b, x), dot(s, t))) ==
          Nat.add(Nat.add(Nat.mul(a, x), Nat.mul(b, x)), _) : Nat}
      swap4(Nat.mul(a, x), dot(r, t), Nat.mul(b, x), dot(s, t))

def dot_scale(v: +List<Nat>, +c: Nat, +env: +List<Nat>) ->
    {Nat.mul(c, dot(v, env)) == dot(vscale(v, c), env) : Nat}:
  match v env:
    case Nil{} env:
      A.mul_zero(c)
    case Con{a, r} Nil{}:
      A.mul_zero(c)
    case Con{+a, +r} Con{+x, +t}:
      %Equal.sym(Nat, Nat.mul(c, Nat.add(Nat.mul(a, x), dot(r, t))),
        Nat.add(Nat.mul(c, Nat.mul(a, x)), Nat.mul(c, dot(r, t))), A.mul_add(c, Nat.mul(a, x), dot(r, t))) :
        {_ == Nat.add(Nat.mul(Nat.mul(c, a), x), dot(vscale(r, c), t)) : Nat}
      %dot_scale(r, c, t) :
        {Nat.add(Nat.mul(c, Nat.mul(a, x)), Nat.mul(c, dot(r, t))) == Nat.add(Nat.mul(Nat.mul(c, a), x), _) : Nat}
      %A.mul_assoc(c, a, x) :
        {Nat.add(_, Nat.mul(c, dot(r, t))) == Nat.add(Nat.mul(Nat.mul(c, a), x), Nat.mul(c, dot(r, t))) : Nat}
      {==}

def val_dot(e: Lin, +env: +List<Nat>) -> {val(e, env) == dot(cf(e), 1n <> env) : Nat}:
  match e:
    case K{+c}:
      %Equal.sym(Nat, Nat.mul(c, 1n), c, A.mul_one(c)) : {c == Nat.add(_, 0n) : Nat}
      Equal.sym(Nat, Nat.add(c, 0n), c, A.add_zero(c))
    case V{i}:
      dot_unit(i, env)
    case P{+a, +b}:
      %dot_add(cf(a), cf(b), 1n <> env) : {Nat.add(val(a, env), val(b, env)) == _ : Nat}
      %val_dot(a, env) : {Nat.add(val(a, env), val(b, env)) == Nat.add(_, dot(cf(b), 1n <> env)) : Nat}
      %val_dot(b, env) : {Nat.add(val(a, env), val(b, env)) == Nat.add(val(a, env), _) : Nat}
      {==}
    case T{+c, +a}:
      %dot_scale(cf(a), c, 1n <> env) : {Nat.mul(c, val(a, env)) == _ : Nat}
      %val_dot(a, env) : {Nat.mul(c, val(a, env)) == Nat.mul(c, _) : Nat}
      {==}

def zero_mul(+a: Nat, +x: Nat, e: M.Yes(Nat.is_eq(a, 0n))) -> I.covers(Nat.mul(a, x), 0n):
  %Equal.sym(Nat, a, 0n, A.eq_of_is_eq(a, 0n, e)) : I.covers(Nat.mul(_, x), 0n)
  Unit{}

def zero_dot(v: +List<Nat>, env: +List<Nat>, +e: M.Yes(all_zero(v))) -> I.covers(dot(v, env), 0n):
  match v env:
    case Nil{} env:
      Unit{}
    case Con{a, r} Nil{}:
      Unit{}
    case Con{+a, +r} Con{+x, +t}:
      I.combine(Nat.mul(a, x), 0n, dot(r, t), 0n, zero_mul(a, x, M.left(Nat.is_eq(a, 0n), all_zero(r), e)),
        zero_dot(r, t, M.right(Nat.is_eq(a, 0n), all_zero(r), e)))

def dot_mono(v: +List<Nat>, w: +List<Nat>, env: +List<Nat>, +e: M.Yes(leq(v, w))) ->
    I.covers(dot(v, env), dot(w, env)):
  match v w env:
    case Nil{} w env:
      Unit{}
    case Con{+a, +r} Nil{} +env:
      zero_dot(a <> r, env, e)
    case Con{a, r} Con{b, s} Nil{}:
      Unit{}
    case Con{+a, +r} Con{+b, +s} Con{+x, +t}:
      I.combine(Nat.mul(a, x), Nat.mul(b, x), dot(r, t), dot(s, t),
        A.covers_of_le(Nat.mul(a, x), Nat.mul(b, x), A.mul_le_mul_r(a, b, x, M.left(Nat.is_le(a, b), leq(r, s), e))),
        dot_mono(r, s, t, M.right(Nat.is_le(a, b), leq(r, s), e)))

# l <= r whatever the atoms are, if every coefficient of l is at most that of r.
def lin(+env: +List<Nat>, +l: Lin, +r: Lin, ok: M.Yes(leq(cf(l), cf(r)))) -> I.covers(val(l, env), val(r, env)):
  %Equal.sym(Nat, val(l, env), dot(cf(l), 1n <> env), val_dot(l, env)) : I.covers(_, val(r, env))
  %Equal.sym(Nat, val(r, env), dot(cf(r), 1n <> env), val_dot(r, env)) : I.covers(dot(cf(l), 1n <> env), _)
  dot_mono(cf(l), cf(r), 1n <> env, ok)

def cancel_r(+c: Nat, +a: Nat, +b: Nat, x: I.covers(Nat.add(a, c), Nat.add(b, c))) -> I.covers(a, b):
  match c:
    case 0n:
      %A.add_zero(a) : I.covers(_, b)
      %A.add_zero(b) : I.covers(Nat.add(a, 0n), _)
      x
    case 1n++p:
      cancel_r(p, a, b,
        (%A.add_succ(a, p) : I.covers(_, 1n+Nat.add(b, p));
         %A.add_succ(b, p) : I.covers(Nat.add(a, 1n+p), _);
         x))

# The same with something known: hl <= hr.
def lin1(+env: +List<Nat>, +hl: Lin, +hr: Lin, +l: Lin, +r: Lin, ok: M.Yes(leq(cf(P{l, hr}), cf(P{r, hl}))),
  h: I.covers(val(hl, env), val(hr, env))) -> I.covers(val(l, env), val(r, env)):
  cancel_r(val(hr, env), val(l, env), val(r, env),
    Rep.le_trans(Nat.add(val(l, env), val(hr, env)), Nat.add(val(r, env), val(hl, env)),
      Nat.add(val(r, env), val(hr, env)), lin(env, P{l, hr}, P{r, hl}, ok),
      I.combine(val(r, env), val(r, env), val(hl, env), val(hr, env), Rep.le_refl(val(r, env)), h)))

# ---- What a cell of a print of n blocks holds at most ----
# l: how many neighbours an unloader has at most.

def Ages(+cap: Nat, q: +List<B.Parcel>) -> Data:
  match q:
    case Nil{}:
      Unit
    case Con{B.Parcel{item, age}, r}:
      M.Both(I.covers(age, cap), Ages(cap, r))

def Queue(k: Nat, +cap: Nat, +q: +List<B.Parcel>) -> Data:
  M.Both(I.covers(B.qlen(q), k), Ages(cap, q))

def Mates(+n: Nat, +l: Nat, ps: +List<B.Partner>) -> Data:
  match ps:
    case Nil{}:
      Unit
    case Con{B.Partner{to, dir, used}, r}:
      M.Both(I.covers(1n+to, n), M.Both(I.covers(used, l), Mates(n, l, r)))

def mates(ps: +List<B.Partner>) -> Nat:
  List.length(&2, B.Partner, ps)

# A plastanium conveyor that isn't full is empty.
def stack_cap(full: Bool) -> Nat:
  match full:
    case True{}:
      10n
    case False{}:
      0n

def Fine(+n: Nat, +l: Nat, c: B.Cell) -> Data:
  match c:
    case B.Belt{load, low, nap}:
      I.covers(nap, 60n)
    case B.Smelt{coal, sand, made, progress, turn}:
      M.Both(I.covers(coal, 10n), M.Both(I.covers(sand, 10n), M.Both(I.covers(made, 10n), I.covers(turn, n))))
    case B.Held{item, from, gate, age, sand, coal, silicon}:
      M.Both(I.covers(from, n), M.Both(I.covers(age, 8n), M.Both(I.covers(sand, n), M.Both(I.covers(coal, n),
        I.covers(silicon, n)))))
    case B.Lanes{seen, e, no, w, s}:
      M.Both(Queue(6n, 26n, e), M.Both(Queue(6n, 26n, no), M.Both(Queue(6n, 26n, w), Queue(6n, 26n, s))))
    case B.Stock{sand, coal, silicon, take, turn, buffer, count, had}:
      M.Both(I.covers(sand, 10n), M.Both(I.covers(coal, 10n), M.Both(I.covers(silicon, 10n),
        M.Both(I.covers(turn, n), M.Both(Queue(14n, 74n, buffer), I.covers(count, 1n))))))
    case B.Flips{e, no, w, s}:
      Unit
    case B.Lift{timer, last, +partners}:
      M.Both(I.covers(mates(partners), l), Mates(n, l, partners))
    case B.Tray{last, count, full, cool, warm, turn}:
      M.Both(I.covers(count, stack_cap(full)), M.Both(I.covers(cool, 30n), M.Both(I.covers(warm, 15n),
        I.covers(turn, n))))
    case B.Still{}:
      Unit

# ---- How many bits that takes ----

def stack_le(full: Bool, +count: Nat, x: I.covers(count, stack_cap(full))) -> I.covers(count, 10n):
  match full:
    case True{}:
      x
    case False{}:
      Rep.le_trans(count, 0n, 10n, x, Unit{})

def fit_nat(a: Nat, b: Nat, +r: M.Bits(), +k: Nat, x: I.covers(a, b), y: I.covers(M.blen(r), k)) ->
    I.covers(M.blen(M.put_nat(a, r)), 1n+Nat.add(b, k)):
  match a b:
    case 0n +b:
      I.prepend(M.blen(r), b, k, y)
    case 1n+p 0n:
      match x:
    case 1n+p 1n+q:
      fit_nat(p, q, r, k, x, y)

def fit_word(n: Nat, w: Word(n), +r: M.Bits(), +k: Nat, y: I.covers(M.blen(r), k)) ->
    I.covers(M.blen(M.put_word(n, w, r)), Nat.add(n, k)):
  match n:
    case 0n:
      y
    case 1n+p:
      match w:
        case WCon{b, t}:
          fit_word(p, t, r, k, y)

def fit_u32(x: U32, +r: M.Bits(), +k: Nat, y: I.covers(M.blen(r), k)) ->
    I.covers(M.blen(M.put_u32(x, r)), 32n+k):
  match x:
    case U32{w}:
      fit_word(32n, w, r, k, y)

def fit_more(+a: Nat, +k: Nat, y: I.covers(a, k)) -> I.covers(a, 1n+k):
  I.grow(a, k, y)

def fit_item(x: M.Item, +r: M.Bits(), +k: Nat, y: I.covers(M.blen(r), k)) ->
    I.covers(M.blen(M.put_item(x, r)), 2n+k):
  match x:
    case M.Coal{}:
      y
    case M.Sand{}:
      y
    case M.Silicon{}:
      fit_more(M.blen(r), k, y)

def fit_held(x: Maybe<&2, M.Item>, +r: M.Bits(), +k: Nat, y: I.covers(M.blen(r), k)) ->
    I.covers(M.blen(B.bits_held(x, r)), 3n+k):
  match x:
    case None{}:
      fit_more(M.blen(r), 1n+k, fit_more(M.blen(r), k, y))
    case Some{i}:
      fit_item(i, r, k, y)

def fit_rot(x: Game.Rot, +r: M.Bits(), +k: Nat, y: I.covers(M.blen(r), k)) ->
    I.covers(M.blen(B.bits_rot(x, r)), 3n+k):
  match x:
    case Game.East{}:
      fit_more(M.blen(r), 1n+k, fit_more(M.blen(r), k, y))
    case Game.North{}:
      fit_more(M.blen(r), k, y)
    case Game.West{}:
      y
    case Game.South{}:
      y

def fit_load(x: M.Load, +r: M.Bits(), +k: Nat, +y: I.covers(M.blen(r), k)) ->
    I.covers(M.blen(M.put_load(x, r)), 104n+k):
  match x:
    case M.Empty{}:
      I.prepend(M.blen(r), 102n, k, y)
    case M.One{a, +p}:
      fit_item(a, M.put_u32(p, r), 100n+k, 
        I.prepend(M.blen(M.put_u32(p, r)), 68n, 32n+k, fit_u32(p, r, k, y)))
    case M.Two{a, +p, +b, +q}:
      fit_item(a, M.put_u32(p, M.put_item(b, M.put_u32(q, r))), 100n+k,
        fit_u32(p, M.put_item(b, M.put_u32(q, r)), 68n+k,
          fit_item(b, M.put_u32(q, r), 66n+k,
            I.prepend(M.blen(M.put_u32(q, r)), 34n, 32n+k, fit_u32(q, r, k, y)))))
    case M.Three{a, +p, +b, +q, +c, +s}:
      fit_item(a, M.put_u32(p, M.put_item(b, M.put_u32(q, M.put_item(c, M.put_u32(s, r))))), 100n+k,
        fit_u32(p, M.put_item(b, M.put_u32(q, M.put_item(c, M.put_u32(s, r)))), 68n+k,
          fit_item(b, M.put_u32(q, M.put_item(c, M.put_u32(s, r))), 66n+k,
            fit_u32(q, M.put_item(c, M.put_u32(s, r)), 34n+k,
              fit_item(c, M.put_u32(s, r), 32n+k, fit_u32(s, r, k, y))))))

# A queue of at most k items of age at most cap.
def fit_queue(q: +List<B.Parcel>, k: Nat, +cap: Nat, +r: M.Bits(), +j: Nat, x: I.covers(B.qlen(q), k),
  a: Ages(cap, q), +y: I.covers(M.blen(r), j)) ->
    I.covers(M.blen(B.bits_parcels(q, r)), 1n+Nat.add(Nat.mul(k, 4n+cap), j)):
  match q k:
    case Nil{} +k:
      I.prepend(M.blen(r), Nat.mul(k, 4n+cap), j, y)
    case Con{B.Parcel{item, age}, rest} 0n:
      match x:
    case Con{B.Parcel{+item, +age}, +rest} 1n++p:
      (a1, a2) = a
      Rep.le_trans(M.blen(B.bits_parcels(B.Parcel{item, age} <> rest, r)),
        4n+Nat.add(cap, 1n+Nat.add(Nat.mul(p, 4n+cap), j)),
        1n+Nat.add(Nat.mul(1n+p, 4n+cap), j),
        fit_item(item, M.put_nat(age, B.bits_parcels(rest, r)), 1n+Nat.add(cap, 1n+Nat.add(Nat.mul(p, 4n+cap), j)),
          fit_nat(age, cap, B.bits_parcels(rest, r), 1n+Nat.add(Nat.mul(p, 4n+cap), j), a1,
            fit_queue(rest, p, cap, r, j, x, a2, y))),
        lin([cap, Nat.mul(p, 4n+cap), j],
          P{K{4n}, P{V{0n}, P{K{1n}, P{V{1n}, V{2n}}}}},
          P{K{1n}, P{P{P{K{4n}, V{0n}}, V{1n}}, V{2n}}}, {==}))

def fit_mates(q: +List<B.Partner>, k: Nat, +n: Nat, +l: Nat, +r: M.Bits(), +j: Nat, x: I.covers(mates(q), k),
  a: Mates(n, l, q), +y: I.covers(M.blen(r), j)) ->
    I.covers(M.blen(B.bits_partners(q, r)), 1n+Nat.add(Nat.mul(k, 6n+Nat.add(n, l)), j)):
  match q k:
    case Nil{} +k:
      I.prepend(M.blen(r), Nat.mul(k, 6n+Nat.add(n, l)), j, y)
    case Con{B.Partner{to, dir, used}, rest} 0n:
      match x:
    case Con{B.Partner{+to, +dir, +used}, +rest} 1n++p:
      (a1, a2) = a
      (a3, a4) = a2
      +z = {fit_mates(rest, p, n, l, r, j, x, a4, y) :
        I.covers(M.blen(B.bits_partners(rest, r)), 1n+Nat.add(Nat.mul(p, 6n+Nat.add(n, l)), j))}
      +j1 = {1n+Nat.add(Nat.mul(p, 6n+Nat.add(n, l)), j) : Nat}
      Rep.le_trans(M.blen(B.bits_partners(B.Partner{to, dir, used} <> rest, r)),
        2n+Nat.add(n, 4n+Nat.add(l, j1)),
        1n+Nat.add(Nat.mul(1n+p, 6n+Nat.add(n, l)), j),
        fit_nat(to, n, B.bits_rot(dir, M.put_nat(used, B.bits_partners(rest, r))), 4n+Nat.add(l, j1),
          Rep.le_trans(to, 1n+to, n, I.grow(to, to, Rep.le_refl(to)), a1),
          fit_rot(dir, M.put_nat(used, B.bits_partners(rest, r)), 1n+Nat.add(l, j1),
            fit_nat(used, l, B.bits_partners(rest, r), j1, a3, z))),
        lin([n, l, Nat.mul(p, 6n+Nat.add(n, l)), j],
          P{K{2n}, P{V{0n}, P{K{4n}, P{V{1n}, P{K{1n}, P{V{2n}, V{3n}}}}}}},
          P{K{1n}, P{P{P{K{6n}, P{V{0n}, V{1n}}}, V{2n}}, V{3n}}}, {==}))

# Bits of one cell, at most.
def cell_room(+n: Nat, +l: Nat) -> Nat:
  Nat.add(Nat.add(Nat.mul(4n, n), Nat.mul(l, 6n+Nat.add(n, l))), 1500n)

def cell_lin() -> Lin:
  P{P{P{T{4n, V{0n}}, V{1n}}, K{1500n}}, V{2n}}

def cell_env(+n: Nat, +l: Nat, +j: Nat) -> +List<Nat>:
  [n, Nat.mul(l, 6n+Nat.add(n, l)), j]

def fit_cell(c: B.Cell, +n: Nat, +l: Nat, +r: M.Bits(), +j: Nat, +x: Fine(n, l, c), +y: I.covers(M.blen(r), j)) ->
    I.covers(M.blen(B.bits_cell(c, r)), Nat.add(cell_room(n, l), j)):
  match c:
    case B.Belt{+load, +low, +nap}:
      Rep.le_trans(M.blen(B.bits_cell(B.Belt{load, low, nap}, r)), 198n+j, Nat.add(cell_room(n, l), j),
        fit_load(load, M.put_u32(low, M.put_nat(nap, r)), 93n+j,
          fit_u32(low, M.put_nat(nap, r), 61n+j, fit_nat(nap, 60n, r, j, x, y))),
        lin(cell_env(n, l, j), P{K{198n}, V{2n}}, cell_lin(), {==}))
    case B.Smelt{+coal, +sand, +made, +progress, +turn}:
      (x1, xa) = x
      (x2, xb) = xa
      (x3, x4) = xb
      Rep.le_trans(M.blen(B.bits_cell(B.Smelt{coal, sand, made, progress, turn}, r)), 68n+Nat.add(n, j),
        Nat.add(cell_room(n, l), j),
        fit_nat(coal, 10n, M.put_nat(sand, M.put_nat(made, M.put_u32(progress, M.put_nat(turn, r)))), 55n+Nat.add(n, j), x1,
          fit_nat(sand, 10n, M.put_nat(made, M.put_u32(progress, M.put_nat(turn, r))), 44n+Nat.add(n, j), x2,
            fit_nat(made, 10n, M.put_u32(progress, M.put_nat(turn, r)), 33n+Nat.add(n, j), x3,
              fit_u32(progress, M.put_nat(turn, r), 1n+Nat.add(n, j), fit_nat(turn, n, r, j, x4, y))))),
        lin(cell_env(n, l, j), P{K{68n}, P{V{0n}, V{2n}}}, cell_lin(), {==}))
    case B.Held{+item, +from, +gate, +age, +sand, +coal, +silicon}:
      (x1, xa) = x
      (x2, xb) = xa
      (x3, xc) = xb
      (x4, x5) = xc
      +r4 = {M.put_nat(silicon, r) : M.Bits()}
      +r3 = {M.put_nat(coal, r4) : M.Bits()}
      +r2 = {M.put_nat(sand, r3) : M.Bits()}
      +r1 = {M.put_nat(age, r2) : M.Bits()}
      +j4 = {1n+Nat.add(n, j) : Nat}
      +j3 = {1n+Nat.add(n, j4) : Nat}
      +j2 = {1n+Nat.add(n, j3) : Nat}
      Rep.le_trans(M.blen(B.bits_cell(B.Held{item, from, gate, age, sand, coal, silicon}, r)),
        7n+Nat.add(n, 10n+j2), Nat.add(cell_room(n, l), j),
        fit_held(item, M.put_nat(from, M.put_bool(gate, r1)), 1n+Nat.add(n, 10n+j2),
          fit_nat(from, n, M.put_bool(gate, r1), 10n+j2, x1,
            fit_nat(age, 8n, r2, j2, x2, fit_nat(sand, n, r3, j3, x3, fit_nat(coal, n, r4, j4, x4, fit_nat(silicon, n, r, j, x5, y)))))),
        lin(cell_env(n, l, j), P{K{7n}, P{V{0n}, P{K{11n}, P{V{0n}, P{K{1n},
          P{V{0n}, P{K{1n}, P{V{0n}, V{2n}}}}}}}}}, cell_lin(), {==}))
    case B.Lanes{+seen, +e, +no, +w, +s}:
      (x1, xa) = x
      (q1, a1) = x1
      (x2, xb) = xa
      (q2, a2) = x2
      (x3, x4) = xb
      (q3, a3) = x3
      (q4, a4) = x4
      +r3 = {B.bits_parcels(s, r) : M.Bits()}
      +r2 = {B.bits_parcels(w, r3) : M.Bits()}
      +r1 = {B.bits_parcels(no, r2) : M.Bits()}
      Rep.le_trans(M.blen(B.bits_cell(B.Lanes{seen, e, no, w, s}, r)), 729n+j, Nat.add(cell_room(n, l), j),
        fit_queue(e, 6n, 26n, r1, 543n+j, q1, a1, fit_queue(no, 6n, 26n, r2, 362n+j, q2, a2,
          fit_queue(w, 6n, 26n, r3, 181n+j, q3, a3, fit_queue(s, 6n, 26n, r, j, q4, a4, y)))),
        lin(cell_env(n, l, j), P{K{729n}, V{2n}}, cell_lin(), {==}))
    case B.Stock{+sand, +coal, +silicon, +take, +turn, +buffer, +count, +had}:
      (x1, xa) = x
      (x2, xb) = xa
      (x3, xc) = xb
      (x4, xd) = xc
      (q, x6) = xd
      (x5, a) = q
      +r5 = {M.put_nat(count, M.put_bool(had, r)) : M.Bits()}
      +r4 = {B.bits_parcels(buffer, r5) : M.Bits()}
      +r3 = {M.put_nat(turn, r4) : M.Bits()}
      +r2 = {M.put_item(take, r3) : M.Bits()}
      +r1 = {M.put_nat(silicon, r2) : M.Bits()}
      +r0 = {M.put_nat(coal, r1) : M.Bits()}
      +j3 = {1n+Nat.add(n, 1096n+j) : Nat}
      Rep.le_trans(M.blen(B.bits_cell(B.Stock{sand, coal, silicon, take, turn, buffer, count, had}, r)), 40n+j3,
        Nat.add(cell_room(n, l), j),
        fit_nat(sand, 10n, r0, 24n+j3, x1, fit_nat(coal, 10n, r1, 13n+j3, x2, fit_nat(silicon, 10n, r2, 2n+j3, x3,
          fit_item(take, r3, j3, fit_nat(turn, n, r4, 1096n+j, x4,
            fit_queue(buffer, 14n, 74n, r5, 3n+j, x5, a, fit_nat(count, 1n, M.put_bool(had, r), 1n+j, x6, y))))))),
        lin(cell_env(n, l, j), P{K{41n}, P{V{0n}, P{K{1096n}, V{2n}}}}, cell_lin(), {==}))
    case B.Flips{e, no, w, s}:
      Rep.le_trans(10n+M.blen(r), 10n+j, Nat.add(cell_room(n, l), j), y,
        lin(cell_env(n, l, j), P{K{10n}, V{2n}}, cell_lin(), {==}))
    case B.Lift{+timer, +last, +partners}:
      (x1, x2) = x
      Rep.le_trans(M.blen(B.bits_cell(B.Lift{timer, last, partners}, r)),
        42n+Nat.add(Nat.mul(l, 6n+Nat.add(n, l)), j), Nat.add(cell_room(n, l), j),
        fit_u32(timer, M.put_item(last, B.bits_partners(partners, r)), 3n+Nat.add(Nat.mul(l, 6n+Nat.add(n, l)), j),
          fit_item(last, B.bits_partners(partners, r), 1n+Nat.add(Nat.mul(l, 6n+Nat.add(n, l)), j),
            fit_mates(partners, l, n, l, r, j, x1, x2, y))),
        lin(cell_env(n, l, j), P{K{42n}, P{V{1n}, V{2n}}}, cell_lin(), {==}))
    case B.Tray{+last, +count, +full, +cool, +warm, +turn}:
      (x1, xa) = x
      (x2, xb) = xa
      (x3, x4) = xb
      +r3 = {M.put_nat(turn, r) : M.Bits()}
      +r2 = {M.put_nat(warm, r3) : M.Bits()}
      +r1 = {M.put_nat(cool, r2) : M.Bits()}
      Rep.le_trans(M.blen(B.bits_cell(B.Tray{last, count, full, cool, warm, turn}, r)), 71n+Nat.add(n, j),
        Nat.add(cell_room(n, l), j),
        fit_held(last, M.put_nat(count, M.put_bool(full, r1)), 60n+Nat.add(n, j),
          fit_nat(count, 10n, M.put_bool(full, r1), 49n+Nat.add(n, j), stack_le(full, count, x1),
            fit_nat(cool, 30n, r2, 17n+Nat.add(n, j), x2, fit_nat(warm, 15n, r3, 1n+Nat.add(n, j), x3,
              fit_nat(turn, n, r, j, x4, y))))),
        lin(cell_env(n, l, j), P{K{71n}, P{V{0n}, V{2n}}}, cell_lin(), {==}))
    case B.Still{}:
      Rep.le_trans(8n+M.blen(r), 8n+j, Nat.add(cell_room(n, l), j), y,
        lin(cell_env(n, l, j), P{K{8n}, V{2n}}, cell_lin(), {==}))

# ---- A tick in progress ----
# n blocks, unloaders with at most l neighbours; k is 1 while an entry of the update order is being
# updated; m bounds what the loop still has to do.

type Zone is Data:
  Zone{n: Nat, l: Nat, k: Nat, m: Nat}

def zn(+z: Zone) -> Nat:
  match z:
    case Zone{n, l, k, m}:
      n

def zl(+z: Zone) -> Nat:
  match z:
    case Zone{n, l, k, m}:
      l

def zk(+z: Zone) -> Nat:
  match z:
    case Zone{n, l, k, m}:
      k

def zm(+z: Zone) -> Nat:
  match z:
    case Zone{n, l, k, m}:
      m

# j fine cells.
def Good(j: Nat, +n: Nat, +l: Nat, cells: +List<B.Cell>) -> Data:
  match j cells:
    case 0n Nil{}:
      Unit
    case 1n+p Con{c, t}:
      M.Both(Fine(n, l, c), Good(p, n, l, t))
    case _ _:
      Empty

# The next empty update puts this belt to sleep, or it sleeps already.
def drowsy(c: B.Cell) -> Bool:
  match c:
    case B.Belt{load, low, nap}:
      Nat.is_le(59n, nap)
    case B.Smelt{a, b, d, e, f}:
      False{}
    case B.Held{a, b, d, e, f, g, h}:
      False{}
    case B.Lanes{a, b, d, e, f}:
      False{}
    case B.Stock{a, b, d, e, f, g, h, i}:
      False{}
    case B.Flips{a, b, d, e}:
      False{}
    case B.Lift{a, b, d}:
      False{}
    case B.Tray{a, b, d, e, f, g}:
      False{}
    case B.Still{}:
      False{}

def nap_w(c: B.Cell) -> Nat:
  M.ones(B.cell_asleep(c))

def tired_w(+c: B.Cell) -> Nat:
  Nat.add(M.ones(B.cell_asleep(c)), M.ones(drowsy(c)))

def sum(~f: B.Cell -> Nat, cells: +List<B.Cell>) -> Nat:
  match cells:
    case Nil{}:
      0n
    case Con{c, t}:
      Nat.add(f(c), sum(~f, t))

def naps(cells: +List<B.Cell>) -> Nat:
  sum(~nap_w, cells)

def tired(cells: +List<B.Cell>) -> Nat:
  sum(~(+c => tired_w(c)), cells)

def twice(+a: Nat) -> Nat:
  Nat.add(a, a)

def Held(+z: Zone, w: B.Work) -> Data:
  match w:
    case B.Work{+cells, +done, +todo, sold, wrong, lost}:
      M.Both(Good(zn(z), zn(z), zl(z), cells), M.Both(M.Listed(zn(z), done), M.Both(M.Listed(zn(z), todo),
        M.Both(I.covers(Nat.add(zk(z), Nat.add(M.len(done), Nat.add(naps(cells), M.len(todo)))), zn(z)),
          I.covers(Nat.add(twice(M.len(todo)), tired(cells)), zm(z))))))

def MaybeHeld(+z: Zone, o: Maybe<&2, B.Work>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{w}:
      Held(z, w)

def Awake(+c: B.Cell) -> Data:
  M.Both(M.No(B.cell_asleep(c)), M.No(drowsy(c)))

def New(+z: Zone, +c: B.Cell) -> Data:
  M.Both(Fine(zn(z), zl(z), c), Awake(c))

def MaybeNew(+z: Zone, o: Maybe<&2, B.Cell>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{c}:
      New(z, c)

def MaybeFine(+z: Zone, o: Maybe<&2, B.Cell>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{c}:
      Fine(zn(z), zl(z), c)

# ---- Lists of cells ----

def put(cells: +List<B.Cell>, i: Nat, c: B.Cell) -> +List<B.Cell>:
  List.set(&2, B.Cell, cells, i, c)

def look(cells: +List<B.Cell>, i: Nat) -> Maybe<&2, B.Cell>:
  List.get(&2, B.Cell, cells, i)

def of(~f: B.Cell -> Nat, o: Maybe<&2, B.Cell>) -> Nat:
  match o:
    case None{}:
      0n
    case Some{c}:
      f(c)

def good_put(j: Nat, cells: +List<B.Cell>, i: Nat, -n: Nat, -l: Nat, -c: B.Cell, ok: Good(j, n, l, cells),
  new: Fine(n, l, c)) -> Good(j, n, l, put(cells, i, c)):
  match j cells i:
    case 0n Nil{} i:
      ok
    case 0n Con{h, t} i:
      match ok:
    case 1n+p Nil{} i:
      match ok:
    case 1n+p Con{h, t} 0n:
      (x, rest) = ok
      (new, rest)
    case 1n+p Con{h, t} 1n+q:
      (x, rest) = ok
      (x, good_put(p, t, q, n, l, c, rest, new))

def good_look(j: Nat, cells: +List<B.Cell>, i: Nat, -z: Zone, ok: Good(j, zn(z), zl(z), cells)) ->
    MaybeFine(z, look(cells, i)):
  match j cells i:
    case 0n Nil{} i:
      Unit{}
    case 0n Con{h, t} i:
      match ok:
    case 1n+p Nil{} i:
      match ok:
    case 1n+p Con{h, t} 0n:
      (x, rest) = ok
      x
    case 1n+p Con{h, t} 1n+q:
      (x, rest) = ok
      good_look(p, t, q, z, rest)

def is_none(-A: Data, o: Maybe<&2, A>) -> Type:
  match o:
    case None{}:
      Empty
    case Some{c}:
      Unit

def not_none(-A: Data, -c: A, e: {None{} == Some{c} : Maybe<&2, A>}) -> Empty:
  %Equal.sym(Maybe<&2, A>, None{}, Some{c}, e) : is_none(A, _)
  Unit{}

def get_below(-A: Data, xs: +List<A>, i: Nat, -c: A, e: {List.get(&2, A, xs, i) == Some{c} : Maybe<&2, A>}) ->
    I.covers(1n+i, List.length(&2, A, xs)):
  match xs i:
    case Nil{} i:
      Empty.absurd(I.covers(1n+i, 0n), not_none(A, c, e))
    case Con{h, t} 0n:
      Unit{}
    case Con{h, t} 1n+j:
      get_below(A, t, j, c, e)

def good_len(j: Nat, cells: +List<B.Cell>, -n: Nat, -l: Nat, ok: Good(j, n, l, cells)) ->
    {List.length(&2, B.Cell, cells) == j : Nat}:
  match j cells:
    case 0n Nil{}:
      {==}
    case 0n Con{h, t}:
      match ok:
    case 1n+p Nil{}:
      match ok:
    case 1n+p Con{h, t}:
      (x, rest) = ok
      Equal.cong(Nat, Nat, q => 1n+q, List.length(&2, B.Cell, t), p, good_len(p, t, n, l, rest))

# Storing c at i replaces the weight of what was there.
def sum_put(~f: B.Cell -> Nat, cells: +List<B.Cell>, i: Nat, +c: B.Cell) ->
    I.covers(Nat.add(sum(~f, put(cells, i, c)), of(~f, look(cells, i))), Nat.add(f(c), sum(~f, cells))):
  match cells i:
    case Nil{} i:
      Unit{}
    case Con{+h, +t} 0n:
      lin([f(c), f(h), sum(~f, t)], P{P{V{0n}, V{2n}}, V{1n}},
        P{V{0n}, P{V{1n}, V{2n}}}, {==})
    case Con{+h, +t} 1n++j:
      lin1([f(c), f(h), sum(~f, t), sum(~f, put(t, j, c)), of(~f, look(t, j))],
        P{V{3n}, V{4n}}, P{V{0n}, V{2n}},
        P{P{V{1n}, V{3n}}, V{4n}}, P{V{0n}, P{V{1n}, V{2n}}}, {==},
        sum_put(~f, t, j, c))

# Every belt that isn't asleep counts at most once.
def ones_le(b: Bool) -> I.covers(M.ones(b), 1n):
  match b:
    case True{}:
      Unit{}
    case False{}:
      Unit{}

def tired_le(j: Nat, cells: +List<B.Cell>, -n: Nat, -l: Nat, ok: Good(j, n, l, cells)) ->
    I.covers(tired(cells), Nat.add(naps(cells), j)):
  match j cells:
    case 0n Nil{}:
      Unit{}
    case 0n Con{h, t}:
      match ok:
    case 1n+p Nil{}:
      match ok:
    case 1n++p Con{+h, +t}:
      (x, rest) = ok
      lin1([nap_w(h), M.ones(drowsy(h)), tired(t), naps(t), p],
        P{V{1n}, V{2n}}, P{K{1n}, P{V{3n}, V{4n}}},
        P{P{V{0n}, V{1n}}, V{2n}}, P{P{V{0n}, V{3n}}, P{K{1n}, V{4n}}}, {==},
        I.combine(M.ones(drowsy(h)), 1n, tired(t), Nat.add(naps(t), p), ones_le(drowsy(h)),
          tired_le(p, t, n, l, rest)))

# ---- Storing an item ----

def sleeps(o: Maybe<&2, B.Cell>) -> {of(~nap_w, o) == M.ones(B.asleep(o)) : Nat}:
  match o:
    case None{}:
      {==}
    case Some{B.Belt{load, low, nap}}:
      {==}
    case Some{B.Smelt{coal, sand, made, progress, turn}}:
      {==}
    case Some{B.Held{hd, from, gate, age, sand, coal, silicon}}:
      {==}
    case Some{B.Lanes{seen, e, no, w1, s}}:
      {==}
    case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
      {==}
    case Some{B.Flips{e, no, w1, s}}:
      {==}
    case Some{B.Lift{timer, last, partners}}:
      {==}
    case Some{B.Tray{last, count, full, cool, warm, turn}}:
      {==}
    case Some{B.Still{}}:
      {==}

def eq_drowsy(+nap: Nat, e: M.Yes(Nat.is_eq(nap, 60n))) -> M.Yes(Nat.is_le(59n, nap)):
  %Equal.sym(Nat, nap, 60n, A.eq_of_is_eq(nap, 60n, e)) : M.Yes(Nat.is_le(59n, _))
  {==}

def two_at(a: Bool, b: Bool, both: M.Yes(a) -> M.Yes(b)) ->
    I.covers(twice(M.ones(a)), Nat.add(M.ones(a), M.ones(b))):
  match a b:
    case False{} b:
      Unit{}
    case True{} True{}:
      Unit{}
    case True{} False{}:
      Empty.absurd(I.covers(2n, 1n), M.clash(both({==})))

# An asleep belt weighs 2.
def heavy(o: Maybe<&2, B.Cell>) -> I.covers(twice(M.ones(B.asleep(o))), of(~(+c => tired_w(c)), o)):
  match o:
    case Some{B.Belt{load, low, +nap}}:
      two_at(Nat.is_eq(nap, 60n), Nat.is_le(59n, nap), e => eq_drowsy(nap, e))
    case None{}:
      Unit{}
    case Some{B.Smelt{coal, sand, made, progress, turn}}:
      Unit{}
    case Some{B.Held{hd, from, gate, age, sand, coal, silicon}}:
      Unit{}
    case Some{B.Lanes{seen, e, no, w1, s}}:
      Unit{}
    case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
      Unit{}
    case Some{B.Flips{e, no, w1, s}}:
      Unit{}
    case Some{B.Lift{timer, last, partners}}:
      Unit{}
    case Some{B.Tray{last, count, full, cool, warm, turn}}:
      Unit{}
    case Some{B.Still{}}:
      Unit{}

def awake_nap(+c: B.Cell, a: Awake(c)) -> {nap_w(c) == 0n : Nat}:
  (x, y) = a
  Equal.cong(Bool, Nat, b => M.ones(b), B.cell_asleep(c), False{}, x)

def awake_tired(+c: B.Cell, a: Awake(c)) -> {tired_w(c) == 0n : Nat}:
  (x, y) = a
  %Equal.sym(Bool, B.cell_asleep(c), False{}, x) : {Nat.add(M.ones(_), M.ones(drowsy(c))) == 0n : Nat}
  %Equal.sym(Bool, drowsy(c), False{}, y) : {M.ones(_) == 0n : Nat}
  {==}

# A stored awake cell: the sleepers lose what the belt was.
def naps_new(+cells: +List<B.Cell>, +i: Nat, +c: B.Cell, a: Awake(c)) ->
    I.covers(Nat.add(naps(put(cells, i, c)), M.ones(B.asleep(look(cells, i)))), naps(cells)):
  %sleeps(look(cells, i)) : I.covers(Nat.add(naps(put(cells, i, c)), _), naps(cells))
  %awake_nap(c, a) : I.covers(Nat.add(naps(put(cells, i, c)), of(~nap_w, look(cells, i))), Nat.add(_, naps(cells)))
  sum_put(~nap_w, cells, i, c)

def tired_new(+cells: +List<B.Cell>, +i: Nat, +c: B.Cell, a: Awake(c)) ->
    I.covers(Nat.add(tired(put(cells, i, c)), of(~(+c => tired_w(c)), look(cells, i))), tired(cells)):
  %awake_tired(c, a) : I.covers(Nat.add(tired(put(cells, i, c)), of(~(+c => tired_w(c)), look(cells, i))), Nat.add(_, tired(cells)))
  sum_put(~(+c => tired_w(c)), cells, i, c)

def len_wake(woke: Bool, +i: Nat, +todo: +List<Nat>) -> I.covers(M.len(M.wake(woke, i, todo)), Nat.add(M.ones(woke), M.len(todo))):
  match woke:
    case True{}:
      %Equal.sym(Nat, M.len(List.append(&2, Nat, todo, [i])), 1n+M.len(todo), M.len_snoc(todo, i)) :
        I.covers(_, 1n+M.len(todo))
      Rep.le_refl(M.len(todo))
    case False{}:
      Rep.le_refl(M.len(todo))

def look_some(o: Maybe<&2, B.Cell>, +cells: +List<B.Cell>, +i: Nat, +e: {look(cells, i) == o : Maybe<&2, B.Cell>},
  s: M.Yes(B.asleep(o))) -> I.covers(1n+i, List.length(&2, B.Cell, cells)):
  match o:
    case None{}:
      Empty.absurd(I.covers(1n+i, List.length(&2, B.Cell, cells)), M.clash(s))
    case Some{c}:
      get_below(B.Cell, cells, i, c, e)

def listed_wake(woke: Bool, +n: Nat, xs: +List<Nat>, +i: Nat, ok: M.Listed(n, xs), lt: M.Yes(woke) -> I.covers(1n+i, n)) ->
    M.Listed(n, M.wake(woke, i, xs)):
  match woke:
    case True{}:
      M.listed_snoc(n, xs, i, ok, lt({==}))
    case False{}:
      ok

def ones_yes(a: Bool, b: Bool, x: I.covers(M.ones(a), M.ones(b)), y: M.Yes(a)) -> M.Yes(b):
  match a b:
    case False{} b:
      Empty.absurd(M.Yes(b), M.clash(y))
    case True{} True{}:
      {==}
    case True{} False{}:
      match x:

# naps, sleepers taken, queue before and after: nothing is added by a wake.
def count_put(+k: Nat, +d: Nat, +a2: Nat, +a: Nat, +o: Nat, +s: Nat, +t2: Nat, +t: Nat, +n: Nat,
  x: I.covers(Nat.add(a2, s), a), y: I.covers(o, s), w: I.covers(t2, Nat.add(o, t)),
  room: I.covers(Nat.add(k, Nat.add(d, Nat.add(a, t))), n)) -> I.covers(Nat.add(k, Nat.add(d, Nat.add(a2, t2))), n):
  lin1([k, d, a2, a, o, s, t2, t, n],
    P{P{V{2n}, V{5n}}, P{V{4n}, P{V{6n}, P{V{0n}, P{V{1n}, P{V{3n}, V{7n}}}}}}},
    P{V{3n}, P{V{5n}, P{P{V{4n}, V{7n}}, V{8n}}}},
    P{V{0n}, P{V{1n}, P{V{2n}, V{6n}}}}, V{8n}, {==},
    I.combine(Nat.add(a2, s), a, Nat.add(o, Nat.add(t2, Nat.add(k, Nat.add(d, Nat.add(a, t))))),
      Nat.add(s, Nat.add(Nat.add(o, t), n)), x,
      I.combine(o, s, Nat.add(t2, Nat.add(k, Nat.add(d, Nat.add(a, t)))), Nat.add(Nat.add(o, t), n), y,
        I.combine(t2, Nat.add(o, t), Nat.add(k, Nat.add(d, Nat.add(a, t))), n, w, room))))

def fuel_put(+a2: Nat, +a: Nat, +o: Nat, +s: Nat, +h: Nat, +t2: Nat, +t: Nat, +m: Nat,
  x: I.covers(Nat.add(a2, h), a), v: I.covers(twice(s), h), y: I.covers(o, s), w: I.covers(t2, Nat.add(o, t)),
  fuel: I.covers(Nat.add(twice(t), a), m)) -> I.covers(Nat.add(twice(t2), a2), m):
  +u = {Rep.le_trans(t2, Nat.add(o, t), Nat.add(s, t), w, I.combine(o, s, t, t, y, Rep.le_refl(t))) :
    I.covers(t2, Nat.add(s, t))}
  lin1([a2, a, s, h, t2, t, m],
    P{P{V{0n}, V{3n}}, P{P{V{2n}, V{2n}}, P{V{4n}, P{V{4n}, P{P{V{5n}, V{5n}}, V{1n}}}}}},
    P{V{1n}, P{V{3n}, P{P{V{2n}, V{5n}}, P{P{V{2n}, V{5n}}, V{6n}}}}},
    P{P{V{4n}, V{4n}}, V{0n}}, V{6n}, {==},
    I.combine(Nat.add(a2, h), a, Nat.add(twice(s), Nat.add(t2, Nat.add(t2, Nat.add(twice(t), a)))),
      Nat.add(h, Nat.add(Nat.add(s, t), Nat.add(Nat.add(s, t), m))), x,
      I.combine(twice(s), h, Nat.add(t2, Nat.add(t2, Nat.add(twice(t), a))),
        Nat.add(Nat.add(s, t), Nat.add(Nat.add(s, t), m)), v,
        I.combine(t2, Nat.add(s, t), Nat.add(t2, Nat.add(twice(t), a)), Nat.add(Nat.add(s, t), m), u,
          I.combine(t2, Nat.add(s, t), Nat.add(twice(t), a), m, u, fuel)))))

# woke may be true only for a belt that sleeps.
def put_held(+i: Nat, +c: B.Cell, +woke: Bool, w: B.Work, +z: Zone, new: New(z, c),
  +was: I.covers(M.ones(woke), M.ones(B.asleep(look(B.cells_of(w), i)))), ok: Held(z, w)) -> Held(z, B.put(i, c, woke, w)):
  match w:
    case B.Work{+cells, +done, +todo, sold, wrong, lost}:
      (fine, +awake) = new
      (+good, r1) = ok
      (ld, r2) = r1
      (lt, r3) = r2
      (room, fuel) = r3
      +e = {good_len(zn(z), cells, zn(z), zl(z), good) : {List.length(&2, B.Cell, cells) == zn(z) : Nat}}
      (good_put(zn(z), cells, i, zn(z), zl(z), c, good, fine), (ld,
        (listed_wake(woke, zn(z), todo, i, lt, y => (%e : I.covers(1n+i, _);
            look_some(look(cells, i), cells, i, {==}, ones_yes(woke, B.asleep(look(cells, i)), was, y)))),
          (count_put(zk(z), M.len(done), naps(put(cells, i, c)), naps(cells), M.ones(woke),
              M.ones(B.asleep(look(cells, i))), M.len(M.wake(woke, i, todo)), M.len(todo), zn(z),
              naps_new(cells, i, c, awake), was, len_wake(woke, i, todo), room),
            fuel_put(tired(put(cells, i, c)), tired(cells), M.ones(woke), M.ones(B.asleep(look(cells, i))),
              of(~(+c => tired_w(c)), look(cells, i)), M.len(M.wake(woke, i, todo)), M.len(todo), zm(z),
              tired_new(cells, i, c, awake), heavy(look(cells, i)), was, len_wake(woke, i, todo), fuel)))))

# ---- Taking an item in ----

def ages_snoc(+cap: Nat, q: +List<B.Parcel>, item: M.Item, age: Nat, ok: Ages(cap, q), a: I.covers(age, cap)) ->
    Ages(cap, B.add(q, item, age)):
  match q:
    case Nil{}:
      (a, Unit{})
    case Con{B.Parcel{i, b}, r}:
      (x, y) = ok
      (x, ages_snoc(cap, r, item, age, y, a))

def qlen_snoc(q: +List<B.Parcel>, item: M.Item, age: Nat) -> {B.qlen(B.add(q, item, age)) == 1n+B.qlen(q) : Nat}:
  match q:
    case Nil{}:
      {==}
    case Con{h, r}:
      Equal.cong(Nat, Nat, n => 1n+n, B.qlen(B.add(r, item, age)), 1n+B.qlen(r), qlen_snoc(r, item, age))

def lt_covers(+a: Nat, +b: Nat, e: M.Yes(Nat.is_lt(a, b))) -> I.covers(1n+a, b):
  A.covers_of_le(1n+a, b, A.succ_le_of_lt(a, b, e))

def queue_add(+k: Nat, +cap: Nat, +q: +List<B.Parcel>, +item: M.Item, +age: Nat, ok: Queue(k, cap, q),
  e: M.Yes(Nat.is_lt(B.qlen(q), k)), a: I.covers(age, cap)) -> Queue(k, cap, B.add(q, item, age)):
  (x, y) = ok
  ((%Equal.sym(Nat, B.qlen(B.add(q, item, age)), 1n+B.qlen(q), qlen_snoc(q, item, age)) : I.covers(_, k);
    lt_covers(B.qlen(q), k, e)), ages_snoc(cap, q, item, age, y, a))

def fresh_ok(seen: Bool, tock: Bool) -> I.covers(B.fresh_age(seen, tock), 26n):
  match seen tock:
    case True{} True{}:
      Unit{}
    case True{} False{}:
      Unit{}
    case False{} True{}:
      Unit{}
    case False{} False{}:
      Unit{}

def guard_ok(ok: Bool, c: B.Cell, +z: Zone, new: M.Yes(ok) -> New(z, c)) -> MaybeNew(z, B.guard(ok, c)):
  match ok:
    case True{}:
      new({==})
    case False{}:
      Unit{}

def belted_ok(l: Maybe<&2, M.Load>, low: U32, -z: Zone) -> MaybeNew(z, B.belted(l, low)):
  match l:
    case None{}:
      Unit{}
    case Some{v}:
      (Unit{}, ({==}, {==}))

def belt_in_ok(free: Bool, load: M.Load, item: M.Item, y: U32, low: U32, -z: Zone) ->
    MaybeNew(z, B.belt_in(free, load, item, y, low)):
  match free:
    case False{}:
      Unit{}
    case True{}:
      belted_ok(M.push(load, item, y), low, z)

def belt_take_ok(e: M.Exit, +armored: Bool, +belt: Bool, load: M.Load, item: M.Item, +low: U32, -z: Zone) ->
    MaybeNew(z, B.belt_take(e, armored, belt, load, item, low)):
  match e:
    case M.Into{k, +side}:
      belt_in_ok(M.open(low, side) && (Bool.not(armored) || (belt || Bool.not(side))), load, item, M.entry(side), low, z)
    case M.Wall{}:
      Unit{}
    case M.Sink{}:
      Unit{}

def oven_take_ok(+coal: Nat, +sand: Nat, made: Nat, progress: U32, turn: Nat, item: M.Item, +z: Zone,
  +ok: MaybeFine(z, Some{B.Smelt{coal, sand, made, progress, turn}})) ->
    MaybeNew(z, B.oven_take(coal, sand, made, progress, turn, item)):
  match item:
    case M.Coal{}:
      (x, r) = ok
      guard_ok(Nat.is_lt(coal, 10n), B.Smelt{1n+coal, sand, made, progress, turn}, z,
        e => ((lt_covers(coal, 10n, e), r), ({==}, {==})))
    case M.Sand{}:
      (x, r) = ok
      (y, r2) = r
      guard_ok(Nat.is_lt(sand, 10n), B.Smelt{coal, 1n+sand, made, progress, turn}, z,
        e => ((x, (lt_covers(sand, 10n, e), r2)), ({==}, {==})))
    case M.Silicon{}:
      Unit{}

def hub_take_ok(held: Maybe<&2, M.Item>, +f: B.From, item: M.Item, from: Nat, gate: Bool, age: Nat, sand: Nat,
  coal: Nat, silicon: Nat, +z: Zone,
  ok: MaybeFine(z, Some{B.Held{held, from, gate, age, sand, coal, silicon}}), fi: I.covers(B.index_of(f), zn(z))) ->
    MaybeNew(z, B.hub_take(held, f, item, sand, coal, silicon)):
  match held:
    case None{}:
      (x, r) = ok
      (y, r2) = r
      ((fi, (Unit{}, r2)), ({==}, {==}))
    case Some{i}:
      Unit{}

def cross_take_ok(+near: B.Four, +seen: Bool, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>,
  +s: +List<B.Parcel>, dir: Game.Rot, +item: M.Item, +tock: Bool, +z: Zone,
  +ok: MaybeFine(z, Some{B.Lanes{seen, e, n, w, s}})) ->
    MaybeNew(z, B.cross_take(near, seen, e, n, w, s, dir, item, tock)):
  match dir:
    case Game.East{}:
      (x1, xa) = ok
      (x2, xb) = xa
      (x3, x4) = xb
      guard_ok(B.lane_ok(e, B.pick4(near, Game.East{})), B.Lanes{seen, B.add(e, item, B.fresh_age(seen, tock)), n, w, s}, z, g =>
        (((queue_add(6n, 26n, e, item, B.fresh_age(seen, tock), x1, M.left(Nat.is_lt(B.qlen(e), 6n), B.is_some(B.pick4(near, Game.East{})), g), fresh_ok(seen, tock))), (x2, (x3, x4))), ({==}, {==})))
    case Game.North{}:
      (x1, xa) = ok
      (x2, xb) = xa
      (x3, x4) = xb
      guard_ok(B.lane_ok(n, B.pick4(near, Game.North{})), B.Lanes{seen, e, B.add(n, item, B.fresh_age(seen, tock)), w, s}, z, g =>
        ((x1, ((queue_add(6n, 26n, n, item, B.fresh_age(seen, tock), x2, M.left(Nat.is_lt(B.qlen(n), 6n), B.is_some(B.pick4(near, Game.North{})), g), fresh_ok(seen, tock))), (x3, x4))), ({==}, {==})))
    case Game.West{}:
      (x1, xa) = ok
      (x2, xb) = xa
      (x3, x4) = xb
      guard_ok(B.lane_ok(w, B.pick4(near, Game.West{})), B.Lanes{seen, e, n, B.add(w, item, B.fresh_age(seen, tock)), s}, z, g =>
        ((x1, (x2, ((queue_add(6n, 26n, w, item, B.fresh_age(seen, tock), x3, M.left(Nat.is_lt(B.qlen(w), 6n), B.is_some(B.pick4(near, Game.West{})), g), fresh_ok(seen, tock))), x4))), ({==}, {==})))
    case Game.South{}:
      (x1, xa) = ok
      (x2, xb) = xa
      (x3, x4) = xb
      guard_ok(B.lane_ok(s, B.pick4(near, Game.South{})), B.Lanes{seen, e, n, w, B.add(s, item, B.fresh_age(seen, tock))}, z, g =>
        ((x1, (x2, (x3, (queue_add(6n, 26n, s, item, B.fresh_age(seen, tock), x4, M.left(Nat.is_lt(B.qlen(s), 6n), B.is_some(B.pick4(near, Game.South{})), g), fresh_ok(seen, tock)))))), ({==}, {==})))

# Fewer than 10 items in all, so one more of any kind keeps each kind within 10.
def sum_ten(+a: Nat, +b: Nat, +c: Nat, +e: I.covers(1n+Nat.add(a, Nat.add(b, c)), 10n)) ->
    M.Both(I.covers(1n+a, 10n), M.Both(I.covers(1n+b, 10n), I.covers(1n+c, 10n))):
  (Rep.le_trans(1n+a, 1n+Nat.add(a, Nat.add(b, c)), 10n,
      lin([a, b, c], P{K{1n}, V{0n}}, P{K{1n}, P{V{0n}, P{V{1n}, V{2n}}}}, {==}), e),
    (Rep.le_trans(1n+b, 1n+Nat.add(a, Nat.add(b, c)), 10n,
        lin([a, b, c], P{K{1n}, V{1n}}, P{K{1n}, P{V{0n}, P{V{1n}, V{2n}}}}, {==}), e),
      Rep.le_trans(1n+c, 1n+Nat.add(a, Nat.add(b, c)), 10n,
        lin([a, b, c], P{K{1n}, V{2n}}, P{K{1n}, P{V{0n}, P{V{1n}, V{2n}}}}, {==}), e)))

def stock_add_ok(item: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, take: M.Item, turn: Nat,
  buffer: +List<B.Parcel>, count: Nat, had: Bool, +z: Zone,
  ok: MaybeFine(z, Some{B.Stock{sand, coal, silicon, take, turn, buffer, count, had}}),
  up: I.covers(1n+B.pick3(item, sand, coal, silicon), 10n)) ->
    New(z, B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had)):
  match item:
    case M.Sand{}:
      (x, r) = ok
      ((up, r), ({==}, {==}))
    case M.Coal{}:
      (x, r) = ok
      (y, r2) = r
      ((x, (up, r2)), ({==}, {==}))
    case M.Silicon{}:
      (x, r) = ok
      (y, r2) = r
      (v, r3) = r2
      ((x, (y, (up, r3))), ({==}, {==}))

def pick_ten(item: M.Item, +a: Nat, +b: Nat, +c: Nat,
  x: M.Both(I.covers(1n+a, 10n), M.Both(I.covers(1n+b, 10n), I.covers(1n+c, 10n)))) ->
    I.covers(1n+B.pick3(item, a, b, c), 10n):
  match item:
    case M.Sand{}:
      (p, r) = x
      p
    case M.Coal{}:
      (p, r) = x
      (q, s) = r
      q
    case M.Silicon{}:
      (p, r) = x
      (q, s) = r
      s

def span_take_ok(+to: Maybe<&2, B.Way>, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat,
  +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +dir: Game.Rot, +f: B.From, +item: M.Item, +z: Zone,
  ok: MaybeFine(z, Some{B.Stock{sand, coal, silicon, take, turn, buffer, count, had}})) ->
    MaybeNew(z, B.span_take(to, sand, coal, silicon, take, turn, buffer, count, had, dir, f, item)):
  guard_ok(Nat.is_lt(Nat.add(sand, Nat.add(coal, silicon)), 10n) && (B.link_of(f) || B.not_ahead(to, dir)),
    B.stock_add(item, sand, coal, silicon, take, turn, buffer, count, had), z,
    e => stock_add_ok(item, sand, coal, silicon, take, turn, buffer, count, had, z, ok,
      pick_ten(item, sand, coal, silicon, sum_ten(sand, coal, silicon,
        lt_covers(Nat.add(sand, Nat.add(coal, silicon)), 10n,
          M.left(Nat.is_lt(Nat.add(sand, Nat.add(coal, silicon)), 10n), B.link_of(f) || B.not_ahead(to, dir), e))))))

def tray_in_ok(ok: Bool, item: M.Item, count: Nat, cool: Nat, warm: Nat, turn: Nat, -full: Bool, -last: Maybe<&2, M.Item>,
  +z: Zone, fine: MaybeFine(z, Some{B.Tray{last, count, full, cool, warm, turn}}),
  few: M.Yes(ok) -> I.covers(1n+count, 10n)) -> MaybeNew(z, B.tray_in(ok, item, count, cool, warm, turn)):
  match ok:
    case True{}:
      (x, r) = fine
      ((few({==}), r), ({==}, {==}))
    case False{}:
      Unit{}

def tray_take_ok(+dock: B.Dock, +front: Maybe<&2, Nat>, +last: Maybe<&2, M.Item>, +count: Nat, +full: Bool, +cool: Nat,
  +warm: Nat, +turn: Nat, +f: B.From, +item: M.Item, +z: Zone,
  ok: MaybeFine(z, Some{B.Tray{last, count, full, cool, warm, turn}})) ->
    MaybeNew(z, B.tray_take(dock, front, last, count, cool, warm, turn, f, item)):
  +x4 = {Nat.is_lt(count, 10n) && Bool.not(B.is_place(front, B.index_of(f))) : Bool}
  +x3 = {Nat.is_eq(count, 0n) || B.is_item(last, item) : Bool}
  +x2 = {Nat.is_eq(warm, 0n) : Bool}
  tray_in_ok(B.loads(dock) && (x2 && (x3 && x4)), item, count, cool, warm, turn, full, last, z, ok,
    e => lt_covers(count, 10n, M.left(Nat.is_lt(count, 10n), Bool.not(B.is_place(front, B.index_of(f))),
      M.right(x3, x4, M.right(x2, x3 && x4, M.right(B.loads(dock), x2 && (x3 && x4), e))))))

# Whatever takes an item stays within its bounds and is awake.
def take_ok(part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +tock: Bool,
  +z: Zone, ok: MaybeFine(z, cell), fi: I.covers(B.index_of(f), zn(z))) ->
    MaybeNew(z, B.take(part, cell, dir, f, item, tock)):
  match part:
    case None{}:
      Unit{}
    case Some{B.Track{speed, +armored, rot, front, aligned}}:
      match cell:
        case Some{B.Belt{load, +low, nap}}:
          belt_take_ok(M.meet(0n, dir, rot), armored, B.belt_of(f), load, item, low, z)
        case None{}:
          Unit{}
        case Some{B.Smelt{coal, sand, made, progress, turn}}:
          Unit{}
        case Some{B.Held{hd, from, gate, age, sand, coal, silicon}}:
          Unit{}
        case Some{B.Lanes{seen, e, no, w1, s}}:
          Unit{}
        case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{B.Flips{e, no, w1, s}}:
          Unit{}
        case Some{B.Lift{timer, last, partners}}:
          Unit{}
        case Some{B.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Oven{powered, gain, full, near}}:
      match cell:
        case Some{B.Smelt{+coal, +sand, made, progress, turn}}:
          oven_take_ok(coal, sand, made, progress, turn, item, z, ok)
        case None{}:
          Unit{}
        case Some{B.Belt{load, low, nap}}:
          Unit{}
        case Some{B.Held{hd, from, gate, age, sand, coal, silicon}}:
          Unit{}
        case Some{B.Lanes{seen, e, no, w1, s}}:
          Unit{}
        case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{B.Flips{e, no, w1, s}}:
          Unit{}
        case Some{B.Lift{timer, last, partners}}:
          Unit{}
        case Some{B.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Hub{near}}:
      match cell:
        case Some{B.Held{held, from, gate, age, sand, coal, silicon}}:
          hub_take_ok(held, f, item, from, gate, age, sand, coal, silicon, z, ok, fi)
        case None{}:
          Unit{}
        case Some{B.Belt{load, low, nap}}:
          Unit{}
        case Some{B.Smelt{coal, sand, made, progress, turn}}:
          Unit{}
        case Some{B.Lanes{seen, e, no, w1, s}}:
          Unit{}
        case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{B.Flips{e, no, w1, s}}:
          Unit{}
        case Some{B.Lift{timer, last, partners}}:
          Unit{}
        case Some{B.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Cross{+near}}:
      match cell:
        case Some{B.Lanes{+seen, +e, +n, +w, +s}}:
          cross_take_ok(near, seen, e, n, w, s, dir, item, tock, z, ok)
        case None{}:
          Unit{}
        case Some{B.Belt{load, low, nap}}:
          Unit{}
        case Some{B.Smelt{coal, sand, made, progress, turn}}:
          Unit{}
        case Some{B.Held{hd, from, gate, age, sand, coal, silicon}}:
          Unit{}
        case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{B.Flips{e, no, w1, s}}:
          Unit{}
        case Some{B.Lift{timer, last, partners}}:
          Unit{}
        case Some{B.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Span{phase, powered, +to, open, near}}:
      match cell:
        case Some{B.Stock{+sand, +coal, +silicon, +tk, +turn, +buffer, +count, +had}}:
          span_take_ok(to, sand, coal, silicon, tk, turn, buffer, count, had, dir, f, item, z, ok)
        case None{}:
          Unit{}
        case Some{B.Belt{load, low, nap}}:
          Unit{}
        case Some{B.Smelt{coal, sand, made, progress, turn}}:
          Unit{}
        case Some{B.Held{hd, from, gate, age, sand, coal, silicon}}:
          Unit{}
        case Some{B.Lanes{seen, e, no, w1, s}}:
          Unit{}
        case Some{B.Flips{e, no, w1, s}}:
          Unit{}
        case Some{B.Lift{timer, last, partners}}:
          Unit{}
        case Some{B.Tray{last, count, full, cool, warm, turn}}:
          Unit{}
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Gate{kind, set, near}}:
      Unit{}
    case Some{B.Lifter{set, unit, full}}:
      Unit{}
    case Some{B.Stack{+dock, +front, near}}:
      match cell:
        case Some{B.Tray{+last, +count, +full, +cool, +warm, +turn}}:
          tray_take_ok(dock, front, last, count, full, cool, warm, turn, f, item, z, ok)
        case None{}:
          Unit{}
        case Some{B.Belt{load, low, nap}}:
          Unit{}
        case Some{B.Smelt{coal, sand, made, progress, turn}}:
          Unit{}
        case Some{B.Held{hd, from, gate, age, sand, coal, silicon}}:
          Unit{}
        case Some{B.Lanes{seen, e, no, w1, s}}:
          Unit{}
        case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
          Unit{}
        case Some{B.Flips{e, no, w1, s}}:
          Unit{}
        case Some{B.Lift{timer, last, partners}}:
          Unit{}
        case Some{B.Still{}}:
          Unit{}
    case Some{B.Sink{}}:
      Unit{}
    case Some{B.Fixed{}}:
      Unit{}

# ---- Handing over ----

def lose_ok(w: B.Work, -z: Zone, ok: Held(z, w)) -> Held(z, B.lose(w)):
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      ok

def ship_ok(item: M.Item, w: B.Work, -z: Zone, ok: Held(z, w)) -> Held(z, B.ship(item, w)):
  match item w:
    case M.Silicon{} B.Work{cells, done, todo, sold, wrong, lost}:
      ok
    case M.Coal{} B.Work{cells, done, todo, sold, wrong, lost}:
      ok
    case M.Sand{} B.Work{cells, done, todo, sold, wrong, lost}:
      ok

def stored_ok(got: Maybe<&2, B.Cell>, +woke: Bool, me: Maybe<&2, Nat>, +w: B.Work, +z: Zone,
  new: MaybeNew(z, got),
  was: I.covers(M.ones(woke), M.ones(B.asleep(B.cell_at(B.cells_of(w), me)))), ok: Held(z, w)) ->
    Held(z, B.stored(got, woke, me, w)):
  match got:
    case None{}:
      lose_ok(w, z, ok)
    case Some{+c}:
      match me:
        case None{}:
          lose_ok(w, z, ok)
        case Some{+i}:
          put_held(i, c, woke, w, z, new, was, ok)

def toggled(f: B.Sides, d: Game.Rot, -z: Zone) -> New(z, B.toggle(f, d)):
  match f:
    case B.Sides{e, n, w, s}:
      match d:
        case Game.East{}:
          (Unit{}, ({==}, {==}))
        case Game.North{}:
          (Unit{}, ({==}, {==}))
        case Game.West{}:
          (Unit{}, ({==}, {==}))
        case Game.South{}:
          (Unit{}, ({==}, {==}))

def flip_ok(me: Maybe<&2, Nat>, p: B.Pick, +f: B.Sides, +w: B.Work, +z: Zone, ok: Held(z, w)) ->
    Held(z, B.flip(me, p, f, w)):
  match p:
    case B.Go{turn, Some{+d}}:
      stored_ok(Some{B.toggle(f, d)}, False{}, me, w, z, toggled(f, d, z), Unit{}, ok)
    case B.Go{turn, None{}}:
      ok
    case B.Stay{}:
      ok

def fine_at(i: Maybe<&2, Nat>, w: B.Work, +z: Zone, ok: Held(z, w)) -> MaybeFine(z, B.cell_at(B.cells_of(w), i)):
  match i:
    case None{}:
      Unit{}
    case Some{k}:
      match w:
        case B.Work{cells, done, todo, sold, wrong, lost}:
          (good, r) = ok
          good_look(zn(z), cells, k, z, good)

# There are at most n parts.
def Few(+z: Zone, parts: +List<B.Part>) -> Data:
  I.covers(List.length(&2, B.Part, parts), zn(z))

def part_below(i: Maybe<&2, Nat>, +parts: +List<B.Part>, -p: B.Part, +z: Zone, few: Few(z, parts),
  e: {B.part_at(parts, i) == Some{p} : Maybe<&2, B.Part>}) -> I.covers(B.or0(i), zn(z)):
  match i:
    case None{}:
      Unit{}
    case Some{+k}:
      Rep.le_trans(k, 1n+k, zn(z), I.grow(k, k, Rep.le_refl(k)),
        Rep.le_trans(1n+k, List.length(&2, B.Part, parts), zn(z), get_below(B.Part, parts, k, p, e), few))

def hand_take(+part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +me: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From,
  +item: M.Item, +tock: Bool, +w: B.Work, +z: Zone, fi: I.covers(B.index_of(f), zn(z)),
  +ec: {B.cell_at(B.cells_of(w), me) == cell : Maybe<&2, B.Cell>}, +ok: Held(z, w)) ->
    Held(z, B.stored(B.take(part, cell, dir, f, item, tock), B.asleep(cell), me, w)):
  stored_ok(B.take(part, cell, dir, f, item, tock), B.asleep(cell), me, w, z,
    take_ok(part, cell, dir, f, item, tock, z,
      (%ec : MaybeFine(z, _); fine_at(me, w, z, ok)), fi),
    (%Equal.sym(Maybe<&2, B.Cell>, B.cell_at(B.cells_of(w), me), cell, ec) :
      I.covers(M.ones(B.asleep(cell)), M.ones(B.asleep(_)));
     Rep.le_refl(M.ones(B.asleep(cell)))), ok)

def hand_ok(fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, part: Maybe<&2, B.Part>,
  cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +z: Zone, +few: Few(z, parts),
  fi: I.covers(B.index_of(f), zn(z)), ep: {B.part_at(parts, me) == part : Maybe<&2, B.Part>},
  ec: {B.cell_at(B.cells_of(w), me) == cell : Maybe<&2, B.Cell>}, +ok: Held(z, w)) ->
    Held(z, B.hand(fuel, parts, t, me, part, cell, dir, f, item, w)):
  match fuel:
    case 0n:
      lose_ok(w, z, ok)
    case 1n++p:
      match part:
        case Some{B.Gate{+kind, +set, +near}}:
          match cell:
            case Some{B.Flips{+e, +n, +w2, +s}}:
              +pick = {B.plan(kind, B.straight(kind, set, item), dir,
                B.accepts(p, parts, B.cells_of(w), B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)),
                  B.cell_at(B.cells_of(w), B.pick4(near, dir)), dir, B.onward(me, kind, f), item),
                B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))),
                  B.cell_at(B.cells_of(w), B.pick4(near, B.right(dir))), B.right(dir), B.onward(me, kind, f), item),
                B.accepts(p, parts, B.cells_of(w), B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))),
                  B.cell_at(B.cells_of(w), B.pick4(near, B.left(dir))), B.left(dir), B.onward(me, kind, f), item),
                B.Sides{e, n, w2, s}) : B.Pick}
              +v = {B.flip(me, pick, B.Sides{e, n, w2, s}, w) : B.Work}
              hand_ok(p, parts, t, B.target(near, pick), B.part_at(parts, B.target(near, pick)),
                B.cell_at(B.cells_of(v), B.target(near, pick)), B.heading(pick, dir), B.onward(me, kind, f), item, v, z,
                few, part_below(me, parts, B.Gate{kind, set, near}, z, few, ep), {==}, {==},
                flip_ok(me, pick, B.Sides{e, n, w2, s}, w, z, ok))
            case None{}:
              lose_ok(w, z, ok)
            case Some{B.Belt{load, low, nap}}:
              lose_ok(w, z, ok)
            case Some{B.Smelt{coal, sand, made, progress, turn}}:
              lose_ok(w, z, ok)
            case Some{B.Held{hd, from, gate, age, sand, coal, silicon}}:
              lose_ok(w, z, ok)
            case Some{B.Lanes{seen, e, no, w1, s}}:
              lose_ok(w, z, ok)
            case Some{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}}:
              lose_ok(w, z, ok)
            case Some{B.Lift{timer, last, partners}}:
              lose_ok(w, z, ok)
            case Some{B.Tray{last, count, full, cool, warm, turn}}:
              lose_ok(w, z, ok)
            case Some{B.Still{}}:
              lose_ok(w, z, ok)
        case Some{B.Sink{}}:
          ship_ok(item, w, z, ok)
        case None{}:
          hand_take(None{}, cell, me, dir, f, item, B.tock_of(t), w, z, fi, ec, ok)
        case Some{B.Track{+speed, +armored, +rot, +front, +aligned}}:
          hand_take(Some{B.Track{speed, armored, rot, front, aligned}}, cell, me, dir, f, item, B.tock_of(t), w, z, fi, ec, ok)
        case Some{B.Oven{+powered, +gain, +full, +near}}:
          hand_take(Some{B.Oven{powered, gain, full, near}}, cell, me, dir, f, item, B.tock_of(t), w, z, fi, ec, ok)
        case Some{B.Hub{+near}}:
          hand_take(Some{B.Hub{near}}, cell, me, dir, f, item, B.tock_of(t), w, z, fi, ec, ok)
        case Some{B.Cross{+near}}:
          hand_take(Some{B.Cross{near}}, cell, me, dir, f, item, B.tock_of(t), w, z, fi, ec, ok)
        case Some{B.Span{+phase, +powered, +to, +open, +near}}:
          hand_take(Some{B.Span{phase, powered, to, open, near}}, cell, me, dir, f, item, B.tock_of(t), w, z, fi, ec, ok)
        case Some{B.Lifter{+set, +unit, +full}}:
          hand_take(Some{B.Lifter{set, unit, full}}, cell, me, dir, f, item, B.tock_of(t), w, z, fi, ec, ok)
        case Some{B.Stack{+dock, +front, +near}}:
          hand_take(Some{B.Stack{dock, front, near}}, cell, me, dir, f, item, B.tock_of(t), w, z, fi, ec, ok)
        case Some{B.Fixed{}}:
          hand_take(Some{B.Fixed{}}, cell, me, dir, f, item, B.tock_of(t), w, z, fi, ec, ok)

def sent_ok(ok: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item,
  +w: B.Work, +z: Zone, few: Few(z, parts), fi: I.covers(B.index_of(f), zn(z)), h: Held(z, w)) ->
    MaybeHeld(z, B.sent(ok, parts, t, to, dir, f, item, w)):
  match ok:
    case True{}:
      hand_ok(3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, w, z, few, fi, {==},
        {==}, h)
    case False{}:
      Unit{}

def give_ok(+parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item,
  +w: B.Work, +z: Zone, few: Few(z, parts), fi: I.covers(B.index_of(f), zn(z)), h: Held(z, w)) ->
    MaybeHeld(z, B.give(parts, t, to, dir, f, item, w)):
  sent_ok(B.accepts(3n, parts, B.cells_of(w), to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item),
    parts, t, to, dir, f, item, w, z, few, fi, h)

# ---- The search among the neighbours ----

def ways(ws: +List<B.Way>) -> Nat:
  List.length(&2, B.Way, ws)

def FoundOk(j: Nat, o: Maybe<&2, B.Found>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{B.Found{k, to, dir, item}}:
      I.covers(1n+k, j)

def found_ok(item: Maybe<&2, M.Item>, way: B.Way, k: Nat, -j: Nat, rest: Unit -> Maybe<&2, B.Found>,
  now: I.covers(1n+k, j), next: @u:Unit -> FoundOk(j, rest(u))) -> FoundOk(j, B.found(item, way, k, rest)):
  match item:
    case Some{i}:
      match way:
        case B.Way{to, dir}:
          now
    case None{}:
      next(Unit{})

def seek_ok(ws: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>,
  +f: B.From, +o: B.Offer) -> FoundOk(Nat.add(k, ways(ws)), B.seek(ws, k, turn, late, parts, cells, f, o)):
  match ws:
    case Nil{}:
      Unit{}
    case Con{+way, +rest}:
      found_ok(B.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts, cells, f, o, way), way, k,
        Nat.add(k, 1n+ways(rest)), u => B.seek(rest, 1n+k, turn, late, parts, cells, f, o), Rep.below_sum(k, ways(rest)),
        u => (%Equal.sym(Nat, Nat.add(k, 1n+ways(rest)), 1n+Nat.add(k, ways(rest)), A.add_succ(k, ways(rest))) :
            FoundOk(_, B.seek(rest, 1n+k, turn, late, parts, cells, f, o));
          seek_ok(rest, 1n+k, turn, late, parts, cells, f, o)))

def or_early_ok(got: Maybe<&2, B.Found>, ws: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>,
  +f: B.From, +o: B.Offer, x: FoundOk(ways(ws), got)) -> FoundOk(ways(ws), B.or_early(got, ws, turn, parts, cells, f, o)):
  match got:
    case Some{y}:
      x
    case None{}:
      seek_ok(ws, 0n, turn, False{}, parts, cells, f, o)

def scan_ok(+ws: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer) ->
    FoundOk(ways(ws), B.scan(ws, turn, parts, cells, f, o)):
  or_early_ok(B.seek(ws, 0n, turn, True{}, parts, cells, f, o), ws, turn, parts, cells, f, o,
    seek_ok(ws, 0n, turn, True{}, parts, cells, f, o))

def SentOk(+z: Zone, o: Maybe<&2, B.Sent>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{B.Sent{turn, item, w}}:
      M.Both(I.covers(turn, zn(z)), Held(z, w))

def emit_ok(got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +f: B.From, +w: B.Work, +z: Zone,
  +j: Nat, few: Few(z, parts), fi: I.covers(B.index_of(f), zn(z)), x: FoundOk(j, got), le: I.covers(j, zn(z)),
  h: Held(z, w)) -> SentOk(z, B.emit(got, parts, t, f, w)):
  match got:
    case None{}:
      Unit{}
    case Some{B.Found{+k, +to, +dir, +item}}:
      (Rep.le_trans(1n+k, j, zn(z), x, le),
        hand_ok(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir, f,
          item, w, z, few, fi, {==}, {==}, h))

def unload_ok(+parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +turn: Nat, +o: B.Offer, +w: B.Work,
  +z: Zone, few: Few(z, parts), fi: I.covers(me, zn(z)), le: I.covers(ways(near), zn(z)), h: Held(z, w)) ->
    SentOk(z, B.unload(parts, t, me, near, turn, o, w)):
  emit_ok(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), o), parts, t, B.plain(me), w, z, ways(near), few, fi,
    scan_ok(near, turn, parts, B.cells_of(w), B.plain(me), o), le, h)

# ---- One update of each block ----

# An updated cell that is awake, not yet stored.
def Went(+z: Zone, r: B.Moved) -> Data:
  match r:
    case B.Moved{c, w}:
      M.Both(New(z, c), Held(z, w))

def todo_of(w: B.Work) -> +List<Nat>:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      todo

# The updated cell may weigh one more than the old one: the update itself is one less to do.
def Updated(+z: Zone, +i: Nat, r: B.Moved) -> Data:
  match r:
    case B.Moved{+c, +w}:
      M.Both(Fine(zn(z), zl(z), c), M.Both(Held(z, w),
        I.covers(Nat.add(twice(M.len(todo_of(w))), tired(put(B.cells_of(w), i, c))), 1n+zm(z))))

def held_fuel(w: B.Work, -z: Zone, ok: Held(z, w)) ->
    I.covers(Nat.add(twice(M.len(todo_of(w))), tired(B.cells_of(w))), zm(z)):
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      (x1, r1) = ok
      (x2, r2) = r1
      (x3, r3) = r2
      (x4, x5) = r3
      x5

def drop_le(+a: Nat, +s: Nat, +b: Nat, x: I.covers(Nat.add(a, s), b)) -> I.covers(a, b):
  Rep.le_trans(a, Nat.add(a, s), b, I.base(a, s), x)

def went(+z: Zone, +i: Nat, r: B.Moved, ok: Went(z, r)) -> Updated(z, i, r):
  match r:
    case B.Moved{+c, +w}:
      (new, +held) = ok
      (fine, awake) = new
      (fine, (held,
        Rep.le_trans(Nat.add(twice(M.len(todo_of(w))), tired(put(B.cells_of(w), i, c))),
          Nat.add(twice(M.len(todo_of(w))), tired(B.cells_of(w))), 1n+zm(z),
          I.combine(twice(M.len(todo_of(w))), twice(M.len(todo_of(w))), tired(put(B.cells_of(w), i, c)),
            tired(B.cells_of(w)), Rep.le_refl(twice(M.len(todo_of(w)))),
            drop_le(tired(put(B.cells_of(w), i, c)), of(~(+c => tired_w(c)), look(B.cells_of(w), i)),
              tired(B.cells_of(w)), tired_new(B.cells_of(w), i, c, awake))),
          I.grow(Nat.add(twice(M.len(todo_of(w))), tired(B.cells_of(w))), zm(z), held_fuel(w, z, held)))))

# A cell whose weight grew by at most one.
def slight(+old: B.Cell, +c: B.Cell, +w: B.Work, +z: Zone, +i: Nat, fine: Fine(zn(z), zl(z), c),
  +held: Held(z, w), at: {look(B.cells_of(w), i) == Some{old} : Maybe<&2, B.Cell>},
  le: I.covers(tired_w(c), 1n+tired_w(old))) -> Updated(z, i, B.Moved{c, w}):
  (fine, (held,
    lin1([tired_w(c), tired_w(old), tired(put(B.cells_of(w), i, c)), tired(B.cells_of(w)),
        twice(M.len(todo_of(w))), zm(z)],
      P{P{V{2n}, V{1n}}, P{V{0n}, P{V{4n}, V{3n}}}},
      P{P{V{0n}, V{3n}}, P{P{K{1n}, V{1n}}, V{5n}}},
      P{V{4n}, V{2n}}, P{K{1n}, V{5n}}, {==},
      I.combine(Nat.add(tired(put(B.cells_of(w), i, c)), tired_w(old)),
        Nat.add(tired_w(c), tired(B.cells_of(w))),
        Nat.add(tired_w(c), Nat.add(twice(M.len(todo_of(w))), tired(B.cells_of(w)))),
        Nat.add(1n+tired_w(old), zm(z)),
        (%at : I.covers(Nat.add(tired(put(B.cells_of(w), i, c)), of(~(+c => tired_w(c)), _)),
            Nat.add(tired_w(c), tired(B.cells_of(w))));
          sum_put(~(+c => tired_w(c)), B.cells_of(w), i, c)),
        I.combine(tired_w(c), 1n+tired_w(old), Nat.add(twice(M.len(todo_of(w))), tired(B.cells_of(w))),
          zm(z), le, held_fuel(w, z, held))))))

def still_ok(+c: B.Cell, +w: B.Work, +z: Zone, +i: Nat, fine: Fine(zn(z), zl(z), c), held: Held(z, w),
  at: {look(B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}) -> Updated(z, i, B.Moved{c, w}):
  slight(c, c, w, z, i, fine, held, at, I.grow(tired_w(c), tired_w(c), Rep.le_refl(tired_w(c))))

# ---- Belts ----

def LaneOk(+z: Zone, ln: B.Lane) -> Data:
  match ln:
    case B.Lane{me, front, rot}:
      I.covers(me, zn(z))

def exits_ok(end: Bool, +parts: +List<B.Part>, +t: B.Tick, ln: B.Lane, +item: M.Item, +w: B.Work, +z: Zone,
  few: Few(z, parts), fi: LaneOk(z, ln), h: Held(z, w)) -> MaybeHeld(z, B.exits(end, parts, t, ln, item, w)):
  match end:
    case True{}:
      match ln:
        case B.Lane{+me, +front, +rot}:
          give_ok(parts, t, front, rot, B.From{me, True{}, False{}, False{}, False{}, False{}}, item, w, z, few, fi, h)
    case False{}:
      Unit{}

def leave_ok(+p: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +item: M.Item, +w: B.Work, +z: Zone,
  few: Few(z, parts), fi: LaneOk(z, ln), h: Held(z, w)) -> MaybeHeld(z, B.leave(p, parts, t, ln, item, w)):
  exits_ok(U32.is_le(M.one(), p), parts, t, ln, item, w, z, few, fi, h)

def one_ok(gone: Maybe<&2, B.Work>, a: M.Item, +p: U32, w: B.Work, -z: Zone, s: MaybeHeld(z, gone), h: Held(z, w)) ->
    Went(z, B.one.go(gone, a, p, w)):
  match gone:
    case Some{v}:
      ((Unit{}, ({==}, {==})), s)
    case None{}:
      ((Unit{}, ({==}, {==})), h)

def move1_ok(+a: M.Item, +p: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +z: Zone,
  few: Few(z, parts), fi: LaneOk(z, ln), +h: Held(z, w)) -> Went(z, B.move1(a, p, parts, t, ln, w)):
  one_ok(B.leave(p, parts, t, ln, a, w), a, p, w, z, leave_ok(p, parts, t, ln, a, w, z, few, fi, h), h)

def two_ok(gone: Maybe<&2, B.Work>, a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32,
  +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, w: B.Work, +z: Zone, few: Few(z, parts), fi: LaneOk(z, ln),
  s: MaybeHeld(z, gone), h: Held(z, w)) -> Went(z, B.two.go(gone, a, p, b, q, speed, lim, parts, t, ln, w)):
  match gone:
    case Some{+v}:
      move1_ok(b, M.lead(q, speed, lim), parts, t, ln, v, z, few, fi, s)
    case None{}:
      ((Unit{}, ({==}, {==})), h)

def move2_ok(+a: M.Item, +p: U32, +b: M.Item, +q: U32, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick,
  +ln: B.Lane, +w: B.Work, +z: Zone, +few: Few(z, parts), +fi: LaneOk(z, ln), +h: Held(z, w)) ->
    Went(z, B.move2(a, p, b, q, speed, lim, parts, t, ln, w)):
  two_ok(B.leave(p, parts, t, ln, a, w), a, p, b, q, speed, lim, parts, t, ln, w, z, few, fi,
    leave_ok(p, parts, t, ln, a, w, z, few, fi, h), h)

def three_ok(gone: Maybe<&2, B.Work>, a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32,
  +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, w: B.Work, +z: Zone, few: Few(z, parts),
  fi: LaneOk(z, ln), s: MaybeHeld(z, gone), h: Held(z, w)) ->
    Went(z, B.three.go(gone, a, p, b, q, c, r, speed, lim, parts, t, ln, w)):
  match gone:
    case Some{+v}:
      move2_ok(b, M.lead(q, speed, lim), c, r, speed, lim, parts, t, ln, v, z, few, fi, s)
    case None{}:
      ((Unit{}, ({==}, {==})), h)

def move3_ok(+a: M.Item, +p: U32, +b: M.Item, +q: U32, +c: M.Item, +r: U32, +speed: U32, +lim: U32,
  +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane, +w: B.Work, +z: Zone, +few: Few(z, parts), +fi: LaneOk(z, ln),
  +h: Held(z, w)) -> Went(z, B.move3(a, p, b, q, c, r, speed, lim, parts, t, ln, w)):
  three_ok(B.leave(p, parts, t, ln, a, w), a, p, b, q, c, r, speed, lim, parts, t, ln, w, z, few, fi,
    leave_ok(p, parts, t, ln, a, w, z, few, fi, h), h)

def eq_le(+nap: Nat, e: M.Yes(Nat.is_eq(nap, 59n))) -> M.Yes(Nat.is_le(59n, nap)):
  %Equal.sym(Nat, nap, 59n, A.eq_of_is_eq(nap, 59n, e)) : M.Yes(Nat.is_le(59n, _))
  {==}

def ones_mono(a: Bool, b: Bool, both: M.Yes(a) -> M.Yes(b)) -> I.covers(M.ones(a), M.ones(b)):
  match a b:
    case False{} b:
      Unit{}
    case True{} True{}:
      Unit{}
    case True{} False{}:
      M.clash(both({==}))

# One more empty update weighs at most one more.
def doze_weight(tired: Bool, +nap: Nat) ->
    I.covers(tired_w(B.Belt{M.Empty{}, M.one(), M.doze(tired, nap)}), 1n+tired_w(B.Belt{M.Empty{}, M.one(), nap})):
  match tired:
    case True{}:
      lin1([M.ones(Nat.is_eq(nap, 59n)), M.ones(Nat.is_le(58n, nap)), M.ones(Nat.is_eq(nap, 60n)), M.ones(Nat.is_le(59n, nap))],
        P{V{0n}, V{1n}}, P{V{3n}, K{1n}}, P{V{0n}, V{1n}},
        P{K{1n}, P{V{2n}, V{3n}}}, {==},
        I.combine(M.ones(Nat.is_eq(nap, 59n)), M.ones(Nat.is_le(59n, nap)), M.ones(Nat.is_le(58n, nap)), 1n,
          ones_mono(Nat.is_eq(nap, 59n), Nat.is_le(59n, nap), e => eq_le(nap, e)), ones_le(Nat.is_le(58n, nap))))
    case False{}:
      I.grow(tired_w(B.Belt{M.Empty{}, M.one(), nap}), tired_w(B.Belt{M.Empty{}, M.one(), nap}),
        Rep.le_refl(tired_w(B.Belt{M.Empty{}, M.one(), nap})))

def roll_ok(load: M.Load, +low: U32, +nap: Nat, +speed: U32, +lim: U32, +parts: +List<B.Part>, +t: B.Tick, +ln: B.Lane,
  +w: B.Work, +z: Zone, +i: Nat, +few: Few(z, parts), +fi: LaneOk(z, ln), nap60: I.covers(nap, 60n),
  +h: Held(z, w), at: {look(B.cells_of(w), i) == Some{B.Belt{load, low, nap}} : Maybe<&2, B.Cell>}) ->
    Updated(z, i, B.roll(load, nap, speed, lim, parts, t, ln, w)):
  match load:
    case M.Empty{}:
      slight(B.Belt{M.Empty{}, low, nap}, B.Belt{M.Empty{}, M.one(), M.doze(Nat.is_lt(nap, 60n), nap)}, w, z, i,
        M.doze_ok(Nat.is_lt(nap, 60n), nap, {==}, nap60), h, at, doze_weight(Nat.is_lt(nap, 60n), nap))
    case M.One{+a, +p}:
      went(z, i, B.move1(a, M.lead(p, speed, lim), parts, t, ln, w),
        move1_ok(a, M.lead(p, speed, lim), parts, t, ln, w, z, few, fi, h))
    case M.Two{+a, +p, +b, +q}:
      went(z, i, B.move2(a, M.lead(p, speed, lim), b, q, speed, lim, parts, t, ln, w),
        move2_ok(a, M.lead(p, speed, lim), b, q, speed, lim, parts, t, ln, w, z, few, fi, h))
    case M.Three{+a, +p, +b, +q, +c, +r}:
      went(z, i, B.move3(a, M.lead(p, speed, lim), b, q, c, r, speed, lim, parts, t, ln, w),
        move3_ok(a, M.lead(p, speed, lim), b, q, c, r, speed, lim, parts, t, ln, w, z, few, fi, h))

# ---- Smelters ----

def Kiln(+z: Zone, +coal: Nat, +sand: Nat, +made: Nat, +turn: Nat) -> Data:
  M.Both(I.covers(coal, 10n), M.Both(I.covers(sand, 10n), M.Both(I.covers(made, 10n), I.covers(turn, zn(z)))))

def crafted_ok(out: Maybe<&2, B.Sent>, -coal: Nat, -sand: Nat, +made: Nat, progress: U32, -turn: Nat, w: B.Work,
  -z: Zone, s: SentOk(z, out), k: Kiln(z, coal, sand, 1n+made, turn), h: Held(z, w)) ->
    Went(z, B.crafted(out, coal, sand, made, progress, turn, w)):
  match out:
    case Some{B.Sent{j, item, v}}:
      (tj, held) = s
      (x1, r1) = k
      (x2, r2) = r1
      (x3, x4) = r2
      (((x1, (x2, (I.grow(made, 9n, x3), tj))), ({==}, {==})), held)
    case None{}:
      ((k, ({==}, {==})), h)

def dumped_ok(out: Maybe<&2, B.Sent>, -coal: Nat, -sand: Nat, +made: Nat, progress: U32, -turn: Nat, w: B.Work,
  -z: Zone, s: SentOk(z, out), k: Kiln(z, coal, sand, 1n+made, turn), h: Held(z, w)) ->
    Went(z, B.dumped(out, coal, sand, made, progress, turn, w)):
  match out:
    case Some{B.Sent{j, item, v}}:
      (tj, held) = s
      (x1, r1) = k
      (x2, r2) = r1
      (x3, x4) = r2
      (((x1, (x2, (I.grow(made, 9n, x3), tj))), ({==}, {==})), held)
    case None{}:
      ((k, ({==}, {==})), h)

def heat_ok(unfinished: Bool, +coal: Nat, +sand: Nat, +made: Nat, +progress: U32, +full: U32, +turn: Nat,
  +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work, +z: Zone, few: Few(z, parts),
  fi: I.covers(me, zn(z)), le: I.covers(ways(near), zn(z)), +up: I.covers(1n+made, 10n),
  k: Kiln(z, 1n+coal, 2n+sand, made, turn), +h: Held(z, w)) ->
    Went(z, B.heat(unfinished, coal, sand, made, progress, full, turn, parts, t, me, near, w)):
  match unfinished:
    case True{}:
      ((k, ({==}, {==})), h)
    case False{}:
      (x1, r1) = k
      (x2, r2) = r1
      (x3, x4) = r2
      crafted_ok(B.unload(parts, t, me, near, turn, B.silicon_only(), w), coal, sand, made,
        M.within((progress - full : U32)), turn, w, z,
        unload_ok(parts, t, me, near, turn, B.silicon_only(), w, z, few, fi, le, h),
        (I.grow(coal, 9n, x1), (I.grow(sand, 9n, I.grow(sand, 8n, x2)), (up, x4))), h)

def cook_ok(ready: Bool, coal: Nat, sand: Nat, +made: Nat, +progress: U32, +turn: Nat, +gain: U32, +full: U32,
  +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work, +z: Zone, few: Few(z, parts),
  fi: I.covers(me, zn(z)), le: I.covers(ways(near), zn(z)), up: M.Yes(ready) -> I.covers(1n+made, 10n),
  k: Kiln(z, coal, sand, made, turn), h: Held(z, w)) ->
    Went(z, B.cook(ready, coal, sand, made, progress, turn, gain, full, parts, t, me, near, w)):
  match ready coal sand:
    case True{} 1n++c 2n++s:
      heat_ok(U32.is_lt(M.rounded((progress + gain : U32)), full), c, s, made, M.rounded((progress + gain : U32)), full,
        turn, parts, t, me, near, w, z, few, fi, le, up({==}), k, h)
    case True{} 0n s:
      ((k, ({==}, {==})), h)
    case True{} 1n+c 0n:
      ((k, ({==}, {==})), h)
    case True{} 1n+c 1n:
      ((k, ({==}, {==})), h)
    case False{} c s:
      ((k, ({==}, {==})), h)

def dump_ok(fire: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, r: B.Moved, +z: Zone,
  few: Few(z, parts), fi: I.covers(me, zn(z)), le: I.covers(ways(near), zn(z)), ok: Went(z, r)) ->
    Went(z, B.dump(fire, parts, t, me, near, r)):
  match fire:
    case False{}:
      ok
    case True{}:
      match r:
        case B.Moved{B.Smelt{+coal, +sand, 1n++made, +progress, +turn}, +w}:
          (new, +held) = ok
          (fine, awake) = new
          dumped_ok(B.unload(parts, t, me, near, turn, B.silicon_only(), w), coal, sand, made, progress, turn, w, z,
            unload_ok(parts, t, me, near, turn, B.silicon_only(), w, z, few, fi, le, held), fine, held)
        case B.Moved{B.Smelt{coal, sand, 0n, progress, turn}, w}:
          ok
        case B.Moved{B.Belt{load, low, nap}, w}:
          ok
        case B.Moved{B.Held{hd, from, gate, age, sand, coal, silicon}, w}:
          ok
        case B.Moved{B.Lanes{seen, e, no, w1, s}, w}:
          ok
        case B.Moved{B.Stock{sand, coal, silicon, tk, turn, buffer, count, had}, w}:
          ok
        case B.Moved{B.Flips{e, no, w1, s}, w}:
          ok
        case B.Moved{B.Lift{timer, last, partners}, w}:
          ok
        case B.Moved{B.Tray{last, count, full, cool, warm, turn}, w}:
          ok
        case B.Moved{B.Still{}, w}:
          ok

# ---- Routers and distributors ----

def Hold(+z: Zone, +from: Nat, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat) -> Data:
  M.Both(I.covers(from, zn(z)), M.Both(I.covers(age, 8n), M.Both(I.covers(sand, zn(z)),
    M.Both(I.covers(coal, zn(z)), I.covers(silicon, zn(z))))))

def emptied_ok(item: M.Item, k: Nat, sand: Nat, coal: Nat, silicon: Nat, -from: Nat, -age: Nat, -z: Zone,
  j: I.covers(k, zn(z)), h: Hold(z, from, age, sand, coal, silicon)) -> New(z, B.emptied(item, k, sand, coal, silicon)):
  match item:
    case M.Sand{}:
      (x1, r1) = h
      (x2, r2) = r1
      (x3, r3) = r2
      (x4, x5) = r3
      ((Unit{}, (Unit{}, (j, (x4, x5)))), ({==}, {==}))
    case M.Coal{}:
      (x1, r1) = h
      (x2, r2) = r1
      (x3, r3) = r2
      (x4, x5) = r3
      ((Unit{}, (Unit{}, (x3, (j, x5)))), ({==}, {==}))
    case M.Silicon{}:
      (x1, r1) = h
      (x2, r2) = r1
      (x3, r3) = r2
      (x4, x5) = r3
      ((Unit{}, (Unit{}, (x3, (x4, j)))), ({==}, {==}))

def hub_send_ok(go: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, gate: Bool, +age: Nat,
  +sand: Nat, +coal: Nat, +silicon: Nat, +k: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +z: Zone,
  few: Few(z, parts), fi: I.covers(me, zn(z)), j: I.covers(1n+k, zn(z)),
  o: Hold(z, from, age, sand, coal, silicon), h: Held(z, w)) ->
    Went(z, B.hub_send(go, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w)):
  match go:
    case True{}:
      (emptied_ok(item, 1n+k, sand, coal, silicon, from, age, z, j, o),
        hand_ok(3n, parts, t, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, B.cells_of(w), to), dir,
          B.plain(me), item, w, z, few, fi, {==}, {==}, h))
    case False{}:
      ((o, ({==}, {==})), h)

def hub_go_ok(got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, +gate: Bool,
  +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat, +w: B.Work, +z: Zone, +j: Nat, few: Few(z, parts),
  fi: I.covers(me, zn(z)), x: FoundOk(j, got), le: I.covers(j, zn(z)),
  o: Hold(z, from, age, sand, coal, silicon), h: Held(z, w)) ->
    Went(z, B.hub_go(got, parts, t, me, item, from, gate, age, sand, coal, silicon, w)):
  match got:
    case None{}:
      ((o, ({==}, {==})), h)
    case Some{B.Found{+k, +to, +dir, it}}:
      hub_send_ok(Nat.is_le(8n, age) || Bool.not(B.slow(List.get(&2, B.Part, parts, to))), parts, t, me, item, from,
        gate, age, sand, coal, silicon, k, to, dir, w, z, few, fi, Rep.le_trans(1n+k, j, zn(z), x, le), o, h)

def min_le(+a: Nat, +b: Nat) -> I.covers(Nat.min(a, b), a):
  match a b:
    case 0n b:
      Unit{}
    case 1n+p 0n:
      Unit{}
    case 1n+p 1n+q:
      min_le(p, q)

def hub_ok(held: Maybe<&2, M.Item>, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat,
  +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work, +z: Zone, few: Few(z, parts),
  fi: I.covers(me, zn(z)), le: I.covers(ways(near), zn(z)), o: Hold(z, from, age, sand, coal, silicon),
  h: Held(z, w)) -> Went(z, B.hub(held, from, gate, age, sand, coal, silicon, parts, t, me, near, w)):
  match held:
    case None{}:
      ((o, ({==}, {==})), h)
    case Some{+i}:
      (x1, r1) = o
      (x2, r2) = r1
      hub_go_ok(B.scan(near, B.cycle(i, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(i, B.skip_if(gate, from))),
        parts, t, me, i, from, gate, Nat.min(8n, 1n+age), sand, coal, silicon, w, z, ways(near), few, fi,
        scan_ok(near, B.cycle(i, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(i, B.skip_if(gate, from))),
        le, (x1, (min_le(8n, 1n+age), r2)), h)

# ---- Junctions ----

def PassOk(+z: Zone, k: Nat, +cap: Nat, p: B.Passed) -> Data:
  match p:
    case B.Passed{+rest, w}:
      M.Both(Queue(k, cap, rest), Held(z, w))

def ripe_ok(ripe: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item,
  +w: B.Work, +z: Zone, few: Few(z, parts), fi: I.covers(B.index_of(f), zn(z)), h: Held(z, w)) ->
    MaybeHeld(z, B.ripe_give(ripe, parts, t, to, dir, f, item, w)):
  match ripe:
    case True{}:
      give_ok(parts, t, to, dir, f, item, w, z, few, fi, h)
    case False{}:
      Unit{}

def lane_go_ok(got: Maybe<&2, B.Work>, item: M.Item, +age: Nat, +rest: +List<B.Parcel>, w: B.Work, -z: Zone, +k: Nat,
  -cap: Nat, s: MaybeHeld(z, got), q: Queue(k, cap, B.Parcel{item, age} <> rest), h: Held(z, w)) ->
    PassOk(z, k, cap, B.lane_go(got, item, age, rest, w)):
  match got:
    case Some{v}:
      (x, y) = q
      (a, b) = y
      ((Rep.le_trans(B.qlen(rest), 1n+B.qlen(rest), k, I.grow(B.qlen(rest), B.qlen(rest), Rep.le_refl(B.qlen(rest))), x), b), s)
    case None{}:
      (q, h)

def lane_ok(q: +List<B.Parcel>, +wait: Nat, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot,
  +f: B.From, +w: B.Work, +z: Zone, +k: Nat, -cap: Nat, few: Few(z, parts), fi: I.covers(B.index_of(f), zn(z)),
  o: Queue(k, cap, q), +h: Held(z, w)) -> PassOk(z, k, cap, B.lane(q, wait, parts, t, to, dir, f, w)):
  match q:
    case Nil{}:
      ((Unit{}, Unit{}), h)
    case Con{B.Parcel{+item, +age}, +rest}:
      lane_go_ok(B.ripe_give(Nat.is_le(wait, age), parts, t, to, dir, f, item, w), item, age, rest, w, z, k, cap,
        ripe_ok(Nat.is_le(wait, age), parts, t, to, dir, f, item, w, z, few, fi, h), o, h)

def older_len(q: +List<B.Parcel>, +cap: Nat) -> {B.qlen(B.older(q, cap)) == B.qlen(q) : Nat}:
  match q:
    case Nil{}:
      {==}
    case Con{B.Parcel{item, age}, rest}:
      Equal.cong(Nat, Nat, n => 1n+n, B.qlen(B.older(rest, cap)), B.qlen(rest), older_len(rest, cap))

def older_ages(q: +List<B.Parcel>, +cap: Nat) -> Ages(cap, B.older(q, cap)):
  match q:
    case Nil{}:
      Unit{}
    case Con{B.Parcel{item, age}, rest}:
      (min_le(cap, 1n+age), older_ages(rest, cap))

def older_ok(+q: +List<B.Parcel>, +cap: Nat, +k: Nat, o: Queue(k, cap, q)) -> Queue(k, cap, B.older(q, cap)):
  (x, y) = o
  ((%Equal.sym(Nat, B.qlen(B.older(q, cap)), B.qlen(q), older_len(q, cap)) : I.covers(_, k); x), older_ages(q, cap))

def Q(+q: +List<B.Parcel>) -> Data:
  Queue(6n, 26n, q)

def cross_s_ok(ps: B.Passed, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +t: B.Tick, +z: Zone,
  o: PassOk(z, 6n, 26n, ps), a: Q(e), b: Q(n), c: Q(w)) -> Went(z, B.cross_s(ps, e, n, w, t)):
  match ps:
    case B.Passed{+s, v}:
      (x, h) = o
      (((older_ok(e, 26n, 6n, a), (older_ok(n, 26n, 6n, b), (older_ok(w, 26n, 6n, c), older_ok(s, 26n, 6n, x)))), ({==}, {==})), h)

def cross_w_ok(pw: B.Passed, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>,
  +t: B.Tick, +me: Nat, +near: B.Four, +z: Zone, few: Few(z, parts), fi: I.covers(me, zn(z)),
  o: PassOk(z, 6n, 26n, pw), a: Q(e), b: Q(n), d: Q(s)) -> Went(z, B.cross_w(pw, e, n, s, parts, t, me, near)):
  match pw:
    case B.Passed{+w, +v}:
      (x, h) = o
      cross_s_ok(B.lane(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), v), e, n, w, t, z,
        lane_ok(s, 26n, parts, t, B.pick4(near, Game.South{}), Game.South{}, B.plain(me), v, z, 6n, 26n, few, fi, d, h),
        a, b, x)

def cross_n_ok(pn: B.Passed, +e: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>,
  +t: B.Tick, +me: Nat, +near: B.Four, +z: Zone, +few: Few(z, parts), +fi: I.covers(me, zn(z)),
  o: PassOk(z, 6n, 26n, pn), a: Q(e), c: Q(w), d: Q(s)) -> Went(z, B.cross_n(pn, e, w, s, parts, t, me, near)):
  match pn:
    case B.Passed{+n, +v}:
      (x, h) = o
      cross_w_ok(B.lane(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), v), e, n, s, parts, t, me,
        near, z, few, fi,
        lane_ok(w, 26n, parts, t, B.pick4(near, Game.West{}), Game.West{}, B.plain(me), v, z, 6n, 26n, few, fi, c, h),
        a, x, d)

def cross_e_ok(pe: B.Passed, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>,
  +t: B.Tick, +me: Nat, +near: B.Four, +z: Zone, +few: Few(z, parts), +fi: I.covers(me, zn(z)),
  o: PassOk(z, 6n, 26n, pe), b: Q(n), c: Q(w), d: Q(s)) -> Went(z, B.cross_e(pe, n, w, s, parts, t, me, near)):
  match pe:
    case B.Passed{+e, +v}:
      (x, h) = o
      cross_n_ok(B.lane(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), v), e, w, s, parts, t,
        me, near, z, few, fi,
        lane_ok(n, 26n, parts, t, B.pick4(near, Game.North{}), Game.North{}, B.plain(me), v, z, 6n, 26n, few, fi, b, h),
        x, c, d)

def cross_ok(+e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, +parts: +List<B.Part>,
  +t: B.Tick, +me: Nat, +near: B.Four, +v: B.Work, +z: Zone, +few: Few(z, parts), +fi: I.covers(me, zn(z)),
  a: Q(e), b: Q(n), c: Q(w), d: Q(s), h: Held(z, v)) -> Went(z, B.cross(e, n, w, s, parts, t, me, near, v)):
  cross_e_ok(B.lane(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v), n, w, s, parts, t, me,
    near, z, few, fi,
    lane_ok(e, 26n, parts, t, B.pick4(near, Game.East{}), Game.East{}, B.plain(me), v, z, 6n, 26n, few, fi, a, h), b, c, d)

# ---- Bridges and phase conveyors ----

def Ten(+a: Nat, +b: Nat, +c: Nat) -> Data:
  M.Both(I.covers(a, 10n), M.Both(I.covers(b, 10n), I.covers(c, 10n)))

# What was taken can be put back.
def Back(i: Maybe<&2, M.Item>, +a: Nat, +b: Nat, +c: Nat) -> Data:
  match i:
    case None{}:
      Unit
    case Some{x}:
      I.covers(1n+B.pick3(x, a, b, c), 10n)

def TakenOk(t: B.Taken) -> Data:
  match t:
    case B.Taken{item, +sand, +coal, +silicon, take}:
      M.Both(Ten(sand, coal, silicon), Back(item, sand, coal, silicon))

def take_sand_ok(sand: Nat, coal: Nat, silicon: Nat, x: I.covers(sand, 10n), y: I.covers(coal, 10n),
  v: I.covers(silicon, 10n)) -> TakenOk(B.take_sand(sand, coal, silicon)):
  match sand coal silicon:
    case 1n++p c s:
      +u = x
      ((I.grow(p, 9n, u), (y, v)), u)
    case 0n 1n++p s:
      +u = y
      ((Unit{}, (I.grow(p, 9n, u), v)), u)
    case 0n 0n 1n++p:
      +u = v
      ((Unit{}, (Unit{}, I.grow(p, 9n, u))), u)
    case 0n 0n 0n:
      ((Unit{}, (Unit{}, Unit{})), Unit{})

def take_coal_ok(coal: Nat, silicon: Nat, sand: Nat, y: I.covers(coal, 10n), v: I.covers(silicon, 10n),
  x: I.covers(sand, 10n)) -> TakenOk(B.take_coal(coal, silicon, sand)):
  match coal silicon sand:
    case 1n++p s a:
      +u = y
      ((x, (I.grow(p, 9n, u), v)), u)
    case 0n 1n++p a:
      +u = v
      ((x, (Unit{}, I.grow(p, 9n, u))), u)
    case 0n 0n 1n++p:
      +u = x
      ((I.grow(p, 9n, u), (Unit{}, Unit{})), u)
    case 0n 0n 0n:
      ((Unit{}, (Unit{}, Unit{})), Unit{})

def take_silicon_ok(silicon: Nat, sand: Nat, coal: Nat, v: I.covers(silicon, 10n), x: I.covers(sand, 10n),
  y: I.covers(coal, 10n)) -> TakenOk(B.take_silicon(silicon, sand, coal)):
  match silicon sand coal:
    case 1n++p a c:
      +u = v
      ((x, (y, I.grow(p, 9n, u))), u)
    case 0n 1n++p c:
      +u = x
      ((I.grow(p, 9n, u), (y, Unit{})), u)
    case 0n 0n 1n++p:
      +u = y
      ((Unit{}, (I.grow(p, 9n, u), Unit{})), u)
    case 0n 0n 0n:
      ((Unit{}, (Unit{}, Unit{})), Unit{})

def take3_ok(take: M.Item, sand: Nat, coal: Nat, silicon: Nat, o: Ten(sand, coal, silicon)) ->
    TakenOk(B.take3(take, sand, coal, silicon)):
  match take:
    case M.Sand{}:
      (x, r) = o
      (y, v) = r
      take_sand_ok(sand, coal, silicon, x, y, v)
    case M.Coal{}:
      (x, r) = o
      (y, v) = r
      take_coal_ok(coal, silicon, sand, y, v, x)
    case M.Silicon{}:
      (x, r) = o
      (y, v) = r
      take_silicon_ok(silicon, sand, coal, v, x, y)

# A queue with room for the item that comes.
def Roomy(t: B.Taken, +q: +List<B.Parcel>) -> Data:
  match t:
    case B.Taken{None{}, sand, coal, silicon, take}:
      Queue(14n, 74n, q)
    case B.Taken{Some{i}, sand, coal, silicon, take}:
      M.Both(M.Yes(Nat.is_lt(B.qlen(q), 14n)), Queue(14n, 74n, q))

def roomy_any(t: B.Taken, -q: +List<B.Parcel>, e: M.Yes(Nat.is_lt(B.qlen(q), 14n)), o: Queue(14n, 74n, q)) -> Roomy(t, q):
  match t:
    case B.Taken{None{}, sand, coal, silicon, take}:
      o
    case B.Taken{Some{i}, sand, coal, silicon, take}:
      (e, o)

def room_take_ok(room: Bool, +take: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, -q: +List<B.Parcel>,
  e: {Nat.is_lt(B.qlen(q), 14n) == room : Bool}, o: Ten(sand, coal, silicon), x: Queue(14n, 74n, q)) ->
    M.Both(TakenOk(B.room_take(room, take, sand, coal, silicon)), Roomy(B.room_take(room, take, sand, coal, silicon), q)):
  match room:
    case True{}:
      (take3_ok(take, sand, coal, silicon, o), roomy_any(B.take3(take, sand, coal, silicon), q, e, x))
    case False{}:
      ((o, Unit{}), x)

def bridge_out_ok(beat: Bool, +q: +List<B.Parcel>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot,
  +w: B.Work, +z: Zone, few: Few(z, parts), fi: I.covers(me, zn(z)), o: Queue(14n, 74n, q), h: Held(z, w)) ->
    PassOk(z, 14n, 74n, B.bridge_out(beat, q, parts, t, me, to, dir, w)):
  match beat:
    case True{}:
      lane_ok(q, 74n, parts, t, Some{to}, dir, B.linked(me), w, z, 14n, 74n, few, fi, o, h)
    case False{}:
      (o, h)

def bridge_done_ok(ps: B.Passed, -sand: Nat, -coal: Nat, -silicon: Nat, take: M.Item, -turn: Nat, -z: Zone,
  p: PassOk(z, 14n, 74n, ps), o: Ten(sand, coal, silicon), tn: I.covers(turn, zn(z))) ->
    Went(z, B.bridge_done(ps, sand, coal, silicon, take, turn)):
  match ps:
    case B.Passed{rest, v}:
      (q, h) = p
      (x1, r) = o
      (x2, x3) = r
      (((x1, (x2, (x3, (tn, (q, Unit{}))))), ({==}, {==})), h)

def pushed_ok(item: Maybe<&2, M.Item>, +q: +List<B.Parcel>, -sand: Nat, -coal: Nat, -silicon: Nat, -take: M.Item,
  r: Roomy(B.Taken{item, sand, coal, silicon, take}, q)) -> Queue(14n, 74n, B.pushed(item, q)):
  match item:
    case None{}:
      r
    case Some{+i}:
      (e, o) = r
      queue_add(14n, 74n, q, i, 0n, o, e, Unit{})

def bridge_ok(tk: B.Taken, +buffer: +List<B.Parcel>, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat,
  +dir: Game.Rot, +w: B.Work, +z: Zone, few: Few(z, parts), fi: I.covers(me, zn(z)), tn: I.covers(turn, zn(z)),
  x: TakenOk(tk), r: Roomy(tk, buffer), h: Held(z, w)) ->
    Went(z, B.bridge(tk, buffer, turn, parts, t, me, to, dir, w)):
  match tk:
    case B.Taken{+item, +sand, +coal, +silicon, +take}:
      (o, back) = x
      bridge_done_ok(B.bridge_out(B.beat_of(t), B.pushed(item, buffer), parts, t, me, to, dir, w), sand, coal, silicon,
        take, turn, z,
        bridge_out_ok(B.beat_of(t), B.pushed(item, buffer), parts, t, me, to, dir, w, z, few, fi,
          pushed_ok(item, buffer, sand, coal, silicon, take, r), h), o, tn)

def empty_stock(-sand: Nat, -coal: Nat, -silicon: Nat, -take: M.Item, -turn: Nat, -count: Nat, -had: Bool, -z: Zone,
  o: Ten(sand, coal, silicon), tn: I.covers(turn, zn(z)), c1: I.covers(count, 1n)) ->
    Fine(zn(z), zl(z), B.Stock{sand, coal, silicon, take, turn, Nil{}, count, had}):
  (x1, r) = o
  (x2, x3) = r
  (x1, (x2, (x3, (tn, ((Unit{}, Unit{}), c1)))))

def phase_back_ok(got: Maybe<&2, B.Work>, +i: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +take: M.Item, +turn: Nat,
  +count: Nat, w: B.Work, +z: Zone, s: MaybeHeld(z, got), f: Ten(sand, coal, silicon), tn: I.covers(turn, zn(z)),
  c1: I.covers(count, 1n), b: Back(Some{i}, sand, coal, silicon), h: Held(z, w)) ->
    Went(z, B.phase_back(got, i, sand, coal, silicon, take, turn, count, w)):
  match got:
    case Some{v}:
      ((empty_stock(sand, coal, silicon, take, turn, count, True{}, z, f, tn, c1), ({==}, {==})), s)
    case None{}:
      (stock_add_ok(i, sand, coal, silicon, take, turn, Nil{}, count, True{}, z,
        empty_stock(sand, coal, silicon, take, turn, count, True{}, z, f, tn, c1), b), h)

def phase_sent_ok(tk: B.Taken, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat,
  +dir: Game.Rot, +w: B.Work, +z: Zone, few: Few(z, parts), fi: I.covers(me, zn(z)), x: TakenOk(tk),
  tn: I.covers(turn, zn(z)), c1: I.covers(count, 1n), +h: Held(z, w)) ->
    Went(z, B.phase_sent(tk, count, turn, parts, t, me, to, dir, w)):
  match tk:
    case B.Taken{item, +sand, +coal, +silicon, +take}:
      match item:
        case None{}:
          (o, b) = x
          ((empty_stock(sand, coal, silicon, take, turn, count, True{}, z, o, tn, c1), ({==}, {==})), h)
        case Some{+i}:
          (o, b) = x
          phase_back_ok(B.give(parts, t, Some{to}, dir, B.linked(me), i, w), i, sand, coal, silicon, take, turn, count, w,
            z, give_ok(parts, t, Some{to}, dir, B.linked(me), i, w, z, few, fi, h), o, tn, c1, b, h)

def sub_two(n: Nat, x: I.covers(n, 2n)) -> I.covers(Nat.sub(n, 2n), 1n):
  match n:
    case 0n:
      Unit{}
    case 1n:
      Unit{}
    case 2n:
      Unit{}
    case 3n+p:
      match x:

def below_two(n: Nat, e: M.No(Nat.is_le(2n, n))) -> I.covers(n, 1n):
  match n:
    case 0n:
      Unit{}
    case 1n:
      Unit{}
    case 2n:
      Empty.absurd(I.covers(2n, 1n), A.true_false(e))
    case 3n+p:
      Empty.absurd(I.covers(3n+p, 1n), A.true_false(e))

def phase_go_ok(now: Bool, +count: Nat, +take: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +turn: Nat,
  +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +z: Zone, few: Few(z, parts),
  fi: I.covers(me, zn(z)), e: {Nat.is_le(2n, count) == now : Bool}, c2: I.covers(count, 2n), o: Ten(sand, coal, silicon),
  tn: I.covers(turn, zn(z)), h: Held(z, w)) ->
    Went(z, B.phase_go(now, count, take, sand, coal, silicon, turn, parts, t, me, to, dir, w)):
  match now:
    case False{}:
      ((empty_stock(sand, coal, silicon, take, turn, count, True{}, z, o, tn, below_two(count, e)), ({==}, {==})), h)
    case True{}:
      phase_sent_ok(B.take3(take, sand, coal, silicon), Nat.sub(count, 2n), turn, parts, t, me, to, dir, w, z, few, fi,
        take3_ok(take, sand, coal, silicon, o), tn, sub_two(count, c2), h)

def sub_le(a: Nat, b: Nat) -> I.covers(Nat.sub(a, b), a):
  match a b:
    case 0n b:
      Unit{}
    case 1n++p 0n:
      Rep.le_refl(p)
    case 1n++p 1n++q:
      I.grow(Nat.sub(p, q), p, sub_le(p, q))

def less(+a: Nat, +b: Nat, +c: Nat, x: I.covers(a, c)) -> I.covers(Nat.sub(a, b), c):
  Rep.le_trans(Nat.sub(a, b), a, c, sub_le(a, b), x)

def stock_less_ok(item: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, take: M.Item, turn: Nat, buffer: +List<B.Parcel>,
  count: Nat, -z: Zone, o: Ten(sand, coal, silicon), tn: I.covers(turn, zn(z)), q: Queue(14n, 74n, buffer),
  c1: I.covers(count, 1n)) -> New(z, B.stock_less(item, sand, coal, silicon, take, turn, buffer, count)):
  match item:
    case M.Sand{}:
      (x1, r) = o
      (x2, x3) = r
      ((less(sand, 1n, 10n, x1), (x2, (x3, (tn, (q, c1))))), ({==}, {==}))
    case M.Coal{}:
      (x1, r) = o
      (x2, x3) = r
      ((x1, (less(coal, 1n, 10n, x2), (x3, (tn, (q, c1))))), ({==}, {==}))
    case M.Silicon{}:
      (x1, r) = o
      (x2, x3) = r
      ((x1, (x2, (less(silicon, 1n, 10n, x3), (tn, (q, c1))))), ({==}, {==}))

def out_go_ok(s: Maybe<&2, B.Sent>, +sand: Nat, +coal: Nat, +silicon: Nat, take: M.Item, turn: Nat, buffer: +List<B.Parcel>,
  count: Nat, w: B.Work, +z: Zone, x: SentOk(z, s), o: Ten(sand, coal, silicon), tn: I.covers(turn, zn(z)),
  q: Queue(14n, 74n, buffer), c1: I.covers(count, 1n), h: Held(z, w)) ->
    Went(z, B.out_go(s, sand, coal, silicon, take, turn, buffer, count, w)):
  match s:
    case None{}:
      (x1, r) = o
      (x2, x3) = r
      (((x1, (x2, (x3, (tn, (q, c1))))), ({==}, {==})), h)
    case Some{B.Sent{k, item, v}}:
      (kn, held) = x
      (stock_less_ok(item, sand, coal, silicon, take, k, buffer, count, z, o, kn, q, c1), held)

def ones_two(b: Bool, +n: Nat, x: I.covers(n, 1n)) -> I.covers(Nat.add(n, M.ones(b)), 2n):
  match b:
    case True{}:
      I.combine(n, 1n, 1n, 1n, x, Unit{})
    case False{}:
      I.combine(n, 1n, 0n, 1n, x, Unit{})

def older_roomy(+q: +List<B.Parcel>, o: Queue(14n, 74n, q)) -> Queue(14n, 74n, B.older(q, 74n)):
  older_ok(q, 74n, 14n, o)

def bridge_start(+buffer: +List<B.Parcel>, +take: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +turn: Nat,
  +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, +z: Zone, few: Few(z, parts),
  fi: I.covers(me, zn(z)), tn: I.covers(turn, zn(z)),
  +x: M.Both(TakenOk(B.room_take(Nat.is_lt(B.qlen(buffer), 14n), take, sand, coal, silicon)),
    Roomy(B.room_take(Nat.is_lt(B.qlen(buffer), 14n), take, sand, coal, silicon), B.older(buffer, 74n))), h: Held(z, w)) ->
    Went(z, B.bridge(B.room_take(Nat.is_lt(B.qlen(buffer), 14n), take, sand, coal, silicon), B.older(buffer, 74n), turn,
      parts, t, me, to, dir, w)):
  (a, b) = x
  bridge_ok(B.room_take(Nat.is_lt(B.qlen(buffer), 14n), take, sand, coal, silicon), B.older(buffer, 74n), turn, parts, t,
    me, to, dir, w, z, few, fi, tn, a, b, h)

def span_ok(to: Maybe<&2, B.Way>, phase: Bool, +powered: Bool, +open: B.Sides, +near: +List<B.Way>, +sand: Nat, +coal: Nat,
  +silicon: Nat, +take: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool, +parts: +List<B.Part>,
  +t: B.Tick, +me: Nat, +w: B.Work, +z: Zone, few: Few(z, parts), fi: I.covers(me, zn(z)),
  le: I.covers(ways(near), zn(z)), o: Ten(sand, coal, silicon), tn: I.covers(turn, zn(z)),
  +q: Queue(14n, 74n, buffer), c1: I.covers(count, 1n), +h: Held(z, w)) ->
    Went(z, B.span(to, phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, me, w)):
  match to:
    case None{}:
      +of = {B.Offer{B.has(sand), B.has(coal), B.has(silicon), open, None{}} : B.Offer}
      out_go_ok(B.emit(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), of), parts, t, B.plain(me), w), sand, coal,
        silicon, take, turn, buffer, count, w, z,
        emit_ok(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), of), parts, t, B.plain(me), w, z, ways(near),
          few, fi, scan_ok(near, turn, parts, B.cells_of(w), B.plain(me), of), le, h), o, tn, q, c1, h)
    case Some{B.Way{+k, +d}}:
      match phase:
        case False{}:
          bridge_start(buffer, take, sand, coal, silicon, turn, parts, t, me, k, d, w, z, few, fi, tn,
            room_take_ok(Nat.is_lt(B.qlen(buffer), 14n), take, sand, coal, silicon, B.older(buffer, 74n),
              Equal.cong(Nat, Bool, n => Nat.is_lt(n, 14n), B.qlen(B.older(buffer, 74n)), B.qlen(buffer), older_len(buffer, 74n)),
              o, older_roomy(buffer, q)), h)
        case True{}:
          phase_go_ok(Nat.is_le(2n, Nat.add(count, M.ones(B.warm_of(t) && (powered && had)))),
            Nat.add(count, M.ones(B.warm_of(t) && (powered && had))), take, sand, coal, silicon, turn, parts, t, me, k, d, w,
            z, few, fi, {==}, ones_two(B.warm_of(t) && (powered && had), count, c1), o, tn, h)

# ---- Unloaders ----

def slen(ss: +List<B.Stat>) -> Nat:
  match ss:
    case Nil{}:
      0n
    case Con{s, r}:
      1n+slen(r)

def Tos(+n: Nat, ss: +List<B.Stat>) -> Data:
  match ss:
    case Nil{}:
      Unit
    case Con{B.Stat{to, dir, used, load, gives, takes}, r}:
      M.Both(I.covers(1n+to, n), Tos(n, r))

def Goals(+n: Nat, ps: +List<B.Partner>) -> Data:
  match ps:
    case Nil{}:
      Unit
    case Con{B.Partner{to, dir, used}, r}:
      M.Both(I.covers(1n+to, n), Goals(n, r))

def StatsOk(+z: Zone, +ss: +List<B.Stat>) -> Data:
  M.Both(I.covers(slen(ss), zl(z)), Tos(zn(z), ss))

def MatesOk(+z: Zone, +ps: +List<B.Partner>) -> Data:
  M.Both(I.covers(mates(ps), zl(z)), Mates(zn(z), zl(z), ps))

def stats_len(ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item) ->
    {slen(B.stats(ps, parts, cells, me, item)) == mates(ps) : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{+to, +dir, used}, rest}:
      Equal.cong(Nat, Nat, n => 1n+n, slen(B.stats(rest, parts, cells, me, item)), mates(rest),
        stats_len(rest, parts, cells, me, item))

def stats_tos(ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, -n: Nat, -l: Nat,
  o: Mates(n, l, ps)) -> Tos(n, B.stats(ps, parts, cells, me, item)):
  match ps:
    case Nil{}:
      Unit{}
    case Con{B.Partner{+to, +dir, used}, rest}:
      (x, r) = o
      (y, r2) = r
      (x, stats_tos(rest, parts, cells, me, item, n, l, r2))

def ChosenOk(+z: Zone, o: Maybe<&2, B.Chosen>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{B.Chosen{item, ss}}:
      StatsOk(z, ss)

def chosen_ok(yes: Bool, item: M.Item, ss: +List<B.Stat>, -z: Zone, o: StatsOk(z, ss)) ->
    ChosenOk(z, B.chosen(yes, item, ss)):
  match yes:
    case True{}:
      o
    case False{}:
      Unit{}

def try_ok(+ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Nat, +item: M.Item, +z: Zone,
  o: MatesOk(z, ps)) -> ChosenOk(z, B.try(ps, parts, cells, me, item)):
  (x, y) = o
  chosen_ok(B.distinct(B.stats(ps, parts, cells, me, item), False{}, False{}), item, B.stats(ps, parts, cells, me, item), z,
    ((%Equal.sym(Nat, slen(B.stats(ps, parts, cells, me, item)), mates(ps), stats_len(ps, parts, cells, me, item)) :
        I.covers(_, zl(z)); x), stats_tos(ps, parts, cells, me, item, zn(z), zl(z), y)))

def or_try_ok(a: Maybe<&2, B.Chosen>, b: Unit -> Maybe<&2, B.Chosen>, -z: Zone, x: ChosenOk(z, a),
  y: @u:Unit -> ChosenOk(z, b(u))) -> ChosenOk(z, B.or_try(a, b)):
  match a:
    case Some{c}:
      x
    case None{}:
      y(Unit{})

def choose_ok(set: Maybe<&2, M.Item>, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +cells: +List<B.Cell>,
  +me: Nat, +z: Zone, +o: MatesOk(z, ps)) -> ChosenOk(z, B.choose(set, last, ps, parts, cells, me)):
  match set:
    case Some{+item}:
      try_ok(ps, parts, cells, me, item, z, o)
    case None{}:
      or_try_ok(B.try(ps, parts, cells, me, B.after_item(last)),
        u => B.or_try(B.try(ps, parts, cells, me, B.after_item(B.after_item(last))), v => B.try(ps, parts, cells, me, last)),
        z, try_ok(ps, parts, cells, me, B.after_item(last), z, o),
        u => or_try_ok(B.try(ps, parts, cells, me, B.after_item(B.after_item(last))), v => B.try(ps, parts, cells, me, last), z,
          try_ok(ps, parts, cells, me, B.after_item(B.after_item(last)), z, o), v => try_ok(ps, parts, cells, me, last, z, o)))

def bump_len(ss: +List<B.Stat>) -> {slen(B.bump(ss)) == slen(ss) : Nat}:
  match ss:
    case Nil{}:
      {==}
    case Con{B.Stat{to, dir, used, load, gives, takes}, r}:
      Equal.cong(Nat, Nat, n => 1n+n, slen(B.bump(r)), slen(r), bump_len(r))

def bump_tos(ss: +List<B.Stat>, -n: Nat, o: Tos(n, ss)) -> Tos(n, B.bump(ss)):
  match ss:
    case Nil{}:
      Unit{}
    case Con{B.Stat{to, dir, used, load, gives, takes}, r}:
      (x, y) = o
      (x, bump_tos(r, n, y))

def ToOf(+n: Nat, s: B.Stat) -> Data:
  match s:
    case B.Stat{to, dir, used, load, gives, takes}:
      I.covers(1n+to, n)

def tos_con(s: B.Stat, -r: +List<B.Stat>, -n: Nat, x: ToOf(n, s), y: Tos(n, r)) -> Tos(n, s <> r):
  match s:
    case B.Stat{to, dir, used, load, gives, takes}:
      (x, y)

def tos_head(s: B.Stat, -r: +List<B.Stat>, -n: Nat, x: Tos(n, s <> r)) -> ToOf(n, s):
  match s:
    case B.Stat{to, dir, used, load, gives, takes}:
      (a, b) = x
      a

def tos_tail(s: B.Stat, -r: +List<B.Stat>, -n: Nat, x: Tos(n, s <> r)) -> Tos(n, r):
  match s:
    case B.Stat{to, dir, used, load, gives, takes}:
      (a, b) = x
      b

def ins_tos(yes: Bool, +x: B.Stat, +e: B.Stat, +rest: +List<B.Stat>, more: Unit -> +List<B.Stat>, -n: Nat, a: ToOf(n, x),
  b: ToOf(n, e), c: Tos(n, rest), d: @u:Unit -> Tos(n, more(u))) -> Tos(n, B.ins(yes, x, e, rest, more)):
  match yes:
    case True{}:
      tos_con(x, e <> rest, n, a, tos_con(e, rest, n, b, c))
    case False{}:
      tos_con(e, more(Unit{}), n, b, d(Unit{}))

def insert_tos(+x: B.Stat, sorted: +List<B.Stat>, -n: Nat, +a: ToOf(n, x), +o: Tos(n, sorted)) -> Tos(n, B.insert(x, sorted)):
  match sorted:
    case Nil{}:
      tos_con(x, Nil{}, n, a, Unit{})
    case Con{+e, +rest}:
      ins_tos(B.before(x, e), x, e, rest, u => B.insert(x, rest), n, a, tos_head(e, rest, n, o), tos_tail(e, rest, n, o),
        u => insert_tos(x, rest, n, a, tos_tail(e, rest, n, o)))

def ins_len(yes: Bool, x: B.Stat, e: B.Stat, rest: +List<B.Stat>, more: Unit -> +List<B.Stat>,
  d: @u:Unit -> {slen(more(u)) == 1n+slen(rest) : Nat}) -> {slen(B.ins(yes, x, e, rest, more)) == 2n+slen(rest) : Nat}:
  match yes:
    case True{}:
      {==}
    case False{}:
      Equal.cong(Nat, Nat, n => 1n+n, slen(more(Unit{})), 1n+slen(rest), d(Unit{}))

def insert_len(+x: B.Stat, sorted: +List<B.Stat>) -> {slen(B.insert(x, sorted)) == 1n+slen(sorted) : Nat}:
  match sorted:
    case Nil{}:
      {==}
    case Con{+e, +rest}:
      ins_len(B.before(x, e), x, e, rest, u => B.insert(x, rest), u => insert_len(x, rest))

def sort_tos(ss: +List<B.Stat>, +acc: +List<B.Stat>, -n: Nat, +o: Tos(n, ss), a: Tos(n, acc)) -> Tos(n, B.sort(ss, acc)):
  match ss:
    case Nil{}:
      a
    case Con{+s, +rest}:
      sort_tos(rest, B.insert(s, acc), n, tos_tail(s, rest, n, o), insert_tos(s, acc, n, tos_head(s, rest, n, o), a))

def sort_len(ss: +List<B.Stat>, +acc: +List<B.Stat>) -> {slen(B.sort(ss, acc)) == Nat.add(slen(ss), slen(acc)) : Nat}:
  match ss:
    case Nil{}:
      {==}
    case Con{+s, +rest}:
      Equal.trans(Nat, slen(B.sort(rest, B.insert(s, acc))), Nat.add(slen(rest), slen(B.insert(s, acc))),
        1n+Nat.add(slen(rest), slen(acc)), sort_len(rest, B.insert(s, acc)),
        (%Equal.sym(Nat, slen(B.insert(s, acc)), 1n+slen(acc), insert_len(s, acc)) :
            {Nat.add(slen(rest), _) == 1n+Nat.add(slen(rest), slen(acc)) : Nat};
          A.add_succ(slen(rest), slen(acc))))

def sorted_ok(+ss: +List<B.Stat>, -z: Zone, o: StatsOk(z, ss)) -> StatsOk(z, B.sort(B.bump(ss), Nil{})):
  (x, y) = o
  ((%Equal.sym(Nat, slen(B.sort(B.bump(ss), Nil{})), slen(ss),
        Equal.trans(Nat, slen(B.sort(B.bump(ss), Nil{})), Nat.add(slen(B.bump(ss)), 0n), slen(ss), sort_len(B.bump(ss), Nil{}),
          Equal.trans(Nat, Nat.add(slen(B.bump(ss)), 0n), slen(B.bump(ss)), slen(ss), A.add_zero(slen(B.bump(ss))), bump_len(ss)))) :
        I.covers(_, zl(z)); x), sort_tos(B.bump(ss), Nil{}, zn(z), bump_tos(ss, zn(z), y), Unit{}))

def kept_len(ss: +List<B.Stat>, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>) -> {mates(B.kept(ss, a, b)) == slen(ss) : Nat}:
  match ss:
    case Nil{}:
      {==}
    case Con{B.Stat{+to, dir, used, load, gives, takes}, r}:
      Equal.cong(Nat, Nat, n => 1n+n, mates(B.kept(r, a, b)), slen(r), kept_len(r, a, b))

def kept_goals(ss: +List<B.Stat>, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, -n: Nat, o: Tos(n, ss)) -> Goals(n, B.kept(ss, a, b)):
  match ss:
    case Nil{}:
      Unit{}
    case Con{B.Stat{+to, dir, used, load, gives, takes}, r}:
      (x, y) = o
      (x, kept_goals(r, a, b, n, y))

def below_le(ps: +List<B.Partner>, +u: Nat) -> I.covers(B.below(ps, u), mates(ps)):
  match ps:
    case Nil{}:
      Unit{}
    case Con{B.Partner{to, dir, +used}, +rest}:
      I.combine(M.ones(Nat.is_lt(used, u)), 1n, B.below(rest, u), mates(rest), ones_le(Nat.is_lt(used, u)), below_le(rest, u))

def ranks_len(ps: +List<B.Partner>, +all: +List<B.Partner>) -> {mates(B.ranks.go(ps, all)) == mates(ps) : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{B.Partner{to, dir, used}, rest}:
      Equal.cong(Nat, Nat, n => 1n+n, mates(B.ranks.go(rest, all)), mates(rest), ranks_len(rest, all))

def ranks_mates(ps: +List<B.Partner>, +all: +List<B.Partner>, -n: Nat, +l: Nat, +le: I.covers(mates(all), l), o: Goals(n, ps)) ->
    Mates(n, l, B.ranks.go(ps, all)):
  match ps:
    case Nil{}:
      Unit{}
    case Con{B.Partner{to, dir, +used}, rest}:
      (x, y) = o
      (x, (Rep.le_trans(B.below(all, used), mates(all), l, below_le(all, used), le), ranks_mates(rest, all, n, l, le, y)))

# Kept as ranks, the counters stay below the number of neighbours.
def ranks_ok(+ps: +List<B.Partner>, +z: Zone, +le: I.covers(mates(ps), zl(z)), o: Goals(zn(z), ps)) ->
    MatesOk(z, B.ranks(ps)):
  ((%Equal.sym(Nat, mates(B.ranks(ps)), mates(ps), ranks_len(ps, ps)) : I.covers(_, zl(z)); le),
    ranks_mates(ps, ps, zn(z), zl(z), le, o))

def kept_ok(+ss: +List<B.Stat>, +a: Maybe<&2, Nat>, +b: Maybe<&2, Nat>, +z: Zone, o: StatsOk(z, ss)) ->
    MatesOk(z, B.ranks(B.kept(ss, a, b))):
  (x, y) = o
  ranks_ok(B.kept(ss, a, b), z,
    (%Equal.sym(Nat, mates(B.kept(ss, a, b)), slen(ss), kept_len(ss, a, b)) : I.covers(_, zl(z)); x),
    kept_goals(ss, a, b, zn(z), y))

def one_less(+count: Nat, x: I.covers(count, 10n)) -> I.covers(Nat.sub(count, 1n), stack_cap(Nat.is_lt(1n, count))):
  match count:
    case 0n:
      Unit{}
    case 1n:
      Unit{}
    case 2n++p:
      I.grow(1n+p, 9n, x)

def less_one_ok(c: Maybe<&2, B.Cell>, item: M.Item, +z: Zone, o: MaybeFine(z, c)) -> MaybeNew(z, B.less_one(c, item)):
  match c:
    case Some{B.Smelt{+coal, +sand, +made, progress, turn}}:
      match item:
        case M.Coal{}:
          (x1, r) = o
          ((less(coal, 1n, 10n, x1), r), ({==}, {==}))
        case M.Sand{}:
          (x1, r) = o
          (x2, r2) = r
          ((x1, (less(sand, 1n, 10n, x2), r2)), ({==}, {==}))
        case M.Silicon{}:
          (x1, r) = o
          (x2, r2) = r
          (x3, r3) = r2
          ((x1, (x2, (less(made, 1n, 10n, x3), r3))), ({==}, {==}))
    case Some{B.Tray{last, +count, +full, cool, warm, turn}}:
      (x1, r) = o
      ((one_less(count, stack_le(full, count, x1)), r), ({==}, {==}))
    case None{}:
      Unit{}
    case Some{B.Belt{q0, q1, q2}}:
      Unit{}
    case Some{B.Held{q0, q1, q2, q3, q4, q5, q6}}:
      Unit{}
    case Some{B.Lanes{q0, q1, q2, q3, q4}}:
      Unit{}
    case Some{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}}:
      Unit{}
    case Some{B.Flips{q0, q1, q2, q3}}:
      Unit{}
    case Some{B.Lift{q0, q1, q2}}:
      Unit{}
    case Some{B.Still{}}:
      Unit{}

def lifted_ok(got: Maybe<&2, B.Work>, +from: Nat, +to: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32,
  +w: B.Work, +z: Zone, s: MaybeHeld(z, got), o: StatsOk(z, sorted), h: Held(z, w)) ->
    Went(z, B.lifted(got, from, to, item, sorted, now, full, w)):
  match got:
    case None{}:
      ((kept_ok(sorted, None{}, None{}, z, o), ({==}, {==})), lose_ok(w, z, h))
    case Some{+v}:
      +held = {s : Held(z, v)}
      ((kept_ok(sorted, Some{from}, Some{to}, z, o), ({==}, {==})),
        stored_ok(B.less_one(B.cell_at(B.cells_of(v), Some{from}), item), False{}, Some{from}, v, z,
          less_one_ok(B.cell_at(B.cells_of(v), Some{from}), item, z, fine_at(Some{from}, v, z, held)), Unit{}, held))

def moving_ok(yes: Bool, +to: Nat, +dir: Game.Rot, +from: Nat, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32,
  +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +z: Zone, few: Few(z, parts), fi: I.covers(me, zn(z)),
  o: StatsOk(z, sorted), +h: Held(z, w)) ->
    Went(z, B.moving(yes, to, dir, from, item, sorted, now, full, parts, t, me, w)):
  match yes:
    case True{}:
      lifted_ok(B.give(parts, t, Some{to}, dir, B.plain(me), item, w), from, to, item, sorted, now, full, w, z,
        give_ok(parts, t, Some{to}, dir, B.plain(me), item, w, z, few, fi, h), o, h)
    case False{}:
      ((kept_ok(sorted, None{}, None{}, z, o), ({==}, {==})), h)

def move_ok(to: Maybe<&2, B.Stat>, from: Maybe<&2, B.Stat>, +item: M.Item, +sorted: +List<B.Stat>, +now: U32, +full: U32,
  +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +z: Zone, few: Few(z, parts), fi: I.covers(me, zn(z)),
  o: StatsOk(z, sorted), +h: Held(z, w)) -> Went(z, B.move(to, from, item, sorted, now, full, parts, t, me, w)):
  match to from:
    case Some{B.Stat{+tk, +td, tu, +tl, tg, tt}} Some{B.Stat{+fk, fd, fu, +fl, fg, +ft}}:
      moving_ok(Bool.not(Nat.is_eq(fl, tl)) || Bool.not(ft), tk, td, fk, item, sorted, now, full, parts, t, me, w, z, few, fi, o, h)
    case None{} f:
      ((kept_ok(sorted, None{}, None{}, z, o), ({==}, {==})), h)
    case Some{B.Stat{tk, td, tu, tl, tg, tt}} None{}:
      ((kept_ok(sorted, None{}, None{}, z, o), ({==}, {==})), h)

def act_ok(c: Maybe<&2, B.Chosen>, +now: U32, +full: U32, +last: M.Item, +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick,
  +me: Nat, +w: B.Work, +z: Zone, few: Few(z, parts), fi: I.covers(me, zn(z)), x: ChosenOk(z, c), o: MatesOk(z, ps),
  h: Held(z, w)) -> Went(z, B.act(c, now, full, last, ps, parts, t, me, w)):
  match c:
    case None{}:
      ((o, ({==}, {==})), h)
    case Some{B.Chosen{+item, +ss}}:
      +sorted = {B.sort(B.bump(ss), Nil{}) : +List<B.Stat>}
      move_ok(B.first_taker(sorted), B.last_giver(sorted), item, sorted, now, full, parts, t, me, w, z, few, fi,
        sorted_ok(ss, z, x), h)

def lifting_ok(few2: Bool, wait: Bool, +set: Maybe<&2, M.Item>, +timer: U32, +now: U32, +full: U32, +last: M.Item,
  +ps: +List<B.Partner>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +w: B.Work, +z: Zone, few: Few(z, parts),
  fi: I.covers(me, zn(z)), +o: MatesOk(z, ps), h: Held(z, w)) ->
    Went(z, B.lifting(few2, wait, set, timer, now, full, last, ps, parts, t, me, w)):
  match few2 wait:
    case True{} x:
      ((o, ({==}, {==})), h)
    case False{} True{}:
      ((o, ({==}, {==})), h)
    case False{} False{}:
      act_ok(B.choose(set, last, ps, parts, B.cells_of(w), me), now, full, last, ps, parts, t, me, w, z, few, fi,
        choose_ok(set, last, ps, parts, B.cells_of(w), me, z, o), o, h)

# ---- Plastanium conveyors ----

def Pile(+z: Zone, +count: Nat, +warm: Nat, +turn: Nat) -> Data:
  M.Both(I.covers(count, 10n), M.Both(I.covers(warm, 15n), I.covers(turn, zn(z))))

def tray_done_ok(done: Bool, k: Nat, v: B.Work, more: Nat -> B.Work -> B.Moved, -z: Zone, x: I.covers(k, zn(z)),
  h: Held(z, v), y: @k:Nat -> @v:B.Work -> I.covers(k, zn(z)) -> Held(z, v) -> Went(z, more(k, v))) ->
    Went(z, B.tray_done(done, k, v, more)):
  match done:
    case True{}:
      (((Unit{}, (Unit{}, (Unit{}, x))), ({==}, {==})), h)
    case False{}:
      y(k, v, x, h)

def poured_ok(out: Maybe<&2, B.Sent>, last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, w: B.Work,
  more: Nat -> B.Work -> B.Moved, -z: Zone, s: SentOk(z, out), c: I.covers(count, 10n), tn: I.covers(turn, zn(z)),
  h: Held(z, w), y: @k:Nat -> @v:B.Work -> I.covers(k, zn(z)) -> Held(z, v) -> Went(z, more(k, v))) ->
    Went(z, B.poured(out, last, count, turn, w, more)):
  match out:
    case None{}:
      (((c, (Unit{}, (Unit{}, tn))), ({==}, {==})), h)
    case Some{B.Sent{k, item, v}}:
      (kn, held) = s
      tray_done_ok(Nat.is_eq(count, 1n), k, v, more, z, kn, held, y)

def pour_out_ok(fuel: Nat, +last: Maybe<&2, M.Item>, +count: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat,
  +near: +List<B.Way>, +w: B.Work, +z: Zone, +few: Few(z, parts), +fi: I.covers(i, zn(z)),
  +le: I.covers(ways(near), zn(z)), +c: I.covers(count, 10n), tn: I.covers(turn, zn(z)), +h: Held(z, w)) ->
    Went(z, B.pour_out(fuel, last, count, turn, parts, t, i, near, w)):
  match fuel:
    case 0n:
      (((c, (Unit{}, (Unit{}, tn))), ({==}, {==})), h)
    case 1n++p:
      poured_ok(B.unload(parts, t, i, near, turn, B.tray_offer(last), w), last, count, turn, w,
        k => v => B.pour_out(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v), z,
        unload_ok(parts, t, i, near, turn, B.tray_offer(last), w, z, few, fi, le, h), c, tn, h,
        +k => +v => kn => held => pour_out_ok(p, last, Nat.sub(count, 1n), k, parts, t, i, near, v, z, few, fi, le,
          less(count, 1n, 10n, c), kn, held))

def rest_ok(-last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat, -w: B.Work, -z: Zone, p: Pile(z, count, warm, turn),
  h: Held(z, w)) -> Went(z, B.Moved{B.Tray{last, count, True{}, 0n, warm, turn}, w}):
  (c, r) = p
  (a, b) = r
  (((c, (Unit{}, (a, b))), ({==}, {==})), h)

def pass_to_ok(front: Maybe<&2, Nat>, part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +last: Maybe<&2, M.Item>, +count: Nat,
  +warm: Nat, +turn: Nat, w: B.Work, +z: Zone, o: MaybeFine(z, cell), +p: Pile(z, count, warm, turn), h: Held(z, w)) ->
    Went(z, B.pass_to(front, part, cell, last, count, warm, turn, w)):
  match front:
    case None{}:
      rest_ok(last, count, warm, turn, w, z, p, h)
    case Some{+k}:
      match part:
        case Some{B.Stack{d2, f2, n2}}:
          match cell:
            case Some{B.Tray{l2, +c2, full2, cool2, warm2, t2}}:
              match full2:
                case True{}:
                  rest_ok(last, count, warm, turn, w, z, p, h)
                case False{}:
                  (x1, r1) = o
                  (x2, r2) = r1
                  (x3, x4) = r2
                  (c, r) = p
                  (a, b) = r
                  (((Unit{}, (Unit{}, (Unit{}, b))), ({==}, {==})),
                    put_held(k, B.Tray{last, Nat.add(c2, count), True{}, 16n, 0n, t2}, False{}, w, z,
                      ((I.combine(c2, 0n, count, 10n, x1, c), (Unit{}, (Unit{}, x4))), ({==}, {==})), Unit{}, h))
            case None{}:
              rest_ok(last, count, warm, turn, w, z, p, h)
            case Some{B.Belt{q0, q1, q2}}:
              rest_ok(last, count, warm, turn, w, z, p, h)
            case Some{B.Smelt{q0, q1, q2, q3, q4}}:
              rest_ok(last, count, warm, turn, w, z, p, h)
            case Some{B.Held{q0, q1, q2, q3, q4, q5, q6}}:
              rest_ok(last, count, warm, turn, w, z, p, h)
            case Some{B.Lanes{q0, q1, q2, q3, q4}}:
              rest_ok(last, count, warm, turn, w, z, p, h)
            case Some{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}}:
              rest_ok(last, count, warm, turn, w, z, p, h)
            case Some{B.Flips{q0, q1, q2, q3}}:
              rest_ok(last, count, warm, turn, w, z, p, h)
            case Some{B.Lift{q0, q1, q2}}:
              rest_ok(last, count, warm, turn, w, z, p, h)
            case Some{B.Still{}}:
              rest_ok(last, count, warm, turn, w, z, p, h)
        case None{}:
          rest_ok(last, count, warm, turn, w, z, p, h)
        case Some{B.Track{q0, q1, q2, q3, q4}}:
          rest_ok(last, count, warm, turn, w, z, p, h)
        case Some{B.Oven{q0, q1, q2, q3}}:
          rest_ok(last, count, warm, turn, w, z, p, h)
        case Some{B.Hub{q0}}:
          rest_ok(last, count, warm, turn, w, z, p, h)
        case Some{B.Cross{q0}}:
          rest_ok(last, count, warm, turn, w, z, p, h)
        case Some{B.Span{q0, q1, q2, q3, q4}}:
          rest_ok(last, count, warm, turn, w, z, p, h)
        case Some{B.Gate{q0, q1, q2}}:
          rest_ok(last, count, warm, turn, w, z, p, h)
        case Some{B.Lifter{q0, q1, q2}}:
          rest_ok(last, count, warm, turn, w, z, p, h)
        case Some{B.Sink{}}:
          rest_ok(last, count, warm, turn, w, z, p, h)
        case Some{B.Fixed{}}:
          rest_ok(last, count, warm, turn, w, z, p, h)

def pass_on_ok(go: Bool, +front: Maybe<&2, Nat>, +last: Maybe<&2, M.Item>, +count: Nat, +warm: Nat, +turn: Nat,
  +parts: +List<B.Part>, +w: B.Work, +z: Zone, p: Pile(z, count, warm, turn), +h: Held(z, w)) ->
    Went(z, B.pass_on(go, front, last, count, warm, turn, parts, w)):
  match go:
    case False{}:
      rest_ok(last, count, warm, turn, w, z, p, h)
    case True{}:
      pass_to_ok(front, B.part_at(parts, front), B.cell_at(B.cells_of(w), front), last, count, warm, turn, w, z,
        fine_at(front, w, z, h), p, h)

def hauling_ok(go: Bool, dock: B.Dock, +front: Maybe<&2, Nat>, +near: +List<B.Way>, +last: Maybe<&2, M.Item>, +count: Nat,
  +full: Bool, +cool: Nat, +warm: Nat, +turn: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +z: Zone,
  few: Few(z, parts), fi: I.covers(i, zn(z)), le: I.covers(ways(near), zn(z)),
  x1: I.covers(count, stack_cap(full)), x2: I.covers(cool, 30n), x3: I.covers(warm, 15n), x4: I.covers(turn, zn(z)),
  h: Held(z, w)) ->
    Went(z, B.hauling(go, dock, front, near, last, count, full, cool, warm, turn, parts, t, i, w)):
  match go:
    case False{}:
      (((x1, (x2, (x3, x4))), ({==}, {==})), h)
    case True{}:
      match dock:
        case B.Unloads{}:
          pour_out_ok(count, last, count, turn, parts, t, i, near, w, z, few, fi, le, stack_le(full, count, x1), x4, h)
        case B.Loads{}:
          pass_on_ok(Nat.is_lt(9n, count), front, last, count, warm, turn, parts, w, z, (stack_le(full, count, x1), (x3, x4)), h)
        case B.Hauls{}:
          pass_on_ok(True{}, front, last, count, warm, turn, parts, w, z, (stack_le(full, count, x1), (x3, x4)), h)

# ---- Any block ----

# No block has more than n neighbours.
def PartOk(+n: Nat, p: Maybe<&2, B.Part>) -> Data:
  match p:
    case Some{B.Oven{powered, gain, full, near}}:
      I.covers(ways(near), n)
    case Some{B.Hub{near}}:
      I.covers(ways(near), n)
    case Some{B.Span{phase, powered, to, open, near}}:
      I.covers(ways(near), n)
    case Some{B.Stack{dock, front, near}}:
      I.covers(ways(near), n)
    case o:
      Unit

def update_ok(part: Maybe<&2, B.Part>, +c: B.Cell, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work, +z: Zone,
  +few: Few(z, parts), +fi: I.covers(i, zn(z)), +pk: PartOk(zn(z), part), fine: Fine(zn(z), zl(z), c),
  +h: Held(z, w), at: {look(B.cells_of(w), i) == Some{c} : Maybe<&2, B.Cell>}) ->
    Updated(z, i, B.update(part, c, parts, t, i, w)):
  match part:
    case None{}:
      still_ok(c, w, z, i, fine, h, at)
    case Some{B.Track{+speed, +armored, +rot, +front, +aligned}}:
      match c:
        case B.Belt{+load, +low, +nap}:
          roll_ok(load, low, nap, speed, B.limit(aligned, front, B.cells_of(w)), parts, t, B.Lane{i, front, rot}, w, z, i,
            few, fi, fine, h, at)
        case B.Smelt{+q0, +q1, +q2, +q3, +q4}:
          still_ok(B.Smelt{q0, q1, q2, q3, q4}, w, z, i, fine, h, at)
        case B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}:
          still_ok(B.Held{q0, q1, q2, q3, q4, q5, q6}, w, z, i, fine, h, at)
        case B.Lanes{+q0, +q1, +q2, +q3, +q4}:
          still_ok(B.Lanes{q0, q1, q2, q3, q4}, w, z, i, fine, h, at)
        case B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}:
          still_ok(B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w, z, i, fine, h, at)
        case B.Flips{+q0, +q1, +q2, +q3}:
          still_ok(B.Flips{q0, q1, q2, q3}, w, z, i, fine, h, at)
        case B.Lift{+q0, +q1, +q2}:
          still_ok(B.Lift{q0, q1, q2}, w, z, i, fine, h, at)
        case B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}:
          still_ok(B.Tray{q0, q1, q2, q3, q4, q5}, w, z, i, fine, h, at)
        case B.Still{}:
          still_ok(B.Still{}, w, z, i, fine, h, at)
    case Some{B.Oven{+powered, +gain, +full, +near}}:
      match c:
        case B.Smelt{+coal, +sand, +made, +progress, +turn}:
          +ready = {powered && (B.warm_of(t) && Nat.is_lt(made, 10n)) : Bool}
          +r = {B.cook(ready, coal, sand, made, progress, turn, gain, full, parts, t, i, near, w) : B.Moved}
          went(z, i, B.dump(B.fire_of(t), parts, t, i, near, r),
            dump_ok(B.fire_of(t), parts, t, i, near, r, z, few, fi, pk,
              cook_ok(ready, coal, sand, made, progress, turn, gain, full, parts, t, i, near, w, z, few, fi, pk,
                e => lt_covers(made, 10n, M.right(B.warm_of(t), Nat.is_lt(made, 10n),
                  M.right(powered, B.warm_of(t) && Nat.is_lt(made, 10n), e))), fine, h)))
        case B.Belt{+q0, +q1, +q2}:
          still_ok(B.Belt{q0, q1, q2}, w, z, i, fine, h, at)
        case B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}:
          still_ok(B.Held{q0, q1, q2, q3, q4, q5, q6}, w, z, i, fine, h, at)
        case B.Lanes{+q0, +q1, +q2, +q3, +q4}:
          still_ok(B.Lanes{q0, q1, q2, q3, q4}, w, z, i, fine, h, at)
        case B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}:
          still_ok(B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w, z, i, fine, h, at)
        case B.Flips{+q0, +q1, +q2, +q3}:
          still_ok(B.Flips{q0, q1, q2, q3}, w, z, i, fine, h, at)
        case B.Lift{+q0, +q1, +q2}:
          still_ok(B.Lift{q0, q1, q2}, w, z, i, fine, h, at)
        case B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}:
          still_ok(B.Tray{q0, q1, q2, q3, q4, q5}, w, z, i, fine, h, at)
        case B.Still{}:
          still_ok(B.Still{}, w, z, i, fine, h, at)
    case Some{B.Hub{+near}}:
      match c:
        case B.Held{+held, +from, +gate, +age, +sand, +coal, +silicon}:
          went(z, i, B.hub(held, from, gate, age, sand, coal, silicon, parts, t, i, near, w),
            hub_ok(held, from, gate, age, sand, coal, silicon, parts, t, i, near, w, z, few, fi, pk, fine, h))
        case B.Belt{+q0, +q1, +q2}:
          still_ok(B.Belt{q0, q1, q2}, w, z, i, fine, h, at)
        case B.Smelt{+q0, +q1, +q2, +q3, +q4}:
          still_ok(B.Smelt{q0, q1, q2, q3, q4}, w, z, i, fine, h, at)
        case B.Lanes{+q0, +q1, +q2, +q3, +q4}:
          still_ok(B.Lanes{q0, q1, q2, q3, q4}, w, z, i, fine, h, at)
        case B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}:
          still_ok(B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w, z, i, fine, h, at)
        case B.Flips{+q0, +q1, +q2, +q3}:
          still_ok(B.Flips{q0, q1, q2, q3}, w, z, i, fine, h, at)
        case B.Lift{+q0, +q1, +q2}:
          still_ok(B.Lift{q0, q1, q2}, w, z, i, fine, h, at)
        case B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}:
          still_ok(B.Tray{q0, q1, q2, q3, q4, q5}, w, z, i, fine, h, at)
        case B.Still{}:
          still_ok(B.Still{}, w, z, i, fine, h, at)
    case Some{B.Cross{+near}}:
      match c:
        case B.Lanes{+seen, +e, +n, +w2, +s}:
          (a, r1) = fine
          (b, r2) = r1
          (d, g) = r2
          went(z, i, B.cross(e, n, w2, s, parts, t, i, near, w),
            cross_ok(e, n, w2, s, parts, t, i, near, w, z, few, fi, a, b, d, g, h))
        case B.Belt{+q0, +q1, +q2}:
          still_ok(B.Belt{q0, q1, q2}, w, z, i, fine, h, at)
        case B.Smelt{+q0, +q1, +q2, +q3, +q4}:
          still_ok(B.Smelt{q0, q1, q2, q3, q4}, w, z, i, fine, h, at)
        case B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}:
          still_ok(B.Held{q0, q1, q2, q3, q4, q5, q6}, w, z, i, fine, h, at)
        case B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}:
          still_ok(B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w, z, i, fine, h, at)
        case B.Flips{+q0, +q1, +q2, +q3}:
          still_ok(B.Flips{q0, q1, q2, q3}, w, z, i, fine, h, at)
        case B.Lift{+q0, +q1, +q2}:
          still_ok(B.Lift{q0, q1, q2}, w, z, i, fine, h, at)
        case B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}:
          still_ok(B.Tray{q0, q1, q2, q3, q4, q5}, w, z, i, fine, h, at)
        case B.Still{}:
          still_ok(B.Still{}, w, z, i, fine, h, at)
    case Some{B.Span{+phase, +powered, +to, +open, +near}}:
      match c:
        case B.Stock{+sand, +coal, +silicon, +take, +turn, +buffer, +count, +had}:
          (x1, r1) = fine
          (x2, r2) = r1
          (x3, r3) = r2
          (x4, r4) = r3
          (x5, x6) = r4
          went(z, i, B.span(to, phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, i, w),
            span_ok(to, phase, powered, open, near, sand, coal, silicon, take, turn, buffer, count, had, parts, t, i, w, z,
              few, fi, pk, (x1, (x2, x3)), x4, x5, x6, h))
        case B.Belt{+q0, +q1, +q2}:
          still_ok(B.Belt{q0, q1, q2}, w, z, i, fine, h, at)
        case B.Smelt{+q0, +q1, +q2, +q3, +q4}:
          still_ok(B.Smelt{q0, q1, q2, q3, q4}, w, z, i, fine, h, at)
        case B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}:
          still_ok(B.Held{q0, q1, q2, q3, q4, q5, q6}, w, z, i, fine, h, at)
        case B.Lanes{+q0, +q1, +q2, +q3, +q4}:
          still_ok(B.Lanes{q0, q1, q2, q3, q4}, w, z, i, fine, h, at)
        case B.Flips{+q0, +q1, +q2, +q3}:
          still_ok(B.Flips{q0, q1, q2, q3}, w, z, i, fine, h, at)
        case B.Lift{+q0, +q1, +q2}:
          still_ok(B.Lift{q0, q1, q2}, w, z, i, fine, h, at)
        case B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}:
          still_ok(B.Tray{q0, q1, q2, q3, q4, q5}, w, z, i, fine, h, at)
        case B.Still{}:
          still_ok(B.Still{}, w, z, i, fine, h, at)
    case Some{B.Lifter{+set, +unit, +full}}:
      match c:
        case B.Lift{+timer, +last, +ps}:
          went(z, i, B.lifter(set, unit, full, timer, last, ps, parts, t, i, w),
            lifting_ok(Nat.is_lt(List.length(&2, B.Partner, ps), 2n), U32.is_lt((timer + unit : U32), full), set, timer,
              (timer + unit : U32), full, last, ps, parts, t, i, w, z, few, fi, fine, h))
        case B.Belt{+q0, +q1, +q2}:
          still_ok(B.Belt{q0, q1, q2}, w, z, i, fine, h, at)
        case B.Smelt{+q0, +q1, +q2, +q3, +q4}:
          still_ok(B.Smelt{q0, q1, q2, q3, q4}, w, z, i, fine, h, at)
        case B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}:
          still_ok(B.Held{q0, q1, q2, q3, q4, q5, q6}, w, z, i, fine, h, at)
        case B.Lanes{+q0, +q1, +q2, +q3, +q4}:
          still_ok(B.Lanes{q0, q1, q2, q3, q4}, w, z, i, fine, h, at)
        case B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}:
          still_ok(B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w, z, i, fine, h, at)
        case B.Flips{+q0, +q1, +q2, +q3}:
          still_ok(B.Flips{q0, q1, q2, q3}, w, z, i, fine, h, at)
        case B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}:
          still_ok(B.Tray{q0, q1, q2, q3, q4, q5}, w, z, i, fine, h, at)
        case B.Still{}:
          still_ok(B.Still{}, w, z, i, fine, h, at)
    case Some{B.Stack{+dock, +front, +near}}:
      match c:
        case B.Tray{+last, +count, +full, +cool, +warm, +turn}:
          (x1, r1) = fine
          (x2, r2) = r1
          (x3, x4) = r2
          went(z, i, B.haul(dock, front, near, last, count, full, Nat.sub(cool, 1n), Nat.sub(warm, 1n), turn, parts, t, i, w),
            hauling_ok(full && Nat.is_eq(Nat.sub(cool, 1n), 0n), dock, front, near, last, count, full, Nat.sub(cool, 1n),
              Nat.sub(warm, 1n), turn, parts, t, i, w, z, few, fi, pk, x1, less(cool, 1n, 30n, x2), less(warm, 1n, 15n, x3), x4, h))
        case B.Belt{+q0, +q1, +q2}:
          still_ok(B.Belt{q0, q1, q2}, w, z, i, fine, h, at)
        case B.Smelt{+q0, +q1, +q2, +q3, +q4}:
          still_ok(B.Smelt{q0, q1, q2, q3, q4}, w, z, i, fine, h, at)
        case B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}:
          still_ok(B.Held{q0, q1, q2, q3, q4, q5, q6}, w, z, i, fine, h, at)
        case B.Lanes{+q0, +q1, +q2, +q3, +q4}:
          still_ok(B.Lanes{q0, q1, q2, q3, q4}, w, z, i, fine, h, at)
        case B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}:
          still_ok(B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}, w, z, i, fine, h, at)
        case B.Flips{+q0, +q1, +q2, +q3}:
          still_ok(B.Flips{q0, q1, q2, q3}, w, z, i, fine, h, at)
        case B.Lift{+q0, +q1, +q2}:
          still_ok(B.Lift{q0, q1, q2}, w, z, i, fine, h, at)
        case B.Still{}:
          still_ok(B.Still{}, w, z, i, fine, h, at)
    case Some{B.Gate{kind, set, near}}:
      still_ok(c, w, z, i, fine, h, at)
    case Some{B.Sink{}}:
      still_ok(c, w, z, i, fine, h, at)
    case Some{B.Fixed{}}:
      still_ok(c, w, z, i, fine, h, at)

# ---- One entry of the update order ----

def Ready(+n: Nat, +l: Nat, +m: Nat) -> Zone:
  Zone{n, l, 0n, m}

def Active(+n: Nat, +l: Nat, +m: Nat) -> Zone:
  Zone{n, l, 1n, m}

def naps_after(+cells: +List<B.Cell>, +i: Nat, +c: B.Cell) ->
    I.covers(naps(put(cells, i, c)), Nat.add(M.ones(B.cell_asleep(c)), naps(cells))):
  drop_le(naps(put(cells, i, c)), of(~nap_w, look(cells, i)),
    Nat.add(M.ones(B.cell_asleep(c)), naps(cells)), sum_put(~nap_w, cells, i, c))

def requeue_ok(gone: Bool, +c: B.Cell, +i: Nat, w: B.Work, +n: Nat, +l: Nat, +m: Nat,
  +e: {B.cell_asleep(c) == gone : Bool}, lt: I.covers(1n+i, n), ok: Updated(Active(n, l, m), i, B.Moved{c, w})) ->
    Held(Ready(n, l, 1n+m), B.requeue(gone, c, i, w)):
  match gone:
    case True{}:
      match w:
        case B.Work{+cells, +done, +todo, sold, wrong, lost}:
          (fine, r) = ok
          (held, fuel) = r
          (good, r1) = held
          (ld, r2) = r1
          (l2, r3) = r2
          (room, old) = r3
          (good_put(n, cells, i, n, l, c, good, fine), (ld, (M.swapped_listed(todo, n, l2),
            ((%Equal.sym(Nat, M.len(M.swap(todo)), M.len(todo), M.swapped_len(todo)) :
                I.covers(Nat.add(M.len(done), Nat.add(naps(put(cells, i, c)), _)), n);
              lin1([M.len(done), naps(put(cells, i, c)), naps(cells), M.len(todo), n],
                P{V{1n}, P{K{1n}, P{V{0n}, P{V{2n}, V{3n}}}}},
                P{P{K{1n}, V{2n}}, V{4n}}, P{V{0n}, P{V{1n}, V{3n}}}, V{4n}, {==},
                I.combine(naps(put(cells, i, c)), 1n+naps(cells),
                  1n+Nat.add(M.len(done), Nat.add(naps(cells), M.len(todo))), n,
                  (%e : I.covers(naps(put(cells, i, c)), Nat.add(M.ones(_), naps(cells))); naps_after(cells, i, c)),
                  room))),
              (%Equal.sym(Nat, M.len(M.swap(todo)), M.len(todo), M.swapped_len(todo)) :
                I.covers(Nat.add(twice(_), tired(put(cells, i, c))), 1n+m); fuel)))))
    case False{}:
      match w:
        case B.Work{+cells, +done, +todo, sold, wrong, lost}:
          (fine, r) = ok
          (held, fuel) = r
          (good, r1) = held
          (ld, r2) = r1
          (l2, r3) = r2
          (room, old) = r3
          (good_put(n, cells, i, n, l, c, good, fine), ((lt, ld), (l2,
            (lin1([M.len(done), naps(put(cells, i, c)), naps(cells), M.len(todo), n],
                P{V{1n}, P{K{1n}, P{V{0n}, P{V{2n}, V{3n}}}}},
                P{V{2n}, V{4n}}, P{P{K{1n}, V{0n}}, P{V{1n}, V{3n}}}, V{4n}, {==},
                I.combine(naps(put(cells, i, c)), naps(cells),
                  1n+Nat.add(M.len(done), Nat.add(naps(cells), M.len(todo))), n,
                  (%e : I.covers(naps(put(cells, i, c)), Nat.add(M.ones(_), naps(cells))); naps_after(cells, i, c)),
                  room)), fuel))))

def settle_ok(+i: Nat, r: B.Moved, +n: Nat, +l: Nat, +m: Nat, lt: I.covers(1n+i, n), ok: Updated(Active(n, l, m), i, r)) ->
    Held(Ready(n, l, 1n+m), B.settle(i, r)):
  match r:
    case B.Moved{+c, w}:
      requeue_ok(B.cell_asleep(c), c, i, w, n, l, m, {==}, lt, ok)

def look_there(j: Nat, cells: +List<B.Cell>, i: Nat, -n: Nat, -l: Nat, ok: Good(j, n, l, cells), lt: I.covers(1n+i, j),
  e: {look(cells, i) == None{} : Maybe<&2, B.Cell>}) -> Empty:
  match j cells i:
    case 0n Nil{} i:
      match lt:
    case 0n Con{h, t} i:
      match ok:
    case 1n+p Nil{} i:
      match ok:
    case 1n+p Con{h, t} 0n:
      not_none(B.Cell, h, Equal.sym(Maybe<&2, B.Cell>, Some{h}, None{}, e))
    case 1n+p Con{h, t} 1n+q:
      (x, rest) = ok
      look_there(p, t, q, n, l, rest, lt, e)

# Every part has at most n neighbours.
def Parts(+n: Nat, parts: +List<B.Part>) -> Data:
  match parts:
    case Nil{}:
      Unit
    case Con{p, r}:
      M.Both(PartOk(n, Some{p}), Parts(n, r))

def part_ok(parts: +List<B.Part>, i: Nat, -n: Nat, o: Parts(n, parts)) -> PartOk(n, List.get(&2, B.Part, parts, i)):
  match parts i:
    case Nil{} i:
      Unit{}
    case Con{p, r} 0n:
      (x, y) = o
      x
    case Con{p, r} 1n+j:
      (x, y) = o
      part_ok(r, j, n, y)

def visit_ok(cell: Maybe<&2, B.Cell>, +part: Maybe<&2, B.Part>, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +w: B.Work,
  +n: Nat, +l: Nat, +m: Nat, few: Few(Active(n, l, m), parts), +lt: I.covers(1n+i, n), pk: PartOk(n, part),
  at: {look(B.cells_of(w), i) == cell : Maybe<&2, B.Cell>}, fine: MaybeFine(Active(n, l, m), cell),
  no: {look(B.cells_of(w), i) == None{} : Maybe<&2, B.Cell>} -> Empty, h: Held(Active(n, l, m), w)) ->
    Held(Ready(n, l, 1n+m), B.visit(cell, part, parts, t, i, w)):
  match cell:
    case None{}:
      Empty.absurd(Held(Ready(n, l, 1n+m), B.visit(None{}, part, parts, t, i, w)), no(at))
    case Some{+c}:
      settle_ok(i, B.update(part, c, parts, t, i, w), n, l, m, lt,
        update_ok(part, c, parts, t, i, w, Active(n, l, m), few,
          Rep.le_trans(i, 1n+i, n, I.grow(i, i, Rep.le_refl(i)), lt), pk, fine, h, at))

# The loop has 1 + f updates left, f of them after this one.
def visited(f: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +rest: +List<Nat>, +cells: +List<B.Cell>, +done: +List<Nat>,
  +sold: Nat, +wrong: Bool, +lost: Bool, +n: Nat, +l: Nat, few: I.covers(List.length(&2, B.Part, parts), n),
  ps: Parts(n, parts), ok: Held(Ready(n, l, 1n+f), B.Work{cells, done, i <> rest, sold, wrong, lost})) ->
    Held(Ready(n, l, f), B.visit(look(cells, i), List.get(&2, B.Part, parts, i), parts, t, i,
      B.Work{cells, done, rest, sold, wrong, lost})):
  match f:
    case 0n:
      (good, r1) = ok
      (ld, r2) = r1
      (l2, r3) = r2
      (room, fuel) = r3
      Empty.absurd(Held(Ready(n, l, 0n), B.visit(look(cells, i), List.get(&2, B.Part, parts, i), parts, t, i,
          B.Work{cells, done, rest, sold, wrong, lost})),
        lin1([M.len(rest), tired(cells)],
          P{P{P{K{1n}, V{0n}}, P{K{1n}, V{0n}}}, V{1n}}, K{1n}, K{1n}, K{0n}, {==}, fuel))
    case 1n++m:
      (+good, r1) = ok
      (ld, r2) = r1
      (l2, r3) = r2
      (+lt, lr) = l2
      (room, fuel) = r3
      visit_ok(look(cells, i), List.get(&2, B.Part, parts, i), parts, t, i, B.Work{cells, done, rest, sold, wrong, lost},
        n, l, m, few, lt, part_ok(parts, i, n, ps), {==}, good_look(n, cells, i, Active(n, l, m), good),
        e => look_there(n, cells, i, n, l, good, lt, e),
        (good, (ld, (lr,
          (lin1([M.len(done), naps(cells), M.len(rest), n],
              P{V{0n}, P{V{1n}, P{K{1n}, V{2n}}}}, V{3n},
              P{K{1n}, P{V{0n}, P{V{1n}, V{2n}}}}, V{3n}, {==}, room),
            lin1([M.len(rest), tired(cells), m],
              P{P{P{K{1n}, V{0n}}, P{K{1n}, V{0n}}}, V{1n}}, P{K{2n}, V{2n}},
              P{P{V{0n}, V{0n}}, V{1n}}, V{2n}, {==}, fuel))))))

# ---- The loop: four updates per part are always enough ----

def tank(+n: Nat) -> Nat:
  Nat.mul(4n, n)

def tank_ok(+k: Nat, +d: Nat, +a: Nat, +t: Nat, +h: Nat, +n: Nat, +room: I.covers(Nat.add(k, Nat.add(d, Nat.add(a, t))), n),
  y: I.covers(h, Nat.add(a, n))) -> I.covers(Nat.add(twice(t), h), tank(n)):
  lin1([k, d, a, t, h, n],
    P{P{V{0n}, P{V{1n}, P{V{2n}, V{3n}}}}, P{P{V{0n}, P{V{1n}, P{V{2n}, V{3n}}}}, V{4n}}},
    P{V{5n}, P{V{5n}, P{V{2n}, V{5n}}}}, P{P{V{3n}, V{3n}}, V{4n}}, T{4n, V{5n}}, {==},
    I.combine(Nat.add(k, Nat.add(d, Nat.add(a, t))), n, Nat.add(Nat.add(k, Nat.add(d, Nat.add(a, t))), h), Nat.add(n, Nat.add(a, n)),
      room, I.combine(Nat.add(k, Nat.add(d, Nat.add(a, t))), n, h, Nat.add(a, n), room, y)))

def refuel(w: B.Work, +n: Nat, +l: Nat, -m: Nat, ok: Held(Ready(n, l, m), w)) -> Held(Ready(n, l, tank(n)), w):
  match w:
    case B.Work{+cells, +done, +todo, sold, wrong, lost}:
      (+good, r1) = ok
      (ld, r2) = r1
      (l2, r3) = r2
      (+room, fuel) = r3
      (good, (ld, (l2, (room, tank_ok(0n, M.len(done), naps(cells), M.len(todo), tired(cells), n, room,
        tired_le(n, cells, n, l, good))))))

def run_ok(fuel: Nat, +parts: +List<B.Part>, +t: B.Tick, w: B.Work, +n: Nat, +l: Nat,
  +few: I.covers(List.length(&2, B.Part, parts), n), +ps: Parts(n, parts), ok: Held(Ready(n, l, fuel), w)) ->
    Held(Ready(n, l, tank(n)), B.run(fuel, parts, t, w)):
  match fuel:
    case 0n:
      match w:
        case B.Work{cells, done, Nil{}, sold, wrong, lost}:
          refuel(B.Work{cells, done, Nil{}, sold, wrong, lost}, n, l, 0n, ok)
        case B.Work{+cells, done, Con{i, +rest}, sold, wrong, lost}:
          (good, r1) = ok
          (ld, r2) = r1
          (l2, r3) = r2
          (room, fuel) = r3
          Empty.absurd(Held(Ready(n, l, tank(n)), B.Work{cells, done, i <> rest, sold, wrong, True{}}), fuel)
    case 1n++f:
      match w:
        case B.Work{cells, done, Nil{}, sold, wrong, lost}:
          refuel(B.Work{cells, done, Nil{}, sold, wrong, lost}, n, l, 1n+f, ok)
        case B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
          run_ok(f, parts, t, B.visit(look(cells, i), List.get(&2, B.Part, parts, i), parts, t, i,
              B.Work{cells, done, rest, sold, wrong, lost}), n, l, few, ps,
            visited(f, parts, t, i, rest, cells, done, sold, wrong, lost, n, l, few, ps, ok))

def run_idle(x: Nat, +parts: +List<B.Part>, +t: B.Tick, cells: +List<B.Cell>, done: +List<Nat>, sold: Nat, wrong: Bool, lost: Bool) ->
    {B.run(x, parts, t, B.Work{cells, done, Nil{}, sold, wrong, lost}) == B.Work{cells, done, Nil{}, sold, wrong, lost} : B.Work}:
  match x:
    case 0n:
      {==}
    case 1n+p:
      {==}

# More fuel changes nothing: the loop never runs out.
def run_enough(fuel: Nat, +x: Nat, +parts: +List<B.Part>, +t: B.Tick, w: B.Work, +n: Nat, +l: Nat,
  +few: I.covers(List.length(&2, B.Part, parts), n), +ps: Parts(n, parts), ok: Held(Ready(n, l, fuel), w)) ->
    {B.run(Nat.add(fuel, x), parts, t, w) == B.run(fuel, parts, t, w) : B.Work}:
  match fuel:
    case 0n:
      match w:
        case B.Work{cells, done, Nil{}, sold, wrong, lost}:
          run_idle(x, parts, t, cells, done, sold, wrong, lost)
        case B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
          (good, r1) = ok
          (ld, r2) = r1
          (l2, r3) = r2
          (room, fuel) = r3
          Empty.absurd({B.run(x, parts, t, B.Work{cells, done, i <> rest, sold, wrong, lost}) ==
            B.Work{cells, done, i <> rest, sold, wrong, True{}} : B.Work}, fuel)
    case 1n++f:
      match w:
        case B.Work{cells, done, Nil{}, sold, wrong, lost}:
          {==}
        case B.Work{+cells, +done, Con{+i, +rest}, +sold, +wrong, +lost}:
          run_enough(f, x, parts, t, B.visit(look(cells, i), List.get(&2, B.Part, parts, i), parts, t, i,
              B.Work{cells, done, rest, sold, wrong, lost}), n, l, few, ps,
            visited(f, parts, t, i, rest, cells, done, sold, wrong, lost, n, l, few, ps, ok))

# ---- Feeding ----

# The blocks outside that the feeds stand for have places in the site.
def Feeds(+n: Nat, fs: +List<B.Feed>) -> Data:
  match fs:
    case Nil{}:
      Unit
    case Con{B.Feed{entry, dir, back, item, rate}, r}:
      M.Both(I.covers(back, n), Feeds(n, r))

def Filled(+z: Zone, f: B.Fill) -> Data:
  match f:
    case B.Fill{level, count, w}:
      Held(z, w)

def fed_ok(took: Maybe<&2, B.Work>, level: Nat, unit: Nat, count: Nat, w: B.Work, -z: Zone, s: MaybeHeld(z, took),
  h: Held(z, w)) -> Filled(z, B.fed(took, level, unit, count, w)):
  match took:
    case Some{v}:
      s
    case None{}:
      h

def fill_go_ok(n: Nat, +parts: +List<B.Part>, +t: B.Tick, +entry: Maybe<&2, Nat>, +dir: Game.Rot, +back: Nat, +unit: Nat,
  +item: M.Item, f: B.Fill, +z: Zone, +few: Few(z, parts), +fi: I.covers(back, zn(z)), ok: Filled(z, f)) ->
    Filled(z, B.fill.go(n, parts, t, entry, dir, back, unit, item, f)):
  match n:
    case 0n:
      ok
    case 1n+p:
      match f:
        case B.Fill{+level, +count, +w}:
          +h = {ok : Held(z, w)}
          fill_go_ok(p, parts, t, entry, dir, back, unit, item,
            B.fed(B.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w), level, unit, count, w),
            z, few, fi, fed_ok(B.ripe_give(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w), level, unit,
              count, w, z, ripe_ok(Nat.is_le(unit, level), parts, t, entry, dir, B.supply(back), item, w, z, few, fi, h), h))

# Bits of a list of numbers, less one.
def cost(xs: +List<Nat>) -> Nat:
  match xs:
    case Nil{}:
      0n
    case Con{x, r}:
      2n+Nat.add(x, cost(r))

def cost_snoc(xs: +List<Nat>, +x: Nat) -> {cost(List.append(&2, Nat, xs, [x])) == 2n+Nat.add(x, cost(xs)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{+y, +r}:
      %Equal.sym(Nat, cost(List.append(&2, Nat, r, [x])), 2n+Nat.add(x, cost(r)), cost_snoc(r, x)) :
        {2n+Nat.add(y, _) == 2n+Nat.add(x, 2n+Nat.add(y, cost(r))) : Nat}
      Equal.cong(Nat, Nat, n => 2n+n, Nat.add(y, 2n+Nat.add(x, cost(r))), Nat.add(x, 2n+Nat.add(y, cost(r))),
        Rep.le_antisym(Nat.add(y, 2n+Nat.add(x, cost(r))), Nat.add(x, 2n+Nat.add(y, cost(r))),
          lin([x, y, cost(r)], P{V{1n}, P{K{2n}, P{V{0n}, V{2n}}}},
            P{V{0n}, P{K{2n}, P{V{1n}, V{2n}}}}, {==}),
          lin([x, y, cost(r)], P{V{0n}, P{K{2n}, P{V{1n}, V{2n}}}},
            P{V{1n}, P{K{2n}, P{V{0n}, V{2n}}}}, {==})))

def PourOk(+z: Zone, j: Nat, p: B.Pour) -> Data:
  match p:
    case B.Pour{levels, coal, sand, w}:
      M.Both(I.covers(cost(levels), j), Held(z, w))

def Levelled(+z: Zone, +unit: Nat, f: B.Fill) -> Data:
  match f:
    case B.Fill{level, count, w}:
      M.Both(I.covers(level, Nat.mul(5n, unit)), Held(z, w))

def min_le_r(+a: Nat, +b: Nat) -> I.covers(Nat.min(a, b), b):
  match a b:
    case 0n b:
      Unit{}
    case 1n+p 0n:
      Unit{}
    case 1n+p 1n+q:
      min_le_r(p, q)

def capped_ok(+unit: Nat, f: B.Fill, -z: Zone, h: Filled(z, f)) -> Levelled(z, unit, B.capped(unit, f)):
  match f:
    case B.Fill{+level, count, w}:
      (min_le_r(level, Nat.mul(5n, unit)), h)

def grown(+levels: +List<Nat>, +level: Nat, +j: Nat, +unit: Nat, x: I.covers(level, Nat.mul(5n, unit)), y: I.covers(cost(levels), j)) ->
    I.covers(cost(List.append(&2, Nat, levels, [level])), Nat.add(j, 2n+Nat.mul(5n, unit))):
  %Equal.sym(Nat, cost(List.append(&2, Nat, levels, [level])), 2n+Nat.add(level, cost(levels)), cost_snoc(levels, level)) :
    I.covers(_, Nat.add(j, 2n+Nat.mul(5n, unit)))
  lin1([level, cost(levels), j, Nat.mul(5n, unit)], P{V{0n}, V{1n}}, P{V{3n}, V{2n}},
    P{K{2n}, P{V{0n}, V{1n}}}, P{V{2n}, P{K{2n}, V{3n}}}, {==},
    I.combine(level, Nat.mul(5n, unit), cost(levels), j, x, y))

def absorb_ok(f: B.Fill, acc: B.Pour, item: M.Item, +z: Zone, +j: Nat, +unit: Nat, x: Levelled(z, unit, f), y: PourOk(z, j, acc)) ->
    PourOk(z, Nat.add(j, 2n+Nat.mul(5n, unit)), B.absorb(f, acc, item)):
  match f:
    case B.Fill{+level, count, w}:
      match acc:
        case B.Pour{+levels, coal, sand, old}:
          match item:
            case M.Coal{}:
              (a, b) = x
              (c, d) = y
              (grown(levels, level, j, unit, a, c), b)
            case M.Sand{}:
              (a, b) = x
              (c, d) = y
              (grown(levels, level, j, unit, a, c), b)
            case M.Silicon{}:
              (a, b) = x
              (c, d) = y
              (grown(levels, level, j, unit, a, c), b)

def held_of(p: B.Pour, -z: Zone, -j: Nat, o: PourOk(z, j, p)) -> Held(z, B.work_of(p)):
  match p:
    case B.Pour{levels, coal, sand, w}:
      (a, b) = o
      b

def den_of(f: B.Feed) -> Nat:
  match f:
    case B.Feed{entry, dir, back, item, rate}:
      Rate.den(rate)

def feeds_tail(f: B.Feed, -r: +List<B.Feed>, -n: Nat, o: Feeds(n, f <> r)) -> Feeds(n, r):
  match f:
    case B.Feed{entry, dir, back, item, rate}:
      (x, y) = o
      y

def pour_one(f: B.Feed, +parts: +List<B.Part>, +t: B.Tick, +level: Nat, +acc: B.Pour, +z: Zone, +j: Nat, +rest: +List<B.Feed>,
  few: Few(z, parts), fs: Feeds(zn(z), f <> rest), +o: PourOk(z, j, acc)) ->
    PourOk(z, Nat.add(j, 2n+Nat.mul(5n, den_of(f))), B.absorb(B.fill(f, parts, t, level, B.work_of(acc)), acc, B.item_of(f))):
  match f:
    case B.Feed{+entry, +dir, +back, +item, +rate}:
      (fi, more) = fs
      +g = {B.fill.go(6n, parts, t, entry, dir, back, Rate.den(rate), item, B.Fill{Nat.add(Rate.num(rate), level), 0n, B.work_of(acc)}) : B.Fill}
      absorb_ok(B.capped(Rate.den(rate), g), acc, item, z, j, Rate.den(rate),
        capped_ok(Rate.den(rate), g, z, fill_go_ok(6n, parts, t, entry, dir, back, Rate.den(rate), item,
          B.Fill{Nat.add(Rate.num(rate), level), 0n, B.work_of(acc)}, z, few, fi, held_of(acc, z, j, o))), o)

def room_con(f: B.Feed, -r: +List<B.Feed>) -> {B.feed_room(f <> r) == Nat.add(2n+Nat.mul(5n, den_of(f)), B.feed_room(r)) : Nat}:
  match f:
    case B.Feed{entry, dir, back, item, rate}:
      {==}

def pour_ok(feeds: +List<B.Feed>, +parts: +List<B.Part>, +t: B.Tick, +levels: +List<Nat>, +acc: B.Pour, +z: Zone, +j: Nat,
  +few: Few(z, parts), +fs: Feeds(zn(z), feeds), o: PourOk(z, j, acc)) ->
    PourOk(z, Nat.add(j, B.feed_room(feeds)), B.pour(feeds, parts, t, levels, acc)):
  match feeds:
    case Nil{}:
      %Equal.sym(Nat, Nat.add(j, 0n), j, A.add_zero(j)) : PourOk(z, _, acc)
      o
    case Con{+f, +rest}:
      +acc2 = {B.absorb(B.fill(f, parts, t, P.head0(levels), B.work_of(acc)), acc, B.item_of(f)) : B.Pour}
      %Equal.sym(Nat, B.feed_room(f <> rest), Nat.add(2n+Nat.mul(5n, den_of(f)), B.feed_room(rest)), room_con(f, rest)) :
        PourOk(z, Nat.add(j, _), B.pour(rest, parts, t, P.tail0(levels), acc2))
      %A.add_assoc(j, 2n+Nat.mul(5n, den_of(f)), B.feed_room(rest)) :
        PourOk(z, _, B.pour(rest, parts, t, P.tail0(levels), acc2))
      pour_ok(rest, parts, t, P.tail0(levels), acc2, z, Nat.add(j, 2n+Nat.mul(5n, den_of(f))), few,
        feeds_tail(f, rest, zn(z), fs), pour_one(f, parts, t, P.head0(levels), acc, z, j, rest, few, fs, o))

# ---- A whole tick ----

def StateOk(+n: Nat, +l: Nat, +room: Nat, s: B.State) -> Data:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      M.Both(Held(Ready(n, l, tank(n)), B.Work{cells, Nil{}, order, 0n, False{}, False{}}),
        M.Both(I.covers(cost(levels), room), I.covers(clock, 19n)))

def later_ok(clock: Nat) -> I.covers(B.later(clock), 19n):
  match clock:
    case 0n:
      Unit{}
    case 1n:
      Unit{}
    case 2n:
      Unit{}
    case 3n:
      Unit{}
    case 4n:
      Unit{}
    case 5n:
      Unit{}
    case 6n:
      Unit{}
    case 7n:
      Unit{}
    case 8n:
      Unit{}
    case 9n:
      Unit{}
    case 10n:
      Unit{}
    case 11n:
      Unit{}
    case 12n:
      Unit{}
    case 13n:
      Unit{}
    case 14n:
      Unit{}
    case 15n:
      Unit{}
    case 16n:
      Unit{}
    case 17n:
      Unit{}
    case 18n:
      Unit{}
    case 19n+c:
      Unit{}

def ran_ok(+parts: +List<B.Part>, +t: B.Tick, p: B.Pour, +l: Nat, +j: Nat, ps: Parts(List.length(&2, B.Part, parts), parts),
  o: PourOk(Ready(List.length(&2, B.Part, parts), l, tank(List.length(&2, B.Part, parts))), j, p)) ->
    PourOk(Ready(List.length(&2, B.Part, parts), l, tank(List.length(&2, B.Part, parts))), j, B.ran(parts, t, p)):
  match p:
    case B.Pour{levels, coal, sand, w}:
      (a, b) = o
      (a, run_ok(tank(List.length(&2, B.Part, parts)), parts, t, w, List.length(&2, B.Part, parts), l,
        Rep.le_refl(List.length(&2, B.Part, parts)), ps, b))

def AfterOk(+n: Nat, +l: Nat, +room: Nat, a: B.After) -> Data:
  match a:
    case B.After{s, report}:
      StateOk(n, l, room, s)

def close_ok(p: B.Pour, clock: Nat, fault: Bool, +n: Nat, +l: Nat, -room: Nat,
  o: PourOk(Ready(n, l, tank(n)), room, p), c: I.covers(clock, 19n)) -> AfterOk(n, l, room, B.close(p, clock, fault)):
  match p:
    case B.Pour{levels, coal, sand, w}:
      match w:
        case B.Work{+cells, +done, +todo, sold, wrong, lost}:
          (a, b) = o
          (+good, r1) = b
          (ld, r2) = r1
          (l2, r3) = r2
          (room2, fuel) = r3
          +count = {(%Equal.sym(Nat, M.len(List.reverse.go(&2, Nat, done, todo)), Nat.add(M.len(done), M.len(todo)), M.rev_len(done, todo)) :
              I.covers(Nat.add(naps(cells), _), n);
            lin1([M.len(done), naps(cells), M.len(todo), n], P{V{0n}, P{V{1n}, V{2n}}}, V{3n},
              P{V{1n}, P{V{0n}, V{2n}}}, V{3n}, {==}, room2)) :
            I.covers(Nat.add(naps(cells), M.len(List.reverse.go(&2, Nat, done, todo))), n)}
          ((good, (Unit{}, (M.rev_listed(done, n, todo, ld, l2), (count,
              tank_ok(0n, 0n, naps(cells), M.len(List.reverse.go(&2, Nat, done, todo)), tired(cells), n, count,
                tired_le(n, cells, n, l, good)))))), (a, c))

def PlantOk(m: B.Plant) -> Data:
  match m:
    case B.Plant{+parts, +feeds}:
      M.Both(Parts(List.length(&2, B.Part, parts), parts), Feeds(List.length(&2, B.Part, parts), feeds))

def blocks_of(m: B.Plant) -> Nat:
  match m:
    case B.Plant{parts, feeds}:
      List.length(&2, B.Part, parts)

def feeds_of(m: B.Plant) -> Nat:
  match m:
    case B.Plant{parts, feeds}:
      B.feed_room(feeds)

def tick_ok(m: B.Plant, s: B.State, +l: Nat, k: PlantOk(m), o: StateOk(blocks_of(m), l, feeds_of(m), s)) ->
    AfterOk(blocks_of(m), l, feeds_of(m), B.tick(m, s)):
  match m:
    case B.Plant{+parts, +feeds}:
      match s:
        case B.State{+cells, +order, +levels, +clock, +warm, +fault}:
          (ps, fs) = k
          (h, r) = o
          +n = {List.length(&2, B.Part, parts) : Nat}
          +t = {B.tick_of(B.later(clock), warm) : B.Tick}
          +p0 = {B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}} : B.Pour}
          close_ok(B.ran(parts, t, B.pour(feeds, parts, t, levels, p0)), B.later(clock), fault, n, l, B.feed_room(feeds),
            ran_ok(parts, t, B.pour(feeds, parts, t, levels, p0), l, B.feed_room(feeds), ps,
              pour_ok(feeds, parts, t, levels, p0, Ready(n, l, tank(n)), 0n, Rep.le_refl(n), fs, (Unit{}, h))),
            later_ok(clock))

# ---- Neighbours ----

def Goes(+n: Nat, ws: +List<B.Way>) -> Data:
  match ws:
    case Nil{}:
      Unit
    case Con{B.Way{to, dir}, r}:
      M.Both(I.covers(1n+to, n), Goes(n, r))

def GoesM(+n: Nat, w: Maybe<&2, B.Way>) -> Data:
  match w:
    case None{}:
      Unit
    case Some{B.Way{to, dir}}:
      I.covers(1n+to, n)

def way_len(side: Maybe<&2, Game.Rot>, -k: Nat, +rest: +List<B.Way>, +j: Nat, x: I.covers(ways(rest), j)) ->
    I.covers(ways(B.way_if(side, k, rest)), 1n+j):
  match side:
    case None{}:
      I.grow(ways(rest), j, x)
    case Some{d}:
      x

def near_len(qs: +List<B.Tile>, +k: Nat, +p: B.Tile) -> I.covers(ways(B.near(qs, k, p)), B.tlen(qs)):
  match qs:
    case Nil{}:
      Unit{}
    case Con{+q, +rest}:
      way_len(B.touching(p, q), k, B.near(rest, 1n+k, p), B.tlen(rest), near_len(rest, 1n+k, p))

def way_goes(side: Maybe<&2, Game.Rot>, -k: Nat, -rest: +List<B.Way>, -n: Nat, x: I.covers(1n+k, n), y: Goes(n, rest)) ->
    Goes(n, B.way_if(side, k, rest)):
  match side:
    case None{}:
      y
    case Some{d}:
      (x, y)

# Room for k + 1 + m numbers is room for number k and m after it.
def here(+k: Nat, +m: Nat, +n: Nat, x: I.covers(Nat.add(k, 1n+m), n)) -> I.covers(1n+k, n):
  lin1([k, m, n], P{V{0n}, P{K{1n}, V{1n}}}, V{2n}, P{K{1n}, V{0n}}, V{2n}, {==}, x)

def later(+k: Nat, +m: Nat, +n: Nat, x: I.covers(Nat.add(k, 1n+m), n)) -> I.covers(Nat.add(1n+k, m), n):
  lin1([k, m, n], P{V{0n}, P{K{1n}, V{1n}}}, V{2n}, P{P{K{1n}, V{0n}}, V{1n}}, V{2n},
    {==}, x)

def near_goes(qs: +List<B.Tile>, +k: Nat, +p: B.Tile, +n: Nat, +x: I.covers(Nat.add(k, B.tlen(qs)), n)) ->
    Goes(n, B.near(qs, k, p)):
  match qs:
    case Nil{}:
      Unit{}
    case Con{+q, +rest}:
      way_goes(B.touching(p, q), k, B.near(rest, 1n+k, p), n, here(k, B.tlen(rest), n, x),
        near_goes(rest, 1n+k, p, n, later(k, B.tlen(rest), n, x)))

def one(w: Maybe<&2, B.Way>) -> Nat:
  match w:
    case None{}:
      0n
    case Some{x}:
      1n

def cons_len(w: Maybe<&2, B.Way>, -x: +List<B.Way>) -> {ways(B.cons_way(w, x)) == Nat.add(one(w), ways(x)) : Nat}:
  match w:
    case None{}:
      {==}
    case Some{v}:
      {==}

def pick_len(ws: +List<B.Way>, +c: Nat) -> {Nat.add(one(B.nth(ws, c)), ways(B.drop(ws, c))) == ways(ws) : Nat}:
  match ws:
    case Nil{}:
      {==}
    case Con{h, Nil{}}:
      {==}
    case Con{h, Con{+g, +t}}:
      match c:
        case 0n:
          {==}
        case 1n++p:
          Equal.trans(Nat, Nat.add(one(B.nth(g <> t, p)), 1n+ways(B.drop(g <> t, p))),
            1n+Nat.add(one(B.nth(g <> t, p)), ways(B.drop(g <> t, p))), 1n+ways(g <> t),
            A.add_succ(one(B.nth(g <> t, p)), ways(B.drop(g <> t, p))),
            Equal.cong(Nat, Nat, n => 1n+n, Nat.add(one(B.nth(g <> t, p)), ways(B.drop(g <> t, p))), ways(g <> t),
              pick_len(g <> t, p)))

# Another order has as many neighbours.
def permute_len(codes: +List<Nat>, +ws: +List<B.Way>) -> {ways(B.permute(codes, ws)) == ways(ws) : Nat}:
  match codes:
    case Nil{}:
      {==}
    case Con{+c, +cs}:
      Equal.trans(Nat, ways(B.cons_way(B.nth(ws, c), B.permute(cs, B.drop(ws, c)))),
        Nat.add(one(B.nth(ws, c)), ways(B.permute(cs, B.drop(ws, c)))), ways(ws),
        cons_len(B.nth(ws, c), B.permute(cs, B.drop(ws, c))),
        (%Equal.sym(Nat, ways(B.permute(cs, B.drop(ws, c))), ways(B.drop(ws, c)), permute_len(cs, B.drop(ws, c))) :
            {Nat.add(one(B.nth(ws, c)), _) == ways(ws) : Nat}; pick_len(ws, c)))

def nth_goes(ws: +List<B.Way>, c: Nat, -n: Nat, o: Goes(n, ws)) -> GoesM(n, B.nth(ws, c)):
  match ws:
    case Nil{}:
      Unit{}
    case Con{B.Way{to, dir}, Nil{}}:
      (x, y) = o
      x
    case Con{B.Way{to, dir}, Con{g, t}}:
      match c:
        case 0n:
          (x, y) = o
          x
        case 1n+p:
          (x, y) = o
          nth_goes(g <> t, p, n, y)

def drop_goes(ws: +List<B.Way>, c: Nat, -n: Nat, o: Goes(n, ws)) -> Goes(n, B.drop(ws, c)):
  match ws:
    case Nil{}:
      Unit{}
    case Con{h, Nil{}}:
      Unit{}
    case Con{B.Way{to, dir}, Con{g, t}}:
      match c:
        case 0n:
          (x, y) = o
          y
        case 1n+p:
          (x, y) = o
          (x, drop_goes(g <> t, p, n, y))

def cons_goes(w: Maybe<&2, B.Way>, -r: +List<B.Way>, -n: Nat, x: GoesM(n, w), y: Goes(n, r)) -> Goes(n, B.cons_way(w, r)):
  match w:
    case None{}:
      y
    case Some{B.Way{to, dir}}:
      (x, y)

def permute_goes(codes: +List<Nat>, +ws: +List<B.Way>, -n: Nat, +o: Goes(n, ws)) -> Goes(n, B.permute(codes, ws)):
  match codes:
    case Nil{}:
      o
    case Con{+c, cs}:
      cons_goes(B.nth(ws, c), B.permute(cs, B.drop(ws, c)), n, nth_goes(ws, c, n, o),
        permute_goes(cs, B.drop(ws, c), n, drop_goes(ws, c, n, o)))

# The neighbours of p in any order: at most as many as p touches.
def around_len(+codes: +List<Nat>, +places: +List<B.Tile>, +p: B.Tile, +l: Nat, x: I.covers(ways(B.near(places, 0n, p)), l)) ->
    I.covers(ways(B.permute(codes, B.near(places, 0n, p))), l):
  %Equal.sym(Nat, ways(B.permute(codes, B.near(places, 0n, p))), ways(B.near(places, 0n, p)),
    permute_len(codes, B.near(places, 0n, p))) : I.covers(_, l)
  x

def around_all(+codes: +List<Nat>, +places: +List<B.Tile>, +p: B.Tile) ->
    I.covers(ways(B.permute(codes, B.near(places, 0n, p))), B.tlen(places)):
  around_len(codes, places, p, B.tlen(places), near_len(places, 0n, p))

def around_goes(+codes: +List<Nat>, +places: +List<B.Tile>, +p: B.Tile) ->
    Goes(B.tlen(places), B.permute(codes, B.near(places, 0n, p))):
  permute_goes(codes, B.near(places, 0n, p), B.tlen(places), near_goes(places, 0n, p, B.tlen(places), Rep.le_refl(B.tlen(places))))

# ---- Parts at the start ----

def oven_ok(timing: M.Timing, on: Bool, ws: +List<B.Way>, -n: Nat, x: I.covers(ways(ws), n)) ->
    PartOk(n, Some{B.oven(timing, on, ws)}):
  match timing:
    case M.Float{}:
      x
    case M.Nominal{}:
      x

def lifter_ok(timing: M.Timing, item: Maybe<&2, M.Item>, -n: Nat) -> PartOk(n, Some{B.lifter_part(timing, item)}):
  match timing:
    case M.Float{}:
      Unit{}
    case M.Nominal{}:
      Unit{}

def part_of_ok(b: B.Block, +rot: Game.Rot, +item: Maybe<&2, M.Item>, +t: B.Tile, timing: M.Timing, +places: +List<B.Tile>,
  +i: Nat, on: Bool, +ws: +List<B.Way>, -n: Nat, x: I.covers(ways(ws), n)) ->
    PartOk(n, Some{B.part_of(b, rot, item, t, timing, places, i, on, ws)}):
  match b:
    case B.Smelter{}:
      oven_ok(timing, on, ws, n, x)
    case B.Node{}:
      Unit{}
    case B.Conveyor{}:
      Unit{}
    case B.Titanium{}:
      Unit{}
    case B.Armored{}:
      Unit{}
    case B.Plastanium{}:
      Unit{}
    case B.Junction{}:
      Unit{}
    case B.Bridge{}:
      x
    case B.Phase{}:
      x
    case B.Sorter{}:
      Unit{}
    case B.Inverted{}:
      Unit{}
    case B.Router{}:
      x
    case B.Distributor{}:
      x
    case B.Overflow{}:
      Unit{}
    case B.Underflow{}:
      Unit{}
    case B.Unloader{}:
      lifter_ok(timing, item, n)
    case B.Driver{}:
      Unit{}
    case B.Void{}:
      Unit{}

def parts_ok(ps: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +timing: M.Timing, +on: +List<Bool>, +orders: +List<B.Row>) ->
    Parts(B.tlen(places), B.parts(ps, k, places, timing, on, orders)):
  match ps:
    case Nil{}:
      Unit{}
    case Con{+t, rest}:
      (part_of_ok(B.block_of(t), B.rot_of(t), B.set_of(t), t, timing, places, k, B.bool_at(on, k),
          B.permute(B.row_at(orders, k), B.near(places, 0n, t)), B.tlen(places), around_all(B.row_at(orders, k), places, t)),
        parts_ok(rest, 1n+k, places, timing, on, orders))

def parts_len(ps: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +timing: M.Timing, +on: +List<Bool>, +orders: +List<B.Row>) ->
    {List.length(&2, B.Part, B.parts(ps, k, places, timing, on, orders)) == B.tlen(ps) : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, +rest}:
      Equal.cong(Nat, Nat, n => 1n+n, List.length(&2, B.Part, B.parts(rest, 1n+k, places, timing, on, orders)), B.tlen(rest),
        parts_len(rest, 1n+k, places, timing, on, orders))

def Rings(+n: Nat, rs: +List<B.Ring>) -> Data:
  match rs:
    case Nil{}:
      Unit
    case Con{B.Ring{ws}, r}:
      M.Both(I.covers(ways(ws), n), Rings(n, r))

def rings_ok(ps: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +orders: +List<B.Row>) ->
    Rings(B.tlen(places), B.rings(ps, k, places, orders)):
  match ps:
    case Nil{}:
      Unit{}
    case Con{+t, rest}:
      (around_all(B.row_at(orders, k), places, t), rings_ok(rest, 1n+k, places, orders))

def ring_ok(rs: +List<B.Ring>, i: Nat, -n: Nat, o: Rings(n, rs)) -> I.covers(ways(B.ring_at(rs, i)), n):
  match rs i:
    case Nil{} i:
      Unit{}
    case Con{B.Ring{ws}, r} 0n:
      (x, y) = o
      x
    case Con{B.Ring{ws}, r} 1n+j:
      (x, y) = o
      ring_ok(r, j, n, y)

def stacked_ok(tray: Bool, p: B.Part, dock: B.Dock, front: Maybe<&2, Nat>, ws: +List<B.Way>, -n: Nat, x: PartOk(n, Some{p}),
  y: I.covers(ways(ws), n)) -> PartOk(n, Some{B.stacked(tray, p, dock, front, ws)}):
  match tray:
    case True{}:
      y
    case False{}:
      x

def stacks_ok(ps: +List<B.Part>, +k: Nat, +places: +List<B.Tile>, +rs: +List<B.Ring>, +ds: +List<B.Dock>, -n: Nat,
  o: Parts(n, ps), +r: Rings(n, rs)) -> Parts(n, B.stacks(ps, k, places, rs, ds)):
  match ps:
    case Nil{}:
      Unit{}
    case Con{p, rest}:
      (x, y) = o
      (stacked_ok(B.is_tray(places, Some{k}), p, B.dock_at(ds, Some{k}),
          B.pick4(B.four(B.ring_at(rs, k)), B.rot_at(places, Some{k})), B.ring_at(rs, k), n, x, ring_ok(rs, k, n, r)),
        stacks_ok(rest, 1n+k, places, rs, ds, n, y, r))

def stacks_len(ps: +List<B.Part>, +k: Nat, +places: +List<B.Tile>, +rs: +List<B.Ring>, +ds: +List<B.Dock>) ->
    {List.length(&2, B.Part, B.stacks(ps, k, places, rs, ds)) == List.length(&2, B.Part, ps) : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{p, +rest}:
      Equal.cong(Nat, Nat, n => 1n+n, List.length(&2, B.Part, B.stacks(rest, 1n+k, places, rs, ds)),
        List.length(&2, B.Part, rest), stacks_len(rest, 1n+k, places, rs, ds))

def trays_ok(any: Bool, +ps: +List<B.Part>, +places: +List<B.Tile>, +orders: +List<B.Row>, o: Parts(B.tlen(places), ps)) ->
    Parts(B.tlen(places), B.trays(any, ps, places, orders)):
  match any:
    case False{}:
      o
    case True{}:
      stacks_ok(ps, 0n, places, B.rings(places, 0n, places, orders), B.docks_of(B.docks(places, orders)), B.tlen(places), o,
        rings_ok(places, 0n, places, orders))

def trays_len(any: Bool, +ps: +List<B.Part>, +places: +List<B.Tile>, +orders: +List<B.Row>) ->
    {List.length(&2, B.Part, B.trays(any, ps, places, orders)) == List.length(&2, B.Part, ps) : Nat}:
  match any:
    case False{}:
      {==}
    case True{}:
      stacks_len(ps, 0n, places, B.rings(places, 0n, places, orders), B.docks_of(B.docks(places, orders)))

def all_parts(+places: +List<B.Tile>, +timing: M.Timing, +nodes: +List<Nat>, +own: +List<Nat>, +orders: +List<B.Row>) -> +List<B.Part>:
  B.trays(B.has_tray(places), B.parts(places, 0n, places, timing, B.power(places, nodes, own), orders), places, orders)

def all_len(+places: +List<B.Tile>, +timing: M.Timing, +nodes: +List<Nat>, +own: +List<Nat>, +orders: +List<B.Row>) ->
    {List.length(&2, B.Part, all_parts(places, timing, nodes, own, orders)) == B.tlen(places) : Nat}:
  +ps = {B.parts(places, 0n, places, timing, B.power(places, nodes, own), orders) : +List<B.Part>}
  Equal.trans(Nat, List.length(&2, B.Part, all_parts(places, timing, nodes, own, orders)), List.length(&2, B.Part, ps),
    B.tlen(places), trays_len(B.has_tray(places), ps, places, orders),
    parts_len(places, 0n, places, timing, B.power(places, nodes, own), orders))

# ---- Feeds ----

def llen(ls: +List<B.Lead>) -> Nat:
  List.length(&2, B.Lead, ls)

def feeds_ok(ls: +List<B.Lead>, +k: Nat, +n: Nat, +x: I.covers(Nat.add(k, llen(ls)), n)) -> Feeds(n, B.feeds_of(ls, k)):
  match ls:
    case Nil{}:
      Unit{}
    case Con{B.Lead{item, entry, at, dir, rate}, +rest}:
      (Rep.le_trans(k, 1n+k, n, I.grow(k, k, Rep.le_refl(k)), here(k, llen(rest), n, x)),
        feeds_ok(rest, 1n+k, n, later(k, llen(rest), n, x)))

def tiles_app(xs: +List<B.Tile>, +ys: +List<B.Tile>) -> {B.tlen(List.append(&2, B.Tile, xs, ys)) == Nat.add(B.tlen(xs), B.tlen(ys)) : Nat}:
  match xs:
    case Nil{}:
      {==}
    case Con{h, +t}:
      Equal.cong(Nat, Nat, n => 1n+n, B.tlen(List.append(&2, B.Tile, t, ys)), Nat.add(B.tlen(t), B.tlen(ys)), tiles_app(t, ys))

def backs_len(ls: +List<B.Lead>) -> {B.tlen(B.backs(ls)) == llen(ls) : Nat}:
  match ls:
    case Nil{}:
      {==}
    case Con{B.Lead{item, entry, at, dir, rate}, +rest}:
      Equal.cong(Nat, Nat, n => 1n+n, B.tlen(B.backs(rest)), llen(rest), backs_len(rest))

def site_room(+a: +List<B.Tile>, +b: +List<B.Tile>, +c: +List<B.Tile>, +ls: +List<B.Lead>, +e: +List<B.Tile>) ->
    I.covers(Nat.add(Nat.add(B.tlen(a), Nat.add(B.tlen(b), B.tlen(c))), llen(ls)),
      B.tlen(List.append(&2, B.Tile, a, List.append(&2, B.Tile, b, List.append(&2, B.Tile, c, List.append(&2, B.Tile, B.backs(ls), e)))))):
  +de = {List.append(&2, B.Tile, B.backs(ls), e) : +List<B.Tile>}
  +cde = {List.append(&2, B.Tile, c, de) : +List<B.Tile>}
  +bcde = {List.append(&2, B.Tile, b, cde) : +List<B.Tile>}
  +left = {Nat.add(Nat.add(B.tlen(a), Nat.add(B.tlen(b), B.tlen(c))), llen(ls)) : Nat}
  %Equal.sym(Nat, B.tlen(List.append(&2, B.Tile, a, bcde)), Nat.add(B.tlen(a), B.tlen(bcde)), tiles_app(a, bcde)) :
    I.covers(left, _)
  %Equal.sym(Nat, B.tlen(bcde), Nat.add(B.tlen(b), B.tlen(cde)), tiles_app(b, cde)) :
    I.covers(left, Nat.add(B.tlen(a), _))
  %Equal.sym(Nat, B.tlen(cde), Nat.add(B.tlen(c), B.tlen(de)), tiles_app(c, de)) :
    I.covers(left, Nat.add(B.tlen(a), Nat.add(B.tlen(b), _)))
  %Equal.sym(Nat, B.tlen(de), Nat.add(B.tlen(B.backs(ls)), B.tlen(e)), tiles_app(B.backs(ls), e)) :
    I.covers(left, Nat.add(B.tlen(a), Nat.add(B.tlen(b), Nat.add(B.tlen(c), _))))
  %Equal.sym(Nat, B.tlen(B.backs(ls)), llen(ls), backs_len(ls)) :
    I.covers(left, Nat.add(B.tlen(a), Nat.add(B.tlen(b), Nat.add(B.tlen(c), Nat.add(_, B.tlen(e))))))
  lin([B.tlen(a), B.tlen(b), B.tlen(c), llen(ls), B.tlen(e)], P{P{V{0n}, P{V{1n}, V{2n}}}, V{3n}},
    P{V{0n}, P{V{1n}, P{V{2n}, P{V{3n}, V{4n}}}}}, {==})

def SiteOk(s: B.Site) -> Data:
  match s:
    case B.Site{places, feeds, nodes, own}:
      Feeds(B.tlen(places), feeds)

def site_of_ok(+ts: +List<B.Tile>, +ld: B.Leads, +dr: B.Drains, +grid: +List<Game.Link>) -> SiteOk(B.site_of(ts, ld, dr, grid)):
  +ls = {B.grouped(B.leads_of(ld)) : +List<B.Lead>}
  feeds_ok(ls, Nat.add(B.tlen(ts), Nat.add(B.tlen(B.extra_of(ld)), B.tlen(B.drain_extra(dr)))),
    B.tlen(List.append(&2, B.Tile, ts, List.append(&2, B.Tile, B.extra_of(ld), List.append(&2, B.Tile, B.drain_extra(dr),
      List.append(&2, B.Tile, B.backs(ls), B.voids_of(dr)))))),
    site_room(ts, B.extra_of(ld), B.drain_extra(dr), ls, B.voids_of(dr)))

def site_ok(d: B.Design) -> SiteOk(B.site(d)):
  match d:
    case B.Design{B.Layout{w, h, +tiles}, +inlets, +outlets, +grid}:
      +ts = {B.shift(tiles) : +List<B.Tile>}
      site_of_ok(ts, B.leads(inlets, ts, B.tlen(ts)), B.drains(outlets, ts), grid)

# ---- Cells at the start ----

# An unloader has at most l neighbours.
def Snug(b: B.Block, +l: Nat, +w: Nat) -> Data:
  match b:
    case B.Unloader{}:
      I.covers(w, l)
    case o:
      Unit

def Tight(+l: Nat, ps: +List<B.Tile>, +places: +List<B.Tile>) -> Data:
  match ps:
    case Nil{}:
      Unit
    case Con{+t, rest}:
      M.Both(Snug(B.block_of(t), l, ways(B.near(places, 0n, t))), Tight(l, rest, places))

def snug_any(b: B.Block, -l: Nat, -w: Nat, x: I.covers(w, l)) -> Snug(b, l, w):
  match b:
    case B.Smelter{}:
      Unit{}
    case B.Node{}:
      Unit{}
    case B.Conveyor{}:
      Unit{}
    case B.Titanium{}:
      Unit{}
    case B.Armored{}:
      Unit{}
    case B.Plastanium{}:
      Unit{}
    case B.Junction{}:
      Unit{}
    case B.Bridge{}:
      Unit{}
    case B.Phase{}:
      Unit{}
    case B.Sorter{}:
      Unit{}
    case B.Inverted{}:
      Unit{}
    case B.Router{}:
      Unit{}
    case B.Distributor{}:
      Unit{}
    case B.Overflow{}:
      Unit{}
    case B.Underflow{}:
      Unit{}
    case B.Unloader{}:
      x
    case B.Driver{}:
      Unit{}
    case B.Void{}:
      Unit{}

def tight_all(ps: +List<B.Tile>, +places: +List<B.Tile>) -> Tight(B.tlen(places), ps, places):
  match ps:
    case Nil{}:
      Unit{}
    case Con{+t, rest}:
      (snug_any(B.block_of(t), B.tlen(places), ways(B.near(places, 0n, t)), near_len(places, 0n, t)), tight_all(rest, places))

def partners_len(ws: +List<B.Way>, +used: +List<Nat>) -> {mates(B.partners(ws, used)) == ways(ws) : Nat}:
  match ws:
    case Nil{}:
      {==}
    case Con{B.Way{to, dir}, +rest}:
      Equal.cong(Nat, Nat, n => 1n+n, mates(B.partners(rest, P.tail0(used))), ways(rest), partners_len(rest, P.tail0(used)))

def partners_goals(ws: +List<B.Way>, +used: +List<Nat>, -n: Nat, o: Goes(n, ws)) -> Goals(n, B.partners(ws, used)):
  match ws:
    case Nil{}:
      Unit{}
    case Con{B.Way{to, dir}, rest}:
      (x, y) = o
      (x, partners_goals(rest, P.tail0(used), n, y))

def flips_fine(rot: Game.Rot, -n: Nat, -l: Nat) -> Fine(n, l, B.flips_of(rot)):
  match rot:
    case Game.East{}:
      Unit{}
    case Game.North{}:
      Unit{}
    case Game.West{}:
      Unit{}
    case Game.South{}:
      Unit{}

def flips_light(rot: Game.Rot) -> {tired_w(B.flips_of(rot)) == 0n : Nat}:
  match rot:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def fresh_fine(b: B.Block, rot: Game.Rot, +ws: +List<B.Way>, +used: +List<Nat>, +n: Nat, +l: Nat, x: Snug(b, l, ways(ws)),
  y: Goes(n, ws)) -> Fine(n, l, B.fresh(b, rot, ws, used)):
  match b:
    case B.Smelter{}:
      (Unit{}, (Unit{}, (Unit{}, Unit{})))
    case B.Node{}:
      Unit{}
    case B.Conveyor{}:
      Unit{}
    case B.Titanium{}:
      Unit{}
    case B.Armored{}:
      Unit{}
    case B.Plastanium{}:
      (Unit{}, (Unit{}, (Unit{}, Unit{})))
    case B.Junction{}:
      ((Unit{}, Unit{}), ((Unit{}, Unit{}), ((Unit{}, Unit{}), (Unit{}, Unit{}))))
    case B.Bridge{}:
      (Unit{}, (Unit{}, (Unit{}, (Unit{}, ((Unit{}, Unit{}), Unit{})))))
    case B.Phase{}:
      (Unit{}, (Unit{}, (Unit{}, (Unit{}, ((Unit{}, Unit{}), Unit{})))))
    case B.Sorter{}:
      flips_fine(rot, n, l)
    case B.Inverted{}:
      flips_fine(rot, n, l)
    case B.Router{}:
      (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{}))))
    case B.Distributor{}:
      (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{}))))
    case B.Overflow{}:
      flips_fine(rot, n, l)
    case B.Underflow{}:
      flips_fine(rot, n, l)
    case B.Unloader{}:
      ranks_ok(B.partners(ws, used), Ready(n, l, 0n),
        (%Equal.sym(Nat, mates(B.partners(ws, used)), ways(ws), partners_len(ws, used)) : I.covers(_, l); x),
        partners_goals(ws, used, n, y))
    case B.Driver{}:
      Unit{}
    case B.Void{}:
      Unit{}

def fresh_light(b: B.Block, rot: Game.Rot, +ws: +List<B.Way>, +used: +List<Nat>) -> {tired_w(B.fresh(b, rot, ws, used)) == 0n : Nat}:
  match b:
    case B.Smelter{}:
      {==}
    case B.Node{}:
      {==}
    case B.Conveyor{}:
      {==}
    case B.Titanium{}:
      {==}
    case B.Armored{}:
      {==}
    case B.Plastanium{}:
      {==}
    case B.Junction{}:
      {==}
    case B.Bridge{}:
      {==}
    case B.Phase{}:
      {==}
    case B.Sorter{}:
      flips_light(rot)
    case B.Inverted{}:
      flips_light(rot)
    case B.Router{}:
      {==}
    case B.Distributor{}:
      {==}
    case B.Overflow{}:
      flips_light(rot)
    case B.Underflow{}:
      flips_light(rot)
    case B.Unloader{}:
      {==}
    case B.Driver{}:
      {==}
    case B.Void{}:
      {==}

def snug_permuted(b: B.Block, +codes: +List<Nat>, +places: +List<B.Tile>, +t: B.Tile, +l: Nat, x: Snug(b, l, ways(B.near(places, 0n, t)))) ->
    Snug(b, l, ways(B.permute(codes, B.near(places, 0n, t)))):
  match b:
    case B.Smelter{}:
      Unit{}
    case B.Node{}:
      Unit{}
    case B.Conveyor{}:
      Unit{}
    case B.Titanium{}:
      Unit{}
    case B.Armored{}:
      Unit{}
    case B.Plastanium{}:
      Unit{}
    case B.Junction{}:
      Unit{}
    case B.Bridge{}:
      Unit{}
    case B.Phase{}:
      Unit{}
    case B.Sorter{}:
      Unit{}
    case B.Inverted{}:
      Unit{}
    case B.Router{}:
      Unit{}
    case B.Distributor{}:
      Unit{}
    case B.Overflow{}:
      Unit{}
    case B.Underflow{}:
      Unit{}
    case B.Unloader{}:
      around_len(codes, places, t, l, x)
    case B.Driver{}:
      Unit{}
    case B.Void{}:
      Unit{}

def cells_good(ps: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +orders: +List<B.Row>, +used: +List<B.Row>, +l: Nat,
  x: Tight(l, ps, places)) -> Good(B.tlen(ps), B.tlen(places), l, B.cells(ps, k, places, orders, used)):
  match ps:
    case Nil{}:
      Unit{}
    case Con{+t, rest}:
      (a, b) = x
      (fresh_fine(B.block_of(t), B.rot_of(t), B.permute(B.row_at(orders, k), B.near(places, 0n, t)), B.row_at(used, k),
          B.tlen(places), l, snug_permuted(B.block_of(t), B.row_at(orders, k), places, t, l, a),
          around_goes(B.row_at(orders, k), places, t)), cells_good(rest, 1n+k, places, orders, used, l, b))

def cells_light(ps: +List<B.Tile>, +k: Nat, +places: +List<B.Tile>, +orders: +List<B.Row>, +used: +List<B.Row>) ->
    {tired(B.cells(ps, k, places, orders, used)) == 0n : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{+t, rest}:
      +c = {B.fresh(B.block_of(t), B.rot_of(t), B.permute(B.row_at(orders, k), B.near(places, 0n, t)), B.row_at(used, k)) : B.Cell}
      %Equal.sym(Nat, tired_w(c), 0n, fresh_light(B.block_of(t), B.rot_of(t),
        B.permute(B.row_at(orders, k), B.near(places, 0n, t)), B.row_at(used, k))) :
        {Nat.add(_, tired(B.cells(rest, 1n+k, places, orders, used))) == 0n : Nat}
      cells_light(rest, 1n+k, places, orders, used)

def naps_tired(cells: +List<B.Cell>) -> I.covers(naps(cells), tired(cells)):
  match cells:
    case Nil{}:
      Unit{}
    case Con{+c, +t}:
      I.combine(M.ones(B.cell_asleep(c)), tired_w(c), naps(t), tired(t),
        I.base(M.ones(B.cell_asleep(c)), M.ones(drowsy(c))), naps_tired(t))

def cons_listed(yes: Bool, -k: Nat, -ks: +List<Nat>, -n: Nat, x: I.covers(1n+k, n), y: M.Listed(n, ks)) ->
    M.Listed(n, B.cons_nat(yes, k, ks)):
  match yes:
    case True{}:
      (x, y)
    case False{}:
      y

def cons_nat_len(yes: Bool, -k: Nat, +ks: +List<Nat>, +j: Nat, x: I.covers(M.len(ks), j)) -> I.covers(M.len(B.cons_nat(yes, k, ks)), 1n+j):
  match yes:
    case True{}:
      x
    case False{}:
      I.grow(M.len(ks), j, x)

def order_listed(ps: +List<B.Tile>, +k: Nat, +n: Nat, +x: I.covers(Nat.add(k, B.tlen(ps)), n)) -> M.Listed(n, B.order(ps, k)):
  match ps:
    case Nil{}:
      Unit{}
    case Con{t, +rest}:
      cons_listed(B.updates(B.block_of(t)), k, B.order(rest, 1n+k), n, here(k, B.tlen(rest), n, x),
        order_listed(rest, 1n+k, n, later(k, B.tlen(rest), n, x)))

def order_len(ps: +List<B.Tile>, +k: Nat) -> I.covers(M.len(B.order(ps, k)), B.tlen(ps)):
  match ps:
    case Nil{}:
      Unit{}
    case Con{t, +rest}:
      cons_nat_len(B.updates(B.block_of(t)), k, B.order(rest, 1n+k), B.tlen(rest), order_len(rest, 1n+k))

def zeros_cost(fs: +List<B.Feed>) -> I.covers(cost(B.zeros(fs)), B.feed_room(fs)):
  match fs:
    case Nil{}:
      Unit{}
    case Con{B.Feed{entry, dir, back, item, +rate}, +rest}:
      I.combine(2n, 2n+Nat.mul(5n, Rate.den(rate)), cost(B.zeros(rest)), B.feed_room(rest), Unit{}, zeros_cost(rest))

def TightSite(+l: Nat, s: B.Site) -> Data:
  match s:
    case B.Site{+places, feeds, nodes, own}:
      Tight(l, places, places)

def size_of(s: B.Site) -> Nat:
  match s:
    case B.Site{places, feeds, nodes, own}:
      B.tlen(places)

def start_at(+places: +List<B.Tile>, +feeds: +List<B.Feed>, +orders: +List<B.Row>, +used: +List<B.Row>, +fault: Bool, +l: Nat,
  x: Tight(l, places, places)) ->
    StateOk(B.tlen(places), l, B.feed_room(feeds), B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n),
      B.zeros(feeds), 0n, False{}, fault}):
  +n = {B.tlen(places) : Nat}
  +cs = {B.cells(places, 0n, places, orders, used) : +List<B.Cell>}
  +light = {cells_light(places, 0n, places, orders, used) : {tired(cs) == 0n : Nat}}
  +room = {I.combine(naps(cs), 0n, M.len(B.order(places, 0n)), n,
    (%light : I.covers(naps(cs), _); naps_tired(cs)), order_len(places, 0n)) :
      I.covers(Nat.add(naps(cs), M.len(B.order(places, 0n))), n)}
  +good = {cells_good(places, 0n, places, orders, used, l, x) : Good(n, n, l, cs)}
  ((good, (Unit{}, (order_listed(places, 0n, n, Rep.le_refl(n)), (room,
      tank_ok(0n, 0n, naps(cs), M.len(B.order(places, 0n)), tired(cs), n, room, tired_le(n, cs, n, l, good)))))),
    (zeros_cost(feeds), Unit{}))

def start_ok(s: B.Site, luck: B.Luck, timing: M.Timing, +fault: Bool, +l: Nat, k: SiteOk(s), x: TightSite(l, s)) ->
    M.Both(PlantOk(B.plant_of(s, timing, luck)),
      StateOk(blocks_of(B.plant_of(s, timing, luck)), l, feeds_of(B.plant_of(s, timing, luck)), B.start(s, luck, fault))):
  match s:
    case B.Site{+places, +feeds, +nodes, +own}:
      match luck:
        case B.Luck{+orders, +used}:
          +tm = timing
          +e = {Equal.sym(Nat, List.length(&2, B.Part, all_parts(places, tm, nodes, own, orders)), B.tlen(places),
            all_len(places, tm, nodes, own, orders)) :
            {B.tlen(places) == List.length(&2, B.Part, all_parts(places, tm, nodes, own, orders)) : Nat}}
          (((%e : Parts(_, all_parts(places, tm, nodes, own, orders));
              trays_ok(B.has_tray(places), B.parts(places, 0n, places, tm, B.power(places, nodes, own), orders), places, orders,
                parts_ok(places, 0n, places, tm, B.power(places, nodes, own), orders))),
              (%e : Feeds(_, feeds); k)),
            (%e : StateOk(_, l, B.feed_room(feeds), B.State{B.cells(places, 0n, places, orders, used), B.order(places, 0n),
                B.zeros(feeds), 0n, False{}, fault});
              start_at(places, feeds, orders, used, fault, l, x)))

def tight_site(s: B.Site) -> TightSite(size_of(s), s):
  match s:
    case B.Site{+places, feeds, nodes, own}:
      tight_all(places, places)

# ---- The bits of a state ----

def fit_nats(xs: +List<Nat>, +r: M.Bits(), +k: Nat, +y: I.covers(M.blen(r), k)) ->
    I.covers(M.blen(M.put_nats(xs, r)), 1n+Nat.add(cost(xs), k)):
  match xs:
    case Nil{}:
      y
    case Con{+x, +rest}:
      Rep.le_trans(M.blen(M.put_nat(x, M.put_nats(rest, r))), 1n+Nat.add(x, 1n+Nat.add(cost(rest), k)),
        2n+Nat.add(Nat.add(x, cost(rest)), k),
        fit_nat(x, x, M.put_nats(rest, r), 1n+Nat.add(cost(rest), k), Rep.le_refl(x), fit_nats(rest, r, k, y)),
        lin([x, cost(rest), k], P{K{1n}, P{V{0n}, P{K{1n}, P{V{1n}, V{2n}}}}},
          P{K{2n}, P{P{V{0n}, V{1n}}, V{2n}}}, {==}))

def fit_cells(cs: +List<B.Cell>, +j: Nat, +n: Nat, +l: Nat, +r: M.Bits(), +k: Nat, x: Good(j, n, l, cs), +y: I.covers(M.blen(r), k)) ->
    I.covers(M.blen(B.bits_cells(cs, r)), 1n+Nat.add(Nat.mul(j, 1n+cell_room(n, l)), k)):
  match cs j:
    case Nil{} 0n:
      y
    case Con{+c, +rest} 1n++p:
      (a, b) = x
      Rep.le_trans(M.blen(B.bits_cell(c, B.bits_cells(rest, r))),
        Nat.add(cell_room(n, l), 1n+Nat.add(Nat.mul(p, 1n+cell_room(n, l)), k)),
        Nat.add(1n+Nat.add(cell_room(n, l), Nat.mul(p, 1n+cell_room(n, l))), k),
        fit_cell(c, n, l, B.bits_cells(rest, r), 1n+Nat.add(Nat.mul(p, 1n+cell_room(n, l)), k), a,
          fit_cells(rest, p, n, l, r, k, b, y)),
        lin([cell_room(n, l), Nat.mul(p, 1n+cell_room(n, l)), k],
          P{V{0n}, P{K{1n}, P{V{1n}, V{2n}}}}, P{P{K{1n}, P{V{0n}, V{1n}}}, V{2n}}, {==}))
    case Nil{} 1n+p:
      Empty.absurd(I.covers(M.blen(B.bits_cells(Nil{}, r)), 1n+Nat.add(Nat.mul(1n+p, 1n+cell_room(n, l)), k)), x)
    case Con{+c, +rest} 0n:
      Empty.absurd(I.covers(M.blen(B.bits_cells(c <> rest, r)), 1n+Nat.add(Nat.mul(0n, 1n+cell_room(n, l)), k)), x)

def listed_cost(xs: +List<Nat>, +n: Nat, x: M.Listed(n, xs)) -> I.covers(cost(xs), Nat.mul(M.len(xs), 1n+n)):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+i, +rest}:
      (a, b) = x
      I.combine(1n+i, n, cost(rest), Nat.mul(M.len(rest), 1n+n), a, listed_cost(rest, n, b))

def mul_grow(a: Nat, b: Nat, +c: Nat, x: I.covers(a, b)) -> I.covers(Nat.mul(a, c), Nat.mul(b, c)):
  match a b:
    case 0n b:
      Unit{}
    case 1n+p 0n:
      Empty.absurd(I.covers(Nat.mul(1n+p, c), 0n), x)
    case 1n++p 1n++q:
      I.combine(c, c, Nat.mul(p, c), Nat.mul(q, c), Rep.le_refl(c), mul_grow(p, q, c, x))

# The bits a state of n blocks takes at most; l: the neighbours of an unloader.
def need(+n: Nat, +l: Nat, +feed: Nat) -> Nat:
  Nat.add(Nat.mul(n, 1n+cell_room(n, l)), Nat.add(Nat.mul(n, 1n+n), Nat.add(feed, 25n)))

def order_fits(+k: Nat, +d: Nat, +a: Nat, +n: Nat, x: I.covers(Nat.add(k, Nat.add(d, a)), n)) -> I.covers(a, n):
  lin1([k, d, a, n], P{V{0n}, P{V{1n}, V{2n}}}, V{3n}, V{2n}, V{3n}, {==}, x)

def fit_state(s: B.State, +n: Nat, +l: Nat, +feed: Nat, ok: StateOk(n, l, feed, s)) -> I.covers(M.blen(B.state_bits(s)), need(n, l, feed)):
  match s:
    case B.State{+cells, +order, +levels, +clock, +warm, +fault}:
      (h, r) = ok
      (good, r1) = h
      (ld, r2) = r1
      (l2, r3) = r2
      (room, fuel) = r3
      (lv, ck) = r
      +r5 = {M.put_nat(clock, M.put_bool(warm, M.put_bool(fault, Nil{}))) : M.Bits()}
      +r4 = {M.put_nats(levels, r5) : M.Bits()}
      Rep.le_trans(M.blen(B.bits_cells(cells, M.put_nats(order, r4))),
        1n+Nat.add(Nat.mul(n, 1n+cell_room(n, l)), 1n+Nat.add(cost(order), 1n+Nat.add(cost(levels), 22n))),
        need(n, l, feed),
        fit_cells(cells, n, n, l, M.put_nats(order, r4), 1n+Nat.add(cost(order), 1n+Nat.add(cost(levels), 22n)), good,
          fit_nats(order, r4, 1n+Nat.add(cost(levels), 22n), fit_nats(levels, r5, 22n,
            fit_nat(clock, 19n, M.put_bool(warm, M.put_bool(fault, Nil{})), 2n, ck, Unit{})))),
        lin1([Nat.mul(n, 1n+cell_room(n, l)), cost(order), cost(levels), Nat.mul(n, 1n+n), feed],
          P{V{1n}, V{2n}}, P{V{3n}, V{4n}},
          P{K{1n}, P{V{0n}, P{K{1n}, P{V{1n}, P{K{1n}, P{V{2n}, K{22n}}}}}}},
          P{V{0n}, P{V{3n}, P{V{4n}, K{25n}}}}, {==},
          I.combine(cost(order), Nat.mul(n, 1n+n), cost(levels), feed,
            Rep.le_trans(cost(order), Nat.mul(M.len(order), 1n+n), Nat.mul(n, 1n+n), listed_cost(order, n, l2),
              mul_grow(M.len(order), n, 1n+n, order_fits(0n, naps(cells), M.len(order), n, room))), lv)))

# ---- Every run of every job repeats ----

def Kept(+l: Nat, x: B.Live) -> Data:
  match x:
    case B.Live{+m, s}:
      M.Both(PlantOk(m), StateOk(blocks_of(m), l, feeds_of(m), s))

def after_ok(+m: B.Plant, a: B.After, -l: Nat, k: PlantOk(m), o: AfterOk(blocks_of(m), l, feeds_of(m), a)) ->
    Kept(l, B.after(m, a)):
  match a:
    case B.After{s, report}:
      (k, o)

# A tick keeps every bound.
def step_ok(x: B.Live, +l: Nat, o: Kept(l, x)) -> Kept(l, B.step(x)):
  match x:
    case B.Live{+m, +s}:
      (+k, h) = o
      after_ok(m, B.tick(m, s), l, k, tick_ok(m, s, l, k, h))

def init_ok(+j: B.Job, +l: Nat, x: TightSite(l, B.site(B.design_of(j)))) -> Kept(l, B.init(j)):
  match j:
    case B.Job{+d, +timing, +luck}:
      start_ok(B.site(d), luck, timing, Bool.not(B.placed(d)) || B.dock_short(B.site(d), luck), l, site_ok(d), x)

def wide(+j: B.Job) -> Nat:
  size_of(B.site(B.design_of(j)))

def Safe(+j: B.Job, +x: B.Live) -> Data:
  M.Both({B.live_plant(x) == B.compile(j) : B.Plant}, Kept(wide(j), x))

def safe_step(+j: B.Job, +x: B.Live, ok: Safe(j, x)) -> Safe(j, B.step(x)):
  (pe, k) = ok
  (Equal.trans(B.Plant, B.live_plant(B.step(x)), B.live_plant(x), B.compile(j), B.step_plant(x), pe), step_ok(x, wide(j), k))

def safe_init(+j: B.Job) -> Safe(j, B.init(j)):
  ({==}, init_ok(j, wide(j), tight_site(B.site(B.design_of(j)))))

def plant_need(+m: B.Plant, +l: Nat) -> Nat:
  need(blocks_of(m), l, feeds_of(m))

def bits(+j: B.Job) -> Nat:
  1n+plant_need(B.compile(j), wide(j))

def bound(+j: B.Job) -> Nat:
  Rep.pow2(bits(j))

def kept_fits(x: B.Live, +l: Nat, o: Kept(l, x)) -> I.covers(M.blen(B.state_bits(B.live_state(x))), plant_need(B.live_plant(x), l)):
  match x:
    case B.Live{+m, +s}:
      (k, h) = o
      fit_state(s, blocks_of(m), l, feeds_of(m), h)

def coded(+j: B.Job, +x: B.Live, ok: Safe(j, x)) -> I.covers(1n+B.code(j, x), bound(j)):
  (pe, k) = ok
  %pe : I.covers(1n+B.code(j, x), Rep.pow2(1n+plant_need(_, wide(j))))
  Rep.le_trans(1n+M.number(B.state_bits(B.live_state(x))), Rep.pow2(1n+M.blen(B.state_bits(B.live_state(x)))),
    Rep.pow2(1n+plant_need(B.live_plant(x), wide(j))), M.number_below(B.state_bits(B.live_state(x))),
    M.pow2_mono(1n+M.blen(B.state_bits(B.live_state(x))), 1n+plant_need(B.live_plant(x), wide(j)), kept_fits(x, wide(j), k)))

def code_inj(+j: B.Job, +x: B.Live, +y: B.Live, a: Safe(j, x), b: Safe(j, y), e: {B.code(j, x) == B.code(j, y) : Nat}) ->
    {x == y : B.Live}:
  match x y:
    case B.Live{+m, +s} B.Live{+k, +t}:
      (ma, sa) = a
      (mb, sb) = b
      B.live_joined(m, k, s, t, Equal.trans(B.Plant, m, B.compile(j), k, ma, Equal.sym(B.Plant, k, B.compile(j), mb)),
        M.fst({s == t : B.State}, {Nil{} == Nil{} : M.Bits()},
          B.state_bits_inj(s, t, Nil{}, Nil{}, M.number_inj(B.state_bits(s), B.state_bits(t), e))))

# The run of every job, placed or not, comes back to an earlier state.
def job_cycle(+j: B.Job) -> Rep.cycle(~B.Live, ~B.step, B.init(j)):
  Rep.first_repeat(~B.Live, ~B.step, ~B.same_live, ~(x => y => +e => B.live_sound(x, y, e)),
    ~(+x => y => e => B.live_complete(x, y, e)), ~B.Job, ~B.code, ~(+j => +x => Safe(j, x)), ~(+j => bound(j)),
    ~(+j => +x => ok => safe_step(j, x, ok)), ~(+j => +x => ok => coded(j, x, ok)),
    ~(+j => +x => +y => a => b => e => code_inj(j, x, y, a, b, e)), ~(+j => bits(j)),
    ~(+j => Rep.le_refl(bound(j))), j, B.init(j), safe_init(j))

# ---- Decided, with no third answer ----

# Does a print deliver the request? Total, for every design.
def decide(+q: Rate.Request, +d: B.Design, +n: Nat) -> B.runs(q, d, n) | (B.runs(q, d, n) -> Empty):
  B.decide_from(q, d, n, job_cycle(B.job(d)))

# The same for every job: both timings, every order of the neighbours, every start of the counters.
def decide_job(+j: B.Job, +q: Rate.Request, +n: Nat) -> B.serves(j, q, n) | (B.serves(j, q, n) -> Empty):
  B.serves_from(j, q, n, job_cycle(j))

# ---- Sorters and gates: three blocks in a row are always enough ----

# acceptItem of the block at `to`.
def ask(+p: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item) -> Bool:
  B.accepts(p, parts, cells, to, B.part_at(parts, to), B.cell_at(cells, to), dir, f, item)

# 1 + k steps are enough: a third sorter or gate in a row refuses.
def Depth(k: Nat, f: B.From) -> Data:
  match k:
    case 0n:
      M.Yes(B.third_of(f))
    case 1n:
      M.Yes(B.inst_of(f))
    case 2n+j:
      Unit

def deeper(j: Nat, -me: Maybe<&2, Nat>, -kind: B.Valve, f: B.From, d: Depth(1n+j, f)) -> Depth(j, B.onward(me, kind, f)):
  match j:
    case 0n:
      d
    case 1n:
      {==}
    case 2n+i:
      Unit{}

def refused(third: Bool, -b: Bool, e: M.Yes(third)) -> {(Bool.not(third) && b) == False{} : Bool}:
  match third:
    case True{}:
      {==}
    case False{}:
      Empty.absurd({(True{} && b) == False{} : Bool}, M.clash(e))

# The gate's choice.
def choice(+y: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +near: B.Four, +kind: B.Valve, +set: Maybe<&2, M.Item>,
  +dir: Game.Rot, +g: B.From, +item: M.Item, +sides: B.Sides) -> B.Pick:
  B.plan(kind, B.straight(kind, set, item), dir, ask(y, parts, cells, B.pick4(near, dir), dir, g, item),
    ask(y, parts, cells, B.pick4(near, B.right(dir)), B.right(dir), g, item),
    ask(y, parts, cells, B.pick4(near, B.left(dir)), B.left(dir), g, item), sides)

def now(+y: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +near: B.Four, +kind: B.Valve, +set: Maybe<&2, M.Item>,
  +dir: Game.Rot, +g: B.From, +item: M.Item, +sides: B.Sides) -> Bool:
  B.going(choice(y, parts, cells, near, kind, set, dir, g, item, sides))

# Three equal answers, one equal choice.
def same_plan(-kind: B.Valve, -ahead: Bool, -dir: Game.Rot, -a: Bool, -b: Bool, -c: Bool, -a2: Bool, -b2: Bool, -c2: Bool, -sides: B.Sides,
  ea: {a == a2 : Bool}, eb: {b == b2 : Bool}, ec: {c == c2 : Bool}) ->
    {B.plan(kind, ahead, dir, a, b, c, sides) == B.plan(kind, ahead, dir, a2, b2, c2, sides) : B.Pick}:
  %ea : {B.plan(kind, ahead, dir, a, b, c, sides) == B.plan(kind, ahead, dir, _, b2, c2, sides) : B.Pick}
  %eb : {B.plan(kind, ahead, dir, a, b, c, sides) == B.plan(kind, ahead, dir, a, _, c2, sides) : B.Pick}
  %ec : {B.plan(kind, ahead, dir, a, b, c, sides) == B.plan(kind, ahead, dir, a, b, _, sides) : B.Pick}
  {==}

def accept_more(k: Nat, +x: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Maybe<&2, Nat>, part: Maybe<&2, B.Part>,
  cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +d: Depth(k, f)) ->
    {B.accepts(1n+Nat.add(k, x), parts, cells, me, part, cell, dir, f, item) ==
      B.accepts(1n+k, parts, cells, me, part, cell, dir, f, item) : Bool}:
  match k:
    case 0n:
      match part:
        case Some{B.Gate{+kind, +set, +near}}:
          match cell:
            case Some{B.Flips{+e, +n, +w, +s}}:
              +g = {B.onward(me, kind, f) : B.From}
              Equal.trans(Bool, Bool.not(B.third_of(f)) && now(x, parts, cells, near, kind, set, dir, g, item, B.Sides{e, n, w, s}), False{}, Bool.not(B.third_of(f)) && now(0n, parts, cells, near, kind, set, dir, g, item, B.Sides{e, n, w, s}),
                refused(B.third_of(f), now(x, parts, cells, near, kind, set, dir, g, item, B.Sides{e, n, w, s}), d), Equal.sym(Bool, Bool.not(B.third_of(f)) && now(0n, parts, cells, near, kind, set, dir, g, item, B.Sides{e, n, w, s}), False{}, refused(B.third_of(f), now(0n, parts, cells, near, kind, set, dir, g, item, B.Sides{e, n, w, s}), d)))
            case None{}:
              {==}
            case Some{B.Belt{q0, q1, q2}}:
              {==}
            case Some{B.Smelt{q0, q1, q2, q3, q4}}:
              {==}
            case Some{B.Held{q0, q1, q2, q3, q4, q5, q6}}:
              {==}
            case Some{B.Lanes{q0, q1, q2, q3, q4}}:
              {==}
            case Some{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}}:
              {==}
            case Some{B.Lift{q0, q1, q2}}:
              {==}
            case Some{B.Tray{q0, q1, q2, q3, q4, q5}}:
              {==}
            case Some{B.Still{}}:
              {==}
        case None{}:
          {==}
        case Some{B.Track{q0, q1, q2, q3, q4}}:
          {==}
        case Some{B.Oven{q0, q1, q2, q3}}:
          {==}
        case Some{B.Hub{q0}}:
          {==}
        case Some{B.Cross{q0}}:
          {==}
        case Some{B.Span{q0, q1, q2, q3, q4}}:
          {==}
        case Some{B.Lifter{q0, q1, q2}}:
          {==}
        case Some{B.Stack{q0, q1, q2}}:
          {==}
        case Some{B.Sink{}}:
          {==}
        case Some{B.Fixed{}}:
          {==}
    case 1n++j:
      match part:
        case Some{B.Gate{+kind, +set, +near}}:
          match cell:
            case Some{B.Flips{+e, +n, +w, +s}}:
              +g = {B.onward(me, kind, f) : B.From}
              +d2 = {deeper(j, me, kind, f, d) : Depth(j, g)}
              +sides = {B.Sides{e, n, w, s} : B.Sides}
              Equal.cong(B.Pick, Bool, p => Bool.not(B.third_of(f)) && B.going(p),
                choice(1n+Nat.add(j, x), parts, cells, near, kind, set, dir, g, item, sides),
                choice(1n+j, parts, cells, near, kind, set, dir, g, item, sides),
                same_plan(kind, B.straight(kind, set, item), dir,
                  ask(1n+Nat.add(j, x), parts, cells, B.pick4(near, dir), dir, g, item),
                  ask(1n+Nat.add(j, x), parts, cells, B.pick4(near, B.right(dir)), B.right(dir), g, item),
                  ask(1n+Nat.add(j, x), parts, cells, B.pick4(near, B.left(dir)), B.left(dir), g, item),
                  ask(1n+j, parts, cells, B.pick4(near, dir), dir, g, item),
                  ask(1n+j, parts, cells, B.pick4(near, B.right(dir)), B.right(dir), g, item),
                  ask(1n+j, parts, cells, B.pick4(near, B.left(dir)), B.left(dir), g, item),
                  sides,
                  accept_more(j, x, parts, cells, B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(cells, B.pick4(near, dir)), dir, g, item, d2),
                  accept_more(j, x, parts, cells, B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), g, item, d2),
                  accept_more(j, x, parts, cells, B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), g, item, d2)))
            case None{}:
              {==}
            case Some{B.Belt{q0, q1, q2}}:
              {==}
            case Some{B.Smelt{q0, q1, q2, q3, q4}}:
              {==}
            case Some{B.Held{q0, q1, q2, q3, q4, q5, q6}}:
              {==}
            case Some{B.Lanes{q0, q1, q2, q3, q4}}:
              {==}
            case Some{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}}:
              {==}
            case Some{B.Lift{q0, q1, q2}}:
              {==}
            case Some{B.Tray{q0, q1, q2, q3, q4, q5}}:
              {==}
            case Some{B.Still{}}:
              {==}
        case None{}:
          {==}
        case Some{B.Track{q0, q1, q2, q3, q4}}:
          {==}
        case Some{B.Oven{q0, q1, q2, q3}}:
          {==}
        case Some{B.Hub{q0}}:
          {==}
        case Some{B.Cross{q0}}:
          {==}
        case Some{B.Span{q0, q1, q2, q3, q4}}:
          {==}
        case Some{B.Lifter{q0, q1, q2}}:
          {==}
        case Some{B.Stack{q0, q1, q2}}:
          {==}
        case Some{B.Sink{}}:
          {==}
        case Some{B.Fixed{}}:
          {==}

# Three steps are enough for every question: more change nothing.
def accepts_enough(+x: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item) ->
    {ask(Nat.add(3n, x), parts, cells, to, dir, f, item) == ask(3n, parts, cells, to, dir, f, item) : Bool}:
  accept_more(2n, x, parts, cells, to, B.part_at(parts, to), B.cell_at(cells, to), dir, f, item, Unit{})

# ---- A gate's turn does not change what it takes ----

def view(c: B.Cell) -> B.Cell:
  match c:
    case B.Flips{a, b, d, e}:
      B.Flips{False{}, False{}, False{}, False{}}
    case B.Belt{q0, q1, q2}:
      B.Belt{q0, q1, q2}
    case B.Smelt{q0, q1, q2, q3, q4}:
      B.Smelt{q0, q1, q2, q3, q4}
    case B.Held{q0, q1, q2, q3, q4, q5, q6}:
      B.Held{q0, q1, q2, q3, q4, q5, q6}
    case B.Lanes{q0, q1, q2, q3, q4}:
      B.Lanes{q0, q1, q2, q3, q4}
    case B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}:
      B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}
    case B.Lift{q0, q1, q2}:
      B.Lift{q0, q1, q2}
    case B.Tray{q0, q1, q2, q3, q4, q5}:
      B.Tray{q0, q1, q2, q3, q4, q5}
    case B.Still{}:
      B.Still{}

def view_m(c: Maybe<&2, B.Cell>) -> Maybe<&2, B.Cell>:
  match c:
    case None{}:
      None{}
    case Some{x}:
      Some{view(x)}

def blank(cells: +List<B.Cell>) -> +List<B.Cell>:
  match cells:
    case Nil{}:
      Nil{}
    case Con{c, r}:
      view(c) <> blank(r)

def blank_get(cells: +List<B.Cell>, i: Nat) -> {view_m(List.get(&2, B.Cell, cells, i)) == List.get(&2, B.Cell, blank(cells), i) : Maybe<&2, B.Cell>}:
  match cells i:
    case Nil{} i:
      {==}
    case Con{c, r} 0n:
      {==}
    case Con{c, r} 1n+j:
      blank_get(r, j)

def blank_at(+cells: +List<B.Cell>, i: Maybe<&2, Nat>) -> {view_m(B.cell_at(cells, i)) == B.cell_at(blank(cells), i) : Maybe<&2, B.Cell>}:
  match i:
    case None{}:
      {==}
    case Some{k}:
      blank_get(cells, k)

def view_or(m: Maybe<&2, B.Cell>) -> B.Cell:
  match m:
    case None{}:
      B.Still{}
    case Some{x}:
      view(x)

def some_view(h: B.Cell, old: B.Cell, e: {Some{h} == Some{old} : Maybe<&2, B.Cell>}) -> {view(h) == view(old) : B.Cell}:
  Equal.cong(Maybe<&2, B.Cell>, B.Cell, m => view_or(m), Some{h}, Some{old}, e)

def blank_set(cells: +List<B.Cell>, i: Nat, +c: B.Cell, +old: B.Cell, +e: {look(cells, i) == Some{old} : Maybe<&2, B.Cell>},
  +v: {view(c) == view(old) : B.Cell}) -> {blank(put(cells, i, c)) == blank(cells) : +List<B.Cell>}:
  match cells i:
    case Nil{} i:
      {==}
    case Con{+h, +r} 0n:
      Equal.cong(B.Cell, +List<B.Cell>, y => y <> blank(r), view(c), view(h),
        Equal.trans(B.Cell, view(c), view(old), view(h), v,
          Equal.sym(B.Cell, view(h), view(old), some_view(h, old, e))))
    case Con{+h, +r} 1n++j:
      Equal.cong(+List<B.Cell>, +List<B.Cell>, y => view(h) <> y, blank(put(r, j, c)), blank(r), blank_set(r, j, c, old, e, v))

def split_flips(first: Game.Rot, okf: Bool, second: Game.Rot, oks: Bool, at: Game.Rot, x: Bool, y: Bool) ->
    {B.going(B.split(first, okf, second, oks, at, x)) == B.going(B.split(first, okf, second, oks, at, y)) : Bool}:
  match okf oks:
    case True{} True{}:
      match x y:
        case False{} False{}:
          {==}
        case False{} True{}:
          {==}
        case True{} False{}:
          {==}
        case True{} True{}:
          {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def front_flips(p: B.Pick, r: B.Pick, ok: Bool, dir: Game.Rot, e: {B.going(p) == B.going(r) : Bool}) ->
    {B.going(B.or_front(p, ok, dir)) == B.going(B.or_front(r, ok, dir)) : Bool}:
  match p r ok:
    case B.Stay{} B.Stay{} ok:
      {==}
    case B.Go{a, b} B.Go{c, d} ok:
      {==}
    case B.Stay{} B.Go{c, d} True{}:
      {==}
    case B.Stay{} B.Go{c, d} False{}:
      e
    case B.Go{a, b} B.Stay{} True{}:
      {==}
    case B.Go{a, b} B.Stay{} False{}:
      e

def plan_flips(kind: B.Valve, +ahead: Bool, +dir: Game.Rot, +a: Bool, +b: Bool, +c: Bool, +f: B.Sides, +g: B.Sides) ->
    {B.going(B.plan(kind, ahead, dir, a, b, c, f)) == B.going(B.plan(kind, ahead, dir, a, b, c, g)) : Bool}:
  match kind:
    case B.Over{}:
      match a:
        case True{}:
          {==}
        case False{}:
          split_flips(B.left(dir), c, B.right(dir), b, B.back(dir), B.bit(f, B.back(dir)), B.bit(g, B.back(dir)))
    case B.Under{}:
      front_flips(B.split(B.left(dir), c, B.right(dir), b, B.back(dir), B.bit(f, B.back(dir))),
        B.split(B.left(dir), c, B.right(dir), b, B.back(dir), B.bit(g, B.back(dir))), a, dir,
        split_flips(B.left(dir), c, B.right(dir), b, B.back(dir), B.bit(f, B.back(dir)), B.bit(g, B.back(dir))))
    case B.Sort{}:
      match ahead:
        case True{}:
          {==}
        case False{}:
          split_flips(B.right(dir), b, B.left(dir), c, dir, B.bit(f, dir), B.bit(g, dir))
    case B.Invert{}:
      match ahead:
        case True{}:
          {==}
        case False{}:
          split_flips(B.right(dir), b, B.left(dir), c, dir, B.bit(f, dir), B.bit(g, dir))

def ask_blank(+p: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item,
  ih: {ask(p, parts, cells, to, dir, f, item) ==
    B.accepts(p, parts, blank(cells), to, B.part_at(parts, to), view_m(B.cell_at(cells, to)), dir, f, item) : Bool}) ->
    {ask(p, parts, cells, to, dir, f, item) == ask(p, parts, blank(cells), to, dir, f, item) : Bool}:
  %blank_at(cells, to) : {ask(p, parts, cells, to, dir, f, item) ==
    B.accepts(p, parts, blank(cells), to, B.part_at(parts, to), _, dir, f, item) : Bool}
  ih

def accept_blank(fuel: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +me: Maybe<&2, Nat>, part: Maybe<&2, B.Part>,
  cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item) ->
    {B.accepts(fuel, parts, cells, me, part, cell, dir, f, item) ==
      B.accepts(fuel, parts, blank(cells), me, part, view_m(cell), dir, f, item) : Bool}:
  match fuel:
    case 0n:
      {==}
    case 1n++p:
      match part:
        case Some{B.Gate{+kind, +set, +near}}:
          match cell:
            case Some{B.Flips{+e, +n, +w, +s}}:
              +g = {B.onward(me, kind, f) : B.From}
              +sides = {B.Sides{e, n, w, s} : B.Sides}
              +none = {B.Sides{False{}, False{}, False{}, False{}} : B.Sides}
              +ahead = {B.straight(kind, set, item) : Bool}
              +bs = {blank(cells) : +List<B.Cell>}
              Equal.cong(Bool, Bool, y => Bool.not(B.third_of(f)) && y,
                B.going(choice(p, parts, cells, near, kind, set, dir, g, item, sides)),
                B.going(choice(p, parts, bs, near, kind, set, dir, g, item, none)),
                Equal.trans(Bool, B.going(choice(p, parts, cells, near, kind, set, dir, g, item, sides)),
                  B.going(choice(p, parts, bs, near, kind, set, dir, g, item, sides)),
                  B.going(choice(p, parts, bs, near, kind, set, dir, g, item, none)),
                  Equal.cong(B.Pick, Bool, y => B.going(y), choice(p, parts, cells, near, kind, set, dir, g, item, sides),
                    choice(p, parts, bs, near, kind, set, dir, g, item, sides),
                    same_plan(kind, ahead, dir,
                      ask(p, parts, cells, B.pick4(near, dir), dir, g, item),
                      ask(p, parts, cells, B.pick4(near, B.right(dir)), B.right(dir), g, item),
                      ask(p, parts, cells, B.pick4(near, B.left(dir)), B.left(dir), g, item),
                      ask(p, parts, bs, B.pick4(near, dir), dir, g, item),
                      ask(p, parts, bs, B.pick4(near, B.right(dir)), B.right(dir), g, item),
                      ask(p, parts, bs, B.pick4(near, B.left(dir)), B.left(dir), g, item),
                      sides,
                      ask_blank(p, parts, cells, B.pick4(near, dir), dir, g, item,
                        accept_blank(p, parts, cells, B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(cells, B.pick4(near, dir)), dir, g, item)),
                      ask_blank(p, parts, cells, B.pick4(near, B.right(dir)), B.right(dir), g, item,
                        accept_blank(p, parts, cells, B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(cells, B.pick4(near, B.right(dir))), B.right(dir), g, item)),
                      ask_blank(p, parts, cells, B.pick4(near, B.left(dir)), B.left(dir), g, item,
                        accept_blank(p, parts, cells, B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(cells, B.pick4(near, B.left(dir))), B.left(dir), g, item)))),
                  plan_flips(kind, ahead, dir,
                    ask(p, parts, bs, B.pick4(near, dir), dir, g, item),
                    ask(p, parts, bs, B.pick4(near, B.right(dir)), B.right(dir), g, item),
                    ask(p, parts, bs, B.pick4(near, B.left(dir)), B.left(dir), g, item), sides, none)))
            case None{}:
              {==}
            case Some{B.Belt{q0, q1, q2}}:
              {==}
            case Some{B.Smelt{q0, q1, q2, q3, q4}}:
              {==}
            case Some{B.Held{q0, q1, q2, q3, q4, q5, q6}}:
              {==}
            case Some{B.Lanes{q0, q1, q2, q3, q4}}:
              {==}
            case Some{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}}:
              {==}
            case Some{B.Lift{q0, q1, q2}}:
              {==}
            case Some{B.Tray{q0, q1, q2, q3, q4, q5}}:
              {==}
            case Some{B.Still{}}:
              {==}
        case None{}:
          {==}
        case Some{B.Track{q0, q1, q2, q3, q4}}:
          match cell:
            case None{}:
              {==}
            case Some{B.Belt{q0, q1, q2}}:
              {==}
            case Some{B.Smelt{q0, q1, q2, q3, q4}}:
              {==}
            case Some{B.Held{q0, q1, q2, q3, q4, q5, q6}}:
              {==}
            case Some{B.Lanes{q0, q1, q2, q3, q4}}:
              {==}
            case Some{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}}:
              {==}
            case Some{B.Flips{q0, q1, q2, q3}}:
              {==}
            case Some{B.Lift{q0, q1, q2}}:
              {==}
            case Some{B.Tray{q0, q1, q2, q3, q4, q5}}:
              {==}
            case Some{B.Still{}}:
              {==}
        case Some{B.Oven{q0, q1, q2, q3}}:
          match cell:
            case None{}:
              {==}
            case Some{B.Belt{q0, q1, q2}}:
              {==}
            case Some{B.Smelt{q0, q1, q2, q3, q4}}:
              {==}
            case Some{B.Held{q0, q1, q2, q3, q4, q5, q6}}:
              {==}
            case Some{B.Lanes{q0, q1, q2, q3, q4}}:
              {==}
            case Some{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}}:
              {==}
            case Some{B.Flips{q0, q1, q2, q3}}:
              {==}
            case Some{B.Lift{q0, q1, q2}}:
              {==}
            case Some{B.Tray{q0, q1, q2, q3, q4, q5}}:
              {==}
            case Some{B.Still{}}:
              {==}
        case Some{B.Hub{q0}}:
          match cell:
            case None{}:
              {==}
            case Some{B.Belt{q0, q1, q2}}:
              {==}
            case Some{B.Smelt{q0, q1, q2, q3, q4}}:
              {==}
            case Some{B.Held{q0, q1, q2, q3, q4, q5, q6}}:
              {==}
            case Some{B.Lanes{q0, q1, q2, q3, q4}}:
              {==}
            case Some{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}}:
              {==}
            case Some{B.Flips{q0, q1, q2, q3}}:
              {==}
            case Some{B.Lift{q0, q1, q2}}:
              {==}
            case Some{B.Tray{q0, q1, q2, q3, q4, q5}}:
              {==}
            case Some{B.Still{}}:
              {==}
        case Some{B.Cross{q0}}:
          match cell:
            case None{}:
              {==}
            case Some{B.Belt{q0, q1, q2}}:
              {==}
            case Some{B.Smelt{q0, q1, q2, q3, q4}}:
              {==}
            case Some{B.Held{q0, q1, q2, q3, q4, q5, q6}}:
              {==}
            case Some{B.Lanes{q0, q1, q2, q3, q4}}:
              {==}
            case Some{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}}:
              {==}
            case Some{B.Flips{q0, q1, q2, q3}}:
              {==}
            case Some{B.Lift{q0, q1, q2}}:
              {==}
            case Some{B.Tray{q0, q1, q2, q3, q4, q5}}:
              {==}
            case Some{B.Still{}}:
              {==}
        case Some{B.Span{q0, q1, q2, q3, q4}}:
          match cell:
            case None{}:
              {==}
            case Some{B.Belt{q0, q1, q2}}:
              {==}
            case Some{B.Smelt{q0, q1, q2, q3, q4}}:
              {==}
            case Some{B.Held{q0, q1, q2, q3, q4, q5, q6}}:
              {==}
            case Some{B.Lanes{q0, q1, q2, q3, q4}}:
              {==}
            case Some{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}}:
              {==}
            case Some{B.Flips{q0, q1, q2, q3}}:
              {==}
            case Some{B.Lift{q0, q1, q2}}:
              {==}
            case Some{B.Tray{q0, q1, q2, q3, q4, q5}}:
              {==}
            case Some{B.Still{}}:
              {==}
        case Some{B.Lifter{q0, q1, q2}}:
          {==}
        case Some{B.Stack{q0, q1, q2}}:
          match cell:
            case None{}:
              {==}
            case Some{B.Belt{q0, q1, q2}}:
              {==}
            case Some{B.Smelt{q0, q1, q2, q3, q4}}:
              {==}
            case Some{B.Held{q0, q1, q2, q3, q4, q5, q6}}:
              {==}
            case Some{B.Lanes{q0, q1, q2, q3, q4}}:
              {==}
            case Some{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}}:
              {==}
            case Some{B.Flips{q0, q1, q2, q3}}:
              {==}
            case Some{B.Lift{q0, q1, q2}}:
              {==}
            case Some{B.Tray{q0, q1, q2, q3, q4, q5}}:
              {==}
            case Some{B.Still{}}:
              {==}
        case Some{B.Sink{}}:
          {==}
        case Some{B.Fixed{}}:
          {==}

# ---- What is accepted is handed over without losing it ----

def lost_of(w: B.Work) -> Bool:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      lost

def guard_taken(ok: Bool, a: B.Cell, b: B.Cell) -> {B.taken(B.guard(ok, a)) == B.taken(B.guard(ok, b)) : Bool}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def cross_tock(+near: B.Four, +seen: Bool, +e: +List<B.Parcel>, +n: +List<B.Parcel>, +w: +List<B.Parcel>, +s: +List<B.Parcel>, dir: Game.Rot, +item: M.Item, +tock: Bool) ->
    {B.taken(B.cross_take(near, seen, e, n, w, s, dir, item, tock)) == B.taken(B.cross_take(near, seen, e, n, w, s, dir, item, False{})) : Bool}:
  match dir:
    case Game.East{}:
      guard_taken(B.lane_ok(e, B.pick4(near, Game.East{})), B.Lanes{seen, B.add(e, item, B.fresh_age(seen, tock)), n, w, s}, B.Lanes{seen, B.add(e, item, B.fresh_age(seen, False{})), n, w, s})
    case Game.North{}:
      guard_taken(B.lane_ok(n, B.pick4(near, Game.North{})), B.Lanes{seen, e, B.add(n, item, B.fresh_age(seen, tock)), w, s}, B.Lanes{seen, e, B.add(n, item, B.fresh_age(seen, False{})), w, s})
    case Game.West{}:
      guard_taken(B.lane_ok(w, B.pick4(near, Game.West{})), B.Lanes{seen, e, n, B.add(w, item, B.fresh_age(seen, tock)), s}, B.Lanes{seen, e, n, B.add(w, item, B.fresh_age(seen, False{})), s})
    case Game.South{}:
      guard_taken(B.lane_ok(s, B.pick4(near, Game.South{})), B.Lanes{seen, e, n, w, B.add(s, item, B.fresh_age(seen, tock))}, B.Lanes{seen, e, n, w, B.add(s, item, B.fresh_age(seen, False{}))})

def taken_tock(part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, item: M.Item, tock: Bool) ->
    {B.taken(B.take(part, cell, dir, f, item, tock)) == B.taken(B.take(part, cell, dir, f, item, False{})) : Bool}:
  match part:
    case None{}:
      {==}
    case Some{B.Track{q0, q1, q2, q3, q4}}:
      match cell:
        case None{}:
          {==}
        case Some{B.Belt{q0, q1, q2}}:
          {==}
        case Some{B.Smelt{q0, q1, q2, q3, q4}}:
          {==}
        case Some{B.Held{q0, q1, q2, q3, q4, q5, q6}}:
          {==}
        case Some{B.Lanes{q0, q1, q2, q3, q4}}:
          {==}
        case Some{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}}:
          {==}
        case Some{B.Flips{q0, q1, q2, q3}}:
          {==}
        case Some{B.Lift{q0, q1, q2}}:
          {==}
        case Some{B.Tray{q0, q1, q2, q3, q4, q5}}:
          {==}
        case Some{B.Still{}}:
          {==}
    case Some{B.Oven{q0, q1, q2, q3}}:
      match cell:
        case None{}:
          {==}
        case Some{B.Belt{q0, q1, q2}}:
          {==}
        case Some{B.Smelt{q0, q1, q2, q3, q4}}:
          {==}
        case Some{B.Held{q0, q1, q2, q3, q4, q5, q6}}:
          {==}
        case Some{B.Lanes{q0, q1, q2, q3, q4}}:
          {==}
        case Some{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}}:
          {==}
        case Some{B.Flips{q0, q1, q2, q3}}:
          {==}
        case Some{B.Lift{q0, q1, q2}}:
          {==}
        case Some{B.Tray{q0, q1, q2, q3, q4, q5}}:
          {==}
        case Some{B.Still{}}:
          {==}
    case Some{B.Hub{q0}}:
      match cell:
        case None{}:
          {==}
        case Some{B.Belt{q0, q1, q2}}:
          {==}
        case Some{B.Smelt{q0, q1, q2, q3, q4}}:
          {==}
        case Some{B.Held{q0, q1, q2, q3, q4, q5, q6}}:
          {==}
        case Some{B.Lanes{q0, q1, q2, q3, q4}}:
          {==}
        case Some{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}}:
          {==}
        case Some{B.Flips{q0, q1, q2, q3}}:
          {==}
        case Some{B.Lift{q0, q1, q2}}:
          {==}
        case Some{B.Tray{q0, q1, q2, q3, q4, q5}}:
          {==}
        case Some{B.Still{}}:
          {==}
    case Some{B.Cross{+q0}}:
      match cell:
        case None{}:
          {==}
        case Some{B.Belt{q0, q1, q2}}:
          {==}
        case Some{B.Smelt{q0, q1, q2, q3, q4}}:
          {==}
        case Some{B.Held{q0, q1, q2, q3, q4, q5, q6}}:
          {==}
        case Some{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}}:
          {==}
        case Some{B.Flips{q0, q1, q2, q3}}:
          {==}
        case Some{B.Lift{q0, q1, q2}}:
          {==}
        case Some{B.Tray{q0, q1, q2, q3, q4, q5}}:
          {==}
        case Some{B.Still{}}:
          {==}
        case Some{B.Lanes{+seen, +e, +n, +w, +s}}:
          cross_tock(q0, seen, e, n, w, s, dir, item, tock)
    case Some{B.Span{q0, q1, q2, q3, q4}}:
      match cell:
        case None{}:
          {==}
        case Some{B.Belt{q0, q1, q2}}:
          {==}
        case Some{B.Smelt{q0, q1, q2, q3, q4}}:
          {==}
        case Some{B.Held{q0, q1, q2, q3, q4, q5, q6}}:
          {==}
        case Some{B.Lanes{q0, q1, q2, q3, q4}}:
          {==}
        case Some{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}}:
          {==}
        case Some{B.Flips{q0, q1, q2, q3}}:
          {==}
        case Some{B.Lift{q0, q1, q2}}:
          {==}
        case Some{B.Tray{q0, q1, q2, q3, q4, q5}}:
          {==}
        case Some{B.Still{}}:
          {==}
    case Some{B.Gate{q0, q1, q2}}:
      {==}
    case Some{B.Lifter{q0, q1, q2}}:
      {==}
    case Some{B.Stack{q0, q1, q2}}:
      match cell:
        case None{}:
          {==}
        case Some{B.Belt{q0, q1, q2}}:
          {==}
        case Some{B.Smelt{q0, q1, q2, q3, q4}}:
          {==}
        case Some{B.Held{q0, q1, q2, q3, q4, q5, q6}}:
          {==}
        case Some{B.Lanes{q0, q1, q2, q3, q4}}:
          {==}
        case Some{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}}:
          {==}
        case Some{B.Flips{q0, q1, q2, q3}}:
          {==}
        case Some{B.Lift{q0, q1, q2}}:
          {==}
        case Some{B.Tray{q0, q1, q2, q3, q4, q5}}:
          {==}
        case Some{B.Still{}}:
          {==}
    case Some{B.Sink{}}:
      {==}
    case Some{B.Fixed{}}:
      {==}

def put_lost(-i: Nat, -c: B.Cell, -woke: Bool, w: B.Work) -> {lost_of(B.put(i, c, woke, w)) == lost_of(w) : Bool}:
  match w:
    case B.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def stored_lost(got: Maybe<&2, B.Cell>, -woke: Bool, -i: Nat, w: B.Work, yes: M.Yes(B.taken(got))) ->
    {lost_of(B.stored(got, woke, Some{i}, w)) == lost_of(w) : Bool}:
  match got:
    case None{}:
      Empty.absurd({lost_of(B.stored(None{}, woke, Some{i}, w)) == lost_of(w) : Bool}, M.clash(yes))
    case Some{c}:
      put_lost(i, c, woke, w)

def ship_lost(item: M.Item, w: B.Work) -> {lost_of(B.ship(item, w)) == lost_of(w) : Bool}:
  match item w:
    case M.Silicon{} B.Work{cells, done, todo, sold, wrong, lost}:
      {==}
    case M.Coal{} B.Work{cells, done, todo, sold, wrong, lost}:
      {==}
    case M.Sand{} B.Work{cells, done, todo, sold, wrong, lost}:
      {==}

def flip_lost(-i: Nat, p: B.Pick, -f: B.Sides, w: B.Work) -> {lost_of(B.flip(Some{i}, p, f, w)) == lost_of(w) : Bool}:
  match p:
    case B.Stay{}:
      {==}
    case B.Go{turn, None{}}:
      {==}
    case B.Go{turn, Some{d}}:
      put_lost(i, B.toggle(f, d), False{}, w)

def toggle_view(f: B.Sides, d: Game.Rot) -> {view(B.toggle(f, d)) == B.Flips{False{}, False{}, False{}, False{}} : B.Cell}:
  match f:
    case B.Sides{e, n, w, s}:
      match d:
        case Game.East{}:
          {==}
        case Game.North{}:
          {==}
        case Game.West{}:
          {==}
        case Game.South{}:
          {==}

def flip_blank(+i: Nat, p: B.Pick, +e: Bool, +n: Bool, +w2: Bool, +s: Bool, w: B.Work,
  at: {look(B.cells_of(w), i) == Some{B.Flips{e, n, w2, s}} : Maybe<&2, B.Cell>}) ->
    {blank(B.cells_of(B.flip(Some{i}, p, B.Sides{e, n, w2, s}, w))) == blank(B.cells_of(w)) : +List<B.Cell>}:
  match p:
    case B.Stay{}:
      {==}
    case B.Go{turn, None{}}:
      {==}
    case B.Go{turn, Some{+d}}:
      match w:
        case B.Work{cells, done, todo, sold, wrong, lost}:
          blank_set(cells, i, B.toggle(B.Sides{e, n, w2, s}, d), B.Flips{e, n, w2, s}, at, toggle_view(B.Sides{e, n, w2, s}, d))

# The side a gate chooses takes the item.
def Chosen(+p: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +near: B.Four, +g: B.From, +item: M.Item, pick: B.Pick) -> Data:
  match pick:
    case B.Stay{}:
      Empty
    case B.Go{+turn, flip}:
      M.Yes(ask(p, parts, cells, B.pick4(near, turn), turn, g, item))

def split_chosen(-p: Nat, -parts: +List<B.Part>, -cells: +List<B.Cell>, -near: B.Four, -g: B.From, -item: M.Item, +first: Game.Rot, okf: Bool,
  +second: Game.Rot, oks: Bool, -at: Game.Rot, flipped: Bool, ef: {ask(p, parts, cells, B.pick4(near, first), first, g, item) == okf : Bool},
  es: {ask(p, parts, cells, B.pick4(near, second), second, g, item) == oks : Bool}) ->
    M.Yes(B.going(B.split(first, okf, second, oks, at, flipped))) ->
      Chosen(p, parts, cells, near, g, item, B.split(first, okf, second, oks, at, flipped)):
  match okf oks flipped:
    case True{} True{} False{}:
      yes => ef
    case True{} True{} True{}:
      yes => es
    case True{} False{} x:
      yes => ef
    case False{} True{} x:
      yes => es
    case False{} False{} x:
      yes => M.clash(yes)

def front_chosen(-p: Nat, -parts: +List<B.Part>, -cells: +List<B.Cell>, -near: B.Four, -g: B.From, -item: M.Item, pick: B.Pick, ok: Bool,
  +dir: Game.Rot, e: {ask(p, parts, cells, B.pick4(near, dir), dir, g, item) == ok : Bool},
  h: M.Yes(B.going(pick)) -> Chosen(p, parts, cells, near, g, item, pick), yes: M.Yes(B.going(B.or_front(pick, ok, dir)))) ->
    Chosen(p, parts, cells, near, g, item, B.or_front(pick, ok, dir)):
  match pick:
    case B.Stay{}:
      match ok:
        case True{}:
          e
        case False{}:
          M.clash(yes)
    case B.Go{turn, flip}:
      h({==})

def plan_chosen(-p: Nat, -parts: +List<B.Part>, -cells: +List<B.Cell>, -near: B.Four, -g: B.From, -item: M.Item, kind: B.Valve, ahead: Bool,
  +dir: Game.Rot, a: Bool, b: Bool, c: Bool, +sides: B.Sides,
  ea: {ask(p, parts, cells, B.pick4(near, dir), dir, g, item) == a : Bool},
  eb: {ask(p, parts, cells, B.pick4(near, B.right(dir)), B.right(dir), g, item) == b : Bool},
  ec: {ask(p, parts, cells, B.pick4(near, B.left(dir)), B.left(dir), g, item) == c : Bool},
  yes: M.Yes(B.going(B.plan(kind, ahead, dir, a, b, c, sides)))) ->
    Chosen(p, parts, cells, near, g, item, B.plan(kind, ahead, dir, a, b, c, sides)):
  match kind:
    case B.Over{}:
      match a:
        case True{}:
          ea
        case False{}:
          split_chosen(p, parts, cells, near, g, item, B.left(dir), c, B.right(dir), b, B.back(dir), B.bit(sides, B.back(dir)), ec, eb, yes)
    case B.Under{}:
      +c2 = c
      +b2 = b
      front_chosen(p, parts, cells, near, g, item, B.split(B.left(dir), c2, B.right(dir), b2, B.back(dir), B.bit(sides, B.back(dir))), a, dir, ea,
        split_chosen(p, parts, cells, near, g, item, B.left(dir), c2, B.right(dir), b2, B.back(dir), B.bit(sides, B.back(dir)), ec, eb), yes)
    case B.Sort{}:
      match ahead:
        case True{}:
          front_chosen(p, parts, cells, near, g, item, B.Stay{}, a, dir, ea, no => M.clash(no), yes)
        case False{}:
          split_chosen(p, parts, cells, near, g, item, B.right(dir), b, B.left(dir), c, dir, B.bit(sides, dir), eb, ec, yes)
    case B.Invert{}:
      match ahead:
        case True{}:
          front_chosen(p, parts, cells, near, g, item, B.Stay{}, a, dir, ea, no => M.clash(no), yes)
        case False{}:
          split_chosen(p, parts, cells, near, g, item, B.right(dir), b, B.left(dir), c, dir, B.bit(sides, dir), eb, ec, yes)

def chosen_ask(-p: Nat, -parts: +List<B.Part>, -cells: +List<B.Cell>, -near: B.Four, -g: B.From, -item: M.Item, pick: B.Pick, -dir: Game.Rot,
  h: Chosen(p, parts, cells, near, g, item, pick)) ->
    M.Yes(ask(p, parts, cells, B.target(near, pick), B.heading(pick, dir), g, item)):
  match pick:
    case B.Stay{}:
      Empty.absurd(M.Yes(ask(p, parts, cells, None{}, dir, g, item)), h)
    case B.Go{turn, flip}:
      h

# The gates' own turns aside, the answers stay the same.
def ask_same(+p: Nat, +parts: +List<B.Part>, +a: +List<B.Cell>, +b: +List<B.Cell>, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item,
  e: {blank(b) == blank(a) : +List<B.Cell>}, yes: M.Yes(ask(p, parts, a, to, dir, f, item))) -> M.Yes(ask(p, parts, b, to, dir, f, item)):
  Equal.trans(Bool, ask(p, parts, b, to, dir, f, item), ask(p, parts, blank(b), to, dir, f, item), True{},
    ask_blank(p, parts, b, to, dir, f, item, accept_blank(p, parts, b, to, B.part_at(parts, to), B.cell_at(b, to), dir, f, item)),
    (%Equal.sym(+List<B.Cell>, blank(b), blank(a), e) : {ask(p, parts, _, to, dir, f, item) == True{} : Bool};
      Equal.trans(Bool, ask(p, parts, blank(a), to, dir, f, item), ask(p, parts, a, to, dir, f, item), True{},
        Equal.sym(Bool, ask(p, parts, a, to, dir, f, item), ask(p, parts, blank(a), to, dir, f, item),
          ask_blank(p, parts, a, to, dir, f, item, accept_blank(p, parts, a, to, B.part_at(parts, to), B.cell_at(a, to), dir, f, item))), yes)))

# A gate's turn, then the block it chose.
def go_on(+p: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, +near: B.Four, +dir: Game.Rot, +g: B.From, +item: M.Item,
  +sides: B.Sides, +w: B.Work, +pick: B.Pick) -> B.Work:
  B.hand(p, parts, t, B.target(near, pick), B.part_at(parts, B.target(near, pick)),
    B.cell_at(B.cells_of(B.flip(me, pick, sides, w)), B.target(near, pick)), B.heading(pick, dir), g, item, B.flip(me, pick, sides, w))

# More steps change nothing, and nothing is lost.
def Safely(+k: Nat, +x: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, +part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>,
  +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) -> Data:
  M.Both({B.hand(1n+Nat.add(k, x), parts, t, me, part, cell, dir, f, item, w) == B.hand(1n+k, parts, t, me, part, cell, dir, f, item, w) : B.Work},
    {lost_of(B.hand(1n+k, parts, t, me, part, cell, dir, f, item, w)) == lost_of(w) : Bool})

def take_lost(+part: Maybe<&2, B.Part>, +cell: Maybe<&2, B.Cell>, +dir: Game.Rot, +f: B.From, +item: M.Item, +tock: Bool, -woke: Bool, -i: Nat,
  w: B.Work, yes: M.Yes(B.taken(B.take(part, cell, dir, f, item, False{})))) ->
    {lost_of(B.stored(B.take(part, cell, dir, f, item, tock), woke, Some{i}, w)) == lost_of(w) : Bool}:
  stored_lost(B.take(part, cell, dir, f, item, tock), woke, i, w,
    Equal.trans(Bool, B.taken(B.take(part, cell, dir, f, item, tock)), B.taken(B.take(part, cell, dir, f, item, False{})), True{},
      taken_tock(part, cell, dir, f, item, tock), yes))

def gate_done(+j: Nat, +x: Nat, +parts: +List<B.Part>, +t: B.Tick, +i: Nat, +kind: B.Valve, +set: Maybe<&2, M.Item>, +near: B.Four, +dir: Game.Rot, +f: B.From,
  +item: M.Item, +w: B.Work, +e: Bool, +n: Bool, +w2: Bool, +s: Bool,
  same: {choice(1n+Nat.add(j, x), parts, B.cells_of(w), near, kind, set, dir, B.onward(Some{i}, kind, f), item, B.Sides{e, n, w2, s}) ==
    choice(1n+j, parts, B.cells_of(w), near, kind, set, dir, B.onward(Some{i}, kind, f), item, B.Sides{e, n, w2, s}) : B.Pick},
  ih: M.Both({go_on(1n+Nat.add(j, x), parts, t, Some{i}, near, dir, B.onward(Some{i}, kind, f), item, B.Sides{e, n, w2, s}, w,
        choice(1n+j, parts, B.cells_of(w), near, kind, set, dir, B.onward(Some{i}, kind, f), item, B.Sides{e, n, w2, s})) ==
      go_on(1n+j, parts, t, Some{i}, near, dir, B.onward(Some{i}, kind, f), item, B.Sides{e, n, w2, s}, w,
        choice(1n+j, parts, B.cells_of(w), near, kind, set, dir, B.onward(Some{i}, kind, f), item, B.Sides{e, n, w2, s})) : B.Work},
    {lost_of(go_on(1n+j, parts, t, Some{i}, near, dir, B.onward(Some{i}, kind, f), item, B.Sides{e, n, w2, s}, w,
        choice(1n+j, parts, B.cells_of(w), near, kind, set, dir, B.onward(Some{i}, kind, f), item, B.Sides{e, n, w2, s}))) ==
      lost_of(B.flip(Some{i}, choice(1n+j, parts, B.cells_of(w), near, kind, set, dir, B.onward(Some{i}, kind, f), item, B.Sides{e, n, w2, s}),
        B.Sides{e, n, w2, s}, w)) : Bool})) ->
    Safely(1n+j, x, parts, t, Some{i}, Some{B.Gate{kind, set, near}}, Some{B.Flips{e, n, w2, s}}, dir, f, item, w):
  (a, b) = ih
  +g = {B.onward(Some{i}, kind, f) : B.From}
  +sides = {B.Sides{e, n, w2, s} : B.Sides}
  +pick = {choice(1n+j, parts, B.cells_of(w), near, kind, set, dir, g, item, sides) : B.Pick}
  +more = {choice(1n+Nat.add(j, x), parts, B.cells_of(w), near, kind, set, dir, g, item, sides) : B.Pick}
  ((%Equal.sym(B.Pick, more, pick, same) : {go_on(1n+Nat.add(j, x), parts, t, Some{i}, near, dir, g, item, sides, w, _) ==
        go_on(1n+j, parts, t, Some{i}, near, dir, g, item, sides, w, pick) : B.Work}; a),
    Equal.trans(Bool, lost_of(go_on(1n+j, parts, t, Some{i}, near, dir, g, item, sides, w, pick)), lost_of(B.flip(Some{i}, pick, sides, w)),
      lost_of(w), b, flip_lost(i, pick, sides, w)))

def hand_more(k: Nat, +x: Nat, +parts: +List<B.Part>, +t: B.Tick, +me: Maybe<&2, Nat>, part: Maybe<&2, B.Part>, cell: Maybe<&2, B.Cell>,
  +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work, +d: Depth(k, f), ep: {B.part_at(parts, me) == part : Maybe<&2, B.Part>},
  ec: {B.cell_at(B.cells_of(w), me) == cell : Maybe<&2, B.Cell>},
  yes: M.Yes(B.accepts(1n+k, parts, B.cells_of(w), me, part, cell, dir, f, item))) ->
    Safely(k, x, parts, t, me, part, cell, dir, f, item, w):
  match k:
    case 0n:
      match me:
        case None{}:
          match part:
            case None{}:
              Empty.absurd(Safely(0n, x, parts, t, None{}, None{}, cell, dir, f, item, w), M.clash(yes))
            case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
              Empty.absurd(Safely(0n, x, parts, t, None{}, Some{B.Track{q0, q1, q2, q3, q4}}, cell, dir, f, item, w), not_none(B.Part, B.Track{q0, q1, q2, q3, q4}, ep))
            case Some{B.Oven{+q0, +q1, +q2, +q3}}:
              Empty.absurd(Safely(0n, x, parts, t, None{}, Some{B.Oven{q0, q1, q2, q3}}, cell, dir, f, item, w), not_none(B.Part, B.Oven{q0, q1, q2, q3}, ep))
            case Some{B.Hub{+q0}}:
              Empty.absurd(Safely(0n, x, parts, t, None{}, Some{B.Hub{q0}}, cell, dir, f, item, w), not_none(B.Part, B.Hub{q0}, ep))
            case Some{B.Cross{+q0}}:
              Empty.absurd(Safely(0n, x, parts, t, None{}, Some{B.Cross{q0}}, cell, dir, f, item, w), not_none(B.Part, B.Cross{q0}, ep))
            case Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
              Empty.absurd(Safely(0n, x, parts, t, None{}, Some{B.Span{q0, q1, q2, q3, q4}}, cell, dir, f, item, w), not_none(B.Part, B.Span{q0, q1, q2, q3, q4}, ep))
            case Some{B.Gate{+q0, +q1, +q2}}:
              Empty.absurd(Safely(0n, x, parts, t, None{}, Some{B.Gate{q0, q1, q2}}, cell, dir, f, item, w), not_none(B.Part, B.Gate{q0, q1, q2}, ep))
            case Some{B.Lifter{+q0, +q1, +q2}}:
              Empty.absurd(Safely(0n, x, parts, t, None{}, Some{B.Lifter{q0, q1, q2}}, cell, dir, f, item, w), not_none(B.Part, B.Lifter{q0, q1, q2}, ep))
            case Some{B.Stack{+q0, +q1, +q2}}:
              Empty.absurd(Safely(0n, x, parts, t, None{}, Some{B.Stack{q0, q1, q2}}, cell, dir, f, item, w), not_none(B.Part, B.Stack{q0, q1, q2}, ep))
            case Some{B.Sink{}}:
              Empty.absurd(Safely(0n, x, parts, t, None{}, Some{B.Sink{}}, cell, dir, f, item, w), not_none(B.Part, B.Sink{}, ep))
            case Some{B.Fixed{}}:
              Empty.absurd(Safely(0n, x, parts, t, None{}, Some{B.Fixed{}}, cell, dir, f, item, w), not_none(B.Part, B.Fixed{}, ep))
        case Some{+i}:
          match part:
            case None{}:
              Empty.absurd(Safely(0n, x, parts, t, Some{i}, None{}, cell, dir, f, item, w), M.clash(yes))
            case Some{B.Sink{}}:
              ({==}, ship_lost(item, w))
            case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
              +cl = cell
              ({==}, take_lost(Some{B.Track{q0, q1, q2, q3, q4}}, cl, dir, f, item, B.tock_of(t), B.asleep(cl), i, w, yes))
            case Some{B.Oven{+q0, +q1, +q2, +q3}}:
              +cl = cell
              ({==}, take_lost(Some{B.Oven{q0, q1, q2, q3}}, cl, dir, f, item, B.tock_of(t), B.asleep(cl), i, w, yes))
            case Some{B.Hub{+q0}}:
              +cl = cell
              ({==}, take_lost(Some{B.Hub{q0}}, cl, dir, f, item, B.tock_of(t), B.asleep(cl), i, w, yes))
            case Some{B.Cross{+q0}}:
              +cl = cell
              ({==}, take_lost(Some{B.Cross{q0}}, cl, dir, f, item, B.tock_of(t), B.asleep(cl), i, w, yes))
            case Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
              +cl = cell
              ({==}, take_lost(Some{B.Span{q0, q1, q2, q3, q4}}, cl, dir, f, item, B.tock_of(t), B.asleep(cl), i, w, yes))
            case Some{B.Lifter{+q0, +q1, +q2}}:
              +cl = cell
              ({==}, take_lost(Some{B.Lifter{q0, q1, q2}}, cl, dir, f, item, B.tock_of(t), B.asleep(cl), i, w, yes))
            case Some{B.Stack{+q0, +q1, +q2}}:
              +cl = cell
              ({==}, take_lost(Some{B.Stack{q0, q1, q2}}, cl, dir, f, item, B.tock_of(t), B.asleep(cl), i, w, yes))
            case Some{B.Fixed{}}:
              +cl = cell
              ({==}, take_lost(Some{B.Fixed{}}, cl, dir, f, item, B.tock_of(t), B.asleep(cl), i, w, yes))
            case Some{B.Gate{+kind, +set, +near}}:
              match cell:
                case Some{B.Flips{+e, +n, +w2, +s}}:
                  Empty.absurd(Safely(0n, x, parts, t, Some{i}, Some{B.Gate{kind, set, near}}, Some{B.Flips{e, n, w2, s}}, dir, f, item, w),
                    M.clash(Equal.trans(Bool, False{}, Bool.not(B.third_of(f)) && now(0n, parts, B.cells_of(w), near, kind, set, dir, B.onward(Some{i}, kind, f), item, B.Sides{e, n, w2, s}),
                      True{}, Equal.sym(Bool, Bool.not(B.third_of(f)) && now(0n, parts, B.cells_of(w), near, kind, set, dir, B.onward(Some{i}, kind, f), item, B.Sides{e, n, w2, s}), False{},
                        refused(B.third_of(f), now(0n, parts, B.cells_of(w), near, kind, set, dir, B.onward(Some{i}, kind, f), item, B.Sides{e, n, w2, s}), d)), yes)))
                case None{}:
                  Empty.absurd(Safely(0n, x, parts, t, Some{i}, Some{B.Gate{kind, set, near}}, None{}, dir, f, item, w), M.clash(yes))
                case Some{B.Belt{+q0, +q1, +q2}}:
                  Empty.absurd(Safely(0n, x, parts, t, Some{i}, Some{B.Gate{kind, set, near}}, Some{B.Belt{q0, q1, q2}}, dir, f, item, w), M.clash(yes))
                case Some{B.Smelt{+q0, +q1, +q2, +q3, +q4}}:
                  Empty.absurd(Safely(0n, x, parts, t, Some{i}, Some{B.Gate{kind, set, near}}, Some{B.Smelt{q0, q1, q2, q3, q4}}, dir, f, item, w), M.clash(yes))
                case Some{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}}:
                  Empty.absurd(Safely(0n, x, parts, t, Some{i}, Some{B.Gate{kind, set, near}}, Some{B.Held{q0, q1, q2, q3, q4, q5, q6}}, dir, f, item, w), M.clash(yes))
                case Some{B.Lanes{+q0, +q1, +q2, +q3, +q4}}:
                  Empty.absurd(Safely(0n, x, parts, t, Some{i}, Some{B.Gate{kind, set, near}}, Some{B.Lanes{q0, q1, q2, q3, q4}}, dir, f, item, w), M.clash(yes))
                case Some{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}}:
                  Empty.absurd(Safely(0n, x, parts, t, Some{i}, Some{B.Gate{kind, set, near}}, Some{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}}, dir, f, item, w), M.clash(yes))
                case Some{B.Lift{+q0, +q1, +q2}}:
                  Empty.absurd(Safely(0n, x, parts, t, Some{i}, Some{B.Gate{kind, set, near}}, Some{B.Lift{q0, q1, q2}}, dir, f, item, w), M.clash(yes))
                case Some{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}}:
                  Empty.absurd(Safely(0n, x, parts, t, Some{i}, Some{B.Gate{kind, set, near}}, Some{B.Tray{q0, q1, q2, q3, q4, q5}}, dir, f, item, w), M.clash(yes))
                case Some{B.Still{}}:
                  Empty.absurd(Safely(0n, x, parts, t, Some{i}, Some{B.Gate{kind, set, near}}, Some{B.Still{}}, dir, f, item, w), M.clash(yes))
    case 1n++j:
      match me:
        case None{}:
          match part:
            case None{}:
              Empty.absurd(Safely(1n+j, x, parts, t, None{}, None{}, cell, dir, f, item, w), M.clash(yes))
            case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
              Empty.absurd(Safely(1n+j, x, parts, t, None{}, Some{B.Track{q0, q1, q2, q3, q4}}, cell, dir, f, item, w), not_none(B.Part, B.Track{q0, q1, q2, q3, q4}, ep))
            case Some{B.Oven{+q0, +q1, +q2, +q3}}:
              Empty.absurd(Safely(1n+j, x, parts, t, None{}, Some{B.Oven{q0, q1, q2, q3}}, cell, dir, f, item, w), not_none(B.Part, B.Oven{q0, q1, q2, q3}, ep))
            case Some{B.Hub{+q0}}:
              Empty.absurd(Safely(1n+j, x, parts, t, None{}, Some{B.Hub{q0}}, cell, dir, f, item, w), not_none(B.Part, B.Hub{q0}, ep))
            case Some{B.Cross{+q0}}:
              Empty.absurd(Safely(1n+j, x, parts, t, None{}, Some{B.Cross{q0}}, cell, dir, f, item, w), not_none(B.Part, B.Cross{q0}, ep))
            case Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
              Empty.absurd(Safely(1n+j, x, parts, t, None{}, Some{B.Span{q0, q1, q2, q3, q4}}, cell, dir, f, item, w), not_none(B.Part, B.Span{q0, q1, q2, q3, q4}, ep))
            case Some{B.Gate{+q0, +q1, +q2}}:
              Empty.absurd(Safely(1n+j, x, parts, t, None{}, Some{B.Gate{q0, q1, q2}}, cell, dir, f, item, w), not_none(B.Part, B.Gate{q0, q1, q2}, ep))
            case Some{B.Lifter{+q0, +q1, +q2}}:
              Empty.absurd(Safely(1n+j, x, parts, t, None{}, Some{B.Lifter{q0, q1, q2}}, cell, dir, f, item, w), not_none(B.Part, B.Lifter{q0, q1, q2}, ep))
            case Some{B.Stack{+q0, +q1, +q2}}:
              Empty.absurd(Safely(1n+j, x, parts, t, None{}, Some{B.Stack{q0, q1, q2}}, cell, dir, f, item, w), not_none(B.Part, B.Stack{q0, q1, q2}, ep))
            case Some{B.Sink{}}:
              Empty.absurd(Safely(1n+j, x, parts, t, None{}, Some{B.Sink{}}, cell, dir, f, item, w), not_none(B.Part, B.Sink{}, ep))
            case Some{B.Fixed{}}:
              Empty.absurd(Safely(1n+j, x, parts, t, None{}, Some{B.Fixed{}}, cell, dir, f, item, w), not_none(B.Part, B.Fixed{}, ep))
        case Some{+i}:
          match part:
            case None{}:
              Empty.absurd(Safely(1n+j, x, parts, t, Some{i}, None{}, cell, dir, f, item, w), M.clash(yes))
            case Some{B.Sink{}}:
              ({==}, ship_lost(item, w))
            case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
              +cl = cell
              ({==}, take_lost(Some{B.Track{q0, q1, q2, q3, q4}}, cl, dir, f, item, B.tock_of(t), B.asleep(cl), i, w, yes))
            case Some{B.Oven{+q0, +q1, +q2, +q3}}:
              +cl = cell
              ({==}, take_lost(Some{B.Oven{q0, q1, q2, q3}}, cl, dir, f, item, B.tock_of(t), B.asleep(cl), i, w, yes))
            case Some{B.Hub{+q0}}:
              +cl = cell
              ({==}, take_lost(Some{B.Hub{q0}}, cl, dir, f, item, B.tock_of(t), B.asleep(cl), i, w, yes))
            case Some{B.Cross{+q0}}:
              +cl = cell
              ({==}, take_lost(Some{B.Cross{q0}}, cl, dir, f, item, B.tock_of(t), B.asleep(cl), i, w, yes))
            case Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
              +cl = cell
              ({==}, take_lost(Some{B.Span{q0, q1, q2, q3, q4}}, cl, dir, f, item, B.tock_of(t), B.asleep(cl), i, w, yes))
            case Some{B.Lifter{+q0, +q1, +q2}}:
              +cl = cell
              ({==}, take_lost(Some{B.Lifter{q0, q1, q2}}, cl, dir, f, item, B.tock_of(t), B.asleep(cl), i, w, yes))
            case Some{B.Stack{+q0, +q1, +q2}}:
              +cl = cell
              ({==}, take_lost(Some{B.Stack{q0, q1, q2}}, cl, dir, f, item, B.tock_of(t), B.asleep(cl), i, w, yes))
            case Some{B.Fixed{}}:
              +cl = cell
              ({==}, take_lost(Some{B.Fixed{}}, cl, dir, f, item, B.tock_of(t), B.asleep(cl), i, w, yes))
            case Some{B.Gate{+kind, +set, +near}}:
              match cell:
                case Some{B.Flips{+e, +n, +w2, +s}}:
                  +cs = {B.cells_of(w) : +List<B.Cell>}
                  +g = {B.onward(Some{i}, kind, f) : B.From}
                  +sides = {B.Sides{e, n, w2, s} : B.Sides}
                  +d2 = {deeper(j, Some{i}, kind, f, d) : Depth(j, g)}
                  +pick = {choice(1n+j, parts, cs, near, kind, set, dir, g, item, sides) : B.Pick}
                  +v = {B.flip(Some{i}, pick, sides, w) : B.Work}
                  +to = {B.target(near, pick) : Maybe<&2, Nat>}
                  gate_done(j, x, parts, t, i, kind, set, near, dir, f, item, w, e, n, w2, s,
                    same_plan(kind, B.straight(kind, set, item), dir,
                      ask(1n+Nat.add(j, x), parts, cs, B.pick4(near, dir), dir, g, item),
                      ask(1n+Nat.add(j, x), parts, cs, B.pick4(near, B.right(dir)), B.right(dir), g, item),
                      ask(1n+Nat.add(j, x), parts, cs, B.pick4(near, B.left(dir)), B.left(dir), g, item),
                      ask(1n+j, parts, cs, B.pick4(near, dir), dir, g, item),
                      ask(1n+j, parts, cs, B.pick4(near, B.right(dir)), B.right(dir), g, item),
                      ask(1n+j, parts, cs, B.pick4(near, B.left(dir)), B.left(dir), g, item),
                      sides,
                      accept_more(j, x, parts, cs, B.pick4(near, dir), B.part_at(parts, B.pick4(near, dir)), B.cell_at(cs, B.pick4(near, dir)), dir, g, item, d2),
                      accept_more(j, x, parts, cs, B.pick4(near, B.right(dir)), B.part_at(parts, B.pick4(near, B.right(dir))), B.cell_at(cs, B.pick4(near, B.right(dir))), B.right(dir), g, item, d2),
                      accept_more(j, x, parts, cs, B.pick4(near, B.left(dir)), B.part_at(parts, B.pick4(near, B.left(dir))), B.cell_at(cs, B.pick4(near, B.left(dir))), B.left(dir), g, item, d2)),
                    hand_more(j, x, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(v), to), B.heading(pick, dir), g, item, v, d2, {==}, {==},
                      ask_same(1n+j, parts, cs, B.cells_of(v), to, B.heading(pick, dir), g, item, flip_blank(i, pick, e, n, w2, s, w, ec),
                        chosen_ask(1n+j, parts, cs, near, g, item, pick, dir,
                          plan_chosen(1n+j, parts, cs, near, g, item, kind, B.straight(kind, set, item), dir,
                            ask(1n+j, parts, cs, B.pick4(near, dir), dir, g, item),
                            ask(1n+j, parts, cs, B.pick4(near, B.right(dir)), B.right(dir), g, item),
                            ask(1n+j, parts, cs, B.pick4(near, B.left(dir)), B.left(dir), g, item), sides, {==}, {==}, {==},
                            M.right(Bool.not(B.third_of(f)), B.going(pick), yes))))))
                case None{}:
                  Empty.absurd(Safely(1n+j, x, parts, t, Some{i}, Some{B.Gate{kind, set, near}}, None{}, dir, f, item, w), M.clash(yes))
                case Some{B.Belt{+q0, +q1, +q2}}:
                  Empty.absurd(Safely(1n+j, x, parts, t, Some{i}, Some{B.Gate{kind, set, near}}, Some{B.Belt{q0, q1, q2}}, dir, f, item, w), M.clash(yes))
                case Some{B.Smelt{+q0, +q1, +q2, +q3, +q4}}:
                  Empty.absurd(Safely(1n+j, x, parts, t, Some{i}, Some{B.Gate{kind, set, near}}, Some{B.Smelt{q0, q1, q2, q3, q4}}, dir, f, item, w), M.clash(yes))
                case Some{B.Held{+q0, +q1, +q2, +q3, +q4, +q5, +q6}}:
                  Empty.absurd(Safely(1n+j, x, parts, t, Some{i}, Some{B.Gate{kind, set, near}}, Some{B.Held{q0, q1, q2, q3, q4, q5, q6}}, dir, f, item, w), M.clash(yes))
                case Some{B.Lanes{+q0, +q1, +q2, +q3, +q4}}:
                  Empty.absurd(Safely(1n+j, x, parts, t, Some{i}, Some{B.Gate{kind, set, near}}, Some{B.Lanes{q0, q1, q2, q3, q4}}, dir, f, item, w), M.clash(yes))
                case Some{B.Stock{+q0, +q1, +q2, +q3, +q4, +q5, +q6, +q7}}:
                  Empty.absurd(Safely(1n+j, x, parts, t, Some{i}, Some{B.Gate{kind, set, near}}, Some{B.Stock{q0, q1, q2, q3, q4, q5, q6, q7}}, dir, f, item, w), M.clash(yes))
                case Some{B.Lift{+q0, +q1, +q2}}:
                  Empty.absurd(Safely(1n+j, x, parts, t, Some{i}, Some{B.Gate{kind, set, near}}, Some{B.Lift{q0, q1, q2}}, dir, f, item, w), M.clash(yes))
                case Some{B.Tray{+q0, +q1, +q2, +q3, +q4, +q5}}:
                  Empty.absurd(Safely(1n+j, x, parts, t, Some{i}, Some{B.Gate{kind, set, near}}, Some{B.Tray{q0, q1, q2, q3, q4, q5}}, dir, f, item, w), M.clash(yes))
                case Some{B.Still{}}:
                  Empty.absurd(Safely(1n+j, x, parts, t, Some{i}, Some{B.Gate{kind, set, near}}, Some{B.Still{}}, dir, f, item, w), M.clash(yes))

# handleItem after acceptItem: three steps are enough, more change nothing, and the item is not lost.
def hand_enough(+x: Nat, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work,
  yes: M.Yes(ask(3n, parts, B.cells_of(w), to, dir, f, item))) ->
    Safely(2n, x, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, w):
  hand_more(2n, x, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, w, Unit{}, {==}, {==}, yes)

# ---- Every place that hands an item over asked first ----

def KeptLost(+lost: Bool, o: Maybe<&2, B.Work>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{v}:
      {lost_of(v) == lost : Bool}

def sent_lost(ok: Bool, +parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work,
  e: {ask(3n, parts, B.cells_of(w), to, dir, f, item) == ok : Bool}) -> KeptLost(lost_of(w), B.sent(ok, parts, t, to, dir, f, item, w)):
  match ok:
    case True{}:
      M.snd({B.hand(3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, w) ==
          B.hand(3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, w) : B.Work},
        {lost_of(B.hand(3n, parts, t, to, B.part_at(parts, to), B.cell_at(B.cells_of(w), to), dir, f, item, w)) == lost_of(w) : Bool},
        hand_enough(0n, parts, t, to, dir, f, item, w, e))
    case False{}:
      Unit{}

# Belts, junctions, bridges, feeds and unloaders hand over with give.
def give_lost(+parts: +List<B.Part>, +t: B.Tick, +to: Maybe<&2, Nat>, +dir: Game.Rot, +f: B.From, +item: M.Item, +w: B.Work) ->
    KeptLost(lost_of(w), B.give(parts, t, to, dir, f, item, w)):
  sent_lost(ask(3n, parts, B.cells_of(w), to, dir, f, item), parts, t, to, dir, f, item, w, {==})

# What a search finds takes the item it is found for.
def Takes(+parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, o: Maybe<&2, B.Found>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{B.Found{k, +to, +dir, +item}}:
      M.Yes(ask(3n, parts, cells, Some{to}, dir, f, item))

def Wanted(+parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, way: B.Way, i: Maybe<&2, M.Item>) -> Data:
  match way:
    case B.Way{+to, +dir}:
      match i:
        case None{}:
          Unit
        case Some{+item}:
          M.Yes(ask(3n, parts, cells, Some{to}, dir, f, item))

def first_wanted(-parts: +List<B.Part>, -cells: +List<B.Cell>, -f: B.From, -to: Nat, -dir: Game.Rot, a: Bool, b: Bool, c: Bool,
  x: M.Yes(a) -> M.Yes(ask(3n, parts, cells, Some{to}, dir, f, M.Sand{})), y: M.Yes(b) -> M.Yes(ask(3n, parts, cells, Some{to}, dir, f, M.Coal{})),
  z: M.Yes(c) -> M.Yes(ask(3n, parts, cells, Some{to}, dir, f, M.Silicon{}))) -> Wanted(parts, cells, f, B.Way{to, dir}, B.first3(a, b, c)):
  match a b c:
    case True{} b c:
      x({==})
    case False{} True{} c:
      y({==})
    case False{} False{} True{}:
      z({==})
    case False{} False{} False{}:
      Unit{}

def wants_ok(+parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, o: B.Offer, way: B.Way) -> Wanted(parts, cells, f, way, B.wants(parts, cells, f, o, way)):
  match o:
    case B.Offer{+sand, +coal, +silicon, open, skip}:
      match way:
        case B.Way{+to, +dir}:
          +ok = {B.bit(open, dir) && Bool.not(B.skipped(skip, to)) : Bool}
          first_wanted(parts, cells, f, to, dir,
            ok && (sand && ask(3n, parts, cells, Some{to}, dir, f, M.Sand{})),
            ok && (coal && ask(3n, parts, cells, Some{to}, dir, f, M.Coal{})),
            ok && (silicon && ask(3n, parts, cells, Some{to}, dir, f, M.Silicon{})),
            e => M.right(sand, ask(3n, parts, cells, Some{to}, dir, f, M.Sand{}), M.right(ok, sand && ask(3n, parts, cells, Some{to}, dir, f, M.Sand{}), e)),
            e => M.right(coal, ask(3n, parts, cells, Some{to}, dir, f, M.Coal{}), M.right(ok, coal && ask(3n, parts, cells, Some{to}, dir, f, M.Coal{}), e)),
            e => M.right(silicon, ask(3n, parts, cells, Some{to}, dir, f, M.Silicon{}), M.right(ok, silicon && ask(3n, parts, cells, Some{to}, dir, f, M.Silicon{}), e)))

def due_ok(on: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer, way: B.Way) -> Wanted(parts, cells, f, way, B.due(on, parts, cells, f, o, way)):
  match on:
    case True{}:
      wants_ok(parts, cells, f, o, way)
    case False{}:
      match way:
        case B.Way{to, dir}:
          Unit{}

def found_takes(way: B.Way, item: Maybe<&2, M.Item>, -k: Nat, rest: Unit -> Maybe<&2, B.Found>, -parts: +List<B.Part>, -cells: +List<B.Cell>, -f: B.From,
  x: Wanted(parts, cells, f, way, item), y: @u:Unit -> Takes(parts, cells, f, rest(u))) -> Takes(parts, cells, f, B.found(item, way, k, rest)):
  match way:
    case B.Way{to, dir}:
      match item:
        case Some{i}:
          x
        case None{}:
          y(Unit{})

def seek_takes(ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer) ->
    Takes(parts, cells, f, B.seek(ways, k, turn, late, parts, cells, f, o)):
  match ways:
    case Nil{}:
      Unit{}
    case Con{+way, +rest}:
      found_takes(way, B.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts, cells, f, o, way), k,
        u => B.seek(rest, 1n+k, turn, late, parts, cells, f, o), parts, cells, f,
        due_ok(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts, cells, f, o, way),
        u => seek_takes(rest, 1n+k, turn, late, parts, cells, f, o))

def early_takes(got: Maybe<&2, B.Found>, ways: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer,
  x: Takes(parts, cells, f, got)) -> Takes(parts, cells, f, B.or_early(got, ways, turn, parts, cells, f, o)):
  match got:
    case Some{y}:
      x
    case None{}:
      seek_takes(ways, 0n, turn, False{}, parts, cells, f, o)

def scan_takes(+ways: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +o: B.Offer) ->
    Takes(parts, cells, f, B.scan(ways, turn, parts, cells, f, o)):
  early_takes(B.seek(ways, 0n, turn, True{}, parts, cells, f, o), ways, turn, parts, cells, f, o,
    seek_takes(ways, 0n, turn, True{}, parts, cells, f, o))

def SentLost(+lost: Bool, o: Maybe<&2, B.Sent>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{B.Sent{turn, item, v}}:
      {lost_of(v) == lost : Bool}

def emit_lost(got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +f: B.From, +w: B.Work, x: Takes(parts, B.cells_of(w), f, got)) ->
    SentLost(lost_of(w), B.emit(got, parts, t, f, w)):
  match got:
    case None{}:
      Unit{}
    case Some{B.Found{k, +to, +dir, +item}}:
      sent_lost(True{}, parts, t, Some{to}, dir, f, item, w, x)

# Smelters, plastanium conveyors and bridge ends hand over what scan found.
def unload_lost(+parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +turn: Nat, +o: B.Offer, +w: B.Work) ->
    SentLost(lost_of(w), B.unload(parts, t, me, near, turn, o, w)):
  emit_lost(B.scan(near, turn, parts, B.cells_of(w), B.plain(me), o), parts, t, B.plain(me), w,
    scan_takes(near, turn, parts, B.cells_of(w), B.plain(me), o))

def MovedLost(+lost: Bool, m: B.Moved) -> Data:
  match m:
    case B.Moved{c, v}:
      {lost_of(v) == lost : Bool}

def hub_send_lost(go: Bool, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, gate: Bool, +age: Nat, +sand: Nat, +coal: Nat,
  +silicon: Nat, +k: Nat, +to: Nat, +dir: Game.Rot, +w: B.Work, x: M.Yes(ask(3n, parts, B.cells_of(w), Some{to}, dir, B.plain(me), item))) ->
    MovedLost(lost_of(w), B.hub_send(go, parts, t, me, item, from, gate, age, sand, coal, silicon, k, to, dir, w)):
  match go:
    case True{}:
      sent_lost(True{}, parts, t, Some{to}, dir, B.plain(me), item, w, x)
    case False{}:
      {==}

# A router offers the one item it holds.
def TakesIt(+parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +item: M.Item, o: Maybe<&2, B.Found>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{B.Found{k, +to, +dir, i}}:
      M.Yes(ask(3n, parts, cells, Some{to}, dir, f, item))

def hub_go_lost(got: Maybe<&2, B.Found>, +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +item: M.Item, +from: Nat, gate: Bool, +age: Nat, +sand: Nat,
  +coal: Nat, +silicon: Nat, +w: B.Work, x: TakesIt(parts, B.cells_of(w), B.plain(me), item, got)) ->
    MovedLost(lost_of(w), B.hub_go(got, parts, t, me, item, from, gate, age, sand, coal, silicon, w)):
  match got:
    case None{}:
      {==}
    case Some{B.Found{+k, +to, +dir, i}}:
      hub_send_lost(Nat.is_le(8n, age) || Bool.not(B.slow(List.get(&2, B.Part, parts, to))), parts, t, me, item, from, gate, age, sand, coal, silicon,
        k, to, dir, w, x)

# ---- A 1x1 block of a placed design has at most four neighbours ----

def is_dir(m: Maybe<&2, Game.Rot>, d: Game.Rot) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{r}:
      P.same_rot(r, d)

# The side the tests of touching speak of.
def On(d: Game.Rot, e: Bool, n: Bool, w: Bool, s: Bool) -> Data:
  match d:
    case Game.East{}:
      M.Yes(e)
    case Game.North{}:
      M.Yes(n)
    case Game.West{}:
      M.Yes(w)
    case Game.South{}:
      M.Yes(s)

def side_on(d: Game.Rot, e: Bool, n: Bool, w: Bool, s: Bool, yes: M.Yes(is_dir(M.toward(e, n, w, s), d))) -> On(d, e, n, w, s):
  match d e n w s:
    case Game.East{} True{} True{} True{} True{}:
      {==}
    case Game.East{} True{} True{} True{} False{}:
      {==}
    case Game.East{} True{} True{} False{} True{}:
      {==}
    case Game.East{} True{} True{} False{} False{}:
      {==}
    case Game.East{} True{} False{} True{} True{}:
      {==}
    case Game.East{} True{} False{} True{} False{}:
      {==}
    case Game.East{} True{} False{} False{} True{}:
      {==}
    case Game.East{} True{} False{} False{} False{}:
      {==}
    case Game.East{} False{} True{} True{} True{}:
      Empty.absurd(On(Game.East{}, False{}, True{}, True{}, True{}), M.clash(yes))
    case Game.East{} False{} True{} True{} False{}:
      Empty.absurd(On(Game.East{}, False{}, True{}, True{}, False{}), M.clash(yes))
    case Game.East{} False{} True{} False{} True{}:
      Empty.absurd(On(Game.East{}, False{}, True{}, False{}, True{}), M.clash(yes))
    case Game.East{} False{} True{} False{} False{}:
      Empty.absurd(On(Game.East{}, False{}, True{}, False{}, False{}), M.clash(yes))
    case Game.East{} False{} False{} True{} True{}:
      Empty.absurd(On(Game.East{}, False{}, False{}, True{}, True{}), M.clash(yes))
    case Game.East{} False{} False{} True{} False{}:
      Empty.absurd(On(Game.East{}, False{}, False{}, True{}, False{}), M.clash(yes))
    case Game.East{} False{} False{} False{} True{}:
      Empty.absurd(On(Game.East{}, False{}, False{}, False{}, True{}), M.clash(yes))
    case Game.East{} False{} False{} False{} False{}:
      Empty.absurd(On(Game.East{}, False{}, False{}, False{}, False{}), M.clash(yes))
    case Game.North{} True{} True{} True{} True{}:
      Empty.absurd(On(Game.North{}, True{}, True{}, True{}, True{}), M.clash(yes))
    case Game.North{} True{} True{} True{} False{}:
      Empty.absurd(On(Game.North{}, True{}, True{}, True{}, False{}), M.clash(yes))
    case Game.North{} True{} True{} False{} True{}:
      Empty.absurd(On(Game.North{}, True{}, True{}, False{}, True{}), M.clash(yes))
    case Game.North{} True{} True{} False{} False{}:
      Empty.absurd(On(Game.North{}, True{}, True{}, False{}, False{}), M.clash(yes))
    case Game.North{} True{} False{} True{} True{}:
      Empty.absurd(On(Game.North{}, True{}, False{}, True{}, True{}), M.clash(yes))
    case Game.North{} True{} False{} True{} False{}:
      Empty.absurd(On(Game.North{}, True{}, False{}, True{}, False{}), M.clash(yes))
    case Game.North{} True{} False{} False{} True{}:
      Empty.absurd(On(Game.North{}, True{}, False{}, False{}, True{}), M.clash(yes))
    case Game.North{} True{} False{} False{} False{}:
      Empty.absurd(On(Game.North{}, True{}, False{}, False{}, False{}), M.clash(yes))
    case Game.North{} False{} True{} True{} True{}:
      {==}
    case Game.North{} False{} True{} True{} False{}:
      {==}
    case Game.North{} False{} True{} False{} True{}:
      {==}
    case Game.North{} False{} True{} False{} False{}:
      {==}
    case Game.North{} False{} False{} True{} True{}:
      Empty.absurd(On(Game.North{}, False{}, False{}, True{}, True{}), M.clash(yes))
    case Game.North{} False{} False{} True{} False{}:
      Empty.absurd(On(Game.North{}, False{}, False{}, True{}, False{}), M.clash(yes))
    case Game.North{} False{} False{} False{} True{}:
      Empty.absurd(On(Game.North{}, False{}, False{}, False{}, True{}), M.clash(yes))
    case Game.North{} False{} False{} False{} False{}:
      Empty.absurd(On(Game.North{}, False{}, False{}, False{}, False{}), M.clash(yes))
    case Game.West{} True{} True{} True{} True{}:
      Empty.absurd(On(Game.West{}, True{}, True{}, True{}, True{}), M.clash(yes))
    case Game.West{} True{} True{} True{} False{}:
      Empty.absurd(On(Game.West{}, True{}, True{}, True{}, False{}), M.clash(yes))
    case Game.West{} True{} True{} False{} True{}:
      Empty.absurd(On(Game.West{}, True{}, True{}, False{}, True{}), M.clash(yes))
    case Game.West{} True{} True{} False{} False{}:
      Empty.absurd(On(Game.West{}, True{}, True{}, False{}, False{}), M.clash(yes))
    case Game.West{} True{} False{} True{} True{}:
      Empty.absurd(On(Game.West{}, True{}, False{}, True{}, True{}), M.clash(yes))
    case Game.West{} True{} False{} True{} False{}:
      Empty.absurd(On(Game.West{}, True{}, False{}, True{}, False{}), M.clash(yes))
    case Game.West{} True{} False{} False{} True{}:
      Empty.absurd(On(Game.West{}, True{}, False{}, False{}, True{}), M.clash(yes))
    case Game.West{} True{} False{} False{} False{}:
      Empty.absurd(On(Game.West{}, True{}, False{}, False{}, False{}), M.clash(yes))
    case Game.West{} False{} True{} True{} True{}:
      Empty.absurd(On(Game.West{}, False{}, True{}, True{}, True{}), M.clash(yes))
    case Game.West{} False{} True{} True{} False{}:
      Empty.absurd(On(Game.West{}, False{}, True{}, True{}, False{}), M.clash(yes))
    case Game.West{} False{} True{} False{} True{}:
      Empty.absurd(On(Game.West{}, False{}, True{}, False{}, True{}), M.clash(yes))
    case Game.West{} False{} True{} False{} False{}:
      Empty.absurd(On(Game.West{}, False{}, True{}, False{}, False{}), M.clash(yes))
    case Game.West{} False{} False{} True{} True{}:
      {==}
    case Game.West{} False{} False{} True{} False{}:
      {==}
    case Game.West{} False{} False{} False{} True{}:
      Empty.absurd(On(Game.West{}, False{}, False{}, False{}, True{}), M.clash(yes))
    case Game.West{} False{} False{} False{} False{}:
      Empty.absurd(On(Game.West{}, False{}, False{}, False{}, False{}), M.clash(yes))
    case Game.South{} True{} True{} True{} True{}:
      Empty.absurd(On(Game.South{}, True{}, True{}, True{}, True{}), M.clash(yes))
    case Game.South{} True{} True{} True{} False{}:
      Empty.absurd(On(Game.South{}, True{}, True{}, True{}, False{}), M.clash(yes))
    case Game.South{} True{} True{} False{} True{}:
      Empty.absurd(On(Game.South{}, True{}, True{}, False{}, True{}), M.clash(yes))
    case Game.South{} True{} True{} False{} False{}:
      Empty.absurd(On(Game.South{}, True{}, True{}, False{}, False{}), M.clash(yes))
    case Game.South{} True{} False{} True{} True{}:
      Empty.absurd(On(Game.South{}, True{}, False{}, True{}, True{}), M.clash(yes))
    case Game.South{} True{} False{} True{} False{}:
      Empty.absurd(On(Game.South{}, True{}, False{}, True{}, False{}), M.clash(yes))
    case Game.South{} True{} False{} False{} True{}:
      Empty.absurd(On(Game.South{}, True{}, False{}, False{}, True{}), M.clash(yes))
    case Game.South{} True{} False{} False{} False{}:
      Empty.absurd(On(Game.South{}, True{}, False{}, False{}, False{}), M.clash(yes))
    case Game.South{} False{} True{} True{} True{}:
      Empty.absurd(On(Game.South{}, False{}, True{}, True{}, True{}), M.clash(yes))
    case Game.South{} False{} True{} True{} False{}:
      Empty.absurd(On(Game.South{}, False{}, True{}, True{}, False{}), M.clash(yes))
    case Game.South{} False{} True{} False{} True{}:
      Empty.absurd(On(Game.South{}, False{}, True{}, False{}, True{}), M.clash(yes))
    case Game.South{} False{} True{} False{} False{}:
      Empty.absurd(On(Game.South{}, False{}, True{}, False{}, False{}), M.clash(yes))
    case Game.South{} False{} False{} True{} True{}:
      Empty.absurd(On(Game.South{}, False{}, False{}, True{}, True{}), M.clash(yes))
    case Game.South{} False{} False{} True{} False{}:
      Empty.absurd(On(Game.South{}, False{}, False{}, True{}, False{}), M.clash(yes))
    case Game.South{} False{} False{} False{} True{}:
      {==}
    case Game.South{} False{} False{} False{} False{}:
      Empty.absurd(On(Game.South{}, False{}, False{}, False{}, False{}), M.clash(yes))

# The interval from q, s long, covers the point x - 1.
def Reach(+q: Nat, +s: Nat, +x: Nat) -> Data:
  M.Both(I.covers(1n+q, x), I.covers(x, Nat.add(q, s)))

def reach_ahead(+q: Nat, +s: Nat, +p: Nat, pos: I.covers(1n, s), e: M.Yes(Nat.is_eq(q, Nat.add(p, 1n)))) -> Reach(q, s, 2n+p):
  %Equal.sym(Nat, q, Nat.add(p, 1n), A.eq_of_is_eq(q, Nat.add(p, 1n), e)) : Reach(_, s, 2n+p)
  (lin([p, s], P{K{1n}, P{V{0n}, K{1n}}}, P{K{2n}, V{0n}}, {==}),
    lin1([p, s], K{1n}, V{1n}, P{K{2n}, V{0n}}, P{P{V{0n}, K{1n}}, V{1n}}, {==}, pos))

def reach_behind(+q: Nat, +s: Nat, +p: Nat, pos: I.covers(1n, s), e: M.Yes(Nat.is_eq(Nat.add(q, s), p))) -> Reach(q, s, p):
  %A.eq_of_is_eq(Nat.add(q, s), p, e) : Reach(q, s, _)
  (lin1([q, s], K{1n}, V{1n}, P{K{1n}, V{0n}}, P{V{0n}, V{1n}}, {==}, pos), Rep.le_refl(Nat.add(q, s)))

def reach_beside(+q: Nat, +s: Nat, +p: Nat, e: M.Yes(Nat.is_lt(p, Nat.add(q, s)) && Nat.is_lt(q, Nat.add(p, 1n)))) -> Reach(q, s, 1n+p):
  +both = {e : M.Yes(Nat.is_lt(p, Nat.add(q, s)) && Nat.is_lt(q, Nat.add(p, 1n)))}
  (lin1([p, q], P{K{1n}, V{1n}}, P{V{0n}, K{1n}}, P{K{1n}, V{1n}}, P{K{1n}, V{0n}}, {==},
      lt_covers(q, Nat.add(p, 1n), M.right(Nat.is_lt(p, Nat.add(q, s)), Nat.is_lt(q, Nat.add(p, 1n)), both))),
    lt_covers(p, Nat.add(q, s), M.left(Nat.is_lt(p, Nat.add(q, s)), Nat.is_lt(q, Nat.add(p, 1n)), both)))

# The point beside a 1x1 block at x, y, each coordinate one more.
def beside_x(d: Game.Rot, x: Nat) -> Nat:
  match d:
    case Game.East{}:
      2n+x
    case Game.West{}:
      x
    case Game.North{}:
      1n+x
    case Game.South{}:
      1n+x

def beside_y(d: Game.Rot, y: Nat) -> Nat:
  match d:
    case Game.North{}:
      2n+y
    case Game.South{}:
      y
    case Game.East{}:
      1n+y
    case Game.West{}:
      1n+y

def Hits(q: B.Tile, +x: Nat, +y: Nat) -> Data:
  match q:
    case B.Tile{+b, qx, qy, rot, item, to, links}:
      M.Both(Reach(qx, B.size(b), x), Reach(qy, B.size(b), y))

def size_pos(b: B.Block) -> I.covers(1n, B.size(b)):
  match b:
    case B.Smelter{}:
      Unit{}
    case B.Node{}:
      Unit{}
    case B.Conveyor{}:
      Unit{}
    case B.Titanium{}:
      Unit{}
    case B.Armored{}:
      Unit{}
    case B.Plastanium{}:
      Unit{}
    case B.Junction{}:
      Unit{}
    case B.Bridge{}:
      Unit{}
    case B.Phase{}:
      Unit{}
    case B.Sorter{}:
      Unit{}
    case B.Inverted{}:
      Unit{}
    case B.Router{}:
      Unit{}
    case B.Distributor{}:
      Unit{}
    case B.Overflow{}:
      Unit{}
    case B.Underflow{}:
      Unit{}
    case B.Unloader{}:
      Unit{}
    case B.Driver{}:
      Unit{}
    case B.Void{}:
      Unit{}

def oy_of(+py: Nat, +qy: Nat, +s: Nat) -> Bool:
  Nat.is_lt(py, Nat.add(qy, s)) && Nat.is_lt(qy, Nat.add(py, 1n))

# Whatever touches a 1x1 block on side d covers the point there.
def touch_hits(d: Game.Rot, +px: Nat, +py: Nat, +b: B.Block, +qx: Nat, +qy: Nat,
  on: On(d, oy_of(py, qy, B.size(b)) && Nat.is_eq(qx, Nat.add(px, 1n)), oy_of(px, qx, B.size(b)) && Nat.is_eq(qy, Nat.add(py, 1n)),
    oy_of(py, qy, B.size(b)) && Nat.is_eq(Nat.add(qx, B.size(b)), px), oy_of(px, qx, B.size(b)) && Nat.is_eq(Nat.add(qy, B.size(b)), py))) ->
    M.Both(Reach(qx, B.size(b), beside_x(d, px)), Reach(qy, B.size(b), beside_y(d, py))):
  match d:
    case Game.East{}:
      +two = {on : M.Yes(oy_of(py, qy, B.size(b)) && Nat.is_eq(qx, Nat.add(px, 1n)))}
      (reach_ahead(qx, B.size(b), px, size_pos(b), M.right(oy_of(py, qy, B.size(b)), Nat.is_eq(qx, Nat.add(px, 1n)), two)),
        reach_beside(qy, B.size(b), py, M.left(oy_of(py, qy, B.size(b)), Nat.is_eq(qx, Nat.add(px, 1n)), two)))
    case Game.North{}:
      +two = {on : M.Yes(oy_of(px, qx, B.size(b)) && Nat.is_eq(qy, Nat.add(py, 1n)))}
      (reach_beside(qx, B.size(b), px, M.left(oy_of(px, qx, B.size(b)), Nat.is_eq(qy, Nat.add(py, 1n)), two)),
        reach_ahead(qy, B.size(b), py, size_pos(b), M.right(oy_of(px, qx, B.size(b)), Nat.is_eq(qy, Nat.add(py, 1n)), two)))
    case Game.West{}:
      +two = {on : M.Yes(oy_of(py, qy, B.size(b)) && Nat.is_eq(Nat.add(qx, B.size(b)), px))}
      (reach_behind(qx, B.size(b), px, size_pos(b), M.right(oy_of(py, qy, B.size(b)), Nat.is_eq(Nat.add(qx, B.size(b)), px), two)),
        reach_beside(qy, B.size(b), py, M.left(oy_of(py, qy, B.size(b)), Nat.is_eq(Nat.add(qx, B.size(b)), px), two)))
    case Game.South{}:
      +two = {on : M.Yes(oy_of(px, qx, B.size(b)) && Nat.is_eq(Nat.add(qy, B.size(b)), py))}
      (reach_beside(qx, B.size(b), px, M.left(oy_of(px, qx, B.size(b)), Nat.is_eq(Nat.add(qy, B.size(b)), py), two)),
        reach_behind(qy, B.size(b), py, size_pos(b), M.right(oy_of(px, qx, B.size(b)), Nat.is_eq(Nat.add(qy, B.size(b)), py), two)))

def lt_of(+a: Nat, +b: Nat, x: I.covers(1n+a, b)) -> M.Yes(Nat.is_lt(a, b)):
  A.lt_of_succ_le(a, b, A.le_of_covers(1n+a, b, x))

def yes_and(a: Bool, -b: Bool, x: M.Yes(a), y: M.Yes(b)) -> M.Yes(a && b):
  match a:
    case True{}:
      y
    case False{}:
      x

def meet_axis(+q: Nat, +s: Nat, +r: Nat, +t: Nat, +x: Nat, a: Reach(q, s, x), b: Reach(r, t, x)) ->
    M.Yes(Nat.is_lt(q, Nat.add(r, t)) && Nat.is_lt(r, Nat.add(q, s))):
  (a1, a2) = a
  (b1, b2) = b
  yes_and(Nat.is_lt(q, Nat.add(r, t)), Nat.is_lt(r, Nat.add(q, s)),
    lt_of(q, Nat.add(r, t), Rep.le_trans(1n+q, x, Nat.add(r, t), a1, b2)),
    lt_of(r, Nat.add(q, s), Rep.le_trans(1n+r, x, Nat.add(q, s), b1, a2)))

# Two blocks over one point overlap.
def both_hit(q: B.Tile, r: B.Tile, +x: Nat, +y: Nat, a: Hits(q, x, y), b: Hits(r, x, y)) -> M.Yes(B.overlap(q, r)):
  match q r:
    case B.Tile{+qb, +qx, +qy, qr, qi, qt, ql} B.Tile{+rb, +rx, +ry, rr, ri, rt, rl}:
      (ax, ay) = a
      (bx, by) = b
      yes_and(Nat.is_lt(qx, Nat.add(rx, B.size(rb))) && Nat.is_lt(rx, Nat.add(qx, B.size(qb))),
        Nat.is_lt(qy, Nat.add(ry, B.size(rb))) && Nat.is_lt(ry, Nat.add(qy, B.size(qb))),
        meet_axis(qx, B.size(qb), rx, B.size(rb), x, ax, bx), meet_axis(qy, B.size(qb), ry, B.size(rb), y, ay, by))

# An unloader at x, y.
def lift_at(x: Nat, y: Nat, rot: Game.Rot, item: Maybe<&2, M.Item>, to: Maybe<&2, Game.Link>, links: +List<Game.Link>) -> B.Tile:
  B.Tile{B.Unloader{}, x, y, rot, item, to, links}

def hits_of(+x: Nat, +y: Nat, -rot: Game.Rot, -item: Maybe<&2, M.Item>, -to: Maybe<&2, Game.Link>, -links: +List<Game.Link>, q: B.Tile, +d: Game.Rot,
  yes: M.Yes(is_dir(B.touching(lift_at(x, y, rot, item, to, links), q), d))) -> Hits(q, beside_x(d, x), beside_y(d, y)):
  match q:
    case B.Tile{+b, +qx, +qy, qr, qi, qt, ql}:
      touch_hits(d, x, y, b, qx, qy, side_on(d, oy_of(y, qy, B.size(b)) && Nat.is_eq(qx, Nat.add(x, 1n)),
        oy_of(x, qx, B.size(b)) && Nat.is_eq(qy, Nat.add(y, 1n)), oy_of(y, qy, B.size(b)) && Nat.is_eq(Nat.add(qx, B.size(b)), x),
        oy_of(x, qx, B.size(b)) && Nat.is_eq(Nat.add(qy, B.size(b)), y), yes))

# How many of qs touch p on side d.
def tally(qs: +List<B.Tile>, +p: B.Tile, +d: Game.Rot) -> Nat:
  match qs:
    case Nil{}:
      0n
    case Con{q, r}:
      Nat.add(M.ones(is_dir(B.touching(p, q), d)), tally(r, p, d))

def not_yes(a: Bool, e: M.Yes(a) -> Empty) -> {a == False{} : Bool}:
  match a:
    case True{}:
      Empty.absurd({True{} == False{} : Bool}, e({==}))
    case False{}:
      {==}

def not_both(a: Bool, x: M.Yes(Bool.not(a)), y: M.Yes(a)) -> Empty:
  match a:
    case True{}:
      M.clash(x)
    case False{}:
      M.clash(y)

# Nothing apart from q, which is on side d, is on side d.
def none_else(rs: +List<B.Tile>, +q: B.Tile, +x: Nat, +y: Nat, +rot: Game.Rot, +item: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +links: +List<Game.Link>,
  +d: Game.Rot, +h: Hits(q, beside_x(d, x), beside_y(d, y)), +far: M.Yes(B.clear_of(rs, q))) ->
    {tally(rs, lift_at(x, y, rot, item, to, links), d) == 0n : Nat}:
  match rs:
    case Nil{}:
      {==}
    case Con{+r, +rest}:
      +p = {lift_at(x, y, rot, item, to, links) : B.Tile}
      %Equal.sym(Bool, is_dir(B.touching(p, r), d), False{}, not_yes(is_dir(B.touching(p, r), d),
          yes => not_both(B.overlap(q, r), M.left(Bool.not(B.overlap(q, r)), B.clear_of(rest, q), far),
            both_hit(q, r, beside_x(d, x), beside_y(d, y), h, hits_of(x, y, rot, item, to, links, r, d, yes))))) :
        {Nat.add(M.ones(_), tally(rest, p, d)) == 0n : Nat}
      none_else(rest, q, x, y, rot, item, to, links, d, h, M.right(Bool.not(B.overlap(q, r)), B.clear_of(rest, q), far))

def one_more(on: Bool, -n: Nat, z: M.Yes(on) -> {n == 0n : Nat}, le: I.covers(n, 1n)) -> I.covers(Nat.add(M.ones(on), n), 1n):
  match on:
    case True{}:
      %Equal.sym(Nat, n, 0n, z({==})) : I.covers(1n+_, 1n)
      Unit{}
    case False{}:
      le

def side_one(qs: +List<B.Tile>, +x: Nat, +y: Nat, +rot: Game.Rot, +item: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +links: +List<Game.Link>,
  +d: Game.Rot, +ok: M.Yes(B.apart(qs))) -> I.covers(tally(qs, lift_at(x, y, rot, item, to, links), d), 1n):
  match qs:
    case Nil{}:
      Unit{}
    case Con{+q, +rest}:
      +p = {lift_at(x, y, rot, item, to, links) : B.Tile}
      one_more(is_dir(B.touching(p, q), d), tally(rest, p, d),
        yes => none_else(rest, q, x, y, rot, item, to, links, d, hits_of(x, y, rot, item, to, links, q, d, yes),
          M.left(B.clear_of(rest, q), B.apart(rest), ok)),
        side_one(rest, x, y, rot, item, to, links, d, M.right(B.clear_of(rest, q), B.apart(rest), ok)))

def four_sum(+qs: +List<B.Tile>, +p: B.Tile) -> Nat:
  Nat.add(tally(qs, p, Game.East{}), Nat.add(tally(qs, p, Game.North{}), Nat.add(tally(qs, p, Game.West{}), tally(qs, p, Game.South{}))))

def way_sum(m: Maybe<&2, Game.Rot>, -k: Nat, +ws: +List<B.Way>, +e: Nat, +n: Nat, +w: Nat, +s: Nat,
  x: I.covers(ways(ws), Nat.add(e, Nat.add(n, Nat.add(w, s))))) ->
    I.covers(ways(B.way_if(m, k, ws)), Nat.add(Nat.add(M.ones(is_dir(m, Game.East{})), e), Nat.add(Nat.add(M.ones(is_dir(m, Game.North{})), n),
      Nat.add(Nat.add(M.ones(is_dir(m, Game.West{})), w), Nat.add(M.ones(is_dir(m, Game.South{})), s))))):
  match m:
    case None{}:
      x
    case Some{Game.East{}}:
      lin1([ways(ws), e, n, w, s], V{0n}, P{V{1n}, P{V{2n}, P{V{3n}, V{4n}}}}, P{K{1n}, V{0n}},
        P{P{K{1n}, V{1n}}, P{V{2n}, P{V{3n}, V{4n}}}}, {==}, x)
    case Some{Game.North{}}:
      lin1([ways(ws), e, n, w, s], V{0n}, P{V{1n}, P{V{2n}, P{V{3n}, V{4n}}}}, P{K{1n}, V{0n}},
        P{V{1n}, P{P{K{1n}, V{2n}}, P{V{3n}, V{4n}}}}, {==}, x)
    case Some{Game.West{}}:
      lin1([ways(ws), e, n, w, s], V{0n}, P{V{1n}, P{V{2n}, P{V{3n}, V{4n}}}}, P{K{1n}, V{0n}},
        P{V{1n}, P{V{2n}, P{P{K{1n}, V{3n}}, V{4n}}}}, {==}, x)
    case Some{Game.South{}}:
      lin1([ways(ws), e, n, w, s], V{0n}, P{V{1n}, P{V{2n}, P{V{3n}, V{4n}}}}, P{K{1n}, V{0n}},
        P{V{1n}, P{V{2n}, P{V{3n}, P{K{1n}, V{4n}}}}}, {==}, x)

def near_sum(qs: +List<B.Tile>, +k: Nat, +p: B.Tile) -> I.covers(ways(B.near(qs, k, p)), four_sum(qs, p)):
  match qs:
    case Nil{}:
      Unit{}
    case Con{+q, +rest}:
      way_sum(B.touching(p, q), k, B.near(rest, 1n+k, p), tally(rest, p, Game.East{}), tally(rest, p, Game.North{}), tally(rest, p, Game.West{}),
        tally(rest, p, Game.South{}), near_sum(rest, 1n+k, p))

def four_near(+qs: +List<B.Tile>, +x: Nat, +y: Nat, +rot: Game.Rot, +item: Maybe<&2, M.Item>, +to: Maybe<&2, Game.Link>, +links: +List<Game.Link>,
  +ok: M.Yes(B.apart(qs))) -> I.covers(ways(B.near(qs, 0n, lift_at(x, y, rot, item, to, links))), 4n):
  +p = {lift_at(x, y, rot, item, to, links) : B.Tile}
  Rep.le_trans(ways(B.near(qs, 0n, p)), four_sum(qs, p), 4n, near_sum(qs, 0n, p),
    I.combine(tally(qs, p, Game.East{}), 1n, Nat.add(tally(qs, p, Game.North{}), Nat.add(tally(qs, p, Game.West{}), tally(qs, p, Game.South{}))), 3n,
      side_one(qs, x, y, rot, item, to, links, Game.East{}, ok),
      I.combine(tally(qs, p, Game.North{}), 1n, Nat.add(tally(qs, p, Game.West{}), tally(qs, p, Game.South{})), 2n,
        side_one(qs, x, y, rot, item, to, links, Game.North{}, ok),
        I.combine(tally(qs, p, Game.West{}), 1n, tally(qs, p, Game.South{}), 1n,
          side_one(qs, x, y, rot, item, to, links, Game.West{}, ok), side_one(qs, x, y, rot, item, to, links, Game.South{}, ok)))))

def snug_four(t: B.Tile, +places: +List<B.Tile>, ok: M.Yes(B.apart(places))) -> Snug(B.block_of(t), 4n, ways(B.near(places, 0n, t))):
  match t:
    case B.Tile{b, +x, +y, +rot, +item, +to, +links}:
      match b:
        case B.Smelter{}:
          Unit{}
        case B.Node{}:
          Unit{}
        case B.Conveyor{}:
          Unit{}
        case B.Titanium{}:
          Unit{}
        case B.Armored{}:
          Unit{}
        case B.Plastanium{}:
          Unit{}
        case B.Junction{}:
          Unit{}
        case B.Bridge{}:
          Unit{}
        case B.Phase{}:
          Unit{}
        case B.Sorter{}:
          Unit{}
        case B.Inverted{}:
          Unit{}
        case B.Router{}:
          Unit{}
        case B.Distributor{}:
          Unit{}
        case B.Overflow{}:
          Unit{}
        case B.Underflow{}:
          Unit{}
        case B.Unloader{}:
          four_near(places, x, y, rot, item, to, links, ok)
        case B.Driver{}:
          Unit{}
        case B.Void{}:
          Unit{}

def tight_four(ps: +List<B.Tile>, +places: +List<B.Tile>, +ok: M.Yes(B.apart(places))) -> Tight(4n, ps, places):
  match ps:
    case Nil{}:
      Unit{}
    case Con{+t, rest}:
      (snug_four(t, places, ok), tight_four(rest, places, ok))

def tight_apart(s: B.Site, ok: M.Yes(B.apart(B.places_of(s)))) -> TightSite(4n, s):
  match s:
    case B.Site{+places, feeds, nodes, own}:
      tight_four(places, places, ok)

# ---- The room of Blocks is enough ----

def mul_split(j: Nat, +a: Nat, +b: Nat, +c: Nat, +le: I.covers(Nat.add(a, b), c)) -> I.covers(Nat.add(Nat.mul(j, a), Nat.mul(j, b)), Nat.mul(j, c)):
  match j:
    case 0n:
      Unit{}
    case 1n++i:
      lin1([a, b, c, Nat.mul(i, a), Nat.mul(i, b), Nat.mul(i, c)], P{P{V{0n}, V{1n}}, P{V{3n}, V{4n}}}, P{V{2n}, V{5n}},
        P{P{V{0n}, V{3n}}, P{V{1n}, V{4n}}}, P{V{2n}, V{5n}}, {==},
        I.combine(Nat.add(a, b), c, Nat.add(Nat.mul(i, a), Nat.mul(i, b)), Nat.mul(i, c), le, mul_split(i, a, b, c, le)))

# What a block may take in Blocks.room.
def share(+n: Nat) -> Nat:
  Nat.add(4096n, Nat.mul(32n, n))

def Ample(+n: Nat, +l: Nat) -> Data:
  I.covers(Nat.add(Nat.add(cell_room(n, l), n), 2n), share(n))

# All of the room but the first 4096.
def tail_room(+n: Nat, +c: Nat, +feed: Nat) -> Nat:
  Nat.add(Nat.add(Nat.mul(32n, n), c), feed)

def need_any(+n: Nat, +a: Nat, +b: Nat, +c: Nat, x: I.covers(Nat.add(Nat.add(a, b), 2n), c)) ->
    I.covers(Nat.add(Nat.mul(n, 1n+a), Nat.mul(n, 1n+b)), Nat.mul(n, c)):
  mul_split(n, 1n+a, 1n+b, c,
    lin1([a, b, c], P{P{V{0n}, V{1n}}, K{2n}}, V{2n}, P{P{K{1n}, V{0n}}, P{K{1n}, V{1n}}}, V{2n}, {==}, x))

def need_sum(+a: Nat, +b: Nat, +c: Nat, +feed: Nat, +n: Nat, x: I.covers(Nat.add(a, b), c)) ->
    I.covers(Nat.add(a, Nat.add(b, Nat.add(feed, 25n))), Nat.add(4096n, tail_room(n, c, feed))):
  lin1([a, b, c, feed, n], P{V{0n}, V{1n}}, V{2n}, P{V{0n}, P{V{1n}, P{V{3n}, K{25n}}}},
    P{K{4096n}, P{P{T{32n, V{4n}}, V{2n}}, V{3n}}}, {==}, x)

def need_room(+n: Nat, +l: Nat, +feed: Nat, x: Ample(n, l)) ->
    I.covers(Nat.add(Nat.mul(n, 1n+cell_room(n, l)), Nat.add(Nat.mul(n, 1n+n), Nat.add(feed, 25n))), Nat.add(4096n, tail_room(n, Nat.mul(n, share(n)), feed))):
  need_sum(Nat.mul(n, 1n+cell_room(n, l)), Nat.mul(n, 1n+n), Nat.mul(n, share(n)), feed, n, need_any(n, cell_room(n, l), n, share(n), x))

def roomy_four(+n: Nat) -> Ample(n, 4n):
  lin([n], P{P{P{P{T{4n, V{0n}}, T{4n, P{K{6n}, P{V{0n}, K{4n}}}}}, K{1500n}}, V{0n}}, K{2n}},
    P{K{4096n}, T{32n, V{0n}}}, {==})

def scale(k: Nat, +a: Nat, +b: Nat, +x: I.covers(a, b)) -> I.covers(Nat.mul(k, a), Nat.mul(k, b)):
  match k:
    case 0n:
      Unit{}
    case 1n++j:
      I.combine(a, b, Nat.mul(j, a), Nat.mul(j, b), x, scale(j, a, b, x))

# Up to 40 blocks have room however they lie.
def roomy_small(+n: Nat, le: I.covers(n, 40n)) -> Ample(n, n):
  +le2 = {le : I.covers(n, 40n)}
  lin1([n, Nat.mul(n, 6n+Nat.add(n, n))], P{V{1n}, T{13n, V{0n}}}, P{T{40n, P{K{6n}, P{V{0n}, K{40n}}}}, T{13n, K{40n}}},
    P{P{P{P{T{4n, V{0n}}, V{1n}}, K{1500n}}, V{0n}}, K{2n}},
    P{K{4096n}, T{32n, V{0n}}}, {==},
    I.combine(Nat.mul(n, 6n+Nat.add(n, n)), Nat.mul(40n, 6n+Nat.add(n, 40n)), Nat.mul(13n, n), 520n,
      Rep.le_trans(Nat.mul(n, 6n+Nat.add(n, n)), Nat.mul(40n, 6n+Nat.add(n, n)), Nat.mul(40n, 6n+Nat.add(n, 40n)),
        mul_grow(n, 40n, 6n+Nat.add(n, n), le2),
        lin1([n], T{40n, V{0n}}, T{40n, K{40n}}, T{40n, P{K{6n}, P{V{0n}, V{0n}}}},
          T{40n, P{K{6n}, P{V{0n}, K{40n}}}}, {==},
          scale(40n, n, 40n, le2))),
      scale(13n, n, 40n, le2)))

def spare_tail(+parts: +List<B.Part>, +feeds: +List<B.Feed>, +z: Nat,
  x: I.covers(z, tail_room(List.length(&2, B.Part, parts), Nat.mul(List.length(&2, B.Part, parts), share(List.length(&2, B.Part, parts))), B.feed_room(feeds)))) -> I.covers(Nat.add(4096n, z), B.spare(B.Plant{parts, feeds})):
  x

def fits_spare(+m: B.Plant, +s: B.State, x: I.covers(M.blen(B.state_bits(s)), B.spare(m))) -> M.Yes(B.fits(B.Live{m, s})):
  A.le_of_covers(M.blen(B.state_bits(s)), B.room(m),
    Rep.le_trans(M.blen(B.state_bits(s)), B.spare(m), B.room(m), x,
      lin([B.spare(m)], V{0n}, P{K{6n}, V{0n}}, {==})))

def need_total(+n: Nat, +l: Nat, +feed: Nat, +b: Nat, h: I.covers(b, need(n, l, feed)), r: Ample(n, l)) ->
    I.covers(b, Nat.add(4096n, tail_room(n, Nat.mul(n, share(n)), feed))):
  Rep.le_trans(b, Nat.add(Nat.mul(n, 1n+cell_room(n, l)), Nat.add(Nat.mul(n, 1n+n), Nat.add(feed, 25n))),
    Nat.add(4096n, tail_room(n, Nat.mul(n, share(n)), feed)), h, need_room(n, l, feed, r))

def spare_full(+parts: +List<B.Part>, +feeds: +List<B.Feed>) ->
    I.covers(Nat.add(4096n, tail_room(List.length(&2, B.Part, parts), Nat.mul(List.length(&2, B.Part, parts), share(List.length(&2, B.Part, parts))), B.feed_room(feeds))),
      B.spare(B.Plant{parts, feeds})):
  spare_tail(parts, feeds, tail_room(List.length(&2, B.Part, parts), Nat.mul(List.length(&2, B.Part, parts), share(List.length(&2, B.Part, parts))), B.feed_room(feeds)),
    Rep.le_refl(tail_room(List.length(&2, B.Part, parts), Nat.mul(List.length(&2, B.Part, parts), share(List.length(&2, B.Part, parts))), B.feed_room(feeds))))

def spare_kept(+parts: +List<B.Part>, +feeds: +List<B.Feed>, +l: Nat, +b: Nat, h: I.covers(b, need(List.length(&2, B.Part, parts), l, B.feed_room(feeds))),
  r: Ample(List.length(&2, B.Part, parts), l)) -> I.covers(b, B.spare(B.Plant{parts, feeds})):
  Rep.le_trans(b,
    Nat.add(4096n, tail_room(List.length(&2, B.Part, parts), Nat.mul(List.length(&2, B.Part, parts), share(List.length(&2, B.Part, parts))), B.feed_room(feeds))),
    B.spare(B.Plant{parts, feeds}), need_total(List.length(&2, B.Part, parts), l, B.feed_room(feeds), b, h, r), spare_full(parts, feeds))

def fits_kept(x: B.Live, +l: Nat, +n: Nat, o: Kept(l, x), e: {n == blocks_of(B.live_plant(x)) : Nat}, r: Ample(n, l)) -> M.Yes(B.fits(x)):
  match x:
    case B.Live{m, +s}:
      match m:
        case B.Plant{+parts, +feeds}:
          (k, h) = o
          fits_spare(B.Plant{parts, feeds}, s,
            spare_kept(parts, feeds, l, M.blen(B.state_bits(s)), fit_state(s, List.length(&2, B.Part, parts), l, B.feed_room(feeds), h),
              (%e : Ample(_, l); r)))

def blocks_step(+x: B.Live) -> {blocks_of(B.live_plant(x)) == blocks_of(B.live_plant(B.step(x))) : Nat}:
  Equal.cong(B.Plant, Nat, m => blocks_of(m), B.live_plant(x), B.live_plant(B.step(x)),
    Equal.sym(B.Plant, B.live_plant(B.step(x)), B.live_plant(x), B.step_plant(x)))

def calm_kept(k: Nat, +x: B.Live, +l: Nat, +n: Nat, +o: Kept(l, x), +e: {n == blocks_of(B.live_plant(x)) : Nat}, +r: Ample(n, l)) ->
    M.Yes(B.calm(k, x)):
  match k:
    case 0n:
      fits_kept(x, l, n, o, e, r)
    case 1n+p:
      yes_and(B.fits(x), B.calm(p, B.step(x)), fits_kept(x, l, n, o, e, r), calm_kept(p, B.step(x), l, n, step_ok(x, l, o),
        Equal.trans(Nat, n, blocks_of(B.live_plant(x)), blocks_of(B.live_plant(B.step(x))), e, blocks_step(x)), r))

# A placed design never outgrows the room of Blocks, under both timings and every luck.
def calm_placed(+n: Nat, +j: B.Job, ok: M.Yes(B.placed(B.design_of(j)))) -> M.Yes(B.calm(n, B.init(j))):
  calm_kept(n, B.init(j), 4n, blocks_of(B.live_plant(B.init(j))),
    init_ok(j, 4n, tight_apart(B.site(B.design_of(j)),
      M.right(B.all_modelled(B.tiles_of(B.design_of(j))), B.apart(B.places_of(B.site(B.design_of(j)))), ok))), {==},
    roomy_four(blocks_of(B.live_plant(B.init(j)))))

def plant_size(s: B.Site, timing: M.Timing, luck: B.Luck) -> {blocks_of(B.plant_of(s, timing, luck)) == size_of(s) : Nat}:
  match s:
    case B.Site{+places, feeds, +nodes, +own}:
      match luck:
        case B.Luck{+orders, used}:
          all_len(places, timing, nodes, own, orders)

def blocks_wide(+j: B.Job) -> {blocks_of(B.live_plant(B.init(j))) == wide(j) : Nat}:
  match j:
    case B.Job{+d, +timing, +luck}:
      plant_size(B.site(d), timing, luck)

# Nor does any other with at most 40 blocks in its site.
def calm_small(+n: Nat, +j: B.Job, le: I.covers(wide(j), 40n)) -> M.Yes(B.calm(n, B.init(j))):
  calm_kept(n, B.init(j), wide(j), wide(j), init_ok(j, wide(j), tight_site(B.site(B.design_of(j)))),
    Equal.sym(Nat, blocks_of(B.live_plant(B.init(j))), wide(j), blocks_wide(j)), roomy_small(wide(j), le))

# So decide_all's third answer never comes for a design that can be placed.
def never_wild(+d: B.Design, +ok: M.Yes(B.placed(d))) -> B.Wild(d) -> Empty:
  wild => wild(+n => calm_placed(n, B.job(d), ok))

# ---- The machine of the law: the blocks update in any order they may have been built ----

def low(-a: Nat, +b: Nat, x: I.covers(1n+a, b)) -> I.covers(1n, b):
  match b:
    case 0n:
      x
    case 1n+c:
      Unit{}

# What occurs in a list whose entries are below n is below n.
def seen_at(same: Bool, +x: Nat, +j: Nat, -c: Nat, -n: Nat, e: {Nat.is_eq(x, j) == same : Bool}, lt: I.covers(1n+x, n),
  o: I.covers(1n, Nat.add(M.ones(same), c)), more: I.covers(1n, c) -> I.covers(1n+j, n)) -> I.covers(1n+j, n):
  match same:
    case True{}:
      %A.eq_of_is_eq(x, j, e) : I.covers(1n+_, n)
      lt
    case False{}:
      more(o)

def seen_below(xs: +List<Nat>, +n: Nat, +j: Nat, l: M.Listed(n, xs), o: I.covers(1n, L.count(xs, j))) -> I.covers(1n+j, n):
  match xs:
    case Nil{}:
      Empty.absurd(I.covers(1n+j, n), o)
    case Con{+x, +rest}:
      (lt, more) = l
      seen_at(Nat.is_eq(x, j), x, j, L.count(rest, j), n, {==}, lt, o, y => seen_below(rest, n, j, more, y))

# Each entry of xs occurs in ys.
def In(xs: +List<Nat>, +ys: +List<Nat>) -> Data:
  match xs:
    case Nil{}:
      Unit
    case Con{x, r}:
      M.Both(I.covers(1n, L.count(ys, x)), In(r, ys))

def in_more(xs: +List<Nat>, +ys: +List<Nat>, +y: Nat, o: In(xs, ys)) -> In(xs, y <> ys):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, r}:
      (a, b) = o
      (Rep.le_trans(1n, L.count(ys, x), Nat.add(M.ones(Nat.is_eq(y, x)), L.count(ys, x)), a,
        lin([M.ones(Nat.is_eq(y, x)), L.count(ys, x)], V{1n}, P{V{0n}, V{1n}}, {==})), in_more(r, ys, y, b))

def in_self(xs: +List<Nat>) -> In(xs, xs):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      ((%Equal.sym(Bool, Nat.is_eq(x, x), True{}, A.is_eq_refl(x)) : I.covers(1n, Nat.add(M.ones(_), L.count(r, x))); Unit{}),
        in_more(r, r, x, in_self(r)))

def in_listed(xs: +List<Nat>, +all: +List<Nat>, +ys: +List<Nat>, +n: Nat, o: In(xs, all), +w: M.Yes(L.within(xs, all, ys)),
  +l: M.Listed(n, ys)) -> M.Listed(n, xs):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, +rest}:
      (a, b) = o
      (seen_below(ys, n, x, l,
          (%A.eq_of_is_eq(L.count(all, x), L.count(ys, x), M.left(Nat.is_eq(L.count(all, x), L.count(ys, x)), L.within(rest, all, ys), w)) :
            I.covers(1n, _); a)),
        in_listed(rest, all, ys, n, b, M.right(Nat.is_eq(L.count(all, x), L.count(ys, x)), L.within(rest, all, ys), w), l))

# What occurs in xs occurs as often in ys.
def alike_at(same: Bool, +x: Nat, +j: Nat, +all: +List<Nat>, +ys: +List<Nat>, -c: Nat, e: {Nat.is_eq(x, j) == same : Bool},
  h: {L.count(all, x) == L.count(ys, x) : Nat}, o: I.covers(1n, Nat.add(M.ones(same), c)),
  more: I.covers(1n, c) -> {L.count(all, j) == L.count(ys, j) : Nat}) -> {L.count(all, j) == L.count(ys, j) : Nat}:
  match same:
    case True{}:
      %A.eq_of_is_eq(x, j, e) : {L.count(all, _) == L.count(ys, _) : Nat}
      h
    case False{}:
      more(o)

def alike(xs: +List<Nat>, +all: +List<Nat>, +ys: +List<Nat>, +j: Nat, +w: M.Yes(L.within(xs, all, ys)), o: I.covers(1n, L.count(xs, j))) ->
    {L.count(all, j) == L.count(ys, j) : Nat}:
  match xs:
    case Nil{}:
      Empty.absurd({L.count(all, j) == L.count(ys, j) : Nat}, o)
    case Con{+x, +rest}:
      alike_at(Nat.is_eq(x, j), x, j, all, ys, L.count(rest, j), {==},
        A.eq_of_is_eq(L.count(all, x), L.count(ys, x), M.left(Nat.is_eq(L.count(all, x), L.count(ys, x)), L.within(rest, all, ys), w)), o,
        y => alike(rest, all, ys, j, M.right(Nat.is_eq(L.count(all, x), L.count(ys, x)), L.within(rest, all, ys), w), y))

# The filed order has each block once.
def not_same(+k: Nat, +j: Nat, lt: I.covers(1n+j, k)) -> {Nat.is_eq(k, j) == False{} : Bool}:
  match k j:
    case 0n _:
      Empty.absurd({Nat.is_eq(0n, j) == False{} : Bool}, lt)
    case 1n+p 0n:
      {==}
    case 1n+p 1n+q:
      not_same(p, q, lt)

def none_cons(yes: Bool, +k: Nat, +ks: +List<Nat>, +j: Nat, e: {Nat.is_eq(k, j) == False{} : Bool}, o: {L.count(ks, j) == 0n : Nat}) ->
    {L.count(B.cons_nat(yes, k, ks), j) == 0n : Nat}:
  match yes:
    case True{}:
      %Equal.sym(Bool, Nat.is_eq(k, j), False{}, e) : {Nat.add(M.ones(_), L.count(ks, j)) == 0n : Nat}
      o
    case False{}:
      o

def none_low(ps: +List<B.Tile>, +k: Nat, +j: Nat, +lt: I.covers(1n+j, k)) -> {L.count(B.order(ps, k), j) == 0n : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{t, +rest}:
      none_cons(B.updates(B.block_of(t)), k, B.order(rest, 1n+k), j, not_same(k, j, lt), none_low(rest, 1n+k, j, I.grow(1n+j, k, lt)))

def once_same(same: Bool, +k: Nat, +j: Nat, -c: Nat, e: {Nat.is_eq(k, j) == same : Bool}, z: {k == j : Nat} -> {c == 0n : Nat}, le: I.covers(c, 1n)) ->
    I.covers(Nat.add(M.ones(same), c), 1n):
  match same:
    case True{}:
      %Equal.sym(Nat, c, 0n, z(A.eq_of_is_eq(k, j, e))) : I.covers(1n+_, 1n)
      Unit{}
    case False{}:
      le

def once_cons(yes: Bool, +k: Nat, +ks: +List<Nat>, +j: Nat, z: {k == j : Nat} -> {L.count(ks, j) == 0n : Nat}, le: I.covers(L.count(ks, j), 1n)) ->
    I.covers(L.count(B.cons_nat(yes, k, ks), j), 1n):
  match yes:
    case True{}:
      once_same(Nat.is_eq(k, j), k, j, L.count(ks, j), {==}, z, le)
    case False{}:
      le

def low_of(+k: Nat, -j: Nat, +rest: +List<B.Tile>, e: {k == j : Nat}) -> {L.count(B.order(rest, 1n+k), j) == 0n : Nat}:
  %e : {L.count(B.order(rest, 1n+k), _) == 0n : Nat}
  none_low(rest, 1n+k, k, Rep.le_refl(1n+k))

def once(ps: +List<B.Tile>, +k: Nat, +j: Nat) -> I.covers(L.count(B.order(ps, k), j), 1n):
  match ps:
    case Nil{}:
      Unit{}
    case Con{t, +rest}:
      once_cons(B.updates(B.block_of(t)), k, B.order(rest, 1n+k), j, e => low_of(k, j, rest, e), once(rest, 1n+k, j))

def once_in(+c: Nat, -d: Nat, same: I.covers(1n, c) -> {c == d : Nat}, le: I.covers(d, 1n)) -> I.covers(c, 1n):
  match c:
    case 0n:
      Unit{}
    case 1n+p:
      %Equal.sym(Nat, 1n+p, d, same(Unit{})) : I.covers(_, 1n)
      le

# So a list with the same counts is no longer than the site.
def total(k: Nat, +xs: +List<Nat>) -> Nat:
  match k:
    case 0n:
      0n
    case 1n++j:
      Nat.add(L.count(xs, j), total(j, xs))

def total_more(k: Nat, +x: Nat, +xs: +List<Nat>) -> I.covers(total(k, xs), total(k, x <> xs)):
  match k:
    case 0n:
      Unit{}
    case 1n++j:
      I.combine(L.count(xs, j), Nat.add(M.ones(Nat.is_eq(x, j)), L.count(xs, j)), total(j, xs), total(j, x <> xs),
        lin([M.ones(Nat.is_eq(x, j)), L.count(xs, j)], V{1n}, P{V{0n}, V{1n}}, {==}), total_more(j, x, xs))

def before_or(+x: Nat, +j: Nat, lt: I.covers(1n+x, 1n+j), ne: {Nat.is_eq(x, j) == False{} : Bool}) -> I.covers(1n+x, j):
  match x j:
    case 0n 0n:
      Empty.absurd(I.covers(1n, 0n), A.true_false(ne))
    case 0n 1n+q:
      Unit{}
    case 1n+p 0n:
      lt
    case 1n+p 1n+q:
      before_or(p, q, lt, ne)

def total_at(same: Bool, +x: Nat, +j: Nat, +c: Nat, +t: Nat, +u: Nat, +e: {Nat.is_eq(x, j) == same : Bool}, lt: I.covers(1n+x, 1n+j),
  grown: I.covers(t, u), more: I.covers(1n+x, j) -> I.covers(1n+t, u)) -> I.covers(1n+Nat.add(c, t), Nat.add(Nat.add(M.ones(same), c), u)):
  match same:
    case True{}:
      I.combine(c, c, t, u, Rep.le_refl(c), grown)
    case False{}:
      lin1([c, t, u], P{K{1n}, V{1n}}, V{2n}, P{K{1n}, P{V{0n}, V{1n}}}, P{V{0n}, V{2n}}, {==},
        more(before_or(x, j, lt, e)))

def total_cons(k: Nat, +x: Nat, +xs: +List<Nat>, +lt: I.covers(1n+x, k)) -> I.covers(1n+total(k, xs), total(k, x <> xs)):
  match k:
    case 0n:
      lt
    case 1n++j:
      total_at(Nat.is_eq(x, j), x, j, L.count(xs, j), total(j, xs), total(j, x <> xs), {==}, lt, total_more(j, x, xs), y => total_cons(j, x, xs, y))

def len_total(xs: +List<Nat>, +n: Nat, l: M.Listed(n, xs)) -> I.covers(M.len(xs), total(n, xs)):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      (lt, more) = l
      Rep.le_trans(1n+M.len(r), 1n+total(n, r), total(n, x <> r), len_total(r, n, more), total_cons(n, x, r, lt))

def total_max(k: Nat, +ks: +List<Nat>, +ps: +List<B.Tile>, +w: M.Yes(L.within(ks, ks, B.order(ps, 0n)))) -> I.covers(total(k, ks), k):
  match k:
    case 0n:
      Unit{}
    case 1n++j:
      I.combine(L.count(ks, j), 1n, total(j, ks), j,
        once_in(L.count(ks, j), L.count(B.order(ps, 0n), j), y => alike(ks, ks, B.order(ps, 0n), j, w, y), once(ps, 0n, j)), total_max(j, ks, ps, w))

def built_listed(+ks: +List<Nat>, +ps: +List<B.Tile>, w: M.Yes(L.within(ks, ks, B.order(ps, 0n)))) -> M.Listed(B.tlen(ps), ks):
  in_listed(ks, ks, B.order(ps, 0n), B.tlen(ps), in_self(ks), w, order_listed(ps, 0n, B.tlen(ps), Rep.le_refl(B.tlen(ps))))

def built_len(+ks: +List<Nat>, +ps: +List<B.Tile>, +w: M.Yes(L.within(ks, ks, B.order(ps, 0n)))) -> I.covers(M.len(ks), B.tlen(ps)):
  Rep.le_trans(M.len(ks), total(B.tlen(ps), ks), B.tlen(ps), len_total(ks, B.tlen(ps), built_listed(ks, ps, w)), total_max(B.tlen(ps), ks, ps, w))

def start_built(+places: +List<B.Tile>, +feeds: +List<B.Feed>, +orders: +List<B.Row>, +used: +List<B.Row>, +fault: Bool, +l: Nat,
  x: Tight(l, places, places), +ks: +List<Nat>, +w: M.Yes(L.within(ks, ks, B.order(places, 0n)))) ->
    StateOk(B.tlen(places), l, B.feed_room(feeds), B.State{B.cells(places, 0n, places, orders, used), ks,
      B.zeros(feeds), 0n, False{}, fault}):
  +n = {B.tlen(places) : Nat}
  +cs = {B.cells(places, 0n, places, orders, used) : +List<B.Cell>}
  +light = {cells_light(places, 0n, places, orders, used) : {tired(cs) == 0n : Nat}}
  +room = {I.combine(naps(cs), 0n, M.len(ks), n,
    (%light : I.covers(naps(cs), _); naps_tired(cs)), built_len(ks, places, w)) :
      I.covers(Nat.add(naps(cs), M.len(ks)), n)}
  +good = {cells_good(places, 0n, places, orders, used, l, x) : Good(n, n, l, cs)}
  ((good, (Unit{}, (built_listed(ks, places, w), (room,
      tank_ok(0n, 0n, naps(cs), M.len(ks), tired(cs), n, room, tired_le(n, cs, n, l, good)))))),
    (zeros_cost(feeds), Unit{}))

def built_ok(s: B.Site, luck: B.Luck, timing: M.Timing, +fault: Bool, +l: Nat, k: SiteOk(s), x: TightSite(l, s),
  +ks: +List<Nat>, +w: M.Yes(L.within(ks, ks, L.filed_order(B.Live{B.plant_of(s, timing, luck), B.start(s, luck, fault)})))) ->
    Kept(l, L.reorder(B.Live{B.plant_of(s, timing, luck), B.start(s, luck, fault)}, ks)):
  match s:
    case B.Site{+places, +feeds, +nodes, +own}:
      match luck:
        case B.Luck{+orders, +used}:
          +tm = timing
          +e = {Equal.sym(Nat, List.length(&2, B.Part, all_parts(places, tm, nodes, own, orders)), B.tlen(places),
            all_len(places, tm, nodes, own, orders)) :
            {B.tlen(places) == List.length(&2, B.Part, all_parts(places, tm, nodes, own, orders)) : Nat}}
          (((%e : Parts(_, all_parts(places, tm, nodes, own, orders));
              trays_ok(B.has_tray(places), B.parts(places, 0n, places, tm, B.power(places, nodes, own), orders), places, orders,
                parts_ok(places, 0n, places, tm, B.power(places, nodes, own), orders))),
              (%e : Feeds(_, feeds); k)),
            (%e : StateOk(_, l, B.feed_room(feeds), B.State{B.cells(places, 0n, places, orders, used), ks,
                B.zeros(feeds), 0n, False{}, fault});
              start_built(places, feeds, orders, used, fault, l, x, ks, w)))

def begin_ok(o: L.Order, +j: B.Job, +l: Nat, x: TightSite(l, B.site(B.design_of(j))), ok: M.Yes(L.is_order(o, j))) -> Kept(l, L.start(o, j)):
  match o:
    case L.Filed{}:
      init_ok(j, l, x)
    case L.Built{+ks}:
      match j:
        case B.Job{+d, +timing, +luck}:
          +order = {L.filed_order(B.init(B.Job{d, timing, luck})) : +List<Nat>}
          built_ok(B.site(d), luck, timing, Bool.not(B.placed(d)) || B.dock_short(B.site(d), luck), l, site_ok(d), x, ks,
            M.left(L.within(ks, ks, order), L.within(order, order, ks), ok))

def reorder_plant(x: B.Live, ks: +List<Nat>) -> {B.live_plant(L.reorder(x, ks)) == B.live_plant(x) : B.Plant}:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      {==}

def begin_plant(o: L.Order, +j: B.Job) -> {B.live_plant(L.start(o, j)) == B.compile(j) : B.Plant}:
  match o:
    case L.Filed{}:
      {==}
    case L.Built{ks}:
      reorder_plant(B.init(j), ks)

def begin_cycle(+o: L.Order, +j: B.Job, ok: M.Yes(L.is_order(o, j))) -> Rep.cycle(~B.Live, ~B.step, L.start(o, j)):
  Rep.first_repeat(~B.Live, ~B.step, ~B.same_live, ~(x => y => +e => B.live_sound(x, y, e)),
    ~(+x => y => e => B.live_complete(x, y, e)), ~B.Job, ~B.code, ~(+j => +x => Safe(j, x)), ~(+j => bound(j)),
    ~(+j => +x => ok => safe_step(j, x, ok)), ~(+j => +x => ok => coded(j, x, ok)),
    ~(+j => +x => +y => a => b => e => code_inj(j, x, y, a, b, e)), ~(+j => bits(j)),
    ~(+j => Rep.le_refl(bound(j))), j, L.start(o, j),
    (begin_plant(o, j), begin_ok(o, j, wide(j), tight_site(B.site(B.design_of(j))), ok)))

# ---- The three questions of the law, decided ----

# Silicon, coal and sand of one job, in any order the blocks may have been built.
def decide_serves(+o: L.Order, +j: B.Job, +q: Rate.Request, +n: Nat, ok: M.Yes(L.is_order(o, j))) ->
    L.serves(L.start(o, j), q, n) | (L.serves(L.start(o, j), q, n) -> Empty):
  Service.decide_from(~B.Live, ~B.step, ~B.silicon, ~B.coal, ~B.sand, ~B.beat, ~B.beats, q, L.start(o, j), n, begin_cycle(o, j, ok))

def silicon_alone(+x: B.Live, +q: Rate.Request, +n: Nat) -> Type:
  Service.serves(~B.Live, ~B.step, ~B.silicon, ~(x => T.nought(~B.Live, x)), ~(x => T.nought(~B.Live, x)),
    Rate.Request{T.wanted_of(q), T.idle(), T.idle()}, x, n)

def silicon_beat(x: B.Live) -> Service.Tally<B.Live>:
  +y = x
  Service.Tally{B.silicon(y), 0n, 0n, B.step(y)}

def silicon_beats(+x: B.Live) -> {silicon_beat(x) == Service.Tally{B.silicon(x), T.nought(~B.Live, x), T.nought(~B.Live, x), B.step(x)} : Service.Tally<B.Live>}:
  {==}

def alone_from(+x: B.Live, +q: Rate.Request, +n: Nat, v: silicon_alone(x, q, n) | (silicon_alone(x, q, n) -> Empty)) ->
    L.delivers(x, q, n) | (L.delivers(x, q, n) -> Empty):
  match v:
    case Inl{yes}:
      (made, rest) = yes
      Inl{made}
    case Inr{no}:
      Inr{b => no((b, (T.draws_nothing(~B.Live, ~B.step, Rate.per_tick(T.idle()), x, n),
        T.draws_nothing(~B.Live, ~B.step, Rate.per_tick(T.idle()), x, n))))}

# Silicon alone, as L.keeps asks for it.
def decide_delivers(+o: L.Order, +j: B.Job, +q: Rate.Request, +n: Nat, ok: M.Yes(L.is_order(o, j))) ->
    L.delivers(L.start(o, j), q, n) | (L.delivers(L.start(o, j), q, n) -> Empty):
  alone_from(L.start(o, j), q, n, Service.decide_from(~B.Live, ~B.step, ~B.silicon, ~(x => T.nought(~B.Live, x)), ~(x => T.nought(~B.Live, x)),
    ~silicon_beat, ~(+x => silicon_beats(x)), Rate.Request{T.wanted_of(q), T.idle(), T.idle()}, L.start(o, j), n, begin_cycle(o, j, ok)))

# The smelters' work, with a bounded number of ticks lost.
def decide_busy(+o: L.Order, +j: B.Job, +q: Rate.Request, +n: Nat, ok: M.Yes(L.is_order(o, j))) ->
    L.busy(L.start(o, j), q, n) | (L.busy(L.start(o, j), q, n) -> Empty):
  T.busy_on_decide(~B.Live, ~B.step, ~L.dial, L.start(o, j), q, n, begin_cycle(o, j, ok))

# ---- What a router finds is the item it holds ----

def Same(+item: M.Item, i: Maybe<&2, M.Item>) -> Data:
  match i:
    case None{}:
      Unit
    case Some{x}:
      {x == item : M.Item}

def SameFound(+item: M.Item, o: Maybe<&2, B.Found>) -> Data:
  match o:
    case None{}:
      Unit
    case Some{B.Found{k, to, dir, i}}:
      {i == item : M.Item}

def first_same(-item: M.Item, a: Bool, b: Bool, c: Bool, x: M.Yes(a) -> {M.Sand{} == item : M.Item}, y: M.Yes(b) -> {M.Coal{} == item : M.Item},
  z: M.Yes(c) -> {M.Silicon{} == item : M.Item}) -> Same(item, B.first3(a, b, c)):
  match a b c:
    case True{} b c:
      x({==})
    case False{} True{} c:
      y({==})
    case False{} False{} True{}:
      z({==})
    case False{} False{} False{}:
      Unit{}

def never(ok: Bool, -a: M.Item, -b: M.Item, e: M.Yes(ok && False{})) -> {a == b : M.Item}:
  Empty.absurd({a == b : M.Item}, M.clash(M.right(ok, False{}, e)))

def wants_same(+parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, item: M.Item, +skip: Maybe<&2, Nat>, way: B.Way) ->
    Same(item, B.wants(parts, cells, f, B.only(item, skip), way)):
  match item:
    case M.Sand{}:
      match way:
        case B.Way{+to, +dir}:
          +ok = {B.bit(B.all_sides(), dir) && Bool.not(B.skipped(skip, to)) : Bool}
          first_same(M.Sand{},
            ok && (True{} && ask(3n, parts, cells, Some{to}, dir, f, M.Sand{})),
            ok && (False{} && ask(3n, parts, cells, Some{to}, dir, f, M.Coal{})),
            ok && (False{} && ask(3n, parts, cells, Some{to}, dir, f, M.Silicon{})),
            e => {==}, e => never(ok, M.Coal{}, M.Sand{}, e), e => never(ok, M.Silicon{}, M.Sand{}, e))
    case M.Coal{}:
      match way:
        case B.Way{+to, +dir}:
          +ok = {B.bit(B.all_sides(), dir) && Bool.not(B.skipped(skip, to)) : Bool}
          first_same(M.Coal{},
            ok && (False{} && ask(3n, parts, cells, Some{to}, dir, f, M.Sand{})),
            ok && (True{} && ask(3n, parts, cells, Some{to}, dir, f, M.Coal{})),
            ok && (False{} && ask(3n, parts, cells, Some{to}, dir, f, M.Silicon{})),
            e => never(ok, M.Sand{}, M.Coal{}, e), e => {==}, e => never(ok, M.Silicon{}, M.Coal{}, e))
    case M.Silicon{}:
      match way:
        case B.Way{+to, +dir}:
          +ok = {B.bit(B.all_sides(), dir) && Bool.not(B.skipped(skip, to)) : Bool}
          first_same(M.Silicon{},
            ok && (False{} && ask(3n, parts, cells, Some{to}, dir, f, M.Sand{})),
            ok && (False{} && ask(3n, parts, cells, Some{to}, dir, f, M.Coal{})),
            ok && (True{} && ask(3n, parts, cells, Some{to}, dir, f, M.Silicon{})),
            e => never(ok, M.Sand{}, M.Silicon{}, e), e => never(ok, M.Coal{}, M.Silicon{}, e), e => {==})

def due_same(on: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +item: M.Item, +skip: Maybe<&2, Nat>, way: B.Way) ->
    Same(item, B.due(on, parts, cells, f, B.only(item, skip), way)):
  match on:
    case True{}:
      wants_same(parts, cells, f, item, skip, way)
    case False{}:
      Unit{}

def found_same(way: B.Way, got: Maybe<&2, M.Item>, -k: Nat, rest: Unit -> Maybe<&2, B.Found>, -item: M.Item, x: Same(item, got),
  y: @u:Unit -> SameFound(item, rest(u))) -> SameFound(item, B.found(got, way, k, rest)):
  match way:
    case B.Way{to, dir}:
      match got:
        case Some{i}:
          x
        case None{}:
          y(Unit{})

def seek_same(ways: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +item: M.Item, +skip: Maybe<&2, Nat>) ->
    SameFound(item, B.seek(ways, k, turn, late, parts, cells, f, B.only(item, skip))):
  match ways:
    case Nil{}:
      Unit{}
    case Con{+way, +rest}:
      found_same(way, B.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts, cells, f, B.only(item, skip), way), k,
        u => B.seek(rest, 1n+k, turn, late, parts, cells, f, B.only(item, skip)), item,
        due_same(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), parts, cells, f, item, skip, way),
        u => seek_same(rest, 1n+k, turn, late, parts, cells, f, item, skip))

def early_same(got: Maybe<&2, B.Found>, ways: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +item: M.Item, +skip: Maybe<&2, Nat>,
  x: SameFound(item, got)) -> SameFound(item, B.or_early(got, ways, turn, parts, cells, f, B.only(item, skip))):
  match got:
    case Some{y}:
      x
    case None{}:
      seek_same(ways, 0n, turn, False{}, parts, cells, f, item, skip)

def takes_it(+parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, -item: M.Item, o: Maybe<&2, B.Found>, x: Takes(parts, cells, f, o),
  e: SameFound(item, o)) -> TakesIt(parts, cells, f, item, o):
  match o:
    case None{}:
      Unit{}
    case Some{B.Found{k, +to, +dir, i}}:
      %e : M.Yes(ask(3n, parts, cells, Some{to}, dir, f, _))
      x

# A router's search finds a block that takes the item it holds.
def scan_it(+ways: +List<B.Way>, +turn: Nat, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +item: M.Item, +skip: Maybe<&2, Nat>) ->
    TakesIt(parts, cells, f, item, B.scan(ways, turn, parts, cells, f, B.only(item, skip))):
  takes_it(parts, cells, f, item, B.scan(ways, turn, parts, cells, f, B.only(item, skip)), scan_takes(ways, turn, parts, cells, f, B.only(item, skip)),
    early_same(B.seek(ways, 0n, turn, True{}, parts, cells, f, B.only(item, skip)), ways, turn, parts, cells, f, item, skip,
      seek_same(ways, 0n, turn, True{}, parts, cells, f, item, skip)))

# Routers and sorters' hubs: the item that leaves is never lost.
def hub_lost(held: Maybe<&2, M.Item>, +from: Nat, +gate: Bool, +age: Nat, +sand: Nat, +coal: Nat, +silicon: Nat,
  +parts: +List<B.Part>, +t: B.Tick, +me: Nat, +near: +List<B.Way>, +w: B.Work) ->
    MovedLost(lost_of(w), B.hub(held, from, gate, age, sand, coal, silicon, parts, t, me, near, w)):
  match held:
    case None{}:
      {==}
    case Some{+i}:
      hub_go_lost(B.scan(near, B.cycle(i, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), B.only(i, B.skip_if(gate, from))),
        parts, t, me, i, from, gate, Nat.min(8n, 1n+age), sand, coal, silicon, w,
        scan_it(near, B.cycle(i, sand, coal, silicon), parts, B.cells_of(w), B.plain(me), i, B.skip_if(gate, from)))

# ---- The replay of the plastanium conveyors ----

# Without plastanium conveyors nothing is replayed.
def no_tray(any: Bool, -places: +List<B.Tile>, -orders: +List<B.Row>, e: M.No(any)) -> M.No(B.short_of(B.docked(any, places, orders))):
  match any:
    case True{}:
      Empty.absurd(M.No(B.short_of(B.docked(True{}, places, orders))), A.true_false(e))
    case False{}:
      {==}

def replay_none(+s: B.Site, +l: B.Luck, e: M.No(B.has_tray(B.places_of(s)))) -> M.No(B.dock_short(s, l)):
  no_tray(B.has_tray(B.places_of(s)), B.places_of(s), B.orders_of(l), e)

def busy_short(n: B.Net, -i: Nat, -b: Bool) -> {B.short_of(B.set_busy(n, i, b)) == B.short_of(n) : Bool}:
  match n:
    case B.Net{docks, busy, short}:
      {==}

def dock_short_same(n: B.Net, -i: Nat, -d: B.Dock) -> {B.short_of(B.set_dock(n, i, d)) == B.short_of(n) : Bool}:
  match n:
    case B.Net{docks, busy, short}:
      {==}

def ran_out(n: B.Net) -> M.Yes(B.short_of(B.ran_short(n))):
  match n:
    case B.Net{docks, busy, short}:
      {==}

def entered_short(changed: Bool, +to: Nat, +d: B.Dock, -ws: +List<B.Way>, -stack: +List<B.Frame>, +net: B.Net) ->
    {B.short_of(B.net_of(B.entered(changed, to, d, ws, stack, net))) == B.short_of(net) : Bool}:
  match changed:
    case False{}:
      {==}
    case True{}:
      Equal.trans(Bool, B.short_of(B.set_busy(B.set_dock(net, to, d), to, True{})), B.short_of(B.set_dock(net, to, d)), B.short_of(net),
        busy_short(B.set_dock(net, to, d), to, True{}), dock_short_same(net, to, d))

def call_short(ok: Bool, +to: Nat, +places: +List<B.Tile>, +rings: +List<B.Ring>, +placed: Nat, +stack: +List<B.Frame>, +net: B.Net) ->
    {B.short_of(B.net_of(B.call_on(ok, to, places, rings, placed, stack, net))) == B.short_of(net) : Bool}:
  match ok:
    case False{}:
      {==}
    case True{}:
      +d = {B.new_dock(places, B.ring_at(rings, to), B.rot_at(places, Some{to}), placed, B.docks_of(net)) : B.Dock}
      entered_short(Bool.not(B.same_docks(d, B.dock_at(B.docks_of(net), Some{to}))), to, d, B.ring_at(rings, to), stack, net)

# A replay that once ran out stays marked.
def walk_short(fuel: Nat, stack: +List<B.Frame>, +places: +List<B.Tile>, +rings: +List<B.Ring>, +placed: Nat, +net: B.Net, +s: M.Yes(B.short_of(net))) ->
    M.Yes(B.short_of(B.walk(fuel, stack, places, rings, placed, net))):
  match fuel:
    case 0n:
      match stack:
        case Nil{}:
          s
        case Con{f, more}:
          ran_out(net)
    case 1n++p:
      match stack:
        case Nil{}:
          s
        case Con{B.Frame{+at, todo}, +more}:
          match todo:
            case Nil{}:
              walk_short(p, more, places, rings, placed, B.set_busy(net, at, False{}),
                Equal.trans(Bool, B.short_of(B.set_busy(net, at, False{})), B.short_of(net), True{}, busy_short(net, at, False{}), s))
            case Con{B.Way{+to, dir}, +rest}:
              +ok = {B.told(to, places, placed, net) : Bool}
              +st = {B.Frame{at, rest} <> more : +List<B.Frame>}
              walk_short(p, B.stack_of(B.call_on(ok, to, places, rings, placed, st, net)), places, rings, placed,
                B.net_of(B.call_on(ok, to, places, rings, placed, st, net)),
                Equal.trans(Bool, B.short_of(B.net_of(B.call_on(ok, to, places, rings, placed, st, net))), B.short_of(net), True{},
                  call_short(ok, to, places, rings, placed, st, net), s))

def lay_short(ps: +List<B.Tile>, +i: Nat, +places: +List<B.Tile>, +rings: +List<B.Ring>, +fuel: Nat, +net: B.Net, s: M.Yes(B.short_of(net))) ->
    M.Yes(B.short_of(B.lay(ps, i, places, rings, fuel, net))):
  match ps:
    case Nil{}:
      s
    case Con{t, +rest}:
      +st = {[B.Frame{i, B.Way{i, Game.East{}} <> B.ring_at(rings, i)}] : +List<B.Frame>}
      lay_short(rest, 1n+i, places, rings, fuel, B.walk(fuel, st, places, rings, 1n+i, net), walk_short(fuel, st, places, rings, 1n+i, net, s))

def walk_done(x: Nat, -places: +List<B.Tile>, -rings: +List<B.Ring>, -placed: Nat, -net: B.Net) -> {B.walk(x, Nil{}, places, rings, placed, net) == net : B.Net}:
  match x:
    case 0n:
      {==}
    case 1n+p:
      {==}

def both_ways(-b: Bool, x: M.Yes(b), y: M.No(b)) -> Empty:
  A.true_false(Equal.trans(Bool, True{}, b, False{}, Equal.sym(Bool, b, True{}, x), y))

# A replay that comes to its end is the whole replay: more steps change nothing.
def walk_more(fuel: Nat, +x: Nat, stack: +List<B.Frame>, +places: +List<B.Tile>, +rings: +List<B.Ring>, +placed: Nat, +net: B.Net,
  s: M.No(B.short_of(B.walk(fuel, stack, places, rings, placed, net)))) ->
    {B.walk(Nat.add(fuel, x), stack, places, rings, placed, net) == B.walk(fuel, stack, places, rings, placed, net) : B.Net}:
  match fuel:
    case 0n:
      match stack:
        case Nil{}:
          walk_done(x, places, rings, placed, net)
        case Con{+f, +more}:
          Empty.absurd({B.walk(x, f <> more, places, rings, placed, net) == B.ran_short(net) : B.Net}, both_ways(B.short_of(B.ran_short(net)), ran_out(net), s))
    case 1n++p:
      match stack:
        case Nil{}:
          {==}
        case Con{B.Frame{+at, todo}, +more}:
          match todo:
            case Nil{}:
              walk_more(p, x, more, places, rings, placed, B.set_busy(net, at, False{}), s)
            case Con{B.Way{+to, dir}, +rest}:
              +ok = {B.told(to, places, placed, net) : Bool}
              +st = {B.Frame{at, rest} <> more : +List<B.Frame>}
              walk_more(p, x, B.stack_of(B.call_on(ok, to, places, rings, placed, st, net)), places, rings, placed,
                B.net_of(B.call_on(ok, to, places, rings, placed, st, net)), s)

def either_short(b: Bool, x: M.Yes(b) -> Empty) -> M.No(b):
  match b:
    case True{}:
      Empty.absurd(M.No(True{}), x({==}))
    case False{}:
      {==}

def lay_more(ps: +List<B.Tile>, +i: Nat, +places: +List<B.Tile>, +rings: +List<B.Ring>, +fuel: Nat, +x: Nat, +net: B.Net,
  +s: M.No(B.short_of(B.lay(ps, i, places, rings, fuel, net)))) ->
    {B.lay(ps, i, places, rings, Nat.add(fuel, x), net) == B.lay(ps, i, places, rings, fuel, net) : B.Net}:
  match ps:
    case Nil{}:
      {==}
    case Con{t, +rest}:
      +st = {[B.Frame{i, B.Way{i, Game.East{}} <> B.ring_at(rings, i)}] : +List<B.Frame>}
      +one = {B.walk(fuel, st, places, rings, 1n+i, net) : B.Net}
      +here = {either_short(B.short_of(one), y => both_ways(B.short_of(B.lay(rest, 1n+i, places, rings, fuel, one)),
        lay_short(rest, 1n+i, places, rings, fuel, one, y), s)) : M.No(B.short_of(one))}
      %Equal.sym(B.Net, B.walk(Nat.add(fuel, x), st, places, rings, 1n+i, net), one, walk_more(fuel, x, st, places, rings, 1n+i, net, here)) :
        {B.lay(rest, 1n+i, places, rings, Nat.add(fuel, x), _) == B.lay(rest, 1n+i, places, rings, fuel, one) : B.Net}
      lay_more(rest, 1n+i, places, rings, fuel, x, one, s)

# The docks of a design with plastanium conveyors, replayed with x more steps per placement.
def replay(+x: Nat, +places: +List<B.Tile>, +orders: +List<B.Row>) -> B.Net:
  B.lay(places, 0n, places, B.rings(places, 0n, places, orders), Nat.add(Nat.mul(64n, 1n+B.tlen(places)), x),
    B.Net{B.hauls(places), B.idle(places), False{}})

def replay_exact(+x: Nat, +places: +List<B.Tile>, +orders: +List<B.Row>, s: M.No(B.short_of(B.docked(True{}, places, orders)))) ->
    {replay(x, places, orders) == B.docked(True{}, places, orders) : B.Net}:
  lay_more(places, 0n, places, B.rings(places, 0n, places, orders), Nat.mul(64n, 1n+B.tlen(places)), x,
    B.Net{B.hauls(places), B.idle(places), False{}}, s)
