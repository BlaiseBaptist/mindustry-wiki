p='/tmp/gen/morn.py'
s=open(p).read()
s=s.replace("""  (qa, qb) = q
  (a, f1) = fit
  (nm, un) = a
  (ru, ca) = f1
""","""  (a, f1) = fit
  (nm, un) = a
  (ru, ca) = f1
  (qa, qb) = q
""")
open(p,'w').write(s)
