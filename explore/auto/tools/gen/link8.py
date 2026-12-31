import re
s=open('AutoOpen.bend').read()
a=s.index("def Shuts("); b=s.index("# ---- The outlet o has no room only if it said so ----")
s=s[:a]+s[a:b].replace("M.Silicon{}","Pl.about(q)").replace("Pl.beyond(parts, i, y)","Pl.beyond(parts, i, Pl.about(q), y)")+s[b:]
open('AutoOpen.bend','w').write(s)
s=open('AutoDress.bend').read()
s=s.replace("Pl.beyond(ps, i, ","Pl.beyond(ps, i, Pl.about(q), ")
open('AutoDress.bend','w').write(s)
s=open('AutoBooks.bend').read()
a=s.index("def near_all("); b=s.index("def beyond_real("); c=s.index("def worth_twice(")
s=s[:a]+s[a:b].replace("Pl.beyond(ps, i, ","Pl.beyond(ps, i, Pl.about(q), ")+s[b:c].replace("+i: Nat, y: B.Way","+i: Nat, +item: M.Item, y: B.Way").replace("M.Silicon{}","item").replace("Pl.beyond(ps, i, y)","Pl.beyond(ps, i, item, y)")+s[c:]
s=s.replace("beyond_real(S.h_parts(e), i, y)","beyond_real(S.h_parts(e), i, M.Silicon{}, y)").replace("same_beyond(S.h_parts(e), i, y)","same_beyond(S.h_parts(e), i, M.Silicon{}, y)").replace("Pl.beyond(S.h_parts(e), i, y)","Pl.beyond(S.h_parts(e), i, M.Silicon{}, y)")
open('AutoBooks.bend','w').write(s)
