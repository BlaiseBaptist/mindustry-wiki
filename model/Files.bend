import Base
import ./Arith.bend as A
import ./BlockFile.bend as Msch
import ./BlockPlace.bend as S
import ./Blocks.bend as B
import ./Final.bend as F
import ./Game.bend as Game
import ./Law.bend as L
import ./Ports.bend as P
import ./Rate.bend as R
import ./Supply.bend as Supply
import ./Yield.bend as Y
import ./Zlib.bend as Z
import ../Objective.bend as Obj

# The verdict of Final.bend, about blueprint files instead of designs.
#
# A .msch file holds blocks, positions, rotations, settings and links, and no
# more. It does not say which edge blocks are inlets or outlets, which items
# arrive there at which rates, which nodes the player joins to the grid, or how
# many copies to paste. All of that is chosen by the player, so it stands beside
# the bytes here: in the answer, where it is part of what is handed over, and in
# every rival, where it may be anything.
#
# What a file is worth is what a player gets from it. BlockPlace.built says what
# a paste builds, and the file counts if that, with the player's ports and grid,
# meets the rule. The rule is any one that Final.bend takes.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

# A file and what the player does with it. Each copy gets the same ports.
type Entry is Data:
  Entry{bytes: +List<U32>, inlets: +List<P.Inlet>, outlets: +List<P.Outlet>, grid: +List<Game.Link>, copies: Nat}

def copies(e: Entry) -> Nat:
  match e:
    case Entry{bytes, ins, os, gs, n}:
      n

def bytes(e: Entry) -> +List<U32>:
  match e:
    case Entry{xs, ins, os, gs, n}:
      xs

# The entry's file reads as the layout l, and what a paste of l builds serves q
# in the entry's copies. The bytes may be any list, the layout may overlap, lie
# anywhere and have any size, and the ports, the grid and the copies are free.
def Counts(-Works: F.Rule(), +q: R.Request, e: Entry, +l: B.Layout) -> Type:
  match e:
    case Entry{+xs, +ins, +os, +gs, +n}:
      {Msch.decode(xs) == Some{l} : Msch.Print()} &
        (Yes(Nat.is_lt(0n, n)) & Works(q, S.pasted(l, ins, os, gs), n))

# How a file is measured. Own: by the box and the cost of the tiles in the file,
# skipped ones too. Built: by what a paste of it builds, which is never more, so
# a limit on that is the stronger one.
type Measure is Data:
  Own{}
  Built{}

def area(m: Measure, +l: B.Layout) -> Nat:
  match m:
    case Own{}:
      S.area(l)
    case Built{}:
      S.area(S.built(l))

def cost(m: Measure, +l: B.Layout) -> Nat:
  match m:
    case Own{}:
      S.cost(l)
    case Built{}:
      S.cost(S.built(l))

# The verdict about files
# -----------------------

# No file that counts, in any number of copies, scores lower than p, or the
# same with fewer copies.
def Floor(+m: Measure, -Works: F.Rule(), +q: R.Request, +p: F.Plan) -> Type:
  @e:Entry -> @l:B.Layout -> Counts(Works, q, e, l) -> F.Beats(p, F.Plan{area(m, l), copies(e)})

# An answer: it counts just as a rival does, a paste of it builds exactly the
# layout it holds, and it is a list of bytes.
def Good(-Works: F.Rule(), +q: R.Request, +e: Entry, +l: B.Layout) -> Type:
  Counts(Works, q, e, l) & ({S.built(l) == l : B.Layout} & Yes(Z.bytes(bytes(e), True{})))

# This file, with these ports and copies: no file has a better score, or as good
# a score with fewer copies.
def Certain(+m: Measure, -Works: F.Rule(), +q: R.Request) -> Type:
  &e:Entry -> &l:B.Layout -> Good(Works, q, e, l) & Floor(m, Works, q, F.Plan{area(m, l), copies(e)})

