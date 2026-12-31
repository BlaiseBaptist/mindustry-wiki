import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveBoard.bend as P
import ./FiveGive.bend as Fg
import ./FiveState.bend as F
import ./Game.bend as Game
import ./Machine.bend as M
import ./Order.bend as Or
import ./PhaseEnd.bend as En

# One visit of the phase end P of the print with five smelters, exactly. It holds
# sand and offers one to its neighbours in turn: E, and the gate, which gives to
# H and then to L; the unloader 8 takes none. So E and the gate alternate.
# The long tables were written by a script.

# The neighbours of P in the order that luck gave them. S: the unloader 8, G: the gate.
type Six is Data:
  SEG{}
  SGE{}
  ESG{}
  EGS{}
  GSE{}
  GES{}

type Side is Data:
  S{}
  E{}
  G{}

def way_of(x: Side) -> B.Way:
  match x:
    case S{}:
      B.Way{8n, Game.South{}}
    case E{}:
      B.Way{9n, Game.East{}}
    case G{}:
      B.Way{11n, Game.West{}}

def sides(r: Six) -> +List<Side>:
  match r:
    case SEG{}:
      [S{}, E{}, G{}]
    case SGE{}:
      [S{}, G{}, E{}]
    case ESG{}:
      [E{}, S{}, G{}]
    case EGS{}:
      [E{}, G{}, S{}]
    case GSE{}:
      [G{}, S{}, E{}]
    case GES{}:
      [G{}, E{}, S{}]

def ways(xs: +List<Side>) -> +List<B.Way>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{x, r}:
      Con{way_of(x), ways(r)}

def six_of(cs: +List<Nat>) -> Six:
  match cs:
    case Nil{}:
      SEG{}
    case Con{0n, Nil{}}:
      SEG{}
    case Con{0n, Con{0n, r}}:
      SEG{}
    case Con{0n, Con{1n+j, r}}:
      SGE{}
    case Con{1n, Nil{}}:
      ESG{}
    case Con{1n, Con{0n, r}}:
      ESG{}
    case Con{1n, Con{1n+j, r}}:
      EGS{}
    case Con{2n+k, Nil{}}:
      GSE{}
    case Con{2n+k, Con{0n, r}}:
      GSE{}
    case Con{2n+k, Con{1n+j, r}}:
      GES{}

def none_left(cs: +List<Nat>) -> {B.permute(cs, Nil{}) == Nil{} : +List<B.Way>}:
  match cs:
    case Nil{}:
      {==}
    case Con{+c, r}:
      none_left(r)

def last(cs: +List<Nat>, +w: B.Way) -> {B.permute(cs, [w]) == [w] : +List<B.Way>}:
  match cs:
    case Nil{}:
      {==}
    case Con{+c, r}:
      Equal.cong(+List<B.Way>, +List<B.Way>, x => Con{w, x}, B.permute(r, Nil{}), Nil{}, none_left(r))

law order_is:
  for cs: +List<Nat>
  {B.permute(cs, P.base_p()) == ways(sides(six_of(cs))) : +List<B.Way>}

def order_is(cs):
  match cs:
    case Nil{}:
      {==}
    case Con{0n, Nil{}}:
      {==}
    case Con{0n, Con{0n, +r}}:
      Equal.cong(+List<B.Way>, +List<B.Way>, x => Con{B.Way{8n, Game.South{}}, Con{B.Way{9n, Game.East{}}, x}}, B.permute(r, [B.Way{11n, Game.West{}}]), [B.Way{11n, Game.West{}}], last(r, B.Way{11n, Game.West{}}))
    case Con{0n, Con{1n+j, +r}}:
      Equal.cong(+List<B.Way>, +List<B.Way>, x => Con{B.Way{8n, Game.South{}}, Con{B.Way{11n, Game.West{}}, x}}, B.permute(r, [B.Way{9n, Game.East{}}]), [B.Way{9n, Game.East{}}], last(r, B.Way{9n, Game.East{}}))
    case Con{1n, Nil{}}:
      {==}
    case Con{1n, Con{0n, +r}}:
      Equal.cong(+List<B.Way>, +List<B.Way>, x => Con{B.Way{9n, Game.East{}}, Con{B.Way{8n, Game.South{}}, x}}, B.permute(r, [B.Way{11n, Game.West{}}]), [B.Way{11n, Game.West{}}], last(r, B.Way{11n, Game.West{}}))
    case Con{1n, Con{1n+j, +r}}:
      Equal.cong(+List<B.Way>, +List<B.Way>, x => Con{B.Way{9n, Game.East{}}, Con{B.Way{11n, Game.West{}}, x}}, B.permute(r, [B.Way{8n, Game.South{}}]), [B.Way{8n, Game.South{}}], last(r, B.Way{8n, Game.South{}}))
    case Con{2n+k, Nil{}}:
      {==}
    case Con{2n+k, Con{0n, +r}}:
      Equal.cong(+List<B.Way>, +List<B.Way>, x => Con{B.Way{11n, Game.West{}}, Con{B.Way{8n, Game.South{}}, x}}, B.permute(r, [B.Way{9n, Game.East{}}]), [B.Way{9n, Game.East{}}], last(r, B.Way{9n, Game.East{}}))
    case Con{2n+k, Con{1n+j, +r}}:
      Equal.cong(+List<B.Way>, +List<B.Way>, x => Con{B.Way{11n, Game.West{}}, Con{B.Way{9n, Game.East{}}, x}}, B.permute(r, [B.Way{8n, Game.South{}}]), [B.Way{8n, Game.South{}}], last(r, B.Way{8n, Game.South{}}))

# ---- Who takes sand ----

