# The replay of plastanium conveyors comes to its end: Blocks.dock_short is
# False for every placed design and every luck (never_short), so the limit of
# 64 * (1 + n) steps for each of n blocks is never reached; 16 * (1 + n) would
# do as well (enough_steps).
#
# Why few changes are enough. While one block is being placed:
# - Whether a conveyor should unload is a plain "and" of facts that are fixed
#   and of "that neighbour unloads": more unloading neighbours never stop it
#   (up_mono), and two sets of neighbours that are each enough are enough in
#   what they share (up_meet).
# - What it does when it does not unload is fixed (news_down).
# So each conveyor goes Fresh -> Risen -> Spent: it starts to unload at most
# once and stops at most once, and may settle once between hauling and loading.
# Those it saw rising stay risen or spent, and what a spent one lacks never
# comes back, also in a closed ring. A mark for each conveyor counts what is
# left, at most 3 (weight), and every change lowers it (spends). A change tells
# at most four neighbours, so a placement takes at most 2 + 16 n steps.
#
# What a reached limit would do: the print faults and delivers nothing, so it
# could only make a design fail (cut_fails, works_whole), never make one work.

import Base
import ../Inventory.bend as I
import ./Game.bend as Game
import ./Machine.bend as M
import ./Arith.bend as A
import ./Repeat.bend as Rep
import ./Ports.bend as P
import ./Blocks.bend as B
import ./Calm.bend as C
import ./Rate.bend as Rate
import ./Cycle.bend as Cycle
import ./Service.bend as Service
import ./Timing.bend as T
import ./Law.bend as L

# ---- Facts about true and false, checked by trying every case ----

type Form is Data:
  Tt{}
  V{i: Nat}
  Nt{a: Form}
  An{a: Form, b: Form}
  Or{a: Form, b: Form}
  Im{a: Form, b: Form}
  Sm{a: Form, b: Form}

def imp(a: Bool, b: Bool) -> Bool:
  Bool.not(a) || b

def iff(+a: Bool, +b: Bool) -> Bool:
  imp(a, b) && imp(b, a)

def ev(f: Form, +env: +List<Bool>) -> Bool:
  match f:
    case Tt{}:
      True{}
    case V{i}:
      B.bool_at(env, i)
    case Nt{a}:
      Bool.not(ev(a, env))
    case An{a, b}:
      ev(a, env) && ev(b, env)
    case Or{a, b}:
      ev(a, env) || ev(b, env)
    case Im{a, b}:
      imp(ev(a, env), ev(b, env))
    case Sm{a, b}:
      iff(ev(a, env), ev(b, env))

def every(k: Nat, +f: Form, +env: +List<Bool>) -> Bool:
  match k:
    case 0n:
      ev(f, env)
    case 1n++j:
      every(j, f, True{} <> env) && every(j, f, False{} <> env)

def size(bs: +List<Bool>) -> Nat:
  match bs:
    case Nil{}:
      0n
    case Con{b, r}:
      1n+size(r)

def push(bs: +List<Bool>, env: +List<Bool>) -> +List<Bool>:
  match bs:
    case Nil{}:
      env
    case Con{b, r}:
      push(r, b <> env)

def tried(bs: +List<Bool>, +f: Form, +env: +List<Bool>, ok: M.Yes(every(size(bs), f, env))) -> M.Yes(ev(f, push(bs, env))):
  match bs:
    case Nil{}:
      ok
    case Con{b, +r}:
      match b:
        case True{}:
          tried(r, f, True{} <> env, M.left(every(size(r), f, True{} <> env), every(size(r), f, False{} <> env), ok))
        case False{}:
          tried(r, f, False{} <> env, M.right(every(size(r), f, True{} <> env), every(size(r), f, False{} <> env), ok))

def given(hs: +List<Form>, c: Form) -> Form:
  match hs:
    case Nil{}:
      c
    case Con{h, r}:
      Im{h, given(r, c)}

def All(hs: +List<Form>, +env: +List<Bool>) -> Data:
  match hs:
    case Nil{}:
      Unit
    case Con{h, r}:
      M.Both(M.Yes(ev(h, env)), All(r, env))

def mp(a: Bool, -b: Bool, i: M.Yes(imp(a, b)), x: M.Yes(a)) -> M.Yes(b):
  match a:
    case True{}:
      i
    case False{}:
      Empty.absurd(M.Yes(b), M.clash(x))

def all_mp(hs: +List<Form>, +c: Form, +env: +List<Bool>, i: M.Yes(ev(given(hs, c), env)), xs: All(hs, env)) -> M.Yes(ev(c, env)):
  match hs:
    case Nil{}:
      i
    case Con{+h, +r}:
      (x, more) = xs
      all_mp(r, c, env, mp(ev(h, env), ev(given(r, c), env), i, x), more)

def tauts(+bs: +List<Bool>, +hs: +List<Form>, +c: Form, ok: M.Yes(every(size(bs), given(hs, c), Nil{})), xs: All(hs, push(bs, Nil{}))) ->
    M.Yes(ev(c, push(bs, Nil{}))):
  all_mp(hs, c, push(bs, Nil{}), tried(bs, given(hs, c), Nil{}, ok), xs)

def yes_not(b: Bool, x: M.No(b)) -> M.Yes(Bool.not(b)):
  match b:
    case True{}:
      Empty.absurd(M.Yes(False{}), A.true_false(x))
    case False{}:
      {==}

def not_yes(b: Bool, x: M.Yes(Bool.not(b))) -> M.No(b):
  match b:
    case True{}:
      Equal.sym(Bool, False{}, True{}, x)
    case False{}:
      {==}

