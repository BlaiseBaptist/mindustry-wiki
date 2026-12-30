"""Turns a drawing into a design file for explore/sim2. usage: draw.py NAME FILE.txt > FILE.json
Rows from the top, cells of 3 characters: a capital alone is a smelter (2x2, same letter four times), g/G over/underflow gate,
P phase conveyor end, L> phase conveyor linked to the next P or L that way, t> titanium, a> armored, Ui Uc Us U* unloader for
silicon, coal, sand, anything, i! i= inverted or plain sorter (c, s, i), N node, . empty. Then lines: coal X Y side, sand X Y side, out X Y side."""
import sys, json
ROT={'>':0,'^':1,'<':2,'v':3}; IT={'c':'coal','s':'sand','i':'silicon'}
def read(text):
    rows,ports=[],[]
    for l in text.splitlines():
        if l.split() and l.split()[0] in('coal','sand','out'): ports.append(l.split())
        elif l.strip(): rows.append([l[i:i+3].strip() for i in range(0,len(l.rstrip()),3)])
    H=len(rows); W=max(map(len,rows)); at={(x,H-1-j):(r[x] if x<len(r) else '.') for j,r in enumerate(rows) for x in range(W)}
    return W,H,at,ports
def tiles(W,H,at):
    out,sm=[],[]
    for y in range(H):
        for x in range(W):
            c=at[x,y]
            if c in('.','','N'): continue
            t=dict(x=x,y=y,rot=0)
            if len(c)==1 and c.isupper() and c not in 'PGN' or len(c)==1 and c=='G' and at.get((x+1,y))=='G' or len(c)==1 and c=='G' and at.get((x-1,y))=='G':
                if at.get((x-1,y))==c or at.get((x,y-1))==c: continue
                t['block']='silicon-smelter'; sm.append((x,y))
            elif c in('g','G'): t['block']='overflow-gate' if c=='g' else 'underflow-gate'
            elif c=='P': t['block']='phase-conveyor'
            elif c[0]=='L':
                t['block']='phase-conveyor'; dx,dy=[(1,0),(0,1),(-1,0),(0,-1)][ROT[c[1]]]; a,b=x+dx,y+dy
                while at[a,b][0] not in 'PL': a,b=a+dx,b+dy
                t['to']=[a,b]
            elif c[0] in 'ta': t['block']={'t':'titanium-conveyor','a':'armored-conveyor'}[c[0]]; t['rot']=ROT[c[1]]
            elif c[0]=='U':
                t['block']='unloader'
                if c[1]!='*': t['item']=IT[c[1]]
            else: t['block']='inverted-sorter' if c[1]=='!' else 'sorter'; t['item']=IT[c[0]]
            out.append(t)
    return out,sm
def design(name,text):
    W,H,at,ports=read(text); ts,sm=tiles(W,H,at); (nx,ny)=[p for p,c in at.items() if c=='N'][0]
    near=lambda x,y:(x-1<=nx<=x+2 and y<=ny<y+2) or (y-1<=ny<=y+2 and x<=nx<x+2)
    links=[[x,y] for x,y in sm if not near(x,y)]+[[t['x'],t['y']] for t in ts if 'to' in t and abs(t['x']-nx)+abs(t['y']-ny)!=1]
    ts.append(dict(block='power-node',x=nx,y=ny,rot=0,links=links)); k=len(sm)
    return dict(name=name,status='candidate',print=dict(width=W,height=H,area=W*H),tiles=ts,
      inlets=[{'item':p[0],'x':int(p[1]),'y':int(p[2]),'from':p[3],'rate':1.5*k*(1 if p[0]=='coal' else 2)} for p in ports if p[0]!='out'],
      outlets=[{'x':int(p[1]),'y':int(p[2]),'side':p[3]} for p in ports if p[0]=='out'],nodes=[[nx,ny]],want=1.5*k)
if __name__=='__main__': json.dump(design(sys.argv[1],open(sys.argv[2]).read()),sys.stdout,indent=1)
