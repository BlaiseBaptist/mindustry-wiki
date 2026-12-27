import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./Best.bend as Best
import ./Cycle.bend as C
import ./Machine.bend as M
import ./Rate.bend as R
import ./Runs.bend as Runs
import ./Same.bend as Same
import ./Seed.bend as Seed
import ./Service.bend as V
import ./Supply.bend as Supply

# Best.Seed() for every feed that Supply.Fits allows.
#
# One copy of the 4x2 print, fed coal at cn / (1 + cp) and sand at
# sn / (1 + sp) items per tick, is `live(cn, cp, sn, sp)`. The request
# reduces to one fact about that machine (Core): it makes a / d silicon per
# tick, up to a constant, whenever a / d is at most the coal rate, half the
# sand rate and one craft per 40 ticks.

def boot() -> M.State:
  M.state_of(M.init(Seed.canon_job()))

def live(cn: Nat, cp: Nat, sn: Nat, sp: Nat) -> M.Live:
  M.Live{M.Machine{Seed.canon_parts(), M.Feed{Some{1n}, R.Rate{cn, cp}}, M.Feed{Some{2n}, R.Rate{sn, sp}}}, boot()}

def Core() -> Type:
  @cn:Nat -> @cp:Nat -> @sn:Nat -> @sp:Nat -> @a:Nat -> @d:Nat ->
    Best.Yes(Nat.is_le(Nat.mul(a, 1n+cp), Nat.mul(cn, d))) ->
    Best.Yes(Nat.is_le(Nat.mul(Nat.mul(2n, a), 1n+sp), Nat.mul(sn, d))) ->
    Best.Yes(Nat.is_le(Nat.mul(40n, a), d)) ->
    C.sustained(~M.Live, ~M.step, ~M.silicon, a, d, live(cn, cp, sn, sp))

# The per-tick feed of one of 1 + k copies.
def cpk(+cp: Nat, +k: Nat) -> Nat:
  Nat.add(Nat.add(cp, Nat.mul(Nat.sub(k, 0n), 1n+cp)), Nat.mul(59n, 1n+Nat.add(cp, Nat.mul(Nat.sub(k, 0n), 1n+cp))))

def job_live(+wn: Nat, +wp: Nat, +cn: Nat, +cp: Nat, +sn: Nat, +sp: Nat, +k: Nat) ->
    {M.init(Runs.job(R.Request{R.Rate{wn, wp}, R.Rate{cn, cp}, R.Rate{sn, sp}}, Seed.print(), 1n+k)) ==
     live(cn, cpk(cp, k), sn, cpk(sp, k)) : M.Live}:
  {==}

def den_cpk(+cp: Nat, +k: Nat) -> {1n+cpk(cp, k) == Nat.mul(60n, Nat.mul(1n+k, 1n+cp)) : Nat}:
  %Equal.sym(Nat, Nat.sub(k, 0n), k, Seed.sub_zero(k)) :
    {Nat.mul(60n, Nat.mul(1n+_, 1n+cp)) == Nat.mul(60n, Nat.mul(1n+k, 1n+cp)) : Nat}
  {==}

# x (60 (1 + k) y) = (x y) (60 (1 + k)).
def left_eq(+x: Nat, +y: Nat, +k: Nat) ->
    {Nat.mul(Nat.mul(x, y), Nat.mul(60n, 1n+k)) == Nat.mul(x, Nat.mul(60n, Nat.mul(1n+k, y))) : Nat}:
  Equal.trans(Nat, Nat.mul(Nat.mul(x, y), Nat.mul(60n, 1n+k)), Nat.mul(x, Nat.mul(y, Nat.mul(60n, 1n+k))),
    Nat.mul(x, Nat.mul(60n, Nat.mul(1n+k, y))),
    A.mul_assoc(x, y, Nat.mul(60n, 1n+k)),
    Equal.cong(Nat, Nat, z => Nat.mul(x, z), Nat.mul(y, Nat.mul(60n, 1n+k)), Nat.mul(60n, Nat.mul(1n+k, y)),
      Equal.trans(Nat, Nat.mul(y, Nat.mul(60n, 1n+k)), Nat.mul(Nat.mul(60n, 1n+k), y), Nat.mul(60n, Nat.mul(1n+k, y)),
        A.mul_comm(y, Nat.mul(60n, 1n+k)), A.mul_assoc(60n, 1n+k, y))))

