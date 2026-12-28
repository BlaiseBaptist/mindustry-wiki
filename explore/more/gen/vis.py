import sys,re; sys.path.insert(0,'explore/more/gen')
from lib import *
ZF=["a","d","c","e","f4","f5","coal","west","east","ends","n12","n13","fw","fe","done","sold"]
PF=["coal","sand","made","prog","turn","left","todo","did"]
SF=["load","low","nap","due","todo"]
NF=["two","take2","turn2","todo2","out","take11","turn11","count","had","todo11"]
FF=["a","d","c","e","stall","heat","lane","coal","sand","west","east","kept","ord"]
def Zc(z="z",**r): return "S.Z{"+", ".join(r.get(f,f"S.z_{f}({z})") for f in ZF)+"}"
def Pc(p,**r): return "S.Pot{"+", ".join(r.get(f,f"S.p_{f}({p})") for f in PF)+"}"
def Sc(p,**r): return "S.Strip{"+", ".join(r.get(f,f"S.s_{f}({p})") for f in SF)+"}"
def Nc(p,**r): return "S.Ends{"+", ".join(r.get(f,f"S.n_{f}({p})") for f in NF)+"}"
def fact(f,n,z,todo,h): return f"S.facts_{f}(e, {n}, {z}, {todo}, {h})"
def F(n="1n+n",z="z",todo="T",h="h",**r): return tup([r.get(f) or fact(f,n,z,todo,h) for f in FF])
ORDARGS="S.p_todo(S.z_a(z)), S.p_todo(S.z_d(z)), S.p_todo(S.z_c(z)), S.p_todo(S.z_e(z)), S.n_todo2(S.z_ends(z)), S.n_todo11(S.z_ends(z)), S.s_todo(S.z_coal(z)), S.s_todo(S.z_west(z)), S.s_todo(S.z_east(z)), S.s_nap(S.z_coal(z)), S.s_nap(S.z_west(z)), S.s_nap(S.z_east(z)), S.z_n12(z), S.z_n13(z)"
IMP='''import Base
import ./Arith.bend as A
import ./Arrive.bend as Ar
import ./Blocks.bend as B
import ./Craft.bend as Cr
import ./Drift.bend as Dr
import ./Enter.bend as En
import ./Game.bend as Game
import ./Luck.bend as Lu
import ./Machine.bend as M
import ./Moves.bend as Mo
import ./Order.bend as Or
import ./Oven.bend as Ov
import ./SixByFourCoal.bend as Co
import ./SixByFourHalf.bend as Ha
import ./SixByFourOrder.bend as O
import ./SixByFourPlant.bend as Pl
import ./SixByFourSand.bend as Sa
import ./SixByFourState.bend as S
import ./Timing.bend as T

'''
CELLS=["S.smelt(S.z_a({z}))","S.belt(S.z_coal({z}))","S.two(S.z_ends({z}))","S.smelt(S.z_d({z}))","S.z_f4({z})","S.z_f5({z})","S.belt(S.z_west({z}))","S.smelt(S.z_c({z}))","S.smelt(S.z_e({z}))","S.belt(S.z_east({z}))","S.far(S.z_ends({z}))","S.bare(S.z_n12({z}))","S.bare(S.z_n13({z}))"]
CI={0:0,1:1,2:2,3:3,4:4,5:5,6:6,7:7,8:8,9:9,11:10,12:11,13:12}
def B_(z,**r):
    xs=[c.format(z=z) for c in CELLS]
    for k,v in r.items(): xs[CI[int(k[1:])]]=v
    return "S.board("+", ".join(xs)+")"
def cellargs(z,skip=(4,5),**r):
    xs=[c.format(z=z) for c in CELLS]
    for k,v in r.items(): xs[CI[int(k[1:])]]=v
    return ", ".join(x for i,x in enumerate(xs) if i not in(4,5))
HERE=rec("Here","Here","h",[("e","S.Env"),("z","S.Z"),("rest","+List<Nat>")],"# A visit: the print before it, and what is left to visit then.\n")
VALVES='''def valves(+t: M.Timing, +l: B.Luck, +x0: B.Cell, +x1: B.Cell, +x2: B.Cell, +x3: B.Cell, f4: B.Sides, f5: B.Sides, +x6: B.Cell, +x7: B.Cell, +x8: B.Cell, +x9: B.Cell, +x11: B.Cell, +x12: B.Cell, +x13: B.Cell) ->
    Mo.Valves(Pl.of_luck(t, l), S.board(x0, x1, x2, x3, f4, f5, x6, x7, x8, x9, x11, x12, x13)):
  match f4 f5:
    case B.Sides{e, n, w, s} B.Sides{e2, n2, w2, s2}:
      '''+tup(["Unit{}"]*17)+'\n\n'
