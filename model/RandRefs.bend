import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./GenBlocks.bend as G
import ./Machine.bend as M
import ./RandSide.bend as S

# What a block of one part may point at: a block of its own part, or one of the other part that
# never takes what it is offered (a maker that doesn't need it, a node, a pipe). Then whether
# a block accepts an item is the same for the part on its own as for the whole print.

def Yes(b: Bool) -> Data:
  {b == True{} : Bool}

def No(b: Bool) -> Data:
  {b == False{} : Bool}

def Fact() -> Data:
  {0n == 0n : Nat}

def RoleM() -> Data:
  Maybe<&2, S.Role>

# ---- Blocks that refuse ----

def no_belt(r: Maybe<&2, S.Role>) -> Bool:
  match r:
    case Some{S.Rolling{}}:
      False{}
    case o:
      True{}

def idle(r: Maybe<&2, S.Role>) -> Bool:
  match r:
    case Some{S.Rolling{}}:
      False{}
    case Some{S.Busy{}}:
      False{}
    case o:
      True{}

def no_use(r: Maybe<&2, S.Role>, item: Nat) -> Bool:
  match r:
    case Some{S.Making{k}}:
      Bool.not(G.needed(G.nth0(G.needs_of(k), item)))
    case o:
      no_belt(o)

# A block like this never takes this item, whatever is in it.
def refuses(p: Maybe<&2, G.Part>, r: Maybe<&2, S.Role>, item: Nat) -> Bool:
  match p:
    case None{}:
      no_belt(r)
    case Some{G.Sink{goal}}:
      False{}
    case Some{G.Oven{powered, late, gain, full, near}}:
      no_use(r, item)
    case Some{G.Track{speed, armored, rot, front, aligned}}:
      no_belt(r)
    case Some{G.Lifter{set, kinds, grain, unit, full}}:
      no_belt(r)
    case Some{G.Fixed{}}:
      no_belt(r)
    case o:
      idle(r)

def barren(needs: +List<Nat>) -> Bool:
  match needs:
    case Nil{}:
      True{}
    case Con{0n, r}:
      barren(r)
    case Con{1n+n, r}:
      False{}

def useless(r: Maybe<&2, S.Role>) -> Bool:
  match r:
    case Some{S.Making{k}}:
      barren(G.needs_of(k))
    case o:
      no_belt(o)

# It never takes any item.
def deaf(p: Maybe<&2, G.Part>, r: Maybe<&2, S.Role>) -> Bool:
  match p:
    case Some{G.Oven{powered, late, gain, full, near}}:
      useless(r)
    case o:
      refuses(o, r, 0n)

def barren_at(needs: +List<Nat>, i: Nat, h: Yes(barren(needs))) -> Yes(Bool.not(G.needed(G.nth0(needs, i)))):
  match needs i:
    case Nil{} _:
      {==}
    case Con{0n, r} 0n:
      {==}
    case Con{0n, r} 1n+k:
      barren_at(r, k, h)
    case Con{1n+n, r} _:
      Empty.absurd(Yes(Bool.not(G.needed(G.nth0((1n+n) <> r, i)))), M.clash(h))

def deaf_at(p: Maybe<&2, G.Part>, r: Maybe<&2, S.Role>, item: Nat, h: Yes(deaf(p, r))) -> Yes(refuses(p, r, item)):
  match p r:
    case None{} _:
      h
    case Some{G.Oven{powered, late, gain, full, near}} None{}:
      {==}
    case Some{G.Oven{powered, late, gain, full, near}} Some{S.Making{k}}:
      barren_at(G.needs_of(k), item, h)
    case Some{G.Oven{powered, late, gain, full, near}} Some{S.Rolling{}}:
      h
    case Some{G.Oven{powered, late, gain, full, near}} Some{S.Quiet{}}:
      h
    case Some{G.Oven{powered, late, gain, full, near}} Some{S.Moving{t}}:
      h
    case Some{G.Oven{powered, late, gain, full, near}} Some{S.Busy{}}:
      h
    case Some{G.Track{+speed0, +armored0, +rot0, +front0, +aligned0}} _:
      h
    case Some{G.Hub{+near0}} _:
      h
    case Some{G.Cross{+near0}} _:
      h
    case Some{G.Span{+phase0, +powered0, +to0, +open0, +near0}} _:
      h
    case Some{G.Gate{+kind0, +set0, +near0}} _:
      h
    case Some{G.Lifter{+set0, +kinds0, +grain0, +unit0, +full0}} _:
      h
    case Some{G.Stack{+dock0, +front0, +near0}} _:
      h
    case Some{G.Sink{+goal0}} _:
      h
    case Some{G.Fixed{}} _:
      h

