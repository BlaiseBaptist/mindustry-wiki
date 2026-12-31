import Base
import ./BlockFile.bend as Msch
import ./BlockPlace.bend as Pl
import ./Blocks.bend as B
import ./Files.bend as W
import ./Final.bend as F
import ./Flow.bend as Flow
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Rule.bend as Rule
import ./RuleCertain4.bend as Four
import ./RuleLeak.bend as Leak
import ./RuleNamed.bend as N
import ./RuleTop.bend as Top
import ./WiringBytes.bend as Y
import ./WiringFour.bend as Go

# The calculator's 6x4 silicon file, for more than 4.5 and up to 6 a second.
#
# file_6x4_serves: the bytes read as a layout whose paste, in one copy with the
# ports written here, meets the official law. Nothing is open. best_file_6x4: and
# no file scores lower, or as low with fewer copies. That needs Flow.Last, which
# is open.
#
# The file links its two phase conveyors to nowhere, the paste builds them
# without a link (WiringBytes.pasted_6x4). So the file isn't Files.Good, which
# asks for a paste that is the file's layout to the letter, but it Counts.

def file_6x4(+w: R.Rate) -> W.Entry:
  W.Entry{Y.bytes_6x4(),
    [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, w},
     P.Inlet{3n, 0n, Game.South{}, M.Sand{}, R.scale(2n, w)}],
    [P.Outlet{0n, 2n, Game.West{}},
     P.Outlet{5n, 2n, Game.East{}}],
    [Game.Link{0n, 3n}], 1n}

law reads_6x4:
  {Msch.decode(Y.bytes_6x4()) == Some{Y.layout_6x4()} : Msch.Print()}

def reads_6x4():
  %Y.encoded_6x4() : {Msch.decode(_) == Some{Y.layout_6x4()} : Msch.Print()}
  Msch.round(Y.layout_6x4(), {==})

law area_6x4:
  for m: W.Measure
  {W.area(m, Y.layout_6x4()) == 24n : Nat}

def area_6x4(m):
  match m:
    case W.Own{}:
      {==}
    case W.Built{}:
      {==}

def design_6x4(+w: R.Rate) ->
    {B.Design{Y.built_6x4(), [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, w}, P.Inlet{3n, 0n, Game.South{}, M.Sand{}, R.scale(2n, w)}],
      [P.Outlet{0n, 2n, Game.West{}}, P.Outlet{5n, 2n, Game.East{}}], [Game.Link{0n, 3n}]} == Four.six_by_four(w) : B.Design}:
  {==}

# A file whose paste is a design that works counts.
def counts(+q: R.Request, +l: B.Layout, -b: B.Layout, -d: B.Design, +bs: +List<U32>, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +gs: +List<Game.Link>,
  read: {Msch.decode(bs) == Some{l} : Msch.Print()}, +pasted: {Pl.built(l) == b : B.Layout}, +same: {B.Design{b, ins, os, gs} == d : B.Design},
  works: Rule.works(q, d, 1n)) -> W.Counts(Top.official, q, W.Entry{bs, ins, os, gs, 1n}, l):
  (read, ({==},
    %Equal.sym(B.Layout, Pl.built(l), b, pasted) : Rule.works(q, B.Design{_, ins, os, gs}, 1n)
    %Equal.sym(B.Design, B.Design{b, ins, os, gs}, d, same) : Rule.works(q, _, 1n)
    works))

# 9/2 < w <= 6 silicon a second, with enough coal c and sand s.
law file_6x4_serves:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, R.Rate{9n, 1n})
  for +le: R.Le(w, R.Rate{6n, 0n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  W.Counts(Top.official, R.Request{w, c, s}, file_6x4(w), Y.layout_6x4())

def file_6x4_serves(w, c, s, more, le, coal, sand):
  counts(R.Request{w, c, s}, Y.layout_6x4(), Y.built_6x4(), Four.six_by_four(w), Y.bytes_6x4(),
    [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, w}, P.Inlet{3n, 0n, Game.South{}, M.Sand{}, R.scale(2n, w)}],
    [P.Outlet{0n, 2n, Game.West{}}, P.Outlet{5n, 2n, Game.East{}}], [Game.Link{0n, 3n}],
    reads_6x4(), Y.pasted_6x4(), design_6x4(w), Go.works_6x4(w, c, s, more, le, coal, sand))

def floor_of(+q: R.Request, -d: B.Design, h: N.Best(q, d, 24n, 1n)) -> F.Floor(Top.official, q, F.Plan{24n, 1n}):
  (works, t) = h
  (area, floor) = t
  floor

law best_file_6x4:
  for +m: W.Measure
  for last: Flow.Last()
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, R.Rate{9n, 1n})
  for +le: R.Le(w, R.Rate{6n, 0n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  W.Counts(Top.official, R.Request{w, c, s}, file_6x4(w), Y.layout_6x4()) & W.Floor(m, Top.official, R.Request{w, c, s}, F.Plan{24n, 1n})

def best_file_6x4(m, last, w, c, s, more, le, coal, sand):
  (file_6x4_serves(w, c, s, more, le, coal, sand),
    W.floor_files(m, Top.official, R.Request{w, c, s}, F.Plan{24n, 1n},
      floor_of(R.Request{w, c, s}, Four.six_by_four(w), Four.best_6x4(Leak.no_tight(), last, w, c, s, more, le, coal, sand))))