# This file serves q, no file scores lower than low, and low scores lower than
# this file (Final.wins_false).
def Gap(+m: Measure, -Works: F.Rule(), +q: R.Request) -> Type:
  &e:Entry -> &l:B.Layout -> &low:F.Plan ->
    Good(Works, q, e, l) & (Floor(m, Works, q, low) & {F.wins(F.Plan{area(m, l), copies(e)}, low) == False{} : Bool})

# No file to hand over, and none scores lower than low.
def Unknown(+m: Measure, -Works: F.Rule(), +q: R.Request) -> Type:
  &low:F.Plan -> Floor(m, Works, q, low)

# No file serves q.
def Unserved(-Works: F.Rule(), +q: R.Request) -> Type:
  @e:Entry -> @l:B.Layout -> Counts(Works, q, e, l) -> Empty

# q wants nothing: no file and no copies, and no file scores lower than that 0.
def Blank(+m: Measure, -Works: F.Rule(), +q: R.Request) -> Type:
  L.answers(q, L.Blank{}) & Floor(m, Works, q, F.Plan{0n, 0n})

# The cases of Final.Verdict.
def Verdict(+m: Measure, -Works: F.Rule(), +q: R.Request) -> Type:
  Certain(m, Works, q) | (Gap(m, Works, q) | (Unknown(m, Works, q) | (Unserved(Works, q) | Blank(m, Works, q))))

# The two texts for area and cost agree
# -------------------------------------

def same_box(b: B.Bounds) -> {F.area_of(b) == S.box_area(b) : Nat}:
  match b:
    case B.Bounds{left, bottom, right, top}:
      {==}

def same_costs(ts: +List<B.Tile>) -> {F.cost_sum(ts) == S.cost_sum(ts) : Nat}:
  match ts:
    case Nil{}:
      {==}
    case Con{B.Tile{+b, x, y, rot, item, to, links}, +r}:
      %Equal.sym(Nat, F.cost_sum(r), S.cost_sum(r), same_costs(r)) :
        {Nat.add(B.cost(b), _) == Nat.add(B.cost(b), S.cost_sum(r)) : Nat}
      {==}

def design_area(d: B.Design) -> {F.area(d) == S.area(S.layout(d)) : Nat}:
  match d:
    case B.Design{B.Layout{w, h, +ts}, ins, os, gs}:
      same_box(B.bounds(ts))

def design_cost(d: B.Design) -> {F.cost(d) == S.cost(S.layout(d)) : Nat}:
  match d:
    case B.Design{B.Layout{w, h, +ts}, ins, os, gs}:
      same_costs(ts)

# A design a file gives is no larger and no dearer than the file, however the
# file is measured.
def no_larger(m: Measure, +l: B.Layout, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +gs: +List<Game.Link>) ->
    Yes(Nat.is_le(F.area(S.pasted(l, ins, os, gs)), area(m, l))):
  match m:
    case Own{}:
      %Equal.sym(Nat, F.area(S.pasted(l, ins, os, gs)), S.area(S.built(l)), design_area(S.pasted(l, ins, os, gs))) :
        Yes(Nat.is_le(_, S.area(l)))
      S.built_area(l)
    case Built{}:
      A.le_of_eq(F.area(S.pasted(l, ins, os, gs)), S.area(S.built(l)), design_area(S.pasted(l, ins, os, gs)))

def no_dearer(m: Measure, +l: B.Layout, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +gs: +List<Game.Link>) ->
    Yes(Nat.is_le(F.cost(S.pasted(l, ins, os, gs)), cost(m, l))):
  match m:
    case Own{}:
      %Equal.sym(Nat, F.cost(S.pasted(l, ins, os, gs)), S.cost(S.built(l)), design_cost(S.pasted(l, ins, os, gs))) :
        Yes(Nat.is_le(_, S.cost(l)))
      S.built_cost(l)
    case Built{}:
      A.le_of_eq(F.cost(S.pasted(l, ins, os, gs)), S.cost(S.built(l)), design_cost(S.pasted(l, ins, os, gs)))

# From a limit on designs to the same limit on files
# --------------------------------------------------

