KI={0:dict(o='o1',to=4,d='N',y='M.middle()',side='True{}',nest='nest_a(e)'),1:dict(o='o1',to=4,d='W',y='0',side='False{}',nest='nest_b(e)'),
    2:dict(o='o2',to=5,d='N',y='M.middle()',side='True{}',nest='nest_c(e)'),3:dict(o='o2',to=5,d='E',y='0',side='False{}',nest='nest_d(e)')}
s3=open(os.path.join(HERE,'..','three','trio_kiln.py')).read()
i0=s3.index("MFO='Maybe"); j0=s3.index("KI={0:",i0); k_=s3.index("for i,q in KI.items():",j0)
emit('''
# An armored conveyor takes nothing from a kiln beside it.
def refused(x: Bool, b: Two.Pos, +i: Nat, +y: U32, +lo: U32) -> {G.first_taken(G.taken(G.belt_in(x && False{}, load(i, b), 1n, y, lo)), 1n, u => None{}) == None{} : Maybe<&2, Nat>}:
  match x b:
'''+''.join(f'    case {x} Two.P{k}{{{v}}}:\n      {{==}}\n' for x in ('True{}','False{}') for k,v in enumerate(('','p','p, q','p, q, r'))))
ARM={(0,1):('bl',0),(2,1):('bs',2)}
src=(s3[i0:j0]+s3[k_:]).replace("N='ABC'[i]","N=ABCD[i]")
old="""    cas=''.join(f'''    case True{{}} {('%dn'%j) if j<n-2 else ('%dn+v'%j)}:
      {{==}}
''' for j in range(n-1))"""
assert old in src
src=src.replace(old,"""    cas=''.join(f'''    case True{{}} {('%dn'%j) if j<n-2 else ('%dn+v'%j)}:
      {'{==}' if (i,j) not in ARM else 'refused(U32.is_lt(M.side_gap(), bl_lo(%s)), bl_b(%s), %dn, M.middle(), bl_lo(%s))'%(ARM[i,j][0],ARM[i,j][0],ARM[i,j][1],ARM[i,j][0])}
''' for j in range(n-1))""")
exec(src)
