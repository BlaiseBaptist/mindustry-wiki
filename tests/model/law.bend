import Base
import ../../model/Blocks.bend as B
import ../../model/Game.bend as Game
import ../../model/Law.bend as L
import ../../model/Machine.bend as M
import ../../model/Ports.bend as P
import ../../model/Rate.bend as R
import ../../model/Service.bend as V

# Written by explore/law/prints.py. The filed prints are legal under
# model/Law.bend; a print with two inlets per item where one is enough is not.
# main runs a print at more supply than it uses: a test, not a proof.

def p_4x2() -> B.Design:
  B.Design{B.Layout{4n, 2n, [
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{1n, 0n}]}]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, R.Rate{3n, 1n}},
     P.Inlet{0n, 1n, Game.West{}, M.Sand{}, R.Rate{3n, 0n}}],
    [P.Outlet{3n, 0n, Game.East{}}],
    [Game.Link{3n, 1n}]}

def p_4x2_ask() -> R.Request:
  R.Request{R.Rate{3n, 1n}, R.Rate{3n, 1n}, R.Rate{3n, 0n}}

def p_4x2_legal() -> {L.legal(p_4x2(), p_4x2_ask()) == True{} : Bool}:
  {==}

def p_k2_4x3() -> B.Design:
  B.Design{B.Layout{4n, 3n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Armored{}, 0n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Overflow{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 2n, 0n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}]}]},
    [P.Inlet{1n, 2n, Game.North{}, M.Coal{}, R.Rate{3n, 0n}},
     P.Inlet{0n, 2n, Game.West{}, M.Sand{}, R.Rate{6n, 0n}}],
    [P.Outlet{2n, 0n, Game.South{}}],
    [Game.Link{3n, 0n}]}

def p_k2_4x3_ask() -> R.Request:
  R.Request{R.Rate{3n, 0n}, R.Rate{3n, 0n}, R.Rate{6n, 0n}}

def p_k2_4x3_legal() -> {L.legal(p_k2_4x3(), p_k2_4x3_ask()) == True{} : Bool}:
  {==}

def p_k2_6x2() -> B.Design:
  B.Design{B.Layout{6n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 2n, 0n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 0n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}]},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 2n, 1n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Inverted{}, 3n, 1n, Game.East{}, Some{M.Sand{}}, None{}, []}]},
    [P.Inlet{2n, 1n, Game.North{}, M.Coal{}, R.Rate{3n, 0n}},
     P.Inlet{3n, 1n, Game.North{}, M.Sand{}, R.Rate{6n, 0n}}],
    [P.Outlet{2n, 0n, Game.South{}}],
    [Game.Link{3n, 0n}]}

def p_k2_6x2_ask() -> R.Request:
  R.Request{R.Rate{3n, 0n}, R.Rate{3n, 0n}, R.Rate{6n, 0n}}

def p_k2_6x2_legal() -> {L.legal(p_k2_6x2(), p_k2_6x2_ask()) == True{} : Bool}:
  {==}

def p_k2_2x6_cost127() -> B.Design:
  B.Design{B.Layout{2n, 6n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 0n, 2n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Conveyor{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 0n, 3n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Node{}, 1n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}]}]},
    [P.Inlet{0n, 2n, Game.West{}, M.Coal{}, R.Rate{3n, 0n}},
     P.Inlet{0n, 3n, Game.West{}, M.Sand{}, R.Rate{6n, 0n}}],
    [P.Outlet{1n, 2n, Game.East{}}],
    [Game.Link{1n, 3n}]}

def p_k2_2x6_cost127_ask() -> R.Request:
  R.Request{R.Rate{3n, 0n}, R.Rate{3n, 0n}, R.Rate{6n, 0n}}

def p_k2_2x6_cost127_legal() -> {L.legal(p_k2_2x6_cost127(), p_k2_2x6_cost127_ask()) == True{} : Bool}:
  {==}

def p_k3_6x3_cost185() -> B.Design:
  B.Design{B.Layout{6n, 3n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 2n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 4n, 2n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Overflow{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 3n, 0n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Node{}, 1n, 2n, Game.East{}, None{}, None{}, [Game.Link{4n, 0n}]}]},
    [P.Inlet{3n, 0n, Game.South{}, M.Coal{}, R.Rate{9n, 1n}},
     P.Inlet{2n, 0n, Game.South{}, M.Sand{}, R.Rate{9n, 0n}}],
    [P.Outlet{0n, 2n, Game.North{}},
     P.Outlet{4n, 2n, Game.North{}}],
    [Game.Link{1n, 2n}]}

def p_k3_6x3_cost185_ask() -> R.Request:
  R.Request{R.Rate{9n, 1n}, R.Rate{9n, 1n}, R.Rate{9n, 0n}}

def p_k3_6x3_cost185_legal() -> {L.legal(p_k3_6x3_cost185(), p_k3_6x3_cost185_ask()) == True{} : Bool}:
  {==}

def p_k3_9x2() -> B.Design:
  B.Design{B.Layout{9n, 2n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 2n, 0n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Inverted{}, 3n, 0n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 2n, 1n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 6n, 1n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Smelter{}, 7n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 1n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{7n, 0n}]}]},
    [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, R.Rate{9n, 1n}},
     P.Inlet{3n, 0n, Game.South{}, M.Sand{}, R.Rate{9n, 0n}}],
    [P.Outlet{2n, 1n, Game.North{}},
     P.Outlet{6n, 1n, Game.North{}}],
    [Game.Link{3n, 1n}]}

def p_k3_9x2_ask() -> R.Request:
  R.Request{R.Rate{9n, 1n}, R.Rate{9n, 1n}, R.Rate{9n, 0n}}

def p_k3_9x2_legal() -> {L.legal(p_k3_9x2(), p_k3_9x2_ask()) == True{} : Bool}:
  {==}

def p_k3_6x3() -> B.Design:
  B.Design{B.Layout{6n, 3n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 2n, Game.East{}, None{}, None{}, [Game.Link{4n, 0n}, Game.Link{2n, 1n}]},
      B.Tile{B.Titanium{}, 1n, 2n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 4n, 2n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, R.Rate{9n, 1n}},
     P.Inlet{3n, 0n, Game.South{}, M.Sand{}, R.Rate{9n, 0n}}],
    [P.Outlet{1n, 2n, Game.North{}},
     P.Outlet{4n, 2n, Game.North{}}],
    [Game.Link{0n, 2n}]}

def p_k3_6x3_ask() -> R.Request:
  R.Request{R.Rate{9n, 1n}, R.Rate{9n, 1n}, R.Rate{9n, 0n}}

def p_k3_6x3_legal() -> {L.legal(p_k3_6x3(), p_k3_6x3_ask()) == True{} : Bool}:
  {==}

def p_k4_6x4_cost277() -> B.Design:
  B.Design{B.Layout{6n, 4n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Armored{}, 2n, 0n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 3n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 2n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 5n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{4n, 0n}, Game.Link{3n, 2n}]}]},
    [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, R.Rate{6n, 0n}},
     P.Inlet{3n, 0n, Game.South{}, M.Sand{}, R.Rate{12n, 0n}}],
    [P.Outlet{0n, 2n, Game.West{}},
     P.Outlet{5n, 2n, Game.East{}}],
    [Game.Link{0n, 3n}]}

def p_k4_6x4_cost277_ask() -> R.Request:
  R.Request{R.Rate{6n, 0n}, R.Rate{6n, 0n}, R.Rate{12n, 0n}}

def p_k4_6x4_cost277_legal() -> {L.legal(p_k4_6x4_cost277(), p_k4_6x4_cost277_ask()) == True{} : Bool}:
  {==}

def p_k4_6x4() -> B.Design:
  B.Design{B.Layout{6n, 4n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 2n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 4n, 2n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{0n, 2n}]},
      B.Tile{B.Titanium{}, 5n, 2n, Game.South{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 2n, 3n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Overflow{}, 3n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 4n, 3n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 5n, 3n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{3n, 3n, Game.North{}, M.Coal{}, R.Rate{6n, 0n}},
     P.Inlet{5n, 3n, Game.East{}, M.Sand{}, R.Rate{12n, 0n}}],
    [P.Outlet{2n, 0n, Game.South{}},
     P.Outlet{2n, 3n, Game.North{}}],
    [Game.Link{4n, 2n}]}

def p_k4_6x4_ask() -> R.Request:
  R.Request{R.Rate{6n, 0n}, R.Rate{6n, 0n}, R.Rate{12n, 0n}}

def p_k4_6x4_legal() -> {L.legal(p_k4_6x4(), p_k4_6x4_ask()) == True{} : Bool}:
  {==}

def p_k5_7x4() -> B.Design:
  B.Design{B.Layout{7n, 4n, [
      B.Tile{B.Node{}, 0n, 0n, Game.East{}, None{}, None{}, [Game.Link{5n, 0n}, Game.Link{3n, 1n}, Game.Link{0n, 2n}, Game.Link{5n, 2n}]},
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 4n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 0n, 1n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 3n, 3n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Overflow{}, 4n, 3n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{4n, 3n, Game.North{}, M.Coal{}, R.Rate{15n, 1n}},
     P.Inlet{2n, 3n, Game.North{}, M.Sand{}, R.Rate{15n, 0n}}],
    [P.Outlet{4n, 0n, Game.South{}},
     P.Outlet{0n, 1n, Game.West{}},
     P.Outlet{3n, 3n, Game.North{}}],
    [Game.Link{0n, 0n}]}

def p_k5_7x4_ask() -> R.Request:
  R.Request{R.Rate{15n, 1n}, R.Rate{15n, 1n}, R.Rate{15n, 0n}}

def p_k5_7x4_legal() -> {L.legal(p_k5_7x4(), p_k5_7x4_ask()) == True{} : Bool}:
  {==}

def p_k6_8x4_eight() -> B.Design:
  B.Design{B.Layout{8n, 4n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Router{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Overflow{}, 7n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 2n, 1n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Sorter{}, 7n, 1n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 5n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{5n, 0n}, Game.Link{0n, 2n}]}]},
    [P.Inlet{7n, 0n, Game.South{}, M.Coal{}, R.Rate{8n, 0n}},
     P.Inlet{2n, 3n, Game.North{}, M.Sand{}, R.Rate{16n, 0n}}],
    [P.Outlet{2n, 0n, Game.South{}},
     P.Outlet{7n, 1n, Game.East{}}],
    [Game.Link{5n, 3n}]}

def p_k6_8x4_eight_ask() -> R.Request:
  R.Request{R.Rate{8n, 0n}, R.Rate{8n, 0n}, R.Rate{16n, 0n}}

def p_k6_8x4_eight_legal() -> {L.legal(p_k6_8x4_eight(), p_k6_8x4_eight_ask()) == True{} : Bool}:
  {==}