def floor_one(+m: Measure, -Works: F.Rule(), +q: R.Request, +p: F.Plan, floor: F.Floor(Works, q, p), e: Entry,
    +l: B.Layout, c: Counts(Works, q, e, l)) -> F.Beats(p, F.Plan{area(m, l), copies(e)}):
  match e:
    case Entry{+xs, +ins, +os, +gs, +n}:
      (read, rest) = c
      (pos, works) = rest
      +d = S.pasted(l, ins, os, gs)
      F.beats_trans(p, F.Plan{F.area(d), n}, F.Plan{area(m, l), n}, floor(d, n, pos, works),
        F.bigger(F.area(d), area(m, l), n, no_larger(m, l, ins, os, gs)))

law floor_files:
  for +m: Measure
  for -Works: F.Rule()
  for +q: R.Request
  for +p: F.Plan
  for floor: F.Floor(Works, q, p)
  Floor(m, Works, q, p)

def floor_files(m, Works, q, p, floor):
  e => +l => c => floor_one(m, Works, q, p, floor, e, l, c)

def unserved_one(-Works: F.Rule(), +q: R.Request, none: F.Unserved(Works, q), e: Entry, +l: B.Layout,
    c: Counts(Works, q, e, l)) -> Empty:
  match e:
    case Entry{+xs, +ins, +os, +gs, +n}:
      (read, rest) = c
      (pos, works) = rest
      none(S.pasted(l, ins, os, gs), n, works)

law unserved_files:
  for -Works: F.Rule()
  for +q: R.Request
  for none: F.Unserved(Works, q)
  Unserved(Works, q)

def unserved_files(Works, q, none):
  e => +l => c => unserved_one(Works, q, none, e, l, c)

# The bytes of a design
# ---------------------

# What the winner's layout has to pass, computed: the file format can say it,
# and a paste builds it as it is.
def ready(+l: B.Layout) -> Bool:
  Bool.and(Msch.in_range(l), S.clean(l))

# The file of a design, and beside it what the file doesn't hold.
def entry(d: B.Design, +n: Nat) -> Entry:
  match d:
    case B.Design{l, ins, os, gs}:
      Entry{Msch.encode(l), ins, os, gs, n}

def entry_copies(d: B.Design, +n: Nat) -> {copies(entry(d, n)) == n : Nat}:
  match d:
    case B.Design{l, ins, os, gs}:
      {==}

# The bytes decode to the layout, and a paste of it builds exactly that.
law bytes_back:
  for +l: B.Layout
  for +ok: Yes(ready(l))
  {Msch.decode(Msch.encode(l)) == Some{l} : Msch.Print()} & {S.built(l) == l : B.Layout}

def bytes_back(l, ok):
  (Msch.round(l, F.both_l(Msch.in_range(l), S.clean(l), ok)),
    S.built_same(l, F.both_r(Msch.in_range(l), S.clean(l), ok)))

# So the file of a design that serves q is an answer.
law entry_good:
  for -Works: F.Rule()
  for +q: R.Request
  for +d: B.Design
  for +n: Nat
  for +ok: Yes(ready(S.layout(d)))
  for pos: Yes(Nat.is_lt(0n, n))
  for works: Works(q, d, n)
  Good(Works, q, entry(d, n), S.layout(d))

def entry_good(Works, q, d, n, ok, pos, works):
  match d:
    case B.Design{+l, +ins, +os, +gs}:
      +same = {S.built_same(l, F.both_r(Msch.in_range(l), S.clean(l), ok)) : {S.built(l) == l : B.Layout}}
      ((Msch.round(l, F.both_l(Msch.in_range(l), S.clean(l), ok)), (pos,
          %Equal.sym(B.Layout, S.built(l), l, same) : Works(q, B.Design{_, ins, os, gs}, n)
          works)),
        (same, Msch.encode_bytes(l)))

