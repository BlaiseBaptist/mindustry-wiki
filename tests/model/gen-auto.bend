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

# GenAutoOk.ok on prints of the banks, worked out by the kernel. Written by explore/genauto/cert.py and by hand below.

# k1-3x2
def press1() -> Up.Print:
  Up.Print{0n, 0n, G.Design{G.Layout{20n, 20n, [G.Tile{G.Factory{Rs.graphite_press()}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 2n, 1n, Game.West{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 2n, 0n, Game.East{}, None{}, None{}, []}]},
    [G.Inlet{2n, 1n, Game.East{}, 1n, R.Rate{0n, 0n}}],
    [P.Outlet{2n, 0n, Game.East{}}], []}}

def cert_press1() -> C.Cert:
  C.Cert{[C.Make{False{}, False{}, 2n, 3n, Nil{}, 0n, 0n},
    C.Head{False{}, 1n, False{}, Dr.D0{}, 0n},
    C.Drain{False{}, False{}, False{}, Dr.D0{}, 0n},
    C.Idle{False{}},
    C.Idle{False{}}],
    [C.Line{1n, [1n], C.Onto{False{}}}], [2n], 1n, 4n, 1n}

def ok_press1() -> M.Yes(Ok.ok(Rs.graphite(), press1(), cert_press1())):
  {==}

# k1-4x2
def kiln1() -> Up.Print:
  Up.Print{0n, 0n, G.Design{G.Layout{20n, 20n, [G.Tile{G.Factory{Rs.kiln()}, 1n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 0n, 1n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 3n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}]}]},
    [G.Inlet{0n, 0n, Game.West{}, 0n, R.Rate{0n, 0n}}, G.Inlet{0n, 1n, Game.West{}, 2n, R.Rate{0n, 0n}}],
    [P.Outlet{3n, 0n, Game.East{}}], [Game.Link{3n, 1n}]}}

def cert_kiln1() -> C.Cert:
  C.Cert{[C.Make{False{}, False{}, 3n, 3n, Nil{}, 0n, 0n},
    C.Head{False{}, 0n, False{}, Dr.D0{}, 0n},
    C.Head{False{}, 2n, False{}, Dr.D0{}, 0n},
    C.Drain{False{}, False{}, False{}, Dr.D0{}, 0n},
    C.Rest{},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}}],
    [C.Line{0n, [1n], C.Onto{False{}}}, C.Line{2n, [2n], C.Onto{False{}}}], [3n], 1n, 6n, 1n}

def ok_kiln1() -> M.Yes(Ok.ok(Rs.metaglass(), kiln1(), cert_kiln1())):
  {==}

# k3-6x3-fast
def kiln3() -> Up.Print:
  Up.Print{0n, 0n, G.Design{G.Layout{20n, 20n, [G.Tile{G.Factory{Rs.kiln()}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.kiln()}, 4n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.kiln()}, 2n, 1n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 0n, 2n, Game.North{}, None{}, None{}, []},
    G.Tile{G.Titanium{}, 4n, 2n, Game.North{}, None{}, None{}, []},
    G.Tile{G.Overflow{}, 2n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Sorter{}, 3n, 0n, Game.East{}, Some{2n}, None{}, []},
    G.Tile{G.Node{}, 1n, 2n, Game.East{}, None{}, None{}, [Game.Link{4n, 0n}]}]},
    [G.Inlet{3n, 0n, Game.South{}, 0n, R.Rate{0n, 0n}}, G.Inlet{2n, 0n, Game.South{}, 2n, R.Rate{0n, 0n}}],
    [P.Outlet{0n, 2n, Game.North{}}, P.Outlet{4n, 2n, Game.North{}}], [Game.Link{1n, 2n}]}}

def cert_kiln3() -> C.Cert:
  C.Cert{[C.Make{False{}, False{}, 3n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 4n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 4n, 2n, Nil{}, 0n, 0n},
    C.Drain{False{}, False{}, False{}, Dr.D0{}, 0n},
    C.Drain{False{}, True{}, True{}, Dr.D0{}, 0n},
    C.Rest{},
    C.Rest{},
    C.Rest{},
    C.Head{False{}, 0n, True{}, Dr.D0{}, 0n},
    C.Head{False{}, 2n, True{}, Dr.D0{}, 0n},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}}],
    [C.Line{0n, [8n], C.Onto{True{}}}, C.Line{2n, [9n], C.Onto{True{}}}], [3n, 4n], 3n, 10n, 1n}

