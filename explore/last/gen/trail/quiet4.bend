
def calms(n: Nat, +t: Nat, +parts: +List<B.Part>, +w: B.Work) -> Bool:
  match n:
    case 0n:
      True{}
    case 1n++j:
      no_young(List.get(&2, B.Part, parts, j), phased(t, j, w)) && calms(j, t, parts, w)

# From w to v: what was seen of any smelter but i is still seen.
def young_other(+t: Nat, +j: Nat, +parts: +List<B.Part>, +tk: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +cell: Maybe<&2, B.Cell>, +part: Maybe<&2, B.Part>,
  +ne: {Nat.is_eq(i, j) == False{} : Bool}, +h: M.Yes(phased(t, j, B.Work{cells, done, i <> rest, sold, wrong, lost}))) -> M.Yes(phased(t, j, B.visit(cell, part, parts, tk, i, B.Work{cells, done, rest, sold, wrong, lost}))):
  +w0 = {B.Work{cells, done, i <> rest, sold, wrong, lost} : B.Work}
  +w = {B.Work{cells, done, rest, sold, wrong, lost} : B.Work}
  +v = B.visit(cell, part, parts, tk, i, w)
  +a2 = V.placed(V.Awaits{}, V.Young{t}, j, v)
  +b2 = V.placed(V.Updated{}, V.Young{1n+t}, j, v)
  W.or_else(V.placed(V.Awaits{}, V.Young{t}, j, w0), V.placed(V.Updated{}, V.Young{1n+t}, j, w0), M.Yes(a2 || b2), h,
    x => W.or_left(a2, b2, V.visit_seen(cell, part, parts, tk, i, w, V.Sits{V.Awaits{}}, V.Young{t}, j, {==}, ne, pop_other(V.Awaits{}, V.Young{t}, j, cells, done, i, rest, sold, wrong, lost, ne, x))),
    x => W.or_right(a2, b2, V.visit_seen(cell, part, parts, tk, i, w, V.Sits{V.Updated{}}, V.Young{1n+t}, j, {==}, ne, pop_other(V.Updated{}, V.Young{1n+t}, j, cells, done, i, rest, sold, wrong, lost, ne, x))))

def young_map(p: Maybe<&2, B.Part>, +a: Bool, +b: Bool, +h: M.Yes(no_young(p, a)), f: M.Yes(a) -> M.Yes(b)) -> M.Yes(no_young(p, b)):
  match p:
    case None{}:
      {==}
    case Some{+p}:
      W.or_else(dull(p), a, M.Yes(dull(p) || b), h, x => W.or_left(dull(p), b, x), x => W.or_right(dull(p), b, f(x)))

def calm_one(same: Bool, +t: Nat, +j: Nat, +parts: +List<B.Part>, +tk: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +cell: Maybe<&2, B.Cell>, +part: Maybe<&2, B.Part>,
  +e: {Nat.is_eq(i, j) == same : Bool}, +h: M.Yes(no_young(List.get(&2, B.Part, parts, j), phased(t, j, B.Work{cells, done, i <> rest, sold, wrong, lost}))),
  +own: M.Yes(no_young(List.get(&2, B.Part, parts, i), phased(t, i, B.visit(cell, part, parts, tk, i, B.Work{cells, done, rest, sold, wrong, lost}))))) ->
    M.Yes(no_young(List.get(&2, B.Part, parts, j), phased(t, j, B.visit(cell, part, parts, tk, i, B.Work{cells, done, rest, sold, wrong, lost})))):
  match same:
    case True{}:
      %M.nat_sound(i, j, e) : M.Yes(no_young(List.get(&2, B.Part, parts, _), phased(t, _, B.visit(cell, part, parts, tk, i, B.Work{cells, done, rest, sold, wrong, lost}))))
      own
    case False{}:
      young_map(List.get(&2, B.Part, parts, j), phased(t, j, B.Work{cells, done, i <> rest, sold, wrong, lost}), phased(t, j, B.visit(cell, part, parts, tk, i, B.Work{cells, done, rest, sold, wrong, lost})), h,
        +x => young_other(t, j, parts, tk, cells, done, i, rest, sold, wrong, lost, cell, part, e, x))

