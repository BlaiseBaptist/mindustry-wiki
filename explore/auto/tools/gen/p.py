p='/tmp/gen/paid.py'
s=open(p).read()
s=s.replace('was, low, far"','was, low, far, free"',1)
s=s.replace('+far: T.Le({TOP}, Nat.mul(4n, {Q}))"','+far: T.Le({TOP}, Nat.mul(4n, {Q})), +free: {{Sp.r_cap(S.h_r(e)) == Sp.Free{{}} : Sp.Caps}}"',1)
s=s.replace('+far: T.Le({TOP}, Nat.mul(4n, {Q})), +gc','+far: T.Le({TOP}, Nat.mul(4n, {Q})), +free: {{Sp.r_cap(S.h_r(e)) == Sp.Free{{}} : Sp.Caps}}, +gc')
s=s.replace("fu, far, gc","fu, far, free, gc")
s=s.replace("(Bo.head_belt(S.h_r(e), p, c, c0, fresh, item, quick, due, 0n, fit), (ru,","((Bo.head_belt(S.h_r(e), p, c, c0, fresh, item, quick, due, 0n, fit), free_under(Sp.r_cap(S.h_r(e)), item, h, free)), (ru,")
s=s.replace("def paid_note({CX}","""def free_under(+a: Sp.Caps, +item: M.Item, +h: Nat, +e: {{a == Sp.Free{{}} : Sp.Caps}}) -> Sp.Under(a, item, h):
  %Equal.sym(Sp.Caps, a, Sp.Free{{}}, e) : Sp.Under(_, item, h)
  Unit{{}}

def paid_note({CX}""",1)
s=s.replace(r"(?=\+\w+: T\.Le|\+\w+: Arr)",r"(?=\+\w+: T\.Le|\+\w+: Arr|\+free)")
open(p,'w').write(s)
p='/home/user/mindustry-wiki/model/AutoWake.bend'
s=open(p).read()
s=s.replace("""  (a, h1) = h
  (+ru, calm) = h1
  (nm, un) = a
""","""  (a, h1) = h
  (nm, un) = a
  (+ru, calm) = h1
""")
open(p,'w').write(s)
