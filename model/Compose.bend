import Base
import ../Inventory.bend as I
import ./Arith.bend as A
import ./Machine.bend as M
import ./Rate.bend as Rate

# ---- Any number of ports ----

# One inlet: the item it carries and the belt it fills at its own rate.
type Port is Data:
  Port{item: M.Item, feed: M.Feed}

# Machine.Machine with a list of inlets in place of one coal and one sand feed.
type Plant is Data:
  Plant{parts: +List<M.Part>, ports: +List<Port>}

# Machine.State with one backlog per inlet, in the order of the ports.
type Stock is Data:
  Stock{cells: +List<M.Cell>, order: +List<Nat>, levels: +List<Nat>, clock: Nat, fault: Bool}

# The backlogs after this tick's feeding, what the coal and the sand inlets
# placed, and the work so far.
type Fed is Data:
  Fed{levels: +List<Nat>, coal: Nat, sand: Nat, work: M.Work}

type Beat is Data:
  Beat{stock: Stock, report: M.Report}

def level_of(f: M.Fill) -> Nat:
  match f:
    case M.Fill{level, count, w}:
      level

def count_of(f: M.Fill) -> Nat:
  match f:
    case M.Fill{level, count, w}:
      count

def work_of(f: M.Fill) -> M.Work:
  match f:
    case M.Fill{level, count, w}:
      w

def first(levels: +List<Nat>) -> Nat:
  match levels:
    case Nil{}:
      0n
    case Con{l, t}:
      l

def rest(levels: +List<Nat>) -> +List<Nat>:
  match levels:
    case Nil{}:
      Nil{}
    case Con{l, t}:
      t

def note(item: M.Item, level: Nat, count: Nat, f: Fed) -> Fed:
  match item f:
    case M.Coal{} Fed{levels, coal, sand, w}:
      Fed{level <> levels, Nat.add(count, coal), sand, w}
    case M.Sand{} Fed{levels, coal, sand, w}:
      Fed{level <> levels, coal, Nat.add(count, sand), w}
    case M.Silicon{} Fed{levels, coal, sand, w}:
      Fed{level <> levels, coal, sand, w}

# Every inlet feeds its belt, in the order of the ports.
def feed(ports: +List<Port>, +levels: +List<Nat>, +w: M.Work) -> Fed:
  match ports:
    case Nil{}:
      Fed{Nil{}, 0n, 0n, w}
    case Con{Port{+item, f}, more}:
      +g = M.fill(f, item, first(levels), w)
      note(item, level_of(g), count_of(g), feed(more, rest(levels), work_of(g)))

# No inlet belt holds a foreign item.
def clean(ports: +List<Port>, +cells: +List<M.Cell>) -> Bool:
  match ports:
    case Nil{}:
      True{}
    case Con{Port{item, f}, more}:
      M.port_pure(f, item, cells) && clean(more, cells)

def seal(+fault: Bool, cells: +List<M.Cell>, order: +List<Nat>, levels: +List<Nat>, clock: Nat, sold: Nat,
  coal: Nat, sand: Nat) -> Beat:
  Beat{Stock{cells, order, levels, clock, fault}, M.Report{M.deliver(fault, sold), coal, sand}}

def shut(ports: +List<Port>, w: M.Work, levels: +List<Nat>, coal: Nat, sand: Nat, clock: Nat, fault: Bool) -> Beat:
  match w:
    case M.Work{+cells, done, todo, sold, wrong, lost}:
      seal(fault || (lost || (wrong || Bool.not(clean(ports, cells)))), cells,
        List.reverse.go(&2, Nat, done, todo), levels, clock, sold, coal, sand)

# Four updates per part, as in Machine.with_sand.
def fuel(parts: +List<M.Part>) -> Nat:
  Nat.mul(4n, List.length(&2, M.Part, parts))

def wind(+parts: +List<M.Part>, ports: +List<Port>, f: Fed, +clock: Nat, fault: Bool) -> Beat:
  match f:
    case Fed{levels, coal, sand, w}:
      shut(ports, M.run(fuel(parts), parts, Nat.is_eq(clock, 0n), w), levels, coal, sand, clock, fault)

# One tick: Machine.tick with every port fed in turn.
def tick(p: Plant, s: Stock) -> Beat:
  match p s:
    case Plant{parts, +ports} Stock{cells, order, levels, clock, fault}:
      wind(parts, ports, feed(ports, levels, M.Work{cells, Nil{}, order, 0n, False{}, False{}}),
        M.later(clock), fault)

# ---- Two plants side by side ----

# The second plant's cells follow the first's n cells.
def lift_exit(n: Nat, e: M.Exit) -> M.Exit:
  match e:
    case M.Into{i, side}:
      M.Into{Nat.add(n, i), side}
    case o:
      o

def lift_exits(+n: Nat, es: +List<M.Exit>) -> +List<M.Exit>:
  match es:
    case Nil{}:
      Nil{}
    case Con{e, t}:
      lift_exit(n, e) <> lift_exits(n, t)

def lift_part(+n: Nat, p: M.Part) -> M.Part:
  match p:
    case M.Track{speed, exit, aligned}:
      M.Track{speed, lift_exit(n, exit), aligned}
    case M.Oven{on, gain, full, outs}:
      M.Oven{on, gain, full, lift_exits(n, outs)}
    case M.Fixed{}:
      M.Fixed{}

def lift_parts(+n: Nat, ps: +List<M.Part>) -> +List<M.Part>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{p, t}:
      lift_part(n, p) <> lift_parts(n, t)

def lift_cell(n: Nat, c: Maybe<&2, Nat>) -> Maybe<&2, Nat>:
  match c:
    case None{}:
      None{}
    case Some{i}:
      Some{Nat.add(n, i)}

def lift_port(n: Nat, p: Port) -> Port:
  match p:
    case Port{item, M.Feed{cell, rate}}:
      Port{item, M.Feed{lift_cell(n, cell), rate}}

def lift_ports(+n: Nat, ps: +List<Port>) -> +List<Port>:
  match ps:
    case Nil{}:
      Nil{}
    case Con{p, t}:
      lift_port(n, p) <> lift_ports(n, t)

def lift_all(+n: Nat, xs: +List<Nat>) -> +List<Nat>:
  match xs:
    case Nil{}:
      Nil{}
    case Con{i, t}:
      Nat.add(n, i) <> lift_all(n, t)

def size(p: Plant) -> Nat:
  match p:
    case Plant{parts, ports}:
      List.length(&2, M.Part, parts)

def join(a: Plant, b: Plant) -> Plant:
  match a b:
    case Plant{+pa, qa} Plant{pb, qb}:
      Plant{List.append(&2, M.Part, pa, lift_parts(List.length(&2, M.Part, pa), pb)),
        List.append(&2, Port, qa, lift_ports(List.length(&2, M.Part, pa), qb))}