def offer() -> B.Offer:
  B.Offer{True{}, False{}, False{}, B.Sides{True{}, False{}, True{}, True{}}, None{}}

def fits(x: Side, e: Bool, g: Bool) -> Bool:
  match x:
    case S{}:
      False{}
    case E{}:
      e
    case G{}:
      g

def sand_if(ok: Bool) -> Maybe<&2, M.Item>:
  match ok:
    case True{}:
      Some{M.Sand{}}
    case False{}:
      None{}

def plain_or(ok: Bool) -> {B.first3(True{} && (True{} && ok), False{}, False{}) == sand_if(ok) : Maybe<&2, M.Item>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

def gate_open(+z: F.Z) -> Bool:
  Fg.room(En.Sand{}, F.H{}, z) || Fg.room(En.Sand{}, F.L{}, z)

def wants_is(x: Side, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z) -> {B.wants(P.parts(t, l), F.cells(b, z), B.plain(12n), offer(), way_of(x)) == sand_if(fits(x, Fg.room(En.Sand{}, F.E{}, z), gate_open(z))) : Maybe<&2, M.Item>}:
  match x:
    case S{}:
      {==}
    case E{}:
      %Fg.sand_east_takes(t, l, b, z) : {B.wants(P.parts(t, l), F.cells(b, z), B.plain(12n), offer(), B.Way{9n, Game.East{}}) == sand_if(_) : Maybe<&2, M.Item>}
      plain_or(Fg.takes(t, l, b, z, 9n, Game.East{}, B.plain(12n), M.Sand{}))
    case G{}:
      %Fg.sand_gate_takes(t, l, b, z) : {B.wants(P.parts(t, l), F.cells(b, z), B.plain(12n), offer(), B.Way{11n, Game.West{}}) == sand_if(_) : Maybe<&2, M.Item>}
      plain_or(Fg.takes(t, l, b, z, 11n, Game.West{}, B.plain(12n), M.Sand{}))

def due_on(now: Bool, x: Side, e: Bool, g: Bool) -> Maybe<&2, M.Item>:
  match now:
    case True{}:
      sand_if(fits(x, e, g))
    case False{}:
      None{}

def due_is(now: Bool, +x: Side, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z) -> {B.due(now, P.parts(t, l), F.cells(b, z), B.plain(12n), offer(), way_of(x)) == due_on(now, x, Fg.room(En.Sand{}, F.E{}, z), gate_open(z)) : Maybe<&2, M.Item>}:
  match now:
    case True{}:
      wants_is(x, t, l, b, z)
    case False{}:
      {==}

# B.seek and B.scan, when e and g say whether E and the gate take sand.
def seek_on(xs: +List<Side>, +k: Nat, +turn: Nat, +late: Bool, +e: Bool, +g: Bool) -> Maybe<&2, B.Found>:
  match xs:
    case Nil{}:
      None{}
    case Con{+x, r}:
      B.found(due_on(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), x, e, g), way_of(x), k, u => seek_on(r, 1n+k, turn, late, e, g))

def seek_is(xs: +List<Side>, +k: Nat, +turn: Nat, +late: Bool, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z) ->
    {B.seek(ways(xs), k, turn, late, P.parts(t, l), F.cells(b, z), B.plain(12n), offer()) == seek_on(xs, k, turn, late, Fg.room(En.Sand{}, F.E{}, z), gate_open(z)) : Maybe<&2, B.Found>}:
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      +now = {Bool.not(Bool.xor(Nat.is_le(turn, k), late)) : Bool}
      %due_is(now, x, t, l, b, z) : {B.seek(ways(Con{x, r}), k, turn, late, P.parts(t, l), F.cells(b, z), B.plain(12n), offer()) == B.found(_, way_of(x), k, u => seek_on(r, 1n+k, turn, late, Fg.room(En.Sand{}, F.E{}, z), gate_open(z))) : Maybe<&2, B.Found>}
      En.found_same(B.due(now, P.parts(t, l), F.cells(b, z), B.plain(12n), offer(), way_of(x)), way_of(x), k, u => B.seek(ways(r), 1n+k, turn, late, P.parts(t, l), F.cells(b, z), B.plain(12n), offer()), u => seek_on(r, 1n+k, turn, late, Fg.room(En.Sand{}, F.E{}, z), gate_open(z)),
        seek_is(r, 1n+k, turn, late, t, l, b, z))

def early_on(got: Maybe<&2, B.Found>, xs: +List<Side>, turn: Nat, +e: Bool, +g: Bool) -> Maybe<&2, B.Found>:
  match got:
    case Some{x}:
      Some{x}
    case None{}:
      seek_on(xs, 0n, turn, False{}, e, g)

def scan_on(+xs: +List<Side>, +turn: Nat, +e: Bool, +g: Bool) -> Maybe<&2, B.Found>:
  early_on(seek_on(xs, 0n, turn, True{}, e, g), xs, turn, e, g)

def early_is(got: Maybe<&2, B.Found>, +xs: +List<Side>, +turn: Nat, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z) ->
    {B.or_early(got, ways(xs), turn, P.parts(t, l), F.cells(b, z), B.plain(12n), offer()) == early_on(got, xs, turn, Fg.room(En.Sand{}, F.E{}, z), gate_open(z)) : Maybe<&2, B.Found>}:
  match got:
    case Some{x}:
      {==}
    case None{}:
      seek_is(xs, 0n, turn, False{}, t, l, b, z)

