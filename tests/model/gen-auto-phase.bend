import Base
import ../../model/Drift.bend as Dr
import ../../model/Game.bend as Game
import ../../model/GenAutoCert.bend as C
import ../../model/GenAutoOk.bend as Ok
import ../../model/GenBlocks.bend as G
import ../../model/GenRecipes.bend as Rs
import ../../model/GenUp.bend as Up
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R

# GenAutoOk.ok on prints with a phase conveyor at an inlet, worked out by the kernel. Written by explore/genphase/turned.py.

# k4-6x4
def south() -> Up.Print:
  Up.Print{0n, 0n, G.Design{G.Layout{20n, 20n, [G.Tile{G.Factory{Rs.blast_mixer()}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.blast_mixer()}, 4n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.blast_mixer()}, 1n, 2n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.blast_mixer()}, 3n, 2n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Armored{}, 2n, 0n, Game.North{}, None{}, None{}, []},
    G.Tile{G.Phase{}, 3n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Underflow{}, 2n, 1n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Underflow{}, 3n, 1n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 0n, 2n, Game.West{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 5n, 2n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Node{}, 0n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{4n, 0n}, Game.Link{3n, 2n}]}]},
    [G.Inlet{2n, 0n, Game.South{}, 0n, R.Rate{0n, 0n}}, G.Inlet{3n, 0n, Game.South{}, 2n, R.Rate{0n, 0n}}],
    [P.Outlet{0n, 2n, Game.West{}}, P.Outlet{5n, 2n, Game.East{}}], [Game.Link{0n, 3n}]}}

def cert_south() -> C.Cert:
  C.Cert{[C.Make{False{}, False{}, 8n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 9n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 8n, 5n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 9n, 5n, Nil{}, 0n, 0n},
    C.Head{False{}, 0n, True{}, Dr.D0{}, 0n},
    C.Tail{False{}, 2n, 0n, 0n, 0n, 11n, Game.South{}},
    C.Rest{},
    C.Rest{},
    C.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    C.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    C.Rest{},
    C.Link{False{}, 2n, 0n, False{}, False{}, 5n},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}}],
    [C.Line{0n, [4n], C.Onto{True{}}}, C.Line{2n, [11n, 5n], C.Thru{5n}}], [8n, 9n], 4n, 12n, 0n}

def ok_south() -> M.Yes(Ok.ok(Rs.blast_compound(), south(), cert_south())):
  {==}

# k4-6x4
def east() -> Up.Print:
  Up.Print{0n, 0n, G.Design{G.Layout{20n, 20n, [G.Tile{G.Factory{Rs.blast_mixer()}, 10n, 0n, Game.North{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.blast_mixer()}, 10n, 4n, Game.North{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.blast_mixer()}, 8n, 1n, Game.North{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.blast_mixer()}, 8n, 3n, Game.North{}, None{}, None{}, []},
    G.Tile{G.Armored{}, 11n, 2n, Game.West{}, None{}, None{}, []},
    G.Tile{G.Phase{}, 11n, 3n, Game.North{}, None{}, None{}, []},
    G.Tile{G.Underflow{}, 10n, 2n, Game.North{}, None{}, None{}, []},
    G.Tile{G.Underflow{}, 10n, 3n, Game.North{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 9n, 0n, Game.South{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 9n, 5n, Game.North{}, None{}, None{}, []},
    G.Tile{G.Node{}, 8n, 0n, Game.North{}, None{}, None{}, [Game.Link{10n, 0n}, Game.Link{10n, 4n}, Game.Link{8n, 3n}]}]},
    [G.Inlet{11n, 2n, Game.East{}, 0n, R.Rate{0n, 0n}}, G.Inlet{11n, 3n, Game.East{}, 2n, R.Rate{0n, 0n}}],
    [P.Outlet{9n, 0n, Game.South{}}, P.Outlet{9n, 5n, Game.North{}}], [Game.Link{8n, 0n}]}}

def cert_east() -> C.Cert:
  C.Cert{[C.Make{False{}, False{}, 8n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 9n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 8n, 5n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 9n, 5n, Nil{}, 0n, 0n},
    C.Head{False{}, 0n, True{}, Dr.D0{}, 0n},
    C.Tail{False{}, 2n, 0n, 0n, 0n, 11n, Game.East{}},
    C.Rest{},
    C.Rest{},
    C.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    C.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    C.Rest{},
    C.Link{False{}, 2n, 0n, False{}, False{}, 5n},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}}],
    [C.Line{0n, [4n], C.Onto{True{}}}, C.Line{2n, [11n, 5n], C.Thru{5n}}], [8n, 9n], 4n, 12n, 0n}

