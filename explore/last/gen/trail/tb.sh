cd /opt/w/lead; cat trail[0-9].bend > /tmp/lt.bend; python3 - <<'P'
s=open('/tmp/lt.bend').read()
o=''
for n,k in {'Smelt':5,'Lanes':5,'Flips':4,'Lift':3,'Tray':6,'Still':0}.items():
    b=', '.join('+z%d'%i for i in range(k)); a=b.replace('+','')
    o+=f"    case Some{{B.{n}{{{b}}}}}:\n      H.no_yes(M.Yes(V.eye(V.Bearing{{y, w, speed, skip}}, Some{{B.{n}{{{a}}}}})), M.right(Nat.is_eq(y, 3n), False{{}}, h))\n"
o+="    case None{}:\n      H.no_yes(M.Yes(V.eye(V.Bearing{y, w, speed, skip}, None{})), M.right(Nat.is_eq(y, 3n), False{}, h))\n"
s=s.replace("OTHERS\n",o+"\n")
open('/tmp/lt.bend','w').write(s)
P
python3 /opt/w/order.py /tmp/lt.bend; cp /tmp/lt.bend /opt/dev/model/LastTrail.bend; cp /home/user/mindustry-wiki/model/Last{Lead,Quiet}.bend /opt/dev/model/; /opt/w/dck.sh model/LastTrail.bend --check-only ${1:-45}
