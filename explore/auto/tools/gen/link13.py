import re
f='AutoMorn.bend'; s=open(f).read()
a,b=s.split("def sites_hall(",1)
a=a.replace("""lh, +from}:
      Unit{}""","""lh, +from}:
      h""").replace("""had, +far}:
      Unit{}""","""had, +far}:
      h""")
s=a+"def sites_hall("+b
s=s.replace("""  for +warm: Bool
  for h: Fixed(p, parts,""","""  for +warm: Bool
  for +lit: Sc.Lit(warm, olds)
  for h: Fixed(p, parts,""",1)
s=s.replace("def firm_now(p, parts, ts, o, g, vq, vs, m, owed, z, olds, now, cap, warm, h):","def firm_now(p, parts, ts, o, g, vq, vs, m, owed, z, olds, now, cap, warm, lit, h):")
s=s.replace("((ge, {==}), (nu,","((ge, ({==}, lit)), (nu,")
open(f,'w').write(s)
