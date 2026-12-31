s3=open(os.path.join(HERE,'..','three','trio_sell.py')).read()
i=s3.index("W3='done, todo, lost'"); s3=s3[i:]
def sw(a,b):
    global s3
    assert a in s3,a
    s3=s3.replace(a,b)
sw("for I,o,sp,to in ((3,'o1','18790482',12),(4,'o2','43003360',13)):","for I,o,sp,to,dr in ((4,'o1',V,13,'West'),(5,'o2',V,14,'East')):")
sw("Some{{{to}n}}, Game.North{{}}}}'","Some{{{to}n}}, Game.{dr}{{}}}}'")
sw("track({sp}, {to}n, False{{}})","track({sp}, False{{}}, Game.{dr}{{}}, {to}n, False{{}})")
sw("((10,8),(11,9))","((11,6),(12,7))"); sw("track(18790482, {fr}n, True{{}})","track(18790482, False{{}}, Game.North{{}}, {fr}n, True{{}})")
i=s3.index("STILL={"); j=s3.index("\n",i)
s3=s3[:i]+"STILL={8:('flip(fl)','G.Gate{B.Under{}, None{}, near_1()}'),9:('flip(fs)','G.Gate{B.Under{}, None{}, near_2()}'),10:('G.Still{}','G.Fixed{}'),13:('G.Still{}','G.Sink{1n}'),14:('G.Still{}','G.Sink{1n}')}"+s3[j:]
sw('14n+i','15n+i'); sw('visit14','visit15')
exec(s3)
