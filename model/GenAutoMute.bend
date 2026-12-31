import Base
import ./Arith.bend as A
import ./Drift.bend as Dr
import ./GenAutoCert.bend as C
import ./GenAutoGoes.bend as Go
import ./GenAutoPut.bend as Pu
import ./GenAutoShut.bend as Sh
import ./GenAutoSpot.bend as Sp
import ./GenAutoState.bend as S
import ./GenAutoStep.bend as Se
import ./GenBlocks.bend as G
import ./Machine.bend as M

# No maker of the print takes what it makes: the one before a door is the recipe's maker, and that doesn't need it.

def rest_mute(c: G.Cell, +item: Nat, +h: M.No(Sp.is_craft(c))) -> Sh.Refuses(False{}, Some{c}, item):
  match c:
    case G.Craft{+k, +held, +p, +turn}:
      Empty.absurd(M.No(G.needed(G.nth0(G.needs_of(k), item))), A.true_false(h))
    case G.Belt{a, b, c}:
      Unit{}
    case G.Held{a, b, c, d, e}:
      Unit{}
    case G.Lanes{a, b, c, d, e}:
      Unit{}
    case G.Stock{a, b, c, d, e, f}:
      Unit{}
    case G.Flips{a, b, c, d}:
      Unit{}
    case G.Lift{a, b, c}:
      Unit{}
    case G.Tray{a, b, c, d, e, f}:
      Unit{}
    case G.Still{}:
      Unit{}

def no_need(+mk: G.Maker, +fr: Go.Free(mk)) -> M.No(G.needed(C.need(mk, G.makes_of(mk)))):
  %Equal.sym(Nat, C.need(mk, G.makes_of(mk)), 0n, fr) : M.No(G.needed(_))
  {==}

def make_mute(+r: Sp.Rule, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fresh: Bool, +did: Bool, +held: +List<Nat>, +steps: Nat, +rest: Nat, +fr: Go.Free(Sp.r_mk(r)), h: Sp.Makes(r, p, c, c0, fresh, did, held, steps, rest)) -> Sh.Refuses(False{}, Some{c}, G.makes_of(Sp.r_mk(r))):
  (a, h1) = h
  (ec, h2) = h1
  %Equal.sym(G.Cell, c, Sp.make_cell(Sp.r_mk(r), held, c), ec) : Sh.Refuses(False{}, Some{_}, G.makes_of(Sp.r_mk(r)))
  no_need(Sp.r_mk(r), fr)

def belt_mute(+r: Sp.Rule, +item: Nat, +quick: Bool, +p: G.Part, +c: G.Cell, +due: Dr.Due, h: Sp.Runs(r, item, quick, p, c, due)) -> Sh.Refuses(False{}, Some{c}, G.makes_of(Sp.r_mk(r))):
  (a, h1) = h
  (ec, h2) = h1
  %Equal.sym(G.Cell, c, Sp.belt_cell(c), ec) : Sh.Refuses(False{}, Some{_}, G.makes_of(Sp.r_mk(r)))
  Unit{}

def lazy_mute(+r: Sp.Rule, +p: G.Part, +c: G.Cell, h: Sp.Lazy(p, c)) -> Sh.Refuses(False{}, Some{c}, G.makes_of(Sp.r_mk(r))):
  match h:
    case Inl{x}:
      (a, ec) = x
      %Equal.sym(G.Cell, c, G.Belt{G.Empty{}, M.one(), Sp.nap_of(c)}, ec) : Sh.Refuses(False{}, Some{_}, G.makes_of(Sp.r_mk(r)))
      Unit{}
    case Inr{x}:
      (a, ec) = x
      %Equal.sym(G.Cell, c, G.Still{}, ec) : Sh.Refuses(False{}, Some{_}, G.makes_of(Sp.r_mk(r)))
      Unit{}

def spot_mute(x: C.Spot, +r: Sp.Rule, +p: G.Part, +c: G.Cell, +c0: G.Cell, +fr: Go.Free(Sp.r_mk(r)), h: Sp.Fit(r, p, x, c, c0)) -> Sh.Refuses(False{}, Some{c}, G.makes_of(Sp.r_mk(r))):
  match x:
    case C.Make{+fresh, +did, +o, +g, +held, +steps, +rest}:
      make_mute(r, p, c, c0, fresh, did, held, steps, rest, fr, h)
    case C.Head{+fresh, +item, +quick, +due, +h0}:
      (a, h1) = h
      (b, h2) = h1
      belt_mute(r, item, quick, p, c, due, b)
    case C.Drain{+fresh, +quick, +side, +due, +s}:
      (a, h1) = h
      (b, h2) = h1
      belt_mute(r, G.makes_of(Sp.r_mk(r)), quick, p, c, due, b)
    case C.Link{+fresh, +item, +n, +odd, +had, +far}:
      (a, h1) = h
      (b, h2) = h1
      (ep, ec) = b
      %Equal.sym(G.Cell, c, Sp.stock_cell(Sp.r_mk(r), item, n, M.ones(odd), had, c), ec) : Sh.Refuses(False{}, Some{_}, G.makes_of(Sp.r_mk(r)))
      Unit{}
    case C.Tail{+fresh, +item, +n, +k, +h0, +from, +side}:
      (a, h1) = h
      (b, h2) = h1
      (ep, ec) = b
      %Equal.sym(G.Cell, c, Sp.stock_cell(Sp.r_mk(r), item, n, Sp.count_of(c), Sp.had_of(c), c), ec) : Sh.Refuses(False{}, Some{_}, G.makes_of(Sp.r_mk(r)))
      Unit{}
    case C.Idle{+fresh}:
      (a, h1) = h
      lazy_mute(r, p, c, h1)
    case C.Rest{}:
      (a, h1) = h
      (b, h2) = h1
      rest_mute(c, G.makes_of(Sp.r_mk(r)), b)