# It is measured as the design is, either way.
def entry_area(m: Measure, +d: B.Design, +ok: Yes(ready(S.layout(d)))) -> {F.area(d) == area(m, S.layout(d)) : Nat}:
  match m:
    case Own{}:
      design_area(d)
    case Built{}:
      %Equal.sym(B.Layout, S.built(S.layout(d)), S.layout(d),
        S.built_same(S.layout(d), F.both_r(Msch.in_range(S.layout(d)), S.clean(S.layout(d)), ok))) :
        {F.area(d) == S.area(_) : Nat}
      design_area(d)

def entry_plan(+m: Measure, +d: B.Design, +n: Nat, +ok: Yes(ready(S.layout(d)))) ->
    {F.Plan{F.area(d), n} == F.Plan{area(m, S.layout(d)), copies(entry(d, n))} : F.Plan}:
  %entry_area(m, d, ok) : {F.Plan{F.area(d), n} == F.Plan{_, copies(entry(d, n))} : F.Plan}
  %Equal.sym(Nat, copies(entry(d, n)), n, entry_copies(d, n)) : {F.Plan{F.area(d), n} == F.Plan{F.area(d), _} : F.Plan}
  {==}

# From Final's verdict to the one about files
# -------------------------------------------

def certain_of(+m: Measure, -Works: F.Rule(), +q: R.Request, +d: B.Design, +n: Nat, +ok: Yes(ready(S.layout(d))),
    pos: Yes(Nat.is_lt(0n, n)), works: Works(q, d, n), floor: F.Floor(Works, q, F.Plan{F.area(d), n})) ->
    Certain(m, Works, q):
  (entry(d, n), (S.layout(d), (entry_good(Works, q, d, n, ok, pos, works),
    %entry_plan(m, d, n, ok) : Floor(m, Works, q, _)
    floor_files(m, Works, q, F.Plan{F.area(d), n}, floor))))

def gap_of(+m: Measure, -Works: F.Rule(), +q: R.Request, +d: B.Design, +n: Nat, +low: F.Plan,
    +ok: Yes(ready(S.layout(d))), pos: Yes(Nat.is_lt(0n, n)), works: Works(q, d, n), floor: F.Floor(Works, q, low),
    below: {F.wins(F.Plan{F.area(d), n}, low) == False{} : Bool}) -> Gap(m, Works, q):
  (entry(d, n), (S.layout(d), (low, (entry_good(Works, q, d, n, ok, pos, works), (floor_files(m, Works, q, low, floor),
    %entry_plan(m, d, n, ok) : {F.wins(_, low) == False{} : Bool}
    below)))))

# The winner of a verdict passes the check. Nothing is asked where there is none.
def ReadyCertain(-Works: F.Rule(), -q: R.Request, c: F.Certain(Works, q)) -> Data:
  (+d, rest) = c
  Yes(ready(S.layout(d)))

def ReadyGap(-Works: F.Rule(), -q: R.Request, c: F.Gap(Works, q)) -> Data:
  (+d, rest) = c
  Yes(ready(S.layout(d)))

law certain_files:
  for +m: Measure
  for -Works: F.Rule()
  for +q: R.Request
  for c: F.Certain(Works, q)
  for +ok: ReadyCertain(Works, q, c)
  Certain(m, Works, q)

def certain_files(m, Works, q, c, ok):
  (+d, rest) = c
  (+n, rest) = rest
  (pos, rest) = rest
  (works, floor) = rest
  certain_of(m, Works, q, d, n, ok, pos, works, floor)

law gap_files:
  for +m: Measure
  for -Works: F.Rule()
  for +q: R.Request
  for c: F.Gap(Works, q)
  for +ok: ReadyGap(Works, q, c)
  Gap(m, Works, q)

def gap_files(m, Works, q, c, ok):
  (+d, rest) = c
  (+n, rest) = rest
  (+low, rest) = rest
  (pos, rest) = rest
  (works, rest) = rest
  (floor, below) = rest
  gap_of(m, Works, q, d, n, low, ok, pos, works, floor, below)