def scan_is(+xs: +List<Side>, +turn: Nat, +t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z) ->
    {B.scan(ways(xs), turn, P.parts(t, l), F.cells(b, z), B.plain(12n), offer()) == scan_on(xs, turn, Fg.room(En.Sand{}, F.E{}, z), gate_open(z)) : Maybe<&2, B.Found>}:
  %seek_is(xs, 0n, turn, True{}, t, l, b, z) : {B.scan(ways(xs), turn, P.parts(t, l), F.cells(b, z), B.plain(12n), offer()) == early_on(_, xs, turn, Fg.room(En.Sand{}, F.E{}, z), gate_open(z)) : Maybe<&2, B.Found>}
  early_is(B.seek(ways(xs), 0n, turn, True{}, P.parts(t, l), F.cells(b, z), B.plain(12n), offer()), xs, turn, t, l, b, z)

# ---- Whose turn it is ----

# E comes before the gate, from this turn on.
def east_next(r: Six, turn: Nat) -> Bool:
  match r turn:
    case SEG{} 0n:
      True{}
    case SEG{} 1n:
      True{}
    case SEG{} 2n:
      False{}
    case SEG{} 3n+k:
      True{}
    case SGE{} 0n:
      False{}
    case SGE{} 1n:
      False{}
    case SGE{} 2n:
      True{}
    case SGE{} 3n+k:
      False{}
    case ESG{} 0n:
      True{}
    case ESG{} 1n:
      False{}
    case ESG{} 2n:
      False{}
    case ESG{} 3n+k:
      True{}
    case EGS{} 0n:
      True{}
    case EGS{} 1n:
      False{}
    case EGS{} 2n:
      True{}
    case EGS{} 3n+k:
      True{}
    case GSE{} 0n:
      False{}
    case GSE{} 1n:
      True{}
    case GSE{} 2n:
      True{}
    case GSE{} 3n+k:
      False{}
    case GES{} 0n:
      False{}
    case GES{} 1n:
      True{}
    case GES{} 2n:
      False{}
    case GES{} 3n+k:
      False{}

# What P does with its sand: it keeps it, or it goes to E or to the gate.
type Went is Data:
  Kept{}
  East{}
  Gate{}

def went(some: Bool, first: Bool, e: Bool, g: Bool) -> Went:
  match some first e g:
    case False{} _ _ _:
      Kept{}
    case True{} True{} True{} _:
      East{}
    case True{} True{} False{} True{}:
      Gate{}
    case True{} True{} False{} False{}:
      Kept{}
    case True{} False{} _ True{}:
      Gate{}
    case True{} False{} True{} False{}:
      East{}
    case True{} False{} False{} False{}:
      Kept{}

# The turn after it, and who is next then.
def at_of(r: Six, x: Went) -> Nat:
  match r x:
    case SEG{} Kept{}:
      0n
    case SEG{} East{}:
      2n
    case SEG{} Gate{}:
      3n
    case SGE{} Kept{}:
      0n
    case SGE{} East{}:
      3n
    case SGE{} Gate{}:
      2n
    case ESG{} Kept{}:
      0n
    case ESG{} East{}:
      1n
    case ESG{} Gate{}:
      3n
    case EGS{} Kept{}:
      0n
    case EGS{} East{}:
      1n
    case EGS{} Gate{}:
      2n
    case GSE{} Kept{}:
      0n
    case GSE{} East{}:
      3n
    case GSE{} Gate{}:
      1n
    case GES{} Kept{}:
      0n
    case GES{} East{}:
      2n
    case GES{} Gate{}:
      1n

def turn_after(+r: Six, x: Went, turn: Nat) -> Nat:
  match x:
    case Kept{}:
      turn
    case East{}:
      at_of(r, East{})
    case Gate{}:
      at_of(r, Gate{})

def next_after(x: Went, first: Bool) -> Bool:
  match x:
    case Kept{}:
      first
    case East{}:
      False{}
    case Gate{}:
      True{}

# After E the gate is next, after the gate E.
law turns_round:
  for r: Six
  for x: Went
  for +turn: Nat
  {east_next(r, turn_after(r, x, turn)) == next_after(x, east_next(r, turn)) : Bool}

def turns_round(r, x, turn):
  match r x:
    case SEG{} Kept{}:
      {==}
    case SEG{} East{}:
      {==}
    case SEG{} Gate{}:
      {==}
    case SGE{} Kept{}:
      {==}
    case SGE{} East{}:
      {==}
    case SGE{} Gate{}:
      {==}
    case ESG{} Kept{}:
      {==}
    case ESG{} East{}:
      {==}
    case ESG{} Gate{}:
      {==}
    case EGS{} Kept{}:
      {==}
    case EGS{} East{}:
      {==}
    case EGS{} Gate{}:
      {==}
    case GSE{} Kept{}:
      {==}
    case GSE{} East{}:
      {==}
    case GSE{} Gate{}:
      {==}
    case GES{} Kept{}:
      {==}
    case GES{} East{}:
      {==}
    case GES{} Gate{}:
      {==}

def found_of(r: Six, x: Went) -> Maybe<&2, B.Found>:
  match r x:
    case SEG{} Kept{}:
      None{}
    case SEG{} East{}:
      Some{B.Found{1n, 9n, Game.East{}, M.Sand{}}}
    case SEG{} Gate{}:
      Some{B.Found{2n, 11n, Game.West{}, M.Sand{}}}
    case SGE{} Kept{}:
      None{}
    case SGE{} East{}:
      Some{B.Found{2n, 9n, Game.East{}, M.Sand{}}}
    case SGE{} Gate{}:
      Some{B.Found{1n, 11n, Game.West{}, M.Sand{}}}
    case ESG{} Kept{}:
      None{}
    case ESG{} East{}:
      Some{B.Found{0n, 9n, Game.East{}, M.Sand{}}}
    case ESG{} Gate{}:
      Some{B.Found{2n, 11n, Game.West{}, M.Sand{}}}
    case EGS{} Kept{}:
      None{}
    case EGS{} East{}:
      Some{B.Found{0n, 9n, Game.East{}, M.Sand{}}}
    case EGS{} Gate{}:
      Some{B.Found{1n, 11n, Game.West{}, M.Sand{}}}
    case GSE{} Kept{}:
      None{}
    case GSE{} East{}:
      Some{B.Found{2n, 9n, Game.East{}, M.Sand{}}}
    case GSE{} Gate{}:
      Some{B.Found{0n, 11n, Game.West{}, M.Sand{}}}
    case GES{} Kept{}:
      None{}
    case GES{} East{}:
      Some{B.Found{1n, 9n, Game.East{}, M.Sand{}}}
    case GES{} Gate{}:
      Some{B.Found{0n, 11n, Game.West{}, M.Sand{}}}

