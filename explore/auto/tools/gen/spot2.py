import sys; sys.path.insert(0,'/tmp/gen')
from mm import mism
p='model/AutoSpot.bend'
s=open(p).read()
i=s.index("    case +ps +xs +cs +os +n:\n      ?left")
s=s[:i]+mism("abcd",lambda a,b,c,d:f"Found(e, todo, done, i, n, x, {a}, {c}, {d})"," +n")
s+='''
# ---- Gates may turn ----

def plain_oven(+p: B.Part, +q: B.Part, +e: {p == q : B.Part}, +h: M.Yes(Mo.plain(Some{q}))) -> M.Yes(Mo.plain(Some{p})):
  %Equal.sym(B.Part, p, q, e) : M.Yes(Mo.plain(Some{_}))
  h

def track_plain(p: B.Part, h: M.Yes(is_track(p))) -> M.Yes(Mo.plain(Some{p})):
  match p:
    case B.Gate{kind, set, near}:
      Empty.absurd(M.Yes(Mo.plain(Some{B.Gate{kind, set, near}})), M.clash(h))
    case B.Track{y0, y1, y2, y3, y4}:
      {==}
    case B.Sink{}:
      {==}
    case B.Oven{y0, y1, y2, y3}:
      {==}
    case B.Hub{y0}:
      {==}
    case B.Cross{y0}:
      {==}
    case B.Span{y0, y1, y2, y3, y4}:
      {==}
    case B.Lifter{y0, y1, y2}:
      {==}
    case B.Stack{y0, y1, y2}:
      {==}
    case B.Fixed{}:
      {==}

# A spot that isn't Rest is no gate.
def fit_plain(x: Spot, +e: Rule, +p: B.Part, +c: B.Cell, +c0: B.Cell, +l: M.Yes(live(x)), +h: Fit(e, p, x, c, c0)) -> M.Yes(Mo.plain(Some{p})):
  match x:
    case Melt{+fresh, +did, out, g, +coal, +sand, +made, +steps, +rest}:
      (a, r) = h
      plain_oven(p, oven_part(r_t(e), p), a, {==})
    case Head{fresh, +item, +quick, +due, k}:
      (n, r) = h
      (q, z) = r
      (a, y) = q
      plain_oven(p, belt_part(quick, p), a, {==})
    case Drain{fresh, +quick, side, +due, s}:
      (n, r) = h
      (q, z) = r
      (a, y) = q
      plain_oven(p, belt_part(quick, p), a, {==})
    case Idle{fresh}:
      (n, r) = h
      (a, y) = r
      track_plain(p, a)
    case Rest{}:
      Empty.absurd(M.Yes(Mo.plain(Some{p})), M.clash(l))

# Two cells with the same place in every count.
def Twin(+c: B.Cell, +d: B.Cell) -> Data:
  M.Both({is_melt(c) == is_melt(d) : Bool}, {B.cell_asleep(c) == B.cell_asleep(d) : Bool})

def flips_twin(+kind: B.Valve, +set: Maybe<&2, M.Item>, +near: B.Four, c: B.Cell, h: Mo.Sound(Some{B.Gate{kind, set, near}}, Some{c})) -> M.Both({is_melt(c) == False{} : Bool}, {B.cell_asleep(c) == False{} : Bool}):
  match c:
    case B.Flips{e, n, w, s}:
      ({==}, {==})
'''
C=dict(Belt=3,Smelt=5,Held=7,Lanes=5,Stock=8,Lift=3,Tray=6,Still=0)
for c,n in C.items():
    a=", ".join("u%d"%i for i in range(n)); 
    b=", ".join("+u%d"%i for i in range(n))
    s+=f"    case B.{c}{{{b}}}:\n      Empty.absurd(M.Both({{is_melt(B.{c}{{{a}}}) == False{{}} : Bool}}, {{B.cell_asleep(B.{c}{{{a}}}) == False{{}} : Bool}}), h)\n"
