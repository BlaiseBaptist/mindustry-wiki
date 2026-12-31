p='AutoDress.bend'; s=open(p).read()
import re
s=re.sub(r"(    case B\.Phase\{\}:\n)      Empty\.absurd\(\{B\.part_of\(B\.Phase.*\n",r"\1      {==}\n",s)
s=s.replace("    case B.Void{}:\n      True{}\n    case o:\n      Lu.spread(ws)","    case B.Void{}:\n      True{}\n    case B.Phase{}:\n      True{}\n    case o:\n      Lu.spread(ws)",1)
s=s.rstrip()+'''

# Every smelter is reached beyond the neighbours, in any order.
def by_step(b: Bool, +x: Bool, +y: Bool, h: M.Yes(b || x), k: M.Yes(x) -> M.Yes(y)) -> M.Yes(b || y):
  match b:
    case True{}:
      {==}
    case False{}:
      k(h)

def by_perm(xs: +List<Sp.Spot>, +k: Nat, +cs: +List<Nat>, +ws: +List<B.Way>, +ps: +List<B.Part>, +i: Nat, +item: M.Item, +h: M.Yes(Pl.reaches_by(xs, k, ws, ps, i, item))) -> M.Yes(Pl.reaches_by(xs, k, B.permute(cs, ws), ps, i, item)):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      M.joined(Bool.not(Pl.is_melt(Some{x})) || Pl.some_way(B.permute(cs, ws), Pl.Into{k, item}, ps, i), Pl.reaches_by(r, 1n+k, B.permute(cs, ws), ps, i, item),
        by_step(Bool.not(Pl.is_melt(Some{x})), Pl.some_way(ws, Pl.Into{k, item}, ps, i), Pl.some_way(B.permute(cs, ws), Pl.Into{k, item}, ps, i), M.left(Bool.not(Pl.is_melt(Some{x})) || Pl.some_way(ws, Pl.Into{k, item}, ps, i), Pl.reaches_by(r, 1n+k, ws, ps, i, item), h), z => some_perm(cs, ws, Pl.Into{k, item}, ps, i, z)),
        by_perm(r, 1n+k, cs, ws, ps, i, item, M.right(Bool.not(Pl.is_melt(Some{x})) || Pl.some_way(ws, Pl.Into{k, item}, ps, i), Pl.reaches_by(r, 1n+k, ws, ps, i, item), h)))

def by_to(xs: +List<Sp.Spot>, +k: Nat, +ws: +List<B.Way>, +ps: +List<B.Part>, +bs: +List<B.Part>, +eb: {D.bare_all(ps) == bs : +List<B.Part>}, +i: Nat, +item: M.Item, +h: M.Yes(Pl.reaches_by(xs, k, ws, bs, i, item))) -> M.Yes(Pl.reaches_by(xs, k, ws, ps, i, item)):
  match xs:
    case Nil{}:
      {==}
    case Con{+x, +r}:
      M.joined(Bool.not(Pl.is_melt(Some{x})) || Pl.some_way(ws, Pl.Into{k, item}, ps, i), Pl.reaches_by(r, 1n+k, ws, ps, i, item),
        (%some_way_bare(ws, Pl.Into{k, item}, ps, bs, eb, i) : M.Yes(Bool.not(Pl.is_melt(Some{x})) || _)
          M.left(Bool.not(Pl.is_melt(Some{x})) || Pl.some_way(ws, Pl.Into{k, item}, bs, i), Pl.reaches_by(r, 1n+k, ws, bs, i, item), h)),
        by_to(r, 1n+k, ws, ps, bs, eb, i, item, M.right(Bool.not(Pl.is_melt(Some{x})) || Pl.some_way(ws, Pl.Into{k, item}, bs, i), Pl.reaches_by(r, 1n+k, ws, bs, i, item), h)))
'''
open(p,'w').write(s)