def scan_on_is(r: Six, turn: Nat, e: Bool, g: Bool) -> {scan_on(sides(r), turn, e, g) == found_of(r, went(True{}, east_next(r, turn), e, g)) : Maybe<&2, B.Found>}:
  match r turn e g:
    case SEG{} 0n True{} True{}:
      {==}
    case SEG{} 0n True{} False{}:
      {==}
    case SEG{} 0n False{} True{}:
      {==}
    case SEG{} 0n False{} False{}:
      {==}
    case SEG{} 1n True{} True{}:
      {==}
    case SEG{} 1n True{} False{}:
      {==}
    case SEG{} 1n False{} True{}:
      {==}
    case SEG{} 1n False{} False{}:
      {==}
    case SEG{} 2n True{} True{}:
      {==}
    case SEG{} 2n True{} False{}:
      {==}
    case SEG{} 2n False{} True{}:
      {==}
    case SEG{} 2n False{} False{}:
      {==}
    case SEG{} 3n+k True{} True{}:
      {==}
    case SEG{} 3n+k True{} False{}:
      {==}
    case SEG{} 3n+k False{} True{}:
      {==}
    case SEG{} 3n+k False{} False{}:
      {==}
    case SGE{} 0n True{} True{}:
      {==}
    case SGE{} 0n True{} False{}:
      {==}
    case SGE{} 0n False{} True{}:
      {==}
    case SGE{} 0n False{} False{}:
      {==}
    case SGE{} 1n True{} True{}:
      {==}
    case SGE{} 1n True{} False{}:
      {==}
    case SGE{} 1n False{} True{}:
      {==}
    case SGE{} 1n False{} False{}:
      {==}
    case SGE{} 2n True{} True{}:
      {==}
    case SGE{} 2n True{} False{}:
      {==}
    case SGE{} 2n False{} True{}:
      {==}
    case SGE{} 2n False{} False{}:
      {==}
    case SGE{} 3n+k True{} True{}:
      {==}
    case SGE{} 3n+k True{} False{}:
      {==}
    case SGE{} 3n+k False{} True{}:
      {==}
    case SGE{} 3n+k False{} False{}:
      {==}
    case ESG{} 0n True{} True{}:
      {==}
    case ESG{} 0n True{} False{}:
      {==}
    case ESG{} 0n False{} True{}:
      {==}
    case ESG{} 0n False{} False{}:
      {==}
    case ESG{} 1n True{} True{}:
      {==}
    case ESG{} 1n True{} False{}:
      {==}
    case ESG{} 1n False{} True{}:
      {==}
    case ESG{} 1n False{} False{}:
      {==}
    case ESG{} 2n True{} True{}:
      {==}
    case ESG{} 2n True{} False{}:
      {==}
    case ESG{} 2n False{} True{}:
      {==}
    case ESG{} 2n False{} False{}:
      {==}
    case ESG{} 3n+k True{} True{}:
      {==}
    case ESG{} 3n+k True{} False{}:
      {==}
    case ESG{} 3n+k False{} True{}:
      {==}
    case ESG{} 3n+k False{} False{}:
      {==}
    case EGS{} 0n True{} True{}:
      {==}
    case EGS{} 0n True{} False{}:
      {==}
    case EGS{} 0n False{} True{}:
      {==}
    case EGS{} 0n False{} False{}:
      {==}
    case EGS{} 1n True{} True{}:
      {==}
    case EGS{} 1n True{} False{}:
      {==}
    case EGS{} 1n False{} True{}:
      {==}
    case EGS{} 1n False{} False{}:
      {==}
    case EGS{} 2n True{} True{}:
      {==}
    case EGS{} 2n True{} False{}:
      {==}
    case EGS{} 2n False{} True{}:
      {==}
    case EGS{} 2n False{} False{}:
      {==}
    case EGS{} 3n+k True{} True{}:
      {==}
    case EGS{} 3n+k True{} False{}:
      {==}
    case EGS{} 3n+k False{} True{}:
      {==}
    case EGS{} 3n+k False{} False{}:
      {==}
    case GSE{} 0n True{} True{}:
      {==}
    case GSE{} 0n True{} False{}:
      {==}
    case GSE{} 0n False{} True{}:
      {==}
    case GSE{} 0n False{} False{}:
      {==}
    case GSE{} 1n True{} True{}:
      {==}
    case GSE{} 1n True{} False{}:
      {==}
    case GSE{} 1n False{} True{}:
      {==}
    case GSE{} 1n False{} False{}:
      {==}
    case GSE{} 2n True{} True{}:
      {==}
    case GSE{} 2n True{} False{}:
      {==}
    case GSE{} 2n False{} True{}:
      {==}
    case GSE{} 2n False{} False{}:
      {==}
    case GSE{} 3n+k True{} True{}:
      {==}
    case GSE{} 3n+k True{} False{}:
      {==}
    case GSE{} 3n+k False{} True{}:
      {==}
    case GSE{} 3n+k False{} False{}:
      {==}
    case GES{} 0n True{} True{}:
      {==}
    case GES{} 0n True{} False{}:
      {==}
    case GES{} 0n False{} True{}:
      {==}
    case GES{} 0n False{} False{}:
      {==}
    case GES{} 1n True{} True{}:
      {==}
    case GES{} 1n True{} False{}:
      {==}
    case GES{} 1n False{} True{}:
      {==}
    case GES{} 1n False{} False{}:
      {==}
    case GES{} 2n True{} True{}:
      {==}
    case GES{} 2n True{} False{}:
      {==}
    case GES{} 2n False{} True{}:
      {==}
    case GES{} 2n False{} False{}:
      {==}
    case GES{} 3n+k True{} True{}:
      {==}
    case GES{} 3n+k True{} False{}:
      {==}
    case GES{} 3n+k False{} True{}:
      {==}
    case GES{} 3n+k False{} False{}:
      {==}

