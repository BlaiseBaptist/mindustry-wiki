# Writes model/SizesLists.bend and the model/SizesSeen*.bend: the scans of model/SizesDraw.bend, box by box,
# each cut into pieces that the kernel gets through.
import sys,os
from lists import exact,more,scan
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'../../model/')
MOST=3600
HEAD='''import Base
import ./Arith.bend as A
import ./SharedSize.bend as S
import ./SizesDraw.bend as D
import ./SizesLists.bend as Li

# Written by explore/sizes/pieces.py. Each {==} goes through some of the ways to stand the smelters.

'''
def boxes(areas): return [(w,a//w) for a in areas for w in range(2,20) if a%w==0 and 2<=a//w<20]
def weigh(cs,k,at,acc):
    """work of the scan from place at on, with acc standing"""
    work=0
    def go(n,acc):
        nonlocal work;work+=1
        if n==len(cs):
            if len(acc)>=k: work+=40
            return
        if len(cs)-n+len(acc)<k: return
        go(n+1,acc);c=cs[n]
        if clear(c,acc): go(n+1,(c,)+acc)
    go(at,acc);return work
def clear(c,acc): return all(abs(c[0]-x[0])>=2 or abs(c[1]-x[1])>=2 for x in acc)
def box(name,w,h,k,all_,left,defs):
    test=(lambda s:exact(w,h,s)) if all_ else (lambda s:more(w,h,s,k))
    found=scan(w,h,k,test)[0]
    cs=[(i,j) for j in range(h-1,0,-1) for i in range(w-1,0,-1)]
    t=f'{w}n, {h}n, {k}n, {"True" if all_ else "False"}{{}}, {left}'
    def ddef(n,ty,by='{==}'): defs.append(f'def {n}() -> D.Yes({ty}):\n  {by}\n')
    def go(nm,path,at,acc):
        """proves D.path(path, D.Rest{0n}), with the next cell at place at. Sums and paths are written just as
        the laws put them, for the kernel must not go through a scan twice."""
        if weigh(cs,k,at,acc)<=MOST: ddef(nm,f'D.path({path}, D.Rest{{0n}}, {t})');return
        ws=[weigh(cs,k,m+1,(cs[m],)+acc) if clear(cs[m],acc) else 1 for m in range(at,len(cs))]
        i=0;pos='0n';pr=None;z=0
        while i<len(ws) and sum(ws[i:])>MOST:
            n=1;tot=ws[i]
            while i+n<len(ws) and tot+ws[i+n]<=MOST: tot+=ws[i+n];n+=1
            z+=1;pn=f'{nm}_{z}'
            if tot>MOST:
                go(f'{pn}_all',f'D.snoc({path}, {pos})',at+i+1,(cs[at+i],)+acc)
                ddef(pn,f'D.path({path}, D.Next{{{pos}, 1n}}, {t})',f'D.path_one({path}, {pos}, {t}, {pn}_all())')
            else: ddef(pn,f'D.path({path}, D.Next{{{pos}, {n}n}}, {t})')
            if pr is None:
                pr=f'{pn}()';pos=f'{n}n'
            else:
                pr=f'D.path_add({path}, {pos}, {n}n, {t}, {pr}, {pn}())';pos=f'Nat.add({pos}, {n}n)'
            i+=n
        ddef(f'{nm}_rest',f'D.path({path}, D.Rest{{{pos}}}, {t})')
        ddef(nm,f'D.path({path}, D.Rest{{0n}}, {t})',f'D.path_join({path}, {pos}, {t}, {pr}, {nm}_rest())')
    go(f'{name}_p','Nil{}',0,())
    ddef(name,f'D.box_scan({t})',f'D.path_box({t}, {name}_p())')
    return found
def cells(ks): return '['+', '.join(f'S.Cell{{{w}n, {h}n}}' for w,h in ks)+']' if ks else 'Nil{}'
def group(name,areas,k,all_,left):
    """all boxes of these areas"""
    bs=boxes(areas);defs=[];found={}
    aa='['+', '.join(f'{a}n' for a in areas)+']'
    t=f'{k}n, {"True" if all_ else "False"}{{}}, {left}'
    for w,h in bs: found[w,h]=box(f'{name}_{w}x{h}',w,h,k,all_,left,defs)
    e='{==}'
    for i in range(len(bs)-1,-1,-1):
        w,h=bs[i];e=f'D.add_box({w}n, {h}n, {cells(bs[i+1:])}, {t}, {name}_{w}x{h}(),\n    {e})'
    defs.append(f'def {name}_cover() -> D.Yes(D.covered(S.cells(19n, 19n), {aa}, {cells(bs)})):\n  {{==}}\n')
    defs.append(f'def {name}() -> D.Clean(19n, {k}n, {"True" if all_ else "False"}{{}}, {aa}, {left}):\n  D.clean_from(19n, {k}n, {"True" if all_ else "False"}{{}}, {aa}, {left}, {cells(bs)}, {name}_cover(),\n    {e})\n')
    return defs,found
def drawings(found):
    return '['+',\n    '.join('S.Drawing{['+', '.join(f'S.Cell{{{i}n, {j}n}}' for i,j in s)+']}' for b in found.values() for s in b)+']'
def write(f,parts): open(OUT+f,'w').write(HEAD+'\n'.join(parts))
E,M=True,False
a,f=group('seen_6',[27,28,29,30,31],6,E,'Nil{}');b,g=group('more_6',[27,28,29,30,31],7,M,'Nil{}')
c,l32=group('seen_6_32',[32,33],6,E,'Li.left_32()');d,g2=group('more_6_32',[32,33],7,M,'Nil{}')
assert not any(map(len,[*f.values(),*g.values(),*g2.values()]))
write('SizesSeen6.bend',a+b+c+d)
a,l34=group('seen_6_34',[34],6,E,'Li.left_34()');b,m34=group('more_6_34',[34],7,M,'Li.more_34()')
write('SizesSeen6b.bend',a+b)
a,f=group('seen_7',[31,32,33,34,35],7,E,'Nil{}');b,g=group('more_7',[31,32,33,34,35],8,M,'Nil{}')
write('SizesSeen7.bend',a+b)
a,l36=group('seen_7_36',[36],7,E,'Li.left_36()');b,g2=group('more_7_36',[36],8,M,'Nil{}')
write('SizesSeen7b.bend',a+b)
a,f2=group('seen_7_38',[37,38,39],7,E,'Nil{}');b,g3=group('more_7_38',[37,38,39],8,M,'Nil{}')
write('SizesSeen7c.bend',a+b)
assert not any(map(len,[*f.values(),*g.values(),*g2.values(),*f2.values(),*g3.values()]))
s='''import Base
import ./SharedSize.bend as S

# Written by explore/sizes/pieces.py: the drawings that the scan of SizesDraw.bend leaves. A drawing is
# the lower left cells of the smelters, from the bottom row up and from the left. Every box is there
# lying and standing, so most drawings come up to four times, turned and mirrored.

'''
for n,t,x in (('left_32','Six smelters in 32 tiles',l32),('left_34','Six smelters in 34 tiles',l34),('more_34','Seven smelters in 34 tiles, six of which have to work',m34),('left_36','Seven smelters in 36 tiles',l36)):
    cnt=', '.join(f'{len(v)} in {a}x{b}' for (a,b),v in x.items() if v)
    s+=f'# {t}: {cnt}.\ndef {n}() -> +List<S.Drawing>:\n  {drawings(x)}\n\n'
    print(n,cnt)
open(OUT+'SizesLists.bend','w').write(s)