def ok_kiln3() -> M.Yes(Ok.ok(Rs.metaglass(), kiln3(), cert_kiln3())):
  {==}

# k1-4x2
def pyra1() -> Up.Print:
  Up.Print{0n, 0n, G.Design{G.Layout{20n, 20n, [G.Tile{G.Factory{Rs.pyratite_mixer()}, 1n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Inverted{}, 0n, 1n, Game.East{}, Some{2n}, None{}, []},
    G.Tile{G.Conveyor{}, 3n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Node{}, 3n, 1n, Game.East{}, None{}, None{}, []}]},
    [G.Inlet{0n, 0n, Game.West{}, 1n, R.Rate{0n, 0n}}, G.Inlet{0n, 1n, Game.West{}, 0n, R.Rate{0n, 0n}}, G.Inlet{0n, 1n, Game.North{}, 2n, R.Rate{0n, 0n}}],
    [P.Outlet{3n, 0n, Game.East{}}], [Game.Link{3n, 1n}]}}

def cert_pyra1() -> C.Cert:
  C.Cert{[C.Make{False{}, False{}, 3n, 3n, Nil{}, 0n, 0n},
    C.Head{False{}, 1n, False{}, Dr.D0{}, 0n},
    C.Rest{},
    C.Drain{False{}, False{}, False{}, Dr.D0{}, 0n},
    C.Rest{},
    C.Head{False{}, 0n, True{}, Dr.D0{}, 0n},
    C.Head{False{}, 2n, True{}, Dr.D0{}, 0n},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}}],
    [C.Line{1n, [1n], C.Onto{False{}}}, C.Line{0n, [5n], C.Onto{True{}}}, C.Line{2n, [6n], C.Onto{True{}}}], [3n], 1n, 8n, 0n}

def ok_pyra1() -> M.Yes(Ok.ok(Rs.pyratite(), pyra1(), cert_pyra1())):
  {==}

# k1-4x2
def weaver1() -> Up.Print:
  Up.Print{0n, 0n, G.Design{G.Layout{20n, 20n, [G.Tile{G.Factory{Rs.phase_weaver()}, 1n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Titanium{}, 0n, 1n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 3n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}]}]},
    [G.Inlet{0n, 0n, Game.West{}, 1n, R.Rate{0n, 0n}}, G.Inlet{0n, 1n, Game.West{}, 0n, R.Rate{0n, 0n}}],
    [P.Outlet{3n, 0n, Game.East{}}], [Game.Link{3n, 1n}]}}

def cert_weaver1() -> C.Cert:
  C.Cert{[C.Make{False{}, False{}, 3n, 3n, Nil{}, 0n, 0n},
    C.Head{False{}, 1n, False{}, Dr.D0{}, 0n},
    C.Head{False{}, 0n, True{}, Dr.D0{}, 0n},
    C.Drain{False{}, False{}, False{}, Dr.D0{}, 0n},
    C.Rest{},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}}],
    [C.Line{1n, [1n], C.Onto{False{}}}, C.Line{0n, [2n], C.Onto{True{}}}], [3n], 1n, 6n, 0n}

def ok_weaver1() -> M.Yes(Ok.ok(Rs.phase_fabric(), weaver1(), cert_weaver1())):
  {==}

# k4-4x2
def pulv4() -> Up.Print:
  Up.Print{0n, 0n, G.Design{G.Layout{20n, 20n, [G.Tile{G.Factory{Rs.pulverizer()}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.pulverizer()}, 2n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.pulverizer()}, 0n, 1n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.pulverizer()}, 3n, 1n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Sorter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Node{}, 3n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{0n, 1n}]},
    G.Tile{G.Underflow{}, 1n, 1n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Inverted{}, 2n, 1n, Game.East{}, Some{0n}, None{}, []}]},
    [G.Inlet{1n, 1n, Game.North{}, 1n, R.Rate{0n, 0n}}],
    [P.Outlet{1n, 0n, Game.South{}}, P.Outlet{2n, 1n, Game.North{}}], [Game.Link{3n, 0n}]}}