def refuse_none(p: Maybe<&2, G.Part>, r: Maybe<&2, S.Role>, item: Nat, h: Yes(refuses(p, r, item))) -> Yes(refuses(p, None{}, item)):
  match p:
    case None{}:
      {==}
    case Some{G.Sink{goal}}:
      h
    case Some{G.Track{+speed0, +armored0, +rot0, +front0, +aligned0}}:
      {==}
    case Some{G.Oven{+powered0, +late0, +gain0, +full0, +near0}}:
      {==}
    case Some{G.Hub{+near0}}:
      {==}
    case Some{G.Cross{+near0}}:
      {==}
    case Some{G.Span{+phase0, +powered0, +to0, +open0, +near0}}:
      {==}
    case Some{G.Gate{+kind0, +set0, +near0}}:
      {==}
    case Some{G.Lifter{+set0, +kinds0, +grain0, +unit0, +full0}}:
      {==}
    case Some{G.Stack{+dock0, +front0, +near0}}:
      {==}
    case Some{G.Fixed{}}:
      {==}

def refuse_quiet(p: Maybe<&2, G.Part>, item: Nat, h: Yes(refuses(p, None{}, item))) -> Yes(refuses(p, Some{S.Quiet{}}, item)):
  match p:
    case None{}:
      {==}
    case Some{G.Sink{goal}}:
      h
    case Some{G.Track{+speed0, +armored0, +rot0, +front0, +aligned0}}:
      {==}
    case Some{G.Oven{+powered0, +late0, +gain0, +full0, +near0}}:
      {==}
    case Some{G.Hub{+near0}}:
      {==}
    case Some{G.Cross{+near0}}:
      {==}
    case Some{G.Span{+phase0, +powered0, +to0, +open0, +near0}}:
      {==}
    case Some{G.Gate{+kind0, +set0, +near0}}:
      {==}
    case Some{G.Lifter{+set0, +kinds0, +grain0, +unit0, +full0}}:
      {==}
    case Some{G.Stack{+dock0, +front0, +near0}}:
      {==}
    case Some{G.Fixed{}}:
      {==}

def not_no(b: Bool, h: Yes(Bool.not(b))) -> No(b):
  match b:
    case True{}:
      Empty.absurd(No(True{}), M.clash(h))
    case False{}:
      {==}

