import Base
import ./Arith.bend as A
import ./AnySupply.bend as S
import ./Blocks.bend as B
import ./Final.bend as F
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./GenLaw.bend as L
import ./GenRecipes.bend as Rs
import ./KilnSize.bend as Z
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R

# No print with two or more kilns has fewer than 12 tiles. As in KilnSize this
# follows from the rules a print must keep alone: beside two kilns and a power
# node a box of fewer than 12 tiles has one free tile at most, and what stands
# outside the ports for lead, sand and glass would overlap there.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

def Both(A: Data, B: Data) -> Data:
  M.Both(A, B)

# a or b, and not a.
def or_not(a: Bool, -b: Bool, h: Yes(a || b), n: No(a)) -> Yes(b):
  match a:
    case True{}:
      Empty.absurd(Yes(b), Z.yes_no(True{}, {==}, n))
    case False{}:
      h

def neither(a: Bool, b: Bool, x: No(a), y: No(b)) -> No(a || b):
  match a:
    case True{}:
      x
    case False{}:
      y

# ---- The boxes, one after the other ----

# x, y stands on the kiln at kx, ky.
def on(+x: Nat, +y: Nat, +kx: Nat, +ky: Nat) -> Bool:
  M.inside(x, kx, 2n) && M.inside(y, ky, 2n)

# Two kilns overlap.
def meets(+kx: Nat, +ky: Nat, +lx: Nat, +ly: Nat) -> Bool:
  (M.inside(kx, lx, 2n) || M.inside(lx, kx, 2n)) && (M.inside(ky, ly, 2n) || M.inside(ly, ky, 2n))

def same(+x: Nat, +y: Nat, +p: Nat, +q: Nat) -> Bool:
  Nat.is_eq(x, p) && Nat.is_eq(y, q)

def ends(+w: Nat, +x: Nat) -> Bool:
  Nat.is_le(w, 1n+x) && Nat.is_le(x, 0n)

# The places p and q are one, in a corner.
def corner(+w: Nat, +h: Nat, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat) -> Bool:
  (Nat.is_eq(px, qx) && Nat.is_eq(py, qy)) && (Bool.not(ends(w, px)) && Bool.not(ends(h, py)))

# Nothing but a carrying block may stand at x, y.
def taken(+x: Nat, +y: Nat, +kx: Nat, +ky: Nat, +lx: Nat, +ly: Nat, +gx: Nat, +gy: Nat) -> Bool:
  on(x, y, kx, ky) || (on(x, y, lx, ly) || same(x, y, gx, gy))

def row(n: Nat, +y: Nat) -> +List<Game.Link>:
  match n:
    case 0n:
      Nil{}
    case 1n++p:
      Game.Link{p, y} <> row(p, y)

def field(+w: Nat, h: Nat) -> +List<Game.Link>:
  match h:
    case 0n:
      Nil{}
    case 1n++p:
      List.append(&2, Game.Link, row(w, p), field(w, p))

def in_list(xs: +List<Game.Link>, +x: Nat, +y: Nat) -> Bool:
  match xs:
    case Nil{}:
      False{}
    case Con{Game.Link{a, b}, r}:
      same(a, b, x, y) || in_list(r, x, y)

def in_app(xs: +List<Game.Link>, +ys: +List<Game.Link>, +x: Nat, +y: Nat, h: Yes(in_list(xs, x, y))) -> Yes(in_list(List.append(&2, Game.Link, xs, ys), x, y)):
  match xs:
    case Nil{}:
      Empty.absurd(Yes(in_list(ys, x, y)), M.clash(h))
    case Con{Game.Link{+a, +b}, +r}:
      Z.or_split(same(a, b, x, y), in_list(r, x, y), Yes(same(a, b, x, y) || in_list(List.append(&2, Game.Link, r, ys), x, y)), h,
        e => Z.or_a(same(a, b, x, y), in_list(List.append(&2, Game.Link, r, ys), x, y), e),
        e => Z.or_in(same(a, b, x, y), in_list(List.append(&2, Game.Link, r, ys), x, y), in_app(r, ys, x, y, e)))

def in_after(xs: +List<Game.Link>, +ys: +List<Game.Link>, +x: Nat, +y: Nat, h: Yes(in_list(ys, x, y))) -> Yes(in_list(List.append(&2, Game.Link, xs, ys), x, y)):
  match xs:
    case Nil{}:
      h
    case Con{Game.Link{+a, +b}, +r}:
      Z.or_in(same(a, b, x, y), in_list(List.append(&2, Game.Link, r, ys), x, y), in_after(r, ys, x, y, h))

# x < 1 + p: x is p or below.
def last_or(b: Bool, +p: Nat, +x: Nat, +e: {Nat.is_lt(x, p) == b : Bool}, +h: Yes(Nat.is_lt(x, 1n+p))) -> Yes(b || Nat.is_eq(p, x)):
  match b:
    case True{}:
      {==}
    case False{}:
      Z.eq_yes(p, x, A.le_antisym(p, x, A.le_of_lt_false(x, p, e), A.succ_le_of_lt(x, 1n+p, h)))

def in_row(n: Nat, +y: Nat, +x: Nat, +h: Yes(Nat.is_lt(x, n))) -> Yes(in_list(row(n, y), x, y)):
  match n:
    case 0n:
      Empty.absurd(Yes(False{}), A.not_lt_zero(x, h))
    case 1n++p:
      Z.or_split(Nat.is_lt(x, p), Nat.is_eq(p, x), Yes(same(p, y, x, y) || in_list(row(p, y), x, y)), last_or(Nat.is_lt(x, p), p, x, {==}, h),
        e => Z.or_in(same(p, y, x, y), in_list(row(p, y), x, y), in_row(p, y, x, e)),
        e => Z.or_a(same(p, y, x, y), in_list(row(p, y), x, y), Z.both(Nat.is_eq(p, x), Nat.is_eq(y, y), e, A.is_eq_refl(y))))

def in_field(+w: Nat, h: Nat, +x: Nat, +y: Nat, +a: Yes(Nat.is_lt(x, w)), +b: Yes(Nat.is_lt(y, h))) -> Yes(in_list(field(w, h), x, y)):
  match h:
    case 0n:
      Empty.absurd(Yes(False{}), A.not_lt_zero(y, b))
    case 1n++p:
      Z.or_split(Nat.is_lt(y, p), Nat.is_eq(p, y), Yes(in_list(List.append(&2, Game.Link, row(w, p), field(w, p)), x, y)), last_or(Nat.is_lt(y, p), p, y, {==}, b),
        e => in_after(row(w, p), field(w, p), x, y, in_field(w, p, x, y, a, e)),
        e => in_app(row(w, p), field(w, p), x, y, (%Equal.sym(Nat, p, y, A.eq_of_is_eq(p, y, e)) : Yes(in_list(row(w, _), x, y)); in_row(w, y, x, a))))

def scan_q(xs: +List<Game.Link>, +w: Nat, +h: Nat, +kx: Nat, +ky: Nat, +lx: Nat, +ly: Nat, +gx: Nat, +gy: Nat, +px: Nat, +py: Nat) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{Game.Link{+qx, +qy}, r}:
      ((taken(qx, qy, kx, ky, lx, ly, gx, gy)) || corner(w, h, px, py, qx, qy)) && scan_q(r, w, h, kx, ky, lx, ly, gx, gy, px, py)

def scan_q_at(xs: +List<Game.Link>, +w: Nat, +h: Nat, +kx: Nat, +ky: Nat, +lx: Nat, +ly: Nat, +gx: Nat, +gy: Nat, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +s: Yes(scan_q(xs, w, h, kx, ky, lx, ly, gx, gy, px, py)), +i: Yes(in_list(xs, qx, qy)), +n: No(taken(qx, qy, kx, ky, lx, ly, gx, gy))) -> Yes(corner(w, h, px, py, qx, qy)):
  match xs:
    case Nil{}:
      Empty.absurd(Yes(corner(w, h, px, py, qx, qy)), M.clash(i))
    case Con{Game.Link{+a, +b}, +r}:
      +here = {(taken(a, b, kx, ky, lx, ly, gx, gy)) || corner(w, h, px, py, a, b) : Bool}
      Z.or_split(same(a, b, qx, qy), in_list(r, qx, qy), Yes(corner(w, h, px, py, qx, qy)), i,
        +e => or_not(taken(qx, qy, kx, ky, lx, ly, gx, gy), corner(w, h, px, py, qx, qy), (%A.eq_of_is_eq(b, qy, Z.right(Nat.is_eq(a, qx), Nat.is_eq(b, qy), e)) : Yes((taken(qx, _, kx, ky, lx, ly, gx, gy)) || corner(w, h, px, py, qx, _)); %A.eq_of_is_eq(a, qx, Z.left(Nat.is_eq(a, qx), Nat.is_eq(b, qy), e)) : Yes((taken(_, b, kx, ky, lx, ly, gx, gy)) || corner(w, h, px, py, _, b)); Z.left(here, scan_q(r, w, h, kx, ky, lx, ly, gx, gy, px, py), s)), n),
        e => scan_q_at(r, w, h, kx, ky, lx, ly, gx, gy, px, py, qx, qy, Z.right(here, scan_q(r, w, h, kx, ky, lx, ly, gx, gy, px, py), s), e, n))