# Any verdict of Final, with the check decided here and no argument added. A
# winner that fails it leaves its limit on every rival and no file.
def certain_or(+m: Measure, -Works: F.Rule(), b: Bool, +q: R.Request, +d: B.Design, +n: Nat, pos: Yes(Nat.is_lt(0n, n)),
    works: Works(q, d, n), floor: F.Floor(Works, q, F.Plan{F.area(d), n}), +e: {ready(S.layout(d)) == b : Bool}) ->
    Verdict(m, Works, q):
  match b:
    case True{}:
      Inl{certain_of(m, Works, q, d, n, e, pos, works, floor)}
    case False{}:
      Inr{Inr{Inl{(F.Plan{F.area(d), n}, floor_files(m, Works, q, F.Plan{F.area(d), n}, floor))}}}

def gap_or(+m: Measure, -Works: F.Rule(), b: Bool, +q: R.Request, +d: B.Design, +n: Nat, +low: F.Plan,
    pos: Yes(Nat.is_lt(0n, n)), works: Works(q, d, n), floor: F.Floor(Works, q, low),
    below: {F.wins(F.Plan{F.area(d), n}, low) == False{} : Bool}, +e: {ready(S.layout(d)) == b : Bool}) ->
    Verdict(m, Works, q):
  match b:
    case True{}:
      Inr{Inl{gap_of(m, Works, q, d, n, low, e, pos, works, floor, below)}}
    case False{}:
      Inr{Inr{Inl{(low, floor_files(m, Works, q, low, floor))}}}

law from_final:
  for +m: Measure
  for -Works: F.Rule()
  for +q: R.Request
  for v: F.Verdict(Works, q)
  Verdict(m, Works, q)

def from_final(m, Works, q, v):
  match v:
    case Inl{(+d, (+n, (pos, (works, floor))))}:
      certain_or(m, Works, ready(S.layout(d)), q, d, n, pos, works, floor, {==})
    case Inr{Inl{(+d, (+n, (+low, (pos, (works, (floor, below))))))}}:
      gap_or(m, Works, ready(S.layout(d)), q, d, n, low, pos, works, floor, below, {==})
    case Inr{Inr{Inl{(+low, floor)}}}:
      Inr{Inr{Inl{(low, floor_files(m, Works, q, low, floor))}}}
    case Inr{Inr{Inr{Inl{none}}}}:
      Inr{Inr{Inr{Inl{unserved_files(Works, q, none)}}}}
    case Inr{Inr{Inr{Inr{(none, floor)}}}}:
      Inr{Inr{Inr{Inr{(none, floor_files(m, Works, q, F.Plan{0n, 0n}, floor))}}}}

# From Final's arguments
# ----------------------
#
# from_final can't see whether a winner passes the check. The table is where
# that is known: here each of its prints passes it, and then every winner comes
# as a file. The other arguments are those of Final.answer.

# The rule, for a print that can be handed over as a file.
def Filing(-Works: F.Rule()) -> F.Rule():
  q => d => n =>
    +e = d
    Works(q, e, n) & Yes(ready(S.layout(e)))

def judged(+m: Measure, -Works: F.Rule(), b: Bool, +q: R.Request, +d: B.Design, +n: Nat, +low: F.Plan,
    +ok: Yes(ready(S.layout(d))), pos: Yes(Nat.is_lt(0n, n)), works: Works(q, d, n), floor: F.Floor(Works, q, low),
    +e: {F.wins(F.Plan{F.area(d), n}, low) == b : Bool}) -> Verdict(m, Works, q):
  match b:
    case True{}:
      Inl{certain_of(m, Works, q, d, n, ok, pos, works, +r => +c => +pc => x =>
        F.beats_trans(F.Plan{F.area(d), n}, low, F.Plan{F.area(r), c}, F.wins_true(F.Plan{F.area(d), n}, low, e),
          floor(r, c, pc, x)))}
    case False{}:
      Inr{Inl{gap_of(m, Works, q, d, n, low, ok, pos, works, floor, e)}}