def cert_pulv4() -> C.Cert:
  C.Cert{[C.Make{False{}, False{}, 9n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 9n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 10n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 10n, 3n, Nil{}, 0n, 0n},
    C.Rest{},
    C.Rest{},
    C.Rest{},
    C.Rest{},
    C.Head{False{}, 1n, True{}, Dr.D0{}, 0n},
    C.Drain{False{}, False{}, False{}, Dr.D0{}, 0n},
    C.Drain{False{}, False{}, False{}, Dr.D0{}, 0n},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}}],
    [C.Line{1n, [8n], C.Onto{True{}}}], [9n, 10n], 4n, 9n, 0n}

def ok_pulv4() -> M.Yes(Ok.ok(Rs.sand(), pulv4(), cert_pulv4())):
  {==}

# k2-6x4
def surge2() -> Up.Print:
  Up.Print{0n, 0n, G.Design{G.Layout{20n, 20n, [G.Tile{G.Factory{Rs.surge_smelter()}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.surge_smelter()}, 3n, 1n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Overflow{}, 3n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Sorter{}, 4n, 0n, Game.East{}, Some{2n}, None{}, []},
    G.Tile{G.Overflow{}, 2n, 3n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Sorter{}, 1n, 3n, Game.East{}, Some{1n}, None{}, []},
    G.Tile{G.Node{}, 0n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 1n}]},
    G.Tile{G.Armored{}, 5n, 0n, Game.West{}, None{}, None{}, []}]},
    [G.Inlet{4n, 0n, Game.South{}, 0n, R.Rate{0n, 0n}}, G.Inlet{2n, 3n, Game.North{}, 1n, R.Rate{0n, 0n}}, G.Inlet{5n, 0n, Game.East{}, 2n, R.Rate{0n, 0n}}, G.Inlet{3n, 0n, Game.South{}, 3n, R.Rate{0n, 0n}}],
    [P.Outlet{1n, 3n, Game.North{}}], [Game.Link{0n, 3n}]}}

def cert_surge2() -> C.Cert:
  C.Cert{[C.Make{False{}, False{}, 11n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 11n, 3n, Nil{}, 0n, 0n},
    C.Rest{},
    C.Rest{},
    C.Rest{},
    C.Rest{},
    C.Rest{},
    C.Head{False{}, 2n, True{}, Dr.D0{}, 0n},
    C.Head{False{}, 0n, True{}, Dr.D0{}, 0n},
    C.Head{False{}, 1n, True{}, Dr.D0{}, 0n},
    C.Head{False{}, 3n, True{}, Dr.D0{}, 0n},
    C.Drain{False{}, False{}, False{}, Dr.D0{}, 0n},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}}],
    [C.Line{0n, [8n], C.Onto{True{}}}, C.Line{1n, [9n], C.Onto{True{}}}, C.Line{2n, [7n], C.Onto{True{}}}, C.Line{3n, [10n], C.Onto{True{}}}], [11n], 2n, 11n, 0n}

def ok_surge2() -> M.Yes(Ok.ok(Rs.surge_alloy(), surge2(), cert_surge2())):
  {==}

# crucible-k1-5x3
def cruc1() -> Up.Print:
  Up.Print{0n, 0n, G.Design{G.Layout{20n, 20n, [G.Tile{G.Factory{Rs.silicon_crucible()}, 1n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 4n, 2n, Game.West{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 4n, 1n, Game.West{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 4n, 0n, Game.West{}, None{}, None{}, []},
    G.Tile{G.Titanium{}, 0n, 0n, Game.West{}, None{}, None{}, []},
    G.Tile{G.Node{}, 0n, 1n, Game.East{}, None{}, None{}, [Game.Link{2n, 1n}]}]},
    [G.Inlet{4n, 2n, Game.East{}, 0n, R.Rate{0n, 0n}}, G.Inlet{4n, 1n, Game.East{}, 1n, R.Rate{0n, 0n}}, G.Inlet{4n, 0n, Game.East{}, 3n, R.Rate{0n, 0n}}],
    [P.Outlet{0n, 0n, Game.West{}}], [Game.Link{0n, 1n}]}}

def cert_cruc1() -> C.Cert:
  C.Cert{[C.Make{False{}, False{}, 4n, 2n, Nil{}, 0n, 0n},
    C.Head{False{}, 0n, False{}, Dr.D0{}, 0n},
    C.Head{False{}, 1n, False{}, Dr.D0{}, 0n},
    C.Head{False{}, 3n, False{}, Dr.D0{}, 0n},
    C.Drain{False{}, True{}, False{}, Dr.D0{}, 0n},
    C.Rest{},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}}],
    [C.Line{0n, [1n], C.Onto{False{}}}, C.Line{1n, [2n], C.Onto{False{}}}, C.Line{3n, [3n], C.Onto{False{}}}], [4n], 1n, 8n, 1n}