# ---- Nothing to offer ----

def nothing() -> B.Offer:
  B.Offer{False{}, False{}, False{}, B.Sides{True{}, False{}, True{}, True{}}, None{}}

def wants_not(w: B.Way, +ps: +List<B.Part>, +cs: +List<B.Cell>, +f: B.From) -> {B.wants(ps, cs, f, nothing(), w) == None{} : Maybe<&2, M.Item>}:
  match w:
    case B.Way{+to, d}:
      match d:
        case Game.East{}:
          {==}
        case Game.North{}:
          {==}
        case Game.West{}:
          {==}
        case Game.South{}:
          {==}

def due_not(now: Bool, +w: B.Way, +ps: +List<B.Part>, +cs: +List<B.Cell>, +f: B.From) -> {B.due(now, ps, cs, f, nothing(), w) == None{} : Maybe<&2, M.Item>}:
  match now:
    case True{}:
      wants_not(w, ps, cs, f)
    case False{}:
      {==}

def seek_not(ws: +List<B.Way>, +k: Nat, +turn: Nat, +late: Bool, +ps: +List<B.Part>, +cs: +List<B.Cell>, +f: B.From) -> {B.seek(ws, k, turn, late, ps, cs, f, nothing()) == None{} : Maybe<&2, B.Found>}:
  match ws:
    case Nil{}:
      {==}
    case Con{+w, +r}:
      %Equal.sym(Maybe<&2, M.Item>, B.due(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), ps, cs, f, nothing(), w), None{}, due_not(Bool.not(Bool.xor(Nat.is_le(turn, k), late)), w, ps, cs, f)) :
        {B.found(_, w, k, u => B.seek(r, 1n+k, turn, late, ps, cs, f, nothing())) == None{} : Maybe<&2, B.Found>}
      seek_not(r, 1n+k, turn, late, ps, cs, f)

def scan_nothing(+ws: +List<B.Way>, +turn: Nat, +ps: +List<B.Part>, +cs: +List<B.Cell>, +f: B.From) -> {B.scan(ws, turn, ps, cs, f, nothing()) == None{} : Maybe<&2, B.Found>}:
  %Equal.sym(Maybe<&2, B.Found>, B.seek(ws, 0n, turn, True{}, ps, cs, f, nothing()), None{}, seek_not(ws, 0n, turn, True{}, ps, cs, f)) : {B.or_early(_, ws, turn, ps, cs, f, nothing()) == None{} : Maybe<&2, B.Found>}
  seek_not(ws, 0n, turn, False{}, ps, cs, f)

# ---- The visit ----

def six(+l: B.Luck) -> Six:
  six_of(B.row_at(B.orders_of(l), 12n))

def is_some(n: Nat) -> Bool:
  match n:
    case 0n:
      False{}
    case 1n+k:
      True{}

def eats(x: Went, +z: F.Z) -> F.Z:
  match x:
    case Kept{}:
      z
    case East{}:
      Fg.fed(En.Sand{}, F.E{}, z)
    case Gate{}:
      Fg.either(Fg.room(En.Sand{}, F.H{}, z), Fg.fed(En.Sand{}, F.H{}, z), Fg.fed(En.Sand{}, F.L{}, z))

def less(x: Went, n: Nat) -> Nat:
  match x:
    case Kept{}:
      n
    case o:
      A.pred(n)

def goes(+l: B.Luck, +z: F.Z) -> Went:
  went(is_some(F.k_n(F.z_p(z))), east_next(six(l), F.k_turn(F.z_p(z))), Fg.room(En.Sand{}, F.E{}, z), gate_open(z))

def after(+r: Six, +z: F.Z, +x: Went) -> F.Z:
  F.set_done(Con{12n, F.z_done(z)}, F.set_end(F.Tank{less(x, F.k_n(F.z_p(z))), F.k_take(F.z_p(z)), turn_after(r, x, F.k_turn(F.z_p(z))), True{}}, eats(x, z)))

def pred_sub(n: Nat) -> {Nat.sub(1n+n, 1n) == n : Nat}:
  match n:
    case 0n:
      {==}
    case 1n+k:
      {==}

def cell_of(+n: Nat, +tk: M.Item, +turn: Nat) -> B.Cell:
  B.Stock{n, 0n, 0n, tk, turn, Nil{}, 0n, False{}}