def ok_east() -> M.Yes(Ok.ok(Rs.blast_compound(), east(), cert_east())):
  {==}

# k4-6x4
def north() -> Up.Print:
  Up.Print{0n, 0n, G.Design{G.Layout{20n, 20n, [G.Tile{G.Factory{Rs.blast_mixer()}, 10n, 10n, Game.West{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.blast_mixer()}, 6n, 10n, Game.West{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.blast_mixer()}, 9n, 8n, Game.West{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.blast_mixer()}, 7n, 8n, Game.West{}, None{}, None{}, []},
    G.Tile{G.Armored{}, 9n, 11n, Game.South{}, None{}, None{}, []},
    G.Tile{G.Phase{}, 8n, 11n, Game.West{}, None{}, None{}, []},
    G.Tile{G.Underflow{}, 9n, 10n, Game.West{}, None{}, None{}, []},
    G.Tile{G.Underflow{}, 8n, 10n, Game.West{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 11n, 9n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 6n, 9n, Game.West{}, None{}, None{}, []},
    G.Tile{G.Node{}, 11n, 8n, Game.West{}, None{}, None{}, [Game.Link{10n, 10n}, Game.Link{6n, 10n}, Game.Link{7n, 8n}]}]},
    [G.Inlet{9n, 11n, Game.North{}, 0n, R.Rate{0n, 0n}}, G.Inlet{8n, 11n, Game.North{}, 2n, R.Rate{0n, 0n}}],
    [P.Outlet{11n, 9n, Game.East{}}, P.Outlet{6n, 9n, Game.West{}}], [Game.Link{11n, 8n}]}}

def cert_north() -> C.Cert:
  C.Cert{[C.Make{False{}, False{}, 8n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 9n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 8n, 5n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 9n, 5n, Nil{}, 0n, 0n},
    C.Head{False{}, 0n, True{}, Dr.D0{}, 0n},
    C.Tail{False{}, 2n, 0n, 0n, 0n, 11n, Game.North{}},
    C.Rest{},
    C.Rest{},
    C.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    C.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    C.Rest{},
    C.Link{False{}, 2n, 0n, False{}, False{}, 5n},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}}],
    [C.Line{0n, [4n], C.Onto{True{}}}, C.Line{2n, [11n, 5n], C.Thru{5n}}], [8n, 9n], 4n, 12n, 0n}

def ok_north() -> M.Yes(Ok.ok(Rs.blast_compound(), north(), cert_north())):
  {==}

# k4-6x4
def west() -> Up.Print:
  Up.Print{0n, 0n, G.Design{G.Layout{20n, 20n, [G.Tile{G.Factory{Rs.blast_mixer()}, 0n, 10n, Game.South{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.blast_mixer()}, 0n, 6n, Game.South{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.blast_mixer()}, 2n, 9n, Game.South{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.blast_mixer()}, 2n, 7n, Game.South{}, None{}, None{}, []},
    G.Tile{G.Armored{}, 0n, 9n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Phase{}, 0n, 8n, Game.South{}, None{}, None{}, []},
    G.Tile{G.Underflow{}, 1n, 9n, Game.South{}, None{}, None{}, []},
    G.Tile{G.Underflow{}, 1n, 8n, Game.South{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 2n, 11n, Game.North{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 2n, 6n, Game.South{}, None{}, None{}, []},
    G.Tile{G.Node{}, 3n, 11n, Game.South{}, None{}, None{}, [Game.Link{0n, 10n}, Game.Link{0n, 6n}, Game.Link{2n, 7n}]}]},
    [G.Inlet{0n, 9n, Game.West{}, 0n, R.Rate{0n, 0n}}, G.Inlet{0n, 8n, Game.West{}, 2n, R.Rate{0n, 0n}}],
    [P.Outlet{2n, 11n, Game.North{}}, P.Outlet{2n, 6n, Game.South{}}], [Game.Link{3n, 11n}]}}

def cert_west() -> C.Cert:
  C.Cert{[C.Make{False{}, False{}, 8n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 9n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 8n, 5n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 9n, 5n, Nil{}, 0n, 0n},
    C.Head{False{}, 0n, True{}, Dr.D0{}, 0n},
    C.Tail{False{}, 2n, 0n, 0n, 0n, 11n, Game.West{}},
    C.Rest{},
    C.Rest{},
    C.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    C.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    C.Rest{},
    C.Link{False{}, 2n, 0n, False{}, False{}, 5n},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}}],
    [C.Line{0n, [4n], C.Onto{True{}}}, C.Line{2n, [11n, 5n], C.Thru{5n}}], [8n, 9n], 4n, 12n, 0n}

