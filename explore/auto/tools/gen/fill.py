import sys; sys.path.insert(0,'/tmp/gen')
import scene
SITE="Dr.parts_of(at(e)), Dr.tick_of(at(e)), Dr.front_of(at(e)), Dr.rot_of(at(e))"
GIVE=lambda w:f"B.give({SITE}, Dr.giver(at(e)), Dr.item_of(at(e)), {w})"
RIPE=lambda r,w:f"B.ripe_give({r}, {SITE}, Dr.giver(at(e)), Dr.item_of(at(e)), {w})"
FILL=lambda n,x:f"B.fill.go({n}, {SITE}, Dr.me_of(at(e)), unit, Dr.item_of(at(e)), {x})"
FD=lambda f:f"Filled(~E, ~P, ~at, e, unit, total, {f})"
TM="~E: Data, ~P: E -> Nat -> B.Work -> Data, ~at: E -> Dr.Site"
MW="Maybe<&2, B.Work>"
H=f'''# An inlet gives what waits, one item after another, until nothing waits or the
# print takes no more. P(e, k, w): what holds after k items. As Arrive.fill_is,
# but at the end it says what the print answered, not how its belt looks.

def Took({TM}, +e: E, +k: Nat, +got: {MW}) -> Data:
  Either<&2, &2, {{got == None{{}} : {MW}}}, Sigma<&2, &2, B.Work, +v => M.Both({{got == Some{{v}} : {MW}}}, P(e, 1n+k, v))>>

def Filled({TM}, +e: E, +unit: Nat, +total: Nat, f: B.Fill) -> Data:
  match f:
    case B.Fill{{+rest, +k, +w}}:
      M.Both(P(e, k, w), M.Both({{Nat.add(rest, Nat.mul(k, unit)) == total : Nat}}, Either<&2, &2, T.Le(1n+rest, unit), {{{GIVE("w")} == None{{}} : {MW}}}>))

def round({TM}, +m: Nat, +e: E, +unit: Nat, +total: Nat, +level: Nat, +k: Nat, +w: B.Work, +i: P(e, k, w), +sum: {{Nat.add(level, Nat.mul(k, unit)) == total : Nat}},
  ripe: Bool, +er: {{Nat.is_le(unit, level) == ripe : Bool}}, got: Took(~E, ~P, ~at, e, k, {GIVE("w")}),
  next: @+lv:Nat -> @+v:B.Work -> @+i2:P(e, 1n+k, v) -> @+s2:{{Nat.add(lv, Nat.mul(1n+k, unit)) == total : Nat}} -> {FD(FILL("m","B.Fill{lv, 1n+k, v}"))}) ->
    {FD(FILL("m",f"B.fed({RIPE('ripe','w')}, level, unit, k, w)"))}:
  match ripe:
    case False{{}}:
      %Equal.sym(B.Fill, {FILL("m","B.Fill{level, k, w}")}, B.Fill{{level, k, w}}, Arr.fill_same(m, {SITE}, Dr.me_of(at(e)), unit, Dr.item_of(at(e)), level, k, w,
          (%Equal.sym(Bool, Nat.is_le(unit, level), False{{}}, er) : {{{RIPE("_","w")} == None{{}} : {MW}}}
            {{==}}))) : {FD("_")}
      (i, (sum, Inl{{A.succ_le_of_lt(level, unit, A.lt_of_le_false(unit, level, er))}}))
    case True{{}}:
      match got:
        case Inl{{+nn}}:
          %Equal.sym({MW}, {GIVE("w")}, None{{}}, nn) : {FD(FILL("m","B.fed(_, level, unit, k, w)"))}
          %Equal.sym(B.Fill, {FILL("m","B.Fill{level, k, w}")}, B.Fill{{level, k, w}}, Arr.fill_same(m, {SITE}, Dr.me_of(at(e)), unit, Dr.item_of(at(e)), level, k, w,
              (%Equal.sym(Bool, Nat.is_le(unit, level), True{{}}, er) : {{{RIPE("_","w")} == None{{}} : {MW}}}
                nn))) : {FD("_")}
          (i, (sum, Inr{{nn}}))
        case Inr{{x}}:
          (+v, z) = x
          (some, i2) = z
          %Equal.sym({MW}, {GIVE("w")}, Some{{v}}, some) : {FD(FILL("m","B.fed(_, level, unit, k, w)"))}
          next(Nat.sub(level, unit), v, i2, Arr.paid(level, unit, Nat.mul(k, unit), total, er, sum))

law fill_is:
  for ~E: Data
  for ~P: E -> Nat -> B.Work -> Data
  for ~at: E -> Dr.Site
  for ~enter: @+e:E -> @+k:Nat -> @+w:B.Work -> @+h:P(e, k, w) -> M.Both(T.Le(k, 3n), Took(~E, ~P, ~at, e, k, {GIVE("w")}))
  for n: Nat
  for +e: E
  for +unit: Nat
  for +total: Nat
  for +level: Nat
  for +k: Nat
  for +w: B.Work
  for +i: P(e, k, w)
  for +sum: {{Nat.add(level, Nat.mul(k, unit)) == total : Nat}}
  for +more: T.Le(4n, Nat.add(n, k))
  {FD(FILL("n","B.Fill{level, k, w}"))}

def fill_is(E, P, at, enter, n, e, unit, total, level, k, w, i, sum, more):
  match n:
    case 0n:
      Empty.absurd({FD(FILL("0n","B.Fill{level, k, w}"))}, A.false_true(A.le_trans(4n, k, 3n, more, M.fst(T.Le(k, 3n), Took(~E, ~P, ~at, e, k, {GIVE("w")}), enter(e, k, w, i)))))
    case 1n++m:
      round(~E, ~P, ~at, m, e, unit, total, level, k, w, i, sum, Nat.is_le(unit, level), {{==}}, M.snd(T.Le(k, 3n), Took(~E, ~P, ~at, e, k, {GIVE("w")}), enter(e, k, w, i)),
        +lv => +v => +i2 => +s2 => fill_is(~E, ~P, ~at, ~enter, m, e, unit, total, lv, 1n+k, v, i2, s2,
          (%Equal.sym(Nat, Nat.add(m, 1n+k), 1n+Nat.add(m, k), A.add_succ(m, k)) : T.Le(4n, _)
            more)))
'''
if __name__=="__main__":
    t=scene.imports(H).rstrip("\n").split("\n")
    if not any(" as Arr" in x for x in t): t.insert(2,"import ./Arrive.bend as Arr")
    open('/home/user/mindustry-wiki/model/AutoFill.bend','w').write("\n".join(t)+"\n\n"+H)
