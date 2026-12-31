import re
f='/home/user/mindustry-wiki/model/AutoWake.bend'
s=open(f).read()
s=s.replace("owed, now}","owed, now, cap}").replace("B.later(now)}","B.later(now), cap}")
s=s.replace("+owed: Nat, +now: Nat","+owed: Nat, +now: Nat, +cap: Sp.Caps").replace("  for +now: Nat\n","  for +now: Nat\n  for +cap: Sp.Caps\n")
s=re.sub(r"owed, now, (?!cap\})","owed, now, cap, ",s)
s=s.replace("""  (a, h1) = h
  (+ru, calm) = h1
  (runs_belt(Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}, item, quick, p, c, due, ru), (ru, soft(""","""  (a, h1) = h
  (+ru, calm) = h1
  (nm, un) = a
  ((runs_belt(Sp.Rule{ts, o, g, vq, vs, m, owed, now, cap}, item, quick, p, c, due, ru), un), (ru, soft(""")
open(f,'w').write(s)
