from lib import *
from board import BP,BA,CELL as cell,PART as part
def suf(l,k): return '['+', '.join(l[k:])+']'
out='''
# ---- Flip bits ----

def Peeled(+p: B.Part, +ps: +List<B.Part>, +c: B.Cell, +cs: +List<B.Cell>, +ds: +List<B.Cell>) -> Type:
  &d:B.Cell -> &es:+List<B.Cell> -> ({ds == Con{d, es} : +List<B.Cell>} & M.Both(Mo.Alike(p, c, d), Mo.Flipped(ps, cs, es)))

def peel(+p: B.Part, +ps: +List<B.Part>, +c: B.Cell, +cs: +List<B.Cell>, ds: +List<B.Cell>, +a: Mo.Flipped(Con{p, ps}, Con{c, cs}, ds)) -> Peeled(p, ps, c, cs, ds):
  match ds:
    case Nil{}:
      Empty.absurd(Peeled(p, ps, c, cs, Nil{}), a)
    case Con{+d, +es}:
      (d, (es, ({==}, (M.fst(Mo.Alike(p, c, d), Mo.Flipped(ps, cs, es), a), M.snd(Mo.Alike(p, c, d), Mo.Flipped(ps, cs, es), a)))))

def cons_is(+ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +c: B.Cell, +cs: +List<B.Cell>, +h: {ds == Con{d, es} : +List<B.Cell>}, +i: {c == d : B.Cell}, +j: {es == cs : +List<B.Cell>}) ->
    {ds == Con{c, cs} : +List<B.Cell>}:
  %j : {ds == Con{c, _} : +List<B.Cell>}
  %Equal.sym(B.Cell, c, d, i) : {ds == Con{_, es} : +List<B.Cell>}
  h

def GateBits(+d: B.Cell) -> Data:
  Sigma<&2, &2, B.Sides, +f => {flips(f) == d : B.Cell}>

def gate_bits(+k: B.Valve, +n: B.Four, d: B.Cell, +s: Mo.Sound(Some{gate(k, n)}, Some{d})) -> GateBits(d):
  match d:
    case B.Flips{+e, +n1, +w, +s1}:
      (B.Sides{e, n1, w, s1}, {==})
    case B.Belt{+y0, +y1, +y2}:
      Empty.absurd(GateBits(B.Belt{y0, y1, y2}), s)
    case B.Smelt{+y0, +y1, +y2, +y3, +y4}:
      Empty.absurd(GateBits(B.Smelt{y0, y1, y2, y3, y4}), s)
    case B.Held{+y0, +y1, +y2, +y3, +y4, +y5, +y6}:
      Empty.absurd(GateBits(B.Held{y0, y1, y2, y3, y4, y5, y6}), s)
    case B.Lanes{+y0, +y1, +y2, +y3, +y4}:
      Empty.absurd(GateBits(B.Lanes{y0, y1, y2, y3, y4}), s)
    case B.Stock{+y0, +y1, +y2, +y3, +y4, +y5, +y6, +y7}:
      Empty.absurd(GateBits(B.Stock{y0, y1, y2, y3, y4, y5, y6, y7}), s)
    case B.Lift{+y0, +y1, +y2}:
      Empty.absurd(GateBits(B.Lift{y0, y1, y2}), s)
    case B.Tray{+y0, +y1, +y2, +y3, +y4, +y5}:
      Empty.absurd(GateBits(B.Tray{y0, y1, y2, y3, y4, y5}), s)
    case B.Still{}:
      Empty.absurd(GateBits(B.Still{}), s)

def Turned('''+BP+''', +ds: +List<B.Cell>) -> Data:
  '''+sigma([('g','B.Sides')],'{ds == board('+BA.replace('f,','g,')+') : +List<B.Cell>}')+'''
'''
def gs(k): return [g for g,at in (('g',3),) if at>=k]
def concl(k): return sigma([(g,'B.Sides') for g in gs(k)], f"{{ds == {suf([x.replace('flips(f)','flips(g)') for x in cell],k)} : +List<B.Cell>}}")
def pack(l,x):
    for g in reversed(l): x=f"({g}, {x})"
    return x
