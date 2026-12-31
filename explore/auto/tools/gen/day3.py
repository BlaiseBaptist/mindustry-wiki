import re,sys; sys.path.insert(0,'/tmp/gen')
from fed3 import old,patch,D
s=patch(old("AutoDay"))
s=s.replace("warm, fix), (ys, (st,","warm, lit, fix), (ys, (st,")
if "import ./AutoScene" not in s: raise SystemExit("scene")
open(D+'AutoDay.bend','w').write(s)
r=patch(old("AutoRide"))
open(D+'AutoRide.bend','w').write(r)
