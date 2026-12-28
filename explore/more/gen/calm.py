from vis import *
s=IMP+'''# Visits of the 6x4 print that change little: the sinks and the empty belts outside.

def nods_one(+n: Nat, +e: {Nat.is_eq(n, 60n) == True{} : Bool}) -> {S.nods(n) == 1n : Nat}:
  Equal.cong(Bool, Nat, b => M.ones(b), Nat.is_eq(n, 60n), True{}, e)

def nods_none(+n: Nat, +e: {Nat.is_eq(n, 60n) == False{} : Bool}) -> {S.nods(n) == 0n : Nat}:
  Equal.cong(Bool, Nat, b => M.ones(b), Nat.is_eq(n, 60n), False{}, e)

'''
NEXT=lambda k:f"Or.next(S.plan(e), S.e_k(e), S.work_at(z, Con{{{k}n, rest}}))"
H=lambda k:f"+e: S.Env, +n: Nat, +z: S.Z, +rest: +List<Nat>, +g: S.Gear(e), +h: S.Facts(e, 1n+n, z, Con{{{k}n, rest}})"
for k in (14,15):
    T=f"Con{{{k}n, rest}}"
    s+=f"def visit_{k}({H(k)}) -> S.Holds(e, n, {NEXT(k)}):\n  ({Zc(done=f'Con{{{k}n, S.z_done(z)}}')}, (rest, ({{==}}, (g, "+F(todo=T,ord=f"O.visit_{k}(n, rest, S.z_done(z), {ORDARGS}, {fact('ord','1n+n','z',T,'h')})")+"))))\n\n"
for k in (12,13):
    T=f"Con{{{k}n, rest}}"; nf=f"n{k}"
    new="M.doze(Nat.is_lt(S.z_%s(z), 60n), S.z_%s(z))"%(nf,nf)
    c1=["S.smelt(S.z_a(z))","S.belt(S.z_coal(z))","S.two(S.z_ends(z))","S.smelt(S.z_d(z))","S.z_f4(z)","S.z_f5(z)","S.belt(S.z_west(z))","S.smelt(S.z_c(z))","S.smelt(S.z_e(z))","S.belt(S.z_east(z))","S.far(S.z_ends(z))","S.bare(S.z_n12(z))","S.bare(S.z_n13(z))"]
    s+=f"""def rolled_{k}({H(k)}, +nap: Nat, b: Bool, +en: {{Nat.is_eq(nap, 60n) == b : Bool}}) -> S.Holds(e, n, B.requeue(b, S.bare(nap), {k}n, S.work_at(z, rest))):
  match b:
    case True{{}}:
      ({Zc(**{nf:'nap'})}, (M.swap(rest), ({{==}}, (g, {F(todo=T,ord=f"O.sleep_{k}(n, rest, S.z_done(z), {ORDARGS}, nap, nods_one(nap, en), {fact('ord','1n+n','z',T,'h')})")}))))
    case False{{}}:
      ({Zc(**{nf:'nap','done':T.replace('rest','S.z_done(z)')})}, (rest, ({{==}}, (g, {F(todo=T,ord=f"O.visit_{k}(n, rest, S.z_done(z), {ORDARGS}, nap, nods_none(nap, en), {fact('ord','1n+n','z',T,'h')})")}))))

def next_{k}(+e: S.Env, +z: S.Z, +rest: +List<Nat>) -> {{{NEXT(k)} == B.requeue(Nat.is_eq({new}, 60n), S.bare({new}), {k}n, S.work_at(z, rest)) : B.Work}}:
  {{==}}

def visit_{k}({H(k)}) -> S.Holds(e, n, {NEXT(k)}):
  %Equal.sym(B.Work, {NEXT(k)}, B.requeue(Nat.is_eq({new}, 60n), S.bare({new}), {k}n, S.work_at(z, rest)), next_{k}(e, z, rest)) : S.Holds(e, n, _)
  rolled_{k}(e, n, z, rest, g, h, {new}, Nat.is_eq({new}, 60n), {{==}})

"""
open('model/SixByFourCalm.bend','w').write(topo(s))
