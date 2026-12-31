p='/tmp/gen/visits2.py'
s=open(p).read()
s=s.replace("+calm: {CALM}, h: {SITEHEAD}) -> {AF(ROLL(\"Sp.load_of(c)\"))}:\n  (h1, h2) = h\n  (+so, +lo) = h1\n  (ev, re) = h2\n",
 "+calm: {CALM}, +so: M.Yes(Co.solid(item)), +lo: M.Yes(Pl.line_ok(Pl.p_k(S.h_p(e)), item, quick)), +ev: M.Yes(Pl.every(Pl.Melts{{Pl.p_kinds(S.h_p(e)), item}}, Sc.ends(e, i, p, item))), +re: M.Yes(Pl.reaches(Pl.p_kinds(S.h_p(e)), 0n, Sc.ends(e, i, p, item)))) -> {AF(ROLL(\"Sp.load_of(c)\"))}:\n")
s=s.replace("def head_any(due","""def head_site({CT2}, +item: M.Item, +quick: Bool, +due: Dr.Due, +gg: Nat, {NHY(HD1)}, +some: T.Le(1n, Dr.many(due)), +row: {ROW("item","due")}, +tall: {TALL("due")}, +calm: {CALM}, h: {SITEHEAD}) -> {AF(ROLL("Sp.load_of(c)"))}:
  (h1, h2) = h
  (so, lo) = h1
  (ev, re) = h2
  head_goes({CA2}, item, quick, due, gg, {HA2}, some, row, tall, calm, so, lo, ev, re)

def head_any(due""",1)
s=s.replace('f"head_goes({CA2}, item, quick, DUE','f"head_site({CA2}, item, quick, DUE')
open(p,'w').write(s)
