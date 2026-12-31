import Base
import ./Game.bend as Game
import ./LastBoard.bend as B
import ./LastCheck.bend as V
import ./Machine.bend as M

# A small check for the trees of LastCrossTrees. LastBoard.check asks for every item at every smelter; here one raw item is
# enough, with three facts that every print has: some tile takes the silicon of each smelter, each smelter has a node, and no
# plastanium conveyor that takes stands alone.

# The board with a phase conveyor without a link on tile a, and the item i coming in at tile c from side x alone.
def start(ms: +List<B.Mask>, +a: Nat, +c: Nat, +x: Game.Rot, +i: B.Item) -> +List<B.Mask>:
  B.sole(B.cut(ms, a, B.Ends{}, True{}), c, x, i)

def same_raw(a: B.Item, b: B.Item) -> Bool:
  match a b:
    case B.Coal{} B.Coal{}:
      True{}
    case B.Sand{} B.Sand{}:
      True{}
    case _ _:
      False{}

def none(xs: +List<B.Stop>) -> Bool:
  match xs:
    case Nil{}:
      True{}
    case Con{x, r}:
      False{}

# No tile takes the silicon of smelter q.
def mute(+f: +List<B.Sides>, +ms: +List<B.Mask>, +q: Nat) -> Bool:
  none(B.after(f, ms, B.Oven{q}))

def leaf(i: B.Item, +q: Nat, +f: +List<B.Sides>, +ms: +List<B.Mask>, +r: B.Item) -> Bool:
  match i:
    case B.Sil{}:
      mute(f, ms, q)
    case B.Coal{}:
      same_raw(B.Coal{}, r) && B.shut_from(B.Coal{}, q, f, ms)
    case B.Sand{}:
      same_raw(B.Sand{}, r) && B.shut_from(B.Sand{}, q, f, ms)

def check(t: B.Tree, +f: +List<B.Sides>, +ls: +List<+List<Nat>>, +ms: +List<B.Mask>, +r: B.Item) -> Bool:
  match t:
    case B.Starve{+i, +q}:
      Nat.is_lt(q, 4n) && leaf(i, q, f, ms, r)
    case B.Lone{+j}:
      B.lone(f, ms, j)
    case B.Dark{+q}:
      Nat.is_lt(q, 4n) && B.dark(B.lamps(ls, q), ms)
    case B.Cut{+j, +q, a, b}:
      check(a, f, ls, B.cut(ms, j, q, True{}), r) && check(b, f, ls, B.cut(ms, j, q, False{}), r)
    case o:
      False{}

# ---- What a print that works has ----

def Out(+f: +List<B.Sides>, +vs: +List<V.View>, +q: Nat) -> Type:
  &k:Nat -> (&e:Game.Rot -> (&m:Nat -> (V.Drawn(f, vs, B.Sil{}, q, k, e, m) | V.Taken(f, vs, q, k, e, m))))

def Fed(+f: +List<B.Sides>, +vs: +List<V.View>, +r: B.Item) -> Type:
  @+q:Nat -> M.Yes(Nat.is_lt(q, 4n)) -> V.Served(f, vs, r, q)

def Emptied(+f: +List<B.Sides>, +vs: +List<V.View>) -> Type:
  @+q:Nat -> M.Yes(Nat.is_lt(q, 4n)) -> Out(f, vs, q)

def Led(+f: +List<B.Sides>, +vs: +List<V.View>) -> Type:
  @+j:Nat -> M.Yes(Bool.not(B.lone(f, V.single(vs), j)))

# ---- The check is right ----

def none_mem(xs: +List<B.Stop>, -t: B.Stop, +n: M.Yes(none(xs)), +h: M.Yes(B.mem(xs, t))) -> Empty:
  match xs:
    case Nil{}:
      M.clash(h)
    case Con{x, r}:
      M.clash(n)

