p='/tmp/gen/turn.py'
s=open(p).read()
s=s.replace("def turn(u: Scene","""def level_pop(+e: S.Hall, +warm: Bool, v: Sc.Eve, +xs: +List<Sp.Spot>, +cells: +List<B.Cell>, +done: +List<Nat>, +todo: +List<Nat>, +more: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, h: Sc.Level(e, warm, v, xs, B.Work{{cells, done, more, sold, wrong, lost}})) -> Sc.Level(e, warm, v, xs, B.Work{{cells, done, todo, sold, wrong, lost}}):
  match v:
    case Sc.Eve{{+c, +s, +w}}:
      h

def turn(u: Scene""",1)
s=s.replace("i, fi, st, ou, le, fuel_go(","i, fi, st, ou, level_pop(e, B.warm_of(t), v, xs, cells, done, rest, i <> rest, sold, wrong, lost, le), fuel_go(")
open(p,'w').write(s)
