import Base
import ./BlockFile.bend as Msch
import ./BlockPlace.bend as Pl
import ./Blocks.bend as B
import ./Files.bend as W
import ./Final.bend as F
import ./Game.bend as Game
import ./Machine.bend as M
import ./Ports.bend as P
import ./Rate.bend as R
import ./Rule.bend as Rule
import ./RuleCertain3.bend as Three
import ./RuleLeak.bend as Leak
import ./RuleNamed.bend as N
import ./RuleTop.bend as Top
import ./WiringBytes.bend as Y
import ./WiringSix.bend as Six

# The calculator's silicon files, byte by byte.
#
# The calculator hands out the bytes of WiringBytes, which are what
# BlockFile.encode writes for the prints of RuleNamed and ThreeGood, as in
# RuleFiles. For every request in its
# range each file, in one copy with the ports written here, meets the official
# law, and no blueprint file in any number of copies that meets it scores lower,
# or as low with fewer copies. Nothing is open, for any rate up to 4.5 a second.
#
# Cost isn't compared: that a file is the cheapest of its score is not said here.

# ---- The files with their ports, for w silicon a second ----

def file_4x2(+w: R.Rate) -> W.Entry:
  W.Entry{Y.bytes_4x2(),
    [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, w},
     P.Inlet{0n, 1n, Game.West{}, M.Sand{}, R.scale(2n, w)}],
    [P.Outlet{3n, 0n, Game.East{}}],
    [Game.Link{3n, 1n}], 1n}

def file_2x6(+w: R.Rate) -> W.Entry:
  W.Entry{Y.bytes_2x6(),
    [P.Inlet{0n, 2n, Game.West{}, M.Coal{}, w},
     P.Inlet{0n, 3n, Game.West{}, M.Sand{}, R.scale(2n, w)}],
    [P.Outlet{1n, 2n, Game.East{}}],
    [Game.Link{1n, 3n}], 1n}

def file_6x3(+w: R.Rate) -> W.Entry:
  W.Entry{Y.bytes_6x3(),
    [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, w},
     P.Inlet{3n, 0n, Game.South{}, M.Sand{}, R.scale(2n, w)}],
    [P.Outlet{1n, 2n, Game.North{}},
     P.Outlet{4n, 2n, Game.North{}}],
    [Game.Link{0n, 2n}], 1n}

# The file of a design is its layout's bytes beside its ports.
def entry_of(+l: B.Layout, +ins: +List<P.Inlet>, +os: +List<P.Outlet>, +gs: +List<Game.Link>, -bs: +List<U32>,
  same: {Msch.encode(l) == bs : +List<U32>}) -> {W.entry(B.Design{l, ins, os, gs}, 1n) == W.Entry{bs, ins, os, gs, 1n} : W.Entry}:
  %same : {W.entry(B.Design{l, ins, os, gs}, 1n) == W.Entry{_, ins, os, gs, 1n} : W.Entry}
  {==}

def design_4x2(+w: R.Rate) -> {B.Design{Y.layout_4x2(), [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, w}, P.Inlet{0n, 1n, Game.West{}, M.Sand{}, R.scale(2n, w)}], [P.Outlet{3n, 0n, Game.East{}}], [Game.Link{3n, 1n}]} == N.four_by_two(w) : B.Design}:
  {==}

def written_4x2(+w: R.Rate) -> {W.entry(N.four_by_two(w), 1n) == file_4x2(w) : W.Entry}:
  %design_4x2(w) : {W.entry(_, 1n) == file_4x2(w) : W.Entry}
  entry_of(Y.layout_4x2(), [P.Inlet{0n, 0n, Game.West{}, M.Coal{}, w}, P.Inlet{0n, 1n, Game.West{}, M.Sand{}, R.scale(2n, w)}], [P.Outlet{3n, 0n, Game.East{}}], [Game.Link{3n, 1n}], Y.bytes_4x2(), Y.encoded_4x2())

def design_2x6(+w: R.Rate) -> {B.Design{Y.layout_2x6(), [P.Inlet{0n, 2n, Game.West{}, M.Coal{}, w}, P.Inlet{0n, 3n, Game.West{}, M.Sand{}, R.scale(2n, w)}], [P.Outlet{1n, 2n, Game.East{}}], [Game.Link{1n, 3n}]} == N.two_by_six(w) : B.Design}:
  {==}

def written_2x6(+w: R.Rate) -> {W.entry(N.two_by_six(w), 1n) == file_2x6(w) : W.Entry}:
  %design_2x6(w) : {W.entry(_, 1n) == file_2x6(w) : W.Entry}
  entry_of(Y.layout_2x6(), [P.Inlet{0n, 2n, Game.West{}, M.Coal{}, w}, P.Inlet{0n, 3n, Game.West{}, M.Sand{}, R.scale(2n, w)}], [P.Outlet{1n, 2n, Game.East{}}], [Game.Link{1n, 3n}], Y.bytes_2x6(), Y.encoded_2x6())

def design_6x3(+w: R.Rate) -> {B.Design{Y.layout_6x3(), [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, w}, P.Inlet{3n, 0n, Game.South{}, M.Sand{}, R.scale(2n, w)}], [P.Outlet{1n, 2n, Game.North{}}, P.Outlet{4n, 2n, Game.North{}}], [Game.Link{0n, 2n}]} == Three.six_by_three(w) : B.Design}:
  {==}

