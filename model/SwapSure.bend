import Base
import ../Inventory.bend as I
import ./AnySupply.bend as S
import ./Blocks.bend as B
import ./Law.bend as L
import ./Machine.bend as M
import ./Rate.bend as Rate
import ./Swap.bend as Sw
import ./SwapRun.bend as Ru
import ./SwapStep.bend as St
import ./Timing.bend as T

# SwapRun for the official law, where coal and sand arrive unevenly (AnySupply): with the
# numbers z and z + 1 of two blocks changed, a plant that gets the same items in the same
# ticks makes the same, and its inlets are full in the same ticks (stay).

# ---- One tick with given arrivals ----

def loaded_e(+z: Nat, fs: +List<B.Feed>, +bs: +List<Bool>) -> {S.loaded(St.eL_Feed(z, fs), bs) == St.eL_Feed(z, S.loaded(fs, bs)) : +List<B.Feed>}:
  match fs:
    case Nil{}:
      {==}
    case Con{B.Feed{+entry, +dir, +back, +item, +rate}, +r}:
      +f = {B.Feed{St.eM_Nat(z, entry), dir, Sw.no(z, back), item, Rate.Rate{M.ones(S.head_bool(bs)), 0n}} : B.Feed}
      Equal.cong(+List<B.Feed>, +List<B.Feed>, t => f <> t, S.loaded(St.eL_Feed(z, r), S.tail_bool(bs)), St.eL_Feed(z, S.loaded(r, S.tail_bool(bs))), loaded_e(z, r, S.tail_bool(bs)))

def fed_e(+z: Nat, m: B.Plant, +h: S.Haul, +s: B.State) -> {S.fed(St.e_Plant(z, m), h, St.e_State(z, s)) == St.e_Live(z, S.fed(m, h, s)) : B.Live}:
  match m:
    case B.Plant{+parts, +feeds}:
      Equal.cong(+List<B.Feed>, B.Live, t => B.Live{B.Plant{St.eL_Part(z, parts), t}, St.e_State(z, s)}, S.loaded(St.eL_Feed(z, feeds), S.brings_of(h)), St.eL_Feed(z, S.loaded(feeds, S.brings_of(h))), loaded_e(z, feeds, S.brings_of(h)))

def fed_fits(+z: Nat, m: B.Plant, +h: S.Haul, +s: B.State, +fm: M.Yes(St.fits_Plant(z, m)), +fs: M.Yes(St.fits_State(z, s))) -> M.Yes(St.fits_Live(z, S.fed(m, h, s))):
  match m:
    case B.Plant{+parts, +feeds}:
      M.joined(St.fitsL_Part(z, parts), St.fits_State(z, s), fm, fs)

def state_e(+z: Nat, x: B.Live) -> {B.live_state(St.e_Live(z, x)) == St.e_State(z, B.live_state(x)) : B.State}:
  match x:
    case B.Live{m, s}:
      {==}

def state_fits(+z: Nat, x: B.Live, +h: M.Yes(St.fits_Live(z, x))) -> M.Yes(St.fits_State(z, B.live_state(x))):
  match x:
    case B.Live{+m, +s}:
      M.right(St.fits_Plant(z, m), St.fits_State(z, s), h)

def after_e(+z: Nat, +m: B.Plant, +h: S.Haul, +s: B.State, +fm: M.Yes(St.fits_Plant(z, m)), +fs: M.Yes(St.fits_State(z, s))) -> {S.after(St.e_Plant(z, m), h, St.e_State(z, s)) == St.e_State(z, S.after(m, h, s)) : B.State}:
  +x = S.fed(m, h, s)
  %Equal.sym(B.Live, S.fed(St.e_Plant(z, m), h, St.e_State(z, s)), St.e_Live(z, x), fed_e(z, m, h, s)) : {B.live_state(B.step(_)) == St.e_State(z, B.live_state(B.step(x))) : B.State}
  %Equal.sym(B.Live, B.step(St.e_Live(z, x)), St.e_Live(z, B.step(x)), St.same_step(z, x, fed_fits(z, m, h, s, fm, fs))) : {B.live_state(_) == St.e_State(z, B.live_state(B.step(x))) : B.State}
  state_e(z, B.step(x))

