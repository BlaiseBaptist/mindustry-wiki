import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./FiveBoard.bend as P
import ./FiveState.bend as F
import ./Game.bend as Game
import ./Machine.bend as M
import ./PhaseEnd.bend as En

# Where ore goes in the print with five smelters, exactly: the gate g and the
# sorters i and j ask their neighbours in a fixed order. Every law runs the
# rules on each number of items that matters. Written by explore/three/gen/give.py.

def ore(o: En.Ore, +p: F.Pot) -> Nat:
  match o:
    case En.Coal{}:
      F.p_coal(p)
    case En.Sand{}:
      F.p_sand(p)

def more(o: En.Ore, +p: F.Pot) -> F.Pot:
  match o:
    case En.Coal{}:
      F.Pot{1n+F.p_coal(p), F.p_sand(p), F.p_made(p), F.p_prog(p), F.p_turn(p), F.p_left(p), F.p_seen(p), F.p_did(p), F.p_from(p)}
    case En.Sand{}:
      F.Pot{F.p_coal(p), 1n+F.p_sand(p), F.p_made(p), F.p_prog(p), F.p_turn(p), F.p_left(p), F.p_seen(p), F.p_did(p), F.p_from(p)}

def room(+o: En.Ore, +w: F.Who, +z: F.Z) -> Bool:
  Nat.is_lt(ore(o, F.pot(w, z)), 10n)

# z with one more ore in w.
def fed(+o: En.Ore, +w: F.Who, +z: F.Z) -> F.Z:
  F.set_pot(w, more(o, F.pot(w, z)), z)

def either(first: Bool, x: F.Z, y: F.Z) -> F.Z:
  match first:
    case True{}:
      x
    case False{}:
      y

def takes(+t: M.Timing, +l: B.Luck, +b: F.Beat, +z: F.Z, +to: Nat, +dir: Game.Rot, +f: B.From, +item: M.Item) -> Bool:
  B.accepts(3n, P.parts(t, l), F.cells(b, z), Some{to}, B.part_at(P.parts(t, l), Some{to}), B.cell_at(F.cells(b, z), Some{to}), dir, f, item)

def hands(+t: M.Timing, +l: B.Luck, +k: B.Tick, +b: F.Beat, +z: F.Z, +todo: +List<Nat>, +to: Nat, +dir: Game.Rot, +f: B.From, +item: M.Item) -> B.Work:
  B.hand(3n, P.parts(t, l), k, Some{to}, B.part_at(P.parts(t, l), Some{to}), B.cell_at(F.cells(b, z), Some{to}), dir, f, item, F.work_at(b, z, todo))

def on_belt(+i: Nat) -> B.From:
  B.From{i, True{}, False{}, False{}, False{}, False{}}