def ok_west() -> M.Yes(Ok.ok(Rs.blast_compound(), west(), cert_west())):
  {==}

# k4 6x4 cost 277
def silicon4() -> Up.Print:
  Up.Print{0n, 0n, G.Design{G.Layout{20n, 20n, [G.Tile{G.Factory{Rs.silicon_smelter()}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.silicon_smelter()}, 4n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.silicon_smelter()}, 1n, 2n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.silicon_smelter()}, 3n, 2n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Armored{}, 2n, 0n, Game.North{}, None{}, None{}, []},
    G.Tile{G.Phase{}, 3n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Underflow{}, 2n, 1n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Underflow{}, 3n, 1n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 0n, 2n, Game.West{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 5n, 2n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Node{}, 0n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{4n, 0n}, Game.Link{3n, 2n}]}]},
    [G.Inlet{2n, 0n, Game.South{}, 1n, R.Rate{0n, 0n}}, G.Inlet{3n, 0n, Game.South{}, 0n, R.Rate{0n, 0n}}],
    [P.Outlet{0n, 2n, Game.West{}}, P.Outlet{5n, 2n, Game.East{}}], [Game.Link{0n, 3n}]}}

def cert_silicon4() -> C.Cert:
  C.Cert{[C.Make{False{}, False{}, 8n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 9n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 8n, 5n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 9n, 5n, Nil{}, 0n, 0n},
    C.Head{False{}, 1n, True{}, Dr.D0{}, 0n},
    C.Tail{False{}, 0n, 0n, 0n, 0n, 11n, Game.South{}},
    C.Rest{},
    C.Rest{},
    C.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    C.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    C.Rest{},
    C.Link{False{}, 0n, 0n, False{}, False{}, 5n},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}}],
    [C.Line{1n, [4n], C.Onto{True{}}}, C.Line{0n, [11n, 5n], C.Thru{5n}}], [8n, 9n], 4n, 12n, 0n}

def ok_silicon4() -> M.Yes(Ok.ok(Rs.silicon(), silicon4(), cert_silicon4())):
  {==}

# ---- Not ok: the first print with one thing wrong ----

# the link comes from another side
def no_side() -> M.No(Ok.ok(Rs.blast_compound(), south(), C.Cert{[C.Make{False{}, False{}, 8n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 9n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 8n, 5n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 9n, 5n, Nil{}, 0n, 0n},
    C.Head{False{}, 0n, True{}, Dr.D0{}, 0n},
    C.Tail{False{}, 2n, 0n, 0n, 0n, 11n, Game.North{}},
    C.Rest{},
    C.Rest{},
    C.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    C.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    C.Rest{},
    C.Link{False{}, 2n, 0n, False{}, False{}, 5n},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}}],
    [C.Line{0n, [4n], C.Onto{True{}}}, C.Line{2n, [11n, 5n], C.Thru{5n}}], [8n, 9n], 4n, 12n, 0n})):
  {==}

# the end is for the other item
def no_item() -> M.No(Ok.ok(Rs.blast_compound(), south(), C.Cert{[C.Make{False{}, False{}, 8n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 9n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 8n, 5n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 9n, 5n, Nil{}, 0n, 0n},
    C.Head{False{}, 0n, True{}, Dr.D0{}, 0n},
    C.Tail{False{}, 0n, 0n, 0n, 0n, 11n, Game.South{}},
    C.Rest{},
    C.Rest{},
    C.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    C.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    C.Rest{},
    C.Link{False{}, 2n, 0n, False{}, False{}, 5n},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}}],
    [C.Line{0n, [4n], C.Onto{True{}}}, C.Line{2n, [11n, 5n], C.Thru{5n}}], [8n, 9n], 4n, 12n, 0n})):
  {==}

# the end names another block
def no_from() -> M.No(Ok.ok(Rs.blast_compound(), south(), C.Cert{[C.Make{False{}, False{}, 8n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 9n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 8n, 5n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 9n, 5n, Nil{}, 0n, 0n},
    C.Head{False{}, 0n, True{}, Dr.D0{}, 0n},
    C.Tail{False{}, 2n, 0n, 0n, 0n, 4n, Game.South{}},
    C.Rest{},
    C.Rest{},
    C.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    C.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    C.Rest{},
    C.Link{False{}, 2n, 0n, False{}, False{}, 5n},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}}],
    [C.Line{0n, [4n], C.Onto{True{}}}, C.Line{2n, [11n, 5n], C.Thru{5n}}], [8n, 9n], 4n, 12n, 0n})):
  {==}

