import Base
import ./AutoSpot.bend as Sp
import ./Blocks.bend as B
import ./CoalSure.bend as Cs
import ./Drift.bend as Dr
import ./Game.bend as Game
import ./Law.bend as L
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./SandRule.bend as Sr
import ./SandSure.bend as Ss
import ./Table.bend as Tb

# The 4x2, the 2x6 and the 6x3 keep up in every order in which their blocks may have been
# built, with either inlet listed first. `sound` asks for a certificate that the kernel works
# out to True: what each block is for (Auto). With the other inlet first the blocks outside
# the two inlets get each other's numbers.

# ---- 4x2 ----

def one() -> Sr.Two:
  Sr.Two{8n, 66n, 4n, 2n, [
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}]}],
    0n, 0n, Game.West{}, 0n, 1n, Game.West{},
    [P.Outlet{3n, 0n, Game.East{}}],
    [Game.Link{3n, 1n}]}

def filed_one() -> +List<Nat>:
  [0n, 1n, 2n, 3n, 5n, 6n, 7n]

def ks_one() -> +List<Sp.Spot>:
  [Sp.Melt{False{}, False{}, 3n, 3n, 0n, 0n, 0n, 0n, 0n},
    Sp.Head{False{}, M.Coal{}, False{}, Dr.D0{}, 0n},
    Sp.Head{False{}, M.Sand{}, False{}, Dr.D0{}, 0n},
    Sp.Drain{False{}, False{}, False{}, Dr.D0{}, 0n},
    Sp.Rest{},
    Sp.Idle{False{}},
    Sp.Idle{False{}},
    Sp.Idle{False{}}]

law one_coal:
  Cs.AnyBuilt(Sr.print(one()), Tb.rate(30n), filed_one())

def one_coal():
  Cs.sound(Sr.print(one()), ks_one(), [3n], 1n, False{}, 2n, False{}, 1n, 6n, filed_one(), 8n, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{}))))))), {==}, {==})

law one_sand:
  Ss.AnyBuilt(Sr.back(one()), Tb.rate(30n), filed_one())

def one_sand():
  Ss.sound(Sr.back(one()), ks_one(), [3n], 1n, False{}, 2n, False{}, 1n, 6n, filed_one(), 8n, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{}))))))), {==}, {==})

# ---- 2x6 ----

def two() -> Sr.Two:
  Sr.Two{12n, 127n, 2n, 6n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 0n, 2n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Conveyor{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 0n, 3n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Node{}, 1n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}]}],
    0n, 2n, Game.West{}, 0n, 3n, Game.West{},
    [P.Outlet{1n, 2n, Game.East{}}],
    [Game.Link{1n, 3n}]}

def filed_two() -> +List<Nat>:
  [0n, 1n, 3n, 6n, 7n, 8n, 9n, 10n]

def ks_two() -> +List<Sp.Spot>:
  [Sp.Melt{False{}, False{}, 3n, 3n, 0n, 0n, 0n, 0n, 0n},
    Sp.Melt{False{}, False{}, 3n, 3n, 0n, 0n, 0n, 0n, 0n},
    Sp.Rest{},
    Sp.Drain{False{}, False{}, False{}, Dr.D0{}, 0n},
    Sp.Rest{},
    Sp.Rest{},
    Sp.Head{False{}, M.Coal{}, True{}, Dr.D0{}, 0n},
    Sp.Head{False{}, M.Sand{}, True{}, Dr.D0{}, 0n},
    Sp.Idle{False{}},
    Sp.Idle{False{}},
    Sp.Idle{False{}}]

law two_coal:
  Cs.AnyBuilt(Sr.print(two()), Tb.rate(60n), filed_two())

def two_coal():
  Cs.sound(Sr.print(two()), ks_two(), [3n], 6n, True{}, 7n, True{}, 2n, 7n, filed_two(), 11n, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))), {==}, {==})