def scan_p(xs: +List<Game.Link>, +w: Nat, +h: Nat, +kx: Nat, +ky: Nat, +lx: Nat, +ly: Nat, +gx: Nat, +gy: Nat) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{Game.Link{+px, +py}, r}:
      ((taken(px, py, kx, ky, lx, ly, gx, gy)) || scan_q(field(w, h), w, h, kx, ky, lx, ly, gx, gy, px, py)) && scan_p(r, w, h, kx, ky, lx, ly, gx, gy)

def scan_p_at(xs: +List<Game.Link>, +w: Nat, +h: Nat, +kx: Nat, +ky: Nat, +lx: Nat, +ly: Nat, +gx: Nat, +gy: Nat, +px: Nat, +py: Nat, +s: Yes(scan_p(xs, w, h, kx, ky, lx, ly, gx, gy)), +i: Yes(in_list(xs, px, py)), +n: No(taken(px, py, kx, ky, lx, ly, gx, gy))) -> Yes(scan_q(field(w, h), w, h, kx, ky, lx, ly, gx, gy, px, py)):
  match xs:
    case Nil{}:
      Empty.absurd(Yes(scan_q(field(w, h), w, h, kx, ky, lx, ly, gx, gy, px, py)), M.clash(i))
    case Con{Game.Link{+a, +b}, +r}:
      +here = {(taken(a, b, kx, ky, lx, ly, gx, gy)) || scan_q(field(w, h), w, h, kx, ky, lx, ly, gx, gy, a, b) : Bool}
      Z.or_split(same(a, b, px, py), in_list(r, px, py), Yes(scan_q(field(w, h), w, h, kx, ky, lx, ly, gx, gy, px, py)), i,
        +e => or_not(taken(px, py, kx, ky, lx, ly, gx, gy), scan_q(field(w, h), w, h, kx, ky, lx, ly, gx, gy, px, py), (%A.eq_of_is_eq(b, py, Z.right(Nat.is_eq(a, px), Nat.is_eq(b, py), e)) : Yes((taken(px, _, kx, ky, lx, ly, gx, gy)) || scan_q(field(w, h), w, h, kx, ky, lx, ly, gx, gy, px, _)); %A.eq_of_is_eq(a, px, Z.left(Nat.is_eq(a, px), Nat.is_eq(b, py), e)) : Yes((taken(_, b, kx, ky, lx, ly, gx, gy)) || scan_q(field(w, h), w, h, kx, ky, lx, ly, gx, gy, _, b)); Z.left(here, scan_p(r, w, h, kx, ky, lx, ly, gx, gy), s)), n),
        e => scan_p_at(r, w, h, kx, ky, lx, ly, gx, gy, px, py, Z.right(here, scan_p(r, w, h, kx, ky, lx, ly, gx, gy), s), e, n))

def scan_g(xs: +List<Game.Link>, +w: Nat, +h: Nat, +kx: Nat, +ky: Nat, +lx: Nat, +ly: Nat) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{Game.Link{+gx, +gy}, r}:
      ((on(gx, gy, kx, ky) || on(gx, gy, lx, ly)) || scan_p(field(w, h), w, h, kx, ky, lx, ly, gx, gy)) && scan_g(r, w, h, kx, ky, lx, ly)

def scan_g_at(xs: +List<Game.Link>, +w: Nat, +h: Nat, +kx: Nat, +ky: Nat, +lx: Nat, +ly: Nat, +gx: Nat, +gy: Nat, +s: Yes(scan_g(xs, w, h, kx, ky, lx, ly)), +i: Yes(in_list(xs, gx, gy)), +n: No(on(gx, gy, kx, ky) || on(gx, gy, lx, ly))) -> Yes(scan_p(field(w, h), w, h, kx, ky, lx, ly, gx, gy)):
  match xs:
    case Nil{}:
      Empty.absurd(Yes(scan_p(field(w, h), w, h, kx, ky, lx, ly, gx, gy)), M.clash(i))
    case Con{Game.Link{+a, +b}, +r}:
      +here = {(on(a, b, kx, ky) || on(a, b, lx, ly)) || scan_p(field(w, h), w, h, kx, ky, lx, ly, a, b) : Bool}
      Z.or_split(same(a, b, gx, gy), in_list(r, gx, gy), Yes(scan_p(field(w, h), w, h, kx, ky, lx, ly, gx, gy)), i,
        +e => or_not(on(gx, gy, kx, ky) || on(gx, gy, lx, ly), scan_p(field(w, h), w, h, kx, ky, lx, ly, gx, gy), (%A.eq_of_is_eq(b, gy, Z.right(Nat.is_eq(a, gx), Nat.is_eq(b, gy), e)) : Yes((on(gx, _, kx, ky) || on(gx, _, lx, ly)) || scan_p(field(w, h), w, h, kx, ky, lx, ly, gx, _)); %A.eq_of_is_eq(a, gx, Z.left(Nat.is_eq(a, gx), Nat.is_eq(b, gy), e)) : Yes((on(_, b, kx, ky) || on(_, b, lx, ly)) || scan_p(field(w, h), w, h, kx, ky, lx, ly, _, b)); Z.left(here, scan_g(r, w, h, kx, ky, lx, ly), s)), n),
        e => scan_g_at(r, w, h, kx, ky, lx, ly, gx, gy, Z.right(here, scan_g(r, w, h, kx, ky, lx, ly), s), e, n))

def scan_l(xs: +List<Game.Link>, +w: Nat, +h: Nat, +kx: Nat, +ky: Nat) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{Game.Link{+lx, +ly}, r}:
      (((Nat.is_le(w, 1n+lx) || Nat.is_le(h, 1n+ly)) || meets(kx, ky, lx, ly)) || scan_g(field(w, h), w, h, kx, ky, lx, ly)) && scan_l(r, w, h, kx, ky)

def scan_l_at(xs: +List<Game.Link>, +w: Nat, +h: Nat, +kx: Nat, +ky: Nat, +lx: Nat, +ly: Nat, +s: Yes(scan_l(xs, w, h, kx, ky)), +i: Yes(in_list(xs, lx, ly)), +n: No((Nat.is_le(w, 1n+lx) || Nat.is_le(h, 1n+ly)) || meets(kx, ky, lx, ly))) -> Yes(scan_g(field(w, h), w, h, kx, ky, lx, ly)):
  match xs:
    case Nil{}:
      Empty.absurd(Yes(scan_g(field(w, h), w, h, kx, ky, lx, ly)), M.clash(i))
    case Con{Game.Link{+a, +b}, +r}:
      +here = {((Nat.is_le(w, 1n+a) || Nat.is_le(h, 1n+b)) || meets(kx, ky, a, b)) || scan_g(field(w, h), w, h, kx, ky, a, b) : Bool}
      Z.or_split(same(a, b, lx, ly), in_list(r, lx, ly), Yes(scan_g(field(w, h), w, h, kx, ky, lx, ly)), i,
        +e => or_not((Nat.is_le(w, 1n+lx) || Nat.is_le(h, 1n+ly)) || meets(kx, ky, lx, ly), scan_g(field(w, h), w, h, kx, ky, lx, ly), (%A.eq_of_is_eq(b, ly, Z.right(Nat.is_eq(a, lx), Nat.is_eq(b, ly), e)) : Yes(((Nat.is_le(w, 1n+lx) || Nat.is_le(h, 1n+_)) || meets(kx, ky, lx, _)) || scan_g(field(w, h), w, h, kx, ky, lx, _)); %A.eq_of_is_eq(a, lx, Z.left(Nat.is_eq(a, lx), Nat.is_eq(b, ly), e)) : Yes(((Nat.is_le(w, 1n+_) || Nat.is_le(h, 1n+b)) || meets(kx, ky, _, b)) || scan_g(field(w, h), w, h, kx, ky, _, b)); Z.left(here, scan_l(r, w, h, kx, ky), s)), n),
        e => scan_l_at(r, w, h, kx, ky, lx, ly, Z.right(here, scan_l(r, w, h, kx, ky), s), e, n))

def scan_k(xs: +List<Game.Link>, +w: Nat, +h: Nat) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{Game.Link{+kx, +ky}, r}:
      ((Nat.is_le(w, 1n+kx) || Nat.is_le(h, 1n+ky)) || scan_l(field(w, h), w, h, kx, ky)) && scan_k(r, w, h)

def scan_k_at(xs: +List<Game.Link>, +w: Nat, +h: Nat, +kx: Nat, +ky: Nat, +s: Yes(scan_k(xs, w, h)), +i: Yes(in_list(xs, kx, ky)), +n: No(Nat.is_le(w, 1n+kx) || Nat.is_le(h, 1n+ky))) -> Yes(scan_l(field(w, h), w, h, kx, ky)):
  match xs:
    case Nil{}:
      Empty.absurd(Yes(scan_l(field(w, h), w, h, kx, ky)), M.clash(i))
    case Con{Game.Link{+a, +b}, +r}:
      +here = {(Nat.is_le(w, 1n+a) || Nat.is_le(h, 1n+b)) || scan_l(field(w, h), w, h, a, b) : Bool}
      Z.or_split(same(a, b, kx, ky), in_list(r, kx, ky), Yes(scan_l(field(w, h), w, h, kx, ky)), i,
        +e => or_not(Nat.is_le(w, 1n+kx) || Nat.is_le(h, 1n+ky), scan_l(field(w, h), w, h, kx, ky), (%A.eq_of_is_eq(b, ky, Z.right(Nat.is_eq(a, kx), Nat.is_eq(b, ky), e)) : Yes((Nat.is_le(w, 1n+kx) || Nat.is_le(h, 1n+_)) || scan_l(field(w, h), w, h, kx, _)); %A.eq_of_is_eq(a, kx, Z.left(Nat.is_eq(a, kx), Nat.is_eq(b, ky), e)) : Yes((Nat.is_le(w, 1n+_) || Nat.is_le(h, 1n+b)) || scan_l(field(w, h), w, h, _, b)); Z.left(here, scan_k(r, w, h), s)), n),
        e => scan_k_at(r, w, h, kx, ky, Z.right(here, scan_k(r, w, h), s), e, n))

