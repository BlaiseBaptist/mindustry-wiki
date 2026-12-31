#!/usr/bin/env python3
"""Writes model/ChainMaker.bend: who delivers something has a machine that makes it."""
import os,re
ROOT=os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','..'))
BL='Factory{+m} Node{} Large{} Conveyor{} Titanium{} Armored{} Plastanium{} Junction{} Bridge{} Phase{} Sorter{} Inverted{} Router{} Distributor{} Overflow{} Underflow{} Unloader{} Driver{} Void{}'.split()
def expand(s):
    out=[]
    for l in s.split('\n'):
        m=re.match(r'^( *)@blocks([\w ]*):(.*)$',l)
        if not m: out.append(l); continue
        for b in BL:
            if b[:b.index('{')] not in m[2].split(): out+=[f'{m[1]}case G.{b}:',f'{m[1]}  {m[3].strip()}']
    return '\n'.join(out)
IMP=[('Arith','A'),('AnySupply','S'),('Blocks','B'),('ChainNone','Z'),('FloorFlood','Fl'),('FloorNeed','N'),('FloorRoom','R'),('FloorSite','V'),('FloorTick','K'),('FloorTouch','T'),('Game','Game'),('GenBlocks','G'),('GenLaw','L'),('GenUp','U'),('Machine','M'),('Ports','P'),('Rate','Rate')]
HEAD='import Base\n'+''.join(f'import ./{a}.bend as {b}\n' for a,b in IMP)+'''
# WHO DELIVERS SOMETHING MAKES IT (maker), for every recipe, one kind of machine or a
# chain: GenLaw asks a chain only for the work of the machines that a craft waits for,
# so this gives the last machine of the chain, which the size limits need.
# Written by explore/chains2/maker.py.
'''
open(os.path.join(ROOT,'model/ChainMaker.bend'),'w').write(HEAD+expand(open(os.path.join(ROOT,'explore/chains2/maker.txt')).read()))
