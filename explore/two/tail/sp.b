
# ---- An item well behind an open entrance, and the one ahead of it ----

# p is ahead of q on a supply belt. If q has passed a gap, p is past wide().
def Sp(p: U32, q: U32) -> Data:
  Either<&2, &2, T.Below(wide(), p), T.Below(q, wide_over())>

def pick_keep(b: Bool, +o: U32, x: U32, y: U32, hx: T.Below(o, x), hy: T.Below(o, y)) -> T.Below(o, M.pick(b, x, y)):
  match b:
    case True{}:
      hx
    case False{}:
      hy

def half_nt() -> M.No(T.tall32(1073741824)):
  {==}

def one_nt() -> M.No(T.tall32(M.one())):
  {==}

def wide_one() -> T.Below(wide(), M.one()):
  {==}

def zero_val() -> T.Le(T.val(0), 0n):
  {==}

def fast_top() -> T.Under(fast(), 536870912):
  {==}

def half_v() -> M.No(T.tall32(536870912)):
  {==}

def sum_short(+q: U32, +x: U32, +v: U32, +tq: T.Below(q, M.one()), +xv: T.Below(x, v), +yv: T.Under(v, 536870912)) -> T.Under((q + x : U32), 1073741824):
  T.push_top(q, x, tq, T.lt_of(x, v, 536870912, xv, yv))

def wide_sum(+q: U32, +x: U32, +v: U32, +tq: T.Below(q, M.one()), +xv: T.Below(x, v), +yv: T.Under(v, 536870912), +h: T.Below(wide(), q)) ->
    T.Below(wide(), M.within(M.lower(M.rounded((q + x : U32)), M.one()))):
  +ts = {T.small(q, M.one(), tq, one_nt()) : M.No(T.tall32(q))}
  +tx = {T.small(x, 536870912, T.lt_le(x, 536870912, T.lt_of(x, v, 536870912, xv, yv)), half_v()) : M.No(T.tall32(x))}
  +top = {sum_short(q, x, v, tq, xv, yv) : T.Under((q + x : U32), 1073741824)}
  +up = {T.below_trans(wide(), q, (q + x : U32), h, T.val_le(q, (q + x : U32), @lin{vq <= vs ;; vq: T.val(q) ;; vx: T.val(x) ;; vs: T.val((q + x : U32)) ;;
    vq + vx <= vs := T.add_least(q, x, ts, tx)}@)) : T.Below(wide(), (q + x : U32))}
  +r = {wide_round((q + x : U32), T.small((q + x : U32), 1073741824, T.lt_le((q + x : U32), 1073741824, top), half_nt()), up) : T.Below(wide(), M.rounded((q + x : U32)))}
  +l = {pick_keep(U32.is_lt(M.one(), M.rounded((q + x : U32))), wide(), M.one(), M.rounded((q + x : U32)), wide_one(), r) :
    T.Below(wide(), M.lower(M.rounded((q + x : U32)), M.one()))}
  pick_keep(U32.is_lt(M.one(), M.lower(M.rounded((q + x : U32)), M.one())), wide(), M.one(), M.lower(M.rounded((q + x : U32)), M.one()), wide_one(), l)

def wide_lead(+q: U32, +tq: T.Below(q, M.one()), +h: T.Below(wide(), q)) -> T.Below(wide(), M.lead(q, fast(), M.one())):
  wide_sum(q, fast(), fast(), tq, below_refl_f(fast()), fast_top(), h)

def wide_follow(+q: U32, +p: U32, +tq: T.Below(q, M.one()), +h: T.Below(wide(), q)) -> T.Below(wide(), M.follow(q, p, fast(), M.one())):
  wide_sum(q, M.lower(M.above(M.above(p, M.gap()), q), fast()), fast(), tq, low_r_f(M.above(M.above(p, M.gap()), q), fast()), fast_top(), h)

# What is left of wide() behind a gap.
def rest_z() -> U32:
  21251632

def z_nt() -> M.No(T.tall32(rest_z())):
  {==}

def gap_nt() -> M.No(T.tall32(M.gap())):
  {==}

def over_nt() -> M.No(T.tall32(wide_over())):
  {==}

def z_gap() -> T.Below(wide(), (rest_z() + M.gap() : U32)):
  {==}