def mute_go(parts: +List<G.Part>, xs: +List<C.Spot>, cs: +List<G.Cell>, os: +List<G.Cell>, j: Nat, +r: Sp.Rule, +todo: +List<Nat>, +done: +List<Nat>, +k: Nat, +fr: Go.Free(Sp.r_mk(r)), good: Sp.Good(parts, xs, cs, os, r, todo, done, k)) -> Sh.Refuses(False{}, List.get(&2, G.Cell, cs, j), G.makes_of(Sp.r_mk(r))):
  match parts xs cs os j:
    case Con{+p, +ps} Con{+x, +xr} Con{+c, +cr} Con{+c0, +or} 0n:
      (g1, g2) = good
      (fit, q) = g1
      spot_mute(x, r, p, c, c0, fr, fit)
    case Con{+p, +ps} Con{+x, +xr} Con{+c, +cr} Con{+c0, +or} 1n++i:
      (g1, g2) = good
      mute_go(ps, xr, cr, or, i, r, todo, done, 1n+k, fr, g2)
    case Nil{} Nil{} Nil{} Nil{} +j:
      Unit{}
    case Con{+p, +ps} Nil{} Nil{} Nil{} +j:
      Empty.absurd(Sh.Refuses(False{}, List.get(&2, G.Cell, Nil{}, j), G.makes_of(Sp.r_mk(r))), good)
    case Nil{} Con{+x, +xs} Nil{} Nil{} +j:
      Empty.absurd(Sh.Refuses(False{}, List.get(&2, G.Cell, Nil{}, j), G.makes_of(Sp.r_mk(r))), good)
    case Con{+p, +ps} Con{+x, +xs} Nil{} Nil{} +j:
      Empty.absurd(Sh.Refuses(False{}, List.get(&2, G.Cell, Nil{}, j), G.makes_of(Sp.r_mk(r))), good)
    case Nil{} Nil{} Con{+c, +cs} Nil{} +j:
      Empty.absurd(Sh.Refuses(False{}, List.get(&2, G.Cell, c <> cs, j), G.makes_of(Sp.r_mk(r))), good)
    case Con{+p, +ps} Nil{} Con{+c, +cs} Nil{} +j:
      Empty.absurd(Sh.Refuses(False{}, List.get(&2, G.Cell, c <> cs, j), G.makes_of(Sp.r_mk(r))), good)
    case Nil{} Con{+x, +xs} Con{+c, +cs} Nil{} +j:
      Empty.absurd(Sh.Refuses(False{}, List.get(&2, G.Cell, c <> cs, j), G.makes_of(Sp.r_mk(r))), good)
    case Con{+p, +ps} Con{+x, +xs} Con{+c, +cs} Nil{} +j:
      Empty.absurd(Sh.Refuses(False{}, List.get(&2, G.Cell, c <> cs, j), G.makes_of(Sp.r_mk(r))), good)
    case Nil{} Nil{} Nil{} Con{+o, +os} +j:
      Empty.absurd(Sh.Refuses(False{}, List.get(&2, G.Cell, Nil{}, j), G.makes_of(Sp.r_mk(r))), good)
    case Con{+p, +ps} Nil{} Nil{} Con{+o, +os} +j:
      Empty.absurd(Sh.Refuses(False{}, List.get(&2, G.Cell, Nil{}, j), G.makes_of(Sp.r_mk(r))), good)
    case Nil{} Con{+x, +xs} Nil{} Con{+o, +os} +j:
      Empty.absurd(Sh.Refuses(False{}, List.get(&2, G.Cell, Nil{}, j), G.makes_of(Sp.r_mk(r))), good)
    case Con{+p, +ps} Con{+x, +xs} Nil{} Con{+o, +os} +j:
      Empty.absurd(Sh.Refuses(False{}, List.get(&2, G.Cell, Nil{}, j), G.makes_of(Sp.r_mk(r))), good)
    case Nil{} Nil{} Con{+c, +cs} Con{+o, +os} +j:
      Empty.absurd(Sh.Refuses(False{}, List.get(&2, G.Cell, c <> cs, j), G.makes_of(Sp.r_mk(r))), good)
    case Con{+p, +ps} Nil{} Con{+c, +cs} Con{+o, +os} +j:
      Empty.absurd(Sh.Refuses(False{}, List.get(&2, G.Cell, c <> cs, j), G.makes_of(Sp.r_mk(r))), good)
    case Nil{} Con{+x, +xs} Con{+c, +cs} Con{+o, +os} +j:
      Empty.absurd(Sh.Refuses(False{}, List.get(&2, G.Cell, c <> cs, j), G.makes_of(Sp.r_mk(r))), good)

def mute_at(to: Maybe<&2, Nat>, +e: S.Hall, +v: Maybe<&2, Nat>, +xs: +List<C.Spot>, w: G.Work, +fr: Go.Free(Sp.r_mk(S.h_r(e))), st: Pu.Stand(e, v, xs, w)) -> Sh.Refuses(False{}, G.cell_at(G.cells_of(w), to), G.makes_of(Sp.r_mk(S.h_r(e)))):
  match to w:
    case None{} +w:
      Unit{}
    case Some{+j} G.Work{+cells, +done, +todo, sold, wrong, lost}:
      (b, fl) = st
      mute_go(S.h_parts(e), xs, cells, S.h_olds(e), j, S.h_r(e), Pu.before(v, todo), done, 0n, fr, S.b_good(e, xs, cells, Pu.before(v, todo), done, b))