# ---- What the scans say ----

def fits(+w: Nat, +h: Nat) -> Bool:
  scan_k(field(w, h), w, h)

def far_in(+w: Nat, +k: Nat, +a: Yes(Nat.is_lt(1n+k, w))) -> No(Nat.is_le(w, 1n+k)):
  Z.never(Nat.is_le(w, 1n+k), A.lt_not_le(1n+k, w, a))

def near_in(+w: Nat, +k: Nat, +a: Yes(Nat.is_lt(1n+k, w))) -> Yes(Nat.is_lt(k, w)):
  A.lt_trans(k, 1n+k, w, A.lt_succ(k), a)

def free_of(+x: Nat, +y: Nat, +kx: Nat, +ky: Nat, +lx: Nat, +ly: Nat, +gx: Nat, +gy: Nat, a: No(on(x, y, kx, ky)), b: No(on(x, y, lx, ly)), c: No(same(x, y, gx, gy))) -> No(taken(x, y, kx, ky, lx, ly, gx, gy)):
  neither(on(x, y, kx, ky), on(x, y, lx, ly) || same(x, y, gx, gy), a, neither(on(x, y, lx, ly), same(x, y, gx, gy), b, c))

def scanned(+w: Nat, +h: Nat, +kx: Nat, +ky: Nat, +lx: Nat, +ly: Nat, +gx: Nat, +gy: Nat, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +ok: Yes(fits(w, h)),
  +a: Yes(Nat.is_lt(1n+kx, w)), +b: Yes(Nat.is_lt(1n+ky, h)), +c: Yes(Nat.is_lt(1n+lx, w)), +d: Yes(Nat.is_lt(1n+ly, h)), +m: No(meets(kx, ky, lx, ly)),
  +g: Yes(in_list(field(w, h), gx, gy)), +g1: No(on(gx, gy, kx, ky)), +g2: No(on(gx, gy, lx, ly)),
  +p: Yes(in_list(field(w, h), px, py)), +pn: No(taken(px, py, kx, ky, lx, ly, gx, gy)), +q: Yes(in_list(field(w, h), qx, qy)), +qn: No(taken(qx, qy, kx, ky, lx, ly, gx, gy))) -> Yes(corner(w, h, px, py, qx, qy)):
  +f = {field(w, h) : +List<Game.Link>}
  scan_q_at(f, w, h, kx, ky, lx, ly, gx, gy, px, py, qx, qy,
    scan_p_at(f, w, h, kx, ky, lx, ly, gx, gy, px, py,
      scan_g_at(f, w, h, kx, ky, lx, ly, gx, gy,
        scan_l_at(f, w, h, kx, ky, lx, ly,
          scan_k_at(f, w, h, kx, ky, ok, in_field(w, h, kx, ky, near_in(w, kx, a), near_in(h, ky, b)), neither(Nat.is_le(w, 1n+kx), Nat.is_le(h, 1n+ky), far_in(w, kx, a), far_in(h, ky, b))),
          in_field(w, h, lx, ly, near_in(w, lx, c), near_in(h, ly, d)), neither(Nat.is_le(w, 1n+lx) || Nat.is_le(h, 1n+ly), meets(kx, ky, lx, ly), neither(Nat.is_le(w, 1n+lx), Nat.is_le(h, 1n+ly), far_in(w, lx, c), far_in(h, ly, d)), m)),
        g, neither(on(gx, gy, kx, ky), on(gx, gy, lx, ly), g1, g2)),
      p, pn), q, qn)

def big(+w: Nat, +h: Nat, +m: Nat, +n: Nat, +a: Yes(Nat.is_le(m, w)), +b: Yes(Nat.is_le(n, h)), +c: Yes(Nat.is_le(12n, Nat.mul(m, n))), +l: Yes(Nat.is_lt(Nat.mul(w, h), 12n))) -> Empty:
  Z.yes_no(Nat.is_le(12n, Nat.mul(w, h)), A.le_trans(12n, Nat.mul(m, n), Nat.mul(w, h), c, A.mul_le_mul(m, w, n, h, a, b)), Z.never(Nat.is_le(12n, Nat.mul(w, h)), A.lt_not_le(Nat.mul(w, h), 12n, l)))

# Every box of fewer than 12 tiles is scanned.
def small(w: Nat, h: Nat, +kx: Nat, +ky: Nat, +a: Yes(Nat.is_lt(1n+kx, w)), +b: Yes(Nat.is_lt(1n+ky, h)), +l: Yes(Nat.is_lt(Nat.mul(w, h), 12n))) -> Yes(fits(w, h)):
  match w h:
    case 0n +h:
      Empty.absurd(Yes(fits(0n, h)), M.clash(a))
    case 1n +h:
      Empty.absurd(Yes(fits(1n, h)), A.not_lt_zero(kx, a))
    case 2n++i 0n:
      Empty.absurd(Yes(fits(2n+i, 0n)), M.clash(b))
    case 2n++i 1n:
      Empty.absurd(Yes(fits(2n+i, 1n)), A.not_lt_zero(ky, b))
    case 2n 2n:
      {==}
    case 2n 3n:
      {==}
    case 2n 4n:
      {==}
    case 2n 5n:
      {==}
    case 2n 6n++j:
      Empty.absurd(Yes(fits(2n, 6n+j)), big(2n, 6n+j, 2n, 6n, {==}, A.zero_le(j), {==}, l))
    case 3n 2n:
      {==}
    case 3n 3n:
      {==}
    case 3n 4n++j:
      Empty.absurd(Yes(fits(3n, 4n+j)), big(3n, 4n+j, 3n, 4n, {==}, A.zero_le(j), {==}, l))
    case 4n 2n:
      {==}
    case 4n 3n++j:
      Empty.absurd(Yes(fits(4n, 3n+j)), big(4n, 3n+j, 4n, 3n, {==}, A.zero_le(j), {==}, l))
    case 5n 2n:
      {==}
    case 5n 3n++j:
      Empty.absurd(Yes(fits(5n, 3n+j)), big(5n, 3n+j, 5n, 3n, {==}, A.zero_le(j), {==}, l))
    case 6n++i 2n++j:
      Empty.absurd(Yes(fits(6n+i, 2n+j)), big(6n+i, 2n+j, 6n, 2n, A.zero_le(i), A.zero_le(j), {==}, l))

def not_yes(b: Bool, h: Yes(Bool.not(b))) -> No(b):
  match b:
    case True{}:
      Empty.absurd(No(True{}), M.clash(h))
    case False{}:
      {==}

def corner_is(+w: Nat, +h: Nat, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat, +c: Yes(corner(w, h, px, py, qx, qy))) -> Z.Corner(w, h, px, py, qx, qy):
  +E = {Nat.is_eq(px, qx) && Nat.is_eq(py, qy) : Bool}
  +N = {Bool.not(ends(w, px)) && Bool.not(ends(h, py)) : Bool}
  +e = {Z.left(E, N, c) : Yes(E)}
  +n = {Z.right(E, N, c) : Yes(N)}
  ((A.eq_of_is_eq(px, qx, Z.left(Nat.is_eq(px, qx), Nat.is_eq(py, qy), e)), A.eq_of_is_eq(py, qy, Z.right(Nat.is_eq(px, qx), Nat.is_eq(py, qy), e))),
    (not_yes(ends(w, px), Z.left(Bool.not(ends(w, px)), Bool.not(ends(h, py)), n)), not_yes(ends(h, py), Z.right(Bool.not(ends(w, px)), Bool.not(ends(h, py)), n))))

# ---- Counted from the corner of the box ----

def edge(+l: Nat, +r: Nat, +k: Nat, +a: Yes(Nat.is_le(l, k)), +b: Yes(Nat.is_lt(1n+k, r))) -> Yes(Nat.is_lt(1n+Nat.sub(k, l), Nat.sub(r, l))):
  %Z.suc_sub(l, k, a) : Yes(Nat.is_lt(_, Nat.sub(r, l)))
  Z.lt_sub(l, 1n+k, r, A.le_trans(l, k, 1n+k, a, A.le_succ(k)), b)

def on_sub(+l: Nat, +d: Nat, +x: Nat, +y: Nat, +kx: Nat, +ky: Nat, +a: Yes(Nat.is_le(l, x)), +b: Yes(Nat.is_le(d, y)), +c: Yes(Nat.is_le(l, kx)), +e: Yes(Nat.is_le(d, ky)), +n: No(on(x, y, kx, ky))) ->
    No(on(Nat.sub(x, l), Nat.sub(y, d), Nat.sub(kx, l), Nat.sub(ky, d))):
  %Z.pair_sub(l, x, kx, a, c) : No(_ && M.inside(Nat.sub(y, d), Nat.sub(ky, d), 2n))
  %Z.pair_sub(d, y, ky, b, e) : No(M.inside(x, kx, 2n) && _)
  n