for k in range(9,-1,-1):
    A='t, l, '+BA
    call=f"turned_{k+1}({A}, es, rest)" if k<9 else "Equal.sym(+List<B.Cell>, Nil{}, es, rest)"
    isg=cell[k].startswith('flips')
    tail=suf([x.replace('flips(f)','flips(g)') for x in cell],k+1)
    g='g' if isg else ''
    c2='flips(q)' if isg else cell[k]
    Q='+q: B.Sides, ' if isg else ''
    inner=gs(k+1)
    des=''; cur='x'
    for n,y in enumerate(inner):
        nx='j' if n==len(inner)-1 else f'x{n}'
        des+=f"  (+{y}, {nx+'0' if nx=='j' else nx}) = {cur}\n"; cur=nx
        if nx=='j': des+="  +j = j0\n"
    if not inner: des="  +j = x\n"
    res=pack(['q' if y==g else y for y in gs(k)], f'cons_is(ds, d, es, {c2}, {tail}, h, i, j)')
    out+=f"""
def join_{k}(+t: M.Timing, +l: B.Luck, {BP}, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {{ds == Con{{d, es}} : +List<B.Cell>}}, {Q}+i: {{{c2} == d : B.Cell}},
  x: {concl(k+1).replace('ds ==','es ==')}) ->
    {concl(k)}:
{des}  {res}
"""
    if isg:
        kn,fo=part[k][5:-1].split('}, ',1)
        out+=f"""
def bits_{k}(+t: M.Timing, +l: B.Luck, {BP}, +ds: +List<B.Cell>, +d: B.Cell, +es: +List<B.Cell>, +h: {{ds == Con{{d, es}} : +List<B.Cell>}}, gb: GateBits(d),
  x: {concl(k+1).replace('ds ==','es ==')}) ->
    {concl(k)}:
  (+q, i0) = gb
  +i = i0
  join_{k}({A}, ds, d, es, h, q, i, x)
"""
        last=f"bits_{k}({A}, ds, d, es, h, gate_bits({kn}}}, {fo}, d, M.snd(Mo.Sound(Some{{{part[k]}}}, Some{{{cell[k]}}}), Mo.Sound(Some{{{part[k]}}}, Some{{d}}), one)), {call})"
    else: last=f"join_{k}({A}, ds, d, es, h, one, {call})"
    out+=f"""
def open_{k}(+t: M.Timing, +l: B.Luck, {BP}, +ds: +List<B.Cell>, x: Peeled({part[k]}, {suf(part,k+1)}, {cell[k]}, {suf(cell,k+1)}, ds)) ->
    {concl(k)}:
  (+d, y) = x
  (+es, z) = y
  (+h, w0) = z
  +w = w0
  +one = {{M.fst(Mo.Alike({part[k]}, {cell[k]}, d), Mo.Flipped({suf(part,k+1)}, {suf(cell,k+1)}, es), w) : Mo.Alike({part[k]}, {cell[k]}, d)}}
  +rest = {{M.snd(Mo.Alike({part[k]}, {cell[k]}, d), Mo.Flipped({suf(part,k+1)}, {suf(cell,k+1)}, es), w) : Mo.Flipped({suf(part,k+1)}, {suf(cell,k+1)}, es)}}
  {last}

def turned_{k}(+t: M.Timing, +l: B.Luck, {BP}, +ds: +List<B.Cell>, +fl: Mo.Flipped({suf(part,k)}, {suf(cell,k)}, ds)) ->
    {concl(k)}:
  open_{k}({A}, ds, peel({part[k]}, {suf(part,k+1)}, {cell[k]}, {suf(cell,k+1)}, ds, fl))
"""
out+=f'''
# Other flip bits, and the same print.
def turned(+t: M.Timing, +l: B.Luck, {BP}, +ds: +List<B.Cell>, +fl: Mo.Flipped(parts(t, l), board({BA}), ds)) -> Turned({BA}, ds):
  turned_0(t, l, {BA}, ds, fl)
'''
open('d.bend','w').write(out)
