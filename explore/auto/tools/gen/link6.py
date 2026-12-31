import re
s=open('AutoNight.bend').read()
a=s.index("law outlets_wake:"); t=s[a:]
t=t.replace("outlets_wake","owes_wake").replace("Ta.Outlets(","Ta.Owes(").rstrip()
combos=["Nil{} Nil{} Nil{} Con{+c0, +os}","Nil{} Nil{} Con{+c, +cs} Nil{}","Nil{} Nil{} Con{+c, +cs} Con{+c0, +os}","Nil{} Con{+x, +xr} Nil{} Nil{}","Nil{} Con{+x, +xr} Nil{} Con{+c0, +os}","Nil{} Con{+x, +xr} Con{+c, +cs} Nil{}","Nil{} Con{+x, +xr} Con{+c, +cs} Con{+c0, +os}","Con{+p, +ps} Nil{} Nil{} Nil{}","Con{+p, +ps} Nil{} Nil{} Con{+c0, +os}","Con{+p, +ps} Nil{} Con{+c, +cs} Nil{}","Con{+p, +ps} Nil{} Con{+c, +cs} Con{+c0, +os}","Con{+p, +ps} Con{+x, +xr} Nil{} Nil{}","Con{+p, +ps} Con{+x, +xr} Nil{} Con{+c0, +os}","Con{+p, +ps} Con{+x, +xr} Con{+c, +cs} Nil{}"]
bad=''.join("    case %s:\n      Empty.absurd(Done(%s), h)\n"%(c,"x <> xr" if "+x," in c else "Nil{}") for c in combos)
new='''# ---- A phase conveyor and its end stay in step ----

# Everybody has had its update.
def Done(xs: +List<Sp.Spot>) -> Data:
  match xs:
    case Nil{}:
      Unit
    case Con{+x, r}:
      M.Both({Sp.fresh_of(x) == False{} : Bool}, Done(r))

def all_done(parts: +List<B.Part>, xs: +List<Sp.Spot>, cells: +List<B.Cell>, olds: +List<B.Cell>, +r: Sp.Rule, +done: +List<Nat>, +k: Nat, h: Sp.Good(parts, xs, cells, olds, r, Nil{}, done, k)) -> Done(xs):
  match parts xs cells olds:
    case Nil{} Nil{} Nil{} Nil{}:
      Unit{}
    case Con{+p, +ps} Con{+x, +xr} Con{+c, +cs} Con{+c0, +os}:
      (hd, tl) = h
      (fit, q) = hd
      (spot_ready(k, x, c, done, q), all_done(ps, xr, cs, os, r, done, 1n+k, tl))
'''+bad+'''
def lag_low(had: Bool, odd: Bool, full: Bool) -> T.Le(Sp.lag(True{}, had, odd, full, True{}), Sp.lag(False{}, had, odd, full, False{})):
  match had odd full:
'''+''.join("    case %s{} %s{} %s{}:\n      {==}\n"%(a,b,c) for a in('True','False') for b in('True','False') for c in('True','False'))+'''
def lag_fall(room: Bool, +a: Nat, +b: Nat, +r: Nat, +l: T.Le(a, b), +h: T.Le(Sp.lag_of(room, b), r)) -> T.Le(Sp.lag_of(room, a), r):
  match room:
    case True{}:
      A.zero_le(r)
    case False{}:
      A.le_trans(a, b, r, l, h)

def drawn_wake(y: Sp.Spot, +nap: Bool, +j: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +fr: {Sp.fresh_of(y) == False{} : Bool}, h: Sp.Drawn(j, False{}, item, n, odd, had, Some{y})) -> Sp.Drawn(j, True{}, item, n, odd, had, Some{Wa.wake_spot(y, nap)}):
  match y:
    case Sp.Tail{+end, +it, +k, +r, +g, +from}:
      (a, h1) = h
      (b, c) = h1
      (a, (b, lag_fall(Nat.is_lt(n, 10n), Sp.lag(True{}, had, odd, Sp.is_full(k), True{}), Sp.lag(False{}, had, odd, Sp.is_full(k), False{}), r, lag_low(had, odd, Sp.is_full(k)),
        (%fr : T.Le(Sp.lag_of(Nat.is_lt(n, 10n), Sp.lag(False{}, had, odd, Sp.is_full(k), _)), r)
          c))))
    case Sp.Melt{a, b, c, d, e, f, g, i, k}:
      h
    case Sp.Head{a, b, c, d, e}:
      h
    case Sp.Drain{a, b, c, d, e}:
      h
    case Sp.Link{a, b, c, d, e, f}:
      h
    case Sp.Idle{a}:
      h
    case Sp.Rest{}:
      h

def pulls_wake(y: Sp.Spot, +nap: Bool, +j: Nat, +item: M.Item, h: Sp.Pulls(j, item, Some{y})) -> Sp.Pulls(j, item, Some{Wa.wake_spot(y, nap)}):
  match y:
    case Sp.Link{a, b, c, d, e, f}:
      h
    case Sp.Tail{a, b, c, d, e, f}:
      h
    case Sp.Melt{a, b, c, d, e, f, g, i, k}:
      h
    case Sp.Head{a, b, c, d, e}:
      h
    case Sp.Drain{a, b, c, d, e}:
      h
    case Sp.Idle{a}:
      h
    case Sp.Rest{}:
      h

def drawn_get(zs: +List<Sp.Spot>, cs: +List<B.Cell>, i: Nat, +j: Nat, +item: M.Item, +n: Nat, +odd: Bool, +had: Bool, +d: Done(zs), h: Sp.Drawn(j, False{}, item, n, odd, had, List.get(&2, Sp.Spot, zs, i))) ->
    Sp.Drawn(j, True{}, item, n, odd, had, List.get(&2, Sp.Spot, Wa.wake_all(zs, cs), i)):
  match zs i:
    case Nil{} i:
      h
    case Con{+x, +r} 0n:
      (a, b) = d
      drawn_wake(x, Wa.nap_head(cs), j, item, n, odd, had, a, h)
    case Con{+x, +r} 1n+i:
      (a, b) = d
      drawn_get(r, Wa.after_head(cs), i, j, item, n, odd, had, b, h)

def pulls_get(zs: +List<Sp.Spot>, cs: +List<B.Cell>, i: Nat, +j: Nat, +item: M.Item, h: Sp.Pulls(j, item, List.get(&2, Sp.Spot, zs, i))) -> Sp.Pulls(j, item, List.get(&2, Sp.Spot, Wa.wake_all(zs, cs), i)):
  match zs i:
    case Nil{} i:
      h
    case Con{+x, +r} 0n:
      pulls_wake(x, Wa.nap_head(cs), j, item, h)
    case Con{+x, +r} 1n+i:
      pulls_get(r, Wa.after_head(cs), i, j, item, h)

def tie_wake(x: Sp.Spot, +nap: Bool, +zs: +List<Sp.Spot>, +cs: +List<B.Cell>, +j: Nat, +fr: {Sp.fresh_of(x) == False{} : Bool}, +d: Done(zs), h: Sp.Tie(zs, j, x)) -> Sp.Tie(Wa.wake_all(zs, cs), j, Wa.wake_spot(x, nap)):
  match x:
    case Sp.Link{+fresh, +item, +n, +odd, +had, +far}:
      drawn_get(zs, cs, far, j, item, n, odd, had, d, (%fr : Sp.Drawn(j, _, item, n, odd, had, List.get(&2, Sp.Spot, zs, far))
        h))
    case Sp.Tail{+fresh, +item, +n, +r, +g, +from}:
      pulls_get(zs, cs, from, j, item, h)
    case Sp.Melt{a, b, c, d, e, f, g, i, k}:
      Unit{}
    case Sp.Head{a, b, c, d, e}:
      Unit{}
    case Sp.Drain{a, b, c, d, e}:
      Unit{}
    case Sp.Idle{a}:
      Unit{}
    case Sp.Rest{}:
      Unit{}

def ties_wake(xs: +List<Sp.Spot>, +ds: +List<B.Cell>, +zs: +List<Sp.Spot>, +cs: +List<B.Cell>, +j: Nat, dx: Done(xs), +d: Done(zs), h: Sp.Ties(xs, zs, j)) -> Sp.Ties(Wa.wake_all(xs, ds), Wa.wake_all(zs, cs), j):
  match xs:
    case Nil{}:
      Unit{}
    case Con{+x, +r}:
      (a, b) = dx
      (u, v) = h
      (tie_wake(x, Wa.nap_head(ds), zs, cs, j, a, d, u), ties_wake(r, Wa.after_head(ds), zs, cs, 1n+j, b, d, v))

'''
hd=t[:t.index("def owes_wake(")].replace("owes_wake","outlets_wake").replace("Ta.Owes(","Ta.Outlets(").replace("for bs:","for +bs:")
end='''

'''+hd+'''def outlets_wake(bs, parts, xs, cells, olds, r, done, k, good, few, h):
  +d = {all_done(parts, xs, cells, olds, r, done, k, good) : Done(xs)}
  (owes_wake(bs, parts, xs, cells, olds, r, done, k, good, few, M.fst(Ta.Owes(bs, xs, 0n, 0n), Sp.Ties(xs, xs, 0n), h)), ties_wake(xs, cells, xs, cells, 0n, d, d, M.snd(Ta.Owes(bs, xs, 0n, 0n), Sp.Ties(xs, xs, 0n), h)))
'''
s=s[:a]+t+'\n\n'+new+end.lstrip('\n')
open('AutoNight.bend','w').write(s)
