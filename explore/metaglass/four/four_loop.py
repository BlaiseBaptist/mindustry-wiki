s3=open(os.path.join(HERE,'..','three','trio_loop.py')).read()
def sw(a,b,n=None):
    global s3
    assert a in s3,a
    if n: assert s3.count(a)==n,(a,s3.count(a))
    s3=s3.replace(a,b)
sw("BK=I+2","BK=I+5"); sw("enumerate('ABC')","enumerate(ABCD)")
sw("for i,f,it,sp,to in ((3,'o1',1,18790482,12),(4,'o2',1,43003360,13),(8,'bl',0,43003360,6),(9,'bs',2,43003360,5)):","for i,f,it,sp,to,am,dr in ((4,'o1',1,V,13,'False','West'),(5,'o2',1,V,14,'False','East'),(6,'bl',0,V,8,'True','North'),(7,'bs',2,V,9,'True','North')):")
sw("track({sp}, {to}n, False{{}})","track({sp}, {am}{{}}, Game.{dr}{{}}, {to}n, False{{}})")
sw("((10,8),(11,9))","((11,6),(12,7))"); sw("track(18790482, {fr}n, True{{}})","track(18790482, False{{}}, Game.North{{}}, {fr}n, True{{}})")
sw("14n+","15n+"); sw("VIS[14]","VIS[15]"); sw("visit14","visit15"); sw("i==14","i==15"); sw("(14n+j)","(15n+j)") if "(14n+j)" in s3 else None
sw("Some{8n}, Game.North{}, 10n","Some{6n}, Game.North{}, 11n"); sw("Some{9n}, Game.North{}, 11n","Some{7n}, Game.North{}, 12n")
sw("Two.mfill(8n","Two.mfill(6n"); sw("Two.mfill(9n","Two.mfill(7n"); sw("56n","60n"); sw("three_fed","four_fed")
sw("Pot{{0n, 0n, 0n, False{{}}}}","Pot{{0n, 0n, 0n, 0n, False{{}}}}")
sw("kl0(), kl0(), kl0(), bl0()","kl0(), kl0(), kl0(), kl0(), bl0()"); sw("[0n, 1n, 2n, 3n, 4n, 8n, 9n, 10n, 11n, 12n, 13n]","[0n, 1n, 2n, 3n, 4n, 5n, 6n, 7n, 11n, 12n, 13n, 14n]")
exec(s3)
