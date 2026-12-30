
def Looks(got: Maybe<&2, B.Cell>, +y: Eye) -> Data:
  match got:
    case None{}:
      Unit
    case Some{+d}:
      M.Both(M.Yes(eye(y, Some{d})), {B.asleep(Some{d}) == False{} : Bool})

# A block that takes an item keeps its kind.
def Kinded(got: Maybe<&2, B.Cell>, +n: Nat) -> Data:
  match got:
    case None{}:
      Unit
    case Some{+d}:
      {n == kind_of(Some{d}) : Nat}

def belt_kind(e: M.Exit, +armored: Bool, +belt: Bool, load: M.Load, +it: M.Item, +low: U32) -> Kinded(B.belt_take(e, armored, belt, load, it, low), 0n):
  match e:
    case M.Into{k, +side}:
      belt_in_kind(M.open(low, side) && (Bool.not(armored) || (belt || Bool.not(side))), load, it, M.entry(side), low)
    case M.Wall{}:
      Unit{}
    case M.Sink{}:
      Unit{}

def belt_in_kind(free: Bool, load: M.Load, +it: M.Item, +at: U32, +low: U32) -> Kinded(B.belt_in(free, load, it, at, low), 0n):
  match free load:
    case False{} load:
      Unit{}
    case True{} M.Empty{}:
      {==}
    case True{} M.One{a, p}:
      {==}
    case True{} M.Two{a, p, b, q}:
      {==}
    case True{} M.Three{a, p, b, q, c, r}:
      Unit{}

def stock_kind(ok: Bool, it: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat, +tk: M.Item, +turn: Nat, +buffer: +List<B.Parcel>, +count: Nat, +had: Bool) -> Kinded(B.guard(ok, B.stock_add(it, sand, coal, silicon, tk, turn, buffer, count, had)), 1n):
  match ok it:
    case False{} it:
      Unit{}
    case True{} M.Sand{}:
      {==}
    case True{} M.Coal{}:
      {==}
    case True{} M.Silicon{}:
      {==}

def hub_kind(held: Maybe<&2, M.Item>, +f: B.From, +it: M.Item, +sand: Nat, +coal: Nat, +silicon: Nat) -> Kinded(B.hub_take(held, f, it, sand, coal, silicon), 2n):
  match held:
    case None{}:
      {==}
    case Some{i}:
      Unit{}

def oven_kind(it: M.Item, +coal: Nat, +sand: Nat, +made: Nat, +p: U32, +turn: Nat) -> Kinded(B.oven_take(coal, sand, made, p, turn, it), 3n):
  match it:
    case M.Coal{}:
      guard_kind(Nat.is_lt(coal, 10n), 1n+coal, sand, made, p, turn)
    case M.Sand{}:
      guard_kind(Nat.is_lt(sand, 10n), coal, 1n+sand, made, p, turn)
    case M.Silicon{}:
      Unit{}

def guard_kind(ok: Bool, +coal: Nat, +sand: Nat, +made: Nat, +p: U32, +turn: Nat) -> Kinded(B.guard(ok, B.Smelt{coal, sand, made, p, turn}), 3n):
  match ok:
    case True{}:
      {==}
    case False{}:
      Unit{}

