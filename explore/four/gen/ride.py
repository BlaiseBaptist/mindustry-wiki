import re
s=open('/tmp/three_ThreeRide.bend').read()
s=s[:s.index('# The work in the silicon that has not left yet')].rstrip()+'\n'
for a,b in (('import ./ThreeDawn.bend as Da','import ./FourBoard.bend as F\nimport ./FourBooks.bend as Bo\nimport ./FourDawn.bend as Da'),('import ./ThreeDebt.bend as De\n',''),('import ./ThreeDusk.bend as Du\n',''),
  ('import ./ThreePour.bend as Po','import ./FourPour.bend as Po'),('import ./ThreeRuns.bend as Th\n',''),('import ./ThreeTick.bend as Tk','import ./FourTick.bend as Tk'),
  ('import ../Inventory.bend as I\n',''),('import ./AnyUp.bend as Up\n',''),('import ./Craft.bend as Cr\n',''),('import ./Drift.bend as Dr\n',''),('import ./Law.bend as L\n',''),('import ./Stock.bend as St\n','')):
    assert a in s,a; s=s.replace(a,b)
s=s.replace('Th.','F.').replace('Da.x_','Da.p_').replace('Du.','Bo.')
s=re.sub(r'# The 6x3 print for as long.*?f83dfab\.','# The 24-tile print for as long as any arrivals go on: from one tick (FourTick.day)\n# to all ticks. After model/ThreeRide.bend of claude/bend2-three 5a1cb2b.',s,flags=re.S)
LV='M.Both(T.Le(l, 5n), T.Le(m, 5n))'
# the levels
a='M.Both(Da.Firm(f), M.Both(Da.Dawn(f, x),\n        M.Both(Side('; assert a in s
s=s.replace(a,f'M.Both(Da.Firm(f), M.Both({LV}, M.Both(Da.Dawn(f, x),\n        M.Both(Side(').replace('S.seen(w, 1n, F.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m)))))))))\n\ndef fix_of','S.seen(w, 1n, F.plant(Da.f_t(f), Da.f_l(f), c, d), Po.state(x, l, m))))))))))\n\ndef fix_of')
out=[]
for d in re.split(r'(?=^(?:def|type|law) )',s,flags=re.M):
    n=re.match(r'def ([\w.]+)',d); n=n and n.group(1)
    if n in ('step_live','step_any','ride_on'):
        d=d.replace('+dn: Da.Dawn(f, x), ',f'+dn: Da.Dawn(f, x), +lv: {LV}, ',1)
    if n=='step_any': d=d.replace('step_live(f, n, p, b, q, x, l, dc, m, ds, c, d, h, rest, w, fm, dn,','step_live(f, n, p, b, q, x, l, dc, m, ds, c, d, h, rest, w, fm, dn, lv,')
    if n=='ride_on': d=d.replace(' fm, dn, side_a',' fm, dn, lv, side_a')
    if n=='step_live': d=d.replace('k1, k2)\n','k1, k2, M.fst(T.Le(l, 5n), T.Le(m, 5n), lv), M.snd(T.Le(l, 5n), T.Le(m, 5n), lv))\n')
    if n=='step_new':
        d=d.replace('  (dy, g5) = g4\n','  (lw, g45) = g4\n  (dy, g5) = g45\n').replace('(fm, (dy,\n','(fm, (lw, (dy,\n').replace('set2)))))))), g7))','set2))))))))), g7))')
    if n=='ride':
        d=d.replace('      (dn, i5) = i4\n','      (lv, i45) = i4\n      (dn, i5) = i45\n').replace('fm, dn, s1, s2)','fm, dn, lv, s1, s2)')
    out.append(d)
open('/home/user/mindustry-wiki/model/FourRide.bend','w').write(''.join(out))
