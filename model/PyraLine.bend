import Base
import ./Blocks.bend as B
import ./GenBlocks.bend as G
import ./Machine.bend as M

# A belt whose items are all of one kind and which hands them to something that
# isn't a belt: what a visit of the update loop does to it, for any print.

# The places of the items, front first. They are all of one kind.
type Pos is Data:
  P0{}
  P1{p: U32}
  P2{p: U32, q: U32}
  P3{p: U32, q: U32, r: U32}

def load(+i: Nat, b: Pos) -> G.Load:
  match b:
    case P0{}:
      G.Empty{}
    case P1{p}:
      G.One{i, p}
    case P2{p, q}:
      G.Two{i, p, i, q}
    case P3{p, q, r}:
      G.Three{i, p, i, q, i, r}

def count(b: Pos) -> Nat:
  match b:
    case P0{}:
      0n
    case P1{p}:
      1n
    case P2{p, q}:
      2n
    case P3{p, q, r}:
      3n

def push(b: Pos) -> Pos:
  match b:
    case P0{}:
      P1{0}
    case P1{p}:
      P2{p, 0}
    case P2{p, q}:
      P3{p, q, 0}
    case P3{p, q, r}:
      P3{p, q, r}

# ---- A visit ----

# The belt after a visit, and whether an item left.
type Slid is Data:
  Slid{pos: Pos, low: U32, gone: Bool}

def head(b: Pos, speed: U32) -> U32:
  match b:
    case P0{}:
      0
    case P1{p}:
      M.lead(p, speed, M.one())
    case P2{p, q}:
      M.lead(p, speed, M.one())
    case P3{p, q, r}:
      M.lead(p, speed, M.one())

# The front item is at the end of the belt when it has moved.
def at_end(b: Pos, speed: U32) -> Bool:
  U32.is_le(M.one(), head(b, speed))

# The next item, one visit later: it isn't there yet.
def second(b: Pos, speed: U32) -> U32:
  match b:
    case P0{}:
      0
    case P1{p}:
      0
    case P2{p, q}:
      M.lead(q, speed, M.one())
    case P3{p, q, r}:
      M.lead(q, speed, M.one())

def two(+p: U32, +q: U32) -> Slid:
  Slid{P2{p, q}, M.lower(p, q), False{}}

def three(+p: U32, +q: U32, +r: U32) -> Slid:
  Slid{P3{p, q, r}, M.lower(M.lower(p, q), r), False{}}

def one(+q: U32) -> Slid:
  Slid{P1{q}, q, True{}}

def duo(+q: U32, +r: U32) -> Slid:
  Slid{P2{q, r}, M.lower(q, r), True{}}

# The front item stays on the belt.
def stay(b: Pos, +speed: U32) -> Slid:
  match b:
    case P0{}:
      Slid{P0{}, M.one(), False{}}
    case P1{p}:
      +p1 = M.lead(p, speed, M.one())
      Slid{P1{p1}, p1, False{}}
    case P2{p, q}:
      +p1 = M.lead(p, speed, M.one())
      two(p1, M.follow(q, p1, speed, M.one()))
    case P3{p, q, r}:
      +p1 = M.lead(p, speed, M.one())
      +q1 = M.follow(q, p1, speed, M.one())
      three(p1, q1, M.follow(r, q1, speed, M.one()))

# The front item leaves.
def pass(b: Pos, +speed: U32) -> Slid:
  match b:
    case P0{}:
      Slid{P0{}, M.one(), False{}}
    case P1{p}:
      Slid{P0{}, M.one(), True{}}
    case P2{p, q}:
      one(M.lead(q, speed, M.one()))
    case P3{p, q, r}:
      +q1 = M.lead(q, speed, M.one())
      duo(q1, M.follow(r, q1, speed, M.one()))


# ---- The model's visit ----

def cell_of(+i: Nat, s: Slid) -> G.Cell:
  match s:
    case Slid{b, low, gone}:
      G.Belt{load(i, b), low, 0n}

# The front item is offered to the block in front.
def offer(+i: Nat, +parts: +List<G.Part>, +t: B.Tick, ln: B.Lane, +w: G.Work) -> Maybe<&2, G.Work>:
  match ln:
    case B.Lane{me, front, rot}:
      G.give(parts, t, front, rot, B.From{me, True{}, False{}, False{}, False{}, False{}}, i, w)

def is_given(x: Maybe<&2, G.Work>) -> Bool:
  match x:
    case None{}:
      False{}
    case Some{v}:
      True{}

