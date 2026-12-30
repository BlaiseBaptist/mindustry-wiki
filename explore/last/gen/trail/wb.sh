cd /opt/w/lead; cat way[0-9].bend > /tmp/lw.bend; python3 - <<'P'
parts={'Track':5,'Oven':4,'Hub':1,'Cross':1,'Span':5,'Gate':3,'Lifter':3,'Stack':3,'Sink':0,'Fixed':0}
cells={'Belt':3,'Smelt':5,'Held':7,'Lanes':5,'Stock':8,'Flips':4,'Lift':3,'Tray':6,'Still':0}
s=open('/tmp/lw.bend').read()
def pat(c,n,q='z'):
    b=', '.join('+%s%d'%(q,i) for i in range(n)); return "B.%s{%s}"%(c,b),"B.%s{%s}"%(c,b.replace('+',''))
common=["None{}","Some{B.Track{+speed, +arm, +rot, None{}, +al}}","Some{B.Track{+speed, +arm, +rot, Some{+to}, True{}}}"]
nh=common+["Some{B.Hub{Nil{}}}","Some{B.Span{True{}, False{}, Some{+way}, +open, +near}}","Some{B.Span{False{}, +pw, Some{+way}, +open, +near}}"]
nh+=["Some{%s}"%pat(p,n)[0] for p,n in parts.items() if p not in('Track','Hub','Span')]
no=common+["Some{%s}"%pat(p,n)[0] for p,n in parts.items() if p not in('Track','Sink')]
s=s.replace("NOHANDS\n",''.join(f"    case {a}:\n      H.no_yes(M.Yes(good_one(parts, S.Pace{{False{{}}, far}}, {a.replace('+','')}, i)), h)\n" for a in nh)+"\n")
s=s.replace("NOOUT\n",''.join(f"    case {a}:\n      H.no_yes(M.Yes(good_one(parts, S.Pace{{True{{}}, far}}, {a.replace('+','')}, i)), h)\n" for a in no)+"\n")
s=s.replace("NOSTOCK\n",''.join(f"    case {q} Some{{{pat(c,n)[0].replace('+','')}}}:\n      {{==}}\n" for c,n in cells.items() if c!='Stock' for q in ('p',))+"\n")
s=s.replace("NOTSINK\n",''.join(f"    case {a}:\n      H.no_yes(M.Yes(V.clear(parts, X.ready(parts, last, {a.replace('+','')}, j))), h)\n" for a in ['None{}']+['Some{%s}'%pat(p,n)[0] for p,n in parts.items() if p!='Sink'])+"\n")
s=s.replace("SLEEPS\n",''.join(f"    case {pat(c,n)[0].replace('+','')}:\n      {{==}}\n" for c,n in cells.items())+"\n")

def opt(c,n): return 'Some{%s}'%pat(c,n)[0]
s=s.replace("BEARS\n",''.join(f"    case {pat(c,n)[0]}:\n      H.no_yes(M.Yes(V.eye(V.Bearing{{0n, 1n+n, speed, skip}}, Some{{{pat(c,n)[1]}}})), h)\n" for c,n in cells.items() if c!='Belt')+"\n")
s=s.replace("SUNKS\n",''.join(f"    case {opt(c,n)}:\n      M.clash(h)\n" for c,n in cells.items())+"\n")
ps=['None{}']+[opt(p,n) for p,n in parts.items() if p!='Sink']
s=s.replace("NOTLIT\n",''.join(f"    case {a}:\n      H.no_yes(M.Yes(W.broken(w)), s)\n" for a in ps)+"\n")
s=s.replace("NOTLAND\n",''.join(f"    case {a}:\n      H.no_yes(M.Yes(S.lands(3n, parts, Some{{v}}, {a.replace('+','')}, dir, f, v)), s)\n" for a in ps)+"\n")
s=s.replace("NOWAY\n",''.join(f"    case {a} Some{{+c}}:\n      (Gone{{}}, Empty.absurd(M.Yes(W.broken(B.visit(Some{{c}}, {a.replace('+','')}, parts, t, i, w))), M.clash(ro)))\n" for a in no)+"\n")
s=s.replace('AWAKES\n',''.join(f"    case {opt(c,n).replace('+','')}:\n      {{==}}\n" for c,n in cells.items() if c!='Belt')+'\n')
open('/tmp/lw.bend','w').write(s)
P
python3 /opt/w/order.py /tmp/lw.bend; cp /tmp/lw.bend /opt/dev/model/LastWay.bend; time /opt/w/dck.sh model/LastWay.bend --check-only ${1:-45}
