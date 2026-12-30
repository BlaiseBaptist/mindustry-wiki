import Base
import ./AnySupply.bend as S
import ./Blocks.bend as B
import ./KeepUp.bend as K
import ./Law.bend as L
import ./Machine.bend as M
import ./Rate.bend as R
import ./Table.bend as Tb
import ./Timing.bend as T

# The claim a print has to meet for the official law (Rule.works), in the place
# KeepUp.KeepUp has for the earlier one. A statement only: nothing is proved here.
#
# x is the print's start under Nominal timing, y under Float, r the silicon a
# second asked of one copy, gs the items a tick each inlet guarantees. For all
# arrivals that keep the guarantee, one constant bounds the silicon that is
# missing (Nominal) and one the smelters' work that is missing (Float).
def SteadyAny(+x: B.Live, +y: B.Live, +r: R.Rate, +gs: +List<R.Rate>) -> Type:
  S.sure_from(~B.silicon, R.per_tick(r), 1n, gs, x) &
    S.sure_from(~(z => T.work_on(~B.Live, ~B.step, ~L.dial, z)), R.per_tick(T.labour(r)), 1n, gs, y)

# c and s: the rates the coal and the sand inlet are connected for. gc and gd:
# the rates they guarantee. Both pairs are enough for r and are carried by the
# inlet blocks, each on its own. AnySupply.suits ties them for a linked phase
# conveyor.
def AnyUp(+p: Tb.Print, +top: R.Rate) -> Type:
  @+r:R.Rate -> @+some:Tb.positive(r) -> @+le:R.Le(r, top) ->
    @+c:R.Rate -> @+s:R.Rate -> @+h:K.Enough(Tb.base_of(p), r, c, s) ->
    @+gc:R.Rate -> @+gd:R.Rate -> @+g:K.Enough(Tb.base_of(p), r, gc, gd) ->
    @+fit:M.Yes(S.suits(L.inlets(Tb.made(p, c, s)), L.inlets(Tb.made(p, gc, gd)))) -> @+l:B.Luck ->
      SteadyAny(K.begin(p, c, s, M.Nominal{}, l), K.begin(p, c, s, M.Float{}, l), r, S.asked(Tb.made(p, gc, gd)))
