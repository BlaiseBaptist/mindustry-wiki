cd /opt/w/lead; cat start[0-9].bend > /tmp/ls.bend; python3 - <<'P'
s=open('/tmp/ls.bend').read()
bl="Smelter Node Conveyor Titanium Armored Plastanium Junction Bridge Phase Sorter Inverted Router Distributor Overflow Underflow Unloader Driver Void".split()
gate={'Sorter':'B.Sort{}','Inverted':'B.Invert{}','Overflow':'B.Over{}','Underflow':'B.Under{}'}
e=h=''
for a in ('False','True'):
    for b in bl:
        g=b in gate
        e+=f"    case {a}{{}} B.{b}{{}}:\n      "+(f"flips_empty(rot, {gate[b]}, item, B.four(ws))" if g else "{==}")+"\n"
        h+=f"    case {a}{{}} B.{b}{{}}:\n      "+(f"flips_hold(rot, parts, i, B.Gate{{{gate[b]}, item, B.four(ws)}})" if g else "partners_raw(B.ranks(B.partners(ws, used)), parts, i, item)" if b=='Unloader' else "{==}")+"\n"
s=s.replace("EMPTIES\n",e+"\n").replace("HOLDS\n",h+"\n")
parts={'Track':5,'Oven':4,'Hub':1,'Cross':1,'Span':5,'Gate':3,'Lifter':3,'Stack':3,'Sink':0,'Fixed':0}
cells={'Belt':3,'Smelt':5,'Held':7,'Lanes':5,'Stock':8,'Flips':4,'Lift':3,'Tray':6,'Still':0}
def pat(c,n,q,m=True): return "B.%s{%s}"%(c,', '.join(('+' if m else '')+'%s%d'%(q,i) for i in range(n)))
def rest(which, goal, opt=True):
    o=''
    P=pat(which,parts[which],'a'); good={'Oven':'Smelt','Gate':'Flips','Track':'Belt','Hub':'Held','Span':'Stock'}[which]
    pp=P.replace('+','')
    if opt: o+=f"    case Some{{{P}}} None{{}}:\n      H.no_yes({goal(f'Some{{{pp}}}','None{}')}, h)\n"
    for c,n in cells.items():
        if c!=good:
            C=pat(c,n,'b'); cc=C.replace('+','')
            o+=(f"    case Some{{{P}}} Some{{{C}}}:\n      H.no_yes({goal(f'Some{{{pp}}}',f'Some{{{cc}}}')}, h)\n" if opt else f"    case {P} {C}:\n      H.no_yes({goal(pp,cc)}, h)\n")
    return o
gy=lambda x,c: f"M.Yes(Q.no_young({x}, sits(V.Awaits{{}}, V.Young{{0n}}, {c}, u)))"
gt=lambda x,c: f"M.Yes(Bool.not(X.is_gate({x})) || sits(V.Midway{{}}, V.Turns{{}}, {c}, u))"
go=lambda x,c: f"M.Yes(S.is_sink({x}) || sits(V.Somewhere{{}}, X.ready(parts, last, {x}, i), {c}, u))"
ge=lambda x,c: f"M.Yes(Q.even({x}))"
oth=lambda no: ''.join(f"    case Some{{{pat(p,n,'a')}}} +c:\n      {{==}}\n" for p,n in parts.items() if p not in no)
s=s.replace("YOUNGS\n",rest('Oven',gy)+oth(['Oven'])).replace("TURNS\n",rest('Gate',gt)+oth(['Gate']))
s=s.replace("OPENS\n",rest('Track',go)+rest('Hub',go)+rest('Span',go)+''.join(f"    case Some{{{pat(p,n,'a')}}} +c:\n      H.no_yes({go(f'Some{{{pat(p,n,chr(97),False)}}}','c')}, ca)\n" for p,n in parts.items() if p not in('Track','Hub','Span','Sink'))+"\n")
s=s.replace("EVENS\n",rest('Oven',ge,False)+''.join(f"    case {pat(p,n,'a')} +c:\n      {{==}}\n" for p,n in parts.items() if p!='Oven')+"\n")
s=s.replace("CARRIES\n","    case None{}:\n      H.no_yes(M.Yes(False{}), h)\n"+''.join(f"    case Some{{{pat(p,n,'a')}}}:\n      "+("{==}" if p in('Track','Hub','Span','Sink') else "H.no_yes(M.Yes(False{}), h)")+"\n" for p,n in parts.items())+"\n")
open('/tmp/ls.bend','w').write(s)
P
python3 /opt/w/order.py /tmp/ls.bend; cp /tmp/ls.bend /opt/dev/model/LastStart.bend; time /opt/w/dck.sh model/LastStart.bend --check-only ${1:-45}
