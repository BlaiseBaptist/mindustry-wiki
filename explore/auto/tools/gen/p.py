p='/tmp/gen/feed.py'
s=open(p).read()
MA="{{Dr.many(due) == Nat.add({k}, many_of(x)) : Nat}}"
s=s.replace('f"T.Le({k}, Dr.many(due))"','f"{{Dr.many(due) == Nat.add({k}, many_of(x)) : Nat}}"')
s=s.replace('+ma: T.Le(k, Dr.many(due)), +dn: {Se.done_of(w)','+ma: {Dr.many(due) == Nat.add(k, many_of(x)) : Nat}, +dn: {Se.done_of(w)')
s=s.replace("+ma: T.Le(k, Dr.many(due)), +mn:","+ma: {{Dr.many(due) == Nat.add(k, many_of(x)) : Nat}}, +mn:")
s=s.replace("""((%Equal.sym(Nat, Dr.many(du), 1n+Dr.many(due), mn) : T.Le(1n+k, _)
      ma), (dn, fu))""","""(Equal.trans(Nat, Dr.many(du), 1n+Dr.many(due), 1n+Nat.add(k, many_of(x)), mn, Equal.cong(Nat, Nat, y => 1n+y, Dr.many(due), Nat.add(k, many_of(x)), ma)), (dn, fu))""")
s=s.replace("""      (ma, h6) = h5
      A.le_trans(k, Dr.many(due), 3n, ma, due_few(due))""","""      (ma, h6) = h5
      A.le_trans(k, Dr.many(due), 3n, (%Equal.sym(Nat, Dr.many(due), Nat.add(k, many_of(x)), ma) : T.Le(k, _)
        A.le_add_r(k, many_of(x))), due_few(due))""")
s=s.replace("# The print before the feed: its","""def many_of(x: Sp.Spot) -> Nat:
  match x:
    case Sp.Head{{fresh, item, quick, due, h}}:
      Dr.many(due)
    case o:
      0n

# The print before the feed: its""",1)
open(p,'w').write(s)
p='/tmp/gen/paid.py'
s=open(p).read()
s=s.replace('.replace("+ma: T.Le(k, Dr.many(due)), ","")','')
s=s.replace('"{Se.done_of(w) == Nil{} : +List<Nat>}","Pu.Fuel(','"{Dr.many(due) == Nat.add(k, many_of(x)) : Nat}","{Se.done_of(w) == Nil{} : +List<Nat>}","Pu.Fuel(')
s=s.replace("(hm, (wn, (cv, (dn, fu))))","(hm, (wn, (cv, (ma, (dn, fu)))))").replace('st, ca, dn, fu, far','st, ca, ma, dn, fu, far')
s=s.replace('"due_few("]','"due_few(","many_of("]')
open(p,'w').write(s)
