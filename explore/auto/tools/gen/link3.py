import re,glob,os
done={'AutoSpot','AutoTies','AutoTally','AutoPlan'}
L=['lit','lk','odd','had','far']; T=['lit','lk','lr','lh','from']
def dup(s):
    lines=s.split('\n'); out=[]; i=0; n=0
    while i<len(lines):
        l=lines[i]; m=re.match(r'( *)case (.*Sp\.Idle\{(\+?)(fresh\w*|True\{\}|False\{\}|\w+)\}.*):$',l)
        if m:
            ind=len(m.group(1)); j=i+1
            while j<len(lines) and (lines[j].strip()=='' or len(lines[j])-len(lines[j].lstrip())>ind): j+=1
            while lines[j-1].strip()=='': j-=1
            blk=lines[i:j]; out+=blk
            pl,v=m.group(3),m.group(4)
            for C,F in (('Link',L),('Tail',T)):
                h=blk[0].replace('Sp.Idle{%s%s}'%(pl,v),'Sp.%s{%s%s, %s}'%(C,pl,v,', '.join(pl+f if v[0] not in 'TF' else '+'+f for f in F)))
                out.append(h)
                out+=[b.replace('Sp.Idle{%s}'%v,'Sp.%s{%s, %s}'%(C,v,', '.join(F))) for b in blk[1:]]
            i=j; n+=1; continue
        out.append(l); i+=1
    return '\n'.join(out),n
for p in sorted(glob.glob('Auto*.bend')):
    b=p[:-5]
    if b in done: continue
    s=open(p).read(); s0=s
    s,n=dup(s)
    s=re.sub(r'Pl\.brim\(Pl\.p_k\(((?:[^()]|\([^()]*\))*)\), ((?:M\.\w+\{\})|item)\)',lambda m:'Pl.brim(Pl.p_k(%s), %s, Pl.by_link(%s, %s))'%(m.group(1),m.group(2),m.group(1),m.group(2)),s)
    if b in('AutoGauge','AutoScene','AutoInlet'): s=s.replace('Pl.brim(k, item)','Pl.brim(k, item, False{})')
    if b=='AutoKeep':
        s=s.replace('Pl.brim(k, M.Coal{})','Pl.brim(k, M.Coal{}, Pl.is_link(List.get(&2, Sp.Spot, ks, jc)))').replace('Pl.brim(k, M.Sand{})','Pl.brim(k, M.Sand{}, Pl.is_link(List.get(&2, Sp.Spot, ks, js)))')
    if s!=s0: open(p,'w').write(s); print(b,n,s.count('brim('))