def ok_cruc1() -> M.Yes(Ok.ok(Rs.crucible_silicon(), cruc1(), cert_cruc1())):
  {==}

# k3 6x3 cost 185
def smelt3() -> Up.Print:
  Up.Print{0n, 0n, G.Design{G.Layout{20n, 20n, [G.Tile{G.Factory{Rs.silicon_smelter()}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.silicon_smelter()}, 4n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.silicon_smelter()}, 2n, 1n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 0n, 2n, Game.North{}, None{}, None{}, []},
    G.Tile{G.Conveyor{}, 4n, 2n, Game.North{}, None{}, None{}, []},
    G.Tile{G.Overflow{}, 2n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Sorter{}, 3n, 0n, Game.East{}, Some{0n}, None{}, []},
    G.Tile{G.Node{}, 1n, 2n, Game.East{}, None{}, None{}, [Game.Link{4n, 0n}]}]},
    [G.Inlet{3n, 0n, Game.South{}, 1n, R.Rate{0n, 0n}}, G.Inlet{2n, 0n, Game.South{}, 0n, R.Rate{0n, 0n}}],
    [P.Outlet{0n, 2n, Game.North{}}, P.Outlet{4n, 2n, Game.North{}}], [Game.Link{1n, 2n}]}}

def cert_smelt3() -> C.Cert:
  C.Cert{[C.Make{False{}, False{}, 3n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 4n, 5n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 4n, 3n, Nil{}, 0n, 0n},
    C.Drain{False{}, False{}, False{}, Dr.D0{}, 0n},
    C.Drain{False{}, False{}, True{}, Dr.D0{}, 0n},
    C.Rest{},
    C.Rest{},
    C.Rest{},
    C.Head{False{}, 1n, True{}, Dr.D0{}, 0n},
    C.Head{False{}, 0n, True{}, Dr.D0{}, 0n},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}}],
    [C.Line{1n, [8n], C.Onto{True{}}}, C.Line{0n, [9n], C.Onto{True{}}}], [3n, 4n], 3n, 10n, 0n}

def ok_smelt3() -> M.Yes(Ok.ok(Rs.silicon(), smelt3(), cert_smelt3())):
  {==}

# ---- Wrong certificates and prints ----

# The two lines the wrong way round.
def no_swap() -> M.No(Ok.ok(Rs.metaglass(), kiln1(), C.Cert{[C.Make{False{}, False{}, 3n, 3n, Nil{}, 0n, 0n},
    C.Head{False{}, 0n, False{}, Dr.D0{}, 0n},
    C.Head{False{}, 2n, False{}, Dr.D0{}, 0n},
    C.Drain{False{}, False{}, False{}, Dr.D0{}, 0n},
    C.Rest{},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}}],
    [C.Line{2n, [2n], C.Onto{False{}}}, C.Line{0n, [1n], C.Onto{False{}}}], [3n], 1n, 6n, 1n})):
  {==}

# The kiln made to say it has a craft that is never short.
def no_short() -> M.No(Ok.ok(Rs.metaglass(), kiln1(), C.Cert{[C.Make{False{}, False{}, 3n, 3n, Nil{}, 0n, 0n},
    C.Head{False{}, 0n, False{}, Dr.D0{}, 0n},
    C.Head{False{}, 2n, False{}, Dr.D0{}, 0n},
    C.Drain{False{}, False{}, False{}, Dr.D0{}, 0n},
    C.Rest{},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}}],
    [C.Line{0n, [1n], C.Onto{False{}}}, C.Line{2n, [2n], C.Onto{False{}}}], [3n], 1n, 6n, 0n})):
  {==}