def back_two() -> +List<Sp.Spot>:
  [Sp.Melt{False{}, False{}, 3n, 3n, 0n, 0n, 0n, 0n, 0n},
    Sp.Melt{False{}, False{}, 3n, 3n, 0n, 0n, 0n, 0n, 0n},
    Sp.Rest{},
    Sp.Drain{False{}, False{}, False{}, Dr.D0{}, 0n},
    Sp.Rest{},
    Sp.Rest{},
    Sp.Head{False{}, M.Sand{}, True{}, Dr.D0{}, 0n},
    Sp.Head{False{}, M.Coal{}, True{}, Dr.D0{}, 0n},
    Sp.Idle{False{}},
    Sp.Idle{False{}},
    Sp.Idle{False{}}]

law two_sand:
  Ss.AnyBuilt(Sr.back(two()), Tb.rate(60n), filed_two())

def two_sand():
  Ss.sound(Sr.back(two()), back_two(), [3n], 7n, True{}, 6n, True{}, 2n, 7n, filed_two(), 11n, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{})))))))), {==}, {==})

# ---- 6x3 ----

def three() -> Sr.Two:
  Sr.Two{18n, 192n, 6n, 3n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 2n, Game.East{}, None{}, None{}, [Game.Link{4n, 0n}, Game.Link{2n, 1n}]},
      B.Tile{B.Titanium{}, 1n, 2n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 4n, 2n, Game.East{}, None{}, None{}, []}],
    2n, 0n, Game.South{}, 3n, 0n, Game.South{},
    [P.Outlet{1n, 2n, Game.North{}}, P.Outlet{4n, 2n, Game.North{}}],
    [Game.Link{0n, 2n}]}

def filed_three() -> +List<Nat>:
  [0n, 3n, 4n, 6n, 8n, 9n, 10n, 11n, 12n, 13n, 14n]

def ks_three() -> +List<Sp.Spot>:
  [Sp.Melt{False{}, False{}, 6n, 3n, 0n, 0n, 0n, 0n, 0n},
    Sp.Rest{},
    Sp.Rest{},
    Sp.Melt{False{}, False{}, 10n, 3n, 0n, 0n, 0n, 0n, 0n},
    Sp.Melt{False{}, False{}, 6n, 2n, 0n, 0n, 0n, 0n, 0n},
    Sp.Rest{},
    Sp.Drain{False{}, True{}, True{}, Dr.D0{}, 0n},
    Sp.Rest{},
    Sp.Head{False{}, M.Coal{}, True{}, Dr.D0{}, 0n},
    Sp.Head{False{}, M.Sand{}, True{}, Dr.D0{}, 0n},
    Sp.Drain{False{}, False{}, False{}, Dr.D0{}, 0n},
    Sp.Idle{False{}},
    Sp.Idle{False{}},
    Sp.Idle{False{}},
    Sp.Idle{False{}}]

law three_coal:
  Cs.AnyBuilt(Sr.print(three()), Tb.rate(90n), filed_three())

def three_coal():
  Cs.sound(Sr.print(three()), ks_three(), [6n, 10n], 8n, True{}, 9n, True{}, 3n, 10n, filed_three(), 15n, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{}))))))))))), {==}, {==})

def back_three() -> +List<Sp.Spot>:
  [Sp.Melt{False{}, False{}, 6n, 3n, 0n, 0n, 0n, 0n, 0n},
    Sp.Rest{},
    Sp.Rest{},
    Sp.Melt{False{}, False{}, 10n, 3n, 0n, 0n, 0n, 0n, 0n},
    Sp.Melt{False{}, False{}, 6n, 2n, 0n, 0n, 0n, 0n, 0n},
    Sp.Rest{},
    Sp.Drain{False{}, True{}, True{}, Dr.D0{}, 0n},
    Sp.Rest{},
    Sp.Head{False{}, M.Sand{}, True{}, Dr.D0{}, 0n},
    Sp.Head{False{}, M.Coal{}, True{}, Dr.D0{}, 0n},
    Sp.Drain{False{}, False{}, False{}, Dr.D0{}, 0n},
    Sp.Idle{False{}},
    Sp.Idle{False{}},
    Sp.Idle{False{}},
    Sp.Idle{False{}}]

law three_sand:
  Ss.AnyBuilt(Sr.back(three()), Tb.rate(90n), filed_three())

def three_sand():
  Ss.sound(Sr.back(three()), back_three(), [6n, 10n], 9n, True{}, 8n, True{}, 3n, 10n, filed_three(), 15n, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, (Unit{}, Unit{}))))))))))), {==}, {==})