def pack(+n: Nat, +tk: M.Item, +turn: Nat, +v: B.Work, +v1: B.Work, +e: {v == v1 : B.Work}) ->
    {B.settle(12n, B.out_go(Some{B.Sent{turn, M.Sand{}, v}}, 1n+n, 0n, 0n, tk, 0n, Nil{}, 0n, v)) == B.settle(12n, B.Moved{cell_of(n, tk, turn), v1}) : B.Work}:
  %e : {B.settle(12n, B.out_go(Some{B.Sent{turn, M.Sand{}, v}}, 1n+n, 0n, 0n, tk, 0n, Nil{}, 0n, v)) == B.settle(12n, B.Moved{cell_of(n, tk, turn), _}) : B.Work}
  Equal.cong(Nat, B.Work, x => B.settle(12n, B.Moved{cell_of(x, tk, turn), v}), Nat.sub(1n+n, 1n), n, pred_sub(n))

def placed_gate(h: Bool, +b: F.Beat, +z: F.Z, +rest: +List<Nat>, +n: Nat, +turn: Nat) ->
    {B.settle(12n, B.Moved{cell_of(n, F.k_take(F.z_p(z)), turn), F.work_at(b, Fg.either(h, Fg.fed(En.Sand{}, F.H{}, z), Fg.fed(En.Sand{}, F.L{}, z)), rest)}) ==
      F.work_at(b, F.set_done(Con{12n, F.z_done(z)}, F.set_end(F.Tank{n, F.k_take(F.z_p(z)), turn, True{}}, Fg.either(h, Fg.fed(En.Sand{}, F.H{}, z), Fg.fed(En.Sand{}, F.L{}, z)))), rest) : B.Work}:
  match h:
    case True{}:
      {==}
    case False{}:
      {==}

def placed(x: Went, +b: F.Beat, +z: F.Z, +rest: +List<Nat>, +n: Nat, +turn: Nat) ->
    {B.settle(12n, B.Moved{cell_of(n, F.k_take(F.z_p(z)), turn), F.work_at(b, eats(x, z), rest)}) == F.work_at(b, F.set_done(Con{12n, F.z_done(z)}, F.set_end(F.Tank{n, F.k_take(F.z_p(z)), turn, True{}}, eats(x, z))), rest) : B.Work}:
  match x:
    case Kept{}:
      {==}
    case East{}:
      {==}
    case Gate{}:
      placed_gate(Fg.room(En.Sand{}, F.H{}, z), b, z, rest, n, turn)

def emits(+r: Six, +n: Nat, +x: Went, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +tk: M.Item, +turn: Nat) -> B.Work:
  B.settle(12n, B.out_go(B.emit(found_of(r, x), P.parts(t, l), k, B.plain(12n), F.work_at(b, z, rest)), 1n+n, 0n, 0n, tk, turn, Nil{}, 0n, F.work_at(b, z, rest)))

def Ok(x: Went, +e: Bool, +g: Bool) -> Data:
  match x:
    case Kept{}:
      Unit
    case East{}:
      {e == True{} : Bool}
    case Gate{}:
      {g == True{} : Bool}

def ok_of(some: Bool, first: Bool, e: Bool, g: Bool) -> Ok(went(some, first, e, g), e, g):
  match some first e g:
    case True{} True{} True{} True{}:
      {==}
    case True{} True{} True{} False{}:
      {==}
    case True{} True{} False{} True{}:
      {==}
    case True{} True{} False{} False{}:
      Unit{}
    case True{} False{} True{} True{}:
      {==}
    case True{} False{} True{} False{}:
      {==}
    case True{} False{} False{} True{}:
      {==}
    case True{} False{} False{} False{}:
      Unit{}
    case False{} True{} True{} True{}:
      Unit{}
    case False{} True{} True{} False{}:
      Unit{}
    case False{} True{} False{} True{}:
      Unit{}
    case False{} True{} False{} False{}:
      Unit{}
    case False{} False{} True{} True{}:
      Unit{}
    case False{} False{} True{} False{}:
      Unit{}
    case False{} False{} False{} True{}:
      Unit{}
    case False{} False{} False{} False{}:
      Unit{}

