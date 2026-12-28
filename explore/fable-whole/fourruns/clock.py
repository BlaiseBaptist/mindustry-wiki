# Part 2e of model/FourRuns.bend: the craft clock under both timings (P8).
# cc counts the working steps before the step that ends the craft: a lower bound under Float, exact under Nominal.
from belts import K

def text():
    nom = '\n'.join('    case %dn:\n      %d' % (k, 39 - k) for k in range(40))
    on = '\n'.join('    case %dn:\n      (({==}, {==}), ({==}, {==}))' % k for k in range(1, 40))
    over = '\n'.join('    case %dn:\n      Empty.absurd(Over(M.Nominal{}, %dn, nom(%dn)), yes_no(True{}, {==}, e))' % (k, k, k) for k in range(1, 40))
    still = '\n'.join('    case %dn:\n      {==}' % k for k in range(40))
    return f'''
# ---- The craft clock ----

# Progress under Nominal with cc steps to go.
def nom(cc: Nat) -> U32:
  match cc:
{nom}
    case 40n+k:
      0

def Clk(t: M.Timing, +cc: Nat, +pr: U32) -> Data:
  match t:
    case M.Float{{}}:
      T.Ahead(cc, pr)
    case M.Nominal{{}}:
      M.Both(Le(cc, 39n), {{pr == nom(cc) : U32}})

# Under Nominal a step that does not end the craft leaves one step less.
def Tight(t: M.Timing, +cc: Nat) -> Data:
  match t:
    case M.Float{{}}:
      Unit
    case M.Nominal{{}}:
      Le(1n, cc)

# Under Nominal an idle smelter is not counted as working.
def Still(t: M.Timing, +pr: U32) -> Data:
  match t:
    case M.Float{{}}:
      Unit
    case M.Nominal{{}}:
      M.No(U32.is_eq(pr, T.pace(M.Nominal{{}}, pr)))

def step_of(+t: M.Timing, +pr: U32) -> U32:
  M.rounded((pr + gain_of(t) : U32))

def On(+t: M.Timing, +cc: Nat, +pr: U32) -> Data:
  M.Both(Clk(t, A.pred(cc), M.within(step_of(t, pr))), M.Both({{T.pace(t, pr) == M.within(step_of(t, pr)) : U32}}, Tight(t, cc)))

def Over(+t: M.Timing, +cc: Nat, +pr: U32) -> Data:
  M.Both({{cc == 0n : Nat}}, M.Both(Clk(t, 39n, M.within((step_of(t, pr) - full_of(t) : U32))), {{T.pace(t, pr) == M.within((step_of(t, pr) - full_of(t) : U32)) : U32}}))

def nom_on(cc: Nat, +le: Le(cc, 39n), +e: M.Yes(U32.is_lt(step_of(M.Nominal{{}}, nom(cc)), 40))) -> On(M.Nominal{{}}, cc, nom(cc)):
  match cc:
    case 0n:
      Empty.absurd(On(M.Nominal{{}}, 0n, nom(0n)), M.clash(e))
{on}
    case 40n+j:
      Empty.absurd(On(M.Nominal{{}}, 40n+j, nom(40n+j)), M.clash(le))

def nom_over(cc: Nat, +le: Le(cc, 39n), +e: M.No(U32.is_lt(step_of(M.Nominal{{}}, nom(cc)), 40))) -> Over(M.Nominal{{}}, cc, nom(cc)):
  match cc:
    case 0n:
      ({{==}}, (({{==}}, {{==}}), {{==}}))
{over}
    case 40n+j:
      Empty.absurd(Over(M.Nominal{{}}, 40n+j, nom(40n+j)), M.clash(le))

def nom_still(cc: Nat, +le: Le(cc, 39n)) -> Still(M.Nominal{{}}, nom(cc)):
  match cc:
{still}
    case 40n+j:
      Empty.absurd(Still(M.Nominal{{}}, nom(40n+j)), M.clash(le))

def yes_at(-a: U32, -b: U32, eq: {{a == b : U32}}, e: M.Yes(U32.is_lt(step_of(M.Nominal{{}}, a), 40))) -> M.Yes(U32.is_lt(step_of(M.Nominal{{}}, b), 40)):
  %eq : M.Yes(U32.is_lt(step_of(M.Nominal{{}}, _), 40))
  e

def no_at(-a: U32, -b: U32, eq: {{a == b : U32}}, e: M.No(U32.is_lt(step_of(M.Nominal{{}}, a), 40))) -> M.No(U32.is_lt(step_of(M.Nominal{{}}, b), 40)):
  %eq : M.No(U32.is_lt(step_of(M.Nominal{{}}, _), 40))
  e

# A working step that does not end the craft.
def clk_on(t: M.Timing, +cc: Nat, +pr: U32, +clk: Clk(t, cc, pr), +e: M.Yes(U32.is_lt(step_of(t, pr), full_of(t)))) -> On(t, cc, pr):
  match t:
    case M.Float{{}}:
      (T.turn_on(cc, pr, clk, e), (T.pace_on(pr, e), Unit{{}}))
    case M.Nominal{{}}:
      (+le, +eq) = clk
      %Equal.sym(U32, pr, nom(cc), eq) : On(M.Nominal{{}}, cc, _)
      nom_on(cc, le, yes_at(pr, nom(cc), eq, e))

# The step that ends the craft: the clock was at 0 and starts again at 39.
def clk_over(t: M.Timing, +cc: Nat, +pr: U32, +clk: Clk(t, cc, pr), +e: M.No(U32.is_lt(step_of(t, pr), full_of(t)))) -> Over(t, cc, pr):
  match t:
    case M.Float{{}}:
      (T.first({{cc == 0n : Nat}}, T.Ahead(39n, M.within((T.stepped(pr) - M.one() : U32))), T.turn_over(cc, pr, clk, e)),
        (T.second({{cc == 0n : Nat}}, T.Ahead(39n, M.within((T.stepped(pr) - M.one() : U32))), T.turn_over(cc, pr, clk, e)), T.pace_over(pr, e)))
    case M.Nominal{{}}:
      (+le, +eq) = clk
      %Equal.sym(U32, pr, nom(cc), eq) : Over(M.Nominal{{}}, cc, _)
      nom_over(cc, le, no_at(pr, nom(cc), eq, e))

def clk_le(t: M.Timing, +cc: Nat, +pr: U32, +clk: Clk(t, cc, pr)) -> Le(cc, 39n):
  match t:
    case M.Float{{}}:
      T.first(Le(cc, 39n), T.Below(pr, T.lim(cc)), clk)
    case M.Nominal{{}}:
      T.first(Le(cc, 39n), {{pr == nom(cc) : U32}}, clk)

def clk_still(t: M.Timing, +cc: Nat, +pr: U32, +clk: Clk(t, cc, pr)) -> Still(t, pr):
  match t:
    case M.Float{{}}:
      Unit{{}}
    case M.Nominal{{}}:
      (+le, +eq) = clk
      %Equal.sym(U32, pr, nom(cc), eq) : Still(M.Nominal{{}}, _)
      nom_still(cc, le)

def clk0(t: M.Timing) -> Clk(t, 39n, 0):
  match t:
    case M.Float{{}}:
      T.begins_ahead(0, {K('T.Below(0, 13421760)')})
    case M.Nominal{{}}:
      ({{==}}, {{==}})

# A smelter whose clock made the full step counts as working.
def w_one(+t: M.Timing, +pr: U32, +x: U32, eq: {{T.pace(t, pr) == x : U32}}) -> Le(1n, M.ones(U32.is_eq(x, T.pace(t, pr)))):
  %Equal.sym(U32, T.pace(t, pr), x, eq) : Le(1n, M.ones(U32.is_eq(x, _)))
  ones_yes(U32.is_eq(x, x), M.u32_same(x))
'''