# Such a block says no.
def refused(n: Nat, +parts: +List<G.Part>, +cells: +List<G.Cell>, +me: Maybe<&2, Nat>, +p: Maybe<&2, G.Part>, +c: Maybe<&2, G.Cell>, +dir: Game.Rot,
  +f: B.From, +item: Nat, +s: Bool, +own: +List<Bool>, h: Yes(refuses(p, S.kindm(c, s, own), item))) -> No(G.accepts(n, parts, cells, me, p, c, dir, f, item)):
  match n p c:
    case 0n _ _:
      {==}
    case 1n++m None{} _:
      {==}
    case 1n++m Some{G.Sink{+goal}} _:
      Empty.absurd(No(True{}), M.clash(h))
    case 1n++m Some{G.Fixed{}} _:
      {==}
    case 1n++m Some{G.Lifter{+set, +kinds, +grain, +unit, +full}} _:
      {==}
    case 1n++m Some{G.Oven{+powered, +late, +gain, +full, +near}} None{}:
      {==}
    case 1n++m Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Craft{+k, +held, +progress, +turn}}:
      %Equal.sym(Bool, G.needed(G.nth0(G.needs_of(k), item)), False{}, not_no(G.needed(G.nth0(G.needs_of(k), item)), h)) :
        No(G.taken(G.guard(_ && Nat.is_lt(G.nth0(held, item), G.cap_of(k)), G.Craft{k, G.more_at(held, item), progress, turn})))
      {==}
    case 1n++m Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Belt{+load, +low, +nap}}:
      {==}
    case 1n++m Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Held{+held0, +from0, +gate0, +age0, +turns0}}:
      {==}
    case 1n++m Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Lanes{+seen0, +e0, +n0, +w0, +s0}}:
      {==}
    case 1n++m Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}}:
      {==}
    case 1n++m Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Flips{+e0, +n0, +w0, +s0}}:
      {==}
    case 1n++m Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Lift{+timer0, +last0, +ps0}}:
      {==}
    case 1n++m Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}}:
      {==}
    case 1n++m Some{G.Oven{+powered, +late, +gain, +full, +near}} Some{G.Still{}}:
      {==}
    case 1n++m Some{G.Track{+speed, +armored, +rot, +front, +aligned}} None{}:
      {==}
    case 1n++m Some{G.Track{+speed, +armored, +rot, +front, +aligned}} Some{G.Belt{+load, +low, +nap}}:
      Empty.absurd(No(G.accepts(1n+m, parts, cells, me, Some{G.Track{speed, armored, rot, front, aligned}}, Some{G.Belt{load, low, nap}}, dir, f, item)), M.clash(h))
    case 1n++m Some{G.Track{+speed, +armored, +rot, +front, +aligned}} Some{G.Craft{+k0, +held0, +progress0, +turn0}}:
      {==}
    case 1n++m Some{G.Track{+speed, +armored, +rot, +front, +aligned}} Some{G.Held{+held0, +from0, +gate0, +age0, +turns0}}:
      {==}
    case 1n++m Some{G.Track{+speed, +armored, +rot, +front, +aligned}} Some{G.Lanes{+seen0, +e0, +n0, +w0, +s0}}:
      {==}
    case 1n++m Some{G.Track{+speed, +armored, +rot, +front, +aligned}} Some{G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}}:
      {==}
    case 1n++m Some{G.Track{+speed, +armored, +rot, +front, +aligned}} Some{G.Flips{+e0, +n0, +w0, +s0}}:
      {==}
    case 1n++m Some{G.Track{+speed, +armored, +rot, +front, +aligned}} Some{G.Lift{+timer0, +last0, +ps0}}:
      {==}
    case 1n++m Some{G.Track{+speed, +armored, +rot, +front, +aligned}} Some{G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}}:
      {==}
    case 1n++m Some{G.Track{+speed, +armored, +rot, +front, +aligned}} Some{G.Still{}}:
      {==}
    case 1n++m Some{G.Hub{+near}} None{}:
      {==}
    case 1n++m Some{G.Hub{+near}} Some{G.Held{+held, +from, +gate, +age, +turns}}:
      Empty.absurd(No(G.accepts(1n+m, parts, cells, me, Some{G.Hub{near}}, Some{G.Held{held, from, gate, age, turns}}, dir, f, item)), M.clash(h))
    case 1n++m Some{G.Hub{+near}} Some{G.Belt{+load, +low, +nap}}:
      {==}
    case 1n++m Some{G.Hub{+near}} Some{G.Craft{+k0, +held0, +progress0, +turn0}}:
      {==}
    case 1n++m Some{G.Hub{+near}} Some{G.Lanes{+seen0, +e0, +n0, +w0, +s0}}:
      {==}
    case 1n++m Some{G.Hub{+near}} Some{G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}}:
      {==}
    case 1n++m Some{G.Hub{+near}} Some{G.Flips{+e0, +n0, +w0, +s0}}:
      {==}
    case 1n++m Some{G.Hub{+near}} Some{G.Lift{+timer0, +last0, +ps0}}:
      {==}
    case 1n++m Some{G.Hub{+near}} Some{G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}}:
      {==}
    case 1n++m Some{G.Hub{+near}} Some{G.Still{}}:
      {==}
    case 1n++m Some{G.Cross{+near}} None{}:
      {==}
    case 1n++m Some{G.Cross{+near}} Some{G.Lanes{+seen, +e, +n2, +w, +s2}}:
      Empty.absurd(No(G.accepts(1n+m, parts, cells, me, Some{G.Cross{near}}, Some{G.Lanes{seen, e, n2, w, s2}}, dir, f, item)), M.clash(h))
    case 1n++m Some{G.Cross{+near}} Some{G.Belt{+load, +low, +nap}}:
      {==}
    case 1n++m Some{G.Cross{+near}} Some{G.Craft{+k0, +held0, +progress0, +turn0}}:
      {==}
    case 1n++m Some{G.Cross{+near}} Some{G.Held{+held0, +from0, +gate0, +age0, +turns0}}:
      {==}
    case 1n++m Some{G.Cross{+near}} Some{G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}}:
      {==}
    case 1n++m Some{G.Cross{+near}} Some{G.Flips{+e0, +n0, +w0, +s0}}:
      {==}
    case 1n++m Some{G.Cross{+near}} Some{G.Lift{+timer0, +last0, +ps0}}:
      {==}
    case 1n++m Some{G.Cross{+near}} Some{G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}}:
      {==}
    case 1n++m Some{G.Cross{+near}} Some{G.Still{}}:
      {==}
    case 1n++m Some{G.Span{+phase, +powered, +to, +open, +near}} None{}:
      {==}
    case 1n++m Some{G.Span{+phase, +powered, +to, +open, +near}} Some{G.Stock{+held, +tk, +turn, +buffer, +count, +had}}:
      Empty.absurd(No(G.accepts(1n+m, parts, cells, me, Some{G.Span{phase, powered, to, open, near}}, Some{G.Stock{held, tk, turn, buffer, count, had}}, dir, f, item)), M.clash(h))
    case 1n++m Some{G.Span{+phase, +powered, +to, +open, +near}} Some{G.Belt{+load, +low, +nap}}:
      {==}
    case 1n++m Some{G.Span{+phase, +powered, +to, +open, +near}} Some{G.Craft{+k0, +held0, +progress0, +turn0}}:
      {==}
    case 1n++m Some{G.Span{+phase, +powered, +to, +open, +near}} Some{G.Held{+held0, +from0, +gate0, +age0, +turns0}}:
      {==}
    case 1n++m Some{G.Span{+phase, +powered, +to, +open, +near}} Some{G.Lanes{+seen0, +e0, +n0, +w0, +s0}}:
      {==}
    case 1n++m Some{G.Span{+phase, +powered, +to, +open, +near}} Some{G.Flips{+e0, +n0, +w0, +s0}}:
      {==}
    case 1n++m Some{G.Span{+phase, +powered, +to, +open, +near}} Some{G.Lift{+timer0, +last0, +ps0}}:
      {==}
    case 1n++m Some{G.Span{+phase, +powered, +to, +open, +near}} Some{G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}}:
      {==}
    case 1n++m Some{G.Span{+phase, +powered, +to, +open, +near}} Some{G.Still{}}:
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} None{}:
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Flips{+e, +n2, +w, +s2}}:
      Empty.absurd(No(G.accepts(1n+m, parts, cells, me, Some{G.Gate{kind, set, near}}, Some{G.Flips{e, n2, w, s2}}, dir, f, item)), M.clash(h))
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Belt{+load, +low, +nap}}:
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Craft{+k0, +held0, +progress0, +turn0}}:
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Held{+held0, +from0, +gate0, +age0, +turns0}}:
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Lanes{+seen0, +e0, +n0, +w0, +s0}}:
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}}:
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Lift{+timer0, +last0, +ps0}}:
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Tray{+last0, +count0, +full0, +cool0, +warm0, +turn0}}:
      {==}
    case 1n++m Some{G.Gate{+kind, +set, +near}} Some{G.Still{}}:
      {==}
    case 1n++m Some{G.Stack{+dock, +front, +near}} None{}:
      {==}
    case 1n++m Some{G.Stack{+dock, +front, +near}} Some{G.Tray{+last, +count, +full, +cool, +warm, +turn}}:
      Empty.absurd(No(G.accepts(1n+m, parts, cells, me, Some{G.Stack{dock, front, near}}, Some{G.Tray{last, count, full, cool, warm, turn}}, dir, f, item)), M.clash(h))
    case 1n++m Some{G.Stack{+dock, +front, +near}} Some{G.Belt{+load, +low, +nap}}:
      {==}
    case 1n++m Some{G.Stack{+dock, +front, +near}} Some{G.Craft{+k0, +held0, +progress0, +turn0}}:
      {==}
    case 1n++m Some{G.Stack{+dock, +front, +near}} Some{G.Held{+held0, +from0, +gate0, +age0, +turns0}}:
      {==}
    case 1n++m Some{G.Stack{+dock, +front, +near}} Some{G.Lanes{+seen0, +e0, +n0, +w0, +s0}}:
      {==}
    case 1n++m Some{G.Stack{+dock, +front, +near}} Some{G.Stock{+held0, +take0, +turn0, +buffer0, +count0, +had0}}:
      {==}
    case 1n++m Some{G.Stack{+dock, +front, +near}} Some{G.Flips{+e0, +n0, +w0, +s0}}:
      {==}
    case 1n++m Some{G.Stack{+dock, +front, +near}} Some{G.Lift{+timer0, +last0, +ps0}}:
      {==}
    case 1n++m Some{G.Stack{+dock, +front, +near}} Some{G.Still{}}:
      {==}