def emits_is(r: Six, x: Went, +n: Nat, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +turn: Nat, +ok: Ok(x, Fg.room(En.Sand{}, F.E{}, z), gate_open(z))) ->
    {emits(r, n, x, t, l, b, k, z, rest, F.k_take(F.z_p(z)), turn) == B.settle(12n, B.Moved{cell_of(less(x, 1n+n), F.k_take(F.z_p(z)), turn_after(r, x, turn)), F.work_at(b, eats(x, z), rest)}) : B.Work}:
  match r x:
    case SEG{} Kept{}:
      {==}
    case SEG{} East{}:
      pack(n, F.k_take(F.z_p(z)), 2n, Fg.hands(t, l, k, b, z, rest, 9n, Game.East{}, B.plain(12n), M.Sand{}), F.work_at(b, eats(East{}, z), rest), Fg.sand_east_hands(t, l, b, k, rest, z, ok))
    case SEG{} Gate{}:
      pack(n, F.k_take(F.z_p(z)), 3n, Fg.hands(t, l, k, b, z, rest, 11n, Game.West{}, B.plain(12n), M.Sand{}), F.work_at(b, eats(Gate{}, z), rest), Fg.sand_gate_hands(t, l, b, k, rest, z, ok))
    case SGE{} Kept{}:
      {==}
    case SGE{} East{}:
      pack(n, F.k_take(F.z_p(z)), 3n, Fg.hands(t, l, k, b, z, rest, 9n, Game.East{}, B.plain(12n), M.Sand{}), F.work_at(b, eats(East{}, z), rest), Fg.sand_east_hands(t, l, b, k, rest, z, ok))
    case SGE{} Gate{}:
      pack(n, F.k_take(F.z_p(z)), 2n, Fg.hands(t, l, k, b, z, rest, 11n, Game.West{}, B.plain(12n), M.Sand{}), F.work_at(b, eats(Gate{}, z), rest), Fg.sand_gate_hands(t, l, b, k, rest, z, ok))
    case ESG{} Kept{}:
      {==}
    case ESG{} East{}:
      pack(n, F.k_take(F.z_p(z)), 1n, Fg.hands(t, l, k, b, z, rest, 9n, Game.East{}, B.plain(12n), M.Sand{}), F.work_at(b, eats(East{}, z), rest), Fg.sand_east_hands(t, l, b, k, rest, z, ok))
    case ESG{} Gate{}:
      pack(n, F.k_take(F.z_p(z)), 3n, Fg.hands(t, l, k, b, z, rest, 11n, Game.West{}, B.plain(12n), M.Sand{}), F.work_at(b, eats(Gate{}, z), rest), Fg.sand_gate_hands(t, l, b, k, rest, z, ok))
    case EGS{} Kept{}:
      {==}
    case EGS{} East{}:
      pack(n, F.k_take(F.z_p(z)), 1n, Fg.hands(t, l, k, b, z, rest, 9n, Game.East{}, B.plain(12n), M.Sand{}), F.work_at(b, eats(East{}, z), rest), Fg.sand_east_hands(t, l, b, k, rest, z, ok))
    case EGS{} Gate{}:
      pack(n, F.k_take(F.z_p(z)), 2n, Fg.hands(t, l, k, b, z, rest, 11n, Game.West{}, B.plain(12n), M.Sand{}), F.work_at(b, eats(Gate{}, z), rest), Fg.sand_gate_hands(t, l, b, k, rest, z, ok))
    case GSE{} Kept{}:
      {==}
    case GSE{} East{}:
      pack(n, F.k_take(F.z_p(z)), 3n, Fg.hands(t, l, k, b, z, rest, 9n, Game.East{}, B.plain(12n), M.Sand{}), F.work_at(b, eats(East{}, z), rest), Fg.sand_east_hands(t, l, b, k, rest, z, ok))
    case GSE{} Gate{}:
      pack(n, F.k_take(F.z_p(z)), 1n, Fg.hands(t, l, k, b, z, rest, 11n, Game.West{}, B.plain(12n), M.Sand{}), F.work_at(b, eats(Gate{}, z), rest), Fg.sand_gate_hands(t, l, b, k, rest, z, ok))
    case GES{} Kept{}:
      {==}
    case GES{} East{}:
      pack(n, F.k_take(F.z_p(z)), 2n, Fg.hands(t, l, k, b, z, rest, 9n, Game.East{}, B.plain(12n), M.Sand{}), F.work_at(b, eats(East{}, z), rest), Fg.sand_east_hands(t, l, b, k, rest, z, ok))
    case GES{} Gate{}:
      pack(n, F.k_take(F.z_p(z)), 1n, Fg.hands(t, l, k, b, z, rest, 11n, Game.West{}, B.plain(12n), M.Sand{}), F.work_at(b, eats(Gate{}, z), rest), Fg.sand_gate_hands(t, l, b, k, rest, z, ok))

# P with sand in it.
def some_is(+n: Nat, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +turn: Nat, +tk: M.Item, +x: Went, +ex: {went(True{}, east_next(six(l), turn), Fg.room(En.Sand{}, F.E{}, z), gate_open(z)) == x : Went}) ->
    {B.settle(12n, B.out_go(B.emit(B.scan(P.near(l, 12n, P.base_p()), turn, P.parts(t, l), F.cells(b, z), B.plain(12n), offer()), P.parts(t, l), k, B.plain(12n), F.work_at(b, z, rest)), 1n+n, 0n, 0n, tk, turn, Nil{}, 0n, F.work_at(b, z, rest))) == emits(six(l), n, x, t, l, b, k, z, rest, tk, turn) : B.Work}:
  %ex : {B.settle(12n, B.out_go(B.emit(B.scan(P.near(l, 12n, P.base_p()), turn, P.parts(t, l), F.cells(b, z), B.plain(12n), offer()), P.parts(t, l), k, B.plain(12n), F.work_at(b, z, rest)), 1n+n, 0n, 0n, tk, turn, Nil{}, 0n, F.work_at(b, z, rest))) == emits(six(l), n, _, t, l, b, k, z, rest, tk, turn) : B.Work}
  %scan_on_is(six(l), turn, Fg.room(En.Sand{}, F.E{}, z), gate_open(z)) : {B.settle(12n, B.out_go(B.emit(B.scan(P.near(l, 12n, P.base_p()), turn, P.parts(t, l), F.cells(b, z), B.plain(12n), offer()), P.parts(t, l), k, B.plain(12n), F.work_at(b, z, rest)), 1n+n, 0n, 0n, tk, turn, Nil{}, 0n, F.work_at(b, z, rest))) == B.settle(12n, B.out_go(B.emit(_, P.parts(t, l), k, B.plain(12n), F.work_at(b, z, rest)), 1n+n, 0n, 0n, tk, turn, Nil{}, 0n, F.work_at(b, z, rest))) : B.Work}
  %scan_is(sides(six(l)), turn, t, l, b, z) : {B.settle(12n, B.out_go(B.emit(B.scan(P.near(l, 12n, P.base_p()), turn, P.parts(t, l), F.cells(b, z), B.plain(12n), offer()), P.parts(t, l), k, B.plain(12n), F.work_at(b, z, rest)), 1n+n, 0n, 0n, tk, turn, Nil{}, 0n, F.work_at(b, z, rest))) == B.settle(12n, B.out_go(B.emit(_, P.parts(t, l), k, B.plain(12n), F.work_at(b, z, rest)), 1n+n, 0n, 0n, tk, turn, Nil{}, 0n, F.work_at(b, z, rest))) : B.Work}
  %order_is(B.row_at(B.orders_of(l), 12n)) : {B.settle(12n, B.out_go(B.emit(B.scan(P.near(l, 12n, P.base_p()), turn, P.parts(t, l), F.cells(b, z), B.plain(12n), offer()), P.parts(t, l), k, B.plain(12n), F.work_at(b, z, rest)), 1n+n, 0n, 0n, tk, turn, Nil{}, 0n, F.work_at(b, z, rest))) == B.settle(12n, B.out_go(B.emit(B.scan(_, turn, P.parts(t, l), F.cells(b, z), B.plain(12n), offer()), P.parts(t, l), k, B.plain(12n), F.work_at(b, z, rest)), 1n+n, 0n, 0n, tk, turn, Nil{}, 0n, F.work_at(b, z, rest))) : B.Work}
  {==}