def with_print(+m: Measure, -Works: F.Rule(), +q: R.Request, +r: F.Row, +low: F.Plan, pk: Yes(Nat.is_lt(0n, F.needed(q))),
    s: F.Served(Filing(Works), q, r), floor: F.Floor(Works, q, low)) -> Verdict(m, Works, q):
  (+d, rest) = s
  (same, rest) = rest
  (works, ok) = rest
  +n = F.times_used(r, F.needed(q))
  judged(m, Works, F.wins(F.Plan{F.area(d), n}, low), q, d, n, low, ok, F.used_pos(r, F.needed(q), pk), works, floor, {==})

def with_table(+m: Measure, -Works: F.Rule(), +q: R.Request, rows: +List<F.Row>, +low: F.Plan,
    pk: Yes(Nat.is_lt(0n, F.needed(q))), serve: F.Chosen(Filing(Works), q, rows), floor: F.Floor(Works, q, low)) ->
    Verdict(m, Works, q):
  match rows:
    case Nil{}:
      Inr{Inr{Inl{(low, floor_files(m, Works, q, low, floor))}}}
    case Con{+r, +t}:
      +got = F.choose(t, F.needed(q), r)
      with_print(m, Works, q, got, low, pk, serve, floor)

def supplied(~limit: Nat -> Nat,
    ~rises: @m:Nat -> Yes(Nat.is_le(limit(m), limit(1n+m))), +m: Measure, -Works: F.Rule(), b1: Bool, b2: Bool, +a: Nat, +p: Nat,
    +c: R.Rate, +s: R.Rate, rows: +List<F.Row>, strict: F.Stricter(Works), size: F.Size(Works, limit),
    serve: Y.Wants(F.ask(a, p, c, s)) -> Supply.Fits(F.ask(a, p, c, s)) -> F.Chosen(Filing(Works), F.ask(a, p, c, s), rows),
    e1: {R.is_le(R.Rate{1n+a, p}, c) == b1 : Bool}, e2: {R.is_le(R.scale(2n, R.Rate{1n+a, p}), s) == b2 : Bool}) ->
    Verdict(m, Works, F.ask(a, p, c, s)):
  match b1 b2:
    case True{} True{}:
      with_table(m, Works, F.ask(a, p, c, s), rows, F.lowest(~limit, F.needed(F.ask(a, p, c, s))),
        F.ceil_pos(Nat.mul(1n+a, 40n), F.tick(p), {==}), serve({==}, (e1, e2)),
        F.floor_holds(~limit, ~rises, Works, a, p, c, s, strict, size))
    case False{} _:
      Inr{Inr{Inr{Inl{unserved_files(Works, F.ask(a, p, c, s), F.starved(Works, strict, F.ask(a, p, c, s), Inl{e1}))}}}}
    case True{} False{}:
      Inr{Inr{Inr{Inl{unserved_files(Works, F.ask(a, p, c, s), F.starved(Works, strict, F.ask(a, p, c, s), Inr{e2}))}}}}

# For every request: the verdict about files. Certain and Gap hand over bytes.
law answer:
  for ~limit: Nat -> Nat
  for ~rises: @m:Nat -> Yes(Nat.is_le(limit(m), limit(1n+m)))
  for +m: Measure
  for -Works: F.Rule()
  for strict: F.Stricter(Works)
  for size: F.Size(Works, limit)
  for +q: R.Request
  for rows: +List<F.Row>
  for serve: Y.Wants(q) -> Supply.Fits(q) -> F.Chosen(Filing(Works), q, rows)
  Verdict(m, Works, q)

def answer(limit, rises, m, Works, strict, size, q, rows, serve):
  match q:
    case R.Request{R.Rate{0n, +p}, +c, +s}:
      +q = {R.Request{R.Rate{0n, p}, c, s} : R.Request}
      from_final(m, Works, q, Inr{Inr{Inr{Inr{F.blank(Works, q, {==})}}}})
    case R.Request{R.Rate{1n++a, +p}, +c, +s}:
      supplied(~limit, ~rises, m, Works, R.is_le(R.Rate{1n+a, p}, c), R.is_le(R.scale(2n, R.Rate{1n+a, p}), s),
        a, p, c, s, rows, strict, size, serve, {==}, {==})

