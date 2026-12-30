cd /opt/w/lead; cat tick[0-9].bend > /tmp/lk.bend; python3 - <<'P'
parts={'Track':5,'Oven':4,'Hub':1,'Cross':1,'Span':5,'Gate':3,'Lifter':3,'Stack':3,'Sink':0,'Fixed':0}
cells={'Belt':3,'Smelt':5,'Held':7,'Lanes':5,'Stock':8,'Flips':4,'Lift':3,'Tray':6,'Still':0}
s=open('/tmp/lk.bend').read()
def pat(c,n,q='z',m=True): return "B.%s{%s}"%(c,', '.join(('+' if m else '')+'%s%d'%(q,i) for i in range(n)))
s=s.replace("LEADEYE\n",''.join(f"    case Some{{{pat(c,n)}}}:\n      H.no_yes(M.Yes(False{{}}), h)\n" for c,n in cells.items() if c!='Belt')+"\n")
s=s.replace("SINKIS\n",''.join(f"    case {a}:\n      H.no_yes({{{a.replace('+','')} == Some{{B.Sink{{}}}} : Maybe<&2, B.Part>}}, h)\n" for a in ['None{}']+["Some{%s}"%pat(p,n) for p,n in parts.items() if p!='Sink'])+"\n")
common=["None{}","Some{B.Track{+speed, +arm, +rot, None{}, +al}}","Some{B.Track{+speed, +arm, +rot, Some{+to}, True{}}}"]
no=common+["Some{%s}"%pat(p,n) for p,n in parts.items() if p not in('Track','Sink')]
s=s.replace("LASTENDS\n",''.join(f"    case {a}:\n      Empty.absurd(Broke(1n+far, parts, feeds, B.State{{cells, order, levels, clock, warm, fault}}), M.clash(le))\n" for a in no)+"\n")
open('/tmp/lk.bend','w').write(s)
P
python3 /opt/w/order.py /tmp/lk.bend; cp /tmp/lk.bend /opt/dev/model/LastTick.bend; time /opt/w/dck.sh model/LastTick.bend --check-only ${1:-45}