def written_6x3(+w: R.Rate) -> {W.entry(Three.six_by_three(w), 1n) == file_6x3(w) : W.Entry}:
  %design_6x3(w) : {W.entry(_, 1n) == file_6x3(w) : W.Entry}
  entry_of(Y.layout_6x3(), [P.Inlet{2n, 0n, Game.South{}, M.Coal{}, w}, P.Inlet{3n, 0n, Game.South{}, M.Sand{}, R.scale(2n, w)}], [P.Outlet{1n, 2n, Game.North{}}, P.Outlet{4n, 2n, Game.North{}}], [Game.Link{0n, 2n}], Y.bytes_6x3(), Y.encoded_6x3())

# ---- From designs to files ----

# The file e reads as the layout l, a paste builds just that, and with e's ports
# and copies it meets the official law for q.
def Serves(+q: R.Request, +e: W.Entry, +l: B.Layout) -> Type:
  W.Good(Top.official, q, e, l)

# And no file, measured by its own tiles or by what a paste of it builds, beats a
# tiles in n copies.
def BestFile(+m: W.Measure, +q: R.Request, +e: W.Entry, +l: B.Layout, +a: Nat, +n: Nat) -> Type:
  Serves(q, e, l) & W.Floor(m, Top.official, q, F.Plan{a, n})

def serve(+q: R.Request, +d: B.Design, -e: W.Entry, +ok: W.Yes(W.ready(Pl.layout(d))), +same: {W.entry(d, 1n) == e : W.Entry}, works: Rule.works(q, d, 1n)) ->
    Serves(q, e, Pl.layout(d)):
  %same : Serves(q, _, Pl.layout(d))
  W.entry_good(Top.official, q, d, 1n, ok, {==}, works)

def best(+m: W.Measure, +q: R.Request, +d: B.Design, -e: W.Entry, +a: Nat, +ok: W.Yes(W.ready(Pl.layout(d))), +same: {W.entry(d, 1n) == e : W.Entry},
  h: N.Best(q, d, a, 1n)) -> BestFile(m, q, e, Pl.layout(d), a, 1n):
  (works, t) = h
  (area, floor) = t
  (serve(q, d, e, ok, same, works), W.floor_files(m, Top.official, q, F.Plan{a, 1n}, floor))

# ---- The three files ----

# 0 < w <= 3/2 silicon a second, with enough coal c and sand s.
law best_file_4x2:
  for +m: W.Measure
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +some: {Nat.is_lt(0n, R.num(w)) == True{} : Bool}
  for +le: R.Le(w, R.Rate{3n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  BestFile(m, R.Request{w, c, s}, file_4x2(w), Pl.layout(N.four_by_two(w)), 8n, 1n)

def best_file_4x2(m, w, c, s, some, le, coal, sand):
  best(m, R.Request{w, c, s}, N.four_by_two(w), file_4x2(w), 8n, {==}, written_4x2(w), N.best_one(w, c, s, some, le, coal, sand))

# 3/2 < w <= 3.
law best_file_2x6:
  for +m: W.Measure
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, R.Rate{3n, 1n})
  for +le: R.Le(w, R.Rate{3n, 0n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  BestFile(m, R.Request{w, c, s}, file_2x6(w), Pl.layout(N.two_by_six(w)), 12n, 1n)

def best_file_2x6(m, w, c, s, more, le, coal, sand):
  best(m, R.Request{w, c, s}, N.two_by_six(w), file_2x6(w), 12n, {==}, written_2x6(w), N.best_two(w, c, s, more, le, coal, sand))

# 3 < w <= 9/2. RuleLeak.no_tight closes what RuleCertain3 leaves open, as in
# RuleClosed.best_6x3.
law best_file_6x3:
  for +m: W.Measure
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, R.Rate{3n, 0n})
  for +le: R.Le(w, R.Rate{9n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  BestFile(m, R.Request{w, c, s}, file_6x3(w), Pl.layout(Three.six_by_three(w)), 18n, 1n)

def best_file_6x3(m, w, c, s, more, le, coal, sand):
  best(m, R.Request{w, c, s}, Three.six_by_three(w), file_6x3(w), 18n, {==}, written_6x3(w), Three.best_6x3(Leak.no_tight(), w, c, s, more, le, coal, sand))

# Only that the 6x3 serves the request.
law file_6x3_serves:
  for +w: R.Rate
  for +c: R.Rate
  for +s: R.Rate
  for +more: N.More(w, R.Rate{3n, 0n})
  for +le: R.Le(w, R.Rate{9n, 1n})
  for +coal: R.Le(w, c)
  for +sand: R.Le(R.scale(2n, w), s)
  Serves(R.Request{w, c, s}, file_6x3(w), Pl.layout(Three.six_by_three(w)))

def file_6x3_serves(w, c, s, more, le, coal, sand):
  serve(R.Request{w, c, s}, Three.six_by_three(w), file_6x3(w), {==}, written_6x3(w), Six.works_6x3(w, c, s, more, le, coal, sand))