# ---- What SandRule asks of each ----

def and_turned(a: Bool, b: Bool, +r: Bool) -> {((b && (a && True{})) && r) == ((a && (b && True{})) && r) : Bool}:
  match a b:
    case True{} True{}:
      {==}
    case True{} False{}:
      {==}
    case False{} True{}:
      {==}
    case False{} False{}:
      {==}

# The port rules but for what the inlets' blocks carry.
def rest(+t: Sr.Two, +c: R.Rate, +s: R.Rate, q: R.Request) -> Bool:
  match q:
    case R.Request{wanted, +cb, +sb}:
      +ins = L.inlets(Tb.made(Sr.print(t), c, s))
      R.is_le(P.total(ins, M.Coal{}), cb) && (R.is_le(P.total(ins, M.Sand{}), sb) && (B.minimal(B.inlets_of(ins, M.Coal{}), cb) && (B.minimal(B.inlets_of(ins, M.Sand{}), sb) && True{})))

def used(+ins: +List<P.Inlet>, +q: R.Request) -> Bool:
  L.enough(ins, M.Coal{}, L.use(q, M.Coal{})) && L.enough(ins, M.Sand{}, L.use(q, M.Sand{}))

def one_order() -> Sr.InOrder(Sr.print(one()), filed_one()):
  +a => +b => {==}

def one_turned() -> Sr.InOrder(Sr.back(one()), filed_one()):
  +a => +b => {==}

def one_carries() -> Sr.Carries(one()):
  +r => +h => h

def one_ports(+c: R.Rate, +s: R.Rate, q: R.Request) -> {B.ports_ok(Tb.made(Sr.print(one()), c, s), q) == ((R.is_le(c, Tb.first_cap(Tb.base_of(Sr.print(one())))) && (R.is_le(s, Tb.second_cap(Tb.base_of(Sr.print(one())))) && True{})) && rest(one(), c, s, q)) : Bool}:
  match q:
    case R.Request{wanted, cb, sb}:
      {==}

def one_back(+c: R.Rate, +s: R.Rate, q: R.Request) -> {B.ports_ok(Tb.made(Sr.back(one()), s, c), q) == ((R.is_le(s, Tb.second_cap(Tb.base_of(Sr.print(one())))) && (R.is_le(c, Tb.first_cap(Tb.base_of(Sr.print(one())))) && True{})) && rest(one(), c, s, q)) : Bool}:
  match q:
    case R.Request{wanted, cb, sb}:
      {==}

def one_fair() -> Sr.Fair(one()):
  +c => +s => +q => (
    +d = {Tb.made(Sr.print(one()), c, s) : B.Design}
    +e = {Tb.made(Sr.back(one()), s, c) : B.Design}
    +a = R.is_le(c, Tb.first_cap(Tb.base_of(Sr.print(one()))))
    +b = R.is_le(s, Tb.second_cap(Tb.base_of(Sr.print(one()))))
    +r = rest(one(), c, s, q)
    %Equal.sym(Bool, B.ports_ok(e, q), B.ports_ok(d, q), Equal.trans(Bool, B.ports_ok(e, q), (b && (a && True{})) && r, B.ports_ok(d, q), one_back(c, s, q),
      Equal.trans(Bool, (b && (a && True{})) && r, (a && (b && True{})) && r, B.ports_ok(d, q), and_turned(a, b, r), Equal.sym(Bool, B.ports_ok(d, q), (a && (b && True{})) && r, one_ports(c, s, q))))) :
        {((B.placed(e) && _) && used(L.inlets(e), q)) == L.legal(d, q) : Bool}
    {==})

def two_order() -> Sr.InOrder(Sr.print(two()), filed_two()):
  +a => +b => {==}

def two_turned() -> Sr.InOrder(Sr.back(two()), filed_two()):
  +a => +b => {==}

def two_carries() -> Sr.Carries(two()):
  +r => +h => h

def two_ports(+c: R.Rate, +s: R.Rate, q: R.Request) -> {B.ports_ok(Tb.made(Sr.print(two()), c, s), q) == ((R.is_le(c, Tb.first_cap(Tb.base_of(Sr.print(two())))) && (R.is_le(s, Tb.second_cap(Tb.base_of(Sr.print(two())))) && True{})) && rest(two(), c, s, q)) : Bool}:
  match q:
    case R.Request{wanted, cb, sb}:
      {==}