def no_mute(+f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<V.View>, +fit: V.Fits(vs, ms), +q: Nat, +n: M.Yes(mute(f, ms, q)), o: Out(f, vs, q)) -> Empty:
  (+k, o1) = o
  (+e, o2) = o1
  (+m, h) = o2
  none_mem(B.after(f, ms, B.Oven{q}), B.At{k, e, m}, n, V.goes_out(f, ms, vs, fit, q, k, e, m, h))

def raw_same(a: B.Item, r: B.Item, +h: M.Yes(same_raw(a, r))) -> {r == a : B.Item}:
  match a r:
    case B.Coal{} B.Coal{}:
      {==}
    case B.Sand{} B.Sand{}:
      {==}
    case B.Coal{} B.Sand{}:
      Empty.absurd({B.Sand{} == B.Coal{} : B.Item}, M.clash(h))
    case B.Coal{} B.Sil{}:
      Empty.absurd({B.Sil{} == B.Coal{} : B.Item}, M.clash(h))
    case B.Sand{} B.Coal{}:
      Empty.absurd({B.Coal{} == B.Sand{} : B.Item}, M.clash(h))
    case B.Sand{} B.Sil{}:
      Empty.absurd({B.Sil{} == B.Sand{} : B.Item}, M.clash(h))
    case B.Sil{} B.Coal{}:
      Empty.absurd({B.Coal{} == B.Sil{} : B.Item}, M.clash(h))
    case B.Sil{} B.Sand{}:
      Empty.absurd({B.Sand{} == B.Sil{} : B.Item}, M.clash(h))
    case B.Sil{} B.Sil{}:
      {==}

def no_starve(+a: B.Item, +r: B.Item, +f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<V.View>, +fit: V.Fits(vs, ms), +q: Nat, +h: M.Yes(same_raw(a, r) && B.shut_from(a, q, f, ms)), s: V.Served(f, vs, r, q)) -> Empty:
  V.unserved(f, ms, vs, fit, a, q, M.right(same_raw(a, r), B.shut_from(a, q, f, ms), h), (%raw_same(a, r, M.left(same_raw(a, r), B.shut_from(a, q, f, ms), h)) : V.Served(f, vs, _, q)
    s))

def no_leaf(i: B.Item, +q: Nat, +f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<V.View>, +r: B.Item, +fit: V.Fits(vs, ms), +h: M.Yes(leaf(i, q, f, ms, r)), s: V.Served(f, vs, r, q), o: Out(f, vs, q)) -> Empty:
  match i:
    case B.Sil{}:
      no_mute(f, ms, vs, fit, q, h, o)
    case B.Coal{}:
      no_starve(B.Coal{}, r, f, ms, vs, fit, q, h, s)
    case B.Sand{}:
      no_starve(B.Sand{}, r, f, ms, vs, fit, q, h, s)

def dark_no(+f: +List<B.Sides>, +ls: +List<+List<Nat>>, +ms: +List<B.Mask>, +vs: +List<V.View>, +fit: V.Fits(vs, ms), +q: Nat, +h: M.Yes(Nat.is_lt(q, 4n) && B.dark(B.lamps(ls, q), ms)), +g: M.Yes(V.bright(ls, V.single(vs), 4n))) -> Empty:
  V.not_both(B.dark(B.lamps(ls, q), V.single(vs)), V.dark_at(B.lamps(ls, q), ms, vs, fit, M.right(Nat.is_lt(q, 4n), B.dark(B.lamps(ls, q), ms), h)),
    V.bright_at(4n, q, ls, V.single(vs), M.left(Nat.is_lt(q, 4n), B.dark(B.lamps(ls, q), ms), h), g))

# What the view of a print that works gives: the item r at every smelter, silicon taken from each, no lone conveyor.
def Fine(+f: +List<B.Sides>, +vs: +List<V.View>, +r: B.Item) -> Type:
  Fed(f, vs, r) & (Emptied(f, vs) & Led(f, vs))