def coal_in_takes_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, ln: Nat, hn: Nat, pn: Nat, +l1: Nat, +l2: Nat, +l3: U32, +l4: Nat, +l5: Nat, +l6: Bool, +l7: Nat, +l8: U32, +h1: Nat, +h2: Nat, +h3: U32, +h4: Nat, +h5: Nat, +h6: Bool, +h7: Nat, +h8: U32, +a: F.Pot, +r: F.Pot, +e: F.Pot, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat, +p1: M.Item, +p2: Nat, +p3: Bool) ->
    {takes(t, lu, b, F.Z{a, r, F.Pot{hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{pn, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, 11n, Game.South{}, on_belt(13n), M.Coal{}) == room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{pn, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) || room(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{pn, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) : Bool}:
  match ln hn pn:
    case 0n +hn 0n:
      {==}
    case 0n +hn 1n:
      {==}
    case 0n +hn 2n:
      {==}
    case 0n +hn 3n:
      {==}
    case 0n +hn 4n:
      {==}
    case 0n +hn 5n:
      {==}
    case 0n +hn 6n:
      {==}
    case 0n +hn 7n:
      {==}
    case 0n +hn 8n:
      {==}
    case 0n +hn 9n:
      {==}
    case 0n +hn 10n:
      {==}
    case 0n +hn 11n++pn:
      {==}
    case 1n +hn 0n:
      {==}
    case 1n +hn 1n:
      {==}
    case 1n +hn 2n:
      {==}
    case 1n +hn 3n:
      {==}
    case 1n +hn 4n:
      {==}
    case 1n +hn 5n:
      {==}
    case 1n +hn 6n:
      {==}
    case 1n +hn 7n:
      {==}
    case 1n +hn 8n:
      {==}
    case 1n +hn 9n:
      {==}
    case 1n +hn 10n:
      {==}
    case 1n +hn 11n++pn:
      {==}
    case 2n +hn 0n:
      {==}
    case 2n +hn 1n:
      {==}
    case 2n +hn 2n:
      {==}
    case 2n +hn 3n:
      {==}
    case 2n +hn 4n:
      {==}
    case 2n +hn 5n:
      {==}
    case 2n +hn 6n:
      {==}
    case 2n +hn 7n:
      {==}
    case 2n +hn 8n:
      {==}
    case 2n +hn 9n:
      {==}
    case 2n +hn 10n:
      {==}
    case 2n +hn 11n++pn:
      {==}
    case 3n +hn 0n:
      {==}
    case 3n +hn 1n:
      {==}
    case 3n +hn 2n:
      {==}
    case 3n +hn 3n:
      {==}
    case 3n +hn 4n:
      {==}
    case 3n +hn 5n:
      {==}
    case 3n +hn 6n:
      {==}
    case 3n +hn 7n:
      {==}
    case 3n +hn 8n:
      {==}
    case 3n +hn 9n:
      {==}
    case 3n +hn 10n:
      {==}
    case 3n +hn 11n++pn:
      {==}
    case 4n +hn 0n:
      {==}
    case 4n +hn 1n:
      {==}
    case 4n +hn 2n:
      {==}
    case 4n +hn 3n:
      {==}
    case 4n +hn 4n:
      {==}
    case 4n +hn 5n:
      {==}
    case 4n +hn 6n:
      {==}
    case 4n +hn 7n:
      {==}
    case 4n +hn 8n:
      {==}
    case 4n +hn 9n:
      {==}
    case 4n +hn 10n:
      {==}
    case 4n +hn 11n++pn:
      {==}
    case 5n +hn 0n:
      {==}
    case 5n +hn 1n:
      {==}
    case 5n +hn 2n:
      {==}
    case 5n +hn 3n:
      {==}
    case 5n +hn 4n:
      {==}
    case 5n +hn 5n:
      {==}
    case 5n +hn 6n:
      {==}
    case 5n +hn 7n:
      {==}
    case 5n +hn 8n:
      {==}
    case 5n +hn 9n:
      {==}
    case 5n +hn 10n:
      {==}
    case 5n +hn 11n++pn:
      {==}
    case 6n +hn 0n:
      {==}
    case 6n +hn 1n:
      {==}
    case 6n +hn 2n:
      {==}
    case 6n +hn 3n:
      {==}
    case 6n +hn 4n:
      {==}
    case 6n +hn 5n:
      {==}
    case 6n +hn 6n:
      {==}
    case 6n +hn 7n:
      {==}
    case 6n +hn 8n:
      {==}
    case 6n +hn 9n:
      {==}
    case 6n +hn 10n:
      {==}
    case 6n +hn 11n++pn:
      {==}
    case 7n +hn 0n:
      {==}
    case 7n +hn 1n:
      {==}
    case 7n +hn 2n:
      {==}
    case 7n +hn 3n:
      {==}
    case 7n +hn 4n:
      {==}
    case 7n +hn 5n:
      {==}
    case 7n +hn 6n:
      {==}
    case 7n +hn 7n:
      {==}
    case 7n +hn 8n:
      {==}
    case 7n +hn 9n:
      {==}
    case 7n +hn 10n:
      {==}
    case 7n +hn 11n++pn:
      {==}
    case 8n +hn 0n:
      {==}
    case 8n +hn 1n:
      {==}
    case 8n +hn 2n:
      {==}
    case 8n +hn 3n:
      {==}
    case 8n +hn 4n:
      {==}
    case 8n +hn 5n:
      {==}
    case 8n +hn 6n:
      {==}
    case 8n +hn 7n:
      {==}
    case 8n +hn 8n:
      {==}
    case 8n +hn 9n:
      {==}
    case 8n +hn 10n:
      {==}
    case 8n +hn 11n++pn:
      {==}
    case 9n +hn 0n:
      {==}
    case 9n +hn 1n:
      {==}
    case 9n +hn 2n:
      {==}
    case 9n +hn 3n:
      {==}
    case 9n +hn 4n:
      {==}
    case 9n +hn 5n:
      {==}
    case 9n +hn 6n:
      {==}
    case 9n +hn 7n:
      {==}
    case 9n +hn 8n:
      {==}
    case 9n +hn 9n:
      {==}
    case 9n +hn 10n:
      {==}
    case 9n +hn 11n++pn:
      {==}
    case 10n 0n 0n:
      {==}
    case 10n 0n 1n:
      {==}
    case 10n 0n 2n:
      {==}
    case 10n 0n 3n:
      {==}
    case 10n 0n 4n:
      {==}
    case 10n 0n 5n:
      {==}
    case 10n 0n 6n:
      {==}
    case 10n 0n 7n:
      {==}
    case 10n 0n 8n:
      {==}
    case 10n 0n 9n:
      {==}
    case 10n 0n 10n:
      {==}
    case 10n 0n 11n++pn:
      {==}
    case 10n 1n 0n:
      {==}
    case 10n 1n 1n:
      {==}
    case 10n 1n 2n:
      {==}
    case 10n 1n 3n:
      {==}
    case 10n 1n 4n:
      {==}
    case 10n 1n 5n:
      {==}
    case 10n 1n 6n:
      {==}
    case 10n 1n 7n:
      {==}
    case 10n 1n 8n:
      {==}
    case 10n 1n 9n:
      {==}
    case 10n 1n 10n:
      {==}
    case 10n 1n 11n++pn:
      {==}
    case 10n 2n 0n:
      {==}
    case 10n 2n 1n:
      {==}
    case 10n 2n 2n:
      {==}
    case 10n 2n 3n:
      {==}
    case 10n 2n 4n:
      {==}
    case 10n 2n 5n:
      {==}
    case 10n 2n 6n:
      {==}
    case 10n 2n 7n:
      {==}
    case 10n 2n 8n:
      {==}
    case 10n 2n 9n:
      {==}
    case 10n 2n 10n:
      {==}
    case 10n 2n 11n++pn:
      {==}
    case 10n 3n 0n:
      {==}
    case 10n 3n 1n:
      {==}
    case 10n 3n 2n:
      {==}
    case 10n 3n 3n:
      {==}
    case 10n 3n 4n:
      {==}
    case 10n 3n 5n:
      {==}
    case 10n 3n 6n:
      {==}
    case 10n 3n 7n:
      {==}
    case 10n 3n 8n:
      {==}
    case 10n 3n 9n:
      {==}
    case 10n 3n 10n:
      {==}
    case 10n 3n 11n++pn:
      {==}
    case 10n 4n 0n:
      {==}
    case 10n 4n 1n:
      {==}
    case 10n 4n 2n:
      {==}
    case 10n 4n 3n:
      {==}
    case 10n 4n 4n:
      {==}
    case 10n 4n 5n:
      {==}
    case 10n 4n 6n:
      {==}
    case 10n 4n 7n:
      {==}
    case 10n 4n 8n:
      {==}
    case 10n 4n 9n:
      {==}
    case 10n 4n 10n:
      {==}
    case 10n 4n 11n++pn:
      {==}
    case 10n 5n 0n:
      {==}
    case 10n 5n 1n:
      {==}
    case 10n 5n 2n:
      {==}
    case 10n 5n 3n:
      {==}
    case 10n 5n 4n:
      {==}
    case 10n 5n 5n:
      {==}
    case 10n 5n 6n:
      {==}
    case 10n 5n 7n:
      {==}
    case 10n 5n 8n:
      {==}
    case 10n 5n 9n:
      {==}
    case 10n 5n 10n:
      {==}
    case 10n 5n 11n++pn:
      {==}
    case 10n 6n 0n:
      {==}
    case 10n 6n 1n:
      {==}
    case 10n 6n 2n:
      {==}
    case 10n 6n 3n:
      {==}
    case 10n 6n 4n:
      {==}
    case 10n 6n 5n:
      {==}
    case 10n 6n 6n:
      {==}
    case 10n 6n 7n:
      {==}
    case 10n 6n 8n:
      {==}
    case 10n 6n 9n:
      {==}
    case 10n 6n 10n:
      {==}
    case 10n 6n 11n++pn:
      {==}
    case 10n 7n 0n:
      {==}
    case 10n 7n 1n:
      {==}
    case 10n 7n 2n:
      {==}
    case 10n 7n 3n:
      {==}
    case 10n 7n 4n:
      {==}
    case 10n 7n 5n:
      {==}
    case 10n 7n 6n:
      {==}
    case 10n 7n 7n:
      {==}
    case 10n 7n 8n:
      {==}
    case 10n 7n 9n:
      {==}
    case 10n 7n 10n:
      {==}
    case 10n 7n 11n++pn:
      {==}
    case 10n 8n 0n:
      {==}
    case 10n 8n 1n:
      {==}
    case 10n 8n 2n:
      {==}
    case 10n 8n 3n:
      {==}
    case 10n 8n 4n:
      {==}
    case 10n 8n 5n:
      {==}
    case 10n 8n 6n:
      {==}
    case 10n 8n 7n:
      {==}
    case 10n 8n 8n:
      {==}
    case 10n 8n 9n:
      {==}
    case 10n 8n 10n:
      {==}
    case 10n 8n 11n++pn:
      {==}
    case 10n 9n 0n:
      {==}
    case 10n 9n 1n:
      {==}
    case 10n 9n 2n:
      {==}
    case 10n 9n 3n:
      {==}
    case 10n 9n 4n:
      {==}
    case 10n 9n 5n:
      {==}
    case 10n 9n 6n:
      {==}
    case 10n 9n 7n:
      {==}
    case 10n 9n 8n:
      {==}
    case 10n 9n 9n:
      {==}
    case 10n 9n 10n:
      {==}
    case 10n 9n 11n++pn:
      {==}
    case 10n 10n 0n:
      {==}
    case 10n 10n 1n:
      {==}
    case 10n 10n 2n:
      {==}
    case 10n 10n 3n:
      {==}
    case 10n 10n 4n:
      {==}
    case 10n 10n 5n:
      {==}
    case 10n 10n 6n:
      {==}
    case 10n 10n 7n:
      {==}
    case 10n 10n 8n:
      {==}
    case 10n 10n 9n:
      {==}
    case 10n 10n 10n:
      {==}
    case 10n 10n 11n++pn:
      {==}
    case 10n 11n++hn 0n:
      {==}
    case 10n 11n++hn 1n:
      {==}
    case 10n 11n++hn 2n:
      {==}
    case 10n 11n++hn 3n:
      {==}
    case 10n 11n++hn 4n:
      {==}
    case 10n 11n++hn 5n:
      {==}
    case 10n 11n++hn 6n:
      {==}
    case 10n 11n++hn 7n:
      {==}
    case 10n 11n++hn 8n:
      {==}
    case 10n 11n++hn 9n:
      {==}
    case 10n 11n++hn 10n:
      {==}
    case 10n 11n++hn 11n++pn:
      {==}
    case 11n++ln 0n 0n:
      {==}
    case 11n++ln 0n 1n:
      {==}
    case 11n++ln 0n 2n:
      {==}
    case 11n++ln 0n 3n:
      {==}
    case 11n++ln 0n 4n:
      {==}
    case 11n++ln 0n 5n:
      {==}
    case 11n++ln 0n 6n:
      {==}
    case 11n++ln 0n 7n:
      {==}
    case 11n++ln 0n 8n:
      {==}
    case 11n++ln 0n 9n:
      {==}
    case 11n++ln 0n 10n:
      {==}
    case 11n++ln 0n 11n++pn:
      {==}
    case 11n++ln 1n 0n:
      {==}
    case 11n++ln 1n 1n:
      {==}
    case 11n++ln 1n 2n:
      {==}
    case 11n++ln 1n 3n:
      {==}
    case 11n++ln 1n 4n:
      {==}
    case 11n++ln 1n 5n:
      {==}
    case 11n++ln 1n 6n:
      {==}
    case 11n++ln 1n 7n:
      {==}
    case 11n++ln 1n 8n:
      {==}
    case 11n++ln 1n 9n:
      {==}
    case 11n++ln 1n 10n:
      {==}
    case 11n++ln 1n 11n++pn:
      {==}
    case 11n++ln 2n 0n:
      {==}
    case 11n++ln 2n 1n:
      {==}
    case 11n++ln 2n 2n:
      {==}
    case 11n++ln 2n 3n:
      {==}
    case 11n++ln 2n 4n:
      {==}
    case 11n++ln 2n 5n:
      {==}
    case 11n++ln 2n 6n:
      {==}
    case 11n++ln 2n 7n:
      {==}
    case 11n++ln 2n 8n:
      {==}
    case 11n++ln 2n 9n:
      {==}
    case 11n++ln 2n 10n:
      {==}
    case 11n++ln 2n 11n++pn:
      {==}
    case 11n++ln 3n 0n:
      {==}
    case 11n++ln 3n 1n:
      {==}
    case 11n++ln 3n 2n:
      {==}
    case 11n++ln 3n 3n:
      {==}
    case 11n++ln 3n 4n:
      {==}
    case 11n++ln 3n 5n:
      {==}
    case 11n++ln 3n 6n:
      {==}
    case 11n++ln 3n 7n:
      {==}
    case 11n++ln 3n 8n:
      {==}
    case 11n++ln 3n 9n:
      {==}
    case 11n++ln 3n 10n:
      {==}
    case 11n++ln 3n 11n++pn:
      {==}
    case 11n++ln 4n 0n:
      {==}
    case 11n++ln 4n 1n:
      {==}
    case 11n++ln 4n 2n:
      {==}
    case 11n++ln 4n 3n:
      {==}
    case 11n++ln 4n 4n:
      {==}
    case 11n++ln 4n 5n:
      {==}
    case 11n++ln 4n 6n:
      {==}
    case 11n++ln 4n 7n:
      {==}
    case 11n++ln 4n 8n:
      {==}
    case 11n++ln 4n 9n:
      {==}
    case 11n++ln 4n 10n:
      {==}
    case 11n++ln 4n 11n++pn:
      {==}
    case 11n++ln 5n 0n:
      {==}
    case 11n++ln 5n 1n:
      {==}
    case 11n++ln 5n 2n:
      {==}
    case 11n++ln 5n 3n:
      {==}
    case 11n++ln 5n 4n:
      {==}
    case 11n++ln 5n 5n:
      {==}
    case 11n++ln 5n 6n:
      {==}
    case 11n++ln 5n 7n:
      {==}
    case 11n++ln 5n 8n:
      {==}
    case 11n++ln 5n 9n:
      {==}
    case 11n++ln 5n 10n:
      {==}
    case 11n++ln 5n 11n++pn:
      {==}
    case 11n++ln 6n 0n:
      {==}
    case 11n++ln 6n 1n:
      {==}
    case 11n++ln 6n 2n:
      {==}
    case 11n++ln 6n 3n:
      {==}
    case 11n++ln 6n 4n:
      {==}
    case 11n++ln 6n 5n:
      {==}
    case 11n++ln 6n 6n:
      {==}
    case 11n++ln 6n 7n:
      {==}
    case 11n++ln 6n 8n:
      {==}
    case 11n++ln 6n 9n:
      {==}
    case 11n++ln 6n 10n:
      {==}
    case 11n++ln 6n 11n++pn:
      {==}
    case 11n++ln 7n 0n:
      {==}
    case 11n++ln 7n 1n:
      {==}
    case 11n++ln 7n 2n:
      {==}
    case 11n++ln 7n 3n:
      {==}
    case 11n++ln 7n 4n:
      {==}
    case 11n++ln 7n 5n:
      {==}
    case 11n++ln 7n 6n:
      {==}
    case 11n++ln 7n 7n:
      {==}
    case 11n++ln 7n 8n:
      {==}
    case 11n++ln 7n 9n:
      {==}
    case 11n++ln 7n 10n:
      {==}
    case 11n++ln 7n 11n++pn:
      {==}
    case 11n++ln 8n 0n:
      {==}
    case 11n++ln 8n 1n:
      {==}
    case 11n++ln 8n 2n:
      {==}
    case 11n++ln 8n 3n:
      {==}
    case 11n++ln 8n 4n:
      {==}
    case 11n++ln 8n 5n:
      {==}
    case 11n++ln 8n 6n:
      {==}
    case 11n++ln 8n 7n:
      {==}
    case 11n++ln 8n 8n:
      {==}
    case 11n++ln 8n 9n:
      {==}
    case 11n++ln 8n 10n:
      {==}
    case 11n++ln 8n 11n++pn:
      {==}
    case 11n++ln 9n 0n:
      {==}
    case 11n++ln 9n 1n:
      {==}
    case 11n++ln 9n 2n:
      {==}
    case 11n++ln 9n 3n:
      {==}
    case 11n++ln 9n 4n:
      {==}
    case 11n++ln 9n 5n:
      {==}
    case 11n++ln 9n 6n:
      {==}
    case 11n++ln 9n 7n:
      {==}
    case 11n++ln 9n 8n:
      {==}
    case 11n++ln 9n 9n:
      {==}
    case 11n++ln 9n 10n:
      {==}
    case 11n++ln 9n 11n++pn:
      {==}
    case 11n++ln 10n 0n:
      {==}
    case 11n++ln 10n 1n:
      {==}
    case 11n++ln 10n 2n:
      {==}
    case 11n++ln 10n 3n:
      {==}
    case 11n++ln 10n 4n:
      {==}
    case 11n++ln 10n 5n:
      {==}
    case 11n++ln 10n 6n:
      {==}
    case 11n++ln 10n 7n:
      {==}
    case 11n++ln 10n 8n:
      {==}
    case 11n++ln 10n 9n:
      {==}
    case 11n++ln 10n 10n:
      {==}
    case 11n++ln 10n 11n++pn:
      {==}
    case 11n++ln 11n++hn 0n:
      {==}
    case 11n++ln 11n++hn 1n:
      {==}
    case 11n++ln 11n++hn 2n:
      {==}
    case 11n++ln 11n++hn 3n:
      {==}
    case 11n++ln 11n++hn 4n:
      {==}
    case 11n++ln 11n++hn 5n:
      {==}
    case 11n++ln 11n++hn 6n:
      {==}
    case 11n++ln 11n++hn 7n:
      {==}
    case 11n++ln 11n++hn 8n:
      {==}
    case 11n++ln 11n++hn 9n:
      {==}
    case 11n++ln 11n++hn 10n:
      {==}
    case 11n++ln 11n++hn 11n++pn:
      {==}

# Coal comes down to g: to L while it has room, else to H.
def coal_in_takes(+t: M.Timing, +lu: B.Luck, +b: F.Beat, z: F.Z) -> {takes(t, lu, b, z, 11n, Game.South{}, on_belt(13n), M.Coal{}) == room(En.Coal{}, F.L{}, z) || room(En.Coal{}, F.H{}, z) : Bool}:
  match z:
    case F.Z{+a, +r, F.Pot{+hn, +h1, +h2, +h3, +h4, +h5, +h6, +h7, +h8}, F.Pot{+ln, +l1, +l2, +l3, +l4, +l5, +l6, +l7, +l8}, +e, F.Tank{+pn, +p1, +p2, +p3}, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      coal_in_takes_at(t, lu, b, ln, hn, pn, l1, l2, l3, l4, l5, l6, l7, l8, h1, h2, h3, h4, h5, h6, h7, h8, a, r, e, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold, p1, p2, p3)

def coal_in_hands_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, ln: Nat, hn: Nat, pn: Nat, +l1: Nat, +l2: Nat, +l3: U32, +l4: Nat, +l5: Nat, +l6: Bool, +l7: Nat, +l8: U32, +h1: Nat, +h2: Nat, +h3: U32, +h4: Nat, +h5: Nat, +h6: Bool, +h7: Nat, +h8: U32, +a: F.Pot, +r: F.Pot, +e: F.Pot, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat, +p1: M.Item, +p2: Nat, +p3: Bool, +ok: {room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{pn, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) || room(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{pn, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) == True{} : Bool}) ->
    {hands(t, lu, kk, b, F.Z{a, r, F.Pot{hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{pn, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{pn, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{pn, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{pn, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}:
  match ln hn pn:
    case 0n +hn 0n:
      {==}
    case 0n +hn 1n:
      {==}
    case 0n +hn 2n:
      {==}
    case 0n +hn 3n:
      {==}
    case 0n +hn 4n:
      {==}
    case 0n +hn 5n:
      {==}
    case 0n +hn 6n:
      {==}
    case 0n +hn 7n:
      {==}
    case 0n +hn 8n:
      {==}
    case 0n +hn 9n:
      {==}
    case 0n +hn 10n:
      {==}
    case 0n +hn 11n++pn:
      {==}
    case 1n +hn 0n:
      {==}
    case 1n +hn 1n:
      {==}
    case 1n +hn 2n:
      {==}
    case 1n +hn 3n:
      {==}
    case 1n +hn 4n:
      {==}
    case 1n +hn 5n:
      {==}
    case 1n +hn 6n:
      {==}
    case 1n +hn 7n:
      {==}
    case 1n +hn 8n:
      {==}
    case 1n +hn 9n:
      {==}
    case 1n +hn 10n:
      {==}
    case 1n +hn 11n++pn:
      {==}
    case 2n +hn 0n:
      {==}
    case 2n +hn 1n:
      {==}
    case 2n +hn 2n:
      {==}
    case 2n +hn 3n:
      {==}
    case 2n +hn 4n:
      {==}
    case 2n +hn 5n:
      {==}
    case 2n +hn 6n:
      {==}
    case 2n +hn 7n:
      {==}
    case 2n +hn 8n:
      {==}
    case 2n +hn 9n:
      {==}
    case 2n +hn 10n:
      {==}
    case 2n +hn 11n++pn:
      {==}
    case 3n +hn 0n:
      {==}
    case 3n +hn 1n:
      {==}
    case 3n +hn 2n:
      {==}
    case 3n +hn 3n:
      {==}
    case 3n +hn 4n:
      {==}
    case 3n +hn 5n:
      {==}
    case 3n +hn 6n:
      {==}
    case 3n +hn 7n:
      {==}
    case 3n +hn 8n:
      {==}
    case 3n +hn 9n:
      {==}
    case 3n +hn 10n:
      {==}
    case 3n +hn 11n++pn:
      {==}
    case 4n +hn 0n:
      {==}
    case 4n +hn 1n:
      {==}
    case 4n +hn 2n:
      {==}
    case 4n +hn 3n:
      {==}
    case 4n +hn 4n:
      {==}
    case 4n +hn 5n:
      {==}
    case 4n +hn 6n:
      {==}
    case 4n +hn 7n:
      {==}
    case 4n +hn 8n:
      {==}
    case 4n +hn 9n:
      {==}
    case 4n +hn 10n:
      {==}
    case 4n +hn 11n++pn:
      {==}
    case 5n +hn 0n:
      {==}
    case 5n +hn 1n:
      {==}
    case 5n +hn 2n:
      {==}
    case 5n +hn 3n:
      {==}
    case 5n +hn 4n:
      {==}
    case 5n +hn 5n:
      {==}
    case 5n +hn 6n:
      {==}
    case 5n +hn 7n:
      {==}
    case 5n +hn 8n:
      {==}
    case 5n +hn 9n:
      {==}
    case 5n +hn 10n:
      {==}
    case 5n +hn 11n++pn:
      {==}
    case 6n +hn 0n:
      {==}
    case 6n +hn 1n:
      {==}
    case 6n +hn 2n:
      {==}
    case 6n +hn 3n:
      {==}
    case 6n +hn 4n:
      {==}
    case 6n +hn 5n:
      {==}
    case 6n +hn 6n:
      {==}
    case 6n +hn 7n:
      {==}
    case 6n +hn 8n:
      {==}
    case 6n +hn 9n:
      {==}
    case 6n +hn 10n:
      {==}
    case 6n +hn 11n++pn:
      {==}
    case 7n +hn 0n:
      {==}
    case 7n +hn 1n:
      {==}
    case 7n +hn 2n:
      {==}
    case 7n +hn 3n:
      {==}
    case 7n +hn 4n:
      {==}
    case 7n +hn 5n:
      {==}
    case 7n +hn 6n:
      {==}
    case 7n +hn 7n:
      {==}
    case 7n +hn 8n:
      {==}
    case 7n +hn 9n:
      {==}
    case 7n +hn 10n:
      {==}
    case 7n +hn 11n++pn:
      {==}
    case 8n +hn 0n:
      {==}
    case 8n +hn 1n:
      {==}
    case 8n +hn 2n:
      {==}
    case 8n +hn 3n:
      {==}
    case 8n +hn 4n:
      {==}
    case 8n +hn 5n:
      {==}
    case 8n +hn 6n:
      {==}
    case 8n +hn 7n:
      {==}
    case 8n +hn 8n:
      {==}
    case 8n +hn 9n:
      {==}
    case 8n +hn 10n:
      {==}
    case 8n +hn 11n++pn:
      {==}
    case 9n +hn 0n:
      {==}
    case 9n +hn 1n:
      {==}
    case 9n +hn 2n:
      {==}
    case 9n +hn 3n:
      {==}
    case 9n +hn 4n:
      {==}
    case 9n +hn 5n:
      {==}
    case 9n +hn 6n:
      {==}
    case 9n +hn 7n:
      {==}
    case 9n +hn 8n:
      {==}
    case 9n +hn 9n:
      {==}
    case 9n +hn 10n:
      {==}
    case 9n +hn 11n++pn:
      {==}
    case 10n 0n 0n:
      {==}
    case 10n 0n 1n:
      {==}
    case 10n 0n 2n:
      {==}
    case 10n 0n 3n:
      {==}
    case 10n 0n 4n:
      {==}
    case 10n 0n 5n:
      {==}
    case 10n 0n 6n:
      {==}
    case 10n 0n 7n:
      {==}
    case 10n 0n 8n:
      {==}
    case 10n 0n 9n:
      {==}
    case 10n 0n 10n:
      {==}
    case 10n 0n 11n++pn:
      {==}
    case 10n 1n 0n:
      {==}
    case 10n 1n 1n:
      {==}
    case 10n 1n 2n:
      {==}
    case 10n 1n 3n:
      {==}
    case 10n 1n 4n:
      {==}
    case 10n 1n 5n:
      {==}
    case 10n 1n 6n:
      {==}
    case 10n 1n 7n:
      {==}
    case 10n 1n 8n:
      {==}
    case 10n 1n 9n:
      {==}
    case 10n 1n 10n:
      {==}
    case 10n 1n 11n++pn:
      {==}
    case 10n 2n 0n:
      {==}
    case 10n 2n 1n:
      {==}
    case 10n 2n 2n:
      {==}
    case 10n 2n 3n:
      {==}
    case 10n 2n 4n:
      {==}
    case 10n 2n 5n:
      {==}
    case 10n 2n 6n:
      {==}
    case 10n 2n 7n:
      {==}
    case 10n 2n 8n:
      {==}
    case 10n 2n 9n:
      {==}
    case 10n 2n 10n:
      {==}
    case 10n 2n 11n++pn:
      {==}
    case 10n 3n 0n:
      {==}
    case 10n 3n 1n:
      {==}
    case 10n 3n 2n:
      {==}
    case 10n 3n 3n:
      {==}
    case 10n 3n 4n:
      {==}
    case 10n 3n 5n:
      {==}
    case 10n 3n 6n:
      {==}
    case 10n 3n 7n:
      {==}
    case 10n 3n 8n:
      {==}
    case 10n 3n 9n:
      {==}
    case 10n 3n 10n:
      {==}
    case 10n 3n 11n++pn:
      {==}
    case 10n 4n 0n:
      {==}
    case 10n 4n 1n:
      {==}
    case 10n 4n 2n:
      {==}
    case 10n 4n 3n:
      {==}
    case 10n 4n 4n:
      {==}
    case 10n 4n 5n:
      {==}
    case 10n 4n 6n:
      {==}
    case 10n 4n 7n:
      {==}
    case 10n 4n 8n:
      {==}
    case 10n 4n 9n:
      {==}
    case 10n 4n 10n:
      {==}
    case 10n 4n 11n++pn:
      {==}
    case 10n 5n 0n:
      {==}
    case 10n 5n 1n:
      {==}
    case 10n 5n 2n:
      {==}
    case 10n 5n 3n:
      {==}
    case 10n 5n 4n:
      {==}
    case 10n 5n 5n:
      {==}
    case 10n 5n 6n:
      {==}
    case 10n 5n 7n:
      {==}
    case 10n 5n 8n:
      {==}
    case 10n 5n 9n:
      {==}
    case 10n 5n 10n:
      {==}
    case 10n 5n 11n++pn:
      {==}
    case 10n 6n 0n:
      {==}
    case 10n 6n 1n:
      {==}
    case 10n 6n 2n:
      {==}
    case 10n 6n 3n:
      {==}
    case 10n 6n 4n:
      {==}
    case 10n 6n 5n:
      {==}
    case 10n 6n 6n:
      {==}
    case 10n 6n 7n:
      {==}
    case 10n 6n 8n:
      {==}
    case 10n 6n 9n:
      {==}
    case 10n 6n 10n:
      {==}
    case 10n 6n 11n++pn:
      {==}
    case 10n 7n 0n:
      {==}
    case 10n 7n 1n:
      {==}
    case 10n 7n 2n:
      {==}
    case 10n 7n 3n:
      {==}
    case 10n 7n 4n:
      {==}
    case 10n 7n 5n:
      {==}
    case 10n 7n 6n:
      {==}
    case 10n 7n 7n:
      {==}
    case 10n 7n 8n:
      {==}
    case 10n 7n 9n:
      {==}
    case 10n 7n 10n:
      {==}
    case 10n 7n 11n++pn:
      {==}
    case 10n 8n 0n:
      {==}
    case 10n 8n 1n:
      {==}
    case 10n 8n 2n:
      {==}
    case 10n 8n 3n:
      {==}
    case 10n 8n 4n:
      {==}
    case 10n 8n 5n:
      {==}
    case 10n 8n 6n:
      {==}
    case 10n 8n 7n:
      {==}
    case 10n 8n 8n:
      {==}
    case 10n 8n 9n:
      {==}
    case 10n 8n 10n:
      {==}
    case 10n 8n 11n++pn:
      {==}
    case 10n 9n 0n:
      {==}
    case 10n 9n 1n:
      {==}
    case 10n 9n 2n:
      {==}
    case 10n 9n 3n:
      {==}
    case 10n 9n 4n:
      {==}
    case 10n 9n 5n:
      {==}
    case 10n 9n 6n:
      {==}
    case 10n 9n 7n:
      {==}
    case 10n 9n 8n:
      {==}
    case 10n 9n 9n:
      {==}
    case 10n 9n 10n:
      {==}
    case 10n 9n 11n++pn:
      {==}
    case 10n 10n 0n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{0n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{0n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{0n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{0n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 10n 10n 1n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{1n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{1n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{1n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{1n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 10n 10n 2n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{2n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{2n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{2n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{2n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 10n 10n 3n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{3n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{3n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{3n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{3n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 10n 10n 4n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{4n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{4n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{4n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{4n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 10n 10n 5n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{5n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{5n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{5n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{5n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 10n 10n 6n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{6n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{6n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{6n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{6n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 10n 10n 7n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{7n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{7n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{7n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{7n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 10n 10n 8n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{8n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{8n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{8n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{8n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 10n 10n 9n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{9n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{9n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{9n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{9n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 10n 10n 10n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{10n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{10n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{10n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{10n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 10n 10n 11n++pn:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{11n+pn, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{11n+pn, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{11n+pn, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{11n+pn, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 10n 11n++hn 0n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{0n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{0n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{0n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{0n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 10n 11n++hn 1n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{1n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{1n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{1n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{1n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 10n 11n++hn 2n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{2n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{2n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{2n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{2n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 10n 11n++hn 3n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{3n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{3n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{3n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{3n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 10n 11n++hn 4n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{4n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{4n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{4n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{4n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 10n 11n++hn 5n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{5n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{5n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{5n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{5n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 10n 11n++hn 6n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{6n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{6n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{6n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{6n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 10n 11n++hn 7n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{7n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{7n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{7n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{7n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 10n 11n++hn 8n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{8n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{8n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{8n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{8n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 10n 11n++hn 9n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{9n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{9n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{9n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{9n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 10n 11n++hn 10n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{10n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{10n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{10n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{10n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 10n 11n++hn 11n++pn:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{11n+pn, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{11n+pn, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{11n+pn, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{10n, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{11n+pn, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 11n++ln 0n 0n:
      {==}
    case 11n++ln 0n 1n:
      {==}
    case 11n++ln 0n 2n:
      {==}
    case 11n++ln 0n 3n:
      {==}
    case 11n++ln 0n 4n:
      {==}
    case 11n++ln 0n 5n:
      {==}
    case 11n++ln 0n 6n:
      {==}
    case 11n++ln 0n 7n:
      {==}
    case 11n++ln 0n 8n:
      {==}
    case 11n++ln 0n 9n:
      {==}
    case 11n++ln 0n 10n:
      {==}
    case 11n++ln 0n 11n++pn:
      {==}
    case 11n++ln 1n 0n:
      {==}
    case 11n++ln 1n 1n:
      {==}
    case 11n++ln 1n 2n:
      {==}
    case 11n++ln 1n 3n:
      {==}
    case 11n++ln 1n 4n:
      {==}
    case 11n++ln 1n 5n:
      {==}
    case 11n++ln 1n 6n:
      {==}
    case 11n++ln 1n 7n:
      {==}
    case 11n++ln 1n 8n:
      {==}
    case 11n++ln 1n 9n:
      {==}
    case 11n++ln 1n 10n:
      {==}
    case 11n++ln 1n 11n++pn:
      {==}
    case 11n++ln 2n 0n:
      {==}
    case 11n++ln 2n 1n:
      {==}
    case 11n++ln 2n 2n:
      {==}
    case 11n++ln 2n 3n:
      {==}
    case 11n++ln 2n 4n:
      {==}
    case 11n++ln 2n 5n:
      {==}
    case 11n++ln 2n 6n:
      {==}
    case 11n++ln 2n 7n:
      {==}
    case 11n++ln 2n 8n:
      {==}
    case 11n++ln 2n 9n:
      {==}
    case 11n++ln 2n 10n:
      {==}
    case 11n++ln 2n 11n++pn:
      {==}
    case 11n++ln 3n 0n:
      {==}
    case 11n++ln 3n 1n:
      {==}
    case 11n++ln 3n 2n:
      {==}
    case 11n++ln 3n 3n:
      {==}
    case 11n++ln 3n 4n:
      {==}
    case 11n++ln 3n 5n:
      {==}
    case 11n++ln 3n 6n:
      {==}
    case 11n++ln 3n 7n:
      {==}
    case 11n++ln 3n 8n:
      {==}
    case 11n++ln 3n 9n:
      {==}
    case 11n++ln 3n 10n:
      {==}
    case 11n++ln 3n 11n++pn:
      {==}
    case 11n++ln 4n 0n:
      {==}
    case 11n++ln 4n 1n:
      {==}
    case 11n++ln 4n 2n:
      {==}
    case 11n++ln 4n 3n:
      {==}
    case 11n++ln 4n 4n:
      {==}
    case 11n++ln 4n 5n:
      {==}
    case 11n++ln 4n 6n:
      {==}
    case 11n++ln 4n 7n:
      {==}
    case 11n++ln 4n 8n:
      {==}
    case 11n++ln 4n 9n:
      {==}
    case 11n++ln 4n 10n:
      {==}
    case 11n++ln 4n 11n++pn:
      {==}
    case 11n++ln 5n 0n:
      {==}
    case 11n++ln 5n 1n:
      {==}
    case 11n++ln 5n 2n:
      {==}
    case 11n++ln 5n 3n:
      {==}
    case 11n++ln 5n 4n:
      {==}
    case 11n++ln 5n 5n:
      {==}
    case 11n++ln 5n 6n:
      {==}
    case 11n++ln 5n 7n:
      {==}
    case 11n++ln 5n 8n:
      {==}
    case 11n++ln 5n 9n:
      {==}
    case 11n++ln 5n 10n:
      {==}
    case 11n++ln 5n 11n++pn:
      {==}
    case 11n++ln 6n 0n:
      {==}
    case 11n++ln 6n 1n:
      {==}
    case 11n++ln 6n 2n:
      {==}
    case 11n++ln 6n 3n:
      {==}
    case 11n++ln 6n 4n:
      {==}
    case 11n++ln 6n 5n:
      {==}
    case 11n++ln 6n 6n:
      {==}
    case 11n++ln 6n 7n:
      {==}
    case 11n++ln 6n 8n:
      {==}
    case 11n++ln 6n 9n:
      {==}
    case 11n++ln 6n 10n:
      {==}
    case 11n++ln 6n 11n++pn:
      {==}
    case 11n++ln 7n 0n:
      {==}
    case 11n++ln 7n 1n:
      {==}
    case 11n++ln 7n 2n:
      {==}
    case 11n++ln 7n 3n:
      {==}
    case 11n++ln 7n 4n:
      {==}
    case 11n++ln 7n 5n:
      {==}
    case 11n++ln 7n 6n:
      {==}
    case 11n++ln 7n 7n:
      {==}
    case 11n++ln 7n 8n:
      {==}
    case 11n++ln 7n 9n:
      {==}
    case 11n++ln 7n 10n:
      {==}
    case 11n++ln 7n 11n++pn:
      {==}
    case 11n++ln 8n 0n:
      {==}
    case 11n++ln 8n 1n:
      {==}
    case 11n++ln 8n 2n:
      {==}
    case 11n++ln 8n 3n:
      {==}
    case 11n++ln 8n 4n:
      {==}
    case 11n++ln 8n 5n:
      {==}
    case 11n++ln 8n 6n:
      {==}
    case 11n++ln 8n 7n:
      {==}
    case 11n++ln 8n 8n:
      {==}
    case 11n++ln 8n 9n:
      {==}
    case 11n++ln 8n 10n:
      {==}
    case 11n++ln 8n 11n++pn:
      {==}
    case 11n++ln 9n 0n:
      {==}
    case 11n++ln 9n 1n:
      {==}
    case 11n++ln 9n 2n:
      {==}
    case 11n++ln 9n 3n:
      {==}
    case 11n++ln 9n 4n:
      {==}
    case 11n++ln 9n 5n:
      {==}
    case 11n++ln 9n 6n:
      {==}
    case 11n++ln 9n 7n:
      {==}
    case 11n++ln 9n 8n:
      {==}
    case 11n++ln 9n 9n:
      {==}
    case 11n++ln 9n 10n:
      {==}
    case 11n++ln 9n 11n++pn:
      {==}
    case 11n++ln 10n 0n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{0n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{0n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{0n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{0n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 11n++ln 10n 1n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{1n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{1n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{1n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{1n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 11n++ln 10n 2n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{2n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{2n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{2n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{2n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 11n++ln 10n 3n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{3n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{3n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{3n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{3n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 11n++ln 10n 4n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{4n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{4n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{4n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{4n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 11n++ln 10n 5n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{5n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{5n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{5n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{5n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 11n++ln 10n 6n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{6n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{6n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{6n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{6n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 11n++ln 10n 7n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{7n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{7n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{7n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{7n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 11n++ln 10n 8n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{8n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{8n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{8n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{8n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 11n++ln 10n 9n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{9n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{9n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{9n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{9n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 11n++ln 10n 10n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{10n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{10n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{10n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{10n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 11n++ln 10n 11n++pn:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{11n+pn, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{11n+pn, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{11n+pn, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{11n+pn, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 11n++ln 11n++hn 0n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{0n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{0n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{0n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{0n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 11n++ln 11n++hn 1n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{1n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{1n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{1n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{1n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 11n++ln 11n++hn 2n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{2n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{2n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{2n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{2n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 11n++ln 11n++hn 3n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{3n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{3n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{3n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{3n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 11n++ln 11n++hn 4n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{4n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{4n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{4n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{4n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 11n++ln 11n++hn 5n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{5n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{5n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{5n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{5n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 11n++ln 11n++hn 6n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{6n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{6n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{6n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{6n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 11n++ln 11n++hn 7n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{7n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{7n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{7n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{7n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 11n++ln 11n++hn 8n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{8n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{8n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{8n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{8n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 11n++ln 11n++hn 9n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{9n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{9n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{9n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{9n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 11n++ln 11n++hn 10n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{10n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{10n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{10n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{10n, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 11n++ln 11n++hn 11n++pn:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{11n+pn, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{11n+pn, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.L{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{11n+pn, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, F.Pot{11n+ln, l1, l2, l3, l4, l5, l6, l7, l8}, e, F.Tank{11n+pn, p1, p2, p3}, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))

def coal_in_hands(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, z: F.Z, +ok: {room(En.Coal{}, F.L{}, z) || room(En.Coal{}, F.H{}, z) == True{} : Bool}) -> {hands(t, lu, kk, b, z, todo, 11n, Game.South{}, on_belt(13n), M.Coal{}) == F.work_at(b, either(room(En.Coal{}, F.L{}, z), fed(En.Coal{}, F.L{}, z), fed(En.Coal{}, F.H{}, z)), todo) : B.Work}:
  match z:
    case F.Z{+a, +r, F.Pot{+hn, +h1, +h2, +h3, +h4, +h5, +h6, +h7, +h8}, F.Pot{+ln, +l1, +l2, +l3, +l4, +l5, +l6, +l7, +l8}, +e, F.Tank{+pn, +p1, +p2, +p3}, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      coal_in_hands_at(t, lu, b, kk, todo, ln, hn, pn, l1, l2, l3, l4, l5, l6, l7, l8, h1, h2, h3, h4, h5, h6, h7, h8, a, r, e, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold, p1, p2, p3, ok)

def sand_gate_takes_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, hn: Nat, ln: Nat, +h0: Nat, +h2: Nat, +h3: U32, +h4: Nat, +h5: Nat, +h6: Bool, +h7: Nat, +h8: U32, +l0: Nat, +l2: Nat, +l3: U32, +l4: Nat, +l5: Nat, +l6: Bool, +l7: Nat, +l8: U32, +a: F.Pot, +r: F.Pot, +e: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat) ->
    {takes(t, lu, b, F.Z{a, r, F.Pot{h0, hn, h2, h3, h4, h5, h6, h7, h8}, F.Pot{l0, ln, l2, l3, l4, l5, l6, l7, l8}, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, 11n, Game.West{}, B.plain(12n), M.Sand{}) == room(En.Sand{}, F.H{}, F.Z{a, r, F.Pot{h0, hn, h2, h3, h4, h5, h6, h7, h8}, F.Pot{l0, ln, l2, l3, l4, l5, l6, l7, l8}, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) || room(En.Sand{}, F.L{}, F.Z{a, r, F.Pot{h0, hn, h2, h3, h4, h5, h6, h7, h8}, F.Pot{l0, ln, l2, l3, l4, l5, l6, l7, l8}, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) : Bool}:
  match hn ln:
    case 0n +ln:
      {==}
    case 1n +ln:
      {==}
    case 2n +ln:
      {==}
    case 3n +ln:
      {==}
    case 4n +ln:
      {==}
    case 5n +ln:
      {==}
    case 6n +ln:
      {==}
    case 7n +ln:
      {==}
    case 8n +ln:
      {==}
    case 9n +ln:
      {==}
    case 10n 0n:
      {==}
    case 10n 1n:
      {==}
    case 10n 2n:
      {==}
    case 10n 3n:
      {==}
    case 10n 4n:
      {==}
    case 10n 5n:
      {==}
    case 10n 6n:
      {==}
    case 10n 7n:
      {==}
    case 10n 8n:
      {==}
    case 10n 9n:
      {==}
    case 10n 10n:
      {==}
    case 10n 11n++ln:
      {==}
    case 11n++hn 0n:
      {==}
    case 11n++hn 1n:
      {==}
    case 11n++hn 2n:
      {==}
    case 11n++hn 3n:
      {==}
    case 11n++hn 4n:
      {==}
    case 11n++hn 5n:
      {==}
    case 11n++hn 6n:
      {==}
    case 11n++hn 7n:
      {==}
    case 11n++hn 8n:
      {==}
    case 11n++hn 9n:
      {==}
    case 11n++hn 10n:
      {==}
    case 11n++hn 11n++ln:
      {==}

# Sand from P to g: to H while it has room, else to L.
def sand_gate_takes(+t: M.Timing, +lu: B.Luck, +b: F.Beat, z: F.Z) -> {takes(t, lu, b, z, 11n, Game.West{}, B.plain(12n), M.Sand{}) == room(En.Sand{}, F.H{}, z) || room(En.Sand{}, F.L{}, z) : Bool}:
  match z:
    case F.Z{+a, +r, F.Pot{+h0, +hn, +h2, +h3, +h4, +h5, +h6, +h7, +h8}, F.Pot{+l0, +ln, +l2, +l3, +l4, +l5, +l6, +l7, +l8}, +e, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      sand_gate_takes_at(t, lu, b, hn, ln, h0, h2, h3, h4, h5, h6, h7, h8, l0, l2, l3, l4, l5, l6, l7, l8, a, r, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold)

def sand_gate_hands_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, hn: Nat, ln: Nat, +h0: Nat, +h2: Nat, +h3: U32, +h4: Nat, +h5: Nat, +h6: Bool, +h7: Nat, +h8: U32, +l0: Nat, +l2: Nat, +l3: U32, +l4: Nat, +l5: Nat, +l6: Bool, +l7: Nat, +l8: U32, +a: F.Pot, +r: F.Pot, +e: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat, +ok: {room(En.Sand{}, F.H{}, F.Z{a, r, F.Pot{h0, hn, h2, h3, h4, h5, h6, h7, h8}, F.Pot{l0, ln, l2, l3, l4, l5, l6, l7, l8}, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) || room(En.Sand{}, F.L{}, F.Z{a, r, F.Pot{h0, hn, h2, h3, h4, h5, h6, h7, h8}, F.Pot{l0, ln, l2, l3, l4, l5, l6, l7, l8}, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) == True{} : Bool}) ->
    {hands(t, lu, kk, b, F.Z{a, r, F.Pot{h0, hn, h2, h3, h4, h5, h6, h7, h8}, F.Pot{l0, ln, l2, l3, l4, l5, l6, l7, l8}, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.West{}, B.plain(12n), M.Sand{}) == F.work_at(b, either(room(En.Sand{}, F.H{}, F.Z{a, r, F.Pot{h0, hn, h2, h3, h4, h5, h6, h7, h8}, F.Pot{l0, ln, l2, l3, l4, l5, l6, l7, l8}, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Sand{}, F.H{}, F.Z{a, r, F.Pot{h0, hn, h2, h3, h4, h5, h6, h7, h8}, F.Pot{l0, ln, l2, l3, l4, l5, l6, l7, l8}, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Sand{}, F.L{}, F.Z{a, r, F.Pot{h0, hn, h2, h3, h4, h5, h6, h7, h8}, F.Pot{l0, ln, l2, l3, l4, l5, l6, l7, l8}, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}:
  match hn ln:
    case 0n +ln:
      {==}
    case 1n +ln:
      {==}
    case 2n +ln:
      {==}
    case 3n +ln:
      {==}
    case 4n +ln:
      {==}
    case 5n +ln:
      {==}
    case 6n +ln:
      {==}
    case 7n +ln:
      {==}
    case 8n +ln:
      {==}
    case 9n +ln:
      {==}
    case 10n 0n:
      {==}
    case 10n 1n:
      {==}
    case 10n 2n:
      {==}
    case 10n 3n:
      {==}
    case 10n 4n:
      {==}
    case 10n 5n:
      {==}
    case 10n 6n:
      {==}
    case 10n 7n:
      {==}
    case 10n 8n:
      {==}
    case 10n 9n:
      {==}
    case 10n 10n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{h0, 10n, h2, h3, h4, h5, h6, h7, h8}, F.Pot{l0, 10n, l2, l3, l4, l5, l6, l7, l8}, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.West{}, B.plain(12n), M.Sand{}) == F.work_at(b, either(room(En.Sand{}, F.H{}, F.Z{a, r, F.Pot{h0, 10n, h2, h3, h4, h5, h6, h7, h8}, F.Pot{l0, 10n, l2, l3, l4, l5, l6, l7, l8}, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Sand{}, F.H{}, F.Z{a, r, F.Pot{h0, 10n, h2, h3, h4, h5, h6, h7, h8}, F.Pot{l0, 10n, l2, l3, l4, l5, l6, l7, l8}, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Sand{}, F.L{}, F.Z{a, r, F.Pot{h0, 10n, h2, h3, h4, h5, h6, h7, h8}, F.Pot{l0, 10n, l2, l3, l4, l5, l6, l7, l8}, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 10n 11n++ln:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{h0, 10n, h2, h3, h4, h5, h6, h7, h8}, F.Pot{l0, 11n+ln, l2, l3, l4, l5, l6, l7, l8}, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.West{}, B.plain(12n), M.Sand{}) == F.work_at(b, either(room(En.Sand{}, F.H{}, F.Z{a, r, F.Pot{h0, 10n, h2, h3, h4, h5, h6, h7, h8}, F.Pot{l0, 11n+ln, l2, l3, l4, l5, l6, l7, l8}, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Sand{}, F.H{}, F.Z{a, r, F.Pot{h0, 10n, h2, h3, h4, h5, h6, h7, h8}, F.Pot{l0, 11n+ln, l2, l3, l4, l5, l6, l7, l8}, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Sand{}, F.L{}, F.Z{a, r, F.Pot{h0, 10n, h2, h3, h4, h5, h6, h7, h8}, F.Pot{l0, 11n+ln, l2, l3, l4, l5, l6, l7, l8}, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 11n++hn 0n:
      {==}
    case 11n++hn 1n:
      {==}
    case 11n++hn 2n:
      {==}
    case 11n++hn 3n:
      {==}
    case 11n++hn 4n:
      {==}
    case 11n++hn 5n:
      {==}
    case 11n++hn 6n:
      {==}
    case 11n++hn 7n:
      {==}
    case 11n++hn 8n:
      {==}
    case 11n++hn 9n:
      {==}
    case 11n++hn 10n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{h0, 11n+hn, h2, h3, h4, h5, h6, h7, h8}, F.Pot{l0, 10n, l2, l3, l4, l5, l6, l7, l8}, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.West{}, B.plain(12n), M.Sand{}) == F.work_at(b, either(room(En.Sand{}, F.H{}, F.Z{a, r, F.Pot{h0, 11n+hn, h2, h3, h4, h5, h6, h7, h8}, F.Pot{l0, 10n, l2, l3, l4, l5, l6, l7, l8}, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Sand{}, F.H{}, F.Z{a, r, F.Pot{h0, 11n+hn, h2, h3, h4, h5, h6, h7, h8}, F.Pot{l0, 10n, l2, l3, l4, l5, l6, l7, l8}, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Sand{}, F.L{}, F.Z{a, r, F.Pot{h0, 11n+hn, h2, h3, h4, h5, h6, h7, h8}, F.Pot{l0, 10n, l2, l3, l4, l5, l6, l7, l8}, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))
    case 11n++hn 11n++ln:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{h0, 11n+hn, h2, h3, h4, h5, h6, h7, h8}, F.Pot{l0, 11n+ln, l2, l3, l4, l5, l6, l7, l8}, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 11n, Game.West{}, B.plain(12n), M.Sand{}) == F.work_at(b, either(room(En.Sand{}, F.H{}, F.Z{a, r, F.Pot{h0, 11n+hn, h2, h3, h4, h5, h6, h7, h8}, F.Pot{l0, 11n+ln, l2, l3, l4, l5, l6, l7, l8}, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Sand{}, F.H{}, F.Z{a, r, F.Pot{h0, 11n+hn, h2, h3, h4, h5, h6, h7, h8}, F.Pot{l0, 11n+ln, l2, l3, l4, l5, l6, l7, l8}, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), fed(En.Sand{}, F.L{}, F.Z{a, r, F.Pot{h0, 11n+hn, h2, h3, h4, h5, h6, h7, h8}, F.Pot{l0, 11n+ln, l2, l3, l4, l5, l6, l7, l8}, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold})), todo) : B.Work}, A.false_true(ok))

def sand_gate_hands(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, z: F.Z, +ok: {room(En.Sand{}, F.H{}, z) || room(En.Sand{}, F.L{}, z) == True{} : Bool}) -> {hands(t, lu, kk, b, z, todo, 11n, Game.West{}, B.plain(12n), M.Sand{}) == F.work_at(b, either(room(En.Sand{}, F.H{}, z), fed(En.Sand{}, F.H{}, z), fed(En.Sand{}, F.L{}, z)), todo) : B.Work}:
  match z:
    case F.Z{+a, +r, F.Pot{+h0, +hn, +h2, +h3, +h4, +h5, +h6, +h7, +h8}, F.Pot{+l0, +ln, +l2, +l3, +l4, +l5, +l6, +l7, +l8}, +e, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      sand_gate_hands_at(t, lu, b, kk, todo, hn, ln, h0, h2, h3, h4, h5, h6, h7, h8, l0, l2, l3, l4, l5, l6, l7, l8, a, r, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold, ok)

def sand_east_takes_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, en: Nat, +e0: Nat, +e2: Nat, +e3: U32, +e4: Nat, +e5: Nat, +e6: Bool, +e7: Nat, +e8: U32, +a: F.Pot, +r: F.Pot, +h: F.Pot, +l: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat) ->
    {takes(t, lu, b, F.Z{a, r, h, l, F.Pot{e0, en, e2, e3, e4, e5, e6, e7, e8}, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, 9n, Game.East{}, B.plain(12n), M.Sand{}) == room(En.Sand{}, F.E{}, F.Z{a, r, h, l, F.Pot{e0, en, e2, e3, e4, e5, e6, e7, e8}, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) : Bool}:
  match en:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n++en:
      {==}

# Sand from P to E.
def sand_east_takes(+t: M.Timing, +lu: B.Luck, +b: F.Beat, z: F.Z) -> {takes(t, lu, b, z, 9n, Game.East{}, B.plain(12n), M.Sand{}) == room(En.Sand{}, F.E{}, z) : Bool}:
  match z:
    case F.Z{+a, +r, +h, +l, F.Pot{+e0, +en, +e2, +e3, +e4, +e5, +e6, +e7, +e8}, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      sand_east_takes_at(t, lu, b, en, e0, e2, e3, e4, e5, e6, e7, e8, a, r, h, l, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold)

def sand_east_hands_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, en: Nat, +e0: Nat, +e2: Nat, +e3: U32, +e4: Nat, +e5: Nat, +e6: Bool, +e7: Nat, +e8: U32, +a: F.Pot, +r: F.Pot, +h: F.Pot, +l: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat, +ok: {room(En.Sand{}, F.E{}, F.Z{a, r, h, l, F.Pot{e0, en, e2, e3, e4, e5, e6, e7, e8}, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) == True{} : Bool}) ->
    {hands(t, lu, kk, b, F.Z{a, r, h, l, F.Pot{e0, en, e2, e3, e4, e5, e6, e7, e8}, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 9n, Game.East{}, B.plain(12n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.E{}, F.Z{a, r, h, l, F.Pot{e0, en, e2, e3, e4, e5, e6, e7, e8}, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}:
  match en:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, h, l, F.Pot{e0, 10n, e2, e3, e4, e5, e6, e7, e8}, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 9n, Game.East{}, B.plain(12n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.E{}, F.Z{a, r, h, l, F.Pot{e0, 10n, e2, e3, e4, e5, e6, e7, e8}, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}, A.false_true(ok))
    case 11n++en:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, h, l, F.Pot{e0, 11n+en, e2, e3, e4, e5, e6, e7, e8}, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 9n, Game.East{}, B.plain(12n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.E{}, F.Z{a, r, h, l, F.Pot{e0, 11n+en, e2, e3, e4, e5, e6, e7, e8}, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}, A.false_true(ok))

def sand_east_hands(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, z: F.Z, +ok: {room(En.Sand{}, F.E{}, z) == True{} : Bool}) -> {hands(t, lu, kk, b, z, todo, 9n, Game.East{}, B.plain(12n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.E{}, z), todo) : B.Work}:
  match z:
    case F.Z{+a, +r, +h, +l, F.Pot{+e0, +en, +e2, +e3, +e4, +e5, +e6, +e7, +e8}, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      sand_east_hands_at(t, lu, b, kk, todo, en, e0, e2, e3, e4, e5, e6, e7, e8, a, r, h, l, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold, ok)

def six_coal_a_takes_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, an: Nat, +a1: Nat, +a2: Nat, +a3: U32, +a4: Nat, +a5: Nat, +a6: Bool, +a7: Nat, +a8: U32, +r: F.Pot, +h: F.Pot, +l: F.Pot, +e: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat) ->
    {takes(t, lu, b, F.Z{F.Pot{an, a1, a2, a3, a4, a5, a6, a7, a8}, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, 1n, Game.West{}, B.plain(2n), M.Coal{}) == room(En.Coal{}, F.A{}, F.Z{F.Pot{an, a1, a2, a3, a4, a5, a6, a7, a8}, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) : Bool}:
  match an:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n++an:
      {==}

# The unloader 6 gives coal to A.
def six_coal_a_takes(+t: M.Timing, +lu: B.Luck, +b: F.Beat, z: F.Z) -> {takes(t, lu, b, z, 1n, Game.West{}, B.plain(2n), M.Coal{}) == room(En.Coal{}, F.A{}, z) : Bool}:
  match z:
    case F.Z{F.Pot{+an, +a1, +a2, +a3, +a4, +a5, +a6, +a7, +a8}, +r, +h, +l, +e, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      six_coal_a_takes_at(t, lu, b, an, a1, a2, a3, a4, a5, a6, a7, a8, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold)

def six_coal_a_hands_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, an: Nat, +a1: Nat, +a2: Nat, +a3: U32, +a4: Nat, +a5: Nat, +a6: Bool, +a7: Nat, +a8: U32, +r: F.Pot, +h: F.Pot, +l: F.Pot, +e: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat, +ok: {room(En.Coal{}, F.A{}, F.Z{F.Pot{an, a1, a2, a3, a4, a5, a6, a7, a8}, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) == True{} : Bool}) ->
    {hands(t, lu, kk, b, F.Z{F.Pot{an, a1, a2, a3, a4, a5, a6, a7, a8}, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 1n, Game.West{}, B.plain(2n), M.Coal{}) == F.work_at(b, fed(En.Coal{}, F.A{}, F.Z{F.Pot{an, a1, a2, a3, a4, a5, a6, a7, a8}, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}:
  match an:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{F.Pot{10n, a1, a2, a3, a4, a5, a6, a7, a8}, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 1n, Game.West{}, B.plain(2n), M.Coal{}) == F.work_at(b, fed(En.Coal{}, F.A{}, F.Z{F.Pot{10n, a1, a2, a3, a4, a5, a6, a7, a8}, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}, A.false_true(ok))
    case 11n++an:
      Empty.absurd({hands(t, lu, kk, b, F.Z{F.Pot{11n+an, a1, a2, a3, a4, a5, a6, a7, a8}, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 1n, Game.West{}, B.plain(2n), M.Coal{}) == F.work_at(b, fed(En.Coal{}, F.A{}, F.Z{F.Pot{11n+an, a1, a2, a3, a4, a5, a6, a7, a8}, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}, A.false_true(ok))

def six_coal_a_hands(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, z: F.Z, +ok: {room(En.Coal{}, F.A{}, z) == True{} : Bool}) -> {hands(t, lu, kk, b, z, todo, 1n, Game.West{}, B.plain(2n), M.Coal{}) == F.work_at(b, fed(En.Coal{}, F.A{}, z), todo) : B.Work}:
  match z:
    case F.Z{F.Pot{+an, +a1, +a2, +a3, +a4, +a5, +a6, +a7, +a8}, +r, +h, +l, +e, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      six_coal_a_hands_at(t, lu, b, kk, todo, an, a1, a2, a3, a4, a5, a6, a7, a8, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold, ok)

def six_coal_r_takes_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, rn: Nat, +r1: Nat, +r2: Nat, +r3: U32, +r4: Nat, +r5: Nat, +r6: Bool, +r7: Nat, +r8: U32, +a: F.Pot, +h: F.Pot, +l: F.Pot, +e: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat) ->
    {takes(t, lu, b, F.Z{a, F.Pot{rn, r1, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, 3n, Game.East{}, B.plain(2n), M.Coal{}) == room(En.Coal{}, F.R{}, F.Z{a, F.Pot{rn, r1, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) : Bool}:
  match rn:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n++rn:
      {==}

# The unloader 6 gives coal to R.
def six_coal_r_takes(+t: M.Timing, +lu: B.Luck, +b: F.Beat, z: F.Z) -> {takes(t, lu, b, z, 3n, Game.East{}, B.plain(2n), M.Coal{}) == room(En.Coal{}, F.R{}, z) : Bool}:
  match z:
    case F.Z{+a, F.Pot{+rn, +r1, +r2, +r3, +r4, +r5, +r6, +r7, +r8}, +h, +l, +e, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      six_coal_r_takes_at(t, lu, b, rn, r1, r2, r3, r4, r5, r6, r7, r8, a, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold)

def six_coal_r_hands_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, rn: Nat, +r1: Nat, +r2: Nat, +r3: U32, +r4: Nat, +r5: Nat, +r6: Bool, +r7: Nat, +r8: U32, +a: F.Pot, +h: F.Pot, +l: F.Pot, +e: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat, +ok: {room(En.Coal{}, F.R{}, F.Z{a, F.Pot{rn, r1, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) == True{} : Bool}) ->
    {hands(t, lu, kk, b, F.Z{a, F.Pot{rn, r1, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 3n, Game.East{}, B.plain(2n), M.Coal{}) == F.work_at(b, fed(En.Coal{}, F.R{}, F.Z{a, F.Pot{rn, r1, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}:
  match rn:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, F.Pot{10n, r1, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 3n, Game.East{}, B.plain(2n), M.Coal{}) == F.work_at(b, fed(En.Coal{}, F.R{}, F.Z{a, F.Pot{10n, r1, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}, A.false_true(ok))
    case 11n++rn:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, F.Pot{11n+rn, r1, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 3n, Game.East{}, B.plain(2n), M.Coal{}) == F.work_at(b, fed(En.Coal{}, F.R{}, F.Z{a, F.Pot{11n+rn, r1, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}, A.false_true(ok))

def six_coal_r_hands(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, z: F.Z, +ok: {room(En.Coal{}, F.R{}, z) == True{} : Bool}) -> {hands(t, lu, kk, b, z, todo, 3n, Game.East{}, B.plain(2n), M.Coal{}) == F.work_at(b, fed(En.Coal{}, F.R{}, z), todo) : B.Work}:
  match z:
    case F.Z{+a, F.Pot{+rn, +r1, +r2, +r3, +r4, +r5, +r6, +r7, +r8}, +h, +l, +e, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      six_coal_r_hands_at(t, lu, b, kk, todo, rn, r1, r2, r3, r4, r5, r6, r7, r8, a, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold, ok)

def six_coal_h_takes_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, hn: Nat, +h1: Nat, +h2: Nat, +h3: U32, +h4: Nat, +h5: Nat, +h6: Bool, +h7: Nat, +h8: U32, +a: F.Pot, +r: F.Pot, +l: F.Pot, +e: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat) ->
    {takes(t, lu, b, F.Z{a, r, F.Pot{hn, h1, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, 5n, Game.North{}, B.plain(2n), M.Coal{}) == room(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{hn, h1, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) : Bool}:
  match hn:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n++hn:
      {==}

# The unloader 6 gives coal to H.
def six_coal_h_takes(+t: M.Timing, +lu: B.Luck, +b: F.Beat, z: F.Z) -> {takes(t, lu, b, z, 5n, Game.North{}, B.plain(2n), M.Coal{}) == room(En.Coal{}, F.H{}, z) : Bool}:
  match z:
    case F.Z{+a, +r, F.Pot{+hn, +h1, +h2, +h3, +h4, +h5, +h6, +h7, +h8}, +l, +e, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      six_coal_h_takes_at(t, lu, b, hn, h1, h2, h3, h4, h5, h6, h7, h8, a, r, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold)

def six_coal_h_hands_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, hn: Nat, +h1: Nat, +h2: Nat, +h3: U32, +h4: Nat, +h5: Nat, +h6: Bool, +h7: Nat, +h8: U32, +a: F.Pot, +r: F.Pot, +l: F.Pot, +e: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat, +ok: {room(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{hn, h1, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) == True{} : Bool}) ->
    {hands(t, lu, kk, b, F.Z{a, r, F.Pot{hn, h1, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 5n, Game.North{}, B.plain(2n), M.Coal{}) == F.work_at(b, fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{hn, h1, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}:
  match hn:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 5n, Game.North{}, B.plain(2n), M.Coal{}) == F.work_at(b, fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}, A.false_true(ok))
    case 11n++hn:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 5n, Game.North{}, B.plain(2n), M.Coal{}) == F.work_at(b, fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}, A.false_true(ok))

def six_coal_h_hands(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, z: F.Z, +ok: {room(En.Coal{}, F.H{}, z) == True{} : Bool}) -> {hands(t, lu, kk, b, z, todo, 5n, Game.North{}, B.plain(2n), M.Coal{}) == F.work_at(b, fed(En.Coal{}, F.H{}, z), todo) : B.Work}:
  match z:
    case F.Z{+a, +r, F.Pot{+hn, +h1, +h2, +h3, +h4, +h5, +h6, +h7, +h8}, +l, +e, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      six_coal_h_hands_at(t, lu, b, kk, todo, hn, h1, h2, h3, h4, h5, h6, h7, h8, a, r, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold, ok)

def eight_coal_r_takes_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, rn: Nat, +r1: Nat, +r2: Nat, +r3: U32, +r4: Nat, +r5: Nat, +r6: Bool, +r7: Nat, +r8: U32, +a: F.Pot, +h: F.Pot, +l: F.Pot, +e: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat) ->
    {takes(t, lu, b, F.Z{a, F.Pot{rn, r1, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, 3n, Game.South{}, B.plain(8n), M.Coal{}) == room(En.Coal{}, F.R{}, F.Z{a, F.Pot{rn, r1, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) : Bool}:
  match rn:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n++rn:
      {==}

# The unloader 8 gives coal to R.
def eight_coal_r_takes(+t: M.Timing, +lu: B.Luck, +b: F.Beat, z: F.Z) -> {takes(t, lu, b, z, 3n, Game.South{}, B.plain(8n), M.Coal{}) == room(En.Coal{}, F.R{}, z) : Bool}:
  match z:
    case F.Z{+a, F.Pot{+rn, +r1, +r2, +r3, +r4, +r5, +r6, +r7, +r8}, +h, +l, +e, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      eight_coal_r_takes_at(t, lu, b, rn, r1, r2, r3, r4, r5, r6, r7, r8, a, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold)

def eight_coal_r_hands_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, rn: Nat, +r1: Nat, +r2: Nat, +r3: U32, +r4: Nat, +r5: Nat, +r6: Bool, +r7: Nat, +r8: U32, +a: F.Pot, +h: F.Pot, +l: F.Pot, +e: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat, +ok: {room(En.Coal{}, F.R{}, F.Z{a, F.Pot{rn, r1, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) == True{} : Bool}) ->
    {hands(t, lu, kk, b, F.Z{a, F.Pot{rn, r1, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 3n, Game.South{}, B.plain(8n), M.Coal{}) == F.work_at(b, fed(En.Coal{}, F.R{}, F.Z{a, F.Pot{rn, r1, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}:
  match rn:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, F.Pot{10n, r1, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 3n, Game.South{}, B.plain(8n), M.Coal{}) == F.work_at(b, fed(En.Coal{}, F.R{}, F.Z{a, F.Pot{10n, r1, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}, A.false_true(ok))
    case 11n++rn:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, F.Pot{11n+rn, r1, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 3n, Game.South{}, B.plain(8n), M.Coal{}) == F.work_at(b, fed(En.Coal{}, F.R{}, F.Z{a, F.Pot{11n+rn, r1, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}, A.false_true(ok))

def eight_coal_r_hands(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, z: F.Z, +ok: {room(En.Coal{}, F.R{}, z) == True{} : Bool}) -> {hands(t, lu, kk, b, z, todo, 3n, Game.South{}, B.plain(8n), M.Coal{}) == F.work_at(b, fed(En.Coal{}, F.R{}, z), todo) : B.Work}:
  match z:
    case F.Z{+a, F.Pot{+rn, +r1, +r2, +r3, +r4, +r5, +r6, +r7, +r8}, +h, +l, +e, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      eight_coal_r_hands_at(t, lu, b, kk, todo, rn, r1, r2, r3, r4, r5, r6, r7, r8, a, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold, ok)

def eight_coal_h_takes_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, hn: Nat, +h1: Nat, +h2: Nat, +h3: U32, +h4: Nat, +h5: Nat, +h6: Bool, +h7: Nat, +h8: U32, +a: F.Pot, +r: F.Pot, +l: F.Pot, +e: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat) ->
    {takes(t, lu, b, F.Z{a, r, F.Pot{hn, h1, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, 5n, Game.West{}, B.plain(8n), M.Coal{}) == room(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{hn, h1, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) : Bool}:
  match hn:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n++hn:
      {==}

# The unloader 8 gives coal to H.
def eight_coal_h_takes(+t: M.Timing, +lu: B.Luck, +b: F.Beat, z: F.Z) -> {takes(t, lu, b, z, 5n, Game.West{}, B.plain(8n), M.Coal{}) == room(En.Coal{}, F.H{}, z) : Bool}:
  match z:
    case F.Z{+a, +r, F.Pot{+hn, +h1, +h2, +h3, +h4, +h5, +h6, +h7, +h8}, +l, +e, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      eight_coal_h_takes_at(t, lu, b, hn, h1, h2, h3, h4, h5, h6, h7, h8, a, r, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold)

def eight_coal_h_hands_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, hn: Nat, +h1: Nat, +h2: Nat, +h3: U32, +h4: Nat, +h5: Nat, +h6: Bool, +h7: Nat, +h8: U32, +a: F.Pot, +r: F.Pot, +l: F.Pot, +e: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat, +ok: {room(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{hn, h1, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) == True{} : Bool}) ->
    {hands(t, lu, kk, b, F.Z{a, r, F.Pot{hn, h1, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 5n, Game.West{}, B.plain(8n), M.Coal{}) == F.work_at(b, fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{hn, h1, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}:
  match hn:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 5n, Game.West{}, B.plain(8n), M.Coal{}) == F.work_at(b, fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{10n, h1, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}, A.false_true(ok))
    case 11n++hn:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 5n, Game.West{}, B.plain(8n), M.Coal{}) == F.work_at(b, fed(En.Coal{}, F.H{}, F.Z{a, r, F.Pot{11n+hn, h1, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}, A.false_true(ok))

def eight_coal_h_hands(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, z: F.Z, +ok: {room(En.Coal{}, F.H{}, z) == True{} : Bool}) -> {hands(t, lu, kk, b, z, todo, 5n, Game.West{}, B.plain(8n), M.Coal{}) == F.work_at(b, fed(En.Coal{}, F.H{}, z), todo) : B.Work}:
  match z:
    case F.Z{+a, +r, F.Pot{+hn, +h1, +h2, +h3, +h4, +h5, +h6, +h7, +h8}, +l, +e, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      eight_coal_h_hands_at(t, lu, b, kk, todo, hn, h1, h2, h3, h4, h5, h6, h7, h8, a, r, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold, ok)

def eight_coal_e_takes_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, en: Nat, +e1: Nat, +e2: Nat, +e3: U32, +e4: Nat, +e5: Nat, +e6: Bool, +e7: Nat, +e8: U32, +a: F.Pot, +r: F.Pot, +h: F.Pot, +l: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat) ->
    {takes(t, lu, b, F.Z{a, r, h, l, F.Pot{en, e1, e2, e3, e4, e5, e6, e7, e8}, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, 9n, Game.East{}, B.plain(8n), M.Coal{}) == room(En.Coal{}, F.E{}, F.Z{a, r, h, l, F.Pot{en, e1, e2, e3, e4, e5, e6, e7, e8}, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) : Bool}:
  match en:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n++en:
      {==}

# The unloader 8 gives coal to E.
def eight_coal_e_takes(+t: M.Timing, +lu: B.Luck, +b: F.Beat, z: F.Z) -> {takes(t, lu, b, z, 9n, Game.East{}, B.plain(8n), M.Coal{}) == room(En.Coal{}, F.E{}, z) : Bool}:
  match z:
    case F.Z{+a, +r, +h, +l, F.Pot{+en, +e1, +e2, +e3, +e4, +e5, +e6, +e7, +e8}, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      eight_coal_e_takes_at(t, lu, b, en, e1, e2, e3, e4, e5, e6, e7, e8, a, r, h, l, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold)

def eight_coal_e_hands_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, en: Nat, +e1: Nat, +e2: Nat, +e3: U32, +e4: Nat, +e5: Nat, +e6: Bool, +e7: Nat, +e8: U32, +a: F.Pot, +r: F.Pot, +h: F.Pot, +l: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat, +ok: {room(En.Coal{}, F.E{}, F.Z{a, r, h, l, F.Pot{en, e1, e2, e3, e4, e5, e6, e7, e8}, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) == True{} : Bool}) ->
    {hands(t, lu, kk, b, F.Z{a, r, h, l, F.Pot{en, e1, e2, e3, e4, e5, e6, e7, e8}, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 9n, Game.East{}, B.plain(8n), M.Coal{}) == F.work_at(b, fed(En.Coal{}, F.E{}, F.Z{a, r, h, l, F.Pot{en, e1, e2, e3, e4, e5, e6, e7, e8}, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}:
  match en:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, h, l, F.Pot{10n, e1, e2, e3, e4, e5, e6, e7, e8}, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 9n, Game.East{}, B.plain(8n), M.Coal{}) == F.work_at(b, fed(En.Coal{}, F.E{}, F.Z{a, r, h, l, F.Pot{10n, e1, e2, e3, e4, e5, e6, e7, e8}, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}, A.false_true(ok))
    case 11n++en:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, h, l, F.Pot{11n+en, e1, e2, e3, e4, e5, e6, e7, e8}, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 9n, Game.East{}, B.plain(8n), M.Coal{}) == F.work_at(b, fed(En.Coal{}, F.E{}, F.Z{a, r, h, l, F.Pot{11n+en, e1, e2, e3, e4, e5, e6, e7, e8}, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}, A.false_true(ok))

def eight_coal_e_hands(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, z: F.Z, +ok: {room(En.Coal{}, F.E{}, z) == True{} : Bool}) -> {hands(t, lu, kk, b, z, todo, 9n, Game.East{}, B.plain(8n), M.Coal{}) == F.work_at(b, fed(En.Coal{}, F.E{}, z), todo) : B.Work}:
  match z:
    case F.Z{+a, +r, +h, +l, F.Pot{+en, +e1, +e2, +e3, +e4, +e5, +e6, +e7, +e8}, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      eight_coal_e_hands_at(t, lu, b, kk, todo, en, e1, e2, e3, e4, e5, e6, e7, e8, a, r, h, l, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold, ok)

def six_sand_a_takes_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, an: Nat, +a0: Nat, +a2: Nat, +a3: U32, +a4: Nat, +a5: Nat, +a6: Bool, +a7: Nat, +a8: U32, +r: F.Pot, +h: F.Pot, +l: F.Pot, +e: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat) ->
    {takes(t, lu, b, F.Z{F.Pot{a0, an, a2, a3, a4, a5, a6, a7, a8}, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, 1n, Game.West{}, B.plain(2n), M.Sand{}) == room(En.Sand{}, F.A{}, F.Z{F.Pot{a0, an, a2, a3, a4, a5, a6, a7, a8}, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) : Bool}:
  match an:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n++an:
      {==}

# The unloader 6 gives sand to A.
def six_sand_a_takes(+t: M.Timing, +lu: B.Luck, +b: F.Beat, z: F.Z) -> {takes(t, lu, b, z, 1n, Game.West{}, B.plain(2n), M.Sand{}) == room(En.Sand{}, F.A{}, z) : Bool}:
  match z:
    case F.Z{F.Pot{+a0, +an, +a2, +a3, +a4, +a5, +a6, +a7, +a8}, +r, +h, +l, +e, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      six_sand_a_takes_at(t, lu, b, an, a0, a2, a3, a4, a5, a6, a7, a8, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold)

def six_sand_a_hands_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, an: Nat, +a0: Nat, +a2: Nat, +a3: U32, +a4: Nat, +a5: Nat, +a6: Bool, +a7: Nat, +a8: U32, +r: F.Pot, +h: F.Pot, +l: F.Pot, +e: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat, +ok: {room(En.Sand{}, F.A{}, F.Z{F.Pot{a0, an, a2, a3, a4, a5, a6, a7, a8}, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) == True{} : Bool}) ->
    {hands(t, lu, kk, b, F.Z{F.Pot{a0, an, a2, a3, a4, a5, a6, a7, a8}, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 1n, Game.West{}, B.plain(2n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.A{}, F.Z{F.Pot{a0, an, a2, a3, a4, a5, a6, a7, a8}, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}:
  match an:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{F.Pot{a0, 10n, a2, a3, a4, a5, a6, a7, a8}, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 1n, Game.West{}, B.plain(2n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.A{}, F.Z{F.Pot{a0, 10n, a2, a3, a4, a5, a6, a7, a8}, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}, A.false_true(ok))
    case 11n++an:
      Empty.absurd({hands(t, lu, kk, b, F.Z{F.Pot{a0, 11n+an, a2, a3, a4, a5, a6, a7, a8}, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 1n, Game.West{}, B.plain(2n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.A{}, F.Z{F.Pot{a0, 11n+an, a2, a3, a4, a5, a6, a7, a8}, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}, A.false_true(ok))

def six_sand_a_hands(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, z: F.Z, +ok: {room(En.Sand{}, F.A{}, z) == True{} : Bool}) -> {hands(t, lu, kk, b, z, todo, 1n, Game.West{}, B.plain(2n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.A{}, z), todo) : B.Work}:
  match z:
    case F.Z{F.Pot{+a0, +an, +a2, +a3, +a4, +a5, +a6, +a7, +a8}, +r, +h, +l, +e, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      six_sand_a_hands_at(t, lu, b, kk, todo, an, a0, a2, a3, a4, a5, a6, a7, a8, r, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold, ok)

def six_sand_r_takes_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, rn: Nat, +r0: Nat, +r2: Nat, +r3: U32, +r4: Nat, +r5: Nat, +r6: Bool, +r7: Nat, +r8: U32, +a: F.Pot, +h: F.Pot, +l: F.Pot, +e: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat) ->
    {takes(t, lu, b, F.Z{a, F.Pot{r0, rn, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, 3n, Game.East{}, B.plain(2n), M.Sand{}) == room(En.Sand{}, F.R{}, F.Z{a, F.Pot{r0, rn, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) : Bool}:
  match rn:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n++rn:
      {==}

# The unloader 6 gives sand to R.
def six_sand_r_takes(+t: M.Timing, +lu: B.Luck, +b: F.Beat, z: F.Z) -> {takes(t, lu, b, z, 3n, Game.East{}, B.plain(2n), M.Sand{}) == room(En.Sand{}, F.R{}, z) : Bool}:
  match z:
    case F.Z{+a, F.Pot{+r0, +rn, +r2, +r3, +r4, +r5, +r6, +r7, +r8}, +h, +l, +e, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      six_sand_r_takes_at(t, lu, b, rn, r0, r2, r3, r4, r5, r6, r7, r8, a, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold)

def six_sand_r_hands_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, rn: Nat, +r0: Nat, +r2: Nat, +r3: U32, +r4: Nat, +r5: Nat, +r6: Bool, +r7: Nat, +r8: U32, +a: F.Pot, +h: F.Pot, +l: F.Pot, +e: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat, +ok: {room(En.Sand{}, F.R{}, F.Z{a, F.Pot{r0, rn, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) == True{} : Bool}) ->
    {hands(t, lu, kk, b, F.Z{a, F.Pot{r0, rn, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 3n, Game.East{}, B.plain(2n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.R{}, F.Z{a, F.Pot{r0, rn, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}:
  match rn:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, F.Pot{r0, 10n, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 3n, Game.East{}, B.plain(2n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.R{}, F.Z{a, F.Pot{r0, 10n, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}, A.false_true(ok))
    case 11n++rn:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, F.Pot{r0, 11n+rn, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 3n, Game.East{}, B.plain(2n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.R{}, F.Z{a, F.Pot{r0, 11n+rn, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}, A.false_true(ok))

def six_sand_r_hands(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, z: F.Z, +ok: {room(En.Sand{}, F.R{}, z) == True{} : Bool}) -> {hands(t, lu, kk, b, z, todo, 3n, Game.East{}, B.plain(2n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.R{}, z), todo) : B.Work}:
  match z:
    case F.Z{+a, F.Pot{+r0, +rn, +r2, +r3, +r4, +r5, +r6, +r7, +r8}, +h, +l, +e, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      six_sand_r_hands_at(t, lu, b, kk, todo, rn, r0, r2, r3, r4, r5, r6, r7, r8, a, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold, ok)

def six_sand_h_takes_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, hn: Nat, +h0: Nat, +h2: Nat, +h3: U32, +h4: Nat, +h5: Nat, +h6: Bool, +h7: Nat, +h8: U32, +a: F.Pot, +r: F.Pot, +l: F.Pot, +e: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat) ->
    {takes(t, lu, b, F.Z{a, r, F.Pot{h0, hn, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, 5n, Game.North{}, B.plain(2n), M.Sand{}) == room(En.Sand{}, F.H{}, F.Z{a, r, F.Pot{h0, hn, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) : Bool}:
  match hn:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n++hn:
      {==}

# The unloader 6 gives sand to H.
def six_sand_h_takes(+t: M.Timing, +lu: B.Luck, +b: F.Beat, z: F.Z) -> {takes(t, lu, b, z, 5n, Game.North{}, B.plain(2n), M.Sand{}) == room(En.Sand{}, F.H{}, z) : Bool}:
  match z:
    case F.Z{+a, +r, F.Pot{+h0, +hn, +h2, +h3, +h4, +h5, +h6, +h7, +h8}, +l, +e, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      six_sand_h_takes_at(t, lu, b, hn, h0, h2, h3, h4, h5, h6, h7, h8, a, r, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold)

def six_sand_h_hands_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, hn: Nat, +h0: Nat, +h2: Nat, +h3: U32, +h4: Nat, +h5: Nat, +h6: Bool, +h7: Nat, +h8: U32, +a: F.Pot, +r: F.Pot, +l: F.Pot, +e: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat, +ok: {room(En.Sand{}, F.H{}, F.Z{a, r, F.Pot{h0, hn, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) == True{} : Bool}) ->
    {hands(t, lu, kk, b, F.Z{a, r, F.Pot{h0, hn, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 5n, Game.North{}, B.plain(2n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.H{}, F.Z{a, r, F.Pot{h0, hn, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}:
  match hn:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{h0, 10n, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 5n, Game.North{}, B.plain(2n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.H{}, F.Z{a, r, F.Pot{h0, 10n, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}, A.false_true(ok))
    case 11n++hn:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{h0, 11n+hn, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 5n, Game.North{}, B.plain(2n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.H{}, F.Z{a, r, F.Pot{h0, 11n+hn, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}, A.false_true(ok))

def six_sand_h_hands(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, z: F.Z, +ok: {room(En.Sand{}, F.H{}, z) == True{} : Bool}) -> {hands(t, lu, kk, b, z, todo, 5n, Game.North{}, B.plain(2n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.H{}, z), todo) : B.Work}:
  match z:
    case F.Z{+a, +r, F.Pot{+h0, +hn, +h2, +h3, +h4, +h5, +h6, +h7, +h8}, +l, +e, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      six_sand_h_hands_at(t, lu, b, kk, todo, hn, h0, h2, h3, h4, h5, h6, h7, h8, a, r, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold, ok)

def eight_sand_r_takes_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, rn: Nat, +r0: Nat, +r2: Nat, +r3: U32, +r4: Nat, +r5: Nat, +r6: Bool, +r7: Nat, +r8: U32, +a: F.Pot, +h: F.Pot, +l: F.Pot, +e: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat) ->
    {takes(t, lu, b, F.Z{a, F.Pot{r0, rn, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, 3n, Game.South{}, B.plain(8n), M.Sand{}) == room(En.Sand{}, F.R{}, F.Z{a, F.Pot{r0, rn, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) : Bool}:
  match rn:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n++rn:
      {==}

# The unloader 8 gives sand to R.
def eight_sand_r_takes(+t: M.Timing, +lu: B.Luck, +b: F.Beat, z: F.Z) -> {takes(t, lu, b, z, 3n, Game.South{}, B.plain(8n), M.Sand{}) == room(En.Sand{}, F.R{}, z) : Bool}:
  match z:
    case F.Z{+a, F.Pot{+r0, +rn, +r2, +r3, +r4, +r5, +r6, +r7, +r8}, +h, +l, +e, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      eight_sand_r_takes_at(t, lu, b, rn, r0, r2, r3, r4, r5, r6, r7, r8, a, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold)

def eight_sand_r_hands_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, rn: Nat, +r0: Nat, +r2: Nat, +r3: U32, +r4: Nat, +r5: Nat, +r6: Bool, +r7: Nat, +r8: U32, +a: F.Pot, +h: F.Pot, +l: F.Pot, +e: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat, +ok: {room(En.Sand{}, F.R{}, F.Z{a, F.Pot{r0, rn, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) == True{} : Bool}) ->
    {hands(t, lu, kk, b, F.Z{a, F.Pot{r0, rn, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 3n, Game.South{}, B.plain(8n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.R{}, F.Z{a, F.Pot{r0, rn, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}:
  match rn:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, F.Pot{r0, 10n, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 3n, Game.South{}, B.plain(8n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.R{}, F.Z{a, F.Pot{r0, 10n, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}, A.false_true(ok))
    case 11n++rn:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, F.Pot{r0, 11n+rn, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 3n, Game.South{}, B.plain(8n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.R{}, F.Z{a, F.Pot{r0, 11n+rn, r2, r3, r4, r5, r6, r7, r8}, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}, A.false_true(ok))

def eight_sand_r_hands(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, z: F.Z, +ok: {room(En.Sand{}, F.R{}, z) == True{} : Bool}) -> {hands(t, lu, kk, b, z, todo, 3n, Game.South{}, B.plain(8n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.R{}, z), todo) : B.Work}:
  match z:
    case F.Z{+a, F.Pot{+r0, +rn, +r2, +r3, +r4, +r5, +r6, +r7, +r8}, +h, +l, +e, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      eight_sand_r_hands_at(t, lu, b, kk, todo, rn, r0, r2, r3, r4, r5, r6, r7, r8, a, h, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold, ok)

def eight_sand_h_takes_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, hn: Nat, +h0: Nat, +h2: Nat, +h3: U32, +h4: Nat, +h5: Nat, +h6: Bool, +h7: Nat, +h8: U32, +a: F.Pot, +r: F.Pot, +l: F.Pot, +e: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat) ->
    {takes(t, lu, b, F.Z{a, r, F.Pot{h0, hn, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, 5n, Game.West{}, B.plain(8n), M.Sand{}) == room(En.Sand{}, F.H{}, F.Z{a, r, F.Pot{h0, hn, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) : Bool}:
  match hn:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n++hn:
      {==}

# The unloader 8 gives sand to H.
def eight_sand_h_takes(+t: M.Timing, +lu: B.Luck, +b: F.Beat, z: F.Z) -> {takes(t, lu, b, z, 5n, Game.West{}, B.plain(8n), M.Sand{}) == room(En.Sand{}, F.H{}, z) : Bool}:
  match z:
    case F.Z{+a, +r, F.Pot{+h0, +hn, +h2, +h3, +h4, +h5, +h6, +h7, +h8}, +l, +e, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      eight_sand_h_takes_at(t, lu, b, hn, h0, h2, h3, h4, h5, h6, h7, h8, a, r, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold)

def eight_sand_h_hands_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, hn: Nat, +h0: Nat, +h2: Nat, +h3: U32, +h4: Nat, +h5: Nat, +h6: Bool, +h7: Nat, +h8: U32, +a: F.Pot, +r: F.Pot, +l: F.Pot, +e: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat, +ok: {room(En.Sand{}, F.H{}, F.Z{a, r, F.Pot{h0, hn, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) == True{} : Bool}) ->
    {hands(t, lu, kk, b, F.Z{a, r, F.Pot{h0, hn, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 5n, Game.West{}, B.plain(8n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.H{}, F.Z{a, r, F.Pot{h0, hn, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}:
  match hn:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{h0, 10n, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 5n, Game.West{}, B.plain(8n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.H{}, F.Z{a, r, F.Pot{h0, 10n, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}, A.false_true(ok))
    case 11n++hn:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, F.Pot{h0, 11n+hn, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 5n, Game.West{}, B.plain(8n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.H{}, F.Z{a, r, F.Pot{h0, 11n+hn, h2, h3, h4, h5, h6, h7, h8}, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}, A.false_true(ok))

def eight_sand_h_hands(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, z: F.Z, +ok: {room(En.Sand{}, F.H{}, z) == True{} : Bool}) -> {hands(t, lu, kk, b, z, todo, 5n, Game.West{}, B.plain(8n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.H{}, z), todo) : B.Work}:
  match z:
    case F.Z{+a, +r, F.Pot{+h0, +hn, +h2, +h3, +h4, +h5, +h6, +h7, +h8}, +l, +e, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      eight_sand_h_hands_at(t, lu, b, kk, todo, hn, h0, h2, h3, h4, h5, h6, h7, h8, a, r, l, e, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold, ok)

def eight_sand_e_takes_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, en: Nat, +e0: Nat, +e2: Nat, +e3: U32, +e4: Nat, +e5: Nat, +e6: Bool, +e7: Nat, +e8: U32, +a: F.Pot, +r: F.Pot, +h: F.Pot, +l: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat) ->
    {takes(t, lu, b, F.Z{a, r, h, l, F.Pot{e0, en, e2, e3, e4, e5, e6, e7, e8}, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, 9n, Game.East{}, B.plain(8n), M.Sand{}) == room(En.Sand{}, F.E{}, F.Z{a, r, h, l, F.Pot{e0, en, e2, e3, e4, e5, e6, e7, e8}, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) : Bool}:
  match en:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      {==}
    case 11n++en:
      {==}

# The unloader 8 gives sand to E.
def eight_sand_e_takes(+t: M.Timing, +lu: B.Luck, +b: F.Beat, z: F.Z) -> {takes(t, lu, b, z, 9n, Game.East{}, B.plain(8n), M.Sand{}) == room(En.Sand{}, F.E{}, z) : Bool}:
  match z:
    case F.Z{+a, +r, +h, +l, F.Pot{+e0, +en, +e2, +e3, +e4, +e5, +e6, +e7, +e8}, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      eight_sand_e_takes_at(t, lu, b, en, e0, e2, e3, e4, e5, e6, e7, e8, a, r, h, l, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold)

def eight_sand_e_hands_at(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, en: Nat, +e0: Nat, +e2: Nat, +e3: U32, +e4: Nat, +e5: Nat, +e6: Bool, +e7: Nat, +e8: U32, +a: F.Pot, +r: F.Pot, +h: F.Pot, +l: F.Pot, +p: F.Tank, +y: F.Tank, +k: F.Strip, +c: F.Strip, +j: F.Strip, +i: F.Strip, +u: F.Arm, +v: F.Arm, +fj: B.Sides, +fi: B.Sides, +fg: B.Sides, +n1: Nat, +n2: Nat, +done: +List<Nat>, +sold: Nat, +ok: {room(En.Sand{}, F.E{}, F.Z{a, r, h, l, F.Pot{e0, en, e2, e3, e4, e5, e6, e7, e8}, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}) == True{} : Bool}) ->
    {hands(t, lu, kk, b, F.Z{a, r, h, l, F.Pot{e0, en, e2, e3, e4, e5, e6, e7, e8}, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 9n, Game.East{}, B.plain(8n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.E{}, F.Z{a, r, h, l, F.Pot{e0, en, e2, e3, e4, e5, e6, e7, e8}, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}:
  match en:
    case 0n:
      {==}
    case 1n:
      {==}
    case 2n:
      {==}
    case 3n:
      {==}
    case 4n:
      {==}
    case 5n:
      {==}
    case 6n:
      {==}
    case 7n:
      {==}
    case 8n:
      {==}
    case 9n:
      {==}
    case 10n:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, h, l, F.Pot{e0, 10n, e2, e3, e4, e5, e6, e7, e8}, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 9n, Game.East{}, B.plain(8n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.E{}, F.Z{a, r, h, l, F.Pot{e0, 10n, e2, e3, e4, e5, e6, e7, e8}, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}, A.false_true(ok))
    case 11n++en:
      Empty.absurd({hands(t, lu, kk, b, F.Z{a, r, h, l, F.Pot{e0, 11n+en, e2, e3, e4, e5, e6, e7, e8}, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}, todo, 9n, Game.East{}, B.plain(8n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.E{}, F.Z{a, r, h, l, F.Pot{e0, 11n+en, e2, e3, e4, e5, e6, e7, e8}, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold}), todo) : B.Work}, A.false_true(ok))

def eight_sand_e_hands(+t: M.Timing, +lu: B.Luck, +b: F.Beat, +kk: B.Tick, +todo: +List<Nat>, z: F.Z, +ok: {room(En.Sand{}, F.E{}, z) == True{} : Bool}) -> {hands(t, lu, kk, b, z, todo, 9n, Game.East{}, B.plain(8n), M.Sand{}) == F.work_at(b, fed(En.Sand{}, F.E{}, z), todo) : B.Work}:
  match z:
    case F.Z{+a, +r, +h, +l, F.Pot{+e0, +en, +e2, +e3, +e4, +e5, +e6, +e7, +e8}, +p, +y, +k, +c, +j, +i, +u, +v, +fj, +fi, +fg, +n1, +n2, +done, +sold}:
      eight_sand_e_hands_at(t, lu, b, kk, todo, en, e0, e2, e3, e4, e5, e6, e7, e8, a, r, h, l, p, y, k, c, j, i, u, v, fj, fi, fg, n1, n2, done, sold, ok)

