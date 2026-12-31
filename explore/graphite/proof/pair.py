"""Writes pair.src: pair_head.part and the laws of the graphite's way, by order, turn and load.

  python3 explore/graphite/proof/pair.py > explore/graphite/proof/pair.src
"""
import os
here = os.path.dirname(os.path.abspath(__file__))
out = []
rides=[('P.R0{}','P.R0{}'),('P.R1{+x1}','P.R1{x1}'),('P.R2{+x1, +x2}','P.R2{x1, x2}'),('P.R3{+x1, +x2, +x3}','P.R3{x1, x2, x3}')]
for side,(fn,o,dr) in enumerate((('west','oa','East'),('east','ob','West'))):
    ocall='P.T12{}'
    out.append(f'''
def scans{side}(c: Bool, $Plant, $Cells, turn: Nat, +ec: {{U32.is_lt(M.side_gap(), low3) == c : Bool}}) -> {{$Seen{side} == seen(lets_in(u, c), {o}, Game.{dr}{{}}) : Maybe<&2, G.Found>}}:
  match c {o} u turn:''')
    for c in ('True{}','False{}'):
      for k,od in enumerate(('P.T12{}','P.T21{}')):
        for rp,re_ in rides:
          for tp,te in (('0n','0n'),('1n','1n'),('2n++x','2n+x')):
            out.append(f'    case {c} {od} {rp} {tp}:')
            if re_[2:4] in('R0',):
                out.append('      {==}'); continue
            place=1-k
            w=f'B.Way{{3n, Game.{dr}{{}}}}'
            # expression with _ for the test
            item=f'G.first_taken(G.taken(G.belt_in(_ && True{{}}, load_of(0n, {re_}), 0n, M.middle(), low3)), 0n, w => None{{}})'
            f=f'G.found({item}, {w}, {place}n, w => None{{}})'
            turnv={'0n':0,'1n':1}.get(te,2)
            late= place>=turnv
            e=f'G.or_early({f}, {fn}({od}), {te}, $PartsX, $CellsX, B.plain({side}n), G.only(0n, None{{}}))' if late else f
            e=e.replace('$PartsX','$Parts'.replace('$Parts','parts(t, %s, s, sf, f5, al)'%(f'{od}, ob' if side==0 else f'oa, {od}'))).replace('$CellsX',f'cells($press0, $press1, b, {re_}, low3, n3, r, low4, n4, n5)')
            out.append(f'      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), {c}, ec) : {{{e} == seen(lets_in({re_}, {c}), {od}, Game.{dr}{{}}) : Maybe<&2, G.Found>}}')
            out.append('        {==}')
    out.append(f'''
def lands{side}(c: Bool, $Plant, $Cells, turn: Nat, $Lists, +sold: Nat, +ec: {{U32.is_lt(M.side_gap(), low3) == c : Bool}}) ->
    {{G.emit(seen(lets_in(u, c), {o}, Game.{dr}{{}}), $Parts, tk, B.plain({side}n), $Now) == sent_if(lets_in(u, c), {o}, $Laid) : Maybe<&2, G.Sent>}}:
  match c {o} u:''')
    for c in ('True{}','False{}'):
      for k,od in enumerate(('P.T12{}','P.T21{}')):
        for rp,re_ in rides:
            out.append(f'    case {c} {od} {rp}:')
            if re_[2:4] in('R0','R3') or c=='False{}':
                out.append('      {==}'); continue
            W=f'G.Work{{cells($press0, $press1, b, {re_}, low3, n3, r, low4, n4, n5), done, rest, sold, False{{}}, False{{}}}}'
            L=f'G.Work{{cells($press0, $press1, b, more({re_}, M.middle()), low3, 0n, r, low4, n4, n5), done, rest, sold, False{{}}, False{{}}}}'
            out.append(f'      %Equal.sym(Bool, U32.is_lt(M.side_gap(), low3), True{{}}, ec) : {{Some{{G.Sent{{next_turn({od}), 0n, G.stored(G.belt_in(_ && True{{}}, load_of(0n, {re_}), 0n, M.middle(), low3), False{{}}, Some{{3n}}, {W})}}}} == Some{{G.Sent{{next_turn({od}), 0n, {L}}}}} : Maybe<&2, G.Sent>}}')
            out.append('        {==}')
    out.append(f'''
# Whoever's turn it is: the sorter passes graphite only to the other press, which takes none.
def lays{side}($Plant, $Cells, +turn: Nat, $Lists, +sold: Nat) -> {{G.unload($Parts, tk, {side}n, {fn}({o}), turn, G.only(0n, None{{}}), $Now) == sent_if(lets_in(u, U32.is_lt(M.side_gap(), low3)), {o}, $Laid) : Maybe<&2, G.Sent>}}:
  +c = {{U32.is_lt(M.side_gap(), low3) : Bool}}
  %Equal.sym(Maybe<&2, G.Found>, $Seen{side}, seen(lets_in(u, c), {o}, Game.{dr}{{}}), scans{side}(c, $plant, $cell, turn, {{==}})) : {{G.emit(_, $Parts, tk, B.plain({side}n), $Now) == sent_if(lets_in(u, c), {o}, $Laid) : Maybe<&2, G.Sent>}}
  lands{side}(c, $plant, $cell, turn, rest, done, sold, {{==}})''')
print(open(os.path.join(here, 'pair_head.part')).read() + '\n'.join(out))
