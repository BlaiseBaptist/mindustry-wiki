import Base
import ./Blocks.bend as B
import ./Last.bend as Last
import ./LastSplit.bend as S
import ./Machine.bend as M

# The test for a trail in stages, for the kernel, which can't compile a design and test it in one step.
# full: the design at full supply. s: its site. p: its plant.
def given(+d: B.Design, +t: S.Trail, +full: B.Design, +s: B.Site, +p: B.Plant, a: {full == Last.filled(d) : B.Design}, b: {s == B.site(full) : B.Site}, c: {p == B.plant_of(s, M.Nominal{}, S.luck_of(t)) : B.Plant},
  +r: M.Yes(S.rushes(60n, S.parts_of(p), S.feeds_of(p), t))) -> M.Yes(S.rushed(d, t)):
  %a : M.Yes(S.rushes(60n, S.parts_of(B.plant_of(B.site(_), M.Nominal{}, S.luck_of(t))), S.feeds_of(B.plant_of(B.site(_), M.Nominal{}, S.luck_of(t))), t))
  %b : M.Yes(S.rushes(60n, S.parts_of(B.plant_of(_, M.Nominal{}, S.luck_of(t))), S.feeds_of(B.plant_of(_, M.Nominal{}, S.luck_of(t))), t))
  %c : M.Yes(S.rushes(60n, S.parts_of(_), S.feeds_of(_), t))
  r
