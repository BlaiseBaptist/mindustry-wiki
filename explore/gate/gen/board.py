# The board as the generators see it: cells and parts in order, with a, b, f, k, c, o, n7, n8.
BP='+a: Pot, +b: Pot, +f: B.Sides, +k: Strip, +c: Strip, +o: Strip, +n7: Nat, +n8: Nat'
BA='a, b, f, k, c, o, n7, n8'
CELL=['smelt(a)','smelt(b)','belt_of(c)','flips(f)','belt_of(o)','B.Still{}','belt_of(k)','bare(n7)','bare(n8)','B.Still{}']
PART=['B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 0n, base_a())}','B.Oven{True{}, Cr.gain(t), Cr.full(t), near(l, 1n, base_b())}','belt(slow(), Game.North{}, 3n, False{})',
 'gate(B.Under{}, B.Four{Some{6n}, Some{1n}, Some{0n}, Some{2n}})','belt(slow(), Game.West{}, 9n, False{})','B.Fixed{}','belt(fast(), Game.West{}, 3n, False{})','belt(slow(), Game.West{}, 6n, True{})','belt(slow(), Game.North{}, 2n, True{})','B.Sink{}']
def bd(z='z',**o):
    """arguments of board for the state z"""
    return ', '.join(o.get(n,f'z_{n}({z})') for n in ('a','b','f','coal','sand','out','n7','n8'))
VAL='('+', ('.join(['Unit{}']*10)+', Unit{}'+')'*10