def meets_sub(+l: Nat, +d: Nat, +kx: Nat, +ky: Nat, +lx: Nat, +ly: Nat, +a: Yes(Nat.is_le(l, kx)), +b: Yes(Nat.is_le(d, ky)), +c: Yes(Nat.is_le(l, lx)), +e: Yes(Nat.is_le(d, ly)), +n: No(meets(kx, ky, lx, ly))) ->
    No(meets(Nat.sub(kx, l), Nat.sub(ky, d), Nat.sub(lx, l), Nat.sub(ly, d))):
  +kx1 = {Nat.sub(kx, l) : Nat}
  +ky1 = {Nat.sub(ky, d) : Nat}
  +lx1 = {Nat.sub(lx, l) : Nat}
  +ly1 = {Nat.sub(ly, d) : Nat}
  %Z.pair_sub(l, kx, lx, a, c) : No((_ || M.inside(lx1, kx1, 2n)) && (M.inside(ky1, ly1, 2n) || M.inside(ly1, ky1, 2n)))
  %Z.pair_sub(l, lx, kx, c, a) : No((M.inside(kx, lx, 2n) || _) && (M.inside(ky1, ly1, 2n) || M.inside(ly1, ky1, 2n)))
  %Z.pair_sub(d, ky, ly, b, e) : No((M.inside(kx, lx, 2n) || M.inside(lx, kx, 2n)) && (_ || M.inside(ly1, ky1, 2n)))
  %Z.pair_sub(d, ly, ky, e, b) : No((M.inside(kx, lx, 2n) || M.inside(lx, kx, 2n)) && (M.inside(ky, ly, 2n) || _))
  n

# A second kiln at lx, ly that doesn't stand on the first.
def Second(+b: B.Bounds, +kx: Nat, +ky: Nat, +lx: Nat, +ly: Nat) -> Data:
  Both(Both(Yes(Z.cell_in(b, lx, ly)), Yes(Z.cell_in(b, 1n+lx, 1n+ly))), No(meets(kx, ky, lx, ly)))

# In a box of fewer than 12 tiles with two kilns and a node at gx, gy, all
# other places are one, in a corner.
def port(+l: Nat, +d: Nat, +r: Nat, +t: Nat, +kx: Nat, +ky: Nat, +lx: Nat, +ly: Nat, +gx: Nat, +gy: Nat, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat,
  +k: Yes(Z.cell_in(B.Bounds{l, d, r, t}, kx, ky)), +k1: Yes(Z.cell_in(B.Bounds{l, d, r, t}, 1n+kx, 1n+ky)), +s: Second(B.Bounds{l, d, r, t}, kx, ky, lx, ly), +tiny: Yes(Nat.is_lt(F.area_of(B.Bounds{l, d, r, t}), 12n)),
  +g: Yes(Z.cell_in(B.Bounds{l, d, r, t}, gx, gy)), +gk: No(on(gx, gy, kx, ky)), +gl: No(on(gx, gy, lx, ly)),
  +p: Yes(Z.cell_in(B.Bounds{l, d, r, t}, px, py)), +pk: No(on(px, py, kx, ky)), +pl: No(on(px, py, lx, ly)), +pg: No(same(px, py, gx, gy)),
  +q: Yes(Z.cell_in(B.Bounds{l, d, r, t}, qx, qy)), +qk: No(on(qx, qy, kx, ky)), +ql: No(on(qx, qy, lx, ly)), +qg: No(same(qx, qy, gx, gy))) -> Z.Port(l, d, r, t, px, py, qx, qy):
  +bb = {B.Bounds{l, d, r, t} : B.Bounds}
  +w = {Nat.sub(r, l) : Nat}
  +h = {Nat.sub(t, d) : Nat}
  +li = {M.fst(Yes(Z.cell_in(bb, lx, ly)), Yes(Z.cell_in(bb, 1n+lx, 1n+ly)), M.fst(Both(Yes(Z.cell_in(bb, lx, ly)), Yes(Z.cell_in(bb, 1n+lx, 1n+ly))), No(meets(kx, ky, lx, ly)), s)) : Yes(Z.cell_in(bb, lx, ly))}
  +l1 = {M.snd(Yes(Z.cell_in(bb, lx, ly)), Yes(Z.cell_in(bb, 1n+lx, 1n+ly)), M.fst(Both(Yes(Z.cell_in(bb, lx, ly)), Yes(Z.cell_in(bb, 1n+lx, 1n+ly))), No(meets(kx, ky, lx, ly)), s)) : Yes(Z.cell_in(bb, 1n+lx, 1n+ly))}
  +mt = {M.snd(Both(Yes(Z.cell_in(bb, lx, ly)), Yes(Z.cell_in(bb, 1n+lx, 1n+ly))), No(meets(kx, ky, lx, ly)), s) : No(meets(kx, ky, lx, ly))}
  +kl = {Z.in_l(l, d, r, t, kx, ky, k) : Yes(Nat.is_le(l, kx))}
  +kd = {Z.in_d(l, d, r, t, kx, ky, k) : Yes(Nat.is_le(d, ky))}
  +ll = {Z.in_l(l, d, r, t, lx, ly, li) : Yes(Nat.is_le(l, lx))}
  +ld = {Z.in_d(l, d, r, t, lx, ly, li) : Yes(Nat.is_le(d, ly))}
  +gll = {Z.in_l(l, d, r, t, gx, gy, g) : Yes(Nat.is_le(l, gx))}
  +gd = {Z.in_d(l, d, r, t, gx, gy, g) : Yes(Nat.is_le(d, gy))}
  +pll = {Z.in_l(l, d, r, t, px, py, p) : Yes(Nat.is_le(l, px))}
  +pd = {Z.in_d(l, d, r, t, px, py, p) : Yes(Nat.is_le(d, py))}
  +qll = {Z.in_l(l, d, r, t, qx, qy, q) : Yes(Nat.is_le(l, qx))}
  +qd = {Z.in_d(l, d, r, t, qx, qy, q) : Yes(Nat.is_le(d, qy))}
  +e1 = {edge(l, r, kx, kl, Z.in_r(l, d, r, t, 1n+kx, 1n+ky, k1)) : Yes(Nat.is_lt(1n+Nat.sub(kx, l), w))}
  +e2 = {edge(d, t, ky, kd, Z.in_t(l, d, r, t, 1n+kx, 1n+ky, k1)) : Yes(Nat.is_lt(1n+Nat.sub(ky, d), h))}
  +e3 = {edge(l, r, lx, ll, Z.in_r(l, d, r, t, 1n+lx, 1n+ly, l1)) : Yes(Nat.is_lt(1n+Nat.sub(lx, l), w))}
  +e4 = {edge(d, t, ly, ld, Z.in_t(l, d, r, t, 1n+lx, 1n+ly, l1)) : Yes(Nat.is_lt(1n+Nat.sub(ly, d), h))}
  +ig = {in_field(w, h, Nat.sub(gx, l), Nat.sub(gy, d), Z.lt_sub(l, gx, r, gll, Z.in_r(l, d, r, t, gx, gy, g)), Z.lt_sub(d, gy, t, gd, Z.in_t(l, d, r, t, gx, gy, g))) : Yes(in_list(field(w, h), Nat.sub(gx, l), Nat.sub(gy, d)))}
  +ip = {in_field(w, h, Nat.sub(px, l), Nat.sub(py, d), Z.lt_sub(l, px, r, pll, Z.in_r(l, d, r, t, px, py, p)), Z.lt_sub(d, py, t, pd, Z.in_t(l, d, r, t, px, py, p))) : Yes(in_list(field(w, h), Nat.sub(px, l), Nat.sub(py, d)))}
  +iq = {in_field(w, h, Nat.sub(qx, l), Nat.sub(qy, d), Z.lt_sub(l, qx, r, qll, Z.in_r(l, d, r, t, qx, qy, q)), Z.lt_sub(d, qy, t, qd, Z.in_t(l, d, r, t, qx, qy, q))) : Yes(in_list(field(w, h), Nat.sub(qx, l), Nat.sub(qy, d)))}
  Z.port_go(l, d, r, t, px, py, qx, qy, p, q,
    corner_is(w, h, Nat.sub(px, l), Nat.sub(py, d), Nat.sub(qx, l), Nat.sub(qy, d),
      scanned(w, h, Nat.sub(kx, l), Nat.sub(ky, d), Nat.sub(lx, l), Nat.sub(ly, d), Nat.sub(gx, l), Nat.sub(gy, d), Nat.sub(px, l), Nat.sub(py, d), Nat.sub(qx, l), Nat.sub(qy, d),
        small(w, h, Nat.sub(kx, l), Nat.sub(ky, d), e1, e2, tiny), e1, e2, e3, e4, meets_sub(l, d, kx, ky, lx, ly, kl, kd, ll, ld, mt),
        ig, on_sub(l, d, gx, gy, kx, ky, gll, gd, kl, kd, gk), on_sub(l, d, gx, gy, lx, ly, gll, gd, ll, ld, gl),
        ip, free_of(Nat.sub(px, l), Nat.sub(py, d), Nat.sub(kx, l), Nat.sub(ky, d), Nat.sub(lx, l), Nat.sub(ly, d), Nat.sub(gx, l), Nat.sub(gy, d),
          on_sub(l, d, px, py, kx, ky, pll, pd, kl, kd, pk), on_sub(l, d, px, py, lx, ly, pll, pd, ll, ld, pl), Z.off_sub(l, d, r, t, gx, gy, px, py, g, p, pg)),
        iq, free_of(Nat.sub(qx, l), Nat.sub(qy, d), Nat.sub(kx, l), Nat.sub(ky, d), Nat.sub(lx, l), Nat.sub(ly, d), Nat.sub(gx, l), Nat.sub(gy, d),
          on_sub(l, d, qx, qy, kx, ky, qll, qd, kl, kd, qk), on_sub(l, d, qx, qy, lx, ly, qll, qd, ll, ld, ql), Z.off_sub(l, d, r, t, gx, gy, qx, qy, g, q, qg)))))