def take_kind(cell: Maybe<&2, B.Cell>, part: Maybe<&2, B.Part>, +dir: Game.Rot, +f: B.From, +it: M.Item, +tock: Bool, +y: Eye, +h: M.Yes(view(y, cell))) -> Kinded(B.take(part, cell, dir, f, it, tock), kind_of(cell)):
  match cell:
    case None{}:
      H.no_yes(Kinded(B.take(part, None{}, dir, f, it, tock), 3n), h)
    case Some{B.Belt{+z0, +z1, +z2}}:
      match part:
        case None{}:
          Unit{}
        case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
          belt_kind(M.meet(0n, dir, q2), q1, B.belt_of(f), z0, it, z1)
        case Some{B.Oven{+q0, +q1, +q2, +q3}}:
          Unit{}
        case Some{B.Hub{+q0}}:
          Unit{}
        case Some{B.Cross{+q0}}:
          Unit{}
        case Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
          Unit{}
        case Some{B.Gate{+q0, +q1, +q2}}:
          Unit{}
        case Some{B.Lifter{+q0, +q1, +q2}}:
          Unit{}
        case Some{B.Stack{+q0, +q1, +q2}}:
          Unit{}
        case Some{B.Sink{}}:
          Unit{}
        case Some{B.Fixed{}}:
          Unit{}
    case Some{B.Smelt{+z0, +z1, +z2, +z3, +z4}}:
      match part:
        case None{}:
          Unit{}
        case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
          Unit{}
        case Some{B.Oven{+q0, +q1, +q2, +q3}}:
          oven_kind(it, z0, z1, z2, z3, z4)
        case Some{B.Hub{+q0}}:
          Unit{}
        case Some{B.Cross{+q0}}:
          Unit{}
        case Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
          Unit{}
        case Some{B.Gate{+q0, +q1, +q2}}:
          Unit{}
        case Some{B.Lifter{+q0, +q1, +q2}}:
          Unit{}
        case Some{B.Stack{+q0, +q1, +q2}}:
          Unit{}
        case Some{B.Sink{}}:
          Unit{}
        case Some{B.Fixed{}}:
          Unit{}
    case Some{B.Held{+z0, +z1, +z2, +z3, +z4, +z5, +z6}}:
      match part:
        case None{}:
          Unit{}
        case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
          Unit{}
        case Some{B.Oven{+q0, +q1, +q2, +q3}}:
          Unit{}
        case Some{B.Hub{+q0}}:
          hub_kind(z0, f, it, z4, z5, z6)
        case Some{B.Cross{+q0}}:
          Unit{}
        case Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
          Unit{}
        case Some{B.Gate{+q0, +q1, +q2}}:
          Unit{}
        case Some{B.Lifter{+q0, +q1, +q2}}:
          Unit{}
        case Some{B.Stack{+q0, +q1, +q2}}:
          Unit{}
        case Some{B.Sink{}}:
          Unit{}
        case Some{B.Fixed{}}:
          Unit{}
    case Some{B.Stock{+z0, +z1, +z2, +z3, +z4, +z5, +z6, +z7}}:
      match part:
        case None{}:
          Unit{}
        case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
          Unit{}
        case Some{B.Oven{+q0, +q1, +q2, +q3}}:
          Unit{}
        case Some{B.Hub{+q0}}:
          Unit{}
        case Some{B.Cross{+q0}}:
          Unit{}
        case Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
          stock_kind(Nat.is_lt(Nat.add(z0, Nat.add(z1, z2)), 10n) && (B.link_of(f) || B.not_ahead(q2, dir)), it, z0, z1, z2, z3, z4, z5, z6, z7)
        case Some{B.Gate{+q0, +q1, +q2}}:
          Unit{}
        case Some{B.Lifter{+q0, +q1, +q2}}:
          Unit{}
        case Some{B.Stack{+q0, +q1, +q2}}:
          Unit{}
        case Some{B.Sink{}}:
          Unit{}
        case Some{B.Fixed{}}:
          Unit{}
    case Some{B.Lanes{+z0, +z1, +z2, +z3, +z4}}:
      H.no_yes(Kinded(B.take(part, Some{B.Lanes{z0, z1, z2, z3, z4}}, dir, f, it, tock), 3n), h)
    case Some{B.Flips{+z0, +z1, +z2, +z3}}:
      match part:
        case None{}:
          Unit{}
        case Some{B.Track{+q0, +q1, +q2, +q3, +q4}}:
          Unit{}
        case Some{B.Oven{+q0, +q1, +q2, +q3}}:
          Unit{}
        case Some{B.Hub{+q0}}:
          Unit{}
        case Some{B.Cross{+q0}}:
          Unit{}
        case Some{B.Span{+q0, +q1, +q2, +q3, +q4}}:
          Unit{}
        case Some{B.Gate{+q0, +q1, +q2}}:
          Unit{}
        case Some{B.Lifter{+q0, +q1, +q2}}:
          Unit{}
        case Some{B.Stack{+q0, +q1, +q2}}:
          Unit{}
        case Some{B.Sink{}}:
          Unit{}
        case Some{B.Fixed{}}:
          Unit{}
    case Some{B.Lift{+z0, +z1, +z2}}:
      H.no_yes(Kinded(B.take(part, Some{B.Lift{z0, z1, z2}}, dir, f, it, tock), 3n), h)
    case Some{B.Tray{+z0, +z1, +z2, +z3, +z4, +z5}}:
      H.no_yes(Kinded(B.take(part, Some{B.Tray{z0, z1, z2, z3, z4, z5}}, dir, f, it, tock), 3n), h)
    case Some{B.Still{}}:
      H.no_yes(Kinded(B.take(part, Some{B.Still{}}, dir, f, it, tock), 3n), h)

def looked(got: Maybe<&2, B.Cell>, +n: Nat, +y: Eye, +f: M.Yes(fit(y, n)), k: Kinded(got, n), v: Views(got, y)) -> Looks(got, y):
  match got:
    case None{}:
      Unit{}
    case Some{+d}:
      (a, b) = v
      (M.joined(fit(y, kind_of(Some{d})), view(y, Some{d}), (%k : M.Yes(fit(y, _))
        f), a), b)

def take_eye(+cell: Maybe<&2, B.Cell>, +part: Maybe<&2, B.Part>, +dir: Game.Rot, +f: B.From, +it: M.Item, +tock: Bool, +y: Eye, +h: M.Yes(eye(y, cell)), +q: M.Yes(swift(y)), +cf: M.Yes(fair(y, f))) ->
    Looks(B.take(part, cell, dir, f, it, tock), y):
  +hv = {M.right(fit(y, kind_of(cell)), view(y, cell), h) : M.Yes(view(y, cell))}
  looked(B.take(part, cell, dir, f, it, tock), kind_of(cell), y, M.left(fit(y, kind_of(cell)), view(y, cell), h), take_kind(cell, part, dir, f, it, tock, y, hv), take_view(cell, part, dir, f, it, tock, y, hv, q, cf))
