"""Prints of explore/chains (branch claude/bend2-chains, e6... best.txt) as GenBlocks designs. python3 show.py FILE NAME RECIPE"""
import re,sys
B={'inverted-sorter':'Inverted','sorter':'Sorter','overflow-gate':'Overflow','underflow-gate':'Underflow','armored-conveyor':'Armored','conveyor':'Conveyor','junction':'Junction','power-node':'Node','titanium-conveyor':'Titanium'}
R=['East','North','West','South']
ITEMS={'metaglass_from_scrap':['lead','metaglass','sand','scrap'],'silicon_from_scrap':['sand','coal','scrap','silicon'],'pyratite_from_scrap':['lead','sand','coal','scrap','pyratite']}
def design(text,name,rec):
    it=ITEMS[rec]; body=re.search(r'design '+re.escape(name)+r'\n(.*?)(?=^design|\Z)',text,re.S|re.M).group(1)
    ts,ins,outs,grid=[],[],[],[]
    for l in body.splitlines():
        p=l.split()
        if not p or p[0]=='grid': continue
        if p[0]=='in': ins.append(f"G.Inlet{{{p[2]}n, {p[3]}n, Game.{R[(int(p[4])+2)%4]}{{}}, {it.index(p[1])}n, R.Rate{{{int(float(p[5])*100)}n, 99n}}}}"); continue
        if p[0]=='out': outs.append(f"P.Outlet{{{p[2]}n, {p[3]}n, Game.{R[int(p[4])]}{{}}}}"); continue
        n,x,y,r,c=p; x,y=int(x),int(y); links='[]'; s='None{}'
        if n=='power-node':
            grid.append(f'Game.Link{{{x}n, {y}n}}')
            links='['+', '.join(f"Game.Link{{{x+int(a)}n, {y+int(b)}n}}" for a,b in (q.split(':') for q in c.split(',')))+']'
        elif c!='-': s=f'Some{{{it.index(c)}n}}'
        b=f"G.{B[n]}{{}}" if n in B else f"G.Factory{{Rs.{n.replace('-','_')}_in_{rec}()}}"
        ts.append(f"G.Tile{{{b}, {x}n, {y}n, Game.{R[int(r)]}{{}}, {s}, None{{}}, {links}}}")
    w=max(int(re.search(r', (\d+)n, (\d+)n, Game',t).group(1))+(2 if any(k in t for k in('kiln','smelter','mixer')) else 1) for t in ts); h=max(int(re.search(r', (\d+)n, (\d+)n, Game',t).group(2))+(2 if any(k in t for k in('kiln','smelter','mixer')) else 1) for t in ts)
    return f"  G.Design{{G.Layout{{{w}n, {h}n, [\n      "+',\n      '.join(ts)+"]},\n    ["+',\n     '.join(ins)+"],\n    ["+', '.join(outs)+"],\n    ["+', '.join(grid)+"]}"
if __name__=='__main__': print(design(open(sys.argv[1]).read(),sys.argv[2],sys.argv[3]))