def after_fits(+z: Nat, +m: B.Plant, +h: S.Haul, +s: B.State, +fm: M.Yes(St.fits_Plant(z, m)), +fs: M.Yes(St.fits_State(z, s))) -> M.Yes(St.fits_State(z, S.after(m, h, s))):
  +x = S.fed(m, h, s)
  state_fits(z, B.step(x), St.keep_step(z, x, fed_fits(z, m, h, s, fm, fs)))

def look_e(+z: Nat, +i: Nat, +h: S.Haul, s: B.State) -> {S.look(i, h, St.e_State(z, s)) == S.look(i, h, s) : S.Seen}:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      {==}

# ---- Any number of ticks ----

def seen_e(+z: Nat, w: +List<S.Haul>, +i: Nat, +m: B.Plant, +s: B.State, +fm: M.Yes(St.fits_Plant(z, m)), +fs: M.Yes(St.fits_State(z, s))) -> {S.seen(w, i, St.e_Plant(z, m), St.e_State(z, s)) == S.seen(w, i, m, s) : +List<S.Seen>}:
  match w:
    case Nil{}:
      {==}
    case Con{+h, +r}:
      +a = S.after(m, h, s)
      %Equal.sym(B.State, S.after(St.e_Plant(z, m), h, St.e_State(z, s)), St.e_State(z, a), after_e(z, m, h, s, fm, fs)) :
        {S.look(i, h, _) <> S.seen(r, i, St.e_Plant(z, m), _) == S.look(i, h, a) <> S.seen(r, i, m, a) : +List<S.Seen>}
      %Equal.sym(S.Seen, S.look(i, h, St.e_State(z, a)), S.look(i, h, a), look_e(z, i, h, a)) :
        {_ <> S.seen(r, i, St.e_Plant(z, m), St.e_State(z, a)) == S.look(i, h, a) <> S.seen(r, i, m, a) : +List<S.Seen>}
      Equal.cong(+List<S.Seen>, +List<S.Seen>, t => S.look(i, h, a) <> t, S.seen(r, i, St.e_Plant(z, m), St.e_State(z, a)), S.seen(r, i, m, a), seen_e(z, r, i, m, a, fm, after_fits(z, m, h, s, fm, fs)))

def gained_e(~out: B.Live -> Nat, ~same: @+z:Nat -> @+x:B.Live -> @+h:M.Yes(St.fits_Live(z, x)) -> {out(St.e_Live(z, x)) == out(x) : Nat}, +z: Nat, w: +List<S.Haul>, +m: B.Plant, +s: B.State, +fm: M.Yes(St.fits_Plant(z, m)), +fs: M.Yes(St.fits_State(z, s))) ->
    {S.gained(~out, w, St.e_Plant(z, m), St.e_State(z, s)) == S.gained(~out, w, m, s) : Nat}:
  match w:
    case Nil{}:
      {==}
    case Con{+h, +r}:
      +a = S.after(m, h, s)
      +x = S.fed(m, h, s)
      %Equal.sym(B.State, S.after(St.e_Plant(z, m), h, St.e_State(z, s)), St.e_State(z, a), after_e(z, m, h, s, fm, fs)) :
        {Nat.add(out(S.fed(St.e_Plant(z, m), h, St.e_State(z, s))), S.gained(~out, r, St.e_Plant(z, m), _)) == Nat.add(out(x), S.gained(~out, r, m, a)) : Nat}
      %Equal.sym(B.Live, S.fed(St.e_Plant(z, m), h, St.e_State(z, s)), St.e_Live(z, x), fed_e(z, m, h, s)) :
        {Nat.add(out(_), S.gained(~out, r, St.e_Plant(z, m), St.e_State(z, a))) == Nat.add(out(x), S.gained(~out, r, m, a)) : Nat}
      %Equal.sym(Nat, out(St.e_Live(z, x)), out(x), same(z, x, fed_fits(z, m, h, s, fm, fs))) :
        {Nat.add(_, S.gained(~out, r, St.e_Plant(z, m), St.e_State(z, a))) == Nat.add(out(x), S.gained(~out, r, m, a)) : Nat}
      Equal.cong(Nat, Nat, n => Nat.add(out(x), n), S.gained(~out, r, St.e_Plant(z, m), St.e_State(z, a)), S.gained(~out, r, m, a), gained_e(~out, ~same, z, r, m, a, fm, after_fits(z, m, h, s, fm, fs)))

