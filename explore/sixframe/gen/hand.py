s=open("model/PhaseEnd.bend").read()
i=s.index("# ---- The offer is that of a block"); body=s[i:]
# drop defs that stay in PhaseEnd
import re
def cut(name):
    global body
    m=re.search(r"(?ms)^def "+name+r"\(.*?(?=^def |^# ----|^law |\Z)",body); body=body[:m.start()]+body[m.end():]
for n in["found_same","sub_one","out_some","out_none","out"]: cut(n)
# Handed, out_is are generic in open: keep in PhaseEnd
cut("Handed"); cut("out_is")
body=re.sub(r"(?m)^# It keeps what it has.*\n# lands beyond a neighbour\.\n","",body)
H="+h: M.Yes(Bool.not(Lu.has_dir(ways, Game.South{})))"
body=body.replace(H,"+h: M.Yes(clear(open, ways))").replace("for +h: M.Yes(Bool.not(Lu.has_dir(near, Game.South{})))","for +h: M.Yes(clear(open, near))")
body=body.replace("+h: M.Yes(Bool.not(P.same_rot(dir, Game.South{})))","+h: M.Yes(B.bit(open, dir))")
body=body.replace("Lu.not_or_l(P.same_rot(dir, Game.South{}), Lu.has_dir(r, Game.South{}), h)","L.and_l(B.bit(open, dir), clear(open, r), h)").replace("Lu.not_or_r(P.same_rot(dir, Game.South{}), Lu.has_dir(r, Game.South{}), h)","L.and_r(B.bit(open, dir), clear(open, r), h)")
body=body.replace("offer(o)","offer(open, o)").replace("offer(Coal{})","offer(open, En.Coal{})").replace("offer(Sand{})","offer(open, En.Sand{})").replace("nothing()","nothing(open)").replace("open3()","open")
body=re.sub(r"\bitem\(","En.item(",body); body=re.sub(r"\bstock\(","En.stock(",body); body=re.sub(r"\bOre\b","En.Ore",body)
body=re.sub(r"(?<![.\w])(Coal|Sand)\{\}(?=[ :,)])",r"En.\1{}",body)
body=re.sub(r"\b(Handed|out_is|out_none|found_same)\(",r"En.\1(",body); body=re.sub(r"(?<![.\w])out\(","En.out(",body)
for f in["wants_same","due_same","seek_same","early_same","scan_same","wants_none","due_none","seek_none","scan_none","hands_some","hands_zero","hands"]:
    body=re.sub(r"def "+f+r"\(","def "+f+"(@@",body); body=re.sub(r"(?<![.\w])(?<!def )"+f+r"\(",f+"(open, ",body); body=body.replace("def "+f+"(@@","def "+f+"(+open: B.Sides, ")
body=body.replace("law hands_is:\n","law hands_is:\n  for +open: B.Sides\n").replace("def hands_is(o,","def hands_is(open, o,")
# wants_same
a=body.index("  match o dir:\n    case En.Coal{} Game.East{}"); b=body.index("def due_same")
w="  match o dir:\n"
for o in("Coal","Sand"):
    for d in("East","North","West","South"):
        oks={"Coal":("False{}","True{}"),"Sand":("True{}","False{}")}[o]
        w+=f"    case En.{o}{{}} Game.{d}{{}}:\n      %Equal.sym(Bool, B.bit(open, Game.{d}{{}}), True{{}}, h) : {{first(_, parts, cells, f, to, Game.{d}{{}}, {oks[0]}, {oks[1]}) == B.wants(parts, cells, f, B.only(En.item(En.{o}{{}}), None{{}}), B.Way{{to, Game.{d}{{}}}}) : Maybe<&2, M.Item>}}\n      {{==}}\n"