# the link names another block
def no_far() -> M.No(Ok.ok(Rs.blast_compound(), south(), C.Cert{[C.Make{False{}, False{}, 8n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 9n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 8n, 5n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 9n, 5n, Nil{}, 0n, 0n},
    C.Head{False{}, 0n, True{}, Dr.D0{}, 0n},
    C.Tail{False{}, 2n, 0n, 0n, 0n, 11n, Game.South{}},
    C.Rest{},
    C.Rest{},
    C.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    C.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    C.Rest{},
    C.Link{False{}, 2n, 0n, False{}, False{}, 4n},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}}],
    [C.Line{0n, [4n], C.Onto{True{}}}, C.Line{2n, [11n, 5n], C.Thru{5n}}], [8n, 9n], 4n, 12n, 0n})):
  {==}

# the end is said to do nothing
def no_kind() -> M.No(Ok.ok(Rs.blast_compound(), south(), C.Cert{[C.Make{False{}, False{}, 8n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 9n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 8n, 5n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 9n, 5n, Nil{}, 0n, 0n},
    C.Head{False{}, 0n, True{}, Dr.D0{}, 0n},
    C.Idle{False{}},
    C.Rest{},
    C.Rest{},
    C.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    C.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    C.Rest{},
    C.Link{False{}, 2n, 0n, False{}, False{}, 5n},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}}],
    [C.Line{0n, [4n], C.Onto{True{}}}, C.Line{2n, [11n, 5n], C.Thru{5n}}], [8n, 9n], 4n, 12n, 0n})):
  {==}

# the line is said to be the end alone
def no_lone() -> M.No(Ok.ok(Rs.blast_compound(), south(), C.Cert{[C.Make{False{}, False{}, 8n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 9n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 8n, 5n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 9n, 5n, Nil{}, 0n, 0n},
    C.Head{False{}, 0n, True{}, Dr.D0{}, 0n},
    C.Tail{False{}, 2n, 0n, 0n, 0n, 11n, Game.South{}},
    C.Rest{},
    C.Rest{},
    C.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    C.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    C.Rest{},
    C.Link{False{}, 2n, 0n, False{}, False{}, 5n},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}}],
    [C.Line{0n, [4n], C.Onto{True{}}}, C.Line{2n, [5n], C.Thru{5n}}], [8n, 9n], 4n, 12n, 0n})):
  {==}

# the line is said to start with a belt
def no_belt() -> M.No(Ok.ok(Rs.blast_compound(), south(), C.Cert{[C.Make{False{}, False{}, 8n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 9n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 8n, 5n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 9n, 5n, Nil{}, 0n, 0n},
    C.Head{False{}, 0n, True{}, Dr.D0{}, 0n},
    C.Tail{False{}, 2n, 0n, 0n, 0n, 11n, Game.South{}},
    C.Rest{},
    C.Rest{},
    C.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    C.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    C.Rest{},
    C.Link{False{}, 2n, 0n, False{}, False{}, 5n},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}}],
    [C.Line{0n, [4n], C.Onto{True{}}}, C.Line{2n, [11n], C.Onto{True{}}}], [8n, 9n], 4n, 12n, 0n})):
  {==}

# the node has no power from outside
# k4-6x4
def dark() -> Up.Print:
  Up.Print{0n, 0n, G.Design{G.Layout{20n, 20n, [G.Tile{G.Factory{Rs.blast_mixer()}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.blast_mixer()}, 4n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.blast_mixer()}, 1n, 2n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.blast_mixer()}, 3n, 2n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Armored{}, 2n, 0n, Game.North{}, None{}, None{}, []},
    G.Tile{G.Phase{}, 3n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Underflow{}, 2n, 1n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Underflow{}, 3n, 1n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 0n, 2n, Game.West{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 5n, 2n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Node{}, 0n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{4n, 0n}, Game.Link{3n, 2n}]}]},
    [G.Inlet{2n, 0n, Game.South{}, 0n, R.Rate{0n, 0n}}, G.Inlet{3n, 0n, Game.South{}, 2n, R.Rate{0n, 0n}}],
    [P.Outlet{0n, 2n, Game.West{}}, P.Outlet{5n, 2n, Game.East{}}], []}}

def no_dark() -> M.No(Ok.ok(Rs.blast_compound(), dark(), cert_south())):
  {==}