def two_back(+c: R.Rate, +s: R.Rate, q: R.Request) -> {B.ports_ok(Tb.made(Sr.back(two()), s, c), q) == ((R.is_le(s, Tb.second_cap(Tb.base_of(Sr.print(two())))) && (R.is_le(c, Tb.first_cap(Tb.base_of(Sr.print(two())))) && True{})) && rest(two(), c, s, q)) : Bool}:
  match q:
    case R.Request{wanted, cb, sb}:
      {==}

def two_fair() -> Sr.Fair(two()):
  +c => +s => +q => (
    +d = {Tb.made(Sr.print(two()), c, s) : B.Design}
    +e = {Tb.made(Sr.back(two()), s, c) : B.Design}
    +a = R.is_le(c, Tb.first_cap(Tb.base_of(Sr.print(two()))))
    +b = R.is_le(s, Tb.second_cap(Tb.base_of(Sr.print(two()))))
    +r = rest(two(), c, s, q)
    %Equal.sym(Bool, B.ports_ok(e, q), B.ports_ok(d, q), Equal.trans(Bool, B.ports_ok(e, q), (b && (a && True{})) && r, B.ports_ok(d, q), two_back(c, s, q),
      Equal.trans(Bool, (b && (a && True{})) && r, (a && (b && True{})) && r, B.ports_ok(d, q), and_turned(a, b, r), Equal.sym(Bool, B.ports_ok(d, q), (a && (b && True{})) && r, two_ports(c, s, q))))) :
        {((B.placed(e) && _) && used(L.inlets(e), q)) == L.legal(d, q) : Bool}
    {==})

def three_order() -> Sr.InOrder(Sr.print(three()), filed_three()):
  +a => +b => {==}

def three_turned() -> Sr.InOrder(Sr.back(three()), filed_three()):
  +a => +b => {==}

def three_carries() -> Sr.Carries(three()):
  +r => +h => h

def three_ports(+c: R.Rate, +s: R.Rate, q: R.Request) -> {B.ports_ok(Tb.made(Sr.print(three()), c, s), q) == ((R.is_le(c, Tb.first_cap(Tb.base_of(Sr.print(three())))) && (R.is_le(s, Tb.second_cap(Tb.base_of(Sr.print(three())))) && True{})) && rest(three(), c, s, q)) : Bool}:
  match q:
    case R.Request{wanted, cb, sb}:
      {==}

def three_back(+c: R.Rate, +s: R.Rate, q: R.Request) -> {B.ports_ok(Tb.made(Sr.back(three()), s, c), q) == ((R.is_le(s, Tb.second_cap(Tb.base_of(Sr.print(three())))) && (R.is_le(c, Tb.first_cap(Tb.base_of(Sr.print(three())))) && True{})) && rest(three(), c, s, q)) : Bool}:
  match q:
    case R.Request{wanted, cb, sb}:
      {==}

def three_fair() -> Sr.Fair(three()):
  +c => +s => +q => (
    +d = {Tb.made(Sr.print(three()), c, s) : B.Design}
    +e = {Tb.made(Sr.back(three()), s, c) : B.Design}
    +a = R.is_le(c, Tb.first_cap(Tb.base_of(Sr.print(three()))))
    +b = R.is_le(s, Tb.second_cap(Tb.base_of(Sr.print(three()))))
    +r = rest(three(), c, s, q)
    %Equal.sym(Bool, B.ports_ok(e, q), B.ports_ok(d, q), Equal.trans(Bool, B.ports_ok(e, q), (b && (a && True{})) && r, B.ports_ok(d, q), three_back(c, s, q),
      Equal.trans(Bool, (b && (a && True{})) && r, (a && (b && True{})) && r, B.ports_ok(d, q), and_turned(a, b, r), Equal.sym(Bool, B.ports_ok(d, q), (a && (b && True{})) && r, three_ports(c, s, q))))) :
        {((B.placed(e) && _) && used(L.inlets(e), q)) == L.legal(d, q) : Bool}
    {==})