# Final.certain_for: if q needs K smelters and the chosen print is known to be
# best at K, its file is certain for q.
law certain_for:
  for ~limit: Nat -> Nat
  for ~rises: @m:Nat -> Yes(Nat.is_le(limit(m), limit(1n+m)))
  for +m: Measure
  for -Works: F.Rule()
  for strict: F.Stricter(Works)
  for size: F.Size(Works, limit)
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +best: F.Row
  for +rows: +List<F.Row>
  for +K: Nat
  for +need: {F.needed(F.ask(a, p, c, s)) == K : Nat}
  for +e: Yes(F.wins(F.offer(F.choose(rows, K, best), K), F.lowest(~limit, K)))
  for serve: F.Served(Filing(Works), F.ask(a, p, c, s), F.choose(rows, K, best))
  Certain(m, Works, F.ask(a, p, c, s))

def certain_go(+m: Measure, -Works: F.Rule(), +q: R.Request, +r: F.Row, +low: F.Plan, pk: Yes(Nat.is_lt(0n, F.needed(q))),
    s: F.Served(Filing(Works), q, r), floor: F.Floor(Works, q, low), +e: Yes(F.wins(F.offer(r, F.needed(q)), low))) ->
    Certain(m, Works, q):
  (+d, rest) = s
  (+same, rest) = rest
  (works, ok) = rest
  +n = F.times_used(r, F.needed(q))
  certain_of(m, Works, q, d, n, ok, F.used_pos(r, F.needed(q), pk), works, +x => +c => +pc => y =>
    F.beats_trans(F.Plan{F.area(d), n}, low, F.Plan{F.area(x), c},
      (%Equal.sym(Nat, F.area(d), F.tiles(r), same) : F.Beats(F.Plan{_, n}, low)
       F.wins_true(F.offer(r, F.needed(q)), low, e)), floor(x, c, pc, y)))

def certain_for(limit, rises, m, Works, strict, size, a, p, c, s, best, rows, K, need, e, serve):
  certain_go(m, Works, F.ask(a, p, c, s), F.choose(rows, K, best), F.lowest(~limit, F.needed(F.ask(a, p, c, s))),
    F.ceil_pos(Nat.mul(1n+a, 40n), F.tick(p), {==}), serve,
    F.floor_holds(~limit, ~rises, Works, a, p, c, s, strict, size),
    (%Equal.sym(Nat, F.needed(F.ask(a, p, c, s)), K, need) :
        Yes(F.wins(F.offer(F.choose(rows, K, best), _), F.lowest(~limit, _)))
     e))

# THE MAIN THEOREM, for files. For every request, against every file with any
# ports, grid links and copies whose paste meets Law.works. The one argument:
# each print of the table meets Law.works, for a request whose coal and sand
# suffice, and passes the check above.
law best:
  for +m: Measure
  for +q: R.Request
  for serve: Y.Wants(q) -> Supply.Fits(q) -> F.Serves(Filing(F.loose), q, F.prints())
  Verdict(m, F.loose, q)

def best(m, q, serve):
  answer(~F.tight, ~F.tight_rises, m, F.loose, F.loose_strict(), F.tight_size(), q, F.prints(),
    want => fit => F.chosen_of(Filing(F.loose), q, F.prints(), serve(want, fit)))

# One smelter and two are certain.
law best_one:
  for +m: Measure
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 1n : Nat}
  for serve: F.Served(Filing(F.loose), F.ask(a, p, c, s), F.row(1n, 8n))
  Certain(m, F.loose, F.ask(a, p, c, s))

def best_one(m, a, p, c, s, need, serve):
  certain_for(~F.tight, ~F.tight_rises, m, F.loose, F.loose_strict(), F.tight_size(), a, p, c, s, F.row(1n, 8n), Nil{}, 1n, need,
    {==}, serve)

