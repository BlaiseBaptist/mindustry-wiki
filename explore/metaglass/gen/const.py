"""K(ty): a closed fact proved by computing, as a named def of the file that is being written."""
FACTS = {}
PRE = ['kf']
def K(ty):
    if ty not in FACTS: FACTS[ty] = '%s%d' % (PRE[0], len(FACTS) + 1)
    return FACTS[ty] + '()'
def start(pre): FACTS.clear(); PRE[0] = pre
def facts(): return ''.join('def %s() -> %s:\n  {==}\n\n' % (n, ty) for ty, n in FACTS.items())