body=body[:a]+w+"\n"+body[b:]
wn=body.index("  match dir:\n    case Game.East{}:\n      {==}",body.index("def wants_none")); we=body.index("def due_none")
body=body[:wn]+"  none_first(B.bit(open, dir))\n\n"+body[we:]
head='''import Base
import ./Arith.bend as A
import ./Blocks.bend as B
import ./Game.bend as Game
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./NetLand.bend as L
import ./NetShut.bend as Sh
import ./PhaseEnd.bend as En
import ./Timing.bend as T

# PhaseEnd.hands_is for an end whose link comes in from any side: what the end
# of a phase conveyor does in an update, if no neighbour is on a closed side.

def offer(+open: B.Sides, o: En.Ore) -> B.Offer:
  match o:
    case En.Coal{}:
      B.Offer{False{}, True{}, False{}, open, None{}}
    case En.Sand{}:
      B.Offer{True{}, False{}, False{}, open, None{}}

def nothing(+open: B.Sides) -> B.Offer:
  B.Offer{False{}, False{}, False{}, open, None{}}

# ---- Every neighbour is on an open side, in any order ----

def clear(+open: B.Sides, ws: +List<B.Way>) -> Bool:
  match ws:
    case Nil{}:
      True{}
    case Con{B.Way{to, dir}, r}:
      B.bit(open, dir) && clear(open, r)

def clear1(+open: B.Sides, w: Maybe<&2, B.Way>) -> Bool:
  match w:
    case None{}:
      True{}
    case Some{B.Way{to, dir}}:
      B.bit(open, dir)

def both(a: Bool, b: Bool, x: M.Yes(a), y: M.Yes(b)) -> M.Yes(a && b):
  match a:
    case True{}:
      y
    case False{}:
      Empty.absurd(M.Yes(False{}), A.false_true(x))

def clear_nth(+open: B.Sides, ws: +List<B.Way>, n: Nat, +h: M.Yes(clear(open, ws))) -> M.Yes(clear1(open, B.nth(ws, n))):
  match ws n:
    case Nil{} n:
      {==}
    case Con{B.Way{to, +dir}, Nil{}} n:
      L.and_l(B.bit(open, dir), True{}, h)
    case Con{B.Way{to, +dir}, Con{+x, +r}} 0n:
      L.and_l(B.bit(open, dir), clear(open, Con{x, r}), h)
    case Con{B.Way{to, +dir}, Con{+x, +r}} 1n+m:
      clear_nth(open, Con{x, r}, m, L.and_r(B.bit(open, dir), clear(open, Con{x, r}), h))

def clear_drop(+open: B.Sides, ws: +List<B.Way>, n: Nat, +h: M.Yes(clear(open, ws))) -> M.Yes(clear(open, B.drop(ws, n))):
  match ws n:
    case Nil{} n:
      {==}
    case Con{B.Way{to, dir}, Nil{}} n:
      {==}
    case Con{B.Way{to, +dir}, Con{+x, +r}} 0n:
      L.and_r(B.bit(open, dir), clear(open, Con{x, r}), h)
    case Con{B.Way{+to, +dir}, Con{+x, +r}} 1n++m:
      both(B.bit(open, dir), clear(open, B.drop(Con{x, r}, m)), L.and_l(B.bit(open, dir), clear(open, Con{x, r}), h), clear_drop(open, Con{x, r}, m, L.and_r(B.bit(open, dir), clear(open, Con{x, r}), h)))

def clear_cons(+open: B.Sides, w: Maybe<&2, B.Way>, +ws: +List<B.Way>, +a: M.Yes(clear1(open, w)), +b: M.Yes(clear(open, ws))) -> M.Yes(clear(open, B.cons_way(w, ws))):
  match w:
    case None{}:
      b
    case Some{B.Way{to, +dir}}:
      both(B.bit(open, dir), clear(open, ws), a, b)

def clear_perm(+open: B.Sides, cs: +List<Nat>, +ws: +List<B.Way>, +h: M.Yes(clear(open, ws))) -> M.Yes(clear(open, B.permute(cs, ws))):
  match cs:
    case Nil{}:
      h
    case Con{+c, +r}:
      clear_cons(open, B.nth(ws, c), B.permute(r, B.drop(ws, c)), clear_nth(open, ws, c, h), clear_perm(open, r, B.drop(ws, c), clear_drop(open, ws, c, h)))

def clear_mixed(+open: B.Sides, +near: +List<B.Way>, +ws: +List<B.Way>, m: Sh.Mixed(near, ws), +h: M.Yes(clear(open, ws))) -> M.Yes(clear(open, near)):
  (+cs, +e) = m
  %Equal.sym(+List<B.Way>, near, B.permute(cs, ws), e) : M.Yes(clear(open, _))
  clear_perm(open, cs, ws, h)

# B.wants, once it is known whether the side is open.
def first(ok: Bool, +parts: +List<B.Part>, +cells: +List<B.Cell>, +f: B.From, +to: Nat, +dir: Game.Rot, sand: Bool, coal: Bool) -> Maybe<&2, M.Item>:
  +k = {ok && True{} : Bool}
  B.first3(k && (sand && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Sand{})),
    k && (coal && B.accepts(3n, parts, cells, Some{to}, List.get(&2, B.Part, parts, to), List.get(&2, B.Cell, cells, to), dir, f, M.Coal{})),
    k && False{})

def none_first(ok: Bool) -> {B.first3((ok && True{}) && False{}, (ok && True{}) && False{}, (ok && True{}) && False{}) == None{} : Maybe<&2, M.Item>}:
  match ok:
    case True{}:
      {==}
    case False{}:
      {==}

'''
open("model/NetHand.bend","w").write(head+body)