law best_two:
  for +m: Measure
  for +a: Nat
  for +p: Nat
  for +c: R.Rate
  for +s: R.Rate
  for +need: {F.needed(F.ask(a, p, c, s)) == 2n : Nat}
  for serve: F.Served(Filing(F.loose), F.ask(a, p, c, s), F.row(2n, 12n))
  Certain(m, F.loose, F.ask(a, p, c, s))

def best_two(m, a, p, c, s, need, serve):
  certain_for(~F.tight, ~F.tight_rises, m, F.loose, F.loose_strict(), F.tight_size(), a, p, c, s, F.row(2n, 12n), Nil{}, 2n, need,
    {==}, serve)

# Cost
# ----

# In as many copies, a print no larger and no dearer is no worse.
def cheaper_go(+a: Nat, +b: Nat, +n: Nat, +x: Nat, +y: Nat, dear: Yes(Nat.is_le(x, y)),
    h: F.Beats(F.Plan{a, n}, F.Plan{b, n})) -> Obj.no_worse(a, n, x, b, n, y):
  match h:
    case Inl{lt}:
      Inl{lt}
    case Inr{(eq, few)}:
      Inr{(eq, Inr{({==}, dear)})}

def costed_one(+m: Measure, -Works: F.Rule(), +q: R.Request, +a: Nat, +n: Nat, +c: Nat,
    best: @d:B.Design -> @k:Nat -> Yes(Nat.is_lt(0n, k)) -> Works(q, d, k) ->
      Obj.no_worse(a, n, c, F.area(d), k, Nat.mul(k, F.cost(d))),
    e: Entry, +l: B.Layout, x: Counts(Works, q, e, l)) ->
    Obj.no_worse(a, n, c, area(m, l), copies(e), Nat.mul(copies(e), cost(m, l))):
  match e:
    case Entry{+xs, +ins, +os, +gs, +k}:
      (read, rest) = x
      (pos, works) = rest
      +d = S.pasted(l, ins, os, gs)
      Obj.trans(a, n, c, F.area(d), k, Nat.mul(k, F.cost(d)), area(m, l), k, Nat.mul(k, cost(m, l)), best(d, k, pos, works),
        cheaper_go(F.area(d), area(m, l), k, Nat.mul(k, F.cost(d)), Nat.mul(k, cost(m, l)),
          A.mul_le_mul_l(k, F.cost(d), cost(m, l), no_dearer(m, l, ins, os, gs)),
          F.bigger(F.area(d), area(m, l), k, no_larger(m, l, ins, os, gs))))

# Final.with_cost for files: with its limit on the cost of a print of the
# winning area, the winner is best among all files in score, copies and total
# cost. entry_area and entry_cost give the winner's file the design's numbers.
law with_cost:
  for +m: Measure
  for -Works: F.Rule()
  for +q: R.Request
  for +d: B.Design
  for +n: Nat
  for +pn: Yes(Nat.is_lt(0n, n))
  for floor: F.Floor(Works, q, F.Plan{F.area(d), n})
  for cheap: F.Cheapest(Works, q, F.area(d), n, F.cost(d))
  @e:Entry -> @l:B.Layout -> Counts(Works, q, e, l) ->
    Obj.no_worse(F.area(d), n, Nat.mul(n, F.cost(d)), area(m, l), copies(e), Nat.mul(copies(e), cost(m, l)))

def with_cost(m, Works, q, d, n, pn, floor, cheap):
  e => +l => x => costed_one(m, Works, q, F.area(d), n, Nat.mul(n, F.cost(d)),
    F.with_cost(Works, q, d, n, pn, floor, cheap), e, l, x)

def entry_cost(m: Measure, +d: B.Design, +ok: Yes(ready(S.layout(d)))) -> {F.cost(d) == cost(m, S.layout(d)) : Nat}:
  match m:
    case Own{}:
      design_cost(d)
    case Built{}:
      %Equal.sym(B.Layout, S.built(S.layout(d)), S.layout(d),
        S.built_same(S.layout(d), F.both_r(Msch.in_range(S.layout(d)), S.clean(S.layout(d)), ok))) :
        {F.cost(d) == S.cost(_) : Nat}
      design_cost(d)