# ---- Two kilns in the print ----

def Two(+ts: +List<G.Tile>) -> Data:
  Sigma<&2, &2, Nat, x => Sigma<&2, &2, Nat, y => Sigma<&2, &2, Nat, u => Sigma<&2, &2, Nat, v => Both(Both(Yes(Z.stands(ts, x, y)), Yes(Z.stands(ts, u, v))), No(meets(x, y, u, v)))>>>>

def two_later(+t: G.Tile, +r: +List<G.Tile>, f: Two(r)) -> Two(t <> r):
  (+x, a) = f
  (+y, b) = a
  (+u, c) = b
  (+v, d) = c
  +s = {d : Both(Both(Yes(Z.stands(r, x, y)), Yes(Z.stands(r, u, v))), No(meets(x, y, u, v)))}
  +k = {M.fst(Both(Yes(Z.stands(r, x, y)), Yes(Z.stands(r, u, v))), No(meets(x, y, u, v)), s) : Both(Yes(Z.stands(r, x, y)), Yes(Z.stands(r, u, v)))}
  (x, (y, (u, (v, ((Z.or_in(Z.isa(0n, t) && Z.foot(t, x, y), Z.stands(r, x, y), M.fst(Yes(Z.stands(r, x, y)), Yes(Z.stands(r, u, v)), k)),
    Z.or_in(Z.isa(0n, t) && Z.foot(t, u, v), Z.stands(r, u, v), M.snd(Yes(Z.stands(r, x, y)), Yes(Z.stands(r, u, v)), k))), M.snd(Both(Yes(Z.stands(r, x, y)), Yes(Z.stands(r, u, v))), No(meets(x, y, u, v)), s))))))

# No place is under both kilns.
def one_place(+k: G.Maker, +x: Nat, +y: Nat, +rot: Game.Rot, +item: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +links: +List<Game.Link>, +r: +List<G.Tile>, +u: Nat, +v: Nat, +a: Nat, +c: Nat,
  +n: {G.maker_size(k) == 2n : Nat}, +ap: Yes(G.apart(G.shift(G.Tile{G.Factory{k}, x, y, rot, item, to, links} <> r))), +s: Yes(Z.stands(r, u, v)), +i: Yes(on(a, c, x, y)), +j: Yes(on(a, c, u, v))) -> Empty:
  +p = {G.Tile{G.Factory{k}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)} : G.Tile}
  Z.empty(Z.cov(G.shift(r), 4n+a, 4n+c),
    Z.none_there(G.shift(r), p, 4n+a, 4n+c, Z.left(G.clear_of(G.shift(r), p), G.apart(G.shift(r)), ap),
      (%Equal.sym(Nat, G.maker_size(k), 2n, n) : Yes(M.inside(a, x, _) && M.inside(c, y, _)); i)),
    Z.has_cov(0n, G.shift(r), 4n+a, 4n+c, Z.has_moved(0n, r, a, c, Z.under(r, u, v, a, c, s, j))))

def two_here(+k: G.Maker, +x: Nat, +y: Nat, +rot: Game.Rot, +item: Maybe<&2, Nat>, +to: Maybe<&2, Game.Link>, +links: +List<Game.Link>, +r: +List<G.Tile>,
  +z: Both({G.maker_size(k) == 2n : Nat}, Yes(G.power_of(k))), +ap: Yes(G.apart(G.shift(G.Tile{G.Factory{k}, x, y, rot, item, to, links} <> r))), f: Z.Fed(r)) -> Two(G.Tile{G.Factory{k}, x, y, rot, item, to, links} <> r):
  (+u, g) = f
  (+v, h) = g
  (pw, +s) = h
  +n = {M.fst({G.maker_size(k) == 2n : Nat}, Yes(G.power_of(k)), z) : {G.maker_size(k) == 2n : Nat}}
  +t = {G.Tile{G.Factory{k}, x, y, rot, item, to, links} : G.Tile}
  +X = {M.inside(x, u, 2n) || M.inside(u, x, 2n) : Bool}
  +Y = {M.inside(y, v, 2n) || M.inside(v, y, 2n) : Bool}
  +fx = {Z.first_in(x) : Yes(M.inside(x, x, 2n))}
  +fy = {Z.first_in(y) : Yes(M.inside(y, y, 2n))}
  +fu = {Z.first_in(u) : Yes(M.inside(u, u, 2n))}
  +fv = {Z.first_in(v) : Yes(M.inside(v, v, 2n))}
  (x, (y, (u, (v, ((Z.or_a(Nat.is_eq(G.maker_size(k), 2n) && (Nat.is_eq(x, x) && Nat.is_eq(y, y)), Z.stands(r, x, y),
      Z.both(Nat.is_eq(G.maker_size(k), 2n), Nat.is_eq(x, x) && Nat.is_eq(y, y), Z.eq_yes(G.maker_size(k), 2n, n), Z.both(Nat.is_eq(x, x), Nat.is_eq(y, y), A.is_eq_refl(x), A.is_eq_refl(y)))),
    Z.or_in(Z.isa(0n, t) && Z.foot(t, u, v), Z.stands(r, u, v), s)),
    Z.never(X && Y, +m => Z.or_split(M.inside(x, u, 2n), M.inside(u, x, 2n), Empty, Z.left(X, Y, m),
      +e => Z.or_split(M.inside(y, v, 2n), M.inside(v, y, 2n), Empty, Z.right(X, Y, m),
        +o => one_place(k, x, y, rot, item, to, links, r, u, v, x, y, n, ap, s, Z.both(M.inside(x, x, 2n), M.inside(y, y, 2n), fx, fy), Z.both(M.inside(x, u, 2n), M.inside(y, v, 2n), e, o)),
        +o => one_place(k, x, y, rot, item, to, links, r, u, v, x, v, n, ap, s, Z.both(M.inside(x, x, 2n), M.inside(v, y, 2n), fx, o), Z.both(M.inside(x, u, 2n), M.inside(v, v, 2n), e, fv))),
      +e => Z.or_split(M.inside(y, v, 2n), M.inside(v, y, 2n), Empty, Z.right(X, Y, m),
        +o => one_place(k, x, y, rot, item, to, links, r, u, v, u, y, n, ap, s, Z.both(M.inside(u, x, 2n), M.inside(y, y, 2n), e, fy), Z.both(M.inside(u, u, 2n), M.inside(y, v, 2n), fu, o)),
        +o => one_place(k, x, y, rot, item, to, links, r, u, v, u, v, n, ap, s, Z.both(M.inside(u, x, 2n), M.inside(v, y, 2n), e, o), Z.both(M.inside(u, u, 2n), M.inside(v, v, 2n), fu, fv))))))))))