# Entries of two rounds, too few for an outlet.
def no_rounds() -> M.No(Ok.ok(Rs.metaglass(), kiln1(), C.Cert{[C.Make{False{}, False{}, 3n, 2n, Nil{}, 0n, 0n},
    C.Head{False{}, 0n, False{}, Dr.D0{}, 0n},
    C.Head{False{}, 2n, False{}, Dr.D0{}, 0n},
    C.Drain{False{}, False{}, False{}, Dr.D0{}, 0n},
    C.Rest{},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}}],
    [C.Line{0n, [1n], C.Onto{False{}}}, C.Line{2n, [2n], C.Onto{False{}}}], [3n], 1n, 6n, 1n})):
  {==}

# Another recipe.
def no_recipe() -> M.No(Ok.ok(Rs.graphite(), kiln1(), cert_kiln1())):
  {==}

# k2-2x6
def kiln2() -> Up.Print:
  Up.Print{0n, 0n, G.Design{G.Layout{20n, 20n, [G.Tile{G.Factory{Rs.kiln()}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.kiln()}, 0n, 4n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Sorter{}, 0n, 2n, Game.East{}, Some{2n}, None{}, []},
    G.Tile{G.Conveyor{}, 1n, 2n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Inverted{}, 0n, 3n, Game.East{}, Some{2n}, None{}, []},
    G.Tile{G.Node{}, 1n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}]}]},
    [G.Inlet{0n, 2n, Game.West{}, 0n, R.Rate{0n, 0n}}, G.Inlet{0n, 3n, Game.West{}, 2n, R.Rate{0n, 0n}}],
    [P.Outlet{1n, 2n, Game.East{}}], [Game.Link{1n, 3n}]}}

def cert_kiln2() -> C.Cert:
  C.Cert{[C.Make{False{}, False{}, 3n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 3n, 3n, Nil{}, 0n, 0n},
    C.Rest{},
    C.Drain{False{}, False{}, False{}, Dr.D0{}, 0n},
    C.Rest{},
    C.Rest{},
    C.Head{False{}, 0n, True{}, Dr.D0{}, 0n},
    C.Head{False{}, 2n, True{}, Dr.D0{}, 0n},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}}],
    [C.Line{0n, [6n], C.Onto{True{}}}, C.Line{2n, [7n], C.Onto{True{}}}], [3n], 2n, 7n, 1n}

# No time to spare at the outlet, while a craft may be a tick short.
def no_kiln2() -> M.No(Ok.ok(Rs.metaglass(), kiln2(), cert_kiln2())):
  {==}

# k2-4x3-proved
def weaver2() -> Up.Print:
  Up.Print{0n, 0n, G.Design{G.Layout{20n, 20n, [G.Tile{G.Factory{Rs.phase_weaver()}, 2n, 1n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Factory{Rs.phase_weaver()}, 0n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Overflow{}, 2n, 0n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Sorter{}, 0n, 2n, Game.East{}, Some{2n}, None{}, []},
    G.Tile{G.Overflow{}, 1n, 2n, Game.East{}, None{}, None{}, []},
    G.Tile{G.Node{}, 3n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}]}]},
    [G.Inlet{0n, 2n, Game.North{}, 0n, R.Rate{0n, 0n}}, G.Inlet{1n, 2n, Game.North{}, 1n, R.Rate{0n, 0n}}],
    [P.Outlet{2n, 0n, Game.South{}}], [Game.Link{3n, 0n}]}}

def cert_weaver2() -> C.Cert:
  C.Cert{[C.Make{False{}, False{}, 8n, 3n, Nil{}, 0n, 0n},
    C.Make{False{}, False{}, 8n, 3n, Nil{}, 0n, 0n},
    C.Rest{},
    C.Rest{},
    C.Rest{},
    C.Rest{},
    C.Head{False{}, 0n, True{}, Dr.D0{}, 0n},
    C.Head{False{}, 1n, True{}, Dr.D0{}, 0n},
    C.Drain{False{}, False{}, False{}, Dr.D0{}, 0n},
    C.Idle{False{}},
    C.Idle{False{}},
    C.Idle{False{}}],
    [C.Line{0n, [6n], C.Onto{True{}}}, C.Line{1n, [7n], C.Onto{True{}}}], [8n], 2n, 7n, 0n}

# The stock of sand says too little (claude/bend2-gensums).
def no_weaver2() -> M.No(Ok.ok(Rs.phase_fabric(), weaver2(), cert_weaver2())):
  {==}
