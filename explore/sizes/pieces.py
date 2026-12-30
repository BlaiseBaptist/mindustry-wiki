# Writes model/SizesLists.bend and the model/SizesSeen*.bend: the scans of model/SizesDraw.bend, box by box,
# each cut into pieces that the kernel gets through.
import sys,os
from lists import exact,more,scan,places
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
def weigh(w,h,k,test,start):
    """work with the first smelter on place start[0] and the second one on start[1]"""
    cs=[(i,j) for j in range(h-1,0,-1) for i in range(w-1,0,-1)]
    a,b=cs[start[0]],cs[start[1]]
    if abs(a[0]-b[0])<2 and abs(a[1]-b[1])<2: return 1
    work=0
    def go(n,acc):
        nonlocal work;work+=1
        if n==len(cs):
            if len(acc)>=k: work+=40
            return
        if len(cs)-n+len(acc)<k: return
        go(n+1,acc);c=cs[n]
        if all(abs(c[0]-x[0])>=2 or abs(c[1]-x[1])>=2 for x in acc): go(n+1,(c,)+acc)
    go(start[1]+1,(b,a))
    return work
def cut(ws):
    """runs of ws of at most MOST each, the last one also takes the rest"""
    out=[];n=t=0
    for x in ws:
        if t>MOST//3 and t+x>MOST or t and x>MOST and t>40: out.append(n);n=t=0
        n+=1;t+=x
    return out
def box(name,w,h,k,all_,left,defs):
    test=(lambda s:exact(w,h,s)) if all_ else (lambda s:more(w,h,s,k))
    ws=[];found=[]
    for m in range(places(w,h)-k+1):
        l,x=scan(w,h,k,test,m);found+=l;ws.append(x)
    tail=f'{k}n, {"True" if all_ else "False"}{{}}, {w}n, {h}n, {left}'
    btail=f'{w}n, {h}n, {k}n, {"True" if all_ else "False"}{{}}, {left}'
    runs=cut(ws)
    cs=f'S.cells(A.pred({w}n), A.pred({h}n))'
    def ddef(n,ty): defs.append(f'def {n}() -> D.Yes({ty}):\n  {{==}}\n')
    if not runs: ddef(name,f'D.box_scan({btail})');return found
    cur=cs;proofs=[];i=0
    for q,n in enumerate(runs):
        nm=f'{name}_{q+1}'
        if n==1 and ws[i]>MOST:
            vs=[weigh(w,h,k,test,(i,b)) for b in range(i+1,places(w,h))]
            r2=cut(vs) or [len(vs)//2]
            # places are written as sums, just as next_add puts them: the kernel must not count twice
            pos='0n';pr=None
            for z,m in enumerate(r2):
                ddef(f'{nm}_{z+1}',f'D.next_ways({pos}, {m}n, {cur}, {tail})')
                pr=f'{nm}_{z+1}()' if pr is None else f'D.next_add({pos}, {m}n, {cur}, {tail}, {pr}, {nm}_{z+1}())'
                pos=f'{m}n' if pos=='0n' else f'Nat.add({pos}, {m}n)'
            ddef(f'{nm}_rest',f'D.next_rest({pos}, {cur}, {tail})')
            defs.append(f'def {nm}() -> D.Yes(D.starts(1n, {cur}, {tail})):\n  D.next_join({pos}, {cur}, {tail}, {pr}, {nm}_rest())\n')
        else: ddef(nm,f'D.starts({n}n, {cur}, {tail})')
        proofs.append((n,cur,nm));cur=f'D.drop({n}n, {cur})';i+=n
    ddef(f'{name}_rest',f'D.scan({cur}, {tail}, Nil{{}})')
    e=f'{name}_rest()'
    for n,c,nm in proofs[:0:-1]: e=f'D.first_join({n}n, {c}, {tail}, {nm}(), {e})'
    n,c,nm=proofs[0]
    defs.append(f'def {name}() -> D.Yes(D.box_scan({btail})):\n  D.box_first({n}n, {btail}, {nm}(), {e})\n')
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