# c ((60 w) (1 + k)) = (c w) (60 (1 + k)).
def right_eq(+c: Nat, +w: Nat, +k: Nat) ->
    {Nat.mul(Nat.mul(c, w), Nat.mul(60n, 1n+k)) == Nat.mul(c, Nat.mul(Nat.mul(60n, w), 1n+k)) : Nat}:
  Equal.trans(Nat, Nat.mul(Nat.mul(c, w), Nat.mul(60n, 1n+k)), Nat.mul(c, Nat.mul(w, Nat.mul(60n, 1n+k))),
    Nat.mul(c, Nat.mul(Nat.mul(60n, w), 1n+k)),
    A.mul_assoc(c, w, Nat.mul(60n, 1n+k)),
    Equal.cong(Nat, Nat, z => Nat.mul(c, z), Nat.mul(w, Nat.mul(60n, 1n+k)), Nat.mul(Nat.mul(60n, w), 1n+k),
      Equal.trans(Nat, Nat.mul(w, Nat.mul(60n, 1n+k)), Nat.mul(Nat.mul(w, 60n), 1n+k), Nat.mul(Nat.mul(60n, w), 1n+k),
        Equal.sym(Nat, Nat.mul(Nat.mul(w, 60n), 1n+k), Nat.mul(w, Nat.mul(60n, 1n+k)), A.mul_assoc(w, 60n, 1n+k)),
        Equal.cong(Nat, Nat, z => Nat.mul(z, 1n+k), Nat.mul(w, 60n), Nat.mul(60n, w), A.mul_comm(w, 60n)))))

def scale_up(+x: Nat, +y: Nat, +c: Nat, +w: Nat, +k: Nat, h: Best.Yes(Nat.is_le(Nat.mul(x, y), Nat.mul(c, w)))) ->
    Best.Yes(Nat.is_le(Nat.mul(x, Nat.mul(60n, Nat.mul(1n+k, y))), Nat.mul(c, Nat.mul(Nat.mul(60n, w), 1n+k)))):
  Seed.le_rw(Nat.mul(Nat.mul(x, y), Nat.mul(60n, 1n+k)), Nat.mul(x, Nat.mul(60n, Nat.mul(1n+k, y))),
    Nat.mul(Nat.mul(c, w), Nat.mul(60n, 1n+k)), Nat.mul(c, Nat.mul(Nat.mul(60n, w), 1n+k)),
    left_eq(x, y, k), right_eq(c, w, k),
    A.mul_le_mul_r(Nat.mul(x, y), Nat.mul(c, w), Nat.mul(60n, 1n+k), h))

# The same with the machine's denominator 1 + cpk(y - 1, k).
def scale_cpk(+x: Nat, +yp: Nat, +c: Nat, +w: Nat, +k: Nat, h: Best.Yes(Nat.is_le(Nat.mul(x, 1n+yp), Nat.mul(c, w)))) ->
    Best.Yes(Nat.is_le(Nat.mul(x, 1n+cpk(yp, k)), Nat.mul(c, Nat.mul(Nat.mul(60n, w), 1n+k)))):
  Seed.le_rw(Nat.mul(x, Nat.mul(60n, Nat.mul(1n+k, 1n+yp))), Nat.mul(x, 1n+cpk(yp, k)),
    Nat.mul(c, Nat.mul(Nat.mul(60n, w), 1n+k)), Nat.mul(c, Nat.mul(Nat.mul(60n, w), 1n+k)),
    Equal.cong(Nat, Nat, z => Nat.mul(x, z), Nat.mul(60n, Nat.mul(1n+k, 1n+yp)), 1n+cpk(yp, k),
      Equal.sym(Nat, 1n+cpk(yp, k), Nat.mul(60n, Nat.mul(1n+k, 1n+yp)), den_cpk(yp, k))),
    {==}, scale_up(x, 1n+yp, c, w, k, h))

def enough40(+wn: Nat, +wp: Nat, +k: Nat,
    he: Best.Yes(Nat.is_le(Nat.mul(wn, 40n), Nat.mul(1n+k, Nat.mul(60n, 1n+wp))))) ->
    Best.Yes(Nat.is_le(Nat.mul(40n, wn), Nat.mul(Nat.mul(60n, 1n+wp), 1n+k))):
  Seed.le_rw(Nat.mul(wn, 40n), Nat.mul(40n, wn), Nat.mul(1n+k, Nat.mul(60n, 1n+wp)), Nat.mul(Nat.mul(60n, 1n+wp), 1n+k),
    A.mul_comm(wn, 40n), A.mul_comm(1n+k, Nat.mul(60n, 1n+wp)), he)

