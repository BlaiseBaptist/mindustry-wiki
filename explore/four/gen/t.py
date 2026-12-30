from lia import *
raw('''import Base
import ./Arith.bend as A
import ./FourBoard.bend as F
import ./Machine.bend as M
import ./Stock.bend as St
import ./Timing.bend as T''')
data_on('Q','b: F.Beat; x: Nat','b',{'F.Cold{}':'T.Le(x, 1n)','o':'M.Both(T.Le(x, 2n), T.Le(1n, x))'})
lemma('tt','b: F.Beat; x y: Nat',[('h','Q(b, x)'),('g','St.OneOf(T.Le(y, x), M.Both(T.Le(y, 1n+x), {x == 0n : Nat}))')],'T.Le(y, 2n)',split=['b'])
lemma('uu','x y: Nat; k: Bool',[('h','T.Le(1n+x, y)'),('g','T.Le(y, x)'),('i','{k == True{} : Bool}')],'{k == False{} : Bool}')
open('/home/user/mindustry-wiki/model/zz_t.bend','w').write(''.join(OUT))
