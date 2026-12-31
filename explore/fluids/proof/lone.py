"""Writes lone.src: the text on machines of one kind is that of FloorFlood.bend."""
s=open('../../../model/FloorFlood.bend').read()
b=s[s.index('def kinds_right('):s.index('def app_right(')]
b=b.replace('+k: FF.Orb','+k: Gear')
cells=['Belt{+load, +low, +nap}','Craft{+m, +held, +p, +turn}','Held{+it, +fr, +gt, +ag, +ts}','Lanes{+sn, +e1, +n1, +w1, +s1}','Stock{+hd, +tk, +tn, +bf, +ct, +hh}','Flips{+e1, +n1, +w1, +s1}','Lift{+tm, +ls, +pp}','Tray{+ls, +ct, +fl, +cl, +wm, +tn}','Still{}']
parts=['Track{+sp, +ar, +ro, +fr, +al}','Oven{+pw, +lt, +gn, +fu, +nr}','Hub{+nr}','Cross{+nr}','Span{+ph, +pw, +tt, +op, +nr}','Gate{+kd, +it, +nr}','Lifter{+it, +ks, +gr, +un, +fu}','Stack{+dk, +fr, +nr}','Sink{+gl}','Fixed{}']
blocks='Node Large Conveyor Titanium Armored Plastanium Junction Bridge Phase Sorter Inverted Router Distributor Overflow Underflow Unloader Driver Void'.split()
def B(f,g,rot=()):
    return '    case G.Factory{+m}:\n      %s\n'%f+'\n'.join('    case G.%s{}:\n      %s'%(x,(rot if rot and x in('Sorter','Inverted','Overflow','Underflow') else g)) for x in blocks)
t=open('lone.txt').read().replace('@RIGHT@',b)
t=t.replace('@FRESH@',B('fresh_mine(m, k, j, y)','{==}','flips_bare(rot, j, k)'))
t=t.replace('@PLAIN@',B('Empty.absurd(Yes(K.bare(G.fresh(G.Factory{m}, rot, r, ws, us))), A.true_false(Equal.sym(Bool, False{}, True{}, y)))','{==}','flips_plain(rot)'))
t=t.replace('@PART@',B('oven_calm(m, k, j, G.oven_on(G.power_of(m), on), G.power_of(m), ws, y)','Empty.absurd(Yes(W.calm_at(Some{G.part_of(G.BLK{}, rot, it, t, r, M.Float{}, ps, i, on, ws)}, eye(j, k))), A.true_false(Equal.sym(Bool, False{}, True{}, f)))'))
import re
out=[]; blk=None
for l in t.split('\n'):
    m=re.match(r'    case G\.(\w+)\{\}:',l)
    if m: blk=m.group(1)
    out.append(l.replace('BLK',blk or 'BLK'))
open('lone.src','w').write('\n'.join(out))
