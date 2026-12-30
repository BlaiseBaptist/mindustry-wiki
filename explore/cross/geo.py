R="East North West South".split()
B_="Smelter Node Conveyor Titanium Armored Plastanium Junction Bridge Phase Sorter Inverted Router Distributor Overflow Underflow Unloader Driver Void".split()
dx={"East":(1,0),"North":(0,1),"West":(-1,0),"South":(0,-1)}
opp={"East":"West","West":"East","North":"South","South":"North"}
def rim2():
    o='''# Two steps from the outer of two cells outside a port lead into the box only straight back.
def rim2(b: B.Bounds, s: Game.Rot, d: Game.Rot, e: Game.Rot, +x: Nat, +y: Nat, +o: Yes(B.looks_out(b, x, y, s)), +h: Yes(C.in_box(b, C.step_link(C.step_link(C.spot_out(x, y, s, C.G2{}), d), e)))) -> Yes(P.same_rot(d, B.back(s)) && P.same_rot(e, B.back(s))):
  match b s d e:
'''
    for s in R:
        for d in R:
            for e in R:
                o+=f"    case B.Bounds{{+l, +bo, +r, +t}} Game.{s}{{}} Game.{d}{{}} Game.{e}{{}}:\n"
                if d==e==opp[s]:
                    o+="      {==}\n"; continue
                cx=4+2*dx[s][0]+dx[d][0]+dx[e][0]; cy=4+2*dx[s][1]+dx[d][1]+dx[e][1]
                fx=f"{cx}n+x" if cx else "x"; fy=f"{cy}n+y" if cy else "y"
                a1=f"Nat.is_le(4n+l, {fx})"; a2=f"Nat.is_lt({fx}, 4n+r)"; a3=f"Nat.is_le(4n+bo, {fy})"; a4=f"Nat.is_lt({fy}, 4n+t)"
                L=f"M.left({a1} && {a2}, {a3} && {a4}, h)"; Rr=f"M.right({a1} && {a2}, {a3} && {a4}, h)"
                if s=="East": t=f"C.far_hi({cx-5}n, x, r, M.right({a1}, {a2}, {L}), o)"
                if s=="North": t=f"C.far_hi({cy-5}n, y, t, M.right({a3}, {a4}, {Rr}), o)"
                if s=="West": t=f"C.far_lo({3-cx}n, x, l, M.left({a1}, {a2}, {L}), o)"
                if s=="South": t=f"C.far_lo({3-cy}n, y, bo, M.left({a3}, {a4}, {Rr}), o)"
                o+=f"      Empty.absurd(Yes(P.same_rot(Game.{d}{{}}, B.back(Game.{s}{{}})) && P.same_rot(Game.{e}{{}}, B.back(Game.{s}{{}}))), {t})\n"
    return o+"\n"