def p_k6_7x5() -> B.Design:
  B.Design{B.Layout{7n, 5n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 4n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 6n, 1n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{2n, 0n}, Game.Link{2n, 2n}, Game.Link{0n, 3n}, Game.Link{5n, 3n}]},
      B.Tile{B.Sorter{}, 0n, 2n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 6n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 4n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Junction{}, 2n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 3n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 4n, 4n, Game.East{}, Some{M.Coal{}}, None{}, []}]},
    [P.Inlet{4n, 4n, Game.North{}, M.Coal{}, R.Rate{9n, 0n}},
     P.Inlet{3n, 4n, Game.North{}, M.Sand{}, R.Rate{18n, 0n}}],
    [P.Outlet{4n, 0n, Game.South{}},
     P.Outlet{0n, 2n, Game.West{}},
     P.Outlet{6n, 2n, Game.East{}},
     P.Outlet{2n, 4n, Game.North{}}],
    [Game.Link{6n, 1n}]}

def p_k6_7x5_ask() -> R.Request:
  R.Request{R.Rate{9n, 0n}, R.Rate{9n, 0n}, R.Rate{18n, 0n}}

def p_k6_7x5_legal() -> {L.legal(p_k6_7x5(), p_k6_7x5_ask()) == True{} : Bool}:
  {==}

def p_k7_8x5() -> B.Design:
  B.Design{B.Layout{8n, 5n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 4n, 0n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Underflow{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 0n, 2n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Sorter{}, 1n, 2n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 2n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Sorter{}, 6n, 2n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Phase{}, 7n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 2n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{2n, 0n}, Game.Link{6n, 0n}, Game.Link{4n, 1n}, Game.Link{6n, 3n}]},
      B.Tile{B.Smelter{}, 3n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 4n, Game.East{}, Some{M.Silicon{}}, None{}, []}]},
    [P.Inlet{5n, 0n, Game.South{}, M.Coal{}, R.Rate{21n, 1n}},
     P.Inlet{7n, 2n, Game.East{}, M.Sand{}, R.Rate{21n, 0n}}],
    [P.Outlet{4n, 0n, Game.South{}},
     P.Outlet{0n, 2n, Game.West{}},
     P.Outlet{5n, 4n, Game.North{}}],
    [Game.Link{2n, 3n}]}

def p_k7_8x5_ask() -> R.Request:
  R.Request{R.Rate{21n, 1n}, R.Rate{21n, 1n}, R.Rate{21n, 0n}}

def p_k7_8x5_legal() -> {L.legal(p_k7_8x5(), p_k7_8x5_ask()) == True{} : Bool}:
  {==}

def p_k8_9x5() -> B.Design:
  B.Design{B.Layout{9n, 5n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 0n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 5n, 0n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Phase{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 7n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Router{}, 0n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Junction{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 4n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 7n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 8n, 2n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 6n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{3n, 0n}, Game.Link{7n, 0n}, Game.Link{2n, 2n}, Game.Link{0n, 3n}]},
      B.Tile{B.Smelter{}, 7n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 3n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 6n, 4n, Game.North{}, None{}, None{}, []}]},
    [P.Inlet{3n, 4n, Game.North{}, M.Coal{}, R.Rate{12n, 0n}},
     P.Inlet{6n, 0n, Game.South{}, M.Sand{}, R.Rate{24n, 0n}}],
    [P.Outlet{6n, 4n, Game.North{}},
     P.Outlet{5n, 0n, Game.South{}},
     P.Outlet{0n, 2n, Game.West{}},
     P.Outlet{8n, 2n, Game.East{}}],
    [Game.Link{6n, 3n}]}

def p_k8_9x5_ask() -> R.Request:
  R.Request{R.Rate{12n, 0n}, R.Rate{12n, 0n}, R.Rate{24n, 0n}}

def p_k8_9x5_legal() -> {L.legal(p_k8_9x5(), p_k8_9x5_ask()) == True{} : Bool}:
  {==}

def p_k9_10x5() -> B.Design:
  B.Design{B.Layout{10n, 5n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Overflow{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 8n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 9n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Node{}, 2n, 1n, Game.East{}, None{}, None{}, [Game.Link{6n, 0n}, Game.Link{8n, 1n}, Game.Link{6n, 2n}, Game.Link{0n, 3n}, Game.Link{4n, 3n}, Game.Link{8n, 3n}]},
      B.Tile{B.Overflow{}, 5n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 8n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 0n, 2n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Unloader{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 4n, 2n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 2n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 8n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 3n, 4n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Unloader{}, 6n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 7n, 4n, Game.East{}, Some{M.Silicon{}}, None{}, []}]},
    [P.Inlet{5n, 0n, Game.South{}, M.Coal{}, R.Rate{27n, 1n}},
     P.Inlet{2n, 4n, Game.North{}, M.Sand{}, R.Rate{27n, 0n}}],
    [P.Outlet{7n, 4n, Game.North{}},
     P.Outlet{9n, 0n, Game.South{}},
     P.Outlet{0n, 2n, Game.West{}},
     P.Outlet{2n, 0n, Game.South{}},
     P.Outlet{3n, 4n, Game.North{}}],
    [Game.Link{2n, 1n}]}

def p_k9_10x5_ask() -> R.Request:
  R.Request{R.Rate{27n, 1n}, R.Rate{27n, 1n}, R.Rate{27n, 0n}}

def p_k9_10x5_legal() -> {L.legal(p_k9_10x5(), p_k9_10x5_ask()) == True{} : Bool}:
  {==}

def p_k10_10x6() -> B.Design:
  B.Design{B.Layout{10n, 6n, [
      B.Tile{B.Sorter{}, 0n, 0n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Overflow{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 8n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Inverted{}, 9n, 0n, Game.East{}, Some{M.Coal{}}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 8n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 6n, 2n, Game.East{}, None{}, None{}, [Game.Link{2n, 0n}, Game.Link{0n, 1n}, Game.Link{8n, 1n}, Game.Link{2n, 3n}, Game.Link{8n, 3n}, Game.Link{0n, 4n}, Game.Link{4n, 4n}]},
      B.Tile{B.Unloader{}, 7n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 0n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 1n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 4n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 5n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 6n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 8n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Router{}, 2n, 5n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 3n, 5n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 6n, 5n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 7n, 5n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 8n, 5n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Overflow{}, 9n, 5n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{6n, 5n, Game.North{}, M.Coal{}, R.Rate{15n, 0n}},
     P.Inlet{5n, 0n, Game.South{}, M.Sand{}, R.Rate{30n, 0n}}],
    [P.Outlet{4n, 0n, Game.South{}},
     P.Outlet{9n, 5n, Game.East{}},
     P.Outlet{3n, 5n, Game.North{}},
     P.Outlet{9n, 0n, Game.East{}},
     P.Outlet{8n, 0n, Game.South{}},
     P.Outlet{0n, 0n, Game.South{}},
     P.Outlet{2n, 5n, Game.North{}},
     P.Outlet{0n, 0n, Game.West{}}],
    [Game.Link{6n, 2n}]}

def p_k10_10x6_ask() -> R.Request:
  R.Request{R.Rate{15n, 0n}, R.Rate{15n, 0n}, R.Rate{30n, 0n}}

def p_k10_10x6_legal() -> {L.legal(p_k10_10x6(), p_k10_10x6_ask()) == True{} : Bool}:
  {==}

def p_k2_cost126() -> B.Design:
  B.Design{B.Layout{3n, 4n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 2n, 0n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Overflow{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 2n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}]}]},
    [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, R.Rate{3n, 0n}},
     P.Inlet{2n, 1n, Game.East{}, M.Sand{}, R.Rate{6n, 0n}}],
    [P.Outlet{0n, 2n, Game.West{}}],
    [Game.Link{0n, 3n}]}

def p_k2_cost126_ask() -> R.Request:
  R.Request{R.Rate{3n, 0n}, R.Rate{3n, 0n}, R.Rate{6n, 0n}}

def p_k2_cost126_legal() -> {L.legal(p_k2_cost126(), p_k2_cost126_ask()) == True{} : Bool}:
  {==}

def p_k2_cost127() -> B.Design:
  B.Design{B.Layout{2n, 6n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 4n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 0n, 2n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Conveyor{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 0n, 3n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Node{}, 1n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}]}]},
    [P.Inlet{0n, 2n, Game.West{}, M.Coal{}, R.Rate{3n, 0n}},
     P.Inlet{0n, 3n, Game.West{}, M.Sand{}, R.Rate{6n, 0n}}],
    [P.Outlet{1n, 2n, Game.East{}}],
    [Game.Link{1n, 3n}]}

def p_k2_cost127_ask() -> R.Request:
  R.Request{R.Rate{3n, 0n}, R.Rate{3n, 0n}, R.Rate{6n, 0n}}

def p_k2_cost127_legal() -> {L.legal(p_k2_cost127(), p_k2_cost127_ask()) == True{} : Bool}:
  {==}

def p_k3_cost185() -> B.Design:
  B.Design{B.Layout{6n, 3n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 2n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 4n, 2n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Overflow{}, 2n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Sorter{}, 3n, 0n, Game.East{}, Some{M.Sand{}}, None{}, []},
      B.Tile{B.Node{}, 1n, 2n, Game.East{}, None{}, None{}, [Game.Link{4n, 0n}]}]},
    [P.Inlet{3n, 0n, Game.South{}, M.Coal{}, R.Rate{9n, 1n}},
     P.Inlet{2n, 0n, Game.South{}, M.Sand{}, R.Rate{9n, 0n}}],
    [P.Outlet{0n, 2n, Game.North{}},
     P.Outlet{4n, 2n, Game.North{}}],
    [Game.Link{1n, 2n}]}

def p_k3_cost185_ask() -> R.Request:
  R.Request{R.Rate{9n, 1n}, R.Rate{9n, 1n}, R.Rate{9n, 0n}}

def p_k3_cost185_legal() -> {L.legal(p_k3_cost185(), p_k3_cost185_ask()) == True{} : Bool}:
  {==}