# Two answers that imply each other are equal.
def same_of(a: Bool, b: Bool, x: M.Yes(iff(a, b))) -> {a == b : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case False{} False{}:
      {==}
    case True{} False{}:
      Empty.absurd({True{} == False{} : Bool}, M.clash(x))
    case False{} True{}:
      Empty.absurd({False{} == True{} : Bool}, M.clash(x))

def iff_self(a: Bool) -> M.Yes(iff(a, a)):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def of_same(+a: Bool, -b: Bool, e: {a == b : Bool}) -> M.Yes(iff(a, b)):
  %e : M.Yes(iff(a, _))
  iff_self(a)

def assume(a: Bool, b: Bool, f: M.Yes(a) -> M.Yes(b)) -> M.Yes(imp(a, b)):
  match a:
    case True{}:
      f({==})
    case False{}:
      {==}

def left_or(a: Bool, -b: Bool, x: M.Yes(a)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      Empty.absurd(M.Yes(b), M.clash(x))

def right_or(a: Bool, b: Bool, x: M.Yes(b)) -> M.Yes(a || b):
  match a:
    case True{}:
      {==}
    case False{}:
      x

# ---- Directions ----

def eqr(a: Game.Rot, b: Game.Rot) -> Bool:
  P.same_rot(a, b)

def rot_same(a: Game.Rot, b: Game.Rot, x: M.Yes(eqr(a, b))) -> {a == b : Game.Rot}:
  match a b:
    case Game.East{} Game.East{}:
      {==}
    case Game.East{} Game.North{}:
      Empty.absurd({Game.East{} == Game.North{} : Game.Rot}, M.clash(x))
    case Game.East{} Game.West{}:
      Empty.absurd({Game.East{} == Game.West{} : Game.Rot}, M.clash(x))
    case Game.East{} Game.South{}:
      Empty.absurd({Game.East{} == Game.South{} : Game.Rot}, M.clash(x))
    case Game.North{} Game.East{}:
      Empty.absurd({Game.North{} == Game.East{} : Game.Rot}, M.clash(x))
    case Game.North{} Game.North{}:
      {==}
    case Game.North{} Game.West{}:
      Empty.absurd({Game.North{} == Game.West{} : Game.Rot}, M.clash(x))
    case Game.North{} Game.South{}:
      Empty.absurd({Game.North{} == Game.South{} : Game.Rot}, M.clash(x))
    case Game.West{} Game.East{}:
      Empty.absurd({Game.West{} == Game.East{} : Game.Rot}, M.clash(x))
    case Game.West{} Game.North{}:
      Empty.absurd({Game.West{} == Game.North{} : Game.Rot}, M.clash(x))
    case Game.West{} Game.West{}:
      {==}
    case Game.West{} Game.South{}:
      Empty.absurd({Game.West{} == Game.South{} : Game.Rot}, M.clash(x))
    case Game.South{} Game.East{}:
      Empty.absurd({Game.South{} == Game.East{} : Game.Rot}, M.clash(x))
    case Game.South{} Game.North{}:
      Empty.absurd({Game.South{} == Game.North{} : Game.Rot}, M.clash(x))
    case Game.South{} Game.West{}:
      Empty.absurd({Game.South{} == Game.West{} : Game.Rot}, M.clash(x))
    case Game.South{} Game.South{}:
      {==}

def rot_self(a: Game.Rot) -> M.Yes(eqr(a, a)):
  match a:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def back_back(a: Game.Rot) -> {B.back(B.back(a)) == a : Game.Rot}:
  match a:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

def eq_self(+a: Nat) -> M.Yes(Nat.is_eq(a, a)):
  A.is_eq_refl(a)

# ---- Lists of neighbours ----

# Hit: the way to j on side d. Clash: a way on side d to another block. To: any way to j.
type Ask is Data:
  Hit{j: Nat, d: Game.Rot}
  Clash{j: Nat, d: Game.Rot}
  To{j: Nat}

def ask(t: Ask, w: B.Way) -> Bool:
  match t:
    case Hit{j, d}:
      match w:
        case B.Way{to, dir}:
          Nat.is_eq(to, j) && eqr(dir, d)
    case Clash{j, d}:
      match w:
        case B.Way{to, dir}:
          Bool.not(Nat.is_eq(to, j)) && eqr(dir, d)
    case To{j}:
      match w:
        case B.Way{to, dir}:
          Nat.is_eq(to, j)

def some(+t: Ask, ws: +List<B.Way>) -> Bool:
  match ws:
    case Nil{}:
      False{}
    case Con{w, r}:
      ask(t, w) || some(t, r)

def ask_m(t: Ask, w: Maybe<&2, B.Way>) -> Bool:
  match w:
    case None{}:
      False{}
    case Some{x}:
      ask(t, x)

def or_none(a: Bool) -> {(a || False{}) == a : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def or_swap(a: Bool, b: Bool, c: Bool) -> {(b || (a || c)) == (a || (b || c)) : Bool}:
  match a b c:
    case True{} True{} True{}:
      {==}
    case True{} True{} False{}:
      {==}
    case True{} False{} True{}:
      {==}
    case True{} False{} False{}:
      {==}
    case False{} True{} True{}:
      {==}
    case False{} True{} False{}:
      {==}
    case False{} False{} True{}:
      {==}
    case False{} False{} False{}:
      {==}

def some_pick(+t: Ask, ws: +List<B.Way>, c: Nat) -> {(ask_m(t, B.nth(ws, c)) || some(t, B.drop(ws, c))) == some(t, ws) : Bool}:
  match ws:
    case Nil{}:
      {==}
    case Con{+h, Nil{}}:
      {==}
    case Con{+h, Con{+g, +r}}:
      match c:
        case 0n:
          {==}
        case 1n++p:
          %some_pick(t, g <> r, p) : {(ask_m(t, B.nth(g <> r, p)) || (ask(t, h) || some(t, B.drop(g <> r, p)))) == (ask(t, h) || _) : Bool}
          or_swap(ask(t, h), ask_m(t, B.nth(g <> r, p)), some(t, B.drop(g <> r, p)))

def some_cons(+t: Ask, w: Maybe<&2, B.Way>, ws: +List<B.Way>) -> {some(t, B.cons_way(w, ws)) == (ask_m(t, w) || some(t, ws)) : Bool}:
  match w:
    case None{}:
      {==}
    case Some{x}:
      {==}

# The order of the neighbours does not matter to these questions.
def some_permute(+t: Ask, codes: +List<Nat>, +ws: +List<B.Way>) -> {some(t, B.permute(codes, ws)) == some(t, ws) : Bool}:
  match codes:
    case Nil{}:
      {==}
    case Con{+c, +cs}:
      Equal.trans(Bool, some(t, B.cons_way(B.nth(ws, c), B.permute(cs, B.drop(ws, c)))),
        ask_m(t, B.nth(ws, c)) || some(t, B.permute(cs, B.drop(ws, c))), some(t, ws),
        some_cons(t, B.nth(ws, c), B.permute(cs, B.drop(ws, c))),
        (%Equal.sym(Bool, some(t, B.permute(cs, B.drop(ws, c))), some(t, B.drop(ws, c)), some_permute(t, cs, B.drop(ws, c))) :
          {(ask_m(t, B.nth(ws, c)) || _) == some(t, ws) : Bool}
          some_pick(t, ws, c)))

# ---- The block on one side ----

def is_at(m: Maybe<&2, Nat>, j: Nat) -> Bool:
  match m:
    case None{}:
      False{}
    case Some{k}:
      Nat.is_eq(k, j)

def choose(yes: Bool, k: Nat, m: Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match yes:
    case True{}:
      Some{k}
    case False{}:
      m

def pick_set(f: B.Four, e: Game.Rot, k: Nat, d: Game.Rot) -> {B.pick4(B.set4(f, e, k), d) == choose(eqr(e, d), k, B.pick4(f, d)) : Maybe<&2, Nat>}:
  match f:
    case B.Four{x, y, z, w}:
      match e d:
        case Game.East{} Game.East{}:
          {==}
        case Game.East{} Game.North{}:
          {==}
        case Game.East{} Game.West{}:
          {==}
        case Game.East{} Game.South{}:
          {==}
        case Game.North{} Game.East{}:
          {==}
        case Game.North{} Game.North{}:
          {==}
        case Game.North{} Game.West{}:
          {==}
        case Game.North{} Game.South{}:
          {==}
        case Game.West{} Game.East{}:
          {==}
        case Game.West{} Game.North{}:
          {==}
        case Game.West{} Game.West{}:
          {==}
        case Game.West{} Game.South{}:
          {==}
        case Game.South{} Game.East{}:
          {==}
        case Game.South{} Game.North{}:
          {==}
        case Game.South{} Game.West{}:
          {==}
        case Game.South{} Game.South{}:
          {==}

def side(+ws: +List<B.Way>, d: Game.Rot) -> Maybe<&2, Nat>:
  B.pick4(B.four(ws), d)

def side_cons(+k: Nat, +e: Game.Rot, +r: +List<B.Way>, +d: Game.Rot) -> {side(B.Way{k, e} <> r, d) == choose(eqr(e, d), k, side(r, d)) : Maybe<&2, Nat>}:
  pick_set(B.four(r), e, k, d)

def none_side(d: Game.Rot) -> {side(Nil{}, d) == None{} : Maybe<&2, Nat>}:
  match d:
    case Game.East{}:
      {==}
    case Game.North{}:
      {==}
    case Game.West{}:
      {==}
    case Game.South{}:
      {==}

# The block on side d is one of the neighbours there.
def side_hit_at(yes: Bool, +k: Nat, +e: Game.Rot, m: Maybe<&2, Nat>, +j: Nat, +d: Game.Rot, s: Bool, o: {eqr(e, d) == yes : Bool},
  x: M.Yes(is_at(choose(yes, k, m), j)), y: M.Yes(is_at(m, j)) -> M.Yes(s)) -> M.Yes((Nat.is_eq(k, j) && eqr(e, d)) || s):
  match yes:
    case True{}:
      +t = {o : M.Yes(eqr(e, d))}
      left_or(Nat.is_eq(k, j) && eqr(e, d), s, C.yes_and(Nat.is_eq(k, j), eqr(e, d), x, t))
    case False{}:
      right_or(Nat.is_eq(k, j) && eqr(e, d), s, y(x))

def side_hit(ws: +List<B.Way>, +d: Game.Rot, +j: Nat, x: M.Yes(is_at(side(ws, d), j))) -> M.Yes(some(Hit{j, d}, ws)):
  match ws:
    case Nil{}:
      Empty.absurd(M.Yes(False{}), M.clash((%none_side(d) : M.Yes(is_at(_, j)); x)))
    case Con{B.Way{+k, +e}, +r}:
      side_hit_at(eqr(e, d), k, e, side(r, d), j, d, some(Hit{j, d}, r), {==}, (%side_cons(k, e, r, d) : M.Yes(is_at(_, j)); x),
        y => side_hit(r, d, j, y))

# Where nothing else is on side d, that block is the one there.
def hit_side_at(yes: Bool, +k: Nat, +e: Game.Rot, m: Maybe<&2, Nat>, +j: Nat, +d: Game.Rot, +s: Bool, +c: Bool, +o: {eqr(e, d) == yes : Bool},
  +x: M.Yes((Nat.is_eq(k, j) && eqr(e, d)) || s), +z: M.No((Bool.not(Nat.is_eq(k, j)) && eqr(e, d)) || c),
  y: M.Yes(s) -> M.No(c) -> M.Yes(is_at(m, j))) -> M.Yes(is_at(choose(yes, k, m), j)):
  match yes:
    case True{}:
      tauts([c, eqr(e, d), Nat.is_eq(k, j)], [V{1n}, Nt{Or{An{Nt{V{0n}}, V{1n}}, V{2n}}}], V{0n}, {==}, (o, (yes_not((Bool.not(Nat.is_eq(k, j)) && eqr(e, d)) || c, z), Unit{})))
    case False{}:
      y(tauts([s, eqr(e, d), Nat.is_eq(k, j)], [Nt{V{1n}}, Or{An{V{0n}, V{1n}}, V{2n}}], V{2n}, {==}, (yes_not(eqr(e, d), o), (x, Unit{}))),
        not_yes(c, tauts([c, eqr(e, d), Nat.is_eq(k, j)], [Nt{Or{An{Nt{V{0n}}, V{1n}}, V{2n}}}], Nt{V{2n}}, {==}, (yes_not((Bool.not(Nat.is_eq(k, j)) && eqr(e, d)) || c, z), Unit{}))))

def hit_side(ws: +List<B.Way>, +d: Game.Rot, +j: Nat, +x: M.Yes(some(Hit{j, d}, ws)), +z: M.No(some(Clash{j, d}, ws))) -> M.Yes(is_at(side(ws, d), j)):
  match ws:
    case Nil{}:
      Empty.absurd(M.Yes(is_at(side(Nil{}, d), j)), M.clash(x))
    case Con{B.Way{+k, +e}, +r}:
      %Equal.sym(Maybe<&2, Nat>, side(B.Way{k, e} <> r, d), choose(eqr(e, d), k, side(r, d)), side_cons(k, e, r, d)) : M.Yes(is_at(_, j))
      hit_side_at(eqr(e, d), k, e, side(r, d), j, d, some(Hit{j, d}, r), some(Clash{j, d}, r), {==}, x, z, y => w => hit_side(r, d, j, y, w))

def hit_to(ws: +List<B.Way>, +d: Game.Rot, +j: Nat, +x: M.Yes(some(Hit{j, d}, ws))) -> M.Yes(some(To{j}, ws)):
  match ws:
    case Nil{}:
      x
    case Con{B.Way{+k, +e}, +r}:
      +i = {assume(some(Hit{j, d}, r), some(To{j}, r), y => hit_to(r, d, j, y)) : M.Yes(imp(some(Hit{j, d}, r), some(To{j}, r)))}
      tauts([some(To{j}, r), some(Hit{j, d}, r), eqr(e, d), Nat.is_eq(k, j)], [Or{An{V{0n}, V{1n}}, V{2n}}, Im{V{2n}, V{3n}}], Or{V{0n}, V{3n}}, {==}, (x, (i, Unit{})))

# ---- The neighbours of a plastanium conveyor ----

def tile(ps: +List<B.Tile>, i: Nat) -> B.Tile:
  match ps i:
    case Nil{} _:
      B.Tile{B.Node{}, 0n, 0n, Game.East{}, None{}, None{}, Nil{}}
    case Con{t, r} 0n:
      t
    case Con{t, r} 1n+j:
      tile(r, j)

def tray(+ps: +List<B.Tile>, i: Nat) -> Bool:
  B.is_tray(ps, Some{i})

def got(ps: +List<B.Tile>, i: Nat, y: M.Yes(tray(ps, i))) -> {List.get(&2, B.Tile, ps, i) == Some{tile(ps, i)} : Maybe<&2, B.Tile>}:
  match ps i:
    case Nil{} _:
      Empty.absurd({List.get(&2, B.Tile, Nil{}, i) == Some{tile(Nil{}, i)} : Maybe<&2, B.Tile>}, M.clash(y))
    case Con{t, r} 0n:
      {==}
    case Con{t, r} 1n+j:
      got(r, j, y)

def flat(t: B.Tile) -> B.Tile:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      B.Tile{B.Plastanium{}, x, y, rot, item, to, links}

def flat_of(t: B.Tile, k: M.Yes(B.tray_tile(Some{t}))) -> {flat(t) == t : B.Tile}:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      match b:
        case B.Smelter{}:
          Empty.absurd({B.Tile{B.Plastanium{}, x, y, rot, item, to, links} == B.Tile{B.Smelter{}, x, y, rot, item, to, links} : B.Tile}, M.clash(k))
        case B.Node{}:
          Empty.absurd({B.Tile{B.Plastanium{}, x, y, rot, item, to, links} == B.Tile{B.Node{}, x, y, rot, item, to, links} : B.Tile}, M.clash(k))
        case B.Conveyor{}:
          Empty.absurd({B.Tile{B.Plastanium{}, x, y, rot, item, to, links} == B.Tile{B.Conveyor{}, x, y, rot, item, to, links} : B.Tile}, M.clash(k))
        case B.Titanium{}:
          Empty.absurd({B.Tile{B.Plastanium{}, x, y, rot, item, to, links} == B.Tile{B.Titanium{}, x, y, rot, item, to, links} : B.Tile}, M.clash(k))
        case B.Armored{}:
          Empty.absurd({B.Tile{B.Plastanium{}, x, y, rot, item, to, links} == B.Tile{B.Armored{}, x, y, rot, item, to, links} : B.Tile}, M.clash(k))
        case B.Plastanium{}:
          {==}
        case B.Junction{}:
          Empty.absurd({B.Tile{B.Plastanium{}, x, y, rot, item, to, links} == B.Tile{B.Junction{}, x, y, rot, item, to, links} : B.Tile}, M.clash(k))
        case B.Bridge{}:
          Empty.absurd({B.Tile{B.Plastanium{}, x, y, rot, item, to, links} == B.Tile{B.Bridge{}, x, y, rot, item, to, links} : B.Tile}, M.clash(k))
        case B.Phase{}:
          Empty.absurd({B.Tile{B.Plastanium{}, x, y, rot, item, to, links} == B.Tile{B.Phase{}, x, y, rot, item, to, links} : B.Tile}, M.clash(k))
        case B.Sorter{}:
          Empty.absurd({B.Tile{B.Plastanium{}, x, y, rot, item, to, links} == B.Tile{B.Sorter{}, x, y, rot, item, to, links} : B.Tile}, M.clash(k))
        case B.Inverted{}:
          Empty.absurd({B.Tile{B.Plastanium{}, x, y, rot, item, to, links} == B.Tile{B.Inverted{}, x, y, rot, item, to, links} : B.Tile}, M.clash(k))
        case B.Router{}:
          Empty.absurd({B.Tile{B.Plastanium{}, x, y, rot, item, to, links} == B.Tile{B.Router{}, x, y, rot, item, to, links} : B.Tile}, M.clash(k))
        case B.Distributor{}:
          Empty.absurd({B.Tile{B.Plastanium{}, x, y, rot, item, to, links} == B.Tile{B.Distributor{}, x, y, rot, item, to, links} : B.Tile}, M.clash(k))
        case B.Overflow{}:
          Empty.absurd({B.Tile{B.Plastanium{}, x, y, rot, item, to, links} == B.Tile{B.Overflow{}, x, y, rot, item, to, links} : B.Tile}, M.clash(k))
        case B.Underflow{}:
          Empty.absurd({B.Tile{B.Plastanium{}, x, y, rot, item, to, links} == B.Tile{B.Underflow{}, x, y, rot, item, to, links} : B.Tile}, M.clash(k))
        case B.Unloader{}:
          Empty.absurd({B.Tile{B.Plastanium{}, x, y, rot, item, to, links} == B.Tile{B.Unloader{}, x, y, rot, item, to, links} : B.Tile}, M.clash(k))
        case B.Driver{}:
          Empty.absurd({B.Tile{B.Plastanium{}, x, y, rot, item, to, links} == B.Tile{B.Driver{}, x, y, rot, item, to, links} : B.Tile}, M.clash(k))
        case B.Void{}:
          Empty.absurd({B.Tile{B.Plastanium{}, x, y, rot, item, to, links} == B.Tile{B.Void{}, x, y, rot, item, to, links} : B.Tile}, M.clash(k))

def flat_at(ps: +List<B.Tile>, i: Nat, y: M.Yes(tray(ps, i))) -> {flat(tile(ps, i)) == tile(ps, i) : B.Tile}:
  match ps i:
    case Nil{} _:
      Empty.absurd({flat(tile(Nil{}, i)) == tile(Nil{}, i) : B.Tile}, M.clash(y))
    case Con{t, r} 0n:
      flat_of(t, y)
    case Con{t, r} 1n+j:
      flat_at(r, j, y)

def touch_at(qs: +List<B.Tile>, i: Nat, p: B.Tile, d: Game.Rot) -> Bool:
  match qs i:
    case Nil{} _:
      False{}
    case Con{q, r} 0n:
      C.is_dir(B.touching(p, q), d)
    case Con{q, r} 1n+j:
      touch_at(r, j, p, d)

def touch_tile(qs: +List<B.Tile>, i: Nat, p: B.Tile, d: Game.Rot, y: M.Yes(tray(qs, i))) -> {touch_at(qs, i, p, d) == C.is_dir(B.touching(p, tile(qs, i)), d) : Bool}:
  match qs i:
    case Nil{} _:
      Empty.absurd({touch_at(Nil{}, i, p, d) == C.is_dir(B.touching(p, tile(Nil{}, i)), d) : Bool}, M.clash(y))
    case Con{q, r} 0n:
      {==}
    case Con{q, r} 1n+j:
      touch_tile(r, j, p, d, y)

def and_false(a: Bool) -> {(a && False{}) == False{} : Bool}:
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def way_here(m: Maybe<&2, Game.Rot>, +k: Nat, ws: +List<B.Way>, +d: Game.Rot, x: M.Yes(C.is_dir(m, d))) -> M.Yes(some(Hit{k, d}, B.way_if(m, k, ws))):
  match m:
    case None{}:
      Empty.absurd(M.Yes(some(Hit{k, d}, ws)), M.clash(x))
    case Some{+e}:
      left_or(Nat.is_eq(k, k) && eqr(e, d), some(Hit{k, d}, ws), C.yes_and(Nat.is_eq(k, k), eqr(e, d), eq_self(k), x))

def way_more(m: Maybe<&2, Game.Rot>, +k: Nat, +ws: +List<B.Way>, +t: Ask, x: M.Yes(some(t, ws))) -> M.Yes(some(t, B.way_if(m, k, ws))):
  match m:
    case None{}:
      x
    case Some{e}:
      right_or(ask(t, B.Way{k, e}), some(t, ws), x)

def way_hit(m: Maybe<&2, Game.Rot>, +k: Nat, +ws: +List<B.Way>, +j: Nat, +d: Game.Rot) ->
    {some(Hit{j, d}, B.way_if(m, k, ws)) == ((Nat.is_eq(k, j) && C.is_dir(m, d)) || some(Hit{j, d}, ws)) : Bool}:
  match m:
    case None{}:
      (%Equal.sym(Bool, (Nat.is_eq(k, j) && False{}), False{}, and_false(Nat.is_eq(k, j))) : {some(Hit{j, d}, ws) == (_ || some(Hit{j, d}, ws)) : Bool}; {==})
    case Some{e}:
      {==}

def way_clash(m: Maybe<&2, Game.Rot>, +k: Nat, +ws: +List<B.Way>, +j: Nat, +d: Game.Rot) ->
    {some(Clash{j, d}, B.way_if(m, k, ws)) == ((Bool.not(Nat.is_eq(k, j)) && C.is_dir(m, d)) || some(Clash{j, d}, ws)) : Bool}:
  match m:
    case None{}:
      (%Equal.sym(Bool, (Bool.not(Nat.is_eq(k, j)) && False{}), False{}, and_false(Bool.not(Nat.is_eq(k, j)))) :
        {some(Clash{j, d}, ws) == (_ || some(Clash{j, d}, ws)) : Bool}; {==})
    case Some{e}:
      {==}

def near_hit(qs: +List<B.Tile>, i: Nat, +k: Nat, +p: B.Tile, +d: Game.Rot, x: M.Yes(touch_at(qs, i, p, d))) ->
    M.Yes(some(Hit{Nat.add(k, i), d}, B.near(qs, k, p))):
  match qs i:
    case Nil{} _:
      Empty.absurd(M.Yes(False{}), M.clash(x))
    case Con{+q, +r} 0n:
      %Equal.sym(Nat, Nat.add(k, 0n), k, A.add_zero(k)) : M.Yes(some(Hit{_, d}, B.way_if(B.touching(p, q), k, B.near(r, 1n+k, p))))
      way_here(B.touching(p, q), k, B.near(r, 1n+k, p), d, x)
    case Con{+q, +r} 1n++j:
      %Equal.sym(Nat, Nat.add(k, 1n+j), 1n+Nat.add(k, j), A.add_succ(k, j)) : M.Yes(some(Hit{_, d}, B.way_if(B.touching(p, q), k, B.near(r, 1n+k, p))))
      way_more(B.touching(p, q), k, B.near(r, 1n+k, p), Hit{1n+Nat.add(k, j), d}, near_hit(r, j, 1n+k, p, d, x))

def up_ne(k: Nat, +j: Nat) -> M.No(Nat.is_eq(k, Nat.add(k, 1n+j))):
  match k:
    case 0n:
      {==}
    case 1n+p:
      up_ne(p, j)

def none_below(qs: +List<B.Tile>, +k: Nat, +p: B.Tile, +j: Nat, +d: Game.Rot, +lt: I.covers(1n+j, k)) -> M.No(some(Hit{j, d}, B.near(qs, k, p))):
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      %Equal.sym(Bool, some(Hit{j, d}, B.way_if(B.touching(p, q), k, B.near(r, 1n+k, p))),
          (Nat.is_eq(k, j) && C.is_dir(B.touching(p, q), d)) || some(Hit{j, d}, B.near(r, 1n+k, p)), way_hit(B.touching(p, q), k, B.near(r, 1n+k, p), j, d)) : M.No(_)
      %Equal.sym(Bool, Nat.is_eq(k, j), False{}, C.not_same(k, j, lt)) : M.No((_ && C.is_dir(B.touching(p, q), d)) || some(Hit{j, d}, B.near(r, 1n+k, p)))
      none_below(r, 1n+k, p, j, d, I.grow(1n+j, k, lt))

def near_touch(qs: +List<B.Tile>, i: Nat, +k: Nat, +p: B.Tile, +d: Game.Rot, x: M.Yes(some(Hit{Nat.add(k, i), d}, B.near(qs, k, p)))) ->
    M.Yes(touch_at(qs, i, p, d)):
  match qs i:
    case Nil{} _:
      Empty.absurd(M.Yes(False{}), M.clash(x))
    case Con{+q, +r} 0n:
      +y = {(%A.add_zero(k) : M.Yes(some(Hit{_, d}, B.way_if(B.touching(p, q), k, B.near(r, 1n+k, p)))); x) :
        M.Yes(some(Hit{k, d}, B.way_if(B.touching(p, q), k, B.near(r, 1n+k, p))))}
      +z = {(%way_hit(B.touching(p, q), k, B.near(r, 1n+k, p), k, d) : M.Yes(_); y) :
        M.Yes((Nat.is_eq(k, k) && C.is_dir(B.touching(p, q), d)) || some(Hit{k, d}, B.near(r, 1n+k, p)))}
      tauts([some(Hit{k, d}, B.near(r, 1n+k, p)), C.is_dir(B.touching(p, q), d), Nat.is_eq(k, k)], [Or{An{V{0n}, V{1n}}, V{2n}}, Nt{V{2n}}], V{1n}, {==}, (z, (yes_not(some(Hit{k, d}, B.near(r, 1n+k, p)), none_below(r, 1n+k, p, k, d, Rep.le_refl(1n+k))), Unit{})))
    case Con{+q, +r} 1n++j:
      +y = {(%way_hit(B.touching(p, q), k, B.near(r, 1n+k, p), Nat.add(k, 1n+j), d) : M.Yes(_); x) :
        M.Yes((Nat.is_eq(k, Nat.add(k, 1n+j)) && C.is_dir(B.touching(p, q), d)) || some(Hit{Nat.add(k, 1n+j), d}, B.near(r, 1n+k, p)))}
      +z = {tauts([some(Hit{Nat.add(k, 1n+j), d}, B.near(r, 1n+k, p)), C.is_dir(B.touching(p, q), d), Nat.is_eq(k, Nat.add(k, 1n+j))], [Or{An{V{0n}, V{1n}}, V{2n}}, Nt{V{0n}}], V{2n}, {==}, (y, (yes_not(Nat.is_eq(k, Nat.add(k, 1n+j)), up_ne(k, j)), Unit{}))) :
        M.Yes(some(Hit{Nat.add(k, 1n+j), d}, B.near(r, 1n+k, p)))}
      near_touch(r, j, 1n+k, p, d, (%A.add_succ(k, j) : M.Yes(some(Hit{_, d}, B.near(r, 1n+k, p))); z))

# Only one block is on each side.
def count_touch(qs: +List<B.Tile>, i: Nat, +p: B.Tile, +d: Game.Rot, x: M.Yes(touch_at(qs, i, p, d))) -> I.covers(1n, C.tally(qs, p, d)):
  match qs i:
    case Nil{} _:
      Empty.absurd(I.covers(1n, 0n), M.clash(x))
    case Con{+q, +r} 0n:
      %Equal.sym(Bool, C.is_dir(B.touching(p, q), d), True{}, x) : I.covers(1n, Nat.add(M.ones(_), C.tally(r, p, d)))
      Unit{}
    case Con{+q, +r} 1n++j:
      Rep.le_trans(1n, C.tally(r, p, d), Nat.add(M.ones(C.is_dir(B.touching(p, q), d)), C.tally(r, p, d)), count_touch(r, j, p, d, x),
        C.lin([M.ones(C.is_dir(B.touching(p, q), d)), C.tally(r, p, d)], C.V{1n}, C.P{C.V{0n}, C.V{1n}}, {==}))

def head_none(b: Bool, +n: Nat, x: I.covers(Nat.add(M.ones(b), n), 0n)) -> M.No(b):
  match b:
    case True{}:
      Empty.absurd(M.No(True{}), x)
    case False{}:
      {==}

def tally_none(qs: +List<B.Tile>, +k: Nat, +p: B.Tile, +j: Nat, +d: Game.Rot, +z: I.covers(C.tally(qs, p, d), 0n)) -> M.No(some(Clash{j, d}, B.near(qs, k, p))):
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      %Equal.sym(Bool, some(Clash{j, d}, B.way_if(B.touching(p, q), k, B.near(r, 1n+k, p))),
          (Bool.not(Nat.is_eq(k, j)) && C.is_dir(B.touching(p, q), d)) || some(Clash{j, d}, B.near(r, 1n+k, p)), way_clash(B.touching(p, q), k, B.near(r, 1n+k, p), j, d)) : M.No(_)
      +h = {head_none(C.is_dir(B.touching(p, q), d), C.tally(r, p, d), z) : M.No(C.is_dir(B.touching(p, q), d))}
      %Equal.sym(Bool, some(Clash{j, d}, B.near(r, 1n+k, p)), False{}, tally_none(r, 1n+k, p, j, d,
          Rep.le_trans(C.tally(r, p, d), Nat.add(M.ones(C.is_dir(B.touching(p, q), d)), C.tally(r, p, d)), 0n,
            C.lin([M.ones(C.is_dir(B.touching(p, q), d)), C.tally(r, p, d)], C.V{1n}, C.P{C.V{0n}, C.V{1n}}, {==}), z))) :
        M.No((Bool.not(Nat.is_eq(k, j)) && C.is_dir(B.touching(p, q), d)) || _)
      not_yes((Bool.not(Nat.is_eq(k, j)) && C.is_dir(B.touching(p, q), d)) || False{},
        tauts([C.is_dir(B.touching(p, q), d), Nat.is_eq(k, j)], [Nt{V{1n}}], Nt{Or{An{Nt{V{0n}}, V{1n}}, Nt{Tt{}}}}, {==}, (yes_not(C.is_dir(B.touching(p, q), d), h), Unit{})))

def one_head(b: Bool, +n: Nat, x: I.covers(Nat.add(M.ones(b), n), 1n), y: I.covers(1n, n)) -> M.No(b):
  match b:
    case True{}:
      Empty.absurd(M.No(True{}), Rep.le_trans(1n, n, 0n, y, x))
    case False{}:
      {==}

def no_clash(qs: +List<B.Tile>, i: Nat, +k: Nat, +p: B.Tile, +d: Game.Rot, +x: M.Yes(touch_at(qs, i, p, d)), +one: I.covers(C.tally(qs, p, d), 1n)) ->
    M.No(some(Clash{Nat.add(k, i), d}, B.near(qs, k, p))):
  match qs i:
    case Nil{} _:
      {==}
    case Con{+q, +r} 0n:
      %Equal.sym(Nat, Nat.add(k, 0n), k, A.add_zero(k)) : M.No(some(Clash{_, d}, B.way_if(B.touching(p, q), k, B.near(r, 1n+k, p))))
      %Equal.sym(Bool, some(Clash{k, d}, B.way_if(B.touching(p, q), k, B.near(r, 1n+k, p))),
          (Bool.not(Nat.is_eq(k, k)) && C.is_dir(B.touching(p, q), d)) || some(Clash{k, d}, B.near(r, 1n+k, p)), way_clash(B.touching(p, q), k, B.near(r, 1n+k, p), k, d)) : M.No(_)
      %Equal.sym(Bool, Nat.is_eq(k, k), True{}, eq_self(k)) : M.No((Bool.not(_) && C.is_dir(B.touching(p, q), d)) || some(Clash{k, d}, B.near(r, 1n+k, p)))
      tally_none(r, 1n+k, p, k, d, (%x : I.covers(Nat.add(M.ones(_), C.tally(r, p, d)), 1n); one))
    case Con{+q, +r} 1n++j:
      +h = {one_head(C.is_dir(B.touching(p, q), d), C.tally(r, p, d), one, count_touch(r, j, p, d, x)) : M.No(C.is_dir(B.touching(p, q), d))}
      %Equal.sym(Bool, some(Clash{Nat.add(k, 1n+j), d}, B.way_if(B.touching(p, q), k, B.near(r, 1n+k, p))),
          (Bool.not(Nat.is_eq(k, Nat.add(k, 1n+j))) && C.is_dir(B.touching(p, q), d)) || some(Clash{Nat.add(k, 1n+j), d}, B.near(r, 1n+k, p)),
          way_clash(B.touching(p, q), k, B.near(r, 1n+k, p), Nat.add(k, 1n+j), d)) : M.No(_)
      %Equal.sym(Bool, some(Clash{Nat.add(k, 1n+j), d}, B.near(r, 1n+k, p)), False{},
          (%Equal.sym(Nat, Nat.add(k, 1n+j), 1n+Nat.add(k, j), A.add_succ(k, j)) : M.No(some(Clash{_, d}, B.near(r, 1n+k, p)));
            no_clash(r, j, 1n+k, p, d, x, (%h : I.covers(Nat.add(M.ones(_), C.tally(r, p, d)), 1n); one)))) :
        M.No((Bool.not(Nat.is_eq(k, Nat.add(k, 1n+j))) && C.is_dir(B.touching(p, q), d)) || _)
      not_yes((Bool.not(Nat.is_eq(k, Nat.add(k, 1n+j))) && C.is_dir(B.touching(p, q), d)) || False{},
        tauts([C.is_dir(B.touching(p, q), d), Nat.is_eq(k, Nat.add(k, 1n+j))], [Nt{V{1n}}], Nt{Or{An{Nt{V{0n}}, V{1n}}, Nt{Tt{}}}}, {==}, (yes_not(C.is_dir(B.touching(p, q), d), h), Unit{})))

# ---- If q is on side d of p, then p is on the opposite side of q ----

def on_dir(d: Game.Rot, e: Bool, n: Bool, w: Bool, s: Bool) -> Bool:
  match d:
    case Game.East{}:
      e
    case Game.North{}:
      Bool.not(e) && n
    case Game.West{}:
      Bool.not(e) && (Bool.not(n) && w)
    case Game.South{}:
      Bool.not(e) && (Bool.not(n) && (Bool.not(w) && s))

def toward_on(d: Game.Rot, e: Bool, n: Bool, w: Bool, s: Bool) -> {C.is_dir(M.toward(e, n, w, s), d) == on_dir(d, e, n, w, s) : Bool}:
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
      {==}
    case Game.East{} False{} True{} True{} False{}:
      {==}
    case Game.East{} False{} True{} False{} True{}:
      {==}
    case Game.East{} False{} True{} False{} False{}:
      {==}
    case Game.East{} False{} False{} True{} True{}:
      {==}
    case Game.East{} False{} False{} True{} False{}:
      {==}
    case Game.East{} False{} False{} False{} True{}:
      {==}
    case Game.East{} False{} False{} False{} False{}:
      {==}
    case Game.North{} True{} True{} True{} True{}:
      {==}
    case Game.North{} True{} True{} True{} False{}:
      {==}
    case Game.North{} True{} True{} False{} True{}:
      {==}
    case Game.North{} True{} True{} False{} False{}:
      {==}
    case Game.North{} True{} False{} True{} True{}:
      {==}
    case Game.North{} True{} False{} True{} False{}:
      {==}
    case Game.North{} True{} False{} False{} True{}:
      {==}
    case Game.North{} True{} False{} False{} False{}:
      {==}
    case Game.North{} False{} True{} True{} True{}:
      {==}
    case Game.North{} False{} True{} True{} False{}:
      {==}
    case Game.North{} False{} True{} False{} True{}:
      {==}
    case Game.North{} False{} True{} False{} False{}:
      {==}
    case Game.North{} False{} False{} True{} True{}:
      {==}
    case Game.North{} False{} False{} True{} False{}:
      {==}
    case Game.North{} False{} False{} False{} True{}:
      {==}
    case Game.North{} False{} False{} False{} False{}:
      {==}
    case Game.West{} True{} True{} True{} True{}:
      {==}
    case Game.West{} True{} True{} True{} False{}:
      {==}
    case Game.West{} True{} True{} False{} True{}:
      {==}
    case Game.West{} True{} True{} False{} False{}:
      {==}
    case Game.West{} True{} False{} True{} True{}:
      {==}
    case Game.West{} True{} False{} True{} False{}:
      {==}
    case Game.West{} True{} False{} False{} True{}:
      {==}
    case Game.West{} True{} False{} False{} False{}:
      {==}
    case Game.West{} False{} True{} True{} True{}:
      {==}
    case Game.West{} False{} True{} True{} False{}:
      {==}
    case Game.West{} False{} True{} False{} True{}:
      {==}
    case Game.West{} False{} True{} False{} False{}:
      {==}
    case Game.West{} False{} False{} True{} True{}:
      {==}
    case Game.West{} False{} False{} True{} False{}:
      {==}
    case Game.West{} False{} False{} False{} True{}:
      {==}
    case Game.West{} False{} False{} False{} False{}:
      {==}
    case Game.South{} True{} True{} True{} True{}:
      {==}
    case Game.South{} True{} True{} True{} False{}:
      {==}
    case Game.South{} True{} True{} False{} True{}:
      {==}
    case Game.South{} True{} True{} False{} False{}:
      {==}
    case Game.South{} True{} False{} True{} True{}:
      {==}
    case Game.South{} True{} False{} True{} False{}:
      {==}
    case Game.South{} True{} False{} False{} True{}:
      {==}
    case Game.South{} True{} False{} False{} False{}:
      {==}
    case Game.South{} False{} True{} True{} True{}:
      {==}
    case Game.South{} False{} True{} True{} False{}:
      {==}
    case Game.South{} False{} True{} False{} True{}:
      {==}
    case Game.South{} False{} True{} False{} False{}:
      {==}
    case Game.South{} False{} False{} True{} True{}:
      {==}
    case Game.South{} False{} False{} True{} False{}:
      {==}
    case Game.South{} False{} False{} False{} True{}:
      {==}
    case Game.South{} False{} False{} False{} False{}:
      {==}

def lt_one(+a: Nat, +b: Nat) -> Bool:
  Nat.is_lt(a, Nat.add(b, 1n))

def eq_one(+a: Nat, +b: Nat) -> Bool:
  Nat.is_eq(a, Nat.add(b, 1n))

def after_not(+a: Nat, +b: Nat, x: M.Yes(eq_one(a, b))) -> M.Yes(Bool.not(lt_one(a, b))):
  %Equal.sym(Nat, a, Nat.add(b, 1n), A.eq_of_is_eq(a, Nat.add(b, 1n), x)) : M.Yes(Bool.not(Nat.is_lt(_, Nat.add(b, 1n))))
  yes_not(Nat.is_lt(Nat.add(b, 1n), Nat.add(b, 1n)), A.lt_irrefl(Nat.add(b, 1n)))

def lt_two(a: Nat) -> M.Yes(Nat.is_lt(a, Nat.add(Nat.add(a, 1n), 1n))):
  match a:
    case 0n:
      {==}
    case 1n+p:
      lt_two(p)

def after_lt(+a: Nat, +b: Nat, x: M.Yes(eq_one(b, a))) -> M.Yes(lt_one(a, b)):
  %Equal.sym(Nat, b, Nat.add(a, 1n), A.eq_of_is_eq(b, Nat.add(a, 1n), x)) : M.Yes(Nat.is_lt(a, Nat.add(_, 1n)))
  lt_two(a)

def eq_turn(a: Nat, b: Nat) -> {Nat.is_eq(a, b) == Nat.is_eq(b, a) : Bool}:
  match a b:
    case 0n 0n:
      {==}
    case 0n 1n+q:
      {==}
    case 1n+p 0n:
      {==}
    case 1n+p 1n+q:
      eq_turn(p, q)

def turn_done(d: Game.Rot, +a: Bool, +b: Bool, +c: Bool, +f: Bool, +e: Bool, +n: Bool, +w: Bool, +s: Bool,
  +x: M.Yes(on_dir(d, (a && b) && e, (c && f) && n, (a && b) && w, (c && f) && s)), +he: M.Yes(imp(e, Bool.not(f))), +hn: M.Yes(imp(n, Bool.not(b))),
  +hw: M.Yes(imp(w, Bool.not(c))), +hs: M.Yes(imp(s, Bool.not(a))), +w2: M.Yes(imp(w, f)), +s2: M.Yes(imp(s, b))) ->
    M.Yes(on_dir(B.back(d), (b && a) && w, (f && c) && s, (b && a) && e, (f && c) && n)):
  match d:
    case Game.East{}:
      tauts([s, w, n, e, f, c, b, a], [An{An{V{0n}, V{1n}}, V{4n}}, Im{V{4n}, Nt{V{3n}}}, Im{V{5n}, Nt{V{1n}}}, Im{V{6n}, Nt{V{2n}}}, Im{V{7n}, Nt{V{0n}}}, Im{V{6n}, V{3n}}, Im{V{7n}, V{1n}}], An{Nt{An{An{V{1n}, V{0n}}, V{6n}}}, An{Nt{An{An{V{3n}, V{2n}}, V{7n}}}, An{An{V{1n}, V{0n}}, V{4n}}}}, {==}, (x, (he, (hn, (hw, (hs, (w2, (s2, Unit{}))))))))
    case Game.North{}:
      tauts([s, w, n, e, f, c, b, a], [An{Nt{An{An{V{0n}, V{1n}}, V{4n}}}, An{An{V{2n}, V{3n}}, V{5n}}}, Im{V{4n}, Nt{V{3n}}}, Im{V{5n}, Nt{V{1n}}}, Im{V{6n}, Nt{V{2n}}}, Im{V{7n}, Nt{V{0n}}}, Im{V{6n}, V{3n}}, Im{V{7n}, V{1n}}], An{Nt{An{An{V{1n}, V{0n}}, V{6n}}}, An{Nt{An{An{V{3n}, V{2n}}, V{7n}}}, An{Nt{An{An{V{1n}, V{0n}}, V{4n}}}, An{An{V{3n}, V{2n}}, V{5n}}}}}, {==}, (x, (he, (hn, (hw, (hs, (w2, (s2, Unit{}))))))))
    case Game.West{}:
      tauts([s, w, n, e, f, c, b, a], [An{Nt{An{An{V{0n}, V{1n}}, V{4n}}}, An{Nt{An{An{V{2n}, V{3n}}, V{5n}}}, An{An{V{0n}, V{1n}}, V{6n}}}}, Im{V{4n}, Nt{V{3n}}}, Im{V{5n}, Nt{V{1n}}}, Im{V{6n}, Nt{V{2n}}}, Im{V{7n}, Nt{V{0n}}}, Im{V{6n}, V{3n}}, Im{V{7n}, V{1n}}], An{An{V{1n}, V{0n}}, V{6n}}, {==}, (x, (he, (hn, (hw, (hs, (w2, (s2, Unit{}))))))))
    case Game.South{}:
      tauts([s, w, n, e, f, c, b, a], [An{Nt{An{An{V{0n}, V{1n}}, V{4n}}}, An{Nt{An{An{V{2n}, V{3n}}, V{5n}}}, An{Nt{An{An{V{0n}, V{1n}}, V{6n}}}, An{An{V{2n}, V{3n}}, V{7n}}}}}, Im{V{4n}, Nt{V{3n}}}, Im{V{5n}, Nt{V{1n}}}, Im{V{6n}, Nt{V{2n}}}, Im{V{7n}, Nt{V{0n}}}, Im{V{6n}, V{3n}}, Im{V{7n}, V{1n}}], An{Nt{An{An{V{1n}, V{0n}}, V{6n}}}, An{An{V{3n}, V{2n}}, V{7n}}}, {==}, (x, (he, (hn, (hw, (hs, (w2, (s2, Unit{}))))))))

def turn_flat(+d: Game.Rot, +px: Nat, +py: Nat, +qx: Nat, +qy: Nat,
  +x: M.Yes(on_dir(d, (lt_one(py, qy) && lt_one(qy, py)) && eq_one(qx, px), (lt_one(px, qx) && lt_one(qx, px)) && eq_one(qy, py),
    (lt_one(py, qy) && lt_one(qy, py)) && eq_one(px, qx), (lt_one(px, qx) && lt_one(qx, px)) && eq_one(py, qy)))) ->
  M.Yes(on_dir(B.back(d), (lt_one(qy, py) && lt_one(py, qy)) && eq_one(px, qx), (lt_one(qx, px) && lt_one(px, qx)) && eq_one(py, qy),
    (lt_one(qy, py) && lt_one(py, qy)) && eq_one(qx, px), (lt_one(qx, px) && lt_one(px, qx)) && eq_one(qy, py))):
  +e = {assume(eq_one(qx, px), Bool.not(lt_one(qx, px)), y => after_not(qx, px, y)) : M.Yes(imp(eq_one(qx, px), Bool.not(lt_one(qx, px))))}
  +n = {assume(eq_one(qy, py), Bool.not(lt_one(qy, py)), y => after_not(qy, py, y)) : M.Yes(imp(eq_one(qy, py), Bool.not(lt_one(qy, py))))}
  +w = {assume(eq_one(px, qx), Bool.not(lt_one(px, qx)), y => after_not(px, qx, y)) : M.Yes(imp(eq_one(px, qx), Bool.not(lt_one(px, qx))))}
  +s = {assume(eq_one(py, qy), Bool.not(lt_one(py, qy)), y => after_not(py, qy, y)) : M.Yes(imp(eq_one(py, qy), Bool.not(lt_one(py, qy))))}
  +w2 = {assume(eq_one(px, qx), lt_one(qx, px), y => after_lt(qx, px, y)) : M.Yes(imp(eq_one(px, qx), lt_one(qx, px)))}
  +s2 = {assume(eq_one(py, qy), lt_one(qy, py), y => after_lt(qy, py, y)) : M.Yes(imp(eq_one(py, qy), lt_one(qy, py)))}
  turn_done(d, lt_one(py, qy), lt_one(qy, py), lt_one(px, qx), lt_one(qx, px), eq_one(qx, px), eq_one(qy, py), eq_one(px, qx), eq_one(py, qy), x, e, n, w, s, w2, s2)

def touch_on(+d: Game.Rot, p: B.Tile, q: B.Tile) -> Bool:
  match p q:
    case B.Tile{pb, +px, +py, pr, pi, pt, pl} B.Tile{qb, +qx, +qy, qr, qi, qt, ql}:
      on_dir(d, (lt_one(py, qy) && lt_one(qy, py)) && eq_one(qx, px), (lt_one(px, qx) && lt_one(qx, px)) && eq_one(qy, py),
        (lt_one(py, qy) && lt_one(qy, py)) && eq_one(px, qx), (lt_one(px, qx) && lt_one(qx, px)) && eq_one(py, qy))

def flat_touch(+d: Game.Rot, p: B.Tile, q: B.Tile) -> {C.is_dir(B.touching(flat(p), flat(q)), d) == touch_on(d, p, q) : Bool}:
  match p q:
    case B.Tile{pb, +px, +py, pr, pi, pt, pl} B.Tile{qb, +qx, +qy, qr, qi, qt, ql}:
      %eq_turn(Nat.add(qx, 1n), px) : {C.is_dir(B.touching(B.Tile{B.Plastanium{}, px, py, pr, pi, pt, pl}, B.Tile{B.Plastanium{}, qx, qy, qr, qi, qt, ql}), d) ==
        on_dir(d, (lt_one(py, qy) && lt_one(qy, py)) && eq_one(qx, px), (lt_one(px, qx) && lt_one(qx, px)) && eq_one(qy, py),
          (lt_one(py, qy) && lt_one(qy, py)) && _, (lt_one(px, qx) && lt_one(qx, px)) && eq_one(py, qy)) : Bool}
      %eq_turn(Nat.add(qy, 1n), py) : {C.is_dir(B.touching(B.Tile{B.Plastanium{}, px, py, pr, pi, pt, pl}, B.Tile{B.Plastanium{}, qx, qy, qr, qi, qt, ql}), d) ==
        on_dir(d, (lt_one(py, qy) && lt_one(qy, py)) && eq_one(qx, px), (lt_one(px, qx) && lt_one(qx, px)) && eq_one(qy, py),
          (lt_one(py, qy) && lt_one(qy, py)) && Nat.is_eq(Nat.add(qx, 1n), px), (lt_one(px, qx) && lt_one(qx, px)) && _) : Bool}
      toward_on(d, (lt_one(py, qy) && lt_one(qy, py)) && eq_one(qx, px), (lt_one(px, qx) && lt_one(qx, px)) && eq_one(qy, py),
          (lt_one(py, qy) && lt_one(qy, py)) && Nat.is_eq(Nat.add(qx, 1n), px), (lt_one(px, qx) && lt_one(qx, px)) && Nat.is_eq(Nat.add(qy, 1n), py))

def turn_on(+d: Game.Rot, p: B.Tile, q: B.Tile, x: M.Yes(touch_on(d, p, q))) -> M.Yes(touch_on(B.back(d), q, p)):
  match p q:
    case B.Tile{pb, +px, +py, pr, pi, pt, pl} B.Tile{qb, +qx, +qy, qr, qi, qt, ql}:
      turn_flat(d, px, py, qx, qy, x)

def turn(+d: Game.Rot, +p: B.Tile, +q: B.Tile, x: M.Yes(C.is_dir(B.touching(flat(p), flat(q)), d))) -> M.Yes(C.is_dir(B.touching(flat(q), flat(p)), B.back(d))):
  %Equal.sym(Bool, C.is_dir(B.touching(flat(q), flat(p)), B.back(d)), touch_on(B.back(d), q, p), flat_touch(B.back(d), q, p)) : M.Yes(_)
  turn_on(d, p, q, (%flat_touch(d, p, q) : M.Yes(_); x))

# ---- One block on each side, four at most ----

def lift(t: B.Tile) -> B.Tile:
  match t:
    case B.Tile{b, x, y, rot, item, to, links}:
      C.lift_at(x, y, rot, item, to, links)

def lift_touch(t: B.Tile, q: B.Tile) -> {B.touching(flat(t), q) == B.touching(lift(t), q) : Maybe<&2, Game.Rot>}:
  match t q:
    case B.Tile{b, x, y, rot, item, to, links} B.Tile{qb, qx, qy, qr, qi, qt, ql}:
      {==}

def lift_tally(qs: +List<B.Tile>, +t: B.Tile, +d: Game.Rot) -> {C.tally(qs, flat(t), d) == C.tally(qs, lift(t), d) : Nat}:
  match qs:
    case Nil{}:
      {==}
    case Con{+q, +r}:
      %lift_touch(t, q) : {Nat.add(M.ones(C.is_dir(B.touching(flat(t), q), d)), C.tally(r, flat(t), d)) == Nat.add(M.ones(C.is_dir(_, d)), C.tally(r, lift(t), d)) : Nat}
      %lift_tally(r, t, d) : {Nat.add(M.ones(C.is_dir(B.touching(flat(t), q), d)), C.tally(r, flat(t), d)) == Nat.add(M.ones(C.is_dir(B.touching(flat(t), q), d)), _) : Nat}
      {==}

def lift_one(+qs: +List<B.Tile>, t: B.Tile, +d: Game.Rot, +ok: M.Yes(B.apart(qs))) -> I.covers(C.tally(qs, lift(t), d), 1n):
  match t:
    case B.Tile{b, +x, +y, +rot, +item, +to, +links}:
      C.side_one(qs, x, y, rot, item, to, links, d, ok)

def one_side(+qs: +List<B.Tile>, +t: B.Tile, +d: Game.Rot, +ok: M.Yes(B.apart(qs))) -> I.covers(C.tally(qs, flat(t), d), 1n):
  %Equal.sym(Nat, C.tally(qs, flat(t), d), C.tally(qs, lift(t), d), lift_tally(qs, t, d)) : I.covers(_, 1n)
  lift_one(qs, t, d, ok)

def four_ways(+qs: +List<B.Tile>, +t: B.Tile, +ok: M.Yes(B.apart(qs))) -> I.covers(C.ways(B.near(qs, 0n, flat(t))), 4n):
  +p = {flat(t) : B.Tile}
  Rep.le_trans(C.ways(B.near(qs, 0n, p)), C.four_sum(qs, p), 4n, C.near_sum(qs, 0n, p),
    I.combine(C.tally(qs, p, Game.East{}), 1n, Nat.add(C.tally(qs, p, Game.North{}), Nat.add(C.tally(qs, p, Game.West{}), C.tally(qs, p, Game.South{}))), 3n,
      one_side(qs, t, Game.East{}, ok),
      I.combine(C.tally(qs, p, Game.North{}), 1n, Nat.add(C.tally(qs, p, Game.West{}), C.tally(qs, p, Game.South{})), 2n, one_side(qs, t, Game.North{}, ok),
        I.combine(C.tally(qs, p, Game.West{}), 1n, C.tally(qs, p, Game.South{}), 1n, one_side(qs, t, Game.West{}, ok), one_side(qs, t, Game.South{}, ok)))))

# ---- The rings of a site ----

# The neighbours of block p in the order the luck gives.
def ring(+ps: +List<B.Tile>, +os: +List<B.Row>, p: Nat) -> +List<B.Way>:
  B.ring_at(B.rings(ps, 0n, ps, os), p)

def ring_is(qs: +List<B.Tile>, i: Nat, +k: Nat, +ps: +List<B.Tile>, +os: +List<B.Row>, y: M.Yes(tray(qs, i))) ->
    {B.ring_at(B.rings(qs, k, ps, os), i) == B.permute(B.row_at(os, Nat.add(k, i)), B.near(ps, 0n, tile(qs, i))) : +List<B.Way>}:
  match qs i:
    case Nil{} _:
      Empty.absurd({B.ring_at(Nil{}, i) == B.permute(B.row_at(os, Nat.add(k, i)), B.near(ps, 0n, tile(Nil{}, i))) : +List<B.Way>}, M.clash(y))
    case Con{+q, +r} 0n:
      %Equal.sym(Nat, Nat.add(k, 0n), k, A.add_zero(k)) : {B.permute(B.row_at(os, k), B.near(ps, 0n, q)) == B.permute(B.row_at(os, _), B.near(ps, 0n, q)) : +List<B.Way>}
      {==}
    case Con{+q, +r} 1n++j:
      %Equal.sym(Nat, Nat.add(k, 1n+j), 1n+Nat.add(k, j), A.add_succ(k, j)) : {B.ring_at(B.rings(r, 1n+k, ps, os), j) == B.permute(B.row_at(os, _), B.near(ps, 0n, tile(r, j))) : +List<B.Way>}
      ring_is(r, j, 1n+k, ps, os, y)

def ring_flat(+ps: +List<B.Tile>, +os: +List<B.Row>, +p: Nat, +y: M.Yes(tray(ps, p))) ->
    {ring(ps, os, p) == B.permute(B.row_at(os, p), B.near(ps, 0n, flat(tile(ps, p)))) : +List<B.Way>}:
  %Equal.sym(B.Tile, flat(tile(ps, p)), tile(ps, p), flat_at(ps, p, y)) : {ring(ps, os, p) == B.permute(B.row_at(os, p), B.near(ps, 0n, _)) : +List<B.Way>}
  ring_is(ps, p, 0n, ps, os, y)

def some_ring(+ps: +List<B.Tile>, +os: +List<B.Row>, +p: Nat, +y: M.Yes(tray(ps, p)), +t: Ask) ->
    {some(t, ring(ps, os, p)) == some(t, B.near(ps, 0n, flat(tile(ps, p)))) : Bool}:
  %Equal.sym(+List<B.Way>, ring(ps, os, p), B.permute(B.row_at(os, p), B.near(ps, 0n, flat(tile(ps, p)))), ring_flat(ps, os, p, y)) :
    {some(t, _) == some(t, B.near(ps, 0n, flat(tile(ps, p)))) : Bool}
  some_permute(t, B.row_at(os, p), B.near(ps, 0n, flat(tile(ps, p))))

def ring_four(+ps: +List<B.Tile>, +os: +List<B.Row>, +p: Nat, +y: M.Yes(tray(ps, p)), +ok: M.Yes(B.apart(ps))) -> I.covers(C.ways(ring(ps, os, p)), 4n):
  %Equal.sym(+List<B.Way>, ring(ps, os, p), B.permute(B.row_at(os, p), B.near(ps, 0n, flat(tile(ps, p)))), ring_flat(ps, os, p, y)) : I.covers(C.ways(_), 4n)
  C.around_len(B.row_at(os, p), ps, flat(tile(ps, p)), 4n, four_ways(ps, tile(ps, p), ok))

# If the conveyor q is next to the conveyor p on side d, then p is what q has on the other side.
def back_touch(+ps: +List<B.Tile>, +os: +List<B.Row>, +p: Nat, +q: Nat, +d: Game.Rot, +yp: M.Yes(tray(ps, p)), +yq: M.Yes(tray(ps, q)),
  x: M.Yes(some(Hit{q, d}, ring(ps, os, p)))) -> M.Yes(touch_at(ps, p, flat(tile(ps, q)), B.back(d))):
  +near = {(%some_ring(ps, os, p, yp, Hit{q, d}) : M.Yes(_); x) : M.Yes(some(Hit{q, d}, B.near(ps, 0n, flat(tile(ps, p)))))}
  +hit = {(%touch_tile(ps, q, flat(tile(ps, p)), d, yq) : M.Yes(_); near_touch(ps, q, 0n, flat(tile(ps, p)), d, near)) :
    M.Yes(C.is_dir(B.touching(flat(tile(ps, p)), tile(ps, q)), d))}
  +both = {(%Equal.sym(B.Tile, flat(tile(ps, q)), tile(ps, q), flat_at(ps, q, yq)) : M.Yes(C.is_dir(B.touching(flat(tile(ps, p)), _), d)); hit) :
    M.Yes(C.is_dir(B.touching(flat(tile(ps, p)), flat(tile(ps, q))), d))}
  %Equal.sym(Bool, touch_at(ps, p, flat(tile(ps, q)), B.back(d)), C.is_dir(B.touching(flat(tile(ps, q)), tile(ps, p)), B.back(d)),
    touch_tile(ps, p, flat(tile(ps, q)), B.back(d), yp)) : M.Yes(_)
  %flat_at(ps, p, yp) : M.Yes(C.is_dir(B.touching(flat(tile(ps, q)), _), B.back(d)))
  turn(d, tile(ps, p), tile(ps, q), both)

def back_hit(+ps: +List<B.Tile>, +os: +List<B.Row>, +p: Nat, +q: Nat, +d: Game.Rot, +yp: M.Yes(tray(ps, p)), +yq: M.Yes(tray(ps, q)),
  +x: M.Yes(some(Hit{q, d}, ring(ps, os, p)))) -> M.Yes(some(Hit{p, B.back(d)}, ring(ps, os, q))):
  %Equal.sym(Bool, some(Hit{p, B.back(d)}, ring(ps, os, q)), some(Hit{p, B.back(d)}, B.near(ps, 0n, flat(tile(ps, q)))),
    some_ring(ps, os, q, yq, Hit{p, B.back(d)})) : M.Yes(_)
  near_hit(ps, p, 0n, flat(tile(ps, q)), B.back(d), back_touch(ps, os, p, q, d, yp, yq, x))

def back_side(+ps: +List<B.Tile>, +os: +List<B.Row>, +p: Nat, +q: Nat, +d: Game.Rot, +yp: M.Yes(tray(ps, p)), +yq: M.Yes(tray(ps, q)), +ok: M.Yes(B.apart(ps)),
  +x: M.Yes(some(Hit{q, d}, ring(ps, os, p)))) -> M.Yes(is_at(side(ring(ps, os, q), B.back(d)), p)):
  hit_side(ring(ps, os, q), B.back(d), p, back_hit(ps, os, p, q, d, yp, yq, x),
    (%Equal.sym(Bool, some(Clash{p, B.back(d)}, ring(ps, os, q)), some(Clash{p, B.back(d)}, B.near(ps, 0n, flat(tile(ps, q)))),
      some_ring(ps, os, q, yq, Clash{p, B.back(d)})) : M.No(_);
      no_clash(ps, p, 0n, flat(tile(ps, q)), B.back(d), back_touch(ps, os, p, q, d, yp, yq, x), one_side(ps, tile(ps, q), B.back(d), ok))))

# ---- When a conveyor unloads ----

# What a conveyor sees: a placed conveyor pointing at it from the right and from the left, one behind,
# whether that one goes the same way, and one ahead.
type Eyes is Data:
  Eyes{right: Bool, left: Bool, behind: Bool, along: Bool, ahead: Bool}

# It unloads if those at its sides unload, nothing is ahead, and the one behind unloads or goes the same way.
def up(e: Eyes, a: Bool, b: Bool, o: Bool) -> Bool:
  match e:
    case Eyes{ca, cb, tc, tu, fr}:
      (Bool.not(ca) || a) && ((Bool.not(cb) || b) && ((tc && (o || tu)) && Bool.not(fr)))

# More unloading neighbours never stop a conveyor from unloading.
def up_mono(e: Eyes, +a: Bool, +b: Bool, +o: Bool, +a2: Bool, +b2: Bool, +o2: Bool, +x: M.Yes(imp(a, a2)), +y: M.Yes(imp(b, b2)), +z: M.Yes(imp(o, o2))) ->
    M.Yes(imp(up(e, a, b, o), up(e, a2, b2, o2))):
  match e:
    case Eyes{+ca, +cb, +tc, +tu, +fr}:
      tauts([o2, b2, a2, o, b, a, fr, tu, tc, cb, ca], [Im{V{5n}, V{8n}}, Im{V{6n}, V{9n}}, Im{V{7n}, V{10n}}], Im{An{Or{Nt{V{0n}}, V{5n}}, An{Or{Nt{V{1n}}, V{6n}}, An{An{V{2n}, Or{V{7n}, V{3n}}}, Nt{V{4n}}}}}, An{Or{Nt{V{0n}}, V{8n}}, An{Or{Nt{V{1n}}, V{9n}}, An{An{V{2n}, Or{V{10n}, V{3n}}}, Nt{V{4n}}}}}}, {==}, (x, (y, (z, Unit{}))))

# If two sets of unloading neighbours are each enough, so are those in both.
def up_meet(e: Eyes, +a: Bool, +b: Bool, +o: Bool, +a2: Bool, +b2: Bool, +o2: Bool) ->
    M.Yes(imp(up(e, a, b, o), imp(up(e, a2, b2, o2), up(e, a && a2, b && b2, o && o2)))):
  match e:
    case Eyes{+ca, +cb, +tc, +tu, +fr}:
      tauts([o2, b2, a2, o, b, a, fr, tu, tc, cb, ca], [Tt{}], Im{An{Or{Nt{V{0n}}, V{5n}}, An{Or{Nt{V{1n}}, V{6n}}, An{An{V{2n}, Or{V{7n}, V{3n}}}, Nt{V{4n}}}}}, Im{An{Or{Nt{V{0n}}, V{8n}}, An{Or{Nt{V{1n}}, V{9n}}, An{An{V{2n}, Or{V{10n}, V{3n}}}, Nt{V{4n}}}}}, An{Or{Nt{V{0n}}, An{V{5n}, V{8n}}}, An{Or{Nt{V{1n}}, An{V{6n}, V{9n}}}, An{An{V{2n}, Or{An{V{7n}, V{10n}}, V{3n}}}, Nt{V{4n}}}}}}}, {==}, ({==}, Unit{}))

def sees_right(e: Eyes) -> Bool:
  match e:
    case Eyes{ca, cb, tc, tu, fr}:
      ca

def sees_left(e: Eyes) -> Bool:
  match e:
    case Eyes{ca, cb, tc, tu, fr}:
      cb

def sees_behind(e: Eyes) -> Bool:
  match e:
    case Eyes{ca, cb, tc, tu, fr}:
      tc

# Only the conveyors it sees matter.
def up_seen(e: Eyes, +a: Bool, +b: Bool, +o: Bool, +a2: Bool, +b2: Bool, +o2: Bool, +x: M.Yes(imp(sees_right(e), imp(a, a2))),
  +y: M.Yes(imp(sees_left(e), imp(b, b2))), +z: M.Yes(imp(sees_behind(e), imp(o, o2)))) -> M.Yes(imp(up(e, a, b, o), up(e, a2, b2, o2))):
  match e:
    case Eyes{+ca, +cb, +tc, +tu, +fr}:
      tauts([o2, b2, a2, o, b, a, fr, tu, tc, cb, ca], [Im{V{0n}, Im{V{5n}, V{8n}}}, Im{V{1n}, Im{V{6n}, V{9n}}}, Im{V{2n}, Im{V{7n}, V{10n}}}], Im{An{Or{Nt{V{0n}}, V{5n}}, An{Or{Nt{V{1n}}, V{6n}}, An{An{V{2n}, Or{V{7n}, V{3n}}}, Nt{V{4n}}}}}, An{Or{Nt{V{0n}}, V{8n}}, An{Or{Nt{V{1n}}, V{9n}}, An{An{V{2n}, Or{V{10n}, V{3n}}}, Nt{V{4n}}}}}}, {==}, (x, (y, (z, Unit{}))))

def rot(+ps: +List<B.Tile>, p: Nat) -> Game.Rot:
  B.rot_at(ps, Some{p})

# The block placed among the first k on side d of p.
def at(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, p: Nat, d: Game.Rot) -> Maybe<&2, Nat>:
  B.beside(ring(ps, os, p), d, k)

# m is a plastanium conveyor going in direction d.
def goes(+ps: +List<B.Tile>, +m: Maybe<&2, Nat>, d: Game.Rot) -> Bool:
  B.is_tray(ps, m) && eqr(B.rot_at(ps, m), d)

def eyes(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat) -> Eyes:
  Eyes{goes(ps, at(ps, os, k, p, B.right(rot(ps, p))), B.back(B.right(rot(ps, p)))), goes(ps, at(ps, os, k, p, B.left(rot(ps, p))), B.back(B.left(rot(ps, p)))),
    B.is_tray(ps, at(ps, os, k, p, B.back(rot(ps, p)))), eqr(B.rot_at(ps, at(ps, os, k, p, B.back(rot(ps, p)))), rot(ps, p)),
    B.is_tray(ps, at(ps, os, k, p, rot(ps, p)))}

def lifts(ds: +List<B.Dock>, m: Maybe<&2, Nat>) -> Bool:
  B.unloads(B.dock_at(ds, m))

# Whether p unloads next.
def would(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat, +ds: +List<B.Dock>) -> Bool:
  up(eyes(ps, os, k, p), lifts(ds, at(ps, os, k, p, B.right(rot(ps, p)))), lifts(ds, at(ps, os, k, p, B.left(rot(ps, p)))), lifts(ds, at(ps, os, k, p, B.back(rot(ps, p)))))

def faced(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat) -> Bool:
  B.faced(ring(ps, os, p), ps, k)

# What a conveyor that does not unload is: this does not depend on the others.
def still(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat) -> B.Dock:
  B.dock_if(B.is_tray(ps, at(ps, os, k, p, rot(ps, p))) && Bool.not(faced(ps, os, k, p)))

def news(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat, +ds: +List<B.Dock>) -> B.Dock:
  B.new_dock(ps, ring(ps, os, p), rot(ps, p), k, ds)

def dock_if_not(b: Bool) -> M.No(B.unloads(B.dock_if(b))):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def choose_up(s: Bool, f: Bool, b: Bool, r: Bool) -> {B.unloads(B.choose_dock(s, f, b, r)) == (s && (Bool.not(f) && b)) : Bool}:
  match s f b r:
    case True{} True{} True{} True{}:
      {==}
    case True{} True{} True{} False{}:
      {==}
    case True{} True{} False{} True{}:
      {==}
    case True{} True{} False{} False{}:
      {==}
    case True{} False{} True{} True{}:
      {==}
    case True{} False{} True{} False{}:
      {==}
    case True{} False{} False{} True{}:
      {==}
    case True{} False{} False{} False{}:
      {==}
    case False{} True{} True{} True{}:
      {==}
    case False{} True{} True{} False{}:
      {==}
    case False{} True{} False{} True{}:
      {==}
    case False{} True{} False{} False{}:
      {==}
    case False{} False{} True{} True{}:
      {==}
    case False{} False{} True{} False{}:
      {==}
    case False{} False{} False{} True{}:
      {==}
    case False{} False{} False{} False{}:
      {==}

def news_up(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat, +ds: +List<B.Dock>) -> {B.unloads(news(ps, os, k, p, ds)) == would(ps, os, k, p, ds) : Bool}:
  +r = {rot(ps, p) : Game.Rot}
  +ma = {at(ps, os, k, p, B.right(r)) : Maybe<&2, Nat>}
  +mb = {at(ps, os, k, p, B.left(r)) : Maybe<&2, Nat>}
  +mo = {at(ps, os, k, p, B.back(r)) : Maybe<&2, Nat>}
  +behind = {B.blend_back(ps, ds, mo, r) : Bool}
  +straight = {Bool.not(B.blend_side(ps, ds, ma, B.right(r))) && Bool.not(B.blend_side(ps, ds, mb, B.left(r))) : Bool}
  +front = {B.is_tray(ps, at(ps, os, k, p, r)) : Bool}
  +free = {(Bool.not(behind) || (B.is_tray(ps, mo) && B.unloads(B.dock_at(ds, mo)))) && Bool.not(faced(ps, os, k, p)) : Bool}
  Equal.trans(Bool, B.unloads(B.choose_dock(straight, front, behind, free)), straight && (Bool.not(front) && behind), would(ps, os, k, p, ds),
    choose_up(straight, front, behind, free),
    same_of(straight && (Bool.not(front) && behind), would(ps, os, k, p, ds),
      tauts([front, lifts(ds, mo), eqr(B.rot_at(ps, mo), r), B.is_tray(ps, mo), lifts(ds, mb), eqr(B.rot_at(ps, mb), B.back(B.left(r))), B.is_tray(ps, mb), lifts(ds, ma), eqr(B.rot_at(ps, ma), B.back(B.right(r))), B.is_tray(ps, ma)], [Tt{}], Sm{An{An{Nt{An{V{0n}, An{Nt{V{2n}}, V{1n}}}}, Nt{An{V{3n}, An{Nt{V{5n}}, V{4n}}}}}, An{Nt{V{9n}}, An{V{6n}, Or{V{8n}, V{7n}}}}}, An{Or{Nt{An{V{0n}, V{1n}}}, V{2n}}, An{Or{Nt{An{V{3n}, V{4n}}}, V{5n}}, An{An{V{6n}, Or{V{8n}, V{7n}}}, Nt{V{9n}}}}}}, {==}, ({==}, Unit{}))))

# ---- A conveyor that is pointed at ----

def faced_at(yes: Bool, +to: Nat, +dir: Game.Rot, +r: +List<B.Way>, +ps: +List<B.Tile>, +k: Nat, +j: Nat, +d: Game.Rot, +e: {(Nat.is_eq(to, j) && eqr(dir, d)) == yes : Bool},
  x: M.Yes(yes || some(Hit{j, d}, r)), y: M.Yes(Nat.is_lt(j, k)), z: M.Yes(goes(ps, Some{j}, B.back(d))), w: M.Yes(some(Hit{j, d}, r)) -> M.Yes(B.faced(r, ps, k))) ->
    M.Yes((Nat.is_lt(to, k) && (B.is_tray(ps, Some{to}) && B.turned(B.rot_at(ps, Some{to}), B.back(dir)))) || B.faced(r, ps, k)):
  match yes:
    case True{}:
      +i = {A.eq_of_is_eq(to, j, M.left(Nat.is_eq(to, j), eqr(dir, d), e)) : {to == j : Nat}}
      +g = {rot_same(dir, d, M.right(Nat.is_eq(to, j), eqr(dir, d), e)) : {dir == d : Game.Rot}}
      %Equal.sym(Nat, to, j, i) : M.Yes((Nat.is_lt(_, k) && (B.is_tray(ps, Some{_}) && B.turned(B.rot_at(ps, Some{_}), B.back(dir)))) || B.faced(r, ps, k))
      %Equal.sym(Game.Rot, dir, d, g) : M.Yes((Nat.is_lt(j, k) && (B.is_tray(ps, Some{j}) && B.turned(B.rot_at(ps, Some{j}), B.back(_)))) || B.faced(r, ps, k))
      left_or(Nat.is_lt(j, k) && goes(ps, Some{j}, B.back(d)), B.faced(r, ps, k), C.yes_and(Nat.is_lt(j, k), goes(ps, Some{j}, B.back(d)), y, z))
    case False{}:
      right_or(Nat.is_lt(to, k) && (B.is_tray(ps, Some{to}) && B.turned(B.rot_at(ps, Some{to}), B.back(dir))), B.faced(r, ps, k), w(x))

def faced_by(ws: +List<B.Way>, +ps: +List<B.Tile>, +k: Nat, +j: Nat, +d: Game.Rot, x: M.Yes(some(Hit{j, d}, ws)), +y: M.Yes(Nat.is_lt(j, k)),
  +z: M.Yes(goes(ps, Some{j}, B.back(d)))) -> M.Yes(B.faced(ws, ps, k)):
  match ws:
    case Nil{}:
      x
    case Con{B.Way{+to, +dir}, +r}:
      faced_at(Nat.is_eq(to, j) && eqr(dir, d), to, dir, r, ps, k, j, d, {==}, x, y, z, w => faced_by(r, ps, k, j, d, w, y, z))

# A block on side d, once it is placed.
def At(+ws: +List<B.Way>, +k: Nat, +d: Game.Rot, m: Maybe<&2, Nat>) -> Data:
  match m:
    case None{}:
      Unit
    case Some{+j}:
      M.Both(M.Yes(some(Hit{j, d}, ws)), M.Yes(Nat.is_lt(j, k)))

def at_keep(yes: Bool, +ws: +List<B.Way>, +k: Nat, +d: Game.Rot, +j: Nat, e: {Nat.is_lt(j, k) == yes : Bool}, x: M.Yes(some(Hit{j, d}, ws))) ->
    At(ws, k, d, B.keep_placed(yes, j)):
  match yes:
    case True{}:
      (x, e)
    case False{}:
      Unit{}

def at_of(m: Maybe<&2, Nat>, +ws: +List<B.Way>, +k: Nat, +d: Game.Rot, e: {side(ws, d) == m : Maybe<&2, Nat>}) -> At(ws, k, d, B.earlier(m, k)):
  match m:
    case None{}:
      Unit{}
    case Some{+j}:
      at_keep(Nat.is_lt(j, k), ws, k, d, j, {==}, side_hit(ws, d, j, (%Equal.sym(Maybe<&2, Nat>, side(ws, d), Some{j}, e) : M.Yes(is_at(_, j)); eq_self(j))))

def at_ok(+ws: +List<B.Way>, +k: Nat, +d: Game.Rot) -> At(ws, k, d, B.beside(ws, d, k)):
  at_of(side(ws, d), ws, k, d, {==})

def points_some(+ws: +List<B.Way>, +ps: +List<B.Tile>, +k: Nat, +d: Game.Rot, +j: Nat, +h: M.Yes(some(Hit{j, d}, ws)), +l: M.Yes(Nat.is_lt(j, k))) ->
    M.Yes(imp(goes(ps, Some{j}, B.back(d)), B.faced(ws, ps, k))):
  assume(goes(ps, Some{j}, B.back(d)), B.faced(ws, ps, k), z => faced_by(ws, ps, k, j, d, h, l, z))

def points_at(m: Maybe<&2, Nat>, +ws: +List<B.Way>, +ps: +List<B.Tile>, +k: Nat, +d: Game.Rot, x: At(ws, k, d, m)) -> M.Yes(imp(goes(ps, m, B.back(d)), B.faced(ws, ps, k))):
  match m:
    case None{}:
      {==}
    case Some{+j}:
      (h, l) = x
      points_some(ws, ps, k, d, j, h, l)

def right_face(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat, +d: Game.Rot) -> M.Yes(imp(goes(ps, at(ps, os, k, p, d), B.back(d)), faced(ps, os, k, p))):
  points_at(at(ps, os, k, p, d), ring(ps, os, p), ps, k, d, at_ok(ring(ps, os, p), k, d))

def choose_down(s: Bool, f: Bool, b: Bool, r: Bool, g: Bool, x: M.No(s && (Bool.not(f) && b)), y: M.Yes(imp(f, (Bool.not(s) || iff(r, g)) && imp(Bool.not(s), Bool.not(g))))) ->
    {B.choose_dock(s, f, b, r) == B.dock_if(f && g) : B.Dock}:
  match s f b r g:
    case True{} True{} True{} True{} True{}:
      {==}
    case True{} True{} True{} True{} False{}:
      Empty.absurd({B.Loads{} == B.Hauls{} : B.Dock}, M.clash(y))
    case True{} True{} True{} False{} True{}:
      Empty.absurd({B.Hauls{} == B.Loads{} : B.Dock}, M.clash(y))
    case True{} True{} True{} False{} False{}:
      {==}
    case True{} True{} False{} True{} True{}:
      {==}
    case True{} True{} False{} True{} False{}:
      Empty.absurd({B.Loads{} == B.Hauls{} : B.Dock}, M.clash(y))
    case True{} True{} False{} False{} True{}:
      Empty.absurd({B.Hauls{} == B.Loads{} : B.Dock}, M.clash(y))
    case True{} True{} False{} False{} False{}:
      {==}
    case True{} False{} True{} True{} True{}:
      Empty.absurd({B.Unloads{} == B.Hauls{} : B.Dock}, A.true_false(x))
    case True{} False{} True{} True{} False{}:
      Empty.absurd({B.Unloads{} == B.Hauls{} : B.Dock}, A.true_false(x))
    case True{} False{} True{} False{} True{}:
      Empty.absurd({B.Unloads{} == B.Hauls{} : B.Dock}, A.true_false(x))
    case True{} False{} True{} False{} False{}:
      Empty.absurd({B.Unloads{} == B.Hauls{} : B.Dock}, A.true_false(x))
    case True{} False{} False{} True{} True{}:
      {==}
    case True{} False{} False{} True{} False{}:
      {==}
    case True{} False{} False{} False{} True{}:
      {==}
    case True{} False{} False{} False{} False{}:
      {==}
    case False{} True{} True{} True{} True{}:
      Empty.absurd({B.Hauls{} == B.Loads{} : B.Dock}, M.clash(y))
    case False{} True{} True{} True{} False{}:
      {==}
    case False{} True{} True{} False{} True{}:
      Empty.absurd({B.Hauls{} == B.Loads{} : B.Dock}, M.clash(y))
    case False{} True{} True{} False{} False{}:
      {==}
    case False{} True{} False{} True{} True{}:
      Empty.absurd({B.Hauls{} == B.Loads{} : B.Dock}, M.clash(y))
    case False{} True{} False{} True{} False{}:
      {==}
    case False{} True{} False{} False{} True{}:
      Empty.absurd({B.Hauls{} == B.Loads{} : B.Dock}, M.clash(y))
    case False{} True{} False{} False{} False{}:
      {==}
    case False{} False{} True{} True{} True{}:
      {==}
    case False{} False{} True{} True{} False{}:
      {==}
    case False{} False{} True{} False{} True{}:
      {==}
    case False{} False{} True{} False{} False{}:
      {==}
    case False{} False{} False{} True{} True{}:
      {==}
    case False{} False{} False{} True{} False{}:
      {==}
    case False{} False{} False{} False{} True{}:
      {==}
    case False{} False{} False{} False{} False{}:
      {==}

# A conveyor that will not unload settles at once.
def news_down(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat, +ds: +List<B.Dock>, +n: M.No(would(ps, os, k, p, ds))) -> {news(ps, os, k, p, ds) == still(ps, os, k, p) : B.Dock}:
  +r = {rot(ps, p) : Game.Rot}
  +ma = {at(ps, os, k, p, B.right(r)) : Maybe<&2, Nat>}
  +mb = {at(ps, os, k, p, B.left(r)) : Maybe<&2, Nat>}
  +mo = {at(ps, os, k, p, B.back(r)) : Maybe<&2, Nat>}
  +behind = {B.blend_back(ps, ds, mo, r) : Bool}
  +straight = {Bool.not(B.blend_side(ps, ds, ma, B.right(r))) && Bool.not(B.blend_side(ps, ds, mb, B.left(r))) : Bool}
  +front = {B.is_tray(ps, at(ps, os, k, p, r)) : Bool}
  +fc = {faced(ps, os, k, p) : Bool}
  +free = {(Bool.not(behind) || (B.is_tray(ps, mo) && B.unloads(B.dock_at(ds, mo)))) && Bool.not(fc) : Bool}
  +fa = {right_face(ps, os, k, p, B.right(r)) : M.Yes(imp(goes(ps, ma, B.back(B.right(r))), fc))}
  +fb = {right_face(ps, os, k, p, B.left(r)) : M.Yes(imp(goes(ps, mb, B.back(B.left(r))), fc))}
  +fo = {(%back_back(r) : M.Yes(imp(goes(ps, mo, _), fc)); right_face(ps, os, k, p, B.back(r))) : M.Yes(imp(goes(ps, mo, r), fc))}
  +w = {Equal.trans(Bool, straight && (Bool.not(front) && behind), B.unloads(news(ps, os, k, p, ds)), False{},
      Equal.sym(Bool, B.unloads(B.choose_dock(straight, front, behind, free)), straight && (Bool.not(front) && behind), choose_up(straight, front, behind, free)),
      Equal.trans(Bool, B.unloads(news(ps, os, k, p, ds)), would(ps, os, k, p, ds), False{}, news_up(ps, os, k, p, ds), n)) : M.No(straight && (Bool.not(front) && behind))}
  choose_down(straight, front, behind, free, Bool.not(fc), w,
    tauts([fc, front, lifts(ds, mo), eqr(B.rot_at(ps, mo), r), B.is_tray(ps, mo), lifts(ds, mb), eqr(B.rot_at(ps, mb), B.back(B.left(r))), B.is_tray(ps, mb), lifts(ds, ma), eqr(B.rot_at(ps, ma), B.back(B.right(r))), B.is_tray(ps, ma)], [Im{An{V{0n}, V{1n}}, V{10n}}, Im{An{V{3n}, V{4n}}, V{10n}}, Im{An{V{6n}, V{7n}}, V{10n}}], Im{V{9n}, An{Or{Nt{An{Nt{An{V{0n}, An{Nt{V{2n}}, V{1n}}}}, Nt{An{V{3n}, An{Nt{V{5n}}, V{4n}}}}}}, Sm{An{Or{Nt{An{V{6n}, Or{V{8n}, V{7n}}}}, An{V{6n}, V{8n}}}, Nt{V{10n}}}, Nt{V{10n}}}}, Im{Nt{An{Nt{An{V{0n}, An{Nt{V{2n}}, V{1n}}}}, Nt{An{V{3n}, An{Nt{V{5n}}, V{4n}}}}}}, Nt{Nt{V{10n}}}}}}, {==}, (fa, (fb, (fo, Unit{})))))

# ---- How far each conveyor has come in one placement ----

# Fresh: it has not unloaded yet. Risen: it unloads. Spent: it did, or it never can.
type Stage is Data:
  Fresh{}
  Risen{}
  Spent{}

# set: it has settled between hauling and loading.
type Mark is Data:
  Mark{stage: Stage, set: Bool}

def risen(g: Mark) -> Bool:
  match g:
    case Mark{Fresh{}, s}:
      False{}
    case Mark{Risen{}, s}:
      True{}
    case Mark{Spent{}, s}:
      False{}

def had(g: Mark) -> Bool:
  match g:
    case Mark{Fresh{}, s}:
      False{}
    case Mark{Risen{}, s}:
      True{}
    case Mark{Spent{}, s}:
      True{}

def live(g: Mark) -> Bool:
  match g:
    case Mark{Fresh{}, s}:
      True{}
    case Mark{Risen{}, s}:
      True{}
    case Mark{Spent{}, s}:
      False{}

def settled(g: Mark) -> Bool:
  match g:
    case Mark{t, s}:
      s

# The changes it can still make.
def weight(g: Mark) -> Nat:
  match g:
    case Mark{Fresh{}, True{}}:
      2n
    case Mark{Fresh{}, False{}}:
      3n
    case Mark{Risen{}, True{}}:
      1n
    case Mark{Risen{}, False{}}:
      2n
    case Mark{Spent{}, True{}}:
      0n
    case Mark{Spent{}, False{}}:
      1n

def next(g: Mark, w: Bool) -> Mark:
  match g w:
    case Mark{t, s} True{}:
      Mark{Risen{}, True{}}
    case Mark{Fresh{}, s} False{}:
      Mark{Fresh{}, True{}}
    case Mark{Risen{}, s} False{}:
      Mark{Spent{}, True{}}
    case Mark{Spent{}, s} False{}:
      Mark{Spent{}, True{}}

def imp_self(a: Bool) -> M.Yes(imp(a, a)):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def mark_get(g: Maybe<&2, Mark>) -> Mark:
  match g:
    case None{}:
      Mark{Fresh{}, False{}}
    case Some{x}:
      x

def mark(gs: +List<Mark>, m: Maybe<&2, Nat>) -> Mark:
  match m:
    case None{}:
      Mark{Fresh{}, False{}}
    case Some{i}:
      mark_get(List.get(&2, Mark, gs, i))

def total(gs: +List<Mark>) -> Nat:
  match gs:
    case Nil{}:
      0n
    case Con{g, r}:
      Nat.add(weight(g), total(r))

def next_had(g: Mark, w: Bool) -> M.Yes(imp(had(g), had(next(g, w)))):
  match g w:
    case Mark{Fresh{}, True{}} True{}:
      {==}
    case Mark{Fresh{}, True{}} False{}:
      {==}
    case Mark{Fresh{}, False{}} True{}:
      {==}
    case Mark{Fresh{}, False{}} False{}:
      {==}
    case Mark{Risen{}, True{}} True{}:
      {==}
    case Mark{Risen{}, True{}} False{}:
      {==}
    case Mark{Risen{}, False{}} True{}:
      {==}
    case Mark{Risen{}, False{}} False{}:
      {==}
    case Mark{Spent{}, True{}} True{}:
      {==}
    case Mark{Spent{}, True{}} False{}:
      {==}
    case Mark{Spent{}, False{}} True{}:
      {==}
    case Mark{Spent{}, False{}} False{}:
      {==}

def risen_had(g: Mark) -> M.Yes(imp(risen(g), had(g))):
  match g:
    case Mark{Fresh{}, True{}}:
      {==}
    case Mark{Fresh{}, False{}}:
      {==}
    case Mark{Risen{}, True{}}:
      {==}
    case Mark{Risen{}, False{}}:
      {==}
    case Mark{Spent{}, True{}}:
      {==}
    case Mark{Spent{}, False{}}:
      {==}

def risen_live(g: Mark) -> M.Yes(imp(risen(g), live(g))):
  match g:
    case Mark{Fresh{}, True{}}:
      {==}
    case Mark{Fresh{}, False{}}:
      {==}
    case Mark{Risen{}, True{}}:
      {==}
    case Mark{Risen{}, False{}}:
      {==}
    case Mark{Spent{}, True{}}:
      {==}
    case Mark{Spent{}, False{}}:
      {==}

def both_risen(g: Mark) -> {(had(g) && live(g)) == risen(g) : Bool}:
  match g:
    case Mark{Fresh{}, True{}}:
      {==}
    case Mark{Fresh{}, False{}}:
      {==}
    case Mark{Risen{}, True{}}:
      {==}
    case Mark{Risen{}, False{}}:
      {==}
    case Mark{Spent{}, True{}}:
      {==}
    case Mark{Spent{}, False{}}:
      {==}

def next_risen(g: Mark, w: Bool) -> {risen(next(g, w)) == w : Bool}:
  match g w:
    case Mark{Fresh{}, True{}} True{}:
      {==}
    case Mark{Fresh{}, True{}} False{}:
      {==}
    case Mark{Fresh{}, False{}} True{}:
      {==}
    case Mark{Fresh{}, False{}} False{}:
      {==}
    case Mark{Risen{}, True{}} True{}:
      {==}
    case Mark{Risen{}, True{}} False{}:
      {==}
    case Mark{Risen{}, False{}} True{}:
      {==}
    case Mark{Risen{}, False{}} False{}:
      {==}
    case Mark{Spent{}, True{}} True{}:
      {==}
    case Mark{Spent{}, True{}} False{}:
      {==}
    case Mark{Spent{}, False{}} True{}:
      {==}
    case Mark{Spent{}, False{}} False{}:
      {==}

def next_set(g: Mark, w: Bool) -> M.Yes(settled(next(g, w))):
  match g w:
    case Mark{Fresh{}, True{}} True{}:
      {==}
    case Mark{Fresh{}, True{}} False{}:
      {==}
    case Mark{Fresh{}, False{}} True{}:
      {==}
    case Mark{Fresh{}, False{}} False{}:
      {==}
    case Mark{Risen{}, True{}} True{}:
      {==}
    case Mark{Risen{}, True{}} False{}:
      {==}
    case Mark{Risen{}, False{}} True{}:
      {==}
    case Mark{Risen{}, False{}} False{}:
      {==}
    case Mark{Spent{}, True{}} True{}:
      {==}
    case Mark{Spent{}, True{}} False{}:
      {==}
    case Mark{Spent{}, False{}} True{}:
      {==}
    case Mark{Spent{}, False{}} False{}:
      {==}

def next_stage(g: Mark, w: Bool) -> M.Yes(iff(live(next(g, w)), w || (live(g) && Bool.not(risen(g))))):
  match g w:
    case Mark{Fresh{}, True{}} True{}:
      {==}
    case Mark{Fresh{}, True{}} False{}:
      {==}
    case Mark{Fresh{}, False{}} True{}:
      {==}
    case Mark{Fresh{}, False{}} False{}:
      {==}
    case Mark{Risen{}, True{}} True{}:
      {==}
    case Mark{Risen{}, True{}} False{}:
      {==}
    case Mark{Risen{}, False{}} True{}:
      {==}
    case Mark{Risen{}, False{}} False{}:
      {==}
    case Mark{Spent{}, True{}} True{}:
      {==}
    case Mark{Spent{}, True{}} False{}:
      {==}
    case Mark{Spent{}, False{}} True{}:
      {==}
    case Mark{Spent{}, False{}} False{}:
      {==}


def next_less(g: Mark, w: Bool, x: M.Yes((w && (Bool.not(risen(g)) && live(g))) || (Bool.not(w) && (risen(g) || Bool.not(settled(g)))))) ->
    I.covers(1n+weight(next(g, w)), weight(g)):
  match g w:
    case Mark{Fresh{}, True{}} True{}:
      Unit{}
    case Mark{Fresh{}, True{}} False{}:
      Empty.absurd(I.covers(3n, 2n), M.clash(x))
    case Mark{Fresh{}, False{}} True{}:
      Unit{}
    case Mark{Fresh{}, False{}} False{}:
      Unit{}
    case Mark{Risen{}, True{}} True{}:
      Empty.absurd(I.covers(2n, 1n), M.clash(x))
    case Mark{Risen{}, True{}} False{}:
      Unit{}
    case Mark{Risen{}, False{}} True{}:
      Empty.absurd(I.covers(2n, 2n), M.clash(x))
    case Mark{Risen{}, False{}} False{}:
      Unit{}
    case Mark{Spent{}, True{}} True{}:
      Empty.absurd(I.covers(2n, 0n), M.clash(x))
    case Mark{Spent{}, True{}} False{}:
      Empty.absurd(I.covers(1n, 0n), M.clash(x))
    case Mark{Spent{}, False{}} True{}:
      Empty.absurd(I.covers(2n, 1n), M.clash(x))
    case Mark{Spent{}, False{}} False{}:
      Unit{}

def next_live(g: Mark, w: Bool, a: M.Yes(imp(w, live(g)))) -> M.Yes(imp(live(next(g, w)), live(g))):
  match g w:
    case Mark{Fresh{}, s} True{}:
      {==}
    case Mark{Fresh{}, s} False{}:
      {==}
    case Mark{Risen{}, s} True{}:
      {==}
    case Mark{Risen{}, s} False{}:
      {==}
    case Mark{Spent{}, s} True{}:
      a
    case Mark{Spent{}, s} False{}:
      {==}

def mark_same(gs: +List<Mark>, i: Nat, +g: Mark, lt: I.covers(1n+i, List.length(&2, Mark, gs))) -> {mark(List.set(&2, Mark, gs, i, g), Some{i}) == g : Mark}:
  match gs i:
    case Nil{} _:
      Empty.absurd({mark(Nil{}, Some{i}) == g : Mark}, lt)
    case Con{h, t} 0n:
      {==}
    case Con{h, t} 1n+j:
      mark_same(t, j, g, lt)

def mark_other(gs: +List<Mark>, i: Nat, +g: Mark, j: Nat, ne: M.No(Nat.is_eq(i, j))) -> {mark(List.set(&2, Mark, gs, i, g), Some{j}) == mark(gs, Some{j}) : Mark}:
  match gs i j:
    case Nil{} _ _:
      {==}
    case Con{h, t} 0n 0n:
      Empty.absurd({g == h : Mark}, A.true_false(ne))
    case Con{h, t} 0n 1n+q:
      {==}
    case Con{h, t} 1n+p 0n:
      {==}
    case Con{h, t} 1n+p 1n+q:
      mark_other(t, p, g, q, ne)

def dock_same(ds: +List<B.Dock>, i: Nat, +d: B.Dock, lt: I.covers(1n+i, List.length(&2, B.Dock, ds))) -> {B.dock_at(List.set(&2, B.Dock, ds, i, d), Some{i}) == d : B.Dock}:
  match ds i:
    case Nil{} _:
      Empty.absurd({B.dock_at(Nil{}, Some{i}) == d : B.Dock}, lt)
    case Con{h, t} 0n:
      {==}
    case Con{h, t} 1n+j:
      dock_same(t, j, d, lt)

def dock_other(ds: +List<B.Dock>, i: Nat, +d: B.Dock, j: Nat, ne: M.No(Nat.is_eq(i, j))) -> {B.dock_at(List.set(&2, B.Dock, ds, i, d), Some{j}) == B.dock_at(ds, Some{j}) : B.Dock}:
  match ds i j:
    case Nil{} _ _:
      {==}
    case Con{h, t} 0n 0n:
      Empty.absurd({d == h : B.Dock}, A.true_false(ne))
    case Con{h, t} 0n 1n+q:
      {==}
    case Con{h, t} 1n+p 0n:
      {==}
    case Con{h, t} 1n+p 1n+q:
      dock_other(t, p, d, q, ne)

# A change only moves a mark on.
def set_had(gs: +List<Mark>, i: Nat, +w: Bool, j: Nat) -> M.Yes(imp(had(mark(gs, Some{j})), had(mark(List.set(&2, Mark, gs, i, next(mark(gs, Some{i}), w)), Some{j})))):
  match gs i j:
    case Nil{} _ _:
      {==}
    case Con{+h, t} 0n 0n:
      next_had(h, w)
    case Con{+h, +t} 0n 1n++q:
      imp_self(had(mark(t, Some{q})))
    case Con{+h, t} 1n+p 0n:
      imp_self(had(h))
    case Con{+h, +t} 1n+p 1n+q:
      set_had(t, p, w, q)

def set_live(gs: +List<Mark>, i: Nat, +w: Bool, j: Nat, a: M.Yes(imp(w, live(mark(gs, Some{i}))))) -> M.Yes(imp(live(mark(List.set(&2, Mark, gs, i, next(mark(gs, Some{i}), w)), Some{j})), live(mark(gs, Some{j})))):
  match gs i j:
    case Nil{} _ _:
      {==}
    case Con{+h, t} 0n 0n:
      next_live(h, w, a)
    case Con{+h, +t} 0n 1n++q:
      imp_self(live(mark(t, Some{q})))
    case Con{+h, t} 1n+p 0n:
      imp_self(live(h))
    case Con{+h, +t} 1n+p 1n+q:
      set_live(t, p, w, q, a)

def moved(+gs: +List<Mark>, i: Nat, +w: Bool) -> +List<Mark>:
  +j = i
  List.set(&2, Mark, gs, j, next(mark(gs, Some{j}), w))

def had_on(+gs: +List<Mark>, +i: Nat, +w: Bool, m: Maybe<&2, Nat>) -> M.Yes(imp(had(mark(gs, m)), had(mark(moved(gs, i, w), m)))):
  match m:
    case None{}:
      {==}
    case Some{j}:
      set_had(gs, i, w, j)

def live_on(+gs: +List<Mark>, +i: Nat, +w: Bool, m: Maybe<&2, Nat>, a: M.Yes(imp(w, live(mark(gs, Some{i}))))) -> M.Yes(imp(live(mark(moved(gs, i, w), m)), live(mark(gs, m)))):
  match m:
    case None{}:
      {==}
    case Some{j}:
      set_live(gs, i, w, j, a)

def total_set(gs: +List<Mark>, i: Nat, +g: Mark, lt: I.covers(1n+i, List.length(&2, Mark, gs)), x: I.covers(1n+weight(g), weight(mark(gs, Some{i})))) ->
    I.covers(1n+total(List.set(&2, Mark, gs, i, g)), total(gs)):
  match gs i:
    case Nil{} _:
      Empty.absurd(I.covers(1n, 0n), lt)
    case Con{+h, +t} 0n:
      I.combine(1n+weight(g), weight(h), total(t), total(t), x, Rep.le_refl(total(t)))
    case Con{+h, +t} 1n++j:
      C.lin1([weight(h), total(List.set(&2, Mark, t, j, g)), total(t)], C.P{C.K{1n}, C.V{1n}}, C.V{2n}, C.P{C.K{1n}, C.P{C.V{0n}, C.V{1n}}}, C.P{C.V{0n}, C.V{2n}}, {==},
        total_set(t, j, g, lt, x))

# The marks tell which conveyors unload.
def Fit(n: Nat, ds: +List<B.Dock>, gs: +List<Mark>) -> Data:
  match n ds gs:
    case 0n Nil{} Nil{}:
      Unit
    case 1n+m Con{d, r} Con{g, t}:
      M.Both({B.unloads(d) == risen(g) : Bool}, Fit(m, r, t))
    case _ _ _:
      Empty

def fit_marks(n: Nat, ds: +List<B.Dock>, gs: +List<Mark>, f: Fit(n, ds, gs)) -> {List.length(&2, Mark, gs) == n : Nat}:
  match n ds gs:
    case 0n Nil{} Nil{}:
      {==}
    case 0n Nil{} Con{+g, +t}:
      Empty.absurd({List.length(&2, Mark, g <> t) == 0n : Nat}, f)
    case 0n Con{d, r} +gs:
      Empty.absurd({List.length(&2, Mark, gs) == 0n : Nat}, f)
    case 1n++m Nil{} +gs:
      Empty.absurd({List.length(&2, Mark, gs) == 1n+m : Nat}, f)
    case 1n++m Con{d, r} Nil{}:
      Empty.absurd({0n == 1n+m : Nat}, f)
    case 1n++m Con{d, +r} Con{g, +t}:
      (a, b) = f
      A.succ_cong(List.length(&2, Mark, t), m, fit_marks(m, r, t, b))

def fit_docks(n: Nat, ds: +List<B.Dock>, gs: +List<Mark>, f: Fit(n, ds, gs)) -> {List.length(&2, B.Dock, ds) == n : Nat}:
  match n ds gs:
    case 0n Nil{} gs:
      {==}
    case 0n Con{+d, +r} gs:
      Empty.absurd({List.length(&2, B.Dock, d <> r) == 0n : Nat}, f)
    case 1n++m Nil{} gs:
      Empty.absurd({0n == 1n+m : Nat}, f)
    case 1n++m Con{+d, +r} Nil{}:
      Empty.absurd({List.length(&2, B.Dock, d <> r) == 1n+m : Nat}, f)
    case 1n++m Con{d, +r} Con{g, +t}:
      (a, b) = f
      A.succ_cong(List.length(&2, B.Dock, r), m, fit_docks(m, r, t, b))

def fit_get(n: Nat, ds: +List<B.Dock>, gs: +List<Mark>, j: Nat, f: Fit(n, ds, gs)) -> {B.unloads(B.dock_at(ds, Some{j})) == risen(mark(gs, Some{j})) : Bool}:
  match n ds gs j:
    case 0n Nil{} Nil{} _:
      {==}
    case 0n Nil{} Con{g, t} +j:
      Empty.absurd({False{} == risen(mark(g <> t, Some{j})) : Bool}, f)
    case 0n Con{d, r} +gs +j:
      Empty.absurd({B.unloads(B.dock_at(d <> r, Some{j})) == risen(mark(gs, Some{j})) : Bool}, f)
    case 1n+m Nil{} +gs +j:
      Empty.absurd({False{} == risen(mark(gs, Some{j})) : Bool}, f)
    case 1n+m Con{d, r} Nil{} +j:
      Empty.absurd({B.unloads(B.dock_at(d <> r, Some{j})) == False{} : Bool}, f)
    case 1n+m Con{d, r} Con{g, t} 0n:
      (a, b) = f
      a
    case 1n+m Con{d, r} Con{g, t} 1n+i:
      (a, b) = f
      fit_get(m, r, t, i, b)

def fit_at(+n: Nat, +ds: +List<B.Dock>, +gs: +List<Mark>, m: Maybe<&2, Nat>, f: Fit(n, ds, gs)) -> {lifts(ds, m) == risen(mark(gs, m)) : Bool}:
  match m:
    case None{}:
      {==}
    case Some{j}:
      fit_get(n, ds, gs, j, f)

def fit_set(n: Nat, ds: +List<B.Dock>, gs: +List<Mark>, i: Nat, +d: B.Dock, +g: Mark, f: Fit(n, ds, gs), e: {B.unloads(d) == risen(g) : Bool}) ->
    Fit(n, List.set(&2, B.Dock, ds, i, d), List.set(&2, Mark, gs, i, g)):
  match n ds gs i:
    case 0n Nil{} Nil{} _:
      Unit{}
    case 0n Nil{} Con{h, t} i:
      Empty.absurd(Fit(0n, Nil{}, List.set(&2, Mark, h <> t, i, g)), f)
    case 0n Con{c, r} gs +i:
      Empty.absurd(Fit(0n, List.set(&2, B.Dock, c <> r, i, d), List.set(&2, Mark, gs, i, g)), f)
    case 1n+m Nil{} gs +i:
      Empty.absurd(Fit(1n+m, Nil{}, List.set(&2, Mark, gs, i, g)), f)
    case 1n+m Con{c, r} Nil{} +i:
      Empty.absurd(Fit(1n+m, List.set(&2, B.Dock, c <> r, i, d), Nil{}), f)
    case 1n+m Con{c, r} Con{h, t} 0n:
      (a, b) = f
      (e, b)
    case 1n+m Con{c, r} Con{h, t} 1n+j:
      (a, b) = f
      (a, fit_set(m, r, t, j, d, g, b, e))

# ---- What holds of every conveyor during a placement ----

def suppose(a: Bool, b: Bool, f: @+x:M.Yes(a) -> M.Yes(b)) -> M.Yes(imp(a, b)):
  match a:
    case True{}:
      f({==})
    case False{}:
      {==}

def at_right(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat) -> Maybe<&2, Nat>:
  at(ps, os, k, p, B.right(rot(ps, p)))

def at_left(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat) -> Maybe<&2, Nat>:
  at(ps, os, k, p, B.left(rot(ps, p)))

def at_back(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat) -> Maybe<&2, Nat>:
  at(ps, os, k, p, B.back(rot(ps, p)))

def up_any(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat) -> Bool:
  up(eyes(ps, os, k, p), True{}, True{}, True{})

def up_had(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat, +gs: +List<Mark>) -> Bool:
  up(eyes(ps, os, k, p), had(mark(gs, at_right(ps, os, k, p))), had(mark(gs, at_left(ps, os, k, p))), had(mark(gs, at_back(ps, os, k, p))))

def up_live(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat, +gs: +List<Mark>) -> Bool:
  up(eyes(ps, os, k, p), live(mark(gs, at_right(ps, os, k, p))), live(mark(gs, at_left(ps, os, k, p))), live(mark(gs, at_back(ps, os, k, p))))

# p is still to be told.
def waits(st: +List<B.Frame>, +p: Nat) -> Bool:
  match st:
    case Nil{}:
      False{}
    case Con{B.Frame{at, todo}, more}:
      some(To{p}, todo) || waits(more, p)

# g: the mark of p. dk: its dock.
# 1. If it unloads, those it needs have unloaded, unless it can never unload again.
# 2. If it is spent, it can't unload again, whatever those do that are not spent.
# 3. Once settled it stays as it is while it does not unload.
# 4. Only a placed conveyor unloads.
# 5. If it unloads and should not, it is still to be told.
def Okay(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +st: +List<B.Frame>, +ds: +List<B.Dock>, +gs: +List<Mark>, +p: Nat, +g: Mark, +dk: B.Dock) -> Data:
  M.Both(M.Yes(imp(risen(g), imp(up_any(ps, os, k, p), up_had(ps, os, k, p, gs)))),
    M.Both(M.Yes(imp(Bool.not(live(g)), Bool.not(up_live(ps, os, k, p, gs)))),
      M.Both(M.Yes(imp(settled(g), imp(Bool.not(B.unloads(dk)), B.same_docks(still(ps, os, k, p), dk)))),
        M.Both(M.Yes(imp(B.unloads(dk), Nat.is_lt(p, k) && tray(ps, p))),
          M.Yes(imp(B.unloads(dk), would(ps, os, k, p, ds) || waits(st, p)))))))

def Each(j: Nat, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +st: +List<B.Frame>, +ds: +List<B.Dock>, +gs: +List<Mark>) -> Data:
  match j:
    case 0n:
      Unit
    case 1n++i:
      M.Both(Okay(ps, os, k, st, ds, gs, i, mark(gs, Some{i}), B.dock_at(ds, Some{i})), Each(i, ps, os, k, st, ds, gs))

def lt_split(+i: Nat, +j: Nat, lt: I.covers(1n+i, 1n+j), ne: M.No(Nat.is_eq(i, j))) -> I.covers(1n+i, j):
  C.before_or(i, j, lt, ne)

def each_pick(same: Bool, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +st: +List<B.Frame>, +ds: +List<B.Dock>, +gs: +List<Mark>, +i: Nat, +p: Nat, +e: {Nat.is_eq(p, i) == same : Bool},
  x: Okay(ps, os, k, st, ds, gs, i, mark(gs, Some{i}), B.dock_at(ds, Some{i})), y: M.No(Nat.is_eq(p, i)) -> Okay(ps, os, k, st, ds, gs, p, mark(gs, Some{p}), B.dock_at(ds, Some{p}))) ->
    Okay(ps, os, k, st, ds, gs, p, mark(gs, Some{p}), B.dock_at(ds, Some{p})):
  match same:
    case True{}:
      %Equal.sym(Nat, p, i, A.eq_of_is_eq(p, i, e)) : Okay(ps, os, k, st, ds, gs, _, mark(gs, Some{_}), B.dock_at(ds, Some{_}))
      x
    case False{}:
      y(e)

def each_at(j: Nat, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +st: +List<B.Frame>, +ds: +List<B.Dock>, +gs: +List<Mark>, +p: Nat, +lt: I.covers(1n+p, j), all: Each(j, ps, os, k, st, ds, gs)) ->
    Okay(ps, os, k, st, ds, gs, p, mark(gs, Some{p}), B.dock_at(ds, Some{p})):
  match j:
    case 0n:
      Empty.absurd(Okay(ps, os, k, st, ds, gs, p, mark(gs, Some{p}), B.dock_at(ds, Some{p})), lt)
    case 1n++i:
      (x, more) = all
      each_pick(Nat.is_eq(p, i), ps, os, k, st, ds, gs, i, p, {==}, x, ne => each_at(i, ps, os, k, st, ds, gs, p, lt_split(p, i, lt, ne), more))

# ---- The marks and the docks agree ----

def lifts_had(+n: Nat, +ds: +List<B.Dock>, +gs: +List<Mark>, +m: Maybe<&2, Nat>, f: Fit(n, ds, gs)) -> M.Yes(imp(lifts(ds, m), had(mark(gs, m)))):
  %Equal.sym(Bool, lifts(ds, m), risen(mark(gs, m)), fit_at(n, ds, gs, m, f)) : M.Yes(imp(_, had(mark(gs, m))))
  risen_had(mark(gs, m))

def lifts_live(+n: Nat, +ds: +List<B.Dock>, +gs: +List<Mark>, +m: Maybe<&2, Nat>, f: Fit(n, ds, gs)) -> M.Yes(imp(lifts(ds, m), live(mark(gs, m)))):
  %Equal.sym(Bool, lifts(ds, m), risen(mark(gs, m)), fit_at(n, ds, gs, m, f)) : M.Yes(imp(_, live(mark(gs, m))))
  risen_live(mark(gs, m))

def both_lifts(+n: Nat, +ds: +List<B.Dock>, +gs: +List<Mark>, +m: Maybe<&2, Nat>, f: Fit(n, ds, gs)) -> M.Yes(imp(had(mark(gs, m)) && live(mark(gs, m)), lifts(ds, m))):
  %Equal.sym(Bool, lifts(ds, m), risen(mark(gs, m)), fit_at(n, ds, gs, m, f)) : M.Yes(imp(had(mark(gs, m)) && live(mark(gs, m)), _))
  %Equal.sym(Bool, had(mark(gs, m)) && live(mark(gs, m)), risen(mark(gs, m)), both_risen(mark(gs, m))) : M.Yes(imp(_, risen(mark(gs, m))))
  imp_self(risen(mark(gs, m)))

def would_had(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat, +n: Nat, +ds: +List<B.Dock>, +gs: +List<Mark>, +f: Fit(n, ds, gs)) -> M.Yes(imp(would(ps, os, k, p, ds), up_had(ps, os, k, p, gs))):
  up_mono(eyes(ps, os, k, p), lifts(ds, at_right(ps, os, k, p)), lifts(ds, at_left(ps, os, k, p)), lifts(ds, at_back(ps, os, k, p)), had(mark(gs, at_right(ps, os, k, p))), had(mark(gs, at_left(ps, os, k, p))), had(mark(gs, at_back(ps, os, k, p))), lifts_had(n, ds, gs, at_right(ps, os, k, p), f), lifts_had(n, ds, gs, at_left(ps, os, k, p), f), lifts_had(n, ds, gs, at_back(ps, os, k, p), f))

def would_live(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat, +n: Nat, +ds: +List<B.Dock>, +gs: +List<Mark>, +f: Fit(n, ds, gs)) -> M.Yes(imp(would(ps, os, k, p, ds), up_live(ps, os, k, p, gs))):
  up_mono(eyes(ps, os, k, p), lifts(ds, at_right(ps, os, k, p)), lifts(ds, at_left(ps, os, k, p)), lifts(ds, at_back(ps, os, k, p)), live(mark(gs, at_right(ps, os, k, p))), live(mark(gs, at_left(ps, os, k, p))), live(mark(gs, at_back(ps, os, k, p))), lifts_live(n, ds, gs, at_right(ps, os, k, p), f), lifts_live(n, ds, gs, at_left(ps, os, k, p), f), lifts_live(n, ds, gs, at_back(ps, os, k, p), f))

def imp_true(b: Bool) -> M.Yes(imp(b, True{})):
  match b:
    case True{}:
      {==}
    case False{}:
      {==}

def live_any(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat, +gs: +List<Mark>) -> M.Yes(imp(up_live(ps, os, k, p, gs), up_any(ps, os, k, p))):
  up_mono(eyes(ps, os, k, p), live(mark(gs, at_right(ps, os, k, p))), live(mark(gs, at_left(ps, os, k, p))), live(mark(gs, at_back(ps, os, k, p))), True{}, True{}, True{}, imp_true(live(mark(gs, at_right(ps, os, k, p)))), imp_true(live(mark(gs, at_left(ps, os, k, p)))), imp_true(live(mark(gs, at_back(ps, os, k, p)))))

# If those that unloaded would do, and those that still may would do, then those that unload now do.
def had_live(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat, +n: Nat, +ds: +List<B.Dock>, +gs: +List<Mark>, +f: Fit(n, ds, gs)) -> M.Yes(imp(up_had(ps, os, k, p, gs), imp(up_live(ps, os, k, p, gs), would(ps, os, k, p, ds)))):
  +both = {up(eyes(ps, os, k, p), had(mark(gs, at_right(ps, os, k, p))) && live(mark(gs, at_right(ps, os, k, p))), had(mark(gs, at_left(ps, os, k, p))) && live(mark(gs, at_left(ps, os, k, p))),
    had(mark(gs, at_back(ps, os, k, p))) && live(mark(gs, at_back(ps, os, k, p)))) : Bool}
  tauts([would(ps, os, k, p, ds), both, up_live(ps, os, k, p, gs), up_had(ps, os, k, p, gs)], [Im{V{0n}, Im{V{1n}, V{2n}}}, Im{V{2n}, V{3n}}], Im{V{0n}, Im{V{1n}, V{3n}}}, {==}, (up_meet(eyes(ps, os, k, p), had(mark(gs, at_right(ps, os, k, p))), had(mark(gs, at_left(ps, os, k, p))), had(mark(gs, at_back(ps, os, k, p))), live(mark(gs, at_right(ps, os, k, p))), live(mark(gs, at_left(ps, os, k, p))), live(mark(gs, at_back(ps, os, k, p)))), (up_mono(eyes(ps, os, k, p), had(mark(gs, at_right(ps, os, k, p))) && live(mark(gs, at_right(ps, os, k, p))), had(mark(gs, at_left(ps, os, k, p))) && live(mark(gs, at_left(ps, os, k, p))),
      had(mark(gs, at_back(ps, os, k, p))) && live(mark(gs, at_back(ps, os, k, p))), lifts(ds, at_right(ps, os, k, p)), lifts(ds, at_left(ps, os, k, p)), lifts(ds, at_back(ps, os, k, p)), both_lifts(n, ds, gs, at_right(ps, os, k, p), f), both_lifts(n, ds, gs, at_left(ps, os, k, p), f), both_lifts(n, ds, gs, at_back(ps, os, k, p), f)), Unit{})))

# ---- One conveyor changes ----

def had_grows(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat, +gs: +List<Mark>, +to: Nat, +w: Bool) -> M.Yes(imp(up_had(ps, os, k, p, gs), up_had(ps, os, k, p, moved(gs, to, w)))):
  up_mono(eyes(ps, os, k, p), had(mark(gs, at_right(ps, os, k, p))), had(mark(gs, at_left(ps, os, k, p))), had(mark(gs, at_back(ps, os, k, p))), had(mark(moved(gs, to, w), at_right(ps, os, k, p))), had(mark(moved(gs, to, w), at_left(ps, os, k, p))), had(mark(moved(gs, to, w), at_back(ps, os, k, p))), had_on(gs, to, w, at_right(ps, os, k, p)), had_on(gs, to, w, at_left(ps, os, k, p)), had_on(gs, to, w, at_back(ps, os, k, p)))

def live_shrinks(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat, +gs: +List<Mark>, +to: Nat, +w: Bool, +a: M.Yes(imp(w, live(mark(gs, Some{to}))))) ->
    M.Yes(imp(up_live(ps, os, k, p, moved(gs, to, w)), up_live(ps, os, k, p, gs))):
  up_mono(eyes(ps, os, k, p), live(mark(moved(gs, to, w), at_right(ps, os, k, p))), live(mark(moved(gs, to, w), at_left(ps, os, k, p))), live(mark(moved(gs, to, w), at_back(ps, os, k, p))), live(mark(gs, at_right(ps, os, k, p))), live(mark(gs, at_left(ps, os, k, p))), live(mark(gs, at_back(ps, os, k, p))), live_on(gs, to, w, at_right(ps, os, k, p), a), live_on(gs, to, w, at_left(ps, os, k, p), a), live_on(gs, to, w, at_back(ps, os, k, p), a))

def dset(+ds: +List<B.Dock>, +to: Nat, +d: B.Dock) -> +List<B.Dock>:
  List.set(&2, B.Dock, ds, to, d)

# A conveyor that p sees is told of by nobody but itself.
def see_at(same: Bool, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat, +to: Nat, +d: B.Dock, +ds: +List<B.Dock>, +dir: Game.Rot, +j: Nat, +e: {Nat.is_eq(to, j) == same : Bool},
  +yp: M.Yes(tray(ps, p)), +yt: M.Yes(tray(ps, to)), z: M.No(some(To{p}, ring(ps, os, to))), h: M.Yes(some(Hit{j, dir}, ring(ps, os, p)))) ->
    M.Yes(imp(lifts(ds, Some{j}), lifts(dset(ds, to, d), Some{j}))):
  match same:
    case True{}:
      Empty.absurd(M.Yes(imp(lifts(ds, Some{j}), lifts(dset(ds, to, d), Some{j}))),
        C.both_ways(some(To{p}, ring(ps, os, to)),
          hit_to(ring(ps, os, to), B.back(dir), p, back_hit(ps, os, p, to, dir, yp, yt,
            (%Equal.sym(Nat, to, j, A.eq_of_is_eq(to, j, e)) : M.Yes(some(Hit{_, dir}, ring(ps, os, p))); h))), z))
    case False{}:
      %Equal.sym(B.Dock, B.dock_at(dset(ds, to, d), Some{j}), B.dock_at(ds, Some{j}), dock_other(ds, to, d, j, e)) : M.Yes(imp(lifts(ds, Some{j}), B.unloads(_)))
      imp_self(lifts(ds, Some{j}))

def see_m(m: Maybe<&2, Nat>, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat, +to: Nat, +d: B.Dock, +ds: +List<B.Dock>, +dir: Game.Rot,
  +yp: M.Yes(tray(ps, p)), +yt: M.Yes(tray(ps, to)), z: M.No(some(To{p}, ring(ps, os, to))), x: At(ring(ps, os, p), k, dir, m)) ->
    M.Yes(imp(lifts(ds, m), lifts(dset(ds, to, d), m))):
  match m:
    case None{}:
      {==}
    case Some{+j}:
      (h, l) = x
      see_at(Nat.is_eq(to, j), ps, os, k, p, to, d, ds, dir, j, {==}, yp, yt, z, h)

def see(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat, +to: Nat, +d: B.Dock, +ds: +List<B.Dock>, +dir: Game.Rot, +yp: M.Yes(tray(ps, p)), +yt: M.Yes(tray(ps, to)),
  +z: M.No(some(To{p}, ring(ps, os, to)))) -> M.Yes(imp(lifts(ds, at(ps, os, k, p, dir)), lifts(dset(ds, to, d), at(ps, os, k, p, dir)))):
  see_m(at(ps, os, k, p, dir), ps, os, k, p, to, d, ds, dir, yp, yt, z, at_ok(ring(ps, os, p), k, dir))

def seen_at(t: Bool, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat, +to: Nat, +d: B.Dock, +ds: +List<B.Dock>, +yp: M.Yes(tray(ps, p)), +yt: M.Yes(tray(ps, to)),
  +e: {some(To{p}, ring(ps, os, to)) == t : Bool}) -> M.Yes(imp(would(ps, os, k, p, ds), would(ps, os, k, p, dset(ds, to, d)) || t)):
  match t:
    case True{}:
      tauts([would(ps, os, k, p, dset(ds, to, d)), would(ps, os, k, p, ds)], [Tt{}], Im{V{0n}, Or{V{1n}, Tt{}}}, {==}, ({==}, Unit{}))
    case False{}:
      tauts([would(ps, os, k, p, dset(ds, to, d)), would(ps, os, k, p, ds)], [Im{V{0n}, V{1n}}], Im{V{0n}, Or{V{1n}, Nt{Tt{}}}}, {==}, (up_mono(eyes(ps, os, k, p), lifts(ds, at_right(ps, os, k, p)), lifts(ds, at_left(ps, os, k, p)), lifts(ds, at_back(ps, os, k, p)), lifts(dset(ds, to, d), at_right(ps, os, k, p)), lifts(dset(ds, to, d), at_left(ps, os, k, p)), lifts(dset(ds, to, d), at_back(ps, os, k, p)), see(ps, os, k, p, to, d, ds, B.right(rot(ps, p)), yp, yt, e), see(ps, os, k, p, to, d, ds, B.left(rot(ps, p)), yp, yt, e),
          see(ps, os, k, p, to, d, ds, B.back(rot(ps, p)), yp, yt, e)), Unit{}))

def seen(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat, +to: Nat, +d: B.Dock, +ds: +List<B.Dock>, +yp: M.Yes(tray(ps, p)), +yt: M.Yes(tray(ps, to))) ->
    M.Yes(imp(would(ps, os, k, p, ds), would(ps, os, k, p, dset(ds, to, d)) || some(To{p}, ring(ps, os, to)))):
  seen_at(some(To{p}, ring(ps, os, to)), ps, os, k, p, to, d, ds, yp, yt, {==})

def told_on(+ps: +List<B.Tile>, +os: +List<B.Row>, +to: Nat, +at: Nat, +rest: +List<B.Way>, +more: +List<B.Frame>) -> +List<B.Frame>:
  B.Frame{to, ring(ps, os, to)} <> (B.Frame{at, rest} <> more)

def other_told(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +at: Nat, +to: Nat, +dir: Game.Rot, +rest: +List<B.Way>, +more: +List<B.Frame>, +p: Nat, +d: B.Dock, +ds: +List<B.Dock>, +ne: M.No(Nat.is_eq(to, p)), +yt: M.Yes(tray(ps, to)), yp: M.Yes(tray(ps, p)),
  o: M.Yes(would(ps, os, k, p, ds) || waits(B.Frame{at, B.Way{to, dir} <> rest} <> more, p))) -> M.Yes(would(ps, os, k, p, dset(ds, to, d)) || waits(told_on(ps, os, to, at, rest, more), p)):
  tauts([waits(more, p), some(To{p}, rest), Nat.is_eq(to, p), some(To{p}, ring(ps, os, to)), would(ps, os, k, p, dset(ds, to, d)), would(ps, os, k, p, ds)], [Or{V{0n}, Or{Or{V{3n}, V{4n}}, V{5n}}}, Im{V{0n}, Or{V{1n}, V{2n}}}, Nt{V{3n}}], Or{V{1n}, Or{V{2n}, Or{V{4n}, V{5n}}}}, {==}, (o, (seen(ps, os, k, p, to, d, ds, yp, yt), (yes_not(Nat.is_eq(to, p), ne), Unit{}))))

# The others.
def keep_other(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +at: Nat, +to: Nat, +dir: Game.Rot, +rest: +List<B.Way>, +more: +List<B.Frame>, +n: Nat, +ds: +List<B.Dock>, +gs: +List<Mark>, +p: Nat, +d: B.Dock, +w: Bool, +ne: M.No(Nat.is_eq(to, p)), +yt: M.Yes(tray(ps, to)),
  +a: M.Yes(imp(w, live(mark(gs, Some{to})))), o: Okay(ps, os, k, B.Frame{at, B.Way{to, dir} <> rest} <> more, ds, gs, p, mark(gs, Some{p}), B.dock_at(ds, Some{p}))) ->
    Okay(ps, os, k, told_on(ps, os, to, at, rest, more), dset(ds, to, d), moved(gs, to, w), p, mark(moved(gs, to, w), Some{p}), B.dock_at(dset(ds, to, d), Some{p})):
  (+o1, o5) = o
  (+o2, o6) = o5
  (+o3, o7) = o6
  (+o4, o8) = o7
  +g = {mark(gs, Some{p}) : Mark}
  +dk = {B.dock_at(ds, Some{p}) : B.Dock}
  %Equal.sym(Mark, mark(moved(gs, to, w), Some{p}), g, mark_other(gs, to, next(mark(gs, Some{to}), w), p, ne)) :
    Okay(ps, os, k, told_on(ps, os, to, at, rest, more), dset(ds, to, d), moved(gs, to, w), p, _, B.dock_at(dset(ds, to, d), Some{p}))
  %Equal.sym(B.Dock, B.dock_at(dset(ds, to, d), Some{p}), dk, dock_other(ds, to, d, p, ne)) :
    Okay(ps, os, k, told_on(ps, os, to, at, rest, more), dset(ds, to, d), moved(gs, to, w), p, g, _)
  (tauts([up_had(ps, os, k, p, moved(gs, to, w)), up_had(ps, os, k, p, gs), up_any(ps, os, k, p), risen(g)], [Im{V{0n}, Im{V{1n}, V{2n}}}, Im{V{2n}, V{3n}}], Im{V{0n}, Im{V{1n}, V{3n}}}, {==}, (o1, (had_grows(ps, os, k, p, gs, to, w), Unit{}))),
  (tauts([up_live(ps, os, k, p, moved(gs, to, w)), up_live(ps, os, k, p, gs), live(g)], [Im{Nt{V{0n}}, Nt{V{1n}}}, Im{V{2n}, V{1n}}], Im{Nt{V{0n}}, Nt{V{2n}}}, {==}, (o2, (live_shrinks(ps, os, k, p, gs, to, w, a), Unit{}))),
  (o3, (o4, suppose(B.unloads(dk), would(ps, os, k, p, dset(ds, to, d)) || waits(told_on(ps, os, to, at, rest, more), p), u =>
    other_told(ps, os, k, at, to, dir, rest, more, p, d, ds, ne, yt, M.right(Nat.is_lt(p, k), tray(ps, p), mp(B.unloads(dk), Nat.is_lt(p, k) && tray(ps, p), o4, u)),
      mp(B.unloads(dk), would(ps, os, k, p, ds) || waits(B.Frame{at, B.Way{to, dir} <> rest} <> more, p), o8, u)))))))

def same_self(a: B.Dock) -> M.Yes(B.same_docks(a, a)):
  match a:
    case B.Hauls{}:
      {==}
    case B.Loads{}:
      {==}
    case B.Unloads{}:
      {==}

def both_up(a: B.Dock, b: B.Dock) -> M.Yes(imp(B.unloads(a), imp(B.unloads(b), B.same_docks(a, b)))):
  match a b:
    case B.Hauls{} B.Hauls{}:
      {==}
    case B.Hauls{} B.Loads{}:
      {==}
    case B.Hauls{} B.Unloads{}:
      {==}
    case B.Loads{} B.Hauls{}:
      {==}
    case B.Loads{} B.Loads{}:
      {==}
    case B.Loads{} B.Unloads{}:
      {==}
    case B.Unloads{} B.Hauls{}:
      {==}
    case B.Unloads{} B.Loads{}:
      {==}
    case B.Unloads{} B.Unloads{}:
      {==}

def down_no(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat, +ds: +List<B.Dock>, x: M.No(B.unloads(news(ps, os, k, p, ds)))) -> {news(ps, os, k, p, ds) == still(ps, os, k, p) : B.Dock}:
  news_down(ps, os, k, p, ds, Equal.trans(Bool, would(ps, os, k, p, ds), B.unloads(news(ps, os, k, p, ds)), False{},
    Equal.sym(Bool, B.unloads(news(ps, os, k, p, ds)), would(ps, os, k, p, ds), news_up(ps, os, k, p, ds)), x))

def settles(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat, +ds: +List<B.Dock>) -> M.Yes(imp(Bool.not(B.unloads(news(ps, os, k, p, ds))), B.same_docks(still(ps, os, k, p), news(ps, os, k, p, ds)))):
  assume(Bool.not(B.unloads(news(ps, os, k, p, ds))), B.same_docks(still(ps, os, k, p), news(ps, os, k, p, ds)), n =>
    (%Equal.sym(B.Dock, news(ps, os, k, p, ds), still(ps, os, k, p), down_no(ps, os, k, p, ds, not_yes(B.unloads(news(ps, os, k, p, ds)), n))) : M.Yes(B.same_docks(still(ps, os, k, p), _));
      same_self(still(ps, os, k, p))))

# The one that changes.
def keep_self(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +at: Nat, +to: Nat, +dir: Game.Rot, +rest: +List<B.Way>, +more: +List<B.Frame>, +n: Nat, +ds: +List<B.Dock>, +gs: +List<Mark>, +f: Fit(n, ds, gs), +lt: I.covers(1n+to, n), +yt: M.Yes(tray(ps, to)), +pl: M.Yes(Nat.is_lt(to, k)),
  +a: M.Yes(imp(would(ps, os, k, to, ds), live(mark(gs, Some{to})))), o: Okay(ps, os, k, B.Frame{at, B.Way{to, dir} <> rest} <> more, ds, gs, to, mark(gs, Some{to}), B.dock_at(ds, Some{to}))) ->
    Okay(ps, os, k, told_on(ps, os, to, at, rest, more), dset(ds, to, news(ps, os, k, to, ds)), moved(gs, to, would(ps, os, k, to, ds)), to,
      mark(moved(gs, to, would(ps, os, k, to, ds)), Some{to}), B.dock_at(dset(ds, to, news(ps, os, k, to, ds)), Some{to})):
  (+o1, o5) = o
  (+o2, o6) = o5
  +g = {mark(gs, Some{to}) : Mark}
  +w = {would(ps, os, k, to, ds) : Bool}
  +d = {news(ps, os, k, to, ds) : B.Dock}
  %Equal.sym(Mark, mark(moved(gs, to, w), Some{to}), next(g, w), mark_same(gs, to, next(g, w),
      (%Equal.sym(Nat, List.length(&2, Mark, gs), n, fit_marks(n, ds, gs, f)) : I.covers(1n+to, _); lt))) :
    Okay(ps, os, k, told_on(ps, os, to, at, rest, more), dset(ds, to, d), moved(gs, to, w), to, _, B.dock_at(dset(ds, to, d), Some{to}))
  %Equal.sym(B.Dock, B.dock_at(dset(ds, to, d), Some{to}), d, dock_same(ds, to, d,
      (%Equal.sym(Nat, List.length(&2, B.Dock, ds), n, fit_docks(n, ds, gs, f)) : I.covers(1n+to, _); lt))) :
    Okay(ps, os, k, told_on(ps, os, to, at, rest, more), dset(ds, to, d), moved(gs, to, w), to, next(g, w), _)
  +wh = {would_had(ps, os, k, to, n, ds, gs, f) : M.Yes(imp(w, up_had(ps, os, k, to, gs)))}
  ((%Equal.sym(Bool, risen(next(g, w)), w, next_risen(g, w)) : M.Yes(imp(_, imp(up_any(ps, os, k, to), up_had(ps, os, k, to, moved(gs, to, w)))));
     tauts([up_had(ps, os, k, to, moved(gs, to, w)), up_had(ps, os, k, to, gs), up_any(ps, os, k, to), w], [Im{V{0n}, V{2n}}, Im{V{2n}, V{3n}}], Im{V{0n}, Im{V{1n}, V{3n}}}, {==}, (wh, (had_grows(ps, os, k, to, gs, to, w), Unit{})))),
  (tauts([up_had(ps, os, k, to, gs), up_any(ps, os, k, to), up_live(ps, os, k, to, gs), up_live(ps, os, k, to, moved(gs, to, w)), live(next(g, w)), risen(g), live(g), w], [Sm{V{3n}, Or{V{0n}, An{V{1n}, Nt{V{2n}}}}}, Im{V{4n}, V{5n}}, Im{Nt{V{1n}}, Nt{V{5n}}}, Im{V{2n}, Im{V{6n}, V{7n}}}, Im{V{5n}, V{6n}}, Im{V{7n}, Im{V{5n}, V{0n}}}], Im{Nt{V{3n}}, Nt{V{4n}}}, {==}, (next_stage(g, w), (live_shrinks(ps, os, k, to, gs, to, w, a), (o2, (o1, (live_any(ps, os, k, to, gs), (had_live(ps, os, k, to, n, ds, gs, f), Unit{}))))))),
  (tauts([imp(Bool.not(B.unloads(d)), B.same_docks(still(ps, os, k, to), d)), settled(next(g, w))], [V{1n}], Im{V{0n}, V{1n}}, {==}, (settles(ps, os, k, to, ds), Unit{})),
  (tauts([tray(ps, to), Nat.is_lt(to, k), B.unloads(d)], [V{1n}, V{2n}], Im{V{0n}, An{V{1n}, V{2n}}}, {==}, (pl, (yt, Unit{}))),
   (%Equal.sym(Bool, B.unloads(d), w, news_up(ps, os, k, to, ds)) : M.Yes(imp(_, would(ps, os, k, to, dset(ds, to, d)) || waits(told_on(ps, os, to, at, rest, more), to)));
     tauts([waits(more, to), some(To{to}, rest), some(To{to}, ring(ps, os, to)), would(ps, os, k, to, dset(ds, to, d)), w], [Im{V{0n}, Or{V{1n}, V{2n}}}], Im{V{0n}, Or{V{1n}, Or{V{2n}, Or{V{3n}, V{4n}}}}}, {==}, (seen(ps, os, k, to, to, d, ds, yt, yt), Unit{})))))))

# A change uses up one of the changes it can make.
def spends(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +st: +List<B.Frame>, +n: Nat, +ds: +List<B.Dock>, +gs: +List<Mark>, +to: Nat, +f: Fit(n, ds, gs), +ch: M.No(B.same_docks(news(ps, os, k, to, ds), B.dock_at(ds, Some{to}))),
  o: Okay(ps, os, k, st, ds, gs, to, mark(gs, Some{to}), B.dock_at(ds, Some{to}))) ->
    I.covers(1n+weight(next(mark(gs, Some{to}), would(ps, os, k, to, ds))), weight(mark(gs, Some{to}))):
  (o1, o5) = o
  (+o2, o6) = o5
  (+o3, o7) = o6
  +g = {mark(gs, Some{to}) : Mark}
  +w = {would(ps, os, k, to, ds) : Bool}
  +d = {news(ps, os, k, to, ds) : B.Dock}
  +dk = {B.dock_at(ds, Some{to}) : B.Dock}
  +bu = {(%news_up(ps, os, k, to, ds) : M.Yes(imp(_, imp(B.unloads(dk), B.same_docks(d, dk)))); both_up(d, dk)) : M.Yes(imp(w, imp(B.unloads(dk), B.same_docks(d, dk))))}
  +nd = {assume(Bool.not(w), imp(B.same_docks(still(ps, os, k, to), dk), B.same_docks(d, dk)), nw =>
    (%Equal.sym(B.Dock, d, still(ps, os, k, to), news_down(ps, os, k, to, ds, not_yes(w, nw))) : M.Yes(imp(B.same_docks(still(ps, os, k, to), dk), B.same_docks(_, dk)));
      imp_self(B.same_docks(still(ps, os, k, to), dk)))) : M.Yes(imp(Bool.not(w), imp(B.same_docks(still(ps, os, k, to), dk), B.same_docks(d, dk))))}
  next_less(g, w, tauts([B.same_docks(d, dk), B.same_docks(still(ps, os, k, to), dk), up_live(ps, os, k, to, gs), B.unloads(dk), settled(g), live(g), risen(g), w], [Nt{V{7n}}, Sm{V{4n}, V{1n}}, Im{V{0n}, Im{V{4n}, V{7n}}}, Im{V{0n}, V{5n}}, Im{Nt{V{2n}}, Nt{V{5n}}}, Im{V{3n}, Im{Nt{V{4n}}, V{6n}}}, Im{Nt{V{0n}}, Im{V{6n}, V{7n}}}], Or{An{V{0n}, An{Nt{V{1n}}, V{2n}}}, An{Nt{V{0n}}, Or{V{1n}, Nt{V{3n}}}}}, {==}, (yes_not(B.same_docks(d, dk), ch), (of_same(B.unloads(dk), risen(g), fit_at(n, ds, gs, Some{to}, f)), (bu, (would_live(ps, os, k, to, n, ds, gs, f), (o2, (o3, (nd, Unit{})))))))))

# ---- One step of the walk ----

def step_at(same: Bool, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +at: Nat, +to: Nat, +dir: Game.Rot, +rest: +List<B.Way>, +more: +List<B.Frame>, +n: Nat, +ds: +List<B.Dock>, +gs: +List<Mark>, +p: Nat, +e: {Nat.is_eq(to, p) == same : Bool}, +f: Fit(n, ds, gs), +lt: I.covers(1n+to, n), +yt: M.Yes(tray(ps, to)), +pl: M.Yes(Nat.is_lt(to, k)),
  +a: M.Yes(imp(would(ps, os, k, to, ds), live(mark(gs, Some{to})))), o: Okay(ps, os, k, B.Frame{at, B.Way{to, dir} <> rest} <> more, ds, gs, p, mark(gs, Some{p}), B.dock_at(ds, Some{p}))) ->
    Okay(ps, os, k, told_on(ps, os, to, at, rest, more), dset(ds, to, news(ps, os, k, to, ds)), moved(gs, to, would(ps, os, k, to, ds)), p,
      mark(moved(gs, to, would(ps, os, k, to, ds)), Some{p}), B.dock_at(dset(ds, to, news(ps, os, k, to, ds)), Some{p})):
  match same:
    case True{}:
      +q = {A.eq_of_is_eq(to, p, e) : {to == p : Nat}}
      %q : Okay(ps, os, k, told_on(ps, os, to, at, rest, more), dset(ds, to, news(ps, os, k, to, ds)), moved(gs, to, would(ps, os, k, to, ds)), _,
        mark(moved(gs, to, would(ps, os, k, to, ds)), Some{_}), B.dock_at(dset(ds, to, news(ps, os, k, to, ds)), Some{_}))
      keep_self(ps, os, k, at, to, dir, rest, more, n, ds, gs, f, lt, yt, pl, a, (%Equal.sym(Nat, to, p, q) : Okay(ps, os, k, B.Frame{at, B.Way{to, dir} <> rest} <> more, ds, gs, _, mark(gs, Some{_}), B.dock_at(ds, Some{_})); o))
    case False{}:
      keep_other(ps, os, k, at, to, dir, rest, more, n, ds, gs, p, news(ps, os, k, to, ds), would(ps, os, k, to, ds), e, yt, a, o)

def each_step(j: Nat, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +at: Nat, +to: Nat, +dir: Game.Rot, +rest: +List<B.Way>, +more: +List<B.Frame>, +n: Nat, +ds: +List<B.Dock>, +gs: +List<Mark>, +f: Fit(n, ds, gs), +lt: I.covers(1n+to, n), +yt: M.Yes(tray(ps, to)), +pl: M.Yes(Nat.is_lt(to, k)),
  +a: M.Yes(imp(would(ps, os, k, to, ds), live(mark(gs, Some{to})))), x: Each(j, ps, os, k, B.Frame{at, B.Way{to, dir} <> rest} <> more, ds, gs)) ->
    Each(j, ps, os, k, told_on(ps, os, to, at, rest, more), dset(ds, to, news(ps, os, k, to, ds)), moved(gs, to, would(ps, os, k, to, ds))):
  match j:
    case 0n:
      Unit{}
    case 1n++i:
      (o, r) = x
      (step_at(Nat.is_eq(to, i), ps, os, k, at, to, dir, rest, more, n, ds, gs, i, {==}, f, lt, yt, pl, a, o), each_step(i, ps, os, k, at, to, dir, rest, more, n, ds, gs, f, lt, yt, pl, a, r))

def drop_at(same: Bool, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +at: Nat, +to: Nat, +dir: Game.Rot, +rest: +List<B.Way>, +more: +List<B.Frame>, +ds: +List<B.Dock>, +p: Nat, +e: {Nat.is_eq(to, p) == same : Bool},
  +x: M.Yes(imp(lifts(ds, Some{to}), would(ps, os, k, to, ds))), +o: M.Yes(imp(lifts(ds, Some{p}), would(ps, os, k, p, ds) || waits(B.Frame{at, B.Way{to, dir} <> rest} <> more, p)))) ->
    M.Yes(imp(lifts(ds, Some{p}), would(ps, os, k, p, ds) || waits(B.Frame{at, rest} <> more, p))):
  match same:
    case True{}:
      +y = {(%A.eq_of_is_eq(to, p, e) : M.Yes(imp(lifts(ds, Some{_}), would(ps, os, k, _, ds))); x) : M.Yes(imp(lifts(ds, Some{p}), would(ps, os, k, p, ds)))}
      tauts([waits(B.Frame{at, rest} <> more, p), would(ps, os, k, p, ds), lifts(ds, Some{p})], [Im{V{0n}, V{1n}}], Im{V{0n}, Or{V{1n}, V{2n}}}, {==}, (y, Unit{}))
    case False{}:
      tauts([waits(more, p), some(To{p}, rest), Nat.is_eq(to, p), would(ps, os, k, p, ds), lifts(ds, Some{p})], [Im{V{0n}, Or{V{1n}, Or{Or{V{2n}, V{3n}}, V{4n}}}}, Nt{V{2n}}], Im{V{0n}, Or{V{1n}, Or{V{3n}, V{4n}}}}, {==}, (o, (yes_not(Nat.is_eq(to, p), e), Unit{})))

def each_drop(j: Nat, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +at: Nat, +to: Nat, +dir: Game.Rot, +rest: +List<B.Way>, +more: +List<B.Frame>, +ds: +List<B.Dock>, +gs: +List<Mark>, +x: M.Yes(imp(lifts(ds, Some{to}), would(ps, os, k, to, ds))),
  y: Each(j, ps, os, k, B.Frame{at, B.Way{to, dir} <> rest} <> more, ds, gs)) -> Each(j, ps, os, k, B.Frame{at, rest} <> more, ds, gs):
  match j:
    case 0n:
      Unit{}
    case 1n++i:
      (o, r) = y
      (o1, o5) = o
      (o2, o6) = o5
      (o3, o7) = o6
      (o4, o8) = o7
      ((o1, (o2, (o3, (o4, drop_at(Nat.is_eq(to, i), ps, os, k, at, to, dir, rest, more, ds, i, {==}, x, o8))))), each_drop(i, ps, os, k, at, to, dir, rest, more, ds, gs, x, r))

def each_pop(j: Nat, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +at: Nat, +more: +List<B.Frame>, +ds: +List<B.Dock>, +gs: +List<Mark>, y: Each(j, ps, os, k, B.Frame{at, Nil{}} <> more, ds, gs)) -> Each(j, ps, os, k, more, ds, gs):
  match j:
    case 0n:
      Unit{}
    case 1n++i:
      (o, r) = y
      (o, each_pop(i, ps, os, k, at, more, ds, gs, r))

# ---- The state of the walk ----

def Inv(+n: Nat, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +st: +List<B.Frame>, +net: B.Net, +gs: +List<Mark>) -> Data:
  M.Both(M.No(B.short_of(net)), M.Both(Fit(n, B.docks_of(net), gs), Each(n, ps, os, k, st, B.docks_of(net), gs)))

def busy_docks(net: B.Net, i: Nat, b: Bool) -> {B.docks_of(B.set_busy(net, i, b)) == B.docks_of(net) : +List<B.Dock>}:
  match net:
    case B.Net{docks, busy, short}:
      {==}

def set_docks(net: B.Net, i: Nat, d: B.Dock) -> {B.docks_of(B.set_dock(net, i, d)) == dset(B.docks_of(net), i, d) : +List<B.Dock>}:
  match net:
    case B.Net{docks, busy, short}:
      {==}

def busy_inv(+n: Nat, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +st: +List<B.Frame>, +net: B.Net, +gs: +List<Mark>, +i: Nat, +b: Bool, x: Inv(n, ps, os, k, st, net, gs)) -> Inv(n, ps, os, k, st, B.set_busy(net, i, b), gs):
  (s, r) = x
  (Equal.trans(Bool, B.short_of(B.set_busy(net, i, b)), B.short_of(net), False{}, C.busy_short(net, i, b), s),
    (%Equal.sym(+List<B.Dock>, B.docks_of(B.set_busy(net, i, b)), B.docks_of(net), busy_docks(net, i, b)) : M.Both(Fit(n, _, gs), Each(n, ps, os, k, st, _, gs)); r))

def dock_inv(+n: Nat, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +st: +List<B.Frame>, +net: B.Net, +gs: +List<Mark>, +i: Nat, +d: B.Dock, s: M.No(B.short_of(net)),
  x: M.Both(Fit(n, dset(B.docks_of(net), i, d), gs), Each(n, ps, os, k, st, dset(B.docks_of(net), i, d), gs))) -> Inv(n, ps, os, k, st, B.set_dock(net, i, d), gs):
  (Equal.trans(Bool, B.short_of(B.set_dock(net, i, d)), B.short_of(net), False{}, C.dock_short_same(net, i, d), s),
    (%Equal.sym(+List<B.Dock>, B.docks_of(B.set_dock(net, i, d)), dset(B.docks_of(net), i, d), set_docks(net, i, d)) : M.Both(Fit(n, _, gs), Each(n, ps, os, k, st, _, gs)); x))

def cost(st: +List<B.Frame>) -> Nat:
  match st:
    case Nil{}:
      0n
    case Con{B.Frame{at, todo}, more}:
      1n+Nat.add(C.ways(todo), cost(more))

# The steps that may still come.
def bill(+st: +List<B.Frame>, +gs: +List<Mark>) -> Nat:
  Nat.add(cost(st), Nat.mul(5n, total(gs)))

def Next(+n: Nat, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +r: B.Walk, +gs: +List<Mark>, +b: Nat) -> Data:
  M.Both(Inv(n, ps, os, k, B.stack_of(r), B.net_of(r), gs), I.covers(1n+bill(B.stack_of(r), gs), b))

def marks_in(changed: Bool, +gs: +List<Mark>, +to: Nat, +w: Bool) -> +List<Mark>:
  match changed:
    case False{}:
      gs
    case True{}:
      moved(gs, to, w)

def marks_call(ok: Bool, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +to: Nat, +net: B.Net, +gs: +List<Mark>) -> +List<Mark>:
  match ok:
    case False{}:
      gs
    case True{}:
      marks_in(Bool.not(B.same_docks(news(ps, os, k, to, B.docks_of(net)), B.dock_at(B.docks_of(net), Some{to}))), gs, to, would(ps, os, k, to, B.docks_of(net)))

def drop_cost(+at: Nat, +to: Nat, +dir: Game.Rot, +rest: +List<B.Way>, +more: +List<B.Frame>, +gs: +List<Mark>) -> I.covers(1n+bill(B.Frame{at, rest} <> more, gs), bill(B.Frame{at, B.Way{to, dir} <> rest} <> more, gs)):
  C.lin([C.ways(rest), cost(more), total(gs)], C.P{C.K{1n}, C.P{C.P{C.K{1n}, C.P{C.V{0n}, C.V{1n}}}, C.T{5n, C.V{2n}}}},
    C.P{C.P{C.K{1n}, C.P{C.P{C.K{1n}, C.V{0n}}, C.V{1n}}}, C.T{5n, C.V{2n}}}, {==})

def push_cost(+ps: +List<B.Tile>, +os: +List<B.Row>, +at: Nat, +to: Nat, +dir: Game.Rot, +rest: +List<B.Way>, +more: +List<B.Frame>, +gs: +List<Mark>, +hs: +List<Mark>, four: I.covers(C.ways(ring(ps, os, to)), 4n), less: I.covers(1n+total(hs), total(gs))) ->
    I.covers(1n+bill(told_on(ps, os, to, at, rest, more), hs), bill(B.Frame{at, B.Way{to, dir} <> rest} <> more, gs)):
  C.lin1([C.ways(ring(ps, os, to)), C.ways(rest), cost(more), total(hs), total(gs)],
    C.P{C.V{0n}, C.T{5n, C.P{C.K{1n}, C.V{3n}}}}, C.P{C.K{4n}, C.T{5n, C.V{4n}}},
    C.P{C.K{1n}, C.P{C.P{C.K{1n}, C.P{C.V{0n}, C.P{C.K{1n}, C.P{C.V{1n}, C.V{2n}}}}}, C.T{5n, C.V{3n}}}},
    C.P{C.P{C.K{1n}, C.P{C.P{C.K{1n}, C.V{1n}}, C.V{2n}}}, C.T{5n, C.V{4n}}}, {==},
    I.combine(C.ways(ring(ps, os, to)), 4n, Nat.mul(5n, 1n+total(hs)), Nat.mul(5n, total(gs)), four, C.scale(5n, 1n+total(hs), total(gs), less)))

def in_range(ps: +List<B.Tile>, i: Nat, y: M.Yes(tray(ps, i))) -> I.covers(1n+i, B.tlen(ps)):
  match ps i:
    case Nil{} +i:
      Empty.absurd(I.covers(1n+i, 0n), M.clash(y))
    case Con{t, r} 0n:
      Unit{}
    case Con{t, r} 1n+j:
      in_range(r, j, y)

def alike(a: B.Dock, b: B.Dock) -> M.Yes(imp(B.same_docks(a, b), imp(B.unloads(b), B.unloads(a)))):
  match a b:
    case B.Hauls{} B.Hauls{}:
      {==}
    case B.Hauls{} B.Loads{}:
      {==}
    case B.Hauls{} B.Unloads{}:
      {==}
    case B.Loads{} B.Hauls{}:
      {==}
    case B.Loads{} B.Loads{}:
      {==}
    case B.Loads{} B.Unloads{}:
      {==}
    case B.Unloads{} B.Hauls{}:
      {==}
    case B.Unloads{} B.Loads{}:
      {==}
    case B.Unloads{} B.Unloads{}:
      {==}

def enter_do(changed: Bool, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +at: Nat, +to: Nat, +dir: Game.Rot, +rest: +List<B.Way>, +more: +List<B.Frame>, +net: B.Net, +gs: +List<Mark>, +ok: M.Yes(B.apart(ps)), +yt: M.Yes(tray(ps, to)), +pl: M.Yes(Nat.is_lt(to, k)), +lt: I.covers(1n+to, B.tlen(ps)),
  +e: {Bool.not(B.same_docks(news(ps, os, k, to, B.docks_of(net)), B.dock_at(B.docks_of(net), Some{to}))) == changed : Bool}, +s: M.No(B.short_of(net)),
  +f: Fit(B.tlen(ps), B.docks_of(net), gs), +each: Each(B.tlen(ps), ps, os, k, B.Frame{at, B.Way{to, dir} <> rest} <> more, B.docks_of(net), gs),
  +o: Okay(ps, os, k, B.Frame{at, B.Way{to, dir} <> rest} <> more, B.docks_of(net), gs, to, mark(gs, Some{to}), B.dock_at(B.docks_of(net), Some{to}))) ->
    Next(B.tlen(ps), ps, os, k, B.entered(changed, to, news(ps, os, k, to, B.docks_of(net)), ring(ps, os, to), B.Frame{at, rest} <> more, net),
      marks_in(changed, gs, to, would(ps, os, k, to, B.docks_of(net))), bill(B.Frame{at, B.Way{to, dir} <> rest} <> more, gs)):
  match changed:
    case False{}:
      +ds = {B.docks_of(net) : +List<B.Dock>}
      +d = {news(ps, os, k, to, ds) : B.Dock}
      +w = {would(ps, os, k, to, ds) : Bool}
      +dk = {B.dock_at(ds, Some{to}) : B.Dock}
      ((s, (f, each_drop(B.tlen(ps), ps, os, k, at, to, dir, rest, more, ds, gs,
          tauts([w, B.unloads(d), B.unloads(dk), B.same_docks(d, dk)], [Nt{Nt{V{0n}}}, Im{V{0n}, Im{V{1n}, V{2n}}}, Sm{V{2n}, V{3n}}], Im{V{1n}, V{3n}}, {==}, (yes_not(Bool.not(B.same_docks(d, dk)), e), (alike(d, dk), (of_same(B.unloads(d), w, news_up(ps, os, k, to, ds)), Unit{})))), each))),
        drop_cost(at, to, dir, rest, more, gs))
    case True{}:
      +n = {B.tlen(ps) : Nat}
      +ds = {B.docks_of(net) : +List<B.Dock>}
      +d = {news(ps, os, k, to, ds) : B.Dock}
      +w = {would(ps, os, k, to, ds) : Bool}
      +a = {tauts([live(mark(gs, Some{to})), up_live(ps, os, k, to, gs), w], [Im{V{0n}, V{1n}}, Im{Nt{V{2n}}, Nt{V{1n}}}], Im{V{0n}, V{2n}}, {==}, (would_live(ps, os, k, to, n, ds, gs, f), (M.fst(M.Yes(imp(Bool.not(live(mark(gs, Some{to}))), Bool.not(up_live(ps, os, k, to, gs)))), M.Both(M.Yes(imp(settled(mark(gs, Some{to})), imp(Bool.not(B.unloads(B.dock_at(ds, Some{to}))), B.same_docks(still(ps, os, k, to), B.dock_at(ds, Some{to}))))), M.Both(M.Yes(imp(B.unloads(B.dock_at(ds, Some{to})), Nat.is_lt(to, k) && tray(ps, to))), M.Yes(imp(B.unloads(B.dock_at(ds, Some{to})), would(ps, os, k, to, ds) || waits(B.Frame{at, B.Way{to, dir} <> rest} <> more, to))))), M.snd(M.Yes(imp(risen(mark(gs, Some{to})), imp(up_any(ps, os, k, to), up_had(ps, os, k, to, gs)))), M.Both(M.Yes(imp(Bool.not(live(mark(gs, Some{to}))), Bool.not(up_live(ps, os, k, to, gs)))), M.Both(M.Yes(imp(settled(mark(gs, Some{to})), imp(Bool.not(B.unloads(B.dock_at(ds, Some{to}))), B.same_docks(still(ps, os, k, to), B.dock_at(ds, Some{to}))))), M.Both(M.Yes(imp(B.unloads(B.dock_at(ds, Some{to})), Nat.is_lt(to, k) && tray(ps, to))), M.Yes(imp(B.unloads(B.dock_at(ds, Some{to})), would(ps, os, k, to, ds) || waits(B.Frame{at, B.Way{to, dir} <> rest} <> more, to)))))), o)), Unit{}))) :
        M.Yes(imp(w, live(mark(gs, Some{to}))))}
      (busy_inv(n, ps, os, k, told_on(ps, os, to, at, rest, more), B.set_dock(net, to, d), moved(gs, to, w), to, True{},
          dock_inv(n, ps, os, k, told_on(ps, os, to, at, rest, more), net, moved(gs, to, w), to, d, s,
            (fit_set(n, ds, gs, to, d, next(mark(gs, Some{to}), w), f,
                Equal.trans(Bool, B.unloads(d), w, risen(next(mark(gs, Some{to}), w)), news_up(ps, os, k, to, ds),
                  Equal.sym(Bool, risen(next(mark(gs, Some{to}), w)), w, next_risen(mark(gs, Some{to}), w)))),
              each_step(n, ps, os, k, at, to, dir, rest, more, n, ds, gs, f, lt, yt, pl, a, each)))),
        push_cost(ps, os, at, to, dir, rest, more, gs, moved(gs, to, w), ring_four(ps, os, to, yt, ok),
          total_set(gs, to, next(mark(gs, Some{to}), w), (%Equal.sym(Nat, List.length(&2, Mark, gs), n, fit_marks(n, ds, gs, f)) : I.covers(1n+to, _); lt),
            spends(ps, os, k, B.Frame{at, B.Way{to, dir} <> rest} <> more, n, ds, gs, to, f, not_yes(B.same_docks(d, B.dock_at(ds, Some{to})), e), o))))

# The conveyor `to` works out its choice again.
def enter_ok(changed: Bool, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +at: Nat, +to: Nat, +dir: Game.Rot, +rest: +List<B.Way>, +more: +List<B.Frame>, +net: B.Net, +gs: +List<Mark>, +ok: M.Yes(B.apart(ps)), +yt: M.Yes(tray(ps, to)), +pl: M.Yes(Nat.is_lt(to, k)),
  +e: {Bool.not(B.same_docks(news(ps, os, k, to, B.docks_of(net)), B.dock_at(B.docks_of(net), Some{to}))) == changed : Bool}, +x: Inv(B.tlen(ps), ps, os, k, B.Frame{at, B.Way{to, dir} <> rest} <> more, net, gs)) ->
    Next(B.tlen(ps), ps, os, k, B.entered(changed, to, news(ps, os, k, to, B.docks_of(net)), ring(ps, os, to), B.Frame{at, rest} <> more, net),
      marks_in(changed, gs, to, would(ps, os, k, to, B.docks_of(net))), bill(B.Frame{at, B.Way{to, dir} <> rest} <> more, gs)):
  (+s, r) = x
  (+f, each) = r
  +n = {B.tlen(ps) : Nat}
  +ds = {B.docks_of(net) : +List<B.Dock>}
  +d = {news(ps, os, k, to, ds) : B.Dock}
  +w = {would(ps, os, k, to, ds) : Bool}
  +dk = {B.dock_at(ds, Some{to}) : B.Dock}
  +lt = {in_range(ps, to, yt) : I.covers(1n+to, n)}
  enter_do(changed, ps, os, k, at, to, dir, rest, more, net, gs, ok, yt, pl, lt, e, s, f, each, each_at(n, ps, os, k, B.Frame{at, B.Way{to, dir} <> rest} <> more, ds, gs, to, lt, each))

def lifts_in(n: Nat, ds: +List<B.Dock>, gs: +List<Mark>, i: Nat, f: Fit(n, ds, gs), u: M.Yes(lifts(ds, Some{i}))) -> I.covers(1n+i, n):
  match n ds gs i:
    case 0n Nil{} gs +i:
      Empty.absurd(I.covers(1n+i, 0n), M.clash(u))
    case 0n Con{d, r} gs +i:
      Empty.absurd(I.covers(1n+i, 0n), f)
    case 1n++m Nil{} gs +i:
      Empty.absurd(I.covers(1n+i, 1n+m), M.clash(u))
    case 1n++m Con{d, r} Nil{} +i:
      Empty.absurd(I.covers(1n+i, 1n+m), f)
    case 1n+m Con{d, r} Con{g, t} 0n:
      Unit{}
    case 1n+m Con{d, r} Con{g, t} 1n+j:
      (a, b) = f
      lifts_in(m, r, t, j, b, u)

def told_yes(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +at: Nat, +to: Nat, +dir: Game.Rot, +rest: +List<B.Way>, +more: +List<B.Frame>, +net: B.Net, +gs: +List<Mark>, +u: M.Yes(lifts(B.docks_of(net), Some{to})),
  o: Okay(ps, os, k, B.Frame{at, B.Way{to, dir} <> rest} <> more, B.docks_of(net), gs, to, mark(gs, Some{to}), B.dock_at(B.docks_of(net), Some{to}))) -> M.Yes(B.told(to, ps, k, net)):
  (o1, o5) = o
  (o2, o6) = o5
  (o3, o7) = o6
  (o4, o8) = o7
  tauts([B.bool_at(B.busy_of(net), to), tray(ps, to), Nat.is_lt(to, k), lifts(B.docks_of(net), Some{to})], [V{0n}, Im{V{0n}, An{V{1n}, V{2n}}}], An{V{1n}, An{V{2n}, Nt{An{V{3n}, Nt{V{0n}}}}}}, {==}, (u, (o4, Unit{})))

def told_not(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +at: Nat, +to: Nat, +dir: Game.Rot, +rest: +List<B.Way>, +more: +List<B.Frame>, +net: B.Net, +gs: +List<Mark>, +e: M.No(B.told(to, ps, k, net)), +f: Fit(B.tlen(ps), B.docks_of(net), gs),
  +each: Each(B.tlen(ps), ps, os, k, B.Frame{at, B.Way{to, dir} <> rest} <> more, B.docks_of(net), gs)) -> M.Yes(imp(lifts(B.docks_of(net), Some{to}), would(ps, os, k, to, B.docks_of(net)))):
  suppose(lifts(B.docks_of(net), Some{to}), would(ps, os, k, to, B.docks_of(net)), +u =>
    Empty.absurd(M.Yes(would(ps, os, k, to, B.docks_of(net))), C.both_ways(B.told(to, ps, k, net),
      told_yes(ps, os, k, at, to, dir, rest, more, net, gs, u, each_at(B.tlen(ps), ps, os, k, B.Frame{at, B.Way{to, dir} <> rest} <> more, B.docks_of(net), gs, to, lifts_in(B.tlen(ps), B.docks_of(net), gs, to, f, u), each)), e)))

# A neighbour is told, or need not be.
def call_ok(told: Bool, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +at: Nat, +to: Nat, +dir: Game.Rot, +rest: +List<B.Way>, +more: +List<B.Frame>, +net: B.Net, +gs: +List<Mark>, +ok: M.Yes(B.apart(ps)), +e: {B.told(to, ps, k, net) == told : Bool}, +x: Inv(B.tlen(ps), ps, os, k, B.Frame{at, B.Way{to, dir} <> rest} <> more, net, gs)) ->
    Next(B.tlen(ps), ps, os, k, B.call_on(told, to, ps, B.rings(ps, 0n, ps, os), k, B.Frame{at, rest} <> more, net), marks_call(told, ps, os, k, to, net, gs), bill(B.Frame{at, B.Way{to, dir} <> rest} <> more, gs)):
  match told:
    case False{}:
      (s, r) = x
      (+f, each) = r
      ((s, (f, each_drop(B.tlen(ps), ps, os, k, at, to, dir, rest, more, B.docks_of(net), gs, told_not(ps, os, k, at, to, dir, rest, more, net, gs, e, f, each), each))), drop_cost(at, to, dir, rest, more, gs))
    case True{}:
      +u = {Bool.not(B.bool_at(B.busy_of(net), to) && Bool.not(B.unloads(B.dock_at(B.docks_of(net), Some{to})))) : Bool}
      enter_ok(Bool.not(B.same_docks(news(ps, os, k, to, B.docks_of(net)), B.dock_at(B.docks_of(net), Some{to}))), ps, os, k, at, to, dir, rest, more, net, gs, ok,
        M.left(tray(ps, to), u, M.right(Nat.is_lt(to, k), tray(ps, to) && u, e)), M.left(Nat.is_lt(to, k), tray(ps, to) && u, e), {==}, x)

# ---- The end of a placement ----

# Every conveyor that unloads is placed, and should.
def Calm(j: Nat, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +ds: +List<B.Dock>) -> Data:
  match j:
    case 0n:
      Unit
    case 1n++i:
      M.Both(M.Both(M.Yes(imp(lifts(ds, Some{i}), Nat.is_lt(i, k) && tray(ps, i))), M.Yes(imp(lifts(ds, Some{i}), would(ps, os, k, i, ds)))), Calm(i, ps, os, k, ds))

def calm_of(j: Nat, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +ds: +List<B.Dock>, +gs: +List<Mark>, x: Each(j, ps, os, k, Nil{}, ds, gs)) -> Calm(j, ps, os, k, ds):
  match j:
    case 0n:
      Unit{}
    case 1n++i:
      (o, r) = x
      (o1, o5) = o
      (o2, o6) = o5
      (o3, o7) = o6
      (o4, o8) = o7
      ((o4, (%or_none(would(ps, os, k, i, ds)) : M.Yes(imp(lifts(ds, Some{i}), _)); o8)), calm_of(i, ps, os, k, ds, gs, r))

def Rest(+n: Nat, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +net: B.Net) -> Data:
  M.Both(M.No(B.short_of(net)), M.Both({List.length(&2, B.Dock, B.docks_of(net)) == n : Nat}, Calm(n, ps, os, k, B.docks_of(net))))

def rest_of(+n: Nat, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +net: B.Net, +gs: +List<Mark>, x: Inv(n, ps, os, k, Nil{}, net, gs)) -> Rest(n, ps, os, k, net):
  (s, r) = x
  (+f, each) = r
  (s, (fit_docks(n, B.docks_of(net), gs, f), calm_of(n, ps, os, k, B.docks_of(net), gs, each)))

def pop_inv(+n: Nat, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +at: Nat, +more: +List<B.Frame>, +net: B.Net, +gs: +List<Mark>, x: Inv(n, ps, os, k, B.Frame{at, Nil{}} <> more, net, gs)) -> Inv(n, ps, os, k, more, net, gs):
  (s, r) = x
  (f, each) = r
  (s, (f, each_pop(n, ps, os, k, at, more, B.docks_of(net), gs, each)))

# The walk ends before its steps run out.
def walk_ok(fuel: Nat, st: +List<B.Frame>, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +net: B.Net, +gs: +List<Mark>, +ok: M.Yes(B.apart(ps)), x: Inv(B.tlen(ps), ps, os, k, st, net, gs), +le: I.covers(bill(st, gs), fuel)) ->
    Rest(B.tlen(ps), ps, os, k, B.walk(fuel, st, ps, B.rings(ps, 0n, ps, os), k, net)):
  match fuel:
    case 0n:
      match st:
        case Nil{}:
          rest_of(B.tlen(ps), ps, os, k, net, gs, x)
        case Con{B.Frame{at, todo}, more}:
          Empty.absurd(Rest(B.tlen(ps), ps, os, k, B.ran_short(net)), le)
    case 1n++p:
      match st:
        case Nil{}:
          rest_of(B.tlen(ps), ps, os, k, net, gs, x)
        case Con{B.Frame{+at, todo}, +more}:
          match todo:
            case Nil{}:
              walk_ok(p, more, ps, os, k, B.set_busy(net, at, False{}), gs, ok, busy_inv(B.tlen(ps), ps, os, k, more, net, gs, at, False{}, pop_inv(B.tlen(ps), ps, os, k, at, more, net, gs, x)), le)
            case Con{B.Way{+to, +dir}, +rest}:
              +r = {B.call_on(B.told(to, ps, k, net), to, ps, B.rings(ps, 0n, ps, os), k, B.Frame{at, rest} <> more, net) : B.Walk}
              +hs = {marks_call(B.told(to, ps, k, net), ps, os, k, to, net, gs) : +List<Mark>}
              +y = {call_ok(B.told(to, ps, k, net), ps, os, k, at, to, dir, rest, more, net, gs, ok, {==}, x) : Next(B.tlen(ps), ps, os, k, r, hs, bill(B.Frame{at, B.Way{to, dir} <> rest} <> more, gs))}
              walk_ok(p, B.stack_of(r), ps, os, k, B.net_of(r), hs, ok, M.fst(Inv(B.tlen(ps), ps, os, k, B.stack_of(r), B.net_of(r), hs), I.covers(1n+bill(B.stack_of(r), hs), bill(B.Frame{at, B.Way{to, dir} <> rest} <> more, gs)), y),
                Rep.le_trans(1n+bill(B.stack_of(r), hs), bill(B.Frame{at, B.Way{to, dir} <> rest} <> more, gs), 1n+p, M.snd(Inv(B.tlen(ps), ps, os, k, B.stack_of(r), B.net_of(r), hs), I.covers(1n+bill(B.stack_of(r), hs), bill(B.Frame{at, B.Way{to, dir} <> rest} <> more, gs)), y), le))

# ---- What a placement changes in what a conveyor sees ----

def lt_none(p: Nat, a: M.Yes(Nat.is_lt(p, 0n))) -> Empty:
  match p:
    case 0n:
      M.clash(a)
    case 1n+q:
      M.clash(a)

def eq_lt(+j: Nat, +i: Nat, a: M.Yes(Nat.is_lt(j, 1n+i)), b: M.No(Nat.is_lt(j, i))) -> {j == i : Nat}:
  match j i:
    case 0n 0n:
      {==}
    case 0n 1n+q:
      Empty.absurd({0n == 1n+q : Nat}, A.true_false(b))
    case 1n+p 0n:
      Empty.absurd({1n+p == 0n : Nat}, lt_none(p, a))
    case 1n++p 1n++q:
      A.succ_cong(p, q, eq_lt(p, q, a, b))

def lt_next(+j: Nat, +i: Nat, a: M.Yes(Nat.is_lt(j, i))) -> M.Yes(Nat.is_lt(j, 1n+i)):
  match j i:
    case _ 0n:
      Empty.absurd(M.Yes(Nat.is_lt(j, 1n)), lt_none(j, a))
    case 0n 1n+q:
      {==}
    case 1n+p 1n+q:
      lt_next(p, q, a)

def drop_if(a: Bool, b: Bool, x: M.Yes(b)) -> M.Yes(imp(a, b)):
  match a:
    case True{}:
      x
    case False{}:
      {==}

def grow_keep(was: Bool, now: Bool, +j: Nat, +i: Nat, -f: Maybe<&2, Nat> -> Bool, -g: Maybe<&2, Nat> -> Bool, +a: {Nat.is_lt(j, i) == was : Bool}, +b: {Nat.is_lt(j, 1n+i) == now : Bool},
  same: @m:Maybe<&2, Nat> -> M.Yes(imp(f(m), g(m))), new: {j == i : Nat} -> M.Yes(imp(f(None{}), g(Some{i})))) -> M.Yes(imp(f(B.keep_placed(was, j)), g(B.keep_placed(now, j)))):
  match was now:
    case True{} True{}:
      same(Some{j})
    case True{} False{}:
      Empty.absurd(M.Yes(imp(f(Some{j}), g(None{}))), C.both_ways(Nat.is_lt(j, 1n+i), lt_next(j, i, a), b))
    case False{} True{}:
      +e = {eq_lt(j, i, b, a) : {j == i : Nat}}
      %Equal.sym(Nat, j, i, e) : M.Yes(imp(f(None{}), g(Some{_})))
      new(e)
    case False{} False{}:
      same(None{})

def grow_at(m: Maybe<&2, Nat>, +ws: +List<B.Way>, +d: Game.Rot, +i: Nat, -f: Maybe<&2, Nat> -> Bool, -g: Maybe<&2, Nat> -> Bool, +e: {side(ws, d) == m : Maybe<&2, Nat>},
  same: @m:Maybe<&2, Nat> -> M.Yes(imp(f(m), g(m))), new: M.Yes(some(Hit{i, d}, ws)) -> M.Yes(imp(f(None{}), g(Some{i})))) ->
    M.Yes(imp(f(B.earlier(m, i)), g(B.earlier(m, 1n+i)))):
  match m:
    case None{}:
      same(None{})
    case Some{+j}:
      grow_keep(Nat.is_lt(j, i), Nat.is_lt(j, 1n+i), j, i, f, g, {==}, {==}, same, q =>
        new((%q : M.Yes(some(Hit{_, d}, ws)); side_hit(ws, d, j, (%Equal.sym(Maybe<&2, Nat>, side(ws, d), Some{j}, e) : M.Yes(is_at(_, j)); eq_self(j))))))

# Between two placements each side either stays as it was or gets the new block.
def grow(+ps: +List<B.Tile>, +os: +List<B.Row>, +i: Nat, +p: Nat, +d: Game.Rot, -f: Maybe<&2, Nat> -> Bool, -g: Maybe<&2, Nat> -> Bool,
  same: @m:Maybe<&2, Nat> -> M.Yes(imp(f(m), g(m))), new: M.Yes(some(Hit{i, d}, ring(ps, os, p))) -> M.Yes(imp(f(None{}), g(Some{i})))) ->
    M.Yes(imp(f(at(ps, os, i, p, d)), g(at(ps, os, 1n+i, p, d)))):
  grow_at(side(ring(ps, os, p), d), ring(ps, os, p), d, i, f, g, {==}, same, new)

# ---- The marks at the start of a placement ----

def first(up: Bool, may: Bool) -> Mark:
  match up may:
    case True{} _:
      Mark{Risen{}, False{}}
    case False{} True{}:
      Mark{Fresh{}, False{}}
    case False{} False{}:
      Mark{Spent{}, False{}}

def firsts(ds: +List<B.Dock>, +q: Nat, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat) -> +List<Mark>:
  match ds:
    case Nil{}:
      Nil{}
    case Con{d, r}:
      first(B.unloads(d), up_any(ps, os, k, q)) <> firsts(r, 1n+q, ps, os, k)

def first_rises(up: Bool, may: Bool) -> {up == risen(first(up, may)) : Bool}:
  match up may:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def first_weight(up: Bool, may: Bool) -> I.covers(weight(first(up, may)), 3n):
  match up may:
    case True{} True{}:
      Unit{}
    case True{} False{}:
      Unit{}
    case False{} True{}:
      Unit{}
    case False{} False{}:
      Unit{}

def first_had(up: Bool, may: Bool) -> M.Yes(imp(Bool.not(may), had(first(up, may)))):
  match up may:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def first_live(up: Bool, may: Bool) -> M.Yes(imp(Bool.not(live(first(up, may))), Bool.not(may))):
  match up may:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def first_set(up: Bool, may: Bool) -> M.No(settled(first(up, may))):
  match up may:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

def firsts_fit(ds: +List<B.Dock>, +q: Nat, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat) -> Fit(List.length(&2, B.Dock, ds), ds, firsts(ds, q, ps, os, k)):
  match ds:
    case Nil{}:
      Unit{}
    case Con{+d, +r}:
      (first_rises(B.unloads(d), up_any(ps, os, k, q)), firsts_fit(r, 1n+q, ps, os, k))

def firsts_cost(ds: +List<B.Dock>, +q: Nat, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat) -> I.covers(total(firsts(ds, q, ps, os, k)), Nat.mul(3n, List.length(&2, B.Dock, ds))):
  match ds:
    case Nil{}:
      Unit{}
    case Con{+d, +r}:
      +w = {weight(first(B.unloads(d), up_any(ps, os, k, q))) : Nat}
      +t = {total(firsts(r, 1n+q, ps, os, k)) : Nat}
      +n = {List.length(&2, B.Dock, r) : Nat}
      C.lin1([w, t, n], C.P{C.V{0n}, C.V{1n}}, C.P{C.K{3n}, C.T{3n, C.V{2n}}}, C.P{C.V{0n}, C.V{1n}}, C.T{3n, C.P{C.K{1n}, C.V{2n}}}, {==},
        I.combine(w, 3n, t, Nat.mul(3n, n), first_weight(B.unloads(d), up_any(ps, os, k, q)), firsts_cost(r, 1n+q, ps, os, k)))

def firsts_at(ds: +List<B.Dock>, j: Nat, +q: Nat, +ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, lt: I.covers(1n+j, List.length(&2, B.Dock, ds))) ->
    {mark(firsts(ds, q, ps, os, k), Some{j}) == first(lifts(ds, Some{j}), up_any(ps, os, k, Nat.add(q, j))) : Mark}:
  match ds j:
    case Nil{} +j:
      Empty.absurd({mark(Nil{}, Some{j}) == first(False{}, up_any(ps, os, k, Nat.add(q, j))) : Mark}, lt)
    case Con{+d, r} 0n:
      %Equal.sym(Nat, Nat.add(q, 0n), q, A.add_zero(q)) : {first(B.unloads(d), up_any(ps, os, k, q)) == first(B.unloads(d), up_any(ps, os, k, _)) : Mark}
      {==}
    case Con{d, +r} 1n++i:
      %Equal.sym(Nat, Nat.add(q, 1n+i), 1n+Nat.add(q, i), A.add_succ(q, i)) :
        {mark(firsts(r, 1n+q, ps, os, k), Some{i}) == first(lifts(r, Some{i}), up_any(ps, os, k, _)) : Mark}
      firsts_at(r, i, 1n+q, ps, os, k, lt)

# ---- The new block ----

def goes_rot(+ps: +List<B.Tile>, +i: Nat, +d: Game.Rot, x: M.Yes(goes(ps, Some{i}, d))) -> {rot(ps, i) == d : Game.Rot}:
  rot_same(rot(ps, i), d, M.right(tray(ps, i), eqr(rot(ps, i), d), x))

def seat(m: Maybe<&2, Nat>, +ps: +List<B.Tile>, +p: Nat, +i: Nat, x: M.Yes(is_at(m, p)), +l: M.Yes(Nat.is_lt(p, i)), +y: M.Yes(tray(ps, p))) -> M.Yes(B.is_tray(ps, B.earlier(m, 1n+i))):
  match m:
    case None{}:
      Empty.absurd(M.Yes(B.is_tray(ps, None{})), M.clash(x))
    case Some{+j}:
      %Equal.sym(Nat, j, p, A.eq_of_is_eq(j, p, x)) : M.Yes(B.is_tray(ps, B.keep_placed(Nat.is_lt(_, 1n+i), _)))
      %Equal.sym(Bool, Nat.is_lt(p, 1n+i), True{}, lt_next(p, i, l)) : M.Yes(B.is_tray(ps, B.keep_placed(_, p)))
      y

def ahead_stops(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat) -> M.Yes(imp(B.is_tray(ps, at(ps, os, k, p, rot(ps, p))), Bool.not(up_any(ps, os, k, p)))):
  +e = {rot(ps, p) : Game.Rot}
  tauts([B.is_tray(ps, at(ps, os, k, p, e)), eqr(B.rot_at(ps, at_back(ps, os, k, p)), e), B.is_tray(ps, at_back(ps, os, k, p)), goes(ps, at_left(ps, os, k, p), B.back(B.left(e))), goes(ps, at_right(ps, os, k, p), B.back(B.right(e)))], [Tt{}], Im{V{4n}, Nt{An{Or{Nt{V{0n}}, Tt{}}, An{Or{Nt{V{1n}}, Tt{}}, An{An{V{2n}, Or{Tt{}, V{3n}}}, Nt{V{4n}}}}}}}, {==}, ({==}, Unit{}))

# A new conveyor that points at one already placed can't unload in this placement.
def new_stuck(+ps: +List<B.Tile>, +os: +List<B.Row>, +i: Nat, +p: Nat, +d: Game.Rot, +ok: M.Yes(B.apart(ps)), +yp: M.Yes(tray(ps, p)), +l: M.Yes(Nat.is_lt(p, i)),
  +h: M.Yes(some(Hit{i, d}, ring(ps, os, p))), +x: M.Yes(goes(ps, Some{i}, B.back(d)))) -> M.Yes(Bool.not(up_any(ps, os, 1n+i, i))):
  mp(B.is_tray(ps, at(ps, os, 1n+i, i, rot(ps, i))), Bool.not(up_any(ps, os, 1n+i, i)), ahead_stops(ps, os, 1n+i, i),
    (%Equal.sym(Game.Rot, rot(ps, i), B.back(d), goes_rot(ps, i, B.back(d), x)) : M.Yes(B.is_tray(ps, at(ps, os, 1n+i, i, _)));
      seat(side(ring(ps, os, i), B.back(d)), ps, p, i, back_side(ps, os, p, i, d, yp, M.left(tray(ps, i), eqr(rot(ps, i), B.back(d)), x), ok, h), l, yp)))

def new_had(+ps: +List<B.Tile>, +os: +List<B.Row>, +i: Nat, +ds: +List<B.Dock>, lt: I.covers(1n+i, List.length(&2, B.Dock, ds)), x: M.Yes(Bool.not(up_any(ps, os, 1n+i, i)))) ->
    M.Yes(had(mark(firsts(ds, 0n, ps, os, 1n+i), Some{i}))):
  %Equal.sym(Mark, mark(firsts(ds, 0n, ps, os, 1n+i), Some{i}), first(lifts(ds, Some{i}), up_any(ps, os, 1n+i, i)), firsts_at(ds, i, 0n, ps, os, 1n+i, lt)) : M.Yes(had(_))
  mp(Bool.not(up_any(ps, os, 1n+i, i)), had(first(lifts(ds, Some{i}), up_any(ps, os, 1n+i, i))), first_had(lifts(ds, Some{i}), up_any(ps, os, 1n+i, i)), x)

# ---- A conveyor that unloads, before and after ----

def fine(+ps: +List<B.Tile>, +ds: +List<B.Dock>, +d: Game.Rot, +m: Maybe<&2, Nat>) -> Bool:
  Bool.not(goes(ps, m, d)) || lifts(ds, m)

def fine_had(+ps: +List<B.Tile>, +gs: +List<Mark>, +d: Game.Rot, +m: Maybe<&2, Nat>) -> Bool:
  Bool.not(goes(ps, m, d)) || had(mark(gs, m))

def back_fine(+ps: +List<B.Tile>, +ds: +List<B.Dock>, +r: Game.Rot, +m: Maybe<&2, Nat>) -> Bool:
  B.is_tray(ps, m) && (lifts(ds, m) || eqr(B.rot_at(ps, m), r))

def back_had(+ps: +List<B.Tile>, +gs: +List<Mark>, +r: Game.Rot, +m: Maybe<&2, Nat>) -> Bool:
  B.is_tray(ps, m) && (had(mark(gs, m)) || eqr(B.rot_at(ps, m), r))

def free(+ps: +List<B.Tile>, +m: Maybe<&2, Nat>) -> Bool:
  Bool.not(B.is_tray(ps, m))

def side_grow(+ps: +List<B.Tile>, +os: +List<B.Row>, +i: Nat, +ds: +List<B.Dock>, +p: Nat, +ok: M.Yes(B.apart(ps)), +yp: M.Yes(tray(ps, p)), +l: M.Yes(Nat.is_lt(p, i)), +lt: I.covers(1n+i, List.length(&2, B.Dock, ds)), +d: Game.Rot) -> M.Yes(imp(fine(ps, ds, B.back(d), at(ps, os, i, p, d)), fine_had(ps, firsts(ds, 0n, ps, os, 1n+i), B.back(d), at(ps, os, 1n+i, p, d)))):
  +n = {List.length(&2, B.Dock, ds) : Nat}
  grow(ps, os, i, p, d, m => fine(ps, ds, B.back(d), m), m => fine_had(ps, firsts(ds, 0n, ps, os, 1n+i), B.back(d), m),
    +m => tauts([had(mark(firsts(ds, 0n, ps, os, 1n+i), m)), lifts(ds, m), goes(ps, m, B.back(d))], [Im{V{1n}, V{2n}}], Im{Or{Nt{V{0n}}, V{1n}}, Or{Nt{V{0n}}, V{2n}}}, {==}, (lifts_had(n, ds, firsts(ds, 0n, ps, os, 1n+i), m, firsts_fit(ds, 0n, ps, os, 1n+i)), Unit{})),
    +h => drop_if(True{}, fine_had(ps, firsts(ds, 0n, ps, os, 1n+i), B.back(d), Some{i}), suppose(goes(ps, Some{i}, B.back(d)), had(mark(firsts(ds, 0n, ps, os, 1n+i), Some{i})), +x =>
      new_had(ps, os, i, ds, lt, new_stuck(ps, os, i, p, d, ok, yp, l, h, x)))))

def back_grow(+ps: +List<B.Tile>, +os: +List<B.Row>, +i: Nat, +ds: +List<B.Dock>, +p: Nat, +ok: M.Yes(B.apart(ps)), +yp: M.Yes(tray(ps, p)), +l: M.Yes(Nat.is_lt(p, i)), +lt: I.covers(1n+i, List.length(&2, B.Dock, ds))) -> M.Yes(imp(back_fine(ps, ds, rot(ps, p), at(ps, os, i, p, B.back(rot(ps, p)))), back_had(ps, firsts(ds, 0n, ps, os, 1n+i), rot(ps, p), at(ps, os, 1n+i, p, B.back(rot(ps, p)))))):
  +n = {List.length(&2, B.Dock, ds) : Nat}
  +r = {rot(ps, p) : Game.Rot}
  grow(ps, os, i, p, B.back(r), m => back_fine(ps, ds, r, m), m => back_had(ps, firsts(ds, 0n, ps, os, 1n+i), r, m),
    +m => tauts([eqr(B.rot_at(ps, m), r), had(mark(firsts(ds, 0n, ps, os, 1n+i), m)), lifts(ds, m), B.is_tray(ps, m)], [Im{V{1n}, V{2n}}], Im{An{V{0n}, Or{V{1n}, V{3n}}}, An{V{0n}, Or{V{2n}, V{3n}}}}, {==}, (lifts_had(n, ds, firsts(ds, 0n, ps, os, 1n+i), m, firsts_fit(ds, 0n, ps, os, 1n+i)), Unit{})),
    h => {==})

def any_free(+ps: +List<B.Tile>, +os: +List<B.Row>, +k: Nat, +p: Nat) -> M.Yes(imp(up_any(ps, os, k, p), free(ps, at(ps, os, k, p, rot(ps, p))))):
  tauts([B.is_tray(ps, at(ps, os, k, p, rot(ps, p))), up_any(ps, os, k, p)], [Im{V{1n}, Nt{V{0n}}}], Im{V{0n}, Nt{V{1n}}}, {==}, (ahead_stops(ps, os, k, p), Unit{}))

# Those it needed unload or are the new block, which can't unload.
def old_had(+ps: +List<B.Tile>, +os: +List<B.Row>, +i: Nat, +ds: +List<B.Dock>, +p: Nat, +ok: M.Yes(B.apart(ps)), +yp: M.Yes(tray(ps, p)), +l: M.Yes(Nat.is_lt(p, i)), +lt: I.covers(1n+i, List.length(&2, B.Dock, ds))) -> M.Yes(imp(would(ps, os, i, p, ds), imp(up_any(ps, os, 1n+i, p), up_had(ps, os, 1n+i, p, firsts(ds, 0n, ps, os, 1n+i))))):
  +r = {rot(ps, p) : Game.Rot}
  tauts([up_any(ps, os, 1n+i, p), B.is_tray(ps, at(ps, os, 1n+i, p, r)), back_had(ps, firsts(ds, 0n, ps, os, 1n+i), r, at_back(ps, os, 1n+i, p)), fine_had(ps, firsts(ds, 0n, ps, os, 1n+i), B.back(B.left(r)), at_left(ps, os, 1n+i, p)), fine_had(ps, firsts(ds, 0n, ps, os, 1n+i), B.back(B.right(r)), at_right(ps, os, 1n+i, p)), B.is_tray(ps, at(ps, os, i, p, r)), back_fine(ps, ds, r, at_back(ps, os, i, p)), fine(ps, ds, B.back(B.left(r)), at_left(ps, os, i, p)), fine(ps, ds, B.back(B.right(r)), at_right(ps, os, i, p))], [Im{V{0n}, V{4n}}, Im{V{1n}, V{5n}}, Im{V{2n}, V{6n}}, Im{V{8n}, Nt{V{7n}}}], Im{An{V{0n}, An{V{1n}, An{V{2n}, Nt{V{3n}}}}}, Im{V{8n}, An{V{4n}, An{V{5n}, An{V{6n}, Nt{V{7n}}}}}}}, {==}, (side_grow(ps, os, i, ds, p, ok, yp, l, lt, B.right(r)), (side_grow(ps, os, i, ds, p, ok, yp, l, lt, B.left(r)), (back_grow(ps, os, i, ds, p, ok, yp, l, lt), (any_free(ps, os, 1n+i, p), Unit{})))))

def not_so(b: Bool, f: @+x:M.Yes(b) -> Empty) -> M.No(b):
  match b:
    case True{}:
      Empty.absurd(M.No(True{}), f({==}))
    case False{}:
      {==}

# If the new block is no conveyor beside p, nothing changes for p.
def not_beside(+ps: +List<B.Tile>, +os: +List<B.Row>, +i: Nat, +p: Nat, +d: Game.Rot, +yp: M.Yes(tray(ps, p)), +z: M.No(some(To{p}, ring(ps, os, i))),
  +h: M.Yes(some(Hit{i, d}, ring(ps, os, p)))) -> M.Yes(Bool.not(tray(ps, i))):
  yes_not(tray(ps, i), not_so(tray(ps, i), +y =>
    C.both_ways(some(To{p}, ring(ps, os, i)), hit_to(ring(ps, os, i), B.back(d), p, back_hit(ps, os, p, i, d, yp, y, h)), z)))

def far_side(+ps: +List<B.Tile>, +os: +List<B.Row>, +i: Nat, +ds: +List<B.Dock>, +p: Nat, +yp: M.Yes(tray(ps, p)), +z: M.No(some(To{p}, ring(ps, os, i))), +d: Game.Rot, +e: Game.Rot) -> M.Yes(imp(fine(ps, ds, e, at(ps, os, i, p, d)), fine(ps, ds, e, at(ps, os, 1n+i, p, d)))):
  grow(ps, os, i, p, d, m => fine(ps, ds, e, m), m => fine(ps, ds, e, m), +m => imp_self(fine(ps, ds, e, m)),
    h => tauts([lifts(ds, Some{i}), eqr(B.rot_at(ps, Some{i}), e), tray(ps, i)], [Nt{V{0n}}], Im{Tt{}, Or{Nt{An{V{0n}, V{1n}}}, V{2n}}}, {==}, (not_beside(ps, os, i, p, d, yp, z, h), Unit{})))

def far_back(+ps: +List<B.Tile>, +os: +List<B.Row>, +i: Nat, +ds: +List<B.Dock>, +p: Nat, +yp: M.Yes(tray(ps, p)), +z: M.No(some(To{p}, ring(ps, os, i))), +d: Game.Rot, +r: Game.Rot) -> M.Yes(imp(back_fine(ps, ds, r, at(ps, os, i, p, d)), back_fine(ps, ds, r, at(ps, os, 1n+i, p, d)))):
  grow(ps, os, i, p, d, m => back_fine(ps, ds, r, m), m => back_fine(ps, ds, r, m), +m => imp_self(back_fine(ps, ds, r, m)), h => {==})

def far_free(+ps: +List<B.Tile>, +os: +List<B.Row>, +i: Nat, +ds: +List<B.Dock>, +p: Nat, +yp: M.Yes(tray(ps, p)), +z: M.No(some(To{p}, ring(ps, os, i))), +d: Game.Rot) -> M.Yes(imp(free(ps, at(ps, os, i, p, d)), free(ps, at(ps, os, 1n+i, p, d)))):
  grow(ps, os, i, p, d, m => free(ps, m), m => free(ps, m), +m => imp_self(free(ps, m)), h => drop_if(True{}, Bool.not(tray(ps, i)), not_beside(ps, os, i, p, d, yp, z, h)))

def far_same(+ps: +List<B.Tile>, +os: +List<B.Row>, +i: Nat, +ds: +List<B.Dock>, +p: Nat, +yp: M.Yes(tray(ps, p)), +z: M.No(some(To{p}, ring(ps, os, i)))) -> M.Yes(imp(would(ps, os, i, p, ds), would(ps, os, 1n+i, p, ds))):
  +r = {rot(ps, p) : Game.Rot}
  tauts([B.is_tray(ps, at(ps, os, 1n+i, p, r)), back_fine(ps, ds, r, at_back(ps, os, 1n+i, p)), fine(ps, ds, B.back(B.left(r)), at_left(ps, os, 1n+i, p)), fine(ps, ds, B.back(B.right(r)), at_right(ps, os, 1n+i, p)), B.is_tray(ps, at(ps, os, i, p, r)), back_fine(ps, ds, r, at_back(ps, os, i, p)), fine(ps, ds, B.back(B.left(r)), at_left(ps, os, i, p)), fine(ps, ds, B.back(B.right(r)), at_right(ps, os, i, p))], [Im{V{0n}, V{4n}}, Im{V{1n}, V{5n}}, Im{V{2n}, V{6n}}, Im{Nt{V{3n}}, Nt{V{7n}}}], Im{An{V{0n}, An{V{1n}, An{V{2n}, Nt{V{3n}}}}}, An{V{4n}, An{V{5n}, An{V{6n}, Nt{V{7n}}}}}}, {==}, (far_side(ps, os, i, ds, p, yp, z, B.right(r), B.back(B.right(r))), (far_side(ps, os, i, ds, p, yp, z, B.left(r), B.back(B.left(r))), (far_back(ps, os, i, ds, p, yp, z, B.back(r), r), (far_free(ps, os, i, ds, p, yp, z, r), Unit{})))))

def far_at(t: Bool, +ps: +List<B.Tile>, +os: +List<B.Row>, +i: Nat, +ds: +List<B.Dock>, +p: Nat, +yp: M.Yes(tray(ps, p)), +e: {some(To{p}, ring(ps, os, i)) == t : Bool}) ->
    M.Yes(imp(would(ps, os, i, p, ds), would(ps, os, 1n+i, p, ds) || t)):
  match t:
    case True{}:
      tauts([would(ps, os, 1n+i, p, ds), would(ps, os, i, p, ds)], [Tt{}], Im{V{0n}, Or{V{1n}, Tt{}}}, {==}, ({==}, Unit{}))
    case False{}:
      tauts([would(ps, os, 1n+i, p, ds), would(ps, os, i, p, ds)], [Im{V{0n}, V{1n}}], Im{V{0n}, Or{V{1n}, Nt{Tt{}}}}, {==}, (far_same(ps, os, i, ds, p, yp, e), Unit{}))

# ---- A placement starts ----

def opening(+ps: +List<B.Tile>, +os: +List<B.Row>, +i: Nat) -> +List<B.Frame>:
  [B.Frame{i, B.Way{i, Game.East{}} <> ring(ps, os, i)}]

def start_one(+ps: +List<B.Tile>, +os: +List<B.Row>, +i: Nat, +ds: +List<B.Dock>, +p: Nat, +ok: M.Yes(B.apart(ps)), +lt: I.covers(1n+i, List.length(&2, B.Dock, ds)),
  +here: I.covers(1n+p, List.length(&2, B.Dock, ds)), +a: M.Yes(imp(lifts(ds, Some{p}), Nat.is_lt(p, i) && tray(ps, p))), +b: M.Yes(imp(lifts(ds, Some{p}), would(ps, os, i, p, ds)))) ->
    Okay(ps, os, 1n+i, opening(ps, os, i), ds, firsts(ds, 0n, ps, os, 1n+i), p, mark(firsts(ds, 0n, ps, os, 1n+i), Some{p}), B.dock_at(ds, Some{p})):
  +u = {lifts(ds, Some{p}) : Bool}
  +may = {up_any(ps, os, 1n+i, p) : Bool}
  +g = {first(u, may) : Mark}
  %Equal.sym(Mark, mark(firsts(ds, 0n, ps, os, 1n+i), Some{p}), g, firsts_at(ds, p, 0n, ps, os, 1n+i, here)) :
    Okay(ps, os, 1n+i, opening(ps, os, i), ds, firsts(ds, 0n, ps, os, 1n+i), p, _, B.dock_at(ds, Some{p}))
  ((%first_rises(u, may) : M.Yes(imp(_, imp(may, up_had(ps, os, 1n+i, p, firsts(ds, 0n, ps, os, 1n+i)))));
     suppose(u, imp(may, up_had(ps, os, 1n+i, p, firsts(ds, 0n, ps, os, 1n+i))), +x =>
       mp(would(ps, os, i, p, ds), imp(may, up_had(ps, os, 1n+i, p, firsts(ds, 0n, ps, os, 1n+i))),
         old_had(ps, os, i, ds, p, ok, M.right(Nat.is_lt(p, i), tray(ps, p), mp(u, Nat.is_lt(p, i) && tray(ps, p), a, x)),
           M.left(Nat.is_lt(p, i), tray(ps, p), mp(u, Nat.is_lt(p, i) && tray(ps, p), a, x)), lt), mp(u, would(ps, os, i, p, ds), b, x)))),
  (tauts([up_live(ps, os, 1n+i, p, firsts(ds, 0n, ps, os, 1n+i)), may, live(g)], [Im{Nt{V{0n}}, Nt{V{1n}}}, Im{V{2n}, V{1n}}], Im{Nt{V{0n}}, Nt{V{2n}}}, {==}, (first_live(u, may), (live_any(ps, os, 1n+i, p, firsts(ds, 0n, ps, os, 1n+i)), Unit{}))),
  (tauts([imp(Bool.not(u), B.same_docks(still(ps, os, 1n+i, p), B.dock_at(ds, Some{p}))), settled(g)], [Nt{V{0n}}], Im{V{0n}, V{1n}}, {==}, (yes_not(settled(g), first_set(u, may)), Unit{})),
  (suppose(u, Nat.is_lt(p, 1n+i) && tray(ps, p), +x => C.yes_and(Nat.is_lt(p, 1n+i), tray(ps, p), lt_next(p, i, M.left(Nat.is_lt(p, i), tray(ps, p), mp(u, Nat.is_lt(p, i) && tray(ps, p), a, x))),
      M.right(Nat.is_lt(p, i), tray(ps, p), mp(u, Nat.is_lt(p, i) && tray(ps, p), a, x)))),
   suppose(u, would(ps, os, 1n+i, p, ds) || waits(opening(ps, os, i), p), +x =>
     tauts([Nat.is_eq(i, p), some(To{p}, ring(ps, os, i)), would(ps, os, 1n+i, p, ds), would(ps, os, i, p, ds)], [V{0n}, Im{V{0n}, Or{V{1n}, V{2n}}}], Or{V{1n}, Or{Or{V{3n}, V{2n}}, Nt{Tt{}}}}, {==}, (mp(u, would(ps, os, i, p, ds), b, x), (far_at(some(To{p}, ring(ps, os, i)), ps, os, i, ds, p, M.right(Nat.is_lt(p, i), tray(ps, p), mp(u, Nat.is_lt(p, i) && tray(ps, p), a, x)), {==}), Unit{}))))))))

def step_up(n: Nat) -> I.covers(n, 1n+n):
  match n:
    case 0n:
      Unit{}
    case 1n+m:
      step_up(m)

def start_each(j: Nat, +ps: +List<B.Tile>, +os: +List<B.Row>, +i: Nat, +ds: +List<B.Dock>, +ok: M.Yes(B.apart(ps)), +lt: I.covers(1n+i, List.length(&2, B.Dock, ds)),
  +le: I.covers(j, List.length(&2, B.Dock, ds)), x: Calm(j, ps, os, i, ds)) -> Each(j, ps, os, 1n+i, opening(ps, os, i), ds, firsts(ds, 0n, ps, os, 1n+i)):
  match j:
    case 0n:
      Unit{}
    case 1n++p:
      (o, r) = x
      (a, b) = o
      (start_one(ps, os, i, ds, p, ok, lt, le, a, b), start_each(p, ps, os, i, ds, ok, lt, Rep.le_trans(p, 1n+p, List.length(&2, B.Dock, ds), step_up(p), le), r))

def rings_all(qs: +List<B.Tile>, i: Nat, +k: Nat, +ps: +List<B.Tile>, +os: +List<B.Row>) -> I.covers(C.ways(B.ring_at(B.rings(qs, k, ps, os), i)), B.tlen(ps)):
  match qs i:
    case Nil{} _:
      Unit{}
    case Con{+t, r} 0n:
      C.around_all(B.row_at(os, k), ps, t)
    case Con{+t, r} 1n+j:
      rings_all(r, j, 1n+k, ps, os)

def open_cost(+ps: +List<B.Tile>, +os: +List<B.Row>, +i: Nat, +ds: +List<B.Dock>, +n: Nat, +e: {List.length(&2, B.Dock, ds) == n : Nat}, +w: I.covers(C.ways(ring(ps, os, i)), n)) ->
    I.covers(bill(opening(ps, os, i), firsts(ds, 0n, ps, os, 1n+i)), Nat.mul(16n, 1n+n)):
  +t = {total(firsts(ds, 0n, ps, os, 1n+i)) : Nat}
  +y = {(%e : I.covers(t, Nat.mul(3n, _)); firsts_cost(ds, 0n, ps, os, 1n+i)) : I.covers(t, Nat.mul(3n, n))}
  C.lin1([C.ways(ring(ps, os, i)), t, n], C.P{C.V{0n}, C.T{5n, C.V{1n}}}, C.P{C.V{2n}, C.T{5n, C.T{3n, C.V{2n}}}},
    C.P{C.K{1n}, C.P{C.P{C.P{C.K{1n}, C.V{0n}}, C.K{0n}}, C.T{5n, C.V{1n}}}}, C.T{16n, C.P{C.K{1n}, C.V{2n}}}, {==},
    I.combine(C.ways(ring(ps, os, i)), n, Nat.mul(5n, t), Nat.mul(5n, Nat.mul(3n, n)), w, C.scale(5n, t, Nat.mul(3n, n), y)))

def start_inv(+ps: +List<B.Tile>, +os: +List<B.Row>, +i: Nat, +net: B.Net, +ok: M.Yes(B.apart(ps)), +lt: I.covers(1n+i, B.tlen(ps)), x: Rest(B.tlen(ps), ps, os, i, net)) ->
    Inv(B.tlen(ps), ps, os, 1n+i, opening(ps, os, i), net, firsts(B.docks_of(net), 0n, ps, os, 1n+i)):
  (s, r) = x
  (+e, calm) = r
  +ds = {B.docks_of(net) : +List<B.Dock>}
  (s, ((%e : Fit(_, ds, firsts(ds, 0n, ps, os, 1n+i)); firsts_fit(ds, 0n, ps, os, 1n+i)),
    start_each(B.tlen(ps), ps, os, i, ds, ok, (%Equal.sym(Nat, List.length(&2, B.Dock, ds), B.tlen(ps), e) : I.covers(1n+i, _); lt),
      (%Equal.sym(Nat, List.length(&2, B.Dock, ds), B.tlen(ps), e) : I.covers(B.tlen(ps), _); Rep.le_refl(B.tlen(ps))), calm)))

def rest_len(+ps: +List<B.Tile>, +os: +List<B.Row>, +i: Nat, +net: B.Net, x: Rest(B.tlen(ps), ps, os, i, net)) -> {List.length(&2, B.Dock, B.docks_of(net)) == B.tlen(ps) : Nat}:
  (s, r) = x
  (e, calm) = r
  e

def place_ok(+ps: +List<B.Tile>, +os: +List<B.Row>, +i: Nat, +fuel: Nat, +net: B.Net, +ok: M.Yes(B.apart(ps)), +lt: I.covers(1n+i, B.tlen(ps)), +le: I.covers(Nat.mul(16n, 1n+B.tlen(ps)), fuel),
  +x: Rest(B.tlen(ps), ps, os, i, net)) -> Rest(B.tlen(ps), ps, os, 1n+i, B.walk(fuel, opening(ps, os, i), ps, B.rings(ps, 0n, ps, os), 1n+i, net)):
  +gs = {firsts(B.docks_of(net), 0n, ps, os, 1n+i) : +List<Mark>}
  walk_ok(fuel, opening(ps, os, i), ps, os, 1n+i, net, gs, ok, start_inv(ps, os, i, net, ok, lt, x),
    Rep.le_trans(bill(opening(ps, os, i), gs), Nat.mul(16n, 1n+B.tlen(ps)), fuel, open_cost(ps, os, i, B.docks_of(net), B.tlen(ps), rest_len(ps, os, i, net, x), rings_all(ps, i, 0n, ps, os)), le))

# ---- The whole replay ----

def lay_ok(qs: +List<B.Tile>, +i: Nat, +ps: +List<B.Tile>, +os: +List<B.Row>, +fuel: Nat, +net: B.Net, +ok: M.Yes(B.apart(ps)), +le: I.covers(Nat.mul(16n, 1n+B.tlen(ps)), fuel),
  +in: I.covers(Nat.add(B.tlen(qs), i), B.tlen(ps)), x: Rest(B.tlen(ps), ps, os, i, net)) -> M.No(B.short_of(B.lay(qs, i, ps, B.rings(ps, 0n, ps, os), fuel, net))):
  match qs:
    case Nil{}:
      M.fst(M.No(B.short_of(net)), M.Both({List.length(&2, B.Dock, B.docks_of(net)) == B.tlen(ps) : Nat}, Calm(B.tlen(ps), ps, os, i, B.docks_of(net))), x)
    case Con{t, +r}:
      +a = {B.tlen(r) : Nat}
      +n = {B.tlen(ps) : Nat}
      lay_ok(r, 1n+i, ps, os, fuel, B.walk(fuel, opening(ps, os, i), ps, B.rings(ps, 0n, ps, os), 1n+i, net), ok, le,
        C.lin1([a, i, n], C.P{C.P{C.K{1n}, C.V{0n}}, C.V{1n}}, C.V{2n}, C.P{C.V{0n}, C.P{C.K{1n}, C.V{1n}}}, C.V{2n}, {==}, in),
        place_ok(ps, os, i, fuel, net, ok, C.lin1([a, i, n], C.P{C.P{C.K{1n}, C.V{0n}}, C.V{1n}}, C.V{2n}, C.P{C.K{1n}, C.V{1n}}, C.V{2n}, {==}, in), le, x))

def hauls_len(ps: +List<B.Tile>) -> {List.length(&2, B.Dock, B.hauls(ps)) == B.tlen(ps) : Nat}:
  match ps:
    case Nil{}:
      {==}
    case Con{t, +r}:
      A.succ_cong(List.length(&2, B.Dock, B.hauls(r)), B.tlen(r), hauls_len(r))

def hauls_down(ps: +List<B.Tile>, j: Nat) -> M.No(lifts(B.hauls(ps), Some{j})):
  match ps j:
    case Nil{} _:
      {==}
    case Con{t, r} 0n:
      {==}
    case Con{t, r} 1n+i:
      hauls_down(r, i)

def not_imp(a: Bool, -b: Bool, x: M.No(a)) -> M.Yes(imp(a, b)):
  match a:
    case True{}:
      Empty.absurd(M.Yes(imp(True{}, b)), A.true_false(x))
    case False{}:
      {==}

def hauls_calm(j: Nat, +qs: +List<B.Tile>, +ps: +List<B.Tile>, +os: +List<B.Row>) -> Calm(j, ps, os, 0n, B.hauls(qs)):
  match j:
    case 0n:
      Unit{}
    case 1n++i:
      ((not_imp(lifts(B.hauls(qs), Some{i}), Nat.is_lt(i, 0n) && tray(ps, i), hauls_down(qs, i)), not_imp(lifts(B.hauls(qs), Some{i}), would(ps, os, 0n, i, B.hauls(qs)), hauls_down(qs, i))),
        hauls_calm(i, qs, ps, os))

# With 16 * (1 + n) steps or more for each block the replay of n blocks that don't overlap comes to its end.
def enough_steps(+fuel: Nat, +ps: +List<B.Tile>, +os: +List<B.Row>, +ok: M.Yes(B.apart(ps)), +le: I.covers(Nat.mul(16n, 1n+B.tlen(ps)), fuel)) ->
    M.No(B.short_of(B.lay(ps, 0n, ps, B.rings(ps, 0n, ps, os), fuel, B.Net{B.hauls(ps), B.idle(ps), False{}}))):
  lay_ok(ps, 0n, ps, os, fuel, B.Net{B.hauls(ps), B.idle(ps), False{}}, ok, le,
    (%Equal.sym(Nat, Nat.add(B.tlen(ps), 0n), B.tlen(ps), A.add_zero(B.tlen(ps))) : I.covers(_, B.tlen(ps)); Rep.le_refl(B.tlen(ps))),
    ({==}, (hauls_len(ps), hauls_calm(B.tlen(ps), ps, ps, os))))

def limit_enough(+n: Nat) -> I.covers(Nat.mul(16n, 1n+n), Nat.mul(64n, 1n+n)):
  C.lin([n], C.T{16n, C.P{C.K{1n}, C.V{0n}}}, C.T{64n, C.P{C.K{1n}, C.V{0n}}}, {==})

def docked_ok(any: Bool, +ps: +List<B.Tile>, +os: +List<B.Row>, +ok: M.Yes(B.apart(ps))) -> M.No(B.short_of(B.docked(any, ps, os))):
  match any:
    case False{}:
      {==}
    case True{}:
      enough_steps(Nat.mul(64n, 1n+B.tlen(ps)), ps, os, ok, limit_enough(B.tlen(ps)))

def site_never(+s: B.Site, +l: B.Luck, +ok: M.Yes(B.apart(B.places_of(s)))) -> M.No(B.dock_short(s, l)):
  docked_ok(B.has_tray(B.places_of(s)), B.places_of(s), B.orders_of(l), ok)

# A placed design never reaches the limit of the replay, whatever the luck.
def never_short(+d: B.Design, +l: B.Luck, ok: M.Yes(B.placed(d))) -> M.No(B.dock_short(B.site(d), l)):
  site_never(B.site(d), l, M.right(B.all_modelled(B.tiles_of(d)), B.apart(B.places_of(B.site(d))), ok))

# ---- What reaching the limit would do ----

def stopped_state(s: B.State) -> Bool:
  match s:
    case B.State{cells, order, levels, clock, warm, fault}:
      fault

# The print has faulted.
def stopped(x: B.Live) -> Bool:
  stopped_state(B.live_state(x))

def Dead(r: B.After) -> Data:
  match r:
    case B.After{s, M.Report{sold, coal, sand}}:
      M.Both(M.Yes(stopped_state(s)), {sold == 0n : Nat})

def close_dead(p: B.Pour, clock: Nat) -> Dead(B.close(p, clock, True{})):
  match p:
    case B.Pour{levels, coal, sand, w}:
      match w:
        case B.Work{cells, done, todo, sold, wrong, lost}:
          ({==}, {==})

def tick_dead(m: B.Plant, s: B.State, e: M.Yes(stopped_state(s))) -> Dead(B.tick(m, s)):
  match m:
    case B.Plant{+parts, +feeds}:
      match s:
        case B.State{cells, +order, +levels, clock, +warm, fault}:
          +now = B.later(clock)
          +t = B.tick_of(now, warm)
          +r = B.ran(parts, t, B.pour(feeds, parts, t, levels, B.Pour{Nil{}, 0n, 0n, B.Work{cells, Nil{}, order, 0n, False{}, False{}}}))
          %Equal.sym(Bool, fault, True{}, e) : Dead(B.close(r, now, _))
          close_dead(r, now)

def dead_after(r: B.After, m: B.Plant, x: Dead(r)) -> M.Yes(stopped(B.after(m, r))):
  match r:
    case B.After{s, M.Report{sold, coal, sand}}:
      (a, b) = x
      a

def dead_sold(r: B.After, x: Dead(r)) -> {M.silicon_in(B.report_of(r)) == 0n : Nat}:
  match r:
    case B.After{s, M.Report{sold, coal, sand}}:
      (a, b) = x
      b

def stays_stopped(x: B.Live, e: M.Yes(stopped(x))) -> M.Yes(stopped(B.step(x))):
  match x:
    case B.Live{+m, +s}:
      dead_after(B.tick(m, s), m, tick_dead(m, s, e))

def stopped_silicon(x: B.Live, e: M.Yes(stopped(x))) -> {B.silicon(x) == 0n : Nat}:
  match x:
    case B.Live{+m, +s}:
      dead_sold(B.tick(m, s), tick_dead(m, s, e))

def stopped_made(t: Nat, +x: B.Live, +e: M.Yes(stopped(x))) -> {Cycle.made(~B.Live, ~B.step, ~B.silicon, t, x) == 0n : Nat}:
  match t:
    case 0n:
      {==}
    case 1n+p:
      %Equal.sym(Nat, B.silicon(x), 0n, stopped_silicon(x, e)) : {Nat.add(_, Cycle.made(~B.Live, ~B.step, ~B.silicon, p, B.step(x))) == 0n : Nat}
      stopped_made(p, B.step(x), stays_stopped(x, e))

def too_few(+a: Nat, +c: Nat, +k: Nat, x: I.covers(Nat.mul(1n+a, 1n+c), Nat.add(Nat.mul(k, 0n), c))) -> Empty:
  +y = {(%A.mul_zero(k) : I.covers(Nat.mul(1n+a, 1n+c), Nat.add(_, c)); x) : I.covers(Nat.mul(1n+a, 1n+c), c)}
  C.lin1([c, Nat.mul(a, 1n+c)], C.P{C.P{C.K{1n}, C.V{0n}}, C.V{1n}}, C.V{0n}, C.K{1n}, C.K{0n}, {==}, y)

def dry(+a: Nat, +k: Nat, +x: B.Live, +e: M.Yes(stopped(x)), w: Cycle.sustained(~B.Live, ~B.step, ~B.silicon, 1n+a, k, x)) -> Empty:
  (+c, all) = w
  too_few(a, c, k, (%stopped_made(1n+c, x, e) : I.covers(Nat.mul(1n+a, 1n+c), Nat.add(Nat.mul(k, _), c)); all(1n+c)))

def stopped_sustains(r: Rate.Rate, +x: B.Live, +n: Nat, +e: M.Yes(stopped(x)), pos: M.Yes(Nat.is_lt(0n, Rate.num(r))),
  w: Service.delivers(~B.Live, ~B.step, ~B.silicon, Rate.per_tick(r), x, n)) -> Empty:
  match r:
    case Rate.Rate{0n, d}:
      M.clash(pos)
    case Rate.Rate{1n++a, +d}:
      dry(a, Nat.mul(Rate.den(Rate.per_tick(Rate.Rate{1n+a, d})), n), x, e, Service.one_delivers(~B.Live, ~B.step, ~B.silicon, Rate.per_tick(Rate.Rate{1n+a, d}), x, n, w))

# A print that has faulted never delivers a request for more than nothing.
def stopped_fails(+x: B.Live, +q: Rate.Request, +n: Nat, +e: M.Yes(stopped(x)), pos: M.Yes(Nat.is_lt(0n, Rate.num(T.wanted_of(q)))), w: L.delivers(x, q, n)) -> Empty:
  stopped_sustains(T.wanted_of(q), x, n, e, pos, w)

def start_stopped(s: B.Site, l: B.Luck) -> M.Yes(stopped_state(B.start(s, l, True{}))):
  match s:
    case B.Site{places, feeds, nodes, own}:
      match l:
        case B.Luck{orders, used}:
          {==}

# So a replay cut short by any limit can only make a design fail: whatever docks
# it leaves in the plant m, a start marked by it delivers nothing.
def cut_fails(+m: B.Plant, +s: B.Site, +l: B.Luck, +q: Rate.Request, +n: Nat, pos: M.Yes(Nat.is_lt(0n, Rate.num(T.wanted_of(q)))), w: L.delivers(B.Live{m, B.start(s, l, True{})}, q, n)) -> Empty:
  stopped_fails(B.Live{m, B.start(s, l, True{})}, q, n, start_stopped(s, l), pos, w)

def start_fault(s: B.Site, l: B.Luck, f: Bool) -> {stopped_state(B.start(s, l, f)) == f : Bool}:
  match s:
    case B.Site{places, feeds, nodes, own}:
      match l:
        case B.Luck{orders, used}:
          {==}

def fault_is(ok: Bool, +j: B.Job, +e: {B.placed(B.design_of(j)) == ok : Bool}) -> {(Bool.not(ok) || B.dock_short(B.site(B.design_of(j)), B.luck_of(j))) == Bool.not(ok) : Bool}:
  match ok:
    case True{}:
      never_short(B.design_of(j), B.luck_of(j), e)
    case False{}:
      {==}

# A print faults at its start only if the design can't be placed.
def init_fault(+j: B.Job) -> {stopped(B.init(j)) == Bool.not(B.placed(B.design_of(j))) : Bool}:
  +d = {B.design_of(j) : B.Design}
  Equal.trans(Bool, stopped(B.init(j)), Bool.not(B.placed(d)) || B.dock_short(B.site(d), B.luck_of(j)), Bool.not(B.placed(d)),
    start_fault(B.site(d), B.luck_of(j), Bool.not(B.placed(d)) || B.dock_short(B.site(d), B.luck_of(j))), fault_is(B.placed(d), j, {==}))

# Any larger limit gives the same docks.
def same_docks(+x: Nat, +ps: +List<B.Tile>, +os: +List<B.Row>, +ok: M.Yes(B.apart(ps))) -> {C.replay(x, ps, os) == B.docked(True{}, ps, os) : B.Net}:
  C.replay_exact(x, ps, os, docked_ok(True{}, ps, os, ok))

# From 16 * (1 + n) steps on, the docks don't depend on the limit.
def small_limit(+x: Nat, +ps: +List<B.Tile>, +os: +List<B.Row>, +ok: M.Yes(B.apart(ps))) ->
    {B.lay(ps, 0n, ps, B.rings(ps, 0n, ps, os), Nat.add(Nat.mul(16n, 1n+B.tlen(ps)), x), B.Net{B.hauls(ps), B.idle(ps), False{}}) ==
      B.lay(ps, 0n, ps, B.rings(ps, 0n, ps, os), Nat.mul(16n, 1n+B.tlen(ps)), B.Net{B.hauls(ps), B.idle(ps), False{}}) : B.Net}:
  +n = {Nat.mul(16n, 1n+B.tlen(ps)) : Nat}
  C.lay_more(ps, 0n, ps, B.rings(ps, 0n, ps, os), n, x, B.Net{B.hauls(ps), B.idle(ps), False{}}, enough_steps(n, ps, os, ok, Rep.le_refl(n)))

def serves_delivers(q: Rate.Request, +x: B.Live, +n: Nat, w: L.serves(x, q, n)) -> L.delivers(x, q, n):
  match q:
    case Rate.Request{wanted, coal, sand}:
      (a, b) = w
      a

def or_true(a: Bool) -> M.Yes(a || True{}):
  match a:
    case True{}:
      {==}
    case False{}:
      {==}

def whole_by(short: Bool, +q: Rate.Request, +d: B.Design, +n: Nat, +l: B.Luck, +e: {B.dock_short(B.site(d), l) == short : Bool},
  pos: M.Yes(Nat.is_lt(0n, Rate.num(T.wanted_of(q)))), w: L.delivers(B.init(B.Job{d, M.Nominal{}, l}), q, n)) -> M.No(short):
  match short:
    case False{}:
      {==}
    case True{}:
      Empty.absurd(M.No(True{}), stopped_fails(B.init(B.Job{d, M.Nominal{}, l}), q, n,
        Equal.trans(Bool, stopped(B.init(B.Job{d, M.Nominal{}, l})), Bool.not(B.placed(d)) || B.dock_short(B.site(d), l), True{},
          start_fault(B.site(d), l, Bool.not(B.placed(d)) || B.dock_short(B.site(d), l)),
          (%Equal.sym(Bool, B.dock_short(B.site(d), l), True{}, e) : M.Yes(Bool.not(B.placed(d)) || _); or_true(Bool.not(B.placed(d))))), pos, w))

# For the law: a design that works was never cut short. This reads the law alone, not the bound on the replay.
def works_whole(+q: Rate.Request, +d: B.Design, +n: Nat, +l: B.Luck, pos: M.Yes(Nat.is_lt(0n, Rate.num(T.wanted_of(q)))), w: L.works(q, d, n)) -> M.No(B.dock_short(B.site(d), l)):
  (ok, more) = w
  (own, any) = more
  whole_by(B.dock_short(B.site(d), l), q, d, n, l, {==}, pos, serves_delivers(q, B.init(B.Job{d, M.Nominal{}, l}), n,
    B.fst_of(L.serves(B.init(B.Job{d, M.Nominal{}, l}), q, n), L.busy(B.init(B.Job{d, M.Float{}, l}), q, n), own(l))))