def leaf_no(+i: B.Item, +q: Nat, +f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<V.View>, +r: B.Item, +fit: V.Fits(vs, ms), +lt: M.Yes(Nat.is_lt(q, 4n)), +h: M.Yes(leaf(i, q, f, ms, r)), w: Fine(f, vs, r)) -> Empty:
  (fed, w1) = w
  (out, led) = w1
  no_leaf(i, q, f, ms, vs, r, fit, h, fed(q, lt), out(q, lt))

def lone_no(+j: Nat, +f: +List<B.Sides>, +ms: +List<B.Mask>, +vs: +List<V.View>, +r: B.Item, +fit: V.Fits(vs, ms), +h: M.Yes(B.lone(f, ms, j)), w: Fine(f, vs, r)) -> Empty:
  (fed, w1) = w
  (out, led) = w1
  V.not_both(B.lone(f, V.single(vs), j), V.lone_at(f, ms, vs, fit, j, h), led(j))

def sound(t: B.Tree, +f: +List<B.Sides>, +ls: +List<+List<Nat>>, +ms: +List<B.Mask>, +r: B.Item, +vs: +List<V.View>, +fit: V.Fits(vs, ms), +e: M.Yes(check(t, f, ls, ms, r)), w: Fine(f, vs, r), +lit: M.Yes(V.bright(ls, V.single(vs), 4n))) -> Empty:
  match t:
    case B.Starve{+i, +q}:
      leaf_no(i, q, f, ms, vs, r, fit, M.left(Nat.is_lt(q, 4n), leaf(i, q, f, ms, r), e), M.right(Nat.is_lt(q, 4n), leaf(i, q, f, ms, r), e), w)
    case B.Lone{+j}:
      lone_no(j, f, ms, vs, r, fit, e, w)
    case B.Dark{+q}:
      dark_no(f, ls, ms, vs, fit, q, e, lit)
    case B.Cut{+j, +q, +a, +b}:
      +ca = {check(a, f, ls, B.cut(ms, j, q, True{}), r) : Bool}
      +cb = {check(b, f, ls, B.cut(ms, j, q, False{}), r) : Bool}
      V.split_with(V.Fits(vs, B.cut(ms, j, q, True{})), V.Fits(vs, B.cut(ms, j, q, False{})), Empty, Fine(f, vs, r), V.two_ways(z => V.Fits(vs, B.cut(ms, j, q, z)), V.tile(vs, j, q), V.cut_fits(vs, ms, j, q, fit)), w,
        g => u => sound(a, f, ls, B.cut(ms, j, q, True{}), r, vs, g, M.left(ca, cb, e), u, lit),
        g => u => sound(b, f, ls, B.cut(ms, j, q, False{}), r, vs, g, M.right(ca, cb, e), u, lit))
    case B.Leak{i, xs}:
      M.clash(e)
    case B.Tap{j}:
      M.clash(e)
    case B.Rest{n}:
      M.clash(e)
    case B.Gap{j, x, q, a, b}:
      M.clash(e)
    case B.Sole{j, x, i, a, b}:
      M.clash(e)

# A view that fits the open board fits the start.
def begins(+ms: +List<B.Mask>, +vs: +List<V.View>, +a: Nat, +c: Nat, +x: Game.Rot, +i: B.Item, +fit: V.Fits(vs, ms), +en: M.Yes(V.tile(vs, a, B.Ends{})), +ri: M.Yes(V.rim(vs, c, x, B.Of{i})), +one: M.Yes(Nat.is_le(V.inlets(vs, i), 1n))) -> V.Fits(vs, start(ms, a, c, x, i)):
  V.sole_fits(vs, B.cut(ms, a, B.Ends{}, True{}), c, x, i, (%en : V.Fits(vs, B.cut(ms, a, B.Ends{}, _))
    V.cut_fits(vs, ms, a, B.Ends{}, fit)), ri, one)