def z_cap() -> M.Yes(T.capped(rest_z(), rest_z())):
  {==}

def z_top() -> T.Under(rest_z(), 1073741824):
  {==}

def z_two() -> M.Yes(T.capped((rest_z() + rest_z() : U32), wide_over())):
  {==}

def z_both() -> T.Under((rest_z() + rest_z() : U32), 1073741824):
  {==}

def over_cap() -> M.Yes(T.capped(wide_over(), wide_over())):
  {==}

def over_top() -> T.Under(wide_over(), 1073741824):
  {==}

def z_low() -> T.Below(0, rest_z()):
  {==}

def zero_nt() -> M.No(T.tall32(0)):
  {==}

def ahead_if(b: Bool, +p: U32, +g: U32, +w: U32, +z: U32, +tz: M.No(T.tall32(z)), +tg: M.No(T.tall32(g)), +zg: T.Below(w, (z + g : U32)), +cap: M.Yes(T.capped(z, z)), +top: T.Under(z, 1073741824), +zl: T.Below(0, z), +e: {U32.is_lt(g, p) == b : Bool}, +h: T.Below(p, w)) -> T.Below(M.pick(b, M.rounded((p - g : U32)), 0), z):
  match b:
    case True{}:
      +hg = {@lin{vg <= vp ;; vg: T.val(g) ;; vp: T.val(p) ;; 1 + vg <= vp := T.lt_val(g, p, e)}@ : T.Le(T.val(g), T.val(p))}
      +in = {T.val_le((p - g : U32), z, @lin{vd <= vz ;; vd: T.val((p - g : U32)) ;; vz: T.val(z) ;; vg: T.val(g) ;; vp: T.val(p) ;;
          vw: T.val(w) ;; vs: T.val((z + g : U32)) ;;
          vd + vg <= vp := T.sub_val(p, g, hg) ;; vp <= vw := T.le_val(p, w, h) ;; vw <= vs := T.le_val(w, (z + g : U32), zg) ;;
          vs <= vz + vg := T.add_most(z, g, tz, tg)}@) : T.Below((p - g : U32), z)}
      T.rounded_under((p - g : U32), z, z, in, T.lt_of((p - g : U32), z, 1073741824, in, top), cap)
    case False{}:
      zl

# a - q for an a that is at most z.
def behind_if(b: Bool, +a: U32, +q: U32, +v: U32, +z: U32, +o: U32, +n: U32, +tz: M.No(T.tall32(z)), +to: M.No(T.tall32(o)), +tn: M.No(T.tall32(n)), +zn: T.Le(T.val(n), 0n),
  +cap: M.Yes(T.capped(z, z)), +top: T.Under(z, 1073741824), +two: M.Yes(T.capped((z + z : U32), o)), +both: T.Under((z + z : U32), 1073741824),
  +ocap: M.Yes(T.capped(o, o)), +otop: T.Under(o, 1073741824), +e: {U32.is_lt(q, a) == b : Bool}, +ha: T.Below(a, z), +hq: T.Below(q, o)) ->
    T.Below(M.rounded((q + M.lower(M.pick(b, M.rounded((a - q : U32)), n), v) : U32)), o):
  match b:
    case True{}:
      +hg = {@lin{vq <= va ;; vq: T.val(q) ;; va: T.val(a) ;; 1 + vq <= va := T.lt_val(q, a, e)}@ : T.Le(T.val(q), T.val(a))}
      +qz = {T.below_trans(q, a, z, T.val_le(q, a, hg), ha) : T.Below(q, z)}
      +in = {T.below_trans((a - q : U32), a, z, T.val_le((a - q : U32), a, @lin{vd <= va ;; vd: T.val((a - q : U32)) ;; vq: T.val(q) ;; va: T.val(a) ;;
          vd + vq <= va := T.sub_val(a, q, hg)}@), ha) : T.Below((a - q : U32), z)}
      +x = {M.lower(M.rounded((a - q : U32)), v) : U32}
      +xz = {T.below_trans(x, M.rounded((a - q : U32)), z, low_l_f(M.rounded((a - q : U32)), v),
          T.rounded_under((a - q : U32), z, z, in, T.lt_of((a - q : U32), z, 1073741824, in, top), cap)) : T.Below(x, z)}
      +s = {add_le_f(q, x, z, z, tz, tz, qz, xz) : T.Below((q + x : U32), (z + z : U32))}
      T.rounded_under((q + x : U32), (z + z : U32), o, s, T.lt_of((q + x : U32), (z + z : U32), 1073741824, s, both), two)
    case False{}:
      +x = {M.lower(n, v) : U32}
      +s = {T.val_le((q + x : U32), o, @lin{vs <= vo ;; vs: T.val((q + x : U32)) ;; vq: T.val(q) ;; vx: T.val(x) ;; vo: T.val(o) ;; vn: T.val(n) ;;
          vs <= vq + vx := T.add_most(q, x, T.small(q, o, hq, to), T.small(x, n, low_l_f(n, v), tn)) ;;
          vx <= vn := T.le_val(x, n, low_l_f(n, v)) ;; vn <= 0 := zn ;; vq <= vo := T.le_val(q, o, hq)}@) : T.Below((q + x : U32), o)}
      T.rounded_under((q + x : U32), o, o, s, T.lt_of((q + x : U32), o, 1073741824, s, otop), ocap)