def none_of(x: Maybe<&2, G.Work>, h: M.Yes(Bool.not(is_given(x)))) -> {x == None{} : Maybe<&2, G.Work>}:
  match x:
    case None{}:
      {==}
    case Some{+v}:
      Empty.absurd({Some{v} == None{} : Maybe<&2, G.Work>}, M.clash(h))

def exits_no(+i: Nat, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, c: Bool, +h: M.Yes(Bool.not(c) || Bool.not(is_given(offer(i, parts, t, ln, w))))) ->
    {G.exits(c, parts, t, ln, i, w) == None{} : Maybe<&2, G.Work>}:
  match ln c:
    case l False{}:
      {==}
    case B.Lane{+me, +front, +rot} True{}:
      none_of(G.give(parts, t, front, rot, B.From{me, True{}, False{}, False{}, False{}, False{}}, i, w), h)

def exits_yes(+i: Nat, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +v: G.Work, c: Bool, +h: M.Yes(c), +e: {offer(i, parts, t, ln, w) == Some{v} : Maybe<&2, G.Work>}) ->
    {G.exits(c, parts, t, ln, i, w) == Some{v} : Maybe<&2, G.Work>}:
  match ln c:
    case +l False{}:
      Empty.absurd({G.exits(False{}, parts, t, l, i, w) == Some{v} : Maybe<&2, G.Work>}, M.clash(h))
    case B.Lane{+me, +front, +rot} True{}:
      e

def some(b: Pos) -> Bool:
  match b:
    case P0{}:
      False{}
    case b:
      True{}

# The front item isn't at the end, or nobody takes it.
def roll_stay(b: Pos, +i: Nat, +nap: Nat, +speed: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +n: M.Yes(some(b)),
  +h: M.Yes(Bool.not(at_end(b, speed)) || Bool.not(is_given(offer(i, parts, t, ln, w))))) ->
    {G.roll(load(i, b), nap, speed, M.one(), parts, t, ln, w) == G.Moved{cell_of(i, stay(b, speed)), w} : G.Moved}:
  match b:
    case P0{}:
      Empty.absurd({G.roll(load(i, P0{}), nap, speed, M.one(), parts, t, ln, w) == G.Moved{cell_of(i, stay(P0{}, speed)), w} : G.Moved}, M.clash(n))
    case P1{+p}:
      +p1 = {M.lead(p, speed, M.one()) : U32}
      %Equal.sym(Maybe<&2, G.Work>, G.exits(U32.is_le(M.one(), p1), parts, t, ln, i, w), None{}, exits_no(i, parts, t, ln, w, U32.is_le(M.one(), p1), h)) :
        {G.one.go(_, i, p1, w) == G.Moved{G.Belt{G.One{i, p1}, p1, 0n}, w} : G.Moved}
      {==}
    case P2{+p, +q}:
      +p1 = {M.lead(p, speed, M.one()) : U32}
      +q1 = {M.follow(q, p1, speed, M.one()) : U32}
      %Equal.sym(Maybe<&2, G.Work>, G.exits(U32.is_le(M.one(), p1), parts, t, ln, i, w), None{}, exits_no(i, parts, t, ln, w, U32.is_le(M.one(), p1), h)) :
        {G.two.go(_, i, p1, i, q, speed, M.one(), parts, t, ln, w) == G.Moved{G.Belt{G.Two{i, p1, i, q1}, M.lower(p1, q1), 0n}, w} : G.Moved}
      {==}
    case P3{+p, +q, +r}:
      +p1 = {M.lead(p, speed, M.one()) : U32}
      +q1 = {M.follow(q, p1, speed, M.one()) : U32}
      +r1 = {M.follow(r, q1, speed, M.one()) : U32}
      %Equal.sym(Maybe<&2, G.Work>, G.exits(U32.is_le(M.one(), p1), parts, t, ln, i, w), None{}, exits_no(i, parts, t, ln, w, U32.is_le(M.one(), p1), h)) :
        {G.three.go(_, i, p1, i, q, i, r, speed, M.one(), parts, t, ln, w) == G.Moved{G.Belt{G.Three{i, p1, i, q1, i, r1}, M.lower(M.lower(p1, q1), r1), 0n}, w} : G.Moved}
      {==}