# A print whose blocks are apart, with two makers or more.
def two_in(ts: +List<G.Tile>, +kn: Yes(L.all_known(ts, Rs.metaglass())), +ap: Yes(G.apart(G.shift(ts))), +some: Yes(Nat.is_lt(1n, L.makers(ts)))) -> Two(ts):
  match ts:
    case Nil{}:
      Empty.absurd(Two(Nil{}), M.clash(some))
    case Con{G.Tile{G.Factory{+k}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_here(k, x, y, rot, item, to, links, r, Z.kiln_size(k, Z.left(L.one_of([Rs.kiln()], k), L.set_ok(item, Rs.metaglass()), Z.left(L.one_of([Rs.kiln()], k) && L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn))), ap,
        Z.kiln_in(r, Z.right(L.one_of([Rs.kiln()], k) && L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), some))
    case Con{G.Tile{G.Node{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Node{}, x, y, rot, item, to, links}, r, two_in(r, Z.right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), Z.right(G.clear_of(G.shift(r), G.Tile{G.Node{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), ap), some))
    case Con{G.Tile{G.Large{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Large{}, x, y, rot, item, to, links}, r, two_in(r, Z.right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), Z.right(G.clear_of(G.shift(r), G.Tile{G.Large{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), ap), some))
    case Con{G.Tile{G.Conveyor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Conveyor{}, x, y, rot, item, to, links}, r, two_in(r, Z.right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), Z.right(G.clear_of(G.shift(r), G.Tile{G.Conveyor{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), ap), some))
    case Con{G.Tile{G.Titanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Titanium{}, x, y, rot, item, to, links}, r, two_in(r, Z.right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), Z.right(G.clear_of(G.shift(r), G.Tile{G.Titanium{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), ap), some))
    case Con{G.Tile{G.Armored{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Armored{}, x, y, rot, item, to, links}, r, two_in(r, Z.right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), Z.right(G.clear_of(G.shift(r), G.Tile{G.Armored{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), ap), some))
    case Con{G.Tile{G.Plastanium{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Plastanium{}, x, y, rot, item, to, links}, r, two_in(r, Z.right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), Z.right(G.clear_of(G.shift(r), G.Tile{G.Plastanium{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), ap), some))
    case Con{G.Tile{G.Junction{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Junction{}, x, y, rot, item, to, links}, r, two_in(r, Z.right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), Z.right(G.clear_of(G.shift(r), G.Tile{G.Junction{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), ap), some))
    case Con{G.Tile{G.Bridge{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Bridge{}, x, y, rot, item, to, links}, r, two_in(r, Z.right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), Z.right(G.clear_of(G.shift(r), G.Tile{G.Bridge{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), ap), some))
    case Con{G.Tile{G.Phase{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Phase{}, x, y, rot, item, to, links}, r, two_in(r, Z.right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), Z.right(G.clear_of(G.shift(r), G.Tile{G.Phase{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), ap), some))
    case Con{G.Tile{G.Sorter{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Sorter{}, x, y, rot, item, to, links}, r, two_in(r, Z.right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), Z.right(G.clear_of(G.shift(r), G.Tile{G.Sorter{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), ap), some))
    case Con{G.Tile{G.Inverted{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Inverted{}, x, y, rot, item, to, links}, r, two_in(r, Z.right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), Z.right(G.clear_of(G.shift(r), G.Tile{G.Inverted{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), ap), some))
    case Con{G.Tile{G.Router{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Router{}, x, y, rot, item, to, links}, r, two_in(r, Z.right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), Z.right(G.clear_of(G.shift(r), G.Tile{G.Router{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), ap), some))
    case Con{G.Tile{G.Distributor{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Distributor{}, x, y, rot, item, to, links}, r, two_in(r, Z.right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), Z.right(G.clear_of(G.shift(r), G.Tile{G.Distributor{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), ap), some))
    case Con{G.Tile{G.Overflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Overflow{}, x, y, rot, item, to, links}, r, two_in(r, Z.right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), Z.right(G.clear_of(G.shift(r), G.Tile{G.Overflow{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), ap), some))
    case Con{G.Tile{G.Underflow{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Underflow{}, x, y, rot, item, to, links}, r, two_in(r, Z.right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), Z.right(G.clear_of(G.shift(r), G.Tile{G.Underflow{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), ap), some))
    case Con{G.Tile{G.Unloader{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Unloader{}, x, y, rot, item, to, links}, r, two_in(r, Z.right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), Z.right(G.clear_of(G.shift(r), G.Tile{G.Unloader{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), ap), some))
    case Con{G.Tile{G.Driver{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Driver{}, x, y, rot, item, to, links}, r, two_in(r, Z.right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), Z.right(G.clear_of(G.shift(r), G.Tile{G.Driver{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), ap), some))
    case Con{G.Tile{G.Void{}, +x, +y, +rot, +item, +to, +links}, +r}:
      two_later(G.Tile{G.Void{}, x, y, rot, item, to, links}, r, two_in(r, Z.right(L.set_ok(item, Rs.metaglass()), L.all_known(r, Rs.metaglass()), kn), Z.right(G.clear_of(G.shift(r), G.Tile{G.Void{}, 4n+x, 4n+y, rot, item, B.shift_to(to), B.shift_links(links)}), G.apart(G.shift(r)), ap), some))

# ---- Together ----

# A port of the print, off both kilns and the node, on the rim.
def Gate(+b: B.Bounds, +kx: Nat, +ky: Nat, +lx: Nat, +ly: Nat, +gx: Nat, +gy: Nat, +x: Nat, +y: Nat, +f: Game.Rot) -> Data:
  Both(Z.Gate(b, kx, ky, gx, gy, x, y, f), No(on(x, y, lx, ly)))

def by_gates(+b: B.Bounds, +kx: Nat, +ky: Nat, +lx: Nat, +ly: Nat, +gx: Nat, +gy: Nat, +x: Nat, +y: Nat, +f: Game.Rot, +z: Gate(b, kx, ky, lx, ly, gx, gy, x, y, f)) -> Z.Gate(b, kx, ky, gx, gy, x, y, f):
  M.fst(Z.Gate(b, kx, ky, gx, gy, x, y, f), No(on(x, y, lx, ly)), z)

def cell_of(+b: B.Bounds, +kx: Nat, +ky: Nat, +x: Nat, +y: Nat, z: Z.Site(b, kx, ky, x, y)) -> Yes(Z.cell_in(b, x, y)):
  M.fst(Yes(Z.cell_in(b, x, y)), No(on(x, y, kx, ky)), z)

def off_of(+b: B.Bounds, +kx: Nat, +ky: Nat, +x: Nat, +y: Nat, z: Z.Site(b, kx, ky, x, y)) -> No(on(x, y, kx, ky)):
  M.snd(Yes(Z.cell_in(b, x, y)), No(on(x, y, kx, ky)), z)

def port_at(+l: Nat, +d: Nat, +r: Nat, +t: Nat, +kx: Nat, +ky: Nat, +lx: Nat, +ly: Nat, +gx: Nat, +gy: Nat, +x: Nat, +y: Nat, +f: Game.Rot, +p: Nat, +q: Nat, +e: Game.Rot,
  +k: Yes(Z.cell_in(B.Bounds{l, d, r, t}, kx, ky)), +k1: Yes(Z.cell_in(B.Bounds{l, d, r, t}, 1n+kx, 1n+ky)), +s: Second(B.Bounds{l, d, r, t}, kx, ky, lx, ly), +tiny: Yes(Nat.is_lt(F.area_of(B.Bounds{l, d, r, t}), 12n)),
  +g: Z.Site(B.Bounds{l, d, r, t}, kx, ky, gx, gy), +gl: No(on(gx, gy, lx, ly)),
  +a: Gate(B.Bounds{l, d, r, t}, kx, ky, lx, ly, gx, gy, x, y, f), +c: Gate(B.Bounds{l, d, r, t}, kx, ky, lx, ly, gx, gy, p, q, e)) -> Z.Port(l, d, r, t, x, y, p, q):
  +bb = {B.Bounds{l, d, r, t} : B.Bounds}
  +a1 = {by_gates(bb, kx, ky, lx, ly, gx, gy, x, y, f, a) : Z.Gate(bb, kx, ky, gx, gy, x, y, f)}
  +c1 = {by_gates(bb, kx, ky, lx, ly, gx, gy, p, q, e, c) : Z.Gate(bb, kx, ky, gx, gy, p, q, e)}
  port(l, d, r, t, kx, ky, lx, ly, gx, gy, x, y, p, q, k, k1, s, tiny, cell_of(bb, kx, ky, gx, gy, g), off_of(bb, kx, ky, gx, gy, g), gl,
    cell_of(bb, kx, ky, x, y, Z.gate_site(bb, kx, ky, gx, gy, x, y, f, a1)), off_of(bb, kx, ky, x, y, Z.gate_site(bb, kx, ky, gx, gy, x, y, f, a1)), M.snd(Z.Gate(bb, kx, ky, gx, gy, x, y, f), No(on(x, y, lx, ly)), a), Z.gate_off(bb, kx, ky, gx, gy, x, y, f, a1),
    cell_of(bb, kx, ky, p, q, Z.gate_site(bb, kx, ky, gx, gy, p, q, e, c1)), off_of(bb, kx, ky, p, q, Z.gate_site(bb, kx, ky, gx, gy, p, q, e, c1)), M.snd(Z.Gate(bb, kx, ky, gx, gy, p, q, e), No(on(p, q, lx, ly)), c), Z.gate_off(bb, kx, ky, gx, gy, p, q, e, c1))

# Three ports with different places or sides don't fit.
def no_three(b: B.Bounds, +kx: Nat, +ky: Nat, +lx: Nat, +ly: Nat, +gx: Nat, +gy: Nat, +x: Nat, +y: Nat, +f: Game.Rot, +p: Nat, +q: Nat, +g: Game.Rot, +u: Nat, +v: Nat, +h: Game.Rot,
  +k: Yes(Z.cell_in(b, kx, ky)), +k1: Yes(Z.cell_in(b, 1n+kx, 1n+ky)), +small: Yes(Nat.is_lt(F.area_of(b), 12n)), +s: Second(b, kx, ky, lx, ly), +n: Z.Site(b, kx, ky, gx, gy), +nl: No(on(gx, gy, lx, ly)),
  +a: Gate(b, kx, ky, lx, ly, gx, gy, x, y, f), +c: Gate(b, kx, ky, lx, ly, gx, gy, p, q, g), +e: Gate(b, kx, ky, lx, ly, gx, gy, u, v, h),
  t: Z.Twins(x, y, f, p, q, g), t2: Z.Twins(x, y, f, u, v, h), t3: Z.Twins(p, q, g, u, v, h)) -> Empty:
  match b:
    case B.Bounds{+l, +d, +r, +w}:
      +bb = {B.Bounds{l, d, r, w} : B.Bounds}
      +z = {port_at(l, d, r, w, kx, ky, lx, ly, gx, gy, x, y, f, p, q, g, k, k1, s, small, n, nl, a, c) : Z.Port(l, d, r, w, x, y, p, q)}
      +z2 = {port_at(l, d, r, w, kx, ky, lx, ly, gx, gy, x, y, f, u, v, h, k, k1, s, small, n, nl, a, e) : Z.Port(l, d, r, w, x, y, u, v)}
      +X = {Nat.is_le(r, 1n+x) && Nat.is_le(x, l) : Bool}
      +Y = {Nat.is_le(w, 1n+y) && Nat.is_le(y, d) : Bool}
      +same = {M.fst(Both({x == p : Nat}, {y == q : Nat}), Both(No(X), No(Y)), z) : Both({x == p : Nat}, {y == q : Nat})}
      +same2 = {M.fst(Both({x == u : Nat}, {y == v : Nat}), Both(No(X), No(Y)), z2) : Both({x == u : Nat}, {y == v : Nat})}
      +xp = {M.fst({x == p : Nat}, {y == q : Nat}, same) : {x == p : Nat}}
      +yq = {M.snd({x == p : Nat}, {y == q : Nat}, same) : {y == q : Nat}}
      +xu = {M.fst({x == u : Nat}, {y == v : Nat}, same2) : {x == u : Nat}}
      +yv = {M.snd({x == u : Nat}, {y == v : Nat}, same2) : {y == v : Nat}}
      +ends = {M.snd(Both({x == p : Nat}, {y == q : Nat}), Both(No(X), No(Y)), z) : Both(No(X), No(Y))}
      +m1 = {M.fst(No(X), No(Y), ends) : No(X)}
      +m2 = {M.snd(No(X), No(Y), ends) : No(Y)}
      +o1 = {Z.gate_out(bb, kx, ky, gx, gy, x, y, f, by_gates(bb, kx, ky, lx, ly, gx, gy, x, y, f, a)) : Yes(B.looks_out(bb, x, y, f))}
      +o2 = {(%Equal.sym(Nat, x, p, xp) : Yes(B.looks_out(bb, _, y, g)); %Equal.sym(Nat, y, q, yq) : Yes(B.looks_out(bb, p, _, g)); Z.gate_out(bb, kx, ky, gx, gy, p, q, g, by_gates(bb, kx, ky, lx, ly, gx, gy, p, q, g, c))) : Yes(B.looks_out(bb, x, y, g))}
      +o3 = {(%Equal.sym(Nat, x, u, xu) : Yes(B.looks_out(bb, _, y, h)); %Equal.sym(Nat, y, v, yv) : Yes(B.looks_out(bb, u, _, h)); Z.gate_out(bb, kx, ky, gx, gy, u, v, h, by_gates(bb, kx, ky, lx, ly, gx, gy, u, v, h, e))) : Yes(B.looks_out(bb, x, y, h))}
      Z.two_alike(Z.across(f), Z.across(g), Z.across(h),
        s => t(xp, yq, Z.one_side(f, g, l, d, r, w, x, y, m1, m2, o1, o2, s)),
        s => t2(xu, yv, Z.one_side(f, h, l, d, r, w, x, y, m1, m2, o1, o3, s)),
        s => t3(Equal.trans(Nat, p, x, u, Equal.sym(Nat, x, p, xp), xu), Equal.trans(Nat, q, y, v, Equal.sym(Nat, y, q, yq), yv), Z.one_side(g, h, l, d, r, w, x, y, m1, m2, o2, o3, s)))

def gate_at(+ts: +List<G.Tile>, +kx: Nat, +ky: Nat, +lx: Nat, +ly: Nat, +gx: Nat, +gy: Nat, +x: Nat, +y: Nat, +f: Game.Rot, +h: Yes(G.apart(G.shift(ts))), +k: Yes(Z.stands(ts, kx, ky)), +l: Yes(Z.stands(ts, lx, ly)), +g: Yes(Z.has(1n, ts, gx, gy)), +a: Yes(Z.has(2n, ts, x, y)),
  o: Yes(B.looks_out(L.bounds(ts), x, y, f))) -> Gate(L.bounds(ts), kx, ky, lx, ly, gx, gy, x, y, f):
  (Z.gate_at(ts, kx, ky, gx, gy, x, y, f, h, k, g, a, o), off_of(L.bounds(ts), lx, ly, x, y, Z.site_at(2n, ts, lx, ly, x, y, h, {==}, {==}, l, a)))

def crowded(+ts: +List<G.Tile>, +ins: +List<G.Inlet>, +u: Nat, +v: Nat, +dir: Game.Rot, +r: +List<P.Outlet>, +grid: +List<Game.Link>, +gx: Nat, +gy: Nat, two: Two(ts), lead: Z.Source(ins, ts, L.bounds(ts), 0n), sand: Z.Source(ins, ts, L.bounds(ts), 2n),
  +h: Yes(G.apart(Z.plot(ts, ins, P.Outlet{u, v, dir} <> r, grid))), +g: Yes(Z.has(1n, ts, gx, gy)), +o: Yes(Z.has(2n, ts, u, v)), +lo: Yes(B.looks_out(L.bounds(ts), u, v, dir)), +small: Yes(Nat.is_lt(F.area_of(L.bounds(ts)), 12n))) -> Empty:
  (+kx, t1) = two
  (+ky, t2) = t1
  (+lx, t3) = t2
  (+ly, t4) = t3
  (+x, a1) = lead
  (+y, a2) = a1
  (+f, a3) = a2
  (+p, b1) = sand
  (+q, b2) = b1
  (+e, b3) = b2
  +w1 = {a3 : Both(Yes(Z.here(ins, 0n, x, y, f)), Both(Yes(Z.has(2n, ts, x, y)), Yes(B.looks_out(L.bounds(ts), x, y, f))))}
  +h1 = {M.fst(Yes(Z.here(ins, 0n, x, y, f)), Both(Yes(Z.has(2n, ts, x, y)), Yes(B.looks_out(L.bounds(ts), x, y, f))), w1) : Yes(Z.here(ins, 0n, x, y, f))}
  +v1 = {M.snd(Yes(Z.here(ins, 0n, x, y, f)), Both(Yes(Z.has(2n, ts, x, y)), Yes(B.looks_out(L.bounds(ts), x, y, f))), w1) : Both(Yes(Z.has(2n, ts, x, y)), Yes(B.looks_out(L.bounds(ts), x, y, f)))}
  +c1 = {M.fst(Yes(Z.has(2n, ts, x, y)), Yes(B.looks_out(L.bounds(ts), x, y, f)), v1) : Yes(Z.has(2n, ts, x, y))}
  +l1 = {M.snd(Yes(Z.has(2n, ts, x, y)), Yes(B.looks_out(L.bounds(ts), x, y, f)), v1) : Yes(B.looks_out(L.bounds(ts), x, y, f))}
  +w2 = {b3 : Both(Yes(Z.here(ins, 2n, p, q, e)), Both(Yes(Z.has(2n, ts, p, q)), Yes(B.looks_out(L.bounds(ts), p, q, e))))}
  +h2 = {M.fst(Yes(Z.here(ins, 2n, p, q, e)), Both(Yes(Z.has(2n, ts, p, q)), Yes(B.looks_out(L.bounds(ts), p, q, e))), w2) : Yes(Z.here(ins, 2n, p, q, e))}
  +v2 = {M.snd(Yes(Z.here(ins, 2n, p, q, e)), Both(Yes(Z.has(2n, ts, p, q)), Yes(B.looks_out(L.bounds(ts), p, q, e))), w2) : Both(Yes(Z.has(2n, ts, p, q)), Yes(B.looks_out(L.bounds(ts), p, q, e)))}
  +c2 = {M.fst(Yes(Z.has(2n, ts, p, q)), Yes(B.looks_out(L.bounds(ts), p, q, e)), v2) : Yes(Z.has(2n, ts, p, q))}
  +l2 = {M.snd(Yes(Z.has(2n, ts, p, q)), Yes(B.looks_out(L.bounds(ts), p, q, e)), v2) : Yes(B.looks_out(L.bounds(ts), p, q, e))}
  +t5 = {t4 : Both(Both(Yes(Z.stands(ts, kx, ky)), Yes(Z.stands(ts, lx, ly))), No(meets(kx, ky, lx, ly)))}
  +t6 = {M.fst(Both(Yes(Z.stands(ts, kx, ky)), Yes(Z.stands(ts, lx, ly))), No(meets(kx, ky, lx, ly)), t5) : Both(Yes(Z.stands(ts, kx, ky)), Yes(Z.stands(ts, lx, ly)))}
  +mt = {M.snd(Both(Yes(Z.stands(ts, kx, ky)), Yes(Z.stands(ts, lx, ly))), No(meets(kx, ky, lx, ly)), t5) : No(meets(kx, ky, lx, ly))}
  +k = {M.fst(Yes(Z.stands(ts, kx, ky)), Yes(Z.stands(ts, lx, ly)), t6) : Yes(Z.stands(ts, kx, ky))}
  +l = {M.snd(Yes(Z.stands(ts, kx, ky)), Yes(Z.stands(ts, lx, ly)), t6) : Yes(Z.stands(ts, lx, ly))}
  +us = {P.Outlet{u, v, dir} <> r : +List<P.Outlet>}
  +n = {G.tlen(G.shift(ts)) : Nat}
  +ap = {Z.apart_print(ts, ins, us, grid, h) : Yes(G.apart(G.shift(ts)))}
  no_three(L.bounds(ts), kx, ky, lx, ly, gx, gy, x, y, f, p, q, e, u, v, dir,
    Z.in_box(0n, ts, kx, ky, Z.under(ts, kx, ky, kx, ky, k, Z.both(M.inside(kx, kx, 2n), M.inside(ky, ky, 2n), Z.first_in(kx), Z.first_in(ky)))),
    Z.in_box(0n, ts, 1n+kx, 1n+ky, Z.under(ts, kx, ky, 1n+kx, 1n+ky, k, Z.both(M.inside(1n+kx, kx, 2n), M.inside(1n+ky, ky, 2n), Z.corner_in(kx), Z.corner_in(ky)))),
    small, ((Z.in_box(0n, ts, lx, ly, Z.under(ts, lx, ly, lx, ly, l, Z.both(M.inside(lx, lx, 2n), M.inside(ly, ly, 2n), Z.first_in(lx), Z.first_in(ly)))),
    Z.in_box(0n, ts, 1n+lx, 1n+ly, Z.under(ts, lx, ly, 1n+lx, 1n+ly, l, Z.both(M.inside(1n+lx, lx, 2n), M.inside(1n+ly, ly, 2n), Z.corner_in(lx), Z.corner_in(ly))))), mt), Z.site_at(1n, ts, kx, ky, gx, gy, ap, {==}, {==}, k, g), off_of(L.bounds(ts), lx, ly, gx, gy, Z.site_at(1n, ts, lx, ly, gx, gy, ap, {==}, {==}, l, g)),
    gate_at(ts, kx, ky, lx, ly, gx, gy, x, y, f, ap, k, l, g, c1, l1), gate_at(ts, kx, ky, lx, ly, gx, gy, p, q, e, ap, k, l, g, c2, l2), gate_at(ts, kx, ky, lx, ly, gx, gy, u, v, dir, ap, k, l, g, o, lo),
    i => j => m => Z.no_twins(ins, us, G.shift(ts), grid, n, 0n, 2n, x, y, f, {==}, h1, Z.here_as(ins, 2n, p, q, e, x, y, f, i, j, m, h2), h),
    i => j => m => Z.no_loop(ins, r, G.shift(ts), grid, n, 0n, u, v, dir, Z.here_as(ins, 0n, x, y, f, u, v, dir, Equal.sym(Nat, x, u, i), Equal.sym(Nat, y, v, j), Equal.sym(Game.Rot, f, dir, m), h1), h),
    i => j => m => Z.no_loop(ins, r, G.shift(ts), grid, n, 2n, u, v, dir, Z.here_as(ins, 2n, p, q, e, u, v, dir, Equal.sym(Nat, p, u, i), Equal.sym(Nat, q, v, j), Equal.sym(Game.Rot, e, dir, m), h2), h))

def final(+ts: +List<G.Tile>, +ins: +List<G.Inlet>, outs: +List<P.Outlet>, +grid: +List<Game.Link>, so: Yes(B.some_outlet(outs)), node: Sigma<&2, &2, Nat, x => Sigma<&2, &2, Nat, y => Yes(Z.has(1n, ts, x, y))>>, two: Two(ts),
  lead: Z.Source(ins, ts, L.bounds(ts), 0n), sand: Z.Source(ins, ts, L.bounds(ts), 2n), +ok: Yes(L.outlets_ok(outs, ts, L.bounds(ts))), +h: Yes(G.apart(Z.plot(ts, ins, outs, grid))), small: Yes(Nat.is_lt(F.area_of(L.bounds(ts)), 12n))) -> Empty:
  match outs:
    case Nil{}:
      M.clash(so)
    case Con{P.Outlet{+u, +v, +dir}, +r}:
      (+gx, n1) = node
      (+gy, g) = n1
      +b = {L.bounds(ts) : B.Bounds}
      +s = {G.find(ts, 0n, u, v) : Maybe<&2, G.Spot>}
      +z = {Z.out_port(s, b, u, v, dir, Z.left(L.outlet_at(s, b, u, v, dir), L.outlets_ok(r, ts, b), ok)) : Both(Yes(Z.spot_isa(2n, s)), Yes(B.looks_out(b, u, v, dir)))}
      crowded(ts, ins, u, v, dir, r, grid, gx, gy, two, lead, sand, h, g, Z.found(2n, ts, 0n, u, v, M.fst(Yes(Z.spot_isa(2n, s)), Yes(B.looks_out(b, u, v, dir)), z)), M.snd(Yes(Z.spot_isa(2n, s)), Yes(B.looks_out(b, u, v, dir)), z), small)

def ended(b: Bool, +n: Nat, e: {Nat.is_le(12n, n) == b : Bool}, f: Yes(Nat.is_lt(n, 12n)) -> Empty) -> Yes(b):
  match b:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(Yes(False{}), f(A.lt_of_le_false(12n, n, e)))

# EVERY PRINT WITH TWO KILNS OR MORE HAS 12 TILES OR MORE. d: a design that
# keeps the rules for one copy's share w of the metaglass and any budget bs, w
# not zero. Small and large nodes are allowed.
law twelve:
  for +d: G.Design
  for +w: R.Rate
  for +bs: +List<R.Rate>
  for +want: Yes(Nat.is_lt(0n, R.num(w)))
  for +h: Yes(L.legal(d, L.Request{Rs.metaglass(), w, bs}))
  for +n: Yes(Nat.is_lt(1n, L.makers(G.tiles_of(d))))
  Yes(Nat.is_le(12n, F.area_of(L.bounds(G.tiles_of(d)))))

def twelve(d, w, bs, want, h, n):
  match d:
    case G.Design{G.Layout{+wide, +high, +ts}, +ins, +outs, +grid}:
      +d1 = {G.Design{G.Layout{wide, high, ts}, ins, outs, grid} : G.Design}
      +rec = {Rs.metaglass() : G.Recipe}
      +q = {L.Request{Rs.metaglass(), w, bs} : L.Request}
      +b = {L.bounds(ts) : B.Bounds}
      +front = {Z.left(L.all_known(ts, rec) && G.placed(d1), L.ports_ok(d1, q) && L.supplied_ok(3n, 0n, ins, q), h) : Yes(L.all_known(ts, rec) && G.placed(d1))}
      +rest = {Z.right(L.all_known(ts, rec) && G.placed(d1), L.ports_ok(d1, q) && L.supplied_ok(3n, 0n, ins, q), h) : Yes(L.ports_ok(d1, q) && L.supplied_ok(3n, 0n, ins, q))}
      +sup = {Z.right(L.ports_ok(d1, q), L.supplied_ok(3n, 0n, ins, q), rest) : Yes(L.supplied_ok(3n, 0n, ins, q))}
      +G5 = {P.distinct(grid) && L.all_nodes(grid, ts) : Bool}
      +G4 = {(B.some_link(grid) || Bool.not(L.needs_power(ts))) && G5 : Bool}
      +G3 = {L.outlets_ok(outs, ts, b) && G4 : Bool}
      +G2 = {L.inlets_ok(ins, rec, ts, b) && G3 : Bool}
      +G1 = {B.some_outlet(outs) && G2 : Bool}
      +G0 = {Nat.is_lt(0n, L.makers(ts)) && G1 : Bool}
      +p0 = {Z.right(B.box_ok(b), G0, Z.left(L.ports_ok(d1, q), L.supplied_ok(3n, 0n, ins, q), rest)) : Yes(G0)}
      +p1 = {Z.right(Nat.is_lt(0n, L.makers(ts)), G1, p0) : Yes(G1)}
      +p2 = {Z.right(B.some_outlet(outs), G2, p1) : Yes(G2)}
      +p3 = {Z.right(L.inlets_ok(ins, rec, ts, b), G3, p2) : Yes(G3)}
      +p4 = {Z.right(L.outlets_ok(outs, ts, b), G4, p3) : Yes(G4)}
      +p5 = {Z.right(B.some_link(grid) || Bool.not(L.needs_power(ts)), G5, p4) : Yes(G5)}
      +ok = {Z.left(L.inlets_ok(ins, rec, ts, b), G3, p2) : Yes(L.inlets_ok(ins, rec, ts, b))}
      +fed = {Z.kiln_in(ts, Z.left(L.all_known(ts, rec), G.placed(d1), front), Z.left(Nat.is_lt(0n, L.makers(ts)), G1, p0)) : Z.Fed(ts)}
      +one = {L.within(ins, 0n, S.nth_rate(bs, 0n)) && L.enough(ins, 0n, L.use(q, 0n)) : Bool}
      +two = {L.within(ins, 2n, S.nth_rate(bs, 2n)) && L.enough(ins, 2n, L.use(q, 2n)) : Bool}
      ended(Nat.is_le(12n, F.area_of(b)), F.area_of(b), {==}, small =>
        final(ts, ins, outs, grid, Z.left(B.some_outlet(outs), G2, p1),
          Z.linked(grid, ts, Z.granted(B.some_link(grid), L.needs_power(ts), Z.powered(ts, fed), Z.left(B.some_link(grid) || Bool.not(L.needs_power(ts)), G5, p4)), Z.right(P.distinct(grid), L.all_nodes(grid, ts), p5)),
          two_in(ts, Z.left(L.all_known(ts, rec), G.placed(d1), front), Z.apart_print(ts, ins, outs, grid, Z.right(G.all_modelled(ts), G.apart(G.places_of(G.site(d1))), Z.right(L.all_known(ts, rec), G.placed(d1), front))), n), Z.supply(ins, ts, q, 0n, ok, Z.used(w, want), Z.left(one, two && True{}, sup)), Z.supply(ins, ts, q, 2n, ok, Z.used(w, want), Z.left(two, True{}, Z.right(one, two && True{}, sup))),
          Z.left(L.outlets_ok(outs, ts, b), G4, p3), Z.right(G.all_modelled(ts), G.apart(G.places_of(G.site(d1))), Z.right(L.all_known(ts, rec), G.placed(d1), front)), small))
