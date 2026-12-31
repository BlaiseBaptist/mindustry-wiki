"""Does serve.py notice wrong numbers? Each line says what was changed; each must fail for at least one print. usage: wrong.py"""
import check
from serve import *
import serve
init = check.Line.__init__
def spoil(how):
    def new(s, *a):
        init(s, *a)
        if how == 'no lags':
            for v in s.lag: s.lag[v] = 0
        if how == 'two items more than fit':
            s.F += 2 * s.q
            for v in s.full: s.full[v] += 2 * s.q
        if how == 'one block less when a maker starves': s.low -= s.q * s.cap[s.head]
        if how == 'debts that fall twice as fast': s.k *= 2
    return new
def trial(how):
    check.Line.__init__ = spoil(how); out = []
    for _, n, d in load(['fluids/oil-k1', 'fluids/oil-k4', 'multi/crucible-k2-6x4-one-out']):
        r = serve.work((n, d, 1500, 6)).split('\n'); out.append('%s; %s' % (r[0], '; '.join(x.strip()[:70] for x in r[1:] if x.startswith('      '))))
    return how, out
if __name__ == '__main__':
    H = ['no lags', 'two items more than fit', 'one block less when a maker starves', 'debts that fall twice as fast']
    with mp.Pool(3) as pool:
        for h, o in pool.imap(trial, H): print('%s:\n   %s' % (h, '\n   '.join(o)), flush=True)