def calm_visit(n: Nat, +t: Nat, +parts: +List<B.Part>, +tk: B.Tick, +cells: +List<B.Cell>, +done: +List<Nat>, +i: Nat, +rest: +List<Nat>, +sold: Nat, +wrong: Bool, +lost: Bool, +cell: Maybe<&2, B.Cell>, +part: Maybe<&2, B.Part>,
  +h: M.Yes(calms(n, t, parts, B.Work{cells, done, i <> rest, sold, wrong, lost})),
  +own: M.Yes(no_young(List.get(&2, B.Part, parts, i), phased(t, i, B.visit(cell, part, parts, tk, i, B.Work{cells, done, rest, sold, wrong, lost}))))) ->
    M.Yes(calms(n, t, parts, B.visit(cell, part, parts, tk, i, B.Work{cells, done, rest, sold, wrong, lost}))):
  match n:
    case 0n:
      {==}
    case 1n++j:
      +w0 = {B.Work{cells, done, i <> rest, sold, wrong, lost} : B.Work}
      +v = B.visit(cell, part, parts, tk, i, B.Work{cells, done, rest, sold, wrong, lost})
      +a = no_young(List.get(&2, B.Part, parts, j), phased(t, j, w0))
      M.joined(no_young(List.get(&2, B.Part, parts, j), phased(t, j, v)), calms(j, t, parts, v),
        calm_one(Nat.is_eq(i, j), t, j, parts, tk, cells, done, i, rest, sold, wrong, lost, cell, part, {==}, M.left(a, calms(j, t, parts, w0), h), own),
        calm_visit(j, t, parts, tk, cells, done, i, rest, sold, wrong, lost, cell, part, M.right(a, calms(j, t, parts, w0), h), own))

def in_list(ps: +List<B.Part>, i: Nat, +p: B.Part, +e: {List.get(&2, B.Part, ps, i) == Some{p} : Maybe<&2, B.Part>}) -> M.Yes(Nat.is_lt(i, List.length(&2, B.Part, ps))):
  match ps i:
    case Nil{} i:
      Empty.absurd(M.Yes(Nat.is_lt(i, 0n)), no_part(p, e))
    case Con{+q, +r} 0n:
      {==}
    case Con{+q, +r} 1n++k:
      in_list(r, k, p, e)

def is_there(p: Maybe<&2, B.Part>) -> Bool:
  match p:
    case None{}:
      False{}
    case Some{p}:
      True{}

def no_part(+p: B.Part, +e: {None{} == Some{p} : Maybe<&2, B.Part>}) -> Empty:
  M.clash(Equal.cong(Maybe<&2, B.Part>, Bool, z => is_there(z), None{}, Some{p}, e))

def lt_not_eq(a: Nat, b: Nat, +l: M.Yes(Nat.is_lt(a, 1n+b)), +e: {Nat.is_eq(a, b) == False{} : Bool}) -> M.Yes(Nat.is_lt(a, b)):
  match a b:
    case 0n 0n:
      H.no_yes(M.Yes(Nat.is_lt(0n, 0n)), Equal.sym(Bool, True{}, False{}, e))
    case 0n 1n+b:
      {==}
    case 1n++a 0n:
      Empty.absurd(M.Yes(Nat.is_lt(1n+a, 0n)), A.not_lt_zero(a, l))
    case 1n++a 1n++b:
      lt_not_eq(a, b, l, e)

def calms_or(same: Bool, +i: Nat, +j: Nat, +t: Nat, +parts: +List<B.Part>, +w: B.Work, +e: {Nat.is_eq(i, j) == same : Bool}, +l: M.Yes(Nat.is_lt(i, 1n+j)), +h: M.Yes(no_young(List.get(&2, B.Part, parts, j), phased(t, j, w))),
  more: M.Yes(Nat.is_lt(i, j)) -> M.Yes(no_young(List.get(&2, B.Part, parts, i), phased(t, i, w)))) -> M.Yes(no_young(List.get(&2, B.Part, parts, i), phased(t, i, w))):
  match same:
    case True{}:
      %Equal.sym(Nat, i, j, M.nat_sound(i, j, e)) : M.Yes(no_young(List.get(&2, B.Part, parts, _), phased(t, _, w)))
      h
    case False{}:
      more(lt_not_eq(i, j, l, e))

def calms_get(n: Nat, +i: Nat, +t: Nat, +parts: +List<B.Part>, +w: B.Work, +h: M.Yes(calms(n, t, parts, w)), +l: M.Yes(Nat.is_lt(i, n))) -> M.Yes(no_young(List.get(&2, B.Part, parts, i), phased(t, i, w))):
  match n:
    case 0n:
      Empty.absurd(M.Yes(no_young(List.get(&2, B.Part, parts, i), phased(t, i, w))), A.not_lt_zero(i, l))
    case 1n++j:
      +a = no_young(List.get(&2, B.Part, parts, j), phased(t, j, w))
      calms_or(Nat.is_eq(i, j), i, j, t, parts, w, {==}, l, M.left(a, calms(j, t, parts, w), h), k => calms_get(j, i, t, parts, w, M.right(a, calms(j, t, parts, w), h), k))