s+='''
def twin_of(p: B.Part, +c: B.Cell, +d: B.Cell, +h: Mo.Alike(p, c, d)) -> Twin(c, d):
  match p:
    case B.Gate{+kind, +set, +near}:
      (a, b) = h
      +u = {flips_twin(kind, set, near, c, a) : M.Both({is_melt(c) == False{} : Bool}, {B.cell_asleep(c) == False{} : Bool})}
      +v = {flips_twin(kind, set, near, d, b) : M.Both({is_melt(d) == False{} : Bool}, {B.cell_asleep(d) == False{} : Bool})}
      (Equal.trans(Bool, is_melt(c), False{}, is_melt(d), M.fst({is_melt(c) == False{} : Bool}, {B.cell_asleep(c) == False{} : Bool}, u), Equal.sym(Bool, is_melt(d), False{}, M.fst({is_melt(d) == False{} : Bool}, {B.cell_asleep(d) == False{} : Bool}, v))),
        Equal.trans(Bool, B.cell_asleep(c), False{}, B.cell_asleep(d), M.snd({is_melt(c) == False{} : Bool}, {B.cell_asleep(c) == False{} : Bool}, u), Equal.sym(Bool, B.cell_asleep(d), False{}, M.snd({is_melt(d) == False{} : Bool}, {B.cell_asleep(d) == False{} : Bool}, v))))
'''
for c in ["Sink{}","Track{y0, y1, y2, y3, y4}","Oven{y0, y1, y2, y3}","Hub{y0}","Cross{y0}","Span{y0, y1, y2, y3, y4}","Lifter{y0, y1, y2}","Stack{y0, y1, y2}","Fixed{}"]:
    s+=f'''    case B.{c}:
      %h : Twin(c, _)
      ({{==}}, {{==}})
'''
s+='''
def queue_twin(+k: Nat, +x: Spot, +c: B.Cell, +d: B.Cell, +todo: +List<Nat>, +done: +List<Nat>, +w: Twin(c, d), +h: Queue(k, x, c, todo, done)) -> Queue(k, x, d, todo, done):
  (a, b) = h
  (u, v) = b
  +z = {M.snd({is_melt(c) == is_melt(d) : Bool}, {B.cell_asleep(c) == B.cell_asleep(d) : Bool}, w) : {B.cell_asleep(c) == B.cell_asleep(d) : Bool}}
  (a, ((%z : {L.count(done, k) == M.ones(live(x) && (Bool.not(fresh_of(x)) && Bool.not(_))) : Nat}
      u), (%z : M.No(fresh_of(x) && _)
      v)))

def rest_twin(+e: Rule, +p: B.Part, +c: B.Cell, +d: B.Cell, +c0: B.Cell, +w: Twin(c, d), +h: Fit(e, p, Rest{}, c, c0)) -> Fit(e, p, Rest{}, d, c0):
  (y, z) = w
  (a, b) = h
  (u, v) = b
  (a, ((%y : M.No(_)
      u), (%z : M.No(_)
      v)))

def fit_same(+e: Rule, +p: B.Part, +x: Spot, +c: B.Cell, +d: B.Cell, +c0: B.Cell, +l: M.Yes(live(x)), +a: Mo.Alike(p, c, d), +h: Fit(e, p, x, c, c0)) -> Fit(e, p, x, d, c0):
  %Su.some_is(~B.Cell, c, d, Mo.alike_same(p, c, d, a, fit_plain(x, e, p, c, c0, l, h))) : Fit(e, p, x, _, c0)
  h

def fit_flip(x: Spot, +e: Rule, +p: B.Part, +c: B.Cell, +d: B.Cell, +c0: B.Cell, +a: Mo.Alike(p, c, d), +h: Fit(e, p, x, c, c0)) -> Fit(e, p, x, d, c0):
  match x:
    case Melt{+fresh, +did, +out, +g, +coal, +sand, +made, +steps, +rest}:
      fit_same(e, p, Melt{fresh, did, out, g, coal, sand, made, steps, rest}, c, d, c0, {==}, a, h)
    case Head{+fresh, +item, +quick, +due, +k}:
      fit_same(e, p, Head{fresh, item, quick, due, k}, c, d, c0, {==}, a, h)
    case Drain{+fresh, +quick, +side, +due, +s}:
      fit_same(e, p, Drain{fresh, quick, side, due, s}, c, d, c0, {==}, a, h)
    case Idle{+fresh}:
      fit_same(e, p, Idle{fresh}, c, d, c0, {==}, a, h)
    case Rest{}:
      rest_twin(e, p, c, d, c0, twin_of(p, c, d, a), h)

law good_flip:
  for parts: +List<B.Part>
  for spots: +List<Spot>
  for cells: +List<B.Cell>
  for olds: +List<B.Cell>
  for news: +List<B.Cell>
  for +e: Rule
  for +todo: +List<Nat>
  for +done: +List<Nat>
  for +k: Nat
  for +good: Good(parts, spots, cells, olds, e, todo, done, k)
  for +fl: Mo.Flipped(parts, cells, news)
  Good(parts, spots, news, olds, e, todo, done, k)

def good_flip(parts, spots, cells, olds, news, e, todo, done, k, good, fl):
  match parts spots cells olds news:
    case Nil{} Nil{} Nil{} Nil{} Nil{}:
      Unit{}
    case Nil{} Nil{} Nil{} Nil{} Con{+d, +ds}:
      Empty.absurd(Good(Nil{}, Nil{}, d <> ds, Nil{}, e, todo, done, k), A.false_true(Equal.cong(+List<B.Cell>, Bool, z => List.is_empty(&2, B.Cell, z), d <> ds, Nil{}, Equal.sym(+List<B.Cell>, Nil{}, d <> ds, fl))))
    case Con{+p, +ps} Con{+x, +xs} Con{+c, +cs} Con{+c0, +os} Nil{}:
      Empty.absurd(Good(p <> ps, x <> xs, Nil{}, c0 <> os, e, todo, done, k), fl)
    case Con{+p, +ps} Con{+x, +xs} Con{+c, +cs} Con{+c0, +os} Con{+d, +ds}:
      (h, r) = good
      (f, q) = h
      (+a, more) = fl
      ((fit_flip(x, e, p, c, d, c0, a, f), queue_twin(k, x, c, d, todo, done, twin_of(p, c, d, a), q)), good_flip(ps, xs, cs, os, ds, e, todo, done, 1n+k, r, more))
'''
s+=mism("abcd",lambda a,b,c,d:f"Good({a}, {b}, n, {d}, e, todo, done, k)"," +n")
open(p,'w').write(s)