# Core, used for one copy, gives what the 1 + k copies deliver together.
def delivers_of(+wn: Nat, +wp: Nat, +cn: Nat, +cp: Nat, +sn: Nat, +sp: Nat, +k: Nat,
    cr: C.sustained(~M.Live, ~M.step, ~M.silicon, wn, Nat.mul(Nat.mul(60n, 1n+wp), 1n+k), live(cn, cpk(cp, k), sn, cpk(sp, k)))) ->
    Same.Delivers(R.Request{R.Rate{wn, wp}, R.Rate{cn, cp}, R.Rate{sn, sp}}, Seed.print(), 1n+k):
  (+c0, f) = cr
  +x = M.init(Runs.job(R.Request{R.Rate{wn, wp}, R.Rate{cn, cp}, R.Rate{sn, sp}}, Seed.print(), 1n+k))
  (c0, +t =>
    %Equal.sym(Nat, V.fleet_made(~M.Live, ~M.step, ~M.silicon, t, V.copies(M.Live, 1n+k, x)),
      Nat.mul(1n+k, C.made(~M.Live, ~M.step, ~M.silicon, t, x)),
      V.copies_made(~M.Live, ~M.step, ~M.silicon, t, 1n+k, x)) :
      I.covers(Nat.mul(wn, t), Nat.add(Nat.mul(Nat.mul(60n, 1n+wp), _), c0))
    %A.mul_assoc(Nat.mul(60n, 1n+wp), 1n+k, C.made(~M.Live, ~M.step, ~M.silicon, t, x)) :
      I.covers(Nat.mul(wn, t), Nat.add(_, c0))
    f(t))

def delivers_core(core: Core(), +wn: Nat, +wp: Nat, +cn: Nat, +cp: Nat, +sn: Nat, +sp: Nat, +k: Nat,
    fc: Best.Yes(Nat.is_le(Nat.mul(wn, 1n+cp), Nat.mul(cn, 1n+wp))),
    fs: Best.Yes(Nat.is_le(Nat.mul(Nat.mul(2n, wn), 1n+sp), Nat.mul(sn, 1n+wp))),
    he: Best.Yes(Nat.is_le(Nat.mul(wn, 40n), Nat.mul(1n+k, Nat.mul(60n, 1n+wp))))) ->
    Same.Delivers(R.Request{R.Rate{wn, wp}, R.Rate{cn, cp}, R.Rate{sn, sp}}, Seed.print(), 1n+k):
  delivers_of(wn, wp, cn, cp, sn, sp, k,
    core(cn, cpk(cp, k), sn, cpk(sp, k), wn, Nat.mul(Nat.mul(60n, 1n+wp), 1n+k),
      scale_cpk(wn, cp, cn, 1n+wp, k, fc), scale_cpk(Nat.mul(2n, wn), sp, sn, 1n+wp, k, fs), enough40(wn, wp, k, he)))

def seed_from(core: Core(), q: R.Request, n: Nat, wants: Best.Wants(q), fits: Supply.Fits(q), least: Best.Least(q, n)) ->
    Runs.runs(q, Best.oven(), n):
  match q n:
    case R.Request{R.Rate{+wn, +wp}, R.Rate{+cn, +cp}, R.Rate{+sn, +sp}} 1n++k:
      (fc, fs) = fits
      (pos, (enough, low)) = least
      Same.frugal(R.Request{R.Rate{wn, wp}, R.Rate{cn, cp}, R.Rate{sn, sp}}, Best.oven(), 1n+k,
        delivers_core(core, wn, wp, cn, cp, sn, sp, k, fc, fs, enough))
    case R.Request{w, c, s} 0n:
      (pos, rest) = least
      Empty.absurd(Runs.runs(R.Request{w, c, s}, Best.oven(), 0n), Seed.no_copies(pos))

# Best.Seed() from Core.
def seed_of(core: Core()) -> Best.Seed():
  q => wants => fits => n => least => seed_from(core, q, n, wants, fits, least)
