p='AutoOutlet.bend'; s=open(p).read()
a=s.index("law outlets_on:"); b=s.index("# ---- A smelter's update ends ----"); c=s.index("law outlets_end:")
on=s[a:b].replace("outlets_on","owes_on").replace("Ta.Outlets(","Ta.Owes("); en=s[c:].replace("outlets_end","owes_end").replace("Ta.Outlets(","Ta.Owes(")
def wrap(law,name,old,pre,post,args,tie):
    # the same law for Outlets
    i=law.index("def "+old); head=law[:i].replace(old,name).replace("Ta.Owes(","Ta.Outlets(").replace("for bs:","for +bs:").replace("for +h:","for h:")
    call=law[i:].split('\n')[0][4:-1]
    a=call[call.index('(')+1:-1]
    return law.rstrip()+'\n\n'+head+'def %s(%s):\n  (u, c) = h\n  (%s(%s), %s)\n\n'%(name,a,old,', '.join('u' if x=='h' else x for x in a.split(', ')),tie)
on=wrap(on,'outlets_on','owes_on','','','',"Tz.ties_same(xs, j, Sp.Drain{fresh, quick, side, due, s}, Sp.Drain{fresh2, quick2, side2, due2, Nat.add(s, a)}, e, {==}, c)")
en=wrap(en,'outlets_end','owes_end','','','',"Tz.ties_same(xs, i, Sp.Melt{True{}, did0, out, g, coal, sand, made, steps, rest}, Sp.Melt{False{}, did, out, g, coal2, sand2, made2, steps2, rest2}, e, {==}, c)")
s=s[:a]+on+s[b:c]+en.rstrip()+'\n'
s=s.replace("import ./AutoTally.bend as Ta\n","import ./AutoTally.bend as Ta\nimport ./AutoTies.bend as Tz\n")
open(p,'w').write(s)