def p_k4_cost277() -> B.Design:
  B.Design{B.Layout{6n, 4n, [
      B.Tile{B.Smelter{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 4n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 1n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Armored{}, 2n, 0n, Game.North{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 2n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Underflow{}, 3n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 2n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 5n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 0n, 3n, Game.East{}, None{}, None{}, [Game.Link{0n, 0n}, Game.Link{4n, 0n}, Game.Link{3n, 2n}]}]},
    [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, R.Rate{6n, 0n}},
     P.Inlet{3n, 0n, Game.South{}, M.Sand{}, R.Rate{12n, 0n}}],
    [P.Outlet{0n, 2n, Game.West{}},
     P.Outlet{5n, 2n, Game.East{}}],
    [Game.Link{0n, 3n}]}

def p_k4_cost277_ask() -> R.Request:
  R.Request{R.Rate{6n, 0n}, R.Rate{6n, 0n}, R.Rate{12n, 0n}}

def p_k4_cost277_legal() -> {L.legal(p_k4_cost277(), p_k4_cost277_ask()) == True{} : Bool}:
  {==}

def p_bridge_end() -> B.Design:
  B.Design{B.Layout{4n, 2n, [
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Bridge{}, 0n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 0n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Conveyor{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 3n, 1n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, R.Rate{3n, 1n}},
     P.Inlet{0n, 1n, Game.West{}, M.Sand{}, R.Rate{3n, 0n}}],
    [P.Outlet{3n, 0n, Game.East{}}],
    [Game.Link{3n, 1n}]}

def p_bridge_end_ask() -> R.Request:
  R.Request{R.Rate{3n, 1n}, R.Rate{3n, 1n}, R.Rate{3n, 0n}}

def p_bridge_end_legal() -> {L.legal(p_bridge_end(), p_bridge_end_ask()) == True{} : Bool}:
  {==}

def p_joined() -> B.Design:
  B.Design{B.Layout{14n, 4n, [
      B.Tile{B.Node{}, 0n, 0n, Game.East{}, None{}, None{}, [Game.Link{5n, 0n}, Game.Link{3n, 1n}, Game.Link{0n, 2n}, Game.Link{5n, 2n}]},
      B.Tile{B.Smelter{}, 1n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 3n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 4n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 0n, 1n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 3n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 0n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 2n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 5n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 2n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 3n, 3n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Overflow{}, 4n, 3n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Node{}, 13n, 0n, Game.East{}, None{}, None{}, [Game.Link{7n, 0n}, Game.Link{9n, 1n}, Game.Link{12n, 2n}, Game.Link{7n, 2n}]},
      B.Tile{B.Smelter{}, 11n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 10n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 9n, 0n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Smelter{}, 7n, 0n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Titanium{}, 13n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 9n, 1n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 12n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Unloader{}, 11n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Smelter{}, 7n, 2n, Game.East{}, None{}, None{}, []},
      B.Tile{B.Phase{}, 11n, 3n, Game.West{}, None{}, None{}, []},
      B.Tile{B.Inverted{}, 10n, 3n, Game.East{}, Some{M.Silicon{}}, None{}, []},
      B.Tile{B.Overflow{}, 9n, 3n, Game.East{}, None{}, None{}, []}]},
    [P.Inlet{4n, 3n, Game.North{}, M.Coal{}, R.Rate{15n, 1n}},
     P.Inlet{2n, 3n, Game.North{}, M.Sand{}, R.Rate{15n, 0n}},
     P.Inlet{9n, 3n, Game.North{}, M.Coal{}, R.Rate{15n, 1n}},
     P.Inlet{11n, 3n, Game.North{}, M.Sand{}, R.Rate{15n, 0n}}],
    [P.Outlet{4n, 0n, Game.South{}},
     P.Outlet{0n, 1n, Game.West{}},
     P.Outlet{3n, 3n, Game.North{}},
     P.Outlet{9n, 0n, Game.South{}},
     P.Outlet{13n, 1n, Game.East{}},
     P.Outlet{10n, 3n, Game.North{}}],
    [Game.Link{0n, 0n}]}

def p_joined_ask() -> R.Request:
  R.Request{R.Rate{15n, 0n}, R.Rate{31n, 0n}, R.Rate{31n, 0n}}

def p_joined_legal() -> {L.legal(p_joined(), p_joined_ask()) == False{} : Bool}:
  {==}

def p_joined_blocks_legal() -> {B.legal(p_joined(), p_joined_ask()) == True{} : Bool}:
  {==}

def upto(n: Nat, t: V.Tally<B.Live>) -> V.Tally<B.Live>:
  V.count(~B.Live, ~B.beat, n, t)

def fault_of(x: B.Live) -> Bool:
  match x:
    case B.Live{m, B.State{cells, order, levels, clock, warm, fault}}:
      fault

def silicon_of(t: V.Tally<B.Live>) -> Nat:
  match t:
    case V.Tally{a, b, c, s}:
      a

def told(+before: Nat, x: V.Tally<B.Live>) -> String:
  match x:
    case V.Tally{+a, b, c, s}:
      Nat.show(Nat.sub(a, before)) ++ (" " ++ Nat.show(M.ones(fault_of(s))))

def later(+t: V.Tally<B.Live>, +n: Nat) -> String:
  told(silicon_of(t), upto(n, t))

# name, supply, 1 if the law asks for this supply, silicon in n ticks after as many to start, fault
def show(+name: String, +d: B.Design, +rs: +List<R.Rate>, +q: R.Request, +t: M.Timing, +n: Nat) -> IO(Unit):
  IO.print(name ++ (" " ++ (Nat.show(M.ones(L.offers(d, rs, q))) ++ (" " ++
    later(upto(n, V.fresh(B.Live, B.init(B.Job{L.supplied(d, rs), t, B.no_luck()}))), n)))))

# A reversed order is an order of the 4x2's site; one that repeats a block is not.
def reversed_order() -> {L.is_order(L.Built{List.reverse(&2, Nat, L.filed_order(B.init(B.job(p_4x2()))))}, B.job(p_4x2())) == True{} : Bool}:
  {==}

def repeated_order() -> {L.is_order(L.Built{[0n, 0n]}, B.job(p_4x2())) == False{} : Bool}:
  {==}

# The law asks for 2 percent more than p_k2_cost126 uses; main shows it stop there.
def asked_126() -> {L.offers(p_k2_cost126(), [R.Rate{153n, 49n}, R.Rate{153n, 24n}], p_k2_cost126_ask()) == True{} : Bool}:
  {==}

# Not asked: less than is used, or more than a conveyor carries.
def too_little() -> {L.offers(p_k2_cost126(), [R.Rate{2n, 0n}], p_k2_cost126_ask()) == False{} : Bool}:
  {==}

def too_much() -> {L.offers(p_k2_cost126(), [R.Rate{5n, 0n}], p_k2_cost126_ask()) == False{} : Bool}:
  {==}

def main() -> IO(Unit):
  do IO<Unit>:
    show("p_4x2 x1 Nominal want 90", p_4x2(), [R.Rate{3n, 1n}, R.Rate{3n, 0n}], p_4x2_ask(), M.Nominal{}, 3600n)
    show("p_4x2 x1 Float want 90", p_4x2(), [R.Rate{3n, 1n}, R.Rate{3n, 0n}], p_4x2_ask(), M.Float{}, 3600n)
    show("p_4x2 x1.02 Nominal want 90", p_4x2(), [R.Rate{153n, 99n}, R.Rate{153n, 49n}], p_4x2_ask(), M.Nominal{}, 3600n)
    show("p_4x2 x1.02 Float want 90", p_4x2(), [R.Rate{153n, 99n}, R.Rate{153n, 49n}], p_4x2_ask(), M.Float{}, 3600n)
    show("p_4x2 x1.2 Nominal want 90", p_4x2(), [R.Rate{9n, 4n}, R.Rate{18n, 4n}], p_4x2_ask(), M.Nominal{}, 3600n)
    show("p_4x2 x1.2 Float want 90", p_4x2(), [R.Rate{9n, 4n}, R.Rate{18n, 4n}], p_4x2_ask(), M.Float{}, 3600n)
    show("p_4x2 coal-max Nominal want 90", p_4x2(), [R.Rate{4n, 0n}, R.Rate{3n, 0n}], p_4x2_ask(), M.Nominal{}, 3600n)
    show("p_4x2 coal-max Float want 90", p_4x2(), [R.Rate{4n, 0n}, R.Rate{3n, 0n}], p_4x2_ask(), M.Float{}, 3600n)
    show("p_4x2 sand-max Nominal want 90", p_4x2(), [R.Rate{3n, 1n}, R.Rate{4n, 0n}], p_4x2_ask(), M.Nominal{}, 3600n)
    show("p_4x2 sand-max Float want 90", p_4x2(), [R.Rate{3n, 1n}, R.Rate{4n, 0n}], p_4x2_ask(), M.Float{}, 3600n)
    show("p_4x2 both-max Nominal want 90", p_4x2(), [R.Rate{4n, 0n}, R.Rate{4n, 0n}], p_4x2_ask(), M.Nominal{}, 3600n)
    show("p_4x2 both-max Float want 90", p_4x2(), [R.Rate{4n, 0n}, R.Rate{4n, 0n}], p_4x2_ask(), M.Float{}, 3600n)
    show("p_k2_4x3 x1 Nominal want 180", p_k2_4x3(), [R.Rate{3n, 0n}, R.Rate{6n, 0n}], p_k2_4x3_ask(), M.Nominal{}, 3600n)
    show("p_k2_4x3 x1 Float want 180", p_k2_4x3(), [R.Rate{3n, 0n}, R.Rate{6n, 0n}], p_k2_4x3_ask(), M.Float{}, 3600n)
    show("p_k2_4x3 x1.02 Nominal want 180", p_k2_4x3(), [R.Rate{153n, 49n}, R.Rate{153n, 24n}], p_k2_4x3_ask(), M.Nominal{}, 3600n)
    show("p_k2_4x3 x1.02 Float want 180", p_k2_4x3(), [R.Rate{153n, 49n}, R.Rate{153n, 24n}], p_k2_4x3_ask(), M.Float{}, 3600n)
    show("p_k2_4x3 x1.2 Nominal want 180", p_k2_4x3(), [R.Rate{18n, 4n}, R.Rate{36n, 4n}], p_k2_4x3_ask(), M.Nominal{}, 3600n)
    show("p_k2_4x3 x1.2 Float want 180", p_k2_4x3(), [R.Rate{18n, 4n}, R.Rate{36n, 4n}], p_k2_4x3_ask(), M.Float{}, 3600n)
    show("p_k2_4x3 coal-max Nominal want 180", p_k2_4x3(), [R.Rate{11n, 0n}, R.Rate{6n, 0n}], p_k2_4x3_ask(), M.Nominal{}, 3600n)
    show("p_k2_4x3 coal-max Float want 180", p_k2_4x3(), [R.Rate{11n, 0n}, R.Rate{6n, 0n}], p_k2_4x3_ask(), M.Float{}, 3600n)
    show("p_k2_4x3 sand-max Nominal want 180", p_k2_4x3(), [R.Rate{3n, 0n}, R.Rate{11n, 0n}], p_k2_4x3_ask(), M.Nominal{}, 3600n)
    show("p_k2_4x3 sand-max Float want 180", p_k2_4x3(), [R.Rate{3n, 0n}, R.Rate{11n, 0n}], p_k2_4x3_ask(), M.Float{}, 3600n)
    show("p_k2_4x3 both-max Nominal want 180", p_k2_4x3(), [R.Rate{11n, 0n}, R.Rate{11n, 0n}], p_k2_4x3_ask(), M.Nominal{}, 3600n)
    show("p_k2_4x3 both-max Float want 180", p_k2_4x3(), [R.Rate{11n, 0n}, R.Rate{11n, 0n}], p_k2_4x3_ask(), M.Float{}, 3600n)
    show("p_k2_6x2 x1 Nominal want 180", p_k2_6x2(), [R.Rate{3n, 0n}, R.Rate{6n, 0n}], p_k2_6x2_ask(), M.Nominal{}, 3600n)
    show("p_k2_6x2 x1 Float want 180", p_k2_6x2(), [R.Rate{3n, 0n}, R.Rate{6n, 0n}], p_k2_6x2_ask(), M.Float{}, 3600n)
    show("p_k2_6x2 x1.02 Nominal want 180", p_k2_6x2(), [R.Rate{153n, 49n}, R.Rate{153n, 24n}], p_k2_6x2_ask(), M.Nominal{}, 3600n)
    show("p_k2_6x2 x1.02 Float want 180", p_k2_6x2(), [R.Rate{153n, 49n}, R.Rate{153n, 24n}], p_k2_6x2_ask(), M.Float{}, 3600n)
    show("p_k2_6x2 x1.2 Nominal want 180", p_k2_6x2(), [R.Rate{18n, 4n}, R.Rate{36n, 4n}], p_k2_6x2_ask(), M.Nominal{}, 3600n)
    show("p_k2_6x2 x1.2 Float want 180", p_k2_6x2(), [R.Rate{18n, 4n}, R.Rate{36n, 4n}], p_k2_6x2_ask(), M.Float{}, 3600n)
    show("p_k2_6x2 coal-max Nominal want 180", p_k2_6x2(), [R.Rate{11n, 0n}, R.Rate{6n, 0n}], p_k2_6x2_ask(), M.Nominal{}, 3600n)
    show("p_k2_6x2 coal-max Float want 180", p_k2_6x2(), [R.Rate{11n, 0n}, R.Rate{6n, 0n}], p_k2_6x2_ask(), M.Float{}, 3600n)
    show("p_k2_6x2 sand-max Nominal want 180", p_k2_6x2(), [R.Rate{3n, 0n}, R.Rate{11n, 0n}], p_k2_6x2_ask(), M.Nominal{}, 3600n)
    show("p_k2_6x2 sand-max Float want 180", p_k2_6x2(), [R.Rate{3n, 0n}, R.Rate{11n, 0n}], p_k2_6x2_ask(), M.Float{}, 3600n)
    show("p_k2_6x2 both-max Nominal want 180", p_k2_6x2(), [R.Rate{11n, 0n}, R.Rate{11n, 0n}], p_k2_6x2_ask(), M.Nominal{}, 3600n)
    show("p_k2_6x2 both-max Float want 180", p_k2_6x2(), [R.Rate{11n, 0n}, R.Rate{11n, 0n}], p_k2_6x2_ask(), M.Float{}, 3600n)
    show("p_k2_2x6_cost127 x1 Nominal want 180", p_k2_2x6_cost127(), [R.Rate{3n, 0n}, R.Rate{6n, 0n}], p_k2_2x6_cost127_ask(), M.Nominal{}, 3600n)
    show("p_k2_2x6_cost127 x1 Float want 180", p_k2_2x6_cost127(), [R.Rate{3n, 0n}, R.Rate{6n, 0n}], p_k2_2x6_cost127_ask(), M.Float{}, 3600n)
    show("p_k2_2x6_cost127 x1.02 Nominal want 180", p_k2_2x6_cost127(), [R.Rate{153n, 49n}, R.Rate{153n, 24n}], p_k2_2x6_cost127_ask(), M.Nominal{}, 3600n)
    show("p_k2_2x6_cost127 x1.02 Float want 180", p_k2_2x6_cost127(), [R.Rate{153n, 49n}, R.Rate{153n, 24n}], p_k2_2x6_cost127_ask(), M.Float{}, 3600n)
    show("p_k2_2x6_cost127 x1.2 Nominal want 180", p_k2_2x6_cost127(), [R.Rate{18n, 4n}, R.Rate{36n, 4n}], p_k2_2x6_cost127_ask(), M.Nominal{}, 3600n)
    show("p_k2_2x6_cost127 x1.2 Float want 180", p_k2_2x6_cost127(), [R.Rate{18n, 4n}, R.Rate{36n, 4n}], p_k2_2x6_cost127_ask(), M.Float{}, 3600n)
    show("p_k2_2x6_cost127 coal-max Nominal want 180", p_k2_2x6_cost127(), [R.Rate{11n, 0n}, R.Rate{6n, 0n}], p_k2_2x6_cost127_ask(), M.Nominal{}, 3600n)
    show("p_k2_2x6_cost127 coal-max Float want 180", p_k2_2x6_cost127(), [R.Rate{11n, 0n}, R.Rate{6n, 0n}], p_k2_2x6_cost127_ask(), M.Float{}, 3600n)
    show("p_k2_2x6_cost127 sand-max Nominal want 180", p_k2_2x6_cost127(), [R.Rate{3n, 0n}, R.Rate{11n, 0n}], p_k2_2x6_cost127_ask(), M.Nominal{}, 3600n)
    show("p_k2_2x6_cost127 sand-max Float want 180", p_k2_2x6_cost127(), [R.Rate{3n, 0n}, R.Rate{11n, 0n}], p_k2_2x6_cost127_ask(), M.Float{}, 3600n)
    show("p_k2_2x6_cost127 both-max Nominal want 180", p_k2_2x6_cost127(), [R.Rate{11n, 0n}, R.Rate{11n, 0n}], p_k2_2x6_cost127_ask(), M.Nominal{}, 3600n)
    show("p_k2_2x6_cost127 both-max Float want 180", p_k2_2x6_cost127(), [R.Rate{11n, 0n}, R.Rate{11n, 0n}], p_k2_2x6_cost127_ask(), M.Float{}, 3600n)
    show("p_k3_6x3_cost185 x1 Nominal want 270", p_k3_6x3_cost185(), [R.Rate{9n, 1n}, R.Rate{9n, 0n}], p_k3_6x3_cost185_ask(), M.Nominal{}, 3600n)
    show("p_k3_6x3_cost185 x1 Float want 270", p_k3_6x3_cost185(), [R.Rate{9n, 1n}, R.Rate{9n, 0n}], p_k3_6x3_cost185_ask(), M.Float{}, 3600n)
    show("p_k3_6x3_cost185 x1.02 Nominal want 270", p_k3_6x3_cost185(), [R.Rate{459n, 99n}, R.Rate{459n, 49n}], p_k3_6x3_cost185_ask(), M.Nominal{}, 3600n)
    show("p_k3_6x3_cost185 x1.02 Float want 270", p_k3_6x3_cost185(), [R.Rate{459n, 99n}, R.Rate{459n, 49n}], p_k3_6x3_cost185_ask(), M.Float{}, 3600n)
    show("p_k3_6x3_cost185 x1.2 Nominal want 270", p_k3_6x3_cost185(), [R.Rate{27n, 4n}, R.Rate{54n, 4n}], p_k3_6x3_cost185_ask(), M.Nominal{}, 3600n)
    show("p_k3_6x3_cost185 x1.2 Float want 270", p_k3_6x3_cost185(), [R.Rate{27n, 4n}, R.Rate{54n, 4n}], p_k3_6x3_cost185_ask(), M.Float{}, 3600n)
    show("p_k3_6x3_cost185 coal-max Nominal want 270", p_k3_6x3_cost185(), [R.Rate{11n, 0n}, R.Rate{9n, 0n}], p_k3_6x3_cost185_ask(), M.Nominal{}, 3600n)
    show("p_k3_6x3_cost185 coal-max Float want 270", p_k3_6x3_cost185(), [R.Rate{11n, 0n}, R.Rate{9n, 0n}], p_k3_6x3_cost185_ask(), M.Float{}, 3600n)
    show("p_k3_6x3_cost185 sand-max Nominal want 270", p_k3_6x3_cost185(), [R.Rate{9n, 1n}, R.Rate{11n, 0n}], p_k3_6x3_cost185_ask(), M.Nominal{}, 3600n)
    show("p_k3_6x3_cost185 sand-max Float want 270", p_k3_6x3_cost185(), [R.Rate{9n, 1n}, R.Rate{11n, 0n}], p_k3_6x3_cost185_ask(), M.Float{}, 3600n)
    show("p_k3_6x3_cost185 both-max Nominal want 270", p_k3_6x3_cost185(), [R.Rate{11n, 0n}, R.Rate{11n, 0n}], p_k3_6x3_cost185_ask(), M.Nominal{}, 3600n)
    show("p_k3_6x3_cost185 both-max Float want 270", p_k3_6x3_cost185(), [R.Rate{11n, 0n}, R.Rate{11n, 0n}], p_k3_6x3_cost185_ask(), M.Float{}, 3600n)
    show("p_k3_9x2 x1 Nominal want 270", p_k3_9x2(), [R.Rate{9n, 1n}, R.Rate{9n, 0n}], p_k3_9x2_ask(), M.Nominal{}, 3600n)
    show("p_k3_9x2 x1 Float want 270", p_k3_9x2(), [R.Rate{9n, 1n}, R.Rate{9n, 0n}], p_k3_9x2_ask(), M.Float{}, 3600n)
    show("p_k3_9x2 x1.02 Nominal want 270", p_k3_9x2(), [R.Rate{459n, 99n}, R.Rate{459n, 49n}], p_k3_9x2_ask(), M.Nominal{}, 3600n)
    show("p_k3_9x2 x1.02 Float want 270", p_k3_9x2(), [R.Rate{459n, 99n}, R.Rate{459n, 49n}], p_k3_9x2_ask(), M.Float{}, 3600n)
    show("p_k3_9x2 x1.2 Nominal want 270", p_k3_9x2(), [R.Rate{27n, 4n}, R.Rate{54n, 4n}], p_k3_9x2_ask(), M.Nominal{}, 3600n)
    show("p_k3_9x2 x1.2 Float want 270", p_k3_9x2(), [R.Rate{27n, 4n}, R.Rate{54n, 4n}], p_k3_9x2_ask(), M.Float{}, 3600n)
    show("p_k3_9x2 coal-max Nominal want 270", p_k3_9x2(), [R.Rate{11n, 0n}, R.Rate{9n, 0n}], p_k3_9x2_ask(), M.Nominal{}, 3600n)
    show("p_k3_9x2 coal-max Float want 270", p_k3_9x2(), [R.Rate{11n, 0n}, R.Rate{9n, 0n}], p_k3_9x2_ask(), M.Float{}, 3600n)
    show("p_k3_9x2 sand-max Nominal want 270", p_k3_9x2(), [R.Rate{9n, 1n}, R.Rate{11n, 0n}], p_k3_9x2_ask(), M.Nominal{}, 3600n)
    show("p_k3_9x2 sand-max Float want 270", p_k3_9x2(), [R.Rate{9n, 1n}, R.Rate{11n, 0n}], p_k3_9x2_ask(), M.Float{}, 3600n)
    show("p_k3_9x2 both-max Nominal want 270", p_k3_9x2(), [R.Rate{11n, 0n}, R.Rate{11n, 0n}], p_k3_9x2_ask(), M.Nominal{}, 3600n)
    show("p_k3_9x2 both-max Float want 270", p_k3_9x2(), [R.Rate{11n, 0n}, R.Rate{11n, 0n}], p_k3_9x2_ask(), M.Float{}, 3600n)
    show("p_k3_6x3 x1 Nominal want 270", p_k3_6x3(), [R.Rate{9n, 1n}, R.Rate{9n, 0n}], p_k3_6x3_ask(), M.Nominal{}, 3600n)
    show("p_k3_6x3 x1 Float want 270", p_k3_6x3(), [R.Rate{9n, 1n}, R.Rate{9n, 0n}], p_k3_6x3_ask(), M.Float{}, 3600n)
    show("p_k3_6x3 x1.02 Nominal want 270", p_k3_6x3(), [R.Rate{459n, 99n}, R.Rate{459n, 49n}], p_k3_6x3_ask(), M.Nominal{}, 3600n)
    show("p_k3_6x3 x1.02 Float want 270", p_k3_6x3(), [R.Rate{459n, 99n}, R.Rate{459n, 49n}], p_k3_6x3_ask(), M.Float{}, 3600n)
    show("p_k3_6x3 x1.2 Nominal want 270", p_k3_6x3(), [R.Rate{27n, 4n}, R.Rate{54n, 4n}], p_k3_6x3_ask(), M.Nominal{}, 3600n)
    show("p_k3_6x3 x1.2 Float want 270", p_k3_6x3(), [R.Rate{27n, 4n}, R.Rate{54n, 4n}], p_k3_6x3_ask(), M.Float{}, 3600n)
    show("p_k3_6x3 coal-max Nominal want 270", p_k3_6x3(), [R.Rate{11n, 0n}, R.Rate{9n, 0n}], p_k3_6x3_ask(), M.Nominal{}, 3600n)
    show("p_k3_6x3 coal-max Float want 270", p_k3_6x3(), [R.Rate{11n, 0n}, R.Rate{9n, 0n}], p_k3_6x3_ask(), M.Float{}, 3600n)
    show("p_k3_6x3 sand-max Nominal want 270", p_k3_6x3(), [R.Rate{9n, 1n}, R.Rate{11n, 0n}], p_k3_6x3_ask(), M.Nominal{}, 3600n)
    show("p_k3_6x3 sand-max Float want 270", p_k3_6x3(), [R.Rate{9n, 1n}, R.Rate{11n, 0n}], p_k3_6x3_ask(), M.Float{}, 3600n)
    show("p_k3_6x3 both-max Nominal want 270", p_k3_6x3(), [R.Rate{11n, 0n}, R.Rate{11n, 0n}], p_k3_6x3_ask(), M.Nominal{}, 3600n)
    show("p_k3_6x3 both-max Float want 270", p_k3_6x3(), [R.Rate{11n, 0n}, R.Rate{11n, 0n}], p_k3_6x3_ask(), M.Float{}, 3600n)
    show("p_k4_6x4_cost277 x1 Nominal want 360", p_k4_6x4_cost277(), [R.Rate{6n, 0n}, R.Rate{12n, 0n}], p_k4_6x4_cost277_ask(), M.Nominal{}, 3600n)
    show("p_k4_6x4_cost277 x1 Float want 360", p_k4_6x4_cost277(), [R.Rate{6n, 0n}, R.Rate{12n, 0n}], p_k4_6x4_cost277_ask(), M.Float{}, 3600n)
    show("p_k4_6x4_cost277 x1.02 Nominal want 360", p_k4_6x4_cost277(), [R.Rate{153n, 24n}, R.Rate{306n, 24n}], p_k4_6x4_cost277_ask(), M.Nominal{}, 3600n)
    show("p_k4_6x4_cost277 x1.02 Float want 360", p_k4_6x4_cost277(), [R.Rate{153n, 24n}, R.Rate{306n, 24n}], p_k4_6x4_cost277_ask(), M.Float{}, 3600n)
    show("p_k4_6x4_cost277 x1.2 Nominal want 360", p_k4_6x4_cost277(), [R.Rate{36n, 4n}, R.Rate{72n, 4n}], p_k4_6x4_cost277_ask(), M.Nominal{}, 3600n)
    show("p_k4_6x4_cost277 x1.2 Float want 360", p_k4_6x4_cost277(), [R.Rate{36n, 4n}, R.Rate{72n, 4n}], p_k4_6x4_cost277_ask(), M.Float{}, 3600n)
    show("p_k4_6x4_cost277 coal-max Nominal want 360", p_k4_6x4_cost277(), [R.Rate{11n, 0n}, R.Rate{12n, 0n}], p_k4_6x4_cost277_ask(), M.Nominal{}, 3600n)
    show("p_k4_6x4_cost277 coal-max Float want 360", p_k4_6x4_cost277(), [R.Rate{11n, 0n}, R.Rate{12n, 0n}], p_k4_6x4_cost277_ask(), M.Float{}, 3600n)
    show("p_k4_6x4_cost277 sand-max Nominal want 360", p_k4_6x4_cost277(), [R.Rate{6n, 0n}, R.Rate{30n, 0n}], p_k4_6x4_cost277_ask(), M.Nominal{}, 3600n)
    show("p_k4_6x4_cost277 sand-max Float want 360", p_k4_6x4_cost277(), [R.Rate{6n, 0n}, R.Rate{30n, 0n}], p_k4_6x4_cost277_ask(), M.Float{}, 3600n)
    show("p_k4_6x4_cost277 both-max Nominal want 360", p_k4_6x4_cost277(), [R.Rate{11n, 0n}, R.Rate{30n, 0n}], p_k4_6x4_cost277_ask(), M.Nominal{}, 3600n)
    show("p_k4_6x4_cost277 both-max Float want 360", p_k4_6x4_cost277(), [R.Rate{11n, 0n}, R.Rate{30n, 0n}], p_k4_6x4_cost277_ask(), M.Float{}, 3600n)
    show("p_k4_6x4 x1 Nominal want 360", p_k4_6x4(), [R.Rate{6n, 0n}, R.Rate{12n, 0n}], p_k4_6x4_ask(), M.Nominal{}, 3600n)
    show("p_k4_6x4 x1 Float want 360", p_k4_6x4(), [R.Rate{6n, 0n}, R.Rate{12n, 0n}], p_k4_6x4_ask(), M.Float{}, 3600n)
    show("p_k4_6x4 x1.02 Nominal want 360", p_k4_6x4(), [R.Rate{153n, 24n}, R.Rate{306n, 24n}], p_k4_6x4_ask(), M.Nominal{}, 3600n)
    show("p_k4_6x4 x1.02 Float want 360", p_k4_6x4(), [R.Rate{153n, 24n}, R.Rate{306n, 24n}], p_k4_6x4_ask(), M.Float{}, 3600n)
    show("p_k4_6x4 x1.2 Nominal want 360", p_k4_6x4(), [R.Rate{36n, 4n}, R.Rate{72n, 4n}], p_k4_6x4_ask(), M.Nominal{}, 3600n)
    show("p_k4_6x4 x1.2 Float want 360", p_k4_6x4(), [R.Rate{36n, 4n}, R.Rate{72n, 4n}], p_k4_6x4_ask(), M.Float{}, 3600n)
    show("p_k4_6x4 coal-max Nominal want 360", p_k4_6x4(), [R.Rate{11n, 0n}, R.Rate{12n, 0n}], p_k4_6x4_ask(), M.Nominal{}, 3600n)
    show("p_k4_6x4 coal-max Float want 360", p_k4_6x4(), [R.Rate{11n, 0n}, R.Rate{12n, 0n}], p_k4_6x4_ask(), M.Float{}, 3600n)
    show("p_k4_6x4 sand-max Nominal want 360", p_k4_6x4(), [R.Rate{6n, 0n}, R.Rate{30n, 0n}], p_k4_6x4_ask(), M.Nominal{}, 3600n)
    show("p_k4_6x4 sand-max Float want 360", p_k4_6x4(), [R.Rate{6n, 0n}, R.Rate{30n, 0n}], p_k4_6x4_ask(), M.Float{}, 3600n)
    show("p_k4_6x4 both-max Nominal want 360", p_k4_6x4(), [R.Rate{11n, 0n}, R.Rate{30n, 0n}], p_k4_6x4_ask(), M.Nominal{}, 3600n)
    show("p_k4_6x4 both-max Float want 360", p_k4_6x4(), [R.Rate{11n, 0n}, R.Rate{30n, 0n}], p_k4_6x4_ask(), M.Float{}, 3600n)
    show("p_k5_7x4 x1 Nominal want 450", p_k5_7x4(), [R.Rate{15n, 1n}, R.Rate{15n, 0n}], p_k5_7x4_ask(), M.Nominal{}, 3600n)
    show("p_k5_7x4 x1 Float want 450", p_k5_7x4(), [R.Rate{15n, 1n}, R.Rate{15n, 0n}], p_k5_7x4_ask(), M.Float{}, 3600n)
    show("p_k5_7x4 x1.02 Nominal want 450", p_k5_7x4(), [R.Rate{153n, 19n}, R.Rate{153n, 9n}], p_k5_7x4_ask(), M.Nominal{}, 3600n)
    show("p_k5_7x4 x1.02 Float want 450", p_k5_7x4(), [R.Rate{153n, 19n}, R.Rate{153n, 9n}], p_k5_7x4_ask(), M.Float{}, 3600n)
    show("p_k5_7x4 x1.2 Nominal want 450", p_k5_7x4(), [R.Rate{9n, 0n}, R.Rate{18n, 0n}], p_k5_7x4_ask(), M.Nominal{}, 3600n)
    show("p_k5_7x4 x1.2 Float want 450", p_k5_7x4(), [R.Rate{9n, 0n}, R.Rate{18n, 0n}], p_k5_7x4_ask(), M.Float{}, 3600n)
    show("p_k5_7x4 coal-max Nominal want 450", p_k5_7x4(), [R.Rate{11n, 0n}, R.Rate{15n, 0n}], p_k5_7x4_ask(), M.Nominal{}, 3600n)
    show("p_k5_7x4 coal-max Float want 450", p_k5_7x4(), [R.Rate{11n, 0n}, R.Rate{15n, 0n}], p_k5_7x4_ask(), M.Float{}, 3600n)
    show("p_k5_7x4 sand-max Nominal want 450", p_k5_7x4(), [R.Rate{15n, 1n}, R.Rate{30n, 0n}], p_k5_7x4_ask(), M.Nominal{}, 3600n)
    show("p_k5_7x4 sand-max Float want 450", p_k5_7x4(), [R.Rate{15n, 1n}, R.Rate{30n, 0n}], p_k5_7x4_ask(), M.Float{}, 3600n)
    show("p_k5_7x4 both-max Nominal want 450", p_k5_7x4(), [R.Rate{11n, 0n}, R.Rate{30n, 0n}], p_k5_7x4_ask(), M.Nominal{}, 3600n)
    show("p_k5_7x4 both-max Float want 450", p_k5_7x4(), [R.Rate{11n, 0n}, R.Rate{30n, 0n}], p_k5_7x4_ask(), M.Float{}, 3600n)
    show("p_k6_8x4_eight x1 Nominal want 480", p_k6_8x4_eight(), [R.Rate{8n, 0n}, R.Rate{16n, 0n}], p_k6_8x4_eight_ask(), M.Nominal{}, 3600n)
    show("p_k6_8x4_eight x1 Float want 480", p_k6_8x4_eight(), [R.Rate{8n, 0n}, R.Rate{16n, 0n}], p_k6_8x4_eight_ask(), M.Float{}, 3600n)
    show("p_k6_8x4_eight x1.02 Nominal want 480", p_k6_8x4_eight(), [R.Rate{204n, 24n}, R.Rate{408n, 24n}], p_k6_8x4_eight_ask(), M.Nominal{}, 3600n)
    show("p_k6_8x4_eight x1.02 Float want 480", p_k6_8x4_eight(), [R.Rate{204n, 24n}, R.Rate{408n, 24n}], p_k6_8x4_eight_ask(), M.Float{}, 3600n)
    show("p_k6_8x4_eight x1.2 Nominal want 480", p_k6_8x4_eight(), [R.Rate{48n, 4n}, R.Rate{96n, 4n}], p_k6_8x4_eight_ask(), M.Nominal{}, 3600n)
    show("p_k6_8x4_eight x1.2 Float want 480", p_k6_8x4_eight(), [R.Rate{48n, 4n}, R.Rate{96n, 4n}], p_k6_8x4_eight_ask(), M.Float{}, 3600n)
    show("p_k6_8x4_eight coal-max Nominal want 480", p_k6_8x4_eight(), [R.Rate{11n, 0n}, R.Rate{16n, 0n}], p_k6_8x4_eight_ask(), M.Nominal{}, 3600n)
    show("p_k6_8x4_eight coal-max Float want 480", p_k6_8x4_eight(), [R.Rate{11n, 0n}, R.Rate{16n, 0n}], p_k6_8x4_eight_ask(), M.Float{}, 3600n)
    show("p_k6_8x4_eight sand-max Nominal want 480", p_k6_8x4_eight(), [R.Rate{8n, 0n}, R.Rate{30n, 0n}], p_k6_8x4_eight_ask(), M.Nominal{}, 3600n)
    show("p_k6_8x4_eight sand-max Float want 480", p_k6_8x4_eight(), [R.Rate{8n, 0n}, R.Rate{30n, 0n}], p_k6_8x4_eight_ask(), M.Float{}, 3600n)
    show("p_k6_8x4_eight both-max Nominal want 480", p_k6_8x4_eight(), [R.Rate{11n, 0n}, R.Rate{30n, 0n}], p_k6_8x4_eight_ask(), M.Nominal{}, 3600n)
    show("p_k6_8x4_eight both-max Float want 480", p_k6_8x4_eight(), [R.Rate{11n, 0n}, R.Rate{30n, 0n}], p_k6_8x4_eight_ask(), M.Float{}, 3600n)
    show("p_k6_7x5 x1 Nominal want 540", p_k6_7x5(), [R.Rate{9n, 0n}, R.Rate{18n, 0n}], p_k6_7x5_ask(), M.Nominal{}, 3600n)
    show("p_k6_7x5 x1 Float want 540", p_k6_7x5(), [R.Rate{9n, 0n}, R.Rate{18n, 0n}], p_k6_7x5_ask(), M.Float{}, 3600n)
    show("p_k6_7x5 x1.02 Nominal want 540", p_k6_7x5(), [R.Rate{459n, 49n}, R.Rate{459n, 24n}], p_k6_7x5_ask(), M.Nominal{}, 3600n)
    show("p_k6_7x5 x1.02 Float want 540", p_k6_7x5(), [R.Rate{459n, 49n}, R.Rate{459n, 24n}], p_k6_7x5_ask(), M.Float{}, 3600n)
    show("p_k6_7x5 x1.2 Nominal want 540", p_k6_7x5(), [R.Rate{54n, 4n}, R.Rate{108n, 4n}], p_k6_7x5_ask(), M.Nominal{}, 3600n)
    show("p_k6_7x5 x1.2 Float want 540", p_k6_7x5(), [R.Rate{54n, 4n}, R.Rate{108n, 4n}], p_k6_7x5_ask(), M.Float{}, 3600n)
    show("p_k6_7x5 coal-max Nominal want 540", p_k6_7x5(), [R.Rate{11n, 0n}, R.Rate{18n, 0n}], p_k6_7x5_ask(), M.Nominal{}, 3600n)
    show("p_k6_7x5 coal-max Float want 540", p_k6_7x5(), [R.Rate{11n, 0n}, R.Rate{18n, 0n}], p_k6_7x5_ask(), M.Float{}, 3600n)
    show("p_k6_7x5 sand-max Nominal want 540", p_k6_7x5(), [R.Rate{9n, 0n}, R.Rate{30n, 0n}], p_k6_7x5_ask(), M.Nominal{}, 3600n)
    show("p_k6_7x5 sand-max Float want 540", p_k6_7x5(), [R.Rate{9n, 0n}, R.Rate{30n, 0n}], p_k6_7x5_ask(), M.Float{}, 3600n)
    show("p_k6_7x5 both-max Nominal want 540", p_k6_7x5(), [R.Rate{11n, 0n}, R.Rate{30n, 0n}], p_k6_7x5_ask(), M.Nominal{}, 3600n)
    show("p_k6_7x5 both-max Float want 540", p_k6_7x5(), [R.Rate{11n, 0n}, R.Rate{30n, 0n}], p_k6_7x5_ask(), M.Float{}, 3600n)
    show("p_k7_8x5 x1 Nominal want 630", p_k7_8x5(), [R.Rate{21n, 1n}, R.Rate{21n, 0n}], p_k7_8x5_ask(), M.Nominal{}, 3600n)
    show("p_k7_8x5 x1 Float want 630", p_k7_8x5(), [R.Rate{21n, 1n}, R.Rate{21n, 0n}], p_k7_8x5_ask(), M.Float{}, 3600n)
    show("p_k7_8x5 x1.02 Nominal want 630", p_k7_8x5(), [R.Rate{1071n, 99n}, R.Rate{1071n, 49n}], p_k7_8x5_ask(), M.Nominal{}, 3600n)
    show("p_k7_8x5 x1.02 Float want 630", p_k7_8x5(), [R.Rate{1071n, 99n}, R.Rate{1071n, 49n}], p_k7_8x5_ask(), M.Float{}, 3600n)
    show("p_k7_8x5 x1.2 Nominal want 630", p_k7_8x5(), [R.Rate{11n, 0n}, R.Rate{126n, 4n}], p_k7_8x5_ask(), M.Nominal{}, 3600n)
    show("p_k7_8x5 x1.2 Float want 630", p_k7_8x5(), [R.Rate{11n, 0n}, R.Rate{126n, 4n}], p_k7_8x5_ask(), M.Float{}, 3600n)
    show("p_k7_8x5 coal-max Nominal want 630", p_k7_8x5(), [R.Rate{11n, 0n}, R.Rate{21n, 0n}], p_k7_8x5_ask(), M.Nominal{}, 3600n)
    show("p_k7_8x5 coal-max Float want 630", p_k7_8x5(), [R.Rate{11n, 0n}, R.Rate{21n, 0n}], p_k7_8x5_ask(), M.Float{}, 3600n)
    show("p_k7_8x5 sand-max Nominal want 630", p_k7_8x5(), [R.Rate{21n, 1n}, R.Rate{30n, 0n}], p_k7_8x5_ask(), M.Nominal{}, 3600n)
    show("p_k7_8x5 sand-max Float want 630", p_k7_8x5(), [R.Rate{21n, 1n}, R.Rate{30n, 0n}], p_k7_8x5_ask(), M.Float{}, 3600n)
    show("p_k7_8x5 both-max Nominal want 630", p_k7_8x5(), [R.Rate{11n, 0n}, R.Rate{30n, 0n}], p_k7_8x5_ask(), M.Nominal{}, 3600n)
    show("p_k7_8x5 both-max Float want 630", p_k7_8x5(), [R.Rate{11n, 0n}, R.Rate{30n, 0n}], p_k7_8x5_ask(), M.Float{}, 3600n)
    show("p_k8_9x5 x1 Nominal want 720", p_k8_9x5(), [R.Rate{12n, 0n}, R.Rate{24n, 0n}], p_k8_9x5_ask(), M.Nominal{}, 3600n)
    show("p_k8_9x5 x1 Float want 720", p_k8_9x5(), [R.Rate{12n, 0n}, R.Rate{24n, 0n}], p_k8_9x5_ask(), M.Float{}, 3600n)
    show("p_k8_9x5 x1.02 Nominal want 720", p_k8_9x5(), [R.Rate{306n, 24n}, R.Rate{612n, 24n}], p_k8_9x5_ask(), M.Nominal{}, 3600n)
    show("p_k8_9x5 x1.02 Float want 720", p_k8_9x5(), [R.Rate{306n, 24n}, R.Rate{612n, 24n}], p_k8_9x5_ask(), M.Float{}, 3600n)
    show("p_k8_9x5 x1.2 Nominal want 720", p_k8_9x5(), [R.Rate{72n, 4n}, R.Rate{144n, 4n}], p_k8_9x5_ask(), M.Nominal{}, 3600n)
    show("p_k8_9x5 x1.2 Float want 720", p_k8_9x5(), [R.Rate{72n, 4n}, R.Rate{144n, 4n}], p_k8_9x5_ask(), M.Float{}, 3600n)
    show("p_k8_9x5 coal-max Nominal want 720", p_k8_9x5(), [R.Rate{30n, 0n}, R.Rate{24n, 0n}], p_k8_9x5_ask(), M.Nominal{}, 3600n)
    show("p_k8_9x5 coal-max Float want 720", p_k8_9x5(), [R.Rate{30n, 0n}, R.Rate{24n, 0n}], p_k8_9x5_ask(), M.Float{}, 3600n)
    show("p_k8_9x5 sand-max Nominal want 720", p_k8_9x5(), [R.Rate{12n, 0n}, R.Rate{30n, 0n}], p_k8_9x5_ask(), M.Nominal{}, 3600n)
    show("p_k8_9x5 sand-max Float want 720", p_k8_9x5(), [R.Rate{12n, 0n}, R.Rate{30n, 0n}], p_k8_9x5_ask(), M.Float{}, 3600n)
    show("p_k8_9x5 both-max Nominal want 720", p_k8_9x5(), [R.Rate{30n, 0n}, R.Rate{30n, 0n}], p_k8_9x5_ask(), M.Nominal{}, 3600n)
    show("p_k8_9x5 both-max Float want 720", p_k8_9x5(), [R.Rate{30n, 0n}, R.Rate{30n, 0n}], p_k8_9x5_ask(), M.Float{}, 3600n)
    show("p_k9_10x5 x1 Nominal want 810", p_k9_10x5(), [R.Rate{27n, 1n}, R.Rate{27n, 0n}], p_k9_10x5_ask(), M.Nominal{}, 3600n)
    show("p_k9_10x5 x1 Float want 810", p_k9_10x5(), [R.Rate{27n, 1n}, R.Rate{27n, 0n}], p_k9_10x5_ask(), M.Float{}, 3600n)
    show("p_k9_10x5 x1.02 Nominal want 810", p_k9_10x5(), [R.Rate{1377n, 99n}, R.Rate{1377n, 49n}], p_k9_10x5_ask(), M.Nominal{}, 3600n)
    show("p_k9_10x5 x1.02 Float want 810", p_k9_10x5(), [R.Rate{1377n, 99n}, R.Rate{1377n, 49n}], p_k9_10x5_ask(), M.Float{}, 3600n)
    show("p_k9_10x5 x1.2 Nominal want 810", p_k9_10x5(), [R.Rate{81n, 4n}, R.Rate{30n, 0n}], p_k9_10x5_ask(), M.Nominal{}, 3600n)
    show("p_k9_10x5 x1.2 Float want 810", p_k9_10x5(), [R.Rate{81n, 4n}, R.Rate{30n, 0n}], p_k9_10x5_ask(), M.Float{}, 3600n)
    show("p_k9_10x5 coal-max Nominal want 810", p_k9_10x5(), [R.Rate{30n, 0n}, R.Rate{27n, 0n}], p_k9_10x5_ask(), M.Nominal{}, 3600n)
    show("p_k9_10x5 coal-max Float want 810", p_k9_10x5(), [R.Rate{30n, 0n}, R.Rate{27n, 0n}], p_k9_10x5_ask(), M.Float{}, 3600n)
    show("p_k9_10x5 sand-max Nominal want 810", p_k9_10x5(), [R.Rate{27n, 1n}, R.Rate{30n, 0n}], p_k9_10x5_ask(), M.Nominal{}, 3600n)
    show("p_k9_10x5 sand-max Float want 810", p_k9_10x5(), [R.Rate{27n, 1n}, R.Rate{30n, 0n}], p_k9_10x5_ask(), M.Float{}, 3600n)
    show("p_k9_10x5 both-max Nominal want 810", p_k9_10x5(), [R.Rate{30n, 0n}, R.Rate{30n, 0n}], p_k9_10x5_ask(), M.Nominal{}, 3600n)
    show("p_k9_10x5 both-max Float want 810", p_k9_10x5(), [R.Rate{30n, 0n}, R.Rate{30n, 0n}], p_k9_10x5_ask(), M.Float{}, 3600n)
    show("p_k10_10x6 x1 Nominal want 900", p_k10_10x6(), [R.Rate{15n, 0n}, R.Rate{30n, 0n}], p_k10_10x6_ask(), M.Nominal{}, 3600n)
    show("p_k10_10x6 x1 Float want 900", p_k10_10x6(), [R.Rate{15n, 0n}, R.Rate{30n, 0n}], p_k10_10x6_ask(), M.Float{}, 3600n)
    show("p_k10_10x6 x1.02 Nominal want 900", p_k10_10x6(), [R.Rate{153n, 9n}, R.Rate{30n, 0n}], p_k10_10x6_ask(), M.Nominal{}, 3600n)
    show("p_k10_10x6 x1.02 Float want 900", p_k10_10x6(), [R.Rate{153n, 9n}, R.Rate{30n, 0n}], p_k10_10x6_ask(), M.Float{}, 3600n)
    show("p_k10_10x6 x1.2 Nominal want 900", p_k10_10x6(), [R.Rate{18n, 0n}, R.Rate{30n, 0n}], p_k10_10x6_ask(), M.Nominal{}, 3600n)
    show("p_k10_10x6 x1.2 Float want 900", p_k10_10x6(), [R.Rate{18n, 0n}, R.Rate{30n, 0n}], p_k10_10x6_ask(), M.Float{}, 3600n)
    show("p_k10_10x6 coal-max Nominal want 900", p_k10_10x6(), [R.Rate{30n, 0n}, R.Rate{30n, 0n}], p_k10_10x6_ask(), M.Nominal{}, 3600n)
    show("p_k10_10x6 coal-max Float want 900", p_k10_10x6(), [R.Rate{30n, 0n}, R.Rate{30n, 0n}], p_k10_10x6_ask(), M.Float{}, 3600n)
    show("p_k10_10x6 sand-max Nominal want 900", p_k10_10x6(), [R.Rate{15n, 0n}, R.Rate{30n, 0n}], p_k10_10x6_ask(), M.Nominal{}, 3600n)
    show("p_k10_10x6 sand-max Float want 900", p_k10_10x6(), [R.Rate{15n, 0n}, R.Rate{30n, 0n}], p_k10_10x6_ask(), M.Float{}, 3600n)
    show("p_k10_10x6 both-max Nominal want 900", p_k10_10x6(), [R.Rate{30n, 0n}, R.Rate{30n, 0n}], p_k10_10x6_ask(), M.Nominal{}, 3600n)
    show("p_k10_10x6 both-max Float want 900", p_k10_10x6(), [R.Rate{30n, 0n}, R.Rate{30n, 0n}], p_k10_10x6_ask(), M.Float{}, 3600n)
    show("p_k2_cost126 x1 Nominal want 180", p_k2_cost126(), [R.Rate{3n, 0n}, R.Rate{6n, 0n}], p_k2_cost126_ask(), M.Nominal{}, 3600n)
    show("p_k2_cost126 x1 Float want 180", p_k2_cost126(), [R.Rate{3n, 0n}, R.Rate{6n, 0n}], p_k2_cost126_ask(), M.Float{}, 3600n)
    show("p_k2_cost126 x1.02 Nominal want 180", p_k2_cost126(), [R.Rate{153n, 49n}, R.Rate{153n, 24n}], p_k2_cost126_ask(), M.Nominal{}, 3600n)
    show("p_k2_cost126 x1.02 Float want 180", p_k2_cost126(), [R.Rate{153n, 49n}, R.Rate{153n, 24n}], p_k2_cost126_ask(), M.Float{}, 3600n)
    show("p_k2_cost126 x1.2 Nominal want 180", p_k2_cost126(), [R.Rate{18n, 4n}, R.Rate{36n, 4n}], p_k2_cost126_ask(), M.Nominal{}, 3600n)
    show("p_k2_cost126 x1.2 Float want 180", p_k2_cost126(), [R.Rate{18n, 4n}, R.Rate{36n, 4n}], p_k2_cost126_ask(), M.Float{}, 3600n)
    show("p_k2_cost126 coal-max Nominal want 180", p_k2_cost126(), [R.Rate{4n, 0n}, R.Rate{6n, 0n}], p_k2_cost126_ask(), M.Nominal{}, 3600n)
    show("p_k2_cost126 coal-max Float want 180", p_k2_cost126(), [R.Rate{4n, 0n}, R.Rate{6n, 0n}], p_k2_cost126_ask(), M.Float{}, 3600n)
    show("p_k2_cost126 sand-max Nominal want 180", p_k2_cost126(), [R.Rate{3n, 0n}, R.Rate{11n, 0n}], p_k2_cost126_ask(), M.Nominal{}, 3600n)
    show("p_k2_cost126 sand-max Float want 180", p_k2_cost126(), [R.Rate{3n, 0n}, R.Rate{11n, 0n}], p_k2_cost126_ask(), M.Float{}, 3600n)
    show("p_k2_cost126 both-max Nominal want 180", p_k2_cost126(), [R.Rate{4n, 0n}, R.Rate{11n, 0n}], p_k2_cost126_ask(), M.Nominal{}, 3600n)
    show("p_k2_cost126 both-max Float want 180", p_k2_cost126(), [R.Rate{4n, 0n}, R.Rate{11n, 0n}], p_k2_cost126_ask(), M.Float{}, 3600n)
    show("p_k2_cost127 x1 Nominal want 180", p_k2_cost127(), [R.Rate{3n, 0n}, R.Rate{6n, 0n}], p_k2_cost127_ask(), M.Nominal{}, 3600n)
    show("p_k2_cost127 x1 Float want 180", p_k2_cost127(), [R.Rate{3n, 0n}, R.Rate{6n, 0n}], p_k2_cost127_ask(), M.Float{}, 3600n)
    show("p_k2_cost127 x1.02 Nominal want 180", p_k2_cost127(), [R.Rate{153n, 49n}, R.Rate{153n, 24n}], p_k2_cost127_ask(), M.Nominal{}, 3600n)
    show("p_k2_cost127 x1.02 Float want 180", p_k2_cost127(), [R.Rate{153n, 49n}, R.Rate{153n, 24n}], p_k2_cost127_ask(), M.Float{}, 3600n)
    show("p_k2_cost127 x1.2 Nominal want 180", p_k2_cost127(), [R.Rate{18n, 4n}, R.Rate{36n, 4n}], p_k2_cost127_ask(), M.Nominal{}, 3600n)
    show("p_k2_cost127 x1.2 Float want 180", p_k2_cost127(), [R.Rate{18n, 4n}, R.Rate{36n, 4n}], p_k2_cost127_ask(), M.Float{}, 3600n)
    show("p_k2_cost127 coal-max Nominal want 180", p_k2_cost127(), [R.Rate{11n, 0n}, R.Rate{6n, 0n}], p_k2_cost127_ask(), M.Nominal{}, 3600n)
    show("p_k2_cost127 coal-max Float want 180", p_k2_cost127(), [R.Rate{11n, 0n}, R.Rate{6n, 0n}], p_k2_cost127_ask(), M.Float{}, 3600n)
    show("p_k2_cost127 sand-max Nominal want 180", p_k2_cost127(), [R.Rate{3n, 0n}, R.Rate{11n, 0n}], p_k2_cost127_ask(), M.Nominal{}, 3600n)
    show("p_k2_cost127 sand-max Float want 180", p_k2_cost127(), [R.Rate{3n, 0n}, R.Rate{11n, 0n}], p_k2_cost127_ask(), M.Float{}, 3600n)
    show("p_k2_cost127 both-max Nominal want 180", p_k2_cost127(), [R.Rate{11n, 0n}, R.Rate{11n, 0n}], p_k2_cost127_ask(), M.Nominal{}, 3600n)
    show("p_k2_cost127 both-max Float want 180", p_k2_cost127(), [R.Rate{11n, 0n}, R.Rate{11n, 0n}], p_k2_cost127_ask(), M.Float{}, 3600n)
    show("p_k3_cost185 x1 Nominal want 270", p_k3_cost185(), [R.Rate{9n, 1n}, R.Rate{9n, 0n}], p_k3_cost185_ask(), M.Nominal{}, 3600n)
    show("p_k3_cost185 x1 Float want 270", p_k3_cost185(), [R.Rate{9n, 1n}, R.Rate{9n, 0n}], p_k3_cost185_ask(), M.Float{}, 3600n)
    show("p_k3_cost185 x1.02 Nominal want 270", p_k3_cost185(), [R.Rate{459n, 99n}, R.Rate{459n, 49n}], p_k3_cost185_ask(), M.Nominal{}, 3600n)
    show("p_k3_cost185 x1.02 Float want 270", p_k3_cost185(), [R.Rate{459n, 99n}, R.Rate{459n, 49n}], p_k3_cost185_ask(), M.Float{}, 3600n)
    show("p_k3_cost185 x1.2 Nominal want 270", p_k3_cost185(), [R.Rate{27n, 4n}, R.Rate{54n, 4n}], p_k3_cost185_ask(), M.Nominal{}, 3600n)
    show("p_k3_cost185 x1.2 Float want 270", p_k3_cost185(), [R.Rate{27n, 4n}, R.Rate{54n, 4n}], p_k3_cost185_ask(), M.Float{}, 3600n)
    show("p_k3_cost185 coal-max Nominal want 270", p_k3_cost185(), [R.Rate{11n, 0n}, R.Rate{9n, 0n}], p_k3_cost185_ask(), M.Nominal{}, 3600n)
    show("p_k3_cost185 coal-max Float want 270", p_k3_cost185(), [R.Rate{11n, 0n}, R.Rate{9n, 0n}], p_k3_cost185_ask(), M.Float{}, 3600n)
    show("p_k3_cost185 sand-max Nominal want 270", p_k3_cost185(), [R.Rate{9n, 1n}, R.Rate{11n, 0n}], p_k3_cost185_ask(), M.Nominal{}, 3600n)
    show("p_k3_cost185 sand-max Float want 270", p_k3_cost185(), [R.Rate{9n, 1n}, R.Rate{11n, 0n}], p_k3_cost185_ask(), M.Float{}, 3600n)
    show("p_k3_cost185 both-max Nominal want 270", p_k3_cost185(), [R.Rate{11n, 0n}, R.Rate{11n, 0n}], p_k3_cost185_ask(), M.Nominal{}, 3600n)
    show("p_k3_cost185 both-max Float want 270", p_k3_cost185(), [R.Rate{11n, 0n}, R.Rate{11n, 0n}], p_k3_cost185_ask(), M.Float{}, 3600n)
    show("p_k4_cost277 x1 Nominal want 360", p_k4_cost277(), [R.Rate{6n, 0n}, R.Rate{12n, 0n}], p_k4_cost277_ask(), M.Nominal{}, 3600n)
    show("p_k4_cost277 x1 Float want 360", p_k4_cost277(), [R.Rate{6n, 0n}, R.Rate{12n, 0n}], p_k4_cost277_ask(), M.Float{}, 3600n)
    show("p_k4_cost277 x1.02 Nominal want 360", p_k4_cost277(), [R.Rate{153n, 24n}, R.Rate{306n, 24n}], p_k4_cost277_ask(), M.Nominal{}, 3600n)
    show("p_k4_cost277 x1.02 Float want 360", p_k4_cost277(), [R.Rate{153n, 24n}, R.Rate{306n, 24n}], p_k4_cost277_ask(), M.Float{}, 3600n)
    show("p_k4_cost277 x1.2 Nominal want 360", p_k4_cost277(), [R.Rate{36n, 4n}, R.Rate{72n, 4n}], p_k4_cost277_ask(), M.Nominal{}, 3600n)
    show("p_k4_cost277 x1.2 Float want 360", p_k4_cost277(), [R.Rate{36n, 4n}, R.Rate{72n, 4n}], p_k4_cost277_ask(), M.Float{}, 3600n)
    show("p_k4_cost277 coal-max Nominal want 360", p_k4_cost277(), [R.Rate{11n, 0n}, R.Rate{12n, 0n}], p_k4_cost277_ask(), M.Nominal{}, 3600n)
    show("p_k4_cost277 coal-max Float want 360", p_k4_cost277(), [R.Rate{11n, 0n}, R.Rate{12n, 0n}], p_k4_cost277_ask(), M.Float{}, 3600n)
    show("p_k4_cost277 sand-max Nominal want 360", p_k4_cost277(), [R.Rate{6n, 0n}, R.Rate{30n, 0n}], p_k4_cost277_ask(), M.Nominal{}, 3600n)
    show("p_k4_cost277 sand-max Float want 360", p_k4_cost277(), [R.Rate{6n, 0n}, R.Rate{30n, 0n}], p_k4_cost277_ask(), M.Float{}, 3600n)
    show("p_k4_cost277 both-max Nominal want 360", p_k4_cost277(), [R.Rate{11n, 0n}, R.Rate{30n, 0n}], p_k4_cost277_ask(), M.Nominal{}, 3600n)
    show("p_k4_cost277 both-max Float want 360", p_k4_cost277(), [R.Rate{11n, 0n}, R.Rate{30n, 0n}], p_k4_cost277_ask(), M.Float{}, 3600n)
    show("p_bridge_end x1 Nominal want 90", p_bridge_end(), [R.Rate{3n, 1n}, R.Rate{3n, 0n}], p_bridge_end_ask(), M.Nominal{}, 3600n)
    show("p_bridge_end x1 Float want 90", p_bridge_end(), [R.Rate{3n, 1n}, R.Rate{3n, 0n}], p_bridge_end_ask(), M.Float{}, 3600n)
    show("p_bridge_end x1.02 Nominal want 90", p_bridge_end(), [R.Rate{153n, 99n}, R.Rate{153n, 49n}], p_bridge_end_ask(), M.Nominal{}, 3600n)
    show("p_bridge_end x1.02 Float want 90", p_bridge_end(), [R.Rate{153n, 99n}, R.Rate{153n, 49n}], p_bridge_end_ask(), M.Float{}, 3600n)
    show("p_bridge_end x1.2 Nominal want 90", p_bridge_end(), [R.Rate{9n, 4n}, R.Rate{18n, 4n}], p_bridge_end_ask(), M.Nominal{}, 3600n)
    show("p_bridge_end x1.2 Float want 90", p_bridge_end(), [R.Rate{9n, 4n}, R.Rate{18n, 4n}], p_bridge_end_ask(), M.Float{}, 3600n)
    show("p_bridge_end coal-max Nominal want 90", p_bridge_end(), [R.Rate{11n, 0n}, R.Rate{3n, 0n}], p_bridge_end_ask(), M.Nominal{}, 3600n)
    show("p_bridge_end coal-max Float want 90", p_bridge_end(), [R.Rate{11n, 0n}, R.Rate{3n, 0n}], p_bridge_end_ask(), M.Float{}, 3600n)
    show("p_bridge_end sand-max Nominal want 90", p_bridge_end(), [R.Rate{3n, 1n}, R.Rate{4n, 0n}], p_bridge_end_ask(), M.Nominal{}, 3600n)
    show("p_bridge_end sand-max Float want 90", p_bridge_end(), [R.Rate{3n, 1n}, R.Rate{4n, 0n}], p_bridge_end_ask(), M.Float{}, 3600n)
    show("p_bridge_end both-max Nominal want 90", p_bridge_end(), [R.Rate{11n, 0n}, R.Rate{4n, 0n}], p_bridge_end_ask(), M.Nominal{}, 3600n)
    show("p_bridge_end both-max Float want 90", p_bridge_end(), [R.Rate{11n, 0n}, R.Rate{4n, 0n}], p_bridge_end_ask(), M.Float{}, 3600n)
    show("p_joined x1 Nominal want 900", p_joined(), [R.Rate{15n, 1n}, R.Rate{15n, 0n}, R.Rate{15n, 1n}, R.Rate{15n, 0n}], p_joined_ask(), M.Nominal{}, 3600n)
    show("p_joined x1 Float want 900", p_joined(), [R.Rate{15n, 1n}, R.Rate{15n, 0n}, R.Rate{15n, 1n}, R.Rate{15n, 0n}], p_joined_ask(), M.Float{}, 3600n)
    show("p_joined x1.02 Nominal want 900", p_joined(), [R.Rate{153n, 19n}, R.Rate{153n, 9n}, R.Rate{153n, 19n}, R.Rate{153n, 9n}], p_joined_ask(), M.Nominal{}, 3600n)
    show("p_joined x1.02 Float want 900", p_joined(), [R.Rate{153n, 19n}, R.Rate{153n, 9n}, R.Rate{153n, 19n}, R.Rate{153n, 9n}], p_joined_ask(), M.Float{}, 3600n)
    show("p_joined x1.2 Nominal want 900", p_joined(), [R.Rate{9n, 0n}, R.Rate{18n, 0n}, R.Rate{9n, 0n}, R.Rate{18n, 0n}], p_joined_ask(), M.Nominal{}, 3600n)
    show("p_joined x1.2 Float want 900", p_joined(), [R.Rate{9n, 0n}, R.Rate{18n, 0n}, R.Rate{9n, 0n}, R.Rate{18n, 0n}], p_joined_ask(), M.Float{}, 3600n)
    show("p_joined coal-max Nominal want 900", p_joined(), [R.Rate{11n, 0n}, R.Rate{15n, 0n}, R.Rate{11n, 0n}, R.Rate{15n, 0n}], p_joined_ask(), M.Nominal{}, 3600n)
    show("p_joined coal-max Float want 900", p_joined(), [R.Rate{11n, 0n}, R.Rate{15n, 0n}, R.Rate{11n, 0n}, R.Rate{15n, 0n}], p_joined_ask(), M.Float{}, 3600n)
    show("p_joined sand-max Nominal want 900", p_joined(), [R.Rate{15n, 1n}, R.Rate{30n, 0n}, R.Rate{15n, 1n}, R.Rate{30n, 0n}], p_joined_ask(), M.Nominal{}, 3600n)
    show("p_joined sand-max Float want 900", p_joined(), [R.Rate{15n, 1n}, R.Rate{30n, 0n}, R.Rate{15n, 1n}, R.Rate{30n, 0n}], p_joined_ask(), M.Float{}, 3600n)
    show("p_joined both-max Nominal want 900", p_joined(), [R.Rate{11n, 0n}, R.Rate{30n, 0n}, R.Rate{11n, 0n}, R.Rate{30n, 0n}], p_joined_ask(), M.Nominal{}, 3600n)
    show("p_joined both-max Float want 900", p_joined(), [R.Rate{11n, 0n}, R.Rate{30n, 0n}, R.Rate{11n, 0n}, R.Rate{30n, 0n}], p_joined_ask(), M.Float{}, 3600n)