def below_no(+w: U32, +p: U32, +hp: M.No(U32.is_le(w, p))) -> T.Le(T.val(p), T.val(w)):
  @lin{vp <= vw ;; vp: T.val(p) ;; vw: T.val(w) ;; 1 + vp <= vw := T.nle_val(w, p, hp)}@

def low_follow(+q: U32, +p: U32, +hp: M.No(U32.is_le(wide(), p)), +hq: T.Below(q, wide_over())) -> T.Below(M.follow(q, p, fast(), M.one()), wide_over()):
  +a = {M.above(p, M.gap()) : U32}
  +pw = {T.val_le(p, wide(), below_no(wide(), p, hp)) : T.Below(p, wide())}
  +ha = {ahead_if(U32.is_lt(M.gap(), p), p, M.gap(), wide(), rest_z(), z_nt(), gap_nt(), z_gap(), z_cap(), z_top(), z_low(), {==}, pw) : T.Below(a, rest_z())}
  +r = {M.rounded((q + M.lower(M.above(a, q), fast()) : U32)) : U32}
  +hr = {behind_if(U32.is_lt(q, a), a, q, fast(), rest_z(), wide_over(), 0, z_nt(), over_nt(), zero_nt(), zero_val(), z_cap(), z_top(), z_two(), z_both(), over_cap(), over_top(), {==}, ha, hq) : T.Below(r, wide_over())}
  T.below_trans(M.within(M.lower(r, M.one())), M.lower(r, M.one()), wide_over(), low_l_f(M.lower(r, M.one()), M.one()),
    T.below_trans(M.lower(r, M.one()), r, wide_over(), low_l_f(r, M.one()), hr))

# Only the item ahead moves.
def sp_up(-p: U32, -p1: U32, -q: U32, s: Sp(p, q), keep: T.Below(wide(), p) -> T.Below(wide(), p1)) -> Sp(p1, q):
  match s:
    case Inl{h}:
      Inl{keep(h)}
    case Inr{h}:
      Inr{h}

def sp_on.if(b: Bool, +p: U32, +p1: U32, +q: U32, +e: {U32.is_le(wide(), p1) == b : Bool}, s: Sp(p, q), keep: T.Below(wide(), p) -> T.Below(wide(), p1)) ->
    Sp(p1, M.follow(q, p1, fast(), M.one())):
  match b:
    case True{}:
      Inl{e}
    case False{}:
      match s:
        case Inl{h}:
          Empty.absurd(Sp(p1, M.follow(q, p1, fast(), M.one())), M.clash(Equal.trans(Bool, False{}, U32.is_le(wide(), p1), True{}, Equal.sym(Bool, U32.is_le(wide(), p1), False{}, e), keep(h))))
        case Inr{+h}:
          Inr{low_follow(q, p1, e, h)}

def sp_on(+p: U32, +p1: U32, +q: U32, s: Sp(p, q), keep: T.Below(wide(), p) -> T.Below(wide(), p1)) -> Sp(p1, M.follow(q, p1, fast(), M.one())):
  sp_on.if(U32.is_le(wide(), p1), p, p1, q, {==}, s, keep)