# It leaves, and the next one isn't at the end yet.
def roll_pass(b: Pos, +i: Nat, +nap: Nat, +speed: U32, +parts: +List<G.Part>, +t: B.Tick, +ln: B.Lane, +w: G.Work, +v: G.Work, +n: M.Yes(some(b)),
  +two: M.No(U32.is_le(M.one(), second(b, speed))), +h: M.Yes(at_end(b, speed)), +e: {offer(i, parts, t, ln, w) == Some{v} : Maybe<&2, G.Work>}) ->
    {G.roll(load(i, b), nap, speed, M.one(), parts, t, ln, w) == G.Moved{cell_of(i, pass(b, speed)), v} : G.Moved}:
  match b:
    case P0{}:
      Empty.absurd({G.roll(load(i, P0{}), nap, speed, M.one(), parts, t, ln, w) == G.Moved{cell_of(i, pass(P0{}, speed)), v} : G.Moved}, M.clash(n))
    case P1{+p}:
      +p1 = {M.lead(p, speed, M.one()) : U32}
      %Equal.sym(Maybe<&2, G.Work>, G.exits(U32.is_le(M.one(), p1), parts, t, ln, i, w), Some{v}, exits_yes(i, parts, t, ln, w, v, U32.is_le(M.one(), p1), h, e)) :
        {G.one.go(_, i, p1, w) == G.Moved{G.Belt{G.Empty{}, M.one(), 0n}, v} : G.Moved}
      {==}
    case P2{+p, +q}:
      +p1 = {M.lead(p, speed, M.one()) : U32}
      +q1 = {M.lead(q, speed, M.one()) : U32}
      %Equal.sym(Maybe<&2, G.Work>, G.exits(U32.is_le(M.one(), p1), parts, t, ln, i, w), Some{v}, exits_yes(i, parts, t, ln, w, v, U32.is_le(M.one(), p1), h, e)) :
        {G.two.go(_, i, p1, i, q, speed, M.one(), parts, t, ln, w) == G.Moved{G.Belt{G.One{i, q1}, q1, 0n}, v} : G.Moved}
      %Equal.sym(Bool, U32.is_le(M.one(), q1), False{}, two) :
        {G.one.go(G.exits(_, parts, t, ln, i, v), i, q1, v) == G.Moved{G.Belt{G.One{i, q1}, q1, 0n}, v} : G.Moved}
      {==}
    case P3{+p, +q, +r}:
      +p1 = {M.lead(p, speed, M.one()) : U32}
      +q1 = {M.lead(q, speed, M.one()) : U32}
      +r1 = {M.follow(r, q1, speed, M.one()) : U32}
      %Equal.sym(Maybe<&2, G.Work>, G.exits(U32.is_le(M.one(), p1), parts, t, ln, i, w), Some{v}, exits_yes(i, parts, t, ln, w, v, U32.is_le(M.one(), p1), h, e)) :
        {G.three.go(_, i, p1, i, q, i, r, speed, M.one(), parts, t, ln, w) == G.Moved{G.Belt{G.Two{i, q1, i, r1}, M.lower(q1, r1), 0n}, v} : G.Moved}
      %Equal.sym(Bool, U32.is_le(M.one(), q1), False{}, two) :
        {G.two.go(G.exits(_, parts, t, ln, i, v), i, q1, i, r, speed, M.one(), parts, t, ln, v) == G.Moved{G.Belt{G.Two{i, q1, i, r1}, M.lower(q1, r1), 0n}, v} : G.Moved}
      {==}

# ---- An item from behind ----

def takes(b: Pos, low: U32) -> Bool:
  Nat.is_lt(count(b), 3n) && U32.is_le(M.gap(), low)

def taken_or(c: Bool, x: G.Cell) -> Maybe<&2, G.Cell>:
  match c:
    case False{}:
      None{}
    case True{}:
      Some{x}

# What a belt says to an item of its kind that comes from straight behind.
def enter.at(b: Pos, +i: Nat, +low: U32, o: Bool) ->
    {G.belt_in(o && True{}, load(i, b), i, 0, low) == taken_or(Nat.is_lt(count(b), 3n) && o, G.Belt{load(i, push(b)), low, 0n}) : Maybe<&2, G.Cell>}:
  match b o:
    case P0{} True{}:
      {==}
    case P0{} False{}:
      {==}
    case P1{p} True{}:
      {==}
    case P1{p} False{}:
      {==}
    case P2{p, q} True{}:
      {==}
    case P2{p, q} False{}:
      {==}
    case P3{p, q, r} True{}:
      {==}
    case P3{p, q, r} False{}:
      {==}

def enter(+b: Pos, +i: Nat, +low: U32) ->
    {G.belt_in(U32.is_le(M.gap(), low) && True{}, load(i, b), i, 0, low) == taken_or(takes(b, low), G.Belt{load(i, push(b)), low, 0n}) : Maybe<&2, G.Cell>}:
  enter.at(b, i, low, U32.is_le(M.gap(), low))