def held(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +n: Nat) -> B.Moved:
  B.hand_out(n, 0n, 0n, F.k_take(F.z_p(z)), F.k_turn(F.z_p(z)), Nil{}, 0n, P.parts(t, l), k, 12n, B.Sides{True{}, False{}, True{}, True{}}, P.near(l, 12n, P.base_p()), F.work_at(b, z, rest))

# The machine's visit of P.
def seen(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>) -> {Or.next(P.parts(t, l), k, F.work_at(b, z, Con{12n, rest})) == B.settle(12n, held(t, l, b, k, z, rest, F.k_n(F.z_p(z)))) : B.Work}:
  {==}

def none(+t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>) ->
    {B.settle(12n, held(t, l, b, k, z, rest, 0n)) == B.settle(12n, B.Moved{cell_of(0n, F.k_take(F.z_p(z)), F.k_turn(F.z_p(z))), F.work_at(b, z, rest)}) : B.Work}:
  %Equal.sym(Maybe<&2, B.Found>, B.scan(P.near(l, 12n, P.base_p()), F.k_turn(F.z_p(z)), P.parts(t, l), F.cells(b, z), B.plain(12n), B.Offer{False{}, False{}, False{}, B.Sides{True{}, False{}, True{}, True{}}, None{}}), None{},
      scan_nothing(P.near(l, 12n, P.base_p()), F.k_turn(F.z_p(z)), P.parts(t, l), F.cells(b, z), B.plain(12n))) :
    {B.settle(12n, B.out_go(B.emit(_, P.parts(t, l), k, B.plain(12n), F.work_at(b, z, rest)), 0n, 0n, 0n, F.k_take(F.z_p(z)), F.k_turn(F.z_p(z)), Nil{}, 0n, F.work_at(b, z, rest))) == B.settle(12n, B.Moved{cell_of(0n, F.k_take(F.z_p(z)), F.k_turn(F.z_p(z))), F.work_at(b, z, rest)}) : B.Work}
  {==}

def end_at(n: Nat, +t: M.Timing, +l: B.Luck, +b: F.Beat, +k: B.Tick, +z: F.Z, +rest: +List<Nat>, +x: Went, +ex: {went(is_some(n), east_next(six(l), F.k_turn(F.z_p(z))), Fg.room(En.Sand{}, F.E{}, z), gate_open(z)) == x : Went}) ->
    {B.settle(12n, held(t, l, b, k, z, rest, n)) == B.settle(12n, B.Moved{cell_of(less(x, n), F.k_take(F.z_p(z)), turn_after(six(l), x, F.k_turn(F.z_p(z)))), F.work_at(b, eats(x, z), rest)}) : B.Work}:
  match n:
    case 0n:
      %ex : {B.settle(12n, held(t, l, b, k, z, rest, 0n)) == B.settle(12n, B.Moved{cell_of(less(_, 0n), F.k_take(F.z_p(z)), turn_after(six(l), _, F.k_turn(F.z_p(z)))), F.work_at(b, eats(_, z), rest)}) : B.Work}
      none(t, l, b, k, z, rest)
    case 1n++m:
      %emits_is(six(l), x, m, t, l, b, k, z, rest, F.k_turn(F.z_p(z)), (%ex : Ok(_, Fg.room(En.Sand{}, F.E{}, z), gate_open(z))
        ok_of(True{}, east_next(six(l), F.k_turn(F.z_p(z))), Fg.room(En.Sand{}, F.E{}, z), gate_open(z)))) : {B.settle(12n, held(t, l, b, k, z, rest, 1n+m)) == _ : B.Work}
      some_is(m, t, l, b, k, z, rest, F.k_turn(F.z_p(z)), F.k_take(F.z_p(z)), x, ex)

law end_goes:
  for +t: M.Timing
  for +l: B.Luck
  for +b: F.Beat
  for +k: B.Tick
  for +z: F.Z
  for +rest: +List<Nat>
  {Or.next(P.parts(t, l), k, F.work_at(b, z, Con{12n, rest})) == F.work_at(b, after(six(l), z, goes(l, z)), rest) : B.Work}

def end_goes(t, l, b, k, z, rest):
  %placed(goes(l, z), b, z, rest, less(goes(l, z), F.k_n(F.z_p(z))), turn_after(six(l), goes(l, z), F.k_turn(F.z_p(z)))) : {Or.next(P.parts(t, l), k, F.work_at(b, z, Con{12n, rest})) == _ : B.Work}
  %end_at(F.k_n(F.z_p(z)), t, l, b, k, z, rest, goes(l, z), {==}) : {Or.next(P.parts(t, l), k, F.work_at(b, z, Con{12n, rest})) == _ : B.Work}
  seen(t, l, b, k, z, rest)