def sure_e(~out: B.Live -> Nat, ~same: @+z:Nat -> @+x:B.Live -> @+h:M.Yes(St.fits_Live(z, x)) -> {out(St.e_Live(z, x)) == out(x) : Nat}, +z: Nat, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, +m: B.Plant, +s: B.State,
  +fm: M.Yes(St.fits_Plant(z, m)), +fs: M.Yes(St.fits_State(z, s)), h: S.sure(~out, r, n, gs, m, s)) -> S.sure(~out, r, n, gs, St.e_Plant(z, m), St.e_State(z, s)):
  (+c, all) = h
  (c, +w => fair => (%Equal.sym(Nat, S.gained(~out, w, St.e_Plant(z, m), St.e_State(z, s)), S.gained(~out, w, m, s), gained_e(~out, ~same, z, w, m, s, fm, fs)) :
    I.covers(Nat.mul(Rate.num(r), S.ticks(w)), Nat.add(Nat.mul(Rate.den(r), Nat.mul(n, _)), c))
    all(w, +i => (%seen_e(z, w, i, m, s, fm, fs) : S.Enough(S.nth_rate(gs, i), _); fair(i)))))

def from_e(~out: B.Live -> Nat, ~same: @+z:Nat -> @+x:B.Live -> @+h:M.Yes(St.fits_Live(z, x)) -> {out(St.e_Live(z, x)) == out(x) : Nat}, +z: Nat, +r: Rate.Rate, +n: Nat, +gs: +List<Rate.Rate>, x: B.Live, +f: M.Yes(St.fits_Live(z, x)),
  h: S.sure_from(~out, r, n, gs, x)) -> S.sure_from(~out, r, n, gs, St.e_Live(z, x)):
  match x:
    case B.Live{+m, +s}:
      sure_e(~out, ~same, z, r, n, gs, m, s, M.left(St.fits_Plant(z, m), St.fits_State(z, s), f), M.right(St.fits_Plant(z, m), St.fits_State(z, s), f), h)

# ---- The law's two halves ----

# x makes the silicon of q in n copies under nominal timing, and y's smelters do the work
# for it under real timing, if each inlet brings what gs guarantees.
def Sure(+q: Rate.Request, +n: Nat, +gs: +List<Rate.Rate>, +x: B.Live, +y: B.Live) -> Type:
  S.sure_from(~B.silicon, Rate.per_tick(T.wanted_of(q)), n, gs, x) & S.sure_from(~(x => T.work_on(~B.Live, ~B.step, ~L.dial, x)), Rate.per_tick(T.labour(T.wanted_of(q))), n, gs, y)

def stay(+q: Rate.Request, +n: Nat, +gs: +List<Rate.Rate>, +x: B.Live, +y: B.Live, +u: B.Live, +v: B.Live, +ex: {x == u : B.Live}, +ey: {y == v : B.Live}, w: Sure(q, n, gs, x, y)) -> Sure(q, n, gs, u, v):
  %ex : Sure(q, n, gs, _, v)
  %ey : Sure(q, n, gs, x, _)
  w

def stay_e(+z: Nat, +q: Rate.Request, +n: Nat, +gs: +List<Rate.Rate>, +x: B.Live, +y: B.Live, +fx: M.Yes(St.fits_Live(z, x)), +fy: M.Yes(St.fits_Live(z, y)), w: Sure(q, n, gs, x, y)) -> Sure(q, n, gs, St.e_Live(z, x), St.e_Live(z, y)):
  (a, b) = w
  (from_e(~B.silicon, ~Ru.silicon_same, z, Rate.per_tick(T.wanted_of(q)), n, gs, x, fx, a),
    from_e(~(x => T.work_on(~B.Live, ~B.step, ~L.dial, x)), ~(+z => +x => +h => Ru.work_same(z, x, h)), z, Rate.per_tick(T.labour(T.wanted_of(q))), n, gs, y, fy, b))
